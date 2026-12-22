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

#line 117 "VectorModule.cs"
__device__ float mathblocks_compensated_absolute_sum(const float* values, int count);

#line 97 "VectorModule.cs"
__device__ float mathblocks_compensated_product_sum(
    const float* first,
    const float* second,
    int count);

#line 80 "VectorModule.cs"
__device__ float mathblocks_compensated_sum(const float* values, int count);

#line 259 "VectorModule.cs"
__device__ void mathblocks_copy_and_sort(
    const MathBlockSlot* input,
    MathBlockSlot* output);

#line 57 "VectorModule.cs"
__device__ float mathblocks_maximum(float first, float second);

#line 43 "VectorModule.cs"
__device__ float mathblocks_minimum(float first, float second);

#line 71 "VectorModule.cs"
__device__ bool mathblocks_nonnegative_integer(float value, int* result);

#line 292 "VectorModule.cs"
__device__ float mathblocks_quantile(
    const MathBlockSlot* input,
    MathBlockSlot* output,
    float probability);

#line 273 "VectorModule.cs"
__device__ float mathblocks_quantile_values(
    const float* values,
    int count,
    float* sorted,
    float probability);

#line 134 "VectorModule.cs"
__device__ void mathblocks_set_vector_shape(MathBlockSlot* output, int count);

#line 201 "VectorModule.cs"
__device__ void mathblocks_sort_copy_values(
    const float* source,
    int count,
    float* sorted);

#line 222 "VectorModule.cs"
__device__ void mathblocks_stable_index_order(const float* keys, int count, int* order, int* buffer);

#line 151 "VectorModule.cs"
__device__ float* mathblocks_stable_merge_sort(float* values, float* buffer, int count, bool descending);

#line 184 "VectorModule.cs"
__device__ void mathblocks_stable_sort_into(
    const float* values,
    int count,
    float* result,
    float* buffer,
    bool descending);

#line 334 "VectorModule.cs"
__device__ bool mathblocks_vector_arg_extreme_value(
    const float* values,
    int count,
    bool maximum,
    float* value);

#line 387 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 311 "VectorModule.cs"
__device__ bool mathblocks_vector_geometric_mean_value(
    const float* values,
    int count,
    float* logarithms,
    float* value);

#line 351 "VectorModule.cs"
__device__ float mathblocks_vector_rank_at(
    const float* values,
    int count,
    int position);

#line 367 "VectorModule.cs"
__device__ void mathblocks_vector_standardize_moments(
    const float* values,
    int count,
    float* mean,
    float* deviation);

#line 117 "VectorModule.cs"
__device__ float mathblocks_compensated_absolute_sum(const float* values, int count)
#line 119 "VectorModule.cs"
{
#line 120 "VectorModule.cs"
    float sum = 0.0f;
#line 121 "VectorModule.cs"
    float correction = 0.0f;
#line 122 "VectorModule.cs"
    {
#line 122 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 123 "VectorModule.cs"
            {
#line 124 "VectorModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 124 "VectorModule.cs"
                float value = fabsf(csharp2cuda_temp_1);
#line 125 "VectorModule.cs"
                float next = __fadd_rn(sum, value);
#line 126 "VectorModule.cs"
#line 126 "VectorModule.cs"
                float* csharp2cuda_temp_2 = &(correction);
#line 126 "VectorModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 126 "VectorModule.cs"
                float csharp2cuda_temp_4;
#line 126 "VectorModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
                {
#line 126 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(sum, next), value);
                }
                else
                {
#line 126 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 129 "VectorModule.cs"
#line 129 "VectorModule.cs"
                float* csharp2cuda_temp_5 = &(sum);
                (*(csharp2cuda_temp_5) = next);
            }
#line 122 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 131 "VectorModule.cs"
    return __fadd_rn(sum, correction);
}

#line 97 "VectorModule.cs"
__device__ float mathblocks_compensated_product_sum(
    const float* first,
    const float* second,
    int count)
#line 102 "VectorModule.cs"
{
#line 103 "VectorModule.cs"
    float sum = 0.0f;
#line 104 "VectorModule.cs"
    float correction = 0.0f;
#line 105 "VectorModule.cs"
    {
#line 105 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 106 "VectorModule.cs"
            {
#line 107 "VectorModule.cs"
                float csharp2cuda_temp_1 = (first)[index];
#line 107 "VectorModule.cs"
                float csharp2cuda_temp_2 = (second)[index];
#line 107 "VectorModule.cs"
                float value = __fmul_rn(csharp2cuda_temp_1, csharp2cuda_temp_2);
#line 108 "VectorModule.cs"
                float next = __fadd_rn(sum, value);
#line 109 "VectorModule.cs"
#line 109 "VectorModule.cs"
                float* csharp2cuda_temp_3 = &(correction);
#line 109 "VectorModule.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 109 "VectorModule.cs"
                float csharp2cuda_temp_5;
#line 109 "VectorModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
                {
#line 109 "VectorModule.cs"
                    csharp2cuda_temp_5 = __fadd_rn(__fsub_rn(sum, next), value);
                }
                else
                {
#line 109 "VectorModule.cs"
                    csharp2cuda_temp_5 = __fadd_rn(__fsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, csharp2cuda_temp_5));
#line 112 "VectorModule.cs"
#line 112 "VectorModule.cs"
                float* csharp2cuda_temp_6 = &(sum);
                (*(csharp2cuda_temp_6) = next);
            }
#line 105 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 114 "VectorModule.cs"
    return __fadd_rn(sum, correction);
}

#line 80 "VectorModule.cs"
__device__ float mathblocks_compensated_sum(const float* values, int count)
#line 82 "VectorModule.cs"
{
#line 83 "VectorModule.cs"
    float sum = 0.0f;
#line 84 "VectorModule.cs"
    float correction = 0.0f;
#line 85 "VectorModule.cs"
    {
#line 85 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 86 "VectorModule.cs"
            {
#line 87 "VectorModule.cs"
                float value = (values)[index];
#line 88 "VectorModule.cs"
                float next = __fadd_rn(sum, value);
#line 89 "VectorModule.cs"
#line 89 "VectorModule.cs"
                float* csharp2cuda_temp_1 = &(correction);
#line 89 "VectorModule.cs"
                float csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 89 "VectorModule.cs"
                float csharp2cuda_temp_3;
#line 89 "VectorModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
                {
#line 89 "VectorModule.cs"
                    csharp2cuda_temp_3 = __fadd_rn(__fsub_rn(sum, next), value);
                }
                else
                {
#line 89 "VectorModule.cs"
                    csharp2cuda_temp_3 = __fadd_rn(__fsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_1) = __fadd_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 92 "VectorModule.cs"
#line 92 "VectorModule.cs"
                float* csharp2cuda_temp_4 = &(sum);
                (*(csharp2cuda_temp_4) = next);
            }
#line 85 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 94 "VectorModule.cs"
    return __fadd_rn(sum, correction);
}

#line 259 "VectorModule.cs"
__device__ void mathblocks_copy_and_sort(
    const MathBlockSlot* input,
    MathBlockSlot* output)
#line 263 "VectorModule.cs"
{
#line 264 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_0 = (output)->scratch_pointer;
#line 264 "VectorModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_0));
#line 265 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_1 = (input)->data_pointer;
#line 265 "VectorModule.cs"
    const float* source = ((float*)(csharp2cuda_temp_1));
#line 266 "VectorModule.cs"
#line 266 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_2 = (output)->data_pointer;
    if (((csharp2cuda_temp_2) != (((unsigned long long)(0)))))
    {
#line 267 "VectorModule.cs"
#line 267 "VectorModule.cs"
        int csharp2cuda_temp_3 = (input)->count;
#line 267 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_4 = (output)->data_pointer;
        mathblocks_stable_sort_into(source, csharp2cuda_temp_3, ((float*)(csharp2cuda_temp_4)), scratch, false);
    }
    else
    {
#line 269 "VectorModule.cs"
#line 269 "VectorModule.cs"
        int csharp2cuda_temp_5 = (input)->count;
#line 269 "VectorModule.cs"
        int csharp2cuda_temp_6 = (input)->count;
        mathblocks_stable_sort_into(source, csharp2cuda_temp_5, scratch, csharp2cuda_pointer_add(scratch, csharp2cuda_temp_6), false);
    }
}

#line 57 "VectorModule.cs"
__device__ float mathblocks_maximum(float first, float second)
#line 59 "VectorModule.cs"
{
#line 60 "VectorModule.cs"
#line 60 "VectorModule.cs"
    bool csharp2cuda_temp_0;
#line 60 "VectorModule.cs"
    if (!(isnan(first)))
    {
#line 60 "VectorModule.cs"
        csharp2cuda_temp_0 = isnan(second);
    }
    else
    {
#line 60 "VectorModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 61 "VectorModule.cs"
        return mathblocks_quiet_nan();
    }
#line 62 "VectorModule.cs"
    if (((first) > (second)))
    {
#line 63 "VectorModule.cs"
        return first;
    }
#line 64 "VectorModule.cs"
    if (((second) > (first)))
    {
#line 65 "VectorModule.cs"
        return second;
    }
#line 66 "VectorModule.cs"
    if (((first) == (0.0f)))
    {
#line 67 "VectorModule.cs"
#line 67 "VectorModule.cs"
        float csharp2cuda_temp_1;
#line 67 "VectorModule.cs"
        if (signbit(((double)(first))))
        {
#line 67 "VectorModule.cs"
            csharp2cuda_temp_1 = second;
        }
        else
        {
#line 67 "VectorModule.cs"
            csharp2cuda_temp_1 = first;
        }
        return csharp2cuda_temp_1;
    }
#line 68 "VectorModule.cs"
    return first;
}

#line 43 "VectorModule.cs"
__device__ float mathblocks_minimum(float first, float second)
#line 45 "VectorModule.cs"
{
#line 46 "VectorModule.cs"
#line 46 "VectorModule.cs"
    bool csharp2cuda_temp_0;
#line 46 "VectorModule.cs"
    if (!(isnan(first)))
    {
#line 46 "VectorModule.cs"
        csharp2cuda_temp_0 = isnan(second);
    }
    else
    {
#line 46 "VectorModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 47 "VectorModule.cs"
        return mathblocks_quiet_nan();
    }
#line 48 "VectorModule.cs"
    if (((first) < (second)))
    {
#line 49 "VectorModule.cs"
        return first;
    }
#line 50 "VectorModule.cs"
    if (((second) < (first)))
    {
#line 51 "VectorModule.cs"
        return second;
    }
#line 52 "VectorModule.cs"
    if (((first) == (0.0f)))
    {
#line 53 "VectorModule.cs"
#line 53 "VectorModule.cs"
        float csharp2cuda_temp_1;
#line 53 "VectorModule.cs"
        if (signbit(((double)(first))))
        {
#line 53 "VectorModule.cs"
            csharp2cuda_temp_1 = first;
        }
        else
        {
#line 53 "VectorModule.cs"
            csharp2cuda_temp_1 = second;
        }
        return csharp2cuda_temp_1;
    }
#line 54 "VectorModule.cs"
    return first;
}

#line 71 "VectorModule.cs"
__device__ bool mathblocks_nonnegative_integer(float value, int* result)
#line 73 "VectorModule.cs"
{
#line 74 "VectorModule.cs"
#line 74 "VectorModule.cs"
    bool csharp2cuda_temp_0;
#line 74 "VectorModule.cs"
    if (!(((value) < (0.0f))))
    {
#line 74 "VectorModule.cs"
        csharp2cuda_temp_0 = ((value) > (2.1474836E+09f));
    }
    else
    {
#line 74 "VectorModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 74 "VectorModule.cs"
    bool csharp2cuda_temp_1;
#line 74 "VectorModule.cs"
    if (!(csharp2cuda_temp_0))
    {
#line 74 "VectorModule.cs"
        csharp2cuda_temp_1 = ((value) != (truncf(value)));
    }
    else
    {
#line 74 "VectorModule.cs"
        csharp2cuda_temp_1 = true;
    }
    if (csharp2cuda_temp_1)
    {
#line 75 "VectorModule.cs"
        return false;
    }
#line 76 "VectorModule.cs"
#line 76 "VectorModule.cs"
    int* csharp2cuda_temp_2 = result;
    (*(csharp2cuda_temp_2) = csharp2cuda_f64_to_i32(value));
#line 77 "VectorModule.cs"
    return true;
}

#line 292 "VectorModule.cs"
__device__ float mathblocks_quantile(
    const MathBlockSlot* input,
    MathBlockSlot* output,
    float probability)
#line 297 "VectorModule.cs"
{
#line 298 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_0 = (output)->scratch_pointer;
#line 298 "VectorModule.cs"
    float* sorted = ((float*)(csharp2cuda_temp_0));
#line 299 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_1 = (input)->data_pointer;
#line 299 "VectorModule.cs"
    const float* source = ((float*)(csharp2cuda_temp_1));
#line 300 "VectorModule.cs"
    int count = (input)->count;
#line 301 "VectorModule.cs"
    mathblocks_stable_sort_into(source, count, sorted, csharp2cuda_pointer_add(sorted, count), false);
#line 302 "VectorModule.cs"
    if (((count) == (1)))
    {
#line 303 "VectorModule.cs"
        return (sorted)[0];
    }
#line 304 "VectorModule.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(count, 1))));
#line 305 "VectorModule.cs"
    int lower = csharp2cuda_f64_to_i32(floorf(position));
#line 306 "VectorModule.cs"
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
#line 307 "VectorModule.cs"
    float weight = __fsub_rn(position, ((float)(lower)));
#line 308 "VectorModule.cs"
#line 308 "VectorModule.cs"
    float csharp2cuda_temp_2 = (sorted)[lower];
#line 308 "VectorModule.cs"
    float csharp2cuda_temp_3 = (sorted)[upper];
    return __fadd_rn(__fmul_rn(csharp2cuda_temp_2, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_3, weight));
}

#line 273 "VectorModule.cs"
__device__ float mathblocks_quantile_values(
    const float* values,
    int count,
    float* sorted,
    float probability)
#line 279 "VectorModule.cs"
{
#line 280 "VectorModule.cs"
    mathblocks_sort_copy_values(values, count, sorted);
#line 281 "VectorModule.cs"
    if (((count) == (1)))
    {
#line 282 "VectorModule.cs"
        return (sorted)[0];
    }
#line 283 "VectorModule.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(count, 1))));
#line 284 "VectorModule.cs"
    int lower = csharp2cuda_f64_to_i32(floorf(position));
#line 285 "VectorModule.cs"
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
#line 286 "VectorModule.cs"
    float weight = __fsub_rn(position, ((float)(lower)));
#line 287 "VectorModule.cs"
#line 287 "VectorModule.cs"
    float csharp2cuda_temp_0 = (sorted)[lower];
#line 287 "VectorModule.cs"
    float csharp2cuda_temp_1 = (sorted)[upper];
    return __fadd_rn(__fmul_rn(csharp2cuda_temp_0, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_1, weight));
}

#line 134 "VectorModule.cs"
__device__ void mathblocks_set_vector_shape(MathBlockSlot* output, int count)
#line 136 "VectorModule.cs"
{
#line 137 "VectorModule.cs"
#line 137 "VectorModule.cs"
    int* csharp2cuda_temp_0 = &((output)->rows);
    (*(csharp2cuda_temp_0) = count);
#line 138 "VectorModule.cs"
#line 138 "VectorModule.cs"
    int* csharp2cuda_temp_1 = &((output)->count);
    (*(csharp2cuda_temp_1) = count);
#line 139 "VectorModule.cs"
#line 139 "VectorModule.cs"
    bool csharp2cuda_temp_2;
#line 139 "VectorModule.cs"
    if (!(((count) < (0))))
    {
#line 139 "VectorModule.cs"
        int csharp2cuda_temp_3 = (output)->capacity;
#line 139 "VectorModule.cs"
        csharp2cuda_temp_2 = ((count) > (csharp2cuda_temp_3));
    }
    else
    {
#line 139 "VectorModule.cs"
        csharp2cuda_temp_2 = true;
    }
    if (csharp2cuda_temp_2)
#line 140 "VectorModule.cs"
    {
#line 141 "VectorModule.cs"
#line 141 "VectorModule.cs"
        int* csharp2cuda_temp_4 = &((output)->valid);
        (*(csharp2cuda_temp_4) = 0);
#line 142 "VectorModule.cs"
        return;
    }
}

#line 201 "VectorModule.cs"
__device__ void mathblocks_sort_copy_values(
    const float* source,
    int count,
    float* sorted)
#line 206 "VectorModule.cs"
{
#line 207 "VectorModule.cs"
    {
#line 207 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 208 "VectorModule.cs"
            {
#line 209 "VectorModule.cs"
                float value = (source)[index];
#line 210 "VectorModule.cs"
                int position = index;
#line 211 "VectorModule.cs"
                while (true)
                {
#line 211 "VectorModule.cs"
                    bool csharp2cuda_temp_1;
#line 211 "VectorModule.cs"
                    if (((position) > (0)))
                    {
#line 211 "VectorModule.cs"
                        float csharp2cuda_temp_2 = (sorted)[csharp2cuda_i32_sub(position, 1)];
#line 211 "VectorModule.cs"
                        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) > (value));
                    }
                    else
                    {
#line 211 "VectorModule.cs"
                        csharp2cuda_temp_1 = false;
                    }
                    if (!(csharp2cuda_temp_1))
                        break;
#line 212 "VectorModule.cs"
                    {
#line 213 "VectorModule.cs"
#line 213 "VectorModule.cs"
                        float* csharp2cuda_temp_3 = &((sorted)[position]);
#line 213 "VectorModule.cs"
                        float csharp2cuda_temp_4 = (sorted)[csharp2cuda_i32_sub(position, 1)];
                        (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 214 "VectorModule.cs"
#line 214 "VectorModule.cs"
                        int* csharp2cuda_temp_5 = &(position);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
                    }
                }
#line 216 "VectorModule.cs"
#line 216 "VectorModule.cs"
                float* csharp2cuda_temp_6 = &((sorted)[position]);
                (*(csharp2cuda_temp_6) = value);
            }
#line 207 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 222 "VectorModule.cs"
__device__ void mathblocks_stable_index_order(const float* keys, int count, int* order, int* buffer)
#line 224 "VectorModule.cs"
{
#line 225 "VectorModule.cs"
    {
#line 225 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 226 "VectorModule.cs"
#line 226 "VectorModule.cs"
            int* csharp2cuda_temp_1 = &((order)[index]);
            (*(csharp2cuda_temp_1) = index);
#line 225 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 227 "VectorModule.cs"
    int* source = order;
#line 228 "VectorModule.cs"
    int* target = buffer;
#line 229 "VectorModule.cs"
    {
#line 229 "VectorModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 230 "VectorModule.cs"
            {
#line 231 "VectorModule.cs"
                {
#line 231 "VectorModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 232 "VectorModule.cs"
                        {
#line 233 "VectorModule.cs"
                            int csharp2cuda_temp_6;
#line 233 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 233 "VectorModule.cs"
                                csharp2cuda_temp_6 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 233 "VectorModule.cs"
                                csharp2cuda_temp_6 = count;
                            }
#line 233 "VectorModule.cs"
                            int middle = csharp2cuda_temp_6;
#line 234 "VectorModule.cs"
                            int csharp2cuda_temp_7;
#line 234 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 234 "VectorModule.cs"
                                csharp2cuda_temp_7 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 234 "VectorModule.cs"
                                csharp2cuda_temp_7 = count;
                            }
#line 234 "VectorModule.cs"
                            int end = csharp2cuda_temp_7;
#line 235 "VectorModule.cs"
                            int left = start;
#line 236 "VectorModule.cs"
                            int right = middle;
#line 237 "VectorModule.cs"
                            int position = start;
#line 238 "VectorModule.cs"
                            while (true)
                            {
#line 238 "VectorModule.cs"
                                bool csharp2cuda_temp_8;
#line 238 "VectorModule.cs"
                                if (((left) < (middle)))
                                {
#line 238 "VectorModule.cs"
                                    csharp2cuda_temp_8 = ((right) < (end));
                                }
                                else
                                {
#line 238 "VectorModule.cs"
                                    csharp2cuda_temp_8 = false;
                                }
                                if (!(csharp2cuda_temp_8))
                                    break;
#line 239 "VectorModule.cs"
                                {
#line 240 "VectorModule.cs"
                                    int csharp2cuda_temp_9 = (source)[right];
#line 240 "VectorModule.cs"
                                    float csharp2cuda_temp_10 = (keys)[csharp2cuda_temp_9];
#line 240 "VectorModule.cs"
                                    int csharp2cuda_temp_11 = (source)[left];
#line 240 "VectorModule.cs"
                                    float csharp2cuda_temp_12 = (keys)[csharp2cuda_temp_11];
#line 240 "VectorModule.cs"
                                    bool take_right = ((csharp2cuda_temp_10) < (csharp2cuda_temp_12));
#line 241 "VectorModule.cs"
#line 241 "VectorModule.cs"
                                    int* csharp2cuda_temp_13 = &(position);
#line 241 "VectorModule.cs"
                                    int csharp2cuda_temp_14 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
#line 241 "VectorModule.cs"
                                    int* csharp2cuda_temp_15 = &((target)[csharp2cuda_temp_14]);
#line 241 "VectorModule.cs"
                                    int csharp2cuda_temp_16;
#line 241 "VectorModule.cs"
                                    if (take_right)
                                    {
#line 241 "VectorModule.cs"
                                        int* csharp2cuda_temp_17 = &(right);
#line 241 "VectorModule.cs"
                                        int csharp2cuda_temp_18 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_17));
#line 241 "VectorModule.cs"
                                        csharp2cuda_temp_16 = (source)[csharp2cuda_temp_18];
                                    }
                                    else
                                    {
#line 241 "VectorModule.cs"
                                        int* csharp2cuda_temp_19 = &(left);
#line 241 "VectorModule.cs"
                                        int csharp2cuda_temp_20 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_19));
#line 241 "VectorModule.cs"
                                        csharp2cuda_temp_16 = (source)[csharp2cuda_temp_20];
                                    }
                                    (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
                                }
                            }
#line 243 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 244 "VectorModule.cs"
#line 244 "VectorModule.cs"
                                int* csharp2cuda_temp_21 = &(position);
#line 244 "VectorModule.cs"
                                int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 244 "VectorModule.cs"
                                int* csharp2cuda_temp_23 = &((target)[csharp2cuda_temp_22]);
#line 244 "VectorModule.cs"
                                int* csharp2cuda_temp_24 = &(left);
#line 244 "VectorModule.cs"
                                int csharp2cuda_temp_25 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
#line 244 "VectorModule.cs"
                                int csharp2cuda_temp_26 = (source)[csharp2cuda_temp_25];
                                (*(csharp2cuda_temp_23) = csharp2cuda_temp_26);
                            }
#line 245 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 246 "VectorModule.cs"
#line 246 "VectorModule.cs"
                                int* csharp2cuda_temp_27 = &(position);
#line 246 "VectorModule.cs"
                                int csharp2cuda_temp_28 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 246 "VectorModule.cs"
                                int* csharp2cuda_temp_29 = &((target)[csharp2cuda_temp_28]);
#line 246 "VectorModule.cs"
                                int* csharp2cuda_temp_30 = &(right);
#line 246 "VectorModule.cs"
                                int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 246 "VectorModule.cs"
                                int csharp2cuda_temp_32 = (source)[csharp2cuda_temp_31];
                                (*(csharp2cuda_temp_29) = csharp2cuda_temp_32);
                            }
                        }
#line 231 "VectorModule.cs"
                        int* csharp2cuda_temp_4 = &(start);
#line 231 "VectorModule.cs"
                        int csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
                        (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(csharp2cuda_temp_5, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 248 "VectorModule.cs"
                int* sorted = target;
#line 249 "VectorModule.cs"
#line 249 "VectorModule.cs"
                int** csharp2cuda_temp_33 = &(target);
                (*(csharp2cuda_temp_33) = source);
#line 250 "VectorModule.cs"
#line 250 "VectorModule.cs"
                int** csharp2cuda_temp_34 = &(source);
                (*(csharp2cuda_temp_34) = sorted);
            }
#line 229 "VectorModule.cs"
            int* csharp2cuda_temp_2 = &(width);
#line 229 "VectorModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, width));
        }
    }
#line 252 "VectorModule.cs"
    if (((((void*)(source))) != (((void*)(order)))))
    {
#line 253 "VectorModule.cs"
        {
#line 253 "VectorModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 254 "VectorModule.cs"
#line 254 "VectorModule.cs"
                int* csharp2cuda_temp_36 = &((order)[index]);
#line 254 "VectorModule.cs"
                int csharp2cuda_temp_37 = (source)[index];
                (*(csharp2cuda_temp_36) = csharp2cuda_temp_37);
#line 253 "VectorModule.cs"
                int* csharp2cuda_temp_35 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
            }
        }
    }
}

#line 151 "VectorModule.cs"
__device__ float* mathblocks_stable_merge_sort(float* values, float* buffer, int count, bool descending)
#line 153 "VectorModule.cs"
{
#line 154 "VectorModule.cs"
    float* source = values;
#line 155 "VectorModule.cs"
    float* target = buffer;
#line 156 "VectorModule.cs"
    {
#line 156 "VectorModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 157 "VectorModule.cs"
            {
#line 158 "VectorModule.cs"
                {
#line 158 "VectorModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 159 "VectorModule.cs"
                        {
#line 160 "VectorModule.cs"
                            int csharp2cuda_temp_4;
#line 160 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 160 "VectorModule.cs"
                                csharp2cuda_temp_4 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 160 "VectorModule.cs"
                                csharp2cuda_temp_4 = count;
                            }
#line 160 "VectorModule.cs"
                            int middle = csharp2cuda_temp_4;
#line 161 "VectorModule.cs"
                            int csharp2cuda_temp_5;
#line 161 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 161 "VectorModule.cs"
                                csharp2cuda_temp_5 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 161 "VectorModule.cs"
                                csharp2cuda_temp_5 = count;
                            }
#line 161 "VectorModule.cs"
                            int end = csharp2cuda_temp_5;
#line 162 "VectorModule.cs"
                            int left = start;
#line 163 "VectorModule.cs"
                            int right = middle;
#line 164 "VectorModule.cs"
                            int position = start;
#line 165 "VectorModule.cs"
                            while (true)
                            {
#line 165 "VectorModule.cs"
                                bool csharp2cuda_temp_6;
#line 165 "VectorModule.cs"
                                if (((left) < (middle)))
                                {
#line 165 "VectorModule.cs"
                                    csharp2cuda_temp_6 = ((right) < (end));
                                }
                                else
                                {
#line 165 "VectorModule.cs"
                                    csharp2cuda_temp_6 = false;
                                }
                                if (!(csharp2cuda_temp_6))
                                    break;
#line 166 "VectorModule.cs"
                                {
#line 167 "VectorModule.cs"
                                    bool csharp2cuda_temp_7;
#line 167 "VectorModule.cs"
                                    if (descending)
                                    {
#line 167 "VectorModule.cs"
                                        float csharp2cuda_temp_8 = (source)[right];
#line 167 "VectorModule.cs"
                                        float csharp2cuda_temp_9 = (source)[left];
#line 167 "VectorModule.cs"
                                        csharp2cuda_temp_7 = ((csharp2cuda_temp_8) > (csharp2cuda_temp_9));
                                    }
                                    else
                                    {
#line 167 "VectorModule.cs"
                                        float csharp2cuda_temp_10 = (source)[right];
#line 167 "VectorModule.cs"
                                        float csharp2cuda_temp_11 = (source)[left];
#line 167 "VectorModule.cs"
                                        csharp2cuda_temp_7 = ((csharp2cuda_temp_10) < (csharp2cuda_temp_11));
                                    }
#line 167 "VectorModule.cs"
                                    bool take_right = csharp2cuda_temp_7;
#line 168 "VectorModule.cs"
#line 168 "VectorModule.cs"
                                    int* csharp2cuda_temp_12 = &(position);
#line 168 "VectorModule.cs"
                                    int csharp2cuda_temp_13 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 168 "VectorModule.cs"
                                    float* csharp2cuda_temp_14 = &((target)[csharp2cuda_temp_13]);
#line 168 "VectorModule.cs"
                                    float csharp2cuda_temp_15;
#line 168 "VectorModule.cs"
                                    if (take_right)
                                    {
#line 168 "VectorModule.cs"
                                        int* csharp2cuda_temp_16 = &(right);
#line 168 "VectorModule.cs"
                                        int csharp2cuda_temp_17 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
#line 168 "VectorModule.cs"
                                        csharp2cuda_temp_15 = (source)[csharp2cuda_temp_17];
                                    }
                                    else
                                    {
#line 168 "VectorModule.cs"
                                        int* csharp2cuda_temp_18 = &(left);
#line 168 "VectorModule.cs"
                                        int csharp2cuda_temp_19 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
#line 168 "VectorModule.cs"
                                        csharp2cuda_temp_15 = (source)[csharp2cuda_temp_19];
                                    }
                                    (*(csharp2cuda_temp_14) = csharp2cuda_temp_15);
                                }
                            }
#line 170 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 171 "VectorModule.cs"
#line 171 "VectorModule.cs"
                                int* csharp2cuda_temp_20 = &(position);
#line 171 "VectorModule.cs"
                                int csharp2cuda_temp_21 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_20));
#line 171 "VectorModule.cs"
                                float* csharp2cuda_temp_22 = &((target)[csharp2cuda_temp_21]);
#line 171 "VectorModule.cs"
                                int* csharp2cuda_temp_23 = &(left);
#line 171 "VectorModule.cs"
                                int csharp2cuda_temp_24 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_23));
#line 171 "VectorModule.cs"
                                float csharp2cuda_temp_25 = (source)[csharp2cuda_temp_24];
                                (*(csharp2cuda_temp_22) = csharp2cuda_temp_25);
                            }
#line 172 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 173 "VectorModule.cs"
#line 173 "VectorModule.cs"
                                int* csharp2cuda_temp_26 = &(position);
#line 173 "VectorModule.cs"
                                int csharp2cuda_temp_27 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_26));
#line 173 "VectorModule.cs"
                                float* csharp2cuda_temp_28 = &((target)[csharp2cuda_temp_27]);
#line 173 "VectorModule.cs"
                                int* csharp2cuda_temp_29 = &(right);
#line 173 "VectorModule.cs"
                                int csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
#line 173 "VectorModule.cs"
                                float csharp2cuda_temp_31 = (source)[csharp2cuda_temp_30];
                                (*(csharp2cuda_temp_28) = csharp2cuda_temp_31);
                            }
                        }
#line 158 "VectorModule.cs"
                        int* csharp2cuda_temp_2 = &(start);
#line 158 "VectorModule.cs"
                        int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                        (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 175 "VectorModule.cs"
                float* sorted = target;
#line 176 "VectorModule.cs"
#line 176 "VectorModule.cs"
                float** csharp2cuda_temp_32 = &(target);
                (*(csharp2cuda_temp_32) = source);
#line 177 "VectorModule.cs"
#line 177 "VectorModule.cs"
                float** csharp2cuda_temp_33 = &(source);
                (*(csharp2cuda_temp_33) = sorted);
            }
#line 156 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(width);
#line 156 "VectorModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, width));
        }
    }
#line 179 "VectorModule.cs"
    return source;
}

#line 184 "VectorModule.cs"
__device__ void mathblocks_stable_sort_into(
    const float* values,
    int count,
    float* result,
    float* buffer,
    bool descending)
#line 191 "VectorModule.cs"
{
#line 192 "VectorModule.cs"
    {
#line 192 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 193 "VectorModule.cs"
#line 193 "VectorModule.cs"
            float* csharp2cuda_temp_1 = &((result)[index]);
#line 193 "VectorModule.cs"
            float csharp2cuda_temp_2 = (values)[index];
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 192 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 194 "VectorModule.cs"
    float* sorted = mathblocks_stable_merge_sort(result, buffer, count, descending);
#line 195 "VectorModule.cs"
    if (((((void*)(sorted))) != (((void*)(result)))))
    {
#line 196 "VectorModule.cs"
        {
#line 196 "VectorModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 197 "VectorModule.cs"
#line 197 "VectorModule.cs"
                float* csharp2cuda_temp_4 = &((result)[index]);
#line 197 "VectorModule.cs"
                float csharp2cuda_temp_5 = (sorted)[index];
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 196 "VectorModule.cs"
                int* csharp2cuda_temp_3 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
            }
        }
    }
}

#line 334 "VectorModule.cs"
__device__ bool mathblocks_vector_arg_extreme_value(
    const float* values,
    int count,
    bool maximum,
    float* value)
#line 340 "VectorModule.cs"
{
#line 341 "VectorModule.cs"
    if (((count) <= (0)))
    {
#line 342 "VectorModule.cs"
        return false;
    }
#line 343 "VectorModule.cs"
    int selected = 0;
#line 344 "VectorModule.cs"
    {
#line 344 "VectorModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 345 "VectorModule.cs"
#line 345 "VectorModule.cs"
            bool csharp2cuda_temp_1;
#line 345 "VectorModule.cs"
            if (maximum)
            {
#line 345 "VectorModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
#line 345 "VectorModule.cs"
                float csharp2cuda_temp_3 = (values)[selected];
#line 345 "VectorModule.cs"
                csharp2cuda_temp_1 = ((csharp2cuda_temp_2) > (csharp2cuda_temp_3));
            }
            else
            {
#line 345 "VectorModule.cs"
                float csharp2cuda_temp_4 = (values)[index];
#line 345 "VectorModule.cs"
                float csharp2cuda_temp_5 = (values)[selected];
#line 345 "VectorModule.cs"
                csharp2cuda_temp_1 = ((csharp2cuda_temp_4) < (csharp2cuda_temp_5));
            }
            if (csharp2cuda_temp_1)
            {
#line 345 "VectorModule.cs"
#line 345 "VectorModule.cs"
                int* csharp2cuda_temp_6 = &(selected);
                (*(csharp2cuda_temp_6) = index);
            }
#line 344 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 346 "VectorModule.cs"
#line 346 "VectorModule.cs"
    float* csharp2cuda_temp_7 = value;
    (*(csharp2cuda_temp_7) = ((float)(selected)));
#line 347 "VectorModule.cs"
    return true;
}

#line 387 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 393 "VectorModule.cs"
{
#line 394 "VectorModule.cs"
    int thread = threadIdx.x;
#line 395 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 395 "VectorModule.cs"
    if (((input_count) > (0)))
    {
#line 395 "VectorModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 395 "VectorModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 395 "VectorModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 396 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 396 "VectorModule.cs"
    if (((input_count) > (1)))
    {
#line 396 "VectorModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 396 "VectorModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 396 "VectorModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 397 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 397 "VectorModule.cs"
    if (((input_count) > (2)))
    {
#line 397 "VectorModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 397 "VectorModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 397 "VectorModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 399 "VectorModule.cs"
    if (((thread) == (0)))
#line 400 "VectorModule.cs"
    {
#line 401 "VectorModule.cs"
#line 401 "VectorModule.cs"
        float* csharp2cuda_temp_3 = &((output)->scalar_value);
        (*(csharp2cuda_temp_3) = 0.0f);
#line 402 "VectorModule.cs"
#line 402 "VectorModule.cs"
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
        (*(csharp2cuda_temp_4) = 0);
#line 403 "VectorModule.cs"
#line 403 "VectorModule.cs"
        int* csharp2cuda_temp_5 = &((output)->rows);
        (*(csharp2cuda_temp_5) = 0);
#line 404 "VectorModule.cs"
#line 404 "VectorModule.cs"
        int* csharp2cuda_temp_6 = &((output)->count);
        (*(csharp2cuda_temp_6) = 0);
#line 405 "VectorModule.cs"
#line 405 "VectorModule.cs"
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 405 "VectorModule.cs"
        bool csharp2cuda_temp_8;
#line 405 "VectorModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 405 "VectorModule.cs"
            csharp2cuda_temp_8 = (first)->valid;
        }
        else
        {
#line 405 "VectorModule.cs"
            csharp2cuda_temp_8 = true;
        }
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 406 "VectorModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 407 "VectorModule.cs"
#line 407 "VectorModule.cs"
            int* csharp2cuda_temp_9 = &((output)->valid);
#line 407 "VectorModule.cs"
            bool csharp2cuda_temp_10 = (output)->valid;
#line 407 "VectorModule.cs"
            bool csharp2cuda_temp_11;
#line 407 "VectorModule.cs"
            if (csharp2cuda_temp_10)
            {
#line 407 "VectorModule.cs"
                csharp2cuda_temp_11 = (second)->valid;
            }
            else
            {
#line 407 "VectorModule.cs"
                csharp2cuda_temp_11 = false;
            }
            (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
        }
#line 408 "VectorModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 409 "VectorModule.cs"
#line 409 "VectorModule.cs"
            int* csharp2cuda_temp_12 = &((output)->valid);
#line 409 "VectorModule.cs"
            bool csharp2cuda_temp_13 = (output)->valid;
#line 409 "VectorModule.cs"
            bool csharp2cuda_temp_14;
#line 409 "VectorModule.cs"
            if (csharp2cuda_temp_13)
            {
#line 409 "VectorModule.cs"
                csharp2cuda_temp_14 = (third)->valid;
            }
            else
            {
#line 409 "VectorModule.cs"
                csharp2cuda_temp_14 = false;
            }
            (*(csharp2cuda_temp_12) = csharp2cuda_temp_14);
        }
    }
#line 411 "VectorModule.cs"
    __syncthreads();
#line 412 "VectorModule.cs"
#line 412 "VectorModule.cs"
    bool csharp2cuda_temp_15 = (output)->valid;
    if ((!(csharp2cuda_temp_15)))
    {
#line 413 "VectorModule.cs"
        return;
    }
#line 415 "VectorModule.cs"
    float* csharp2cuda_temp_16;
#line 415 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 415 "VectorModule.cs"
        csharp2cuda_temp_16 = ((float*)(nullptr));
    }
    else
    {
#line 415 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_17 = (first)->data_pointer;
#line 415 "VectorModule.cs"
        csharp2cuda_temp_16 = ((float*)(csharp2cuda_temp_17));
    }
#line 415 "VectorModule.cs"
    const float* a = csharp2cuda_temp_16;
#line 416 "VectorModule.cs"
    float* csharp2cuda_temp_18;
#line 416 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 416 "VectorModule.cs"
        csharp2cuda_temp_18 = ((float*)(nullptr));
    }
    else
    {
#line 416 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_19 = (second)->data_pointer;
#line 416 "VectorModule.cs"
        csharp2cuda_temp_18 = ((float*)(csharp2cuda_temp_19));
    }
#line 416 "VectorModule.cs"
    const float* b = csharp2cuda_temp_18;
#line 417 "VectorModule.cs"
    float* csharp2cuda_temp_20;
#line 417 "VectorModule.cs"
    if (((((void*)(third))) == (((void*)(nullptr)))))
    {
#line 417 "VectorModule.cs"
        csharp2cuda_temp_20 = ((float*)(nullptr));
    }
    else
    {
#line 417 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_21 = (third)->data_pointer;
#line 417 "VectorModule.cs"
        csharp2cuda_temp_20 = ((float*)(csharp2cuda_temp_21));
    }
#line 417 "VectorModule.cs"
    const float* c = csharp2cuda_temp_20;
#line 418 "VectorModule.cs"
    int* csharp2cuda_temp_22;
#line 418 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 418 "VectorModule.cs"
        csharp2cuda_temp_22 = ((int*)(nullptr));
    }
    else
    {
#line 418 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_23 = (first)->data_pointer;
#line 418 "VectorModule.cs"
        csharp2cuda_temp_22 = ((int*)(csharp2cuda_temp_23));
    }
#line 418 "VectorModule.cs"
    const int* boolean_a = csharp2cuda_temp_22;
#line 419 "VectorModule.cs"
    int* csharp2cuda_temp_24;
#line 419 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 419 "VectorModule.cs"
        csharp2cuda_temp_24 = ((int*)(nullptr));
    }
    else
    {
#line 419 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_25 = (second)->data_pointer;
#line 419 "VectorModule.cs"
        csharp2cuda_temp_24 = ((int*)(csharp2cuda_temp_25));
    }
#line 419 "VectorModule.cs"
    const int* boolean_b = csharp2cuda_temp_24;
#line 420 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_26 = (output)->data_pointer;
#line 420 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_27;
#line 420 "VectorModule.cs"
    if (((csharp2cuda_temp_26) != (((unsigned long long)(0)))))
    {
#line 420 "VectorModule.cs"
        csharp2cuda_temp_27 = (output)->data_pointer;
    }
    else
    {
#line 420 "VectorModule.cs"
        csharp2cuda_temp_27 = (output)->scratch_pointer;
    }
#line 420 "VectorModule.cs"
    float* result = ((float*)(csharp2cuda_temp_27));
#line 423 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_28 = (output)->data_pointer;
#line 423 "VectorModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_28));
#line 425 "VectorModule.cs"
    switch (opcode)
    {
#line 427 "VectorModule.cs"
        case 0:
#line 428 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 428 "VectorModule.cs"
#line 428 "VectorModule.cs"
                int csharp2cuda_temp_29 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_29);
            }
#line 429 "VectorModule.cs"
            __syncthreads();
#line 430 "VectorModule.cs"
            {
#line 430 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 430 "VectorModule.cs"
                    bool csharp2cuda_temp_32 = (output)->valid;
#line 430 "VectorModule.cs"
                    bool csharp2cuda_temp_33;
#line 430 "VectorModule.cs"
                    if (csharp2cuda_temp_32)
                    {
#line 430 "VectorModule.cs"
                        int csharp2cuda_temp_34 = (first)->count;
#line 430 "VectorModule.cs"
                        csharp2cuda_temp_33 = ((index) < (csharp2cuda_temp_34));
                    }
                    else
                    {
#line 430 "VectorModule.cs"
                        csharp2cuda_temp_33 = false;
                    }
                    if (!(csharp2cuda_temp_33))
                        break;
#line 431 "VectorModule.cs"
                    {
#line 434 "VectorModule.cs"
                        float csharp2cuda_temp_35 = (a)[index];
#line 434 "VectorModule.cs"
                        float value = fabsf(csharp2cuda_temp_35);
#line 435 "VectorModule.cs"
#line 435 "VectorModule.cs"
                        float* csharp2cuda_temp_36 = &((result)[index]);
                        (*(csharp2cuda_temp_36) = value);
#line 436 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 436 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 430 "VectorModule.cs"
                    int* csharp2cuda_temp_30 = &(index);
#line 430 "VectorModule.cs"
                    int csharp2cuda_temp_31 = *(csharp2cuda_temp_30);
                    (*(csharp2cuda_temp_30) = csharp2cuda_i32_add(csharp2cuda_temp_31, blockDim.x));
                }
            }
#line 438 "VectorModule.cs"
            break;
#line 439 "VectorModule.cs"
        case 1:
#line 440 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 440 "VectorModule.cs"
#line 440 "VectorModule.cs"
                int csharp2cuda_temp_37 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_37);
            }
#line 441 "VectorModule.cs"
            __syncthreads();
#line 442 "VectorModule.cs"
            {
#line 442 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 442 "VectorModule.cs"
                    bool csharp2cuda_temp_40 = (output)->valid;
#line 442 "VectorModule.cs"
                    bool csharp2cuda_temp_41;
#line 442 "VectorModule.cs"
                    if (csharp2cuda_temp_40)
                    {
#line 442 "VectorModule.cs"
                        int csharp2cuda_temp_42 = (first)->count;
#line 442 "VectorModule.cs"
                        csharp2cuda_temp_41 = ((index) < (csharp2cuda_temp_42));
                    }
                    else
                    {
#line 442 "VectorModule.cs"
                        csharp2cuda_temp_41 = false;
                    }
                    if (!(csharp2cuda_temp_41))
                        break;
#line 443 "VectorModule.cs"
                    {
#line 444 "VectorModule.cs"
#line 444 "VectorModule.cs"
                        float* csharp2cuda_temp_43 = &((result)[index]);
#line 444 "VectorModule.cs"
                        float csharp2cuda_temp_44 = (a)[index];
#line 444 "VectorModule.cs"
                        float csharp2cuda_temp_45 = (second)->scalar_value;
                        (*(csharp2cuda_temp_43) = __fadd_rn(csharp2cuda_temp_44, csharp2cuda_temp_45));
#line 446 "VectorModule.cs"
#line 446 "VectorModule.cs"
                        float csharp2cuda_temp_46 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_46))))
                        {
#line 446 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 442 "VectorModule.cs"
                    int* csharp2cuda_temp_38 = &(index);
#line 442 "VectorModule.cs"
                    int csharp2cuda_temp_39 = *(csharp2cuda_temp_38);
                    (*(csharp2cuda_temp_38) = csharp2cuda_i32_add(csharp2cuda_temp_39, blockDim.x));
                }
            }
#line 448 "VectorModule.cs"
            break;
#line 449 "VectorModule.cs"
        case 2:
        case 9:
        case 26:
        case 47:
#line 453 "VectorModule.cs"
            if (((thread) == (0)))
#line 454 "VectorModule.cs"
            {
#line 455 "VectorModule.cs"
#line 455 "VectorModule.cs"
                int csharp2cuda_temp_47 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_47);
#line 456 "VectorModule.cs"
#line 456 "VectorModule.cs"
                int csharp2cuda_temp_48 = (first)->count;
#line 456 "VectorModule.cs"
                int csharp2cuda_temp_49 = (second)->count;
                if (((csharp2cuda_temp_48) != (csharp2cuda_temp_49)))
                {
#line 456 "VectorModule.cs"
#line 456 "VectorModule.cs"
                    int* csharp2cuda_temp_50 = &((output)->valid);
                    (*(csharp2cuda_temp_50) = 0);
                }
            }
#line 458 "VectorModule.cs"
            __syncthreads();
#line 459 "VectorModule.cs"
            {
#line 459 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 459 "VectorModule.cs"
                    bool csharp2cuda_temp_53 = (output)->valid;
#line 459 "VectorModule.cs"
                    bool csharp2cuda_temp_54;
#line 459 "VectorModule.cs"
                    if (csharp2cuda_temp_53)
                    {
#line 459 "VectorModule.cs"
                        int csharp2cuda_temp_55 = (first)->count;
#line 459 "VectorModule.cs"
                        csharp2cuda_temp_54 = ((index) < (csharp2cuda_temp_55));
                    }
                    else
                    {
#line 459 "VectorModule.cs"
                        csharp2cuda_temp_54 = false;
                    }
                    if (!(csharp2cuda_temp_54))
                        break;
#line 460 "VectorModule.cs"
                    {
#line 461 "VectorModule.cs"
                        float csharp2cuda_temp_56;
#line 461 "VectorModule.cs"
                        if (((opcode) == (2)))
                        {
#line 461 "VectorModule.cs"
                            float csharp2cuda_temp_57 = (a)[index];
#line 461 "VectorModule.cs"
                            float csharp2cuda_temp_58 = (b)[index];
#line 461 "VectorModule.cs"
                            csharp2cuda_temp_56 = __fadd_rn(csharp2cuda_temp_57, csharp2cuda_temp_58);
                        }
                        else
                        {
#line 462 "VectorModule.cs"
                            float csharp2cuda_temp_59;
#line 462 "VectorModule.cs"
                            if (((opcode) == (9)))
                            {
#line 462 "VectorModule.cs"
                                float csharp2cuda_temp_60 = (a)[index];
#line 462 "VectorModule.cs"
                                float csharp2cuda_temp_61 = (b)[index];
#line 462 "VectorModule.cs"
                                csharp2cuda_temp_59 = __fdiv_rn(csharp2cuda_temp_60, csharp2cuda_temp_61);
                            }
                            else
                            {
#line 463 "VectorModule.cs"
                                float csharp2cuda_temp_62;
#line 463 "VectorModule.cs"
                                if (((opcode) == (26)))
                                {
#line 463 "VectorModule.cs"
                                    float csharp2cuda_temp_63 = (a)[index];
#line 463 "VectorModule.cs"
                                    float csharp2cuda_temp_64 = (b)[index];
#line 463 "VectorModule.cs"
                                    csharp2cuda_temp_62 = __fmul_rn(csharp2cuda_temp_63, csharp2cuda_temp_64);
                                }
                                else
                                {
#line 464 "VectorModule.cs"
                                    float csharp2cuda_temp_65 = (a)[index];
#line 464 "VectorModule.cs"
                                    float csharp2cuda_temp_66 = (b)[index];
#line 463 "VectorModule.cs"
                                    csharp2cuda_temp_62 = __fsub_rn(csharp2cuda_temp_65, csharp2cuda_temp_66);
                                }
#line 462 "VectorModule.cs"
                                csharp2cuda_temp_59 = csharp2cuda_temp_62;
                            }
#line 461 "VectorModule.cs"
                            csharp2cuda_temp_56 = csharp2cuda_temp_59;
                        }
#line 461 "VectorModule.cs"
                        float value = csharp2cuda_temp_56;
#line 465 "VectorModule.cs"
#line 465 "VectorModule.cs"
                        float* csharp2cuda_temp_67 = &((result)[index]);
                        (*(csharp2cuda_temp_67) = value);
#line 467 "VectorModule.cs"
#line 467 "VectorModule.cs"
                        bool csharp2cuda_temp_68;
#line 467 "VectorModule.cs"
                        if (((opcode) == (9)))
                        {
#line 467 "VectorModule.cs"
                            float csharp2cuda_temp_69 = (a)[index];
#line 467 "VectorModule.cs"
                            bool csharp2cuda_temp_70;
#line 467 "VectorModule.cs"
                            if (!((!(isfinite(csharp2cuda_temp_69)))))
                            {
#line 467 "VectorModule.cs"
                                float csharp2cuda_temp_71 = (b)[index];
#line 467 "VectorModule.cs"
                                csharp2cuda_temp_70 = (!(isfinite(csharp2cuda_temp_71)));
                            }
                            else
                            {
#line 467 "VectorModule.cs"
                                csharp2cuda_temp_70 = true;
                            }
#line 467 "VectorModule.cs"
                            csharp2cuda_temp_68 = csharp2cuda_temp_70;
                        }
                        else
                        {
#line 467 "VectorModule.cs"
                            csharp2cuda_temp_68 = false;
                        }
#line 467 "VectorModule.cs"
                        bool csharp2cuda_temp_72;
#line 467 "VectorModule.cs"
                        if (!(csharp2cuda_temp_68))
                        {
#line 467 "VectorModule.cs"
                            csharp2cuda_temp_72 = (!(isfinite(value)));
                        }
                        else
                        {
#line 467 "VectorModule.cs"
                            csharp2cuda_temp_72 = true;
                        }
                        if (csharp2cuda_temp_72)
                        {
#line 468 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 459 "VectorModule.cs"
                    int* csharp2cuda_temp_51 = &(index);
#line 459 "VectorModule.cs"
                    int csharp2cuda_temp_52 = *(csharp2cuda_temp_51);
                    (*(csharp2cuda_temp_51) = csharp2cuda_i32_add(csharp2cuda_temp_52, blockDim.x));
                }
            }
#line 470 "VectorModule.cs"
            break;
#line 471 "VectorModule.cs"
        case 3:
#line 472 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 472 "VectorModule.cs"
#line 472 "VectorModule.cs"
                int csharp2cuda_temp_73 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_73, 1));
            }
#line 473 "VectorModule.cs"
            __syncthreads();
#line 474 "VectorModule.cs"
            {
#line 474 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 474 "VectorModule.cs"
                    bool csharp2cuda_temp_76 = (output)->valid;
#line 474 "VectorModule.cs"
                    bool csharp2cuda_temp_77;
#line 474 "VectorModule.cs"
                    if (csharp2cuda_temp_76)
                    {
#line 474 "VectorModule.cs"
                        int csharp2cuda_temp_78 = (first)->count;
#line 474 "VectorModule.cs"
                        csharp2cuda_temp_77 = ((index) < (csharp2cuda_temp_78));
                    }
                    else
                    {
#line 474 "VectorModule.cs"
                        csharp2cuda_temp_77 = false;
                    }
                    if (!(csharp2cuda_temp_77))
                        break;
#line 475 "VectorModule.cs"
                    {
#line 476 "VectorModule.cs"
#line 476 "VectorModule.cs"
                        float* csharp2cuda_temp_79 = &((result)[index]);
#line 476 "VectorModule.cs"
                        float csharp2cuda_temp_80 = (a)[index];
                        (*(csharp2cuda_temp_79) = csharp2cuda_temp_80);
#line 477 "VectorModule.cs"
#line 477 "VectorModule.cs"
                        float csharp2cuda_temp_81 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_81))))
                        {
#line 477 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 474 "VectorModule.cs"
                    int* csharp2cuda_temp_74 = &(index);
#line 474 "VectorModule.cs"
                    int csharp2cuda_temp_75 = *(csharp2cuda_temp_74);
                    (*(csharp2cuda_temp_74) = csharp2cuda_i32_add(csharp2cuda_temp_75, blockDim.x));
                }
            }
#line 479 "VectorModule.cs"
#line 479 "VectorModule.cs"
            bool csharp2cuda_temp_82;
#line 479 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 479 "VectorModule.cs"
                csharp2cuda_temp_82 = (output)->valid;
            }
            else
            {
#line 479 "VectorModule.cs"
                csharp2cuda_temp_82 = false;
            }
            if (csharp2cuda_temp_82)
#line 480 "VectorModule.cs"
            {
#line 481 "VectorModule.cs"
#line 481 "VectorModule.cs"
                int csharp2cuda_temp_83 = (first)->count;
#line 481 "VectorModule.cs"
                float* csharp2cuda_temp_84 = &((result)[csharp2cuda_temp_83]);
#line 481 "VectorModule.cs"
                float csharp2cuda_temp_85 = (second)->scalar_value;
                (*(csharp2cuda_temp_84) = csharp2cuda_temp_85);
#line 482 "VectorModule.cs"
#line 482 "VectorModule.cs"
                float csharp2cuda_temp_86 = (second)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_86))))
                {
#line 482 "VectorModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 484 "VectorModule.cs"
            break;
#line 485 "VectorModule.cs"
        case 4:
        case 5:
#line 487 "VectorModule.cs"
#line 487 "VectorModule.cs"
            bool csharp2cuda_temp_87;
#line 487 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 488 "VectorModule.cs"
                int csharp2cuda_temp_88 = (first)->count;
#line 488 "VectorModule.cs"
                float* csharp2cuda_temp_89 = &((output)->scalar_value);
#line 488 "VectorModule.cs"
                bool csharp2cuda_temp_90 = mathblocks_vector_arg_extreme_value(a, csharp2cuda_temp_88, ((opcode) == (4)), csharp2cuda_temp_89);
#line 487 "VectorModule.cs"
                csharp2cuda_temp_87 = (!(csharp2cuda_temp_90));
            }
            else
            {
#line 487 "VectorModule.cs"
                csharp2cuda_temp_87 = false;
            }
            if (csharp2cuda_temp_87)
            {
#line 489 "VectorModule.cs"
#line 489 "VectorModule.cs"
                int* csharp2cuda_temp_91 = &((output)->valid);
                (*(csharp2cuda_temp_91) = 0);
            }
#line 490 "VectorModule.cs"
            break;
#line 491 "VectorModule.cs"
        case 6:
#line 492 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 492 "VectorModule.cs"
#line 492 "VectorModule.cs"
                int csharp2cuda_temp_92 = (first)->count;
#line 492 "VectorModule.cs"
                int csharp2cuda_temp_93 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_92, csharp2cuda_temp_93));
            }
#line 493 "VectorModule.cs"
            __syncthreads();
#line 494 "VectorModule.cs"
            {
#line 494 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 494 "VectorModule.cs"
                    bool csharp2cuda_temp_96 = (output)->valid;
#line 494 "VectorModule.cs"
                    bool csharp2cuda_temp_97;
#line 494 "VectorModule.cs"
                    if (csharp2cuda_temp_96)
                    {
#line 494 "VectorModule.cs"
                        int csharp2cuda_temp_98 = (first)->count;
#line 494 "VectorModule.cs"
                        csharp2cuda_temp_97 = ((index) < (csharp2cuda_temp_98));
                    }
                    else
                    {
#line 494 "VectorModule.cs"
                        csharp2cuda_temp_97 = false;
                    }
                    if (!(csharp2cuda_temp_97))
                        break;
#line 495 "VectorModule.cs"
                    {
#line 496 "VectorModule.cs"
#line 496 "VectorModule.cs"
                        float* csharp2cuda_temp_99 = &((result)[index]);
#line 496 "VectorModule.cs"
                        float csharp2cuda_temp_100 = (a)[index];
                        (*(csharp2cuda_temp_99) = csharp2cuda_temp_100);
#line 497 "VectorModule.cs"
#line 497 "VectorModule.cs"
                        float csharp2cuda_temp_101 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_101))))
                        {
#line 497 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 494 "VectorModule.cs"
                    int* csharp2cuda_temp_94 = &(index);
#line 494 "VectorModule.cs"
                    int csharp2cuda_temp_95 = *(csharp2cuda_temp_94);
                    (*(csharp2cuda_temp_94) = csharp2cuda_i32_add(csharp2cuda_temp_95, blockDim.x));
                }
            }
#line 499 "VectorModule.cs"
            {
#line 499 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 499 "VectorModule.cs"
                    bool csharp2cuda_temp_104 = (output)->valid;
#line 499 "VectorModule.cs"
                    bool csharp2cuda_temp_105;
#line 499 "VectorModule.cs"
                    if (csharp2cuda_temp_104)
                    {
#line 499 "VectorModule.cs"
                        int csharp2cuda_temp_106 = (second)->count;
#line 499 "VectorModule.cs"
                        csharp2cuda_temp_105 = ((index) < (csharp2cuda_temp_106));
                    }
                    else
                    {
#line 499 "VectorModule.cs"
                        csharp2cuda_temp_105 = false;
                    }
                    if (!(csharp2cuda_temp_105))
                        break;
#line 500 "VectorModule.cs"
                    {
#line 501 "VectorModule.cs"
#line 501 "VectorModule.cs"
                        int csharp2cuda_temp_107 = (first)->count;
#line 501 "VectorModule.cs"
                        float* csharp2cuda_temp_108 = &((result)[csharp2cuda_i32_add(csharp2cuda_temp_107, index)]);
#line 501 "VectorModule.cs"
                        float csharp2cuda_temp_109 = (b)[index];
                        (*(csharp2cuda_temp_108) = csharp2cuda_temp_109);
#line 502 "VectorModule.cs"
#line 502 "VectorModule.cs"
                        float csharp2cuda_temp_110 = (b)[index];
                        if ((!(isfinite(csharp2cuda_temp_110))))
                        {
#line 502 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 499 "VectorModule.cs"
                    int* csharp2cuda_temp_102 = &(index);
#line 499 "VectorModule.cs"
                    int csharp2cuda_temp_103 = *(csharp2cuda_temp_102);
                    (*(csharp2cuda_temp_102) = csharp2cuda_i32_add(csharp2cuda_temp_103, blockDim.x));
                }
            }
#line 504 "VectorModule.cs"
            break;
#line 505 "VectorModule.cs"
        case 7:
#line 506 "VectorModule.cs"
            if (((thread) == (0)))
#line 507 "VectorModule.cs"
            {
#line 508 "VectorModule.cs"
#line 508 "VectorModule.cs"
                int csharp2cuda_temp_111 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_111);
#line 509 "VectorModule.cs"
                float product = 1.0f;
#line 510 "VectorModule.cs"
                {
#line 510 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 510 "VectorModule.cs"
                        bool csharp2cuda_temp_113 = (output)->valid;
#line 510 "VectorModule.cs"
                        bool csharp2cuda_temp_114;
#line 510 "VectorModule.cs"
                        if (csharp2cuda_temp_113)
                        {
#line 510 "VectorModule.cs"
                            int csharp2cuda_temp_115 = (first)->count;
#line 510 "VectorModule.cs"
                            csharp2cuda_temp_114 = ((index) < (csharp2cuda_temp_115));
                        }
                        else
                        {
#line 510 "VectorModule.cs"
                            csharp2cuda_temp_114 = false;
                        }
                        if (!(csharp2cuda_temp_114))
                            break;
#line 511 "VectorModule.cs"
                        {
#line 512 "VectorModule.cs"
#line 512 "VectorModule.cs"
                            float* csharp2cuda_temp_116 = &(product);
#line 512 "VectorModule.cs"
                            float csharp2cuda_temp_117 = *(csharp2cuda_temp_116);
#line 512 "VectorModule.cs"
                            float csharp2cuda_temp_118 = (a)[index];
                            (*(csharp2cuda_temp_116) = __fmul_rn(csharp2cuda_temp_117, csharp2cuda_temp_118));
#line 513 "VectorModule.cs"
#line 513 "VectorModule.cs"
                            float* csharp2cuda_temp_119 = &((result)[index]);
                            (*(csharp2cuda_temp_119) = product);
#line 514 "VectorModule.cs"
                            if ((!(isfinite(product))))
                            {
#line 514 "VectorModule.cs"
#line 514 "VectorModule.cs"
                                int* csharp2cuda_temp_120 = &((output)->valid);
                                (*(csharp2cuda_temp_120) = 0);
                            }
                        }
#line 510 "VectorModule.cs"
                        int* csharp2cuda_temp_112 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_112));
                    }
                }
            }
#line 517 "VectorModule.cs"
            break;
#line 518 "VectorModule.cs"
        case 8:
#line 519 "VectorModule.cs"
            if (((thread) == (0)))
#line 520 "VectorModule.cs"
            {
#line 521 "VectorModule.cs"
#line 521 "VectorModule.cs"
                int csharp2cuda_temp_121 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_121);
#line 522 "VectorModule.cs"
                float sum = 0.0f;
#line 523 "VectorModule.cs"
                {
#line 523 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 523 "VectorModule.cs"
                        bool csharp2cuda_temp_123 = (output)->valid;
#line 523 "VectorModule.cs"
                        bool csharp2cuda_temp_124;
#line 523 "VectorModule.cs"
                        if (csharp2cuda_temp_123)
                        {
#line 523 "VectorModule.cs"
                            int csharp2cuda_temp_125 = (first)->count;
#line 523 "VectorModule.cs"
                            csharp2cuda_temp_124 = ((index) < (csharp2cuda_temp_125));
                        }
                        else
                        {
#line 523 "VectorModule.cs"
                            csharp2cuda_temp_124 = false;
                        }
                        if (!(csharp2cuda_temp_124))
                            break;
#line 524 "VectorModule.cs"
                        {
#line 525 "VectorModule.cs"
#line 525 "VectorModule.cs"
                            float* csharp2cuda_temp_126 = &(sum);
#line 525 "VectorModule.cs"
                            float csharp2cuda_temp_127 = *(csharp2cuda_temp_126);
#line 525 "VectorModule.cs"
                            float csharp2cuda_temp_128 = (a)[index];
                            (*(csharp2cuda_temp_126) = __fadd_rn(csharp2cuda_temp_127, csharp2cuda_temp_128));
#line 526 "VectorModule.cs"
#line 526 "VectorModule.cs"
                            float* csharp2cuda_temp_129 = &((result)[index]);
                            (*(csharp2cuda_temp_129) = sum);
#line 527 "VectorModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 527 "VectorModule.cs"
#line 527 "VectorModule.cs"
                                int* csharp2cuda_temp_130 = &((output)->valid);
                                (*(csharp2cuda_temp_130) = 0);
                            }
                        }
#line 523 "VectorModule.cs"
                        int* csharp2cuda_temp_122 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_122));
                    }
                }
            }
#line 530 "VectorModule.cs"
            break;
#line 531 "VectorModule.cs"
        case 10:
#line 532 "VectorModule.cs"
            if (((thread) == (0)))
#line 533 "VectorModule.cs"
            {
#line 534 "VectorModule.cs"
#line 534 "VectorModule.cs"
                int csharp2cuda_temp_131 = (first)->count;
#line 534 "VectorModule.cs"
                int csharp2cuda_temp_132 = (second)->count;
                if (((csharp2cuda_temp_131) != (csharp2cuda_temp_132)))
                {
#line 534 "VectorModule.cs"
#line 534 "VectorModule.cs"
                    int* csharp2cuda_temp_133 = &((output)->valid);
                    (*(csharp2cuda_temp_133) = 0);
                }
                else
#line 536 "VectorModule.cs"
                {
#line 537 "VectorModule.cs"
#line 537 "VectorModule.cs"
                    float* csharp2cuda_temp_134 = &((output)->scalar_value);
#line 537 "VectorModule.cs"
                    int csharp2cuda_temp_135 = (first)->count;
#line 537 "VectorModule.cs"
                    float csharp2cuda_temp_136 = mathblocks_compensated_product_sum(a, b, csharp2cuda_temp_135);
                    (*(csharp2cuda_temp_134) = csharp2cuda_temp_136);
#line 538 "VectorModule.cs"
#line 538 "VectorModule.cs"
                    float csharp2cuda_temp_137 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_137))))
                    {
#line 538 "VectorModule.cs"
#line 538 "VectorModule.cs"
                        int* csharp2cuda_temp_138 = &((output)->valid);
                        (*(csharp2cuda_temp_138) = 0);
                    }
                }
            }
#line 541 "VectorModule.cs"
            break;
#line 542 "VectorModule.cs"
        case 11:
        case 15:
        case 20:
#line 545 "VectorModule.cs"
            if (((thread) == (0)))
#line 546 "VectorModule.cs"
            {
#line 547 "VectorModule.cs"
#line 547 "VectorModule.cs"
                int csharp2cuda_temp_139 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_139);
#line 548 "VectorModule.cs"
#line 548 "VectorModule.cs"
                int csharp2cuda_temp_140 = (first)->count;
#line 548 "VectorModule.cs"
                int csharp2cuda_temp_141 = (second)->count;
                if (((csharp2cuda_temp_140) != (csharp2cuda_temp_141)))
                {
#line 548 "VectorModule.cs"
#line 548 "VectorModule.cs"
                    int* csharp2cuda_temp_142 = &((output)->valid);
                    (*(csharp2cuda_temp_142) = 0);
                }
            }
#line 550 "VectorModule.cs"
            __syncthreads();
#line 551 "VectorModule.cs"
            {
#line 551 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 551 "VectorModule.cs"
                    bool csharp2cuda_temp_145 = (output)->valid;
#line 551 "VectorModule.cs"
                    bool csharp2cuda_temp_146;
#line 551 "VectorModule.cs"
                    if (csharp2cuda_temp_145)
                    {
#line 551 "VectorModule.cs"
                        int csharp2cuda_temp_147 = (first)->count;
#line 551 "VectorModule.cs"
                        csharp2cuda_temp_146 = ((index) < (csharp2cuda_temp_147));
                    }
                    else
                    {
#line 551 "VectorModule.cs"
                        csharp2cuda_temp_146 = false;
                    }
                    if (!(csharp2cuda_temp_146))
                        break;
#line 552 "VectorModule.cs"
                    {
#line 554 "VectorModule.cs"
#line 554 "VectorModule.cs"
                        float csharp2cuda_temp_148 = (a)[index];
#line 554 "VectorModule.cs"
                        bool csharp2cuda_temp_149;
#line 554 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_148)))))
                        {
#line 554 "VectorModule.cs"
                            float csharp2cuda_temp_150 = (b)[index];
#line 554 "VectorModule.cs"
                            csharp2cuda_temp_149 = (!(isfinite(csharp2cuda_temp_150)));
                        }
                        else
                        {
#line 554 "VectorModule.cs"
                            csharp2cuda_temp_149 = true;
                        }
                        if (csharp2cuda_temp_149)
                        {
#line 554 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 555 "VectorModule.cs"
#line 555 "VectorModule.cs"
                        int* csharp2cuda_temp_151 = &((boolean_result)[index]);
#line 555 "VectorModule.cs"
                        bool csharp2cuda_temp_152;
#line 555 "VectorModule.cs"
                        if (((opcode) == (11)))
                        {
#line 555 "VectorModule.cs"
                            float csharp2cuda_temp_153 = (a)[index];
#line 555 "VectorModule.cs"
                            float csharp2cuda_temp_154 = (b)[index];
#line 555 "VectorModule.cs"
                            csharp2cuda_temp_152 = ((csharp2cuda_temp_153) == (csharp2cuda_temp_154));
                        }
                        else
                        {
#line 556 "VectorModule.cs"
                            bool csharp2cuda_temp_155;
#line 556 "VectorModule.cs"
                            if (((opcode) == (15)))
                            {
#line 556 "VectorModule.cs"
                                float csharp2cuda_temp_156 = (a)[index];
#line 556 "VectorModule.cs"
                                float csharp2cuda_temp_157 = (b)[index];
#line 556 "VectorModule.cs"
                                csharp2cuda_temp_155 = ((csharp2cuda_temp_156) > (csharp2cuda_temp_157));
                            }
                            else
                            {
#line 557 "VectorModule.cs"
                                float csharp2cuda_temp_158 = (a)[index];
#line 557 "VectorModule.cs"
                                float csharp2cuda_temp_159 = (b)[index];
#line 556 "VectorModule.cs"
                                csharp2cuda_temp_155 = ((csharp2cuda_temp_158) < (csharp2cuda_temp_159));
                            }
#line 555 "VectorModule.cs"
                            csharp2cuda_temp_152 = csharp2cuda_temp_155;
                        }
                        (*(csharp2cuda_temp_151) = csharp2cuda_temp_152);
                    }
#line 551 "VectorModule.cs"
                    int* csharp2cuda_temp_143 = &(index);
#line 551 "VectorModule.cs"
                    int csharp2cuda_temp_144 = *(csharp2cuda_temp_143);
                    (*(csharp2cuda_temp_143) = csharp2cuda_i32_add(csharp2cuda_temp_144, blockDim.x));
                }
            }
#line 559 "VectorModule.cs"
            break;
#line 560 "VectorModule.cs"
        case 12:
        case 27:
        case 44:
#line 563 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 563 "VectorModule.cs"
#line 563 "VectorModule.cs"
                int csharp2cuda_temp_160 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_160);
            }
#line 564 "VectorModule.cs"
            __syncthreads();
#line 565 "VectorModule.cs"
            {
#line 565 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 565 "VectorModule.cs"
                    bool csharp2cuda_temp_163 = (output)->valid;
#line 565 "VectorModule.cs"
                    bool csharp2cuda_temp_164;
#line 565 "VectorModule.cs"
                    if (csharp2cuda_temp_163)
                    {
#line 565 "VectorModule.cs"
                        int csharp2cuda_temp_165 = (first)->count;
#line 565 "VectorModule.cs"
                        csharp2cuda_temp_164 = ((index) < (csharp2cuda_temp_165));
                    }
                    else
                    {
#line 565 "VectorModule.cs"
                        csharp2cuda_temp_164 = false;
                    }
                    if (!(csharp2cuda_temp_164))
                        break;
#line 566 "VectorModule.cs"
                    {
#line 567 "VectorModule.cs"
                        float csharp2cuda_temp_166;
#line 567 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 567 "VectorModule.cs"
                            float csharp2cuda_temp_167 = (a)[index];
#line 567 "VectorModule.cs"
                            csharp2cuda_temp_166 = mathblocks_exponential(csharp2cuda_temp_167);
                        }
                        else
                        {
#line 568 "VectorModule.cs"
                            float csharp2cuda_temp_168;
#line 568 "VectorModule.cs"
                            if (((opcode) == (27)))
                            {
#line 568 "VectorModule.cs"
                                float csharp2cuda_temp_169 = (a)[index];
#line 568 "VectorModule.cs"
                                csharp2cuda_temp_168 = mathblocks_natural_logarithm(csharp2cuda_temp_169);
                            }
                            else
                            {
#line 569 "VectorModule.cs"
                                float csharp2cuda_temp_170 = (a)[index];
#line 568 "VectorModule.cs"
                                csharp2cuda_temp_168 = mathblocks_square_root(csharp2cuda_temp_170);
                            }
#line 567 "VectorModule.cs"
                            csharp2cuda_temp_166 = csharp2cuda_temp_168;
                        }
#line 567 "VectorModule.cs"
                        float value = csharp2cuda_temp_166;
#line 570 "VectorModule.cs"
#line 570 "VectorModule.cs"
                        float* csharp2cuda_temp_171 = &((result)[index]);
                        (*(csharp2cuda_temp_171) = value);
#line 571 "VectorModule.cs"
#line 571 "VectorModule.cs"
                        bool csharp2cuda_temp_172;
#line 571 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 571 "VectorModule.cs"
                            float csharp2cuda_temp_173 = (a)[index];
#line 571 "VectorModule.cs"
                            csharp2cuda_temp_172 = (!(isfinite(csharp2cuda_temp_173)));
                        }
                        else
                        {
#line 571 "VectorModule.cs"
                            csharp2cuda_temp_172 = false;
                        }
#line 571 "VectorModule.cs"
                        bool csharp2cuda_temp_174;
#line 571 "VectorModule.cs"
                        if (!(csharp2cuda_temp_172))
                        {
#line 571 "VectorModule.cs"
                            csharp2cuda_temp_174 = (!(isfinite(value)));
                        }
                        else
                        {
#line 571 "VectorModule.cs"
                            csharp2cuda_temp_174 = true;
                        }
                        if (csharp2cuda_temp_174)
                        {
#line 571 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 565 "VectorModule.cs"
                    int* csharp2cuda_temp_161 = &(index);
#line 565 "VectorModule.cs"
                    int csharp2cuda_temp_162 = *(csharp2cuda_temp_161);
                    (*(csharp2cuda_temp_161) = csharp2cuda_i32_add(csharp2cuda_temp_162, blockDim.x));
                }
            }
#line 573 "VectorModule.cs"
            break;
#line 574 "VectorModule.cs"
        case 13:
#line 575 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 575 "VectorModule.cs"
#line 575 "VectorModule.cs"
                int csharp2cuda_temp_175 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_175);
            }
#line 576 "VectorModule.cs"
            __syncthreads();
#line 577 "VectorModule.cs"
            {
#line 577 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 577 "VectorModule.cs"
                    bool csharp2cuda_temp_178 = (output)->valid;
#line 577 "VectorModule.cs"
                    bool csharp2cuda_temp_179;
#line 577 "VectorModule.cs"
                    if (csharp2cuda_temp_178)
                    {
#line 577 "VectorModule.cs"
                        int csharp2cuda_temp_180 = (second)->count;
#line 577 "VectorModule.cs"
                        csharp2cuda_temp_179 = ((index) < (csharp2cuda_temp_180));
                    }
                    else
                    {
#line 577 "VectorModule.cs"
                        csharp2cuda_temp_179 = false;
                    }
                    if (!(csharp2cuda_temp_179))
                        break;
#line 578 "VectorModule.cs"
                    {
#line 579 "VectorModule.cs"
                        int source_index = 0;
#line 580 "VectorModule.cs"
#line 580 "VectorModule.cs"
                        float csharp2cuda_temp_181 = (b)[index];
#line 580 "VectorModule.cs"
                        int* csharp2cuda_temp_182 = &(source_index);
#line 580 "VectorModule.cs"
                        bool csharp2cuda_temp_183 = mathblocks_nonnegative_integer(csharp2cuda_temp_181, csharp2cuda_temp_182);
#line 580 "VectorModule.cs"
                        bool csharp2cuda_temp_184;
#line 580 "VectorModule.cs"
                        if (!((!(csharp2cuda_temp_183))))
                        {
#line 580 "VectorModule.cs"
                            int csharp2cuda_temp_185 = (first)->count;
#line 580 "VectorModule.cs"
                            csharp2cuda_temp_184 = ((source_index) >= (csharp2cuda_temp_185));
                        }
                        else
                        {
#line 580 "VectorModule.cs"
                            csharp2cuda_temp_184 = true;
                        }
                        if (csharp2cuda_temp_184)
                        {
#line 581 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                        else
                        {
#line 583 "VectorModule.cs"
#line 583 "VectorModule.cs"
                            float* csharp2cuda_temp_186 = &((result)[index]);
#line 583 "VectorModule.cs"
                            float csharp2cuda_temp_187 = (a)[source_index];
                            (*(csharp2cuda_temp_186) = csharp2cuda_temp_187);
                        }
                    }
#line 577 "VectorModule.cs"
                    int* csharp2cuda_temp_176 = &(index);
#line 577 "VectorModule.cs"
                    int csharp2cuda_temp_177 = *(csharp2cuda_temp_176);
                    (*(csharp2cuda_temp_176) = csharp2cuda_i32_add(csharp2cuda_temp_177, blockDim.x));
                }
            }
#line 586 "VectorModule.cs"
            {
#line 586 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 586 "VectorModule.cs"
                    bool csharp2cuda_temp_190 = (output)->valid;
#line 586 "VectorModule.cs"
                    bool csharp2cuda_temp_191;
#line 586 "VectorModule.cs"
                    if (csharp2cuda_temp_190)
                    {
#line 586 "VectorModule.cs"
                        int csharp2cuda_temp_192 = (first)->count;
#line 586 "VectorModule.cs"
                        csharp2cuda_temp_191 = ((index) < (csharp2cuda_temp_192));
                    }
                    else
                    {
#line 586 "VectorModule.cs"
                        csharp2cuda_temp_191 = false;
                    }
                    if (!(csharp2cuda_temp_191))
                        break;
#line 587 "VectorModule.cs"
#line 587 "VectorModule.cs"
                    float csharp2cuda_temp_193 = (a)[index];
                    if ((!(isfinite(csharp2cuda_temp_193))))
                    {
#line 587 "VectorModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
#line 586 "VectorModule.cs"
                    int* csharp2cuda_temp_188 = &(index);
#line 586 "VectorModule.cs"
                    int csharp2cuda_temp_189 = *(csharp2cuda_temp_188);
                    (*(csharp2cuda_temp_188) = csharp2cuda_i32_add(csharp2cuda_temp_189, blockDim.x));
                }
            }
#line 588 "VectorModule.cs"
            break;
#line 589 "VectorModule.cs"
        case 14:
#line 590 "VectorModule.cs"
#line 590 "VectorModule.cs"
            bool csharp2cuda_temp_194;
#line 590 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 591 "VectorModule.cs"
                unsigned long long csharp2cuda_temp_195 = (output)->scratch_pointer;
#line 591 "VectorModule.cs"
                bool csharp2cuda_temp_196;
#line 591 "VectorModule.cs"
                if (!(((csharp2cuda_temp_195) == (((unsigned long long)(0))))))
                {
#line 592 "VectorModule.cs"
                    int csharp2cuda_temp_197 = (first)->count;
#line 592 "VectorModule.cs"
                    float* csharp2cuda_temp_198 = &((output)->scalar_value);
#line 592 "VectorModule.cs"
                    bool csharp2cuda_temp_199 = mathblocks_vector_geometric_mean_value(a, csharp2cuda_temp_197, result, csharp2cuda_temp_198);
#line 591 "VectorModule.cs"
                    csharp2cuda_temp_196 = (!(csharp2cuda_temp_199));
                }
                else
                {
#line 591 "VectorModule.cs"
                    csharp2cuda_temp_196 = true;
                }
#line 590 "VectorModule.cs"
                csharp2cuda_temp_194 = csharp2cuda_temp_196;
            }
            else
            {
#line 590 "VectorModule.cs"
                csharp2cuda_temp_194 = false;
            }
            if (csharp2cuda_temp_194)
            {
#line 593 "VectorModule.cs"
#line 593 "VectorModule.cs"
                int* csharp2cuda_temp_200 = &((output)->valid);
                (*(csharp2cuda_temp_200) = 0);
            }
#line 594 "VectorModule.cs"
            break;
#line 595 "VectorModule.cs"
        case 16:
#line 596 "VectorModule.cs"
            if (((thread) == (0)))
#line 597 "VectorModule.cs"
            {
#line 598 "VectorModule.cs"
                int index = 0;
#line 599 "VectorModule.cs"
#line 599 "VectorModule.cs"
                float csharp2cuda_temp_201 = (second)->scalar_value;
#line 599 "VectorModule.cs"
                int* csharp2cuda_temp_202 = &(index);
#line 599 "VectorModule.cs"
                bool csharp2cuda_temp_203 = mathblocks_nonnegative_integer(csharp2cuda_temp_201, csharp2cuda_temp_202);
#line 599 "VectorModule.cs"
                bool csharp2cuda_temp_204;
#line 599 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_203))))
                {
#line 599 "VectorModule.cs"
                    int csharp2cuda_temp_205 = (first)->count;
#line 599 "VectorModule.cs"
                    csharp2cuda_temp_204 = ((index) >= (csharp2cuda_temp_205));
                }
                else
                {
#line 599 "VectorModule.cs"
                    csharp2cuda_temp_204 = true;
                }
                if (csharp2cuda_temp_204)
                {
#line 600 "VectorModule.cs"
#line 600 "VectorModule.cs"
                    int* csharp2cuda_temp_206 = &((output)->valid);
                    (*(csharp2cuda_temp_206) = 0);
                }
                else
                {
#line 602 "VectorModule.cs"
#line 602 "VectorModule.cs"
                    float* csharp2cuda_temp_207 = &((output)->scalar_value);
#line 602 "VectorModule.cs"
                    float csharp2cuda_temp_208 = (a)[index];
                    (*(csharp2cuda_temp_207) = csharp2cuda_temp_208);
                }
            }
#line 604 "VectorModule.cs"
            break;
#line 605 "VectorModule.cs"
        case 17:
        case 18:
#line 607 "VectorModule.cs"
            if (((thread) == (0)))
#line 608 "VectorModule.cs"
            {
#line 609 "VectorModule.cs"
                float csharp2cuda_temp_209;
#line 609 "VectorModule.cs"
                if (((opcode) == (17)))
                {
#line 610 "VectorModule.cs"
                    int csharp2cuda_temp_210 = (first)->count;
#line 609 "VectorModule.cs"
                    csharp2cuda_temp_209 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_210);
                }
                else
                {
#line 611 "VectorModule.cs"
                    int csharp2cuda_temp_211 = (first)->count;
#line 611 "VectorModule.cs"
                    float csharp2cuda_temp_212 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_211);
#line 609 "VectorModule.cs"
                    csharp2cuda_temp_209 = mathblocks_square_root(csharp2cuda_temp_212);
                }
#line 609 "VectorModule.cs"
                float norm = csharp2cuda_temp_209;
#line 612 "VectorModule.cs"
#line 612 "VectorModule.cs"
                float* csharp2cuda_temp_213 = &((output)->scalar_value);
                (*(csharp2cuda_temp_213) = norm);
#line 613 "VectorModule.cs"
                if ((!(isfinite(norm))))
                {
#line 613 "VectorModule.cs"
#line 613 "VectorModule.cs"
                    int* csharp2cuda_temp_214 = &((output)->valid);
                    (*(csharp2cuda_temp_214) = 0);
                }
            }
#line 615 "VectorModule.cs"
            break;
#line 616 "VectorModule.cs"
        case 19:
#line 617 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 617 "VectorModule.cs"
#line 617 "VectorModule.cs"
                float* csharp2cuda_temp_215 = &((output)->scalar_value);
#line 617 "VectorModule.cs"
                int csharp2cuda_temp_216 = (first)->count;
                (*(csharp2cuda_temp_215) = ((float)(csharp2cuda_temp_216)));
            }
#line 618 "VectorModule.cs"
            break;
#line 619 "VectorModule.cs"
        case 21:
#line 620 "VectorModule.cs"
            if (((thread) == (0)))
#line 621 "VectorModule.cs"
            {
#line 622 "VectorModule.cs"
                int count = 0;
#line 623 "VectorModule.cs"
#line 623 "VectorModule.cs"
                float csharp2cuda_temp_217 = (third)->scalar_value;
#line 623 "VectorModule.cs"
                int* csharp2cuda_temp_218 = &(count);
#line 623 "VectorModule.cs"
                bool csharp2cuda_temp_219 = mathblocks_nonnegative_integer(csharp2cuda_temp_217, csharp2cuda_temp_218);
#line 623 "VectorModule.cs"
                bool csharp2cuda_temp_220;
#line 623 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_219))))
                {
#line 623 "VectorModule.cs"
                    csharp2cuda_temp_220 = ((count) <= (0));
                }
                else
                {
#line 623 "VectorModule.cs"
                    csharp2cuda_temp_220 = true;
                }
#line 623 "VectorModule.cs"
                bool csharp2cuda_temp_221;
#line 623 "VectorModule.cs"
                if (!(csharp2cuda_temp_220))
                {
#line 623 "VectorModule.cs"
                    csharp2cuda_temp_221 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 623 "VectorModule.cs"
                    csharp2cuda_temp_221 = true;
                }
                if (csharp2cuda_temp_221)
                {
#line 624 "VectorModule.cs"
#line 624 "VectorModule.cs"
                    int* csharp2cuda_temp_222 = &((output)->valid);
                    (*(csharp2cuda_temp_222) = 0);
                }
                else
                {
#line 626 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 628 "VectorModule.cs"
            __syncthreads();
#line 629 "VectorModule.cs"
            if ((output)->valid)
#line 630 "VectorModule.cs"
            {
#line 631 "VectorModule.cs"
                float start = (first)->scalar_value;
#line 632 "VectorModule.cs"
                float end = (second)->scalar_value;
#line 633 "VectorModule.cs"
                int csharp2cuda_temp_223 = (output)->count;
#line 633 "VectorModule.cs"
                float csharp2cuda_temp_224;
#line 633 "VectorModule.cs"
                if (((csharp2cuda_temp_223) == (1)))
                {
#line 633 "VectorModule.cs"
                    csharp2cuda_temp_224 = 0.0f;
                }
                else
                {
#line 633 "VectorModule.cs"
                    int csharp2cuda_temp_225 = (output)->count;
#line 633 "VectorModule.cs"
                    csharp2cuda_temp_224 = __fdiv_rn(__fsub_rn(end, start), ((float)(csharp2cuda_i32_sub(csharp2cuda_temp_225, 1))));
                }
#line 633 "VectorModule.cs"
                float step = csharp2cuda_temp_224;
#line 634 "VectorModule.cs"
                {
#line 634 "VectorModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 634 "VectorModule.cs"
                        int csharp2cuda_temp_228 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_228))))
                            break;
#line 635 "VectorModule.cs"
                        {
#line 637 "VectorModule.cs"
#line 637 "VectorModule.cs"
                            float* csharp2cuda_temp_229 = &((result)[index]);
#line 637 "VectorModule.cs"
                            int csharp2cuda_temp_230 = (output)->count;
#line 637 "VectorModule.cs"
                            float csharp2cuda_temp_231;
#line 637 "VectorModule.cs"
                            if (((csharp2cuda_temp_230) == (1)))
                            {
#line 637 "VectorModule.cs"
                                csharp2cuda_temp_231 = start;
                            }
                            else
                            {
#line 637 "VectorModule.cs"
                                int csharp2cuda_temp_232 = (output)->count;
#line 637 "VectorModule.cs"
                                float csharp2cuda_temp_233;
#line 637 "VectorModule.cs"
                                if (((index) == (csharp2cuda_i32_sub(csharp2cuda_temp_232, 1))))
                                {
#line 637 "VectorModule.cs"
                                    csharp2cuda_temp_233 = end;
                                }
                                else
                                {
#line 637 "VectorModule.cs"
                                    csharp2cuda_temp_233 = __fadd_rn(start, __fmul_rn(step, ((float)(index))));
                                }
#line 637 "VectorModule.cs"
                                csharp2cuda_temp_231 = csharp2cuda_temp_233;
                            }
                            (*(csharp2cuda_temp_229) = csharp2cuda_temp_231);
#line 638 "VectorModule.cs"
#line 638 "VectorModule.cs"
                            float csharp2cuda_temp_234 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_234))))
                            {
#line 638 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 634 "VectorModule.cs"
                        int* csharp2cuda_temp_226 = &(index);
#line 634 "VectorModule.cs"
                        int csharp2cuda_temp_227 = *(csharp2cuda_temp_226);
                        (*(csharp2cuda_temp_226) = csharp2cuda_i32_add(csharp2cuda_temp_227, blockDim.x));
                    }
                }
            }
#line 641 "VectorModule.cs"
            break;
#line 642 "VectorModule.cs"
        case 22:
        case 25:
#line 644 "VectorModule.cs"
            if (((thread) == (0)))
#line 645 "VectorModule.cs"
            {
#line 646 "VectorModule.cs"
#line 646 "VectorModule.cs"
                int csharp2cuda_temp_235 = (first)->count;
                if (((csharp2cuda_temp_235) <= (0)))
#line 647 "VectorModule.cs"
                {
#line 648 "VectorModule.cs"
#line 648 "VectorModule.cs"
                    int* csharp2cuda_temp_236 = &((output)->valid);
                    (*(csharp2cuda_temp_236) = 0);
#line 649 "VectorModule.cs"
                    break;
                }
#line 651 "VectorModule.cs"
                float selected = (a)[0];
#line 652 "VectorModule.cs"
                {
#line 652 "VectorModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 652 "VectorModule.cs"
                        int csharp2cuda_temp_238 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_238))))
                            break;
#line 653 "VectorModule.cs"
#line 653 "VectorModule.cs"
                        float* csharp2cuda_temp_239 = &(selected);
#line 653 "VectorModule.cs"
                        float csharp2cuda_temp_240;
#line 653 "VectorModule.cs"
                        if (((opcode) == (22)))
                        {
#line 654 "VectorModule.cs"
                            float csharp2cuda_temp_241 = (a)[index];
#line 653 "VectorModule.cs"
                            csharp2cuda_temp_240 = mathblocks_maximum(selected, csharp2cuda_temp_241);
                        }
                        else
                        {
#line 655 "VectorModule.cs"
                            float csharp2cuda_temp_242 = (a)[index];
#line 653 "VectorModule.cs"
                            csharp2cuda_temp_240 = mathblocks_minimum(selected, csharp2cuda_temp_242);
                        }
                        (*(csharp2cuda_temp_239) = csharp2cuda_temp_240);
#line 652 "VectorModule.cs"
                        int* csharp2cuda_temp_237 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_237));
                    }
                }
#line 656 "VectorModule.cs"
#line 656 "VectorModule.cs"
                float* csharp2cuda_temp_243 = &((output)->scalar_value);
                (*(csharp2cuda_temp_243) = selected);
            }
#line 658 "VectorModule.cs"
            break;
#line 659 "VectorModule.cs"
        case 23:
        case 48:
#line 661 "VectorModule.cs"
            if (((thread) == (0)))
#line 662 "VectorModule.cs"
            {
#line 663 "VectorModule.cs"
                int csharp2cuda_temp_244 = (first)->count;
#line 663 "VectorModule.cs"
                float sum = mathblocks_compensated_sum(a, csharp2cuda_temp_244);
#line 664 "VectorModule.cs"
#line 664 "VectorModule.cs"
                float* csharp2cuda_temp_245 = &((output)->scalar_value);
#line 664 "VectorModule.cs"
                float csharp2cuda_temp_246;
#line 664 "VectorModule.cs"
                if (((opcode) == (23)))
                {
#line 664 "VectorModule.cs"
                    int csharp2cuda_temp_247 = (first)->count;
#line 664 "VectorModule.cs"
                    csharp2cuda_temp_246 = __fdiv_rn(sum, ((float)(csharp2cuda_temp_247)));
                }
                else
                {
#line 664 "VectorModule.cs"
                    csharp2cuda_temp_246 = sum;
                }
                (*(csharp2cuda_temp_245) = csharp2cuda_temp_246);
#line 665 "VectorModule.cs"
#line 665 "VectorModule.cs"
                float csharp2cuda_temp_248 = (output)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_248))))
                {
#line 665 "VectorModule.cs"
#line 665 "VectorModule.cs"
                    int* csharp2cuda_temp_249 = &((output)->valid);
                    (*(csharp2cuda_temp_249) = 0);
                }
            }
#line 667 "VectorModule.cs"
            break;
#line 668 "VectorModule.cs"
        case 24:
        case 35:
#line 670 "VectorModule.cs"
            if (((thread) == (0)))
#line 671 "VectorModule.cs"
            {
#line 672 "VectorModule.cs"
                float csharp2cuda_temp_250;
#line 672 "VectorModule.cs"
                if (((opcode) == (24)))
                {
#line 672 "VectorModule.cs"
                    csharp2cuda_temp_250 = 0.5f;
                }
                else
                {
#line 672 "VectorModule.cs"
                    csharp2cuda_temp_250 = (second)->scalar_value;
                }
#line 672 "VectorModule.cs"
                float probability = csharp2cuda_temp_250;
#line 673 "VectorModule.cs"
#line 673 "VectorModule.cs"
                int csharp2cuda_temp_251 = (first)->count;
#line 673 "VectorModule.cs"
                bool csharp2cuda_temp_252;
#line 673 "VectorModule.cs"
                if (!(((csharp2cuda_temp_251) <= (0))))
                {
#line 673 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_253 = (output)->scratch_pointer;
#line 673 "VectorModule.cs"
                    csharp2cuda_temp_252 = ((csharp2cuda_temp_253) == (((unsigned long long)(0))));
                }
                else
                {
#line 673 "VectorModule.cs"
                    csharp2cuda_temp_252 = true;
                }
#line 673 "VectorModule.cs"
                bool csharp2cuda_temp_254;
#line 673 "VectorModule.cs"
                if (!(csharp2cuda_temp_252))
                {
#line 673 "VectorModule.cs"
                    csharp2cuda_temp_254 = ((probability) < (0.0f));
                }
                else
                {
#line 673 "VectorModule.cs"
                    csharp2cuda_temp_254 = true;
                }
#line 673 "VectorModule.cs"
                bool csharp2cuda_temp_255;
#line 673 "VectorModule.cs"
                if (!(csharp2cuda_temp_254))
                {
#line 673 "VectorModule.cs"
                    csharp2cuda_temp_255 = ((probability) > (1.0f));
                }
                else
                {
#line 673 "VectorModule.cs"
                    csharp2cuda_temp_255 = true;
                }
                if (csharp2cuda_temp_255)
                {
#line 675 "VectorModule.cs"
#line 675 "VectorModule.cs"
                    int* csharp2cuda_temp_256 = &((output)->valid);
                    (*(csharp2cuda_temp_256) = 0);
                }
                else
#line 677 "VectorModule.cs"
                {
#line 678 "VectorModule.cs"
#line 678 "VectorModule.cs"
                    float* csharp2cuda_temp_257 = &((output)->scalar_value);
#line 678 "VectorModule.cs"
                    float csharp2cuda_temp_258 = mathblocks_quantile(first, output, probability);
                    (*(csharp2cuda_temp_257) = csharp2cuda_temp_258);
#line 679 "VectorModule.cs"
#line 679 "VectorModule.cs"
                    float csharp2cuda_temp_259 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_259))))
                    {
#line 679 "VectorModule.cs"
#line 679 "VectorModule.cs"
                        int* csharp2cuda_temp_260 = &((output)->valid);
                        (*(csharp2cuda_temp_260) = 0);
                    }
                }
            }
#line 682 "VectorModule.cs"
            break;
#line 683 "VectorModule.cs"
        case 28:
        case 29:
#line 685 "VectorModule.cs"
            if (((thread) == (0)))
#line 686 "VectorModule.cs"
            {
#line 687 "VectorModule.cs"
#line 687 "VectorModule.cs"
                int csharp2cuda_temp_261 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_261);
#line 688 "VectorModule.cs"
#line 688 "VectorModule.cs"
                float* csharp2cuda_temp_262 = &((output)->scalar_value);
#line 688 "VectorModule.cs"
                float csharp2cuda_temp_263;
#line 688 "VectorModule.cs"
                if (((opcode) == (28)))
                {
#line 689 "VectorModule.cs"
                    int csharp2cuda_temp_264 = (first)->count;
#line 688 "VectorModule.cs"
                    csharp2cuda_temp_263 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_264);
                }
                else
                {
#line 690 "VectorModule.cs"
                    int csharp2cuda_temp_265 = (first)->count;
#line 690 "VectorModule.cs"
                    float csharp2cuda_temp_266 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_265);
#line 688 "VectorModule.cs"
                    csharp2cuda_temp_263 = mathblocks_square_root(csharp2cuda_temp_266);
                }
                (*(csharp2cuda_temp_262) = csharp2cuda_temp_263);
            }
#line 695 "VectorModule.cs"
            __syncthreads();
#line 696 "VectorModule.cs"
            {
#line 696 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 696 "VectorModule.cs"
                    bool csharp2cuda_temp_269 = (output)->valid;
#line 696 "VectorModule.cs"
                    bool csharp2cuda_temp_270;
#line 696 "VectorModule.cs"
                    if (csharp2cuda_temp_269)
                    {
#line 696 "VectorModule.cs"
                        int csharp2cuda_temp_271 = (first)->count;
#line 696 "VectorModule.cs"
                        csharp2cuda_temp_270 = ((index) < (csharp2cuda_temp_271));
                    }
                    else
                    {
#line 696 "VectorModule.cs"
                        csharp2cuda_temp_270 = false;
                    }
                    if (!(csharp2cuda_temp_270))
                        break;
#line 697 "VectorModule.cs"
                    {
#line 698 "VectorModule.cs"
#line 698 "VectorModule.cs"
                        float* csharp2cuda_temp_272 = &((result)[index]);
#line 698 "VectorModule.cs"
                        float csharp2cuda_temp_273 = (a)[index];
#line 698 "VectorModule.cs"
                        float csharp2cuda_temp_274 = (output)->scalar_value;
#line 698 "VectorModule.cs"
                        float csharp2cuda_temp_275 = __fdiv_rn(1.0f, csharp2cuda_temp_274);
                        (*(csharp2cuda_temp_272) = __fmul_rn(csharp2cuda_temp_273, csharp2cuda_temp_275));
#line 699 "VectorModule.cs"
#line 699 "VectorModule.cs"
                        float csharp2cuda_temp_276 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_276))))
                        {
#line 699 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 696 "VectorModule.cs"
                    int* csharp2cuda_temp_267 = &(index);
#line 696 "VectorModule.cs"
                    int csharp2cuda_temp_268 = *(csharp2cuda_temp_267);
                    (*(csharp2cuda_temp_267) = csharp2cuda_i32_add(csharp2cuda_temp_268, blockDim.x));
                }
            }
#line 701 "VectorModule.cs"
            break;
#line 702 "VectorModule.cs"
        case 30:
#line 703 "VectorModule.cs"
            if (((thread) == (0)))
#line 704 "VectorModule.cs"
            {
#line 705 "VectorModule.cs"
                mathblocks_set_vector_shape(output, 2);
#line 706 "VectorModule.cs"
                if ((output)->valid)
#line 707 "VectorModule.cs"
                {
#line 708 "VectorModule.cs"
#line 708 "VectorModule.cs"
                    float* csharp2cuda_temp_277 = &((result)[0]);
#line 708 "VectorModule.cs"
                    float csharp2cuda_temp_278 = (first)->scalar_value;
                    (*(csharp2cuda_temp_277) = csharp2cuda_temp_278);
#line 709 "VectorModule.cs"
#line 709 "VectorModule.cs"
                    float* csharp2cuda_temp_279 = &((result)[1]);
#line 709 "VectorModule.cs"
                    float csharp2cuda_temp_280 = (second)->scalar_value;
                    (*(csharp2cuda_temp_279) = csharp2cuda_temp_280);
                }
            }
#line 712 "VectorModule.cs"
            break;
#line 713 "VectorModule.cs"
        case 31:
        case 41:
        case 45:
#line 716 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 716 "VectorModule.cs"
#line 716 "VectorModule.cs"
                int csharp2cuda_temp_281 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_281);
            }
#line 717 "VectorModule.cs"
            __syncthreads();
#line 718 "VectorModule.cs"
            {
#line 718 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 718 "VectorModule.cs"
                    bool csharp2cuda_temp_284 = (output)->valid;
#line 718 "VectorModule.cs"
                    bool csharp2cuda_temp_285;
#line 718 "VectorModule.cs"
                    if (csharp2cuda_temp_284)
                    {
#line 718 "VectorModule.cs"
                        int csharp2cuda_temp_286 = (first)->count;
#line 718 "VectorModule.cs"
                        csharp2cuda_temp_285 = ((index) < (csharp2cuda_temp_286));
                    }
                    else
                    {
#line 718 "VectorModule.cs"
                        csharp2cuda_temp_285 = false;
                    }
                    if (!(csharp2cuda_temp_285))
                        break;
#line 719 "VectorModule.cs"
                    {
#line 720 "VectorModule.cs"
                        float csharp2cuda_temp_287;
#line 720 "VectorModule.cs"
                        if (((opcode) == (31)))
                        {
#line 720 "VectorModule.cs"
                            float csharp2cuda_temp_288 = (a)[index];
#line 720 "VectorModule.cs"
                            csharp2cuda_temp_287 = mathblocks_maximum(csharp2cuda_temp_288, 0.0f);
                        }
                        else
                        {
#line 721 "VectorModule.cs"
                            float csharp2cuda_temp_289;
#line 721 "VectorModule.cs"
                            if (((opcode) == (41)))
                            {
#line 721 "VectorModule.cs"
                                float csharp2cuda_temp_290 = (a)[index];
#line 721 "VectorModule.cs"
                                float csharp2cuda_temp_291 = (a)[index];
#line 721 "VectorModule.cs"
                                csharp2cuda_temp_289 = ((float)(csharp2cuda_i32_sub(((((csharp2cuda_temp_290) > (0.0f))) ? 1 : 0), ((((csharp2cuda_temp_291) < (0.0f))) ? 1 : 0))));
                            }
                            else
                            {
#line 722 "VectorModule.cs"
                                float csharp2cuda_temp_292 = (a)[index];
#line 722 "VectorModule.cs"
                                float csharp2cuda_temp_293 = (a)[index];
#line 721 "VectorModule.cs"
                                csharp2cuda_temp_289 = __fmul_rn(csharp2cuda_temp_292, csharp2cuda_temp_293);
                            }
#line 720 "VectorModule.cs"
                            csharp2cuda_temp_287 = csharp2cuda_temp_289;
                        }
#line 720 "VectorModule.cs"
                        float value = csharp2cuda_temp_287;
#line 723 "VectorModule.cs"
#line 723 "VectorModule.cs"
                        float* csharp2cuda_temp_294 = &((result)[index]);
                        (*(csharp2cuda_temp_294) = value);
#line 724 "VectorModule.cs"
#line 724 "VectorModule.cs"
                        bool csharp2cuda_temp_295;
#line 724 "VectorModule.cs"
                        if (((opcode) != (45)))
                        {
#line 724 "VectorModule.cs"
                            float csharp2cuda_temp_296 = (a)[index];
#line 724 "VectorModule.cs"
                            csharp2cuda_temp_295 = (!(isfinite(csharp2cuda_temp_296)));
                        }
                        else
                        {
#line 724 "VectorModule.cs"
                            csharp2cuda_temp_295 = false;
                        }
#line 724 "VectorModule.cs"
                        bool csharp2cuda_temp_297;
#line 724 "VectorModule.cs"
                        if (!(csharp2cuda_temp_295))
                        {
#line 724 "VectorModule.cs"
                            csharp2cuda_temp_297 = (!(isfinite(value)));
                        }
                        else
                        {
#line 724 "VectorModule.cs"
                            csharp2cuda_temp_297 = true;
                        }
                        if (csharp2cuda_temp_297)
                        {
#line 724 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 718 "VectorModule.cs"
                    int* csharp2cuda_temp_282 = &(index);
#line 718 "VectorModule.cs"
                    int csharp2cuda_temp_283 = *(csharp2cuda_temp_282);
                    (*(csharp2cuda_temp_282) = csharp2cuda_i32_add(csharp2cuda_temp_283, blockDim.x));
                }
            }
#line 726 "VectorModule.cs"
            break;
#line 727 "VectorModule.cs"
        case 32:
#line 728 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 728 "VectorModule.cs"
#line 728 "VectorModule.cs"
                int csharp2cuda_temp_298 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_298);
            }
#line 729 "VectorModule.cs"
            __syncthreads();
#line 730 "VectorModule.cs"
            {
#line 730 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 730 "VectorModule.cs"
                    bool csharp2cuda_temp_301 = (output)->valid;
#line 730 "VectorModule.cs"
                    bool csharp2cuda_temp_302;
#line 730 "VectorModule.cs"
                    if (csharp2cuda_temp_301)
                    {
#line 730 "VectorModule.cs"
                        int csharp2cuda_temp_303 = (first)->count;
#line 730 "VectorModule.cs"
                        csharp2cuda_temp_302 = ((index) < (csharp2cuda_temp_303));
                    }
                    else
                    {
#line 730 "VectorModule.cs"
                        csharp2cuda_temp_302 = false;
                    }
                    if (!(csharp2cuda_temp_302))
                        break;
#line 731 "VectorModule.cs"
                    {
#line 732 "VectorModule.cs"
#line 732 "VectorModule.cs"
                        float* csharp2cuda_temp_304 = &((result)[index]);
#line 732 "VectorModule.cs"
                        float csharp2cuda_temp_305 = (a)[index];
#line 732 "VectorModule.cs"
                        float csharp2cuda_temp_306 = (second)->scalar_value;
                        (*(csharp2cuda_temp_304) = mathblocks_power(csharp2cuda_temp_305, csharp2cuda_temp_306));
#line 733 "VectorModule.cs"
#line 733 "VectorModule.cs"
                        float csharp2cuda_temp_307 = (a)[index];
#line 733 "VectorModule.cs"
                        bool csharp2cuda_temp_308;
#line 733 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_307)))))
                        {
#line 733 "VectorModule.cs"
                            float csharp2cuda_temp_309 = (result)[index];
#line 733 "VectorModule.cs"
                            csharp2cuda_temp_308 = (!(isfinite(csharp2cuda_temp_309)));
                        }
                        else
                        {
#line 733 "VectorModule.cs"
                            csharp2cuda_temp_308 = true;
                        }
                        if (csharp2cuda_temp_308)
                        {
#line 733 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 730 "VectorModule.cs"
                    int* csharp2cuda_temp_299 = &(index);
#line 730 "VectorModule.cs"
                    int csharp2cuda_temp_300 = *(csharp2cuda_temp_299);
                    (*(csharp2cuda_temp_299) = csharp2cuda_i32_add(csharp2cuda_temp_300, blockDim.x));
                }
            }
#line 735 "VectorModule.cs"
            break;
#line 736 "VectorModule.cs"
        case 33:
#line 737 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 737 "VectorModule.cs"
#line 737 "VectorModule.cs"
                int csharp2cuda_temp_310 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_310, 1));
            }
#line 738 "VectorModule.cs"
            __syncthreads();
#line 739 "VectorModule.cs"
#line 739 "VectorModule.cs"
            bool csharp2cuda_temp_311;
#line 739 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 739 "VectorModule.cs"
                csharp2cuda_temp_311 = (output)->valid;
            }
            else
            {
#line 739 "VectorModule.cs"
                csharp2cuda_temp_311 = false;
            }
            if (csharp2cuda_temp_311)
#line 740 "VectorModule.cs"
            {
#line 741 "VectorModule.cs"
#line 741 "VectorModule.cs"
                float* csharp2cuda_temp_312 = &((result)[0]);
#line 741 "VectorModule.cs"
                float csharp2cuda_temp_313 = (second)->scalar_value;
                (*(csharp2cuda_temp_312) = csharp2cuda_temp_313);
#line 742 "VectorModule.cs"
#line 742 "VectorModule.cs"
                float csharp2cuda_temp_314 = (second)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_314))))
                {
#line 742 "VectorModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 744 "VectorModule.cs"
            {
#line 744 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 744 "VectorModule.cs"
                    bool csharp2cuda_temp_317 = (output)->valid;
#line 744 "VectorModule.cs"
                    bool csharp2cuda_temp_318;
#line 744 "VectorModule.cs"
                    if (csharp2cuda_temp_317)
                    {
#line 744 "VectorModule.cs"
                        int csharp2cuda_temp_319 = (first)->count;
#line 744 "VectorModule.cs"
                        csharp2cuda_temp_318 = ((index) < (csharp2cuda_temp_319));
                    }
                    else
                    {
#line 744 "VectorModule.cs"
                        csharp2cuda_temp_318 = false;
                    }
                    if (!(csharp2cuda_temp_318))
                        break;
#line 745 "VectorModule.cs"
                    {
#line 746 "VectorModule.cs"
#line 746 "VectorModule.cs"
                        float* csharp2cuda_temp_320 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 746 "VectorModule.cs"
                        float csharp2cuda_temp_321 = (a)[index];
                        (*(csharp2cuda_temp_320) = csharp2cuda_temp_321);
#line 747 "VectorModule.cs"
#line 747 "VectorModule.cs"
                        float csharp2cuda_temp_322 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_322))))
                        {
#line 747 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 744 "VectorModule.cs"
                    int* csharp2cuda_temp_315 = &(index);
#line 744 "VectorModule.cs"
                    int csharp2cuda_temp_316 = *(csharp2cuda_temp_315);
                    (*(csharp2cuda_temp_315) = csharp2cuda_i32_add(csharp2cuda_temp_316, blockDim.x));
                }
            }
#line 749 "VectorModule.cs"
            break;
#line 750 "VectorModule.cs"
        case 34:
#line 751 "VectorModule.cs"
            if (((thread) == (0)))
#line 752 "VectorModule.cs"
            {
#line 753 "VectorModule.cs"
                float product = 1.0f;
#line 754 "VectorModule.cs"
                {
#line 754 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 754 "VectorModule.cs"
                        int csharp2cuda_temp_324 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_324))))
                            break;
#line 754 "VectorModule.cs"
#line 754 "VectorModule.cs"
                        float* csharp2cuda_temp_325 = &(product);
#line 754 "VectorModule.cs"
                        float csharp2cuda_temp_326 = *(csharp2cuda_temp_325);
#line 754 "VectorModule.cs"
                        float csharp2cuda_temp_327 = (a)[index];
                        (*(csharp2cuda_temp_325) = __fmul_rn(csharp2cuda_temp_326, csharp2cuda_temp_327));
#line 754 "VectorModule.cs"
                        int* csharp2cuda_temp_323 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_323));
                    }
                }
#line 755 "VectorModule.cs"
#line 755 "VectorModule.cs"
                float* csharp2cuda_temp_328 = &((output)->scalar_value);
                (*(csharp2cuda_temp_328) = product);
#line 756 "VectorModule.cs"
                if ((!(isfinite(product))))
                {
#line 756 "VectorModule.cs"
#line 756 "VectorModule.cs"
                    int* csharp2cuda_temp_329 = &((output)->valid);
                    (*(csharp2cuda_temp_329) = 0);
                }
            }
#line 758 "VectorModule.cs"
            break;
#line 759 "VectorModule.cs"
        case 36:
#line 760 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 760 "VectorModule.cs"
#line 760 "VectorModule.cs"
                int csharp2cuda_temp_330 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_330);
            }
#line 761 "VectorModule.cs"
            __syncthreads();
#line 762 "VectorModule.cs"
            {
#line 762 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 762 "VectorModule.cs"
                    bool csharp2cuda_temp_333 = (output)->valid;
#line 762 "VectorModule.cs"
                    bool csharp2cuda_temp_334;
#line 762 "VectorModule.cs"
                    if (csharp2cuda_temp_333)
                    {
#line 762 "VectorModule.cs"
                        int csharp2cuda_temp_335 = (first)->count;
#line 762 "VectorModule.cs"
                        csharp2cuda_temp_334 = ((index) < (csharp2cuda_temp_335));
                    }
                    else
                    {
#line 762 "VectorModule.cs"
                        csharp2cuda_temp_334 = false;
                    }
                    if (!(csharp2cuda_temp_334))
                        break;
#line 763 "VectorModule.cs"
                    {
#line 766 "VectorModule.cs"
#line 766 "VectorModule.cs"
                        float* csharp2cuda_temp_336 = &((result)[index]);
#line 766 "VectorModule.cs"
                        int csharp2cuda_temp_337 = (first)->count;
#line 766 "VectorModule.cs"
                        float csharp2cuda_temp_338 = mathblocks_vector_rank_at(a, csharp2cuda_temp_337, index);
                        (*(csharp2cuda_temp_336) = csharp2cuda_temp_338);
#line 767 "VectorModule.cs"
#line 767 "VectorModule.cs"
                        float csharp2cuda_temp_339 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_339))))
                        {
#line 767 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 762 "VectorModule.cs"
                    int* csharp2cuda_temp_331 = &(index);
#line 762 "VectorModule.cs"
                    int csharp2cuda_temp_332 = *(csharp2cuda_temp_331);
                    (*(csharp2cuda_temp_331) = csharp2cuda_i32_add(csharp2cuda_temp_332, blockDim.x));
                }
            }
#line 769 "VectorModule.cs"
            break;
#line 770 "VectorModule.cs"
        case 37:
#line 771 "VectorModule.cs"
            if (((thread) == (0)))
#line 772 "VectorModule.cs"
            {
#line 773 "VectorModule.cs"
                int count = 0;
#line 774 "VectorModule.cs"
#line 774 "VectorModule.cs"
                float csharp2cuda_temp_340 = (second)->scalar_value;
#line 774 "VectorModule.cs"
                int* csharp2cuda_temp_341 = &(count);
#line 774 "VectorModule.cs"
                bool csharp2cuda_temp_342 = mathblocks_nonnegative_integer(csharp2cuda_temp_340, csharp2cuda_temp_341);
#line 774 "VectorModule.cs"
                bool csharp2cuda_temp_343;
#line 774 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_342))))
                {
#line 774 "VectorModule.cs"
                    csharp2cuda_temp_343 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 774 "VectorModule.cs"
                    csharp2cuda_temp_343 = true;
                }
                if (csharp2cuda_temp_343)
                {
#line 775 "VectorModule.cs"
#line 775 "VectorModule.cs"
                    int* csharp2cuda_temp_344 = &((output)->valid);
                    (*(csharp2cuda_temp_344) = 0);
                }
                else
                {
#line 777 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 779 "VectorModule.cs"
            __syncthreads();
#line 780 "VectorModule.cs"
            {
#line 780 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 780 "VectorModule.cs"
                    bool csharp2cuda_temp_347 = (output)->valid;
#line 780 "VectorModule.cs"
                    bool csharp2cuda_temp_348;
#line 780 "VectorModule.cs"
                    if (csharp2cuda_temp_347)
                    {
#line 780 "VectorModule.cs"
                        int csharp2cuda_temp_349 = (output)->count;
#line 780 "VectorModule.cs"
                        csharp2cuda_temp_348 = ((index) < (csharp2cuda_temp_349));
                    }
                    else
                    {
#line 780 "VectorModule.cs"
                        csharp2cuda_temp_348 = false;
                    }
                    if (!(csharp2cuda_temp_348))
                        break;
#line 781 "VectorModule.cs"
#line 781 "VectorModule.cs"
                    float* csharp2cuda_temp_350 = &((result)[index]);
#line 781 "VectorModule.cs"
                    float csharp2cuda_temp_351 = (first)->scalar_value;
                    (*(csharp2cuda_temp_350) = csharp2cuda_temp_351);
#line 780 "VectorModule.cs"
                    int* csharp2cuda_temp_345 = &(index);
#line 780 "VectorModule.cs"
                    int csharp2cuda_temp_346 = *(csharp2cuda_temp_345);
                    (*(csharp2cuda_temp_345) = csharp2cuda_i32_add(csharp2cuda_temp_346, blockDim.x));
                }
            }
#line 782 "VectorModule.cs"
            break;
#line 783 "VectorModule.cs"
        case 38:
#line 784 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 784 "VectorModule.cs"
#line 784 "VectorModule.cs"
                int csharp2cuda_temp_352 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_352);
            }
#line 785 "VectorModule.cs"
            __syncthreads();
#line 786 "VectorModule.cs"
            {
#line 786 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 786 "VectorModule.cs"
                    bool csharp2cuda_temp_355 = (output)->valid;
#line 786 "VectorModule.cs"
                    bool csharp2cuda_temp_356;
#line 786 "VectorModule.cs"
                    if (csharp2cuda_temp_355)
                    {
#line 786 "VectorModule.cs"
                        int csharp2cuda_temp_357 = (first)->count;
#line 786 "VectorModule.cs"
                        csharp2cuda_temp_356 = ((index) < (csharp2cuda_temp_357));
                    }
                    else
                    {
#line 786 "VectorModule.cs"
                        csharp2cuda_temp_356 = false;
                    }
                    if (!(csharp2cuda_temp_356))
                        break;
#line 787 "VectorModule.cs"
                    {
#line 788 "VectorModule.cs"
#line 788 "VectorModule.cs"
                        float* csharp2cuda_temp_358 = &((result)[index]);
#line 788 "VectorModule.cs"
                        int csharp2cuda_temp_359 = (first)->count;
#line 788 "VectorModule.cs"
                        float csharp2cuda_temp_360 = (a)[csharp2cuda_i32_sub(csharp2cuda_i32_sub(csharp2cuda_temp_359, index), 1)];
                        (*(csharp2cuda_temp_358) = csharp2cuda_temp_360);
#line 789 "VectorModule.cs"
#line 789 "VectorModule.cs"
                        float csharp2cuda_temp_361 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_361))))
                        {
#line 789 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 786 "VectorModule.cs"
                    int* csharp2cuda_temp_353 = &(index);
#line 786 "VectorModule.cs"
                    int csharp2cuda_temp_354 = *(csharp2cuda_temp_353);
                    (*(csharp2cuda_temp_353) = csharp2cuda_i32_add(csharp2cuda_temp_354, blockDim.x));
                }
            }
#line 791 "VectorModule.cs"
            break;
#line 792 "VectorModule.cs"
        case 39:
#line 793 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 793 "VectorModule.cs"
#line 793 "VectorModule.cs"
                int csharp2cuda_temp_362 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_362);
            }
#line 794 "VectorModule.cs"
            __syncthreads();
#line 795 "VectorModule.cs"
            {
#line 795 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 795 "VectorModule.cs"
                    bool csharp2cuda_temp_365 = (output)->valid;
#line 795 "VectorModule.cs"
                    bool csharp2cuda_temp_366;
#line 795 "VectorModule.cs"
                    if (csharp2cuda_temp_365)
                    {
#line 795 "VectorModule.cs"
                        int csharp2cuda_temp_367 = (first)->count;
#line 795 "VectorModule.cs"
                        csharp2cuda_temp_366 = ((index) < (csharp2cuda_temp_367));
                    }
                    else
                    {
#line 795 "VectorModule.cs"
                        csharp2cuda_temp_366 = false;
                    }
                    if (!(csharp2cuda_temp_366))
                        break;
#line 796 "VectorModule.cs"
                    {
#line 797 "VectorModule.cs"
#line 797 "VectorModule.cs"
                        float* csharp2cuda_temp_368 = &((result)[index]);
#line 797 "VectorModule.cs"
                        float csharp2cuda_temp_369 = (a)[index];
#line 797 "VectorModule.cs"
                        float csharp2cuda_temp_370 = (second)->scalar_value;
                        (*(csharp2cuda_temp_368) = __fmul_rn(csharp2cuda_temp_369, csharp2cuda_temp_370));
#line 799 "VectorModule.cs"
#line 799 "VectorModule.cs"
                        float csharp2cuda_temp_371 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_371))))
                        {
#line 799 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 795 "VectorModule.cs"
                    int* csharp2cuda_temp_363 = &(index);
#line 795 "VectorModule.cs"
                    int csharp2cuda_temp_364 = *(csharp2cuda_temp_363);
                    (*(csharp2cuda_temp_363) = csharp2cuda_i32_add(csharp2cuda_temp_364, blockDim.x));
                }
            }
#line 801 "VectorModule.cs"
            break;
#line 802 "VectorModule.cs"
        case 40:
#line 803 "VectorModule.cs"
            if (((thread) == (0)))
#line 804 "VectorModule.cs"
            {
#line 805 "VectorModule.cs"
#line 805 "VectorModule.cs"
                int csharp2cuda_temp_372 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_372);
#line 806 "VectorModule.cs"
#line 806 "VectorModule.cs"
                int csharp2cuda_temp_373 = (first)->count;
#line 806 "VectorModule.cs"
                int csharp2cuda_temp_374 = (second)->count;
#line 806 "VectorModule.cs"
                bool csharp2cuda_temp_375;
#line 806 "VectorModule.cs"
                if (!(((csharp2cuda_temp_373) != (csharp2cuda_temp_374))))
                {
#line 806 "VectorModule.cs"
                    int csharp2cuda_temp_376 = (first)->count;
#line 806 "VectorModule.cs"
                    int csharp2cuda_temp_377 = (third)->count;
#line 806 "VectorModule.cs"
                    csharp2cuda_temp_375 = ((csharp2cuda_temp_376) != (csharp2cuda_temp_377));
                }
                else
                {
#line 806 "VectorModule.cs"
                    csharp2cuda_temp_375 = true;
                }
                if (csharp2cuda_temp_375)
                {
#line 806 "VectorModule.cs"
#line 806 "VectorModule.cs"
                    int* csharp2cuda_temp_378 = &((output)->valid);
                    (*(csharp2cuda_temp_378) = 0);
                }
            }
#line 808 "VectorModule.cs"
            __syncthreads();
#line 809 "VectorModule.cs"
            {
#line 809 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 809 "VectorModule.cs"
                    bool csharp2cuda_temp_381 = (output)->valid;
#line 809 "VectorModule.cs"
                    bool csharp2cuda_temp_382;
#line 809 "VectorModule.cs"
                    if (csharp2cuda_temp_381)
                    {
#line 809 "VectorModule.cs"
                        int csharp2cuda_temp_383 = (first)->count;
#line 809 "VectorModule.cs"
                        csharp2cuda_temp_382 = ((index) < (csharp2cuda_temp_383));
                    }
                    else
                    {
#line 809 "VectorModule.cs"
                        csharp2cuda_temp_382 = false;
                    }
                    if (!(csharp2cuda_temp_382))
                        break;
#line 810 "VectorModule.cs"
                    {
#line 812 "VectorModule.cs"
#line 812 "VectorModule.cs"
                        float csharp2cuda_temp_384 = (b)[index];
#line 812 "VectorModule.cs"
                        bool csharp2cuda_temp_385;
#line 812 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_384)))))
                        {
#line 812 "VectorModule.cs"
                            float csharp2cuda_temp_386 = (c)[index];
#line 812 "VectorModule.cs"
                            csharp2cuda_temp_385 = (!(isfinite(csharp2cuda_temp_386)));
                        }
                        else
                        {
#line 812 "VectorModule.cs"
                            csharp2cuda_temp_385 = true;
                        }
                        if (csharp2cuda_temp_385)
                        {
#line 812 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 813 "VectorModule.cs"
#line 813 "VectorModule.cs"
                        float* csharp2cuda_temp_387 = &((result)[index]);
#line 813 "VectorModule.cs"
                        bool csharp2cuda_temp_388 = (boolean_a)[index];
#line 813 "VectorModule.cs"
                        float csharp2cuda_temp_389;
#line 813 "VectorModule.cs"
                        if (csharp2cuda_temp_388)
                        {
#line 813 "VectorModule.cs"
                            csharp2cuda_temp_389 = (b)[index];
                        }
                        else
                        {
#line 813 "VectorModule.cs"
                            csharp2cuda_temp_389 = (c)[index];
                        }
                        (*(csharp2cuda_temp_387) = csharp2cuda_temp_389);
                    }
#line 809 "VectorModule.cs"
                    int* csharp2cuda_temp_379 = &(index);
#line 809 "VectorModule.cs"
                    int csharp2cuda_temp_380 = *(csharp2cuda_temp_379);
                    (*(csharp2cuda_temp_379) = csharp2cuda_i32_add(csharp2cuda_temp_380, blockDim.x));
                }
            }
#line 815 "VectorModule.cs"
            break;
#line 816 "VectorModule.cs"
        case 42:
#line 817 "VectorModule.cs"
            if (((thread) == (0)))
#line 818 "VectorModule.cs"
            {
#line 819 "VectorModule.cs"
                int start = 0;
#line 820 "VectorModule.cs"
                int length = 0;
#line 821 "VectorModule.cs"
#line 821 "VectorModule.cs"
                float csharp2cuda_temp_390 = (second)->scalar_value;
#line 821 "VectorModule.cs"
                int* csharp2cuda_temp_391 = &(start);
#line 821 "VectorModule.cs"
                bool csharp2cuda_temp_392 = mathblocks_nonnegative_integer(csharp2cuda_temp_390, csharp2cuda_temp_391);
#line 821 "VectorModule.cs"
                bool csharp2cuda_temp_393;
#line 821 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_392))))
                {
#line 822 "VectorModule.cs"
                    float csharp2cuda_temp_394 = (third)->scalar_value;
#line 822 "VectorModule.cs"
                    int* csharp2cuda_temp_395 = &(length);
#line 822 "VectorModule.cs"
                    bool csharp2cuda_temp_396 = mathblocks_nonnegative_integer(csharp2cuda_temp_394, csharp2cuda_temp_395);
#line 821 "VectorModule.cs"
                    csharp2cuda_temp_393 = (!(csharp2cuda_temp_396));
                }
                else
                {
#line 821 "VectorModule.cs"
                    csharp2cuda_temp_393 = true;
                }
#line 821 "VectorModule.cs"
                bool csharp2cuda_temp_397;
#line 821 "VectorModule.cs"
                if (!(csharp2cuda_temp_393))
                {
#line 823 "VectorModule.cs"
                    int csharp2cuda_temp_398 = (first)->count;
#line 821 "VectorModule.cs"
                    csharp2cuda_temp_397 = ((start) > (csharp2cuda_temp_398));
                }
                else
                {
#line 821 "VectorModule.cs"
                    csharp2cuda_temp_397 = true;
                }
#line 821 "VectorModule.cs"
                bool csharp2cuda_temp_399;
#line 821 "VectorModule.cs"
                if (!(csharp2cuda_temp_397))
                {
#line 823 "VectorModule.cs"
                    int csharp2cuda_temp_400 = (first)->count;
#line 821 "VectorModule.cs"
                    csharp2cuda_temp_399 = ((length) > (csharp2cuda_i32_sub(csharp2cuda_temp_400, start)));
                }
                else
                {
#line 821 "VectorModule.cs"
                    csharp2cuda_temp_399 = true;
                }
                if (csharp2cuda_temp_399)
                {
#line 824 "VectorModule.cs"
#line 824 "VectorModule.cs"
                    int* csharp2cuda_temp_401 = &((output)->valid);
                    (*(csharp2cuda_temp_401) = 0);
                }
                else
                {
#line 826 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, length);
                }
            }
#line 828 "VectorModule.cs"
            __syncthreads();
#line 829 "VectorModule.cs"
            if ((output)->valid)
#line 830 "VectorModule.cs"
            {
#line 831 "VectorModule.cs"
                float csharp2cuda_temp_402 = (second)->scalar_value;
#line 831 "VectorModule.cs"
                int start = csharp2cuda_f64_to_i32(csharp2cuda_temp_402);
#line 832 "VectorModule.cs"
                {
#line 832 "VectorModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 832 "VectorModule.cs"
                        int csharp2cuda_temp_405 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_405))))
                            break;
#line 833 "VectorModule.cs"
#line 833 "VectorModule.cs"
                        float* csharp2cuda_temp_406 = &((result)[index]);
#line 833 "VectorModule.cs"
                        float csharp2cuda_temp_407 = (a)[csharp2cuda_i32_add(start, index)];
                        (*(csharp2cuda_temp_406) = csharp2cuda_temp_407);
#line 832 "VectorModule.cs"
                        int* csharp2cuda_temp_403 = &(index);
#line 832 "VectorModule.cs"
                        int csharp2cuda_temp_404 = *(csharp2cuda_temp_403);
                        (*(csharp2cuda_temp_403) = csharp2cuda_i32_add(csharp2cuda_temp_404, blockDim.x));
                    }
                }
            }
#line 837 "VectorModule.cs"
            {
#line 837 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 837 "VectorModule.cs"
                    bool csharp2cuda_temp_410 = (output)->valid;
#line 837 "VectorModule.cs"
                    bool csharp2cuda_temp_411;
#line 837 "VectorModule.cs"
                    if (csharp2cuda_temp_410)
                    {
#line 837 "VectorModule.cs"
                        int csharp2cuda_temp_412 = (first)->count;
#line 837 "VectorModule.cs"
                        csharp2cuda_temp_411 = ((index) < (csharp2cuda_temp_412));
                    }
                    else
                    {
#line 837 "VectorModule.cs"
                        csharp2cuda_temp_411 = false;
                    }
                    if (!(csharp2cuda_temp_411))
                        break;
#line 838 "VectorModule.cs"
#line 838 "VectorModule.cs"
                    float csharp2cuda_temp_413 = (a)[index];
                    if ((!(isfinite(csharp2cuda_temp_413))))
                    {
#line 838 "VectorModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
#line 837 "VectorModule.cs"
                    int* csharp2cuda_temp_408 = &(index);
#line 837 "VectorModule.cs"
                    int csharp2cuda_temp_409 = *(csharp2cuda_temp_408);
                    (*(csharp2cuda_temp_408) = csharp2cuda_i32_add(csharp2cuda_temp_409, blockDim.x));
                }
            }
#line 839 "VectorModule.cs"
            break;
#line 840 "VectorModule.cs"
        case 43:
#line 841 "VectorModule.cs"
            if (((thread) == (0)))
#line 842 "VectorModule.cs"
            {
#line 843 "VectorModule.cs"
#line 843 "VectorModule.cs"
                int csharp2cuda_temp_414 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_414);
#line 844 "VectorModule.cs"
                if ((output)->valid)
                {
#line 844 "VectorModule.cs"
                    mathblocks_copy_and_sort(first, output);
                }
            }
#line 846 "VectorModule.cs"
            break;
#line 847 "VectorModule.cs"
        case 46:
#line 848 "VectorModule.cs"
            if (((thread) == (0)))
#line 849 "VectorModule.cs"
            {
#line 850 "VectorModule.cs"
#line 850 "VectorModule.cs"
                int csharp2cuda_temp_415 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_415);
#line 851 "VectorModule.cs"
#line 851 "VectorModule.cs"
                bool csharp2cuda_temp_416 = (output)->valid;
#line 851 "VectorModule.cs"
                bool csharp2cuda_temp_417;
#line 851 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_416))))
                {
#line 851 "VectorModule.cs"
                    int csharp2cuda_temp_418 = (first)->count;
#line 851 "VectorModule.cs"
                    csharp2cuda_temp_417 = ((csharp2cuda_temp_418) <= (0));
                }
                else
                {
#line 851 "VectorModule.cs"
                    csharp2cuda_temp_417 = true;
                }
                if (csharp2cuda_temp_417)
#line 852 "VectorModule.cs"
                {
#line 853 "VectorModule.cs"
#line 853 "VectorModule.cs"
                    int* csharp2cuda_temp_419 = &((output)->valid);
                    (*(csharp2cuda_temp_419) = 0);
#line 854 "VectorModule.cs"
                    break;
                }
#line 856 "VectorModule.cs"
                float mean = 0.0f;
#line 857 "VectorModule.cs"
                float deviation = 0.0f;
#line 858 "VectorModule.cs"
#line 858 "VectorModule.cs"
                int csharp2cuda_temp_420 = (first)->count;
#line 858 "VectorModule.cs"
                float* csharp2cuda_temp_421 = &(mean);
#line 858 "VectorModule.cs"
                float* csharp2cuda_temp_422 = &(deviation);
                mathblocks_vector_standardize_moments(a, csharp2cuda_temp_420, csharp2cuda_temp_421, csharp2cuda_temp_422);
#line 859 "VectorModule.cs"
                {
#line 859 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 859 "VectorModule.cs"
                        int csharp2cuda_temp_424 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_424))))
                            break;
#line 860 "VectorModule.cs"
                        {
#line 861 "VectorModule.cs"
#line 861 "VectorModule.cs"
                            float* csharp2cuda_temp_425 = &((result)[index]);
#line 861 "VectorModule.cs"
                            float csharp2cuda_temp_426 = (a)[index];
#line 861 "VectorModule.cs"
                            float csharp2cuda_temp_427 = __fdiv_rn(__fsub_rn(csharp2cuda_temp_426, mean), deviation);
                            (*(csharp2cuda_temp_425) = csharp2cuda_temp_427);
#line 862 "VectorModule.cs"
#line 862 "VectorModule.cs"
                            float csharp2cuda_temp_428 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_428))))
                            {
#line 862 "VectorModule.cs"
#line 862 "VectorModule.cs"
                                int* csharp2cuda_temp_429 = &((output)->valid);
                                (*(csharp2cuda_temp_429) = 0);
                            }
                        }
#line 859 "VectorModule.cs"
                        int* csharp2cuda_temp_423 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_423));
                    }
                }
            }
#line 865 "VectorModule.cs"
            break;
#line 866 "VectorModule.cs"
        case 49:
#line 867 "VectorModule.cs"
            if (((thread) == (0)))
#line 868 "VectorModule.cs"
            {
#line 869 "VectorModule.cs"
                int count = 0;
#line 870 "VectorModule.cs"
                {
#line 870 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 870 "VectorModule.cs"
                        int csharp2cuda_temp_431 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_431))))
                            break;
#line 871 "VectorModule.cs"
                        {
#line 872 "VectorModule.cs"
                            bool found = false;
#line 873 "VectorModule.cs"
                            {
#line 873 "VectorModule.cs"
                                int prior = 0;
                                while (true)
                                {
                                    if (!(((prior) < (count))))
                                        break;
#line 874 "VectorModule.cs"
#line 874 "VectorModule.cs"
                                    float csharp2cuda_temp_433 = (result)[prior];
#line 874 "VectorModule.cs"
                                    float csharp2cuda_temp_434 = (a)[index];
                                    if (((csharp2cuda_temp_433) == (csharp2cuda_temp_434)))
#line 874 "VectorModule.cs"
                                    {
#line 874 "VectorModule.cs"
#line 874 "VectorModule.cs"
                                        bool* csharp2cuda_temp_435 = &(found);
                                        (*(csharp2cuda_temp_435) = true);
#line 874 "VectorModule.cs"
                                        break;
                                    }
#line 873 "VectorModule.cs"
                                    int* csharp2cuda_temp_432 = &(prior);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_432));
                                }
                            }
#line 875 "VectorModule.cs"
                            if ((!(found)))
                            {
#line 875 "VectorModule.cs"
#line 875 "VectorModule.cs"
                                int* csharp2cuda_temp_436 = &(count);
#line 875 "VectorModule.cs"
                                int csharp2cuda_temp_437 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_436));
#line 875 "VectorModule.cs"
                                float* csharp2cuda_temp_438 = &((result)[csharp2cuda_temp_437]);
#line 875 "VectorModule.cs"
                                float csharp2cuda_temp_439 = (a)[index];
                                (*(csharp2cuda_temp_438) = csharp2cuda_temp_439);
                            }
                        }
#line 870 "VectorModule.cs"
                        int* csharp2cuda_temp_430 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_430));
                    }
                }
#line 877 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 879 "VectorModule.cs"
            break;
#line 880 "VectorModule.cs"
        case 50:
        case 52:
        case 55:
#line 883 "VectorModule.cs"
            {
#line 884 "VectorModule.cs"
                if (((thread) == (0)))
#line 885 "VectorModule.cs"
                {
#line 886 "VectorModule.cs"
#line 886 "VectorModule.cs"
                    int* csharp2cuda_temp_440 = &((output)->boolean_value);
#line 886 "VectorModule.cs"
                    int csharp2cuda_temp_441;
#line 886 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 886 "VectorModule.cs"
                        csharp2cuda_temp_441 = 1;
                    }
                    else
                    {
#line 886 "VectorModule.cs"
                        csharp2cuda_temp_441 = 0;
                    }
                    (*(csharp2cuda_temp_440) = csharp2cuda_temp_441);
#line 887 "VectorModule.cs"
#line 887 "VectorModule.cs"
                    float* csharp2cuda_temp_442 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_442) = 0.0f);
                }
#line 889 "VectorModule.cs"
                __syncthreads();
#line 890 "VectorModule.cs"
                int local_count = 0;
#line 891 "VectorModule.cs"
                bool local_all = true;
#line 892 "VectorModule.cs"
                bool local_any = false;
#line 893 "VectorModule.cs"
                {
#line 893 "VectorModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 893 "VectorModule.cs"
                        int csharp2cuda_temp_445 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_445))))
                            break;
#line 894 "VectorModule.cs"
                        {
#line 895 "VectorModule.cs"
                            int csharp2cuda_temp_446 = (boolean_a)[index];
#line 895 "VectorModule.cs"
                            bool value = ((csharp2cuda_temp_446) != (0));
#line 896 "VectorModule.cs"
                            if (value)
                            {
#line 896 "VectorModule.cs"
#line 896 "VectorModule.cs"
                                int* csharp2cuda_temp_447 = &(local_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_447));
                            }
#line 897 "VectorModule.cs"
#line 897 "VectorModule.cs"
                            bool* csharp2cuda_temp_448 = &(local_all);
#line 897 "VectorModule.cs"
                            bool csharp2cuda_temp_449;
#line 897 "VectorModule.cs"
                            if (local_all)
                            {
#line 897 "VectorModule.cs"
                                csharp2cuda_temp_449 = value;
                            }
                            else
                            {
#line 897 "VectorModule.cs"
                                csharp2cuda_temp_449 = false;
                            }
                            (*(csharp2cuda_temp_448) = csharp2cuda_temp_449);
#line 898 "VectorModule.cs"
#line 898 "VectorModule.cs"
                            bool* csharp2cuda_temp_450 = &(local_any);
#line 898 "VectorModule.cs"
                            bool csharp2cuda_temp_451;
#line 898 "VectorModule.cs"
                            if (!(local_any))
                            {
#line 898 "VectorModule.cs"
                                csharp2cuda_temp_451 = value;
                            }
                            else
                            {
#line 898 "VectorModule.cs"
                                csharp2cuda_temp_451 = true;
                            }
                            (*(csharp2cuda_temp_450) = csharp2cuda_temp_451);
                        }
#line 893 "VectorModule.cs"
                        int* csharp2cuda_temp_443 = &(index);
#line 893 "VectorModule.cs"
                        int csharp2cuda_temp_444 = *(csharp2cuda_temp_443);
                        (*(csharp2cuda_temp_443) = csharp2cuda_i32_add(csharp2cuda_temp_444, blockDim.x));
                    }
                }
#line 900 "VectorModule.cs"
#line 900 "VectorModule.cs"
                bool csharp2cuda_temp_452;
#line 900 "VectorModule.cs"
                if (((opcode) == (55)))
                {
#line 900 "VectorModule.cs"
                    csharp2cuda_temp_452 = ((local_count) != (0));
                }
                else
                {
#line 900 "VectorModule.cs"
                    csharp2cuda_temp_452 = false;
                }
                if (csharp2cuda_temp_452)
                {
#line 901 "VectorModule.cs"
                    atomicAdd(&((output)->boolean_value), local_count);
                }
                else
                {
#line 902 "VectorModule.cs"
#line 902 "VectorModule.cs"
                    bool csharp2cuda_temp_453;
#line 902 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 902 "VectorModule.cs"
                        csharp2cuda_temp_453 = (!(local_all));
                    }
                    else
                    {
#line 902 "VectorModule.cs"
                        csharp2cuda_temp_453 = false;
                    }
                    if (csharp2cuda_temp_453)
                    {
#line 903 "VectorModule.cs"
                        atomicExch(&((output)->boolean_value), 0);
                    }
                    else
                    {
#line 904 "VectorModule.cs"
#line 904 "VectorModule.cs"
                        bool csharp2cuda_temp_454;
#line 904 "VectorModule.cs"
                        if (((opcode) == (52)))
                        {
#line 904 "VectorModule.cs"
                            csharp2cuda_temp_454 = local_any;
                        }
                        else
                        {
#line 904 "VectorModule.cs"
                            csharp2cuda_temp_454 = false;
                        }
                        if (csharp2cuda_temp_454)
                        {
#line 905 "VectorModule.cs"
                            atomicExch(&((output)->boolean_value), 1);
                        }
                    }
                }
#line 906 "VectorModule.cs"
                __syncthreads();
#line 907 "VectorModule.cs"
#line 907 "VectorModule.cs"
                bool csharp2cuda_temp_455;
#line 907 "VectorModule.cs"
                if (((thread) == (0)))
                {
#line 907 "VectorModule.cs"
                    csharp2cuda_temp_455 = ((opcode) == (55));
                }
                else
                {
#line 907 "VectorModule.cs"
                    csharp2cuda_temp_455 = false;
                }
                if (csharp2cuda_temp_455)
#line 908 "VectorModule.cs"
                {
#line 909 "VectorModule.cs"
#line 909 "VectorModule.cs"
                    float* csharp2cuda_temp_456 = &((output)->scalar_value);
#line 909 "VectorModule.cs"
                    int csharp2cuda_temp_457 = (output)->boolean_value;
                    (*(csharp2cuda_temp_456) = ((float)(csharp2cuda_temp_457)));
#line 910 "VectorModule.cs"
#line 910 "VectorModule.cs"
                    int* csharp2cuda_temp_458 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_458) = 0);
                }
#line 912 "VectorModule.cs"
                break;
            }
#line 914 "VectorModule.cs"
        case 51:
        case 54:
        case 57:
#line 917 "VectorModule.cs"
            if (((thread) == (0)))
#line 918 "VectorModule.cs"
            {
#line 919 "VectorModule.cs"
#line 919 "VectorModule.cs"
                int csharp2cuda_temp_459 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_459);
#line 920 "VectorModule.cs"
#line 920 "VectorModule.cs"
                int csharp2cuda_temp_460 = (first)->count;
#line 920 "VectorModule.cs"
                int csharp2cuda_temp_461 = (second)->count;
                if (((csharp2cuda_temp_460) != (csharp2cuda_temp_461)))
                {
#line 920 "VectorModule.cs"
#line 920 "VectorModule.cs"
                    int* csharp2cuda_temp_462 = &((output)->valid);
                    (*(csharp2cuda_temp_462) = 0);
                }
            }
#line 922 "VectorModule.cs"
            __syncthreads();
#line 923 "VectorModule.cs"
            {
#line 923 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 923 "VectorModule.cs"
                    bool csharp2cuda_temp_465 = (output)->valid;
#line 923 "VectorModule.cs"
                    bool csharp2cuda_temp_466;
#line 923 "VectorModule.cs"
                    if (csharp2cuda_temp_465)
                    {
#line 923 "VectorModule.cs"
                        int csharp2cuda_temp_467 = (first)->count;
#line 923 "VectorModule.cs"
                        csharp2cuda_temp_466 = ((index) < (csharp2cuda_temp_467));
                    }
                    else
                    {
#line 923 "VectorModule.cs"
                        csharp2cuda_temp_466 = false;
                    }
                    if (!(csharp2cuda_temp_466))
                        break;
#line 924 "VectorModule.cs"
#line 924 "VectorModule.cs"
                    int* csharp2cuda_temp_468 = &((boolean_result)[index]);
#line 924 "VectorModule.cs"
                    bool csharp2cuda_temp_469;
#line 924 "VectorModule.cs"
                    if (((opcode) == (51)))
                    {
#line 924 "VectorModule.cs"
                        bool csharp2cuda_temp_470 = (boolean_a)[index];
#line 924 "VectorModule.cs"
                        bool csharp2cuda_temp_471;
#line 924 "VectorModule.cs"
                        if (csharp2cuda_temp_470)
                        {
#line 924 "VectorModule.cs"
                            csharp2cuda_temp_471 = (boolean_b)[index];
                        }
                        else
                        {
#line 924 "VectorModule.cs"
                            csharp2cuda_temp_471 = false;
                        }
#line 924 "VectorModule.cs"
                        csharp2cuda_temp_469 = csharp2cuda_temp_471;
                    }
                    else
                    {
#line 925 "VectorModule.cs"
                        bool csharp2cuda_temp_472;
#line 925 "VectorModule.cs"
                        if (((opcode) == (54)))
                        {
#line 925 "VectorModule.cs"
                            bool csharp2cuda_temp_473 = (boolean_a)[index];
#line 925 "VectorModule.cs"
                            bool csharp2cuda_temp_474;
#line 925 "VectorModule.cs"
                            if (!(csharp2cuda_temp_473))
                            {
#line 925 "VectorModule.cs"
                                csharp2cuda_temp_474 = (boolean_b)[index];
                            }
                            else
                            {
#line 925 "VectorModule.cs"
                                csharp2cuda_temp_474 = true;
                            }
#line 925 "VectorModule.cs"
                            csharp2cuda_temp_472 = csharp2cuda_temp_474;
                        }
                        else
                        {
#line 926 "VectorModule.cs"
                            int csharp2cuda_temp_475 = (boolean_a)[index];
#line 926 "VectorModule.cs"
                            int csharp2cuda_temp_476 = (boolean_b)[index];
#line 925 "VectorModule.cs"
                            csharp2cuda_temp_472 = ((csharp2cuda_temp_475) != (csharp2cuda_temp_476));
                        }
#line 924 "VectorModule.cs"
                        csharp2cuda_temp_469 = csharp2cuda_temp_472;
                    }
                    (*(csharp2cuda_temp_468) = csharp2cuda_temp_469);
#line 923 "VectorModule.cs"
                    int* csharp2cuda_temp_463 = &(index);
#line 923 "VectorModule.cs"
                    int csharp2cuda_temp_464 = *(csharp2cuda_temp_463);
                    (*(csharp2cuda_temp_463) = csharp2cuda_i32_add(csharp2cuda_temp_464, blockDim.x));
                }
            }
#line 927 "VectorModule.cs"
            break;
#line 928 "VectorModule.cs"
        case 53:
#line 929 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 929 "VectorModule.cs"
#line 929 "VectorModule.cs"
                int csharp2cuda_temp_477 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_477);
            }
#line 930 "VectorModule.cs"
            __syncthreads();
#line 931 "VectorModule.cs"
            {
#line 931 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 931 "VectorModule.cs"
                    bool csharp2cuda_temp_480 = (output)->valid;
#line 931 "VectorModule.cs"
                    bool csharp2cuda_temp_481;
#line 931 "VectorModule.cs"
                    if (csharp2cuda_temp_480)
                    {
#line 931 "VectorModule.cs"
                        int csharp2cuda_temp_482 = (first)->count;
#line 931 "VectorModule.cs"
                        csharp2cuda_temp_481 = ((index) < (csharp2cuda_temp_482));
                    }
                    else
                    {
#line 931 "VectorModule.cs"
                        csharp2cuda_temp_481 = false;
                    }
                    if (!(csharp2cuda_temp_481))
                        break;
#line 932 "VectorModule.cs"
#line 932 "VectorModule.cs"
                    int* csharp2cuda_temp_483 = &((boolean_result)[index]);
#line 932 "VectorModule.cs"
                    bool csharp2cuda_temp_484 = (boolean_a)[index];
                    (*(csharp2cuda_temp_483) = (!(csharp2cuda_temp_484)));
#line 931 "VectorModule.cs"
                    int* csharp2cuda_temp_478 = &(index);
#line 931 "VectorModule.cs"
                    int csharp2cuda_temp_479 = *(csharp2cuda_temp_478);
                    (*(csharp2cuda_temp_478) = csharp2cuda_i32_add(csharp2cuda_temp_479, blockDim.x));
                }
            }
#line 933 "VectorModule.cs"
            break;
#line 934 "VectorModule.cs"
        case 56:
#line 935 "VectorModule.cs"
            if (((thread) == (0)))
#line 936 "VectorModule.cs"
            {
#line 937 "VectorModule.cs"
                int count = 0;
#line 938 "VectorModule.cs"
                {
#line 938 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 938 "VectorModule.cs"
                        int csharp2cuda_temp_486 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_486))))
                            break;
#line 939 "VectorModule.cs"
                        if ((boolean_a)[index])
                        {
#line 939 "VectorModule.cs"
#line 939 "VectorModule.cs"
                            int* csharp2cuda_temp_487 = &(count);
#line 939 "VectorModule.cs"
                            int csharp2cuda_temp_488 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_487));
#line 939 "VectorModule.cs"
                            float* csharp2cuda_temp_489 = &((result)[csharp2cuda_temp_488]);
                            (*(csharp2cuda_temp_489) = ((float)(index)));
                        }
#line 938 "VectorModule.cs"
                        int* csharp2cuda_temp_485 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_485));
                    }
                }
#line 940 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 942 "VectorModule.cs"
            break;
#line 943 "VectorModule.cs"
        default:
#line 944 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 944 "VectorModule.cs"
#line 944 "VectorModule.cs"
                int* csharp2cuda_temp_490 = &((output)->valid);
                (*(csharp2cuda_temp_490) = 0);
            }
#line 945 "VectorModule.cs"
            break;
    }
}

#line 311 "VectorModule.cs"
__device__ bool mathblocks_vector_geometric_mean_value(
    const float* values,
    int count,
    float* logarithms,
    float* value)
#line 317 "VectorModule.cs"
{
#line 318 "VectorModule.cs"
    if (((count) <= (0)))
    {
#line 319 "VectorModule.cs"
        return false;
    }
#line 320 "VectorModule.cs"
    bool finite = true;
#line 321 "VectorModule.cs"
    {
#line 321 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 322 "VectorModule.cs"
            {
#line 323 "VectorModule.cs"
#line 323 "VectorModule.cs"
                float* csharp2cuda_temp_1 = &((logarithms)[index]);
#line 323 "VectorModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
                (*(csharp2cuda_temp_1) = mathblocks_natural_logarithm(csharp2cuda_temp_2));
#line 324 "VectorModule.cs"
#line 324 "VectorModule.cs"
                float csharp2cuda_temp_3 = (logarithms)[index];
                if ((!(isfinite(csharp2cuda_temp_3))))
                {
#line 325 "VectorModule.cs"
#line 325 "VectorModule.cs"
                    bool* csharp2cuda_temp_4 = &(finite);
                    (*(csharp2cuda_temp_4) = false);
                }
            }
#line 321 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 327 "VectorModule.cs"
    if ((!(finite)))
    {
#line 328 "VectorModule.cs"
        return false;
    }
#line 329 "VectorModule.cs"
#line 329 "VectorModule.cs"
    float* csharp2cuda_temp_5 = value;
#line 329 "VectorModule.cs"
    float csharp2cuda_temp_6 = mathblocks_compensated_sum(logarithms, count);
#line 329 "VectorModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(csharp2cuda_temp_6, ((float)(count)));
    (*(csharp2cuda_temp_5) = mathblocks_exponential(csharp2cuda_temp_7));
#line 330 "VectorModule.cs"
#line 330 "VectorModule.cs"
    float csharp2cuda_temp_8 = *(value);
    return isfinite(csharp2cuda_temp_8);
}

#line 351 "VectorModule.cs"
__device__ float mathblocks_vector_rank_at(
    const float* values,
    int count,
    int position)
#line 356 "VectorModule.cs"
{
#line 357 "VectorModule.cs"
    int less = 0;
#line 358 "VectorModule.cs"
    int equal = 0;
#line 359 "VectorModule.cs"
    {
#line 359 "VectorModule.cs"
        int other = 0;
        while (true)
        {
            if (!(((other) < (count))))
                break;
#line 360 "VectorModule.cs"
            {
#line 361 "VectorModule.cs"
#line 361 "VectorModule.cs"
                float csharp2cuda_temp_1 = (values)[other];
#line 361 "VectorModule.cs"
                float csharp2cuda_temp_2 = (values)[position];
                if (((csharp2cuda_temp_1) < (csharp2cuda_temp_2)))
                {
#line 361 "VectorModule.cs"
#line 361 "VectorModule.cs"
                    int* csharp2cuda_temp_3 = &(less);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                }
                else
                {
#line 362 "VectorModule.cs"
#line 362 "VectorModule.cs"
                    float csharp2cuda_temp_4 = (values)[other];
#line 362 "VectorModule.cs"
                    float csharp2cuda_temp_5 = (values)[position];
                    if (((csharp2cuda_temp_4) == (csharp2cuda_temp_5)))
                    {
#line 362 "VectorModule.cs"
#line 362 "VectorModule.cs"
                        int* csharp2cuda_temp_6 = &(equal);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                    }
                }
            }
#line 359 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(other);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 364 "VectorModule.cs"
#line 364 "VectorModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(__fadd_rn(((float)(equal)), 1.0f), 2.0f);
    return __fadd_rn(((float)(less)), csharp2cuda_temp_7);
}

#line 367 "VectorModule.cs"
__device__ void mathblocks_vector_standardize_moments(
    const float* values,
    int count,
    float* mean,
    float* deviation)
#line 373 "VectorModule.cs"
{
#line 374 "VectorModule.cs"
    float csharp2cuda_temp_0 = mathblocks_compensated_sum(values, count);
#line 374 "VectorModule.cs"
    float average = __fdiv_rn(csharp2cuda_temp_0, ((float)(count)));
#line 375 "VectorModule.cs"
    float variance = 0.0f;
#line 376 "VectorModule.cs"
    {
#line 376 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 377 "VectorModule.cs"
            {
#line 378 "VectorModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
#line 378 "VectorModule.cs"
                float difference = __fsub_rn(csharp2cuda_temp_2, average);
#line 379 "VectorModule.cs"
#line 379 "VectorModule.cs"
                float* csharp2cuda_temp_3 = &(variance);
#line 379 "VectorModule.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, __fmul_rn(difference, difference)));
            }
#line 376 "VectorModule.cs"
            int* csharp2cuda_temp_1 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 381 "VectorModule.cs"
#line 381 "VectorModule.cs"
    float* csharp2cuda_temp_5 = &(variance);
#line 381 "VectorModule.cs"
    float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
    (*(csharp2cuda_temp_5) = __fdiv_rn(csharp2cuda_temp_6, ((float)(count))));
#line 382 "VectorModule.cs"
#line 382 "VectorModule.cs"
    float* csharp2cuda_temp_7 = mean;
    (*(csharp2cuda_temp_7) = average);
#line 384 "VectorModule.cs"
#line 384 "VectorModule.cs"
    float* csharp2cuda_temp_8 = deviation;
#line 384 "VectorModule.cs"
    float csharp2cuda_temp_9;
#line 384 "VectorModule.cs"
    if (isfinite(variance))
    {
#line 384 "VectorModule.cs"
        csharp2cuda_temp_9 = mathblocks_square_root(variance);
    }
    else
    {
#line 384 "VectorModule.cs"
        csharp2cuda_temp_9 = mathblocks_quiet_nan();
    }
    (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
}