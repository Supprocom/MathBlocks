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

#line 116 "VectorModule.cs"
__device__ float mathblocks_compensated_absolute_sum(const float* values, int count);

#line 96 "VectorModule.cs"
__device__ float mathblocks_compensated_product_sum(
    const float* first,
    const float* second,
    int count);

#line 79 "VectorModule.cs"
__device__ float mathblocks_compensated_sum(const float* values, int count);

#line 259 "VectorModule.cs"
__device__ void mathblocks_copy_and_sort(
    const MathBlockSlot* input,
    MathBlockSlot* output);

#line 56 "VectorModule.cs"
__device__ float mathblocks_maximum(float first, float second);

#line 42 "VectorModule.cs"
__device__ float mathblocks_minimum(float first, float second);

#line 70 "VectorModule.cs"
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

#line 133 "VectorModule.cs"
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

#line 116 "VectorModule.cs"
__device__ float mathblocks_compensated_absolute_sum(const float* values, int count)
#line 118 "VectorModule.cs"
{
#line 119 "VectorModule.cs"
    float sum = 0.0f;
#line 120 "VectorModule.cs"
    float correction = 0.0f;
#line 121 "VectorModule.cs"
    {
#line 121 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 122 "VectorModule.cs"
            {
#line 123 "VectorModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 123 "VectorModule.cs"
                float value = fabsf(csharp2cuda_temp_1);
#line 124 "VectorModule.cs"
                float next = __fadd_rn(sum, value);
#line 125 "VectorModule.cs"
#line 125 "VectorModule.cs"
                float* csharp2cuda_temp_2 = &(correction);
#line 125 "VectorModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 125 "VectorModule.cs"
                float csharp2cuda_temp_4;
#line 125 "VectorModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
                {
#line 125 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(sum, next), value);
                }
                else
                {
#line 125 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 128 "VectorModule.cs"
#line 128 "VectorModule.cs"
                float* csharp2cuda_temp_5 = &(sum);
                (*(csharp2cuda_temp_5) = next);
            }
#line 121 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 130 "VectorModule.cs"
    return __fadd_rn(sum, correction);
}

#line 96 "VectorModule.cs"
__device__ float mathblocks_compensated_product_sum(
    const float* first,
    const float* second,
    int count)
#line 101 "VectorModule.cs"
{
#line 102 "VectorModule.cs"
    float sum = 0.0f;
#line 103 "VectorModule.cs"
    float correction = 0.0f;
#line 104 "VectorModule.cs"
    {
#line 104 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 105 "VectorModule.cs"
            {
#line 106 "VectorModule.cs"
                float csharp2cuda_temp_1 = (first)[index];
#line 106 "VectorModule.cs"
                float csharp2cuda_temp_2 = (second)[index];
#line 106 "VectorModule.cs"
                float value = __fmul_rn(csharp2cuda_temp_1, csharp2cuda_temp_2);
#line 107 "VectorModule.cs"
                float next = __fadd_rn(sum, value);
#line 108 "VectorModule.cs"
#line 108 "VectorModule.cs"
                float* csharp2cuda_temp_3 = &(correction);
#line 108 "VectorModule.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 108 "VectorModule.cs"
                float csharp2cuda_temp_5;
#line 108 "VectorModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
                {
#line 108 "VectorModule.cs"
                    csharp2cuda_temp_5 = __fadd_rn(__fsub_rn(sum, next), value);
                }
                else
                {
#line 108 "VectorModule.cs"
                    csharp2cuda_temp_5 = __fadd_rn(__fsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, csharp2cuda_temp_5));
#line 111 "VectorModule.cs"
#line 111 "VectorModule.cs"
                float* csharp2cuda_temp_6 = &(sum);
                (*(csharp2cuda_temp_6) = next);
            }
#line 104 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 113 "VectorModule.cs"
    return __fadd_rn(sum, correction);
}

#line 79 "VectorModule.cs"
__device__ float mathblocks_compensated_sum(const float* values, int count)
#line 81 "VectorModule.cs"
{
#line 82 "VectorModule.cs"
    float sum = 0.0f;
#line 83 "VectorModule.cs"
    float correction = 0.0f;
#line 84 "VectorModule.cs"
    {
#line 84 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 85 "VectorModule.cs"
            {
#line 86 "VectorModule.cs"
                float value = (values)[index];
#line 87 "VectorModule.cs"
                float next = __fadd_rn(sum, value);
#line 88 "VectorModule.cs"
#line 88 "VectorModule.cs"
                float* csharp2cuda_temp_1 = &(correction);
#line 88 "VectorModule.cs"
                float csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 88 "VectorModule.cs"
                float csharp2cuda_temp_3;
#line 88 "VectorModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
                {
#line 88 "VectorModule.cs"
                    csharp2cuda_temp_3 = __fadd_rn(__fsub_rn(sum, next), value);
                }
                else
                {
#line 88 "VectorModule.cs"
                    csharp2cuda_temp_3 = __fadd_rn(__fsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_1) = __fadd_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 91 "VectorModule.cs"
#line 91 "VectorModule.cs"
                float* csharp2cuda_temp_4 = &(sum);
                (*(csharp2cuda_temp_4) = next);
            }
#line 84 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 93 "VectorModule.cs"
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

#line 56 "VectorModule.cs"
__device__ float mathblocks_maximum(float first, float second)
#line 58 "VectorModule.cs"
{
#line 59 "VectorModule.cs"
#line 59 "VectorModule.cs"
    bool csharp2cuda_temp_0;
#line 59 "VectorModule.cs"
    if (!(isnan(first)))
    {
#line 59 "VectorModule.cs"
        csharp2cuda_temp_0 = isnan(second);
    }
    else
    {
#line 59 "VectorModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 60 "VectorModule.cs"
        return mathblocks_quiet_nan();
    }
#line 61 "VectorModule.cs"
    if (((first) > (second)))
    {
#line 62 "VectorModule.cs"
        return first;
    }
#line 63 "VectorModule.cs"
    if (((second) > (first)))
    {
#line 64 "VectorModule.cs"
        return second;
    }
#line 65 "VectorModule.cs"
    if (((first) == (0.0f)))
    {
#line 66 "VectorModule.cs"
#line 66 "VectorModule.cs"
        float csharp2cuda_temp_1;
#line 66 "VectorModule.cs"
        if (signbit(((double)(first))))
        {
#line 66 "VectorModule.cs"
            csharp2cuda_temp_1 = second;
        }
        else
        {
#line 66 "VectorModule.cs"
            csharp2cuda_temp_1 = first;
        }
        return csharp2cuda_temp_1;
    }
#line 67 "VectorModule.cs"
    return first;
}

#line 42 "VectorModule.cs"
__device__ float mathblocks_minimum(float first, float second)
#line 44 "VectorModule.cs"
{
#line 45 "VectorModule.cs"
#line 45 "VectorModule.cs"
    bool csharp2cuda_temp_0;
#line 45 "VectorModule.cs"
    if (!(isnan(first)))
    {
#line 45 "VectorModule.cs"
        csharp2cuda_temp_0 = isnan(second);
    }
    else
    {
#line 45 "VectorModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 46 "VectorModule.cs"
        return mathblocks_quiet_nan();
    }
#line 47 "VectorModule.cs"
    if (((first) < (second)))
    {
#line 48 "VectorModule.cs"
        return first;
    }
#line 49 "VectorModule.cs"
    if (((second) < (first)))
    {
#line 50 "VectorModule.cs"
        return second;
    }
#line 51 "VectorModule.cs"
    if (((first) == (0.0f)))
    {
#line 52 "VectorModule.cs"
#line 52 "VectorModule.cs"
        float csharp2cuda_temp_1;
#line 52 "VectorModule.cs"
        if (signbit(((double)(first))))
        {
#line 52 "VectorModule.cs"
            csharp2cuda_temp_1 = first;
        }
        else
        {
#line 52 "VectorModule.cs"
            csharp2cuda_temp_1 = second;
        }
        return csharp2cuda_temp_1;
    }
#line 53 "VectorModule.cs"
    return first;
}

#line 70 "VectorModule.cs"
__device__ bool mathblocks_nonnegative_integer(float value, int* result)
#line 72 "VectorModule.cs"
{
#line 73 "VectorModule.cs"
#line 73 "VectorModule.cs"
    bool csharp2cuda_temp_0;
#line 73 "VectorModule.cs"
    if (!(((value) < (0.0f))))
    {
#line 73 "VectorModule.cs"
        csharp2cuda_temp_0 = ((value) > (2.1474836E+09f));
    }
    else
    {
#line 73 "VectorModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 73 "VectorModule.cs"
    bool csharp2cuda_temp_1;
#line 73 "VectorModule.cs"
    if (!(csharp2cuda_temp_0))
    {
#line 73 "VectorModule.cs"
        csharp2cuda_temp_1 = ((value) != (truncf(value)));
    }
    else
    {
#line 73 "VectorModule.cs"
        csharp2cuda_temp_1 = true;
    }
    if (csharp2cuda_temp_1)
    {
#line 74 "VectorModule.cs"
        return false;
    }
#line 75 "VectorModule.cs"
#line 75 "VectorModule.cs"
    int* csharp2cuda_temp_2 = result;
    (*(csharp2cuda_temp_2) = csharp2cuda_f64_to_i32(value));
#line 76 "VectorModule.cs"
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

#line 133 "VectorModule.cs"
__device__ void mathblocks_set_vector_shape(MathBlockSlot* output, int count)
#line 135 "VectorModule.cs"
{
#line 136 "VectorModule.cs"
#line 136 "VectorModule.cs"
    int* csharp2cuda_temp_0 = &((output)->rows);
    (*(csharp2cuda_temp_0) = count);
#line 137 "VectorModule.cs"
#line 137 "VectorModule.cs"
    int* csharp2cuda_temp_1 = &((output)->columns);
    (*(csharp2cuda_temp_1) = 0);
#line 138 "VectorModule.cs"
#line 138 "VectorModule.cs"
    int* csharp2cuda_temp_2 = &((output)->count);
    (*(csharp2cuda_temp_2) = count);
#line 139 "VectorModule.cs"
#line 139 "VectorModule.cs"
    bool csharp2cuda_temp_3;
#line 139 "VectorModule.cs"
    if (!(((count) < (0))))
    {
#line 139 "VectorModule.cs"
        int csharp2cuda_temp_4 = (output)->capacity;
#line 139 "VectorModule.cs"
        csharp2cuda_temp_3 = ((count) > (csharp2cuda_temp_4));
    }
    else
    {
#line 139 "VectorModule.cs"
        csharp2cuda_temp_3 = true;
    }
    if (csharp2cuda_temp_3)
#line 140 "VectorModule.cs"
    {
#line 141 "VectorModule.cs"
#line 141 "VectorModule.cs"
        int* csharp2cuda_temp_5 = &((output)->valid);
        (*(csharp2cuda_temp_5) = 0);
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
        int* csharp2cuda_temp_6 = &((output)->columns);
        (*(csharp2cuda_temp_6) = 0);
#line 405 "VectorModule.cs"
#line 405 "VectorModule.cs"
        int* csharp2cuda_temp_7 = &((output)->count);
        (*(csharp2cuda_temp_7) = 0);
#line 406 "VectorModule.cs"
#line 406 "VectorModule.cs"
        int* csharp2cuda_temp_8 = &((output)->valid);
#line 406 "VectorModule.cs"
        bool csharp2cuda_temp_9;
#line 406 "VectorModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 406 "VectorModule.cs"
            csharp2cuda_temp_9 = (first)->valid;
        }
        else
        {
#line 406 "VectorModule.cs"
            csharp2cuda_temp_9 = true;
        }
        (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
#line 407 "VectorModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 408 "VectorModule.cs"
#line 408 "VectorModule.cs"
            int* csharp2cuda_temp_10 = &((output)->valid);
#line 408 "VectorModule.cs"
            bool csharp2cuda_temp_11 = (output)->valid;
#line 408 "VectorModule.cs"
            bool csharp2cuda_temp_12;
#line 408 "VectorModule.cs"
            if (csharp2cuda_temp_11)
            {
#line 408 "VectorModule.cs"
                csharp2cuda_temp_12 = (second)->valid;
            }
            else
            {
#line 408 "VectorModule.cs"
                csharp2cuda_temp_12 = false;
            }
            (*(csharp2cuda_temp_10) = csharp2cuda_temp_12);
        }
#line 409 "VectorModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 410 "VectorModule.cs"
#line 410 "VectorModule.cs"
            int* csharp2cuda_temp_13 = &((output)->valid);
#line 410 "VectorModule.cs"
            bool csharp2cuda_temp_14 = (output)->valid;
#line 410 "VectorModule.cs"
            bool csharp2cuda_temp_15;
#line 410 "VectorModule.cs"
            if (csharp2cuda_temp_14)
            {
#line 410 "VectorModule.cs"
                csharp2cuda_temp_15 = (third)->valid;
            }
            else
            {
#line 410 "VectorModule.cs"
                csharp2cuda_temp_15 = false;
            }
            (*(csharp2cuda_temp_13) = csharp2cuda_temp_15);
        }
    }
#line 412 "VectorModule.cs"
    __syncthreads();
#line 413 "VectorModule.cs"
#line 413 "VectorModule.cs"
    bool csharp2cuda_temp_16 = (output)->valid;
    if ((!(csharp2cuda_temp_16)))
    {
#line 414 "VectorModule.cs"
        return;
    }
#line 416 "VectorModule.cs"
    float* csharp2cuda_temp_17;
#line 416 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 416 "VectorModule.cs"
        csharp2cuda_temp_17 = ((float*)(nullptr));
    }
    else
    {
#line 416 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_18 = (first)->data_pointer;
#line 416 "VectorModule.cs"
        csharp2cuda_temp_17 = ((float*)(csharp2cuda_temp_18));
    }
#line 416 "VectorModule.cs"
    const float* a = csharp2cuda_temp_17;
#line 417 "VectorModule.cs"
    float* csharp2cuda_temp_19;
#line 417 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 417 "VectorModule.cs"
        csharp2cuda_temp_19 = ((float*)(nullptr));
    }
    else
    {
#line 417 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_20 = (second)->data_pointer;
#line 417 "VectorModule.cs"
        csharp2cuda_temp_19 = ((float*)(csharp2cuda_temp_20));
    }
#line 417 "VectorModule.cs"
    const float* b = csharp2cuda_temp_19;
#line 418 "VectorModule.cs"
    float* csharp2cuda_temp_21;
#line 418 "VectorModule.cs"
    if (((((void*)(third))) == (((void*)(nullptr)))))
    {
#line 418 "VectorModule.cs"
        csharp2cuda_temp_21 = ((float*)(nullptr));
    }
    else
    {
#line 418 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_22 = (third)->data_pointer;
#line 418 "VectorModule.cs"
        csharp2cuda_temp_21 = ((float*)(csharp2cuda_temp_22));
    }
#line 418 "VectorModule.cs"
    const float* c = csharp2cuda_temp_21;
#line 419 "VectorModule.cs"
    int* csharp2cuda_temp_23;
#line 419 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 419 "VectorModule.cs"
        csharp2cuda_temp_23 = ((int*)(nullptr));
    }
    else
    {
#line 419 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_24 = (first)->data_pointer;
#line 419 "VectorModule.cs"
        csharp2cuda_temp_23 = ((int*)(csharp2cuda_temp_24));
    }
#line 419 "VectorModule.cs"
    const int* boolean_a = csharp2cuda_temp_23;
#line 420 "VectorModule.cs"
    int* csharp2cuda_temp_25;
#line 420 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 420 "VectorModule.cs"
        csharp2cuda_temp_25 = ((int*)(nullptr));
    }
    else
    {
#line 420 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_26 = (second)->data_pointer;
#line 420 "VectorModule.cs"
        csharp2cuda_temp_25 = ((int*)(csharp2cuda_temp_26));
    }
#line 420 "VectorModule.cs"
    const int* boolean_b = csharp2cuda_temp_25;
#line 421 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_27 = (output)->data_pointer;
#line 421 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_28;
#line 421 "VectorModule.cs"
    if (((csharp2cuda_temp_27) != (((unsigned long long)(0)))))
    {
#line 421 "VectorModule.cs"
        csharp2cuda_temp_28 = (output)->data_pointer;
    }
    else
    {
#line 421 "VectorModule.cs"
        csharp2cuda_temp_28 = (output)->scratch_pointer;
    }
#line 421 "VectorModule.cs"
    float* result = ((float*)(csharp2cuda_temp_28));
#line 424 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_29 = (output)->data_pointer;
#line 424 "VectorModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_29));
#line 426 "VectorModule.cs"
    switch (opcode)
    {
#line 428 "VectorModule.cs"
        case 0:
#line 429 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 429 "VectorModule.cs"
#line 429 "VectorModule.cs"
                int csharp2cuda_temp_30 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_30);
            }
#line 430 "VectorModule.cs"
            __syncthreads();
#line 431 "VectorModule.cs"
            {
#line 431 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 431 "VectorModule.cs"
                    bool csharp2cuda_temp_33 = (output)->valid;
#line 431 "VectorModule.cs"
                    bool csharp2cuda_temp_34;
#line 431 "VectorModule.cs"
                    if (csharp2cuda_temp_33)
                    {
#line 431 "VectorModule.cs"
                        int csharp2cuda_temp_35 = (first)->count;
#line 431 "VectorModule.cs"
                        csharp2cuda_temp_34 = ((index) < (csharp2cuda_temp_35));
                    }
                    else
                    {
#line 431 "VectorModule.cs"
                        csharp2cuda_temp_34 = false;
                    }
                    if (!(csharp2cuda_temp_34))
                        break;
#line 432 "VectorModule.cs"
                    {
#line 435 "VectorModule.cs"
                        float csharp2cuda_temp_36 = (a)[index];
#line 435 "VectorModule.cs"
                        float value = fabsf(csharp2cuda_temp_36);
#line 436 "VectorModule.cs"
#line 436 "VectorModule.cs"
                        float* csharp2cuda_temp_37 = &((result)[index]);
                        (*(csharp2cuda_temp_37) = value);
#line 437 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 437 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 431 "VectorModule.cs"
                    int* csharp2cuda_temp_31 = &(index);
#line 431 "VectorModule.cs"
                    int csharp2cuda_temp_32 = *(csharp2cuda_temp_31);
                    (*(csharp2cuda_temp_31) = csharp2cuda_i32_add(csharp2cuda_temp_32, blockDim.x));
                }
            }
#line 439 "VectorModule.cs"
            break;
#line 440 "VectorModule.cs"
        case 1:
#line 441 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 441 "VectorModule.cs"
#line 441 "VectorModule.cs"
                int csharp2cuda_temp_38 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_38);
            }
#line 442 "VectorModule.cs"
            __syncthreads();
#line 443 "VectorModule.cs"
            {
#line 443 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 443 "VectorModule.cs"
                    bool csharp2cuda_temp_41 = (output)->valid;
#line 443 "VectorModule.cs"
                    bool csharp2cuda_temp_42;
#line 443 "VectorModule.cs"
                    if (csharp2cuda_temp_41)
                    {
#line 443 "VectorModule.cs"
                        int csharp2cuda_temp_43 = (first)->count;
#line 443 "VectorModule.cs"
                        csharp2cuda_temp_42 = ((index) < (csharp2cuda_temp_43));
                    }
                    else
                    {
#line 443 "VectorModule.cs"
                        csharp2cuda_temp_42 = false;
                    }
                    if (!(csharp2cuda_temp_42))
                        break;
#line 444 "VectorModule.cs"
                    {
#line 445 "VectorModule.cs"
#line 445 "VectorModule.cs"
                        float* csharp2cuda_temp_44 = &((result)[index]);
#line 445 "VectorModule.cs"
                        float csharp2cuda_temp_45 = (a)[index];
#line 445 "VectorModule.cs"
                        float csharp2cuda_temp_46 = (second)->scalar_value;
                        (*(csharp2cuda_temp_44) = __fadd_rn(csharp2cuda_temp_45, csharp2cuda_temp_46));
#line 447 "VectorModule.cs"
#line 447 "VectorModule.cs"
                        float csharp2cuda_temp_47 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_47))))
                        {
#line 447 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 443 "VectorModule.cs"
                    int* csharp2cuda_temp_39 = &(index);
#line 443 "VectorModule.cs"
                    int csharp2cuda_temp_40 = *(csharp2cuda_temp_39);
                    (*(csharp2cuda_temp_39) = csharp2cuda_i32_add(csharp2cuda_temp_40, blockDim.x));
                }
            }
#line 449 "VectorModule.cs"
            break;
#line 450 "VectorModule.cs"
        case 2:
        case 9:
        case 26:
        case 47:
#line 454 "VectorModule.cs"
            if (((thread) == (0)))
#line 455 "VectorModule.cs"
            {
#line 456 "VectorModule.cs"
#line 456 "VectorModule.cs"
                int csharp2cuda_temp_48 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_48);
#line 457 "VectorModule.cs"
#line 457 "VectorModule.cs"
                int csharp2cuda_temp_49 = (first)->count;
#line 457 "VectorModule.cs"
                int csharp2cuda_temp_50 = (second)->count;
                if (((csharp2cuda_temp_49) != (csharp2cuda_temp_50)))
                {
#line 457 "VectorModule.cs"
#line 457 "VectorModule.cs"
                    int* csharp2cuda_temp_51 = &((output)->valid);
                    (*(csharp2cuda_temp_51) = 0);
                }
            }
#line 459 "VectorModule.cs"
            __syncthreads();
#line 460 "VectorModule.cs"
            {
#line 460 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 460 "VectorModule.cs"
                    bool csharp2cuda_temp_54 = (output)->valid;
#line 460 "VectorModule.cs"
                    bool csharp2cuda_temp_55;
#line 460 "VectorModule.cs"
                    if (csharp2cuda_temp_54)
                    {
#line 460 "VectorModule.cs"
                        int csharp2cuda_temp_56 = (first)->count;
#line 460 "VectorModule.cs"
                        csharp2cuda_temp_55 = ((index) < (csharp2cuda_temp_56));
                    }
                    else
                    {
#line 460 "VectorModule.cs"
                        csharp2cuda_temp_55 = false;
                    }
                    if (!(csharp2cuda_temp_55))
                        break;
#line 461 "VectorModule.cs"
                    {
#line 462 "VectorModule.cs"
                        float csharp2cuda_temp_57;
#line 462 "VectorModule.cs"
                        if (((opcode) == (2)))
                        {
#line 462 "VectorModule.cs"
                            float csharp2cuda_temp_58 = (a)[index];
#line 462 "VectorModule.cs"
                            float csharp2cuda_temp_59 = (b)[index];
#line 462 "VectorModule.cs"
                            csharp2cuda_temp_57 = __fadd_rn(csharp2cuda_temp_58, csharp2cuda_temp_59);
                        }
                        else
                        {
#line 463 "VectorModule.cs"
                            float csharp2cuda_temp_60;
#line 463 "VectorModule.cs"
                            if (((opcode) == (9)))
                            {
#line 463 "VectorModule.cs"
                                float csharp2cuda_temp_61 = (a)[index];
#line 463 "VectorModule.cs"
                                float csharp2cuda_temp_62 = (b)[index];
#line 463 "VectorModule.cs"
                                csharp2cuda_temp_60 = __fdiv_rn(csharp2cuda_temp_61, csharp2cuda_temp_62);
                            }
                            else
                            {
#line 464 "VectorModule.cs"
                                float csharp2cuda_temp_63;
#line 464 "VectorModule.cs"
                                if (((opcode) == (26)))
                                {
#line 464 "VectorModule.cs"
                                    float csharp2cuda_temp_64 = (a)[index];
#line 464 "VectorModule.cs"
                                    float csharp2cuda_temp_65 = (b)[index];
#line 464 "VectorModule.cs"
                                    csharp2cuda_temp_63 = __fmul_rn(csharp2cuda_temp_64, csharp2cuda_temp_65);
                                }
                                else
                                {
#line 465 "VectorModule.cs"
                                    float csharp2cuda_temp_66 = (a)[index];
#line 465 "VectorModule.cs"
                                    float csharp2cuda_temp_67 = (b)[index];
#line 464 "VectorModule.cs"
                                    csharp2cuda_temp_63 = __fsub_rn(csharp2cuda_temp_66, csharp2cuda_temp_67);
                                }
#line 463 "VectorModule.cs"
                                csharp2cuda_temp_60 = csharp2cuda_temp_63;
                            }
#line 462 "VectorModule.cs"
                            csharp2cuda_temp_57 = csharp2cuda_temp_60;
                        }
#line 462 "VectorModule.cs"
                        float value = csharp2cuda_temp_57;
#line 466 "VectorModule.cs"
#line 466 "VectorModule.cs"
                        float* csharp2cuda_temp_68 = &((result)[index]);
                        (*(csharp2cuda_temp_68) = value);
#line 468 "VectorModule.cs"
#line 468 "VectorModule.cs"
                        bool csharp2cuda_temp_69;
#line 468 "VectorModule.cs"
                        if (((opcode) == (9)))
                        {
#line 468 "VectorModule.cs"
                            float csharp2cuda_temp_70 = (a)[index];
#line 468 "VectorModule.cs"
                            bool csharp2cuda_temp_71;
#line 468 "VectorModule.cs"
                            if (!((!(isfinite(csharp2cuda_temp_70)))))
                            {
#line 468 "VectorModule.cs"
                                float csharp2cuda_temp_72 = (b)[index];
#line 468 "VectorModule.cs"
                                csharp2cuda_temp_71 = (!(isfinite(csharp2cuda_temp_72)));
                            }
                            else
                            {
#line 468 "VectorModule.cs"
                                csharp2cuda_temp_71 = true;
                            }
#line 468 "VectorModule.cs"
                            csharp2cuda_temp_69 = csharp2cuda_temp_71;
                        }
                        else
                        {
#line 468 "VectorModule.cs"
                            csharp2cuda_temp_69 = false;
                        }
#line 468 "VectorModule.cs"
                        bool csharp2cuda_temp_73;
#line 468 "VectorModule.cs"
                        if (!(csharp2cuda_temp_69))
                        {
#line 468 "VectorModule.cs"
                            csharp2cuda_temp_73 = (!(isfinite(value)));
                        }
                        else
                        {
#line 468 "VectorModule.cs"
                            csharp2cuda_temp_73 = true;
                        }
                        if (csharp2cuda_temp_73)
                        {
#line 469 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 460 "VectorModule.cs"
                    int* csharp2cuda_temp_52 = &(index);
#line 460 "VectorModule.cs"
                    int csharp2cuda_temp_53 = *(csharp2cuda_temp_52);
                    (*(csharp2cuda_temp_52) = csharp2cuda_i32_add(csharp2cuda_temp_53, blockDim.x));
                }
            }
#line 471 "VectorModule.cs"
            break;
#line 472 "VectorModule.cs"
        case 3:
#line 473 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 473 "VectorModule.cs"
#line 473 "VectorModule.cs"
                int csharp2cuda_temp_74 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_74, 1));
            }
#line 474 "VectorModule.cs"
            __syncthreads();
#line 475 "VectorModule.cs"
            {
#line 475 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 475 "VectorModule.cs"
                    bool csharp2cuda_temp_77 = (output)->valid;
#line 475 "VectorModule.cs"
                    bool csharp2cuda_temp_78;
#line 475 "VectorModule.cs"
                    if (csharp2cuda_temp_77)
                    {
#line 475 "VectorModule.cs"
                        int csharp2cuda_temp_79 = (first)->count;
#line 475 "VectorModule.cs"
                        csharp2cuda_temp_78 = ((index) < (csharp2cuda_temp_79));
                    }
                    else
                    {
#line 475 "VectorModule.cs"
                        csharp2cuda_temp_78 = false;
                    }
                    if (!(csharp2cuda_temp_78))
                        break;
#line 476 "VectorModule.cs"
                    {
#line 477 "VectorModule.cs"
#line 477 "VectorModule.cs"
                        float* csharp2cuda_temp_80 = &((result)[index]);
#line 477 "VectorModule.cs"
                        float csharp2cuda_temp_81 = (a)[index];
                        (*(csharp2cuda_temp_80) = csharp2cuda_temp_81);
#line 478 "VectorModule.cs"
#line 478 "VectorModule.cs"
                        float csharp2cuda_temp_82 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_82))))
                        {
#line 478 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 475 "VectorModule.cs"
                    int* csharp2cuda_temp_75 = &(index);
#line 475 "VectorModule.cs"
                    int csharp2cuda_temp_76 = *(csharp2cuda_temp_75);
                    (*(csharp2cuda_temp_75) = csharp2cuda_i32_add(csharp2cuda_temp_76, blockDim.x));
                }
            }
#line 480 "VectorModule.cs"
#line 480 "VectorModule.cs"
            bool csharp2cuda_temp_83;
#line 480 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 480 "VectorModule.cs"
                csharp2cuda_temp_83 = (output)->valid;
            }
            else
            {
#line 480 "VectorModule.cs"
                csharp2cuda_temp_83 = false;
            }
            if (csharp2cuda_temp_83)
#line 481 "VectorModule.cs"
            {
#line 482 "VectorModule.cs"
#line 482 "VectorModule.cs"
                int csharp2cuda_temp_84 = (first)->count;
#line 482 "VectorModule.cs"
                float* csharp2cuda_temp_85 = &((result)[csharp2cuda_temp_84]);
#line 482 "VectorModule.cs"
                float csharp2cuda_temp_86 = (second)->scalar_value;
                (*(csharp2cuda_temp_85) = csharp2cuda_temp_86);
#line 483 "VectorModule.cs"
#line 483 "VectorModule.cs"
                float csharp2cuda_temp_87 = (second)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_87))))
                {
#line 483 "VectorModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 485 "VectorModule.cs"
            break;
#line 486 "VectorModule.cs"
        case 4:
        case 5:
#line 488 "VectorModule.cs"
#line 488 "VectorModule.cs"
            bool csharp2cuda_temp_88;
#line 488 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 489 "VectorModule.cs"
                int csharp2cuda_temp_89 = (first)->count;
#line 489 "VectorModule.cs"
                float* csharp2cuda_temp_90 = &((output)->scalar_value);
#line 489 "VectorModule.cs"
                bool csharp2cuda_temp_91 = mathblocks_vector_arg_extreme_value(a, csharp2cuda_temp_89, ((opcode) == (4)), csharp2cuda_temp_90);
#line 488 "VectorModule.cs"
                csharp2cuda_temp_88 = (!(csharp2cuda_temp_91));
            }
            else
            {
#line 488 "VectorModule.cs"
                csharp2cuda_temp_88 = false;
            }
            if (csharp2cuda_temp_88)
            {
#line 490 "VectorModule.cs"
#line 490 "VectorModule.cs"
                int* csharp2cuda_temp_92 = &((output)->valid);
                (*(csharp2cuda_temp_92) = 0);
            }
#line 491 "VectorModule.cs"
            break;
#line 492 "VectorModule.cs"
        case 6:
#line 493 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 493 "VectorModule.cs"
#line 493 "VectorModule.cs"
                int csharp2cuda_temp_93 = (first)->count;
#line 493 "VectorModule.cs"
                int csharp2cuda_temp_94 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_93, csharp2cuda_temp_94));
            }
#line 494 "VectorModule.cs"
            __syncthreads();
#line 495 "VectorModule.cs"
            {
#line 495 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 495 "VectorModule.cs"
                    bool csharp2cuda_temp_97 = (output)->valid;
#line 495 "VectorModule.cs"
                    bool csharp2cuda_temp_98;
#line 495 "VectorModule.cs"
                    if (csharp2cuda_temp_97)
                    {
#line 495 "VectorModule.cs"
                        int csharp2cuda_temp_99 = (first)->count;
#line 495 "VectorModule.cs"
                        csharp2cuda_temp_98 = ((index) < (csharp2cuda_temp_99));
                    }
                    else
                    {
#line 495 "VectorModule.cs"
                        csharp2cuda_temp_98 = false;
                    }
                    if (!(csharp2cuda_temp_98))
                        break;
#line 496 "VectorModule.cs"
                    {
#line 497 "VectorModule.cs"
#line 497 "VectorModule.cs"
                        float* csharp2cuda_temp_100 = &((result)[index]);
#line 497 "VectorModule.cs"
                        float csharp2cuda_temp_101 = (a)[index];
                        (*(csharp2cuda_temp_100) = csharp2cuda_temp_101);
#line 498 "VectorModule.cs"
#line 498 "VectorModule.cs"
                        float csharp2cuda_temp_102 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_102))))
                        {
#line 498 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 495 "VectorModule.cs"
                    int* csharp2cuda_temp_95 = &(index);
#line 495 "VectorModule.cs"
                    int csharp2cuda_temp_96 = *(csharp2cuda_temp_95);
                    (*(csharp2cuda_temp_95) = csharp2cuda_i32_add(csharp2cuda_temp_96, blockDim.x));
                }
            }
#line 500 "VectorModule.cs"
            {
#line 500 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 500 "VectorModule.cs"
                    bool csharp2cuda_temp_105 = (output)->valid;
#line 500 "VectorModule.cs"
                    bool csharp2cuda_temp_106;
#line 500 "VectorModule.cs"
                    if (csharp2cuda_temp_105)
                    {
#line 500 "VectorModule.cs"
                        int csharp2cuda_temp_107 = (second)->count;
#line 500 "VectorModule.cs"
                        csharp2cuda_temp_106 = ((index) < (csharp2cuda_temp_107));
                    }
                    else
                    {
#line 500 "VectorModule.cs"
                        csharp2cuda_temp_106 = false;
                    }
                    if (!(csharp2cuda_temp_106))
                        break;
#line 501 "VectorModule.cs"
                    {
#line 502 "VectorModule.cs"
#line 502 "VectorModule.cs"
                        int csharp2cuda_temp_108 = (first)->count;
#line 502 "VectorModule.cs"
                        float* csharp2cuda_temp_109 = &((result)[csharp2cuda_i32_add(csharp2cuda_temp_108, index)]);
#line 502 "VectorModule.cs"
                        float csharp2cuda_temp_110 = (b)[index];
                        (*(csharp2cuda_temp_109) = csharp2cuda_temp_110);
#line 503 "VectorModule.cs"
#line 503 "VectorModule.cs"
                        float csharp2cuda_temp_111 = (b)[index];
                        if ((!(isfinite(csharp2cuda_temp_111))))
                        {
#line 503 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 500 "VectorModule.cs"
                    int* csharp2cuda_temp_103 = &(index);
#line 500 "VectorModule.cs"
                    int csharp2cuda_temp_104 = *(csharp2cuda_temp_103);
                    (*(csharp2cuda_temp_103) = csharp2cuda_i32_add(csharp2cuda_temp_104, blockDim.x));
                }
            }
#line 505 "VectorModule.cs"
            break;
#line 506 "VectorModule.cs"
        case 7:
#line 507 "VectorModule.cs"
            if (((thread) == (0)))
#line 508 "VectorModule.cs"
            {
#line 509 "VectorModule.cs"
#line 509 "VectorModule.cs"
                int csharp2cuda_temp_112 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_112);
#line 510 "VectorModule.cs"
                float product = 1.0f;
#line 511 "VectorModule.cs"
                {
#line 511 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 511 "VectorModule.cs"
                        bool csharp2cuda_temp_114 = (output)->valid;
#line 511 "VectorModule.cs"
                        bool csharp2cuda_temp_115;
#line 511 "VectorModule.cs"
                        if (csharp2cuda_temp_114)
                        {
#line 511 "VectorModule.cs"
                            int csharp2cuda_temp_116 = (first)->count;
#line 511 "VectorModule.cs"
                            csharp2cuda_temp_115 = ((index) < (csharp2cuda_temp_116));
                        }
                        else
                        {
#line 511 "VectorModule.cs"
                            csharp2cuda_temp_115 = false;
                        }
                        if (!(csharp2cuda_temp_115))
                            break;
#line 512 "VectorModule.cs"
                        {
#line 513 "VectorModule.cs"
#line 513 "VectorModule.cs"
                            float* csharp2cuda_temp_117 = &(product);
#line 513 "VectorModule.cs"
                            float csharp2cuda_temp_118 = *(csharp2cuda_temp_117);
#line 513 "VectorModule.cs"
                            float csharp2cuda_temp_119 = (a)[index];
                            (*(csharp2cuda_temp_117) = __fmul_rn(csharp2cuda_temp_118, csharp2cuda_temp_119));
#line 514 "VectorModule.cs"
#line 514 "VectorModule.cs"
                            float* csharp2cuda_temp_120 = &((result)[index]);
                            (*(csharp2cuda_temp_120) = product);
#line 515 "VectorModule.cs"
                            if ((!(isfinite(product))))
                            {
#line 515 "VectorModule.cs"
#line 515 "VectorModule.cs"
                                int* csharp2cuda_temp_121 = &((output)->valid);
                                (*(csharp2cuda_temp_121) = 0);
                            }
                        }
#line 511 "VectorModule.cs"
                        int* csharp2cuda_temp_113 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_113));
                    }
                }
            }
#line 518 "VectorModule.cs"
            break;
#line 519 "VectorModule.cs"
        case 8:
#line 520 "VectorModule.cs"
            if (((thread) == (0)))
#line 521 "VectorModule.cs"
            {
#line 522 "VectorModule.cs"
#line 522 "VectorModule.cs"
                int csharp2cuda_temp_122 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_122);
#line 523 "VectorModule.cs"
                float sum = 0.0f;
#line 524 "VectorModule.cs"
                {
#line 524 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 524 "VectorModule.cs"
                        bool csharp2cuda_temp_124 = (output)->valid;
#line 524 "VectorModule.cs"
                        bool csharp2cuda_temp_125;
#line 524 "VectorModule.cs"
                        if (csharp2cuda_temp_124)
                        {
#line 524 "VectorModule.cs"
                            int csharp2cuda_temp_126 = (first)->count;
#line 524 "VectorModule.cs"
                            csharp2cuda_temp_125 = ((index) < (csharp2cuda_temp_126));
                        }
                        else
                        {
#line 524 "VectorModule.cs"
                            csharp2cuda_temp_125 = false;
                        }
                        if (!(csharp2cuda_temp_125))
                            break;
#line 525 "VectorModule.cs"
                        {
#line 526 "VectorModule.cs"
#line 526 "VectorModule.cs"
                            float* csharp2cuda_temp_127 = &(sum);
#line 526 "VectorModule.cs"
                            float csharp2cuda_temp_128 = *(csharp2cuda_temp_127);
#line 526 "VectorModule.cs"
                            float csharp2cuda_temp_129 = (a)[index];
                            (*(csharp2cuda_temp_127) = __fadd_rn(csharp2cuda_temp_128, csharp2cuda_temp_129));
#line 527 "VectorModule.cs"
#line 527 "VectorModule.cs"
                            float* csharp2cuda_temp_130 = &((result)[index]);
                            (*(csharp2cuda_temp_130) = sum);
#line 528 "VectorModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 528 "VectorModule.cs"
#line 528 "VectorModule.cs"
                                int* csharp2cuda_temp_131 = &((output)->valid);
                                (*(csharp2cuda_temp_131) = 0);
                            }
                        }
#line 524 "VectorModule.cs"
                        int* csharp2cuda_temp_123 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_123));
                    }
                }
            }
#line 531 "VectorModule.cs"
            break;
#line 532 "VectorModule.cs"
        case 10:
#line 533 "VectorModule.cs"
            if (((thread) == (0)))
#line 534 "VectorModule.cs"
            {
#line 535 "VectorModule.cs"
#line 535 "VectorModule.cs"
                int csharp2cuda_temp_132 = (first)->count;
#line 535 "VectorModule.cs"
                int csharp2cuda_temp_133 = (second)->count;
                if (((csharp2cuda_temp_132) != (csharp2cuda_temp_133)))
                {
#line 535 "VectorModule.cs"
#line 535 "VectorModule.cs"
                    int* csharp2cuda_temp_134 = &((output)->valid);
                    (*(csharp2cuda_temp_134) = 0);
                }
                else
#line 537 "VectorModule.cs"
                {
#line 538 "VectorModule.cs"
#line 538 "VectorModule.cs"
                    float* csharp2cuda_temp_135 = &((output)->scalar_value);
#line 538 "VectorModule.cs"
                    int csharp2cuda_temp_136 = (first)->count;
#line 538 "VectorModule.cs"
                    float csharp2cuda_temp_137 = mathblocks_compensated_product_sum(a, b, csharp2cuda_temp_136);
                    (*(csharp2cuda_temp_135) = csharp2cuda_temp_137);
#line 539 "VectorModule.cs"
#line 539 "VectorModule.cs"
                    float csharp2cuda_temp_138 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_138))))
                    {
#line 539 "VectorModule.cs"
#line 539 "VectorModule.cs"
                        int* csharp2cuda_temp_139 = &((output)->valid);
                        (*(csharp2cuda_temp_139) = 0);
                    }
                }
            }
#line 542 "VectorModule.cs"
            break;
#line 543 "VectorModule.cs"
        case 11:
        case 15:
        case 20:
#line 546 "VectorModule.cs"
            if (((thread) == (0)))
#line 547 "VectorModule.cs"
            {
#line 548 "VectorModule.cs"
#line 548 "VectorModule.cs"
                int csharp2cuda_temp_140 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_140);
#line 549 "VectorModule.cs"
#line 549 "VectorModule.cs"
                int csharp2cuda_temp_141 = (first)->count;
#line 549 "VectorModule.cs"
                int csharp2cuda_temp_142 = (second)->count;
                if (((csharp2cuda_temp_141) != (csharp2cuda_temp_142)))
                {
#line 549 "VectorModule.cs"
#line 549 "VectorModule.cs"
                    int* csharp2cuda_temp_143 = &((output)->valid);
                    (*(csharp2cuda_temp_143) = 0);
                }
            }
#line 551 "VectorModule.cs"
            __syncthreads();
#line 552 "VectorModule.cs"
            {
#line 552 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 552 "VectorModule.cs"
                    bool csharp2cuda_temp_146 = (output)->valid;
#line 552 "VectorModule.cs"
                    bool csharp2cuda_temp_147;
#line 552 "VectorModule.cs"
                    if (csharp2cuda_temp_146)
                    {
#line 552 "VectorModule.cs"
                        int csharp2cuda_temp_148 = (first)->count;
#line 552 "VectorModule.cs"
                        csharp2cuda_temp_147 = ((index) < (csharp2cuda_temp_148));
                    }
                    else
                    {
#line 552 "VectorModule.cs"
                        csharp2cuda_temp_147 = false;
                    }
                    if (!(csharp2cuda_temp_147))
                        break;
#line 553 "VectorModule.cs"
                    {
#line 555 "VectorModule.cs"
#line 555 "VectorModule.cs"
                        float csharp2cuda_temp_149 = (a)[index];
#line 555 "VectorModule.cs"
                        bool csharp2cuda_temp_150;
#line 555 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_149)))))
                        {
#line 555 "VectorModule.cs"
                            float csharp2cuda_temp_151 = (b)[index];
#line 555 "VectorModule.cs"
                            csharp2cuda_temp_150 = (!(isfinite(csharp2cuda_temp_151)));
                        }
                        else
                        {
#line 555 "VectorModule.cs"
                            csharp2cuda_temp_150 = true;
                        }
                        if (csharp2cuda_temp_150)
                        {
#line 555 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 556 "VectorModule.cs"
#line 556 "VectorModule.cs"
                        int* csharp2cuda_temp_152 = &((boolean_result)[index]);
#line 556 "VectorModule.cs"
                        bool csharp2cuda_temp_153;
#line 556 "VectorModule.cs"
                        if (((opcode) == (11)))
                        {
#line 556 "VectorModule.cs"
                            float csharp2cuda_temp_154 = (a)[index];
#line 556 "VectorModule.cs"
                            float csharp2cuda_temp_155 = (b)[index];
#line 556 "VectorModule.cs"
                            csharp2cuda_temp_153 = ((csharp2cuda_temp_154) == (csharp2cuda_temp_155));
                        }
                        else
                        {
#line 557 "VectorModule.cs"
                            bool csharp2cuda_temp_156;
#line 557 "VectorModule.cs"
                            if (((opcode) == (15)))
                            {
#line 557 "VectorModule.cs"
                                float csharp2cuda_temp_157 = (a)[index];
#line 557 "VectorModule.cs"
                                float csharp2cuda_temp_158 = (b)[index];
#line 557 "VectorModule.cs"
                                csharp2cuda_temp_156 = ((csharp2cuda_temp_157) > (csharp2cuda_temp_158));
                            }
                            else
                            {
#line 558 "VectorModule.cs"
                                float csharp2cuda_temp_159 = (a)[index];
#line 558 "VectorModule.cs"
                                float csharp2cuda_temp_160 = (b)[index];
#line 557 "VectorModule.cs"
                                csharp2cuda_temp_156 = ((csharp2cuda_temp_159) < (csharp2cuda_temp_160));
                            }
#line 556 "VectorModule.cs"
                            csharp2cuda_temp_153 = csharp2cuda_temp_156;
                        }
                        (*(csharp2cuda_temp_152) = csharp2cuda_temp_153);
                    }
#line 552 "VectorModule.cs"
                    int* csharp2cuda_temp_144 = &(index);
#line 552 "VectorModule.cs"
                    int csharp2cuda_temp_145 = *(csharp2cuda_temp_144);
                    (*(csharp2cuda_temp_144) = csharp2cuda_i32_add(csharp2cuda_temp_145, blockDim.x));
                }
            }
#line 560 "VectorModule.cs"
            break;
#line 561 "VectorModule.cs"
        case 12:
        case 27:
        case 44:
#line 564 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 564 "VectorModule.cs"
#line 564 "VectorModule.cs"
                int csharp2cuda_temp_161 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_161);
            }
#line 565 "VectorModule.cs"
            __syncthreads();
#line 566 "VectorModule.cs"
            {
#line 566 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 566 "VectorModule.cs"
                    bool csharp2cuda_temp_164 = (output)->valid;
#line 566 "VectorModule.cs"
                    bool csharp2cuda_temp_165;
#line 566 "VectorModule.cs"
                    if (csharp2cuda_temp_164)
                    {
#line 566 "VectorModule.cs"
                        int csharp2cuda_temp_166 = (first)->count;
#line 566 "VectorModule.cs"
                        csharp2cuda_temp_165 = ((index) < (csharp2cuda_temp_166));
                    }
                    else
                    {
#line 566 "VectorModule.cs"
                        csharp2cuda_temp_165 = false;
                    }
                    if (!(csharp2cuda_temp_165))
                        break;
#line 567 "VectorModule.cs"
                    {
#line 568 "VectorModule.cs"
                        float csharp2cuda_temp_167;
#line 568 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 568 "VectorModule.cs"
                            float csharp2cuda_temp_168 = (a)[index];
#line 568 "VectorModule.cs"
                            csharp2cuda_temp_167 = mathblocks_exponential(csharp2cuda_temp_168);
                        }
                        else
                        {
#line 569 "VectorModule.cs"
                            float csharp2cuda_temp_169;
#line 569 "VectorModule.cs"
                            if (((opcode) == (27)))
                            {
#line 569 "VectorModule.cs"
                                float csharp2cuda_temp_170 = (a)[index];
#line 569 "VectorModule.cs"
                                csharp2cuda_temp_169 = mathblocks_natural_logarithm(csharp2cuda_temp_170);
                            }
                            else
                            {
#line 570 "VectorModule.cs"
                                float csharp2cuda_temp_171 = (a)[index];
#line 569 "VectorModule.cs"
                                csharp2cuda_temp_169 = mathblocks_square_root(csharp2cuda_temp_171);
                            }
#line 568 "VectorModule.cs"
                            csharp2cuda_temp_167 = csharp2cuda_temp_169;
                        }
#line 568 "VectorModule.cs"
                        float value = csharp2cuda_temp_167;
#line 571 "VectorModule.cs"
#line 571 "VectorModule.cs"
                        float* csharp2cuda_temp_172 = &((result)[index]);
                        (*(csharp2cuda_temp_172) = value);
#line 572 "VectorModule.cs"
#line 572 "VectorModule.cs"
                        bool csharp2cuda_temp_173;
#line 572 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 572 "VectorModule.cs"
                            float csharp2cuda_temp_174 = (a)[index];
#line 572 "VectorModule.cs"
                            csharp2cuda_temp_173 = (!(isfinite(csharp2cuda_temp_174)));
                        }
                        else
                        {
#line 572 "VectorModule.cs"
                            csharp2cuda_temp_173 = false;
                        }
#line 572 "VectorModule.cs"
                        bool csharp2cuda_temp_175;
#line 572 "VectorModule.cs"
                        if (!(csharp2cuda_temp_173))
                        {
#line 572 "VectorModule.cs"
                            csharp2cuda_temp_175 = (!(isfinite(value)));
                        }
                        else
                        {
#line 572 "VectorModule.cs"
                            csharp2cuda_temp_175 = true;
                        }
                        if (csharp2cuda_temp_175)
                        {
#line 572 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 566 "VectorModule.cs"
                    int* csharp2cuda_temp_162 = &(index);
#line 566 "VectorModule.cs"
                    int csharp2cuda_temp_163 = *(csharp2cuda_temp_162);
                    (*(csharp2cuda_temp_162) = csharp2cuda_i32_add(csharp2cuda_temp_163, blockDim.x));
                }
            }
#line 574 "VectorModule.cs"
            break;
#line 575 "VectorModule.cs"
        case 13:
#line 576 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 576 "VectorModule.cs"
#line 576 "VectorModule.cs"
                int csharp2cuda_temp_176 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_176);
            }
#line 577 "VectorModule.cs"
            __syncthreads();
#line 578 "VectorModule.cs"
            {
#line 578 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 578 "VectorModule.cs"
                    bool csharp2cuda_temp_179 = (output)->valid;
#line 578 "VectorModule.cs"
                    bool csharp2cuda_temp_180;
#line 578 "VectorModule.cs"
                    if (csharp2cuda_temp_179)
                    {
#line 578 "VectorModule.cs"
                        int csharp2cuda_temp_181 = (second)->count;
#line 578 "VectorModule.cs"
                        csharp2cuda_temp_180 = ((index) < (csharp2cuda_temp_181));
                    }
                    else
                    {
#line 578 "VectorModule.cs"
                        csharp2cuda_temp_180 = false;
                    }
                    if (!(csharp2cuda_temp_180))
                        break;
#line 579 "VectorModule.cs"
                    {
#line 580 "VectorModule.cs"
                        int source_index = 0;
#line 581 "VectorModule.cs"
#line 581 "VectorModule.cs"
                        float csharp2cuda_temp_182 = (b)[index];
#line 581 "VectorModule.cs"
                        int* csharp2cuda_temp_183 = &(source_index);
#line 581 "VectorModule.cs"
                        bool csharp2cuda_temp_184 = mathblocks_nonnegative_integer(csharp2cuda_temp_182, csharp2cuda_temp_183);
#line 581 "VectorModule.cs"
                        bool csharp2cuda_temp_185;
#line 581 "VectorModule.cs"
                        if (!((!(csharp2cuda_temp_184))))
                        {
#line 581 "VectorModule.cs"
                            int csharp2cuda_temp_186 = (first)->count;
#line 581 "VectorModule.cs"
                            csharp2cuda_temp_185 = ((source_index) >= (csharp2cuda_temp_186));
                        }
                        else
                        {
#line 581 "VectorModule.cs"
                            csharp2cuda_temp_185 = true;
                        }
                        if (csharp2cuda_temp_185)
                        {
#line 582 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                        else
                        {
#line 584 "VectorModule.cs"
#line 584 "VectorModule.cs"
                            float* csharp2cuda_temp_187 = &((result)[index]);
#line 584 "VectorModule.cs"
                            float csharp2cuda_temp_188 = (a)[source_index];
                            (*(csharp2cuda_temp_187) = csharp2cuda_temp_188);
                        }
                    }
#line 578 "VectorModule.cs"
                    int* csharp2cuda_temp_177 = &(index);
#line 578 "VectorModule.cs"
                    int csharp2cuda_temp_178 = *(csharp2cuda_temp_177);
                    (*(csharp2cuda_temp_177) = csharp2cuda_i32_add(csharp2cuda_temp_178, blockDim.x));
                }
            }
#line 587 "VectorModule.cs"
            {
#line 587 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 587 "VectorModule.cs"
                    bool csharp2cuda_temp_191 = (output)->valid;
#line 587 "VectorModule.cs"
                    bool csharp2cuda_temp_192;
#line 587 "VectorModule.cs"
                    if (csharp2cuda_temp_191)
                    {
#line 587 "VectorModule.cs"
                        int csharp2cuda_temp_193 = (first)->count;
#line 587 "VectorModule.cs"
                        csharp2cuda_temp_192 = ((index) < (csharp2cuda_temp_193));
                    }
                    else
                    {
#line 587 "VectorModule.cs"
                        csharp2cuda_temp_192 = false;
                    }
                    if (!(csharp2cuda_temp_192))
                        break;
#line 588 "VectorModule.cs"
#line 588 "VectorModule.cs"
                    float csharp2cuda_temp_194 = (a)[index];
                    if ((!(isfinite(csharp2cuda_temp_194))))
                    {
#line 588 "VectorModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
#line 587 "VectorModule.cs"
                    int* csharp2cuda_temp_189 = &(index);
#line 587 "VectorModule.cs"
                    int csharp2cuda_temp_190 = *(csharp2cuda_temp_189);
                    (*(csharp2cuda_temp_189) = csharp2cuda_i32_add(csharp2cuda_temp_190, blockDim.x));
                }
            }
#line 589 "VectorModule.cs"
            break;
#line 590 "VectorModule.cs"
        case 14:
#line 591 "VectorModule.cs"
#line 591 "VectorModule.cs"
            bool csharp2cuda_temp_195;
#line 591 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 592 "VectorModule.cs"
                unsigned long long csharp2cuda_temp_196 = (output)->scratch_pointer;
#line 592 "VectorModule.cs"
                bool csharp2cuda_temp_197;
#line 592 "VectorModule.cs"
                if (!(((csharp2cuda_temp_196) == (((unsigned long long)(0))))))
                {
#line 593 "VectorModule.cs"
                    int csharp2cuda_temp_198 = (first)->count;
#line 593 "VectorModule.cs"
                    float* csharp2cuda_temp_199 = &((output)->scalar_value);
#line 593 "VectorModule.cs"
                    bool csharp2cuda_temp_200 = mathblocks_vector_geometric_mean_value(a, csharp2cuda_temp_198, result, csharp2cuda_temp_199);
#line 592 "VectorModule.cs"
                    csharp2cuda_temp_197 = (!(csharp2cuda_temp_200));
                }
                else
                {
#line 592 "VectorModule.cs"
                    csharp2cuda_temp_197 = true;
                }
#line 591 "VectorModule.cs"
                csharp2cuda_temp_195 = csharp2cuda_temp_197;
            }
            else
            {
#line 591 "VectorModule.cs"
                csharp2cuda_temp_195 = false;
            }
            if (csharp2cuda_temp_195)
            {
#line 594 "VectorModule.cs"
#line 594 "VectorModule.cs"
                int* csharp2cuda_temp_201 = &((output)->valid);
                (*(csharp2cuda_temp_201) = 0);
            }
#line 595 "VectorModule.cs"
            break;
#line 596 "VectorModule.cs"
        case 16:
#line 597 "VectorModule.cs"
            if (((thread) == (0)))
#line 598 "VectorModule.cs"
            {
#line 599 "VectorModule.cs"
                int index = 0;
#line 600 "VectorModule.cs"
#line 600 "VectorModule.cs"
                float csharp2cuda_temp_202 = (second)->scalar_value;
#line 600 "VectorModule.cs"
                int* csharp2cuda_temp_203 = &(index);
#line 600 "VectorModule.cs"
                bool csharp2cuda_temp_204 = mathblocks_nonnegative_integer(csharp2cuda_temp_202, csharp2cuda_temp_203);
#line 600 "VectorModule.cs"
                bool csharp2cuda_temp_205;
#line 600 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_204))))
                {
#line 600 "VectorModule.cs"
                    int csharp2cuda_temp_206 = (first)->count;
#line 600 "VectorModule.cs"
                    csharp2cuda_temp_205 = ((index) >= (csharp2cuda_temp_206));
                }
                else
                {
#line 600 "VectorModule.cs"
                    csharp2cuda_temp_205 = true;
                }
                if (csharp2cuda_temp_205)
                {
#line 601 "VectorModule.cs"
#line 601 "VectorModule.cs"
                    int* csharp2cuda_temp_207 = &((output)->valid);
                    (*(csharp2cuda_temp_207) = 0);
                }
                else
                {
#line 603 "VectorModule.cs"
#line 603 "VectorModule.cs"
                    float* csharp2cuda_temp_208 = &((output)->scalar_value);
#line 603 "VectorModule.cs"
                    float csharp2cuda_temp_209 = (a)[index];
                    (*(csharp2cuda_temp_208) = csharp2cuda_temp_209);
                }
            }
#line 605 "VectorModule.cs"
            break;
#line 606 "VectorModule.cs"
        case 17:
        case 18:
#line 608 "VectorModule.cs"
            if (((thread) == (0)))
#line 609 "VectorModule.cs"
            {
#line 610 "VectorModule.cs"
                float csharp2cuda_temp_210;
#line 610 "VectorModule.cs"
                if (((opcode) == (17)))
                {
#line 611 "VectorModule.cs"
                    int csharp2cuda_temp_211 = (first)->count;
#line 610 "VectorModule.cs"
                    csharp2cuda_temp_210 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_211);
                }
                else
                {
#line 612 "VectorModule.cs"
                    int csharp2cuda_temp_212 = (first)->count;
#line 612 "VectorModule.cs"
                    float csharp2cuda_temp_213 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_212);
#line 610 "VectorModule.cs"
                    csharp2cuda_temp_210 = mathblocks_square_root(csharp2cuda_temp_213);
                }
#line 610 "VectorModule.cs"
                float norm = csharp2cuda_temp_210;
#line 613 "VectorModule.cs"
#line 613 "VectorModule.cs"
                float* csharp2cuda_temp_214 = &((output)->scalar_value);
                (*(csharp2cuda_temp_214) = norm);
#line 614 "VectorModule.cs"
                if ((!(isfinite(norm))))
                {
#line 614 "VectorModule.cs"
#line 614 "VectorModule.cs"
                    int* csharp2cuda_temp_215 = &((output)->valid);
                    (*(csharp2cuda_temp_215) = 0);
                }
            }
#line 616 "VectorModule.cs"
            break;
#line 617 "VectorModule.cs"
        case 19:
#line 618 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 618 "VectorModule.cs"
#line 618 "VectorModule.cs"
                float* csharp2cuda_temp_216 = &((output)->scalar_value);
#line 618 "VectorModule.cs"
                int csharp2cuda_temp_217 = (first)->count;
                (*(csharp2cuda_temp_216) = ((float)(csharp2cuda_temp_217)));
            }
#line 619 "VectorModule.cs"
            break;
#line 620 "VectorModule.cs"
        case 21:
#line 621 "VectorModule.cs"
            if (((thread) == (0)))
#line 622 "VectorModule.cs"
            {
#line 623 "VectorModule.cs"
                int count = 0;
#line 624 "VectorModule.cs"
#line 624 "VectorModule.cs"
                float csharp2cuda_temp_218 = (third)->scalar_value;
#line 624 "VectorModule.cs"
                int* csharp2cuda_temp_219 = &(count);
#line 624 "VectorModule.cs"
                bool csharp2cuda_temp_220 = mathblocks_nonnegative_integer(csharp2cuda_temp_218, csharp2cuda_temp_219);
#line 624 "VectorModule.cs"
                bool csharp2cuda_temp_221;
#line 624 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_220))))
                {
#line 624 "VectorModule.cs"
                    csharp2cuda_temp_221 = ((count) <= (0));
                }
                else
                {
#line 624 "VectorModule.cs"
                    csharp2cuda_temp_221 = true;
                }
#line 624 "VectorModule.cs"
                bool csharp2cuda_temp_222;
#line 624 "VectorModule.cs"
                if (!(csharp2cuda_temp_221))
                {
#line 624 "VectorModule.cs"
                    csharp2cuda_temp_222 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 624 "VectorModule.cs"
                    csharp2cuda_temp_222 = true;
                }
                if (csharp2cuda_temp_222)
                {
#line 625 "VectorModule.cs"
#line 625 "VectorModule.cs"
                    int* csharp2cuda_temp_223 = &((output)->valid);
                    (*(csharp2cuda_temp_223) = 0);
                }
                else
                {
#line 627 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 629 "VectorModule.cs"
            __syncthreads();
#line 630 "VectorModule.cs"
            if ((output)->valid)
#line 631 "VectorModule.cs"
            {
#line 632 "VectorModule.cs"
                float start = (first)->scalar_value;
#line 633 "VectorModule.cs"
                float end = (second)->scalar_value;
#line 634 "VectorModule.cs"
                int csharp2cuda_temp_224 = (output)->count;
#line 634 "VectorModule.cs"
                float csharp2cuda_temp_225;
#line 634 "VectorModule.cs"
                if (((csharp2cuda_temp_224) == (1)))
                {
#line 634 "VectorModule.cs"
                    csharp2cuda_temp_225 = 0.0f;
                }
                else
                {
#line 634 "VectorModule.cs"
                    int csharp2cuda_temp_226 = (output)->count;
#line 634 "VectorModule.cs"
                    csharp2cuda_temp_225 = __fdiv_rn(__fsub_rn(end, start), ((float)(csharp2cuda_i32_sub(csharp2cuda_temp_226, 1))));
                }
#line 634 "VectorModule.cs"
                float step = csharp2cuda_temp_225;
#line 635 "VectorModule.cs"
                {
#line 635 "VectorModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 635 "VectorModule.cs"
                        int csharp2cuda_temp_229 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_229))))
                            break;
#line 636 "VectorModule.cs"
                        {
#line 638 "VectorModule.cs"
#line 638 "VectorModule.cs"
                            float* csharp2cuda_temp_230 = &((result)[index]);
#line 638 "VectorModule.cs"
                            int csharp2cuda_temp_231 = (output)->count;
#line 638 "VectorModule.cs"
                            float csharp2cuda_temp_232;
#line 638 "VectorModule.cs"
                            if (((csharp2cuda_temp_231) == (1)))
                            {
#line 638 "VectorModule.cs"
                                csharp2cuda_temp_232 = start;
                            }
                            else
                            {
#line 638 "VectorModule.cs"
                                int csharp2cuda_temp_233 = (output)->count;
#line 638 "VectorModule.cs"
                                float csharp2cuda_temp_234;
#line 638 "VectorModule.cs"
                                if (((index) == (csharp2cuda_i32_sub(csharp2cuda_temp_233, 1))))
                                {
#line 638 "VectorModule.cs"
                                    csharp2cuda_temp_234 = end;
                                }
                                else
                                {
#line 638 "VectorModule.cs"
                                    csharp2cuda_temp_234 = __fadd_rn(start, __fmul_rn(step, ((float)(index))));
                                }
#line 638 "VectorModule.cs"
                                csharp2cuda_temp_232 = csharp2cuda_temp_234;
                            }
                            (*(csharp2cuda_temp_230) = csharp2cuda_temp_232);
#line 639 "VectorModule.cs"
#line 639 "VectorModule.cs"
                            float csharp2cuda_temp_235 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_235))))
                            {
#line 639 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 635 "VectorModule.cs"
                        int* csharp2cuda_temp_227 = &(index);
#line 635 "VectorModule.cs"
                        int csharp2cuda_temp_228 = *(csharp2cuda_temp_227);
                        (*(csharp2cuda_temp_227) = csharp2cuda_i32_add(csharp2cuda_temp_228, blockDim.x));
                    }
                }
            }
#line 642 "VectorModule.cs"
            break;
#line 643 "VectorModule.cs"
        case 22:
        case 25:
#line 645 "VectorModule.cs"
            if (((thread) == (0)))
#line 646 "VectorModule.cs"
            {
#line 647 "VectorModule.cs"
#line 647 "VectorModule.cs"
                int csharp2cuda_temp_236 = (first)->count;
                if (((csharp2cuda_temp_236) <= (0)))
#line 648 "VectorModule.cs"
                {
#line 649 "VectorModule.cs"
#line 649 "VectorModule.cs"
                    int* csharp2cuda_temp_237 = &((output)->valid);
                    (*(csharp2cuda_temp_237) = 0);
#line 650 "VectorModule.cs"
                    break;
                }
#line 652 "VectorModule.cs"
                float selected = (a)[0];
#line 653 "VectorModule.cs"
                {
#line 653 "VectorModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 653 "VectorModule.cs"
                        int csharp2cuda_temp_239 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_239))))
                            break;
#line 654 "VectorModule.cs"
#line 654 "VectorModule.cs"
                        float* csharp2cuda_temp_240 = &(selected);
#line 654 "VectorModule.cs"
                        float csharp2cuda_temp_241;
#line 654 "VectorModule.cs"
                        if (((opcode) == (22)))
                        {
#line 655 "VectorModule.cs"
                            float csharp2cuda_temp_242 = (a)[index];
#line 654 "VectorModule.cs"
                            csharp2cuda_temp_241 = mathblocks_maximum(selected, csharp2cuda_temp_242);
                        }
                        else
                        {
#line 656 "VectorModule.cs"
                            float csharp2cuda_temp_243 = (a)[index];
#line 654 "VectorModule.cs"
                            csharp2cuda_temp_241 = mathblocks_minimum(selected, csharp2cuda_temp_243);
                        }
                        (*(csharp2cuda_temp_240) = csharp2cuda_temp_241);
#line 653 "VectorModule.cs"
                        int* csharp2cuda_temp_238 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_238));
                    }
                }
#line 657 "VectorModule.cs"
#line 657 "VectorModule.cs"
                float* csharp2cuda_temp_244 = &((output)->scalar_value);
                (*(csharp2cuda_temp_244) = selected);
            }
#line 659 "VectorModule.cs"
            break;
#line 660 "VectorModule.cs"
        case 23:
        case 48:
#line 662 "VectorModule.cs"
            if (((thread) == (0)))
#line 663 "VectorModule.cs"
            {
#line 664 "VectorModule.cs"
                int csharp2cuda_temp_245 = (first)->count;
#line 664 "VectorModule.cs"
                float sum = mathblocks_compensated_sum(a, csharp2cuda_temp_245);
#line 665 "VectorModule.cs"
#line 665 "VectorModule.cs"
                float* csharp2cuda_temp_246 = &((output)->scalar_value);
#line 665 "VectorModule.cs"
                float csharp2cuda_temp_247;
#line 665 "VectorModule.cs"
                if (((opcode) == (23)))
                {
#line 665 "VectorModule.cs"
                    int csharp2cuda_temp_248 = (first)->count;
#line 665 "VectorModule.cs"
                    csharp2cuda_temp_247 = __fdiv_rn(sum, ((float)(csharp2cuda_temp_248)));
                }
                else
                {
#line 665 "VectorModule.cs"
                    csharp2cuda_temp_247 = sum;
                }
                (*(csharp2cuda_temp_246) = csharp2cuda_temp_247);
#line 666 "VectorModule.cs"
#line 666 "VectorModule.cs"
                float csharp2cuda_temp_249 = (output)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_249))))
                {
#line 666 "VectorModule.cs"
#line 666 "VectorModule.cs"
                    int* csharp2cuda_temp_250 = &((output)->valid);
                    (*(csharp2cuda_temp_250) = 0);
                }
            }
#line 668 "VectorModule.cs"
            break;
#line 669 "VectorModule.cs"
        case 24:
        case 35:
#line 671 "VectorModule.cs"
            if (((thread) == (0)))
#line 672 "VectorModule.cs"
            {
#line 673 "VectorModule.cs"
                float csharp2cuda_temp_251;
#line 673 "VectorModule.cs"
                if (((opcode) == (24)))
                {
#line 673 "VectorModule.cs"
                    csharp2cuda_temp_251 = 0.5f;
                }
                else
                {
#line 673 "VectorModule.cs"
                    csharp2cuda_temp_251 = (second)->scalar_value;
                }
#line 673 "VectorModule.cs"
                float probability = csharp2cuda_temp_251;
#line 674 "VectorModule.cs"
#line 674 "VectorModule.cs"
                int csharp2cuda_temp_252 = (first)->count;
#line 674 "VectorModule.cs"
                bool csharp2cuda_temp_253;
#line 674 "VectorModule.cs"
                if (!(((csharp2cuda_temp_252) <= (0))))
                {
#line 674 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_254 = (output)->scratch_pointer;
#line 674 "VectorModule.cs"
                    csharp2cuda_temp_253 = ((csharp2cuda_temp_254) == (((unsigned long long)(0))));
                }
                else
                {
#line 674 "VectorModule.cs"
                    csharp2cuda_temp_253 = true;
                }
#line 674 "VectorModule.cs"
                bool csharp2cuda_temp_255;
#line 674 "VectorModule.cs"
                if (!(csharp2cuda_temp_253))
                {
#line 674 "VectorModule.cs"
                    csharp2cuda_temp_255 = ((probability) < (0.0f));
                }
                else
                {
#line 674 "VectorModule.cs"
                    csharp2cuda_temp_255 = true;
                }
#line 674 "VectorModule.cs"
                bool csharp2cuda_temp_256;
#line 674 "VectorModule.cs"
                if (!(csharp2cuda_temp_255))
                {
#line 674 "VectorModule.cs"
                    csharp2cuda_temp_256 = ((probability) > (1.0f));
                }
                else
                {
#line 674 "VectorModule.cs"
                    csharp2cuda_temp_256 = true;
                }
                if (csharp2cuda_temp_256)
                {
#line 676 "VectorModule.cs"
#line 676 "VectorModule.cs"
                    int* csharp2cuda_temp_257 = &((output)->valid);
                    (*(csharp2cuda_temp_257) = 0);
                }
                else
#line 678 "VectorModule.cs"
                {
#line 679 "VectorModule.cs"
#line 679 "VectorModule.cs"
                    float* csharp2cuda_temp_258 = &((output)->scalar_value);
#line 679 "VectorModule.cs"
                    float csharp2cuda_temp_259 = mathblocks_quantile(first, output, probability);
                    (*(csharp2cuda_temp_258) = csharp2cuda_temp_259);
#line 680 "VectorModule.cs"
#line 680 "VectorModule.cs"
                    float csharp2cuda_temp_260 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_260))))
                    {
#line 680 "VectorModule.cs"
#line 680 "VectorModule.cs"
                        int* csharp2cuda_temp_261 = &((output)->valid);
                        (*(csharp2cuda_temp_261) = 0);
                    }
                }
            }
#line 683 "VectorModule.cs"
            break;
#line 684 "VectorModule.cs"
        case 28:
        case 29:
#line 686 "VectorModule.cs"
            if (((thread) == (0)))
#line 687 "VectorModule.cs"
            {
#line 688 "VectorModule.cs"
#line 688 "VectorModule.cs"
                int csharp2cuda_temp_262 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_262);
#line 689 "VectorModule.cs"
#line 689 "VectorModule.cs"
                float* csharp2cuda_temp_263 = &((output)->scalar_value);
#line 689 "VectorModule.cs"
                float csharp2cuda_temp_264;
#line 689 "VectorModule.cs"
                if (((opcode) == (28)))
                {
#line 690 "VectorModule.cs"
                    int csharp2cuda_temp_265 = (first)->count;
#line 689 "VectorModule.cs"
                    csharp2cuda_temp_264 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_265);
                }
                else
                {
#line 691 "VectorModule.cs"
                    int csharp2cuda_temp_266 = (first)->count;
#line 691 "VectorModule.cs"
                    float csharp2cuda_temp_267 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_266);
#line 689 "VectorModule.cs"
                    csharp2cuda_temp_264 = mathblocks_square_root(csharp2cuda_temp_267);
                }
                (*(csharp2cuda_temp_263) = csharp2cuda_temp_264);
            }
#line 696 "VectorModule.cs"
            __syncthreads();
#line 697 "VectorModule.cs"
            {
#line 697 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 697 "VectorModule.cs"
                    bool csharp2cuda_temp_270 = (output)->valid;
#line 697 "VectorModule.cs"
                    bool csharp2cuda_temp_271;
#line 697 "VectorModule.cs"
                    if (csharp2cuda_temp_270)
                    {
#line 697 "VectorModule.cs"
                        int csharp2cuda_temp_272 = (first)->count;
#line 697 "VectorModule.cs"
                        csharp2cuda_temp_271 = ((index) < (csharp2cuda_temp_272));
                    }
                    else
                    {
#line 697 "VectorModule.cs"
                        csharp2cuda_temp_271 = false;
                    }
                    if (!(csharp2cuda_temp_271))
                        break;
#line 698 "VectorModule.cs"
                    {
#line 699 "VectorModule.cs"
#line 699 "VectorModule.cs"
                        float* csharp2cuda_temp_273 = &((result)[index]);
#line 699 "VectorModule.cs"
                        float csharp2cuda_temp_274 = (a)[index];
#line 699 "VectorModule.cs"
                        float csharp2cuda_temp_275 = (output)->scalar_value;
#line 699 "VectorModule.cs"
                        float csharp2cuda_temp_276 = __fdiv_rn(1.0f, csharp2cuda_temp_275);
                        (*(csharp2cuda_temp_273) = __fmul_rn(csharp2cuda_temp_274, csharp2cuda_temp_276));
#line 700 "VectorModule.cs"
#line 700 "VectorModule.cs"
                        float csharp2cuda_temp_277 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_277))))
                        {
#line 700 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 697 "VectorModule.cs"
                    int* csharp2cuda_temp_268 = &(index);
#line 697 "VectorModule.cs"
                    int csharp2cuda_temp_269 = *(csharp2cuda_temp_268);
                    (*(csharp2cuda_temp_268) = csharp2cuda_i32_add(csharp2cuda_temp_269, blockDim.x));
                }
            }
#line 702 "VectorModule.cs"
            break;
#line 703 "VectorModule.cs"
        case 30:
#line 704 "VectorModule.cs"
            if (((thread) == (0)))
#line 705 "VectorModule.cs"
            {
#line 706 "VectorModule.cs"
                mathblocks_set_vector_shape(output, 2);
#line 707 "VectorModule.cs"
                if ((output)->valid)
#line 708 "VectorModule.cs"
                {
#line 709 "VectorModule.cs"
#line 709 "VectorModule.cs"
                    float* csharp2cuda_temp_278 = &((result)[0]);
#line 709 "VectorModule.cs"
                    float csharp2cuda_temp_279 = (first)->scalar_value;
                    (*(csharp2cuda_temp_278) = csharp2cuda_temp_279);
#line 710 "VectorModule.cs"
#line 710 "VectorModule.cs"
                    float* csharp2cuda_temp_280 = &((result)[1]);
#line 710 "VectorModule.cs"
                    float csharp2cuda_temp_281 = (second)->scalar_value;
                    (*(csharp2cuda_temp_280) = csharp2cuda_temp_281);
                }
            }
#line 713 "VectorModule.cs"
            break;
#line 714 "VectorModule.cs"
        case 31:
        case 41:
        case 45:
#line 717 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 717 "VectorModule.cs"
#line 717 "VectorModule.cs"
                int csharp2cuda_temp_282 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_282);
            }
#line 718 "VectorModule.cs"
            __syncthreads();
#line 719 "VectorModule.cs"
            {
#line 719 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 719 "VectorModule.cs"
                    bool csharp2cuda_temp_285 = (output)->valid;
#line 719 "VectorModule.cs"
                    bool csharp2cuda_temp_286;
#line 719 "VectorModule.cs"
                    if (csharp2cuda_temp_285)
                    {
#line 719 "VectorModule.cs"
                        int csharp2cuda_temp_287 = (first)->count;
#line 719 "VectorModule.cs"
                        csharp2cuda_temp_286 = ((index) < (csharp2cuda_temp_287));
                    }
                    else
                    {
#line 719 "VectorModule.cs"
                        csharp2cuda_temp_286 = false;
                    }
                    if (!(csharp2cuda_temp_286))
                        break;
#line 720 "VectorModule.cs"
                    {
#line 721 "VectorModule.cs"
                        float csharp2cuda_temp_288;
#line 721 "VectorModule.cs"
                        if (((opcode) == (31)))
                        {
#line 721 "VectorModule.cs"
                            float csharp2cuda_temp_289 = (a)[index];
#line 721 "VectorModule.cs"
                            csharp2cuda_temp_288 = mathblocks_maximum(csharp2cuda_temp_289, 0.0f);
                        }
                        else
                        {
#line 722 "VectorModule.cs"
                            float csharp2cuda_temp_290;
#line 722 "VectorModule.cs"
                            if (((opcode) == (41)))
                            {
#line 722 "VectorModule.cs"
                                float csharp2cuda_temp_291 = (a)[index];
#line 722 "VectorModule.cs"
                                float csharp2cuda_temp_292 = (a)[index];
#line 722 "VectorModule.cs"
                                csharp2cuda_temp_290 = ((float)(csharp2cuda_i32_sub(((((csharp2cuda_temp_291) > (0.0f))) ? 1 : 0), ((((csharp2cuda_temp_292) < (0.0f))) ? 1 : 0))));
                            }
                            else
                            {
#line 723 "VectorModule.cs"
                                float csharp2cuda_temp_293 = (a)[index];
#line 723 "VectorModule.cs"
                                float csharp2cuda_temp_294 = (a)[index];
#line 722 "VectorModule.cs"
                                csharp2cuda_temp_290 = __fmul_rn(csharp2cuda_temp_293, csharp2cuda_temp_294);
                            }
#line 721 "VectorModule.cs"
                            csharp2cuda_temp_288 = csharp2cuda_temp_290;
                        }
#line 721 "VectorModule.cs"
                        float value = csharp2cuda_temp_288;
#line 724 "VectorModule.cs"
#line 724 "VectorModule.cs"
                        float* csharp2cuda_temp_295 = &((result)[index]);
                        (*(csharp2cuda_temp_295) = value);
#line 725 "VectorModule.cs"
#line 725 "VectorModule.cs"
                        bool csharp2cuda_temp_296;
#line 725 "VectorModule.cs"
                        if (((opcode) != (45)))
                        {
#line 725 "VectorModule.cs"
                            float csharp2cuda_temp_297 = (a)[index];
#line 725 "VectorModule.cs"
                            csharp2cuda_temp_296 = (!(isfinite(csharp2cuda_temp_297)));
                        }
                        else
                        {
#line 725 "VectorModule.cs"
                            csharp2cuda_temp_296 = false;
                        }
#line 725 "VectorModule.cs"
                        bool csharp2cuda_temp_298;
#line 725 "VectorModule.cs"
                        if (!(csharp2cuda_temp_296))
                        {
#line 725 "VectorModule.cs"
                            csharp2cuda_temp_298 = (!(isfinite(value)));
                        }
                        else
                        {
#line 725 "VectorModule.cs"
                            csharp2cuda_temp_298 = true;
                        }
                        if (csharp2cuda_temp_298)
                        {
#line 725 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 719 "VectorModule.cs"
                    int* csharp2cuda_temp_283 = &(index);
#line 719 "VectorModule.cs"
                    int csharp2cuda_temp_284 = *(csharp2cuda_temp_283);
                    (*(csharp2cuda_temp_283) = csharp2cuda_i32_add(csharp2cuda_temp_284, blockDim.x));
                }
            }
#line 727 "VectorModule.cs"
            break;
#line 728 "VectorModule.cs"
        case 32:
#line 729 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 729 "VectorModule.cs"
#line 729 "VectorModule.cs"
                int csharp2cuda_temp_299 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_299);
            }
#line 730 "VectorModule.cs"
            __syncthreads();
#line 731 "VectorModule.cs"
            {
#line 731 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 731 "VectorModule.cs"
                    bool csharp2cuda_temp_302 = (output)->valid;
#line 731 "VectorModule.cs"
                    bool csharp2cuda_temp_303;
#line 731 "VectorModule.cs"
                    if (csharp2cuda_temp_302)
                    {
#line 731 "VectorModule.cs"
                        int csharp2cuda_temp_304 = (first)->count;
#line 731 "VectorModule.cs"
                        csharp2cuda_temp_303 = ((index) < (csharp2cuda_temp_304));
                    }
                    else
                    {
#line 731 "VectorModule.cs"
                        csharp2cuda_temp_303 = false;
                    }
                    if (!(csharp2cuda_temp_303))
                        break;
#line 732 "VectorModule.cs"
                    {
#line 733 "VectorModule.cs"
#line 733 "VectorModule.cs"
                        float* csharp2cuda_temp_305 = &((result)[index]);
#line 733 "VectorModule.cs"
                        float csharp2cuda_temp_306 = (a)[index];
#line 733 "VectorModule.cs"
                        float csharp2cuda_temp_307 = (second)->scalar_value;
                        (*(csharp2cuda_temp_305) = mathblocks_power(csharp2cuda_temp_306, csharp2cuda_temp_307));
#line 734 "VectorModule.cs"
#line 734 "VectorModule.cs"
                        float csharp2cuda_temp_308 = (a)[index];
#line 734 "VectorModule.cs"
                        bool csharp2cuda_temp_309;
#line 734 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_308)))))
                        {
#line 734 "VectorModule.cs"
                            float csharp2cuda_temp_310 = (result)[index];
#line 734 "VectorModule.cs"
                            csharp2cuda_temp_309 = (!(isfinite(csharp2cuda_temp_310)));
                        }
                        else
                        {
#line 734 "VectorModule.cs"
                            csharp2cuda_temp_309 = true;
                        }
                        if (csharp2cuda_temp_309)
                        {
#line 734 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 731 "VectorModule.cs"
                    int* csharp2cuda_temp_300 = &(index);
#line 731 "VectorModule.cs"
                    int csharp2cuda_temp_301 = *(csharp2cuda_temp_300);
                    (*(csharp2cuda_temp_300) = csharp2cuda_i32_add(csharp2cuda_temp_301, blockDim.x));
                }
            }
#line 736 "VectorModule.cs"
            break;
#line 737 "VectorModule.cs"
        case 33:
#line 738 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 738 "VectorModule.cs"
#line 738 "VectorModule.cs"
                int csharp2cuda_temp_311 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_311, 1));
            }
#line 739 "VectorModule.cs"
            __syncthreads();
#line 740 "VectorModule.cs"
#line 740 "VectorModule.cs"
            bool csharp2cuda_temp_312;
#line 740 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 740 "VectorModule.cs"
                csharp2cuda_temp_312 = (output)->valid;
            }
            else
            {
#line 740 "VectorModule.cs"
                csharp2cuda_temp_312 = false;
            }
            if (csharp2cuda_temp_312)
#line 741 "VectorModule.cs"
            {
#line 742 "VectorModule.cs"
#line 742 "VectorModule.cs"
                float* csharp2cuda_temp_313 = &((result)[0]);
#line 742 "VectorModule.cs"
                float csharp2cuda_temp_314 = (second)->scalar_value;
                (*(csharp2cuda_temp_313) = csharp2cuda_temp_314);
#line 743 "VectorModule.cs"
#line 743 "VectorModule.cs"
                float csharp2cuda_temp_315 = (second)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_315))))
                {
#line 743 "VectorModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 745 "VectorModule.cs"
            {
#line 745 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 745 "VectorModule.cs"
                    bool csharp2cuda_temp_318 = (output)->valid;
#line 745 "VectorModule.cs"
                    bool csharp2cuda_temp_319;
#line 745 "VectorModule.cs"
                    if (csharp2cuda_temp_318)
                    {
#line 745 "VectorModule.cs"
                        int csharp2cuda_temp_320 = (first)->count;
#line 745 "VectorModule.cs"
                        csharp2cuda_temp_319 = ((index) < (csharp2cuda_temp_320));
                    }
                    else
                    {
#line 745 "VectorModule.cs"
                        csharp2cuda_temp_319 = false;
                    }
                    if (!(csharp2cuda_temp_319))
                        break;
#line 746 "VectorModule.cs"
                    {
#line 747 "VectorModule.cs"
#line 747 "VectorModule.cs"
                        float* csharp2cuda_temp_321 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 747 "VectorModule.cs"
                        float csharp2cuda_temp_322 = (a)[index];
                        (*(csharp2cuda_temp_321) = csharp2cuda_temp_322);
#line 748 "VectorModule.cs"
#line 748 "VectorModule.cs"
                        float csharp2cuda_temp_323 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_323))))
                        {
#line 748 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 745 "VectorModule.cs"
                    int* csharp2cuda_temp_316 = &(index);
#line 745 "VectorModule.cs"
                    int csharp2cuda_temp_317 = *(csharp2cuda_temp_316);
                    (*(csharp2cuda_temp_316) = csharp2cuda_i32_add(csharp2cuda_temp_317, blockDim.x));
                }
            }
#line 750 "VectorModule.cs"
            break;
#line 751 "VectorModule.cs"
        case 34:
#line 752 "VectorModule.cs"
            if (((thread) == (0)))
#line 753 "VectorModule.cs"
            {
#line 754 "VectorModule.cs"
                float product = 1.0f;
#line 755 "VectorModule.cs"
                {
#line 755 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 755 "VectorModule.cs"
                        int csharp2cuda_temp_325 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_325))))
                            break;
#line 755 "VectorModule.cs"
#line 755 "VectorModule.cs"
                        float* csharp2cuda_temp_326 = &(product);
#line 755 "VectorModule.cs"
                        float csharp2cuda_temp_327 = *(csharp2cuda_temp_326);
#line 755 "VectorModule.cs"
                        float csharp2cuda_temp_328 = (a)[index];
                        (*(csharp2cuda_temp_326) = __fmul_rn(csharp2cuda_temp_327, csharp2cuda_temp_328));
#line 755 "VectorModule.cs"
                        int* csharp2cuda_temp_324 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_324));
                    }
                }
#line 756 "VectorModule.cs"
#line 756 "VectorModule.cs"
                float* csharp2cuda_temp_329 = &((output)->scalar_value);
                (*(csharp2cuda_temp_329) = product);
#line 757 "VectorModule.cs"
                if ((!(isfinite(product))))
                {
#line 757 "VectorModule.cs"
#line 757 "VectorModule.cs"
                    int* csharp2cuda_temp_330 = &((output)->valid);
                    (*(csharp2cuda_temp_330) = 0);
                }
            }
#line 759 "VectorModule.cs"
            break;
#line 760 "VectorModule.cs"
        case 36:
#line 761 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 761 "VectorModule.cs"
#line 761 "VectorModule.cs"
                int csharp2cuda_temp_331 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_331);
            }
#line 762 "VectorModule.cs"
            __syncthreads();
#line 763 "VectorModule.cs"
            {
#line 763 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 763 "VectorModule.cs"
                    bool csharp2cuda_temp_334 = (output)->valid;
#line 763 "VectorModule.cs"
                    bool csharp2cuda_temp_335;
#line 763 "VectorModule.cs"
                    if (csharp2cuda_temp_334)
                    {
#line 763 "VectorModule.cs"
                        int csharp2cuda_temp_336 = (first)->count;
#line 763 "VectorModule.cs"
                        csharp2cuda_temp_335 = ((index) < (csharp2cuda_temp_336));
                    }
                    else
                    {
#line 763 "VectorModule.cs"
                        csharp2cuda_temp_335 = false;
                    }
                    if (!(csharp2cuda_temp_335))
                        break;
#line 764 "VectorModule.cs"
                    {
#line 767 "VectorModule.cs"
#line 767 "VectorModule.cs"
                        float* csharp2cuda_temp_337 = &((result)[index]);
#line 767 "VectorModule.cs"
                        int csharp2cuda_temp_338 = (first)->count;
#line 767 "VectorModule.cs"
                        float csharp2cuda_temp_339 = mathblocks_vector_rank_at(a, csharp2cuda_temp_338, index);
                        (*(csharp2cuda_temp_337) = csharp2cuda_temp_339);
#line 768 "VectorModule.cs"
#line 768 "VectorModule.cs"
                        float csharp2cuda_temp_340 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_340))))
                        {
#line 768 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 763 "VectorModule.cs"
                    int* csharp2cuda_temp_332 = &(index);
#line 763 "VectorModule.cs"
                    int csharp2cuda_temp_333 = *(csharp2cuda_temp_332);
                    (*(csharp2cuda_temp_332) = csharp2cuda_i32_add(csharp2cuda_temp_333, blockDim.x));
                }
            }
#line 770 "VectorModule.cs"
            break;
#line 771 "VectorModule.cs"
        case 37:
#line 772 "VectorModule.cs"
            if (((thread) == (0)))
#line 773 "VectorModule.cs"
            {
#line 774 "VectorModule.cs"
                int count = 0;
#line 775 "VectorModule.cs"
#line 775 "VectorModule.cs"
                float csharp2cuda_temp_341 = (second)->scalar_value;
#line 775 "VectorModule.cs"
                int* csharp2cuda_temp_342 = &(count);
#line 775 "VectorModule.cs"
                bool csharp2cuda_temp_343 = mathblocks_nonnegative_integer(csharp2cuda_temp_341, csharp2cuda_temp_342);
#line 775 "VectorModule.cs"
                bool csharp2cuda_temp_344;
#line 775 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_343))))
                {
#line 775 "VectorModule.cs"
                    csharp2cuda_temp_344 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 775 "VectorModule.cs"
                    csharp2cuda_temp_344 = true;
                }
                if (csharp2cuda_temp_344)
                {
#line 776 "VectorModule.cs"
#line 776 "VectorModule.cs"
                    int* csharp2cuda_temp_345 = &((output)->valid);
                    (*(csharp2cuda_temp_345) = 0);
                }
                else
                {
#line 778 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 780 "VectorModule.cs"
            __syncthreads();
#line 781 "VectorModule.cs"
            {
#line 781 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 781 "VectorModule.cs"
                    bool csharp2cuda_temp_348 = (output)->valid;
#line 781 "VectorModule.cs"
                    bool csharp2cuda_temp_349;
#line 781 "VectorModule.cs"
                    if (csharp2cuda_temp_348)
                    {
#line 781 "VectorModule.cs"
                        int csharp2cuda_temp_350 = (output)->count;
#line 781 "VectorModule.cs"
                        csharp2cuda_temp_349 = ((index) < (csharp2cuda_temp_350));
                    }
                    else
                    {
#line 781 "VectorModule.cs"
                        csharp2cuda_temp_349 = false;
                    }
                    if (!(csharp2cuda_temp_349))
                        break;
#line 782 "VectorModule.cs"
#line 782 "VectorModule.cs"
                    float* csharp2cuda_temp_351 = &((result)[index]);
#line 782 "VectorModule.cs"
                    float csharp2cuda_temp_352 = (first)->scalar_value;
                    (*(csharp2cuda_temp_351) = csharp2cuda_temp_352);
#line 781 "VectorModule.cs"
                    int* csharp2cuda_temp_346 = &(index);
#line 781 "VectorModule.cs"
                    int csharp2cuda_temp_347 = *(csharp2cuda_temp_346);
                    (*(csharp2cuda_temp_346) = csharp2cuda_i32_add(csharp2cuda_temp_347, blockDim.x));
                }
            }
#line 783 "VectorModule.cs"
            break;
#line 784 "VectorModule.cs"
        case 38:
#line 785 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 785 "VectorModule.cs"
#line 785 "VectorModule.cs"
                int csharp2cuda_temp_353 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_353);
            }
#line 786 "VectorModule.cs"
            __syncthreads();
#line 787 "VectorModule.cs"
            {
#line 787 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 787 "VectorModule.cs"
                    bool csharp2cuda_temp_356 = (output)->valid;
#line 787 "VectorModule.cs"
                    bool csharp2cuda_temp_357;
#line 787 "VectorModule.cs"
                    if (csharp2cuda_temp_356)
                    {
#line 787 "VectorModule.cs"
                        int csharp2cuda_temp_358 = (first)->count;
#line 787 "VectorModule.cs"
                        csharp2cuda_temp_357 = ((index) < (csharp2cuda_temp_358));
                    }
                    else
                    {
#line 787 "VectorModule.cs"
                        csharp2cuda_temp_357 = false;
                    }
                    if (!(csharp2cuda_temp_357))
                        break;
#line 788 "VectorModule.cs"
                    {
#line 789 "VectorModule.cs"
#line 789 "VectorModule.cs"
                        float* csharp2cuda_temp_359 = &((result)[index]);
#line 789 "VectorModule.cs"
                        int csharp2cuda_temp_360 = (first)->count;
#line 789 "VectorModule.cs"
                        float csharp2cuda_temp_361 = (a)[csharp2cuda_i32_sub(csharp2cuda_i32_sub(csharp2cuda_temp_360, index), 1)];
                        (*(csharp2cuda_temp_359) = csharp2cuda_temp_361);
#line 790 "VectorModule.cs"
#line 790 "VectorModule.cs"
                        float csharp2cuda_temp_362 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_362))))
                        {
#line 790 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 787 "VectorModule.cs"
                    int* csharp2cuda_temp_354 = &(index);
#line 787 "VectorModule.cs"
                    int csharp2cuda_temp_355 = *(csharp2cuda_temp_354);
                    (*(csharp2cuda_temp_354) = csharp2cuda_i32_add(csharp2cuda_temp_355, blockDim.x));
                }
            }
#line 792 "VectorModule.cs"
            break;
#line 793 "VectorModule.cs"
        case 39:
#line 794 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 794 "VectorModule.cs"
#line 794 "VectorModule.cs"
                int csharp2cuda_temp_363 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_363);
            }
#line 795 "VectorModule.cs"
            __syncthreads();
#line 796 "VectorModule.cs"
            {
#line 796 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 796 "VectorModule.cs"
                    bool csharp2cuda_temp_366 = (output)->valid;
#line 796 "VectorModule.cs"
                    bool csharp2cuda_temp_367;
#line 796 "VectorModule.cs"
                    if (csharp2cuda_temp_366)
                    {
#line 796 "VectorModule.cs"
                        int csharp2cuda_temp_368 = (first)->count;
#line 796 "VectorModule.cs"
                        csharp2cuda_temp_367 = ((index) < (csharp2cuda_temp_368));
                    }
                    else
                    {
#line 796 "VectorModule.cs"
                        csharp2cuda_temp_367 = false;
                    }
                    if (!(csharp2cuda_temp_367))
                        break;
#line 797 "VectorModule.cs"
                    {
#line 798 "VectorModule.cs"
#line 798 "VectorModule.cs"
                        float* csharp2cuda_temp_369 = &((result)[index]);
#line 798 "VectorModule.cs"
                        float csharp2cuda_temp_370 = (a)[index];
#line 798 "VectorModule.cs"
                        float csharp2cuda_temp_371 = (second)->scalar_value;
                        (*(csharp2cuda_temp_369) = __fmul_rn(csharp2cuda_temp_370, csharp2cuda_temp_371));
#line 800 "VectorModule.cs"
#line 800 "VectorModule.cs"
                        float csharp2cuda_temp_372 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_372))))
                        {
#line 800 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 796 "VectorModule.cs"
                    int* csharp2cuda_temp_364 = &(index);
#line 796 "VectorModule.cs"
                    int csharp2cuda_temp_365 = *(csharp2cuda_temp_364);
                    (*(csharp2cuda_temp_364) = csharp2cuda_i32_add(csharp2cuda_temp_365, blockDim.x));
                }
            }
#line 802 "VectorModule.cs"
            break;
#line 803 "VectorModule.cs"
        case 40:
#line 804 "VectorModule.cs"
            if (((thread) == (0)))
#line 805 "VectorModule.cs"
            {
#line 806 "VectorModule.cs"
#line 806 "VectorModule.cs"
                int csharp2cuda_temp_373 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_373);
#line 807 "VectorModule.cs"
#line 807 "VectorModule.cs"
                int csharp2cuda_temp_374 = (first)->count;
#line 807 "VectorModule.cs"
                int csharp2cuda_temp_375 = (second)->count;
#line 807 "VectorModule.cs"
                bool csharp2cuda_temp_376;
#line 807 "VectorModule.cs"
                if (!(((csharp2cuda_temp_374) != (csharp2cuda_temp_375))))
                {
#line 807 "VectorModule.cs"
                    int csharp2cuda_temp_377 = (first)->count;
#line 807 "VectorModule.cs"
                    int csharp2cuda_temp_378 = (third)->count;
#line 807 "VectorModule.cs"
                    csharp2cuda_temp_376 = ((csharp2cuda_temp_377) != (csharp2cuda_temp_378));
                }
                else
                {
#line 807 "VectorModule.cs"
                    csharp2cuda_temp_376 = true;
                }
                if (csharp2cuda_temp_376)
                {
#line 807 "VectorModule.cs"
#line 807 "VectorModule.cs"
                    int* csharp2cuda_temp_379 = &((output)->valid);
                    (*(csharp2cuda_temp_379) = 0);
                }
            }
#line 809 "VectorModule.cs"
            __syncthreads();
#line 810 "VectorModule.cs"
            {
#line 810 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 810 "VectorModule.cs"
                    bool csharp2cuda_temp_382 = (output)->valid;
#line 810 "VectorModule.cs"
                    bool csharp2cuda_temp_383;
#line 810 "VectorModule.cs"
                    if (csharp2cuda_temp_382)
                    {
#line 810 "VectorModule.cs"
                        int csharp2cuda_temp_384 = (first)->count;
#line 810 "VectorModule.cs"
                        csharp2cuda_temp_383 = ((index) < (csharp2cuda_temp_384));
                    }
                    else
                    {
#line 810 "VectorModule.cs"
                        csharp2cuda_temp_383 = false;
                    }
                    if (!(csharp2cuda_temp_383))
                        break;
#line 811 "VectorModule.cs"
                    {
#line 813 "VectorModule.cs"
#line 813 "VectorModule.cs"
                        float csharp2cuda_temp_385 = (b)[index];
#line 813 "VectorModule.cs"
                        bool csharp2cuda_temp_386;
#line 813 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_385)))))
                        {
#line 813 "VectorModule.cs"
                            float csharp2cuda_temp_387 = (c)[index];
#line 813 "VectorModule.cs"
                            csharp2cuda_temp_386 = (!(isfinite(csharp2cuda_temp_387)));
                        }
                        else
                        {
#line 813 "VectorModule.cs"
                            csharp2cuda_temp_386 = true;
                        }
                        if (csharp2cuda_temp_386)
                        {
#line 813 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 814 "VectorModule.cs"
#line 814 "VectorModule.cs"
                        float* csharp2cuda_temp_388 = &((result)[index]);
#line 814 "VectorModule.cs"
                        bool csharp2cuda_temp_389 = (boolean_a)[index];
#line 814 "VectorModule.cs"
                        float csharp2cuda_temp_390;
#line 814 "VectorModule.cs"
                        if (csharp2cuda_temp_389)
                        {
#line 814 "VectorModule.cs"
                            csharp2cuda_temp_390 = (b)[index];
                        }
                        else
                        {
#line 814 "VectorModule.cs"
                            csharp2cuda_temp_390 = (c)[index];
                        }
                        (*(csharp2cuda_temp_388) = csharp2cuda_temp_390);
                    }
#line 810 "VectorModule.cs"
                    int* csharp2cuda_temp_380 = &(index);
#line 810 "VectorModule.cs"
                    int csharp2cuda_temp_381 = *(csharp2cuda_temp_380);
                    (*(csharp2cuda_temp_380) = csharp2cuda_i32_add(csharp2cuda_temp_381, blockDim.x));
                }
            }
#line 816 "VectorModule.cs"
            break;
#line 817 "VectorModule.cs"
        case 42:
#line 818 "VectorModule.cs"
            if (((thread) == (0)))
#line 819 "VectorModule.cs"
            {
#line 820 "VectorModule.cs"
                int start = 0;
#line 821 "VectorModule.cs"
                int length = 0;
#line 822 "VectorModule.cs"
#line 822 "VectorModule.cs"
                float csharp2cuda_temp_391 = (second)->scalar_value;
#line 822 "VectorModule.cs"
                int* csharp2cuda_temp_392 = &(start);
#line 822 "VectorModule.cs"
                bool csharp2cuda_temp_393 = mathblocks_nonnegative_integer(csharp2cuda_temp_391, csharp2cuda_temp_392);
#line 822 "VectorModule.cs"
                bool csharp2cuda_temp_394;
#line 822 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_393))))
                {
#line 823 "VectorModule.cs"
                    float csharp2cuda_temp_395 = (third)->scalar_value;
#line 823 "VectorModule.cs"
                    int* csharp2cuda_temp_396 = &(length);
#line 823 "VectorModule.cs"
                    bool csharp2cuda_temp_397 = mathblocks_nonnegative_integer(csharp2cuda_temp_395, csharp2cuda_temp_396);
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_394 = (!(csharp2cuda_temp_397));
                }
                else
                {
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_394 = true;
                }
#line 822 "VectorModule.cs"
                bool csharp2cuda_temp_398;
#line 822 "VectorModule.cs"
                if (!(csharp2cuda_temp_394))
                {
#line 824 "VectorModule.cs"
                    int csharp2cuda_temp_399 = (first)->count;
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_398 = ((start) > (csharp2cuda_temp_399));
                }
                else
                {
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_398 = true;
                }
#line 822 "VectorModule.cs"
                bool csharp2cuda_temp_400;
#line 822 "VectorModule.cs"
                if (!(csharp2cuda_temp_398))
                {
#line 824 "VectorModule.cs"
                    int csharp2cuda_temp_401 = (first)->count;
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_400 = ((length) > (csharp2cuda_i32_sub(csharp2cuda_temp_401, start)));
                }
                else
                {
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_400 = true;
                }
                if (csharp2cuda_temp_400)
                {
#line 825 "VectorModule.cs"
#line 825 "VectorModule.cs"
                    int* csharp2cuda_temp_402 = &((output)->valid);
                    (*(csharp2cuda_temp_402) = 0);
                }
                else
                {
#line 827 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, length);
                }
            }
#line 829 "VectorModule.cs"
            __syncthreads();
#line 830 "VectorModule.cs"
            if ((output)->valid)
#line 831 "VectorModule.cs"
            {
#line 832 "VectorModule.cs"
                float csharp2cuda_temp_403 = (second)->scalar_value;
#line 832 "VectorModule.cs"
                int start = csharp2cuda_f64_to_i32(csharp2cuda_temp_403);
#line 833 "VectorModule.cs"
                {
#line 833 "VectorModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 833 "VectorModule.cs"
                        int csharp2cuda_temp_406 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_406))))
                            break;
#line 834 "VectorModule.cs"
#line 834 "VectorModule.cs"
                        float* csharp2cuda_temp_407 = &((result)[index]);
#line 834 "VectorModule.cs"
                        float csharp2cuda_temp_408 = (a)[csharp2cuda_i32_add(start, index)];
                        (*(csharp2cuda_temp_407) = csharp2cuda_temp_408);
#line 833 "VectorModule.cs"
                        int* csharp2cuda_temp_404 = &(index);
#line 833 "VectorModule.cs"
                        int csharp2cuda_temp_405 = *(csharp2cuda_temp_404);
                        (*(csharp2cuda_temp_404) = csharp2cuda_i32_add(csharp2cuda_temp_405, blockDim.x));
                    }
                }
            }
#line 838 "VectorModule.cs"
            {
#line 838 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 838 "VectorModule.cs"
                    bool csharp2cuda_temp_411 = (output)->valid;
#line 838 "VectorModule.cs"
                    bool csharp2cuda_temp_412;
#line 838 "VectorModule.cs"
                    if (csharp2cuda_temp_411)
                    {
#line 838 "VectorModule.cs"
                        int csharp2cuda_temp_413 = (first)->count;
#line 838 "VectorModule.cs"
                        csharp2cuda_temp_412 = ((index) < (csharp2cuda_temp_413));
                    }
                    else
                    {
#line 838 "VectorModule.cs"
                        csharp2cuda_temp_412 = false;
                    }
                    if (!(csharp2cuda_temp_412))
                        break;
#line 839 "VectorModule.cs"
#line 839 "VectorModule.cs"
                    float csharp2cuda_temp_414 = (a)[index];
                    if ((!(isfinite(csharp2cuda_temp_414))))
                    {
#line 839 "VectorModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
#line 838 "VectorModule.cs"
                    int* csharp2cuda_temp_409 = &(index);
#line 838 "VectorModule.cs"
                    int csharp2cuda_temp_410 = *(csharp2cuda_temp_409);
                    (*(csharp2cuda_temp_409) = csharp2cuda_i32_add(csharp2cuda_temp_410, blockDim.x));
                }
            }
#line 840 "VectorModule.cs"
            break;
#line 841 "VectorModule.cs"
        case 43:
#line 842 "VectorModule.cs"
            if (((thread) == (0)))
#line 843 "VectorModule.cs"
            {
#line 844 "VectorModule.cs"
#line 844 "VectorModule.cs"
                int csharp2cuda_temp_415 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_415);
#line 845 "VectorModule.cs"
                if ((output)->valid)
                {
#line 845 "VectorModule.cs"
                    mathblocks_copy_and_sort(first, output);
                }
            }
#line 847 "VectorModule.cs"
            break;
#line 848 "VectorModule.cs"
        case 46:
#line 849 "VectorModule.cs"
            if (((thread) == (0)))
#line 850 "VectorModule.cs"
            {
#line 851 "VectorModule.cs"
#line 851 "VectorModule.cs"
                int csharp2cuda_temp_416 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_416);
#line 852 "VectorModule.cs"
#line 852 "VectorModule.cs"
                bool csharp2cuda_temp_417 = (output)->valid;
#line 852 "VectorModule.cs"
                bool csharp2cuda_temp_418;
#line 852 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_417))))
                {
#line 852 "VectorModule.cs"
                    int csharp2cuda_temp_419 = (first)->count;
#line 852 "VectorModule.cs"
                    csharp2cuda_temp_418 = ((csharp2cuda_temp_419) <= (0));
                }
                else
                {
#line 852 "VectorModule.cs"
                    csharp2cuda_temp_418 = true;
                }
                if (csharp2cuda_temp_418)
#line 853 "VectorModule.cs"
                {
#line 854 "VectorModule.cs"
#line 854 "VectorModule.cs"
                    int* csharp2cuda_temp_420 = &((output)->valid);
                    (*(csharp2cuda_temp_420) = 0);
#line 855 "VectorModule.cs"
                    break;
                }
#line 857 "VectorModule.cs"
                float mean = 0.0f;
#line 858 "VectorModule.cs"
                float deviation = 0.0f;
#line 859 "VectorModule.cs"
#line 859 "VectorModule.cs"
                int csharp2cuda_temp_421 = (first)->count;
#line 859 "VectorModule.cs"
                float* csharp2cuda_temp_422 = &(mean);
#line 859 "VectorModule.cs"
                float* csharp2cuda_temp_423 = &(deviation);
                mathblocks_vector_standardize_moments(a, csharp2cuda_temp_421, csharp2cuda_temp_422, csharp2cuda_temp_423);
#line 860 "VectorModule.cs"
                {
#line 860 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 860 "VectorModule.cs"
                        int csharp2cuda_temp_425 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_425))))
                            break;
#line 861 "VectorModule.cs"
                        {
#line 862 "VectorModule.cs"
#line 862 "VectorModule.cs"
                            float* csharp2cuda_temp_426 = &((result)[index]);
#line 862 "VectorModule.cs"
                            float csharp2cuda_temp_427 = (a)[index];
#line 862 "VectorModule.cs"
                            float csharp2cuda_temp_428 = __fdiv_rn(__fsub_rn(csharp2cuda_temp_427, mean), deviation);
                            (*(csharp2cuda_temp_426) = csharp2cuda_temp_428);
#line 863 "VectorModule.cs"
#line 863 "VectorModule.cs"
                            float csharp2cuda_temp_429 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_429))))
                            {
#line 863 "VectorModule.cs"
#line 863 "VectorModule.cs"
                                int* csharp2cuda_temp_430 = &((output)->valid);
                                (*(csharp2cuda_temp_430) = 0);
                            }
                        }
#line 860 "VectorModule.cs"
                        int* csharp2cuda_temp_424 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_424));
                    }
                }
            }
#line 866 "VectorModule.cs"
            break;
#line 867 "VectorModule.cs"
        case 49:
#line 868 "VectorModule.cs"
            if (((thread) == (0)))
#line 869 "VectorModule.cs"
            {
#line 870 "VectorModule.cs"
                int count = 0;
#line 871 "VectorModule.cs"
                {
#line 871 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 871 "VectorModule.cs"
                        int csharp2cuda_temp_432 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_432))))
                            break;
#line 872 "VectorModule.cs"
                        {
#line 873 "VectorModule.cs"
                            bool found = false;
#line 874 "VectorModule.cs"
                            {
#line 874 "VectorModule.cs"
                                int prior = 0;
                                while (true)
                                {
                                    if (!(((prior) < (count))))
                                        break;
#line 875 "VectorModule.cs"
#line 875 "VectorModule.cs"
                                    float csharp2cuda_temp_434 = (result)[prior];
#line 875 "VectorModule.cs"
                                    float csharp2cuda_temp_435 = (a)[index];
                                    if (((csharp2cuda_temp_434) == (csharp2cuda_temp_435)))
#line 875 "VectorModule.cs"
                                    {
#line 875 "VectorModule.cs"
#line 875 "VectorModule.cs"
                                        bool* csharp2cuda_temp_436 = &(found);
                                        (*(csharp2cuda_temp_436) = true);
#line 875 "VectorModule.cs"
                                        break;
                                    }
#line 874 "VectorModule.cs"
                                    int* csharp2cuda_temp_433 = &(prior);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_433));
                                }
                            }
#line 876 "VectorModule.cs"
                            if ((!(found)))
                            {
#line 876 "VectorModule.cs"
#line 876 "VectorModule.cs"
                                int* csharp2cuda_temp_437 = &(count);
#line 876 "VectorModule.cs"
                                int csharp2cuda_temp_438 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_437));
#line 876 "VectorModule.cs"
                                float* csharp2cuda_temp_439 = &((result)[csharp2cuda_temp_438]);
#line 876 "VectorModule.cs"
                                float csharp2cuda_temp_440 = (a)[index];
                                (*(csharp2cuda_temp_439) = csharp2cuda_temp_440);
                            }
                        }
#line 871 "VectorModule.cs"
                        int* csharp2cuda_temp_431 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_431));
                    }
                }
#line 878 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 880 "VectorModule.cs"
            break;
#line 881 "VectorModule.cs"
        case 50:
        case 52:
        case 55:
#line 884 "VectorModule.cs"
            {
#line 885 "VectorModule.cs"
                if (((thread) == (0)))
#line 886 "VectorModule.cs"
                {
#line 887 "VectorModule.cs"
#line 887 "VectorModule.cs"
                    int* csharp2cuda_temp_441 = &((output)->boolean_value);
#line 887 "VectorModule.cs"
                    int csharp2cuda_temp_442;
#line 887 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 887 "VectorModule.cs"
                        csharp2cuda_temp_442 = 1;
                    }
                    else
                    {
#line 887 "VectorModule.cs"
                        csharp2cuda_temp_442 = 0;
                    }
                    (*(csharp2cuda_temp_441) = csharp2cuda_temp_442);
#line 888 "VectorModule.cs"
#line 888 "VectorModule.cs"
                    float* csharp2cuda_temp_443 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_443) = 0.0f);
                }
#line 890 "VectorModule.cs"
                __syncthreads();
#line 891 "VectorModule.cs"
                int local_count = 0;
#line 892 "VectorModule.cs"
                bool local_all = true;
#line 893 "VectorModule.cs"
                bool local_any = false;
#line 894 "VectorModule.cs"
                {
#line 894 "VectorModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 894 "VectorModule.cs"
                        int csharp2cuda_temp_446 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_446))))
                            break;
#line 895 "VectorModule.cs"
                        {
#line 896 "VectorModule.cs"
                            int csharp2cuda_temp_447 = (boolean_a)[index];
#line 896 "VectorModule.cs"
                            bool value = ((csharp2cuda_temp_447) != (0));
#line 897 "VectorModule.cs"
                            if (value)
                            {
#line 897 "VectorModule.cs"
#line 897 "VectorModule.cs"
                                int* csharp2cuda_temp_448 = &(local_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_448));
                            }
#line 898 "VectorModule.cs"
#line 898 "VectorModule.cs"
                            bool* csharp2cuda_temp_449 = &(local_all);
#line 898 "VectorModule.cs"
                            bool csharp2cuda_temp_450;
#line 898 "VectorModule.cs"
                            if (local_all)
                            {
#line 898 "VectorModule.cs"
                                csharp2cuda_temp_450 = value;
                            }
                            else
                            {
#line 898 "VectorModule.cs"
                                csharp2cuda_temp_450 = false;
                            }
                            (*(csharp2cuda_temp_449) = csharp2cuda_temp_450);
#line 899 "VectorModule.cs"
#line 899 "VectorModule.cs"
                            bool* csharp2cuda_temp_451 = &(local_any);
#line 899 "VectorModule.cs"
                            bool csharp2cuda_temp_452;
#line 899 "VectorModule.cs"
                            if (!(local_any))
                            {
#line 899 "VectorModule.cs"
                                csharp2cuda_temp_452 = value;
                            }
                            else
                            {
#line 899 "VectorModule.cs"
                                csharp2cuda_temp_452 = true;
                            }
                            (*(csharp2cuda_temp_451) = csharp2cuda_temp_452);
                        }
#line 894 "VectorModule.cs"
                        int* csharp2cuda_temp_444 = &(index);
#line 894 "VectorModule.cs"
                        int csharp2cuda_temp_445 = *(csharp2cuda_temp_444);
                        (*(csharp2cuda_temp_444) = csharp2cuda_i32_add(csharp2cuda_temp_445, blockDim.x));
                    }
                }
#line 901 "VectorModule.cs"
#line 901 "VectorModule.cs"
                bool csharp2cuda_temp_453;
#line 901 "VectorModule.cs"
                if (((opcode) == (55)))
                {
#line 901 "VectorModule.cs"
                    csharp2cuda_temp_453 = ((local_count) != (0));
                }
                else
                {
#line 901 "VectorModule.cs"
                    csharp2cuda_temp_453 = false;
                }
                if (csharp2cuda_temp_453)
                {
#line 902 "VectorModule.cs"
                    atomicAdd(&((output)->boolean_value), local_count);
                }
                else
                {
#line 903 "VectorModule.cs"
#line 903 "VectorModule.cs"
                    bool csharp2cuda_temp_454;
#line 903 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 903 "VectorModule.cs"
                        csharp2cuda_temp_454 = (!(local_all));
                    }
                    else
                    {
#line 903 "VectorModule.cs"
                        csharp2cuda_temp_454 = false;
                    }
                    if (csharp2cuda_temp_454)
                    {
#line 904 "VectorModule.cs"
                        atomicExch(&((output)->boolean_value), 0);
                    }
                    else
                    {
#line 905 "VectorModule.cs"
#line 905 "VectorModule.cs"
                        bool csharp2cuda_temp_455;
#line 905 "VectorModule.cs"
                        if (((opcode) == (52)))
                        {
#line 905 "VectorModule.cs"
                            csharp2cuda_temp_455 = local_any;
                        }
                        else
                        {
#line 905 "VectorModule.cs"
                            csharp2cuda_temp_455 = false;
                        }
                        if (csharp2cuda_temp_455)
                        {
#line 906 "VectorModule.cs"
                            atomicExch(&((output)->boolean_value), 1);
                        }
                    }
                }
#line 907 "VectorModule.cs"
                __syncthreads();
#line 908 "VectorModule.cs"
#line 908 "VectorModule.cs"
                bool csharp2cuda_temp_456;
#line 908 "VectorModule.cs"
                if (((thread) == (0)))
                {
#line 908 "VectorModule.cs"
                    csharp2cuda_temp_456 = ((opcode) == (55));
                }
                else
                {
#line 908 "VectorModule.cs"
                    csharp2cuda_temp_456 = false;
                }
                if (csharp2cuda_temp_456)
#line 909 "VectorModule.cs"
                {
#line 910 "VectorModule.cs"
#line 910 "VectorModule.cs"
                    float* csharp2cuda_temp_457 = &((output)->scalar_value);
#line 910 "VectorModule.cs"
                    int csharp2cuda_temp_458 = (output)->boolean_value;
                    (*(csharp2cuda_temp_457) = ((float)(csharp2cuda_temp_458)));
#line 911 "VectorModule.cs"
#line 911 "VectorModule.cs"
                    int* csharp2cuda_temp_459 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_459) = 0);
                }
#line 913 "VectorModule.cs"
                break;
            }
#line 915 "VectorModule.cs"
        case 51:
        case 54:
        case 57:
#line 918 "VectorModule.cs"
            if (((thread) == (0)))
#line 919 "VectorModule.cs"
            {
#line 920 "VectorModule.cs"
#line 920 "VectorModule.cs"
                int csharp2cuda_temp_460 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_460);
#line 921 "VectorModule.cs"
#line 921 "VectorModule.cs"
                int csharp2cuda_temp_461 = (first)->count;
#line 921 "VectorModule.cs"
                int csharp2cuda_temp_462 = (second)->count;
                if (((csharp2cuda_temp_461) != (csharp2cuda_temp_462)))
                {
#line 921 "VectorModule.cs"
#line 921 "VectorModule.cs"
                    int* csharp2cuda_temp_463 = &((output)->valid);
                    (*(csharp2cuda_temp_463) = 0);
                }
            }
#line 923 "VectorModule.cs"
            __syncthreads();
#line 924 "VectorModule.cs"
            {
#line 924 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 924 "VectorModule.cs"
                    bool csharp2cuda_temp_466 = (output)->valid;
#line 924 "VectorModule.cs"
                    bool csharp2cuda_temp_467;
#line 924 "VectorModule.cs"
                    if (csharp2cuda_temp_466)
                    {
#line 924 "VectorModule.cs"
                        int csharp2cuda_temp_468 = (first)->count;
#line 924 "VectorModule.cs"
                        csharp2cuda_temp_467 = ((index) < (csharp2cuda_temp_468));
                    }
                    else
                    {
#line 924 "VectorModule.cs"
                        csharp2cuda_temp_467 = false;
                    }
                    if (!(csharp2cuda_temp_467))
                        break;
#line 925 "VectorModule.cs"
#line 925 "VectorModule.cs"
                    int* csharp2cuda_temp_469 = &((boolean_result)[index]);
#line 925 "VectorModule.cs"
                    bool csharp2cuda_temp_470;
#line 925 "VectorModule.cs"
                    if (((opcode) == (51)))
                    {
#line 925 "VectorModule.cs"
                        bool csharp2cuda_temp_471 = (boolean_a)[index];
#line 925 "VectorModule.cs"
                        bool csharp2cuda_temp_472;
#line 925 "VectorModule.cs"
                        if (csharp2cuda_temp_471)
                        {
#line 925 "VectorModule.cs"
                            csharp2cuda_temp_472 = (boolean_b)[index];
                        }
                        else
                        {
#line 925 "VectorModule.cs"
                            csharp2cuda_temp_472 = false;
                        }
#line 925 "VectorModule.cs"
                        csharp2cuda_temp_470 = csharp2cuda_temp_472;
                    }
                    else
                    {
#line 926 "VectorModule.cs"
                        bool csharp2cuda_temp_473;
#line 926 "VectorModule.cs"
                        if (((opcode) == (54)))
                        {
#line 926 "VectorModule.cs"
                            bool csharp2cuda_temp_474 = (boolean_a)[index];
#line 926 "VectorModule.cs"
                            bool csharp2cuda_temp_475;
#line 926 "VectorModule.cs"
                            if (!(csharp2cuda_temp_474))
                            {
#line 926 "VectorModule.cs"
                                csharp2cuda_temp_475 = (boolean_b)[index];
                            }
                            else
                            {
#line 926 "VectorModule.cs"
                                csharp2cuda_temp_475 = true;
                            }
#line 926 "VectorModule.cs"
                            csharp2cuda_temp_473 = csharp2cuda_temp_475;
                        }
                        else
                        {
#line 927 "VectorModule.cs"
                            int csharp2cuda_temp_476 = (boolean_a)[index];
#line 927 "VectorModule.cs"
                            int csharp2cuda_temp_477 = (boolean_b)[index];
#line 926 "VectorModule.cs"
                            csharp2cuda_temp_473 = ((csharp2cuda_temp_476) != (csharp2cuda_temp_477));
                        }
#line 925 "VectorModule.cs"
                        csharp2cuda_temp_470 = csharp2cuda_temp_473;
                    }
                    (*(csharp2cuda_temp_469) = csharp2cuda_temp_470);
#line 924 "VectorModule.cs"
                    int* csharp2cuda_temp_464 = &(index);
#line 924 "VectorModule.cs"
                    int csharp2cuda_temp_465 = *(csharp2cuda_temp_464);
                    (*(csharp2cuda_temp_464) = csharp2cuda_i32_add(csharp2cuda_temp_465, blockDim.x));
                }
            }
#line 928 "VectorModule.cs"
            break;
#line 929 "VectorModule.cs"
        case 53:
#line 930 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 930 "VectorModule.cs"
#line 930 "VectorModule.cs"
                int csharp2cuda_temp_478 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_478);
            }
#line 931 "VectorModule.cs"
            __syncthreads();
#line 932 "VectorModule.cs"
            {
#line 932 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 932 "VectorModule.cs"
                    bool csharp2cuda_temp_481 = (output)->valid;
#line 932 "VectorModule.cs"
                    bool csharp2cuda_temp_482;
#line 932 "VectorModule.cs"
                    if (csharp2cuda_temp_481)
                    {
#line 932 "VectorModule.cs"
                        int csharp2cuda_temp_483 = (first)->count;
#line 932 "VectorModule.cs"
                        csharp2cuda_temp_482 = ((index) < (csharp2cuda_temp_483));
                    }
                    else
                    {
#line 932 "VectorModule.cs"
                        csharp2cuda_temp_482 = false;
                    }
                    if (!(csharp2cuda_temp_482))
                        break;
#line 933 "VectorModule.cs"
#line 933 "VectorModule.cs"
                    int* csharp2cuda_temp_484 = &((boolean_result)[index]);
#line 933 "VectorModule.cs"
                    bool csharp2cuda_temp_485 = (boolean_a)[index];
                    (*(csharp2cuda_temp_484) = (!(csharp2cuda_temp_485)));
#line 932 "VectorModule.cs"
                    int* csharp2cuda_temp_479 = &(index);
#line 932 "VectorModule.cs"
                    int csharp2cuda_temp_480 = *(csharp2cuda_temp_479);
                    (*(csharp2cuda_temp_479) = csharp2cuda_i32_add(csharp2cuda_temp_480, blockDim.x));
                }
            }
#line 934 "VectorModule.cs"
            break;
#line 935 "VectorModule.cs"
        case 56:
#line 936 "VectorModule.cs"
            if (((thread) == (0)))
#line 937 "VectorModule.cs"
            {
#line 938 "VectorModule.cs"
                int count = 0;
#line 939 "VectorModule.cs"
                {
#line 939 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 939 "VectorModule.cs"
                        int csharp2cuda_temp_487 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_487))))
                            break;
#line 940 "VectorModule.cs"
                        if ((boolean_a)[index])
                        {
#line 940 "VectorModule.cs"
#line 940 "VectorModule.cs"
                            int* csharp2cuda_temp_488 = &(count);
#line 940 "VectorModule.cs"
                            int csharp2cuda_temp_489 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_488));
#line 940 "VectorModule.cs"
                            float* csharp2cuda_temp_490 = &((result)[csharp2cuda_temp_489]);
                            (*(csharp2cuda_temp_490) = ((float)(index)));
                        }
#line 939 "VectorModule.cs"
                        int* csharp2cuda_temp_486 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_486));
                    }
                }
#line 941 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 943 "VectorModule.cs"
            break;
#line 944 "VectorModule.cs"
        default:
#line 945 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 945 "VectorModule.cs"
#line 945 "VectorModule.cs"
                int* csharp2cuda_temp_491 = &((output)->valid);
                (*(csharp2cuda_temp_491) = 0);
            }
#line 946 "VectorModule.cs"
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