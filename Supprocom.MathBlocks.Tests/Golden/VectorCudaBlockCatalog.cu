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

#line 105 "VectorModule.cs"
__device__ double mathblocks_compensated_absolute_sum(const double* values, int count);

#line 85 "VectorModule.cs"
__device__ double mathblocks_compensated_product_sum(
    const double* first,
    const double* second,
    int count);

#line 68 "VectorModule.cs"
__device__ double mathblocks_compensated_sum(const double* values, int count);

#line 147 "VectorModule.cs"
__device__ void mathblocks_copy_and_sort(
    const MathBlockSlot* input,
    double* scratch);

#line 47 "VectorModule.cs"
__device__ double mathblocks_maximum(double first, double second);

#line 35 "VectorModule.cs"
__device__ double mathblocks_minimum(double first, double second);

#line 59 "VectorModule.cs"
__device__ bool mathblocks_nonnegative_integer(double value, int* result);

#line 166 "VectorModule.cs"
__device__ double mathblocks_quantile(
    const MathBlockSlot* input,
    MathBlockSlot* output,
    double probability);

#line 124 "VectorModule.cs"
__device__ bool mathblocks_result_fits(MathBlockSlot* output, long long count);

#line 132 "VectorModule.cs"
__device__ bool mathblocks_set_vector_shape(MathBlockSlot* output, int count);

#line 184 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 105 "VectorModule.cs"
__device__ double mathblocks_compensated_absolute_sum(const double* values, int count)
#line 107 "VectorModule.cs"
{
#line 108 "VectorModule.cs"
    double sum = 0.0;
#line 109 "VectorModule.cs"
    double correction = 0.0;
#line 110 "VectorModule.cs"
    {
#line 110 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 111 "VectorModule.cs"
            {
#line 112 "VectorModule.cs"
                double csharp2cuda_temp_1 = (values)[index];
#line 112 "VectorModule.cs"
                double value = fabs(csharp2cuda_temp_1);
#line 113 "VectorModule.cs"
                double next = __dadd_rn(sum, value);
#line 114 "VectorModule.cs"
#line 114 "VectorModule.cs"
                double* csharp2cuda_temp_2 = &(correction);
#line 114 "VectorModule.cs"
                double csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 114 "VectorModule.cs"
                double csharp2cuda_temp_4;
#line 114 "VectorModule.cs"
                if (((fabs(sum)) >= (fabs(value))))
                {
#line 114 "VectorModule.cs"
                    csharp2cuda_temp_4 = __dadd_rn(__dsub_rn(sum, next), value);
                }
                else
                {
#line 114 "VectorModule.cs"
                    csharp2cuda_temp_4 = __dadd_rn(__dsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_2) = __dadd_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 117 "VectorModule.cs"
#line 117 "VectorModule.cs"
                double* csharp2cuda_temp_5 = &(sum);
                (*(csharp2cuda_temp_5) = next);
            }
#line 110 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 119 "VectorModule.cs"
    return __dadd_rn(sum, correction);
}

#line 85 "VectorModule.cs"
__device__ double mathblocks_compensated_product_sum(
    const double* first,
    const double* second,
    int count)
#line 90 "VectorModule.cs"
{
#line 91 "VectorModule.cs"
    double sum = 0.0;
#line 92 "VectorModule.cs"
    double correction = 0.0;
#line 93 "VectorModule.cs"
    {
#line 93 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 94 "VectorModule.cs"
            {
#line 95 "VectorModule.cs"
                double csharp2cuda_temp_1 = (first)[index];
#line 95 "VectorModule.cs"
                double csharp2cuda_temp_2 = (second)[index];
#line 95 "VectorModule.cs"
                double value = __dmul_rn(csharp2cuda_temp_1, csharp2cuda_temp_2);
#line 96 "VectorModule.cs"
                double next = __dadd_rn(sum, value);
#line 97 "VectorModule.cs"
#line 97 "VectorModule.cs"
                double* csharp2cuda_temp_3 = &(correction);
#line 97 "VectorModule.cs"
                double csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 97 "VectorModule.cs"
                double csharp2cuda_temp_5;
#line 97 "VectorModule.cs"
                if (((fabs(sum)) >= (fabs(value))))
                {
#line 97 "VectorModule.cs"
                    csharp2cuda_temp_5 = __dadd_rn(__dsub_rn(sum, next), value);
                }
                else
                {
#line 97 "VectorModule.cs"
                    csharp2cuda_temp_5 = __dadd_rn(__dsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_3) = __dadd_rn(csharp2cuda_temp_4, csharp2cuda_temp_5));
#line 100 "VectorModule.cs"
#line 100 "VectorModule.cs"
                double* csharp2cuda_temp_6 = &(sum);
                (*(csharp2cuda_temp_6) = next);
            }
#line 93 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 102 "VectorModule.cs"
    return __dadd_rn(sum, correction);
}

#line 68 "VectorModule.cs"
__device__ double mathblocks_compensated_sum(const double* values, int count)
#line 70 "VectorModule.cs"
{
#line 71 "VectorModule.cs"
    double sum = 0.0;
#line 72 "VectorModule.cs"
    double correction = 0.0;
#line 73 "VectorModule.cs"
    {
#line 73 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 74 "VectorModule.cs"
            {
#line 75 "VectorModule.cs"
                double value = (values)[index];
#line 76 "VectorModule.cs"
                double next = __dadd_rn(sum, value);
#line 77 "VectorModule.cs"
#line 77 "VectorModule.cs"
                double* csharp2cuda_temp_1 = &(correction);
#line 77 "VectorModule.cs"
                double csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 77 "VectorModule.cs"
                double csharp2cuda_temp_3;
#line 77 "VectorModule.cs"
                if (((fabs(sum)) >= (fabs(value))))
                {
#line 77 "VectorModule.cs"
                    csharp2cuda_temp_3 = __dadd_rn(__dsub_rn(sum, next), value);
                }
                else
                {
#line 77 "VectorModule.cs"
                    csharp2cuda_temp_3 = __dadd_rn(__dsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_1) = __dadd_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 80 "VectorModule.cs"
#line 80 "VectorModule.cs"
                double* csharp2cuda_temp_4 = &(sum);
                (*(csharp2cuda_temp_4) = next);
            }
#line 73 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 82 "VectorModule.cs"
    return __dadd_rn(sum, correction);
}

#line 147 "VectorModule.cs"
__device__ void mathblocks_copy_and_sort(
    const MathBlockSlot* input,
    double* scratch)
#line 151 "VectorModule.cs"
{
#line 152 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_0 = (input)->data_pointer;
#line 152 "VectorModule.cs"
    const double* source = ((double*)(csharp2cuda_temp_0));
#line 153 "VectorModule.cs"
    {
#line 153 "VectorModule.cs"
        int index = 0;
        while (true)
        {
#line 153 "VectorModule.cs"
            int csharp2cuda_temp_2 = (input)->count;
            if (!(((index) < (csharp2cuda_temp_2))))
                break;
#line 154 "VectorModule.cs"
            {
#line 155 "VectorModule.cs"
                double value = (source)[index];
#line 156 "VectorModule.cs"
                int position = index;
#line 157 "VectorModule.cs"
                while (true)
                {
#line 157 "VectorModule.cs"
                    bool csharp2cuda_temp_3;
#line 157 "VectorModule.cs"
                    if (((position) > (0)))
                    {
#line 157 "VectorModule.cs"
                        double csharp2cuda_temp_4 = (scratch)[csharp2cuda_i32_sub(position, 1)];
#line 157 "VectorModule.cs"
                        csharp2cuda_temp_3 = ((csharp2cuda_temp_4) > (value));
                    }
                    else
                    {
#line 157 "VectorModule.cs"
                        csharp2cuda_temp_3 = false;
                    }
                    if (!(csharp2cuda_temp_3))
                        break;
#line 158 "VectorModule.cs"
                    {
#line 159 "VectorModule.cs"
#line 159 "VectorModule.cs"
                        double* csharp2cuda_temp_5 = &((scratch)[position]);
#line 159 "VectorModule.cs"
                        double csharp2cuda_temp_6 = (scratch)[csharp2cuda_i32_sub(position, 1)];
                        (*(csharp2cuda_temp_5) = csharp2cuda_temp_6);
#line 160 "VectorModule.cs"
#line 160 "VectorModule.cs"
                        int* csharp2cuda_temp_7 = &(position);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_7));
                    }
                }
#line 162 "VectorModule.cs"
#line 162 "VectorModule.cs"
                double* csharp2cuda_temp_8 = &((scratch)[position]);
                (*(csharp2cuda_temp_8) = value);
            }
#line 153 "VectorModule.cs"
            int* csharp2cuda_temp_1 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
}

#line 47 "VectorModule.cs"
__device__ double mathblocks_maximum(double first, double second)
#line 49 "VectorModule.cs"
{
#line 50 "VectorModule.cs"
    if (((first) > (second)))
    {
#line 51 "VectorModule.cs"
        return first;
    }
#line 52 "VectorModule.cs"
    if (((second) > (first)))
    {
#line 53 "VectorModule.cs"
        return second;
    }
#line 54 "VectorModule.cs"
    if (((first) == (0.0)))
    {
#line 55 "VectorModule.cs"
#line 55 "VectorModule.cs"
        double csharp2cuda_temp_0;
#line 55 "VectorModule.cs"
        if (signbit(first))
        {
#line 55 "VectorModule.cs"
            csharp2cuda_temp_0 = second;
        }
        else
        {
#line 55 "VectorModule.cs"
            csharp2cuda_temp_0 = first;
        }
        return csharp2cuda_temp_0;
    }
#line 56 "VectorModule.cs"
    return first;
}

#line 35 "VectorModule.cs"
__device__ double mathblocks_minimum(double first, double second)
#line 37 "VectorModule.cs"
{
#line 38 "VectorModule.cs"
    if (((first) < (second)))
    {
#line 39 "VectorModule.cs"
        return first;
    }
#line 40 "VectorModule.cs"
    if (((second) < (first)))
    {
#line 41 "VectorModule.cs"
        return second;
    }
#line 42 "VectorModule.cs"
    if (((first) == (0.0)))
    {
#line 43 "VectorModule.cs"
#line 43 "VectorModule.cs"
        double csharp2cuda_temp_0;
#line 43 "VectorModule.cs"
        if (signbit(first))
        {
#line 43 "VectorModule.cs"
            csharp2cuda_temp_0 = first;
        }
        else
        {
#line 43 "VectorModule.cs"
            csharp2cuda_temp_0 = second;
        }
        return csharp2cuda_temp_0;
    }
#line 44 "VectorModule.cs"
    return first;
}

#line 59 "VectorModule.cs"
__device__ bool mathblocks_nonnegative_integer(double value, int* result)
#line 61 "VectorModule.cs"
{
#line 62 "VectorModule.cs"
#line 62 "VectorModule.cs"
    bool csharp2cuda_temp_0;
#line 62 "VectorModule.cs"
    if (!(((value) < (0.0))))
    {
#line 62 "VectorModule.cs"
        csharp2cuda_temp_0 = ((value) > (2147483647.0));
    }
    else
    {
#line 62 "VectorModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 62 "VectorModule.cs"
    bool csharp2cuda_temp_1;
#line 62 "VectorModule.cs"
    if (!(csharp2cuda_temp_0))
    {
#line 62 "VectorModule.cs"
        csharp2cuda_temp_1 = ((value) != (trunc(value)));
    }
    else
    {
#line 62 "VectorModule.cs"
        csharp2cuda_temp_1 = true;
    }
    if (csharp2cuda_temp_1)
    {
#line 63 "VectorModule.cs"
        return false;
    }
#line 64 "VectorModule.cs"
#line 64 "VectorModule.cs"
    int* csharp2cuda_temp_2 = result;
    (*(csharp2cuda_temp_2) = csharp2cuda_f64_to_i32(value));
#line 65 "VectorModule.cs"
    return true;
}

#line 166 "VectorModule.cs"
__device__ double mathblocks_quantile(
    const MathBlockSlot* input,
    MathBlockSlot* output,
    double probability)
#line 171 "VectorModule.cs"
{
#line 173 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_0 = (output)->scratch_pointer;
#line 173 "VectorModule.cs"
    double* scratch = ((double*)(csharp2cuda_temp_0));
#line 174 "VectorModule.cs"
    mathblocks_copy_and_sort(input, scratch);
#line 175 "VectorModule.cs"
#line 175 "VectorModule.cs"
    int csharp2cuda_temp_1 = (input)->count;
    if (((csharp2cuda_temp_1) == (1)))
    {
#line 176 "VectorModule.cs"
        return (scratch)[0];
    }
#line 177 "VectorModule.cs"
    int csharp2cuda_temp_2 = (input)->count;
#line 177 "VectorModule.cs"
    double position = __dmul_rn(probability, ((double)(csharp2cuda_i32_sub(csharp2cuda_temp_2, 1))));
#line 178 "VectorModule.cs"
    int lower = csharp2cuda_f64_to_i32(floor(position));
#line 179 "VectorModule.cs"
    int upper = csharp2cuda_f64_to_i32(ceil(position));
#line 180 "VectorModule.cs"
    double weight = __dsub_rn(position, ((double)(lower)));
#line 181 "VectorModule.cs"
#line 181 "VectorModule.cs"
    double csharp2cuda_temp_3 = (scratch)[lower];
#line 181 "VectorModule.cs"
    double csharp2cuda_temp_4 = (scratch)[upper];
    return __dadd_rn(__dmul_rn(csharp2cuda_temp_3, __dsub_rn(1.0, weight)), __dmul_rn(csharp2cuda_temp_4, weight));
}

#line 124 "VectorModule.cs"
__device__ bool mathblocks_result_fits(MathBlockSlot* output, long long count)
#line 126 "VectorModule.cs"
{
#line 127 "VectorModule.cs"
#line 127 "VectorModule.cs"
    bool csharp2cuda_temp_0;
#line 127 "VectorModule.cs"
    if (((count) >= (((long long)(0)))))
    {
#line 127 "VectorModule.cs"
        int csharp2cuda_temp_1 = (output)->capacity;
#line 127 "VectorModule.cs"
        csharp2cuda_temp_0 = ((count) <= (((long long)(csharp2cuda_temp_1))));
    }
    else
    {
#line 127 "VectorModule.cs"
        csharp2cuda_temp_0 = false;
    }
    return csharp2cuda_temp_0;
}

#line 132 "VectorModule.cs"
__device__ bool mathblocks_set_vector_shape(MathBlockSlot* output, int count)
#line 134 "VectorModule.cs"
{
#line 135 "VectorModule.cs"
    bool fits = mathblocks_result_fits(output, ((long long)(count)));
#line 136 "VectorModule.cs"
    if (((threadIdx.x) == (0)))
#line 137 "VectorModule.cs"
    {
#line 138 "VectorModule.cs"
#line 138 "VectorModule.cs"
        int* csharp2cuda_temp_0 = &((output)->rows);
        (*(csharp2cuda_temp_0) = count);
#line 139 "VectorModule.cs"
#line 139 "VectorModule.cs"
        int* csharp2cuda_temp_1 = &((output)->columns);
        (*(csharp2cuda_temp_1) = 0);
#line 140 "VectorModule.cs"
#line 140 "VectorModule.cs"
        int* csharp2cuda_temp_2 = &((output)->count);
        (*(csharp2cuda_temp_2) = count);
#line 141 "VectorModule.cs"
        if ((!(fits)))
        {
#line 142 "VectorModule.cs"
#line 142 "VectorModule.cs"
            int* csharp2cuda_temp_3 = &((output)->valid);
            (*(csharp2cuda_temp_3) = 0);
        }
    }
#line 144 "VectorModule.cs"
    return fits;
}

#line 184 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 190 "VectorModule.cs"
{
#line 191 "VectorModule.cs"
    int thread = threadIdx.x;
#line 192 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 192 "VectorModule.cs"
    if (((input_count) > (0)))
    {
#line 192 "VectorModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 192 "VectorModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 192 "VectorModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 193 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 193 "VectorModule.cs"
    if (((input_count) > (1)))
    {
#line 193 "VectorModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 193 "VectorModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 193 "VectorModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 194 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 194 "VectorModule.cs"
    if (((input_count) > (2)))
    {
#line 194 "VectorModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 194 "VectorModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 194 "VectorModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 196 "VectorModule.cs"
    if (((thread) == (0)))
#line 197 "VectorModule.cs"
    {
#line 198 "VectorModule.cs"
#line 198 "VectorModule.cs"
        double* csharp2cuda_temp_3 = &((output)->scalar_value);
        (*(csharp2cuda_temp_3) = 0.0);
#line 199 "VectorModule.cs"
#line 199 "VectorModule.cs"
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
        (*(csharp2cuda_temp_4) = 0);
#line 200 "VectorModule.cs"
#line 200 "VectorModule.cs"
        int* csharp2cuda_temp_5 = &((output)->rows);
        (*(csharp2cuda_temp_5) = 0);
#line 201 "VectorModule.cs"
#line 201 "VectorModule.cs"
        int* csharp2cuda_temp_6 = &((output)->columns);
        (*(csharp2cuda_temp_6) = 0);
#line 202 "VectorModule.cs"
#line 202 "VectorModule.cs"
        int* csharp2cuda_temp_7 = &((output)->count);
        (*(csharp2cuda_temp_7) = 0);
#line 203 "VectorModule.cs"
#line 203 "VectorModule.cs"
        int* csharp2cuda_temp_8 = &((output)->valid);
#line 203 "VectorModule.cs"
        bool csharp2cuda_temp_9;
#line 203 "VectorModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 203 "VectorModule.cs"
            csharp2cuda_temp_9 = (first)->valid;
        }
        else
        {
#line 203 "VectorModule.cs"
            csharp2cuda_temp_9 = true;
        }
        (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
#line 204 "VectorModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 205 "VectorModule.cs"
#line 205 "VectorModule.cs"
            int* csharp2cuda_temp_10 = &((output)->valid);
#line 205 "VectorModule.cs"
            bool csharp2cuda_temp_11 = (output)->valid;
#line 205 "VectorModule.cs"
            bool csharp2cuda_temp_12;
#line 205 "VectorModule.cs"
            if (csharp2cuda_temp_11)
            {
#line 205 "VectorModule.cs"
                csharp2cuda_temp_12 = (second)->valid;
            }
            else
            {
#line 205 "VectorModule.cs"
                csharp2cuda_temp_12 = false;
            }
            (*(csharp2cuda_temp_10) = csharp2cuda_temp_12);
        }
#line 206 "VectorModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 207 "VectorModule.cs"
#line 207 "VectorModule.cs"
            int* csharp2cuda_temp_13 = &((output)->valid);
#line 207 "VectorModule.cs"
            bool csharp2cuda_temp_14 = (output)->valid;
#line 207 "VectorModule.cs"
            bool csharp2cuda_temp_15;
#line 207 "VectorModule.cs"
            if (csharp2cuda_temp_14)
            {
#line 207 "VectorModule.cs"
                csharp2cuda_temp_15 = (third)->valid;
            }
            else
            {
#line 207 "VectorModule.cs"
                csharp2cuda_temp_15 = false;
            }
            (*(csharp2cuda_temp_13) = csharp2cuda_temp_15);
        }
    }
#line 209 "VectorModule.cs"
    __syncthreads();
#line 210 "VectorModule.cs"
#line 210 "VectorModule.cs"
    bool csharp2cuda_temp_16 = (output)->valid;
    if ((!(csharp2cuda_temp_16)))
    {
#line 211 "VectorModule.cs"
        return;
    }
#line 213 "VectorModule.cs"
    double* csharp2cuda_temp_17;
#line 213 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 213 "VectorModule.cs"
        csharp2cuda_temp_17 = ((double*)(nullptr));
    }
    else
    {
#line 213 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_18 = (first)->data_pointer;
#line 213 "VectorModule.cs"
        csharp2cuda_temp_17 = ((double*)(csharp2cuda_temp_18));
    }
#line 213 "VectorModule.cs"
    const double* a = csharp2cuda_temp_17;
#line 214 "VectorModule.cs"
    double* csharp2cuda_temp_19;
#line 214 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 214 "VectorModule.cs"
        csharp2cuda_temp_19 = ((double*)(nullptr));
    }
    else
    {
#line 214 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_20 = (second)->data_pointer;
#line 214 "VectorModule.cs"
        csharp2cuda_temp_19 = ((double*)(csharp2cuda_temp_20));
    }
#line 214 "VectorModule.cs"
    const double* b = csharp2cuda_temp_19;
#line 215 "VectorModule.cs"
    double* csharp2cuda_temp_21;
#line 215 "VectorModule.cs"
    if (((((void*)(third))) == (((void*)(nullptr)))))
    {
#line 215 "VectorModule.cs"
        csharp2cuda_temp_21 = ((double*)(nullptr));
    }
    else
    {
#line 215 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_22 = (third)->data_pointer;
#line 215 "VectorModule.cs"
        csharp2cuda_temp_21 = ((double*)(csharp2cuda_temp_22));
    }
#line 215 "VectorModule.cs"
    const double* c = csharp2cuda_temp_21;
#line 216 "VectorModule.cs"
    int* csharp2cuda_temp_23;
#line 216 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 216 "VectorModule.cs"
        csharp2cuda_temp_23 = ((int*)(nullptr));
    }
    else
    {
#line 216 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_24 = (first)->data_pointer;
#line 216 "VectorModule.cs"
        csharp2cuda_temp_23 = ((int*)(csharp2cuda_temp_24));
    }
#line 216 "VectorModule.cs"
    const int* boolean_a = csharp2cuda_temp_23;
#line 217 "VectorModule.cs"
    int* csharp2cuda_temp_25;
#line 217 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 217 "VectorModule.cs"
        csharp2cuda_temp_25 = ((int*)(nullptr));
    }
    else
    {
#line 217 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_26 = (second)->data_pointer;
#line 217 "VectorModule.cs"
        csharp2cuda_temp_25 = ((int*)(csharp2cuda_temp_26));
    }
#line 217 "VectorModule.cs"
    const int* boolean_b = csharp2cuda_temp_25;
#line 218 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_27 = (output)->data_pointer;
#line 218 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_28;
#line 218 "VectorModule.cs"
    if (((csharp2cuda_temp_27) != (((unsigned long long)(0)))))
    {
#line 218 "VectorModule.cs"
        csharp2cuda_temp_28 = (output)->data_pointer;
    }
    else
    {
#line 218 "VectorModule.cs"
        csharp2cuda_temp_28 = (output)->scratch_pointer;
    }
#line 218 "VectorModule.cs"
    double* result = ((double*)(csharp2cuda_temp_28));
#line 221 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_29 = (output)->data_pointer;
#line 221 "VectorModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_29));
#line 223 "VectorModule.cs"
    switch (opcode)
    {
#line 225 "VectorModule.cs"
        case 0:
#line 226 "VectorModule.cs"
#line 226 "VectorModule.cs"
            int csharp2cuda_temp_30 = (first)->count;
#line 226 "VectorModule.cs"
            bool csharp2cuda_temp_31 = mathblocks_set_vector_shape(output, csharp2cuda_temp_30);
            if ((!(csharp2cuda_temp_31)))
            {
#line 227 "VectorModule.cs"
                break;
            }
#line 228 "VectorModule.cs"
            __syncthreads();
#line 229 "VectorModule.cs"
            {
#line 229 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 229 "VectorModule.cs"
                    bool csharp2cuda_temp_34 = (output)->valid;
#line 229 "VectorModule.cs"
                    bool csharp2cuda_temp_35;
#line 229 "VectorModule.cs"
                    if (csharp2cuda_temp_34)
                    {
#line 229 "VectorModule.cs"
                        int csharp2cuda_temp_36 = (first)->count;
#line 229 "VectorModule.cs"
                        csharp2cuda_temp_35 = ((index) < (csharp2cuda_temp_36));
                    }
                    else
                    {
#line 229 "VectorModule.cs"
                        csharp2cuda_temp_35 = false;
                    }
                    if (!(csharp2cuda_temp_35))
                        break;
#line 230 "VectorModule.cs"
#line 230 "VectorModule.cs"
                    double* csharp2cuda_temp_37 = &((result)[index]);
#line 230 "VectorModule.cs"
                    double csharp2cuda_temp_38 = (a)[index];
                    (*(csharp2cuda_temp_37) = fabs(csharp2cuda_temp_38));
#line 229 "VectorModule.cs"
                    int* csharp2cuda_temp_32 = &(index);
#line 229 "VectorModule.cs"
                    int csharp2cuda_temp_33 = *(csharp2cuda_temp_32);
                    (*(csharp2cuda_temp_32) = csharp2cuda_i32_add(csharp2cuda_temp_33, blockDim.x));
                }
            }
#line 231 "VectorModule.cs"
            break;
#line 232 "VectorModule.cs"
        case 1:
#line 233 "VectorModule.cs"
#line 233 "VectorModule.cs"
            int csharp2cuda_temp_39 = (first)->count;
#line 233 "VectorModule.cs"
            bool csharp2cuda_temp_40 = mathblocks_set_vector_shape(output, csharp2cuda_temp_39);
            if ((!(csharp2cuda_temp_40)))
            {
#line 234 "VectorModule.cs"
                break;
            }
#line 235 "VectorModule.cs"
            __syncthreads();
#line 236 "VectorModule.cs"
            {
#line 236 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 236 "VectorModule.cs"
                    bool csharp2cuda_temp_43 = (output)->valid;
#line 236 "VectorModule.cs"
                    bool csharp2cuda_temp_44;
#line 236 "VectorModule.cs"
                    if (csharp2cuda_temp_43)
                    {
#line 236 "VectorModule.cs"
                        int csharp2cuda_temp_45 = (first)->count;
#line 236 "VectorModule.cs"
                        csharp2cuda_temp_44 = ((index) < (csharp2cuda_temp_45));
                    }
                    else
                    {
#line 236 "VectorModule.cs"
                        csharp2cuda_temp_44 = false;
                    }
                    if (!(csharp2cuda_temp_44))
                        break;
#line 237 "VectorModule.cs"
                    {
#line 238 "VectorModule.cs"
#line 238 "VectorModule.cs"
                        double* csharp2cuda_temp_46 = &((result)[index]);
#line 238 "VectorModule.cs"
                        double csharp2cuda_temp_47 = (a)[index];
#line 238 "VectorModule.cs"
                        double csharp2cuda_temp_48 = (second)->scalar_value;
                        (*(csharp2cuda_temp_46) = __dadd_rn(csharp2cuda_temp_47, csharp2cuda_temp_48));
#line 239 "VectorModule.cs"
#line 239 "VectorModule.cs"
                        double csharp2cuda_temp_49 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_49))))
                        {
#line 239 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 236 "VectorModule.cs"
                    int* csharp2cuda_temp_41 = &(index);
#line 236 "VectorModule.cs"
                    int csharp2cuda_temp_42 = *(csharp2cuda_temp_41);
                    (*(csharp2cuda_temp_41) = csharp2cuda_i32_add(csharp2cuda_temp_42, blockDim.x));
                }
            }
#line 241 "VectorModule.cs"
            break;
#line 242 "VectorModule.cs"
        case 2:
        case 9:
        case 26:
        case 47:
#line 246 "VectorModule.cs"
#line 246 "VectorModule.cs"
            int csharp2cuda_temp_50 = (first)->count;
#line 246 "VectorModule.cs"
            bool csharp2cuda_temp_51 = mathblocks_set_vector_shape(output, csharp2cuda_temp_50);
            if ((!(csharp2cuda_temp_51)))
            {
#line 247 "VectorModule.cs"
                break;
            }
#line 248 "VectorModule.cs"
            if (((thread) == (0)))
#line 249 "VectorModule.cs"
            {
#line 250 "VectorModule.cs"
#line 250 "VectorModule.cs"
                int csharp2cuda_temp_52 = (first)->count;
#line 250 "VectorModule.cs"
                int csharp2cuda_temp_53 = (second)->count;
                if (((csharp2cuda_temp_52) != (csharp2cuda_temp_53)))
                {
#line 250 "VectorModule.cs"
#line 250 "VectorModule.cs"
                    int* csharp2cuda_temp_54 = &((output)->valid);
                    (*(csharp2cuda_temp_54) = 0);
                }
            }
#line 252 "VectorModule.cs"
            __syncthreads();
#line 253 "VectorModule.cs"
            {
#line 253 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 253 "VectorModule.cs"
                    bool csharp2cuda_temp_57 = (output)->valid;
#line 253 "VectorModule.cs"
                    bool csharp2cuda_temp_58;
#line 253 "VectorModule.cs"
                    if (csharp2cuda_temp_57)
                    {
#line 253 "VectorModule.cs"
                        int csharp2cuda_temp_59 = (first)->count;
#line 253 "VectorModule.cs"
                        csharp2cuda_temp_58 = ((index) < (csharp2cuda_temp_59));
                    }
                    else
                    {
#line 253 "VectorModule.cs"
                        csharp2cuda_temp_58 = false;
                    }
                    if (!(csharp2cuda_temp_58))
                        break;
#line 254 "VectorModule.cs"
                    {
#line 255 "VectorModule.cs"
                        double csharp2cuda_temp_60;
#line 255 "VectorModule.cs"
                        if (((opcode) == (2)))
                        {
#line 255 "VectorModule.cs"
                            double csharp2cuda_temp_61 = (a)[index];
#line 255 "VectorModule.cs"
                            double csharp2cuda_temp_62 = (b)[index];
#line 255 "VectorModule.cs"
                            csharp2cuda_temp_60 = __dadd_rn(csharp2cuda_temp_61, csharp2cuda_temp_62);
                        }
                        else
                        {
#line 256 "VectorModule.cs"
                            double csharp2cuda_temp_63;
#line 256 "VectorModule.cs"
                            if (((opcode) == (9)))
                            {
#line 256 "VectorModule.cs"
                                double csharp2cuda_temp_64 = (a)[index];
#line 256 "VectorModule.cs"
                                double csharp2cuda_temp_65 = (b)[index];
#line 256 "VectorModule.cs"
                                csharp2cuda_temp_63 = __ddiv_rn(csharp2cuda_temp_64, csharp2cuda_temp_65);
                            }
                            else
                            {
#line 257 "VectorModule.cs"
                                double csharp2cuda_temp_66;
#line 257 "VectorModule.cs"
                                if (((opcode) == (26)))
                                {
#line 257 "VectorModule.cs"
                                    double csharp2cuda_temp_67 = (a)[index];
#line 257 "VectorModule.cs"
                                    double csharp2cuda_temp_68 = (b)[index];
#line 257 "VectorModule.cs"
                                    csharp2cuda_temp_66 = __dmul_rn(csharp2cuda_temp_67, csharp2cuda_temp_68);
                                }
                                else
                                {
#line 258 "VectorModule.cs"
                                    double csharp2cuda_temp_69 = (a)[index];
#line 258 "VectorModule.cs"
                                    double csharp2cuda_temp_70 = (b)[index];
#line 257 "VectorModule.cs"
                                    csharp2cuda_temp_66 = __dsub_rn(csharp2cuda_temp_69, csharp2cuda_temp_70);
                                }
#line 256 "VectorModule.cs"
                                csharp2cuda_temp_63 = csharp2cuda_temp_66;
                            }
#line 255 "VectorModule.cs"
                            csharp2cuda_temp_60 = csharp2cuda_temp_63;
                        }
#line 255 "VectorModule.cs"
                        double value = csharp2cuda_temp_60;
#line 259 "VectorModule.cs"
#line 259 "VectorModule.cs"
                        double* csharp2cuda_temp_71 = &((result)[index]);
                        (*(csharp2cuda_temp_71) = value);
#line 260 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 260 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 253 "VectorModule.cs"
                    int* csharp2cuda_temp_55 = &(index);
#line 253 "VectorModule.cs"
                    int csharp2cuda_temp_56 = *(csharp2cuda_temp_55);
                    (*(csharp2cuda_temp_55) = csharp2cuda_i32_add(csharp2cuda_temp_56, blockDim.x));
                }
            }
#line 262 "VectorModule.cs"
            break;
#line 263 "VectorModule.cs"
        case 3:
#line 264 "VectorModule.cs"
#line 264 "VectorModule.cs"
            int csharp2cuda_temp_72 = (first)->count;
#line 264 "VectorModule.cs"
            bool csharp2cuda_temp_73 = mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_72, 1));
            if ((!(csharp2cuda_temp_73)))
            {
#line 265 "VectorModule.cs"
                break;
            }
#line 266 "VectorModule.cs"
            __syncthreads();
#line 267 "VectorModule.cs"
            {
#line 267 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 267 "VectorModule.cs"
                    bool csharp2cuda_temp_76 = (output)->valid;
#line 267 "VectorModule.cs"
                    bool csharp2cuda_temp_77;
#line 267 "VectorModule.cs"
                    if (csharp2cuda_temp_76)
                    {
#line 267 "VectorModule.cs"
                        int csharp2cuda_temp_78 = (first)->count;
#line 267 "VectorModule.cs"
                        csharp2cuda_temp_77 = ((index) < (csharp2cuda_temp_78));
                    }
                    else
                    {
#line 267 "VectorModule.cs"
                        csharp2cuda_temp_77 = false;
                    }
                    if (!(csharp2cuda_temp_77))
                        break;
#line 268 "VectorModule.cs"
#line 268 "VectorModule.cs"
                    double* csharp2cuda_temp_79 = &((result)[index]);
#line 268 "VectorModule.cs"
                    double csharp2cuda_temp_80 = (a)[index];
                    (*(csharp2cuda_temp_79) = csharp2cuda_temp_80);
#line 267 "VectorModule.cs"
                    int* csharp2cuda_temp_74 = &(index);
#line 267 "VectorModule.cs"
                    int csharp2cuda_temp_75 = *(csharp2cuda_temp_74);
                    (*(csharp2cuda_temp_74) = csharp2cuda_i32_add(csharp2cuda_temp_75, blockDim.x));
                }
            }
#line 269 "VectorModule.cs"
#line 269 "VectorModule.cs"
            bool csharp2cuda_temp_81;
#line 269 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 269 "VectorModule.cs"
                csharp2cuda_temp_81 = (output)->valid;
            }
            else
            {
#line 269 "VectorModule.cs"
                csharp2cuda_temp_81 = false;
            }
            if (csharp2cuda_temp_81)
            {
#line 269 "VectorModule.cs"
#line 269 "VectorModule.cs"
                int csharp2cuda_temp_82 = (first)->count;
#line 269 "VectorModule.cs"
                double* csharp2cuda_temp_83 = &((result)[csharp2cuda_temp_82]);
#line 269 "VectorModule.cs"
                double csharp2cuda_temp_84 = (second)->scalar_value;
                (*(csharp2cuda_temp_83) = csharp2cuda_temp_84);
            }
#line 270 "VectorModule.cs"
            break;
#line 271 "VectorModule.cs"
        case 4:
        case 5:
#line 273 "VectorModule.cs"
            if (((thread) == (0)))
#line 274 "VectorModule.cs"
            {
#line 275 "VectorModule.cs"
#line 275 "VectorModule.cs"
                int csharp2cuda_temp_85 = (first)->count;
                if (((csharp2cuda_temp_85) <= (0)))
#line 276 "VectorModule.cs"
                {
#line 277 "VectorModule.cs"
#line 277 "VectorModule.cs"
                    int* csharp2cuda_temp_86 = &((output)->valid);
                    (*(csharp2cuda_temp_86) = 0);
#line 278 "VectorModule.cs"
                    break;
                }
#line 280 "VectorModule.cs"
                int selected = 0;
#line 281 "VectorModule.cs"
                {
#line 281 "VectorModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 281 "VectorModule.cs"
                        int csharp2cuda_temp_88 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_88))))
                            break;
#line 282 "VectorModule.cs"
#line 282 "VectorModule.cs"
                        bool csharp2cuda_temp_89;
#line 282 "VectorModule.cs"
                        if (((opcode) == (4)))
                        {
#line 282 "VectorModule.cs"
                            double csharp2cuda_temp_90 = (a)[index];
#line 282 "VectorModule.cs"
                            double csharp2cuda_temp_91 = (a)[selected];
#line 282 "VectorModule.cs"
                            csharp2cuda_temp_89 = ((csharp2cuda_temp_90) > (csharp2cuda_temp_91));
                        }
                        else
                        {
#line 282 "VectorModule.cs"
                            double csharp2cuda_temp_92 = (a)[index];
#line 282 "VectorModule.cs"
                            double csharp2cuda_temp_93 = (a)[selected];
#line 282 "VectorModule.cs"
                            csharp2cuda_temp_89 = ((csharp2cuda_temp_92) < (csharp2cuda_temp_93));
                        }
                        if (csharp2cuda_temp_89)
                        {
#line 282 "VectorModule.cs"
#line 282 "VectorModule.cs"
                            int* csharp2cuda_temp_94 = &(selected);
                            (*(csharp2cuda_temp_94) = index);
                        }
#line 281 "VectorModule.cs"
                        int* csharp2cuda_temp_87 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_87));
                    }
                }
#line 283 "VectorModule.cs"
#line 283 "VectorModule.cs"
                double* csharp2cuda_temp_95 = &((output)->scalar_value);
                (*(csharp2cuda_temp_95) = ((double)(selected)));
            }
#line 285 "VectorModule.cs"
            break;
#line 286 "VectorModule.cs"
        case 6:
#line 287 "VectorModule.cs"
#line 287 "VectorModule.cs"
            int csharp2cuda_temp_96 = (first)->count;
#line 287 "VectorModule.cs"
            int csharp2cuda_temp_97 = (second)->count;
#line 287 "VectorModule.cs"
            bool csharp2cuda_temp_98 = mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_96, csharp2cuda_temp_97));
            if ((!(csharp2cuda_temp_98)))
            {
#line 288 "VectorModule.cs"
                break;
            }
#line 289 "VectorModule.cs"
            __syncthreads();
#line 290 "VectorModule.cs"
            {
#line 290 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 290 "VectorModule.cs"
                    bool csharp2cuda_temp_101 = (output)->valid;
#line 290 "VectorModule.cs"
                    bool csharp2cuda_temp_102;
#line 290 "VectorModule.cs"
                    if (csharp2cuda_temp_101)
                    {
#line 290 "VectorModule.cs"
                        int csharp2cuda_temp_103 = (first)->count;
#line 290 "VectorModule.cs"
                        csharp2cuda_temp_102 = ((index) < (csharp2cuda_temp_103));
                    }
                    else
                    {
#line 290 "VectorModule.cs"
                        csharp2cuda_temp_102 = false;
                    }
                    if (!(csharp2cuda_temp_102))
                        break;
#line 291 "VectorModule.cs"
#line 291 "VectorModule.cs"
                    double* csharp2cuda_temp_104 = &((result)[index]);
#line 291 "VectorModule.cs"
                    double csharp2cuda_temp_105 = (a)[index];
                    (*(csharp2cuda_temp_104) = csharp2cuda_temp_105);
#line 290 "VectorModule.cs"
                    int* csharp2cuda_temp_99 = &(index);
#line 290 "VectorModule.cs"
                    int csharp2cuda_temp_100 = *(csharp2cuda_temp_99);
                    (*(csharp2cuda_temp_99) = csharp2cuda_i32_add(csharp2cuda_temp_100, blockDim.x));
                }
            }
#line 292 "VectorModule.cs"
            {
#line 292 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 292 "VectorModule.cs"
                    bool csharp2cuda_temp_108 = (output)->valid;
#line 292 "VectorModule.cs"
                    bool csharp2cuda_temp_109;
#line 292 "VectorModule.cs"
                    if (csharp2cuda_temp_108)
                    {
#line 292 "VectorModule.cs"
                        int csharp2cuda_temp_110 = (second)->count;
#line 292 "VectorModule.cs"
                        csharp2cuda_temp_109 = ((index) < (csharp2cuda_temp_110));
                    }
                    else
                    {
#line 292 "VectorModule.cs"
                        csharp2cuda_temp_109 = false;
                    }
                    if (!(csharp2cuda_temp_109))
                        break;
#line 293 "VectorModule.cs"
#line 293 "VectorModule.cs"
                    int csharp2cuda_temp_111 = (first)->count;
#line 293 "VectorModule.cs"
                    double* csharp2cuda_temp_112 = &((result)[csharp2cuda_i32_add(csharp2cuda_temp_111, index)]);
#line 293 "VectorModule.cs"
                    double csharp2cuda_temp_113 = (b)[index];
                    (*(csharp2cuda_temp_112) = csharp2cuda_temp_113);
#line 292 "VectorModule.cs"
                    int* csharp2cuda_temp_106 = &(index);
#line 292 "VectorModule.cs"
                    int csharp2cuda_temp_107 = *(csharp2cuda_temp_106);
                    (*(csharp2cuda_temp_106) = csharp2cuda_i32_add(csharp2cuda_temp_107, blockDim.x));
                }
            }
#line 294 "VectorModule.cs"
            break;
#line 295 "VectorModule.cs"
        case 7:
#line 296 "VectorModule.cs"
#line 296 "VectorModule.cs"
            int csharp2cuda_temp_114 = (first)->count;
#line 296 "VectorModule.cs"
            bool csharp2cuda_temp_115 = mathblocks_set_vector_shape(output, csharp2cuda_temp_114);
            if ((!(csharp2cuda_temp_115)))
            {
#line 297 "VectorModule.cs"
                break;
            }
#line 298 "VectorModule.cs"
            if (((thread) == (0)))
#line 299 "VectorModule.cs"
            {
#line 300 "VectorModule.cs"
                double product = 1.0;
#line 301 "VectorModule.cs"
                {
#line 301 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 301 "VectorModule.cs"
                        bool csharp2cuda_temp_117 = (output)->valid;
#line 301 "VectorModule.cs"
                        bool csharp2cuda_temp_118;
#line 301 "VectorModule.cs"
                        if (csharp2cuda_temp_117)
                        {
#line 301 "VectorModule.cs"
                            int csharp2cuda_temp_119 = (first)->count;
#line 301 "VectorModule.cs"
                            csharp2cuda_temp_118 = ((index) < (csharp2cuda_temp_119));
                        }
                        else
                        {
#line 301 "VectorModule.cs"
                            csharp2cuda_temp_118 = false;
                        }
                        if (!(csharp2cuda_temp_118))
                            break;
#line 302 "VectorModule.cs"
                        {
#line 303 "VectorModule.cs"
#line 303 "VectorModule.cs"
                            double* csharp2cuda_temp_120 = &(product);
#line 303 "VectorModule.cs"
                            double csharp2cuda_temp_121 = *(csharp2cuda_temp_120);
#line 303 "VectorModule.cs"
                            double csharp2cuda_temp_122 = (a)[index];
                            (*(csharp2cuda_temp_120) = __dmul_rn(csharp2cuda_temp_121, csharp2cuda_temp_122));
#line 304 "VectorModule.cs"
#line 304 "VectorModule.cs"
                            double* csharp2cuda_temp_123 = &((result)[index]);
                            (*(csharp2cuda_temp_123) = product);
#line 305 "VectorModule.cs"
                            if ((!(isfinite(product))))
                            {
#line 305 "VectorModule.cs"
#line 305 "VectorModule.cs"
                                int* csharp2cuda_temp_124 = &((output)->valid);
                                (*(csharp2cuda_temp_124) = 0);
                            }
                        }
#line 301 "VectorModule.cs"
                        int* csharp2cuda_temp_116 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_116));
                    }
                }
            }
#line 308 "VectorModule.cs"
            break;
#line 309 "VectorModule.cs"
        case 8:
#line 310 "VectorModule.cs"
#line 310 "VectorModule.cs"
            int csharp2cuda_temp_125 = (first)->count;
#line 310 "VectorModule.cs"
            bool csharp2cuda_temp_126 = mathblocks_set_vector_shape(output, csharp2cuda_temp_125);
            if ((!(csharp2cuda_temp_126)))
            {
#line 311 "VectorModule.cs"
                break;
            }
#line 312 "VectorModule.cs"
            if (((thread) == (0)))
#line 313 "VectorModule.cs"
            {
#line 314 "VectorModule.cs"
                double sum = 0.0;
#line 315 "VectorModule.cs"
                {
#line 315 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 315 "VectorModule.cs"
                        bool csharp2cuda_temp_128 = (output)->valid;
#line 315 "VectorModule.cs"
                        bool csharp2cuda_temp_129;
#line 315 "VectorModule.cs"
                        if (csharp2cuda_temp_128)
                        {
#line 315 "VectorModule.cs"
                            int csharp2cuda_temp_130 = (first)->count;
#line 315 "VectorModule.cs"
                            csharp2cuda_temp_129 = ((index) < (csharp2cuda_temp_130));
                        }
                        else
                        {
#line 315 "VectorModule.cs"
                            csharp2cuda_temp_129 = false;
                        }
                        if (!(csharp2cuda_temp_129))
                            break;
#line 316 "VectorModule.cs"
                        {
#line 317 "VectorModule.cs"
#line 317 "VectorModule.cs"
                            double* csharp2cuda_temp_131 = &(sum);
#line 317 "VectorModule.cs"
                            double csharp2cuda_temp_132 = *(csharp2cuda_temp_131);
#line 317 "VectorModule.cs"
                            double csharp2cuda_temp_133 = (a)[index];
                            (*(csharp2cuda_temp_131) = __dadd_rn(csharp2cuda_temp_132, csharp2cuda_temp_133));
#line 318 "VectorModule.cs"
#line 318 "VectorModule.cs"
                            double* csharp2cuda_temp_134 = &((result)[index]);
                            (*(csharp2cuda_temp_134) = sum);
#line 319 "VectorModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 319 "VectorModule.cs"
#line 319 "VectorModule.cs"
                                int* csharp2cuda_temp_135 = &((output)->valid);
                                (*(csharp2cuda_temp_135) = 0);
                            }
                        }
#line 315 "VectorModule.cs"
                        int* csharp2cuda_temp_127 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_127));
                    }
                }
            }
#line 322 "VectorModule.cs"
            break;
#line 323 "VectorModule.cs"
        case 10:
#line 324 "VectorModule.cs"
            if (((thread) == (0)))
#line 325 "VectorModule.cs"
            {
#line 326 "VectorModule.cs"
#line 326 "VectorModule.cs"
                int csharp2cuda_temp_136 = (first)->count;
#line 326 "VectorModule.cs"
                int csharp2cuda_temp_137 = (second)->count;
                if (((csharp2cuda_temp_136) != (csharp2cuda_temp_137)))
                {
#line 326 "VectorModule.cs"
#line 326 "VectorModule.cs"
                    int* csharp2cuda_temp_138 = &((output)->valid);
                    (*(csharp2cuda_temp_138) = 0);
                }
                else
#line 328 "VectorModule.cs"
                {
#line 329 "VectorModule.cs"
#line 329 "VectorModule.cs"
                    double* csharp2cuda_temp_139 = &((output)->scalar_value);
#line 329 "VectorModule.cs"
                    int csharp2cuda_temp_140 = (first)->count;
#line 329 "VectorModule.cs"
                    double csharp2cuda_temp_141 = mathblocks_compensated_product_sum(a, b, csharp2cuda_temp_140);
                    (*(csharp2cuda_temp_139) = csharp2cuda_temp_141);
#line 330 "VectorModule.cs"
#line 330 "VectorModule.cs"
                    double csharp2cuda_temp_142 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_142))))
                    {
#line 330 "VectorModule.cs"
#line 330 "VectorModule.cs"
                        int* csharp2cuda_temp_143 = &((output)->valid);
                        (*(csharp2cuda_temp_143) = 0);
                    }
                }
            }
#line 333 "VectorModule.cs"
            break;
#line 334 "VectorModule.cs"
        case 11:
        case 15:
        case 20:
#line 337 "VectorModule.cs"
#line 337 "VectorModule.cs"
            int csharp2cuda_temp_144 = (first)->count;
#line 337 "VectorModule.cs"
            bool csharp2cuda_temp_145 = mathblocks_set_vector_shape(output, csharp2cuda_temp_144);
            if ((!(csharp2cuda_temp_145)))
            {
#line 338 "VectorModule.cs"
                break;
            }
#line 339 "VectorModule.cs"
            if (((thread) == (0)))
#line 340 "VectorModule.cs"
            {
#line 341 "VectorModule.cs"
#line 341 "VectorModule.cs"
                int csharp2cuda_temp_146 = (first)->count;
#line 341 "VectorModule.cs"
                int csharp2cuda_temp_147 = (second)->count;
                if (((csharp2cuda_temp_146) != (csharp2cuda_temp_147)))
                {
#line 341 "VectorModule.cs"
#line 341 "VectorModule.cs"
                    int* csharp2cuda_temp_148 = &((output)->valid);
                    (*(csharp2cuda_temp_148) = 0);
                }
            }
#line 343 "VectorModule.cs"
            __syncthreads();
#line 344 "VectorModule.cs"
            {
#line 344 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 344 "VectorModule.cs"
                    bool csharp2cuda_temp_151 = (output)->valid;
#line 344 "VectorModule.cs"
                    bool csharp2cuda_temp_152;
#line 344 "VectorModule.cs"
                    if (csharp2cuda_temp_151)
                    {
#line 344 "VectorModule.cs"
                        int csharp2cuda_temp_153 = (first)->count;
#line 344 "VectorModule.cs"
                        csharp2cuda_temp_152 = ((index) < (csharp2cuda_temp_153));
                    }
                    else
                    {
#line 344 "VectorModule.cs"
                        csharp2cuda_temp_152 = false;
                    }
                    if (!(csharp2cuda_temp_152))
                        break;
#line 345 "VectorModule.cs"
#line 345 "VectorModule.cs"
                    int* csharp2cuda_temp_154 = &((boolean_result)[index]);
#line 345 "VectorModule.cs"
                    bool csharp2cuda_temp_155;
#line 345 "VectorModule.cs"
                    if (((opcode) == (11)))
                    {
#line 345 "VectorModule.cs"
                        double csharp2cuda_temp_156 = (a)[index];
#line 345 "VectorModule.cs"
                        double csharp2cuda_temp_157 = (b)[index];
#line 345 "VectorModule.cs"
                        csharp2cuda_temp_155 = ((csharp2cuda_temp_156) == (csharp2cuda_temp_157));
                    }
                    else
                    {
#line 346 "VectorModule.cs"
                        bool csharp2cuda_temp_158;
#line 346 "VectorModule.cs"
                        if (((opcode) == (15)))
                        {
#line 346 "VectorModule.cs"
                            double csharp2cuda_temp_159 = (a)[index];
#line 346 "VectorModule.cs"
                            double csharp2cuda_temp_160 = (b)[index];
#line 346 "VectorModule.cs"
                            csharp2cuda_temp_158 = ((csharp2cuda_temp_159) > (csharp2cuda_temp_160));
                        }
                        else
                        {
#line 347 "VectorModule.cs"
                            double csharp2cuda_temp_161 = (a)[index];
#line 347 "VectorModule.cs"
                            double csharp2cuda_temp_162 = (b)[index];
#line 346 "VectorModule.cs"
                            csharp2cuda_temp_158 = ((csharp2cuda_temp_161) < (csharp2cuda_temp_162));
                        }
#line 345 "VectorModule.cs"
                        csharp2cuda_temp_155 = csharp2cuda_temp_158;
                    }
                    (*(csharp2cuda_temp_154) = csharp2cuda_temp_155);
#line 344 "VectorModule.cs"
                    int* csharp2cuda_temp_149 = &(index);
#line 344 "VectorModule.cs"
                    int csharp2cuda_temp_150 = *(csharp2cuda_temp_149);
                    (*(csharp2cuda_temp_149) = csharp2cuda_i32_add(csharp2cuda_temp_150, blockDim.x));
                }
            }
#line 348 "VectorModule.cs"
            break;
#line 349 "VectorModule.cs"
        case 12:
        case 27:
        case 44:
#line 352 "VectorModule.cs"
#line 352 "VectorModule.cs"
            int csharp2cuda_temp_163 = (first)->count;
#line 352 "VectorModule.cs"
            bool csharp2cuda_temp_164 = mathblocks_set_vector_shape(output, csharp2cuda_temp_163);
            if ((!(csharp2cuda_temp_164)))
            {
#line 353 "VectorModule.cs"
                break;
            }
#line 354 "VectorModule.cs"
            __syncthreads();
#line 355 "VectorModule.cs"
            {
#line 355 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 355 "VectorModule.cs"
                    bool csharp2cuda_temp_167 = (output)->valid;
#line 355 "VectorModule.cs"
                    bool csharp2cuda_temp_168;
#line 355 "VectorModule.cs"
                    if (csharp2cuda_temp_167)
                    {
#line 355 "VectorModule.cs"
                        int csharp2cuda_temp_169 = (first)->count;
#line 355 "VectorModule.cs"
                        csharp2cuda_temp_168 = ((index) < (csharp2cuda_temp_169));
                    }
                    else
                    {
#line 355 "VectorModule.cs"
                        csharp2cuda_temp_168 = false;
                    }
                    if (!(csharp2cuda_temp_168))
                        break;
#line 356 "VectorModule.cs"
                    {
#line 357 "VectorModule.cs"
                        double csharp2cuda_temp_170;
#line 357 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 357 "VectorModule.cs"
                            double csharp2cuda_temp_171 = (a)[index];
#line 357 "VectorModule.cs"
                            csharp2cuda_temp_170 = mathblocks_exponential(csharp2cuda_temp_171);
                        }
                        else
                        {
#line 358 "VectorModule.cs"
                            double csharp2cuda_temp_172;
#line 358 "VectorModule.cs"
                            if (((opcode) == (27)))
                            {
#line 358 "VectorModule.cs"
                                double csharp2cuda_temp_173 = (a)[index];
#line 358 "VectorModule.cs"
                                csharp2cuda_temp_172 = mathblocks_natural_logarithm(csharp2cuda_temp_173);
                            }
                            else
                            {
#line 359 "VectorModule.cs"
                                double csharp2cuda_temp_174 = (a)[index];
#line 358 "VectorModule.cs"
                                csharp2cuda_temp_172 = mathblocks_square_root(csharp2cuda_temp_174);
                            }
#line 357 "VectorModule.cs"
                            csharp2cuda_temp_170 = csharp2cuda_temp_172;
                        }
#line 357 "VectorModule.cs"
                        double value = csharp2cuda_temp_170;
#line 360 "VectorModule.cs"
#line 360 "VectorModule.cs"
                        double* csharp2cuda_temp_175 = &((result)[index]);
                        (*(csharp2cuda_temp_175) = value);
#line 361 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 361 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 355 "VectorModule.cs"
                    int* csharp2cuda_temp_165 = &(index);
#line 355 "VectorModule.cs"
                    int csharp2cuda_temp_166 = *(csharp2cuda_temp_165);
                    (*(csharp2cuda_temp_165) = csharp2cuda_i32_add(csharp2cuda_temp_166, blockDim.x));
                }
            }
#line 363 "VectorModule.cs"
            break;
#line 364 "VectorModule.cs"
        case 13:
#line 365 "VectorModule.cs"
#line 365 "VectorModule.cs"
            int csharp2cuda_temp_176 = (second)->count;
#line 365 "VectorModule.cs"
            bool csharp2cuda_temp_177 = mathblocks_set_vector_shape(output, csharp2cuda_temp_176);
            if ((!(csharp2cuda_temp_177)))
            {
#line 366 "VectorModule.cs"
                break;
            }
#line 367 "VectorModule.cs"
            __syncthreads();
#line 368 "VectorModule.cs"
            {
#line 368 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 368 "VectorModule.cs"
                    bool csharp2cuda_temp_180 = (output)->valid;
#line 368 "VectorModule.cs"
                    bool csharp2cuda_temp_181;
#line 368 "VectorModule.cs"
                    if (csharp2cuda_temp_180)
                    {
#line 368 "VectorModule.cs"
                        int csharp2cuda_temp_182 = (second)->count;
#line 368 "VectorModule.cs"
                        csharp2cuda_temp_181 = ((index) < (csharp2cuda_temp_182));
                    }
                    else
                    {
#line 368 "VectorModule.cs"
                        csharp2cuda_temp_181 = false;
                    }
                    if (!(csharp2cuda_temp_181))
                        break;
#line 369 "VectorModule.cs"
                    {
#line 370 "VectorModule.cs"
                        int source_index = 0;
#line 371 "VectorModule.cs"
#line 371 "VectorModule.cs"
                        double csharp2cuda_temp_183 = (b)[index];
#line 371 "VectorModule.cs"
                        int* csharp2cuda_temp_184 = &(source_index);
#line 371 "VectorModule.cs"
                        bool csharp2cuda_temp_185 = mathblocks_nonnegative_integer(csharp2cuda_temp_183, csharp2cuda_temp_184);
#line 371 "VectorModule.cs"
                        bool csharp2cuda_temp_186;
#line 371 "VectorModule.cs"
                        if (!((!(csharp2cuda_temp_185))))
                        {
#line 371 "VectorModule.cs"
                            int csharp2cuda_temp_187 = (first)->count;
#line 371 "VectorModule.cs"
                            csharp2cuda_temp_186 = ((source_index) >= (csharp2cuda_temp_187));
                        }
                        else
                        {
#line 371 "VectorModule.cs"
                            csharp2cuda_temp_186 = true;
                        }
                        if (csharp2cuda_temp_186)
                        {
#line 372 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                        else
                        {
#line 374 "VectorModule.cs"
#line 374 "VectorModule.cs"
                            double* csharp2cuda_temp_188 = &((result)[index]);
#line 374 "VectorModule.cs"
                            double csharp2cuda_temp_189 = (a)[source_index];
                            (*(csharp2cuda_temp_188) = csharp2cuda_temp_189);
                        }
                    }
#line 368 "VectorModule.cs"
                    int* csharp2cuda_temp_178 = &(index);
#line 368 "VectorModule.cs"
                    int csharp2cuda_temp_179 = *(csharp2cuda_temp_178);
                    (*(csharp2cuda_temp_178) = csharp2cuda_i32_add(csharp2cuda_temp_179, blockDim.x));
                }
            }
#line 376 "VectorModule.cs"
            break;
#line 377 "VectorModule.cs"
        case 14:
#line 378 "VectorModule.cs"
            if (((thread) == (0)))
#line 379 "VectorModule.cs"
            {
#line 380 "VectorModule.cs"
#line 380 "VectorModule.cs"
                int csharp2cuda_temp_190 = (first)->count;
#line 380 "VectorModule.cs"
                bool csharp2cuda_temp_191;
#line 380 "VectorModule.cs"
                if (!(((csharp2cuda_temp_190) <= (0))))
                {
#line 380 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_192 = (output)->scratch_pointer;
#line 380 "VectorModule.cs"
                    csharp2cuda_temp_191 = ((csharp2cuda_temp_192) == (((unsigned long long)(0))));
                }
                else
                {
#line 380 "VectorModule.cs"
                    csharp2cuda_temp_191 = true;
                }
                if (csharp2cuda_temp_191)
#line 381 "VectorModule.cs"
                {
#line 382 "VectorModule.cs"
#line 382 "VectorModule.cs"
                    int* csharp2cuda_temp_193 = &((output)->valid);
                    (*(csharp2cuda_temp_193) = 0);
#line 383 "VectorModule.cs"
                    break;
                }
#line 386 "VectorModule.cs"
                unsigned long long csharp2cuda_temp_194 = (output)->scratch_pointer;
#line 386 "VectorModule.cs"
                double* logarithms = ((double*)(csharp2cuda_temp_194));
#line 387 "VectorModule.cs"
                {
#line 387 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 387 "VectorModule.cs"
                        int csharp2cuda_temp_196 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_196))))
                            break;
#line 388 "VectorModule.cs"
                        {
#line 389 "VectorModule.cs"
#line 389 "VectorModule.cs"
                            double* csharp2cuda_temp_197 = &((logarithms)[index]);
#line 389 "VectorModule.cs"
                            double csharp2cuda_temp_198 = (a)[index];
                            (*(csharp2cuda_temp_197) = mathblocks_natural_logarithm(csharp2cuda_temp_198));
#line 390 "VectorModule.cs"
#line 390 "VectorModule.cs"
                            double csharp2cuda_temp_199 = (logarithms)[index];
                            if ((!(isfinite(csharp2cuda_temp_199))))
                            {
#line 390 "VectorModule.cs"
#line 390 "VectorModule.cs"
                                int* csharp2cuda_temp_200 = &((output)->valid);
                                (*(csharp2cuda_temp_200) = 0);
                            }
                        }
#line 387 "VectorModule.cs"
                        int* csharp2cuda_temp_195 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_195));
                    }
                }
#line 392 "VectorModule.cs"
                if ((output)->valid)
#line 393 "VectorModule.cs"
                {
#line 394 "VectorModule.cs"
#line 394 "VectorModule.cs"
                    double* csharp2cuda_temp_201 = &((output)->scalar_value);
#line 395 "VectorModule.cs"
                    int csharp2cuda_temp_202 = (first)->count;
#line 395 "VectorModule.cs"
                    double csharp2cuda_temp_203 = mathblocks_compensated_sum(logarithms, csharp2cuda_temp_202);
#line 395 "VectorModule.cs"
                    int csharp2cuda_temp_204 = (first)->count;
#line 395 "VectorModule.cs"
                    double csharp2cuda_temp_205 = __ddiv_rn(csharp2cuda_temp_203, ((double)(csharp2cuda_temp_204)));
                    (*(csharp2cuda_temp_201) = mathblocks_exponential(csharp2cuda_temp_205));
#line 396 "VectorModule.cs"
#line 396 "VectorModule.cs"
                    double csharp2cuda_temp_206 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_206))))
                    {
#line 396 "VectorModule.cs"
#line 396 "VectorModule.cs"
                        int* csharp2cuda_temp_207 = &((output)->valid);
                        (*(csharp2cuda_temp_207) = 0);
                    }
                }
            }
#line 399 "VectorModule.cs"
            break;
#line 400 "VectorModule.cs"
        case 16:
#line 401 "VectorModule.cs"
            if (((thread) == (0)))
#line 402 "VectorModule.cs"
            {
#line 403 "VectorModule.cs"
                int index = 0;
#line 404 "VectorModule.cs"
#line 404 "VectorModule.cs"
                double csharp2cuda_temp_208 = (second)->scalar_value;
#line 404 "VectorModule.cs"
                int* csharp2cuda_temp_209 = &(index);
#line 404 "VectorModule.cs"
                bool csharp2cuda_temp_210 = mathblocks_nonnegative_integer(csharp2cuda_temp_208, csharp2cuda_temp_209);
#line 404 "VectorModule.cs"
                bool csharp2cuda_temp_211;
#line 404 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_210))))
                {
#line 404 "VectorModule.cs"
                    int csharp2cuda_temp_212 = (first)->count;
#line 404 "VectorModule.cs"
                    csharp2cuda_temp_211 = ((index) >= (csharp2cuda_temp_212));
                }
                else
                {
#line 404 "VectorModule.cs"
                    csharp2cuda_temp_211 = true;
                }
                if (csharp2cuda_temp_211)
                {
#line 405 "VectorModule.cs"
#line 405 "VectorModule.cs"
                    int* csharp2cuda_temp_213 = &((output)->valid);
                    (*(csharp2cuda_temp_213) = 0);
                }
                else
                {
#line 407 "VectorModule.cs"
#line 407 "VectorModule.cs"
                    double* csharp2cuda_temp_214 = &((output)->scalar_value);
#line 407 "VectorModule.cs"
                    double csharp2cuda_temp_215 = (a)[index];
                    (*(csharp2cuda_temp_214) = csharp2cuda_temp_215);
                }
            }
#line 409 "VectorModule.cs"
            break;
#line 410 "VectorModule.cs"
        case 17:
        case 18:
#line 412 "VectorModule.cs"
            if (((thread) == (0)))
#line 413 "VectorModule.cs"
            {
#line 414 "VectorModule.cs"
                double csharp2cuda_temp_216;
#line 414 "VectorModule.cs"
                if (((opcode) == (17)))
                {
#line 415 "VectorModule.cs"
                    int csharp2cuda_temp_217 = (first)->count;
#line 414 "VectorModule.cs"
                    csharp2cuda_temp_216 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_217);
                }
                else
                {
#line 416 "VectorModule.cs"
                    int csharp2cuda_temp_218 = (first)->count;
#line 416 "VectorModule.cs"
                    double csharp2cuda_temp_219 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_218);
#line 414 "VectorModule.cs"
                    csharp2cuda_temp_216 = mathblocks_square_root(csharp2cuda_temp_219);
                }
#line 414 "VectorModule.cs"
                double norm = csharp2cuda_temp_216;
#line 417 "VectorModule.cs"
#line 417 "VectorModule.cs"
                double* csharp2cuda_temp_220 = &((output)->scalar_value);
                (*(csharp2cuda_temp_220) = norm);
#line 418 "VectorModule.cs"
                if ((!(isfinite(norm))))
                {
#line 418 "VectorModule.cs"
#line 418 "VectorModule.cs"
                    int* csharp2cuda_temp_221 = &((output)->valid);
                    (*(csharp2cuda_temp_221) = 0);
                }
            }
#line 420 "VectorModule.cs"
            break;
#line 421 "VectorModule.cs"
        case 19:
#line 422 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 422 "VectorModule.cs"
#line 422 "VectorModule.cs"
                double* csharp2cuda_temp_222 = &((output)->scalar_value);
#line 422 "VectorModule.cs"
                int csharp2cuda_temp_223 = (first)->count;
                (*(csharp2cuda_temp_222) = ((double)(csharp2cuda_temp_223)));
            }
#line 423 "VectorModule.cs"
            break;
#line 424 "VectorModule.cs"
        case 21:
#line 425 "VectorModule.cs"
            {
#line 426 "VectorModule.cs"
                int count = 0;
#line 427 "VectorModule.cs"
#line 427 "VectorModule.cs"
                double csharp2cuda_temp_224 = (third)->scalar_value;
#line 427 "VectorModule.cs"
                int* csharp2cuda_temp_225 = &(count);
#line 427 "VectorModule.cs"
                bool csharp2cuda_temp_226 = mathblocks_nonnegative_integer(csharp2cuda_temp_224, csharp2cuda_temp_225);
#line 427 "VectorModule.cs"
                bool csharp2cuda_temp_227;
#line 427 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_226))))
                {
#line 427 "VectorModule.cs"
                    csharp2cuda_temp_227 = ((count) <= (0));
                }
                else
                {
#line 427 "VectorModule.cs"
                    csharp2cuda_temp_227 = true;
                }
#line 427 "VectorModule.cs"
                bool csharp2cuda_temp_228;
#line 427 "VectorModule.cs"
                if (!(csharp2cuda_temp_227))
                {
#line 427 "VectorModule.cs"
                    csharp2cuda_temp_228 = ((count) > (1000000));
                }
                else
                {
#line 427 "VectorModule.cs"
                    csharp2cuda_temp_228 = true;
                }
                if (csharp2cuda_temp_228)
#line 428 "VectorModule.cs"
                {
#line 429 "VectorModule.cs"
                    if (((thread) == (0)))
                    {
#line 429 "VectorModule.cs"
#line 429 "VectorModule.cs"
                        int* csharp2cuda_temp_229 = &((output)->valid);
                        (*(csharp2cuda_temp_229) = 0);
                    }
#line 430 "VectorModule.cs"
                    break;
                }
#line 432 "VectorModule.cs"
#line 432 "VectorModule.cs"
                bool csharp2cuda_temp_230 = mathblocks_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_230)))
                {
#line 433 "VectorModule.cs"
                    break;
                }
#line 434 "VectorModule.cs"
                __syncthreads();
#line 435 "VectorModule.cs"
                if ((output)->valid)
#line 436 "VectorModule.cs"
                {
#line 437 "VectorModule.cs"
                    double start = (first)->scalar_value;
#line 438 "VectorModule.cs"
                    double end = (second)->scalar_value;
#line 439 "VectorModule.cs"
                    int csharp2cuda_temp_231 = (output)->count;
#line 439 "VectorModule.cs"
                    double csharp2cuda_temp_232;
#line 439 "VectorModule.cs"
                    if (((csharp2cuda_temp_231) == (1)))
                    {
#line 439 "VectorModule.cs"
                        csharp2cuda_temp_232 = 0.0;
                    }
                    else
                    {
#line 439 "VectorModule.cs"
                        int csharp2cuda_temp_233 = (output)->count;
#line 439 "VectorModule.cs"
                        csharp2cuda_temp_232 = __ddiv_rn(__dsub_rn(end, start), ((double)(csharp2cuda_i32_sub(csharp2cuda_temp_233, 1))));
                    }
#line 439 "VectorModule.cs"
                    double step = csharp2cuda_temp_232;
#line 440 "VectorModule.cs"
                    {
#line 440 "VectorModule.cs"
                        int index = thread;
                        while (true)
                        {
#line 440 "VectorModule.cs"
                            int csharp2cuda_temp_236 = (output)->count;
                            if (!(((index) < (csharp2cuda_temp_236))))
                                break;
#line 441 "VectorModule.cs"
#line 441 "VectorModule.cs"
                            double* csharp2cuda_temp_237 = &((result)[index]);
#line 441 "VectorModule.cs"
                            int csharp2cuda_temp_238 = (output)->count;
#line 441 "VectorModule.cs"
                            double csharp2cuda_temp_239;
#line 441 "VectorModule.cs"
                            if (((index) == (csharp2cuda_i32_sub(csharp2cuda_temp_238, 1))))
                            {
#line 441 "VectorModule.cs"
                                csharp2cuda_temp_239 = end;
                            }
                            else
                            {
#line 441 "VectorModule.cs"
                                csharp2cuda_temp_239 = __dadd_rn(start, __dmul_rn(step, ((double)(index))));
                            }
                            (*(csharp2cuda_temp_237) = csharp2cuda_temp_239);
#line 440 "VectorModule.cs"
                            int* csharp2cuda_temp_234 = &(index);
#line 440 "VectorModule.cs"
                            int csharp2cuda_temp_235 = *(csharp2cuda_temp_234);
                            (*(csharp2cuda_temp_234) = csharp2cuda_i32_add(csharp2cuda_temp_235, blockDim.x));
                        }
                    }
                }
#line 443 "VectorModule.cs"
                break;
            }
#line 445 "VectorModule.cs"
        case 22:
        case 25:
#line 447 "VectorModule.cs"
            if (((thread) == (0)))
#line 448 "VectorModule.cs"
            {
#line 449 "VectorModule.cs"
#line 449 "VectorModule.cs"
                int csharp2cuda_temp_240 = (first)->count;
                if (((csharp2cuda_temp_240) <= (0)))
#line 450 "VectorModule.cs"
                {
#line 451 "VectorModule.cs"
#line 451 "VectorModule.cs"
                    int* csharp2cuda_temp_241 = &((output)->valid);
                    (*(csharp2cuda_temp_241) = 0);
#line 452 "VectorModule.cs"
                    break;
                }
#line 454 "VectorModule.cs"
                double selected = (a)[0];
#line 455 "VectorModule.cs"
                {
#line 455 "VectorModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 455 "VectorModule.cs"
                        int csharp2cuda_temp_243 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_243))))
                            break;
#line 456 "VectorModule.cs"
#line 456 "VectorModule.cs"
                        double* csharp2cuda_temp_244 = &(selected);
#line 456 "VectorModule.cs"
                        double csharp2cuda_temp_245;
#line 456 "VectorModule.cs"
                        if (((opcode) == (22)))
                        {
#line 457 "VectorModule.cs"
                            double csharp2cuda_temp_246 = (a)[index];
#line 456 "VectorModule.cs"
                            csharp2cuda_temp_245 = mathblocks_maximum(selected, csharp2cuda_temp_246);
                        }
                        else
                        {
#line 458 "VectorModule.cs"
                            double csharp2cuda_temp_247 = (a)[index];
#line 456 "VectorModule.cs"
                            csharp2cuda_temp_245 = mathblocks_minimum(selected, csharp2cuda_temp_247);
                        }
                        (*(csharp2cuda_temp_244) = csharp2cuda_temp_245);
#line 455 "VectorModule.cs"
                        int* csharp2cuda_temp_242 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_242));
                    }
                }
#line 459 "VectorModule.cs"
#line 459 "VectorModule.cs"
                double* csharp2cuda_temp_248 = &((output)->scalar_value);
                (*(csharp2cuda_temp_248) = selected);
            }
#line 461 "VectorModule.cs"
            break;
#line 462 "VectorModule.cs"
        case 23:
        case 48:
#line 464 "VectorModule.cs"
            if (((thread) == (0)))
#line 465 "VectorModule.cs"
            {
#line 466 "VectorModule.cs"
                int csharp2cuda_temp_249 = (first)->count;
#line 466 "VectorModule.cs"
                double sum = mathblocks_compensated_sum(a, csharp2cuda_temp_249);
#line 467 "VectorModule.cs"
#line 467 "VectorModule.cs"
                double* csharp2cuda_temp_250 = &((output)->scalar_value);
#line 467 "VectorModule.cs"
                double csharp2cuda_temp_251;
#line 467 "VectorModule.cs"
                if (((opcode) == (23)))
                {
#line 467 "VectorModule.cs"
                    int csharp2cuda_temp_252 = (first)->count;
#line 467 "VectorModule.cs"
                    csharp2cuda_temp_251 = __ddiv_rn(sum, ((double)(csharp2cuda_temp_252)));
                }
                else
                {
#line 467 "VectorModule.cs"
                    csharp2cuda_temp_251 = sum;
                }
                (*(csharp2cuda_temp_250) = csharp2cuda_temp_251);
#line 468 "VectorModule.cs"
#line 468 "VectorModule.cs"
                double csharp2cuda_temp_253 = (output)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_253))))
                {
#line 468 "VectorModule.cs"
#line 468 "VectorModule.cs"
                    int* csharp2cuda_temp_254 = &((output)->valid);
                    (*(csharp2cuda_temp_254) = 0);
                }
            }
#line 470 "VectorModule.cs"
            break;
#line 471 "VectorModule.cs"
        case 24:
        case 35:
#line 473 "VectorModule.cs"
            if (((thread) == (0)))
#line 474 "VectorModule.cs"
            {
#line 475 "VectorModule.cs"
                double csharp2cuda_temp_255;
#line 475 "VectorModule.cs"
                if (((opcode) == (24)))
                {
#line 475 "VectorModule.cs"
                    csharp2cuda_temp_255 = 0.5;
                }
                else
                {
#line 475 "VectorModule.cs"
                    csharp2cuda_temp_255 = (second)->scalar_value;
                }
#line 475 "VectorModule.cs"
                double probability = csharp2cuda_temp_255;
#line 476 "VectorModule.cs"
#line 476 "VectorModule.cs"
                int csharp2cuda_temp_256 = (first)->count;
#line 476 "VectorModule.cs"
                bool csharp2cuda_temp_257;
#line 476 "VectorModule.cs"
                if (!(((csharp2cuda_temp_256) <= (0))))
                {
#line 476 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_258 = (output)->scratch_pointer;
#line 476 "VectorModule.cs"
                    csharp2cuda_temp_257 = ((csharp2cuda_temp_258) == (((unsigned long long)(0))));
                }
                else
                {
#line 476 "VectorModule.cs"
                    csharp2cuda_temp_257 = true;
                }
#line 476 "VectorModule.cs"
                bool csharp2cuda_temp_259;
#line 476 "VectorModule.cs"
                if (!(csharp2cuda_temp_257))
                {
#line 476 "VectorModule.cs"
                    csharp2cuda_temp_259 = ((probability) < (0.0));
                }
                else
                {
#line 476 "VectorModule.cs"
                    csharp2cuda_temp_259 = true;
                }
#line 476 "VectorModule.cs"
                bool csharp2cuda_temp_260;
#line 476 "VectorModule.cs"
                if (!(csharp2cuda_temp_259))
                {
#line 476 "VectorModule.cs"
                    csharp2cuda_temp_260 = ((probability) > (1.0));
                }
                else
                {
#line 476 "VectorModule.cs"
                    csharp2cuda_temp_260 = true;
                }
                if (csharp2cuda_temp_260)
                {
#line 478 "VectorModule.cs"
#line 478 "VectorModule.cs"
                    int* csharp2cuda_temp_261 = &((output)->valid);
                    (*(csharp2cuda_temp_261) = 0);
                }
                else
#line 480 "VectorModule.cs"
                {
#line 481 "VectorModule.cs"
#line 481 "VectorModule.cs"
                    double* csharp2cuda_temp_262 = &((output)->scalar_value);
#line 481 "VectorModule.cs"
                    double csharp2cuda_temp_263 = mathblocks_quantile(first, output, probability);
                    (*(csharp2cuda_temp_262) = csharp2cuda_temp_263);
#line 482 "VectorModule.cs"
#line 482 "VectorModule.cs"
                    double csharp2cuda_temp_264 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_264))))
                    {
#line 482 "VectorModule.cs"
#line 482 "VectorModule.cs"
                        int* csharp2cuda_temp_265 = &((output)->valid);
                        (*(csharp2cuda_temp_265) = 0);
                    }
                }
            }
#line 485 "VectorModule.cs"
            break;
#line 486 "VectorModule.cs"
        case 28:
        case 29:
#line 488 "VectorModule.cs"
#line 488 "VectorModule.cs"
            int csharp2cuda_temp_266 = (first)->count;
#line 488 "VectorModule.cs"
            bool csharp2cuda_temp_267 = mathblocks_set_vector_shape(output, csharp2cuda_temp_266);
            if ((!(csharp2cuda_temp_267)))
            {
#line 489 "VectorModule.cs"
                break;
            }
#line 490 "VectorModule.cs"
            if (((thread) == (0)))
#line 491 "VectorModule.cs"
            {
#line 492 "VectorModule.cs"
#line 492 "VectorModule.cs"
                double* csharp2cuda_temp_268 = &((output)->scalar_value);
#line 492 "VectorModule.cs"
                double csharp2cuda_temp_269;
#line 492 "VectorModule.cs"
                if (((opcode) == (28)))
                {
#line 493 "VectorModule.cs"
                    int csharp2cuda_temp_270 = (first)->count;
#line 492 "VectorModule.cs"
                    csharp2cuda_temp_269 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_270);
                }
                else
                {
#line 494 "VectorModule.cs"
                    int csharp2cuda_temp_271 = (first)->count;
#line 494 "VectorModule.cs"
                    double csharp2cuda_temp_272 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_271);
#line 492 "VectorModule.cs"
                    csharp2cuda_temp_269 = mathblocks_square_root(csharp2cuda_temp_272);
                }
                (*(csharp2cuda_temp_268) = csharp2cuda_temp_269);
#line 495 "VectorModule.cs"
#line 495 "VectorModule.cs"
                double csharp2cuda_temp_273 = (output)->scalar_value;
#line 495 "VectorModule.cs"
                bool csharp2cuda_temp_274;
#line 495 "VectorModule.cs"
                if (!((!(isfinite(csharp2cuda_temp_273)))))
                {
#line 495 "VectorModule.cs"
                    double csharp2cuda_temp_275 = (output)->scalar_value;
#line 495 "VectorModule.cs"
                    csharp2cuda_temp_274 = ((csharp2cuda_temp_275) == (0.0));
                }
                else
                {
#line 495 "VectorModule.cs"
                    csharp2cuda_temp_274 = true;
                }
                if (csharp2cuda_temp_274)
                {
#line 495 "VectorModule.cs"
#line 495 "VectorModule.cs"
                    int* csharp2cuda_temp_276 = &((output)->valid);
                    (*(csharp2cuda_temp_276) = 0);
                }
            }
#line 497 "VectorModule.cs"
            __syncthreads();
#line 498 "VectorModule.cs"
            {
#line 498 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 498 "VectorModule.cs"
                    bool csharp2cuda_temp_279 = (output)->valid;
#line 498 "VectorModule.cs"
                    bool csharp2cuda_temp_280;
#line 498 "VectorModule.cs"
                    if (csharp2cuda_temp_279)
                    {
#line 498 "VectorModule.cs"
                        int csharp2cuda_temp_281 = (first)->count;
#line 498 "VectorModule.cs"
                        csharp2cuda_temp_280 = ((index) < (csharp2cuda_temp_281));
                    }
                    else
                    {
#line 498 "VectorModule.cs"
                        csharp2cuda_temp_280 = false;
                    }
                    if (!(csharp2cuda_temp_280))
                        break;
#line 499 "VectorModule.cs"
                    {
#line 500 "VectorModule.cs"
#line 500 "VectorModule.cs"
                        double* csharp2cuda_temp_282 = &((result)[index]);
#line 500 "VectorModule.cs"
                        double csharp2cuda_temp_283 = (a)[index];
#line 500 "VectorModule.cs"
                        double csharp2cuda_temp_284 = (output)->scalar_value;
#line 500 "VectorModule.cs"
                        double csharp2cuda_temp_285 = __ddiv_rn(1.0, csharp2cuda_temp_284);
                        (*(csharp2cuda_temp_282) = __dmul_rn(csharp2cuda_temp_283, csharp2cuda_temp_285));
#line 501 "VectorModule.cs"
#line 501 "VectorModule.cs"
                        double csharp2cuda_temp_286 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_286))))
                        {
#line 501 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 498 "VectorModule.cs"
                    int* csharp2cuda_temp_277 = &(index);
#line 498 "VectorModule.cs"
                    int csharp2cuda_temp_278 = *(csharp2cuda_temp_277);
                    (*(csharp2cuda_temp_277) = csharp2cuda_i32_add(csharp2cuda_temp_278, blockDim.x));
                }
            }
#line 503 "VectorModule.cs"
            break;
#line 504 "VectorModule.cs"
        case 30:
#line 505 "VectorModule.cs"
#line 505 "VectorModule.cs"
            bool csharp2cuda_temp_287 = mathblocks_set_vector_shape(output, 2);
            if ((!(csharp2cuda_temp_287)))
            {
#line 506 "VectorModule.cs"
                break;
            }
#line 507 "VectorModule.cs"
            if (((thread) == (0)))
#line 508 "VectorModule.cs"
            {
#line 509 "VectorModule.cs"
#line 509 "VectorModule.cs"
                double* csharp2cuda_temp_288 = &((result)[0]);
#line 509 "VectorModule.cs"
                double csharp2cuda_temp_289 = (first)->scalar_value;
                (*(csharp2cuda_temp_288) = csharp2cuda_temp_289);
#line 510 "VectorModule.cs"
#line 510 "VectorModule.cs"
                double* csharp2cuda_temp_290 = &((result)[1]);
#line 510 "VectorModule.cs"
                double csharp2cuda_temp_291 = (second)->scalar_value;
                (*(csharp2cuda_temp_290) = csharp2cuda_temp_291);
            }
#line 512 "VectorModule.cs"
            break;
#line 513 "VectorModule.cs"
        case 31:
        case 41:
        case 45:
#line 516 "VectorModule.cs"
#line 516 "VectorModule.cs"
            int csharp2cuda_temp_292 = (first)->count;
#line 516 "VectorModule.cs"
            bool csharp2cuda_temp_293 = mathblocks_set_vector_shape(output, csharp2cuda_temp_292);
            if ((!(csharp2cuda_temp_293)))
            {
#line 517 "VectorModule.cs"
                break;
            }
#line 518 "VectorModule.cs"
            __syncthreads();
#line 519 "VectorModule.cs"
            {
#line 519 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 519 "VectorModule.cs"
                    bool csharp2cuda_temp_296 = (output)->valid;
#line 519 "VectorModule.cs"
                    bool csharp2cuda_temp_297;
#line 519 "VectorModule.cs"
                    if (csharp2cuda_temp_296)
                    {
#line 519 "VectorModule.cs"
                        int csharp2cuda_temp_298 = (first)->count;
#line 519 "VectorModule.cs"
                        csharp2cuda_temp_297 = ((index) < (csharp2cuda_temp_298));
                    }
                    else
                    {
#line 519 "VectorModule.cs"
                        csharp2cuda_temp_297 = false;
                    }
                    if (!(csharp2cuda_temp_297))
                        break;
#line 520 "VectorModule.cs"
                    {
#line 521 "VectorModule.cs"
                        double csharp2cuda_temp_299;
#line 521 "VectorModule.cs"
                        if (((opcode) == (31)))
                        {
#line 521 "VectorModule.cs"
                            double csharp2cuda_temp_300 = (a)[index];
#line 521 "VectorModule.cs"
                            csharp2cuda_temp_299 = mathblocks_maximum(csharp2cuda_temp_300, 0.0);
                        }
                        else
                        {
#line 522 "VectorModule.cs"
                            double csharp2cuda_temp_301;
#line 522 "VectorModule.cs"
                            if (((opcode) == (41)))
                            {
#line 522 "VectorModule.cs"
                                double csharp2cuda_temp_302 = (a)[index];
#line 522 "VectorModule.cs"
                                double csharp2cuda_temp_303 = (a)[index];
#line 522 "VectorModule.cs"
                                csharp2cuda_temp_301 = ((double)(csharp2cuda_i32_sub(((((csharp2cuda_temp_302) > (0.0))) ? 1 : 0), ((((csharp2cuda_temp_303) < (0.0))) ? 1 : 0))));
                            }
                            else
                            {
#line 523 "VectorModule.cs"
                                double csharp2cuda_temp_304 = (a)[index];
#line 523 "VectorModule.cs"
                                double csharp2cuda_temp_305 = (a)[index];
#line 522 "VectorModule.cs"
                                csharp2cuda_temp_301 = __dmul_rn(csharp2cuda_temp_304, csharp2cuda_temp_305);
                            }
#line 521 "VectorModule.cs"
                            csharp2cuda_temp_299 = csharp2cuda_temp_301;
                        }
#line 521 "VectorModule.cs"
                        double value = csharp2cuda_temp_299;
#line 524 "VectorModule.cs"
#line 524 "VectorModule.cs"
                        double* csharp2cuda_temp_306 = &((result)[index]);
                        (*(csharp2cuda_temp_306) = value);
#line 525 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 525 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 519 "VectorModule.cs"
                    int* csharp2cuda_temp_294 = &(index);
#line 519 "VectorModule.cs"
                    int csharp2cuda_temp_295 = *(csharp2cuda_temp_294);
                    (*(csharp2cuda_temp_294) = csharp2cuda_i32_add(csharp2cuda_temp_295, blockDim.x));
                }
            }
#line 527 "VectorModule.cs"
            break;
#line 528 "VectorModule.cs"
        case 32:
#line 529 "VectorModule.cs"
#line 529 "VectorModule.cs"
            int csharp2cuda_temp_307 = (first)->count;
#line 529 "VectorModule.cs"
            bool csharp2cuda_temp_308 = mathblocks_set_vector_shape(output, csharp2cuda_temp_307);
            if ((!(csharp2cuda_temp_308)))
            {
#line 530 "VectorModule.cs"
                break;
            }
#line 531 "VectorModule.cs"
            __syncthreads();
#line 532 "VectorModule.cs"
            {
#line 532 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 532 "VectorModule.cs"
                    bool csharp2cuda_temp_311 = (output)->valid;
#line 532 "VectorModule.cs"
                    bool csharp2cuda_temp_312;
#line 532 "VectorModule.cs"
                    if (csharp2cuda_temp_311)
                    {
#line 532 "VectorModule.cs"
                        int csharp2cuda_temp_313 = (first)->count;
#line 532 "VectorModule.cs"
                        csharp2cuda_temp_312 = ((index) < (csharp2cuda_temp_313));
                    }
                    else
                    {
#line 532 "VectorModule.cs"
                        csharp2cuda_temp_312 = false;
                    }
                    if (!(csharp2cuda_temp_312))
                        break;
#line 533 "VectorModule.cs"
                    {
#line 534 "VectorModule.cs"
#line 534 "VectorModule.cs"
                        double* csharp2cuda_temp_314 = &((result)[index]);
#line 534 "VectorModule.cs"
                        double csharp2cuda_temp_315 = (a)[index];
#line 534 "VectorModule.cs"
                        double csharp2cuda_temp_316 = (second)->scalar_value;
                        (*(csharp2cuda_temp_314) = mathblocks_power(csharp2cuda_temp_315, csharp2cuda_temp_316));
#line 535 "VectorModule.cs"
#line 535 "VectorModule.cs"
                        double csharp2cuda_temp_317 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_317))))
                        {
#line 535 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 532 "VectorModule.cs"
                    int* csharp2cuda_temp_309 = &(index);
#line 532 "VectorModule.cs"
                    int csharp2cuda_temp_310 = *(csharp2cuda_temp_309);
                    (*(csharp2cuda_temp_309) = csharp2cuda_i32_add(csharp2cuda_temp_310, blockDim.x));
                }
            }
#line 537 "VectorModule.cs"
            break;
#line 538 "VectorModule.cs"
        case 33:
#line 539 "VectorModule.cs"
#line 539 "VectorModule.cs"
            int csharp2cuda_temp_318 = (first)->count;
#line 539 "VectorModule.cs"
            bool csharp2cuda_temp_319 = mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_318, 1));
            if ((!(csharp2cuda_temp_319)))
            {
#line 540 "VectorModule.cs"
                break;
            }
#line 541 "VectorModule.cs"
            __syncthreads();
#line 542 "VectorModule.cs"
#line 542 "VectorModule.cs"
            bool csharp2cuda_temp_320;
#line 542 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 542 "VectorModule.cs"
                csharp2cuda_temp_320 = (output)->valid;
            }
            else
            {
#line 542 "VectorModule.cs"
                csharp2cuda_temp_320 = false;
            }
            if (csharp2cuda_temp_320)
            {
#line 542 "VectorModule.cs"
#line 542 "VectorModule.cs"
                double* csharp2cuda_temp_321 = &((result)[0]);
#line 542 "VectorModule.cs"
                double csharp2cuda_temp_322 = (second)->scalar_value;
                (*(csharp2cuda_temp_321) = csharp2cuda_temp_322);
            }
#line 543 "VectorModule.cs"
            {
#line 543 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 543 "VectorModule.cs"
                    bool csharp2cuda_temp_325 = (output)->valid;
#line 543 "VectorModule.cs"
                    bool csharp2cuda_temp_326;
#line 543 "VectorModule.cs"
                    if (csharp2cuda_temp_325)
                    {
#line 543 "VectorModule.cs"
                        int csharp2cuda_temp_327 = (first)->count;
#line 543 "VectorModule.cs"
                        csharp2cuda_temp_326 = ((index) < (csharp2cuda_temp_327));
                    }
                    else
                    {
#line 543 "VectorModule.cs"
                        csharp2cuda_temp_326 = false;
                    }
                    if (!(csharp2cuda_temp_326))
                        break;
#line 544 "VectorModule.cs"
#line 544 "VectorModule.cs"
                    double* csharp2cuda_temp_328 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 544 "VectorModule.cs"
                    double csharp2cuda_temp_329 = (a)[index];
                    (*(csharp2cuda_temp_328) = csharp2cuda_temp_329);
#line 543 "VectorModule.cs"
                    int* csharp2cuda_temp_323 = &(index);
#line 543 "VectorModule.cs"
                    int csharp2cuda_temp_324 = *(csharp2cuda_temp_323);
                    (*(csharp2cuda_temp_323) = csharp2cuda_i32_add(csharp2cuda_temp_324, blockDim.x));
                }
            }
#line 545 "VectorModule.cs"
            break;
#line 546 "VectorModule.cs"
        case 34:
#line 547 "VectorModule.cs"
            if (((thread) == (0)))
#line 548 "VectorModule.cs"
            {
#line 549 "VectorModule.cs"
                double product = 1.0;
#line 550 "VectorModule.cs"
                {
#line 550 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 550 "VectorModule.cs"
                        int csharp2cuda_temp_331 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_331))))
                            break;
#line 550 "VectorModule.cs"
#line 550 "VectorModule.cs"
                        double* csharp2cuda_temp_332 = &(product);
#line 550 "VectorModule.cs"
                        double csharp2cuda_temp_333 = *(csharp2cuda_temp_332);
#line 550 "VectorModule.cs"
                        double csharp2cuda_temp_334 = (a)[index];
                        (*(csharp2cuda_temp_332) = __dmul_rn(csharp2cuda_temp_333, csharp2cuda_temp_334));
#line 550 "VectorModule.cs"
                        int* csharp2cuda_temp_330 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_330));
                    }
                }
#line 551 "VectorModule.cs"
#line 551 "VectorModule.cs"
                double* csharp2cuda_temp_335 = &((output)->scalar_value);
                (*(csharp2cuda_temp_335) = product);
#line 552 "VectorModule.cs"
                if ((!(isfinite(product))))
                {
#line 552 "VectorModule.cs"
#line 552 "VectorModule.cs"
                    int* csharp2cuda_temp_336 = &((output)->valid);
                    (*(csharp2cuda_temp_336) = 0);
                }
            }
#line 554 "VectorModule.cs"
            break;
#line 555 "VectorModule.cs"
        case 36:
#line 556 "VectorModule.cs"
#line 556 "VectorModule.cs"
            int csharp2cuda_temp_337 = (first)->count;
#line 556 "VectorModule.cs"
            bool csharp2cuda_temp_338 = mathblocks_set_vector_shape(output, csharp2cuda_temp_337);
            if ((!(csharp2cuda_temp_338)))
            {
#line 557 "VectorModule.cs"
                break;
            }
#line 558 "VectorModule.cs"
            __syncthreads();
#line 559 "VectorModule.cs"
            {
#line 559 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 559 "VectorModule.cs"
                    bool csharp2cuda_temp_341 = (output)->valid;
#line 559 "VectorModule.cs"
                    bool csharp2cuda_temp_342;
#line 559 "VectorModule.cs"
                    if (csharp2cuda_temp_341)
                    {
#line 559 "VectorModule.cs"
                        int csharp2cuda_temp_343 = (first)->count;
#line 559 "VectorModule.cs"
                        csharp2cuda_temp_342 = ((index) < (csharp2cuda_temp_343));
                    }
                    else
                    {
#line 559 "VectorModule.cs"
                        csharp2cuda_temp_342 = false;
                    }
                    if (!(csharp2cuda_temp_342))
                        break;
#line 560 "VectorModule.cs"
                    {
#line 561 "VectorModule.cs"
                        int less = 0;
#line 562 "VectorModule.cs"
                        int equal = 0;
#line 563 "VectorModule.cs"
                        {
#line 563 "VectorModule.cs"
                            int other = 0;
                            while (true)
                            {
#line 563 "VectorModule.cs"
                                int csharp2cuda_temp_345 = (first)->count;
                                if (!(((other) < (csharp2cuda_temp_345))))
                                    break;
#line 564 "VectorModule.cs"
                                {
#line 565 "VectorModule.cs"
#line 565 "VectorModule.cs"
                                    double csharp2cuda_temp_346 = (a)[other];
#line 565 "VectorModule.cs"
                                    double csharp2cuda_temp_347 = (a)[index];
                                    if (((csharp2cuda_temp_346) < (csharp2cuda_temp_347)))
                                    {
#line 565 "VectorModule.cs"
#line 565 "VectorModule.cs"
                                        int* csharp2cuda_temp_348 = &(less);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_348));
                                    }
                                    else
                                    {
#line 566 "VectorModule.cs"
#line 566 "VectorModule.cs"
                                        double csharp2cuda_temp_349 = (a)[other];
#line 566 "VectorModule.cs"
                                        double csharp2cuda_temp_350 = (a)[index];
                                        if (((csharp2cuda_temp_349) == (csharp2cuda_temp_350)))
                                        {
#line 566 "VectorModule.cs"
#line 566 "VectorModule.cs"
                                            int* csharp2cuda_temp_351 = &(equal);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_351));
                                        }
                                    }
                                }
#line 563 "VectorModule.cs"
                                int* csharp2cuda_temp_344 = &(other);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_344));
                            }
                        }
#line 568 "VectorModule.cs"
#line 568 "VectorModule.cs"
                        double* csharp2cuda_temp_352 = &((result)[index]);
#line 568 "VectorModule.cs"
                        double csharp2cuda_temp_353 = __ddiv_rn(__dadd_rn(((double)(equal)), 1.0), 2.0);
                        (*(csharp2cuda_temp_352) = __dadd_rn(((double)(less)), csharp2cuda_temp_353));
                    }
#line 559 "VectorModule.cs"
                    int* csharp2cuda_temp_339 = &(index);
#line 559 "VectorModule.cs"
                    int csharp2cuda_temp_340 = *(csharp2cuda_temp_339);
                    (*(csharp2cuda_temp_339) = csharp2cuda_i32_add(csharp2cuda_temp_340, blockDim.x));
                }
            }
#line 570 "VectorModule.cs"
            break;
#line 571 "VectorModule.cs"
        case 37:
#line 572 "VectorModule.cs"
            {
#line 573 "VectorModule.cs"
                int count = 0;
#line 574 "VectorModule.cs"
#line 574 "VectorModule.cs"
                double csharp2cuda_temp_354 = (second)->scalar_value;
#line 574 "VectorModule.cs"
                int* csharp2cuda_temp_355 = &(count);
#line 574 "VectorModule.cs"
                bool csharp2cuda_temp_356 = mathblocks_nonnegative_integer(csharp2cuda_temp_354, csharp2cuda_temp_355);
#line 574 "VectorModule.cs"
                bool csharp2cuda_temp_357;
#line 574 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_356))))
                {
#line 574 "VectorModule.cs"
                    csharp2cuda_temp_357 = ((count) > (1000000));
                }
                else
                {
#line 574 "VectorModule.cs"
                    csharp2cuda_temp_357 = true;
                }
                if (csharp2cuda_temp_357)
#line 575 "VectorModule.cs"
                {
#line 576 "VectorModule.cs"
                    if (((thread) == (0)))
                    {
#line 576 "VectorModule.cs"
#line 576 "VectorModule.cs"
                        int* csharp2cuda_temp_358 = &((output)->valid);
                        (*(csharp2cuda_temp_358) = 0);
                    }
#line 577 "VectorModule.cs"
                    break;
                }
#line 579 "VectorModule.cs"
#line 579 "VectorModule.cs"
                bool csharp2cuda_temp_359 = mathblocks_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_359)))
                {
#line 580 "VectorModule.cs"
                    break;
                }
#line 581 "VectorModule.cs"
                __syncthreads();
#line 582 "VectorModule.cs"
                {
#line 582 "VectorModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 582 "VectorModule.cs"
                        bool csharp2cuda_temp_362 = (output)->valid;
#line 582 "VectorModule.cs"
                        bool csharp2cuda_temp_363;
#line 582 "VectorModule.cs"
                        if (csharp2cuda_temp_362)
                        {
#line 582 "VectorModule.cs"
                            int csharp2cuda_temp_364 = (output)->count;
#line 582 "VectorModule.cs"
                            csharp2cuda_temp_363 = ((index) < (csharp2cuda_temp_364));
                        }
                        else
                        {
#line 582 "VectorModule.cs"
                            csharp2cuda_temp_363 = false;
                        }
                        if (!(csharp2cuda_temp_363))
                            break;
#line 583 "VectorModule.cs"
#line 583 "VectorModule.cs"
                        double* csharp2cuda_temp_365 = &((result)[index]);
#line 583 "VectorModule.cs"
                        double csharp2cuda_temp_366 = (first)->scalar_value;
                        (*(csharp2cuda_temp_365) = csharp2cuda_temp_366);
#line 582 "VectorModule.cs"
                        int* csharp2cuda_temp_360 = &(index);
#line 582 "VectorModule.cs"
                        int csharp2cuda_temp_361 = *(csharp2cuda_temp_360);
                        (*(csharp2cuda_temp_360) = csharp2cuda_i32_add(csharp2cuda_temp_361, blockDim.x));
                    }
                }
#line 584 "VectorModule.cs"
                break;
            }
#line 586 "VectorModule.cs"
        case 38:
#line 587 "VectorModule.cs"
#line 587 "VectorModule.cs"
            int csharp2cuda_temp_367 = (first)->count;
#line 587 "VectorModule.cs"
            bool csharp2cuda_temp_368 = mathblocks_set_vector_shape(output, csharp2cuda_temp_367);
            if ((!(csharp2cuda_temp_368)))
            {
#line 588 "VectorModule.cs"
                break;
            }
#line 589 "VectorModule.cs"
            __syncthreads();
#line 590 "VectorModule.cs"
            {
#line 590 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 590 "VectorModule.cs"
                    bool csharp2cuda_temp_371 = (output)->valid;
#line 590 "VectorModule.cs"
                    bool csharp2cuda_temp_372;
#line 590 "VectorModule.cs"
                    if (csharp2cuda_temp_371)
                    {
#line 590 "VectorModule.cs"
                        int csharp2cuda_temp_373 = (first)->count;
#line 590 "VectorModule.cs"
                        csharp2cuda_temp_372 = ((index) < (csharp2cuda_temp_373));
                    }
                    else
                    {
#line 590 "VectorModule.cs"
                        csharp2cuda_temp_372 = false;
                    }
                    if (!(csharp2cuda_temp_372))
                        break;
#line 591 "VectorModule.cs"
#line 591 "VectorModule.cs"
                    double* csharp2cuda_temp_374 = &((result)[index]);
#line 591 "VectorModule.cs"
                    int csharp2cuda_temp_375 = (first)->count;
#line 591 "VectorModule.cs"
                    double csharp2cuda_temp_376 = (a)[csharp2cuda_i32_sub(csharp2cuda_i32_sub(csharp2cuda_temp_375, index), 1)];
                    (*(csharp2cuda_temp_374) = csharp2cuda_temp_376);
#line 590 "VectorModule.cs"
                    int* csharp2cuda_temp_369 = &(index);
#line 590 "VectorModule.cs"
                    int csharp2cuda_temp_370 = *(csharp2cuda_temp_369);
                    (*(csharp2cuda_temp_369) = csharp2cuda_i32_add(csharp2cuda_temp_370, blockDim.x));
                }
            }
#line 592 "VectorModule.cs"
            break;
#line 593 "VectorModule.cs"
        case 39:
#line 594 "VectorModule.cs"
#line 594 "VectorModule.cs"
            int csharp2cuda_temp_377 = (first)->count;
#line 594 "VectorModule.cs"
            bool csharp2cuda_temp_378 = mathblocks_set_vector_shape(output, csharp2cuda_temp_377);
            if ((!(csharp2cuda_temp_378)))
            {
#line 595 "VectorModule.cs"
                break;
            }
#line 596 "VectorModule.cs"
            __syncthreads();
#line 597 "VectorModule.cs"
            {
#line 597 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 597 "VectorModule.cs"
                    bool csharp2cuda_temp_381 = (output)->valid;
#line 597 "VectorModule.cs"
                    bool csharp2cuda_temp_382;
#line 597 "VectorModule.cs"
                    if (csharp2cuda_temp_381)
                    {
#line 597 "VectorModule.cs"
                        int csharp2cuda_temp_383 = (first)->count;
#line 597 "VectorModule.cs"
                        csharp2cuda_temp_382 = ((index) < (csharp2cuda_temp_383));
                    }
                    else
                    {
#line 597 "VectorModule.cs"
                        csharp2cuda_temp_382 = false;
                    }
                    if (!(csharp2cuda_temp_382))
                        break;
#line 598 "VectorModule.cs"
                    {
#line 599 "VectorModule.cs"
#line 599 "VectorModule.cs"
                        double* csharp2cuda_temp_384 = &((result)[index]);
#line 599 "VectorModule.cs"
                        double csharp2cuda_temp_385 = (a)[index];
#line 599 "VectorModule.cs"
                        double csharp2cuda_temp_386 = (second)->scalar_value;
                        (*(csharp2cuda_temp_384) = __dmul_rn(csharp2cuda_temp_385, csharp2cuda_temp_386));
#line 600 "VectorModule.cs"
#line 600 "VectorModule.cs"
                        double csharp2cuda_temp_387 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_387))))
                        {
#line 600 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 597 "VectorModule.cs"
                    int* csharp2cuda_temp_379 = &(index);
#line 597 "VectorModule.cs"
                    int csharp2cuda_temp_380 = *(csharp2cuda_temp_379);
                    (*(csharp2cuda_temp_379) = csharp2cuda_i32_add(csharp2cuda_temp_380, blockDim.x));
                }
            }
#line 602 "VectorModule.cs"
            break;
#line 603 "VectorModule.cs"
        case 40:
#line 604 "VectorModule.cs"
#line 604 "VectorModule.cs"
            int csharp2cuda_temp_388 = (first)->count;
#line 604 "VectorModule.cs"
            bool csharp2cuda_temp_389 = mathblocks_set_vector_shape(output, csharp2cuda_temp_388);
            if ((!(csharp2cuda_temp_389)))
            {
#line 605 "VectorModule.cs"
                break;
            }
#line 606 "VectorModule.cs"
            if (((thread) == (0)))
#line 607 "VectorModule.cs"
            {
#line 608 "VectorModule.cs"
#line 608 "VectorModule.cs"
                int csharp2cuda_temp_390 = (first)->count;
#line 608 "VectorModule.cs"
                int csharp2cuda_temp_391 = (second)->count;
#line 608 "VectorModule.cs"
                bool csharp2cuda_temp_392;
#line 608 "VectorModule.cs"
                if (!(((csharp2cuda_temp_390) != (csharp2cuda_temp_391))))
                {
#line 608 "VectorModule.cs"
                    int csharp2cuda_temp_393 = (first)->count;
#line 608 "VectorModule.cs"
                    int csharp2cuda_temp_394 = (third)->count;
#line 608 "VectorModule.cs"
                    csharp2cuda_temp_392 = ((csharp2cuda_temp_393) != (csharp2cuda_temp_394));
                }
                else
                {
#line 608 "VectorModule.cs"
                    csharp2cuda_temp_392 = true;
                }
                if (csharp2cuda_temp_392)
                {
#line 608 "VectorModule.cs"
#line 608 "VectorModule.cs"
                    int* csharp2cuda_temp_395 = &((output)->valid);
                    (*(csharp2cuda_temp_395) = 0);
                }
            }
#line 610 "VectorModule.cs"
            __syncthreads();
#line 611 "VectorModule.cs"
            {
#line 611 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 611 "VectorModule.cs"
                    bool csharp2cuda_temp_398 = (output)->valid;
#line 611 "VectorModule.cs"
                    bool csharp2cuda_temp_399;
#line 611 "VectorModule.cs"
                    if (csharp2cuda_temp_398)
                    {
#line 611 "VectorModule.cs"
                        int csharp2cuda_temp_400 = (first)->count;
#line 611 "VectorModule.cs"
                        csharp2cuda_temp_399 = ((index) < (csharp2cuda_temp_400));
                    }
                    else
                    {
#line 611 "VectorModule.cs"
                        csharp2cuda_temp_399 = false;
                    }
                    if (!(csharp2cuda_temp_399))
                        break;
#line 612 "VectorModule.cs"
#line 612 "VectorModule.cs"
                    double* csharp2cuda_temp_401 = &((result)[index]);
#line 612 "VectorModule.cs"
                    bool csharp2cuda_temp_402 = (boolean_a)[index];
#line 612 "VectorModule.cs"
                    double csharp2cuda_temp_403;
#line 612 "VectorModule.cs"
                    if (csharp2cuda_temp_402)
                    {
#line 612 "VectorModule.cs"
                        csharp2cuda_temp_403 = (b)[index];
                    }
                    else
                    {
#line 612 "VectorModule.cs"
                        csharp2cuda_temp_403 = (c)[index];
                    }
                    (*(csharp2cuda_temp_401) = csharp2cuda_temp_403);
#line 611 "VectorModule.cs"
                    int* csharp2cuda_temp_396 = &(index);
#line 611 "VectorModule.cs"
                    int csharp2cuda_temp_397 = *(csharp2cuda_temp_396);
                    (*(csharp2cuda_temp_396) = csharp2cuda_i32_add(csharp2cuda_temp_397, blockDim.x));
                }
            }
#line 613 "VectorModule.cs"
            break;
#line 614 "VectorModule.cs"
        case 42:
#line 615 "VectorModule.cs"
            {
#line 616 "VectorModule.cs"
                int slice_start = 0;
#line 617 "VectorModule.cs"
                int length = 0;
#line 618 "VectorModule.cs"
#line 618 "VectorModule.cs"
                double csharp2cuda_temp_404 = (second)->scalar_value;
#line 618 "VectorModule.cs"
                int* csharp2cuda_temp_405 = &(slice_start);
#line 618 "VectorModule.cs"
                bool csharp2cuda_temp_406 = mathblocks_nonnegative_integer(csharp2cuda_temp_404, csharp2cuda_temp_405);
#line 618 "VectorModule.cs"
                bool csharp2cuda_temp_407;
#line 618 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_406))))
                {
#line 619 "VectorModule.cs"
                    double csharp2cuda_temp_408 = (third)->scalar_value;
#line 619 "VectorModule.cs"
                    int* csharp2cuda_temp_409 = &(length);
#line 619 "VectorModule.cs"
                    bool csharp2cuda_temp_410 = mathblocks_nonnegative_integer(csharp2cuda_temp_408, csharp2cuda_temp_409);
#line 618 "VectorModule.cs"
                    csharp2cuda_temp_407 = (!(csharp2cuda_temp_410));
                }
                else
                {
#line 618 "VectorModule.cs"
                    csharp2cuda_temp_407 = true;
                }
#line 618 "VectorModule.cs"
                bool csharp2cuda_temp_411;
#line 618 "VectorModule.cs"
                if (!(csharp2cuda_temp_407))
                {
#line 620 "VectorModule.cs"
                    int csharp2cuda_temp_412 = (first)->count;
#line 618 "VectorModule.cs"
                    csharp2cuda_temp_411 = ((slice_start) > (csharp2cuda_temp_412));
                }
                else
                {
#line 618 "VectorModule.cs"
                    csharp2cuda_temp_411 = true;
                }
#line 618 "VectorModule.cs"
                bool csharp2cuda_temp_413;
#line 618 "VectorModule.cs"
                if (!(csharp2cuda_temp_411))
                {
#line 620 "VectorModule.cs"
                    int csharp2cuda_temp_414 = (first)->count;
#line 618 "VectorModule.cs"
                    csharp2cuda_temp_413 = ((length) > (csharp2cuda_i32_sub(csharp2cuda_temp_414, slice_start)));
                }
                else
                {
#line 618 "VectorModule.cs"
                    csharp2cuda_temp_413 = true;
                }
                if (csharp2cuda_temp_413)
#line 621 "VectorModule.cs"
                {
#line 622 "VectorModule.cs"
                    if (((thread) == (0)))
                    {
#line 622 "VectorModule.cs"
#line 622 "VectorModule.cs"
                        int* csharp2cuda_temp_415 = &((output)->valid);
                        (*(csharp2cuda_temp_415) = 0);
                    }
#line 623 "VectorModule.cs"
                    break;
                }
#line 625 "VectorModule.cs"
#line 625 "VectorModule.cs"
                bool csharp2cuda_temp_416 = mathblocks_set_vector_shape(output, length);
                if ((!(csharp2cuda_temp_416)))
                {
#line 626 "VectorModule.cs"
                    break;
                }
#line 627 "VectorModule.cs"
                __syncthreads();
#line 628 "VectorModule.cs"
                if ((output)->valid)
#line 629 "VectorModule.cs"
                {
#line 630 "VectorModule.cs"
                    double csharp2cuda_temp_417 = (second)->scalar_value;
#line 630 "VectorModule.cs"
                    int start = csharp2cuda_f64_to_i32(csharp2cuda_temp_417);
#line 631 "VectorModule.cs"
                    {
#line 631 "VectorModule.cs"
                        int index = thread;
                        while (true)
                        {
#line 631 "VectorModule.cs"
                            int csharp2cuda_temp_420 = (output)->count;
                            if (!(((index) < (csharp2cuda_temp_420))))
                                break;
#line 632 "VectorModule.cs"
#line 632 "VectorModule.cs"
                            double* csharp2cuda_temp_421 = &((result)[index]);
#line 632 "VectorModule.cs"
                            double csharp2cuda_temp_422 = (a)[csharp2cuda_i32_add(start, index)];
                            (*(csharp2cuda_temp_421) = csharp2cuda_temp_422);
#line 631 "VectorModule.cs"
                            int* csharp2cuda_temp_418 = &(index);
#line 631 "VectorModule.cs"
                            int csharp2cuda_temp_419 = *(csharp2cuda_temp_418);
                            (*(csharp2cuda_temp_418) = csharp2cuda_i32_add(csharp2cuda_temp_419, blockDim.x));
                        }
                    }
                }
#line 634 "VectorModule.cs"
                break;
            }
#line 636 "VectorModule.cs"
        case 43:
#line 637 "VectorModule.cs"
#line 637 "VectorModule.cs"
            int csharp2cuda_temp_423 = (first)->count;
#line 637 "VectorModule.cs"
            bool csharp2cuda_temp_424 = mathblocks_set_vector_shape(output, csharp2cuda_temp_423);
            if ((!(csharp2cuda_temp_424)))
            {
#line 638 "VectorModule.cs"
                break;
            }
#line 639 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 640 "VectorModule.cs"
                mathblocks_copy_and_sort(first, result);
            }
#line 641 "VectorModule.cs"
            break;
#line 642 "VectorModule.cs"
        case 46:
#line 643 "VectorModule.cs"
#line 643 "VectorModule.cs"
            int csharp2cuda_temp_425 = (first)->count;
#line 643 "VectorModule.cs"
            bool csharp2cuda_temp_426 = mathblocks_set_vector_shape(output, csharp2cuda_temp_425);
            if ((!(csharp2cuda_temp_426)))
            {
#line 644 "VectorModule.cs"
                break;
            }
#line 645 "VectorModule.cs"
            if (((thread) == (0)))
#line 646 "VectorModule.cs"
            {
#line 647 "VectorModule.cs"
#line 647 "VectorModule.cs"
                int csharp2cuda_temp_427 = (first)->count;
                if (((csharp2cuda_temp_427) <= (0)))
#line 648 "VectorModule.cs"
                {
#line 649 "VectorModule.cs"
#line 649 "VectorModule.cs"
                    int* csharp2cuda_temp_428 = &((output)->valid);
                    (*(csharp2cuda_temp_428) = 0);
#line 650 "VectorModule.cs"
                    break;
                }
#line 652 "VectorModule.cs"
                int csharp2cuda_temp_429 = (first)->count;
#line 652 "VectorModule.cs"
                double csharp2cuda_temp_430 = mathblocks_compensated_sum(a, csharp2cuda_temp_429);
#line 652 "VectorModule.cs"
                int csharp2cuda_temp_431 = (first)->count;
#line 652 "VectorModule.cs"
                double mean = __ddiv_rn(csharp2cuda_temp_430, ((double)(csharp2cuda_temp_431)));
#line 653 "VectorModule.cs"
                double variance = 0.0;
#line 654 "VectorModule.cs"
                {
#line 654 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 654 "VectorModule.cs"
                        int csharp2cuda_temp_433 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_433))))
                            break;
#line 655 "VectorModule.cs"
                        {
#line 656 "VectorModule.cs"
                            double csharp2cuda_temp_434 = (a)[index];
#line 656 "VectorModule.cs"
                            double difference = __dsub_rn(csharp2cuda_temp_434, mean);
#line 657 "VectorModule.cs"
#line 657 "VectorModule.cs"
                            double* csharp2cuda_temp_435 = &(variance);
#line 657 "VectorModule.cs"
                            double csharp2cuda_temp_436 = *(csharp2cuda_temp_435);
                            (*(csharp2cuda_temp_435) = __dadd_rn(csharp2cuda_temp_436, __dmul_rn(difference, difference)));
                        }
#line 654 "VectorModule.cs"
                        int* csharp2cuda_temp_432 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_432));
                    }
                }
#line 659 "VectorModule.cs"
#line 659 "VectorModule.cs"
                double* csharp2cuda_temp_437 = &(variance);
#line 659 "VectorModule.cs"
                double csharp2cuda_temp_438 = *(csharp2cuda_temp_437);
#line 659 "VectorModule.cs"
                int csharp2cuda_temp_439 = (first)->count;
                (*(csharp2cuda_temp_437) = __ddiv_rn(csharp2cuda_temp_438, ((double)(csharp2cuda_temp_439))));
#line 660 "VectorModule.cs"
                double deviation = mathblocks_square_root(variance);
#line 661 "VectorModule.cs"
                {
#line 661 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 661 "VectorModule.cs"
                        int csharp2cuda_temp_441 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_441))))
                            break;
#line 662 "VectorModule.cs"
                        {
#line 663 "VectorModule.cs"
#line 663 "VectorModule.cs"
                            double* csharp2cuda_temp_442 = &((result)[index]);
#line 663 "VectorModule.cs"
                            double csharp2cuda_temp_443 = (a)[index];
#line 663 "VectorModule.cs"
                            double csharp2cuda_temp_444 = __ddiv_rn(__dsub_rn(csharp2cuda_temp_443, mean), deviation);
                            (*(csharp2cuda_temp_442) = csharp2cuda_temp_444);
#line 664 "VectorModule.cs"
#line 664 "VectorModule.cs"
                            double csharp2cuda_temp_445 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_445))))
                            {
#line 664 "VectorModule.cs"
#line 664 "VectorModule.cs"
                                int* csharp2cuda_temp_446 = &((output)->valid);
                                (*(csharp2cuda_temp_446) = 0);
                            }
                        }
#line 661 "VectorModule.cs"
                        int* csharp2cuda_temp_440 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_440));
                    }
                }
            }
#line 667 "VectorModule.cs"
            break;
#line 668 "VectorModule.cs"
        case 49:
#line 669 "VectorModule.cs"
            if (((thread) == (0)))
#line 670 "VectorModule.cs"
            {
#line 671 "VectorModule.cs"
                int count = 0;
#line 672 "VectorModule.cs"
                {
#line 672 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 672 "VectorModule.cs"
                        int csharp2cuda_temp_448 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_448))))
                            break;
#line 673 "VectorModule.cs"
                        {
#line 675 "VectorModule.cs"
                            bool stored = mathblocks_result_fits(output, ((long long)(count)));
#line 676 "VectorModule.cs"
                            int csharp2cuda_temp_449;
#line 676 "VectorModule.cs"
                            if (stored)
                            {
#line 676 "VectorModule.cs"
                                csharp2cuda_temp_449 = count;
                            }
                            else
                            {
#line 676 "VectorModule.cs"
                                csharp2cuda_temp_449 = index;
                            }
#line 676 "VectorModule.cs"
                            int seen_count = csharp2cuda_temp_449;
#line 677 "VectorModule.cs"
                            bool found = false;
#line 678 "VectorModule.cs"
                            {
#line 678 "VectorModule.cs"
                                int prior = 0;
                                while (true)
                                {
                                    if (!(((prior) < (seen_count))))
                                        break;
#line 679 "VectorModule.cs"
                                    {
#line 680 "VectorModule.cs"
                                        double csharp2cuda_temp_451;
#line 680 "VectorModule.cs"
                                        if (stored)
                                        {
#line 680 "VectorModule.cs"
                                            csharp2cuda_temp_451 = (result)[prior];
                                        }
                                        else
                                        {
#line 680 "VectorModule.cs"
                                            csharp2cuda_temp_451 = (a)[prior];
                                        }
#line 680 "VectorModule.cs"
                                        double earlier = csharp2cuda_temp_451;
#line 681 "VectorModule.cs"
#line 681 "VectorModule.cs"
                                        double csharp2cuda_temp_452 = (a)[index];
                                        if (((earlier) == (csharp2cuda_temp_452)))
#line 681 "VectorModule.cs"
                                        {
#line 681 "VectorModule.cs"
#line 681 "VectorModule.cs"
                                            bool* csharp2cuda_temp_453 = &(found);
                                            (*(csharp2cuda_temp_453) = true);
#line 681 "VectorModule.cs"
                                            break;
                                        }
                                    }
#line 678 "VectorModule.cs"
                                    int* csharp2cuda_temp_450 = &(prior);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_450));
                                }
                            }
#line 683 "VectorModule.cs"
                            if (found)
                            {
#line 684 "VectorModule.cs"
                                goto csharp2cuda_for_continue_30;
                            }
#line 685 "VectorModule.cs"
                            if (mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(count)), ((long long)(1)))))
                            {
#line 686 "VectorModule.cs"
#line 686 "VectorModule.cs"
                                double* csharp2cuda_temp_454 = &((result)[count]);
#line 686 "VectorModule.cs"
                                double csharp2cuda_temp_455 = (a)[index];
                                (*(csharp2cuda_temp_454) = csharp2cuda_temp_455);
                            }
#line 687 "VectorModule.cs"
#line 687 "VectorModule.cs"
                            int* csharp2cuda_temp_456 = &(count);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_456));
                        }
                        csharp2cuda_for_continue_30:
#line 672 "VectorModule.cs"
                        int* csharp2cuda_temp_447 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_447));
                    }
                }
#line 689 "VectorModule.cs"
#line 689 "VectorModule.cs"
                bool csharp2cuda_temp_457 = mathblocks_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_457)))
                {
#line 690 "VectorModule.cs"
                    break;
                }
            }
#line 692 "VectorModule.cs"
            break;
#line 693 "VectorModule.cs"
        case 50:
        case 52:
        case 55:
#line 696 "VectorModule.cs"
            {
#line 697 "VectorModule.cs"
                if (((thread) == (0)))
#line 698 "VectorModule.cs"
                {
#line 699 "VectorModule.cs"
#line 699 "VectorModule.cs"
                    int* csharp2cuda_temp_458 = &((output)->boolean_value);
#line 699 "VectorModule.cs"
                    int csharp2cuda_temp_459;
#line 699 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 699 "VectorModule.cs"
                        csharp2cuda_temp_459 = 1;
                    }
                    else
                    {
#line 699 "VectorModule.cs"
                        csharp2cuda_temp_459 = 0;
                    }
                    (*(csharp2cuda_temp_458) = csharp2cuda_temp_459);
#line 700 "VectorModule.cs"
#line 700 "VectorModule.cs"
                    double* csharp2cuda_temp_460 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_460) = 0.0);
                }
#line 702 "VectorModule.cs"
                __syncthreads();
#line 703 "VectorModule.cs"
                int local_count = 0;
#line 704 "VectorModule.cs"
                bool local_all = true;
#line 705 "VectorModule.cs"
                bool local_any = false;
#line 706 "VectorModule.cs"
                {
#line 706 "VectorModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 706 "VectorModule.cs"
                        int csharp2cuda_temp_463 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_463))))
                            break;
#line 707 "VectorModule.cs"
                        {
#line 708 "VectorModule.cs"
                            int csharp2cuda_temp_464 = (boolean_a)[index];
#line 708 "VectorModule.cs"
                            bool value = ((csharp2cuda_temp_464) != (0));
#line 709 "VectorModule.cs"
                            if (value)
                            {
#line 709 "VectorModule.cs"
#line 709 "VectorModule.cs"
                                int* csharp2cuda_temp_465 = &(local_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_465));
                            }
#line 710 "VectorModule.cs"
#line 710 "VectorModule.cs"
                            bool* csharp2cuda_temp_466 = &(local_all);
#line 710 "VectorModule.cs"
                            bool csharp2cuda_temp_467;
#line 710 "VectorModule.cs"
                            if (local_all)
                            {
#line 710 "VectorModule.cs"
                                csharp2cuda_temp_467 = value;
                            }
                            else
                            {
#line 710 "VectorModule.cs"
                                csharp2cuda_temp_467 = false;
                            }
                            (*(csharp2cuda_temp_466) = csharp2cuda_temp_467);
#line 711 "VectorModule.cs"
#line 711 "VectorModule.cs"
                            bool* csharp2cuda_temp_468 = &(local_any);
#line 711 "VectorModule.cs"
                            bool csharp2cuda_temp_469;
#line 711 "VectorModule.cs"
                            if (!(local_any))
                            {
#line 711 "VectorModule.cs"
                                csharp2cuda_temp_469 = value;
                            }
                            else
                            {
#line 711 "VectorModule.cs"
                                csharp2cuda_temp_469 = true;
                            }
                            (*(csharp2cuda_temp_468) = csharp2cuda_temp_469);
                        }
#line 706 "VectorModule.cs"
                        int* csharp2cuda_temp_461 = &(index);
#line 706 "VectorModule.cs"
                        int csharp2cuda_temp_462 = *(csharp2cuda_temp_461);
                        (*(csharp2cuda_temp_461) = csharp2cuda_i32_add(csharp2cuda_temp_462, blockDim.x));
                    }
                }
#line 713 "VectorModule.cs"
#line 713 "VectorModule.cs"
                bool csharp2cuda_temp_470;
#line 713 "VectorModule.cs"
                if (((opcode) == (55)))
                {
#line 713 "VectorModule.cs"
                    csharp2cuda_temp_470 = ((local_count) != (0));
                }
                else
                {
#line 713 "VectorModule.cs"
                    csharp2cuda_temp_470 = false;
                }
                if (csharp2cuda_temp_470)
                {
#line 714 "VectorModule.cs"
                    atomicAdd(&((output)->boolean_value), local_count);
                }
                else
                {
#line 715 "VectorModule.cs"
#line 715 "VectorModule.cs"
                    bool csharp2cuda_temp_471;
#line 715 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 715 "VectorModule.cs"
                        csharp2cuda_temp_471 = (!(local_all));
                    }
                    else
                    {
#line 715 "VectorModule.cs"
                        csharp2cuda_temp_471 = false;
                    }
                    if (csharp2cuda_temp_471)
                    {
#line 716 "VectorModule.cs"
                        atomicExch(&((output)->boolean_value), 0);
                    }
                    else
                    {
#line 717 "VectorModule.cs"
#line 717 "VectorModule.cs"
                        bool csharp2cuda_temp_472;
#line 717 "VectorModule.cs"
                        if (((opcode) == (52)))
                        {
#line 717 "VectorModule.cs"
                            csharp2cuda_temp_472 = local_any;
                        }
                        else
                        {
#line 717 "VectorModule.cs"
                            csharp2cuda_temp_472 = false;
                        }
                        if (csharp2cuda_temp_472)
                        {
#line 718 "VectorModule.cs"
                            atomicExch(&((output)->boolean_value), 1);
                        }
                    }
                }
#line 719 "VectorModule.cs"
                __syncthreads();
#line 720 "VectorModule.cs"
#line 720 "VectorModule.cs"
                bool csharp2cuda_temp_473;
#line 720 "VectorModule.cs"
                if (((thread) == (0)))
                {
#line 720 "VectorModule.cs"
                    csharp2cuda_temp_473 = ((opcode) == (55));
                }
                else
                {
#line 720 "VectorModule.cs"
                    csharp2cuda_temp_473 = false;
                }
                if (csharp2cuda_temp_473)
#line 721 "VectorModule.cs"
                {
#line 722 "VectorModule.cs"
#line 722 "VectorModule.cs"
                    double* csharp2cuda_temp_474 = &((output)->scalar_value);
#line 722 "VectorModule.cs"
                    int csharp2cuda_temp_475 = (output)->boolean_value;
                    (*(csharp2cuda_temp_474) = ((double)(csharp2cuda_temp_475)));
#line 723 "VectorModule.cs"
#line 723 "VectorModule.cs"
                    int* csharp2cuda_temp_476 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_476) = 0);
                }
#line 725 "VectorModule.cs"
                break;
            }
#line 727 "VectorModule.cs"
        case 51:
        case 54:
        case 57:
#line 730 "VectorModule.cs"
#line 730 "VectorModule.cs"
            int csharp2cuda_temp_477 = (first)->count;
#line 730 "VectorModule.cs"
            bool csharp2cuda_temp_478 = mathblocks_set_vector_shape(output, csharp2cuda_temp_477);
            if ((!(csharp2cuda_temp_478)))
            {
#line 731 "VectorModule.cs"
                break;
            }
#line 732 "VectorModule.cs"
            if (((thread) == (0)))
#line 733 "VectorModule.cs"
            {
#line 734 "VectorModule.cs"
#line 734 "VectorModule.cs"
                int csharp2cuda_temp_479 = (first)->count;
#line 734 "VectorModule.cs"
                int csharp2cuda_temp_480 = (second)->count;
                if (((csharp2cuda_temp_479) != (csharp2cuda_temp_480)))
                {
#line 734 "VectorModule.cs"
#line 734 "VectorModule.cs"
                    int* csharp2cuda_temp_481 = &((output)->valid);
                    (*(csharp2cuda_temp_481) = 0);
                }
            }
#line 736 "VectorModule.cs"
            __syncthreads();
#line 737 "VectorModule.cs"
            {
#line 737 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 737 "VectorModule.cs"
                    bool csharp2cuda_temp_484 = (output)->valid;
#line 737 "VectorModule.cs"
                    bool csharp2cuda_temp_485;
#line 737 "VectorModule.cs"
                    if (csharp2cuda_temp_484)
                    {
#line 737 "VectorModule.cs"
                        int csharp2cuda_temp_486 = (first)->count;
#line 737 "VectorModule.cs"
                        csharp2cuda_temp_485 = ((index) < (csharp2cuda_temp_486));
                    }
                    else
                    {
#line 737 "VectorModule.cs"
                        csharp2cuda_temp_485 = false;
                    }
                    if (!(csharp2cuda_temp_485))
                        break;
#line 738 "VectorModule.cs"
#line 738 "VectorModule.cs"
                    int* csharp2cuda_temp_487 = &((boolean_result)[index]);
#line 738 "VectorModule.cs"
                    bool csharp2cuda_temp_488;
#line 738 "VectorModule.cs"
                    if (((opcode) == (51)))
                    {
#line 738 "VectorModule.cs"
                        bool csharp2cuda_temp_489 = (boolean_a)[index];
#line 738 "VectorModule.cs"
                        bool csharp2cuda_temp_490;
#line 738 "VectorModule.cs"
                        if (csharp2cuda_temp_489)
                        {
#line 738 "VectorModule.cs"
                            csharp2cuda_temp_490 = (boolean_b)[index];
                        }
                        else
                        {
#line 738 "VectorModule.cs"
                            csharp2cuda_temp_490 = false;
                        }
#line 738 "VectorModule.cs"
                        csharp2cuda_temp_488 = csharp2cuda_temp_490;
                    }
                    else
                    {
#line 739 "VectorModule.cs"
                        bool csharp2cuda_temp_491;
#line 739 "VectorModule.cs"
                        if (((opcode) == (54)))
                        {
#line 739 "VectorModule.cs"
                            bool csharp2cuda_temp_492 = (boolean_a)[index];
#line 739 "VectorModule.cs"
                            bool csharp2cuda_temp_493;
#line 739 "VectorModule.cs"
                            if (!(csharp2cuda_temp_492))
                            {
#line 739 "VectorModule.cs"
                                csharp2cuda_temp_493 = (boolean_b)[index];
                            }
                            else
                            {
#line 739 "VectorModule.cs"
                                csharp2cuda_temp_493 = true;
                            }
#line 739 "VectorModule.cs"
                            csharp2cuda_temp_491 = csharp2cuda_temp_493;
                        }
                        else
                        {
#line 740 "VectorModule.cs"
                            int csharp2cuda_temp_494 = (boolean_a)[index];
#line 740 "VectorModule.cs"
                            int csharp2cuda_temp_495 = (boolean_b)[index];
#line 739 "VectorModule.cs"
                            csharp2cuda_temp_491 = ((csharp2cuda_temp_494) != (csharp2cuda_temp_495));
                        }
#line 738 "VectorModule.cs"
                        csharp2cuda_temp_488 = csharp2cuda_temp_491;
                    }
                    (*(csharp2cuda_temp_487) = csharp2cuda_temp_488);
#line 737 "VectorModule.cs"
                    int* csharp2cuda_temp_482 = &(index);
#line 737 "VectorModule.cs"
                    int csharp2cuda_temp_483 = *(csharp2cuda_temp_482);
                    (*(csharp2cuda_temp_482) = csharp2cuda_i32_add(csharp2cuda_temp_483, blockDim.x));
                }
            }
#line 741 "VectorModule.cs"
            break;
#line 742 "VectorModule.cs"
        case 53:
#line 743 "VectorModule.cs"
#line 743 "VectorModule.cs"
            int csharp2cuda_temp_496 = (first)->count;
#line 743 "VectorModule.cs"
            bool csharp2cuda_temp_497 = mathblocks_set_vector_shape(output, csharp2cuda_temp_496);
            if ((!(csharp2cuda_temp_497)))
            {
#line 744 "VectorModule.cs"
                break;
            }
#line 745 "VectorModule.cs"
            __syncthreads();
#line 746 "VectorModule.cs"
            {
#line 746 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 746 "VectorModule.cs"
                    bool csharp2cuda_temp_500 = (output)->valid;
#line 746 "VectorModule.cs"
                    bool csharp2cuda_temp_501;
#line 746 "VectorModule.cs"
                    if (csharp2cuda_temp_500)
                    {
#line 746 "VectorModule.cs"
                        int csharp2cuda_temp_502 = (first)->count;
#line 746 "VectorModule.cs"
                        csharp2cuda_temp_501 = ((index) < (csharp2cuda_temp_502));
                    }
                    else
                    {
#line 746 "VectorModule.cs"
                        csharp2cuda_temp_501 = false;
                    }
                    if (!(csharp2cuda_temp_501))
                        break;
#line 747 "VectorModule.cs"
#line 747 "VectorModule.cs"
                    int* csharp2cuda_temp_503 = &((boolean_result)[index]);
#line 747 "VectorModule.cs"
                    bool csharp2cuda_temp_504 = (boolean_a)[index];
                    (*(csharp2cuda_temp_503) = (!(csharp2cuda_temp_504)));
#line 746 "VectorModule.cs"
                    int* csharp2cuda_temp_498 = &(index);
#line 746 "VectorModule.cs"
                    int csharp2cuda_temp_499 = *(csharp2cuda_temp_498);
                    (*(csharp2cuda_temp_498) = csharp2cuda_i32_add(csharp2cuda_temp_499, blockDim.x));
                }
            }
#line 748 "VectorModule.cs"
            break;
#line 749 "VectorModule.cs"
        case 56:
#line 750 "VectorModule.cs"
            if (((thread) == (0)))
#line 751 "VectorModule.cs"
            {
#line 752 "VectorModule.cs"
                int count = 0;
#line 754 "VectorModule.cs"
                {
#line 754 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 754 "VectorModule.cs"
                        int csharp2cuda_temp_506 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_506))))
                            break;
#line 755 "VectorModule.cs"
                        {
#line 756 "VectorModule.cs"
#line 756 "VectorModule.cs"
                            bool csharp2cuda_temp_507 = (boolean_a)[index];
                            if ((!(csharp2cuda_temp_507)))
                            {
#line 757 "VectorModule.cs"
                                goto csharp2cuda_for_continue_34;
                            }
#line 758 "VectorModule.cs"
                            if (mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(count)), ((long long)(1)))))
                            {
#line 759 "VectorModule.cs"
#line 759 "VectorModule.cs"
                                double* csharp2cuda_temp_508 = &((result)[count]);
                                (*(csharp2cuda_temp_508) = ((double)(index)));
                            }
#line 760 "VectorModule.cs"
#line 760 "VectorModule.cs"
                            int* csharp2cuda_temp_509 = &(count);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_509));
                        }
                        csharp2cuda_for_continue_34:
#line 754 "VectorModule.cs"
                        int* csharp2cuda_temp_505 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_505));
                    }
                }
#line 762 "VectorModule.cs"
#line 762 "VectorModule.cs"
                bool csharp2cuda_temp_510 = mathblocks_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_510)))
                {
#line 763 "VectorModule.cs"
                    break;
                }
            }
#line 765 "VectorModule.cs"
            break;
#line 766 "VectorModule.cs"
        default:
#line 767 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 767 "VectorModule.cs"
#line 767 "VectorModule.cs"
                int* csharp2cuda_temp_511 = &((output)->valid);
                (*(csharp2cuda_temp_511) = 0);
            }
#line 768 "VectorModule.cs"
            break;
    }
}