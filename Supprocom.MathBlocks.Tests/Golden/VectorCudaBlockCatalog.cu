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
#line 437 "VectorModule.cs"
                        float csharp2cuda_temp_38 = (a)[index];
#line 437 "VectorModule.cs"
                        bool csharp2cuda_temp_39;
#line 437 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_38)))))
                        {
#line 437 "VectorModule.cs"
                            csharp2cuda_temp_39 = (!(isfinite(value)));
                        }
                        else
                        {
#line 437 "VectorModule.cs"
                            csharp2cuda_temp_39 = true;
                        }
                        if (csharp2cuda_temp_39)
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
                int csharp2cuda_temp_40 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_40);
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
                    bool csharp2cuda_temp_43 = (output)->valid;
#line 443 "VectorModule.cs"
                    bool csharp2cuda_temp_44;
#line 443 "VectorModule.cs"
                    if (csharp2cuda_temp_43)
                    {
#line 443 "VectorModule.cs"
                        int csharp2cuda_temp_45 = (first)->count;
#line 443 "VectorModule.cs"
                        csharp2cuda_temp_44 = ((index) < (csharp2cuda_temp_45));
                    }
                    else
                    {
#line 443 "VectorModule.cs"
                        csharp2cuda_temp_44 = false;
                    }
                    if (!(csharp2cuda_temp_44))
                        break;
#line 444 "VectorModule.cs"
                    {
#line 445 "VectorModule.cs"
#line 445 "VectorModule.cs"
                        float* csharp2cuda_temp_46 = &((result)[index]);
#line 445 "VectorModule.cs"
                        float csharp2cuda_temp_47 = (a)[index];
#line 445 "VectorModule.cs"
                        float csharp2cuda_temp_48 = (second)->scalar_value;
                        (*(csharp2cuda_temp_46) = __fadd_rn(csharp2cuda_temp_47, csharp2cuda_temp_48));
#line 447 "VectorModule.cs"
#line 447 "VectorModule.cs"
                        float csharp2cuda_temp_49 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_49))))
                        {
#line 447 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 443 "VectorModule.cs"
                    int* csharp2cuda_temp_41 = &(index);
#line 443 "VectorModule.cs"
                    int csharp2cuda_temp_42 = *(csharp2cuda_temp_41);
                    (*(csharp2cuda_temp_41) = csharp2cuda_i32_add(csharp2cuda_temp_42, blockDim.x));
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
                int csharp2cuda_temp_50 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_50);
#line 457 "VectorModule.cs"
#line 457 "VectorModule.cs"
                int csharp2cuda_temp_51 = (first)->count;
#line 457 "VectorModule.cs"
                int csharp2cuda_temp_52 = (second)->count;
                if (((csharp2cuda_temp_51) != (csharp2cuda_temp_52)))
                {
#line 457 "VectorModule.cs"
#line 457 "VectorModule.cs"
                    int* csharp2cuda_temp_53 = &((output)->valid);
                    (*(csharp2cuda_temp_53) = 0);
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
                    bool csharp2cuda_temp_56 = (output)->valid;
#line 460 "VectorModule.cs"
                    bool csharp2cuda_temp_57;
#line 460 "VectorModule.cs"
                    if (csharp2cuda_temp_56)
                    {
#line 460 "VectorModule.cs"
                        int csharp2cuda_temp_58 = (first)->count;
#line 460 "VectorModule.cs"
                        csharp2cuda_temp_57 = ((index) < (csharp2cuda_temp_58));
                    }
                    else
                    {
#line 460 "VectorModule.cs"
                        csharp2cuda_temp_57 = false;
                    }
                    if (!(csharp2cuda_temp_57))
                        break;
#line 461 "VectorModule.cs"
                    {
#line 462 "VectorModule.cs"
                        float csharp2cuda_temp_59;
#line 462 "VectorModule.cs"
                        if (((opcode) == (2)))
                        {
#line 462 "VectorModule.cs"
                            float csharp2cuda_temp_60 = (a)[index];
#line 462 "VectorModule.cs"
                            float csharp2cuda_temp_61 = (b)[index];
#line 462 "VectorModule.cs"
                            csharp2cuda_temp_59 = __fadd_rn(csharp2cuda_temp_60, csharp2cuda_temp_61);
                        }
                        else
                        {
#line 463 "VectorModule.cs"
                            float csharp2cuda_temp_62;
#line 463 "VectorModule.cs"
                            if (((opcode) == (9)))
                            {
#line 463 "VectorModule.cs"
                                float csharp2cuda_temp_63 = (a)[index];
#line 463 "VectorModule.cs"
                                float csharp2cuda_temp_64 = (b)[index];
#line 463 "VectorModule.cs"
                                csharp2cuda_temp_62 = __fdiv_rn(csharp2cuda_temp_63, csharp2cuda_temp_64);
                            }
                            else
                            {
#line 464 "VectorModule.cs"
                                float csharp2cuda_temp_65;
#line 464 "VectorModule.cs"
                                if (((opcode) == (26)))
                                {
#line 464 "VectorModule.cs"
                                    float csharp2cuda_temp_66 = (a)[index];
#line 464 "VectorModule.cs"
                                    float csharp2cuda_temp_67 = (b)[index];
#line 464 "VectorModule.cs"
                                    csharp2cuda_temp_65 = __fmul_rn(csharp2cuda_temp_66, csharp2cuda_temp_67);
                                }
                                else
                                {
#line 465 "VectorModule.cs"
                                    float csharp2cuda_temp_68 = (a)[index];
#line 465 "VectorModule.cs"
                                    float csharp2cuda_temp_69 = (b)[index];
#line 464 "VectorModule.cs"
                                    csharp2cuda_temp_65 = __fsub_rn(csharp2cuda_temp_68, csharp2cuda_temp_69);
                                }
#line 463 "VectorModule.cs"
                                csharp2cuda_temp_62 = csharp2cuda_temp_65;
                            }
#line 462 "VectorModule.cs"
                            csharp2cuda_temp_59 = csharp2cuda_temp_62;
                        }
#line 462 "VectorModule.cs"
                        float value = csharp2cuda_temp_59;
#line 466 "VectorModule.cs"
#line 466 "VectorModule.cs"
                        float* csharp2cuda_temp_70 = &((result)[index]);
                        (*(csharp2cuda_temp_70) = value);
#line 468 "VectorModule.cs"
#line 468 "VectorModule.cs"
                        bool csharp2cuda_temp_71;
#line 468 "VectorModule.cs"
                        if (((opcode) == (9)))
                        {
#line 468 "VectorModule.cs"
                            float csharp2cuda_temp_72 = (a)[index];
#line 468 "VectorModule.cs"
                            bool csharp2cuda_temp_73;
#line 468 "VectorModule.cs"
                            if (!((!(isfinite(csharp2cuda_temp_72)))))
                            {
#line 468 "VectorModule.cs"
                                float csharp2cuda_temp_74 = (b)[index];
#line 468 "VectorModule.cs"
                                csharp2cuda_temp_73 = (!(isfinite(csharp2cuda_temp_74)));
                            }
                            else
                            {
#line 468 "VectorModule.cs"
                                csharp2cuda_temp_73 = true;
                            }
#line 468 "VectorModule.cs"
                            csharp2cuda_temp_71 = csharp2cuda_temp_73;
                        }
                        else
                        {
#line 468 "VectorModule.cs"
                            csharp2cuda_temp_71 = false;
                        }
#line 468 "VectorModule.cs"
                        bool csharp2cuda_temp_75;
#line 468 "VectorModule.cs"
                        if (!(csharp2cuda_temp_71))
                        {
#line 468 "VectorModule.cs"
                            csharp2cuda_temp_75 = (!(isfinite(value)));
                        }
                        else
                        {
#line 468 "VectorModule.cs"
                            csharp2cuda_temp_75 = true;
                        }
                        if (csharp2cuda_temp_75)
                        {
#line 469 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 460 "VectorModule.cs"
                    int* csharp2cuda_temp_54 = &(index);
#line 460 "VectorModule.cs"
                    int csharp2cuda_temp_55 = *(csharp2cuda_temp_54);
                    (*(csharp2cuda_temp_54) = csharp2cuda_i32_add(csharp2cuda_temp_55, blockDim.x));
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
                int csharp2cuda_temp_76 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_76, 1));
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
                    bool csharp2cuda_temp_79 = (output)->valid;
#line 475 "VectorModule.cs"
                    bool csharp2cuda_temp_80;
#line 475 "VectorModule.cs"
                    if (csharp2cuda_temp_79)
                    {
#line 475 "VectorModule.cs"
                        int csharp2cuda_temp_81 = (first)->count;
#line 475 "VectorModule.cs"
                        csharp2cuda_temp_80 = ((index) < (csharp2cuda_temp_81));
                    }
                    else
                    {
#line 475 "VectorModule.cs"
                        csharp2cuda_temp_80 = false;
                    }
                    if (!(csharp2cuda_temp_80))
                        break;
#line 476 "VectorModule.cs"
                    {
#line 477 "VectorModule.cs"
#line 477 "VectorModule.cs"
                        float* csharp2cuda_temp_82 = &((result)[index]);
#line 477 "VectorModule.cs"
                        float csharp2cuda_temp_83 = (a)[index];
                        (*(csharp2cuda_temp_82) = csharp2cuda_temp_83);
#line 478 "VectorModule.cs"
#line 478 "VectorModule.cs"
                        float csharp2cuda_temp_84 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_84))))
                        {
#line 478 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 475 "VectorModule.cs"
                    int* csharp2cuda_temp_77 = &(index);
#line 475 "VectorModule.cs"
                    int csharp2cuda_temp_78 = *(csharp2cuda_temp_77);
                    (*(csharp2cuda_temp_77) = csharp2cuda_i32_add(csharp2cuda_temp_78, blockDim.x));
                }
            }
#line 480 "VectorModule.cs"
#line 480 "VectorModule.cs"
            bool csharp2cuda_temp_85;
#line 480 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 480 "VectorModule.cs"
                csharp2cuda_temp_85 = (output)->valid;
            }
            else
            {
#line 480 "VectorModule.cs"
                csharp2cuda_temp_85 = false;
            }
            if (csharp2cuda_temp_85)
#line 481 "VectorModule.cs"
            {
#line 482 "VectorModule.cs"
#line 482 "VectorModule.cs"
                int csharp2cuda_temp_86 = (first)->count;
#line 482 "VectorModule.cs"
                float* csharp2cuda_temp_87 = &((result)[csharp2cuda_temp_86]);
#line 482 "VectorModule.cs"
                float csharp2cuda_temp_88 = (second)->scalar_value;
                (*(csharp2cuda_temp_87) = csharp2cuda_temp_88);
#line 483 "VectorModule.cs"
#line 483 "VectorModule.cs"
                float csharp2cuda_temp_89 = (second)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_89))))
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
            bool csharp2cuda_temp_90;
#line 488 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 489 "VectorModule.cs"
                int csharp2cuda_temp_91 = (first)->count;
#line 489 "VectorModule.cs"
                float* csharp2cuda_temp_92 = &((output)->scalar_value);
#line 489 "VectorModule.cs"
                bool csharp2cuda_temp_93 = mathblocks_vector_arg_extreme_value(a, csharp2cuda_temp_91, ((opcode) == (4)), csharp2cuda_temp_92);
#line 488 "VectorModule.cs"
                csharp2cuda_temp_90 = (!(csharp2cuda_temp_93));
            }
            else
            {
#line 488 "VectorModule.cs"
                csharp2cuda_temp_90 = false;
            }
            if (csharp2cuda_temp_90)
            {
#line 490 "VectorModule.cs"
#line 490 "VectorModule.cs"
                int* csharp2cuda_temp_94 = &((output)->valid);
                (*(csharp2cuda_temp_94) = 0);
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
                int csharp2cuda_temp_95 = (first)->count;
#line 493 "VectorModule.cs"
                int csharp2cuda_temp_96 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_95, csharp2cuda_temp_96));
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
                    bool csharp2cuda_temp_99 = (output)->valid;
#line 495 "VectorModule.cs"
                    bool csharp2cuda_temp_100;
#line 495 "VectorModule.cs"
                    if (csharp2cuda_temp_99)
                    {
#line 495 "VectorModule.cs"
                        int csharp2cuda_temp_101 = (first)->count;
#line 495 "VectorModule.cs"
                        csharp2cuda_temp_100 = ((index) < (csharp2cuda_temp_101));
                    }
                    else
                    {
#line 495 "VectorModule.cs"
                        csharp2cuda_temp_100 = false;
                    }
                    if (!(csharp2cuda_temp_100))
                        break;
#line 496 "VectorModule.cs"
                    {
#line 497 "VectorModule.cs"
#line 497 "VectorModule.cs"
                        float* csharp2cuda_temp_102 = &((result)[index]);
#line 497 "VectorModule.cs"
                        float csharp2cuda_temp_103 = (a)[index];
                        (*(csharp2cuda_temp_102) = csharp2cuda_temp_103);
#line 498 "VectorModule.cs"
#line 498 "VectorModule.cs"
                        float csharp2cuda_temp_104 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_104))))
                        {
#line 498 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 495 "VectorModule.cs"
                    int* csharp2cuda_temp_97 = &(index);
#line 495 "VectorModule.cs"
                    int csharp2cuda_temp_98 = *(csharp2cuda_temp_97);
                    (*(csharp2cuda_temp_97) = csharp2cuda_i32_add(csharp2cuda_temp_98, blockDim.x));
                }
            }
#line 500 "VectorModule.cs"
            {
#line 500 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 500 "VectorModule.cs"
                    bool csharp2cuda_temp_107 = (output)->valid;
#line 500 "VectorModule.cs"
                    bool csharp2cuda_temp_108;
#line 500 "VectorModule.cs"
                    if (csharp2cuda_temp_107)
                    {
#line 500 "VectorModule.cs"
                        int csharp2cuda_temp_109 = (second)->count;
#line 500 "VectorModule.cs"
                        csharp2cuda_temp_108 = ((index) < (csharp2cuda_temp_109));
                    }
                    else
                    {
#line 500 "VectorModule.cs"
                        csharp2cuda_temp_108 = false;
                    }
                    if (!(csharp2cuda_temp_108))
                        break;
#line 501 "VectorModule.cs"
                    {
#line 502 "VectorModule.cs"
#line 502 "VectorModule.cs"
                        int csharp2cuda_temp_110 = (first)->count;
#line 502 "VectorModule.cs"
                        float* csharp2cuda_temp_111 = &((result)[csharp2cuda_i32_add(csharp2cuda_temp_110, index)]);
#line 502 "VectorModule.cs"
                        float csharp2cuda_temp_112 = (b)[index];
                        (*(csharp2cuda_temp_111) = csharp2cuda_temp_112);
#line 503 "VectorModule.cs"
#line 503 "VectorModule.cs"
                        float csharp2cuda_temp_113 = (b)[index];
                        if ((!(isfinite(csharp2cuda_temp_113))))
                        {
#line 503 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 500 "VectorModule.cs"
                    int* csharp2cuda_temp_105 = &(index);
#line 500 "VectorModule.cs"
                    int csharp2cuda_temp_106 = *(csharp2cuda_temp_105);
                    (*(csharp2cuda_temp_105) = csharp2cuda_i32_add(csharp2cuda_temp_106, blockDim.x));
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
                int csharp2cuda_temp_114 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_114);
#line 510 "VectorModule.cs"
                float product = 1.0f;
#line 511 "VectorModule.cs"
                {
#line 511 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 511 "VectorModule.cs"
                        bool csharp2cuda_temp_116 = (output)->valid;
#line 511 "VectorModule.cs"
                        bool csharp2cuda_temp_117;
#line 511 "VectorModule.cs"
                        if (csharp2cuda_temp_116)
                        {
#line 511 "VectorModule.cs"
                            int csharp2cuda_temp_118 = (first)->count;
#line 511 "VectorModule.cs"
                            csharp2cuda_temp_117 = ((index) < (csharp2cuda_temp_118));
                        }
                        else
                        {
#line 511 "VectorModule.cs"
                            csharp2cuda_temp_117 = false;
                        }
                        if (!(csharp2cuda_temp_117))
                            break;
#line 512 "VectorModule.cs"
                        {
#line 513 "VectorModule.cs"
#line 513 "VectorModule.cs"
                            float* csharp2cuda_temp_119 = &(product);
#line 513 "VectorModule.cs"
                            float csharp2cuda_temp_120 = *(csharp2cuda_temp_119);
#line 513 "VectorModule.cs"
                            float csharp2cuda_temp_121 = (a)[index];
                            (*(csharp2cuda_temp_119) = __fmul_rn(csharp2cuda_temp_120, csharp2cuda_temp_121));
#line 514 "VectorModule.cs"
#line 514 "VectorModule.cs"
                            float* csharp2cuda_temp_122 = &((result)[index]);
                            (*(csharp2cuda_temp_122) = product);
#line 515 "VectorModule.cs"
                            if ((!(isfinite(product))))
                            {
#line 515 "VectorModule.cs"
#line 515 "VectorModule.cs"
                                int* csharp2cuda_temp_123 = &((output)->valid);
                                (*(csharp2cuda_temp_123) = 0);
                            }
                        }
#line 511 "VectorModule.cs"
                        int* csharp2cuda_temp_115 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_115));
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
                int csharp2cuda_temp_124 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_124);
#line 523 "VectorModule.cs"
                float sum = 0.0f;
#line 524 "VectorModule.cs"
                {
#line 524 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 524 "VectorModule.cs"
                        bool csharp2cuda_temp_126 = (output)->valid;
#line 524 "VectorModule.cs"
                        bool csharp2cuda_temp_127;
#line 524 "VectorModule.cs"
                        if (csharp2cuda_temp_126)
                        {
#line 524 "VectorModule.cs"
                            int csharp2cuda_temp_128 = (first)->count;
#line 524 "VectorModule.cs"
                            csharp2cuda_temp_127 = ((index) < (csharp2cuda_temp_128));
                        }
                        else
                        {
#line 524 "VectorModule.cs"
                            csharp2cuda_temp_127 = false;
                        }
                        if (!(csharp2cuda_temp_127))
                            break;
#line 525 "VectorModule.cs"
                        {
#line 526 "VectorModule.cs"
#line 526 "VectorModule.cs"
                            float* csharp2cuda_temp_129 = &(sum);
#line 526 "VectorModule.cs"
                            float csharp2cuda_temp_130 = *(csharp2cuda_temp_129);
#line 526 "VectorModule.cs"
                            float csharp2cuda_temp_131 = (a)[index];
                            (*(csharp2cuda_temp_129) = __fadd_rn(csharp2cuda_temp_130, csharp2cuda_temp_131));
#line 527 "VectorModule.cs"
#line 527 "VectorModule.cs"
                            float* csharp2cuda_temp_132 = &((result)[index]);
                            (*(csharp2cuda_temp_132) = sum);
#line 528 "VectorModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 528 "VectorModule.cs"
#line 528 "VectorModule.cs"
                                int* csharp2cuda_temp_133 = &((output)->valid);
                                (*(csharp2cuda_temp_133) = 0);
                            }
                        }
#line 524 "VectorModule.cs"
                        int* csharp2cuda_temp_125 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_125));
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
                int csharp2cuda_temp_134 = (first)->count;
#line 535 "VectorModule.cs"
                int csharp2cuda_temp_135 = (second)->count;
                if (((csharp2cuda_temp_134) != (csharp2cuda_temp_135)))
                {
#line 535 "VectorModule.cs"
#line 535 "VectorModule.cs"
                    int* csharp2cuda_temp_136 = &((output)->valid);
                    (*(csharp2cuda_temp_136) = 0);
                }
                else
#line 537 "VectorModule.cs"
                {
#line 538 "VectorModule.cs"
#line 538 "VectorModule.cs"
                    float* csharp2cuda_temp_137 = &((output)->scalar_value);
#line 538 "VectorModule.cs"
                    int csharp2cuda_temp_138 = (first)->count;
#line 538 "VectorModule.cs"
                    float csharp2cuda_temp_139 = mathblocks_compensated_product_sum(a, b, csharp2cuda_temp_138);
                    (*(csharp2cuda_temp_137) = csharp2cuda_temp_139);
#line 539 "VectorModule.cs"
#line 539 "VectorModule.cs"
                    float csharp2cuda_temp_140 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_140))))
                    {
#line 539 "VectorModule.cs"
#line 539 "VectorModule.cs"
                        int* csharp2cuda_temp_141 = &((output)->valid);
                        (*(csharp2cuda_temp_141) = 0);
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
                int csharp2cuda_temp_142 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_142);
#line 549 "VectorModule.cs"
#line 549 "VectorModule.cs"
                int csharp2cuda_temp_143 = (first)->count;
#line 549 "VectorModule.cs"
                int csharp2cuda_temp_144 = (second)->count;
                if (((csharp2cuda_temp_143) != (csharp2cuda_temp_144)))
                {
#line 549 "VectorModule.cs"
#line 549 "VectorModule.cs"
                    int* csharp2cuda_temp_145 = &((output)->valid);
                    (*(csharp2cuda_temp_145) = 0);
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
                    bool csharp2cuda_temp_148 = (output)->valid;
#line 552 "VectorModule.cs"
                    bool csharp2cuda_temp_149;
#line 552 "VectorModule.cs"
                    if (csharp2cuda_temp_148)
                    {
#line 552 "VectorModule.cs"
                        int csharp2cuda_temp_150 = (first)->count;
#line 552 "VectorModule.cs"
                        csharp2cuda_temp_149 = ((index) < (csharp2cuda_temp_150));
                    }
                    else
                    {
#line 552 "VectorModule.cs"
                        csharp2cuda_temp_149 = false;
                    }
                    if (!(csharp2cuda_temp_149))
                        break;
#line 553 "VectorModule.cs"
                    {
#line 555 "VectorModule.cs"
#line 555 "VectorModule.cs"
                        float csharp2cuda_temp_151 = (a)[index];
#line 555 "VectorModule.cs"
                        bool csharp2cuda_temp_152;
#line 555 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_151)))))
                        {
#line 555 "VectorModule.cs"
                            float csharp2cuda_temp_153 = (b)[index];
#line 555 "VectorModule.cs"
                            csharp2cuda_temp_152 = (!(isfinite(csharp2cuda_temp_153)));
                        }
                        else
                        {
#line 555 "VectorModule.cs"
                            csharp2cuda_temp_152 = true;
                        }
                        if (csharp2cuda_temp_152)
                        {
#line 555 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 556 "VectorModule.cs"
#line 556 "VectorModule.cs"
                        int* csharp2cuda_temp_154 = &((boolean_result)[index]);
#line 556 "VectorModule.cs"
                        bool csharp2cuda_temp_155;
#line 556 "VectorModule.cs"
                        if (((opcode) == (11)))
                        {
#line 556 "VectorModule.cs"
                            float csharp2cuda_temp_156 = (a)[index];
#line 556 "VectorModule.cs"
                            float csharp2cuda_temp_157 = (b)[index];
#line 556 "VectorModule.cs"
                            csharp2cuda_temp_155 = ((csharp2cuda_temp_156) == (csharp2cuda_temp_157));
                        }
                        else
                        {
#line 557 "VectorModule.cs"
                            bool csharp2cuda_temp_158;
#line 557 "VectorModule.cs"
                            if (((opcode) == (15)))
                            {
#line 557 "VectorModule.cs"
                                float csharp2cuda_temp_159 = (a)[index];
#line 557 "VectorModule.cs"
                                float csharp2cuda_temp_160 = (b)[index];
#line 557 "VectorModule.cs"
                                csharp2cuda_temp_158 = ((csharp2cuda_temp_159) > (csharp2cuda_temp_160));
                            }
                            else
                            {
#line 558 "VectorModule.cs"
                                float csharp2cuda_temp_161 = (a)[index];
#line 558 "VectorModule.cs"
                                float csharp2cuda_temp_162 = (b)[index];
#line 557 "VectorModule.cs"
                                csharp2cuda_temp_158 = ((csharp2cuda_temp_161) < (csharp2cuda_temp_162));
                            }
#line 556 "VectorModule.cs"
                            csharp2cuda_temp_155 = csharp2cuda_temp_158;
                        }
                        (*(csharp2cuda_temp_154) = csharp2cuda_temp_155);
                    }
#line 552 "VectorModule.cs"
                    int* csharp2cuda_temp_146 = &(index);
#line 552 "VectorModule.cs"
                    int csharp2cuda_temp_147 = *(csharp2cuda_temp_146);
                    (*(csharp2cuda_temp_146) = csharp2cuda_i32_add(csharp2cuda_temp_147, blockDim.x));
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
                int csharp2cuda_temp_163 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_163);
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
                    bool csharp2cuda_temp_166 = (output)->valid;
#line 566 "VectorModule.cs"
                    bool csharp2cuda_temp_167;
#line 566 "VectorModule.cs"
                    if (csharp2cuda_temp_166)
                    {
#line 566 "VectorModule.cs"
                        int csharp2cuda_temp_168 = (first)->count;
#line 566 "VectorModule.cs"
                        csharp2cuda_temp_167 = ((index) < (csharp2cuda_temp_168));
                    }
                    else
                    {
#line 566 "VectorModule.cs"
                        csharp2cuda_temp_167 = false;
                    }
                    if (!(csharp2cuda_temp_167))
                        break;
#line 567 "VectorModule.cs"
                    {
#line 568 "VectorModule.cs"
                        float csharp2cuda_temp_169;
#line 568 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 568 "VectorModule.cs"
                            float csharp2cuda_temp_170 = (a)[index];
#line 568 "VectorModule.cs"
                            csharp2cuda_temp_169 = mathblocks_exponential(csharp2cuda_temp_170);
                        }
                        else
                        {
#line 569 "VectorModule.cs"
                            float csharp2cuda_temp_171;
#line 569 "VectorModule.cs"
                            if (((opcode) == (27)))
                            {
#line 569 "VectorModule.cs"
                                float csharp2cuda_temp_172 = (a)[index];
#line 569 "VectorModule.cs"
                                csharp2cuda_temp_171 = mathblocks_natural_logarithm(csharp2cuda_temp_172);
                            }
                            else
                            {
#line 570 "VectorModule.cs"
                                float csharp2cuda_temp_173 = (a)[index];
#line 569 "VectorModule.cs"
                                csharp2cuda_temp_171 = mathblocks_square_root(csharp2cuda_temp_173);
                            }
#line 568 "VectorModule.cs"
                            csharp2cuda_temp_169 = csharp2cuda_temp_171;
                        }
#line 568 "VectorModule.cs"
                        float value = csharp2cuda_temp_169;
#line 571 "VectorModule.cs"
#line 571 "VectorModule.cs"
                        float* csharp2cuda_temp_174 = &((result)[index]);
                        (*(csharp2cuda_temp_174) = value);
#line 572 "VectorModule.cs"
#line 572 "VectorModule.cs"
                        float csharp2cuda_temp_175 = (a)[index];
#line 572 "VectorModule.cs"
                        bool csharp2cuda_temp_176;
#line 572 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_175)))))
                        {
#line 572 "VectorModule.cs"
                            csharp2cuda_temp_176 = (!(isfinite(value)));
                        }
                        else
                        {
#line 572 "VectorModule.cs"
                            csharp2cuda_temp_176 = true;
                        }
                        if (csharp2cuda_temp_176)
                        {
#line 572 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 566 "VectorModule.cs"
                    int* csharp2cuda_temp_164 = &(index);
#line 566 "VectorModule.cs"
                    int csharp2cuda_temp_165 = *(csharp2cuda_temp_164);
                    (*(csharp2cuda_temp_164) = csharp2cuda_i32_add(csharp2cuda_temp_165, blockDim.x));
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
                int csharp2cuda_temp_177 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_177);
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
                    bool csharp2cuda_temp_180 = (output)->valid;
#line 578 "VectorModule.cs"
                    bool csharp2cuda_temp_181;
#line 578 "VectorModule.cs"
                    if (csharp2cuda_temp_180)
                    {
#line 578 "VectorModule.cs"
                        int csharp2cuda_temp_182 = (second)->count;
#line 578 "VectorModule.cs"
                        csharp2cuda_temp_181 = ((index) < (csharp2cuda_temp_182));
                    }
                    else
                    {
#line 578 "VectorModule.cs"
                        csharp2cuda_temp_181 = false;
                    }
                    if (!(csharp2cuda_temp_181))
                        break;
#line 579 "VectorModule.cs"
                    {
#line 580 "VectorModule.cs"
                        int source_index = 0;
#line 581 "VectorModule.cs"
#line 581 "VectorModule.cs"
                        float csharp2cuda_temp_183 = (b)[index];
#line 581 "VectorModule.cs"
                        int* csharp2cuda_temp_184 = &(source_index);
#line 581 "VectorModule.cs"
                        bool csharp2cuda_temp_185 = mathblocks_nonnegative_integer(csharp2cuda_temp_183, csharp2cuda_temp_184);
#line 581 "VectorModule.cs"
                        bool csharp2cuda_temp_186;
#line 581 "VectorModule.cs"
                        if (!((!(csharp2cuda_temp_185))))
                        {
#line 581 "VectorModule.cs"
                            int csharp2cuda_temp_187 = (first)->count;
#line 581 "VectorModule.cs"
                            csharp2cuda_temp_186 = ((source_index) >= (csharp2cuda_temp_187));
                        }
                        else
                        {
#line 581 "VectorModule.cs"
                            csharp2cuda_temp_186 = true;
                        }
                        if (csharp2cuda_temp_186)
                        {
#line 582 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                        else
#line 584 "VectorModule.cs"
                        {
#line 585 "VectorModule.cs"
#line 585 "VectorModule.cs"
                            float* csharp2cuda_temp_188 = &((result)[index]);
#line 585 "VectorModule.cs"
                            float csharp2cuda_temp_189 = (a)[source_index];
                            (*(csharp2cuda_temp_188) = csharp2cuda_temp_189);
#line 586 "VectorModule.cs"
#line 586 "VectorModule.cs"
                            float csharp2cuda_temp_190 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_190))))
                            {
#line 586 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
                    }
#line 578 "VectorModule.cs"
                    int* csharp2cuda_temp_178 = &(index);
#line 578 "VectorModule.cs"
                    int csharp2cuda_temp_179 = *(csharp2cuda_temp_178);
                    (*(csharp2cuda_temp_178) = csharp2cuda_i32_add(csharp2cuda_temp_179, blockDim.x));
                }
            }
#line 590 "VectorModule.cs"
            {
#line 590 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 590 "VectorModule.cs"
                    bool csharp2cuda_temp_193 = (output)->valid;
#line 590 "VectorModule.cs"
                    bool csharp2cuda_temp_194;
#line 590 "VectorModule.cs"
                    if (csharp2cuda_temp_193)
                    {
#line 590 "VectorModule.cs"
                        int csharp2cuda_temp_195 = (first)->count;
#line 590 "VectorModule.cs"
                        csharp2cuda_temp_194 = ((index) < (csharp2cuda_temp_195));
                    }
                    else
                    {
#line 590 "VectorModule.cs"
                        csharp2cuda_temp_194 = false;
                    }
                    if (!(csharp2cuda_temp_194))
                        break;
#line 591 "VectorModule.cs"
#line 591 "VectorModule.cs"
                    float csharp2cuda_temp_196 = (a)[index];
                    if ((!(isfinite(csharp2cuda_temp_196))))
                    {
#line 591 "VectorModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
#line 590 "VectorModule.cs"
                    int* csharp2cuda_temp_191 = &(index);
#line 590 "VectorModule.cs"
                    int csharp2cuda_temp_192 = *(csharp2cuda_temp_191);
                    (*(csharp2cuda_temp_191) = csharp2cuda_i32_add(csharp2cuda_temp_192, blockDim.x));
                }
            }
#line 592 "VectorModule.cs"
            break;
#line 593 "VectorModule.cs"
        case 14:
#line 594 "VectorModule.cs"
#line 594 "VectorModule.cs"
            bool csharp2cuda_temp_197;
#line 594 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 595 "VectorModule.cs"
                unsigned long long csharp2cuda_temp_198 = (output)->scratch_pointer;
#line 595 "VectorModule.cs"
                bool csharp2cuda_temp_199;
#line 595 "VectorModule.cs"
                if (!(((csharp2cuda_temp_198) == (((unsigned long long)(0))))))
                {
#line 596 "VectorModule.cs"
                    int csharp2cuda_temp_200 = (first)->count;
#line 596 "VectorModule.cs"
                    float* csharp2cuda_temp_201 = &((output)->scalar_value);
#line 596 "VectorModule.cs"
                    bool csharp2cuda_temp_202 = mathblocks_vector_geometric_mean_value(a, csharp2cuda_temp_200, result, csharp2cuda_temp_201);
#line 595 "VectorModule.cs"
                    csharp2cuda_temp_199 = (!(csharp2cuda_temp_202));
                }
                else
                {
#line 595 "VectorModule.cs"
                    csharp2cuda_temp_199 = true;
                }
#line 594 "VectorModule.cs"
                csharp2cuda_temp_197 = csharp2cuda_temp_199;
            }
            else
            {
#line 594 "VectorModule.cs"
                csharp2cuda_temp_197 = false;
            }
            if (csharp2cuda_temp_197)
            {
#line 597 "VectorModule.cs"
#line 597 "VectorModule.cs"
                int* csharp2cuda_temp_203 = &((output)->valid);
                (*(csharp2cuda_temp_203) = 0);
            }
#line 598 "VectorModule.cs"
            break;
#line 599 "VectorModule.cs"
        case 16:
#line 600 "VectorModule.cs"
            if (((thread) == (0)))
#line 601 "VectorModule.cs"
            {
#line 602 "VectorModule.cs"
                int index = 0;
#line 603 "VectorModule.cs"
#line 603 "VectorModule.cs"
                float csharp2cuda_temp_204 = (second)->scalar_value;
#line 603 "VectorModule.cs"
                int* csharp2cuda_temp_205 = &(index);
#line 603 "VectorModule.cs"
                bool csharp2cuda_temp_206 = mathblocks_nonnegative_integer(csharp2cuda_temp_204, csharp2cuda_temp_205);
#line 603 "VectorModule.cs"
                bool csharp2cuda_temp_207;
#line 603 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_206))))
                {
#line 603 "VectorModule.cs"
                    int csharp2cuda_temp_208 = (first)->count;
#line 603 "VectorModule.cs"
                    csharp2cuda_temp_207 = ((index) >= (csharp2cuda_temp_208));
                }
                else
                {
#line 603 "VectorModule.cs"
                    csharp2cuda_temp_207 = true;
                }
                if (csharp2cuda_temp_207)
                {
#line 604 "VectorModule.cs"
#line 604 "VectorModule.cs"
                    int* csharp2cuda_temp_209 = &((output)->valid);
                    (*(csharp2cuda_temp_209) = 0);
                }
                else
                {
#line 606 "VectorModule.cs"
#line 606 "VectorModule.cs"
                    float* csharp2cuda_temp_210 = &((output)->scalar_value);
#line 606 "VectorModule.cs"
                    float csharp2cuda_temp_211 = (a)[index];
                    (*(csharp2cuda_temp_210) = csharp2cuda_temp_211);
                }
            }
#line 608 "VectorModule.cs"
            break;
#line 609 "VectorModule.cs"
        case 17:
        case 18:
#line 611 "VectorModule.cs"
            if (((thread) == (0)))
#line 612 "VectorModule.cs"
            {
#line 613 "VectorModule.cs"
                float csharp2cuda_temp_212;
#line 613 "VectorModule.cs"
                if (((opcode) == (17)))
                {
#line 614 "VectorModule.cs"
                    int csharp2cuda_temp_213 = (first)->count;
#line 613 "VectorModule.cs"
                    csharp2cuda_temp_212 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_213);
                }
                else
                {
#line 615 "VectorModule.cs"
                    int csharp2cuda_temp_214 = (first)->count;
#line 615 "VectorModule.cs"
                    float csharp2cuda_temp_215 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_214);
#line 613 "VectorModule.cs"
                    csharp2cuda_temp_212 = mathblocks_square_root(csharp2cuda_temp_215);
                }
#line 613 "VectorModule.cs"
                float norm = csharp2cuda_temp_212;
#line 616 "VectorModule.cs"
#line 616 "VectorModule.cs"
                float* csharp2cuda_temp_216 = &((output)->scalar_value);
                (*(csharp2cuda_temp_216) = norm);
#line 617 "VectorModule.cs"
                if ((!(isfinite(norm))))
                {
#line 617 "VectorModule.cs"
#line 617 "VectorModule.cs"
                    int* csharp2cuda_temp_217 = &((output)->valid);
                    (*(csharp2cuda_temp_217) = 0);
                }
            }
#line 619 "VectorModule.cs"
            break;
#line 620 "VectorModule.cs"
        case 19:
#line 621 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 621 "VectorModule.cs"
#line 621 "VectorModule.cs"
                float* csharp2cuda_temp_218 = &((output)->scalar_value);
#line 621 "VectorModule.cs"
                int csharp2cuda_temp_219 = (first)->count;
                (*(csharp2cuda_temp_218) = ((float)(csharp2cuda_temp_219)));
            }
#line 622 "VectorModule.cs"
            break;
#line 623 "VectorModule.cs"
        case 21:
#line 624 "VectorModule.cs"
            if (((thread) == (0)))
#line 625 "VectorModule.cs"
            {
#line 626 "VectorModule.cs"
                int count = 0;
#line 627 "VectorModule.cs"
#line 627 "VectorModule.cs"
                float csharp2cuda_temp_220 = (third)->scalar_value;
#line 627 "VectorModule.cs"
                int* csharp2cuda_temp_221 = &(count);
#line 627 "VectorModule.cs"
                bool csharp2cuda_temp_222 = mathblocks_nonnegative_integer(csharp2cuda_temp_220, csharp2cuda_temp_221);
#line 627 "VectorModule.cs"
                bool csharp2cuda_temp_223;
#line 627 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_222))))
                {
#line 627 "VectorModule.cs"
                    csharp2cuda_temp_223 = ((count) <= (0));
                }
                else
                {
#line 627 "VectorModule.cs"
                    csharp2cuda_temp_223 = true;
                }
#line 627 "VectorModule.cs"
                bool csharp2cuda_temp_224;
#line 627 "VectorModule.cs"
                if (!(csharp2cuda_temp_223))
                {
#line 627 "VectorModule.cs"
                    csharp2cuda_temp_224 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 627 "VectorModule.cs"
                    csharp2cuda_temp_224 = true;
                }
                if (csharp2cuda_temp_224)
                {
#line 628 "VectorModule.cs"
#line 628 "VectorModule.cs"
                    int* csharp2cuda_temp_225 = &((output)->valid);
                    (*(csharp2cuda_temp_225) = 0);
                }
                else
                {
#line 630 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 632 "VectorModule.cs"
            __syncthreads();
#line 633 "VectorModule.cs"
            if ((output)->valid)
#line 634 "VectorModule.cs"
            {
#line 635 "VectorModule.cs"
                float start = (first)->scalar_value;
#line 636 "VectorModule.cs"
                float end = (second)->scalar_value;
#line 637 "VectorModule.cs"
                int csharp2cuda_temp_226 = (output)->count;
#line 637 "VectorModule.cs"
                float csharp2cuda_temp_227;
#line 637 "VectorModule.cs"
                if (((csharp2cuda_temp_226) == (1)))
                {
#line 637 "VectorModule.cs"
                    csharp2cuda_temp_227 = 0.0f;
                }
                else
                {
#line 637 "VectorModule.cs"
                    int csharp2cuda_temp_228 = (output)->count;
#line 637 "VectorModule.cs"
                    csharp2cuda_temp_227 = __fdiv_rn(__fsub_rn(end, start), ((float)(csharp2cuda_i32_sub(csharp2cuda_temp_228, 1))));
                }
#line 637 "VectorModule.cs"
                float step = csharp2cuda_temp_227;
#line 638 "VectorModule.cs"
                {
#line 638 "VectorModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 638 "VectorModule.cs"
                        int csharp2cuda_temp_231 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_231))))
                            break;
#line 639 "VectorModule.cs"
                        {
#line 641 "VectorModule.cs"
#line 641 "VectorModule.cs"
                            float* csharp2cuda_temp_232 = &((result)[index]);
#line 641 "VectorModule.cs"
                            int csharp2cuda_temp_233 = (output)->count;
#line 641 "VectorModule.cs"
                            float csharp2cuda_temp_234;
#line 641 "VectorModule.cs"
                            if (((csharp2cuda_temp_233) == (1)))
                            {
#line 641 "VectorModule.cs"
                                csharp2cuda_temp_234 = start;
                            }
                            else
                            {
#line 641 "VectorModule.cs"
                                int csharp2cuda_temp_235 = (output)->count;
#line 641 "VectorModule.cs"
                                float csharp2cuda_temp_236;
#line 641 "VectorModule.cs"
                                if (((index) == (csharp2cuda_i32_sub(csharp2cuda_temp_235, 1))))
                                {
#line 641 "VectorModule.cs"
                                    csharp2cuda_temp_236 = end;
                                }
                                else
                                {
#line 641 "VectorModule.cs"
                                    csharp2cuda_temp_236 = __fadd_rn(start, __fmul_rn(step, ((float)(index))));
                                }
#line 641 "VectorModule.cs"
                                csharp2cuda_temp_234 = csharp2cuda_temp_236;
                            }
                            (*(csharp2cuda_temp_232) = csharp2cuda_temp_234);
#line 642 "VectorModule.cs"
#line 642 "VectorModule.cs"
                            float csharp2cuda_temp_237 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_237))))
                            {
#line 642 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 638 "VectorModule.cs"
                        int* csharp2cuda_temp_229 = &(index);
#line 638 "VectorModule.cs"
                        int csharp2cuda_temp_230 = *(csharp2cuda_temp_229);
                        (*(csharp2cuda_temp_229) = csharp2cuda_i32_add(csharp2cuda_temp_230, blockDim.x));
                    }
                }
            }
#line 645 "VectorModule.cs"
            break;
#line 646 "VectorModule.cs"
        case 22:
        case 25:
#line 648 "VectorModule.cs"
            if (((thread) == (0)))
#line 649 "VectorModule.cs"
            {
#line 650 "VectorModule.cs"
#line 650 "VectorModule.cs"
                int csharp2cuda_temp_238 = (first)->count;
                if (((csharp2cuda_temp_238) <= (0)))
#line 651 "VectorModule.cs"
                {
#line 652 "VectorModule.cs"
#line 652 "VectorModule.cs"
                    int* csharp2cuda_temp_239 = &((output)->valid);
                    (*(csharp2cuda_temp_239) = 0);
#line 653 "VectorModule.cs"
                    break;
                }
#line 655 "VectorModule.cs"
                float selected = (a)[0];
#line 656 "VectorModule.cs"
                {
#line 656 "VectorModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 656 "VectorModule.cs"
                        int csharp2cuda_temp_241 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_241))))
                            break;
#line 657 "VectorModule.cs"
#line 657 "VectorModule.cs"
                        float* csharp2cuda_temp_242 = &(selected);
#line 657 "VectorModule.cs"
                        float csharp2cuda_temp_243;
#line 657 "VectorModule.cs"
                        if (((opcode) == (22)))
                        {
#line 658 "VectorModule.cs"
                            float csharp2cuda_temp_244 = (a)[index];
#line 657 "VectorModule.cs"
                            csharp2cuda_temp_243 = mathblocks_maximum(selected, csharp2cuda_temp_244);
                        }
                        else
                        {
#line 659 "VectorModule.cs"
                            float csharp2cuda_temp_245 = (a)[index];
#line 657 "VectorModule.cs"
                            csharp2cuda_temp_243 = mathblocks_minimum(selected, csharp2cuda_temp_245);
                        }
                        (*(csharp2cuda_temp_242) = csharp2cuda_temp_243);
#line 656 "VectorModule.cs"
                        int* csharp2cuda_temp_240 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_240));
                    }
                }
#line 660 "VectorModule.cs"
#line 660 "VectorModule.cs"
                float* csharp2cuda_temp_246 = &((output)->scalar_value);
                (*(csharp2cuda_temp_246) = selected);
            }
#line 662 "VectorModule.cs"
            break;
#line 663 "VectorModule.cs"
        case 23:
        case 48:
#line 665 "VectorModule.cs"
            if (((thread) == (0)))
#line 666 "VectorModule.cs"
            {
#line 667 "VectorModule.cs"
                int csharp2cuda_temp_247 = (first)->count;
#line 667 "VectorModule.cs"
                float sum = mathblocks_compensated_sum(a, csharp2cuda_temp_247);
#line 668 "VectorModule.cs"
#line 668 "VectorModule.cs"
                float* csharp2cuda_temp_248 = &((output)->scalar_value);
#line 668 "VectorModule.cs"
                float csharp2cuda_temp_249;
#line 668 "VectorModule.cs"
                if (((opcode) == (23)))
                {
#line 668 "VectorModule.cs"
                    int csharp2cuda_temp_250 = (first)->count;
#line 668 "VectorModule.cs"
                    csharp2cuda_temp_249 = __fdiv_rn(sum, ((float)(csharp2cuda_temp_250)));
                }
                else
                {
#line 668 "VectorModule.cs"
                    csharp2cuda_temp_249 = sum;
                }
                (*(csharp2cuda_temp_248) = csharp2cuda_temp_249);
#line 669 "VectorModule.cs"
#line 669 "VectorModule.cs"
                float csharp2cuda_temp_251 = (output)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_251))))
                {
#line 669 "VectorModule.cs"
#line 669 "VectorModule.cs"
                    int* csharp2cuda_temp_252 = &((output)->valid);
                    (*(csharp2cuda_temp_252) = 0);
                }
            }
#line 671 "VectorModule.cs"
            break;
#line 672 "VectorModule.cs"
        case 24:
        case 35:
#line 674 "VectorModule.cs"
            if (((thread) == (0)))
#line 675 "VectorModule.cs"
            {
#line 676 "VectorModule.cs"
                float csharp2cuda_temp_253;
#line 676 "VectorModule.cs"
                if (((opcode) == (24)))
                {
#line 676 "VectorModule.cs"
                    csharp2cuda_temp_253 = 0.5f;
                }
                else
                {
#line 676 "VectorModule.cs"
                    csharp2cuda_temp_253 = (second)->scalar_value;
                }
#line 676 "VectorModule.cs"
                float probability = csharp2cuda_temp_253;
#line 677 "VectorModule.cs"
#line 677 "VectorModule.cs"
                int csharp2cuda_temp_254 = (first)->count;
#line 677 "VectorModule.cs"
                bool csharp2cuda_temp_255;
#line 677 "VectorModule.cs"
                if (!(((csharp2cuda_temp_254) <= (0))))
                {
#line 677 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_256 = (output)->scratch_pointer;
#line 677 "VectorModule.cs"
                    csharp2cuda_temp_255 = ((csharp2cuda_temp_256) == (((unsigned long long)(0))));
                }
                else
                {
#line 677 "VectorModule.cs"
                    csharp2cuda_temp_255 = true;
                }
#line 677 "VectorModule.cs"
                bool csharp2cuda_temp_257;
#line 677 "VectorModule.cs"
                if (!(csharp2cuda_temp_255))
                {
#line 677 "VectorModule.cs"
                    csharp2cuda_temp_257 = ((probability) < (0.0f));
                }
                else
                {
#line 677 "VectorModule.cs"
                    csharp2cuda_temp_257 = true;
                }
#line 677 "VectorModule.cs"
                bool csharp2cuda_temp_258;
#line 677 "VectorModule.cs"
                if (!(csharp2cuda_temp_257))
                {
#line 677 "VectorModule.cs"
                    csharp2cuda_temp_258 = ((probability) > (1.0f));
                }
                else
                {
#line 677 "VectorModule.cs"
                    csharp2cuda_temp_258 = true;
                }
                if (csharp2cuda_temp_258)
                {
#line 679 "VectorModule.cs"
#line 679 "VectorModule.cs"
                    int* csharp2cuda_temp_259 = &((output)->valid);
                    (*(csharp2cuda_temp_259) = 0);
                }
                else
#line 681 "VectorModule.cs"
                {
#line 682 "VectorModule.cs"
#line 682 "VectorModule.cs"
                    float* csharp2cuda_temp_260 = &((output)->scalar_value);
#line 682 "VectorModule.cs"
                    float csharp2cuda_temp_261 = mathblocks_quantile(first, output, probability);
                    (*(csharp2cuda_temp_260) = csharp2cuda_temp_261);
#line 683 "VectorModule.cs"
#line 683 "VectorModule.cs"
                    float csharp2cuda_temp_262 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_262))))
                    {
#line 683 "VectorModule.cs"
#line 683 "VectorModule.cs"
                        int* csharp2cuda_temp_263 = &((output)->valid);
                        (*(csharp2cuda_temp_263) = 0);
                    }
                }
            }
#line 686 "VectorModule.cs"
            break;
#line 687 "VectorModule.cs"
        case 28:
        case 29:
#line 689 "VectorModule.cs"
            if (((thread) == (0)))
#line 690 "VectorModule.cs"
            {
#line 691 "VectorModule.cs"
#line 691 "VectorModule.cs"
                int csharp2cuda_temp_264 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_264);
#line 692 "VectorModule.cs"
#line 692 "VectorModule.cs"
                float* csharp2cuda_temp_265 = &((output)->scalar_value);
#line 692 "VectorModule.cs"
                float csharp2cuda_temp_266;
#line 692 "VectorModule.cs"
                if (((opcode) == (28)))
                {
#line 693 "VectorModule.cs"
                    int csharp2cuda_temp_267 = (first)->count;
#line 692 "VectorModule.cs"
                    csharp2cuda_temp_266 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_267);
                }
                else
                {
#line 694 "VectorModule.cs"
                    int csharp2cuda_temp_268 = (first)->count;
#line 694 "VectorModule.cs"
                    float csharp2cuda_temp_269 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_268);
#line 692 "VectorModule.cs"
                    csharp2cuda_temp_266 = mathblocks_square_root(csharp2cuda_temp_269);
                }
                (*(csharp2cuda_temp_265) = csharp2cuda_temp_266);
            }
#line 699 "VectorModule.cs"
            __syncthreads();
#line 700 "VectorModule.cs"
            {
#line 700 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 700 "VectorModule.cs"
                    bool csharp2cuda_temp_272 = (output)->valid;
#line 700 "VectorModule.cs"
                    bool csharp2cuda_temp_273;
#line 700 "VectorModule.cs"
                    if (csharp2cuda_temp_272)
                    {
#line 700 "VectorModule.cs"
                        int csharp2cuda_temp_274 = (first)->count;
#line 700 "VectorModule.cs"
                        csharp2cuda_temp_273 = ((index) < (csharp2cuda_temp_274));
                    }
                    else
                    {
#line 700 "VectorModule.cs"
                        csharp2cuda_temp_273 = false;
                    }
                    if (!(csharp2cuda_temp_273))
                        break;
#line 701 "VectorModule.cs"
                    {
#line 702 "VectorModule.cs"
#line 702 "VectorModule.cs"
                        float* csharp2cuda_temp_275 = &((result)[index]);
#line 702 "VectorModule.cs"
                        float csharp2cuda_temp_276 = (a)[index];
#line 702 "VectorModule.cs"
                        float csharp2cuda_temp_277 = (output)->scalar_value;
#line 702 "VectorModule.cs"
                        float csharp2cuda_temp_278 = __fdiv_rn(1.0f, csharp2cuda_temp_277);
                        (*(csharp2cuda_temp_275) = __fmul_rn(csharp2cuda_temp_276, csharp2cuda_temp_278));
#line 703 "VectorModule.cs"
#line 703 "VectorModule.cs"
                        float csharp2cuda_temp_279 = (a)[index];
#line 703 "VectorModule.cs"
                        bool csharp2cuda_temp_280;
#line 703 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_279)))))
                        {
#line 703 "VectorModule.cs"
                            float csharp2cuda_temp_281 = (result)[index];
#line 703 "VectorModule.cs"
                            csharp2cuda_temp_280 = (!(isfinite(csharp2cuda_temp_281)));
                        }
                        else
                        {
#line 703 "VectorModule.cs"
                            csharp2cuda_temp_280 = true;
                        }
                        if (csharp2cuda_temp_280)
                        {
#line 703 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 700 "VectorModule.cs"
                    int* csharp2cuda_temp_270 = &(index);
#line 700 "VectorModule.cs"
                    int csharp2cuda_temp_271 = *(csharp2cuda_temp_270);
                    (*(csharp2cuda_temp_270) = csharp2cuda_i32_add(csharp2cuda_temp_271, blockDim.x));
                }
            }
#line 705 "VectorModule.cs"
            break;
#line 706 "VectorModule.cs"
        case 30:
#line 707 "VectorModule.cs"
            if (((thread) == (0)))
#line 708 "VectorModule.cs"
            {
#line 709 "VectorModule.cs"
                mathblocks_set_vector_shape(output, 2);
#line 710 "VectorModule.cs"
                if ((output)->valid)
#line 711 "VectorModule.cs"
                {
#line 712 "VectorModule.cs"
#line 712 "VectorModule.cs"
                    float* csharp2cuda_temp_282 = &((result)[0]);
#line 712 "VectorModule.cs"
                    float csharp2cuda_temp_283 = (first)->scalar_value;
                    (*(csharp2cuda_temp_282) = csharp2cuda_temp_283);
#line 713 "VectorModule.cs"
#line 713 "VectorModule.cs"
                    float* csharp2cuda_temp_284 = &((result)[1]);
#line 713 "VectorModule.cs"
                    float csharp2cuda_temp_285 = (second)->scalar_value;
                    (*(csharp2cuda_temp_284) = csharp2cuda_temp_285);
                }
            }
#line 716 "VectorModule.cs"
            break;
#line 717 "VectorModule.cs"
        case 31:
        case 41:
        case 45:
#line 720 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 720 "VectorModule.cs"
#line 720 "VectorModule.cs"
                int csharp2cuda_temp_286 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_286);
            }
#line 721 "VectorModule.cs"
            __syncthreads();
#line 722 "VectorModule.cs"
            {
#line 722 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 722 "VectorModule.cs"
                    bool csharp2cuda_temp_289 = (output)->valid;
#line 722 "VectorModule.cs"
                    bool csharp2cuda_temp_290;
#line 722 "VectorModule.cs"
                    if (csharp2cuda_temp_289)
                    {
#line 722 "VectorModule.cs"
                        int csharp2cuda_temp_291 = (first)->count;
#line 722 "VectorModule.cs"
                        csharp2cuda_temp_290 = ((index) < (csharp2cuda_temp_291));
                    }
                    else
                    {
#line 722 "VectorModule.cs"
                        csharp2cuda_temp_290 = false;
                    }
                    if (!(csharp2cuda_temp_290))
                        break;
#line 723 "VectorModule.cs"
                    {
#line 724 "VectorModule.cs"
                        float csharp2cuda_temp_292;
#line 724 "VectorModule.cs"
                        if (((opcode) == (31)))
                        {
#line 724 "VectorModule.cs"
                            float csharp2cuda_temp_293 = (a)[index];
#line 724 "VectorModule.cs"
                            csharp2cuda_temp_292 = mathblocks_maximum(csharp2cuda_temp_293, 0.0f);
                        }
                        else
                        {
#line 725 "VectorModule.cs"
                            float csharp2cuda_temp_294;
#line 725 "VectorModule.cs"
                            if (((opcode) == (41)))
                            {
#line 725 "VectorModule.cs"
                                float csharp2cuda_temp_295 = (a)[index];
#line 725 "VectorModule.cs"
                                float csharp2cuda_temp_296 = (a)[index];
#line 725 "VectorModule.cs"
                                csharp2cuda_temp_294 = ((float)(csharp2cuda_i32_sub(((((csharp2cuda_temp_295) > (0.0f))) ? 1 : 0), ((((csharp2cuda_temp_296) < (0.0f))) ? 1 : 0))));
                            }
                            else
                            {
#line 726 "VectorModule.cs"
                                float csharp2cuda_temp_297 = (a)[index];
#line 726 "VectorModule.cs"
                                float csharp2cuda_temp_298 = (a)[index];
#line 725 "VectorModule.cs"
                                csharp2cuda_temp_294 = __fmul_rn(csharp2cuda_temp_297, csharp2cuda_temp_298);
                            }
#line 724 "VectorModule.cs"
                            csharp2cuda_temp_292 = csharp2cuda_temp_294;
                        }
#line 724 "VectorModule.cs"
                        float value = csharp2cuda_temp_292;
#line 727 "VectorModule.cs"
#line 727 "VectorModule.cs"
                        float* csharp2cuda_temp_299 = &((result)[index]);
                        (*(csharp2cuda_temp_299) = value);
#line 728 "VectorModule.cs"
#line 728 "VectorModule.cs"
                        float csharp2cuda_temp_300 = (a)[index];
#line 728 "VectorModule.cs"
                        bool csharp2cuda_temp_301;
#line 728 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_300)))))
                        {
#line 728 "VectorModule.cs"
                            csharp2cuda_temp_301 = (!(isfinite(value)));
                        }
                        else
                        {
#line 728 "VectorModule.cs"
                            csharp2cuda_temp_301 = true;
                        }
                        if (csharp2cuda_temp_301)
                        {
#line 728 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 722 "VectorModule.cs"
                    int* csharp2cuda_temp_287 = &(index);
#line 722 "VectorModule.cs"
                    int csharp2cuda_temp_288 = *(csharp2cuda_temp_287);
                    (*(csharp2cuda_temp_287) = csharp2cuda_i32_add(csharp2cuda_temp_288, blockDim.x));
                }
            }
#line 730 "VectorModule.cs"
            break;
#line 731 "VectorModule.cs"
        case 32:
#line 732 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 732 "VectorModule.cs"
#line 732 "VectorModule.cs"
                int csharp2cuda_temp_302 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_302);
            }
#line 733 "VectorModule.cs"
            __syncthreads();
#line 734 "VectorModule.cs"
            {
#line 734 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 734 "VectorModule.cs"
                    bool csharp2cuda_temp_305 = (output)->valid;
#line 734 "VectorModule.cs"
                    bool csharp2cuda_temp_306;
#line 734 "VectorModule.cs"
                    if (csharp2cuda_temp_305)
                    {
#line 734 "VectorModule.cs"
                        int csharp2cuda_temp_307 = (first)->count;
#line 734 "VectorModule.cs"
                        csharp2cuda_temp_306 = ((index) < (csharp2cuda_temp_307));
                    }
                    else
                    {
#line 734 "VectorModule.cs"
                        csharp2cuda_temp_306 = false;
                    }
                    if (!(csharp2cuda_temp_306))
                        break;
#line 735 "VectorModule.cs"
                    {
#line 736 "VectorModule.cs"
#line 736 "VectorModule.cs"
                        float* csharp2cuda_temp_308 = &((result)[index]);
#line 736 "VectorModule.cs"
                        float csharp2cuda_temp_309 = (a)[index];
#line 736 "VectorModule.cs"
                        float csharp2cuda_temp_310 = (second)->scalar_value;
                        (*(csharp2cuda_temp_308) = mathblocks_power(csharp2cuda_temp_309, csharp2cuda_temp_310));
#line 737 "VectorModule.cs"
#line 737 "VectorModule.cs"
                        float csharp2cuda_temp_311 = (a)[index];
#line 737 "VectorModule.cs"
                        bool csharp2cuda_temp_312;
#line 737 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_311)))))
                        {
#line 737 "VectorModule.cs"
                            float csharp2cuda_temp_313 = (result)[index];
#line 737 "VectorModule.cs"
                            csharp2cuda_temp_312 = (!(isfinite(csharp2cuda_temp_313)));
                        }
                        else
                        {
#line 737 "VectorModule.cs"
                            csharp2cuda_temp_312 = true;
                        }
                        if (csharp2cuda_temp_312)
                        {
#line 737 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 734 "VectorModule.cs"
                    int* csharp2cuda_temp_303 = &(index);
#line 734 "VectorModule.cs"
                    int csharp2cuda_temp_304 = *(csharp2cuda_temp_303);
                    (*(csharp2cuda_temp_303) = csharp2cuda_i32_add(csharp2cuda_temp_304, blockDim.x));
                }
            }
#line 739 "VectorModule.cs"
            break;
#line 740 "VectorModule.cs"
        case 33:
#line 741 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 741 "VectorModule.cs"
#line 741 "VectorModule.cs"
                int csharp2cuda_temp_314 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_314, 1));
            }
#line 742 "VectorModule.cs"
            __syncthreads();
#line 743 "VectorModule.cs"
#line 743 "VectorModule.cs"
            bool csharp2cuda_temp_315;
#line 743 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 743 "VectorModule.cs"
                csharp2cuda_temp_315 = (output)->valid;
            }
            else
            {
#line 743 "VectorModule.cs"
                csharp2cuda_temp_315 = false;
            }
            if (csharp2cuda_temp_315)
#line 744 "VectorModule.cs"
            {
#line 745 "VectorModule.cs"
#line 745 "VectorModule.cs"
                float* csharp2cuda_temp_316 = &((result)[0]);
#line 745 "VectorModule.cs"
                float csharp2cuda_temp_317 = (second)->scalar_value;
                (*(csharp2cuda_temp_316) = csharp2cuda_temp_317);
#line 746 "VectorModule.cs"
#line 746 "VectorModule.cs"
                float csharp2cuda_temp_318 = (second)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_318))))
                {
#line 746 "VectorModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 748 "VectorModule.cs"
            {
#line 748 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 748 "VectorModule.cs"
                    bool csharp2cuda_temp_321 = (output)->valid;
#line 748 "VectorModule.cs"
                    bool csharp2cuda_temp_322;
#line 748 "VectorModule.cs"
                    if (csharp2cuda_temp_321)
                    {
#line 748 "VectorModule.cs"
                        int csharp2cuda_temp_323 = (first)->count;
#line 748 "VectorModule.cs"
                        csharp2cuda_temp_322 = ((index) < (csharp2cuda_temp_323));
                    }
                    else
                    {
#line 748 "VectorModule.cs"
                        csharp2cuda_temp_322 = false;
                    }
                    if (!(csharp2cuda_temp_322))
                        break;
#line 749 "VectorModule.cs"
                    {
#line 750 "VectorModule.cs"
#line 750 "VectorModule.cs"
                        float* csharp2cuda_temp_324 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 750 "VectorModule.cs"
                        float csharp2cuda_temp_325 = (a)[index];
                        (*(csharp2cuda_temp_324) = csharp2cuda_temp_325);
#line 751 "VectorModule.cs"
#line 751 "VectorModule.cs"
                        float csharp2cuda_temp_326 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_326))))
                        {
#line 751 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 748 "VectorModule.cs"
                    int* csharp2cuda_temp_319 = &(index);
#line 748 "VectorModule.cs"
                    int csharp2cuda_temp_320 = *(csharp2cuda_temp_319);
                    (*(csharp2cuda_temp_319) = csharp2cuda_i32_add(csharp2cuda_temp_320, blockDim.x));
                }
            }
#line 753 "VectorModule.cs"
            break;
#line 754 "VectorModule.cs"
        case 34:
#line 755 "VectorModule.cs"
            if (((thread) == (0)))
#line 756 "VectorModule.cs"
            {
#line 757 "VectorModule.cs"
                float product = 1.0f;
#line 758 "VectorModule.cs"
                {
#line 758 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 758 "VectorModule.cs"
                        int csharp2cuda_temp_328 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_328))))
                            break;
#line 758 "VectorModule.cs"
#line 758 "VectorModule.cs"
                        float* csharp2cuda_temp_329 = &(product);
#line 758 "VectorModule.cs"
                        float csharp2cuda_temp_330 = *(csharp2cuda_temp_329);
#line 758 "VectorModule.cs"
                        float csharp2cuda_temp_331 = (a)[index];
                        (*(csharp2cuda_temp_329) = __fmul_rn(csharp2cuda_temp_330, csharp2cuda_temp_331));
#line 758 "VectorModule.cs"
                        int* csharp2cuda_temp_327 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_327));
                    }
                }
#line 759 "VectorModule.cs"
#line 759 "VectorModule.cs"
                float* csharp2cuda_temp_332 = &((output)->scalar_value);
                (*(csharp2cuda_temp_332) = product);
#line 760 "VectorModule.cs"
                if ((!(isfinite(product))))
                {
#line 760 "VectorModule.cs"
#line 760 "VectorModule.cs"
                    int* csharp2cuda_temp_333 = &((output)->valid);
                    (*(csharp2cuda_temp_333) = 0);
                }
            }
#line 762 "VectorModule.cs"
            break;
#line 763 "VectorModule.cs"
        case 36:
#line 764 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 764 "VectorModule.cs"
#line 764 "VectorModule.cs"
                int csharp2cuda_temp_334 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_334);
            }
#line 765 "VectorModule.cs"
            __syncthreads();
#line 766 "VectorModule.cs"
            {
#line 766 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 766 "VectorModule.cs"
                    bool csharp2cuda_temp_337 = (output)->valid;
#line 766 "VectorModule.cs"
                    bool csharp2cuda_temp_338;
#line 766 "VectorModule.cs"
                    if (csharp2cuda_temp_337)
                    {
#line 766 "VectorModule.cs"
                        int csharp2cuda_temp_339 = (first)->count;
#line 766 "VectorModule.cs"
                        csharp2cuda_temp_338 = ((index) < (csharp2cuda_temp_339));
                    }
                    else
                    {
#line 766 "VectorModule.cs"
                        csharp2cuda_temp_338 = false;
                    }
                    if (!(csharp2cuda_temp_338))
                        break;
#line 767 "VectorModule.cs"
                    {
#line 770 "VectorModule.cs"
#line 770 "VectorModule.cs"
                        float* csharp2cuda_temp_340 = &((result)[index]);
#line 770 "VectorModule.cs"
                        int csharp2cuda_temp_341 = (first)->count;
#line 770 "VectorModule.cs"
                        float csharp2cuda_temp_342 = mathblocks_vector_rank_at(a, csharp2cuda_temp_341, index);
                        (*(csharp2cuda_temp_340) = csharp2cuda_temp_342);
#line 771 "VectorModule.cs"
#line 771 "VectorModule.cs"
                        float csharp2cuda_temp_343 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_343))))
                        {
#line 771 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 766 "VectorModule.cs"
                    int* csharp2cuda_temp_335 = &(index);
#line 766 "VectorModule.cs"
                    int csharp2cuda_temp_336 = *(csharp2cuda_temp_335);
                    (*(csharp2cuda_temp_335) = csharp2cuda_i32_add(csharp2cuda_temp_336, blockDim.x));
                }
            }
#line 773 "VectorModule.cs"
            break;
#line 774 "VectorModule.cs"
        case 37:
#line 775 "VectorModule.cs"
            if (((thread) == (0)))
#line 776 "VectorModule.cs"
            {
#line 777 "VectorModule.cs"
                int count = 0;
#line 778 "VectorModule.cs"
#line 778 "VectorModule.cs"
                float csharp2cuda_temp_344 = (second)->scalar_value;
#line 778 "VectorModule.cs"
                int* csharp2cuda_temp_345 = &(count);
#line 778 "VectorModule.cs"
                bool csharp2cuda_temp_346 = mathblocks_nonnegative_integer(csharp2cuda_temp_344, csharp2cuda_temp_345);
#line 778 "VectorModule.cs"
                bool csharp2cuda_temp_347;
#line 778 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_346))))
                {
#line 778 "VectorModule.cs"
                    csharp2cuda_temp_347 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 778 "VectorModule.cs"
                    csharp2cuda_temp_347 = true;
                }
                if (csharp2cuda_temp_347)
                {
#line 779 "VectorModule.cs"
#line 779 "VectorModule.cs"
                    int* csharp2cuda_temp_348 = &((output)->valid);
                    (*(csharp2cuda_temp_348) = 0);
                }
                else
                {
#line 781 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 783 "VectorModule.cs"
            __syncthreads();
#line 784 "VectorModule.cs"
            {
#line 784 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 784 "VectorModule.cs"
                    bool csharp2cuda_temp_351 = (output)->valid;
#line 784 "VectorModule.cs"
                    bool csharp2cuda_temp_352;
#line 784 "VectorModule.cs"
                    if (csharp2cuda_temp_351)
                    {
#line 784 "VectorModule.cs"
                        int csharp2cuda_temp_353 = (output)->count;
#line 784 "VectorModule.cs"
                        csharp2cuda_temp_352 = ((index) < (csharp2cuda_temp_353));
                    }
                    else
                    {
#line 784 "VectorModule.cs"
                        csharp2cuda_temp_352 = false;
                    }
                    if (!(csharp2cuda_temp_352))
                        break;
#line 785 "VectorModule.cs"
#line 785 "VectorModule.cs"
                    float* csharp2cuda_temp_354 = &((result)[index]);
#line 785 "VectorModule.cs"
                    float csharp2cuda_temp_355 = (first)->scalar_value;
                    (*(csharp2cuda_temp_354) = csharp2cuda_temp_355);
#line 784 "VectorModule.cs"
                    int* csharp2cuda_temp_349 = &(index);
#line 784 "VectorModule.cs"
                    int csharp2cuda_temp_350 = *(csharp2cuda_temp_349);
                    (*(csharp2cuda_temp_349) = csharp2cuda_i32_add(csharp2cuda_temp_350, blockDim.x));
                }
            }
#line 786 "VectorModule.cs"
            break;
#line 787 "VectorModule.cs"
        case 38:
#line 788 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 788 "VectorModule.cs"
#line 788 "VectorModule.cs"
                int csharp2cuda_temp_356 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_356);
            }
#line 789 "VectorModule.cs"
            __syncthreads();
#line 790 "VectorModule.cs"
            {
#line 790 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 790 "VectorModule.cs"
                    bool csharp2cuda_temp_359 = (output)->valid;
#line 790 "VectorModule.cs"
                    bool csharp2cuda_temp_360;
#line 790 "VectorModule.cs"
                    if (csharp2cuda_temp_359)
                    {
#line 790 "VectorModule.cs"
                        int csharp2cuda_temp_361 = (first)->count;
#line 790 "VectorModule.cs"
                        csharp2cuda_temp_360 = ((index) < (csharp2cuda_temp_361));
                    }
                    else
                    {
#line 790 "VectorModule.cs"
                        csharp2cuda_temp_360 = false;
                    }
                    if (!(csharp2cuda_temp_360))
                        break;
#line 791 "VectorModule.cs"
                    {
#line 792 "VectorModule.cs"
#line 792 "VectorModule.cs"
                        float* csharp2cuda_temp_362 = &((result)[index]);
#line 792 "VectorModule.cs"
                        int csharp2cuda_temp_363 = (first)->count;
#line 792 "VectorModule.cs"
                        float csharp2cuda_temp_364 = (a)[csharp2cuda_i32_sub(csharp2cuda_i32_sub(csharp2cuda_temp_363, index), 1)];
                        (*(csharp2cuda_temp_362) = csharp2cuda_temp_364);
#line 793 "VectorModule.cs"
#line 793 "VectorModule.cs"
                        float csharp2cuda_temp_365 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_365))))
                        {
#line 793 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 790 "VectorModule.cs"
                    int* csharp2cuda_temp_357 = &(index);
#line 790 "VectorModule.cs"
                    int csharp2cuda_temp_358 = *(csharp2cuda_temp_357);
                    (*(csharp2cuda_temp_357) = csharp2cuda_i32_add(csharp2cuda_temp_358, blockDim.x));
                }
            }
#line 795 "VectorModule.cs"
            break;
#line 796 "VectorModule.cs"
        case 39:
#line 797 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 797 "VectorModule.cs"
#line 797 "VectorModule.cs"
                int csharp2cuda_temp_366 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_366);
            }
#line 798 "VectorModule.cs"
            __syncthreads();
#line 799 "VectorModule.cs"
            {
#line 799 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 799 "VectorModule.cs"
                    bool csharp2cuda_temp_369 = (output)->valid;
#line 799 "VectorModule.cs"
                    bool csharp2cuda_temp_370;
#line 799 "VectorModule.cs"
                    if (csharp2cuda_temp_369)
                    {
#line 799 "VectorModule.cs"
                        int csharp2cuda_temp_371 = (first)->count;
#line 799 "VectorModule.cs"
                        csharp2cuda_temp_370 = ((index) < (csharp2cuda_temp_371));
                    }
                    else
                    {
#line 799 "VectorModule.cs"
                        csharp2cuda_temp_370 = false;
                    }
                    if (!(csharp2cuda_temp_370))
                        break;
#line 800 "VectorModule.cs"
                    {
#line 801 "VectorModule.cs"
#line 801 "VectorModule.cs"
                        float* csharp2cuda_temp_372 = &((result)[index]);
#line 801 "VectorModule.cs"
                        float csharp2cuda_temp_373 = (a)[index];
#line 801 "VectorModule.cs"
                        float csharp2cuda_temp_374 = (second)->scalar_value;
                        (*(csharp2cuda_temp_372) = __fmul_rn(csharp2cuda_temp_373, csharp2cuda_temp_374));
#line 803 "VectorModule.cs"
#line 803 "VectorModule.cs"
                        float csharp2cuda_temp_375 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_375))))
                        {
#line 803 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 799 "VectorModule.cs"
                    int* csharp2cuda_temp_367 = &(index);
#line 799 "VectorModule.cs"
                    int csharp2cuda_temp_368 = *(csharp2cuda_temp_367);
                    (*(csharp2cuda_temp_367) = csharp2cuda_i32_add(csharp2cuda_temp_368, blockDim.x));
                }
            }
#line 805 "VectorModule.cs"
            break;
#line 806 "VectorModule.cs"
        case 40:
#line 807 "VectorModule.cs"
            if (((thread) == (0)))
#line 808 "VectorModule.cs"
            {
#line 809 "VectorModule.cs"
#line 809 "VectorModule.cs"
                int csharp2cuda_temp_376 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_376);
#line 810 "VectorModule.cs"
#line 810 "VectorModule.cs"
                int csharp2cuda_temp_377 = (first)->count;
#line 810 "VectorModule.cs"
                int csharp2cuda_temp_378 = (second)->count;
#line 810 "VectorModule.cs"
                bool csharp2cuda_temp_379;
#line 810 "VectorModule.cs"
                if (!(((csharp2cuda_temp_377) != (csharp2cuda_temp_378))))
                {
#line 810 "VectorModule.cs"
                    int csharp2cuda_temp_380 = (first)->count;
#line 810 "VectorModule.cs"
                    int csharp2cuda_temp_381 = (third)->count;
#line 810 "VectorModule.cs"
                    csharp2cuda_temp_379 = ((csharp2cuda_temp_380) != (csharp2cuda_temp_381));
                }
                else
                {
#line 810 "VectorModule.cs"
                    csharp2cuda_temp_379 = true;
                }
                if (csharp2cuda_temp_379)
                {
#line 810 "VectorModule.cs"
#line 810 "VectorModule.cs"
                    int* csharp2cuda_temp_382 = &((output)->valid);
                    (*(csharp2cuda_temp_382) = 0);
                }
            }
#line 812 "VectorModule.cs"
            __syncthreads();
#line 813 "VectorModule.cs"
            {
#line 813 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 813 "VectorModule.cs"
                    bool csharp2cuda_temp_385 = (output)->valid;
#line 813 "VectorModule.cs"
                    bool csharp2cuda_temp_386;
#line 813 "VectorModule.cs"
                    if (csharp2cuda_temp_385)
                    {
#line 813 "VectorModule.cs"
                        int csharp2cuda_temp_387 = (first)->count;
#line 813 "VectorModule.cs"
                        csharp2cuda_temp_386 = ((index) < (csharp2cuda_temp_387));
                    }
                    else
                    {
#line 813 "VectorModule.cs"
                        csharp2cuda_temp_386 = false;
                    }
                    if (!(csharp2cuda_temp_386))
                        break;
#line 814 "VectorModule.cs"
                    {
#line 816 "VectorModule.cs"
#line 816 "VectorModule.cs"
                        float csharp2cuda_temp_388 = (b)[index];
#line 816 "VectorModule.cs"
                        bool csharp2cuda_temp_389;
#line 816 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_388)))))
                        {
#line 816 "VectorModule.cs"
                            float csharp2cuda_temp_390 = (c)[index];
#line 816 "VectorModule.cs"
                            csharp2cuda_temp_389 = (!(isfinite(csharp2cuda_temp_390)));
                        }
                        else
                        {
#line 816 "VectorModule.cs"
                            csharp2cuda_temp_389 = true;
                        }
                        if (csharp2cuda_temp_389)
                        {
#line 816 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 817 "VectorModule.cs"
#line 817 "VectorModule.cs"
                        float* csharp2cuda_temp_391 = &((result)[index]);
#line 817 "VectorModule.cs"
                        bool csharp2cuda_temp_392 = (boolean_a)[index];
#line 817 "VectorModule.cs"
                        float csharp2cuda_temp_393;
#line 817 "VectorModule.cs"
                        if (csharp2cuda_temp_392)
                        {
#line 817 "VectorModule.cs"
                            csharp2cuda_temp_393 = (b)[index];
                        }
                        else
                        {
#line 817 "VectorModule.cs"
                            csharp2cuda_temp_393 = (c)[index];
                        }
                        (*(csharp2cuda_temp_391) = csharp2cuda_temp_393);
                    }
#line 813 "VectorModule.cs"
                    int* csharp2cuda_temp_383 = &(index);
#line 813 "VectorModule.cs"
                    int csharp2cuda_temp_384 = *(csharp2cuda_temp_383);
                    (*(csharp2cuda_temp_383) = csharp2cuda_i32_add(csharp2cuda_temp_384, blockDim.x));
                }
            }
#line 819 "VectorModule.cs"
            break;
#line 820 "VectorModule.cs"
        case 42:
#line 821 "VectorModule.cs"
            if (((thread) == (0)))
#line 822 "VectorModule.cs"
            {
#line 823 "VectorModule.cs"
                int start = 0;
#line 824 "VectorModule.cs"
                int length = 0;
#line 825 "VectorModule.cs"
#line 825 "VectorModule.cs"
                float csharp2cuda_temp_394 = (second)->scalar_value;
#line 825 "VectorModule.cs"
                int* csharp2cuda_temp_395 = &(start);
#line 825 "VectorModule.cs"
                bool csharp2cuda_temp_396 = mathblocks_nonnegative_integer(csharp2cuda_temp_394, csharp2cuda_temp_395);
#line 825 "VectorModule.cs"
                bool csharp2cuda_temp_397;
#line 825 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_396))))
                {
#line 826 "VectorModule.cs"
                    float csharp2cuda_temp_398 = (third)->scalar_value;
#line 826 "VectorModule.cs"
                    int* csharp2cuda_temp_399 = &(length);
#line 826 "VectorModule.cs"
                    bool csharp2cuda_temp_400 = mathblocks_nonnegative_integer(csharp2cuda_temp_398, csharp2cuda_temp_399);
#line 825 "VectorModule.cs"
                    csharp2cuda_temp_397 = (!(csharp2cuda_temp_400));
                }
                else
                {
#line 825 "VectorModule.cs"
                    csharp2cuda_temp_397 = true;
                }
#line 825 "VectorModule.cs"
                bool csharp2cuda_temp_401;
#line 825 "VectorModule.cs"
                if (!(csharp2cuda_temp_397))
                {
#line 827 "VectorModule.cs"
                    int csharp2cuda_temp_402 = (first)->count;
#line 825 "VectorModule.cs"
                    csharp2cuda_temp_401 = ((start) > (csharp2cuda_temp_402));
                }
                else
                {
#line 825 "VectorModule.cs"
                    csharp2cuda_temp_401 = true;
                }
#line 825 "VectorModule.cs"
                bool csharp2cuda_temp_403;
#line 825 "VectorModule.cs"
                if (!(csharp2cuda_temp_401))
                {
#line 827 "VectorModule.cs"
                    int csharp2cuda_temp_404 = (first)->count;
#line 825 "VectorModule.cs"
                    csharp2cuda_temp_403 = ((length) > (csharp2cuda_i32_sub(csharp2cuda_temp_404, start)));
                }
                else
                {
#line 825 "VectorModule.cs"
                    csharp2cuda_temp_403 = true;
                }
                if (csharp2cuda_temp_403)
                {
#line 828 "VectorModule.cs"
#line 828 "VectorModule.cs"
                    int* csharp2cuda_temp_405 = &((output)->valid);
                    (*(csharp2cuda_temp_405) = 0);
                }
                else
                {
#line 830 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, length);
                }
            }
#line 832 "VectorModule.cs"
            __syncthreads();
#line 833 "VectorModule.cs"
            if ((output)->valid)
#line 834 "VectorModule.cs"
            {
#line 835 "VectorModule.cs"
                float csharp2cuda_temp_406 = (second)->scalar_value;
#line 835 "VectorModule.cs"
                int start = csharp2cuda_f64_to_i32(csharp2cuda_temp_406);
#line 836 "VectorModule.cs"
                {
#line 836 "VectorModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 836 "VectorModule.cs"
                        int csharp2cuda_temp_409 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_409))))
                            break;
#line 837 "VectorModule.cs"
                        {
#line 838 "VectorModule.cs"
#line 838 "VectorModule.cs"
                            float* csharp2cuda_temp_410 = &((result)[index]);
#line 838 "VectorModule.cs"
                            float csharp2cuda_temp_411 = (a)[csharp2cuda_i32_add(start, index)];
                            (*(csharp2cuda_temp_410) = csharp2cuda_temp_411);
#line 839 "VectorModule.cs"
#line 839 "VectorModule.cs"
                            float csharp2cuda_temp_412 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_412))))
                            {
#line 839 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 836 "VectorModule.cs"
                        int* csharp2cuda_temp_407 = &(index);
#line 836 "VectorModule.cs"
                        int csharp2cuda_temp_408 = *(csharp2cuda_temp_407);
                        (*(csharp2cuda_temp_407) = csharp2cuda_i32_add(csharp2cuda_temp_408, blockDim.x));
                    }
                }
            }
#line 844 "VectorModule.cs"
            {
#line 844 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 844 "VectorModule.cs"
                    bool csharp2cuda_temp_415 = (output)->valid;
#line 844 "VectorModule.cs"
                    bool csharp2cuda_temp_416;
#line 844 "VectorModule.cs"
                    if (csharp2cuda_temp_415)
                    {
#line 844 "VectorModule.cs"
                        int csharp2cuda_temp_417 = (first)->count;
#line 844 "VectorModule.cs"
                        csharp2cuda_temp_416 = ((index) < (csharp2cuda_temp_417));
                    }
                    else
                    {
#line 844 "VectorModule.cs"
                        csharp2cuda_temp_416 = false;
                    }
                    if (!(csharp2cuda_temp_416))
                        break;
#line 845 "VectorModule.cs"
#line 845 "VectorModule.cs"
                    float csharp2cuda_temp_418 = (a)[index];
                    if ((!(isfinite(csharp2cuda_temp_418))))
                    {
#line 845 "VectorModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
#line 844 "VectorModule.cs"
                    int* csharp2cuda_temp_413 = &(index);
#line 844 "VectorModule.cs"
                    int csharp2cuda_temp_414 = *(csharp2cuda_temp_413);
                    (*(csharp2cuda_temp_413) = csharp2cuda_i32_add(csharp2cuda_temp_414, blockDim.x));
                }
            }
#line 846 "VectorModule.cs"
            break;
#line 847 "VectorModule.cs"
        case 43:
#line 848 "VectorModule.cs"
            if (((thread) == (0)))
#line 849 "VectorModule.cs"
            {
#line 850 "VectorModule.cs"
#line 850 "VectorModule.cs"
                int csharp2cuda_temp_419 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_419);
#line 851 "VectorModule.cs"
                if ((output)->valid)
                {
#line 851 "VectorModule.cs"
                    mathblocks_copy_and_sort(first, output);
                }
            }
#line 853 "VectorModule.cs"
            break;
#line 854 "VectorModule.cs"
        case 46:
#line 855 "VectorModule.cs"
            if (((thread) == (0)))
#line 856 "VectorModule.cs"
            {
#line 857 "VectorModule.cs"
#line 857 "VectorModule.cs"
                int csharp2cuda_temp_420 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_420);
#line 858 "VectorModule.cs"
#line 858 "VectorModule.cs"
                bool csharp2cuda_temp_421 = (output)->valid;
#line 858 "VectorModule.cs"
                bool csharp2cuda_temp_422;
#line 858 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_421))))
                {
#line 858 "VectorModule.cs"
                    int csharp2cuda_temp_423 = (first)->count;
#line 858 "VectorModule.cs"
                    csharp2cuda_temp_422 = ((csharp2cuda_temp_423) <= (0));
                }
                else
                {
#line 858 "VectorModule.cs"
                    csharp2cuda_temp_422 = true;
                }
                if (csharp2cuda_temp_422)
#line 859 "VectorModule.cs"
                {
#line 860 "VectorModule.cs"
#line 860 "VectorModule.cs"
                    int* csharp2cuda_temp_424 = &((output)->valid);
                    (*(csharp2cuda_temp_424) = 0);
#line 861 "VectorModule.cs"
                    break;
                }
#line 863 "VectorModule.cs"
                float mean = 0.0f;
#line 864 "VectorModule.cs"
                float deviation = 0.0f;
#line 865 "VectorModule.cs"
#line 865 "VectorModule.cs"
                int csharp2cuda_temp_425 = (first)->count;
#line 865 "VectorModule.cs"
                float* csharp2cuda_temp_426 = &(mean);
#line 865 "VectorModule.cs"
                float* csharp2cuda_temp_427 = &(deviation);
                mathblocks_vector_standardize_moments(a, csharp2cuda_temp_425, csharp2cuda_temp_426, csharp2cuda_temp_427);
#line 866 "VectorModule.cs"
                {
#line 866 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 866 "VectorModule.cs"
                        int csharp2cuda_temp_429 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_429))))
                            break;
#line 867 "VectorModule.cs"
                        {
#line 868 "VectorModule.cs"
#line 868 "VectorModule.cs"
                            float* csharp2cuda_temp_430 = &((result)[index]);
#line 868 "VectorModule.cs"
                            float csharp2cuda_temp_431 = (a)[index];
#line 868 "VectorModule.cs"
                            float csharp2cuda_temp_432 = __fdiv_rn(__fsub_rn(csharp2cuda_temp_431, mean), deviation);
                            (*(csharp2cuda_temp_430) = csharp2cuda_temp_432);
#line 869 "VectorModule.cs"
#line 869 "VectorModule.cs"
                            float csharp2cuda_temp_433 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_433))))
                            {
#line 869 "VectorModule.cs"
#line 869 "VectorModule.cs"
                                int* csharp2cuda_temp_434 = &((output)->valid);
                                (*(csharp2cuda_temp_434) = 0);
                            }
                        }
#line 866 "VectorModule.cs"
                        int* csharp2cuda_temp_428 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_428));
                    }
                }
            }
#line 872 "VectorModule.cs"
            break;
#line 873 "VectorModule.cs"
        case 49:
#line 874 "VectorModule.cs"
            if (((thread) == (0)))
#line 875 "VectorModule.cs"
            {
#line 876 "VectorModule.cs"
                int count = 0;
#line 877 "VectorModule.cs"
                {
#line 877 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 877 "VectorModule.cs"
                        int csharp2cuda_temp_436 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_436))))
                            break;
#line 878 "VectorModule.cs"
                        {
#line 879 "VectorModule.cs"
                            bool found = false;
#line 880 "VectorModule.cs"
                            {
#line 880 "VectorModule.cs"
                                int prior = 0;
                                while (true)
                                {
                                    if (!(((prior) < (count))))
                                        break;
#line 881 "VectorModule.cs"
#line 881 "VectorModule.cs"
                                    float csharp2cuda_temp_438 = (result)[prior];
#line 881 "VectorModule.cs"
                                    float csharp2cuda_temp_439 = (a)[index];
                                    if (((csharp2cuda_temp_438) == (csharp2cuda_temp_439)))
#line 881 "VectorModule.cs"
                                    {
#line 881 "VectorModule.cs"
#line 881 "VectorModule.cs"
                                        bool* csharp2cuda_temp_440 = &(found);
                                        (*(csharp2cuda_temp_440) = true);
#line 881 "VectorModule.cs"
                                        break;
                                    }
#line 880 "VectorModule.cs"
                                    int* csharp2cuda_temp_437 = &(prior);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_437));
                                }
                            }
#line 882 "VectorModule.cs"
                            if ((!(found)))
                            {
#line 882 "VectorModule.cs"
#line 882 "VectorModule.cs"
                                int* csharp2cuda_temp_441 = &(count);
#line 882 "VectorModule.cs"
                                int csharp2cuda_temp_442 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_441));
#line 882 "VectorModule.cs"
                                float* csharp2cuda_temp_443 = &((result)[csharp2cuda_temp_442]);
#line 882 "VectorModule.cs"
                                float csharp2cuda_temp_444 = (a)[index];
                                (*(csharp2cuda_temp_443) = csharp2cuda_temp_444);
                            }
                        }
#line 877 "VectorModule.cs"
                        int* csharp2cuda_temp_435 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_435));
                    }
                }
#line 884 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 886 "VectorModule.cs"
            break;
#line 887 "VectorModule.cs"
        case 50:
        case 52:
        case 55:
#line 890 "VectorModule.cs"
            {
#line 891 "VectorModule.cs"
                if (((thread) == (0)))
#line 892 "VectorModule.cs"
                {
#line 893 "VectorModule.cs"
#line 893 "VectorModule.cs"
                    int* csharp2cuda_temp_445 = &((output)->boolean_value);
#line 893 "VectorModule.cs"
                    int csharp2cuda_temp_446;
#line 893 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 893 "VectorModule.cs"
                        csharp2cuda_temp_446 = 1;
                    }
                    else
                    {
#line 893 "VectorModule.cs"
                        csharp2cuda_temp_446 = 0;
                    }
                    (*(csharp2cuda_temp_445) = csharp2cuda_temp_446);
#line 894 "VectorModule.cs"
#line 894 "VectorModule.cs"
                    float* csharp2cuda_temp_447 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_447) = 0.0f);
                }
#line 896 "VectorModule.cs"
                __syncthreads();
#line 897 "VectorModule.cs"
                int local_count = 0;
#line 898 "VectorModule.cs"
                bool local_all = true;
#line 899 "VectorModule.cs"
                bool local_any = false;
#line 900 "VectorModule.cs"
                {
#line 900 "VectorModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 900 "VectorModule.cs"
                        int csharp2cuda_temp_450 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_450))))
                            break;
#line 901 "VectorModule.cs"
                        {
#line 902 "VectorModule.cs"
                            int csharp2cuda_temp_451 = (boolean_a)[index];
#line 902 "VectorModule.cs"
                            bool value = ((csharp2cuda_temp_451) != (0));
#line 903 "VectorModule.cs"
                            if (value)
                            {
#line 903 "VectorModule.cs"
#line 903 "VectorModule.cs"
                                int* csharp2cuda_temp_452 = &(local_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_452));
                            }
#line 904 "VectorModule.cs"
#line 904 "VectorModule.cs"
                            bool* csharp2cuda_temp_453 = &(local_all);
#line 904 "VectorModule.cs"
                            bool csharp2cuda_temp_454;
#line 904 "VectorModule.cs"
                            if (local_all)
                            {
#line 904 "VectorModule.cs"
                                csharp2cuda_temp_454 = value;
                            }
                            else
                            {
#line 904 "VectorModule.cs"
                                csharp2cuda_temp_454 = false;
                            }
                            (*(csharp2cuda_temp_453) = csharp2cuda_temp_454);
#line 905 "VectorModule.cs"
#line 905 "VectorModule.cs"
                            bool* csharp2cuda_temp_455 = &(local_any);
#line 905 "VectorModule.cs"
                            bool csharp2cuda_temp_456;
#line 905 "VectorModule.cs"
                            if (!(local_any))
                            {
#line 905 "VectorModule.cs"
                                csharp2cuda_temp_456 = value;
                            }
                            else
                            {
#line 905 "VectorModule.cs"
                                csharp2cuda_temp_456 = true;
                            }
                            (*(csharp2cuda_temp_455) = csharp2cuda_temp_456);
                        }
#line 900 "VectorModule.cs"
                        int* csharp2cuda_temp_448 = &(index);
#line 900 "VectorModule.cs"
                        int csharp2cuda_temp_449 = *(csharp2cuda_temp_448);
                        (*(csharp2cuda_temp_448) = csharp2cuda_i32_add(csharp2cuda_temp_449, blockDim.x));
                    }
                }
#line 907 "VectorModule.cs"
#line 907 "VectorModule.cs"
                bool csharp2cuda_temp_457;
#line 907 "VectorModule.cs"
                if (((opcode) == (55)))
                {
#line 907 "VectorModule.cs"
                    csharp2cuda_temp_457 = ((local_count) != (0));
                }
                else
                {
#line 907 "VectorModule.cs"
                    csharp2cuda_temp_457 = false;
                }
                if (csharp2cuda_temp_457)
                {
#line 908 "VectorModule.cs"
                    atomicAdd(&((output)->boolean_value), local_count);
                }
                else
                {
#line 909 "VectorModule.cs"
#line 909 "VectorModule.cs"
                    bool csharp2cuda_temp_458;
#line 909 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 909 "VectorModule.cs"
                        csharp2cuda_temp_458 = (!(local_all));
                    }
                    else
                    {
#line 909 "VectorModule.cs"
                        csharp2cuda_temp_458 = false;
                    }
                    if (csharp2cuda_temp_458)
                    {
#line 910 "VectorModule.cs"
                        atomicExch(&((output)->boolean_value), 0);
                    }
                    else
                    {
#line 911 "VectorModule.cs"
#line 911 "VectorModule.cs"
                        bool csharp2cuda_temp_459;
#line 911 "VectorModule.cs"
                        if (((opcode) == (52)))
                        {
#line 911 "VectorModule.cs"
                            csharp2cuda_temp_459 = local_any;
                        }
                        else
                        {
#line 911 "VectorModule.cs"
                            csharp2cuda_temp_459 = false;
                        }
                        if (csharp2cuda_temp_459)
                        {
#line 912 "VectorModule.cs"
                            atomicExch(&((output)->boolean_value), 1);
                        }
                    }
                }
#line 913 "VectorModule.cs"
                __syncthreads();
#line 914 "VectorModule.cs"
#line 914 "VectorModule.cs"
                bool csharp2cuda_temp_460;
#line 914 "VectorModule.cs"
                if (((thread) == (0)))
                {
#line 914 "VectorModule.cs"
                    csharp2cuda_temp_460 = ((opcode) == (55));
                }
                else
                {
#line 914 "VectorModule.cs"
                    csharp2cuda_temp_460 = false;
                }
                if (csharp2cuda_temp_460)
#line 915 "VectorModule.cs"
                {
#line 916 "VectorModule.cs"
#line 916 "VectorModule.cs"
                    float* csharp2cuda_temp_461 = &((output)->scalar_value);
#line 916 "VectorModule.cs"
                    int csharp2cuda_temp_462 = (output)->boolean_value;
                    (*(csharp2cuda_temp_461) = ((float)(csharp2cuda_temp_462)));
#line 917 "VectorModule.cs"
#line 917 "VectorModule.cs"
                    int* csharp2cuda_temp_463 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_463) = 0);
                }
#line 919 "VectorModule.cs"
                break;
            }
#line 921 "VectorModule.cs"
        case 51:
        case 54:
        case 57:
#line 924 "VectorModule.cs"
            if (((thread) == (0)))
#line 925 "VectorModule.cs"
            {
#line 926 "VectorModule.cs"
#line 926 "VectorModule.cs"
                int csharp2cuda_temp_464 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_464);
#line 927 "VectorModule.cs"
#line 927 "VectorModule.cs"
                int csharp2cuda_temp_465 = (first)->count;
#line 927 "VectorModule.cs"
                int csharp2cuda_temp_466 = (second)->count;
                if (((csharp2cuda_temp_465) != (csharp2cuda_temp_466)))
                {
#line 927 "VectorModule.cs"
#line 927 "VectorModule.cs"
                    int* csharp2cuda_temp_467 = &((output)->valid);
                    (*(csharp2cuda_temp_467) = 0);
                }
            }
#line 929 "VectorModule.cs"
            __syncthreads();
#line 930 "VectorModule.cs"
            {
#line 930 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 930 "VectorModule.cs"
                    bool csharp2cuda_temp_470 = (output)->valid;
#line 930 "VectorModule.cs"
                    bool csharp2cuda_temp_471;
#line 930 "VectorModule.cs"
                    if (csharp2cuda_temp_470)
                    {
#line 930 "VectorModule.cs"
                        int csharp2cuda_temp_472 = (first)->count;
#line 930 "VectorModule.cs"
                        csharp2cuda_temp_471 = ((index) < (csharp2cuda_temp_472));
                    }
                    else
                    {
#line 930 "VectorModule.cs"
                        csharp2cuda_temp_471 = false;
                    }
                    if (!(csharp2cuda_temp_471))
                        break;
#line 931 "VectorModule.cs"
#line 931 "VectorModule.cs"
                    int* csharp2cuda_temp_473 = &((boolean_result)[index]);
#line 931 "VectorModule.cs"
                    bool csharp2cuda_temp_474;
#line 931 "VectorModule.cs"
                    if (((opcode) == (51)))
                    {
#line 931 "VectorModule.cs"
                        bool csharp2cuda_temp_475 = (boolean_a)[index];
#line 931 "VectorModule.cs"
                        bool csharp2cuda_temp_476;
#line 931 "VectorModule.cs"
                        if (csharp2cuda_temp_475)
                        {
#line 931 "VectorModule.cs"
                            csharp2cuda_temp_476 = (boolean_b)[index];
                        }
                        else
                        {
#line 931 "VectorModule.cs"
                            csharp2cuda_temp_476 = false;
                        }
#line 931 "VectorModule.cs"
                        csharp2cuda_temp_474 = csharp2cuda_temp_476;
                    }
                    else
                    {
#line 932 "VectorModule.cs"
                        bool csharp2cuda_temp_477;
#line 932 "VectorModule.cs"
                        if (((opcode) == (54)))
                        {
#line 932 "VectorModule.cs"
                            bool csharp2cuda_temp_478 = (boolean_a)[index];
#line 932 "VectorModule.cs"
                            bool csharp2cuda_temp_479;
#line 932 "VectorModule.cs"
                            if (!(csharp2cuda_temp_478))
                            {
#line 932 "VectorModule.cs"
                                csharp2cuda_temp_479 = (boolean_b)[index];
                            }
                            else
                            {
#line 932 "VectorModule.cs"
                                csharp2cuda_temp_479 = true;
                            }
#line 932 "VectorModule.cs"
                            csharp2cuda_temp_477 = csharp2cuda_temp_479;
                        }
                        else
                        {
#line 933 "VectorModule.cs"
                            int csharp2cuda_temp_480 = (boolean_a)[index];
#line 933 "VectorModule.cs"
                            int csharp2cuda_temp_481 = (boolean_b)[index];
#line 932 "VectorModule.cs"
                            csharp2cuda_temp_477 = ((csharp2cuda_temp_480) != (csharp2cuda_temp_481));
                        }
#line 931 "VectorModule.cs"
                        csharp2cuda_temp_474 = csharp2cuda_temp_477;
                    }
                    (*(csharp2cuda_temp_473) = csharp2cuda_temp_474);
#line 930 "VectorModule.cs"
                    int* csharp2cuda_temp_468 = &(index);
#line 930 "VectorModule.cs"
                    int csharp2cuda_temp_469 = *(csharp2cuda_temp_468);
                    (*(csharp2cuda_temp_468) = csharp2cuda_i32_add(csharp2cuda_temp_469, blockDim.x));
                }
            }
#line 934 "VectorModule.cs"
            break;
#line 935 "VectorModule.cs"
        case 53:
#line 936 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 936 "VectorModule.cs"
#line 936 "VectorModule.cs"
                int csharp2cuda_temp_482 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_482);
            }
#line 937 "VectorModule.cs"
            __syncthreads();
#line 938 "VectorModule.cs"
            {
#line 938 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 938 "VectorModule.cs"
                    bool csharp2cuda_temp_485 = (output)->valid;
#line 938 "VectorModule.cs"
                    bool csharp2cuda_temp_486;
#line 938 "VectorModule.cs"
                    if (csharp2cuda_temp_485)
                    {
#line 938 "VectorModule.cs"
                        int csharp2cuda_temp_487 = (first)->count;
#line 938 "VectorModule.cs"
                        csharp2cuda_temp_486 = ((index) < (csharp2cuda_temp_487));
                    }
                    else
                    {
#line 938 "VectorModule.cs"
                        csharp2cuda_temp_486 = false;
                    }
                    if (!(csharp2cuda_temp_486))
                        break;
#line 939 "VectorModule.cs"
#line 939 "VectorModule.cs"
                    int* csharp2cuda_temp_488 = &((boolean_result)[index]);
#line 939 "VectorModule.cs"
                    bool csharp2cuda_temp_489 = (boolean_a)[index];
                    (*(csharp2cuda_temp_488) = (!(csharp2cuda_temp_489)));
#line 938 "VectorModule.cs"
                    int* csharp2cuda_temp_483 = &(index);
#line 938 "VectorModule.cs"
                    int csharp2cuda_temp_484 = *(csharp2cuda_temp_483);
                    (*(csharp2cuda_temp_483) = csharp2cuda_i32_add(csharp2cuda_temp_484, blockDim.x));
                }
            }
#line 940 "VectorModule.cs"
            break;
#line 941 "VectorModule.cs"
        case 56:
#line 942 "VectorModule.cs"
            if (((thread) == (0)))
#line 943 "VectorModule.cs"
            {
#line 944 "VectorModule.cs"
                int count = 0;
#line 945 "VectorModule.cs"
                {
#line 945 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 945 "VectorModule.cs"
                        int csharp2cuda_temp_491 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_491))))
                            break;
#line 946 "VectorModule.cs"
                        if ((boolean_a)[index])
                        {
#line 946 "VectorModule.cs"
#line 946 "VectorModule.cs"
                            int* csharp2cuda_temp_492 = &(count);
#line 946 "VectorModule.cs"
                            int csharp2cuda_temp_493 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_492));
#line 946 "VectorModule.cs"
                            float* csharp2cuda_temp_494 = &((result)[csharp2cuda_temp_493]);
                            (*(csharp2cuda_temp_494) = ((float)(index)));
                        }
#line 945 "VectorModule.cs"
                        int* csharp2cuda_temp_490 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_490));
                    }
                }
#line 947 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 949 "VectorModule.cs"
            break;
#line 950 "VectorModule.cs"
        default:
#line 951 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 951 "VectorModule.cs"
#line 951 "VectorModule.cs"
                int* csharp2cuda_temp_495 = &((output)->valid);
                (*(csharp2cuda_temp_495) = 0);
            }
#line 952 "VectorModule.cs"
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