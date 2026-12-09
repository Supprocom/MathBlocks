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

#line 1010 "VectorModule.cs"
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

#line 1010 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 1016 "VectorModule.cs"
{
#line 1017 "VectorModule.cs"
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
#line 452 "VectorModule.cs"
    int csharp2cuda_temp_19;
#line 452 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 452 "VectorModule.cs"
        csharp2cuda_temp_19 = 0;
    }
    else
    {
#line 452 "VectorModule.cs"
        csharp2cuda_temp_19 = (first)->count;
    }
#line 452 "VectorModule.cs"
    int first_count = csharp2cuda_temp_19;
#line 453 "VectorModule.cs"
    int csharp2cuda_temp_20;
#line 453 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 453 "VectorModule.cs"
        csharp2cuda_temp_20 = 0;
    }
    else
    {
#line 453 "VectorModule.cs"
        csharp2cuda_temp_20 = (second)->count;
    }
#line 453 "VectorModule.cs"
    int second_count = csharp2cuda_temp_20;
#line 454 "VectorModule.cs"
    float csharp2cuda_temp_21;
#line 454 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 454 "VectorModule.cs"
        csharp2cuda_temp_21 = 0.0f;
    }
    else
    {
#line 454 "VectorModule.cs"
        csharp2cuda_temp_21 = (first)->scalar_value;
    }
#line 454 "VectorModule.cs"
    float first_scalar = csharp2cuda_temp_21;
#line 455 "VectorModule.cs"
    float csharp2cuda_temp_22;
#line 455 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 455 "VectorModule.cs"
        csharp2cuda_temp_22 = 0.0f;
    }
    else
    {
#line 455 "VectorModule.cs"
        csharp2cuda_temp_22 = (second)->scalar_value;
    }
#line 455 "VectorModule.cs"
    float second_scalar = csharp2cuda_temp_22;
#line 456 "VectorModule.cs"
    float* csharp2cuda_temp_23;
#line 456 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 456 "VectorModule.cs"
        csharp2cuda_temp_23 = ((float*)(nullptr));
    }
    else
    {
#line 456 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_24 = (first)->data_pointer;
#line 456 "VectorModule.cs"
        csharp2cuda_temp_23 = ((float*)(csharp2cuda_temp_24));
    }
#line 456 "VectorModule.cs"
    const float* a = csharp2cuda_temp_23;
#line 457 "VectorModule.cs"
    float* csharp2cuda_temp_25;
#line 457 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 457 "VectorModule.cs"
        csharp2cuda_temp_25 = ((float*)(nullptr));
    }
    else
    {
#line 457 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_26 = (second)->data_pointer;
#line 457 "VectorModule.cs"
        csharp2cuda_temp_25 = ((float*)(csharp2cuda_temp_26));
    }
#line 457 "VectorModule.cs"
    const float* b = csharp2cuda_temp_25;
#line 458 "VectorModule.cs"
    float* csharp2cuda_temp_27;
#line 458 "VectorModule.cs"
    if (((((void*)(third))) == (((void*)(nullptr)))))
    {
#line 458 "VectorModule.cs"
        csharp2cuda_temp_27 = ((float*)(nullptr));
    }
    else
    {
#line 458 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_28 = (third)->data_pointer;
#line 458 "VectorModule.cs"
        csharp2cuda_temp_27 = ((float*)(csharp2cuda_temp_28));
    }
#line 458 "VectorModule.cs"
    const float* c = csharp2cuda_temp_27;
#line 459 "VectorModule.cs"
    int* csharp2cuda_temp_29;
#line 459 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 459 "VectorModule.cs"
        csharp2cuda_temp_29 = ((int*)(nullptr));
    }
    else
    {
#line 459 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_30 = (first)->data_pointer;
#line 459 "VectorModule.cs"
        csharp2cuda_temp_29 = ((int*)(csharp2cuda_temp_30));
    }
#line 459 "VectorModule.cs"
    const int* boolean_a = csharp2cuda_temp_29;
#line 460 "VectorModule.cs"
    int* csharp2cuda_temp_31;
#line 460 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 460 "VectorModule.cs"
        csharp2cuda_temp_31 = ((int*)(nullptr));
    }
    else
    {
#line 460 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_32 = (second)->data_pointer;
#line 460 "VectorModule.cs"
        csharp2cuda_temp_31 = ((int*)(csharp2cuda_temp_32));
    }
#line 460 "VectorModule.cs"
    const int* boolean_b = csharp2cuda_temp_31;
#line 461 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_33 = (output)->data_pointer;
#line 461 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_34;
#line 461 "VectorModule.cs"
    if (((csharp2cuda_temp_33) != (((unsigned long long)(0)))))
    {
#line 461 "VectorModule.cs"
        csharp2cuda_temp_34 = (output)->data_pointer;
    }
    else
    {
#line 461 "VectorModule.cs"
        csharp2cuda_temp_34 = (output)->scratch_pointer;
    }
#line 461 "VectorModule.cs"
    float* result = ((float*)(csharp2cuda_temp_34));
#line 464 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_35 = (output)->data_pointer;
#line 464 "VectorModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_35));
#line 466 "VectorModule.cs"
    switch (opcode)
    {
#line 468 "VectorModule.cs"
        case 0:
#line 469 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 469 "VectorModule.cs"
#line 469 "VectorModule.cs"
                int csharp2cuda_temp_36 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_36);
            }
#line 470 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 471 "VectorModule.cs"
            {
#line 471 "VectorModule.cs"
                bool csharp2cuda_temp_37 = (output)->valid;
#line 471 "VectorModule.cs"
                int csharp2cuda_temp_38;
#line 471 "VectorModule.cs"
                if (csharp2cuda_temp_37)
                {
#line 471 "VectorModule.cs"
                    csharp2cuda_temp_38 = row;
                }
                else
                {
#line 471 "VectorModule.cs"
                    csharp2cuda_temp_38 = 2147483647;
                }
#line 471 "VectorModule.cs"
                int index = csharp2cuda_temp_38;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 472 "VectorModule.cs"
                    {
#line 475 "VectorModule.cs"
                        float csharp2cuda_temp_41 = (a)[index];
#line 475 "VectorModule.cs"
                        float value = fabsf(csharp2cuda_temp_41);
#line 476 "VectorModule.cs"
#line 476 "VectorModule.cs"
                        float* csharp2cuda_temp_42 = &((result)[index]);
                        (*(csharp2cuda_temp_42) = value);
#line 477 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 477 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 471 "VectorModule.cs"
                    int* csharp2cuda_temp_39 = &(index);
#line 471 "VectorModule.cs"
                    int csharp2cuda_temp_40 = *(csharp2cuda_temp_39);
                    (*(csharp2cuda_temp_39) = csharp2cuda_i32_add(csharp2cuda_temp_40, threads));
                }
            }
#line 479 "VectorModule.cs"
            break;
#line 480 "VectorModule.cs"
        case 1:
#line 481 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 481 "VectorModule.cs"
#line 481 "VectorModule.cs"
                int csharp2cuda_temp_43 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_43);
            }
#line 482 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 483 "VectorModule.cs"
            {
#line 483 "VectorModule.cs"
                bool csharp2cuda_temp_44 = (output)->valid;
#line 483 "VectorModule.cs"
                int csharp2cuda_temp_45;
#line 483 "VectorModule.cs"
                if (csharp2cuda_temp_44)
                {
#line 483 "VectorModule.cs"
                    csharp2cuda_temp_45 = row;
                }
                else
                {
#line 483 "VectorModule.cs"
                    csharp2cuda_temp_45 = 2147483647;
                }
#line 483 "VectorModule.cs"
                int index = csharp2cuda_temp_45;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 484 "VectorModule.cs"
                    {
#line 485 "VectorModule.cs"
#line 485 "VectorModule.cs"
                        float* csharp2cuda_temp_48 = &((result)[index]);
#line 485 "VectorModule.cs"
                        float csharp2cuda_temp_49 = (a)[index];
                        (*(csharp2cuda_temp_48) = __fadd_rn(csharp2cuda_temp_49, second_scalar));
#line 486 "VectorModule.cs"
#line 486 "VectorModule.cs"
                        float csharp2cuda_temp_50 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_50))))
                        {
#line 486 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 483 "VectorModule.cs"
                    int* csharp2cuda_temp_46 = &(index);
#line 483 "VectorModule.cs"
                    int csharp2cuda_temp_47 = *(csharp2cuda_temp_46);
                    (*(csharp2cuda_temp_46) = csharp2cuda_i32_add(csharp2cuda_temp_47, threads));
                }
            }
#line 488 "VectorModule.cs"
            break;
#line 489 "VectorModule.cs"
        case 2:
        case 9:
        case 26:
        case 47:
#line 493 "VectorModule.cs"
            if (((thread) == (0)))
#line 494 "VectorModule.cs"
            {
#line 495 "VectorModule.cs"
#line 495 "VectorModule.cs"
                int csharp2cuda_temp_51 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_51);
#line 496 "VectorModule.cs"
#line 496 "VectorModule.cs"
                int csharp2cuda_temp_52 = (first)->count;
#line 496 "VectorModule.cs"
                int csharp2cuda_temp_53 = (second)->count;
                if (((csharp2cuda_temp_52) != (csharp2cuda_temp_53)))
                {
#line 496 "VectorModule.cs"
#line 496 "VectorModule.cs"
                    int* csharp2cuda_temp_54 = &((output)->valid);
                    (*(csharp2cuda_temp_54) = 0);
                }
            }
#line 498 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 499 "VectorModule.cs"
            {
#line 499 "VectorModule.cs"
                bool csharp2cuda_temp_55 = (output)->valid;
#line 499 "VectorModule.cs"
                int csharp2cuda_temp_56;
#line 499 "VectorModule.cs"
                if (csharp2cuda_temp_55)
                {
#line 499 "VectorModule.cs"
                    csharp2cuda_temp_56 = row;
                }
                else
                {
#line 499 "VectorModule.cs"
                    csharp2cuda_temp_56 = 2147483647;
                }
#line 499 "VectorModule.cs"
                int index = csharp2cuda_temp_56;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 500 "VectorModule.cs"
                    {
#line 501 "VectorModule.cs"
                        float csharp2cuda_temp_59;
#line 501 "VectorModule.cs"
                        if (((opcode) == (2)))
                        {
#line 501 "VectorModule.cs"
                            float csharp2cuda_temp_60 = (a)[index];
#line 501 "VectorModule.cs"
                            float csharp2cuda_temp_61 = (b)[index];
#line 501 "VectorModule.cs"
                            csharp2cuda_temp_59 = __fadd_rn(csharp2cuda_temp_60, csharp2cuda_temp_61);
                        }
                        else
                        {
#line 502 "VectorModule.cs"
                            float csharp2cuda_temp_62;
#line 502 "VectorModule.cs"
                            if (((opcode) == (9)))
                            {
#line 502 "VectorModule.cs"
                                float csharp2cuda_temp_63 = (a)[index];
#line 502 "VectorModule.cs"
                                float csharp2cuda_temp_64 = (b)[index];
#line 502 "VectorModule.cs"
                                csharp2cuda_temp_62 = __fdiv_rn(csharp2cuda_temp_63, csharp2cuda_temp_64);
                            }
                            else
                            {
#line 503 "VectorModule.cs"
                                float csharp2cuda_temp_65;
#line 503 "VectorModule.cs"
                                if (((opcode) == (26)))
                                {
#line 503 "VectorModule.cs"
                                    float csharp2cuda_temp_66 = (a)[index];
#line 503 "VectorModule.cs"
                                    float csharp2cuda_temp_67 = (b)[index];
#line 503 "VectorModule.cs"
                                    csharp2cuda_temp_65 = __fmul_rn(csharp2cuda_temp_66, csharp2cuda_temp_67);
                                }
                                else
                                {
#line 504 "VectorModule.cs"
                                    float csharp2cuda_temp_68 = (a)[index];
#line 504 "VectorModule.cs"
                                    float csharp2cuda_temp_69 = (b)[index];
#line 503 "VectorModule.cs"
                                    csharp2cuda_temp_65 = __fsub_rn(csharp2cuda_temp_68, csharp2cuda_temp_69);
                                }
#line 502 "VectorModule.cs"
                                csharp2cuda_temp_62 = csharp2cuda_temp_65;
                            }
#line 501 "VectorModule.cs"
                            csharp2cuda_temp_59 = csharp2cuda_temp_62;
                        }
#line 501 "VectorModule.cs"
                        float value = csharp2cuda_temp_59;
#line 505 "VectorModule.cs"
#line 505 "VectorModule.cs"
                        float* csharp2cuda_temp_70 = &((result)[index]);
                        (*(csharp2cuda_temp_70) = value);
#line 508 "VectorModule.cs"
#line 508 "VectorModule.cs"
                        bool csharp2cuda_temp_71;
#line 508 "VectorModule.cs"
                        if (((opcode) == (9)))
                        {
#line 508 "VectorModule.cs"
                            float csharp2cuda_temp_72 = (b)[index];
#line 508 "VectorModule.cs"
                            csharp2cuda_temp_71 = (!(isfinite(csharp2cuda_temp_72)));
                        }
                        else
                        {
#line 508 "VectorModule.cs"
                            csharp2cuda_temp_71 = false;
                        }
#line 508 "VectorModule.cs"
                        bool csharp2cuda_temp_73;
#line 508 "VectorModule.cs"
                        if (!(csharp2cuda_temp_71))
                        {
#line 508 "VectorModule.cs"
                            csharp2cuda_temp_73 = (!(isfinite(value)));
                        }
                        else
                        {
#line 508 "VectorModule.cs"
                            csharp2cuda_temp_73 = true;
                        }
                        if (csharp2cuda_temp_73)
                        {
#line 509 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 499 "VectorModule.cs"
                    int* csharp2cuda_temp_57 = &(index);
#line 499 "VectorModule.cs"
                    int csharp2cuda_temp_58 = *(csharp2cuda_temp_57);
                    (*(csharp2cuda_temp_57) = csharp2cuda_i32_add(csharp2cuda_temp_58, threads));
                }
            }
#line 511 "VectorModule.cs"
            break;
#line 512 "VectorModule.cs"
        case 3:
#line 513 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 513 "VectorModule.cs"
#line 513 "VectorModule.cs"
                int csharp2cuda_temp_74 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_74, 1));
            }
#line 514 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 515 "VectorModule.cs"
            {
#line 515 "VectorModule.cs"
                bool csharp2cuda_temp_75 = (output)->valid;
#line 515 "VectorModule.cs"
                int csharp2cuda_temp_76;
#line 515 "VectorModule.cs"
                if (csharp2cuda_temp_75)
                {
#line 515 "VectorModule.cs"
                    csharp2cuda_temp_76 = row;
                }
                else
                {
#line 515 "VectorModule.cs"
                    csharp2cuda_temp_76 = 2147483647;
                }
#line 515 "VectorModule.cs"
                int index = csharp2cuda_temp_76;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 516 "VectorModule.cs"
                    {
#line 517 "VectorModule.cs"
#line 517 "VectorModule.cs"
                        float* csharp2cuda_temp_79 = &((result)[index]);
#line 517 "VectorModule.cs"
                        float csharp2cuda_temp_80 = (a)[index];
                        (*(csharp2cuda_temp_79) = csharp2cuda_temp_80);
#line 518 "VectorModule.cs"
#line 518 "VectorModule.cs"
                        float csharp2cuda_temp_81 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_81))))
                        {
#line 518 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 515 "VectorModule.cs"
                    int* csharp2cuda_temp_77 = &(index);
#line 515 "VectorModule.cs"
                    int csharp2cuda_temp_78 = *(csharp2cuda_temp_77);
                    (*(csharp2cuda_temp_77) = csharp2cuda_i32_add(csharp2cuda_temp_78, threads));
                }
            }
#line 520 "VectorModule.cs"
#line 520 "VectorModule.cs"
            bool csharp2cuda_temp_82;
#line 520 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 520 "VectorModule.cs"
                csharp2cuda_temp_82 = (output)->valid;
            }
            else
            {
#line 520 "VectorModule.cs"
                csharp2cuda_temp_82 = false;
            }
            if (csharp2cuda_temp_82)
#line 521 "VectorModule.cs"
            {
#line 522 "VectorModule.cs"
#line 522 "VectorModule.cs"
                int csharp2cuda_temp_83 = (first)->count;
#line 522 "VectorModule.cs"
                float* csharp2cuda_temp_84 = &((result)[csharp2cuda_temp_83]);
#line 522 "VectorModule.cs"
                float csharp2cuda_temp_85 = (second)->scalar_value;
                (*(csharp2cuda_temp_84) = csharp2cuda_temp_85);
#line 523 "VectorModule.cs"
#line 523 "VectorModule.cs"
                float csharp2cuda_temp_86 = (second)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_86))))
                {
#line 523 "VectorModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 525 "VectorModule.cs"
            break;
#line 526 "VectorModule.cs"
        case 4:
        case 5:
#line 528 "VectorModule.cs"
#line 528 "VectorModule.cs"
            bool csharp2cuda_temp_87;
#line 528 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 529 "VectorModule.cs"
                int csharp2cuda_temp_88 = (first)->count;
#line 529 "VectorModule.cs"
                float* csharp2cuda_temp_89 = &((output)->scalar_value);
#line 529 "VectorModule.cs"
                bool csharp2cuda_temp_90 = mathblocks_vector_arg_extreme_value(a, csharp2cuda_temp_88, ((opcode) == (4)), csharp2cuda_temp_89);
#line 528 "VectorModule.cs"
                csharp2cuda_temp_87 = (!(csharp2cuda_temp_90));
            }
            else
            {
#line 528 "VectorModule.cs"
                csharp2cuda_temp_87 = false;
            }
            if (csharp2cuda_temp_87)
            {
#line 530 "VectorModule.cs"
#line 530 "VectorModule.cs"
                int* csharp2cuda_temp_91 = &((output)->valid);
                (*(csharp2cuda_temp_91) = 0);
            }
#line 531 "VectorModule.cs"
            break;
#line 532 "VectorModule.cs"
        case 6:
#line 533 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 533 "VectorModule.cs"
#line 533 "VectorModule.cs"
                int csharp2cuda_temp_92 = (first)->count;
#line 533 "VectorModule.cs"
                int csharp2cuda_temp_93 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_92, csharp2cuda_temp_93));
            }
#line 534 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 535 "VectorModule.cs"
            {
#line 535 "VectorModule.cs"
                bool csharp2cuda_temp_94 = (output)->valid;
#line 535 "VectorModule.cs"
                int csharp2cuda_temp_95;
#line 535 "VectorModule.cs"
                if (csharp2cuda_temp_94)
                {
#line 535 "VectorModule.cs"
                    csharp2cuda_temp_95 = row;
                }
                else
                {
#line 535 "VectorModule.cs"
                    csharp2cuda_temp_95 = 2147483647;
                }
#line 535 "VectorModule.cs"
                int index = csharp2cuda_temp_95;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 536 "VectorModule.cs"
                    {
#line 537 "VectorModule.cs"
#line 537 "VectorModule.cs"
                        float* csharp2cuda_temp_98 = &((result)[index]);
#line 537 "VectorModule.cs"
                        float csharp2cuda_temp_99 = (a)[index];
                        (*(csharp2cuda_temp_98) = csharp2cuda_temp_99);
#line 538 "VectorModule.cs"
#line 538 "VectorModule.cs"
                        float csharp2cuda_temp_100 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_100))))
                        {
#line 538 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 535 "VectorModule.cs"
                    int* csharp2cuda_temp_96 = &(index);
#line 535 "VectorModule.cs"
                    int csharp2cuda_temp_97 = *(csharp2cuda_temp_96);
                    (*(csharp2cuda_temp_96) = csharp2cuda_i32_add(csharp2cuda_temp_97, threads));
                }
            }
#line 540 "VectorModule.cs"
            {
#line 540 "VectorModule.cs"
                bool csharp2cuda_temp_101 = (output)->valid;
#line 540 "VectorModule.cs"
                int csharp2cuda_temp_102;
#line 540 "VectorModule.cs"
                if (csharp2cuda_temp_101)
                {
#line 540 "VectorModule.cs"
                    csharp2cuda_temp_102 = row;
                }
                else
                {
#line 540 "VectorModule.cs"
                    csharp2cuda_temp_102 = 2147483647;
                }
#line 540 "VectorModule.cs"
                int index = csharp2cuda_temp_102;
                while (true)
                {
                    if (!(((index) < (second_count))))
                        break;
#line 541 "VectorModule.cs"
                    {
#line 542 "VectorModule.cs"
#line 542 "VectorModule.cs"
                        float* csharp2cuda_temp_105 = &((result)[csharp2cuda_i32_add(first_count, index)]);
#line 542 "VectorModule.cs"
                        float csharp2cuda_temp_106 = (b)[index];
                        (*(csharp2cuda_temp_105) = csharp2cuda_temp_106);
#line 543 "VectorModule.cs"
#line 543 "VectorModule.cs"
                        float csharp2cuda_temp_107 = (b)[index];
                        if ((!(isfinite(csharp2cuda_temp_107))))
                        {
#line 543 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 540 "VectorModule.cs"
                    int* csharp2cuda_temp_103 = &(index);
#line 540 "VectorModule.cs"
                    int csharp2cuda_temp_104 = *(csharp2cuda_temp_103);
                    (*(csharp2cuda_temp_103) = csharp2cuda_i32_add(csharp2cuda_temp_104, threads));
                }
            }
#line 545 "VectorModule.cs"
            break;
#line 546 "VectorModule.cs"
        case 7:
#line 547 "VectorModule.cs"
            if (((thread) == (0)))
#line 548 "VectorModule.cs"
            {
#line 549 "VectorModule.cs"
#line 549 "VectorModule.cs"
                int csharp2cuda_temp_108 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_108);
#line 550 "VectorModule.cs"
                float product = 1.0f;
#line 551 "VectorModule.cs"
                {
#line 551 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 551 "VectorModule.cs"
                        bool csharp2cuda_temp_110 = (output)->valid;
#line 551 "VectorModule.cs"
                        bool csharp2cuda_temp_111;
#line 551 "VectorModule.cs"
                        if (csharp2cuda_temp_110)
                        {
#line 551 "VectorModule.cs"
                            int csharp2cuda_temp_112 = (first)->count;
#line 551 "VectorModule.cs"
                            csharp2cuda_temp_111 = ((index) < (csharp2cuda_temp_112));
                        }
                        else
                        {
#line 551 "VectorModule.cs"
                            csharp2cuda_temp_111 = false;
                        }
                        if (!(csharp2cuda_temp_111))
                            break;
#line 552 "VectorModule.cs"
                        {
#line 553 "VectorModule.cs"
#line 553 "VectorModule.cs"
                            float* csharp2cuda_temp_113 = &(product);
#line 553 "VectorModule.cs"
                            float csharp2cuda_temp_114 = *(csharp2cuda_temp_113);
#line 553 "VectorModule.cs"
                            float csharp2cuda_temp_115 = (a)[index];
                            (*(csharp2cuda_temp_113) = __fmul_rn(csharp2cuda_temp_114, csharp2cuda_temp_115));
#line 554 "VectorModule.cs"
#line 554 "VectorModule.cs"
                            float* csharp2cuda_temp_116 = &((result)[index]);
                            (*(csharp2cuda_temp_116) = product);
#line 555 "VectorModule.cs"
                            if ((!(isfinite(product))))
                            {
#line 555 "VectorModule.cs"
#line 555 "VectorModule.cs"
                                int* csharp2cuda_temp_117 = &((output)->valid);
                                (*(csharp2cuda_temp_117) = 0);
                            }
                        }
#line 551 "VectorModule.cs"
                        int* csharp2cuda_temp_109 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_109));
                    }
                }
            }
#line 558 "VectorModule.cs"
            break;
#line 559 "VectorModule.cs"
        case 8:
#line 560 "VectorModule.cs"
            if (((thread) == (0)))
#line 561 "VectorModule.cs"
            {
#line 562 "VectorModule.cs"
#line 562 "VectorModule.cs"
                int csharp2cuda_temp_118 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_118);
#line 563 "VectorModule.cs"
                float sum = 0.0f;
#line 564 "VectorModule.cs"
                {
#line 564 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 564 "VectorModule.cs"
                        bool csharp2cuda_temp_120 = (output)->valid;
#line 564 "VectorModule.cs"
                        bool csharp2cuda_temp_121;
#line 564 "VectorModule.cs"
                        if (csharp2cuda_temp_120)
                        {
#line 564 "VectorModule.cs"
                            int csharp2cuda_temp_122 = (first)->count;
#line 564 "VectorModule.cs"
                            csharp2cuda_temp_121 = ((index) < (csharp2cuda_temp_122));
                        }
                        else
                        {
#line 564 "VectorModule.cs"
                            csharp2cuda_temp_121 = false;
                        }
                        if (!(csharp2cuda_temp_121))
                            break;
#line 565 "VectorModule.cs"
                        {
#line 566 "VectorModule.cs"
#line 566 "VectorModule.cs"
                            float* csharp2cuda_temp_123 = &(sum);
#line 566 "VectorModule.cs"
                            float csharp2cuda_temp_124 = *(csharp2cuda_temp_123);
#line 566 "VectorModule.cs"
                            float csharp2cuda_temp_125 = (a)[index];
                            (*(csharp2cuda_temp_123) = __fadd_rn(csharp2cuda_temp_124, csharp2cuda_temp_125));
#line 567 "VectorModule.cs"
#line 567 "VectorModule.cs"
                            float* csharp2cuda_temp_126 = &((result)[index]);
                            (*(csharp2cuda_temp_126) = sum);
#line 568 "VectorModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 568 "VectorModule.cs"
#line 568 "VectorModule.cs"
                                int* csharp2cuda_temp_127 = &((output)->valid);
                                (*(csharp2cuda_temp_127) = 0);
                            }
                        }
#line 564 "VectorModule.cs"
                        int* csharp2cuda_temp_119 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_119));
                    }
                }
            }
#line 571 "VectorModule.cs"
            break;
#line 572 "VectorModule.cs"
        case 10:
#line 573 "VectorModule.cs"
            if (((thread) == (0)))
#line 574 "VectorModule.cs"
            {
#line 575 "VectorModule.cs"
#line 575 "VectorModule.cs"
                int csharp2cuda_temp_128 = (first)->count;
#line 575 "VectorModule.cs"
                int csharp2cuda_temp_129 = (second)->count;
                if (((csharp2cuda_temp_128) != (csharp2cuda_temp_129)))
                {
#line 575 "VectorModule.cs"
#line 575 "VectorModule.cs"
                    int* csharp2cuda_temp_130 = &((output)->valid);
                    (*(csharp2cuda_temp_130) = 0);
                }
                else
#line 577 "VectorModule.cs"
                {
#line 578 "VectorModule.cs"
#line 578 "VectorModule.cs"
                    float* csharp2cuda_temp_131 = &((output)->scalar_value);
#line 578 "VectorModule.cs"
                    int csharp2cuda_temp_132 = (first)->count;
#line 578 "VectorModule.cs"
                    float csharp2cuda_temp_133 = mathblocks_compensated_product_sum(a, b, csharp2cuda_temp_132);
                    (*(csharp2cuda_temp_131) = csharp2cuda_temp_133);
#line 579 "VectorModule.cs"
#line 579 "VectorModule.cs"
                    float csharp2cuda_temp_134 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_134))))
                    {
#line 579 "VectorModule.cs"
#line 579 "VectorModule.cs"
                        int* csharp2cuda_temp_135 = &((output)->valid);
                        (*(csharp2cuda_temp_135) = 0);
                    }
                }
            }
#line 582 "VectorModule.cs"
            break;
#line 583 "VectorModule.cs"
        case 11:
        case 15:
        case 20:
#line 586 "VectorModule.cs"
            if (((thread) == (0)))
#line 587 "VectorModule.cs"
            {
#line 588 "VectorModule.cs"
#line 588 "VectorModule.cs"
                int csharp2cuda_temp_136 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_136);
#line 589 "VectorModule.cs"
#line 589 "VectorModule.cs"
                int csharp2cuda_temp_137 = (first)->count;
#line 589 "VectorModule.cs"
                int csharp2cuda_temp_138 = (second)->count;
                if (((csharp2cuda_temp_137) != (csharp2cuda_temp_138)))
                {
#line 589 "VectorModule.cs"
#line 589 "VectorModule.cs"
                    int* csharp2cuda_temp_139 = &((output)->valid);
                    (*(csharp2cuda_temp_139) = 0);
                }
            }
#line 591 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 592 "VectorModule.cs"
            {
#line 592 "VectorModule.cs"
                bool csharp2cuda_temp_140 = (output)->valid;
#line 592 "VectorModule.cs"
                int csharp2cuda_temp_141;
#line 592 "VectorModule.cs"
                if (csharp2cuda_temp_140)
                {
#line 592 "VectorModule.cs"
                    csharp2cuda_temp_141 = row;
                }
                else
                {
#line 592 "VectorModule.cs"
                    csharp2cuda_temp_141 = 2147483647;
                }
#line 592 "VectorModule.cs"
                int index = csharp2cuda_temp_141;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 593 "VectorModule.cs"
                    {
#line 595 "VectorModule.cs"
#line 595 "VectorModule.cs"
                        float csharp2cuda_temp_144 = (a)[index];
#line 595 "VectorModule.cs"
                        bool csharp2cuda_temp_145;
#line 595 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_144)))))
                        {
#line 595 "VectorModule.cs"
                            float csharp2cuda_temp_146 = (b)[index];
#line 595 "VectorModule.cs"
                            csharp2cuda_temp_145 = (!(isfinite(csharp2cuda_temp_146)));
                        }
                        else
                        {
#line 595 "VectorModule.cs"
                            csharp2cuda_temp_145 = true;
                        }
                        if (csharp2cuda_temp_145)
                        {
#line 595 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 596 "VectorModule.cs"
#line 596 "VectorModule.cs"
                        int* csharp2cuda_temp_147 = &((boolean_result)[index]);
#line 596 "VectorModule.cs"
                        bool csharp2cuda_temp_148;
#line 596 "VectorModule.cs"
                        if (((opcode) == (11)))
                        {
#line 596 "VectorModule.cs"
                            float csharp2cuda_temp_149 = (a)[index];
#line 596 "VectorModule.cs"
                            float csharp2cuda_temp_150 = (b)[index];
#line 596 "VectorModule.cs"
                            csharp2cuda_temp_148 = ((csharp2cuda_temp_149) == (csharp2cuda_temp_150));
                        }
                        else
                        {
#line 597 "VectorModule.cs"
                            bool csharp2cuda_temp_151;
#line 597 "VectorModule.cs"
                            if (((opcode) == (15)))
                            {
#line 597 "VectorModule.cs"
                                float csharp2cuda_temp_152 = (a)[index];
#line 597 "VectorModule.cs"
                                float csharp2cuda_temp_153 = (b)[index];
#line 597 "VectorModule.cs"
                                csharp2cuda_temp_151 = ((csharp2cuda_temp_152) > (csharp2cuda_temp_153));
                            }
                            else
                            {
#line 598 "VectorModule.cs"
                                float csharp2cuda_temp_154 = (a)[index];
#line 598 "VectorModule.cs"
                                float csharp2cuda_temp_155 = (b)[index];
#line 597 "VectorModule.cs"
                                csharp2cuda_temp_151 = ((csharp2cuda_temp_154) < (csharp2cuda_temp_155));
                            }
#line 596 "VectorModule.cs"
                            csharp2cuda_temp_148 = csharp2cuda_temp_151;
                        }
                        (*(csharp2cuda_temp_147) = csharp2cuda_temp_148);
                    }
#line 592 "VectorModule.cs"
                    int* csharp2cuda_temp_142 = &(index);
#line 592 "VectorModule.cs"
                    int csharp2cuda_temp_143 = *(csharp2cuda_temp_142);
                    (*(csharp2cuda_temp_142) = csharp2cuda_i32_add(csharp2cuda_temp_143, threads));
                }
            }
#line 600 "VectorModule.cs"
            break;
#line 601 "VectorModule.cs"
        case 12:
        case 27:
        case 44:
#line 604 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 604 "VectorModule.cs"
#line 604 "VectorModule.cs"
                int csharp2cuda_temp_156 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_156);
            }
#line 605 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 606 "VectorModule.cs"
            {
#line 606 "VectorModule.cs"
                bool csharp2cuda_temp_157 = (output)->valid;
#line 606 "VectorModule.cs"
                int csharp2cuda_temp_158;
#line 606 "VectorModule.cs"
                if (csharp2cuda_temp_157)
                {
#line 606 "VectorModule.cs"
                    csharp2cuda_temp_158 = row;
                }
                else
                {
#line 606 "VectorModule.cs"
                    csharp2cuda_temp_158 = 2147483647;
                }
#line 606 "VectorModule.cs"
                int index = csharp2cuda_temp_158;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 607 "VectorModule.cs"
                    {
#line 608 "VectorModule.cs"
                        float csharp2cuda_temp_161;
#line 608 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 608 "VectorModule.cs"
                            float csharp2cuda_temp_162 = (a)[index];
#line 608 "VectorModule.cs"
                            csharp2cuda_temp_161 = mathblocks_exponential(csharp2cuda_temp_162);
                        }
                        else
                        {
#line 609 "VectorModule.cs"
                            float csharp2cuda_temp_163;
#line 609 "VectorModule.cs"
                            if (((opcode) == (27)))
                            {
#line 609 "VectorModule.cs"
                                float csharp2cuda_temp_164 = (a)[index];
#line 609 "VectorModule.cs"
                                csharp2cuda_temp_163 = mathblocks_natural_logarithm(csharp2cuda_temp_164);
                            }
                            else
                            {
#line 610 "VectorModule.cs"
                                float csharp2cuda_temp_165 = (a)[index];
#line 609 "VectorModule.cs"
                                csharp2cuda_temp_163 = mathblocks_square_root(csharp2cuda_temp_165);
                            }
#line 608 "VectorModule.cs"
                            csharp2cuda_temp_161 = csharp2cuda_temp_163;
                        }
#line 608 "VectorModule.cs"
                        float value = csharp2cuda_temp_161;
#line 611 "VectorModule.cs"
#line 611 "VectorModule.cs"
                        float* csharp2cuda_temp_166 = &((result)[index]);
                        (*(csharp2cuda_temp_166) = value);
#line 612 "VectorModule.cs"
#line 612 "VectorModule.cs"
                        bool csharp2cuda_temp_167;
#line 612 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 612 "VectorModule.cs"
                            float csharp2cuda_temp_168 = (a)[index];
#line 612 "VectorModule.cs"
                            csharp2cuda_temp_167 = (!(isfinite(csharp2cuda_temp_168)));
                        }
                        else
                        {
#line 612 "VectorModule.cs"
                            csharp2cuda_temp_167 = false;
                        }
#line 612 "VectorModule.cs"
                        bool csharp2cuda_temp_169;
#line 612 "VectorModule.cs"
                        if (!(csharp2cuda_temp_167))
                        {
#line 612 "VectorModule.cs"
                            csharp2cuda_temp_169 = (!(isfinite(value)));
                        }
                        else
                        {
#line 612 "VectorModule.cs"
                            csharp2cuda_temp_169 = true;
                        }
                        if (csharp2cuda_temp_169)
                        {
#line 612 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 606 "VectorModule.cs"
                    int* csharp2cuda_temp_159 = &(index);
#line 606 "VectorModule.cs"
                    int csharp2cuda_temp_160 = *(csharp2cuda_temp_159);
                    (*(csharp2cuda_temp_159) = csharp2cuda_i32_add(csharp2cuda_temp_160, threads));
                }
            }
#line 614 "VectorModule.cs"
            break;
#line 615 "VectorModule.cs"
        case 13:
#line 616 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 616 "VectorModule.cs"
#line 616 "VectorModule.cs"
                int csharp2cuda_temp_170 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_170);
            }
#line 617 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 618 "VectorModule.cs"
            {
#line 618 "VectorModule.cs"
                bool csharp2cuda_temp_171 = (output)->valid;
#line 618 "VectorModule.cs"
                int csharp2cuda_temp_172;
#line 618 "VectorModule.cs"
                if (csharp2cuda_temp_171)
                {
#line 618 "VectorModule.cs"
                    csharp2cuda_temp_172 = row;
                }
                else
                {
#line 618 "VectorModule.cs"
                    csharp2cuda_temp_172 = 2147483647;
                }
#line 618 "VectorModule.cs"
                int index = csharp2cuda_temp_172;
                while (true)
                {
                    if (!(((index) < (second_count))))
                        break;
#line 619 "VectorModule.cs"
                    {
#line 620 "VectorModule.cs"
                        int source_index = 0;
#line 621 "VectorModule.cs"
#line 621 "VectorModule.cs"
                        float csharp2cuda_temp_175 = (b)[index];
#line 621 "VectorModule.cs"
                        int* csharp2cuda_temp_176 = &(source_index);
#line 621 "VectorModule.cs"
                        bool csharp2cuda_temp_177 = mathblocks_nonnegative_integer(csharp2cuda_temp_175, csharp2cuda_temp_176);
#line 621 "VectorModule.cs"
                        bool csharp2cuda_temp_178;
#line 621 "VectorModule.cs"
                        if (!((!(csharp2cuda_temp_177))))
                        {
#line 621 "VectorModule.cs"
                            csharp2cuda_temp_178 = ((source_index) >= (first_count));
                        }
                        else
                        {
#line 621 "VectorModule.cs"
                            csharp2cuda_temp_178 = true;
                        }
                        if (csharp2cuda_temp_178)
                        {
#line 622 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                        else
                        {
#line 624 "VectorModule.cs"
#line 624 "VectorModule.cs"
                            float* csharp2cuda_temp_179 = &((result)[index]);
#line 624 "VectorModule.cs"
                            float csharp2cuda_temp_180 = (a)[source_index];
                            (*(csharp2cuda_temp_179) = csharp2cuda_temp_180);
                        }
                    }
#line 618 "VectorModule.cs"
                    int* csharp2cuda_temp_173 = &(index);
#line 618 "VectorModule.cs"
                    int csharp2cuda_temp_174 = *(csharp2cuda_temp_173);
                    (*(csharp2cuda_temp_173) = csharp2cuda_i32_add(csharp2cuda_temp_174, threads));
                }
            }
#line 627 "VectorModule.cs"
            {
#line 627 "VectorModule.cs"
                bool csharp2cuda_temp_181 = (output)->valid;
#line 627 "VectorModule.cs"
                int csharp2cuda_temp_182;
#line 627 "VectorModule.cs"
                if (csharp2cuda_temp_181)
                {
#line 627 "VectorModule.cs"
                    csharp2cuda_temp_182 = row;
                }
                else
                {
#line 627 "VectorModule.cs"
                    csharp2cuda_temp_182 = 2147483647;
                }
#line 627 "VectorModule.cs"
                int index = csharp2cuda_temp_182;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 628 "VectorModule.cs"
#line 628 "VectorModule.cs"
                    float csharp2cuda_temp_185 = (a)[index];
                    if ((!(isfinite(csharp2cuda_temp_185))))
                    {
#line 628 "VectorModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
#line 627 "VectorModule.cs"
                    int* csharp2cuda_temp_183 = &(index);
#line 627 "VectorModule.cs"
                    int csharp2cuda_temp_184 = *(csharp2cuda_temp_183);
                    (*(csharp2cuda_temp_183) = csharp2cuda_i32_add(csharp2cuda_temp_184, threads));
                }
            }
#line 629 "VectorModule.cs"
            break;
#line 630 "VectorModule.cs"
        case 14:
#line 631 "VectorModule.cs"
#line 631 "VectorModule.cs"
            bool csharp2cuda_temp_186;
#line 631 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 632 "VectorModule.cs"
                unsigned long long csharp2cuda_temp_187 = (output)->scratch_pointer;
#line 632 "VectorModule.cs"
                bool csharp2cuda_temp_188;
#line 632 "VectorModule.cs"
                if (!(((csharp2cuda_temp_187) == (((unsigned long long)(0))))))
                {
#line 633 "VectorModule.cs"
                    int csharp2cuda_temp_189 = (first)->count;
#line 633 "VectorModule.cs"
                    float* csharp2cuda_temp_190 = &((output)->scalar_value);
#line 633 "VectorModule.cs"
                    bool csharp2cuda_temp_191 = mathblocks_vector_geometric_mean_value(a, csharp2cuda_temp_189, result, csharp2cuda_temp_190);
#line 632 "VectorModule.cs"
                    csharp2cuda_temp_188 = (!(csharp2cuda_temp_191));
                }
                else
                {
#line 632 "VectorModule.cs"
                    csharp2cuda_temp_188 = true;
                }
#line 631 "VectorModule.cs"
                csharp2cuda_temp_186 = csharp2cuda_temp_188;
            }
            else
            {
#line 631 "VectorModule.cs"
                csharp2cuda_temp_186 = false;
            }
            if (csharp2cuda_temp_186)
            {
#line 634 "VectorModule.cs"
#line 634 "VectorModule.cs"
                int* csharp2cuda_temp_192 = &((output)->valid);
                (*(csharp2cuda_temp_192) = 0);
            }
#line 635 "VectorModule.cs"
            break;
#line 636 "VectorModule.cs"
        case 16:
#line 637 "VectorModule.cs"
            if (((thread) == (0)))
#line 638 "VectorModule.cs"
            {
#line 639 "VectorModule.cs"
                int index = 0;
#line 640 "VectorModule.cs"
#line 640 "VectorModule.cs"
                float csharp2cuda_temp_193 = (second)->scalar_value;
#line 640 "VectorModule.cs"
                int* csharp2cuda_temp_194 = &(index);
#line 640 "VectorModule.cs"
                bool csharp2cuda_temp_195 = mathblocks_nonnegative_integer(csharp2cuda_temp_193, csharp2cuda_temp_194);
#line 640 "VectorModule.cs"
                bool csharp2cuda_temp_196;
#line 640 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_195))))
                {
#line 640 "VectorModule.cs"
                    int csharp2cuda_temp_197 = (first)->count;
#line 640 "VectorModule.cs"
                    csharp2cuda_temp_196 = ((index) >= (csharp2cuda_temp_197));
                }
                else
                {
#line 640 "VectorModule.cs"
                    csharp2cuda_temp_196 = true;
                }
                if (csharp2cuda_temp_196)
                {
#line 641 "VectorModule.cs"
#line 641 "VectorModule.cs"
                    int* csharp2cuda_temp_198 = &((output)->valid);
                    (*(csharp2cuda_temp_198) = 0);
                }
                else
                {
#line 643 "VectorModule.cs"
#line 643 "VectorModule.cs"
                    float* csharp2cuda_temp_199 = &((output)->scalar_value);
#line 643 "VectorModule.cs"
                    float csharp2cuda_temp_200 = (a)[index];
                    (*(csharp2cuda_temp_199) = csharp2cuda_temp_200);
                }
            }
#line 645 "VectorModule.cs"
            break;
#line 646 "VectorModule.cs"
        case 17:
        case 18:
#line 648 "VectorModule.cs"
            if (((thread) == (0)))
#line 649 "VectorModule.cs"
            {
#line 650 "VectorModule.cs"
                float csharp2cuda_temp_201;
#line 650 "VectorModule.cs"
                if (((opcode) == (17)))
                {
#line 651 "VectorModule.cs"
                    int csharp2cuda_temp_202 = (first)->count;
#line 650 "VectorModule.cs"
                    csharp2cuda_temp_201 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_202);
                }
                else
                {
#line 652 "VectorModule.cs"
                    int csharp2cuda_temp_203 = (first)->count;
#line 652 "VectorModule.cs"
                    float csharp2cuda_temp_204 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_203);
#line 650 "VectorModule.cs"
                    csharp2cuda_temp_201 = mathblocks_square_root(csharp2cuda_temp_204);
                }
#line 650 "VectorModule.cs"
                float norm = csharp2cuda_temp_201;
#line 653 "VectorModule.cs"
#line 653 "VectorModule.cs"
                float* csharp2cuda_temp_205 = &((output)->scalar_value);
                (*(csharp2cuda_temp_205) = norm);
#line 654 "VectorModule.cs"
                if ((!(isfinite(norm))))
                {
#line 654 "VectorModule.cs"
#line 654 "VectorModule.cs"
                    int* csharp2cuda_temp_206 = &((output)->valid);
                    (*(csharp2cuda_temp_206) = 0);
                }
            }
#line 656 "VectorModule.cs"
            break;
#line 657 "VectorModule.cs"
        case 19:
#line 658 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 658 "VectorModule.cs"
#line 658 "VectorModule.cs"
                float* csharp2cuda_temp_207 = &((output)->scalar_value);
#line 658 "VectorModule.cs"
                int csharp2cuda_temp_208 = (first)->count;
                (*(csharp2cuda_temp_207) = ((float)(csharp2cuda_temp_208)));
            }
#line 659 "VectorModule.cs"
            break;
#line 660 "VectorModule.cs"
        case 21:
#line 661 "VectorModule.cs"
            if (((thread) == (0)))
#line 662 "VectorModule.cs"
            {
#line 663 "VectorModule.cs"
                int count = 0;
#line 664 "VectorModule.cs"
#line 664 "VectorModule.cs"
                float csharp2cuda_temp_209 = (third)->scalar_value;
#line 664 "VectorModule.cs"
                int* csharp2cuda_temp_210 = &(count);
#line 664 "VectorModule.cs"
                bool csharp2cuda_temp_211 = mathblocks_nonnegative_integer(csharp2cuda_temp_209, csharp2cuda_temp_210);
#line 664 "VectorModule.cs"
                bool csharp2cuda_temp_212;
#line 664 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_211))))
                {
#line 664 "VectorModule.cs"
                    csharp2cuda_temp_212 = ((count) <= (0));
                }
                else
                {
#line 664 "VectorModule.cs"
                    csharp2cuda_temp_212 = true;
                }
#line 664 "VectorModule.cs"
                bool csharp2cuda_temp_213;
#line 664 "VectorModule.cs"
                if (!(csharp2cuda_temp_212))
                {
#line 664 "VectorModule.cs"
                    csharp2cuda_temp_213 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 664 "VectorModule.cs"
                    csharp2cuda_temp_213 = true;
                }
                if (csharp2cuda_temp_213)
                {
#line 665 "VectorModule.cs"
#line 665 "VectorModule.cs"
                    int* csharp2cuda_temp_214 = &((output)->valid);
                    (*(csharp2cuda_temp_214) = 0);
                }
                else
                {
#line 667 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 669 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 670 "VectorModule.cs"
            if ((output)->valid)
#line 671 "VectorModule.cs"
            {
#line 672 "VectorModule.cs"
                float start = (first)->scalar_value;
#line 673 "VectorModule.cs"
                float end = (second)->scalar_value;
#line 674 "VectorModule.cs"
                int csharp2cuda_temp_215 = (output)->count;
#line 674 "VectorModule.cs"
                float csharp2cuda_temp_216;
#line 674 "VectorModule.cs"
                if (((csharp2cuda_temp_215) == (1)))
                {
#line 674 "VectorModule.cs"
                    csharp2cuda_temp_216 = 0.0f;
                }
                else
                {
#line 674 "VectorModule.cs"
                    int csharp2cuda_temp_217 = (output)->count;
#line 674 "VectorModule.cs"
                    csharp2cuda_temp_216 = __fdiv_rn(__fsub_rn(end, start), ((float)(csharp2cuda_i32_sub(csharp2cuda_temp_217, 1))));
                }
#line 674 "VectorModule.cs"
                float step = csharp2cuda_temp_216;
#line 675 "VectorModule.cs"
                {
#line 675 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
#line 675 "VectorModule.cs"
                        int csharp2cuda_temp_220 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_220))))
                            break;
#line 676 "VectorModule.cs"
                        {
#line 678 "VectorModule.cs"
#line 678 "VectorModule.cs"
                            float* csharp2cuda_temp_221 = &((result)[index]);
#line 678 "VectorModule.cs"
                            int csharp2cuda_temp_222 = (output)->count;
#line 678 "VectorModule.cs"
                            float csharp2cuda_temp_223;
#line 678 "VectorModule.cs"
                            if (((csharp2cuda_temp_222) == (1)))
                            {
#line 678 "VectorModule.cs"
                                csharp2cuda_temp_223 = start;
                            }
                            else
                            {
#line 678 "VectorModule.cs"
                                int csharp2cuda_temp_224 = (output)->count;
#line 678 "VectorModule.cs"
                                float csharp2cuda_temp_225;
#line 678 "VectorModule.cs"
                                if (((index) == (csharp2cuda_i32_sub(csharp2cuda_temp_224, 1))))
                                {
#line 678 "VectorModule.cs"
                                    csharp2cuda_temp_225 = end;
                                }
                                else
                                {
#line 678 "VectorModule.cs"
                                    csharp2cuda_temp_225 = __fadd_rn(start, __fmul_rn(step, ((float)(index))));
                                }
#line 678 "VectorModule.cs"
                                csharp2cuda_temp_223 = csharp2cuda_temp_225;
                            }
                            (*(csharp2cuda_temp_221) = csharp2cuda_temp_223);
#line 679 "VectorModule.cs"
#line 679 "VectorModule.cs"
                            float csharp2cuda_temp_226 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_226))))
                            {
#line 679 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 675 "VectorModule.cs"
                        int* csharp2cuda_temp_218 = &(index);
#line 675 "VectorModule.cs"
                        int csharp2cuda_temp_219 = *(csharp2cuda_temp_218);
                        (*(csharp2cuda_temp_218) = csharp2cuda_i32_add(csharp2cuda_temp_219, threads));
                    }
                }
            }
#line 682 "VectorModule.cs"
            break;
#line 683 "VectorModule.cs"
        case 22:
        case 25:
#line 685 "VectorModule.cs"
            if (((thread) == (0)))
#line 686 "VectorModule.cs"
            {
#line 687 "VectorModule.cs"
#line 687 "VectorModule.cs"
                int csharp2cuda_temp_227 = (first)->count;
                if (((csharp2cuda_temp_227) <= (0)))
#line 688 "VectorModule.cs"
                {
#line 689 "VectorModule.cs"
#line 689 "VectorModule.cs"
                    int* csharp2cuda_temp_228 = &((output)->valid);
                    (*(csharp2cuda_temp_228) = 0);
#line 690 "VectorModule.cs"
                    break;
                }
#line 692 "VectorModule.cs"
                float selected = (a)[0];
#line 693 "VectorModule.cs"
                {
#line 693 "VectorModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 693 "VectorModule.cs"
                        int csharp2cuda_temp_230 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_230))))
                            break;
#line 694 "VectorModule.cs"
#line 694 "VectorModule.cs"
                        float* csharp2cuda_temp_231 = &(selected);
#line 694 "VectorModule.cs"
                        float csharp2cuda_temp_232;
#line 694 "VectorModule.cs"
                        if (((opcode) == (22)))
                        {
#line 695 "VectorModule.cs"
                            float csharp2cuda_temp_233 = (a)[index];
#line 694 "VectorModule.cs"
                            csharp2cuda_temp_232 = mathblocks_maximum(selected, csharp2cuda_temp_233);
                        }
                        else
                        {
#line 696 "VectorModule.cs"
                            float csharp2cuda_temp_234 = (a)[index];
#line 694 "VectorModule.cs"
                            csharp2cuda_temp_232 = mathblocks_minimum(selected, csharp2cuda_temp_234);
                        }
                        (*(csharp2cuda_temp_231) = csharp2cuda_temp_232);
#line 693 "VectorModule.cs"
                        int* csharp2cuda_temp_229 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_229));
                    }
                }
#line 697 "VectorModule.cs"
#line 697 "VectorModule.cs"
                float* csharp2cuda_temp_235 = &((output)->scalar_value);
                (*(csharp2cuda_temp_235) = selected);
            }
#line 699 "VectorModule.cs"
            break;
#line 700 "VectorModule.cs"
        case 23:
        case 48:
#line 702 "VectorModule.cs"
            if (((thread) == (0)))
#line 703 "VectorModule.cs"
            {
#line 704 "VectorModule.cs"
                int csharp2cuda_temp_236 = (first)->count;
#line 704 "VectorModule.cs"
                float sum = mathblocks_compensated_sum(a, csharp2cuda_temp_236);
#line 705 "VectorModule.cs"
#line 705 "VectorModule.cs"
                float* csharp2cuda_temp_237 = &((output)->scalar_value);
#line 705 "VectorModule.cs"
                float csharp2cuda_temp_238;
#line 705 "VectorModule.cs"
                if (((opcode) == (23)))
                {
#line 705 "VectorModule.cs"
                    int csharp2cuda_temp_239 = (first)->count;
#line 705 "VectorModule.cs"
                    csharp2cuda_temp_238 = __fdiv_rn(sum, ((float)(csharp2cuda_temp_239)));
                }
                else
                {
#line 705 "VectorModule.cs"
                    csharp2cuda_temp_238 = sum;
                }
                (*(csharp2cuda_temp_237) = csharp2cuda_temp_238);
#line 706 "VectorModule.cs"
#line 706 "VectorModule.cs"
                float csharp2cuda_temp_240 = (output)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_240))))
                {
#line 706 "VectorModule.cs"
#line 706 "VectorModule.cs"
                    int* csharp2cuda_temp_241 = &((output)->valid);
                    (*(csharp2cuda_temp_241) = 0);
                }
            }
#line 708 "VectorModule.cs"
            break;
#line 709 "VectorModule.cs"
        case 24:
        case 35:
#line 711 "VectorModule.cs"
            if (((thread) == (0)))
#line 712 "VectorModule.cs"
            {
#line 713 "VectorModule.cs"
                float csharp2cuda_temp_242;
#line 713 "VectorModule.cs"
                if (((opcode) == (24)))
                {
#line 713 "VectorModule.cs"
                    csharp2cuda_temp_242 = 0.5f;
                }
                else
                {
#line 713 "VectorModule.cs"
                    csharp2cuda_temp_242 = (second)->scalar_value;
                }
#line 713 "VectorModule.cs"
                float probability = csharp2cuda_temp_242;
#line 714 "VectorModule.cs"
#line 714 "VectorModule.cs"
                int csharp2cuda_temp_243 = (first)->count;
#line 714 "VectorModule.cs"
                bool csharp2cuda_temp_244;
#line 714 "VectorModule.cs"
                if (!(((csharp2cuda_temp_243) <= (0))))
                {
#line 714 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_245 = (output)->scratch_pointer;
#line 714 "VectorModule.cs"
                    csharp2cuda_temp_244 = ((csharp2cuda_temp_245) == (((unsigned long long)(0))));
                }
                else
                {
#line 714 "VectorModule.cs"
                    csharp2cuda_temp_244 = true;
                }
#line 714 "VectorModule.cs"
                bool csharp2cuda_temp_246;
#line 714 "VectorModule.cs"
                if (!(csharp2cuda_temp_244))
                {
#line 714 "VectorModule.cs"
                    csharp2cuda_temp_246 = ((probability) < (0.0f));
                }
                else
                {
#line 714 "VectorModule.cs"
                    csharp2cuda_temp_246 = true;
                }
#line 714 "VectorModule.cs"
                bool csharp2cuda_temp_247;
#line 714 "VectorModule.cs"
                if (!(csharp2cuda_temp_246))
                {
#line 714 "VectorModule.cs"
                    csharp2cuda_temp_247 = ((probability) > (1.0f));
                }
                else
                {
#line 714 "VectorModule.cs"
                    csharp2cuda_temp_247 = true;
                }
                if (csharp2cuda_temp_247)
                {
#line 716 "VectorModule.cs"
#line 716 "VectorModule.cs"
                    int* csharp2cuda_temp_248 = &((output)->valid);
                    (*(csharp2cuda_temp_248) = 0);
                }
                else
#line 718 "VectorModule.cs"
                {
#line 719 "VectorModule.cs"
#line 719 "VectorModule.cs"
                    float* csharp2cuda_temp_249 = &((output)->scalar_value);
#line 719 "VectorModule.cs"
                    float csharp2cuda_temp_250 = mathblocks_quantile(first, output, probability);
                    (*(csharp2cuda_temp_249) = csharp2cuda_temp_250);
#line 720 "VectorModule.cs"
#line 720 "VectorModule.cs"
                    float csharp2cuda_temp_251 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_251))))
                    {
#line 720 "VectorModule.cs"
#line 720 "VectorModule.cs"
                        int* csharp2cuda_temp_252 = &((output)->valid);
                        (*(csharp2cuda_temp_252) = 0);
                    }
                }
            }
#line 723 "VectorModule.cs"
            break;
#line 724 "VectorModule.cs"
        case 28:
        case 29:
#line 726 "VectorModule.cs"
            if (((thread) == (0)))
#line 727 "VectorModule.cs"
            {
#line 728 "VectorModule.cs"
#line 728 "VectorModule.cs"
                int csharp2cuda_temp_253 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_253);
#line 729 "VectorModule.cs"
#line 729 "VectorModule.cs"
                float* csharp2cuda_temp_254 = &((output)->scalar_value);
#line 729 "VectorModule.cs"
                float csharp2cuda_temp_255;
#line 729 "VectorModule.cs"
                if (((opcode) == (28)))
                {
#line 730 "VectorModule.cs"
                    int csharp2cuda_temp_256 = (first)->count;
#line 729 "VectorModule.cs"
                    csharp2cuda_temp_255 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_256);
                }
                else
                {
#line 731 "VectorModule.cs"
                    int csharp2cuda_temp_257 = (first)->count;
#line 731 "VectorModule.cs"
                    float csharp2cuda_temp_258 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_257);
#line 729 "VectorModule.cs"
                    csharp2cuda_temp_255 = mathblocks_square_root(csharp2cuda_temp_258);
                }
                (*(csharp2cuda_temp_254) = csharp2cuda_temp_255);
            }
#line 736 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 737 "VectorModule.cs"
            float norm_value = (output)->scalar_value;
#line 738 "VectorModule.cs"
            {
#line 738 "VectorModule.cs"
                bool csharp2cuda_temp_259 = (output)->valid;
#line 738 "VectorModule.cs"
                int csharp2cuda_temp_260;
#line 738 "VectorModule.cs"
                if (csharp2cuda_temp_259)
                {
#line 738 "VectorModule.cs"
                    csharp2cuda_temp_260 = row;
                }
                else
                {
#line 738 "VectorModule.cs"
                    csharp2cuda_temp_260 = 2147483647;
                }
#line 738 "VectorModule.cs"
                int index = csharp2cuda_temp_260;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 739 "VectorModule.cs"
                    {
#line 740 "VectorModule.cs"
#line 740 "VectorModule.cs"
                        float* csharp2cuda_temp_263 = &((result)[index]);
#line 740 "VectorModule.cs"
                        float csharp2cuda_temp_264 = (a)[index];
#line 740 "VectorModule.cs"
                        float csharp2cuda_temp_265 = __fdiv_rn(1.0f, norm_value);
                        (*(csharp2cuda_temp_263) = __fmul_rn(csharp2cuda_temp_264, csharp2cuda_temp_265));
#line 741 "VectorModule.cs"
#line 741 "VectorModule.cs"
                        float csharp2cuda_temp_266 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_266))))
                        {
#line 741 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 738 "VectorModule.cs"
                    int* csharp2cuda_temp_261 = &(index);
#line 738 "VectorModule.cs"
                    int csharp2cuda_temp_262 = *(csharp2cuda_temp_261);
                    (*(csharp2cuda_temp_261) = csharp2cuda_i32_add(csharp2cuda_temp_262, threads));
                }
            }
#line 743 "VectorModule.cs"
            break;
#line 744 "VectorModule.cs"
        case 30:
#line 745 "VectorModule.cs"
            if (((thread) == (0)))
#line 746 "VectorModule.cs"
            {
#line 747 "VectorModule.cs"
                mathblocks_set_vector_shape(output, 2);
#line 748 "VectorModule.cs"
                if ((output)->valid)
#line 749 "VectorModule.cs"
                {
#line 750 "VectorModule.cs"
#line 750 "VectorModule.cs"
                    float* csharp2cuda_temp_267 = &((result)[0]);
#line 750 "VectorModule.cs"
                    float csharp2cuda_temp_268 = (first)->scalar_value;
                    (*(csharp2cuda_temp_267) = csharp2cuda_temp_268);
#line 751 "VectorModule.cs"
#line 751 "VectorModule.cs"
                    float* csharp2cuda_temp_269 = &((result)[1]);
#line 751 "VectorModule.cs"
                    float csharp2cuda_temp_270 = (second)->scalar_value;
                    (*(csharp2cuda_temp_269) = csharp2cuda_temp_270);
                }
            }
#line 754 "VectorModule.cs"
            break;
#line 755 "VectorModule.cs"
        case 31:
        case 41:
        case 45:
#line 758 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 758 "VectorModule.cs"
#line 758 "VectorModule.cs"
                int csharp2cuda_temp_271 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_271);
            }
#line 759 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 760 "VectorModule.cs"
            {
#line 760 "VectorModule.cs"
                bool csharp2cuda_temp_272 = (output)->valid;
#line 760 "VectorModule.cs"
                int csharp2cuda_temp_273;
#line 760 "VectorModule.cs"
                if (csharp2cuda_temp_272)
                {
#line 760 "VectorModule.cs"
                    csharp2cuda_temp_273 = row;
                }
                else
                {
#line 760 "VectorModule.cs"
                    csharp2cuda_temp_273 = 2147483647;
                }
#line 760 "VectorModule.cs"
                int index = csharp2cuda_temp_273;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 761 "VectorModule.cs"
                    {
#line 762 "VectorModule.cs"
                        float csharp2cuda_temp_276;
#line 762 "VectorModule.cs"
                        if (((opcode) == (31)))
                        {
#line 762 "VectorModule.cs"
                            float csharp2cuda_temp_277 = (a)[index];
#line 762 "VectorModule.cs"
                            csharp2cuda_temp_276 = mathblocks_maximum(csharp2cuda_temp_277, 0.0f);
                        }
                        else
                        {
#line 763 "VectorModule.cs"
                            float csharp2cuda_temp_278;
#line 763 "VectorModule.cs"
                            if (((opcode) == (41)))
                            {
#line 763 "VectorModule.cs"
                                float csharp2cuda_temp_279 = (a)[index];
#line 763 "VectorModule.cs"
                                float csharp2cuda_temp_280 = (a)[index];
#line 763 "VectorModule.cs"
                                csharp2cuda_temp_278 = ((float)(csharp2cuda_i32_sub(((((csharp2cuda_temp_279) > (0.0f))) ? 1 : 0), ((((csharp2cuda_temp_280) < (0.0f))) ? 1 : 0))));
                            }
                            else
                            {
#line 764 "VectorModule.cs"
                                float csharp2cuda_temp_281 = (a)[index];
#line 764 "VectorModule.cs"
                                float csharp2cuda_temp_282 = (a)[index];
#line 763 "VectorModule.cs"
                                csharp2cuda_temp_278 = __fmul_rn(csharp2cuda_temp_281, csharp2cuda_temp_282);
                            }
#line 762 "VectorModule.cs"
                            csharp2cuda_temp_276 = csharp2cuda_temp_278;
                        }
#line 762 "VectorModule.cs"
                        float value = csharp2cuda_temp_276;
#line 765 "VectorModule.cs"
#line 765 "VectorModule.cs"
                        float* csharp2cuda_temp_283 = &((result)[index]);
                        (*(csharp2cuda_temp_283) = value);
#line 766 "VectorModule.cs"
#line 766 "VectorModule.cs"
                        bool csharp2cuda_temp_284;
#line 766 "VectorModule.cs"
                        if (((opcode) != (45)))
                        {
#line 766 "VectorModule.cs"
                            float csharp2cuda_temp_285 = (a)[index];
#line 766 "VectorModule.cs"
                            csharp2cuda_temp_284 = (!(isfinite(csharp2cuda_temp_285)));
                        }
                        else
                        {
#line 766 "VectorModule.cs"
                            csharp2cuda_temp_284 = false;
                        }
#line 766 "VectorModule.cs"
                        bool csharp2cuda_temp_286;
#line 766 "VectorModule.cs"
                        if (!(csharp2cuda_temp_284))
                        {
#line 766 "VectorModule.cs"
                            csharp2cuda_temp_286 = (!(isfinite(value)));
                        }
                        else
                        {
#line 766 "VectorModule.cs"
                            csharp2cuda_temp_286 = true;
                        }
                        if (csharp2cuda_temp_286)
                        {
#line 766 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 760 "VectorModule.cs"
                    int* csharp2cuda_temp_274 = &(index);
#line 760 "VectorModule.cs"
                    int csharp2cuda_temp_275 = *(csharp2cuda_temp_274);
                    (*(csharp2cuda_temp_274) = csharp2cuda_i32_add(csharp2cuda_temp_275, threads));
                }
            }
#line 768 "VectorModule.cs"
            break;
#line 769 "VectorModule.cs"
        case 32:
#line 770 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 770 "VectorModule.cs"
#line 770 "VectorModule.cs"
                int csharp2cuda_temp_287 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_287);
            }
#line 771 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 772 "VectorModule.cs"
            {
#line 772 "VectorModule.cs"
                bool csharp2cuda_temp_288 = (output)->valid;
#line 772 "VectorModule.cs"
                int csharp2cuda_temp_289;
#line 772 "VectorModule.cs"
                if (csharp2cuda_temp_288)
                {
#line 772 "VectorModule.cs"
                    csharp2cuda_temp_289 = row;
                }
                else
                {
#line 772 "VectorModule.cs"
                    csharp2cuda_temp_289 = 2147483647;
                }
#line 772 "VectorModule.cs"
                int index = csharp2cuda_temp_289;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 773 "VectorModule.cs"
                    {
#line 774 "VectorModule.cs"
#line 774 "VectorModule.cs"
                        float* csharp2cuda_temp_292 = &((result)[index]);
#line 774 "VectorModule.cs"
                        float csharp2cuda_temp_293 = (a)[index];
                        (*(csharp2cuda_temp_292) = mathblocks_power(csharp2cuda_temp_293, second_scalar));
#line 775 "VectorModule.cs"
#line 775 "VectorModule.cs"
                        float csharp2cuda_temp_294 = (a)[index];
#line 775 "VectorModule.cs"
                        bool csharp2cuda_temp_295;
#line 775 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_294)))))
                        {
#line 775 "VectorModule.cs"
                            float csharp2cuda_temp_296 = (result)[index];
#line 775 "VectorModule.cs"
                            csharp2cuda_temp_295 = (!(isfinite(csharp2cuda_temp_296)));
                        }
                        else
                        {
#line 775 "VectorModule.cs"
                            csharp2cuda_temp_295 = true;
                        }
                        if (csharp2cuda_temp_295)
                        {
#line 775 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 772 "VectorModule.cs"
                    int* csharp2cuda_temp_290 = &(index);
#line 772 "VectorModule.cs"
                    int csharp2cuda_temp_291 = *(csharp2cuda_temp_290);
                    (*(csharp2cuda_temp_290) = csharp2cuda_i32_add(csharp2cuda_temp_291, threads));
                }
            }
#line 777 "VectorModule.cs"
            break;
#line 778 "VectorModule.cs"
        case 33:
#line 779 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 779 "VectorModule.cs"
#line 779 "VectorModule.cs"
                int csharp2cuda_temp_297 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_297, 1));
            }
#line 780 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 781 "VectorModule.cs"
#line 781 "VectorModule.cs"
            bool csharp2cuda_temp_298;
#line 781 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 781 "VectorModule.cs"
                csharp2cuda_temp_298 = (output)->valid;
            }
            else
            {
#line 781 "VectorModule.cs"
                csharp2cuda_temp_298 = false;
            }
            if (csharp2cuda_temp_298)
#line 782 "VectorModule.cs"
            {
#line 783 "VectorModule.cs"
#line 783 "VectorModule.cs"
                float* csharp2cuda_temp_299 = &((result)[0]);
#line 783 "VectorModule.cs"
                float csharp2cuda_temp_300 = (second)->scalar_value;
                (*(csharp2cuda_temp_299) = csharp2cuda_temp_300);
#line 784 "VectorModule.cs"
#line 784 "VectorModule.cs"
                float csharp2cuda_temp_301 = (second)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_301))))
                {
#line 784 "VectorModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 786 "VectorModule.cs"
            {
#line 786 "VectorModule.cs"
                bool csharp2cuda_temp_302 = (output)->valid;
#line 786 "VectorModule.cs"
                int csharp2cuda_temp_303;
#line 786 "VectorModule.cs"
                if (csharp2cuda_temp_302)
                {
#line 786 "VectorModule.cs"
                    csharp2cuda_temp_303 = row;
                }
                else
                {
#line 786 "VectorModule.cs"
                    csharp2cuda_temp_303 = 2147483647;
                }
#line 786 "VectorModule.cs"
                int index = csharp2cuda_temp_303;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 787 "VectorModule.cs"
                    {
#line 788 "VectorModule.cs"
#line 788 "VectorModule.cs"
                        float* csharp2cuda_temp_306 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 788 "VectorModule.cs"
                        float csharp2cuda_temp_307 = (a)[index];
                        (*(csharp2cuda_temp_306) = csharp2cuda_temp_307);
#line 789 "VectorModule.cs"
#line 789 "VectorModule.cs"
                        float csharp2cuda_temp_308 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_308))))
                        {
#line 789 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 786 "VectorModule.cs"
                    int* csharp2cuda_temp_304 = &(index);
#line 786 "VectorModule.cs"
                    int csharp2cuda_temp_305 = *(csharp2cuda_temp_304);
                    (*(csharp2cuda_temp_304) = csharp2cuda_i32_add(csharp2cuda_temp_305, threads));
                }
            }
#line 791 "VectorModule.cs"
            break;
#line 792 "VectorModule.cs"
        case 34:
#line 793 "VectorModule.cs"
            if (((thread) == (0)))
#line 794 "VectorModule.cs"
            {
#line 795 "VectorModule.cs"
                float product = 1.0f;
#line 796 "VectorModule.cs"
                {
#line 796 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 796 "VectorModule.cs"
                        int csharp2cuda_temp_310 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_310))))
                            break;
#line 796 "VectorModule.cs"
#line 796 "VectorModule.cs"
                        float* csharp2cuda_temp_311 = &(product);
#line 796 "VectorModule.cs"
                        float csharp2cuda_temp_312 = *(csharp2cuda_temp_311);
#line 796 "VectorModule.cs"
                        float csharp2cuda_temp_313 = (a)[index];
                        (*(csharp2cuda_temp_311) = __fmul_rn(csharp2cuda_temp_312, csharp2cuda_temp_313));
#line 796 "VectorModule.cs"
                        int* csharp2cuda_temp_309 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_309));
                    }
                }
#line 797 "VectorModule.cs"
#line 797 "VectorModule.cs"
                float* csharp2cuda_temp_314 = &((output)->scalar_value);
                (*(csharp2cuda_temp_314) = product);
#line 798 "VectorModule.cs"
                if ((!(isfinite(product))))
                {
#line 798 "VectorModule.cs"
#line 798 "VectorModule.cs"
                    int* csharp2cuda_temp_315 = &((output)->valid);
                    (*(csharp2cuda_temp_315) = 0);
                }
            }
#line 800 "VectorModule.cs"
            break;
#line 801 "VectorModule.cs"
        case 36:
#line 802 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 802 "VectorModule.cs"
#line 802 "VectorModule.cs"
                int csharp2cuda_temp_316 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_316);
            }
#line 803 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 804 "VectorModule.cs"
            {
#line 804 "VectorModule.cs"
                bool csharp2cuda_temp_317 = (output)->valid;
#line 804 "VectorModule.cs"
                int csharp2cuda_temp_318;
#line 804 "VectorModule.cs"
                if (csharp2cuda_temp_317)
                {
#line 804 "VectorModule.cs"
                    csharp2cuda_temp_318 = row;
                }
                else
                {
#line 804 "VectorModule.cs"
                    csharp2cuda_temp_318 = 2147483647;
                }
#line 804 "VectorModule.cs"
                int index = csharp2cuda_temp_318;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 805 "VectorModule.cs"
                    {
#line 808 "VectorModule.cs"
#line 808 "VectorModule.cs"
                        float* csharp2cuda_temp_321 = &((result)[index]);
#line 808 "VectorModule.cs"
                        float csharp2cuda_temp_322 = mathblocks_vector_rank_at(a, first_count, index);
                        (*(csharp2cuda_temp_321) = csharp2cuda_temp_322);
#line 809 "VectorModule.cs"
#line 809 "VectorModule.cs"
                        float csharp2cuda_temp_323 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_323))))
                        {
#line 809 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 804 "VectorModule.cs"
                    int* csharp2cuda_temp_319 = &(index);
#line 804 "VectorModule.cs"
                    int csharp2cuda_temp_320 = *(csharp2cuda_temp_319);
                    (*(csharp2cuda_temp_319) = csharp2cuda_i32_add(csharp2cuda_temp_320, threads));
                }
            }
#line 811 "VectorModule.cs"
            break;
#line 812 "VectorModule.cs"
        case 37:
#line 813 "VectorModule.cs"
            if (((thread) == (0)))
#line 814 "VectorModule.cs"
            {
#line 815 "VectorModule.cs"
                int count = 0;
#line 816 "VectorModule.cs"
#line 816 "VectorModule.cs"
                float csharp2cuda_temp_324 = (second)->scalar_value;
#line 816 "VectorModule.cs"
                int* csharp2cuda_temp_325 = &(count);
#line 816 "VectorModule.cs"
                bool csharp2cuda_temp_326 = mathblocks_nonnegative_integer(csharp2cuda_temp_324, csharp2cuda_temp_325);
#line 816 "VectorModule.cs"
                bool csharp2cuda_temp_327;
#line 816 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_326))))
                {
#line 816 "VectorModule.cs"
                    csharp2cuda_temp_327 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 816 "VectorModule.cs"
                    csharp2cuda_temp_327 = true;
                }
                if (csharp2cuda_temp_327)
                {
#line 817 "VectorModule.cs"
#line 817 "VectorModule.cs"
                    int* csharp2cuda_temp_328 = &((output)->valid);
                    (*(csharp2cuda_temp_328) = 0);
                }
                else
                {
#line 819 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 821 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 822 "VectorModule.cs"
            {
#line 822 "VectorModule.cs"
                bool csharp2cuda_temp_329 = (output)->valid;
#line 822 "VectorModule.cs"
                int csharp2cuda_temp_330;
#line 822 "VectorModule.cs"
                if (csharp2cuda_temp_329)
                {
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_330 = row;
                }
                else
                {
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_330 = 2147483647;
                }
#line 822 "VectorModule.cs"
                int index = csharp2cuda_temp_330;
                while (true)
                {
#line 822 "VectorModule.cs"
                    int csharp2cuda_temp_333 = (output)->count;
                    if (!(((index) < (csharp2cuda_temp_333))))
                        break;
#line 823 "VectorModule.cs"
#line 823 "VectorModule.cs"
                    float* csharp2cuda_temp_334 = &((result)[index]);
                    (*(csharp2cuda_temp_334) = first_scalar);
#line 822 "VectorModule.cs"
                    int* csharp2cuda_temp_331 = &(index);
#line 822 "VectorModule.cs"
                    int csharp2cuda_temp_332 = *(csharp2cuda_temp_331);
                    (*(csharp2cuda_temp_331) = csharp2cuda_i32_add(csharp2cuda_temp_332, threads));
                }
            }
#line 824 "VectorModule.cs"
            break;
#line 825 "VectorModule.cs"
        case 38:
#line 826 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 826 "VectorModule.cs"
#line 826 "VectorModule.cs"
                int csharp2cuda_temp_335 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_335);
            }
#line 827 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 828 "VectorModule.cs"
            {
#line 828 "VectorModule.cs"
                bool csharp2cuda_temp_336 = (output)->valid;
#line 828 "VectorModule.cs"
                int csharp2cuda_temp_337;
#line 828 "VectorModule.cs"
                if (csharp2cuda_temp_336)
                {
#line 828 "VectorModule.cs"
                    csharp2cuda_temp_337 = row;
                }
                else
                {
#line 828 "VectorModule.cs"
                    csharp2cuda_temp_337 = 2147483647;
                }
#line 828 "VectorModule.cs"
                int index = csharp2cuda_temp_337;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 829 "VectorModule.cs"
                    {
#line 830 "VectorModule.cs"
#line 830 "VectorModule.cs"
                        float* csharp2cuda_temp_340 = &((result)[index]);
#line 830 "VectorModule.cs"
                        float csharp2cuda_temp_341 = (a)[csharp2cuda_i32_sub(csharp2cuda_i32_sub(first_count, index), 1)];
                        (*(csharp2cuda_temp_340) = csharp2cuda_temp_341);
#line 831 "VectorModule.cs"
#line 831 "VectorModule.cs"
                        float csharp2cuda_temp_342 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_342))))
                        {
#line 831 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 828 "VectorModule.cs"
                    int* csharp2cuda_temp_338 = &(index);
#line 828 "VectorModule.cs"
                    int csharp2cuda_temp_339 = *(csharp2cuda_temp_338);
                    (*(csharp2cuda_temp_338) = csharp2cuda_i32_add(csharp2cuda_temp_339, threads));
                }
            }
#line 833 "VectorModule.cs"
            break;
#line 834 "VectorModule.cs"
        case 39:
#line 835 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 835 "VectorModule.cs"
#line 835 "VectorModule.cs"
                int csharp2cuda_temp_343 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_343);
            }
#line 836 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 837 "VectorModule.cs"
            {
#line 837 "VectorModule.cs"
                bool csharp2cuda_temp_344 = (output)->valid;
#line 837 "VectorModule.cs"
                int csharp2cuda_temp_345;
#line 837 "VectorModule.cs"
                if (csharp2cuda_temp_344)
                {
#line 837 "VectorModule.cs"
                    csharp2cuda_temp_345 = row;
                }
                else
                {
#line 837 "VectorModule.cs"
                    csharp2cuda_temp_345 = 2147483647;
                }
#line 837 "VectorModule.cs"
                int index = csharp2cuda_temp_345;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 838 "VectorModule.cs"
                    {
#line 839 "VectorModule.cs"
#line 839 "VectorModule.cs"
                        float* csharp2cuda_temp_348 = &((result)[index]);
#line 839 "VectorModule.cs"
                        float csharp2cuda_temp_349 = (a)[index];
                        (*(csharp2cuda_temp_348) = __fmul_rn(csharp2cuda_temp_349, second_scalar));
#line 840 "VectorModule.cs"
#line 840 "VectorModule.cs"
                        float csharp2cuda_temp_350 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_350))))
                        {
#line 840 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 837 "VectorModule.cs"
                    int* csharp2cuda_temp_346 = &(index);
#line 837 "VectorModule.cs"
                    int csharp2cuda_temp_347 = *(csharp2cuda_temp_346);
                    (*(csharp2cuda_temp_346) = csharp2cuda_i32_add(csharp2cuda_temp_347, threads));
                }
            }
#line 842 "VectorModule.cs"
            break;
#line 843 "VectorModule.cs"
        case 40:
#line 844 "VectorModule.cs"
            if (((thread) == (0)))
#line 845 "VectorModule.cs"
            {
#line 846 "VectorModule.cs"
#line 846 "VectorModule.cs"
                int csharp2cuda_temp_351 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_351);
#line 847 "VectorModule.cs"
#line 847 "VectorModule.cs"
                int csharp2cuda_temp_352 = (first)->count;
#line 847 "VectorModule.cs"
                int csharp2cuda_temp_353 = (second)->count;
#line 847 "VectorModule.cs"
                bool csharp2cuda_temp_354;
#line 847 "VectorModule.cs"
                if (!(((csharp2cuda_temp_352) != (csharp2cuda_temp_353))))
                {
#line 847 "VectorModule.cs"
                    int csharp2cuda_temp_355 = (first)->count;
#line 847 "VectorModule.cs"
                    int csharp2cuda_temp_356 = (third)->count;
#line 847 "VectorModule.cs"
                    csharp2cuda_temp_354 = ((csharp2cuda_temp_355) != (csharp2cuda_temp_356));
                }
                else
                {
#line 847 "VectorModule.cs"
                    csharp2cuda_temp_354 = true;
                }
                if (csharp2cuda_temp_354)
                {
#line 847 "VectorModule.cs"
#line 847 "VectorModule.cs"
                    int* csharp2cuda_temp_357 = &((output)->valid);
                    (*(csharp2cuda_temp_357) = 0);
                }
            }
#line 849 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 850 "VectorModule.cs"
            {
#line 850 "VectorModule.cs"
                bool csharp2cuda_temp_358 = (output)->valid;
#line 850 "VectorModule.cs"
                int csharp2cuda_temp_359;
#line 850 "VectorModule.cs"
                if (csharp2cuda_temp_358)
                {
#line 850 "VectorModule.cs"
                    csharp2cuda_temp_359 = row;
                }
                else
                {
#line 850 "VectorModule.cs"
                    csharp2cuda_temp_359 = 2147483647;
                }
#line 850 "VectorModule.cs"
                int index = csharp2cuda_temp_359;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 851 "VectorModule.cs"
                    {
#line 853 "VectorModule.cs"
#line 853 "VectorModule.cs"
                        float csharp2cuda_temp_362 = (b)[index];
#line 853 "VectorModule.cs"
                        bool csharp2cuda_temp_363;
#line 853 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_362)))))
                        {
#line 853 "VectorModule.cs"
                            float csharp2cuda_temp_364 = (c)[index];
#line 853 "VectorModule.cs"
                            csharp2cuda_temp_363 = (!(isfinite(csharp2cuda_temp_364)));
                        }
                        else
                        {
#line 853 "VectorModule.cs"
                            csharp2cuda_temp_363 = true;
                        }
                        if (csharp2cuda_temp_363)
                        {
#line 853 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 854 "VectorModule.cs"
#line 854 "VectorModule.cs"
                        float* csharp2cuda_temp_365 = &((result)[index]);
#line 854 "VectorModule.cs"
                        bool csharp2cuda_temp_366 = (boolean_a)[index];
#line 854 "VectorModule.cs"
                        float csharp2cuda_temp_367;
#line 854 "VectorModule.cs"
                        if (csharp2cuda_temp_366)
                        {
#line 854 "VectorModule.cs"
                            csharp2cuda_temp_367 = (b)[index];
                        }
                        else
                        {
#line 854 "VectorModule.cs"
                            csharp2cuda_temp_367 = (c)[index];
                        }
                        (*(csharp2cuda_temp_365) = csharp2cuda_temp_367);
                    }
#line 850 "VectorModule.cs"
                    int* csharp2cuda_temp_360 = &(index);
#line 850 "VectorModule.cs"
                    int csharp2cuda_temp_361 = *(csharp2cuda_temp_360);
                    (*(csharp2cuda_temp_360) = csharp2cuda_i32_add(csharp2cuda_temp_361, threads));
                }
            }
#line 856 "VectorModule.cs"
            break;
#line 857 "VectorModule.cs"
        case 42:
#line 858 "VectorModule.cs"
            if (((thread) == (0)))
#line 859 "VectorModule.cs"
            {
#line 860 "VectorModule.cs"
                int start = 0;
#line 861 "VectorModule.cs"
                int length = 0;
#line 862 "VectorModule.cs"
#line 862 "VectorModule.cs"
                float csharp2cuda_temp_368 = (second)->scalar_value;
#line 862 "VectorModule.cs"
                int* csharp2cuda_temp_369 = &(start);
#line 862 "VectorModule.cs"
                bool csharp2cuda_temp_370 = mathblocks_nonnegative_integer(csharp2cuda_temp_368, csharp2cuda_temp_369);
#line 862 "VectorModule.cs"
                bool csharp2cuda_temp_371;
#line 862 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_370))))
                {
#line 863 "VectorModule.cs"
                    float csharp2cuda_temp_372 = (third)->scalar_value;
#line 863 "VectorModule.cs"
                    int* csharp2cuda_temp_373 = &(length);
#line 863 "VectorModule.cs"
                    bool csharp2cuda_temp_374 = mathblocks_nonnegative_integer(csharp2cuda_temp_372, csharp2cuda_temp_373);
#line 862 "VectorModule.cs"
                    csharp2cuda_temp_371 = (!(csharp2cuda_temp_374));
                }
                else
                {
#line 862 "VectorModule.cs"
                    csharp2cuda_temp_371 = true;
                }
#line 862 "VectorModule.cs"
                bool csharp2cuda_temp_375;
#line 862 "VectorModule.cs"
                if (!(csharp2cuda_temp_371))
                {
#line 864 "VectorModule.cs"
                    int csharp2cuda_temp_376 = (first)->count;
#line 862 "VectorModule.cs"
                    csharp2cuda_temp_375 = ((start) > (csharp2cuda_temp_376));
                }
                else
                {
#line 862 "VectorModule.cs"
                    csharp2cuda_temp_375 = true;
                }
#line 862 "VectorModule.cs"
                bool csharp2cuda_temp_377;
#line 862 "VectorModule.cs"
                if (!(csharp2cuda_temp_375))
                {
#line 864 "VectorModule.cs"
                    int csharp2cuda_temp_378 = (first)->count;
#line 862 "VectorModule.cs"
                    csharp2cuda_temp_377 = ((length) > (csharp2cuda_i32_sub(csharp2cuda_temp_378, start)));
                }
                else
                {
#line 862 "VectorModule.cs"
                    csharp2cuda_temp_377 = true;
                }
                if (csharp2cuda_temp_377)
                {
#line 865 "VectorModule.cs"
#line 865 "VectorModule.cs"
                    int* csharp2cuda_temp_379 = &((output)->valid);
                    (*(csharp2cuda_temp_379) = 0);
                }
                else
                {
#line 867 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, length);
                }
            }
#line 869 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 870 "VectorModule.cs"
            if ((output)->valid)
#line 871 "VectorModule.cs"
            {
#line 872 "VectorModule.cs"
                float csharp2cuda_temp_380 = (second)->scalar_value;
#line 872 "VectorModule.cs"
                int start = csharp2cuda_f64_to_i32(csharp2cuda_temp_380);
#line 873 "VectorModule.cs"
                {
#line 873 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
#line 873 "VectorModule.cs"
                        int csharp2cuda_temp_383 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_383))))
                            break;
#line 874 "VectorModule.cs"
#line 874 "VectorModule.cs"
                        float* csharp2cuda_temp_384 = &((result)[index]);
#line 874 "VectorModule.cs"
                        float csharp2cuda_temp_385 = (a)[csharp2cuda_i32_add(start, index)];
                        (*(csharp2cuda_temp_384) = csharp2cuda_temp_385);
#line 873 "VectorModule.cs"
                        int* csharp2cuda_temp_381 = &(index);
#line 873 "VectorModule.cs"
                        int csharp2cuda_temp_382 = *(csharp2cuda_temp_381);
                        (*(csharp2cuda_temp_381) = csharp2cuda_i32_add(csharp2cuda_temp_382, threads));
                    }
                }
            }
#line 878 "VectorModule.cs"
            {
#line 878 "VectorModule.cs"
                bool csharp2cuda_temp_386 = (output)->valid;
#line 878 "VectorModule.cs"
                int csharp2cuda_temp_387;
#line 878 "VectorModule.cs"
                if (csharp2cuda_temp_386)
                {
#line 878 "VectorModule.cs"
                    csharp2cuda_temp_387 = row;
                }
                else
                {
#line 878 "VectorModule.cs"
                    csharp2cuda_temp_387 = 2147483647;
                }
#line 878 "VectorModule.cs"
                int index = csharp2cuda_temp_387;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 879 "VectorModule.cs"
#line 879 "VectorModule.cs"
                    float csharp2cuda_temp_390 = (a)[index];
                    if ((!(isfinite(csharp2cuda_temp_390))))
                    {
#line 879 "VectorModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
#line 878 "VectorModule.cs"
                    int* csharp2cuda_temp_388 = &(index);
#line 878 "VectorModule.cs"
                    int csharp2cuda_temp_389 = *(csharp2cuda_temp_388);
                    (*(csharp2cuda_temp_388) = csharp2cuda_i32_add(csharp2cuda_temp_389, threads));
                }
            }
#line 880 "VectorModule.cs"
            break;
#line 881 "VectorModule.cs"
        case 43:
#line 882 "VectorModule.cs"
            if (((thread) == (0)))
#line 883 "VectorModule.cs"
            {
#line 884 "VectorModule.cs"
#line 884 "VectorModule.cs"
                int csharp2cuda_temp_391 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_391);
#line 885 "VectorModule.cs"
                if ((output)->valid)
                {
#line 885 "VectorModule.cs"
                    mathblocks_copy_and_sort(first, output);
                }
            }
#line 887 "VectorModule.cs"
            break;
#line 888 "VectorModule.cs"
        case 46:
#line 889 "VectorModule.cs"
            if (((thread) == (0)))
#line 890 "VectorModule.cs"
            {
#line 891 "VectorModule.cs"
#line 891 "VectorModule.cs"
                int csharp2cuda_temp_392 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_392);
#line 892 "VectorModule.cs"
#line 892 "VectorModule.cs"
                bool csharp2cuda_temp_393 = (output)->valid;
#line 892 "VectorModule.cs"
                bool csharp2cuda_temp_394;
#line 892 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_393))))
                {
#line 892 "VectorModule.cs"
                    int csharp2cuda_temp_395 = (first)->count;
#line 892 "VectorModule.cs"
                    csharp2cuda_temp_394 = ((csharp2cuda_temp_395) <= (0));
                }
                else
                {
#line 892 "VectorModule.cs"
                    csharp2cuda_temp_394 = true;
                }
                if (csharp2cuda_temp_394)
#line 893 "VectorModule.cs"
                {
#line 894 "VectorModule.cs"
#line 894 "VectorModule.cs"
                    int* csharp2cuda_temp_396 = &((output)->valid);
                    (*(csharp2cuda_temp_396) = 0);
#line 895 "VectorModule.cs"
                    break;
                }
#line 897 "VectorModule.cs"
                float mean = 0.0f;
#line 898 "VectorModule.cs"
                float deviation = 0.0f;
#line 899 "VectorModule.cs"
#line 899 "VectorModule.cs"
                int csharp2cuda_temp_397 = (first)->count;
#line 899 "VectorModule.cs"
                float* csharp2cuda_temp_398 = &(mean);
#line 899 "VectorModule.cs"
                float* csharp2cuda_temp_399 = &(deviation);
                mathblocks_vector_standardize_moments(a, csharp2cuda_temp_397, csharp2cuda_temp_398, csharp2cuda_temp_399);
#line 900 "VectorModule.cs"
                {
#line 900 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 900 "VectorModule.cs"
                        int csharp2cuda_temp_401 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_401))))
                            break;
#line 901 "VectorModule.cs"
                        {
#line 902 "VectorModule.cs"
#line 902 "VectorModule.cs"
                            float* csharp2cuda_temp_402 = &((result)[index]);
#line 902 "VectorModule.cs"
                            float csharp2cuda_temp_403 = (a)[index];
#line 902 "VectorModule.cs"
                            float csharp2cuda_temp_404 = __fdiv_rn(__fsub_rn(csharp2cuda_temp_403, mean), deviation);
                            (*(csharp2cuda_temp_402) = csharp2cuda_temp_404);
#line 903 "VectorModule.cs"
#line 903 "VectorModule.cs"
                            float csharp2cuda_temp_405 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_405))))
                            {
#line 903 "VectorModule.cs"
#line 903 "VectorModule.cs"
                                int* csharp2cuda_temp_406 = &((output)->valid);
                                (*(csharp2cuda_temp_406) = 0);
                            }
                        }
#line 900 "VectorModule.cs"
                        int* csharp2cuda_temp_400 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_400));
                    }
                }
            }
#line 906 "VectorModule.cs"
            break;
#line 907 "VectorModule.cs"
        case 49:
#line 908 "VectorModule.cs"
            if (((thread) == (0)))
#line 909 "VectorModule.cs"
            {
#line 910 "VectorModule.cs"
                int count = 0;
#line 911 "VectorModule.cs"
                {
#line 911 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 911 "VectorModule.cs"
                        int csharp2cuda_temp_408 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_408))))
                            break;
#line 912 "VectorModule.cs"
                        {
#line 913 "VectorModule.cs"
                            bool found = false;
#line 914 "VectorModule.cs"
                            {
#line 914 "VectorModule.cs"
                                int prior = 0;
                                while (true)
                                {
                                    if (!(((prior) < (count))))
                                        break;
#line 915 "VectorModule.cs"
#line 915 "VectorModule.cs"
                                    float csharp2cuda_temp_410 = (result)[prior];
#line 915 "VectorModule.cs"
                                    float csharp2cuda_temp_411 = (a)[index];
                                    if (((csharp2cuda_temp_410) == (csharp2cuda_temp_411)))
#line 915 "VectorModule.cs"
                                    {
#line 915 "VectorModule.cs"
#line 915 "VectorModule.cs"
                                        bool* csharp2cuda_temp_412 = &(found);
                                        (*(csharp2cuda_temp_412) = true);
#line 915 "VectorModule.cs"
                                        break;
                                    }
#line 914 "VectorModule.cs"
                                    int* csharp2cuda_temp_409 = &(prior);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_409));
                                }
                            }
#line 916 "VectorModule.cs"
                            if ((!(found)))
                            {
#line 916 "VectorModule.cs"
#line 916 "VectorModule.cs"
                                int* csharp2cuda_temp_413 = &(count);
#line 916 "VectorModule.cs"
                                int csharp2cuda_temp_414 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_413));
#line 916 "VectorModule.cs"
                                float* csharp2cuda_temp_415 = &((result)[csharp2cuda_temp_414]);
#line 916 "VectorModule.cs"
                                float csharp2cuda_temp_416 = (a)[index];
                                (*(csharp2cuda_temp_415) = csharp2cuda_temp_416);
                            }
                        }
#line 911 "VectorModule.cs"
                        int* csharp2cuda_temp_407 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_407));
                    }
                }
#line 918 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 920 "VectorModule.cs"
            break;
#line 921 "VectorModule.cs"
        case 50:
        case 52:
        case 55:
#line 924 "VectorModule.cs"
            {
#line 925 "VectorModule.cs"
                if (((thread) == (0)))
#line 926 "VectorModule.cs"
                {
#line 927 "VectorModule.cs"
#line 927 "VectorModule.cs"
                    int* csharp2cuda_temp_417 = &((output)->boolean_value);
#line 927 "VectorModule.cs"
                    int csharp2cuda_temp_418;
#line 927 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 927 "VectorModule.cs"
                        csharp2cuda_temp_418 = 1;
                    }
                    else
                    {
#line 927 "VectorModule.cs"
                        csharp2cuda_temp_418 = 0;
                    }
                    (*(csharp2cuda_temp_417) = csharp2cuda_temp_418);
#line 928 "VectorModule.cs"
#line 928 "VectorModule.cs"
                    float* csharp2cuda_temp_419 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_419) = 0.0f);
                }
#line 930 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 931 "VectorModule.cs"
                int local_count = 0;
#line 932 "VectorModule.cs"
                bool local_all = true;
#line 933 "VectorModule.cs"
                bool local_any = false;
#line 934 "VectorModule.cs"
                {
#line 934 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
                        if (!(((index) < (first_count))))
                            break;
#line 935 "VectorModule.cs"
                        {
#line 936 "VectorModule.cs"
                            int csharp2cuda_temp_422 = (boolean_a)[index];
#line 936 "VectorModule.cs"
                            bool value = ((csharp2cuda_temp_422) != (0));
#line 937 "VectorModule.cs"
                            if (value)
                            {
#line 937 "VectorModule.cs"
#line 937 "VectorModule.cs"
                                int* csharp2cuda_temp_423 = &(local_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_423));
                            }
#line 938 "VectorModule.cs"
#line 938 "VectorModule.cs"
                            bool* csharp2cuda_temp_424 = &(local_all);
#line 938 "VectorModule.cs"
                            bool csharp2cuda_temp_425;
#line 938 "VectorModule.cs"
                            if (local_all)
                            {
#line 938 "VectorModule.cs"
                                csharp2cuda_temp_425 = value;
                            }
                            else
                            {
#line 938 "VectorModule.cs"
                                csharp2cuda_temp_425 = false;
                            }
                            (*(csharp2cuda_temp_424) = csharp2cuda_temp_425);
#line 939 "VectorModule.cs"
#line 939 "VectorModule.cs"
                            bool* csharp2cuda_temp_426 = &(local_any);
#line 939 "VectorModule.cs"
                            bool csharp2cuda_temp_427;
#line 939 "VectorModule.cs"
                            if (!(local_any))
                            {
#line 939 "VectorModule.cs"
                                csharp2cuda_temp_427 = value;
                            }
                            else
                            {
#line 939 "VectorModule.cs"
                                csharp2cuda_temp_427 = true;
                            }
                            (*(csharp2cuda_temp_426) = csharp2cuda_temp_427);
                        }
#line 934 "VectorModule.cs"
                        int* csharp2cuda_temp_420 = &(index);
#line 934 "VectorModule.cs"
                        int csharp2cuda_temp_421 = *(csharp2cuda_temp_420);
                        (*(csharp2cuda_temp_420) = csharp2cuda_i32_add(csharp2cuda_temp_421, threads));
                    }
                }
#line 947 "VectorModule.cs"
                int lane = csharp2cuda_i32_rem(threadIdx.x, 32);
#line 948 "VectorModule.cs"
                if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(threadIdx.x, lane), 32)) <= (blockDim.x)))
#line 949 "VectorModule.cs"
                {
#line 950 "VectorModule.cs"
                    int csharp2cuda_temp_428;
#line 950 "VectorModule.cs"
                    if (((opcode) == (55)))
                    {
#line 950 "VectorModule.cs"
                        csharp2cuda_temp_428 = local_count;
                    }
                    else
                    {
#line 950 "VectorModule.cs"
                        int csharp2cuda_temp_429;
#line 950 "VectorModule.cs"
                        if (((opcode) == (50)))
                        {
#line 950 "VectorModule.cs"
                            int csharp2cuda_temp_430;
#line 950 "VectorModule.cs"
                            if (local_all)
                            {
#line 950 "VectorModule.cs"
                                csharp2cuda_temp_430 = 1;
                            }
                            else
                            {
#line 950 "VectorModule.cs"
                                csharp2cuda_temp_430 = 0;
                            }
#line 950 "VectorModule.cs"
                            csharp2cuda_temp_429 = csharp2cuda_temp_430;
                        }
                        else
                        {
#line 950 "VectorModule.cs"
                            int csharp2cuda_temp_431;
#line 950 "VectorModule.cs"
                            if (local_any)
                            {
#line 950 "VectorModule.cs"
                                csharp2cuda_temp_431 = 1;
                            }
                            else
                            {
#line 950 "VectorModule.cs"
                                csharp2cuda_temp_431 = 0;
                            }
#line 950 "VectorModule.cs"
                            csharp2cuda_temp_429 = csharp2cuda_temp_431;
                        }
#line 950 "VectorModule.cs"
                        csharp2cuda_temp_428 = csharp2cuda_temp_429;
                    }
#line 950 "VectorModule.cs"
                    int combined = csharp2cuda_temp_428;
#line 951 "VectorModule.cs"
                    {
#line 951 "VectorModule.cs"
                        int offset = 16;
                        while (true)
                        {
                            if (!(((offset) > (0))))
                                break;
#line 952 "VectorModule.cs"
                            {
#line 953 "VectorModule.cs"
                                int other = __shfl_down_sync(4294967295u, combined, ((unsigned int)(offset)), 32);
#line 954 "VectorModule.cs"
#line 954 "VectorModule.cs"
                                int* csharp2cuda_temp_434 = &(combined);
#line 954 "VectorModule.cs"
                                int csharp2cuda_temp_435;
#line 954 "VectorModule.cs"
                                if (((opcode) == (55)))
                                {
#line 954 "VectorModule.cs"
                                    csharp2cuda_temp_435 = csharp2cuda_i32_add(combined, other);
                                }
                                else
                                {
#line 954 "VectorModule.cs"
                                    int csharp2cuda_temp_436;
#line 954 "VectorModule.cs"
                                    if (((opcode) == (50)))
                                    {
#line 954 "VectorModule.cs"
                                        csharp2cuda_temp_436 = csharp2cuda_i32_and(combined, other);
                                    }
                                    else
                                    {
#line 954 "VectorModule.cs"
                                        csharp2cuda_temp_436 = csharp2cuda_i32_or(combined, other);
                                    }
#line 954 "VectorModule.cs"
                                    csharp2cuda_temp_435 = csharp2cuda_temp_436;
                                }
                                (*(csharp2cuda_temp_434) = csharp2cuda_temp_435);
                            }
#line 951 "VectorModule.cs"
                            int* csharp2cuda_temp_432 = &(offset);
#line 951 "VectorModule.cs"
                            int csharp2cuda_temp_433 = *(csharp2cuda_temp_432);
                            (*(csharp2cuda_temp_432) = csharp2cuda_i32_div(csharp2cuda_temp_433, 2));
                        }
                    }
#line 956 "VectorModule.cs"
#line 956 "VectorModule.cs"
                    int* csharp2cuda_temp_437 = &(local_count);
#line 956 "VectorModule.cs"
                    int csharp2cuda_temp_438;
#line 956 "VectorModule.cs"
                    if (((lane) == (0)))
                    {
#line 956 "VectorModule.cs"
                        csharp2cuda_temp_438 = combined;
                    }
                    else
                    {
#line 956 "VectorModule.cs"
                        csharp2cuda_temp_438 = 0;
                    }
                    (*(csharp2cuda_temp_437) = csharp2cuda_temp_438);
#line 957 "VectorModule.cs"
#line 957 "VectorModule.cs"
                    bool* csharp2cuda_temp_439 = &(local_all);
#line 957 "VectorModule.cs"
                    bool csharp2cuda_temp_440;
#line 957 "VectorModule.cs"
                    if (!(((lane) != (0))))
                    {
#line 957 "VectorModule.cs"
                        csharp2cuda_temp_440 = ((combined) != (0));
                    }
                    else
                    {
#line 957 "VectorModule.cs"
                        csharp2cuda_temp_440 = true;
                    }
                    (*(csharp2cuda_temp_439) = csharp2cuda_temp_440);
#line 958 "VectorModule.cs"
#line 958 "VectorModule.cs"
                    bool* csharp2cuda_temp_441 = &(local_any);
#line 958 "VectorModule.cs"
                    bool csharp2cuda_temp_442;
#line 958 "VectorModule.cs"
                    if (((lane) == (0)))
                    {
#line 958 "VectorModule.cs"
                        csharp2cuda_temp_442 = ((combined) != (0));
                    }
                    else
                    {
#line 958 "VectorModule.cs"
                        csharp2cuda_temp_442 = false;
                    }
                    (*(csharp2cuda_temp_441) = csharp2cuda_temp_442);
                }
#line 960 "VectorModule.cs"
#line 960 "VectorModule.cs"
                bool csharp2cuda_temp_443;
#line 960 "VectorModule.cs"
                if (((opcode) == (55)))
                {
#line 960 "VectorModule.cs"
                    csharp2cuda_temp_443 = ((local_count) != (0));
                }
                else
                {
#line 960 "VectorModule.cs"
                    csharp2cuda_temp_443 = false;
                }
                if (csharp2cuda_temp_443)
                {
#line 961 "VectorModule.cs"
                    atomicAdd(&((output)->boolean_value), local_count);
                }
                else
                {
#line 962 "VectorModule.cs"
#line 962 "VectorModule.cs"
                    bool csharp2cuda_temp_444;
#line 962 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 962 "VectorModule.cs"
                        csharp2cuda_temp_444 = (!(local_all));
                    }
                    else
                    {
#line 962 "VectorModule.cs"
                        csharp2cuda_temp_444 = false;
                    }
                    if (csharp2cuda_temp_444)
                    {
#line 963 "VectorModule.cs"
                        atomicExch(&((output)->boolean_value), 0);
                    }
                    else
                    {
#line 964 "VectorModule.cs"
#line 964 "VectorModule.cs"
                        bool csharp2cuda_temp_445;
#line 964 "VectorModule.cs"
                        if (((opcode) == (52)))
                        {
#line 964 "VectorModule.cs"
                            csharp2cuda_temp_445 = local_any;
                        }
                        else
                        {
#line 964 "VectorModule.cs"
                            csharp2cuda_temp_445 = false;
                        }
                        if (csharp2cuda_temp_445)
                        {
#line 965 "VectorModule.cs"
                            atomicExch(&((output)->boolean_value), 1);
                        }
                    }
                }
#line 966 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 967 "VectorModule.cs"
#line 967 "VectorModule.cs"
                bool csharp2cuda_temp_446;
#line 967 "VectorModule.cs"
                if (!(((phase) == (0))))
                {
#line 967 "VectorModule.cs"
                    csharp2cuda_temp_446 = ((phase) == (3));
                }
                else
                {
#line 967 "VectorModule.cs"
                    csharp2cuda_temp_446 = true;
                }
#line 967 "VectorModule.cs"
                bool csharp2cuda_temp_447;
#line 967 "VectorModule.cs"
                if (csharp2cuda_temp_446)
                {
#line 967 "VectorModule.cs"
                    csharp2cuda_temp_447 = ((threadIdx.x) == (0));
                }
                else
                {
#line 967 "VectorModule.cs"
                    csharp2cuda_temp_447 = false;
                }
#line 967 "VectorModule.cs"
                bool csharp2cuda_temp_448;
#line 967 "VectorModule.cs"
                if (csharp2cuda_temp_447)
                {
#line 967 "VectorModule.cs"
                    csharp2cuda_temp_448 = ((opcode) == (55));
                }
                else
                {
#line 967 "VectorModule.cs"
                    csharp2cuda_temp_448 = false;
                }
                if (csharp2cuda_temp_448)
#line 968 "VectorModule.cs"
                {
#line 969 "VectorModule.cs"
#line 969 "VectorModule.cs"
                    float* csharp2cuda_temp_449 = &((output)->scalar_value);
#line 969 "VectorModule.cs"
                    int csharp2cuda_temp_450 = (output)->boolean_value;
                    (*(csharp2cuda_temp_449) = ((float)(csharp2cuda_temp_450)));
#line 970 "VectorModule.cs"
#line 970 "VectorModule.cs"
                    int* csharp2cuda_temp_451 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_451) = 0);
                }
#line 972 "VectorModule.cs"
                break;
            }
#line 974 "VectorModule.cs"
        case 51:
        case 54:
        case 57:
#line 977 "VectorModule.cs"
            if (((thread) == (0)))
#line 978 "VectorModule.cs"
            {
#line 979 "VectorModule.cs"
#line 979 "VectorModule.cs"
                int csharp2cuda_temp_452 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_452);
#line 980 "VectorModule.cs"
#line 980 "VectorModule.cs"
                int csharp2cuda_temp_453 = (first)->count;
#line 980 "VectorModule.cs"
                int csharp2cuda_temp_454 = (second)->count;
                if (((csharp2cuda_temp_453) != (csharp2cuda_temp_454)))
                {
#line 980 "VectorModule.cs"
#line 980 "VectorModule.cs"
                    int* csharp2cuda_temp_455 = &((output)->valid);
                    (*(csharp2cuda_temp_455) = 0);
                }
            }
#line 982 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 983 "VectorModule.cs"
            {
#line 983 "VectorModule.cs"
                bool csharp2cuda_temp_456 = (output)->valid;
#line 983 "VectorModule.cs"
                int csharp2cuda_temp_457;
#line 983 "VectorModule.cs"
                if (csharp2cuda_temp_456)
                {
#line 983 "VectorModule.cs"
                    csharp2cuda_temp_457 = row;
                }
                else
                {
#line 983 "VectorModule.cs"
                    csharp2cuda_temp_457 = 2147483647;
                }
#line 983 "VectorModule.cs"
                int index = csharp2cuda_temp_457;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 984 "VectorModule.cs"
#line 984 "VectorModule.cs"
                    int* csharp2cuda_temp_460 = &((boolean_result)[index]);
#line 984 "VectorModule.cs"
                    bool csharp2cuda_temp_461;
#line 984 "VectorModule.cs"
                    if (((opcode) == (51)))
                    {
#line 984 "VectorModule.cs"
                        bool csharp2cuda_temp_462 = (boolean_a)[index];
#line 984 "VectorModule.cs"
                        bool csharp2cuda_temp_463;
#line 984 "VectorModule.cs"
                        if (csharp2cuda_temp_462)
                        {
#line 984 "VectorModule.cs"
                            csharp2cuda_temp_463 = (boolean_b)[index];
                        }
                        else
                        {
#line 984 "VectorModule.cs"
                            csharp2cuda_temp_463 = false;
                        }
#line 984 "VectorModule.cs"
                        csharp2cuda_temp_461 = csharp2cuda_temp_463;
                    }
                    else
                    {
#line 985 "VectorModule.cs"
                        bool csharp2cuda_temp_464;
#line 985 "VectorModule.cs"
                        if (((opcode) == (54)))
                        {
#line 985 "VectorModule.cs"
                            bool csharp2cuda_temp_465 = (boolean_a)[index];
#line 985 "VectorModule.cs"
                            bool csharp2cuda_temp_466;
#line 985 "VectorModule.cs"
                            if (!(csharp2cuda_temp_465))
                            {
#line 985 "VectorModule.cs"
                                csharp2cuda_temp_466 = (boolean_b)[index];
                            }
                            else
                            {
#line 985 "VectorModule.cs"
                                csharp2cuda_temp_466 = true;
                            }
#line 985 "VectorModule.cs"
                            csharp2cuda_temp_464 = csharp2cuda_temp_466;
                        }
                        else
                        {
#line 986 "VectorModule.cs"
                            int csharp2cuda_temp_467 = (boolean_a)[index];
#line 986 "VectorModule.cs"
                            int csharp2cuda_temp_468 = (boolean_b)[index];
#line 985 "VectorModule.cs"
                            csharp2cuda_temp_464 = ((csharp2cuda_temp_467) != (csharp2cuda_temp_468));
                        }
#line 984 "VectorModule.cs"
                        csharp2cuda_temp_461 = csharp2cuda_temp_464;
                    }
                    (*(csharp2cuda_temp_460) = csharp2cuda_temp_461);
#line 983 "VectorModule.cs"
                    int* csharp2cuda_temp_458 = &(index);
#line 983 "VectorModule.cs"
                    int csharp2cuda_temp_459 = *(csharp2cuda_temp_458);
                    (*(csharp2cuda_temp_458) = csharp2cuda_i32_add(csharp2cuda_temp_459, threads));
                }
            }
#line 987 "VectorModule.cs"
            break;
#line 988 "VectorModule.cs"
        case 53:
#line 989 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 989 "VectorModule.cs"
#line 989 "VectorModule.cs"
                int csharp2cuda_temp_469 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_469);
            }
#line 990 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 991 "VectorModule.cs"
            {
#line 991 "VectorModule.cs"
                bool csharp2cuda_temp_470 = (output)->valid;
#line 991 "VectorModule.cs"
                int csharp2cuda_temp_471;
#line 991 "VectorModule.cs"
                if (csharp2cuda_temp_470)
                {
#line 991 "VectorModule.cs"
                    csharp2cuda_temp_471 = row;
                }
                else
                {
#line 991 "VectorModule.cs"
                    csharp2cuda_temp_471 = 2147483647;
                }
#line 991 "VectorModule.cs"
                int index = csharp2cuda_temp_471;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 992 "VectorModule.cs"
#line 992 "VectorModule.cs"
                    int* csharp2cuda_temp_474 = &((boolean_result)[index]);
#line 992 "VectorModule.cs"
                    bool csharp2cuda_temp_475 = (boolean_a)[index];
                    (*(csharp2cuda_temp_474) = (!(csharp2cuda_temp_475)));
#line 991 "VectorModule.cs"
                    int* csharp2cuda_temp_472 = &(index);
#line 991 "VectorModule.cs"
                    int csharp2cuda_temp_473 = *(csharp2cuda_temp_472);
                    (*(csharp2cuda_temp_472) = csharp2cuda_i32_add(csharp2cuda_temp_473, threads));
                }
            }
#line 993 "VectorModule.cs"
            break;
#line 994 "VectorModule.cs"
        case 56:
#line 995 "VectorModule.cs"
            if (((thread) == (0)))
#line 996 "VectorModule.cs"
            {
#line 997 "VectorModule.cs"
                int count = 0;
#line 998 "VectorModule.cs"
                {
#line 998 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 998 "VectorModule.cs"
                        int csharp2cuda_temp_477 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_477))))
                            break;
#line 999 "VectorModule.cs"
                        if ((boolean_a)[index])
                        {
#line 999 "VectorModule.cs"
#line 999 "VectorModule.cs"
                            int* csharp2cuda_temp_478 = &(count);
#line 999 "VectorModule.cs"
                            int csharp2cuda_temp_479 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_478));
#line 999 "VectorModule.cs"
                            float* csharp2cuda_temp_480 = &((result)[csharp2cuda_temp_479]);
                            (*(csharp2cuda_temp_480) = ((float)(index)));
                        }
#line 998 "VectorModule.cs"
                        int* csharp2cuda_temp_476 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_476));
                    }
                }
#line 1000 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 1002 "VectorModule.cs"
            break;
#line 1003 "VectorModule.cs"
        default:
#line 1004 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 1004 "VectorModule.cs"
#line 1004 "VectorModule.cs"
                int* csharp2cuda_temp_481 = &((output)->valid);
                (*(csharp2cuda_temp_481) = 0);
            }
#line 1005 "VectorModule.cs"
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