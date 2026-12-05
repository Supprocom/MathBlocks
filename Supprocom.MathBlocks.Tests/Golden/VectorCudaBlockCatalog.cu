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

#line 999 "VectorModule.cs"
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

#line 999 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 1005 "VectorModule.cs"
{
#line 1006 "VectorModule.cs"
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
#line 477 "VectorModule.cs"
                        float csharp2cuda_temp_43 = (a)[index];
#line 477 "VectorModule.cs"
                        bool csharp2cuda_temp_44;
#line 477 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_43)))))
                        {
#line 477 "VectorModule.cs"
                            csharp2cuda_temp_44 = (!(isfinite(value)));
                        }
                        else
                        {
#line 477 "VectorModule.cs"
                            csharp2cuda_temp_44 = true;
                        }
                        if (csharp2cuda_temp_44)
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
                int csharp2cuda_temp_45 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_45);
            }
#line 482 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 483 "VectorModule.cs"
            {
#line 483 "VectorModule.cs"
                bool csharp2cuda_temp_46 = (output)->valid;
#line 483 "VectorModule.cs"
                int csharp2cuda_temp_47;
#line 483 "VectorModule.cs"
                if (csharp2cuda_temp_46)
                {
#line 483 "VectorModule.cs"
                    csharp2cuda_temp_47 = row;
                }
                else
                {
#line 483 "VectorModule.cs"
                    csharp2cuda_temp_47 = 2147483647;
                }
#line 483 "VectorModule.cs"
                int index = csharp2cuda_temp_47;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 484 "VectorModule.cs"
                    {
#line 485 "VectorModule.cs"
#line 485 "VectorModule.cs"
                        float* csharp2cuda_temp_50 = &((result)[index]);
#line 485 "VectorModule.cs"
                        float csharp2cuda_temp_51 = (a)[index];
                        (*(csharp2cuda_temp_50) = __fadd_rn(csharp2cuda_temp_51, second_scalar));
#line 486 "VectorModule.cs"
#line 486 "VectorModule.cs"
                        float csharp2cuda_temp_52 = (a)[index];
#line 486 "VectorModule.cs"
                        bool csharp2cuda_temp_53;
#line 486 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_52)))))
                        {
#line 486 "VectorModule.cs"
                            float csharp2cuda_temp_54 = (result)[index];
#line 486 "VectorModule.cs"
                            csharp2cuda_temp_53 = (!(isfinite(csharp2cuda_temp_54)));
                        }
                        else
                        {
#line 486 "VectorModule.cs"
                            csharp2cuda_temp_53 = true;
                        }
                        if (csharp2cuda_temp_53)
                        {
#line 486 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 483 "VectorModule.cs"
                    int* csharp2cuda_temp_48 = &(index);
#line 483 "VectorModule.cs"
                    int csharp2cuda_temp_49 = *(csharp2cuda_temp_48);
                    (*(csharp2cuda_temp_48) = csharp2cuda_i32_add(csharp2cuda_temp_49, threads));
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
                int csharp2cuda_temp_55 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_55);
#line 496 "VectorModule.cs"
#line 496 "VectorModule.cs"
                int csharp2cuda_temp_56 = (first)->count;
#line 496 "VectorModule.cs"
                int csharp2cuda_temp_57 = (second)->count;
                if (((csharp2cuda_temp_56) != (csharp2cuda_temp_57)))
                {
#line 496 "VectorModule.cs"
#line 496 "VectorModule.cs"
                    int* csharp2cuda_temp_58 = &((output)->valid);
                    (*(csharp2cuda_temp_58) = 0);
                }
            }
#line 498 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 499 "VectorModule.cs"
            {
#line 499 "VectorModule.cs"
                bool csharp2cuda_temp_59 = (output)->valid;
#line 499 "VectorModule.cs"
                int csharp2cuda_temp_60;
#line 499 "VectorModule.cs"
                if (csharp2cuda_temp_59)
                {
#line 499 "VectorModule.cs"
                    csharp2cuda_temp_60 = row;
                }
                else
                {
#line 499 "VectorModule.cs"
                    csharp2cuda_temp_60 = 2147483647;
                }
#line 499 "VectorModule.cs"
                int index = csharp2cuda_temp_60;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 500 "VectorModule.cs"
                    {
#line 501 "VectorModule.cs"
                        float csharp2cuda_temp_63;
#line 501 "VectorModule.cs"
                        if (((opcode) == (2)))
                        {
#line 501 "VectorModule.cs"
                            float csharp2cuda_temp_64 = (a)[index];
#line 501 "VectorModule.cs"
                            float csharp2cuda_temp_65 = (b)[index];
#line 501 "VectorModule.cs"
                            csharp2cuda_temp_63 = __fadd_rn(csharp2cuda_temp_64, csharp2cuda_temp_65);
                        }
                        else
                        {
#line 502 "VectorModule.cs"
                            float csharp2cuda_temp_66;
#line 502 "VectorModule.cs"
                            if (((opcode) == (9)))
                            {
#line 502 "VectorModule.cs"
                                float csharp2cuda_temp_67 = (a)[index];
#line 502 "VectorModule.cs"
                                float csharp2cuda_temp_68 = (b)[index];
#line 502 "VectorModule.cs"
                                csharp2cuda_temp_66 = __fdiv_rn(csharp2cuda_temp_67, csharp2cuda_temp_68);
                            }
                            else
                            {
#line 503 "VectorModule.cs"
                                float csharp2cuda_temp_69;
#line 503 "VectorModule.cs"
                                if (((opcode) == (26)))
                                {
#line 503 "VectorModule.cs"
                                    float csharp2cuda_temp_70 = (a)[index];
#line 503 "VectorModule.cs"
                                    float csharp2cuda_temp_71 = (b)[index];
#line 503 "VectorModule.cs"
                                    csharp2cuda_temp_69 = __fmul_rn(csharp2cuda_temp_70, csharp2cuda_temp_71);
                                }
                                else
                                {
#line 504 "VectorModule.cs"
                                    float csharp2cuda_temp_72 = (a)[index];
#line 504 "VectorModule.cs"
                                    float csharp2cuda_temp_73 = (b)[index];
#line 503 "VectorModule.cs"
                                    csharp2cuda_temp_69 = __fsub_rn(csharp2cuda_temp_72, csharp2cuda_temp_73);
                                }
#line 502 "VectorModule.cs"
                                csharp2cuda_temp_66 = csharp2cuda_temp_69;
                            }
#line 501 "VectorModule.cs"
                            csharp2cuda_temp_63 = csharp2cuda_temp_66;
                        }
#line 501 "VectorModule.cs"
                        float value = csharp2cuda_temp_63;
#line 505 "VectorModule.cs"
#line 505 "VectorModule.cs"
                        float* csharp2cuda_temp_74 = &((result)[index]);
                        (*(csharp2cuda_temp_74) = value);
#line 506 "VectorModule.cs"
#line 506 "VectorModule.cs"
                        float csharp2cuda_temp_75 = (a)[index];
#line 506 "VectorModule.cs"
                        bool csharp2cuda_temp_76;
#line 506 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_75)))))
                        {
#line 506 "VectorModule.cs"
                            float csharp2cuda_temp_77 = (b)[index];
#line 506 "VectorModule.cs"
                            csharp2cuda_temp_76 = (!(isfinite(csharp2cuda_temp_77)));
                        }
                        else
                        {
#line 506 "VectorModule.cs"
                            csharp2cuda_temp_76 = true;
                        }
#line 506 "VectorModule.cs"
                        bool csharp2cuda_temp_78;
#line 506 "VectorModule.cs"
                        if (!(csharp2cuda_temp_76))
                        {
#line 506 "VectorModule.cs"
                            csharp2cuda_temp_78 = (!(isfinite(value)));
                        }
                        else
                        {
#line 506 "VectorModule.cs"
                            csharp2cuda_temp_78 = true;
                        }
                        if (csharp2cuda_temp_78)
                        {
#line 507 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 499 "VectorModule.cs"
                    int* csharp2cuda_temp_61 = &(index);
#line 499 "VectorModule.cs"
                    int csharp2cuda_temp_62 = *(csharp2cuda_temp_61);
                    (*(csharp2cuda_temp_61) = csharp2cuda_i32_add(csharp2cuda_temp_62, threads));
                }
            }
#line 509 "VectorModule.cs"
            break;
#line 510 "VectorModule.cs"
        case 3:
#line 511 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 511 "VectorModule.cs"
#line 511 "VectorModule.cs"
                int csharp2cuda_temp_79 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_79, 1));
            }
#line 512 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 513 "VectorModule.cs"
            {
#line 513 "VectorModule.cs"
                bool csharp2cuda_temp_80 = (output)->valid;
#line 513 "VectorModule.cs"
                int csharp2cuda_temp_81;
#line 513 "VectorModule.cs"
                if (csharp2cuda_temp_80)
                {
#line 513 "VectorModule.cs"
                    csharp2cuda_temp_81 = row;
                }
                else
                {
#line 513 "VectorModule.cs"
                    csharp2cuda_temp_81 = 2147483647;
                }
#line 513 "VectorModule.cs"
                int index = csharp2cuda_temp_81;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 514 "VectorModule.cs"
                    {
#line 515 "VectorModule.cs"
#line 515 "VectorModule.cs"
                        float* csharp2cuda_temp_84 = &((result)[index]);
#line 515 "VectorModule.cs"
                        float csharp2cuda_temp_85 = (a)[index];
                        (*(csharp2cuda_temp_84) = csharp2cuda_temp_85);
#line 516 "VectorModule.cs"
#line 516 "VectorModule.cs"
                        float csharp2cuda_temp_86 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_86))))
                        {
#line 516 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 513 "VectorModule.cs"
                    int* csharp2cuda_temp_82 = &(index);
#line 513 "VectorModule.cs"
                    int csharp2cuda_temp_83 = *(csharp2cuda_temp_82);
                    (*(csharp2cuda_temp_82) = csharp2cuda_i32_add(csharp2cuda_temp_83, threads));
                }
            }
#line 518 "VectorModule.cs"
#line 518 "VectorModule.cs"
            bool csharp2cuda_temp_87;
#line 518 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 518 "VectorModule.cs"
                csharp2cuda_temp_87 = (output)->valid;
            }
            else
            {
#line 518 "VectorModule.cs"
                csharp2cuda_temp_87 = false;
            }
            if (csharp2cuda_temp_87)
            {
#line 518 "VectorModule.cs"
#line 518 "VectorModule.cs"
                int csharp2cuda_temp_88 = (first)->count;
#line 518 "VectorModule.cs"
                float* csharp2cuda_temp_89 = &((result)[csharp2cuda_temp_88]);
#line 518 "VectorModule.cs"
                float csharp2cuda_temp_90 = (second)->scalar_value;
                (*(csharp2cuda_temp_89) = csharp2cuda_temp_90);
            }
#line 519 "VectorModule.cs"
            break;
#line 520 "VectorModule.cs"
        case 4:
        case 5:
#line 522 "VectorModule.cs"
#line 522 "VectorModule.cs"
            bool csharp2cuda_temp_91;
#line 522 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 523 "VectorModule.cs"
                int csharp2cuda_temp_92 = (first)->count;
#line 523 "VectorModule.cs"
                float* csharp2cuda_temp_93 = &((output)->scalar_value);
#line 523 "VectorModule.cs"
                bool csharp2cuda_temp_94 = mathblocks_vector_arg_extreme_value(a, csharp2cuda_temp_92, ((opcode) == (4)), csharp2cuda_temp_93);
#line 522 "VectorModule.cs"
                csharp2cuda_temp_91 = (!(csharp2cuda_temp_94));
            }
            else
            {
#line 522 "VectorModule.cs"
                csharp2cuda_temp_91 = false;
            }
            if (csharp2cuda_temp_91)
            {
#line 524 "VectorModule.cs"
#line 524 "VectorModule.cs"
                int* csharp2cuda_temp_95 = &((output)->valid);
                (*(csharp2cuda_temp_95) = 0);
            }
#line 525 "VectorModule.cs"
            break;
#line 526 "VectorModule.cs"
        case 6:
#line 527 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 527 "VectorModule.cs"
#line 527 "VectorModule.cs"
                int csharp2cuda_temp_96 = (first)->count;
#line 527 "VectorModule.cs"
                int csharp2cuda_temp_97 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_96, csharp2cuda_temp_97));
            }
#line 528 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 529 "VectorModule.cs"
            {
#line 529 "VectorModule.cs"
                bool csharp2cuda_temp_98 = (output)->valid;
#line 529 "VectorModule.cs"
                int csharp2cuda_temp_99;
#line 529 "VectorModule.cs"
                if (csharp2cuda_temp_98)
                {
#line 529 "VectorModule.cs"
                    csharp2cuda_temp_99 = row;
                }
                else
                {
#line 529 "VectorModule.cs"
                    csharp2cuda_temp_99 = 2147483647;
                }
#line 529 "VectorModule.cs"
                int index = csharp2cuda_temp_99;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 530 "VectorModule.cs"
                    {
#line 531 "VectorModule.cs"
#line 531 "VectorModule.cs"
                        float* csharp2cuda_temp_102 = &((result)[index]);
#line 531 "VectorModule.cs"
                        float csharp2cuda_temp_103 = (a)[index];
                        (*(csharp2cuda_temp_102) = csharp2cuda_temp_103);
#line 532 "VectorModule.cs"
#line 532 "VectorModule.cs"
                        float csharp2cuda_temp_104 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_104))))
                        {
#line 532 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 529 "VectorModule.cs"
                    int* csharp2cuda_temp_100 = &(index);
#line 529 "VectorModule.cs"
                    int csharp2cuda_temp_101 = *(csharp2cuda_temp_100);
                    (*(csharp2cuda_temp_100) = csharp2cuda_i32_add(csharp2cuda_temp_101, threads));
                }
            }
#line 534 "VectorModule.cs"
            {
#line 534 "VectorModule.cs"
                bool csharp2cuda_temp_105 = (output)->valid;
#line 534 "VectorModule.cs"
                int csharp2cuda_temp_106;
#line 534 "VectorModule.cs"
                if (csharp2cuda_temp_105)
                {
#line 534 "VectorModule.cs"
                    csharp2cuda_temp_106 = row;
                }
                else
                {
#line 534 "VectorModule.cs"
                    csharp2cuda_temp_106 = 2147483647;
                }
#line 534 "VectorModule.cs"
                int index = csharp2cuda_temp_106;
                while (true)
                {
                    if (!(((index) < (second_count))))
                        break;
#line 535 "VectorModule.cs"
                    {
#line 536 "VectorModule.cs"
#line 536 "VectorModule.cs"
                        float* csharp2cuda_temp_109 = &((result)[csharp2cuda_i32_add(first_count, index)]);
#line 536 "VectorModule.cs"
                        float csharp2cuda_temp_110 = (b)[index];
                        (*(csharp2cuda_temp_109) = csharp2cuda_temp_110);
#line 537 "VectorModule.cs"
#line 537 "VectorModule.cs"
                        float csharp2cuda_temp_111 = (b)[index];
                        if ((!(isfinite(csharp2cuda_temp_111))))
                        {
#line 537 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 534 "VectorModule.cs"
                    int* csharp2cuda_temp_107 = &(index);
#line 534 "VectorModule.cs"
                    int csharp2cuda_temp_108 = *(csharp2cuda_temp_107);
                    (*(csharp2cuda_temp_107) = csharp2cuda_i32_add(csharp2cuda_temp_108, threads));
                }
            }
#line 539 "VectorModule.cs"
            break;
#line 540 "VectorModule.cs"
        case 7:
#line 541 "VectorModule.cs"
            if (((thread) == (0)))
#line 542 "VectorModule.cs"
            {
#line 543 "VectorModule.cs"
#line 543 "VectorModule.cs"
                int csharp2cuda_temp_112 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_112);
#line 544 "VectorModule.cs"
                float product = 1.0f;
#line 545 "VectorModule.cs"
                {
#line 545 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 545 "VectorModule.cs"
                        bool csharp2cuda_temp_114 = (output)->valid;
#line 545 "VectorModule.cs"
                        bool csharp2cuda_temp_115;
#line 545 "VectorModule.cs"
                        if (csharp2cuda_temp_114)
                        {
#line 545 "VectorModule.cs"
                            int csharp2cuda_temp_116 = (first)->count;
#line 545 "VectorModule.cs"
                            csharp2cuda_temp_115 = ((index) < (csharp2cuda_temp_116));
                        }
                        else
                        {
#line 545 "VectorModule.cs"
                            csharp2cuda_temp_115 = false;
                        }
                        if (!(csharp2cuda_temp_115))
                            break;
#line 546 "VectorModule.cs"
                        {
#line 547 "VectorModule.cs"
#line 547 "VectorModule.cs"
                            float* csharp2cuda_temp_117 = &(product);
#line 547 "VectorModule.cs"
                            float csharp2cuda_temp_118 = *(csharp2cuda_temp_117);
#line 547 "VectorModule.cs"
                            float csharp2cuda_temp_119 = (a)[index];
                            (*(csharp2cuda_temp_117) = __fmul_rn(csharp2cuda_temp_118, csharp2cuda_temp_119));
#line 548 "VectorModule.cs"
#line 548 "VectorModule.cs"
                            float* csharp2cuda_temp_120 = &((result)[index]);
                            (*(csharp2cuda_temp_120) = product);
#line 549 "VectorModule.cs"
                            if ((!(isfinite(product))))
                            {
#line 549 "VectorModule.cs"
#line 549 "VectorModule.cs"
                                int* csharp2cuda_temp_121 = &((output)->valid);
                                (*(csharp2cuda_temp_121) = 0);
                            }
                        }
#line 545 "VectorModule.cs"
                        int* csharp2cuda_temp_113 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_113));
                    }
                }
            }
#line 552 "VectorModule.cs"
            break;
#line 553 "VectorModule.cs"
        case 8:
#line 554 "VectorModule.cs"
            if (((thread) == (0)))
#line 555 "VectorModule.cs"
            {
#line 556 "VectorModule.cs"
#line 556 "VectorModule.cs"
                int csharp2cuda_temp_122 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_122);
#line 557 "VectorModule.cs"
                float sum = 0.0f;
#line 558 "VectorModule.cs"
                {
#line 558 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 558 "VectorModule.cs"
                        bool csharp2cuda_temp_124 = (output)->valid;
#line 558 "VectorModule.cs"
                        bool csharp2cuda_temp_125;
#line 558 "VectorModule.cs"
                        if (csharp2cuda_temp_124)
                        {
#line 558 "VectorModule.cs"
                            int csharp2cuda_temp_126 = (first)->count;
#line 558 "VectorModule.cs"
                            csharp2cuda_temp_125 = ((index) < (csharp2cuda_temp_126));
                        }
                        else
                        {
#line 558 "VectorModule.cs"
                            csharp2cuda_temp_125 = false;
                        }
                        if (!(csharp2cuda_temp_125))
                            break;
#line 559 "VectorModule.cs"
                        {
#line 560 "VectorModule.cs"
#line 560 "VectorModule.cs"
                            float* csharp2cuda_temp_127 = &(sum);
#line 560 "VectorModule.cs"
                            float csharp2cuda_temp_128 = *(csharp2cuda_temp_127);
#line 560 "VectorModule.cs"
                            float csharp2cuda_temp_129 = (a)[index];
                            (*(csharp2cuda_temp_127) = __fadd_rn(csharp2cuda_temp_128, csharp2cuda_temp_129));
#line 561 "VectorModule.cs"
#line 561 "VectorModule.cs"
                            float* csharp2cuda_temp_130 = &((result)[index]);
                            (*(csharp2cuda_temp_130) = sum);
#line 562 "VectorModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 562 "VectorModule.cs"
#line 562 "VectorModule.cs"
                                int* csharp2cuda_temp_131 = &((output)->valid);
                                (*(csharp2cuda_temp_131) = 0);
                            }
                        }
#line 558 "VectorModule.cs"
                        int* csharp2cuda_temp_123 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_123));
                    }
                }
            }
#line 565 "VectorModule.cs"
            break;
#line 566 "VectorModule.cs"
        case 10:
#line 567 "VectorModule.cs"
            if (((thread) == (0)))
#line 568 "VectorModule.cs"
            {
#line 569 "VectorModule.cs"
#line 569 "VectorModule.cs"
                int csharp2cuda_temp_132 = (first)->count;
#line 569 "VectorModule.cs"
                int csharp2cuda_temp_133 = (second)->count;
                if (((csharp2cuda_temp_132) != (csharp2cuda_temp_133)))
                {
#line 569 "VectorModule.cs"
#line 569 "VectorModule.cs"
                    int* csharp2cuda_temp_134 = &((output)->valid);
                    (*(csharp2cuda_temp_134) = 0);
                }
                else
#line 571 "VectorModule.cs"
                {
#line 572 "VectorModule.cs"
#line 572 "VectorModule.cs"
                    float* csharp2cuda_temp_135 = &((output)->scalar_value);
#line 572 "VectorModule.cs"
                    int csharp2cuda_temp_136 = (first)->count;
#line 572 "VectorModule.cs"
                    float csharp2cuda_temp_137 = mathblocks_compensated_product_sum(a, b, csharp2cuda_temp_136);
                    (*(csharp2cuda_temp_135) = csharp2cuda_temp_137);
#line 573 "VectorModule.cs"
#line 573 "VectorModule.cs"
                    float csharp2cuda_temp_138 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_138))))
                    {
#line 573 "VectorModule.cs"
#line 573 "VectorModule.cs"
                        int* csharp2cuda_temp_139 = &((output)->valid);
                        (*(csharp2cuda_temp_139) = 0);
                    }
                }
            }
#line 576 "VectorModule.cs"
            break;
#line 577 "VectorModule.cs"
        case 11:
        case 15:
        case 20:
#line 580 "VectorModule.cs"
            if (((thread) == (0)))
#line 581 "VectorModule.cs"
            {
#line 582 "VectorModule.cs"
#line 582 "VectorModule.cs"
                int csharp2cuda_temp_140 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_140);
#line 583 "VectorModule.cs"
#line 583 "VectorModule.cs"
                int csharp2cuda_temp_141 = (first)->count;
#line 583 "VectorModule.cs"
                int csharp2cuda_temp_142 = (second)->count;
                if (((csharp2cuda_temp_141) != (csharp2cuda_temp_142)))
                {
#line 583 "VectorModule.cs"
#line 583 "VectorModule.cs"
                    int* csharp2cuda_temp_143 = &((output)->valid);
                    (*(csharp2cuda_temp_143) = 0);
                }
            }
#line 585 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 586 "VectorModule.cs"
            {
#line 586 "VectorModule.cs"
                bool csharp2cuda_temp_144 = (output)->valid;
#line 586 "VectorModule.cs"
                int csharp2cuda_temp_145;
#line 586 "VectorModule.cs"
                if (csharp2cuda_temp_144)
                {
#line 586 "VectorModule.cs"
                    csharp2cuda_temp_145 = row;
                }
                else
                {
#line 586 "VectorModule.cs"
                    csharp2cuda_temp_145 = 2147483647;
                }
#line 586 "VectorModule.cs"
                int index = csharp2cuda_temp_145;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 587 "VectorModule.cs"
                    {
#line 589 "VectorModule.cs"
#line 589 "VectorModule.cs"
                        float csharp2cuda_temp_148 = (a)[index];
#line 589 "VectorModule.cs"
                        bool csharp2cuda_temp_149;
#line 589 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_148)))))
                        {
#line 589 "VectorModule.cs"
                            float csharp2cuda_temp_150 = (b)[index];
#line 589 "VectorModule.cs"
                            csharp2cuda_temp_149 = (!(isfinite(csharp2cuda_temp_150)));
                        }
                        else
                        {
#line 589 "VectorModule.cs"
                            csharp2cuda_temp_149 = true;
                        }
                        if (csharp2cuda_temp_149)
                        {
#line 589 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 590 "VectorModule.cs"
#line 590 "VectorModule.cs"
                        int* csharp2cuda_temp_151 = &((boolean_result)[index]);
#line 590 "VectorModule.cs"
                        bool csharp2cuda_temp_152;
#line 590 "VectorModule.cs"
                        if (((opcode) == (11)))
                        {
#line 590 "VectorModule.cs"
                            float csharp2cuda_temp_153 = (a)[index];
#line 590 "VectorModule.cs"
                            float csharp2cuda_temp_154 = (b)[index];
#line 590 "VectorModule.cs"
                            csharp2cuda_temp_152 = ((csharp2cuda_temp_153) == (csharp2cuda_temp_154));
                        }
                        else
                        {
#line 591 "VectorModule.cs"
                            bool csharp2cuda_temp_155;
#line 591 "VectorModule.cs"
                            if (((opcode) == (15)))
                            {
#line 591 "VectorModule.cs"
                                float csharp2cuda_temp_156 = (a)[index];
#line 591 "VectorModule.cs"
                                float csharp2cuda_temp_157 = (b)[index];
#line 591 "VectorModule.cs"
                                csharp2cuda_temp_155 = ((csharp2cuda_temp_156) > (csharp2cuda_temp_157));
                            }
                            else
                            {
#line 592 "VectorModule.cs"
                                float csharp2cuda_temp_158 = (a)[index];
#line 592 "VectorModule.cs"
                                float csharp2cuda_temp_159 = (b)[index];
#line 591 "VectorModule.cs"
                                csharp2cuda_temp_155 = ((csharp2cuda_temp_158) < (csharp2cuda_temp_159));
                            }
#line 590 "VectorModule.cs"
                            csharp2cuda_temp_152 = csharp2cuda_temp_155;
                        }
                        (*(csharp2cuda_temp_151) = csharp2cuda_temp_152);
                    }
#line 586 "VectorModule.cs"
                    int* csharp2cuda_temp_146 = &(index);
#line 586 "VectorModule.cs"
                    int csharp2cuda_temp_147 = *(csharp2cuda_temp_146);
                    (*(csharp2cuda_temp_146) = csharp2cuda_i32_add(csharp2cuda_temp_147, threads));
                }
            }
#line 594 "VectorModule.cs"
            break;
#line 595 "VectorModule.cs"
        case 12:
        case 27:
        case 44:
#line 598 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 598 "VectorModule.cs"
#line 598 "VectorModule.cs"
                int csharp2cuda_temp_160 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_160);
            }
#line 599 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 600 "VectorModule.cs"
            {
#line 600 "VectorModule.cs"
                bool csharp2cuda_temp_161 = (output)->valid;
#line 600 "VectorModule.cs"
                int csharp2cuda_temp_162;
#line 600 "VectorModule.cs"
                if (csharp2cuda_temp_161)
                {
#line 600 "VectorModule.cs"
                    csharp2cuda_temp_162 = row;
                }
                else
                {
#line 600 "VectorModule.cs"
                    csharp2cuda_temp_162 = 2147483647;
                }
#line 600 "VectorModule.cs"
                int index = csharp2cuda_temp_162;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 601 "VectorModule.cs"
                    {
#line 602 "VectorModule.cs"
                        float csharp2cuda_temp_165;
#line 602 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 602 "VectorModule.cs"
                            float csharp2cuda_temp_166 = (a)[index];
#line 602 "VectorModule.cs"
                            csharp2cuda_temp_165 = mathblocks_exponential(csharp2cuda_temp_166);
                        }
                        else
                        {
#line 603 "VectorModule.cs"
                            float csharp2cuda_temp_167;
#line 603 "VectorModule.cs"
                            if (((opcode) == (27)))
                            {
#line 603 "VectorModule.cs"
                                float csharp2cuda_temp_168 = (a)[index];
#line 603 "VectorModule.cs"
                                csharp2cuda_temp_167 = mathblocks_natural_logarithm(csharp2cuda_temp_168);
                            }
                            else
                            {
#line 604 "VectorModule.cs"
                                float csharp2cuda_temp_169 = (a)[index];
#line 603 "VectorModule.cs"
                                csharp2cuda_temp_167 = mathblocks_square_root(csharp2cuda_temp_169);
                            }
#line 602 "VectorModule.cs"
                            csharp2cuda_temp_165 = csharp2cuda_temp_167;
                        }
#line 602 "VectorModule.cs"
                        float value = csharp2cuda_temp_165;
#line 605 "VectorModule.cs"
#line 605 "VectorModule.cs"
                        float* csharp2cuda_temp_170 = &((result)[index]);
                        (*(csharp2cuda_temp_170) = value);
#line 606 "VectorModule.cs"
#line 606 "VectorModule.cs"
                        float csharp2cuda_temp_171 = (a)[index];
#line 606 "VectorModule.cs"
                        bool csharp2cuda_temp_172;
#line 606 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_171)))))
                        {
#line 606 "VectorModule.cs"
                            csharp2cuda_temp_172 = (!(isfinite(value)));
                        }
                        else
                        {
#line 606 "VectorModule.cs"
                            csharp2cuda_temp_172 = true;
                        }
                        if (csharp2cuda_temp_172)
                        {
#line 606 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 600 "VectorModule.cs"
                    int* csharp2cuda_temp_163 = &(index);
#line 600 "VectorModule.cs"
                    int csharp2cuda_temp_164 = *(csharp2cuda_temp_163);
                    (*(csharp2cuda_temp_163) = csharp2cuda_i32_add(csharp2cuda_temp_164, threads));
                }
            }
#line 608 "VectorModule.cs"
            break;
#line 609 "VectorModule.cs"
        case 13:
#line 610 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 610 "VectorModule.cs"
#line 610 "VectorModule.cs"
                int csharp2cuda_temp_173 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_173);
            }
#line 611 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 612 "VectorModule.cs"
            {
#line 612 "VectorModule.cs"
                bool csharp2cuda_temp_174 = (output)->valid;
#line 612 "VectorModule.cs"
                int csharp2cuda_temp_175;
#line 612 "VectorModule.cs"
                if (csharp2cuda_temp_174)
                {
#line 612 "VectorModule.cs"
                    csharp2cuda_temp_175 = row;
                }
                else
                {
#line 612 "VectorModule.cs"
                    csharp2cuda_temp_175 = 2147483647;
                }
#line 612 "VectorModule.cs"
                int index = csharp2cuda_temp_175;
                while (true)
                {
                    if (!(((index) < (second_count))))
                        break;
#line 613 "VectorModule.cs"
                    {
#line 614 "VectorModule.cs"
                        int source_index = 0;
#line 615 "VectorModule.cs"
#line 615 "VectorModule.cs"
                        float csharp2cuda_temp_178 = (b)[index];
#line 615 "VectorModule.cs"
                        int* csharp2cuda_temp_179 = &(source_index);
#line 615 "VectorModule.cs"
                        bool csharp2cuda_temp_180 = mathblocks_nonnegative_integer(csharp2cuda_temp_178, csharp2cuda_temp_179);
#line 615 "VectorModule.cs"
                        bool csharp2cuda_temp_181;
#line 615 "VectorModule.cs"
                        if (!((!(csharp2cuda_temp_180))))
                        {
#line 615 "VectorModule.cs"
                            csharp2cuda_temp_181 = ((source_index) >= (first_count));
                        }
                        else
                        {
#line 615 "VectorModule.cs"
                            csharp2cuda_temp_181 = true;
                        }
                        if (csharp2cuda_temp_181)
                        {
#line 616 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                        else
#line 618 "VectorModule.cs"
                        {
#line 619 "VectorModule.cs"
#line 619 "VectorModule.cs"
                            float* csharp2cuda_temp_182 = &((result)[index]);
#line 619 "VectorModule.cs"
                            float csharp2cuda_temp_183 = (a)[source_index];
                            (*(csharp2cuda_temp_182) = csharp2cuda_temp_183);
#line 620 "VectorModule.cs"
#line 620 "VectorModule.cs"
                            float csharp2cuda_temp_184 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_184))))
                            {
#line 620 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
                    }
#line 612 "VectorModule.cs"
                    int* csharp2cuda_temp_176 = &(index);
#line 612 "VectorModule.cs"
                    int csharp2cuda_temp_177 = *(csharp2cuda_temp_176);
                    (*(csharp2cuda_temp_176) = csharp2cuda_i32_add(csharp2cuda_temp_177, threads));
                }
            }
#line 623 "VectorModule.cs"
            break;
#line 624 "VectorModule.cs"
        case 14:
#line 625 "VectorModule.cs"
#line 625 "VectorModule.cs"
            bool csharp2cuda_temp_185;
#line 625 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 626 "VectorModule.cs"
                unsigned long long csharp2cuda_temp_186 = (output)->scratch_pointer;
#line 626 "VectorModule.cs"
                bool csharp2cuda_temp_187;
#line 626 "VectorModule.cs"
                if (!(((csharp2cuda_temp_186) == (((unsigned long long)(0))))))
                {
#line 627 "VectorModule.cs"
                    int csharp2cuda_temp_188 = (first)->count;
#line 627 "VectorModule.cs"
                    float* csharp2cuda_temp_189 = &((output)->scalar_value);
#line 627 "VectorModule.cs"
                    bool csharp2cuda_temp_190 = mathblocks_vector_geometric_mean_value(a, csharp2cuda_temp_188, result, csharp2cuda_temp_189);
#line 626 "VectorModule.cs"
                    csharp2cuda_temp_187 = (!(csharp2cuda_temp_190));
                }
                else
                {
#line 626 "VectorModule.cs"
                    csharp2cuda_temp_187 = true;
                }
#line 625 "VectorModule.cs"
                csharp2cuda_temp_185 = csharp2cuda_temp_187;
            }
            else
            {
#line 625 "VectorModule.cs"
                csharp2cuda_temp_185 = false;
            }
            if (csharp2cuda_temp_185)
            {
#line 628 "VectorModule.cs"
#line 628 "VectorModule.cs"
                int* csharp2cuda_temp_191 = &((output)->valid);
                (*(csharp2cuda_temp_191) = 0);
            }
#line 629 "VectorModule.cs"
            break;
#line 630 "VectorModule.cs"
        case 16:
#line 631 "VectorModule.cs"
            if (((thread) == (0)))
#line 632 "VectorModule.cs"
            {
#line 633 "VectorModule.cs"
                int index = 0;
#line 634 "VectorModule.cs"
#line 634 "VectorModule.cs"
                float csharp2cuda_temp_192 = (second)->scalar_value;
#line 634 "VectorModule.cs"
                int* csharp2cuda_temp_193 = &(index);
#line 634 "VectorModule.cs"
                bool csharp2cuda_temp_194 = mathblocks_nonnegative_integer(csharp2cuda_temp_192, csharp2cuda_temp_193);
#line 634 "VectorModule.cs"
                bool csharp2cuda_temp_195;
#line 634 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_194))))
                {
#line 634 "VectorModule.cs"
                    int csharp2cuda_temp_196 = (first)->count;
#line 634 "VectorModule.cs"
                    csharp2cuda_temp_195 = ((index) >= (csharp2cuda_temp_196));
                }
                else
                {
#line 634 "VectorModule.cs"
                    csharp2cuda_temp_195 = true;
                }
                if (csharp2cuda_temp_195)
                {
#line 635 "VectorModule.cs"
#line 635 "VectorModule.cs"
                    int* csharp2cuda_temp_197 = &((output)->valid);
                    (*(csharp2cuda_temp_197) = 0);
                }
                else
                {
#line 637 "VectorModule.cs"
#line 637 "VectorModule.cs"
                    float* csharp2cuda_temp_198 = &((output)->scalar_value);
#line 637 "VectorModule.cs"
                    float csharp2cuda_temp_199 = (a)[index];
                    (*(csharp2cuda_temp_198) = csharp2cuda_temp_199);
                }
            }
#line 639 "VectorModule.cs"
            break;
#line 640 "VectorModule.cs"
        case 17:
        case 18:
#line 642 "VectorModule.cs"
            if (((thread) == (0)))
#line 643 "VectorModule.cs"
            {
#line 644 "VectorModule.cs"
                float csharp2cuda_temp_200;
#line 644 "VectorModule.cs"
                if (((opcode) == (17)))
                {
#line 645 "VectorModule.cs"
                    int csharp2cuda_temp_201 = (first)->count;
#line 644 "VectorModule.cs"
                    csharp2cuda_temp_200 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_201);
                }
                else
                {
#line 646 "VectorModule.cs"
                    int csharp2cuda_temp_202 = (first)->count;
#line 646 "VectorModule.cs"
                    float csharp2cuda_temp_203 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_202);
#line 644 "VectorModule.cs"
                    csharp2cuda_temp_200 = mathblocks_square_root(csharp2cuda_temp_203);
                }
#line 644 "VectorModule.cs"
                float norm = csharp2cuda_temp_200;
#line 647 "VectorModule.cs"
#line 647 "VectorModule.cs"
                float* csharp2cuda_temp_204 = &((output)->scalar_value);
                (*(csharp2cuda_temp_204) = norm);
#line 648 "VectorModule.cs"
                if ((!(isfinite(norm))))
                {
#line 648 "VectorModule.cs"
#line 648 "VectorModule.cs"
                    int* csharp2cuda_temp_205 = &((output)->valid);
                    (*(csharp2cuda_temp_205) = 0);
                }
            }
#line 650 "VectorModule.cs"
            break;
#line 651 "VectorModule.cs"
        case 19:
#line 652 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 652 "VectorModule.cs"
#line 652 "VectorModule.cs"
                float* csharp2cuda_temp_206 = &((output)->scalar_value);
#line 652 "VectorModule.cs"
                int csharp2cuda_temp_207 = (first)->count;
                (*(csharp2cuda_temp_206) = ((float)(csharp2cuda_temp_207)));
            }
#line 653 "VectorModule.cs"
            break;
#line 654 "VectorModule.cs"
        case 21:
#line 655 "VectorModule.cs"
            if (((thread) == (0)))
#line 656 "VectorModule.cs"
            {
#line 657 "VectorModule.cs"
                int count = 0;
#line 658 "VectorModule.cs"
#line 658 "VectorModule.cs"
                float csharp2cuda_temp_208 = (third)->scalar_value;
#line 658 "VectorModule.cs"
                int* csharp2cuda_temp_209 = &(count);
#line 658 "VectorModule.cs"
                bool csharp2cuda_temp_210 = mathblocks_nonnegative_integer(csharp2cuda_temp_208, csharp2cuda_temp_209);
#line 658 "VectorModule.cs"
                bool csharp2cuda_temp_211;
#line 658 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_210))))
                {
#line 658 "VectorModule.cs"
                    csharp2cuda_temp_211 = ((count) <= (0));
                }
                else
                {
#line 658 "VectorModule.cs"
                    csharp2cuda_temp_211 = true;
                }
#line 658 "VectorModule.cs"
                bool csharp2cuda_temp_212;
#line 658 "VectorModule.cs"
                if (!(csharp2cuda_temp_211))
                {
#line 658 "VectorModule.cs"
                    csharp2cuda_temp_212 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 658 "VectorModule.cs"
                    csharp2cuda_temp_212 = true;
                }
                if (csharp2cuda_temp_212)
                {
#line 659 "VectorModule.cs"
#line 659 "VectorModule.cs"
                    int* csharp2cuda_temp_213 = &((output)->valid);
                    (*(csharp2cuda_temp_213) = 0);
                }
                else
                {
#line 661 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 663 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 664 "VectorModule.cs"
            if ((output)->valid)
#line 665 "VectorModule.cs"
            {
#line 666 "VectorModule.cs"
                float start = (first)->scalar_value;
#line 667 "VectorModule.cs"
                float end = (second)->scalar_value;
#line 668 "VectorModule.cs"
                int csharp2cuda_temp_214 = (output)->count;
#line 668 "VectorModule.cs"
                float csharp2cuda_temp_215;
#line 668 "VectorModule.cs"
                if (((csharp2cuda_temp_214) == (1)))
                {
#line 668 "VectorModule.cs"
                    csharp2cuda_temp_215 = 0.0f;
                }
                else
                {
#line 668 "VectorModule.cs"
                    int csharp2cuda_temp_216 = (output)->count;
#line 668 "VectorModule.cs"
                    csharp2cuda_temp_215 = __fdiv_rn(__fsub_rn(end, start), ((float)(csharp2cuda_i32_sub(csharp2cuda_temp_216, 1))));
                }
#line 668 "VectorModule.cs"
                float step = csharp2cuda_temp_215;
#line 669 "VectorModule.cs"
                {
#line 669 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
#line 669 "VectorModule.cs"
                        int csharp2cuda_temp_219 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_219))))
                            break;
#line 670 "VectorModule.cs"
                        {
#line 672 "VectorModule.cs"
#line 672 "VectorModule.cs"
                            float* csharp2cuda_temp_220 = &((result)[index]);
#line 672 "VectorModule.cs"
                            int csharp2cuda_temp_221 = (output)->count;
#line 672 "VectorModule.cs"
                            float csharp2cuda_temp_222;
#line 672 "VectorModule.cs"
                            if (((csharp2cuda_temp_221) == (1)))
                            {
#line 672 "VectorModule.cs"
                                csharp2cuda_temp_222 = start;
                            }
                            else
                            {
#line 672 "VectorModule.cs"
                                int csharp2cuda_temp_223 = (output)->count;
#line 672 "VectorModule.cs"
                                float csharp2cuda_temp_224;
#line 672 "VectorModule.cs"
                                if (((index) == (csharp2cuda_i32_sub(csharp2cuda_temp_223, 1))))
                                {
#line 672 "VectorModule.cs"
                                    csharp2cuda_temp_224 = end;
                                }
                                else
                                {
#line 672 "VectorModule.cs"
                                    csharp2cuda_temp_224 = __fadd_rn(start, __fmul_rn(step, ((float)(index))));
                                }
#line 672 "VectorModule.cs"
                                csharp2cuda_temp_222 = csharp2cuda_temp_224;
                            }
                            (*(csharp2cuda_temp_220) = csharp2cuda_temp_222);
#line 673 "VectorModule.cs"
#line 673 "VectorModule.cs"
                            float csharp2cuda_temp_225 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_225))))
                            {
#line 673 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 669 "VectorModule.cs"
                        int* csharp2cuda_temp_217 = &(index);
#line 669 "VectorModule.cs"
                        int csharp2cuda_temp_218 = *(csharp2cuda_temp_217);
                        (*(csharp2cuda_temp_217) = csharp2cuda_i32_add(csharp2cuda_temp_218, threads));
                    }
                }
            }
#line 676 "VectorModule.cs"
            break;
#line 677 "VectorModule.cs"
        case 22:
        case 25:
#line 679 "VectorModule.cs"
            if (((thread) == (0)))
#line 680 "VectorModule.cs"
            {
#line 681 "VectorModule.cs"
#line 681 "VectorModule.cs"
                int csharp2cuda_temp_226 = (first)->count;
                if (((csharp2cuda_temp_226) <= (0)))
#line 682 "VectorModule.cs"
                {
#line 683 "VectorModule.cs"
#line 683 "VectorModule.cs"
                    int* csharp2cuda_temp_227 = &((output)->valid);
                    (*(csharp2cuda_temp_227) = 0);
#line 684 "VectorModule.cs"
                    break;
                }
#line 686 "VectorModule.cs"
                float selected = (a)[0];
#line 687 "VectorModule.cs"
                {
#line 687 "VectorModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 687 "VectorModule.cs"
                        int csharp2cuda_temp_229 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_229))))
                            break;
#line 688 "VectorModule.cs"
#line 688 "VectorModule.cs"
                        float* csharp2cuda_temp_230 = &(selected);
#line 688 "VectorModule.cs"
                        float csharp2cuda_temp_231;
#line 688 "VectorModule.cs"
                        if (((opcode) == (22)))
                        {
#line 689 "VectorModule.cs"
                            float csharp2cuda_temp_232 = (a)[index];
#line 688 "VectorModule.cs"
                            csharp2cuda_temp_231 = mathblocks_maximum(selected, csharp2cuda_temp_232);
                        }
                        else
                        {
#line 690 "VectorModule.cs"
                            float csharp2cuda_temp_233 = (a)[index];
#line 688 "VectorModule.cs"
                            csharp2cuda_temp_231 = mathblocks_minimum(selected, csharp2cuda_temp_233);
                        }
                        (*(csharp2cuda_temp_230) = csharp2cuda_temp_231);
#line 687 "VectorModule.cs"
                        int* csharp2cuda_temp_228 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_228));
                    }
                }
#line 691 "VectorModule.cs"
#line 691 "VectorModule.cs"
                float* csharp2cuda_temp_234 = &((output)->scalar_value);
                (*(csharp2cuda_temp_234) = selected);
            }
#line 693 "VectorModule.cs"
            break;
#line 694 "VectorModule.cs"
        case 23:
        case 48:
#line 696 "VectorModule.cs"
            if (((thread) == (0)))
#line 697 "VectorModule.cs"
            {
#line 698 "VectorModule.cs"
                int csharp2cuda_temp_235 = (first)->count;
#line 698 "VectorModule.cs"
                float sum = mathblocks_compensated_sum(a, csharp2cuda_temp_235);
#line 699 "VectorModule.cs"
#line 699 "VectorModule.cs"
                float* csharp2cuda_temp_236 = &((output)->scalar_value);
#line 699 "VectorModule.cs"
                float csharp2cuda_temp_237;
#line 699 "VectorModule.cs"
                if (((opcode) == (23)))
                {
#line 699 "VectorModule.cs"
                    int csharp2cuda_temp_238 = (first)->count;
#line 699 "VectorModule.cs"
                    csharp2cuda_temp_237 = __fdiv_rn(sum, ((float)(csharp2cuda_temp_238)));
                }
                else
                {
#line 699 "VectorModule.cs"
                    csharp2cuda_temp_237 = sum;
                }
                (*(csharp2cuda_temp_236) = csharp2cuda_temp_237);
#line 700 "VectorModule.cs"
#line 700 "VectorModule.cs"
                float csharp2cuda_temp_239 = (output)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_239))))
                {
#line 700 "VectorModule.cs"
#line 700 "VectorModule.cs"
                    int* csharp2cuda_temp_240 = &((output)->valid);
                    (*(csharp2cuda_temp_240) = 0);
                }
            }
#line 702 "VectorModule.cs"
            break;
#line 703 "VectorModule.cs"
        case 24:
        case 35:
#line 705 "VectorModule.cs"
            if (((thread) == (0)))
#line 706 "VectorModule.cs"
            {
#line 707 "VectorModule.cs"
                float csharp2cuda_temp_241;
#line 707 "VectorModule.cs"
                if (((opcode) == (24)))
                {
#line 707 "VectorModule.cs"
                    csharp2cuda_temp_241 = 0.5f;
                }
                else
                {
#line 707 "VectorModule.cs"
                    csharp2cuda_temp_241 = (second)->scalar_value;
                }
#line 707 "VectorModule.cs"
                float probability = csharp2cuda_temp_241;
#line 708 "VectorModule.cs"
#line 708 "VectorModule.cs"
                int csharp2cuda_temp_242 = (first)->count;
#line 708 "VectorModule.cs"
                bool csharp2cuda_temp_243;
#line 708 "VectorModule.cs"
                if (!(((csharp2cuda_temp_242) <= (0))))
                {
#line 708 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_244 = (output)->scratch_pointer;
#line 708 "VectorModule.cs"
                    csharp2cuda_temp_243 = ((csharp2cuda_temp_244) == (((unsigned long long)(0))));
                }
                else
                {
#line 708 "VectorModule.cs"
                    csharp2cuda_temp_243 = true;
                }
#line 708 "VectorModule.cs"
                bool csharp2cuda_temp_245;
#line 708 "VectorModule.cs"
                if (!(csharp2cuda_temp_243))
                {
#line 708 "VectorModule.cs"
                    csharp2cuda_temp_245 = ((probability) < (0.0f));
                }
                else
                {
#line 708 "VectorModule.cs"
                    csharp2cuda_temp_245 = true;
                }
#line 708 "VectorModule.cs"
                bool csharp2cuda_temp_246;
#line 708 "VectorModule.cs"
                if (!(csharp2cuda_temp_245))
                {
#line 708 "VectorModule.cs"
                    csharp2cuda_temp_246 = ((probability) > (1.0f));
                }
                else
                {
#line 708 "VectorModule.cs"
                    csharp2cuda_temp_246 = true;
                }
                if (csharp2cuda_temp_246)
                {
#line 710 "VectorModule.cs"
#line 710 "VectorModule.cs"
                    int* csharp2cuda_temp_247 = &((output)->valid);
                    (*(csharp2cuda_temp_247) = 0);
                }
                else
#line 712 "VectorModule.cs"
                {
#line 713 "VectorModule.cs"
#line 713 "VectorModule.cs"
                    float* csharp2cuda_temp_248 = &((output)->scalar_value);
#line 713 "VectorModule.cs"
                    float csharp2cuda_temp_249 = mathblocks_quantile(first, output, probability);
                    (*(csharp2cuda_temp_248) = csharp2cuda_temp_249);
#line 714 "VectorModule.cs"
#line 714 "VectorModule.cs"
                    float csharp2cuda_temp_250 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_250))))
                    {
#line 714 "VectorModule.cs"
#line 714 "VectorModule.cs"
                        int* csharp2cuda_temp_251 = &((output)->valid);
                        (*(csharp2cuda_temp_251) = 0);
                    }
                }
            }
#line 717 "VectorModule.cs"
            break;
#line 718 "VectorModule.cs"
        case 28:
        case 29:
#line 720 "VectorModule.cs"
            if (((thread) == (0)))
#line 721 "VectorModule.cs"
            {
#line 722 "VectorModule.cs"
#line 722 "VectorModule.cs"
                int csharp2cuda_temp_252 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_252);
#line 723 "VectorModule.cs"
#line 723 "VectorModule.cs"
                float* csharp2cuda_temp_253 = &((output)->scalar_value);
#line 723 "VectorModule.cs"
                float csharp2cuda_temp_254;
#line 723 "VectorModule.cs"
                if (((opcode) == (28)))
                {
#line 724 "VectorModule.cs"
                    int csharp2cuda_temp_255 = (first)->count;
#line 723 "VectorModule.cs"
                    csharp2cuda_temp_254 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_255);
                }
                else
                {
#line 725 "VectorModule.cs"
                    int csharp2cuda_temp_256 = (first)->count;
#line 725 "VectorModule.cs"
                    float csharp2cuda_temp_257 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_256);
#line 723 "VectorModule.cs"
                    csharp2cuda_temp_254 = mathblocks_square_root(csharp2cuda_temp_257);
                }
                (*(csharp2cuda_temp_253) = csharp2cuda_temp_254);
            }
#line 730 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 731 "VectorModule.cs"
            float norm_value = (output)->scalar_value;
#line 732 "VectorModule.cs"
            {
#line 732 "VectorModule.cs"
                bool csharp2cuda_temp_258 = (output)->valid;
#line 732 "VectorModule.cs"
                int csharp2cuda_temp_259;
#line 732 "VectorModule.cs"
                if (csharp2cuda_temp_258)
                {
#line 732 "VectorModule.cs"
                    csharp2cuda_temp_259 = row;
                }
                else
                {
#line 732 "VectorModule.cs"
                    csharp2cuda_temp_259 = 2147483647;
                }
#line 732 "VectorModule.cs"
                int index = csharp2cuda_temp_259;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 733 "VectorModule.cs"
                    {
#line 734 "VectorModule.cs"
#line 734 "VectorModule.cs"
                        float* csharp2cuda_temp_262 = &((result)[index]);
#line 734 "VectorModule.cs"
                        float csharp2cuda_temp_263 = (a)[index];
#line 734 "VectorModule.cs"
                        float csharp2cuda_temp_264 = __fdiv_rn(1.0f, norm_value);
                        (*(csharp2cuda_temp_262) = __fmul_rn(csharp2cuda_temp_263, csharp2cuda_temp_264));
#line 735 "VectorModule.cs"
#line 735 "VectorModule.cs"
                        float csharp2cuda_temp_265 = (a)[index];
#line 735 "VectorModule.cs"
                        bool csharp2cuda_temp_266;
#line 735 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_265)))))
                        {
#line 735 "VectorModule.cs"
                            float csharp2cuda_temp_267 = (result)[index];
#line 735 "VectorModule.cs"
                            csharp2cuda_temp_266 = (!(isfinite(csharp2cuda_temp_267)));
                        }
                        else
                        {
#line 735 "VectorModule.cs"
                            csharp2cuda_temp_266 = true;
                        }
                        if (csharp2cuda_temp_266)
                        {
#line 735 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 732 "VectorModule.cs"
                    int* csharp2cuda_temp_260 = &(index);
#line 732 "VectorModule.cs"
                    int csharp2cuda_temp_261 = *(csharp2cuda_temp_260);
                    (*(csharp2cuda_temp_260) = csharp2cuda_i32_add(csharp2cuda_temp_261, threads));
                }
            }
#line 737 "VectorModule.cs"
            break;
#line 738 "VectorModule.cs"
        case 30:
#line 739 "VectorModule.cs"
            if (((thread) == (0)))
#line 740 "VectorModule.cs"
            {
#line 741 "VectorModule.cs"
                mathblocks_set_vector_shape(output, 2);
#line 742 "VectorModule.cs"
                if ((output)->valid)
#line 743 "VectorModule.cs"
                {
#line 744 "VectorModule.cs"
#line 744 "VectorModule.cs"
                    float* csharp2cuda_temp_268 = &((result)[0]);
#line 744 "VectorModule.cs"
                    float csharp2cuda_temp_269 = (first)->scalar_value;
                    (*(csharp2cuda_temp_268) = csharp2cuda_temp_269);
#line 745 "VectorModule.cs"
#line 745 "VectorModule.cs"
                    float* csharp2cuda_temp_270 = &((result)[1]);
#line 745 "VectorModule.cs"
                    float csharp2cuda_temp_271 = (second)->scalar_value;
                    (*(csharp2cuda_temp_270) = csharp2cuda_temp_271);
                }
            }
#line 748 "VectorModule.cs"
            break;
#line 749 "VectorModule.cs"
        case 31:
        case 41:
        case 45:
#line 752 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 752 "VectorModule.cs"
#line 752 "VectorModule.cs"
                int csharp2cuda_temp_272 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_272);
            }
#line 753 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 754 "VectorModule.cs"
            {
#line 754 "VectorModule.cs"
                bool csharp2cuda_temp_273 = (output)->valid;
#line 754 "VectorModule.cs"
                int csharp2cuda_temp_274;
#line 754 "VectorModule.cs"
                if (csharp2cuda_temp_273)
                {
#line 754 "VectorModule.cs"
                    csharp2cuda_temp_274 = row;
                }
                else
                {
#line 754 "VectorModule.cs"
                    csharp2cuda_temp_274 = 2147483647;
                }
#line 754 "VectorModule.cs"
                int index = csharp2cuda_temp_274;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 755 "VectorModule.cs"
                    {
#line 756 "VectorModule.cs"
                        float csharp2cuda_temp_277;
#line 756 "VectorModule.cs"
                        if (((opcode) == (31)))
                        {
#line 756 "VectorModule.cs"
                            float csharp2cuda_temp_278 = (a)[index];
#line 756 "VectorModule.cs"
                            csharp2cuda_temp_277 = mathblocks_maximum(csharp2cuda_temp_278, 0.0f);
                        }
                        else
                        {
#line 757 "VectorModule.cs"
                            float csharp2cuda_temp_279;
#line 757 "VectorModule.cs"
                            if (((opcode) == (41)))
                            {
#line 757 "VectorModule.cs"
                                float csharp2cuda_temp_280 = (a)[index];
#line 757 "VectorModule.cs"
                                float csharp2cuda_temp_281 = (a)[index];
#line 757 "VectorModule.cs"
                                csharp2cuda_temp_279 = ((float)(csharp2cuda_i32_sub(((((csharp2cuda_temp_280) > (0.0f))) ? 1 : 0), ((((csharp2cuda_temp_281) < (0.0f))) ? 1 : 0))));
                            }
                            else
                            {
#line 758 "VectorModule.cs"
                                float csharp2cuda_temp_282 = (a)[index];
#line 758 "VectorModule.cs"
                                float csharp2cuda_temp_283 = (a)[index];
#line 757 "VectorModule.cs"
                                csharp2cuda_temp_279 = __fmul_rn(csharp2cuda_temp_282, csharp2cuda_temp_283);
                            }
#line 756 "VectorModule.cs"
                            csharp2cuda_temp_277 = csharp2cuda_temp_279;
                        }
#line 756 "VectorModule.cs"
                        float value = csharp2cuda_temp_277;
#line 759 "VectorModule.cs"
#line 759 "VectorModule.cs"
                        float* csharp2cuda_temp_284 = &((result)[index]);
                        (*(csharp2cuda_temp_284) = value);
#line 760 "VectorModule.cs"
#line 760 "VectorModule.cs"
                        float csharp2cuda_temp_285 = (a)[index];
#line 760 "VectorModule.cs"
                        bool csharp2cuda_temp_286;
#line 760 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_285)))))
                        {
#line 760 "VectorModule.cs"
                            csharp2cuda_temp_286 = (!(isfinite(value)));
                        }
                        else
                        {
#line 760 "VectorModule.cs"
                            csharp2cuda_temp_286 = true;
                        }
                        if (csharp2cuda_temp_286)
                        {
#line 760 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 754 "VectorModule.cs"
                    int* csharp2cuda_temp_275 = &(index);
#line 754 "VectorModule.cs"
                    int csharp2cuda_temp_276 = *(csharp2cuda_temp_275);
                    (*(csharp2cuda_temp_275) = csharp2cuda_i32_add(csharp2cuda_temp_276, threads));
                }
            }
#line 762 "VectorModule.cs"
            break;
#line 763 "VectorModule.cs"
        case 32:
#line 764 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 764 "VectorModule.cs"
#line 764 "VectorModule.cs"
                int csharp2cuda_temp_287 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_287);
            }
#line 765 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 766 "VectorModule.cs"
            {
#line 766 "VectorModule.cs"
                bool csharp2cuda_temp_288 = (output)->valid;
#line 766 "VectorModule.cs"
                int csharp2cuda_temp_289;
#line 766 "VectorModule.cs"
                if (csharp2cuda_temp_288)
                {
#line 766 "VectorModule.cs"
                    csharp2cuda_temp_289 = row;
                }
                else
                {
#line 766 "VectorModule.cs"
                    csharp2cuda_temp_289 = 2147483647;
                }
#line 766 "VectorModule.cs"
                int index = csharp2cuda_temp_289;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 767 "VectorModule.cs"
                    {
#line 768 "VectorModule.cs"
#line 768 "VectorModule.cs"
                        float* csharp2cuda_temp_292 = &((result)[index]);
#line 768 "VectorModule.cs"
                        float csharp2cuda_temp_293 = (a)[index];
                        (*(csharp2cuda_temp_292) = mathblocks_power(csharp2cuda_temp_293, second_scalar));
#line 769 "VectorModule.cs"
#line 769 "VectorModule.cs"
                        float csharp2cuda_temp_294 = (a)[index];
#line 769 "VectorModule.cs"
                        bool csharp2cuda_temp_295;
#line 769 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_294)))))
                        {
#line 769 "VectorModule.cs"
                            float csharp2cuda_temp_296 = (result)[index];
#line 769 "VectorModule.cs"
                            csharp2cuda_temp_295 = (!(isfinite(csharp2cuda_temp_296)));
                        }
                        else
                        {
#line 769 "VectorModule.cs"
                            csharp2cuda_temp_295 = true;
                        }
                        if (csharp2cuda_temp_295)
                        {
#line 769 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 766 "VectorModule.cs"
                    int* csharp2cuda_temp_290 = &(index);
#line 766 "VectorModule.cs"
                    int csharp2cuda_temp_291 = *(csharp2cuda_temp_290);
                    (*(csharp2cuda_temp_290) = csharp2cuda_i32_add(csharp2cuda_temp_291, threads));
                }
            }
#line 771 "VectorModule.cs"
            break;
#line 772 "VectorModule.cs"
        case 33:
#line 773 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 773 "VectorModule.cs"
#line 773 "VectorModule.cs"
                int csharp2cuda_temp_297 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_297, 1));
            }
#line 774 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 775 "VectorModule.cs"
#line 775 "VectorModule.cs"
            bool csharp2cuda_temp_298;
#line 775 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 775 "VectorModule.cs"
                csharp2cuda_temp_298 = (output)->valid;
            }
            else
            {
#line 775 "VectorModule.cs"
                csharp2cuda_temp_298 = false;
            }
            if (csharp2cuda_temp_298)
            {
#line 775 "VectorModule.cs"
#line 775 "VectorModule.cs"
                float* csharp2cuda_temp_299 = &((result)[0]);
#line 775 "VectorModule.cs"
                float csharp2cuda_temp_300 = (second)->scalar_value;
                (*(csharp2cuda_temp_299) = csharp2cuda_temp_300);
            }
#line 776 "VectorModule.cs"
            {
#line 776 "VectorModule.cs"
                bool csharp2cuda_temp_301 = (output)->valid;
#line 776 "VectorModule.cs"
                int csharp2cuda_temp_302;
#line 776 "VectorModule.cs"
                if (csharp2cuda_temp_301)
                {
#line 776 "VectorModule.cs"
                    csharp2cuda_temp_302 = row;
                }
                else
                {
#line 776 "VectorModule.cs"
                    csharp2cuda_temp_302 = 2147483647;
                }
#line 776 "VectorModule.cs"
                int index = csharp2cuda_temp_302;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 777 "VectorModule.cs"
                    {
#line 778 "VectorModule.cs"
#line 778 "VectorModule.cs"
                        float* csharp2cuda_temp_305 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 778 "VectorModule.cs"
                        float csharp2cuda_temp_306 = (a)[index];
                        (*(csharp2cuda_temp_305) = csharp2cuda_temp_306);
#line 779 "VectorModule.cs"
#line 779 "VectorModule.cs"
                        float csharp2cuda_temp_307 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_307))))
                        {
#line 779 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 776 "VectorModule.cs"
                    int* csharp2cuda_temp_303 = &(index);
#line 776 "VectorModule.cs"
                    int csharp2cuda_temp_304 = *(csharp2cuda_temp_303);
                    (*(csharp2cuda_temp_303) = csharp2cuda_i32_add(csharp2cuda_temp_304, threads));
                }
            }
#line 781 "VectorModule.cs"
            break;
#line 782 "VectorModule.cs"
        case 34:
#line 783 "VectorModule.cs"
            if (((thread) == (0)))
#line 784 "VectorModule.cs"
            {
#line 785 "VectorModule.cs"
                float product = 1.0f;
#line 786 "VectorModule.cs"
                {
#line 786 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 786 "VectorModule.cs"
                        int csharp2cuda_temp_309 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_309))))
                            break;
#line 786 "VectorModule.cs"
#line 786 "VectorModule.cs"
                        float* csharp2cuda_temp_310 = &(product);
#line 786 "VectorModule.cs"
                        float csharp2cuda_temp_311 = *(csharp2cuda_temp_310);
#line 786 "VectorModule.cs"
                        float csharp2cuda_temp_312 = (a)[index];
                        (*(csharp2cuda_temp_310) = __fmul_rn(csharp2cuda_temp_311, csharp2cuda_temp_312));
#line 786 "VectorModule.cs"
                        int* csharp2cuda_temp_308 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_308));
                    }
                }
#line 787 "VectorModule.cs"
#line 787 "VectorModule.cs"
                float* csharp2cuda_temp_313 = &((output)->scalar_value);
                (*(csharp2cuda_temp_313) = product);
#line 788 "VectorModule.cs"
                if ((!(isfinite(product))))
                {
#line 788 "VectorModule.cs"
#line 788 "VectorModule.cs"
                    int* csharp2cuda_temp_314 = &((output)->valid);
                    (*(csharp2cuda_temp_314) = 0);
                }
            }
#line 790 "VectorModule.cs"
            break;
#line 791 "VectorModule.cs"
        case 36:
#line 792 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 792 "VectorModule.cs"
#line 792 "VectorModule.cs"
                int csharp2cuda_temp_315 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_315);
            }
#line 793 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 794 "VectorModule.cs"
            {
#line 794 "VectorModule.cs"
                bool csharp2cuda_temp_316 = (output)->valid;
#line 794 "VectorModule.cs"
                int csharp2cuda_temp_317;
#line 794 "VectorModule.cs"
                if (csharp2cuda_temp_316)
                {
#line 794 "VectorModule.cs"
                    csharp2cuda_temp_317 = row;
                }
                else
                {
#line 794 "VectorModule.cs"
                    csharp2cuda_temp_317 = 2147483647;
                }
#line 794 "VectorModule.cs"
                int index = csharp2cuda_temp_317;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 795 "VectorModule.cs"
                    {
#line 798 "VectorModule.cs"
#line 798 "VectorModule.cs"
                        float* csharp2cuda_temp_320 = &((result)[index]);
#line 798 "VectorModule.cs"
                        float csharp2cuda_temp_321 = mathblocks_vector_rank_at(a, first_count, index);
                        (*(csharp2cuda_temp_320) = csharp2cuda_temp_321);
#line 799 "VectorModule.cs"
#line 799 "VectorModule.cs"
                        float csharp2cuda_temp_322 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_322))))
                        {
#line 799 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 794 "VectorModule.cs"
                    int* csharp2cuda_temp_318 = &(index);
#line 794 "VectorModule.cs"
                    int csharp2cuda_temp_319 = *(csharp2cuda_temp_318);
                    (*(csharp2cuda_temp_318) = csharp2cuda_i32_add(csharp2cuda_temp_319, threads));
                }
            }
#line 801 "VectorModule.cs"
            break;
#line 802 "VectorModule.cs"
        case 37:
#line 803 "VectorModule.cs"
            if (((thread) == (0)))
#line 804 "VectorModule.cs"
            {
#line 805 "VectorModule.cs"
                int count = 0;
#line 806 "VectorModule.cs"
#line 806 "VectorModule.cs"
                float csharp2cuda_temp_323 = (second)->scalar_value;
#line 806 "VectorModule.cs"
                int* csharp2cuda_temp_324 = &(count);
#line 806 "VectorModule.cs"
                bool csharp2cuda_temp_325 = mathblocks_nonnegative_integer(csharp2cuda_temp_323, csharp2cuda_temp_324);
#line 806 "VectorModule.cs"
                bool csharp2cuda_temp_326;
#line 806 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_325))))
                {
#line 806 "VectorModule.cs"
                    csharp2cuda_temp_326 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 806 "VectorModule.cs"
                    csharp2cuda_temp_326 = true;
                }
                if (csharp2cuda_temp_326)
                {
#line 807 "VectorModule.cs"
#line 807 "VectorModule.cs"
                    int* csharp2cuda_temp_327 = &((output)->valid);
                    (*(csharp2cuda_temp_327) = 0);
                }
                else
                {
#line 809 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 811 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 812 "VectorModule.cs"
            {
#line 812 "VectorModule.cs"
                bool csharp2cuda_temp_328 = (output)->valid;
#line 812 "VectorModule.cs"
                int csharp2cuda_temp_329;
#line 812 "VectorModule.cs"
                if (csharp2cuda_temp_328)
                {
#line 812 "VectorModule.cs"
                    csharp2cuda_temp_329 = row;
                }
                else
                {
#line 812 "VectorModule.cs"
                    csharp2cuda_temp_329 = 2147483647;
                }
#line 812 "VectorModule.cs"
                int index = csharp2cuda_temp_329;
                while (true)
                {
#line 812 "VectorModule.cs"
                    int csharp2cuda_temp_332 = (output)->count;
                    if (!(((index) < (csharp2cuda_temp_332))))
                        break;
#line 813 "VectorModule.cs"
#line 813 "VectorModule.cs"
                    float* csharp2cuda_temp_333 = &((result)[index]);
                    (*(csharp2cuda_temp_333) = first_scalar);
#line 812 "VectorModule.cs"
                    int* csharp2cuda_temp_330 = &(index);
#line 812 "VectorModule.cs"
                    int csharp2cuda_temp_331 = *(csharp2cuda_temp_330);
                    (*(csharp2cuda_temp_330) = csharp2cuda_i32_add(csharp2cuda_temp_331, threads));
                }
            }
#line 814 "VectorModule.cs"
            break;
#line 815 "VectorModule.cs"
        case 38:
#line 816 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 816 "VectorModule.cs"
#line 816 "VectorModule.cs"
                int csharp2cuda_temp_334 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_334);
            }
#line 817 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 818 "VectorModule.cs"
            {
#line 818 "VectorModule.cs"
                bool csharp2cuda_temp_335 = (output)->valid;
#line 818 "VectorModule.cs"
                int csharp2cuda_temp_336;
#line 818 "VectorModule.cs"
                if (csharp2cuda_temp_335)
                {
#line 818 "VectorModule.cs"
                    csharp2cuda_temp_336 = row;
                }
                else
                {
#line 818 "VectorModule.cs"
                    csharp2cuda_temp_336 = 2147483647;
                }
#line 818 "VectorModule.cs"
                int index = csharp2cuda_temp_336;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 819 "VectorModule.cs"
                    {
#line 820 "VectorModule.cs"
#line 820 "VectorModule.cs"
                        float* csharp2cuda_temp_339 = &((result)[index]);
#line 820 "VectorModule.cs"
                        float csharp2cuda_temp_340 = (a)[csharp2cuda_i32_sub(csharp2cuda_i32_sub(first_count, index), 1)];
                        (*(csharp2cuda_temp_339) = csharp2cuda_temp_340);
#line 821 "VectorModule.cs"
#line 821 "VectorModule.cs"
                        float csharp2cuda_temp_341 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_341))))
                        {
#line 821 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 818 "VectorModule.cs"
                    int* csharp2cuda_temp_337 = &(index);
#line 818 "VectorModule.cs"
                    int csharp2cuda_temp_338 = *(csharp2cuda_temp_337);
                    (*(csharp2cuda_temp_337) = csharp2cuda_i32_add(csharp2cuda_temp_338, threads));
                }
            }
#line 823 "VectorModule.cs"
            break;
#line 824 "VectorModule.cs"
        case 39:
#line 825 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 825 "VectorModule.cs"
#line 825 "VectorModule.cs"
                int csharp2cuda_temp_342 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_342);
            }
#line 826 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 827 "VectorModule.cs"
            {
#line 827 "VectorModule.cs"
                bool csharp2cuda_temp_343 = (output)->valid;
#line 827 "VectorModule.cs"
                int csharp2cuda_temp_344;
#line 827 "VectorModule.cs"
                if (csharp2cuda_temp_343)
                {
#line 827 "VectorModule.cs"
                    csharp2cuda_temp_344 = row;
                }
                else
                {
#line 827 "VectorModule.cs"
                    csharp2cuda_temp_344 = 2147483647;
                }
#line 827 "VectorModule.cs"
                int index = csharp2cuda_temp_344;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 828 "VectorModule.cs"
                    {
#line 829 "VectorModule.cs"
#line 829 "VectorModule.cs"
                        float* csharp2cuda_temp_347 = &((result)[index]);
#line 829 "VectorModule.cs"
                        float csharp2cuda_temp_348 = (a)[index];
                        (*(csharp2cuda_temp_347) = __fmul_rn(csharp2cuda_temp_348, second_scalar));
#line 830 "VectorModule.cs"
#line 830 "VectorModule.cs"
                        float csharp2cuda_temp_349 = (a)[index];
#line 830 "VectorModule.cs"
                        bool csharp2cuda_temp_350;
#line 830 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_349)))))
                        {
#line 830 "VectorModule.cs"
                            float csharp2cuda_temp_351 = (result)[index];
#line 830 "VectorModule.cs"
                            csharp2cuda_temp_350 = (!(isfinite(csharp2cuda_temp_351)));
                        }
                        else
                        {
#line 830 "VectorModule.cs"
                            csharp2cuda_temp_350 = true;
                        }
                        if (csharp2cuda_temp_350)
                        {
#line 830 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 827 "VectorModule.cs"
                    int* csharp2cuda_temp_345 = &(index);
#line 827 "VectorModule.cs"
                    int csharp2cuda_temp_346 = *(csharp2cuda_temp_345);
                    (*(csharp2cuda_temp_345) = csharp2cuda_i32_add(csharp2cuda_temp_346, threads));
                }
            }
#line 832 "VectorModule.cs"
            break;
#line 833 "VectorModule.cs"
        case 40:
#line 834 "VectorModule.cs"
            if (((thread) == (0)))
#line 835 "VectorModule.cs"
            {
#line 836 "VectorModule.cs"
#line 836 "VectorModule.cs"
                int csharp2cuda_temp_352 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_352);
#line 837 "VectorModule.cs"
#line 837 "VectorModule.cs"
                int csharp2cuda_temp_353 = (first)->count;
#line 837 "VectorModule.cs"
                int csharp2cuda_temp_354 = (second)->count;
#line 837 "VectorModule.cs"
                bool csharp2cuda_temp_355;
#line 837 "VectorModule.cs"
                if (!(((csharp2cuda_temp_353) != (csharp2cuda_temp_354))))
                {
#line 837 "VectorModule.cs"
                    int csharp2cuda_temp_356 = (first)->count;
#line 837 "VectorModule.cs"
                    int csharp2cuda_temp_357 = (third)->count;
#line 837 "VectorModule.cs"
                    csharp2cuda_temp_355 = ((csharp2cuda_temp_356) != (csharp2cuda_temp_357));
                }
                else
                {
#line 837 "VectorModule.cs"
                    csharp2cuda_temp_355 = true;
                }
                if (csharp2cuda_temp_355)
                {
#line 837 "VectorModule.cs"
#line 837 "VectorModule.cs"
                    int* csharp2cuda_temp_358 = &((output)->valid);
                    (*(csharp2cuda_temp_358) = 0);
                }
            }
#line 839 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 840 "VectorModule.cs"
            {
#line 840 "VectorModule.cs"
                bool csharp2cuda_temp_359 = (output)->valid;
#line 840 "VectorModule.cs"
                int csharp2cuda_temp_360;
#line 840 "VectorModule.cs"
                if (csharp2cuda_temp_359)
                {
#line 840 "VectorModule.cs"
                    csharp2cuda_temp_360 = row;
                }
                else
                {
#line 840 "VectorModule.cs"
                    csharp2cuda_temp_360 = 2147483647;
                }
#line 840 "VectorModule.cs"
                int index = csharp2cuda_temp_360;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 841 "VectorModule.cs"
                    {
#line 843 "VectorModule.cs"
#line 843 "VectorModule.cs"
                        float csharp2cuda_temp_363 = (b)[index];
#line 843 "VectorModule.cs"
                        bool csharp2cuda_temp_364;
#line 843 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_363)))))
                        {
#line 843 "VectorModule.cs"
                            float csharp2cuda_temp_365 = (c)[index];
#line 843 "VectorModule.cs"
                            csharp2cuda_temp_364 = (!(isfinite(csharp2cuda_temp_365)));
                        }
                        else
                        {
#line 843 "VectorModule.cs"
                            csharp2cuda_temp_364 = true;
                        }
                        if (csharp2cuda_temp_364)
                        {
#line 843 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 844 "VectorModule.cs"
#line 844 "VectorModule.cs"
                        float* csharp2cuda_temp_366 = &((result)[index]);
#line 844 "VectorModule.cs"
                        bool csharp2cuda_temp_367 = (boolean_a)[index];
#line 844 "VectorModule.cs"
                        float csharp2cuda_temp_368;
#line 844 "VectorModule.cs"
                        if (csharp2cuda_temp_367)
                        {
#line 844 "VectorModule.cs"
                            csharp2cuda_temp_368 = (b)[index];
                        }
                        else
                        {
#line 844 "VectorModule.cs"
                            csharp2cuda_temp_368 = (c)[index];
                        }
                        (*(csharp2cuda_temp_366) = csharp2cuda_temp_368);
                    }
#line 840 "VectorModule.cs"
                    int* csharp2cuda_temp_361 = &(index);
#line 840 "VectorModule.cs"
                    int csharp2cuda_temp_362 = *(csharp2cuda_temp_361);
                    (*(csharp2cuda_temp_361) = csharp2cuda_i32_add(csharp2cuda_temp_362, threads));
                }
            }
#line 846 "VectorModule.cs"
            break;
#line 847 "VectorModule.cs"
        case 42:
#line 848 "VectorModule.cs"
            if (((thread) == (0)))
#line 849 "VectorModule.cs"
            {
#line 850 "VectorModule.cs"
                int start = 0;
#line 851 "VectorModule.cs"
                int length = 0;
#line 852 "VectorModule.cs"
#line 852 "VectorModule.cs"
                float csharp2cuda_temp_369 = (second)->scalar_value;
#line 852 "VectorModule.cs"
                int* csharp2cuda_temp_370 = &(start);
#line 852 "VectorModule.cs"
                bool csharp2cuda_temp_371 = mathblocks_nonnegative_integer(csharp2cuda_temp_369, csharp2cuda_temp_370);
#line 852 "VectorModule.cs"
                bool csharp2cuda_temp_372;
#line 852 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_371))))
                {
#line 853 "VectorModule.cs"
                    float csharp2cuda_temp_373 = (third)->scalar_value;
#line 853 "VectorModule.cs"
                    int* csharp2cuda_temp_374 = &(length);
#line 853 "VectorModule.cs"
                    bool csharp2cuda_temp_375 = mathblocks_nonnegative_integer(csharp2cuda_temp_373, csharp2cuda_temp_374);
#line 852 "VectorModule.cs"
                    csharp2cuda_temp_372 = (!(csharp2cuda_temp_375));
                }
                else
                {
#line 852 "VectorModule.cs"
                    csharp2cuda_temp_372 = true;
                }
#line 852 "VectorModule.cs"
                bool csharp2cuda_temp_376;
#line 852 "VectorModule.cs"
                if (!(csharp2cuda_temp_372))
                {
#line 854 "VectorModule.cs"
                    int csharp2cuda_temp_377 = (first)->count;
#line 852 "VectorModule.cs"
                    csharp2cuda_temp_376 = ((start) > (csharp2cuda_temp_377));
                }
                else
                {
#line 852 "VectorModule.cs"
                    csharp2cuda_temp_376 = true;
                }
#line 852 "VectorModule.cs"
                bool csharp2cuda_temp_378;
#line 852 "VectorModule.cs"
                if (!(csharp2cuda_temp_376))
                {
#line 854 "VectorModule.cs"
                    int csharp2cuda_temp_379 = (first)->count;
#line 852 "VectorModule.cs"
                    csharp2cuda_temp_378 = ((length) > (csharp2cuda_i32_sub(csharp2cuda_temp_379, start)));
                }
                else
                {
#line 852 "VectorModule.cs"
                    csharp2cuda_temp_378 = true;
                }
                if (csharp2cuda_temp_378)
                {
#line 855 "VectorModule.cs"
#line 855 "VectorModule.cs"
                    int* csharp2cuda_temp_380 = &((output)->valid);
                    (*(csharp2cuda_temp_380) = 0);
                }
                else
                {
#line 857 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, length);
                }
            }
#line 859 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 860 "VectorModule.cs"
            if ((output)->valid)
#line 861 "VectorModule.cs"
            {
#line 862 "VectorModule.cs"
                float csharp2cuda_temp_381 = (second)->scalar_value;
#line 862 "VectorModule.cs"
                int start = csharp2cuda_f64_to_i32(csharp2cuda_temp_381);
#line 863 "VectorModule.cs"
                {
#line 863 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
#line 863 "VectorModule.cs"
                        int csharp2cuda_temp_384 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_384))))
                            break;
#line 864 "VectorModule.cs"
                        {
#line 865 "VectorModule.cs"
#line 865 "VectorModule.cs"
                            float* csharp2cuda_temp_385 = &((result)[index]);
#line 865 "VectorModule.cs"
                            float csharp2cuda_temp_386 = (a)[csharp2cuda_i32_add(start, index)];
                            (*(csharp2cuda_temp_385) = csharp2cuda_temp_386);
#line 866 "VectorModule.cs"
#line 866 "VectorModule.cs"
                            float csharp2cuda_temp_387 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_387))))
                            {
#line 866 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 863 "VectorModule.cs"
                        int* csharp2cuda_temp_382 = &(index);
#line 863 "VectorModule.cs"
                        int csharp2cuda_temp_383 = *(csharp2cuda_temp_382);
                        (*(csharp2cuda_temp_382) = csharp2cuda_i32_add(csharp2cuda_temp_383, threads));
                    }
                }
            }
#line 869 "VectorModule.cs"
            break;
#line 870 "VectorModule.cs"
        case 43:
#line 871 "VectorModule.cs"
            if (((thread) == (0)))
#line 872 "VectorModule.cs"
            {
#line 873 "VectorModule.cs"
#line 873 "VectorModule.cs"
                int csharp2cuda_temp_388 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_388);
#line 874 "VectorModule.cs"
                if ((output)->valid)
                {
#line 874 "VectorModule.cs"
                    mathblocks_copy_and_sort(first, output);
                }
            }
#line 876 "VectorModule.cs"
            break;
#line 877 "VectorModule.cs"
        case 46:
#line 878 "VectorModule.cs"
            if (((thread) == (0)))
#line 879 "VectorModule.cs"
            {
#line 880 "VectorModule.cs"
#line 880 "VectorModule.cs"
                int csharp2cuda_temp_389 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_389);
#line 881 "VectorModule.cs"
#line 881 "VectorModule.cs"
                bool csharp2cuda_temp_390 = (output)->valid;
#line 881 "VectorModule.cs"
                bool csharp2cuda_temp_391;
#line 881 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_390))))
                {
#line 881 "VectorModule.cs"
                    int csharp2cuda_temp_392 = (first)->count;
#line 881 "VectorModule.cs"
                    csharp2cuda_temp_391 = ((csharp2cuda_temp_392) <= (0));
                }
                else
                {
#line 881 "VectorModule.cs"
                    csharp2cuda_temp_391 = true;
                }
                if (csharp2cuda_temp_391)
#line 882 "VectorModule.cs"
                {
#line 883 "VectorModule.cs"
#line 883 "VectorModule.cs"
                    int* csharp2cuda_temp_393 = &((output)->valid);
                    (*(csharp2cuda_temp_393) = 0);
#line 884 "VectorModule.cs"
                    break;
                }
#line 886 "VectorModule.cs"
                float mean = 0.0f;
#line 887 "VectorModule.cs"
                float deviation = 0.0f;
#line 888 "VectorModule.cs"
#line 888 "VectorModule.cs"
                int csharp2cuda_temp_394 = (first)->count;
#line 888 "VectorModule.cs"
                float* csharp2cuda_temp_395 = &(mean);
#line 888 "VectorModule.cs"
                float* csharp2cuda_temp_396 = &(deviation);
                mathblocks_vector_standardize_moments(a, csharp2cuda_temp_394, csharp2cuda_temp_395, csharp2cuda_temp_396);
#line 889 "VectorModule.cs"
                {
#line 889 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 889 "VectorModule.cs"
                        int csharp2cuda_temp_398 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_398))))
                            break;
#line 890 "VectorModule.cs"
                        {
#line 891 "VectorModule.cs"
#line 891 "VectorModule.cs"
                            float* csharp2cuda_temp_399 = &((result)[index]);
#line 891 "VectorModule.cs"
                            float csharp2cuda_temp_400 = (a)[index];
#line 891 "VectorModule.cs"
                            float csharp2cuda_temp_401 = __fdiv_rn(__fsub_rn(csharp2cuda_temp_400, mean), deviation);
                            (*(csharp2cuda_temp_399) = csharp2cuda_temp_401);
#line 892 "VectorModule.cs"
#line 892 "VectorModule.cs"
                            float csharp2cuda_temp_402 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_402))))
                            {
#line 892 "VectorModule.cs"
#line 892 "VectorModule.cs"
                                int* csharp2cuda_temp_403 = &((output)->valid);
                                (*(csharp2cuda_temp_403) = 0);
                            }
                        }
#line 889 "VectorModule.cs"
                        int* csharp2cuda_temp_397 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_397));
                    }
                }
            }
#line 895 "VectorModule.cs"
            break;
#line 896 "VectorModule.cs"
        case 49:
#line 897 "VectorModule.cs"
            if (((thread) == (0)))
#line 898 "VectorModule.cs"
            {
#line 899 "VectorModule.cs"
                int count = 0;
#line 900 "VectorModule.cs"
                {
#line 900 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 900 "VectorModule.cs"
                        int csharp2cuda_temp_405 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_405))))
                            break;
#line 901 "VectorModule.cs"
                        {
#line 902 "VectorModule.cs"
                            bool found = false;
#line 903 "VectorModule.cs"
                            {
#line 903 "VectorModule.cs"
                                int prior = 0;
                                while (true)
                                {
                                    if (!(((prior) < (count))))
                                        break;
#line 904 "VectorModule.cs"
#line 904 "VectorModule.cs"
                                    float csharp2cuda_temp_407 = (result)[prior];
#line 904 "VectorModule.cs"
                                    float csharp2cuda_temp_408 = (a)[index];
                                    if (((csharp2cuda_temp_407) == (csharp2cuda_temp_408)))
#line 904 "VectorModule.cs"
                                    {
#line 904 "VectorModule.cs"
#line 904 "VectorModule.cs"
                                        bool* csharp2cuda_temp_409 = &(found);
                                        (*(csharp2cuda_temp_409) = true);
#line 904 "VectorModule.cs"
                                        break;
                                    }
#line 903 "VectorModule.cs"
                                    int* csharp2cuda_temp_406 = &(prior);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_406));
                                }
                            }
#line 905 "VectorModule.cs"
                            if ((!(found)))
                            {
#line 905 "VectorModule.cs"
#line 905 "VectorModule.cs"
                                int* csharp2cuda_temp_410 = &(count);
#line 905 "VectorModule.cs"
                                int csharp2cuda_temp_411 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_410));
#line 905 "VectorModule.cs"
                                float* csharp2cuda_temp_412 = &((result)[csharp2cuda_temp_411]);
#line 905 "VectorModule.cs"
                                float csharp2cuda_temp_413 = (a)[index];
                                (*(csharp2cuda_temp_412) = csharp2cuda_temp_413);
                            }
                        }
#line 900 "VectorModule.cs"
                        int* csharp2cuda_temp_404 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_404));
                    }
                }
#line 907 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 909 "VectorModule.cs"
            break;
#line 910 "VectorModule.cs"
        case 50:
        case 52:
        case 55:
#line 913 "VectorModule.cs"
            {
#line 914 "VectorModule.cs"
                if (((thread) == (0)))
#line 915 "VectorModule.cs"
                {
#line 916 "VectorModule.cs"
#line 916 "VectorModule.cs"
                    int* csharp2cuda_temp_414 = &((output)->boolean_value);
#line 916 "VectorModule.cs"
                    int csharp2cuda_temp_415;
#line 916 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 916 "VectorModule.cs"
                        csharp2cuda_temp_415 = 1;
                    }
                    else
                    {
#line 916 "VectorModule.cs"
                        csharp2cuda_temp_415 = 0;
                    }
                    (*(csharp2cuda_temp_414) = csharp2cuda_temp_415);
#line 917 "VectorModule.cs"
#line 917 "VectorModule.cs"
                    float* csharp2cuda_temp_416 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_416) = 0.0f);
                }
#line 919 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 920 "VectorModule.cs"
                int local_count = 0;
#line 921 "VectorModule.cs"
                bool local_all = true;
#line 922 "VectorModule.cs"
                bool local_any = false;
#line 923 "VectorModule.cs"
                {
#line 923 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
                        if (!(((index) < (first_count))))
                            break;
#line 924 "VectorModule.cs"
                        {
#line 925 "VectorModule.cs"
                            int csharp2cuda_temp_419 = (boolean_a)[index];
#line 925 "VectorModule.cs"
                            bool value = ((csharp2cuda_temp_419) != (0));
#line 926 "VectorModule.cs"
                            if (value)
                            {
#line 926 "VectorModule.cs"
#line 926 "VectorModule.cs"
                                int* csharp2cuda_temp_420 = &(local_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_420));
                            }
#line 927 "VectorModule.cs"
#line 927 "VectorModule.cs"
                            bool* csharp2cuda_temp_421 = &(local_all);
#line 927 "VectorModule.cs"
                            bool csharp2cuda_temp_422;
#line 927 "VectorModule.cs"
                            if (local_all)
                            {
#line 927 "VectorModule.cs"
                                csharp2cuda_temp_422 = value;
                            }
                            else
                            {
#line 927 "VectorModule.cs"
                                csharp2cuda_temp_422 = false;
                            }
                            (*(csharp2cuda_temp_421) = csharp2cuda_temp_422);
#line 928 "VectorModule.cs"
#line 928 "VectorModule.cs"
                            bool* csharp2cuda_temp_423 = &(local_any);
#line 928 "VectorModule.cs"
                            bool csharp2cuda_temp_424;
#line 928 "VectorModule.cs"
                            if (!(local_any))
                            {
#line 928 "VectorModule.cs"
                                csharp2cuda_temp_424 = value;
                            }
                            else
                            {
#line 928 "VectorModule.cs"
                                csharp2cuda_temp_424 = true;
                            }
                            (*(csharp2cuda_temp_423) = csharp2cuda_temp_424);
                        }
#line 923 "VectorModule.cs"
                        int* csharp2cuda_temp_417 = &(index);
#line 923 "VectorModule.cs"
                        int csharp2cuda_temp_418 = *(csharp2cuda_temp_417);
                        (*(csharp2cuda_temp_417) = csharp2cuda_i32_add(csharp2cuda_temp_418, threads));
                    }
                }
#line 936 "VectorModule.cs"
                int lane = csharp2cuda_i32_rem(threadIdx.x, 32);
#line 937 "VectorModule.cs"
                if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(threadIdx.x, lane), 32)) <= (blockDim.x)))
#line 938 "VectorModule.cs"
                {
#line 939 "VectorModule.cs"
                    int csharp2cuda_temp_425;
#line 939 "VectorModule.cs"
                    if (((opcode) == (55)))
                    {
#line 939 "VectorModule.cs"
                        csharp2cuda_temp_425 = local_count;
                    }
                    else
                    {
#line 939 "VectorModule.cs"
                        int csharp2cuda_temp_426;
#line 939 "VectorModule.cs"
                        if (((opcode) == (50)))
                        {
#line 939 "VectorModule.cs"
                            int csharp2cuda_temp_427;
#line 939 "VectorModule.cs"
                            if (local_all)
                            {
#line 939 "VectorModule.cs"
                                csharp2cuda_temp_427 = 1;
                            }
                            else
                            {
#line 939 "VectorModule.cs"
                                csharp2cuda_temp_427 = 0;
                            }
#line 939 "VectorModule.cs"
                            csharp2cuda_temp_426 = csharp2cuda_temp_427;
                        }
                        else
                        {
#line 939 "VectorModule.cs"
                            int csharp2cuda_temp_428;
#line 939 "VectorModule.cs"
                            if (local_any)
                            {
#line 939 "VectorModule.cs"
                                csharp2cuda_temp_428 = 1;
                            }
                            else
                            {
#line 939 "VectorModule.cs"
                                csharp2cuda_temp_428 = 0;
                            }
#line 939 "VectorModule.cs"
                            csharp2cuda_temp_426 = csharp2cuda_temp_428;
                        }
#line 939 "VectorModule.cs"
                        csharp2cuda_temp_425 = csharp2cuda_temp_426;
                    }
#line 939 "VectorModule.cs"
                    int combined = csharp2cuda_temp_425;
#line 940 "VectorModule.cs"
                    {
#line 940 "VectorModule.cs"
                        int offset = 16;
                        while (true)
                        {
                            if (!(((offset) > (0))))
                                break;
#line 941 "VectorModule.cs"
                            {
#line 942 "VectorModule.cs"
                                int other = __shfl_down_sync(4294967295u, combined, ((unsigned int)(offset)), 32);
#line 943 "VectorModule.cs"
#line 943 "VectorModule.cs"
                                int* csharp2cuda_temp_431 = &(combined);
#line 943 "VectorModule.cs"
                                int csharp2cuda_temp_432;
#line 943 "VectorModule.cs"
                                if (((opcode) == (55)))
                                {
#line 943 "VectorModule.cs"
                                    csharp2cuda_temp_432 = csharp2cuda_i32_add(combined, other);
                                }
                                else
                                {
#line 943 "VectorModule.cs"
                                    int csharp2cuda_temp_433;
#line 943 "VectorModule.cs"
                                    if (((opcode) == (50)))
                                    {
#line 943 "VectorModule.cs"
                                        csharp2cuda_temp_433 = csharp2cuda_i32_and(combined, other);
                                    }
                                    else
                                    {
#line 943 "VectorModule.cs"
                                        csharp2cuda_temp_433 = csharp2cuda_i32_or(combined, other);
                                    }
#line 943 "VectorModule.cs"
                                    csharp2cuda_temp_432 = csharp2cuda_temp_433;
                                }
                                (*(csharp2cuda_temp_431) = csharp2cuda_temp_432);
                            }
#line 940 "VectorModule.cs"
                            int* csharp2cuda_temp_429 = &(offset);
#line 940 "VectorModule.cs"
                            int csharp2cuda_temp_430 = *(csharp2cuda_temp_429);
                            (*(csharp2cuda_temp_429) = csharp2cuda_i32_div(csharp2cuda_temp_430, 2));
                        }
                    }
#line 945 "VectorModule.cs"
#line 945 "VectorModule.cs"
                    int* csharp2cuda_temp_434 = &(local_count);
#line 945 "VectorModule.cs"
                    int csharp2cuda_temp_435;
#line 945 "VectorModule.cs"
                    if (((lane) == (0)))
                    {
#line 945 "VectorModule.cs"
                        csharp2cuda_temp_435 = combined;
                    }
                    else
                    {
#line 945 "VectorModule.cs"
                        csharp2cuda_temp_435 = 0;
                    }
                    (*(csharp2cuda_temp_434) = csharp2cuda_temp_435);
#line 946 "VectorModule.cs"
#line 946 "VectorModule.cs"
                    bool* csharp2cuda_temp_436 = &(local_all);
#line 946 "VectorModule.cs"
                    bool csharp2cuda_temp_437;
#line 946 "VectorModule.cs"
                    if (!(((lane) != (0))))
                    {
#line 946 "VectorModule.cs"
                        csharp2cuda_temp_437 = ((combined) != (0));
                    }
                    else
                    {
#line 946 "VectorModule.cs"
                        csharp2cuda_temp_437 = true;
                    }
                    (*(csharp2cuda_temp_436) = csharp2cuda_temp_437);
#line 947 "VectorModule.cs"
#line 947 "VectorModule.cs"
                    bool* csharp2cuda_temp_438 = &(local_any);
#line 947 "VectorModule.cs"
                    bool csharp2cuda_temp_439;
#line 947 "VectorModule.cs"
                    if (((lane) == (0)))
                    {
#line 947 "VectorModule.cs"
                        csharp2cuda_temp_439 = ((combined) != (0));
                    }
                    else
                    {
#line 947 "VectorModule.cs"
                        csharp2cuda_temp_439 = false;
                    }
                    (*(csharp2cuda_temp_438) = csharp2cuda_temp_439);
                }
#line 949 "VectorModule.cs"
#line 949 "VectorModule.cs"
                bool csharp2cuda_temp_440;
#line 949 "VectorModule.cs"
                if (((opcode) == (55)))
                {
#line 949 "VectorModule.cs"
                    csharp2cuda_temp_440 = ((local_count) != (0));
                }
                else
                {
#line 949 "VectorModule.cs"
                    csharp2cuda_temp_440 = false;
                }
                if (csharp2cuda_temp_440)
                {
#line 950 "VectorModule.cs"
                    atomicAdd(&((output)->boolean_value), local_count);
                }
                else
                {
#line 951 "VectorModule.cs"
#line 951 "VectorModule.cs"
                    bool csharp2cuda_temp_441;
#line 951 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 951 "VectorModule.cs"
                        csharp2cuda_temp_441 = (!(local_all));
                    }
                    else
                    {
#line 951 "VectorModule.cs"
                        csharp2cuda_temp_441 = false;
                    }
                    if (csharp2cuda_temp_441)
                    {
#line 952 "VectorModule.cs"
                        atomicExch(&((output)->boolean_value), 0);
                    }
                    else
                    {
#line 953 "VectorModule.cs"
#line 953 "VectorModule.cs"
                        bool csharp2cuda_temp_442;
#line 953 "VectorModule.cs"
                        if (((opcode) == (52)))
                        {
#line 953 "VectorModule.cs"
                            csharp2cuda_temp_442 = local_any;
                        }
                        else
                        {
#line 953 "VectorModule.cs"
                            csharp2cuda_temp_442 = false;
                        }
                        if (csharp2cuda_temp_442)
                        {
#line 954 "VectorModule.cs"
                            atomicExch(&((output)->boolean_value), 1);
                        }
                    }
                }
#line 955 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 956 "VectorModule.cs"
#line 956 "VectorModule.cs"
                bool csharp2cuda_temp_443;
#line 956 "VectorModule.cs"
                if (!(((phase) == (0))))
                {
#line 956 "VectorModule.cs"
                    csharp2cuda_temp_443 = ((phase) == (3));
                }
                else
                {
#line 956 "VectorModule.cs"
                    csharp2cuda_temp_443 = true;
                }
#line 956 "VectorModule.cs"
                bool csharp2cuda_temp_444;
#line 956 "VectorModule.cs"
                if (csharp2cuda_temp_443)
                {
#line 956 "VectorModule.cs"
                    csharp2cuda_temp_444 = ((threadIdx.x) == (0));
                }
                else
                {
#line 956 "VectorModule.cs"
                    csharp2cuda_temp_444 = false;
                }
#line 956 "VectorModule.cs"
                bool csharp2cuda_temp_445;
#line 956 "VectorModule.cs"
                if (csharp2cuda_temp_444)
                {
#line 956 "VectorModule.cs"
                    csharp2cuda_temp_445 = ((opcode) == (55));
                }
                else
                {
#line 956 "VectorModule.cs"
                    csharp2cuda_temp_445 = false;
                }
                if (csharp2cuda_temp_445)
#line 957 "VectorModule.cs"
                {
#line 958 "VectorModule.cs"
#line 958 "VectorModule.cs"
                    float* csharp2cuda_temp_446 = &((output)->scalar_value);
#line 958 "VectorModule.cs"
                    int csharp2cuda_temp_447 = (output)->boolean_value;
                    (*(csharp2cuda_temp_446) = ((float)(csharp2cuda_temp_447)));
#line 959 "VectorModule.cs"
#line 959 "VectorModule.cs"
                    int* csharp2cuda_temp_448 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_448) = 0);
                }
#line 961 "VectorModule.cs"
                break;
            }
#line 963 "VectorModule.cs"
        case 51:
        case 54:
        case 57:
#line 966 "VectorModule.cs"
            if (((thread) == (0)))
#line 967 "VectorModule.cs"
            {
#line 968 "VectorModule.cs"
#line 968 "VectorModule.cs"
                int csharp2cuda_temp_449 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_449);
#line 969 "VectorModule.cs"
#line 969 "VectorModule.cs"
                int csharp2cuda_temp_450 = (first)->count;
#line 969 "VectorModule.cs"
                int csharp2cuda_temp_451 = (second)->count;
                if (((csharp2cuda_temp_450) != (csharp2cuda_temp_451)))
                {
#line 969 "VectorModule.cs"
#line 969 "VectorModule.cs"
                    int* csharp2cuda_temp_452 = &((output)->valid);
                    (*(csharp2cuda_temp_452) = 0);
                }
            }
#line 971 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 972 "VectorModule.cs"
            {
#line 972 "VectorModule.cs"
                bool csharp2cuda_temp_453 = (output)->valid;
#line 972 "VectorModule.cs"
                int csharp2cuda_temp_454;
#line 972 "VectorModule.cs"
                if (csharp2cuda_temp_453)
                {
#line 972 "VectorModule.cs"
                    csharp2cuda_temp_454 = row;
                }
                else
                {
#line 972 "VectorModule.cs"
                    csharp2cuda_temp_454 = 2147483647;
                }
#line 972 "VectorModule.cs"
                int index = csharp2cuda_temp_454;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 973 "VectorModule.cs"
#line 973 "VectorModule.cs"
                    int* csharp2cuda_temp_457 = &((boolean_result)[index]);
#line 973 "VectorModule.cs"
                    bool csharp2cuda_temp_458;
#line 973 "VectorModule.cs"
                    if (((opcode) == (51)))
                    {
#line 973 "VectorModule.cs"
                        bool csharp2cuda_temp_459 = (boolean_a)[index];
#line 973 "VectorModule.cs"
                        bool csharp2cuda_temp_460;
#line 973 "VectorModule.cs"
                        if (csharp2cuda_temp_459)
                        {
#line 973 "VectorModule.cs"
                            csharp2cuda_temp_460 = (boolean_b)[index];
                        }
                        else
                        {
#line 973 "VectorModule.cs"
                            csharp2cuda_temp_460 = false;
                        }
#line 973 "VectorModule.cs"
                        csharp2cuda_temp_458 = csharp2cuda_temp_460;
                    }
                    else
                    {
#line 974 "VectorModule.cs"
                        bool csharp2cuda_temp_461;
#line 974 "VectorModule.cs"
                        if (((opcode) == (54)))
                        {
#line 974 "VectorModule.cs"
                            bool csharp2cuda_temp_462 = (boolean_a)[index];
#line 974 "VectorModule.cs"
                            bool csharp2cuda_temp_463;
#line 974 "VectorModule.cs"
                            if (!(csharp2cuda_temp_462))
                            {
#line 974 "VectorModule.cs"
                                csharp2cuda_temp_463 = (boolean_b)[index];
                            }
                            else
                            {
#line 974 "VectorModule.cs"
                                csharp2cuda_temp_463 = true;
                            }
#line 974 "VectorModule.cs"
                            csharp2cuda_temp_461 = csharp2cuda_temp_463;
                        }
                        else
                        {
#line 975 "VectorModule.cs"
                            int csharp2cuda_temp_464 = (boolean_a)[index];
#line 975 "VectorModule.cs"
                            int csharp2cuda_temp_465 = (boolean_b)[index];
#line 974 "VectorModule.cs"
                            csharp2cuda_temp_461 = ((csharp2cuda_temp_464) != (csharp2cuda_temp_465));
                        }
#line 973 "VectorModule.cs"
                        csharp2cuda_temp_458 = csharp2cuda_temp_461;
                    }
                    (*(csharp2cuda_temp_457) = csharp2cuda_temp_458);
#line 972 "VectorModule.cs"
                    int* csharp2cuda_temp_455 = &(index);
#line 972 "VectorModule.cs"
                    int csharp2cuda_temp_456 = *(csharp2cuda_temp_455);
                    (*(csharp2cuda_temp_455) = csharp2cuda_i32_add(csharp2cuda_temp_456, threads));
                }
            }
#line 976 "VectorModule.cs"
            break;
#line 977 "VectorModule.cs"
        case 53:
#line 978 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 978 "VectorModule.cs"
#line 978 "VectorModule.cs"
                int csharp2cuda_temp_466 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_466);
            }
#line 979 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 980 "VectorModule.cs"
            {
#line 980 "VectorModule.cs"
                bool csharp2cuda_temp_467 = (output)->valid;
#line 980 "VectorModule.cs"
                int csharp2cuda_temp_468;
#line 980 "VectorModule.cs"
                if (csharp2cuda_temp_467)
                {
#line 980 "VectorModule.cs"
                    csharp2cuda_temp_468 = row;
                }
                else
                {
#line 980 "VectorModule.cs"
                    csharp2cuda_temp_468 = 2147483647;
                }
#line 980 "VectorModule.cs"
                int index = csharp2cuda_temp_468;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 981 "VectorModule.cs"
#line 981 "VectorModule.cs"
                    int* csharp2cuda_temp_471 = &((boolean_result)[index]);
#line 981 "VectorModule.cs"
                    bool csharp2cuda_temp_472 = (boolean_a)[index];
                    (*(csharp2cuda_temp_471) = (!(csharp2cuda_temp_472)));
#line 980 "VectorModule.cs"
                    int* csharp2cuda_temp_469 = &(index);
#line 980 "VectorModule.cs"
                    int csharp2cuda_temp_470 = *(csharp2cuda_temp_469);
                    (*(csharp2cuda_temp_469) = csharp2cuda_i32_add(csharp2cuda_temp_470, threads));
                }
            }
#line 982 "VectorModule.cs"
            break;
#line 983 "VectorModule.cs"
        case 56:
#line 984 "VectorModule.cs"
            if (((thread) == (0)))
#line 985 "VectorModule.cs"
            {
#line 986 "VectorModule.cs"
                int count = 0;
#line 987 "VectorModule.cs"
                {
#line 987 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 987 "VectorModule.cs"
                        int csharp2cuda_temp_474 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_474))))
                            break;
#line 988 "VectorModule.cs"
                        if ((boolean_a)[index])
                        {
#line 988 "VectorModule.cs"
#line 988 "VectorModule.cs"
                            int* csharp2cuda_temp_475 = &(count);
#line 988 "VectorModule.cs"
                            int csharp2cuda_temp_476 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_475));
#line 988 "VectorModule.cs"
                            float* csharp2cuda_temp_477 = &((result)[csharp2cuda_temp_476]);
                            (*(csharp2cuda_temp_477) = ((float)(index)));
                        }
#line 987 "VectorModule.cs"
                        int* csharp2cuda_temp_473 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_473));
                    }
                }
#line 989 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 991 "VectorModule.cs"
            break;
#line 992 "VectorModule.cs"
        default:
#line 993 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 993 "VectorModule.cs"
#line 993 "VectorModule.cs"
                int* csharp2cuda_temp_478 = &((output)->valid);
                (*(csharp2cuda_temp_478) = 0);
            }
#line 994 "VectorModule.cs"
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