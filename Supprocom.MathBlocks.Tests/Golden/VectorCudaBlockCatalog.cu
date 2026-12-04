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

#line 937 "VectorModule.cs"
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

#line 411 "VectorModule.cs"
__device__ void mathblocks_vector_phase(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int phase,
    int row_start,
    int row_stride);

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

#line 390 "VectorModule.cs"
__device__ void mathblocks_vector_sync(int phase);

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

#line 937 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 943 "VectorModule.cs"
{
#line 944 "VectorModule.cs"
    mathblocks_vector_phase(opcode, inputs, input_count, output, 0, threadIdx.x, blockDim.x);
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

#line 411 "VectorModule.cs"
__device__ void mathblocks_vector_phase(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int phase,
    int row_start,
    int row_stride)
#line 420 "VectorModule.cs"
{
#line 426 "VectorModule.cs"
    bool csharp2cuda_temp_0;
#line 426 "VectorModule.cs"
    if (!(((phase) == (0))))
    {
#line 426 "VectorModule.cs"
        csharp2cuda_temp_0 = ((phase) == (1));
    }
    else
    {
#line 426 "VectorModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 426 "VectorModule.cs"
    int csharp2cuda_temp_1;
#line 426 "VectorModule.cs"
    if (csharp2cuda_temp_0)
    {
#line 426 "VectorModule.cs"
        csharp2cuda_temp_1 = threadIdx.x;
    }
    else
    {
#line 426 "VectorModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_neg(1);
    }
#line 426 "VectorModule.cs"
    int thread = csharp2cuda_temp_1;
#line 427 "VectorModule.cs"
    int row = row_start;
#line 428 "VectorModule.cs"
    int threads = row_stride;
#line 429 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 429 "VectorModule.cs"
    if (((input_count) > (0)))
    {
#line 429 "VectorModule.cs"
        csharp2cuda_temp_2 = (inputs)[0];
    }
    else
    {
#line 429 "VectorModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 429 "VectorModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_2;
#line 430 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_3;
#line 430 "VectorModule.cs"
    if (((input_count) > (1)))
    {
#line 430 "VectorModule.cs"
        csharp2cuda_temp_3 = (inputs)[1];
    }
    else
    {
#line 430 "VectorModule.cs"
        csharp2cuda_temp_3 = ((MathBlockSlot*)(nullptr));
    }
#line 430 "VectorModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_3;
#line 431 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_4;
#line 431 "VectorModule.cs"
    if (((input_count) > (2)))
    {
#line 431 "VectorModule.cs"
        csharp2cuda_temp_4 = (inputs)[2];
    }
    else
    {
#line 431 "VectorModule.cs"
        csharp2cuda_temp_4 = ((MathBlockSlot*)(nullptr));
    }
#line 431 "VectorModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_4;
#line 433 "VectorModule.cs"
    if (((thread) == (0)))
#line 434 "VectorModule.cs"
    {
#line 435 "VectorModule.cs"
#line 435 "VectorModule.cs"
        float* csharp2cuda_temp_5 = &((output)->scalar_value);
        (*(csharp2cuda_temp_5) = 0.0f);
#line 436 "VectorModule.cs"
#line 436 "VectorModule.cs"
        int* csharp2cuda_temp_6 = &((output)->boolean_value);
        (*(csharp2cuda_temp_6) = 0);
#line 437 "VectorModule.cs"
#line 437 "VectorModule.cs"
        int* csharp2cuda_temp_7 = &((output)->rows);
        (*(csharp2cuda_temp_7) = 0);
#line 438 "VectorModule.cs"
#line 438 "VectorModule.cs"
        int* csharp2cuda_temp_8 = &((output)->columns);
        (*(csharp2cuda_temp_8) = 0);
#line 439 "VectorModule.cs"
#line 439 "VectorModule.cs"
        int* csharp2cuda_temp_9 = &((output)->count);
        (*(csharp2cuda_temp_9) = 0);
#line 440 "VectorModule.cs"
#line 440 "VectorModule.cs"
        int* csharp2cuda_temp_10 = &((output)->valid);
#line 440 "VectorModule.cs"
        bool csharp2cuda_temp_11;
#line 440 "VectorModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 440 "VectorModule.cs"
            csharp2cuda_temp_11 = (first)->valid;
        }
        else
        {
#line 440 "VectorModule.cs"
            csharp2cuda_temp_11 = true;
        }
        (*(csharp2cuda_temp_10) = csharp2cuda_temp_11);
#line 441 "VectorModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 442 "VectorModule.cs"
#line 442 "VectorModule.cs"
            int* csharp2cuda_temp_12 = &((output)->valid);
#line 442 "VectorModule.cs"
            bool csharp2cuda_temp_13 = (output)->valid;
#line 442 "VectorModule.cs"
            bool csharp2cuda_temp_14;
#line 442 "VectorModule.cs"
            if (csharp2cuda_temp_13)
            {
#line 442 "VectorModule.cs"
                csharp2cuda_temp_14 = (second)->valid;
            }
            else
            {
#line 442 "VectorModule.cs"
                csharp2cuda_temp_14 = false;
            }
            (*(csharp2cuda_temp_12) = csharp2cuda_temp_14);
        }
#line 443 "VectorModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 444 "VectorModule.cs"
#line 444 "VectorModule.cs"
            int* csharp2cuda_temp_15 = &((output)->valid);
#line 444 "VectorModule.cs"
            bool csharp2cuda_temp_16 = (output)->valid;
#line 444 "VectorModule.cs"
            bool csharp2cuda_temp_17;
#line 444 "VectorModule.cs"
            if (csharp2cuda_temp_16)
            {
#line 444 "VectorModule.cs"
                csharp2cuda_temp_17 = (third)->valid;
            }
            else
            {
#line 444 "VectorModule.cs"
                csharp2cuda_temp_17 = false;
            }
            (*(csharp2cuda_temp_15) = csharp2cuda_temp_17);
        }
    }
#line 446 "VectorModule.cs"
    mathblocks_vector_sync(phase);
#line 447 "VectorModule.cs"
#line 447 "VectorModule.cs"
    bool csharp2cuda_temp_18 = (output)->valid;
    if ((!(csharp2cuda_temp_18)))
    {
#line 448 "VectorModule.cs"
        return;
    }
#line 450 "VectorModule.cs"
    float* csharp2cuda_temp_19;
#line 450 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 450 "VectorModule.cs"
        csharp2cuda_temp_19 = ((float*)(nullptr));
    }
    else
    {
#line 450 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_20 = (first)->data_pointer;
#line 450 "VectorModule.cs"
        csharp2cuda_temp_19 = ((float*)(csharp2cuda_temp_20));
    }
#line 450 "VectorModule.cs"
    const float* a = csharp2cuda_temp_19;
#line 451 "VectorModule.cs"
    float* csharp2cuda_temp_21;
#line 451 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 451 "VectorModule.cs"
        csharp2cuda_temp_21 = ((float*)(nullptr));
    }
    else
    {
#line 451 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_22 = (second)->data_pointer;
#line 451 "VectorModule.cs"
        csharp2cuda_temp_21 = ((float*)(csharp2cuda_temp_22));
    }
#line 451 "VectorModule.cs"
    const float* b = csharp2cuda_temp_21;
#line 452 "VectorModule.cs"
    float* csharp2cuda_temp_23;
#line 452 "VectorModule.cs"
    if (((((void*)(third))) == (((void*)(nullptr)))))
    {
#line 452 "VectorModule.cs"
        csharp2cuda_temp_23 = ((float*)(nullptr));
    }
    else
    {
#line 452 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_24 = (third)->data_pointer;
#line 452 "VectorModule.cs"
        csharp2cuda_temp_23 = ((float*)(csharp2cuda_temp_24));
    }
#line 452 "VectorModule.cs"
    const float* c = csharp2cuda_temp_23;
#line 453 "VectorModule.cs"
    int* csharp2cuda_temp_25;
#line 453 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 453 "VectorModule.cs"
        csharp2cuda_temp_25 = ((int*)(nullptr));
    }
    else
    {
#line 453 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_26 = (first)->data_pointer;
#line 453 "VectorModule.cs"
        csharp2cuda_temp_25 = ((int*)(csharp2cuda_temp_26));
    }
#line 453 "VectorModule.cs"
    const int* boolean_a = csharp2cuda_temp_25;
#line 454 "VectorModule.cs"
    int* csharp2cuda_temp_27;
#line 454 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 454 "VectorModule.cs"
        csharp2cuda_temp_27 = ((int*)(nullptr));
    }
    else
    {
#line 454 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_28 = (second)->data_pointer;
#line 454 "VectorModule.cs"
        csharp2cuda_temp_27 = ((int*)(csharp2cuda_temp_28));
    }
#line 454 "VectorModule.cs"
    const int* boolean_b = csharp2cuda_temp_27;
#line 455 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_29 = (output)->data_pointer;
#line 455 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_30;
#line 455 "VectorModule.cs"
    if (((csharp2cuda_temp_29) != (((unsigned long long)(0)))))
    {
#line 455 "VectorModule.cs"
        csharp2cuda_temp_30 = (output)->data_pointer;
    }
    else
    {
#line 455 "VectorModule.cs"
        csharp2cuda_temp_30 = (output)->scratch_pointer;
    }
#line 455 "VectorModule.cs"
    float* result = ((float*)(csharp2cuda_temp_30));
#line 458 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_31 = (output)->data_pointer;
#line 458 "VectorModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_31));
#line 460 "VectorModule.cs"
    switch (opcode)
    {
#line 462 "VectorModule.cs"
        case 0:
#line 463 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 463 "VectorModule.cs"
#line 463 "VectorModule.cs"
                int csharp2cuda_temp_32 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_32);
            }
#line 464 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 465 "VectorModule.cs"
            {
#line 465 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 465 "VectorModule.cs"
                    bool csharp2cuda_temp_35 = (output)->valid;
#line 465 "VectorModule.cs"
                    bool csharp2cuda_temp_36;
#line 465 "VectorModule.cs"
                    if (csharp2cuda_temp_35)
                    {
#line 465 "VectorModule.cs"
                        int csharp2cuda_temp_37 = (first)->count;
#line 465 "VectorModule.cs"
                        csharp2cuda_temp_36 = ((index) < (csharp2cuda_temp_37));
                    }
                    else
                    {
#line 465 "VectorModule.cs"
                        csharp2cuda_temp_36 = false;
                    }
                    if (!(csharp2cuda_temp_36))
                        break;
#line 466 "VectorModule.cs"
#line 466 "VectorModule.cs"
                    float* csharp2cuda_temp_38 = &((result)[index]);
#line 466 "VectorModule.cs"
                    float csharp2cuda_temp_39 = (a)[index];
                    (*(csharp2cuda_temp_38) = fabsf(csharp2cuda_temp_39));
#line 465 "VectorModule.cs"
                    int* csharp2cuda_temp_33 = &(index);
#line 465 "VectorModule.cs"
                    int csharp2cuda_temp_34 = *(csharp2cuda_temp_33);
                    (*(csharp2cuda_temp_33) = csharp2cuda_i32_add(csharp2cuda_temp_34, threads));
                }
            }
#line 467 "VectorModule.cs"
            break;
#line 468 "VectorModule.cs"
        case 1:
#line 469 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 469 "VectorModule.cs"
#line 469 "VectorModule.cs"
                int csharp2cuda_temp_40 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_40);
            }
#line 470 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 471 "VectorModule.cs"
            {
#line 471 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 471 "VectorModule.cs"
                    bool csharp2cuda_temp_43 = (output)->valid;
#line 471 "VectorModule.cs"
                    bool csharp2cuda_temp_44;
#line 471 "VectorModule.cs"
                    if (csharp2cuda_temp_43)
                    {
#line 471 "VectorModule.cs"
                        int csharp2cuda_temp_45 = (first)->count;
#line 471 "VectorModule.cs"
                        csharp2cuda_temp_44 = ((index) < (csharp2cuda_temp_45));
                    }
                    else
                    {
#line 471 "VectorModule.cs"
                        csharp2cuda_temp_44 = false;
                    }
                    if (!(csharp2cuda_temp_44))
                        break;
#line 472 "VectorModule.cs"
                    {
#line 473 "VectorModule.cs"
#line 473 "VectorModule.cs"
                        float* csharp2cuda_temp_46 = &((result)[index]);
#line 473 "VectorModule.cs"
                        float csharp2cuda_temp_47 = (a)[index];
#line 473 "VectorModule.cs"
                        float csharp2cuda_temp_48 = (second)->scalar_value;
                        (*(csharp2cuda_temp_46) = __fadd_rn(csharp2cuda_temp_47, csharp2cuda_temp_48));
#line 474 "VectorModule.cs"
#line 474 "VectorModule.cs"
                        float csharp2cuda_temp_49 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_49))))
                        {
#line 474 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 471 "VectorModule.cs"
                    int* csharp2cuda_temp_41 = &(index);
#line 471 "VectorModule.cs"
                    int csharp2cuda_temp_42 = *(csharp2cuda_temp_41);
                    (*(csharp2cuda_temp_41) = csharp2cuda_i32_add(csharp2cuda_temp_42, threads));
                }
            }
#line 476 "VectorModule.cs"
            break;
#line 477 "VectorModule.cs"
        case 2:
        case 9:
        case 26:
        case 47:
#line 481 "VectorModule.cs"
            if (((thread) == (0)))
#line 482 "VectorModule.cs"
            {
#line 483 "VectorModule.cs"
#line 483 "VectorModule.cs"
                int csharp2cuda_temp_50 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_50);
#line 484 "VectorModule.cs"
#line 484 "VectorModule.cs"
                int csharp2cuda_temp_51 = (first)->count;
#line 484 "VectorModule.cs"
                int csharp2cuda_temp_52 = (second)->count;
                if (((csharp2cuda_temp_51) != (csharp2cuda_temp_52)))
                {
#line 484 "VectorModule.cs"
#line 484 "VectorModule.cs"
                    int* csharp2cuda_temp_53 = &((output)->valid);
                    (*(csharp2cuda_temp_53) = 0);
                }
            }
#line 486 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 487 "VectorModule.cs"
            {
#line 487 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 487 "VectorModule.cs"
                    bool csharp2cuda_temp_56 = (output)->valid;
#line 487 "VectorModule.cs"
                    bool csharp2cuda_temp_57;
#line 487 "VectorModule.cs"
                    if (csharp2cuda_temp_56)
                    {
#line 487 "VectorModule.cs"
                        int csharp2cuda_temp_58 = (first)->count;
#line 487 "VectorModule.cs"
                        csharp2cuda_temp_57 = ((index) < (csharp2cuda_temp_58));
                    }
                    else
                    {
#line 487 "VectorModule.cs"
                        csharp2cuda_temp_57 = false;
                    }
                    if (!(csharp2cuda_temp_57))
                        break;
#line 488 "VectorModule.cs"
                    {
#line 489 "VectorModule.cs"
                        float csharp2cuda_temp_59;
#line 489 "VectorModule.cs"
                        if (((opcode) == (2)))
                        {
#line 489 "VectorModule.cs"
                            float csharp2cuda_temp_60 = (a)[index];
#line 489 "VectorModule.cs"
                            float csharp2cuda_temp_61 = (b)[index];
#line 489 "VectorModule.cs"
                            csharp2cuda_temp_59 = __fadd_rn(csharp2cuda_temp_60, csharp2cuda_temp_61);
                        }
                        else
                        {
#line 490 "VectorModule.cs"
                            float csharp2cuda_temp_62;
#line 490 "VectorModule.cs"
                            if (((opcode) == (9)))
                            {
#line 490 "VectorModule.cs"
                                float csharp2cuda_temp_63 = (a)[index];
#line 490 "VectorModule.cs"
                                float csharp2cuda_temp_64 = (b)[index];
#line 490 "VectorModule.cs"
                                csharp2cuda_temp_62 = __fdiv_rn(csharp2cuda_temp_63, csharp2cuda_temp_64);
                            }
                            else
                            {
#line 491 "VectorModule.cs"
                                float csharp2cuda_temp_65;
#line 491 "VectorModule.cs"
                                if (((opcode) == (26)))
                                {
#line 491 "VectorModule.cs"
                                    float csharp2cuda_temp_66 = (a)[index];
#line 491 "VectorModule.cs"
                                    float csharp2cuda_temp_67 = (b)[index];
#line 491 "VectorModule.cs"
                                    csharp2cuda_temp_65 = __fmul_rn(csharp2cuda_temp_66, csharp2cuda_temp_67);
                                }
                                else
                                {
#line 492 "VectorModule.cs"
                                    float csharp2cuda_temp_68 = (a)[index];
#line 492 "VectorModule.cs"
                                    float csharp2cuda_temp_69 = (b)[index];
#line 491 "VectorModule.cs"
                                    csharp2cuda_temp_65 = __fsub_rn(csharp2cuda_temp_68, csharp2cuda_temp_69);
                                }
#line 490 "VectorModule.cs"
                                csharp2cuda_temp_62 = csharp2cuda_temp_65;
                            }
#line 489 "VectorModule.cs"
                            csharp2cuda_temp_59 = csharp2cuda_temp_62;
                        }
#line 489 "VectorModule.cs"
                        float value = csharp2cuda_temp_59;
#line 493 "VectorModule.cs"
#line 493 "VectorModule.cs"
                        float* csharp2cuda_temp_70 = &((result)[index]);
                        (*(csharp2cuda_temp_70) = value);
#line 494 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 494 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 487 "VectorModule.cs"
                    int* csharp2cuda_temp_54 = &(index);
#line 487 "VectorModule.cs"
                    int csharp2cuda_temp_55 = *(csharp2cuda_temp_54);
                    (*(csharp2cuda_temp_54) = csharp2cuda_i32_add(csharp2cuda_temp_55, threads));
                }
            }
#line 496 "VectorModule.cs"
            break;
#line 497 "VectorModule.cs"
        case 3:
#line 498 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 498 "VectorModule.cs"
#line 498 "VectorModule.cs"
                int csharp2cuda_temp_71 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_71, 1));
            }
#line 499 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 500 "VectorModule.cs"
            {
#line 500 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 500 "VectorModule.cs"
                    bool csharp2cuda_temp_74 = (output)->valid;
#line 500 "VectorModule.cs"
                    bool csharp2cuda_temp_75;
#line 500 "VectorModule.cs"
                    if (csharp2cuda_temp_74)
                    {
#line 500 "VectorModule.cs"
                        int csharp2cuda_temp_76 = (first)->count;
#line 500 "VectorModule.cs"
                        csharp2cuda_temp_75 = ((index) < (csharp2cuda_temp_76));
                    }
                    else
                    {
#line 500 "VectorModule.cs"
                        csharp2cuda_temp_75 = false;
                    }
                    if (!(csharp2cuda_temp_75))
                        break;
#line 501 "VectorModule.cs"
#line 501 "VectorModule.cs"
                    float* csharp2cuda_temp_77 = &((result)[index]);
#line 501 "VectorModule.cs"
                    float csharp2cuda_temp_78 = (a)[index];
                    (*(csharp2cuda_temp_77) = csharp2cuda_temp_78);
#line 500 "VectorModule.cs"
                    int* csharp2cuda_temp_72 = &(index);
#line 500 "VectorModule.cs"
                    int csharp2cuda_temp_73 = *(csharp2cuda_temp_72);
                    (*(csharp2cuda_temp_72) = csharp2cuda_i32_add(csharp2cuda_temp_73, threads));
                }
            }
#line 502 "VectorModule.cs"
#line 502 "VectorModule.cs"
            bool csharp2cuda_temp_79;
#line 502 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 502 "VectorModule.cs"
                csharp2cuda_temp_79 = (output)->valid;
            }
            else
            {
#line 502 "VectorModule.cs"
                csharp2cuda_temp_79 = false;
            }
            if (csharp2cuda_temp_79)
            {
#line 502 "VectorModule.cs"
#line 502 "VectorModule.cs"
                int csharp2cuda_temp_80 = (first)->count;
#line 502 "VectorModule.cs"
                float* csharp2cuda_temp_81 = &((result)[csharp2cuda_temp_80]);
#line 502 "VectorModule.cs"
                float csharp2cuda_temp_82 = (second)->scalar_value;
                (*(csharp2cuda_temp_81) = csharp2cuda_temp_82);
            }
#line 503 "VectorModule.cs"
            break;
#line 504 "VectorModule.cs"
        case 4:
        case 5:
#line 506 "VectorModule.cs"
#line 506 "VectorModule.cs"
            bool csharp2cuda_temp_83;
#line 506 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 507 "VectorModule.cs"
                int csharp2cuda_temp_84 = (first)->count;
#line 507 "VectorModule.cs"
                float* csharp2cuda_temp_85 = &((output)->scalar_value);
#line 507 "VectorModule.cs"
                bool csharp2cuda_temp_86 = mathblocks_vector_arg_extreme_value(a, csharp2cuda_temp_84, ((opcode) == (4)), csharp2cuda_temp_85);
#line 506 "VectorModule.cs"
                csharp2cuda_temp_83 = (!(csharp2cuda_temp_86));
            }
            else
            {
#line 506 "VectorModule.cs"
                csharp2cuda_temp_83 = false;
            }
            if (csharp2cuda_temp_83)
            {
#line 508 "VectorModule.cs"
#line 508 "VectorModule.cs"
                int* csharp2cuda_temp_87 = &((output)->valid);
                (*(csharp2cuda_temp_87) = 0);
            }
#line 509 "VectorModule.cs"
            break;
#line 510 "VectorModule.cs"
        case 6:
#line 511 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 511 "VectorModule.cs"
#line 511 "VectorModule.cs"
                int csharp2cuda_temp_88 = (first)->count;
#line 511 "VectorModule.cs"
                int csharp2cuda_temp_89 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_88, csharp2cuda_temp_89));
            }
#line 512 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 513 "VectorModule.cs"
            {
#line 513 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 513 "VectorModule.cs"
                    bool csharp2cuda_temp_92 = (output)->valid;
#line 513 "VectorModule.cs"
                    bool csharp2cuda_temp_93;
#line 513 "VectorModule.cs"
                    if (csharp2cuda_temp_92)
                    {
#line 513 "VectorModule.cs"
                        int csharp2cuda_temp_94 = (first)->count;
#line 513 "VectorModule.cs"
                        csharp2cuda_temp_93 = ((index) < (csharp2cuda_temp_94));
                    }
                    else
                    {
#line 513 "VectorModule.cs"
                        csharp2cuda_temp_93 = false;
                    }
                    if (!(csharp2cuda_temp_93))
                        break;
#line 514 "VectorModule.cs"
#line 514 "VectorModule.cs"
                    float* csharp2cuda_temp_95 = &((result)[index]);
#line 514 "VectorModule.cs"
                    float csharp2cuda_temp_96 = (a)[index];
                    (*(csharp2cuda_temp_95) = csharp2cuda_temp_96);
#line 513 "VectorModule.cs"
                    int* csharp2cuda_temp_90 = &(index);
#line 513 "VectorModule.cs"
                    int csharp2cuda_temp_91 = *(csharp2cuda_temp_90);
                    (*(csharp2cuda_temp_90) = csharp2cuda_i32_add(csharp2cuda_temp_91, threads));
                }
            }
#line 515 "VectorModule.cs"
            {
#line 515 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 515 "VectorModule.cs"
                    bool csharp2cuda_temp_99 = (output)->valid;
#line 515 "VectorModule.cs"
                    bool csharp2cuda_temp_100;
#line 515 "VectorModule.cs"
                    if (csharp2cuda_temp_99)
                    {
#line 515 "VectorModule.cs"
                        int csharp2cuda_temp_101 = (second)->count;
#line 515 "VectorModule.cs"
                        csharp2cuda_temp_100 = ((index) < (csharp2cuda_temp_101));
                    }
                    else
                    {
#line 515 "VectorModule.cs"
                        csharp2cuda_temp_100 = false;
                    }
                    if (!(csharp2cuda_temp_100))
                        break;
#line 516 "VectorModule.cs"
#line 516 "VectorModule.cs"
                    int csharp2cuda_temp_102 = (first)->count;
#line 516 "VectorModule.cs"
                    float* csharp2cuda_temp_103 = &((result)[csharp2cuda_i32_add(csharp2cuda_temp_102, index)]);
#line 516 "VectorModule.cs"
                    float csharp2cuda_temp_104 = (b)[index];
                    (*(csharp2cuda_temp_103) = csharp2cuda_temp_104);
#line 515 "VectorModule.cs"
                    int* csharp2cuda_temp_97 = &(index);
#line 515 "VectorModule.cs"
                    int csharp2cuda_temp_98 = *(csharp2cuda_temp_97);
                    (*(csharp2cuda_temp_97) = csharp2cuda_i32_add(csharp2cuda_temp_98, threads));
                }
            }
#line 517 "VectorModule.cs"
            break;
#line 518 "VectorModule.cs"
        case 7:
#line 519 "VectorModule.cs"
            if (((thread) == (0)))
#line 520 "VectorModule.cs"
            {
#line 521 "VectorModule.cs"
#line 521 "VectorModule.cs"
                int csharp2cuda_temp_105 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_105);
#line 522 "VectorModule.cs"
                float product = 1.0f;
#line 523 "VectorModule.cs"
                {
#line 523 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 523 "VectorModule.cs"
                        bool csharp2cuda_temp_107 = (output)->valid;
#line 523 "VectorModule.cs"
                        bool csharp2cuda_temp_108;
#line 523 "VectorModule.cs"
                        if (csharp2cuda_temp_107)
                        {
#line 523 "VectorModule.cs"
                            int csharp2cuda_temp_109 = (first)->count;
#line 523 "VectorModule.cs"
                            csharp2cuda_temp_108 = ((index) < (csharp2cuda_temp_109));
                        }
                        else
                        {
#line 523 "VectorModule.cs"
                            csharp2cuda_temp_108 = false;
                        }
                        if (!(csharp2cuda_temp_108))
                            break;
#line 524 "VectorModule.cs"
                        {
#line 525 "VectorModule.cs"
#line 525 "VectorModule.cs"
                            float* csharp2cuda_temp_110 = &(product);
#line 525 "VectorModule.cs"
                            float csharp2cuda_temp_111 = *(csharp2cuda_temp_110);
#line 525 "VectorModule.cs"
                            float csharp2cuda_temp_112 = (a)[index];
                            (*(csharp2cuda_temp_110) = __fmul_rn(csharp2cuda_temp_111, csharp2cuda_temp_112));
#line 526 "VectorModule.cs"
#line 526 "VectorModule.cs"
                            float* csharp2cuda_temp_113 = &((result)[index]);
                            (*(csharp2cuda_temp_113) = product);
#line 527 "VectorModule.cs"
                            if ((!(isfinite(product))))
                            {
#line 527 "VectorModule.cs"
#line 527 "VectorModule.cs"
                                int* csharp2cuda_temp_114 = &((output)->valid);
                                (*(csharp2cuda_temp_114) = 0);
                            }
                        }
#line 523 "VectorModule.cs"
                        int* csharp2cuda_temp_106 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_106));
                    }
                }
            }
#line 530 "VectorModule.cs"
            break;
#line 531 "VectorModule.cs"
        case 8:
#line 532 "VectorModule.cs"
            if (((thread) == (0)))
#line 533 "VectorModule.cs"
            {
#line 534 "VectorModule.cs"
#line 534 "VectorModule.cs"
                int csharp2cuda_temp_115 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_115);
#line 535 "VectorModule.cs"
                float sum = 0.0f;
#line 536 "VectorModule.cs"
                {
#line 536 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 536 "VectorModule.cs"
                        bool csharp2cuda_temp_117 = (output)->valid;
#line 536 "VectorModule.cs"
                        bool csharp2cuda_temp_118;
#line 536 "VectorModule.cs"
                        if (csharp2cuda_temp_117)
                        {
#line 536 "VectorModule.cs"
                            int csharp2cuda_temp_119 = (first)->count;
#line 536 "VectorModule.cs"
                            csharp2cuda_temp_118 = ((index) < (csharp2cuda_temp_119));
                        }
                        else
                        {
#line 536 "VectorModule.cs"
                            csharp2cuda_temp_118 = false;
                        }
                        if (!(csharp2cuda_temp_118))
                            break;
#line 537 "VectorModule.cs"
                        {
#line 538 "VectorModule.cs"
#line 538 "VectorModule.cs"
                            float* csharp2cuda_temp_120 = &(sum);
#line 538 "VectorModule.cs"
                            float csharp2cuda_temp_121 = *(csharp2cuda_temp_120);
#line 538 "VectorModule.cs"
                            float csharp2cuda_temp_122 = (a)[index];
                            (*(csharp2cuda_temp_120) = __fadd_rn(csharp2cuda_temp_121, csharp2cuda_temp_122));
#line 539 "VectorModule.cs"
#line 539 "VectorModule.cs"
                            float* csharp2cuda_temp_123 = &((result)[index]);
                            (*(csharp2cuda_temp_123) = sum);
#line 540 "VectorModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 540 "VectorModule.cs"
#line 540 "VectorModule.cs"
                                int* csharp2cuda_temp_124 = &((output)->valid);
                                (*(csharp2cuda_temp_124) = 0);
                            }
                        }
#line 536 "VectorModule.cs"
                        int* csharp2cuda_temp_116 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_116));
                    }
                }
            }
#line 543 "VectorModule.cs"
            break;
#line 544 "VectorModule.cs"
        case 10:
#line 545 "VectorModule.cs"
            if (((thread) == (0)))
#line 546 "VectorModule.cs"
            {
#line 547 "VectorModule.cs"
#line 547 "VectorModule.cs"
                int csharp2cuda_temp_125 = (first)->count;
#line 547 "VectorModule.cs"
                int csharp2cuda_temp_126 = (second)->count;
                if (((csharp2cuda_temp_125) != (csharp2cuda_temp_126)))
                {
#line 547 "VectorModule.cs"
#line 547 "VectorModule.cs"
                    int* csharp2cuda_temp_127 = &((output)->valid);
                    (*(csharp2cuda_temp_127) = 0);
                }
                else
#line 549 "VectorModule.cs"
                {
#line 550 "VectorModule.cs"
#line 550 "VectorModule.cs"
                    float* csharp2cuda_temp_128 = &((output)->scalar_value);
#line 550 "VectorModule.cs"
                    int csharp2cuda_temp_129 = (first)->count;
#line 550 "VectorModule.cs"
                    float csharp2cuda_temp_130 = mathblocks_compensated_product_sum(a, b, csharp2cuda_temp_129);
                    (*(csharp2cuda_temp_128) = csharp2cuda_temp_130);
#line 551 "VectorModule.cs"
#line 551 "VectorModule.cs"
                    float csharp2cuda_temp_131 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_131))))
                    {
#line 551 "VectorModule.cs"
#line 551 "VectorModule.cs"
                        int* csharp2cuda_temp_132 = &((output)->valid);
                        (*(csharp2cuda_temp_132) = 0);
                    }
                }
            }
#line 554 "VectorModule.cs"
            break;
#line 555 "VectorModule.cs"
        case 11:
        case 15:
        case 20:
#line 558 "VectorModule.cs"
            if (((thread) == (0)))
#line 559 "VectorModule.cs"
            {
#line 560 "VectorModule.cs"
#line 560 "VectorModule.cs"
                int csharp2cuda_temp_133 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_133);
#line 561 "VectorModule.cs"
#line 561 "VectorModule.cs"
                int csharp2cuda_temp_134 = (first)->count;
#line 561 "VectorModule.cs"
                int csharp2cuda_temp_135 = (second)->count;
                if (((csharp2cuda_temp_134) != (csharp2cuda_temp_135)))
                {
#line 561 "VectorModule.cs"
#line 561 "VectorModule.cs"
                    int* csharp2cuda_temp_136 = &((output)->valid);
                    (*(csharp2cuda_temp_136) = 0);
                }
            }
#line 563 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 564 "VectorModule.cs"
            {
#line 564 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 564 "VectorModule.cs"
                    bool csharp2cuda_temp_139 = (output)->valid;
#line 564 "VectorModule.cs"
                    bool csharp2cuda_temp_140;
#line 564 "VectorModule.cs"
                    if (csharp2cuda_temp_139)
                    {
#line 564 "VectorModule.cs"
                        int csharp2cuda_temp_141 = (first)->count;
#line 564 "VectorModule.cs"
                        csharp2cuda_temp_140 = ((index) < (csharp2cuda_temp_141));
                    }
                    else
                    {
#line 564 "VectorModule.cs"
                        csharp2cuda_temp_140 = false;
                    }
                    if (!(csharp2cuda_temp_140))
                        break;
#line 565 "VectorModule.cs"
                    {
#line 567 "VectorModule.cs"
#line 567 "VectorModule.cs"
                        float csharp2cuda_temp_142 = (a)[index];
#line 567 "VectorModule.cs"
                        bool csharp2cuda_temp_143;
#line 567 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_142)))))
                        {
#line 567 "VectorModule.cs"
                            float csharp2cuda_temp_144 = (b)[index];
#line 567 "VectorModule.cs"
                            csharp2cuda_temp_143 = (!(isfinite(csharp2cuda_temp_144)));
                        }
                        else
                        {
#line 567 "VectorModule.cs"
                            csharp2cuda_temp_143 = true;
                        }
                        if (csharp2cuda_temp_143)
                        {
#line 567 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 568 "VectorModule.cs"
#line 568 "VectorModule.cs"
                        int* csharp2cuda_temp_145 = &((boolean_result)[index]);
#line 568 "VectorModule.cs"
                        bool csharp2cuda_temp_146;
#line 568 "VectorModule.cs"
                        if (((opcode) == (11)))
                        {
#line 568 "VectorModule.cs"
                            float csharp2cuda_temp_147 = (a)[index];
#line 568 "VectorModule.cs"
                            float csharp2cuda_temp_148 = (b)[index];
#line 568 "VectorModule.cs"
                            csharp2cuda_temp_146 = ((csharp2cuda_temp_147) == (csharp2cuda_temp_148));
                        }
                        else
                        {
#line 569 "VectorModule.cs"
                            bool csharp2cuda_temp_149;
#line 569 "VectorModule.cs"
                            if (((opcode) == (15)))
                            {
#line 569 "VectorModule.cs"
                                float csharp2cuda_temp_150 = (a)[index];
#line 569 "VectorModule.cs"
                                float csharp2cuda_temp_151 = (b)[index];
#line 569 "VectorModule.cs"
                                csharp2cuda_temp_149 = ((csharp2cuda_temp_150) > (csharp2cuda_temp_151));
                            }
                            else
                            {
#line 570 "VectorModule.cs"
                                float csharp2cuda_temp_152 = (a)[index];
#line 570 "VectorModule.cs"
                                float csharp2cuda_temp_153 = (b)[index];
#line 569 "VectorModule.cs"
                                csharp2cuda_temp_149 = ((csharp2cuda_temp_152) < (csharp2cuda_temp_153));
                            }
#line 568 "VectorModule.cs"
                            csharp2cuda_temp_146 = csharp2cuda_temp_149;
                        }
                        (*(csharp2cuda_temp_145) = csharp2cuda_temp_146);
                    }
#line 564 "VectorModule.cs"
                    int* csharp2cuda_temp_137 = &(index);
#line 564 "VectorModule.cs"
                    int csharp2cuda_temp_138 = *(csharp2cuda_temp_137);
                    (*(csharp2cuda_temp_137) = csharp2cuda_i32_add(csharp2cuda_temp_138, threads));
                }
            }
#line 572 "VectorModule.cs"
            break;
#line 573 "VectorModule.cs"
        case 12:
        case 27:
        case 44:
#line 576 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 576 "VectorModule.cs"
#line 576 "VectorModule.cs"
                int csharp2cuda_temp_154 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_154);
            }
#line 577 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 578 "VectorModule.cs"
            {
#line 578 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 578 "VectorModule.cs"
                    bool csharp2cuda_temp_157 = (output)->valid;
#line 578 "VectorModule.cs"
                    bool csharp2cuda_temp_158;
#line 578 "VectorModule.cs"
                    if (csharp2cuda_temp_157)
                    {
#line 578 "VectorModule.cs"
                        int csharp2cuda_temp_159 = (first)->count;
#line 578 "VectorModule.cs"
                        csharp2cuda_temp_158 = ((index) < (csharp2cuda_temp_159));
                    }
                    else
                    {
#line 578 "VectorModule.cs"
                        csharp2cuda_temp_158 = false;
                    }
                    if (!(csharp2cuda_temp_158))
                        break;
#line 579 "VectorModule.cs"
                    {
#line 580 "VectorModule.cs"
                        float csharp2cuda_temp_160;
#line 580 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 580 "VectorModule.cs"
                            float csharp2cuda_temp_161 = (a)[index];
#line 580 "VectorModule.cs"
                            csharp2cuda_temp_160 = mathblocks_exponential(csharp2cuda_temp_161);
                        }
                        else
                        {
#line 581 "VectorModule.cs"
                            float csharp2cuda_temp_162;
#line 581 "VectorModule.cs"
                            if (((opcode) == (27)))
                            {
#line 581 "VectorModule.cs"
                                float csharp2cuda_temp_163 = (a)[index];
#line 581 "VectorModule.cs"
                                csharp2cuda_temp_162 = mathblocks_natural_logarithm(csharp2cuda_temp_163);
                            }
                            else
                            {
#line 582 "VectorModule.cs"
                                float csharp2cuda_temp_164 = (a)[index];
#line 581 "VectorModule.cs"
                                csharp2cuda_temp_162 = mathblocks_square_root(csharp2cuda_temp_164);
                            }
#line 580 "VectorModule.cs"
                            csharp2cuda_temp_160 = csharp2cuda_temp_162;
                        }
#line 580 "VectorModule.cs"
                        float value = csharp2cuda_temp_160;
#line 583 "VectorModule.cs"
#line 583 "VectorModule.cs"
                        float* csharp2cuda_temp_165 = &((result)[index]);
                        (*(csharp2cuda_temp_165) = value);
#line 584 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 584 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 578 "VectorModule.cs"
                    int* csharp2cuda_temp_155 = &(index);
#line 578 "VectorModule.cs"
                    int csharp2cuda_temp_156 = *(csharp2cuda_temp_155);
                    (*(csharp2cuda_temp_155) = csharp2cuda_i32_add(csharp2cuda_temp_156, threads));
                }
            }
#line 586 "VectorModule.cs"
            break;
#line 587 "VectorModule.cs"
        case 13:
#line 588 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 588 "VectorModule.cs"
#line 588 "VectorModule.cs"
                int csharp2cuda_temp_166 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_166);
            }
#line 589 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 590 "VectorModule.cs"
            {
#line 590 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 590 "VectorModule.cs"
                    bool csharp2cuda_temp_169 = (output)->valid;
#line 590 "VectorModule.cs"
                    bool csharp2cuda_temp_170;
#line 590 "VectorModule.cs"
                    if (csharp2cuda_temp_169)
                    {
#line 590 "VectorModule.cs"
                        int csharp2cuda_temp_171 = (second)->count;
#line 590 "VectorModule.cs"
                        csharp2cuda_temp_170 = ((index) < (csharp2cuda_temp_171));
                    }
                    else
                    {
#line 590 "VectorModule.cs"
                        csharp2cuda_temp_170 = false;
                    }
                    if (!(csharp2cuda_temp_170))
                        break;
#line 591 "VectorModule.cs"
                    {
#line 592 "VectorModule.cs"
                        int source_index = 0;
#line 593 "VectorModule.cs"
#line 593 "VectorModule.cs"
                        float csharp2cuda_temp_172 = (b)[index];
#line 593 "VectorModule.cs"
                        int* csharp2cuda_temp_173 = &(source_index);
#line 593 "VectorModule.cs"
                        bool csharp2cuda_temp_174 = mathblocks_nonnegative_integer(csharp2cuda_temp_172, csharp2cuda_temp_173);
#line 593 "VectorModule.cs"
                        bool csharp2cuda_temp_175;
#line 593 "VectorModule.cs"
                        if (!((!(csharp2cuda_temp_174))))
                        {
#line 593 "VectorModule.cs"
                            int csharp2cuda_temp_176 = (first)->count;
#line 593 "VectorModule.cs"
                            csharp2cuda_temp_175 = ((source_index) >= (csharp2cuda_temp_176));
                        }
                        else
                        {
#line 593 "VectorModule.cs"
                            csharp2cuda_temp_175 = true;
                        }
                        if (csharp2cuda_temp_175)
                        {
#line 594 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                        else
                        {
#line 596 "VectorModule.cs"
#line 596 "VectorModule.cs"
                            float* csharp2cuda_temp_177 = &((result)[index]);
#line 596 "VectorModule.cs"
                            float csharp2cuda_temp_178 = (a)[source_index];
                            (*(csharp2cuda_temp_177) = csharp2cuda_temp_178);
                        }
                    }
#line 590 "VectorModule.cs"
                    int* csharp2cuda_temp_167 = &(index);
#line 590 "VectorModule.cs"
                    int csharp2cuda_temp_168 = *(csharp2cuda_temp_167);
                    (*(csharp2cuda_temp_167) = csharp2cuda_i32_add(csharp2cuda_temp_168, threads));
                }
            }
#line 598 "VectorModule.cs"
            break;
#line 599 "VectorModule.cs"
        case 14:
#line 600 "VectorModule.cs"
#line 600 "VectorModule.cs"
            bool csharp2cuda_temp_179;
#line 600 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 601 "VectorModule.cs"
                unsigned long long csharp2cuda_temp_180 = (output)->scratch_pointer;
#line 601 "VectorModule.cs"
                bool csharp2cuda_temp_181;
#line 601 "VectorModule.cs"
                if (!(((csharp2cuda_temp_180) == (((unsigned long long)(0))))))
                {
#line 602 "VectorModule.cs"
                    int csharp2cuda_temp_182 = (first)->count;
#line 602 "VectorModule.cs"
                    float* csharp2cuda_temp_183 = &((output)->scalar_value);
#line 602 "VectorModule.cs"
                    bool csharp2cuda_temp_184 = mathblocks_vector_geometric_mean_value(a, csharp2cuda_temp_182, result, csharp2cuda_temp_183);
#line 601 "VectorModule.cs"
                    csharp2cuda_temp_181 = (!(csharp2cuda_temp_184));
                }
                else
                {
#line 601 "VectorModule.cs"
                    csharp2cuda_temp_181 = true;
                }
#line 600 "VectorModule.cs"
                csharp2cuda_temp_179 = csharp2cuda_temp_181;
            }
            else
            {
#line 600 "VectorModule.cs"
                csharp2cuda_temp_179 = false;
            }
            if (csharp2cuda_temp_179)
            {
#line 603 "VectorModule.cs"
#line 603 "VectorModule.cs"
                int* csharp2cuda_temp_185 = &((output)->valid);
                (*(csharp2cuda_temp_185) = 0);
            }
#line 604 "VectorModule.cs"
            break;
#line 605 "VectorModule.cs"
        case 16:
#line 606 "VectorModule.cs"
            if (((thread) == (0)))
#line 607 "VectorModule.cs"
            {
#line 608 "VectorModule.cs"
                int index = 0;
#line 609 "VectorModule.cs"
#line 609 "VectorModule.cs"
                float csharp2cuda_temp_186 = (second)->scalar_value;
#line 609 "VectorModule.cs"
                int* csharp2cuda_temp_187 = &(index);
#line 609 "VectorModule.cs"
                bool csharp2cuda_temp_188 = mathblocks_nonnegative_integer(csharp2cuda_temp_186, csharp2cuda_temp_187);
#line 609 "VectorModule.cs"
                bool csharp2cuda_temp_189;
#line 609 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_188))))
                {
#line 609 "VectorModule.cs"
                    int csharp2cuda_temp_190 = (first)->count;
#line 609 "VectorModule.cs"
                    csharp2cuda_temp_189 = ((index) >= (csharp2cuda_temp_190));
                }
                else
                {
#line 609 "VectorModule.cs"
                    csharp2cuda_temp_189 = true;
                }
                if (csharp2cuda_temp_189)
                {
#line 610 "VectorModule.cs"
#line 610 "VectorModule.cs"
                    int* csharp2cuda_temp_191 = &((output)->valid);
                    (*(csharp2cuda_temp_191) = 0);
                }
                else
                {
#line 612 "VectorModule.cs"
#line 612 "VectorModule.cs"
                    float* csharp2cuda_temp_192 = &((output)->scalar_value);
#line 612 "VectorModule.cs"
                    float csharp2cuda_temp_193 = (a)[index];
                    (*(csharp2cuda_temp_192) = csharp2cuda_temp_193);
                }
            }
#line 614 "VectorModule.cs"
            break;
#line 615 "VectorModule.cs"
        case 17:
        case 18:
#line 617 "VectorModule.cs"
            if (((thread) == (0)))
#line 618 "VectorModule.cs"
            {
#line 619 "VectorModule.cs"
                float csharp2cuda_temp_194;
#line 619 "VectorModule.cs"
                if (((opcode) == (17)))
                {
#line 620 "VectorModule.cs"
                    int csharp2cuda_temp_195 = (first)->count;
#line 619 "VectorModule.cs"
                    csharp2cuda_temp_194 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_195);
                }
                else
                {
#line 621 "VectorModule.cs"
                    int csharp2cuda_temp_196 = (first)->count;
#line 621 "VectorModule.cs"
                    float csharp2cuda_temp_197 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_196);
#line 619 "VectorModule.cs"
                    csharp2cuda_temp_194 = mathblocks_square_root(csharp2cuda_temp_197);
                }
#line 619 "VectorModule.cs"
                float norm = csharp2cuda_temp_194;
#line 622 "VectorModule.cs"
#line 622 "VectorModule.cs"
                float* csharp2cuda_temp_198 = &((output)->scalar_value);
                (*(csharp2cuda_temp_198) = norm);
#line 623 "VectorModule.cs"
                if ((!(isfinite(norm))))
                {
#line 623 "VectorModule.cs"
#line 623 "VectorModule.cs"
                    int* csharp2cuda_temp_199 = &((output)->valid);
                    (*(csharp2cuda_temp_199) = 0);
                }
            }
#line 625 "VectorModule.cs"
            break;
#line 626 "VectorModule.cs"
        case 19:
#line 627 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 627 "VectorModule.cs"
#line 627 "VectorModule.cs"
                float* csharp2cuda_temp_200 = &((output)->scalar_value);
#line 627 "VectorModule.cs"
                int csharp2cuda_temp_201 = (first)->count;
                (*(csharp2cuda_temp_200) = ((float)(csharp2cuda_temp_201)));
            }
#line 628 "VectorModule.cs"
            break;
#line 629 "VectorModule.cs"
        case 21:
#line 630 "VectorModule.cs"
            if (((thread) == (0)))
#line 631 "VectorModule.cs"
            {
#line 632 "VectorModule.cs"
                int count = 0;
#line 633 "VectorModule.cs"
#line 633 "VectorModule.cs"
                float csharp2cuda_temp_202 = (third)->scalar_value;
#line 633 "VectorModule.cs"
                int* csharp2cuda_temp_203 = &(count);
#line 633 "VectorModule.cs"
                bool csharp2cuda_temp_204 = mathblocks_nonnegative_integer(csharp2cuda_temp_202, csharp2cuda_temp_203);
#line 633 "VectorModule.cs"
                bool csharp2cuda_temp_205;
#line 633 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_204))))
                {
#line 633 "VectorModule.cs"
                    csharp2cuda_temp_205 = ((count) <= (0));
                }
                else
                {
#line 633 "VectorModule.cs"
                    csharp2cuda_temp_205 = true;
                }
#line 633 "VectorModule.cs"
                bool csharp2cuda_temp_206;
#line 633 "VectorModule.cs"
                if (!(csharp2cuda_temp_205))
                {
#line 633 "VectorModule.cs"
                    csharp2cuda_temp_206 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 633 "VectorModule.cs"
                    csharp2cuda_temp_206 = true;
                }
                if (csharp2cuda_temp_206)
                {
#line 634 "VectorModule.cs"
#line 634 "VectorModule.cs"
                    int* csharp2cuda_temp_207 = &((output)->valid);
                    (*(csharp2cuda_temp_207) = 0);
                }
                else
                {
#line 636 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 638 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 639 "VectorModule.cs"
            if ((output)->valid)
#line 640 "VectorModule.cs"
            {
#line 641 "VectorModule.cs"
                float start = (first)->scalar_value;
#line 642 "VectorModule.cs"
                float end = (second)->scalar_value;
#line 643 "VectorModule.cs"
                int csharp2cuda_temp_208 = (output)->count;
#line 643 "VectorModule.cs"
                float csharp2cuda_temp_209;
#line 643 "VectorModule.cs"
                if (((csharp2cuda_temp_208) == (1)))
                {
#line 643 "VectorModule.cs"
                    csharp2cuda_temp_209 = 0.0f;
                }
                else
                {
#line 643 "VectorModule.cs"
                    int csharp2cuda_temp_210 = (output)->count;
#line 643 "VectorModule.cs"
                    csharp2cuda_temp_209 = __fdiv_rn(__fsub_rn(end, start), ((float)(csharp2cuda_i32_sub(csharp2cuda_temp_210, 1))));
                }
#line 643 "VectorModule.cs"
                float step = csharp2cuda_temp_209;
#line 644 "VectorModule.cs"
                {
#line 644 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
#line 644 "VectorModule.cs"
                        int csharp2cuda_temp_213 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_213))))
                            break;
#line 645 "VectorModule.cs"
                        {
#line 646 "VectorModule.cs"
#line 646 "VectorModule.cs"
                            float* csharp2cuda_temp_214 = &((result)[index]);
#line 646 "VectorModule.cs"
                            int csharp2cuda_temp_215 = (output)->count;
#line 646 "VectorModule.cs"
                            float csharp2cuda_temp_216;
#line 646 "VectorModule.cs"
                            if (((index) == (csharp2cuda_i32_sub(csharp2cuda_temp_215, 1))))
                            {
#line 646 "VectorModule.cs"
                                csharp2cuda_temp_216 = end;
                            }
                            else
                            {
#line 646 "VectorModule.cs"
                                csharp2cuda_temp_216 = __fadd_rn(start, __fmul_rn(step, ((float)(index))));
                            }
                            (*(csharp2cuda_temp_214) = csharp2cuda_temp_216);
#line 647 "VectorModule.cs"
#line 647 "VectorModule.cs"
                            float csharp2cuda_temp_217 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_217))))
                            {
#line 647 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 644 "VectorModule.cs"
                        int* csharp2cuda_temp_211 = &(index);
#line 644 "VectorModule.cs"
                        int csharp2cuda_temp_212 = *(csharp2cuda_temp_211);
                        (*(csharp2cuda_temp_211) = csharp2cuda_i32_add(csharp2cuda_temp_212, threads));
                    }
                }
            }
#line 650 "VectorModule.cs"
            break;
#line 651 "VectorModule.cs"
        case 22:
        case 25:
#line 653 "VectorModule.cs"
            if (((thread) == (0)))
#line 654 "VectorModule.cs"
            {
#line 655 "VectorModule.cs"
#line 655 "VectorModule.cs"
                int csharp2cuda_temp_218 = (first)->count;
                if (((csharp2cuda_temp_218) <= (0)))
#line 656 "VectorModule.cs"
                {
#line 657 "VectorModule.cs"
#line 657 "VectorModule.cs"
                    int* csharp2cuda_temp_219 = &((output)->valid);
                    (*(csharp2cuda_temp_219) = 0);
#line 658 "VectorModule.cs"
                    break;
                }
#line 660 "VectorModule.cs"
                float selected = (a)[0];
#line 661 "VectorModule.cs"
                {
#line 661 "VectorModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 661 "VectorModule.cs"
                        int csharp2cuda_temp_221 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_221))))
                            break;
#line 662 "VectorModule.cs"
#line 662 "VectorModule.cs"
                        float* csharp2cuda_temp_222 = &(selected);
#line 662 "VectorModule.cs"
                        float csharp2cuda_temp_223;
#line 662 "VectorModule.cs"
                        if (((opcode) == (22)))
                        {
#line 663 "VectorModule.cs"
                            float csharp2cuda_temp_224 = (a)[index];
#line 662 "VectorModule.cs"
                            csharp2cuda_temp_223 = mathblocks_maximum(selected, csharp2cuda_temp_224);
                        }
                        else
                        {
#line 664 "VectorModule.cs"
                            float csharp2cuda_temp_225 = (a)[index];
#line 662 "VectorModule.cs"
                            csharp2cuda_temp_223 = mathblocks_minimum(selected, csharp2cuda_temp_225);
                        }
                        (*(csharp2cuda_temp_222) = csharp2cuda_temp_223);
#line 661 "VectorModule.cs"
                        int* csharp2cuda_temp_220 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_220));
                    }
                }
#line 665 "VectorModule.cs"
#line 665 "VectorModule.cs"
                float* csharp2cuda_temp_226 = &((output)->scalar_value);
                (*(csharp2cuda_temp_226) = selected);
            }
#line 667 "VectorModule.cs"
            break;
#line 668 "VectorModule.cs"
        case 23:
        case 48:
#line 670 "VectorModule.cs"
            if (((thread) == (0)))
#line 671 "VectorModule.cs"
            {
#line 672 "VectorModule.cs"
                int csharp2cuda_temp_227 = (first)->count;
#line 672 "VectorModule.cs"
                float sum = mathblocks_compensated_sum(a, csharp2cuda_temp_227);
#line 673 "VectorModule.cs"
#line 673 "VectorModule.cs"
                float* csharp2cuda_temp_228 = &((output)->scalar_value);
#line 673 "VectorModule.cs"
                float csharp2cuda_temp_229;
#line 673 "VectorModule.cs"
                if (((opcode) == (23)))
                {
#line 673 "VectorModule.cs"
                    int csharp2cuda_temp_230 = (first)->count;
#line 673 "VectorModule.cs"
                    csharp2cuda_temp_229 = __fdiv_rn(sum, ((float)(csharp2cuda_temp_230)));
                }
                else
                {
#line 673 "VectorModule.cs"
                    csharp2cuda_temp_229 = sum;
                }
                (*(csharp2cuda_temp_228) = csharp2cuda_temp_229);
#line 674 "VectorModule.cs"
#line 674 "VectorModule.cs"
                float csharp2cuda_temp_231 = (output)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_231))))
                {
#line 674 "VectorModule.cs"
#line 674 "VectorModule.cs"
                    int* csharp2cuda_temp_232 = &((output)->valid);
                    (*(csharp2cuda_temp_232) = 0);
                }
            }
#line 676 "VectorModule.cs"
            break;
#line 677 "VectorModule.cs"
        case 24:
        case 35:
#line 679 "VectorModule.cs"
            if (((thread) == (0)))
#line 680 "VectorModule.cs"
            {
#line 681 "VectorModule.cs"
                float csharp2cuda_temp_233;
#line 681 "VectorModule.cs"
                if (((opcode) == (24)))
                {
#line 681 "VectorModule.cs"
                    csharp2cuda_temp_233 = 0.5f;
                }
                else
                {
#line 681 "VectorModule.cs"
                    csharp2cuda_temp_233 = (second)->scalar_value;
                }
#line 681 "VectorModule.cs"
                float probability = csharp2cuda_temp_233;
#line 682 "VectorModule.cs"
#line 682 "VectorModule.cs"
                int csharp2cuda_temp_234 = (first)->count;
#line 682 "VectorModule.cs"
                bool csharp2cuda_temp_235;
#line 682 "VectorModule.cs"
                if (!(((csharp2cuda_temp_234) <= (0))))
                {
#line 682 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_236 = (output)->scratch_pointer;
#line 682 "VectorModule.cs"
                    csharp2cuda_temp_235 = ((csharp2cuda_temp_236) == (((unsigned long long)(0))));
                }
                else
                {
#line 682 "VectorModule.cs"
                    csharp2cuda_temp_235 = true;
                }
#line 682 "VectorModule.cs"
                bool csharp2cuda_temp_237;
#line 682 "VectorModule.cs"
                if (!(csharp2cuda_temp_235))
                {
#line 682 "VectorModule.cs"
                    csharp2cuda_temp_237 = ((probability) < (0.0f));
                }
                else
                {
#line 682 "VectorModule.cs"
                    csharp2cuda_temp_237 = true;
                }
#line 682 "VectorModule.cs"
                bool csharp2cuda_temp_238;
#line 682 "VectorModule.cs"
                if (!(csharp2cuda_temp_237))
                {
#line 682 "VectorModule.cs"
                    csharp2cuda_temp_238 = ((probability) > (1.0f));
                }
                else
                {
#line 682 "VectorModule.cs"
                    csharp2cuda_temp_238 = true;
                }
                if (csharp2cuda_temp_238)
                {
#line 684 "VectorModule.cs"
#line 684 "VectorModule.cs"
                    int* csharp2cuda_temp_239 = &((output)->valid);
                    (*(csharp2cuda_temp_239) = 0);
                }
                else
#line 686 "VectorModule.cs"
                {
#line 687 "VectorModule.cs"
#line 687 "VectorModule.cs"
                    float* csharp2cuda_temp_240 = &((output)->scalar_value);
#line 687 "VectorModule.cs"
                    float csharp2cuda_temp_241 = mathblocks_quantile(first, output, probability);
                    (*(csharp2cuda_temp_240) = csharp2cuda_temp_241);
#line 688 "VectorModule.cs"
#line 688 "VectorModule.cs"
                    float csharp2cuda_temp_242 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_242))))
                    {
#line 688 "VectorModule.cs"
#line 688 "VectorModule.cs"
                        int* csharp2cuda_temp_243 = &((output)->valid);
                        (*(csharp2cuda_temp_243) = 0);
                    }
                }
            }
#line 691 "VectorModule.cs"
            break;
#line 692 "VectorModule.cs"
        case 28:
        case 29:
#line 694 "VectorModule.cs"
            if (((thread) == (0)))
#line 695 "VectorModule.cs"
            {
#line 696 "VectorModule.cs"
#line 696 "VectorModule.cs"
                int csharp2cuda_temp_244 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_244);
#line 697 "VectorModule.cs"
#line 697 "VectorModule.cs"
                float* csharp2cuda_temp_245 = &((output)->scalar_value);
#line 697 "VectorModule.cs"
                float csharp2cuda_temp_246;
#line 697 "VectorModule.cs"
                if (((opcode) == (28)))
                {
#line 698 "VectorModule.cs"
                    int csharp2cuda_temp_247 = (first)->count;
#line 697 "VectorModule.cs"
                    csharp2cuda_temp_246 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_247);
                }
                else
                {
#line 699 "VectorModule.cs"
                    int csharp2cuda_temp_248 = (first)->count;
#line 699 "VectorModule.cs"
                    float csharp2cuda_temp_249 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_248);
#line 697 "VectorModule.cs"
                    csharp2cuda_temp_246 = mathblocks_square_root(csharp2cuda_temp_249);
                }
                (*(csharp2cuda_temp_245) = csharp2cuda_temp_246);
#line 700 "VectorModule.cs"
#line 700 "VectorModule.cs"
                float csharp2cuda_temp_250 = (output)->scalar_value;
#line 700 "VectorModule.cs"
                bool csharp2cuda_temp_251;
#line 700 "VectorModule.cs"
                if (!((!(isfinite(csharp2cuda_temp_250)))))
                {
#line 700 "VectorModule.cs"
                    float csharp2cuda_temp_252 = (output)->scalar_value;
#line 700 "VectorModule.cs"
                    csharp2cuda_temp_251 = ((csharp2cuda_temp_252) == (0.0f));
                }
                else
                {
#line 700 "VectorModule.cs"
                    csharp2cuda_temp_251 = true;
                }
                if (csharp2cuda_temp_251)
                {
#line 700 "VectorModule.cs"
#line 700 "VectorModule.cs"
                    int* csharp2cuda_temp_253 = &((output)->valid);
                    (*(csharp2cuda_temp_253) = 0);
                }
            }
#line 702 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 703 "VectorModule.cs"
            {
#line 703 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 703 "VectorModule.cs"
                    bool csharp2cuda_temp_256 = (output)->valid;
#line 703 "VectorModule.cs"
                    bool csharp2cuda_temp_257;
#line 703 "VectorModule.cs"
                    if (csharp2cuda_temp_256)
                    {
#line 703 "VectorModule.cs"
                        int csharp2cuda_temp_258 = (first)->count;
#line 703 "VectorModule.cs"
                        csharp2cuda_temp_257 = ((index) < (csharp2cuda_temp_258));
                    }
                    else
                    {
#line 703 "VectorModule.cs"
                        csharp2cuda_temp_257 = false;
                    }
                    if (!(csharp2cuda_temp_257))
                        break;
#line 704 "VectorModule.cs"
                    {
#line 705 "VectorModule.cs"
#line 705 "VectorModule.cs"
                        float* csharp2cuda_temp_259 = &((result)[index]);
#line 705 "VectorModule.cs"
                        float csharp2cuda_temp_260 = (a)[index];
#line 705 "VectorModule.cs"
                        float csharp2cuda_temp_261 = (output)->scalar_value;
#line 705 "VectorModule.cs"
                        float csharp2cuda_temp_262 = __fdiv_rn(1.0f, csharp2cuda_temp_261);
                        (*(csharp2cuda_temp_259) = __fmul_rn(csharp2cuda_temp_260, csharp2cuda_temp_262));
#line 706 "VectorModule.cs"
#line 706 "VectorModule.cs"
                        float csharp2cuda_temp_263 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_263))))
                        {
#line 706 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 703 "VectorModule.cs"
                    int* csharp2cuda_temp_254 = &(index);
#line 703 "VectorModule.cs"
                    int csharp2cuda_temp_255 = *(csharp2cuda_temp_254);
                    (*(csharp2cuda_temp_254) = csharp2cuda_i32_add(csharp2cuda_temp_255, threads));
                }
            }
#line 708 "VectorModule.cs"
            break;
#line 709 "VectorModule.cs"
        case 30:
#line 710 "VectorModule.cs"
            if (((thread) == (0)))
#line 711 "VectorModule.cs"
            {
#line 712 "VectorModule.cs"
                mathblocks_set_vector_shape(output, 2);
#line 713 "VectorModule.cs"
                if ((output)->valid)
#line 714 "VectorModule.cs"
                {
#line 715 "VectorModule.cs"
#line 715 "VectorModule.cs"
                    float* csharp2cuda_temp_264 = &((result)[0]);
#line 715 "VectorModule.cs"
                    float csharp2cuda_temp_265 = (first)->scalar_value;
                    (*(csharp2cuda_temp_264) = csharp2cuda_temp_265);
#line 716 "VectorModule.cs"
#line 716 "VectorModule.cs"
                    float* csharp2cuda_temp_266 = &((result)[1]);
#line 716 "VectorModule.cs"
                    float csharp2cuda_temp_267 = (second)->scalar_value;
                    (*(csharp2cuda_temp_266) = csharp2cuda_temp_267);
                }
            }
#line 719 "VectorModule.cs"
            break;
#line 720 "VectorModule.cs"
        case 31:
        case 41:
        case 45:
#line 723 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 723 "VectorModule.cs"
#line 723 "VectorModule.cs"
                int csharp2cuda_temp_268 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_268);
            }
#line 724 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 725 "VectorModule.cs"
            {
#line 725 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 725 "VectorModule.cs"
                    bool csharp2cuda_temp_271 = (output)->valid;
#line 725 "VectorModule.cs"
                    bool csharp2cuda_temp_272;
#line 725 "VectorModule.cs"
                    if (csharp2cuda_temp_271)
                    {
#line 725 "VectorModule.cs"
                        int csharp2cuda_temp_273 = (first)->count;
#line 725 "VectorModule.cs"
                        csharp2cuda_temp_272 = ((index) < (csharp2cuda_temp_273));
                    }
                    else
                    {
#line 725 "VectorModule.cs"
                        csharp2cuda_temp_272 = false;
                    }
                    if (!(csharp2cuda_temp_272))
                        break;
#line 726 "VectorModule.cs"
                    {
#line 727 "VectorModule.cs"
                        float csharp2cuda_temp_274;
#line 727 "VectorModule.cs"
                        if (((opcode) == (31)))
                        {
#line 727 "VectorModule.cs"
                            float csharp2cuda_temp_275 = (a)[index];
#line 727 "VectorModule.cs"
                            csharp2cuda_temp_274 = mathblocks_maximum(csharp2cuda_temp_275, 0.0f);
                        }
                        else
                        {
#line 728 "VectorModule.cs"
                            float csharp2cuda_temp_276;
#line 728 "VectorModule.cs"
                            if (((opcode) == (41)))
                            {
#line 728 "VectorModule.cs"
                                float csharp2cuda_temp_277 = (a)[index];
#line 728 "VectorModule.cs"
                                float csharp2cuda_temp_278 = (a)[index];
#line 728 "VectorModule.cs"
                                csharp2cuda_temp_276 = ((float)(csharp2cuda_i32_sub(((((csharp2cuda_temp_277) > (0.0f))) ? 1 : 0), ((((csharp2cuda_temp_278) < (0.0f))) ? 1 : 0))));
                            }
                            else
                            {
#line 729 "VectorModule.cs"
                                float csharp2cuda_temp_279 = (a)[index];
#line 729 "VectorModule.cs"
                                float csharp2cuda_temp_280 = (a)[index];
#line 728 "VectorModule.cs"
                                csharp2cuda_temp_276 = __fmul_rn(csharp2cuda_temp_279, csharp2cuda_temp_280);
                            }
#line 727 "VectorModule.cs"
                            csharp2cuda_temp_274 = csharp2cuda_temp_276;
                        }
#line 727 "VectorModule.cs"
                        float value = csharp2cuda_temp_274;
#line 730 "VectorModule.cs"
#line 730 "VectorModule.cs"
                        float* csharp2cuda_temp_281 = &((result)[index]);
                        (*(csharp2cuda_temp_281) = value);
#line 731 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 731 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 725 "VectorModule.cs"
                    int* csharp2cuda_temp_269 = &(index);
#line 725 "VectorModule.cs"
                    int csharp2cuda_temp_270 = *(csharp2cuda_temp_269);
                    (*(csharp2cuda_temp_269) = csharp2cuda_i32_add(csharp2cuda_temp_270, threads));
                }
            }
#line 733 "VectorModule.cs"
            break;
#line 734 "VectorModule.cs"
        case 32:
#line 735 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 735 "VectorModule.cs"
#line 735 "VectorModule.cs"
                int csharp2cuda_temp_282 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_282);
            }
#line 736 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 737 "VectorModule.cs"
            {
#line 737 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 737 "VectorModule.cs"
                    bool csharp2cuda_temp_285 = (output)->valid;
#line 737 "VectorModule.cs"
                    bool csharp2cuda_temp_286;
#line 737 "VectorModule.cs"
                    if (csharp2cuda_temp_285)
                    {
#line 737 "VectorModule.cs"
                        int csharp2cuda_temp_287 = (first)->count;
#line 737 "VectorModule.cs"
                        csharp2cuda_temp_286 = ((index) < (csharp2cuda_temp_287));
                    }
                    else
                    {
#line 737 "VectorModule.cs"
                        csharp2cuda_temp_286 = false;
                    }
                    if (!(csharp2cuda_temp_286))
                        break;
#line 738 "VectorModule.cs"
                    {
#line 739 "VectorModule.cs"
#line 739 "VectorModule.cs"
                        float* csharp2cuda_temp_288 = &((result)[index]);
#line 739 "VectorModule.cs"
                        float csharp2cuda_temp_289 = (a)[index];
#line 739 "VectorModule.cs"
                        float csharp2cuda_temp_290 = (second)->scalar_value;
                        (*(csharp2cuda_temp_288) = mathblocks_power(csharp2cuda_temp_289, csharp2cuda_temp_290));
#line 740 "VectorModule.cs"
#line 740 "VectorModule.cs"
                        float csharp2cuda_temp_291 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_291))))
                        {
#line 740 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 737 "VectorModule.cs"
                    int* csharp2cuda_temp_283 = &(index);
#line 737 "VectorModule.cs"
                    int csharp2cuda_temp_284 = *(csharp2cuda_temp_283);
                    (*(csharp2cuda_temp_283) = csharp2cuda_i32_add(csharp2cuda_temp_284, threads));
                }
            }
#line 742 "VectorModule.cs"
            break;
#line 743 "VectorModule.cs"
        case 33:
#line 744 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 744 "VectorModule.cs"
#line 744 "VectorModule.cs"
                int csharp2cuda_temp_292 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_292, 1));
            }
#line 745 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 746 "VectorModule.cs"
#line 746 "VectorModule.cs"
            bool csharp2cuda_temp_293;
#line 746 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 746 "VectorModule.cs"
                csharp2cuda_temp_293 = (output)->valid;
            }
            else
            {
#line 746 "VectorModule.cs"
                csharp2cuda_temp_293 = false;
            }
            if (csharp2cuda_temp_293)
            {
#line 746 "VectorModule.cs"
#line 746 "VectorModule.cs"
                float* csharp2cuda_temp_294 = &((result)[0]);
#line 746 "VectorModule.cs"
                float csharp2cuda_temp_295 = (second)->scalar_value;
                (*(csharp2cuda_temp_294) = csharp2cuda_temp_295);
            }
#line 747 "VectorModule.cs"
            {
#line 747 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 747 "VectorModule.cs"
                    bool csharp2cuda_temp_298 = (output)->valid;
#line 747 "VectorModule.cs"
                    bool csharp2cuda_temp_299;
#line 747 "VectorModule.cs"
                    if (csharp2cuda_temp_298)
                    {
#line 747 "VectorModule.cs"
                        int csharp2cuda_temp_300 = (first)->count;
#line 747 "VectorModule.cs"
                        csharp2cuda_temp_299 = ((index) < (csharp2cuda_temp_300));
                    }
                    else
                    {
#line 747 "VectorModule.cs"
                        csharp2cuda_temp_299 = false;
                    }
                    if (!(csharp2cuda_temp_299))
                        break;
#line 748 "VectorModule.cs"
#line 748 "VectorModule.cs"
                    float* csharp2cuda_temp_301 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 748 "VectorModule.cs"
                    float csharp2cuda_temp_302 = (a)[index];
                    (*(csharp2cuda_temp_301) = csharp2cuda_temp_302);
#line 747 "VectorModule.cs"
                    int* csharp2cuda_temp_296 = &(index);
#line 747 "VectorModule.cs"
                    int csharp2cuda_temp_297 = *(csharp2cuda_temp_296);
                    (*(csharp2cuda_temp_296) = csharp2cuda_i32_add(csharp2cuda_temp_297, threads));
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
                        int csharp2cuda_temp_304 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_304))))
                            break;
#line 754 "VectorModule.cs"
#line 754 "VectorModule.cs"
                        float* csharp2cuda_temp_305 = &(product);
#line 754 "VectorModule.cs"
                        float csharp2cuda_temp_306 = *(csharp2cuda_temp_305);
#line 754 "VectorModule.cs"
                        float csharp2cuda_temp_307 = (a)[index];
                        (*(csharp2cuda_temp_305) = __fmul_rn(csharp2cuda_temp_306, csharp2cuda_temp_307));
#line 754 "VectorModule.cs"
                        int* csharp2cuda_temp_303 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_303));
                    }
                }
#line 755 "VectorModule.cs"
#line 755 "VectorModule.cs"
                float* csharp2cuda_temp_308 = &((output)->scalar_value);
                (*(csharp2cuda_temp_308) = product);
#line 756 "VectorModule.cs"
                if ((!(isfinite(product))))
                {
#line 756 "VectorModule.cs"
#line 756 "VectorModule.cs"
                    int* csharp2cuda_temp_309 = &((output)->valid);
                    (*(csharp2cuda_temp_309) = 0);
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
                int csharp2cuda_temp_310 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_310);
            }
#line 761 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 762 "VectorModule.cs"
            {
#line 762 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 762 "VectorModule.cs"
                    bool csharp2cuda_temp_313 = (output)->valid;
#line 762 "VectorModule.cs"
                    bool csharp2cuda_temp_314;
#line 762 "VectorModule.cs"
                    if (csharp2cuda_temp_313)
                    {
#line 762 "VectorModule.cs"
                        int csharp2cuda_temp_315 = (first)->count;
#line 762 "VectorModule.cs"
                        csharp2cuda_temp_314 = ((index) < (csharp2cuda_temp_315));
                    }
                    else
                    {
#line 762 "VectorModule.cs"
                        csharp2cuda_temp_314 = false;
                    }
                    if (!(csharp2cuda_temp_314))
                        break;
#line 763 "VectorModule.cs"
#line 763 "VectorModule.cs"
                    float* csharp2cuda_temp_316 = &((result)[index]);
#line 763 "VectorModule.cs"
                    int csharp2cuda_temp_317 = (first)->count;
#line 763 "VectorModule.cs"
                    float csharp2cuda_temp_318 = mathblocks_vector_rank_at(a, csharp2cuda_temp_317, index);
                    (*(csharp2cuda_temp_316) = csharp2cuda_temp_318);
#line 762 "VectorModule.cs"
                    int* csharp2cuda_temp_311 = &(index);
#line 762 "VectorModule.cs"
                    int csharp2cuda_temp_312 = *(csharp2cuda_temp_311);
                    (*(csharp2cuda_temp_311) = csharp2cuda_i32_add(csharp2cuda_temp_312, threads));
                }
            }
#line 764 "VectorModule.cs"
            break;
#line 765 "VectorModule.cs"
        case 37:
#line 766 "VectorModule.cs"
            if (((thread) == (0)))
#line 767 "VectorModule.cs"
            {
#line 768 "VectorModule.cs"
                int count = 0;
#line 769 "VectorModule.cs"
#line 769 "VectorModule.cs"
                float csharp2cuda_temp_319 = (second)->scalar_value;
#line 769 "VectorModule.cs"
                int* csharp2cuda_temp_320 = &(count);
#line 769 "VectorModule.cs"
                bool csharp2cuda_temp_321 = mathblocks_nonnegative_integer(csharp2cuda_temp_319, csharp2cuda_temp_320);
#line 769 "VectorModule.cs"
                bool csharp2cuda_temp_322;
#line 769 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_321))))
                {
#line 769 "VectorModule.cs"
                    csharp2cuda_temp_322 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 769 "VectorModule.cs"
                    csharp2cuda_temp_322 = true;
                }
                if (csharp2cuda_temp_322)
                {
#line 770 "VectorModule.cs"
#line 770 "VectorModule.cs"
                    int* csharp2cuda_temp_323 = &((output)->valid);
                    (*(csharp2cuda_temp_323) = 0);
                }
                else
                {
#line 772 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 774 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 775 "VectorModule.cs"
            {
#line 775 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 775 "VectorModule.cs"
                    bool csharp2cuda_temp_326 = (output)->valid;
#line 775 "VectorModule.cs"
                    bool csharp2cuda_temp_327;
#line 775 "VectorModule.cs"
                    if (csharp2cuda_temp_326)
                    {
#line 775 "VectorModule.cs"
                        int csharp2cuda_temp_328 = (output)->count;
#line 775 "VectorModule.cs"
                        csharp2cuda_temp_327 = ((index) < (csharp2cuda_temp_328));
                    }
                    else
                    {
#line 775 "VectorModule.cs"
                        csharp2cuda_temp_327 = false;
                    }
                    if (!(csharp2cuda_temp_327))
                        break;
#line 776 "VectorModule.cs"
#line 776 "VectorModule.cs"
                    float* csharp2cuda_temp_329 = &((result)[index]);
#line 776 "VectorModule.cs"
                    float csharp2cuda_temp_330 = (first)->scalar_value;
                    (*(csharp2cuda_temp_329) = csharp2cuda_temp_330);
#line 775 "VectorModule.cs"
                    int* csharp2cuda_temp_324 = &(index);
#line 775 "VectorModule.cs"
                    int csharp2cuda_temp_325 = *(csharp2cuda_temp_324);
                    (*(csharp2cuda_temp_324) = csharp2cuda_i32_add(csharp2cuda_temp_325, threads));
                }
            }
#line 777 "VectorModule.cs"
            break;
#line 778 "VectorModule.cs"
        case 38:
#line 779 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 779 "VectorModule.cs"
#line 779 "VectorModule.cs"
                int csharp2cuda_temp_331 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_331);
            }
#line 780 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 781 "VectorModule.cs"
            {
#line 781 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 781 "VectorModule.cs"
                    bool csharp2cuda_temp_334 = (output)->valid;
#line 781 "VectorModule.cs"
                    bool csharp2cuda_temp_335;
#line 781 "VectorModule.cs"
                    if (csharp2cuda_temp_334)
                    {
#line 781 "VectorModule.cs"
                        int csharp2cuda_temp_336 = (first)->count;
#line 781 "VectorModule.cs"
                        csharp2cuda_temp_335 = ((index) < (csharp2cuda_temp_336));
                    }
                    else
                    {
#line 781 "VectorModule.cs"
                        csharp2cuda_temp_335 = false;
                    }
                    if (!(csharp2cuda_temp_335))
                        break;
#line 782 "VectorModule.cs"
#line 782 "VectorModule.cs"
                    float* csharp2cuda_temp_337 = &((result)[index]);
#line 782 "VectorModule.cs"
                    int csharp2cuda_temp_338 = (first)->count;
#line 782 "VectorModule.cs"
                    float csharp2cuda_temp_339 = (a)[csharp2cuda_i32_sub(csharp2cuda_i32_sub(csharp2cuda_temp_338, index), 1)];
                    (*(csharp2cuda_temp_337) = csharp2cuda_temp_339);
#line 781 "VectorModule.cs"
                    int* csharp2cuda_temp_332 = &(index);
#line 781 "VectorModule.cs"
                    int csharp2cuda_temp_333 = *(csharp2cuda_temp_332);
                    (*(csharp2cuda_temp_332) = csharp2cuda_i32_add(csharp2cuda_temp_333, threads));
                }
            }
#line 783 "VectorModule.cs"
            break;
#line 784 "VectorModule.cs"
        case 39:
#line 785 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 785 "VectorModule.cs"
#line 785 "VectorModule.cs"
                int csharp2cuda_temp_340 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_340);
            }
#line 786 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 787 "VectorModule.cs"
            {
#line 787 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 787 "VectorModule.cs"
                    bool csharp2cuda_temp_343 = (output)->valid;
#line 787 "VectorModule.cs"
                    bool csharp2cuda_temp_344;
#line 787 "VectorModule.cs"
                    if (csharp2cuda_temp_343)
                    {
#line 787 "VectorModule.cs"
                        int csharp2cuda_temp_345 = (first)->count;
#line 787 "VectorModule.cs"
                        csharp2cuda_temp_344 = ((index) < (csharp2cuda_temp_345));
                    }
                    else
                    {
#line 787 "VectorModule.cs"
                        csharp2cuda_temp_344 = false;
                    }
                    if (!(csharp2cuda_temp_344))
                        break;
#line 788 "VectorModule.cs"
                    {
#line 789 "VectorModule.cs"
#line 789 "VectorModule.cs"
                        float* csharp2cuda_temp_346 = &((result)[index]);
#line 789 "VectorModule.cs"
                        float csharp2cuda_temp_347 = (a)[index];
#line 789 "VectorModule.cs"
                        float csharp2cuda_temp_348 = (second)->scalar_value;
                        (*(csharp2cuda_temp_346) = __fmul_rn(csharp2cuda_temp_347, csharp2cuda_temp_348));
#line 790 "VectorModule.cs"
#line 790 "VectorModule.cs"
                        float csharp2cuda_temp_349 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_349))))
                        {
#line 790 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 787 "VectorModule.cs"
                    int* csharp2cuda_temp_341 = &(index);
#line 787 "VectorModule.cs"
                    int csharp2cuda_temp_342 = *(csharp2cuda_temp_341);
                    (*(csharp2cuda_temp_341) = csharp2cuda_i32_add(csharp2cuda_temp_342, threads));
                }
            }
#line 792 "VectorModule.cs"
            break;
#line 793 "VectorModule.cs"
        case 40:
#line 794 "VectorModule.cs"
            if (((thread) == (0)))
#line 795 "VectorModule.cs"
            {
#line 796 "VectorModule.cs"
#line 796 "VectorModule.cs"
                int csharp2cuda_temp_350 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_350);
#line 797 "VectorModule.cs"
#line 797 "VectorModule.cs"
                int csharp2cuda_temp_351 = (first)->count;
#line 797 "VectorModule.cs"
                int csharp2cuda_temp_352 = (second)->count;
#line 797 "VectorModule.cs"
                bool csharp2cuda_temp_353;
#line 797 "VectorModule.cs"
                if (!(((csharp2cuda_temp_351) != (csharp2cuda_temp_352))))
                {
#line 797 "VectorModule.cs"
                    int csharp2cuda_temp_354 = (first)->count;
#line 797 "VectorModule.cs"
                    int csharp2cuda_temp_355 = (third)->count;
#line 797 "VectorModule.cs"
                    csharp2cuda_temp_353 = ((csharp2cuda_temp_354) != (csharp2cuda_temp_355));
                }
                else
                {
#line 797 "VectorModule.cs"
                    csharp2cuda_temp_353 = true;
                }
                if (csharp2cuda_temp_353)
                {
#line 797 "VectorModule.cs"
#line 797 "VectorModule.cs"
                    int* csharp2cuda_temp_356 = &((output)->valid);
                    (*(csharp2cuda_temp_356) = 0);
                }
            }
#line 799 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 800 "VectorModule.cs"
            {
#line 800 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 800 "VectorModule.cs"
                    bool csharp2cuda_temp_359 = (output)->valid;
#line 800 "VectorModule.cs"
                    bool csharp2cuda_temp_360;
#line 800 "VectorModule.cs"
                    if (csharp2cuda_temp_359)
                    {
#line 800 "VectorModule.cs"
                        int csharp2cuda_temp_361 = (first)->count;
#line 800 "VectorModule.cs"
                        csharp2cuda_temp_360 = ((index) < (csharp2cuda_temp_361));
                    }
                    else
                    {
#line 800 "VectorModule.cs"
                        csharp2cuda_temp_360 = false;
                    }
                    if (!(csharp2cuda_temp_360))
                        break;
#line 801 "VectorModule.cs"
                    {
#line 803 "VectorModule.cs"
#line 803 "VectorModule.cs"
                        float csharp2cuda_temp_362 = (b)[index];
#line 803 "VectorModule.cs"
                        bool csharp2cuda_temp_363;
#line 803 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_362)))))
                        {
#line 803 "VectorModule.cs"
                            float csharp2cuda_temp_364 = (c)[index];
#line 803 "VectorModule.cs"
                            csharp2cuda_temp_363 = (!(isfinite(csharp2cuda_temp_364)));
                        }
                        else
                        {
#line 803 "VectorModule.cs"
                            csharp2cuda_temp_363 = true;
                        }
                        if (csharp2cuda_temp_363)
                        {
#line 803 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 804 "VectorModule.cs"
#line 804 "VectorModule.cs"
                        float* csharp2cuda_temp_365 = &((result)[index]);
#line 804 "VectorModule.cs"
                        bool csharp2cuda_temp_366 = (boolean_a)[index];
#line 804 "VectorModule.cs"
                        float csharp2cuda_temp_367;
#line 804 "VectorModule.cs"
                        if (csharp2cuda_temp_366)
                        {
#line 804 "VectorModule.cs"
                            csharp2cuda_temp_367 = (b)[index];
                        }
                        else
                        {
#line 804 "VectorModule.cs"
                            csharp2cuda_temp_367 = (c)[index];
                        }
                        (*(csharp2cuda_temp_365) = csharp2cuda_temp_367);
                    }
#line 800 "VectorModule.cs"
                    int* csharp2cuda_temp_357 = &(index);
#line 800 "VectorModule.cs"
                    int csharp2cuda_temp_358 = *(csharp2cuda_temp_357);
                    (*(csharp2cuda_temp_357) = csharp2cuda_i32_add(csharp2cuda_temp_358, threads));
                }
            }
#line 806 "VectorModule.cs"
            break;
#line 807 "VectorModule.cs"
        case 42:
#line 808 "VectorModule.cs"
            if (((thread) == (0)))
#line 809 "VectorModule.cs"
            {
#line 810 "VectorModule.cs"
                int start = 0;
#line 811 "VectorModule.cs"
                int length = 0;
#line 812 "VectorModule.cs"
#line 812 "VectorModule.cs"
                float csharp2cuda_temp_368 = (second)->scalar_value;
#line 812 "VectorModule.cs"
                int* csharp2cuda_temp_369 = &(start);
#line 812 "VectorModule.cs"
                bool csharp2cuda_temp_370 = mathblocks_nonnegative_integer(csharp2cuda_temp_368, csharp2cuda_temp_369);
#line 812 "VectorModule.cs"
                bool csharp2cuda_temp_371;
#line 812 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_370))))
                {
#line 813 "VectorModule.cs"
                    float csharp2cuda_temp_372 = (third)->scalar_value;
#line 813 "VectorModule.cs"
                    int* csharp2cuda_temp_373 = &(length);
#line 813 "VectorModule.cs"
                    bool csharp2cuda_temp_374 = mathblocks_nonnegative_integer(csharp2cuda_temp_372, csharp2cuda_temp_373);
#line 812 "VectorModule.cs"
                    csharp2cuda_temp_371 = (!(csharp2cuda_temp_374));
                }
                else
                {
#line 812 "VectorModule.cs"
                    csharp2cuda_temp_371 = true;
                }
#line 812 "VectorModule.cs"
                bool csharp2cuda_temp_375;
#line 812 "VectorModule.cs"
                if (!(csharp2cuda_temp_371))
                {
#line 814 "VectorModule.cs"
                    int csharp2cuda_temp_376 = (first)->count;
#line 812 "VectorModule.cs"
                    csharp2cuda_temp_375 = ((start) > (csharp2cuda_temp_376));
                }
                else
                {
#line 812 "VectorModule.cs"
                    csharp2cuda_temp_375 = true;
                }
#line 812 "VectorModule.cs"
                bool csharp2cuda_temp_377;
#line 812 "VectorModule.cs"
                if (!(csharp2cuda_temp_375))
                {
#line 814 "VectorModule.cs"
                    int csharp2cuda_temp_378 = (first)->count;
#line 812 "VectorModule.cs"
                    csharp2cuda_temp_377 = ((length) > (csharp2cuda_i32_sub(csharp2cuda_temp_378, start)));
                }
                else
                {
#line 812 "VectorModule.cs"
                    csharp2cuda_temp_377 = true;
                }
                if (csharp2cuda_temp_377)
                {
#line 815 "VectorModule.cs"
#line 815 "VectorModule.cs"
                    int* csharp2cuda_temp_379 = &((output)->valid);
                    (*(csharp2cuda_temp_379) = 0);
                }
                else
                {
#line 817 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, length);
                }
            }
#line 819 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 820 "VectorModule.cs"
            if ((output)->valid)
#line 821 "VectorModule.cs"
            {
#line 822 "VectorModule.cs"
                float csharp2cuda_temp_380 = (second)->scalar_value;
#line 822 "VectorModule.cs"
                int start = csharp2cuda_f64_to_i32(csharp2cuda_temp_380);
#line 823 "VectorModule.cs"
                {
#line 823 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
#line 823 "VectorModule.cs"
                        int csharp2cuda_temp_383 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_383))))
                            break;
#line 824 "VectorModule.cs"
#line 824 "VectorModule.cs"
                        float* csharp2cuda_temp_384 = &((result)[index]);
#line 824 "VectorModule.cs"
                        float csharp2cuda_temp_385 = (a)[csharp2cuda_i32_add(start, index)];
                        (*(csharp2cuda_temp_384) = csharp2cuda_temp_385);
#line 823 "VectorModule.cs"
                        int* csharp2cuda_temp_381 = &(index);
#line 823 "VectorModule.cs"
                        int csharp2cuda_temp_382 = *(csharp2cuda_temp_381);
                        (*(csharp2cuda_temp_381) = csharp2cuda_i32_add(csharp2cuda_temp_382, threads));
                    }
                }
            }
#line 826 "VectorModule.cs"
            break;
#line 827 "VectorModule.cs"
        case 43:
#line 828 "VectorModule.cs"
            if (((thread) == (0)))
#line 829 "VectorModule.cs"
            {
#line 830 "VectorModule.cs"
#line 830 "VectorModule.cs"
                int csharp2cuda_temp_386 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_386);
#line 831 "VectorModule.cs"
                if ((output)->valid)
                {
#line 831 "VectorModule.cs"
                    mathblocks_copy_and_sort(first, output);
                }
            }
#line 833 "VectorModule.cs"
            break;
#line 834 "VectorModule.cs"
        case 46:
#line 835 "VectorModule.cs"
            if (((thread) == (0)))
#line 836 "VectorModule.cs"
            {
#line 837 "VectorModule.cs"
#line 837 "VectorModule.cs"
                int csharp2cuda_temp_387 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_387);
#line 838 "VectorModule.cs"
#line 838 "VectorModule.cs"
                bool csharp2cuda_temp_388 = (output)->valid;
#line 838 "VectorModule.cs"
                bool csharp2cuda_temp_389;
#line 838 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_388))))
                {
#line 838 "VectorModule.cs"
                    int csharp2cuda_temp_390 = (first)->count;
#line 838 "VectorModule.cs"
                    csharp2cuda_temp_389 = ((csharp2cuda_temp_390) <= (0));
                }
                else
                {
#line 838 "VectorModule.cs"
                    csharp2cuda_temp_389 = true;
                }
                if (csharp2cuda_temp_389)
#line 839 "VectorModule.cs"
                {
#line 840 "VectorModule.cs"
#line 840 "VectorModule.cs"
                    int* csharp2cuda_temp_391 = &((output)->valid);
                    (*(csharp2cuda_temp_391) = 0);
#line 841 "VectorModule.cs"
                    break;
                }
#line 843 "VectorModule.cs"
                float mean = 0.0f;
#line 844 "VectorModule.cs"
                float deviation = 0.0f;
#line 845 "VectorModule.cs"
#line 845 "VectorModule.cs"
                int csharp2cuda_temp_392 = (first)->count;
#line 845 "VectorModule.cs"
                float* csharp2cuda_temp_393 = &(mean);
#line 845 "VectorModule.cs"
                float* csharp2cuda_temp_394 = &(deviation);
                mathblocks_vector_standardize_moments(a, csharp2cuda_temp_392, csharp2cuda_temp_393, csharp2cuda_temp_394);
#line 846 "VectorModule.cs"
                {
#line 846 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 846 "VectorModule.cs"
                        int csharp2cuda_temp_396 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_396))))
                            break;
#line 847 "VectorModule.cs"
                        {
#line 848 "VectorModule.cs"
#line 848 "VectorModule.cs"
                            float* csharp2cuda_temp_397 = &((result)[index]);
#line 848 "VectorModule.cs"
                            float csharp2cuda_temp_398 = (a)[index];
#line 848 "VectorModule.cs"
                            float csharp2cuda_temp_399 = __fdiv_rn(__fsub_rn(csharp2cuda_temp_398, mean), deviation);
                            (*(csharp2cuda_temp_397) = csharp2cuda_temp_399);
#line 849 "VectorModule.cs"
#line 849 "VectorModule.cs"
                            float csharp2cuda_temp_400 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_400))))
                            {
#line 849 "VectorModule.cs"
#line 849 "VectorModule.cs"
                                int* csharp2cuda_temp_401 = &((output)->valid);
                                (*(csharp2cuda_temp_401) = 0);
                            }
                        }
#line 846 "VectorModule.cs"
                        int* csharp2cuda_temp_395 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_395));
                    }
                }
            }
#line 852 "VectorModule.cs"
            break;
#line 853 "VectorModule.cs"
        case 49:
#line 854 "VectorModule.cs"
            if (((thread) == (0)))
#line 855 "VectorModule.cs"
            {
#line 856 "VectorModule.cs"
                int count = 0;
#line 857 "VectorModule.cs"
                {
#line 857 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 857 "VectorModule.cs"
                        int csharp2cuda_temp_403 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_403))))
                            break;
#line 858 "VectorModule.cs"
                        {
#line 859 "VectorModule.cs"
                            bool found = false;
#line 860 "VectorModule.cs"
                            {
#line 860 "VectorModule.cs"
                                int prior = 0;
                                while (true)
                                {
                                    if (!(((prior) < (count))))
                                        break;
#line 861 "VectorModule.cs"
#line 861 "VectorModule.cs"
                                    float csharp2cuda_temp_405 = (result)[prior];
#line 861 "VectorModule.cs"
                                    float csharp2cuda_temp_406 = (a)[index];
                                    if (((csharp2cuda_temp_405) == (csharp2cuda_temp_406)))
#line 861 "VectorModule.cs"
                                    {
#line 861 "VectorModule.cs"
#line 861 "VectorModule.cs"
                                        bool* csharp2cuda_temp_407 = &(found);
                                        (*(csharp2cuda_temp_407) = true);
#line 861 "VectorModule.cs"
                                        break;
                                    }
#line 860 "VectorModule.cs"
                                    int* csharp2cuda_temp_404 = &(prior);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_404));
                                }
                            }
#line 862 "VectorModule.cs"
                            if ((!(found)))
                            {
#line 862 "VectorModule.cs"
#line 862 "VectorModule.cs"
                                int* csharp2cuda_temp_408 = &(count);
#line 862 "VectorModule.cs"
                                int csharp2cuda_temp_409 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_408));
#line 862 "VectorModule.cs"
                                float* csharp2cuda_temp_410 = &((result)[csharp2cuda_temp_409]);
#line 862 "VectorModule.cs"
                                float csharp2cuda_temp_411 = (a)[index];
                                (*(csharp2cuda_temp_410) = csharp2cuda_temp_411);
                            }
                        }
#line 857 "VectorModule.cs"
                        int* csharp2cuda_temp_402 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_402));
                    }
                }
#line 864 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 866 "VectorModule.cs"
            break;
#line 867 "VectorModule.cs"
        case 50:
        case 52:
        case 55:
#line 870 "VectorModule.cs"
            {
#line 871 "VectorModule.cs"
                if (((thread) == (0)))
#line 872 "VectorModule.cs"
                {
#line 873 "VectorModule.cs"
#line 873 "VectorModule.cs"
                    int* csharp2cuda_temp_412 = &((output)->boolean_value);
#line 873 "VectorModule.cs"
                    int csharp2cuda_temp_413;
#line 873 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 873 "VectorModule.cs"
                        csharp2cuda_temp_413 = 1;
                    }
                    else
                    {
#line 873 "VectorModule.cs"
                        csharp2cuda_temp_413 = 0;
                    }
                    (*(csharp2cuda_temp_412) = csharp2cuda_temp_413);
#line 874 "VectorModule.cs"
#line 874 "VectorModule.cs"
                    float* csharp2cuda_temp_414 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_414) = 0.0f);
                }
#line 876 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 877 "VectorModule.cs"
                int local_count = 0;
#line 878 "VectorModule.cs"
                bool local_all = true;
#line 879 "VectorModule.cs"
                bool local_any = false;
#line 880 "VectorModule.cs"
                {
#line 880 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
#line 880 "VectorModule.cs"
                        int csharp2cuda_temp_417 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_417))))
                            break;
#line 881 "VectorModule.cs"
                        {
#line 882 "VectorModule.cs"
                            int csharp2cuda_temp_418 = (boolean_a)[index];
#line 882 "VectorModule.cs"
                            bool value = ((csharp2cuda_temp_418) != (0));
#line 883 "VectorModule.cs"
                            if (value)
                            {
#line 883 "VectorModule.cs"
#line 883 "VectorModule.cs"
                                int* csharp2cuda_temp_419 = &(local_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_419));
                            }
#line 884 "VectorModule.cs"
#line 884 "VectorModule.cs"
                            bool* csharp2cuda_temp_420 = &(local_all);
#line 884 "VectorModule.cs"
                            bool csharp2cuda_temp_421;
#line 884 "VectorModule.cs"
                            if (local_all)
                            {
#line 884 "VectorModule.cs"
                                csharp2cuda_temp_421 = value;
                            }
                            else
                            {
#line 884 "VectorModule.cs"
                                csharp2cuda_temp_421 = false;
                            }
                            (*(csharp2cuda_temp_420) = csharp2cuda_temp_421);
#line 885 "VectorModule.cs"
#line 885 "VectorModule.cs"
                            bool* csharp2cuda_temp_422 = &(local_any);
#line 885 "VectorModule.cs"
                            bool csharp2cuda_temp_423;
#line 885 "VectorModule.cs"
                            if (!(local_any))
                            {
#line 885 "VectorModule.cs"
                                csharp2cuda_temp_423 = value;
                            }
                            else
                            {
#line 885 "VectorModule.cs"
                                csharp2cuda_temp_423 = true;
                            }
                            (*(csharp2cuda_temp_422) = csharp2cuda_temp_423);
                        }
#line 880 "VectorModule.cs"
                        int* csharp2cuda_temp_415 = &(index);
#line 880 "VectorModule.cs"
                        int csharp2cuda_temp_416 = *(csharp2cuda_temp_415);
                        (*(csharp2cuda_temp_415) = csharp2cuda_i32_add(csharp2cuda_temp_416, threads));
                    }
                }
#line 887 "VectorModule.cs"
#line 887 "VectorModule.cs"
                bool csharp2cuda_temp_424;
#line 887 "VectorModule.cs"
                if (((opcode) == (55)))
                {
#line 887 "VectorModule.cs"
                    csharp2cuda_temp_424 = ((local_count) != (0));
                }
                else
                {
#line 887 "VectorModule.cs"
                    csharp2cuda_temp_424 = false;
                }
                if (csharp2cuda_temp_424)
                {
#line 888 "VectorModule.cs"
                    atomicAdd(&((output)->boolean_value), local_count);
                }
                else
                {
#line 889 "VectorModule.cs"
#line 889 "VectorModule.cs"
                    bool csharp2cuda_temp_425;
#line 889 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 889 "VectorModule.cs"
                        csharp2cuda_temp_425 = (!(local_all));
                    }
                    else
                    {
#line 889 "VectorModule.cs"
                        csharp2cuda_temp_425 = false;
                    }
                    if (csharp2cuda_temp_425)
                    {
#line 890 "VectorModule.cs"
                        atomicExch(&((output)->boolean_value), 0);
                    }
                    else
                    {
#line 891 "VectorModule.cs"
#line 891 "VectorModule.cs"
                        bool csharp2cuda_temp_426;
#line 891 "VectorModule.cs"
                        if (((opcode) == (52)))
                        {
#line 891 "VectorModule.cs"
                            csharp2cuda_temp_426 = local_any;
                        }
                        else
                        {
#line 891 "VectorModule.cs"
                            csharp2cuda_temp_426 = false;
                        }
                        if (csharp2cuda_temp_426)
                        {
#line 892 "VectorModule.cs"
                            atomicExch(&((output)->boolean_value), 1);
                        }
                    }
                }
#line 893 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 894 "VectorModule.cs"
#line 894 "VectorModule.cs"
                bool csharp2cuda_temp_427;
#line 894 "VectorModule.cs"
                if (!(((phase) == (0))))
                {
#line 894 "VectorModule.cs"
                    csharp2cuda_temp_427 = ((phase) == (3));
                }
                else
                {
#line 894 "VectorModule.cs"
                    csharp2cuda_temp_427 = true;
                }
#line 894 "VectorModule.cs"
                bool csharp2cuda_temp_428;
#line 894 "VectorModule.cs"
                if (csharp2cuda_temp_427)
                {
#line 894 "VectorModule.cs"
                    csharp2cuda_temp_428 = ((threadIdx.x) == (0));
                }
                else
                {
#line 894 "VectorModule.cs"
                    csharp2cuda_temp_428 = false;
                }
#line 894 "VectorModule.cs"
                bool csharp2cuda_temp_429;
#line 894 "VectorModule.cs"
                if (csharp2cuda_temp_428)
                {
#line 894 "VectorModule.cs"
                    csharp2cuda_temp_429 = ((opcode) == (55));
                }
                else
                {
#line 894 "VectorModule.cs"
                    csharp2cuda_temp_429 = false;
                }
                if (csharp2cuda_temp_429)
#line 895 "VectorModule.cs"
                {
#line 896 "VectorModule.cs"
#line 896 "VectorModule.cs"
                    float* csharp2cuda_temp_430 = &((output)->scalar_value);
#line 896 "VectorModule.cs"
                    int csharp2cuda_temp_431 = (output)->boolean_value;
                    (*(csharp2cuda_temp_430) = ((float)(csharp2cuda_temp_431)));
#line 897 "VectorModule.cs"
#line 897 "VectorModule.cs"
                    int* csharp2cuda_temp_432 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_432) = 0);
                }
#line 899 "VectorModule.cs"
                break;
            }
#line 901 "VectorModule.cs"
        case 51:
        case 54:
        case 57:
#line 904 "VectorModule.cs"
            if (((thread) == (0)))
#line 905 "VectorModule.cs"
            {
#line 906 "VectorModule.cs"
#line 906 "VectorModule.cs"
                int csharp2cuda_temp_433 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_433);
#line 907 "VectorModule.cs"
#line 907 "VectorModule.cs"
                int csharp2cuda_temp_434 = (first)->count;
#line 907 "VectorModule.cs"
                int csharp2cuda_temp_435 = (second)->count;
                if (((csharp2cuda_temp_434) != (csharp2cuda_temp_435)))
                {
#line 907 "VectorModule.cs"
#line 907 "VectorModule.cs"
                    int* csharp2cuda_temp_436 = &((output)->valid);
                    (*(csharp2cuda_temp_436) = 0);
                }
            }
#line 909 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 910 "VectorModule.cs"
            {
#line 910 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 910 "VectorModule.cs"
                    bool csharp2cuda_temp_439 = (output)->valid;
#line 910 "VectorModule.cs"
                    bool csharp2cuda_temp_440;
#line 910 "VectorModule.cs"
                    if (csharp2cuda_temp_439)
                    {
#line 910 "VectorModule.cs"
                        int csharp2cuda_temp_441 = (first)->count;
#line 910 "VectorModule.cs"
                        csharp2cuda_temp_440 = ((index) < (csharp2cuda_temp_441));
                    }
                    else
                    {
#line 910 "VectorModule.cs"
                        csharp2cuda_temp_440 = false;
                    }
                    if (!(csharp2cuda_temp_440))
                        break;
#line 911 "VectorModule.cs"
#line 911 "VectorModule.cs"
                    int* csharp2cuda_temp_442 = &((boolean_result)[index]);
#line 911 "VectorModule.cs"
                    bool csharp2cuda_temp_443;
#line 911 "VectorModule.cs"
                    if (((opcode) == (51)))
                    {
#line 911 "VectorModule.cs"
                        bool csharp2cuda_temp_444 = (boolean_a)[index];
#line 911 "VectorModule.cs"
                        bool csharp2cuda_temp_445;
#line 911 "VectorModule.cs"
                        if (csharp2cuda_temp_444)
                        {
#line 911 "VectorModule.cs"
                            csharp2cuda_temp_445 = (boolean_b)[index];
                        }
                        else
                        {
#line 911 "VectorModule.cs"
                            csharp2cuda_temp_445 = false;
                        }
#line 911 "VectorModule.cs"
                        csharp2cuda_temp_443 = csharp2cuda_temp_445;
                    }
                    else
                    {
#line 912 "VectorModule.cs"
                        bool csharp2cuda_temp_446;
#line 912 "VectorModule.cs"
                        if (((opcode) == (54)))
                        {
#line 912 "VectorModule.cs"
                            bool csharp2cuda_temp_447 = (boolean_a)[index];
#line 912 "VectorModule.cs"
                            bool csharp2cuda_temp_448;
#line 912 "VectorModule.cs"
                            if (!(csharp2cuda_temp_447))
                            {
#line 912 "VectorModule.cs"
                                csharp2cuda_temp_448 = (boolean_b)[index];
                            }
                            else
                            {
#line 912 "VectorModule.cs"
                                csharp2cuda_temp_448 = true;
                            }
#line 912 "VectorModule.cs"
                            csharp2cuda_temp_446 = csharp2cuda_temp_448;
                        }
                        else
                        {
#line 913 "VectorModule.cs"
                            int csharp2cuda_temp_449 = (boolean_a)[index];
#line 913 "VectorModule.cs"
                            int csharp2cuda_temp_450 = (boolean_b)[index];
#line 912 "VectorModule.cs"
                            csharp2cuda_temp_446 = ((csharp2cuda_temp_449) != (csharp2cuda_temp_450));
                        }
#line 911 "VectorModule.cs"
                        csharp2cuda_temp_443 = csharp2cuda_temp_446;
                    }
                    (*(csharp2cuda_temp_442) = csharp2cuda_temp_443);
#line 910 "VectorModule.cs"
                    int* csharp2cuda_temp_437 = &(index);
#line 910 "VectorModule.cs"
                    int csharp2cuda_temp_438 = *(csharp2cuda_temp_437);
                    (*(csharp2cuda_temp_437) = csharp2cuda_i32_add(csharp2cuda_temp_438, threads));
                }
            }
#line 914 "VectorModule.cs"
            break;
#line 915 "VectorModule.cs"
        case 53:
#line 916 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 916 "VectorModule.cs"
#line 916 "VectorModule.cs"
                int csharp2cuda_temp_451 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_451);
            }
#line 917 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 918 "VectorModule.cs"
            {
#line 918 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 918 "VectorModule.cs"
                    bool csharp2cuda_temp_454 = (output)->valid;
#line 918 "VectorModule.cs"
                    bool csharp2cuda_temp_455;
#line 918 "VectorModule.cs"
                    if (csharp2cuda_temp_454)
                    {
#line 918 "VectorModule.cs"
                        int csharp2cuda_temp_456 = (first)->count;
#line 918 "VectorModule.cs"
                        csharp2cuda_temp_455 = ((index) < (csharp2cuda_temp_456));
                    }
                    else
                    {
#line 918 "VectorModule.cs"
                        csharp2cuda_temp_455 = false;
                    }
                    if (!(csharp2cuda_temp_455))
                        break;
#line 919 "VectorModule.cs"
#line 919 "VectorModule.cs"
                    int* csharp2cuda_temp_457 = &((boolean_result)[index]);
#line 919 "VectorModule.cs"
                    bool csharp2cuda_temp_458 = (boolean_a)[index];
                    (*(csharp2cuda_temp_457) = (!(csharp2cuda_temp_458)));
#line 918 "VectorModule.cs"
                    int* csharp2cuda_temp_452 = &(index);
#line 918 "VectorModule.cs"
                    int csharp2cuda_temp_453 = *(csharp2cuda_temp_452);
                    (*(csharp2cuda_temp_452) = csharp2cuda_i32_add(csharp2cuda_temp_453, threads));
                }
            }
#line 920 "VectorModule.cs"
            break;
#line 921 "VectorModule.cs"
        case 56:
#line 922 "VectorModule.cs"
            if (((thread) == (0)))
#line 923 "VectorModule.cs"
            {
#line 924 "VectorModule.cs"
                int count = 0;
#line 925 "VectorModule.cs"
                {
#line 925 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 925 "VectorModule.cs"
                        int csharp2cuda_temp_460 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_460))))
                            break;
#line 926 "VectorModule.cs"
                        if ((boolean_a)[index])
                        {
#line 926 "VectorModule.cs"
#line 926 "VectorModule.cs"
                            int* csharp2cuda_temp_461 = &(count);
#line 926 "VectorModule.cs"
                            int csharp2cuda_temp_462 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_461));
#line 926 "VectorModule.cs"
                            float* csharp2cuda_temp_463 = &((result)[csharp2cuda_temp_462]);
                            (*(csharp2cuda_temp_463) = ((float)(index)));
                        }
#line 925 "VectorModule.cs"
                        int* csharp2cuda_temp_459 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_459));
                    }
                }
#line 927 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 929 "VectorModule.cs"
            break;
#line 930 "VectorModule.cs"
        default:
#line 931 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 931 "VectorModule.cs"
#line 931 "VectorModule.cs"
                int* csharp2cuda_temp_464 = &((output)->valid);
                (*(csharp2cuda_temp_464) = 0);
            }
#line 932 "VectorModule.cs"
            break;
    }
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

#line 390 "VectorModule.cs"
__device__ void mathblocks_vector_sync(int phase)
#line 392 "VectorModule.cs"
{
#line 393 "VectorModule.cs"
    if (((phase) != (2)))
    {
#line 394 "VectorModule.cs"
        __syncthreads();
    }
}