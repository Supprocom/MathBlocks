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
#line 446 "VectorModule.cs"
#line 446 "VectorModule.cs"
                        float csharp2cuda_temp_49 = (a)[index];
#line 446 "VectorModule.cs"
                        bool csharp2cuda_temp_50;
#line 446 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_49)))))
                        {
#line 446 "VectorModule.cs"
                            float csharp2cuda_temp_51 = (result)[index];
#line 446 "VectorModule.cs"
                            csharp2cuda_temp_50 = (!(isfinite(csharp2cuda_temp_51)));
                        }
                        else
                        {
#line 446 "VectorModule.cs"
                            csharp2cuda_temp_50 = true;
                        }
                        if (csharp2cuda_temp_50)
                        {
#line 446 "VectorModule.cs"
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
                int csharp2cuda_temp_52 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_52);
#line 456 "VectorModule.cs"
#line 456 "VectorModule.cs"
                int csharp2cuda_temp_53 = (first)->count;
#line 456 "VectorModule.cs"
                int csharp2cuda_temp_54 = (second)->count;
                if (((csharp2cuda_temp_53) != (csharp2cuda_temp_54)))
                {
#line 456 "VectorModule.cs"
#line 456 "VectorModule.cs"
                    int* csharp2cuda_temp_55 = &((output)->valid);
                    (*(csharp2cuda_temp_55) = 0);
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
                    bool csharp2cuda_temp_58 = (output)->valid;
#line 459 "VectorModule.cs"
                    bool csharp2cuda_temp_59;
#line 459 "VectorModule.cs"
                    if (csharp2cuda_temp_58)
                    {
#line 459 "VectorModule.cs"
                        int csharp2cuda_temp_60 = (first)->count;
#line 459 "VectorModule.cs"
                        csharp2cuda_temp_59 = ((index) < (csharp2cuda_temp_60));
                    }
                    else
                    {
#line 459 "VectorModule.cs"
                        csharp2cuda_temp_59 = false;
                    }
                    if (!(csharp2cuda_temp_59))
                        break;
#line 460 "VectorModule.cs"
                    {
#line 461 "VectorModule.cs"
                        float csharp2cuda_temp_61;
#line 461 "VectorModule.cs"
                        if (((opcode) == (2)))
                        {
#line 461 "VectorModule.cs"
                            float csharp2cuda_temp_62 = (a)[index];
#line 461 "VectorModule.cs"
                            float csharp2cuda_temp_63 = (b)[index];
#line 461 "VectorModule.cs"
                            csharp2cuda_temp_61 = __fadd_rn(csharp2cuda_temp_62, csharp2cuda_temp_63);
                        }
                        else
                        {
#line 462 "VectorModule.cs"
                            float csharp2cuda_temp_64;
#line 462 "VectorModule.cs"
                            if (((opcode) == (9)))
                            {
#line 462 "VectorModule.cs"
                                float csharp2cuda_temp_65 = (a)[index];
#line 462 "VectorModule.cs"
                                float csharp2cuda_temp_66 = (b)[index];
#line 462 "VectorModule.cs"
                                csharp2cuda_temp_64 = __fdiv_rn(csharp2cuda_temp_65, csharp2cuda_temp_66);
                            }
                            else
                            {
#line 463 "VectorModule.cs"
                                float csharp2cuda_temp_67;
#line 463 "VectorModule.cs"
                                if (((opcode) == (26)))
                                {
#line 463 "VectorModule.cs"
                                    float csharp2cuda_temp_68 = (a)[index];
#line 463 "VectorModule.cs"
                                    float csharp2cuda_temp_69 = (b)[index];
#line 463 "VectorModule.cs"
                                    csharp2cuda_temp_67 = __fmul_rn(csharp2cuda_temp_68, csharp2cuda_temp_69);
                                }
                                else
                                {
#line 464 "VectorModule.cs"
                                    float csharp2cuda_temp_70 = (a)[index];
#line 464 "VectorModule.cs"
                                    float csharp2cuda_temp_71 = (b)[index];
#line 463 "VectorModule.cs"
                                    csharp2cuda_temp_67 = __fsub_rn(csharp2cuda_temp_70, csharp2cuda_temp_71);
                                }
#line 462 "VectorModule.cs"
                                csharp2cuda_temp_64 = csharp2cuda_temp_67;
                            }
#line 461 "VectorModule.cs"
                            csharp2cuda_temp_61 = csharp2cuda_temp_64;
                        }
#line 461 "VectorModule.cs"
                        float value = csharp2cuda_temp_61;
#line 465 "VectorModule.cs"
#line 465 "VectorModule.cs"
                        float* csharp2cuda_temp_72 = &((result)[index]);
                        (*(csharp2cuda_temp_72) = value);
#line 466 "VectorModule.cs"
#line 466 "VectorModule.cs"
                        float csharp2cuda_temp_73 = (a)[index];
#line 466 "VectorModule.cs"
                        bool csharp2cuda_temp_74;
#line 466 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_73)))))
                        {
#line 466 "VectorModule.cs"
                            float csharp2cuda_temp_75 = (b)[index];
#line 466 "VectorModule.cs"
                            csharp2cuda_temp_74 = (!(isfinite(csharp2cuda_temp_75)));
                        }
                        else
                        {
#line 466 "VectorModule.cs"
                            csharp2cuda_temp_74 = true;
                        }
#line 466 "VectorModule.cs"
                        bool csharp2cuda_temp_76;
#line 466 "VectorModule.cs"
                        if (!(csharp2cuda_temp_74))
                        {
#line 466 "VectorModule.cs"
                            csharp2cuda_temp_76 = (!(isfinite(value)));
                        }
                        else
                        {
#line 466 "VectorModule.cs"
                            csharp2cuda_temp_76 = true;
                        }
                        if (csharp2cuda_temp_76)
                        {
#line 467 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 459 "VectorModule.cs"
                    int* csharp2cuda_temp_56 = &(index);
#line 459 "VectorModule.cs"
                    int csharp2cuda_temp_57 = *(csharp2cuda_temp_56);
                    (*(csharp2cuda_temp_56) = csharp2cuda_i32_add(csharp2cuda_temp_57, blockDim.x));
                }
            }
#line 469 "VectorModule.cs"
            break;
#line 470 "VectorModule.cs"
        case 3:
#line 471 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 471 "VectorModule.cs"
#line 471 "VectorModule.cs"
                int csharp2cuda_temp_77 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_77, 1));
            }
#line 472 "VectorModule.cs"
            __syncthreads();
#line 473 "VectorModule.cs"
            {
#line 473 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 473 "VectorModule.cs"
                    bool csharp2cuda_temp_80 = (output)->valid;
#line 473 "VectorModule.cs"
                    bool csharp2cuda_temp_81;
#line 473 "VectorModule.cs"
                    if (csharp2cuda_temp_80)
                    {
#line 473 "VectorModule.cs"
                        int csharp2cuda_temp_82 = (first)->count;
#line 473 "VectorModule.cs"
                        csharp2cuda_temp_81 = ((index) < (csharp2cuda_temp_82));
                    }
                    else
                    {
#line 473 "VectorModule.cs"
                        csharp2cuda_temp_81 = false;
                    }
                    if (!(csharp2cuda_temp_81))
                        break;
#line 474 "VectorModule.cs"
                    {
#line 475 "VectorModule.cs"
#line 475 "VectorModule.cs"
                        float* csharp2cuda_temp_83 = &((result)[index]);
#line 475 "VectorModule.cs"
                        float csharp2cuda_temp_84 = (a)[index];
                        (*(csharp2cuda_temp_83) = csharp2cuda_temp_84);
#line 476 "VectorModule.cs"
#line 476 "VectorModule.cs"
                        float csharp2cuda_temp_85 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_85))))
                        {
#line 476 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 473 "VectorModule.cs"
                    int* csharp2cuda_temp_78 = &(index);
#line 473 "VectorModule.cs"
                    int csharp2cuda_temp_79 = *(csharp2cuda_temp_78);
                    (*(csharp2cuda_temp_78) = csharp2cuda_i32_add(csharp2cuda_temp_79, blockDim.x));
                }
            }
#line 478 "VectorModule.cs"
#line 478 "VectorModule.cs"
            bool csharp2cuda_temp_86;
#line 478 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 478 "VectorModule.cs"
                csharp2cuda_temp_86 = (output)->valid;
            }
            else
            {
#line 478 "VectorModule.cs"
                csharp2cuda_temp_86 = false;
            }
            if (csharp2cuda_temp_86)
#line 479 "VectorModule.cs"
            {
#line 480 "VectorModule.cs"
#line 480 "VectorModule.cs"
                int csharp2cuda_temp_87 = (first)->count;
#line 480 "VectorModule.cs"
                float* csharp2cuda_temp_88 = &((result)[csharp2cuda_temp_87]);
#line 480 "VectorModule.cs"
                float csharp2cuda_temp_89 = (second)->scalar_value;
                (*(csharp2cuda_temp_88) = csharp2cuda_temp_89);
#line 481 "VectorModule.cs"
#line 481 "VectorModule.cs"
                float csharp2cuda_temp_90 = (second)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_90))))
                {
#line 481 "VectorModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 483 "VectorModule.cs"
            break;
#line 484 "VectorModule.cs"
        case 4:
        case 5:
#line 486 "VectorModule.cs"
#line 486 "VectorModule.cs"
            bool csharp2cuda_temp_91;
#line 486 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 487 "VectorModule.cs"
                int csharp2cuda_temp_92 = (first)->count;
#line 487 "VectorModule.cs"
                float* csharp2cuda_temp_93 = &((output)->scalar_value);
#line 487 "VectorModule.cs"
                bool csharp2cuda_temp_94 = mathblocks_vector_arg_extreme_value(a, csharp2cuda_temp_92, ((opcode) == (4)), csharp2cuda_temp_93);
#line 486 "VectorModule.cs"
                csharp2cuda_temp_91 = (!(csharp2cuda_temp_94));
            }
            else
            {
#line 486 "VectorModule.cs"
                csharp2cuda_temp_91 = false;
            }
            if (csharp2cuda_temp_91)
            {
#line 488 "VectorModule.cs"
#line 488 "VectorModule.cs"
                int* csharp2cuda_temp_95 = &((output)->valid);
                (*(csharp2cuda_temp_95) = 0);
            }
#line 489 "VectorModule.cs"
            break;
#line 490 "VectorModule.cs"
        case 6:
#line 491 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 491 "VectorModule.cs"
#line 491 "VectorModule.cs"
                int csharp2cuda_temp_96 = (first)->count;
#line 491 "VectorModule.cs"
                int csharp2cuda_temp_97 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_96, csharp2cuda_temp_97));
            }
#line 492 "VectorModule.cs"
            __syncthreads();
#line 493 "VectorModule.cs"
            {
#line 493 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 493 "VectorModule.cs"
                    bool csharp2cuda_temp_100 = (output)->valid;
#line 493 "VectorModule.cs"
                    bool csharp2cuda_temp_101;
#line 493 "VectorModule.cs"
                    if (csharp2cuda_temp_100)
                    {
#line 493 "VectorModule.cs"
                        int csharp2cuda_temp_102 = (first)->count;
#line 493 "VectorModule.cs"
                        csharp2cuda_temp_101 = ((index) < (csharp2cuda_temp_102));
                    }
                    else
                    {
#line 493 "VectorModule.cs"
                        csharp2cuda_temp_101 = false;
                    }
                    if (!(csharp2cuda_temp_101))
                        break;
#line 494 "VectorModule.cs"
                    {
#line 495 "VectorModule.cs"
#line 495 "VectorModule.cs"
                        float* csharp2cuda_temp_103 = &((result)[index]);
#line 495 "VectorModule.cs"
                        float csharp2cuda_temp_104 = (a)[index];
                        (*(csharp2cuda_temp_103) = csharp2cuda_temp_104);
#line 496 "VectorModule.cs"
#line 496 "VectorModule.cs"
                        float csharp2cuda_temp_105 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_105))))
                        {
#line 496 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 493 "VectorModule.cs"
                    int* csharp2cuda_temp_98 = &(index);
#line 493 "VectorModule.cs"
                    int csharp2cuda_temp_99 = *(csharp2cuda_temp_98);
                    (*(csharp2cuda_temp_98) = csharp2cuda_i32_add(csharp2cuda_temp_99, blockDim.x));
                }
            }
#line 498 "VectorModule.cs"
            {
#line 498 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 498 "VectorModule.cs"
                    bool csharp2cuda_temp_108 = (output)->valid;
#line 498 "VectorModule.cs"
                    bool csharp2cuda_temp_109;
#line 498 "VectorModule.cs"
                    if (csharp2cuda_temp_108)
                    {
#line 498 "VectorModule.cs"
                        int csharp2cuda_temp_110 = (second)->count;
#line 498 "VectorModule.cs"
                        csharp2cuda_temp_109 = ((index) < (csharp2cuda_temp_110));
                    }
                    else
                    {
#line 498 "VectorModule.cs"
                        csharp2cuda_temp_109 = false;
                    }
                    if (!(csharp2cuda_temp_109))
                        break;
#line 499 "VectorModule.cs"
                    {
#line 500 "VectorModule.cs"
#line 500 "VectorModule.cs"
                        int csharp2cuda_temp_111 = (first)->count;
#line 500 "VectorModule.cs"
                        float* csharp2cuda_temp_112 = &((result)[csharp2cuda_i32_add(csharp2cuda_temp_111, index)]);
#line 500 "VectorModule.cs"
                        float csharp2cuda_temp_113 = (b)[index];
                        (*(csharp2cuda_temp_112) = csharp2cuda_temp_113);
#line 501 "VectorModule.cs"
#line 501 "VectorModule.cs"
                        float csharp2cuda_temp_114 = (b)[index];
                        if ((!(isfinite(csharp2cuda_temp_114))))
                        {
#line 501 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 498 "VectorModule.cs"
                    int* csharp2cuda_temp_106 = &(index);
#line 498 "VectorModule.cs"
                    int csharp2cuda_temp_107 = *(csharp2cuda_temp_106);
                    (*(csharp2cuda_temp_106) = csharp2cuda_i32_add(csharp2cuda_temp_107, blockDim.x));
                }
            }
#line 503 "VectorModule.cs"
            break;
#line 504 "VectorModule.cs"
        case 7:
#line 505 "VectorModule.cs"
            if (((thread) == (0)))
#line 506 "VectorModule.cs"
            {
#line 507 "VectorModule.cs"
#line 507 "VectorModule.cs"
                int csharp2cuda_temp_115 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_115);
#line 508 "VectorModule.cs"
                float product = 1.0f;
#line 509 "VectorModule.cs"
                {
#line 509 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 509 "VectorModule.cs"
                        bool csharp2cuda_temp_117 = (output)->valid;
#line 509 "VectorModule.cs"
                        bool csharp2cuda_temp_118;
#line 509 "VectorModule.cs"
                        if (csharp2cuda_temp_117)
                        {
#line 509 "VectorModule.cs"
                            int csharp2cuda_temp_119 = (first)->count;
#line 509 "VectorModule.cs"
                            csharp2cuda_temp_118 = ((index) < (csharp2cuda_temp_119));
                        }
                        else
                        {
#line 509 "VectorModule.cs"
                            csharp2cuda_temp_118 = false;
                        }
                        if (!(csharp2cuda_temp_118))
                            break;
#line 510 "VectorModule.cs"
                        {
#line 511 "VectorModule.cs"
#line 511 "VectorModule.cs"
                            float* csharp2cuda_temp_120 = &(product);
#line 511 "VectorModule.cs"
                            float csharp2cuda_temp_121 = *(csharp2cuda_temp_120);
#line 511 "VectorModule.cs"
                            float csharp2cuda_temp_122 = (a)[index];
                            (*(csharp2cuda_temp_120) = __fmul_rn(csharp2cuda_temp_121, csharp2cuda_temp_122));
#line 512 "VectorModule.cs"
#line 512 "VectorModule.cs"
                            float* csharp2cuda_temp_123 = &((result)[index]);
                            (*(csharp2cuda_temp_123) = product);
#line 513 "VectorModule.cs"
                            if ((!(isfinite(product))))
                            {
#line 513 "VectorModule.cs"
#line 513 "VectorModule.cs"
                                int* csharp2cuda_temp_124 = &((output)->valid);
                                (*(csharp2cuda_temp_124) = 0);
                            }
                        }
#line 509 "VectorModule.cs"
                        int* csharp2cuda_temp_116 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_116));
                    }
                }
            }
#line 516 "VectorModule.cs"
            break;
#line 517 "VectorModule.cs"
        case 8:
#line 518 "VectorModule.cs"
            if (((thread) == (0)))
#line 519 "VectorModule.cs"
            {
#line 520 "VectorModule.cs"
#line 520 "VectorModule.cs"
                int csharp2cuda_temp_125 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_125);
#line 521 "VectorModule.cs"
                float sum = 0.0f;
#line 522 "VectorModule.cs"
                {
#line 522 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 522 "VectorModule.cs"
                        bool csharp2cuda_temp_127 = (output)->valid;
#line 522 "VectorModule.cs"
                        bool csharp2cuda_temp_128;
#line 522 "VectorModule.cs"
                        if (csharp2cuda_temp_127)
                        {
#line 522 "VectorModule.cs"
                            int csharp2cuda_temp_129 = (first)->count;
#line 522 "VectorModule.cs"
                            csharp2cuda_temp_128 = ((index) < (csharp2cuda_temp_129));
                        }
                        else
                        {
#line 522 "VectorModule.cs"
                            csharp2cuda_temp_128 = false;
                        }
                        if (!(csharp2cuda_temp_128))
                            break;
#line 523 "VectorModule.cs"
                        {
#line 524 "VectorModule.cs"
#line 524 "VectorModule.cs"
                            float* csharp2cuda_temp_130 = &(sum);
#line 524 "VectorModule.cs"
                            float csharp2cuda_temp_131 = *(csharp2cuda_temp_130);
#line 524 "VectorModule.cs"
                            float csharp2cuda_temp_132 = (a)[index];
                            (*(csharp2cuda_temp_130) = __fadd_rn(csharp2cuda_temp_131, csharp2cuda_temp_132));
#line 525 "VectorModule.cs"
#line 525 "VectorModule.cs"
                            float* csharp2cuda_temp_133 = &((result)[index]);
                            (*(csharp2cuda_temp_133) = sum);
#line 526 "VectorModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 526 "VectorModule.cs"
#line 526 "VectorModule.cs"
                                int* csharp2cuda_temp_134 = &((output)->valid);
                                (*(csharp2cuda_temp_134) = 0);
                            }
                        }
#line 522 "VectorModule.cs"
                        int* csharp2cuda_temp_126 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_126));
                    }
                }
            }
#line 529 "VectorModule.cs"
            break;
#line 530 "VectorModule.cs"
        case 10:
#line 531 "VectorModule.cs"
            if (((thread) == (0)))
#line 532 "VectorModule.cs"
            {
#line 533 "VectorModule.cs"
#line 533 "VectorModule.cs"
                int csharp2cuda_temp_135 = (first)->count;
#line 533 "VectorModule.cs"
                int csharp2cuda_temp_136 = (second)->count;
                if (((csharp2cuda_temp_135) != (csharp2cuda_temp_136)))
                {
#line 533 "VectorModule.cs"
#line 533 "VectorModule.cs"
                    int* csharp2cuda_temp_137 = &((output)->valid);
                    (*(csharp2cuda_temp_137) = 0);
                }
                else
#line 535 "VectorModule.cs"
                {
#line 536 "VectorModule.cs"
#line 536 "VectorModule.cs"
                    float* csharp2cuda_temp_138 = &((output)->scalar_value);
#line 536 "VectorModule.cs"
                    int csharp2cuda_temp_139 = (first)->count;
#line 536 "VectorModule.cs"
                    float csharp2cuda_temp_140 = mathblocks_compensated_product_sum(a, b, csharp2cuda_temp_139);
                    (*(csharp2cuda_temp_138) = csharp2cuda_temp_140);
#line 537 "VectorModule.cs"
#line 537 "VectorModule.cs"
                    float csharp2cuda_temp_141 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_141))))
                    {
#line 537 "VectorModule.cs"
#line 537 "VectorModule.cs"
                        int* csharp2cuda_temp_142 = &((output)->valid);
                        (*(csharp2cuda_temp_142) = 0);
                    }
                }
            }
#line 540 "VectorModule.cs"
            break;
#line 541 "VectorModule.cs"
        case 11:
        case 15:
        case 20:
#line 544 "VectorModule.cs"
            if (((thread) == (0)))
#line 545 "VectorModule.cs"
            {
#line 546 "VectorModule.cs"
#line 546 "VectorModule.cs"
                int csharp2cuda_temp_143 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_143);
#line 547 "VectorModule.cs"
#line 547 "VectorModule.cs"
                int csharp2cuda_temp_144 = (first)->count;
#line 547 "VectorModule.cs"
                int csharp2cuda_temp_145 = (second)->count;
                if (((csharp2cuda_temp_144) != (csharp2cuda_temp_145)))
                {
#line 547 "VectorModule.cs"
#line 547 "VectorModule.cs"
                    int* csharp2cuda_temp_146 = &((output)->valid);
                    (*(csharp2cuda_temp_146) = 0);
                }
            }
#line 549 "VectorModule.cs"
            __syncthreads();
#line 550 "VectorModule.cs"
            {
#line 550 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 550 "VectorModule.cs"
                    bool csharp2cuda_temp_149 = (output)->valid;
#line 550 "VectorModule.cs"
                    bool csharp2cuda_temp_150;
#line 550 "VectorModule.cs"
                    if (csharp2cuda_temp_149)
                    {
#line 550 "VectorModule.cs"
                        int csharp2cuda_temp_151 = (first)->count;
#line 550 "VectorModule.cs"
                        csharp2cuda_temp_150 = ((index) < (csharp2cuda_temp_151));
                    }
                    else
                    {
#line 550 "VectorModule.cs"
                        csharp2cuda_temp_150 = false;
                    }
                    if (!(csharp2cuda_temp_150))
                        break;
#line 551 "VectorModule.cs"
                    {
#line 553 "VectorModule.cs"
#line 553 "VectorModule.cs"
                        float csharp2cuda_temp_152 = (a)[index];
#line 553 "VectorModule.cs"
                        bool csharp2cuda_temp_153;
#line 553 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_152)))))
                        {
#line 553 "VectorModule.cs"
                            float csharp2cuda_temp_154 = (b)[index];
#line 553 "VectorModule.cs"
                            csharp2cuda_temp_153 = (!(isfinite(csharp2cuda_temp_154)));
                        }
                        else
                        {
#line 553 "VectorModule.cs"
                            csharp2cuda_temp_153 = true;
                        }
                        if (csharp2cuda_temp_153)
                        {
#line 553 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 554 "VectorModule.cs"
#line 554 "VectorModule.cs"
                        int* csharp2cuda_temp_155 = &((boolean_result)[index]);
#line 554 "VectorModule.cs"
                        bool csharp2cuda_temp_156;
#line 554 "VectorModule.cs"
                        if (((opcode) == (11)))
                        {
#line 554 "VectorModule.cs"
                            float csharp2cuda_temp_157 = (a)[index];
#line 554 "VectorModule.cs"
                            float csharp2cuda_temp_158 = (b)[index];
#line 554 "VectorModule.cs"
                            csharp2cuda_temp_156 = ((csharp2cuda_temp_157) == (csharp2cuda_temp_158));
                        }
                        else
                        {
#line 555 "VectorModule.cs"
                            bool csharp2cuda_temp_159;
#line 555 "VectorModule.cs"
                            if (((opcode) == (15)))
                            {
#line 555 "VectorModule.cs"
                                float csharp2cuda_temp_160 = (a)[index];
#line 555 "VectorModule.cs"
                                float csharp2cuda_temp_161 = (b)[index];
#line 555 "VectorModule.cs"
                                csharp2cuda_temp_159 = ((csharp2cuda_temp_160) > (csharp2cuda_temp_161));
                            }
                            else
                            {
#line 556 "VectorModule.cs"
                                float csharp2cuda_temp_162 = (a)[index];
#line 556 "VectorModule.cs"
                                float csharp2cuda_temp_163 = (b)[index];
#line 555 "VectorModule.cs"
                                csharp2cuda_temp_159 = ((csharp2cuda_temp_162) < (csharp2cuda_temp_163));
                            }
#line 554 "VectorModule.cs"
                            csharp2cuda_temp_156 = csharp2cuda_temp_159;
                        }
                        (*(csharp2cuda_temp_155) = csharp2cuda_temp_156);
                    }
#line 550 "VectorModule.cs"
                    int* csharp2cuda_temp_147 = &(index);
#line 550 "VectorModule.cs"
                    int csharp2cuda_temp_148 = *(csharp2cuda_temp_147);
                    (*(csharp2cuda_temp_147) = csharp2cuda_i32_add(csharp2cuda_temp_148, blockDim.x));
                }
            }
#line 558 "VectorModule.cs"
            break;
#line 559 "VectorModule.cs"
        case 12:
        case 27:
        case 44:
#line 562 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 562 "VectorModule.cs"
#line 562 "VectorModule.cs"
                int csharp2cuda_temp_164 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_164);
            }
#line 563 "VectorModule.cs"
            __syncthreads();
#line 564 "VectorModule.cs"
            {
#line 564 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 564 "VectorModule.cs"
                    bool csharp2cuda_temp_167 = (output)->valid;
#line 564 "VectorModule.cs"
                    bool csharp2cuda_temp_168;
#line 564 "VectorModule.cs"
                    if (csharp2cuda_temp_167)
                    {
#line 564 "VectorModule.cs"
                        int csharp2cuda_temp_169 = (first)->count;
#line 564 "VectorModule.cs"
                        csharp2cuda_temp_168 = ((index) < (csharp2cuda_temp_169));
                    }
                    else
                    {
#line 564 "VectorModule.cs"
                        csharp2cuda_temp_168 = false;
                    }
                    if (!(csharp2cuda_temp_168))
                        break;
#line 565 "VectorModule.cs"
                    {
#line 566 "VectorModule.cs"
                        float csharp2cuda_temp_170;
#line 566 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 566 "VectorModule.cs"
                            float csharp2cuda_temp_171 = (a)[index];
#line 566 "VectorModule.cs"
                            csharp2cuda_temp_170 = mathblocks_exponential(csharp2cuda_temp_171);
                        }
                        else
                        {
#line 567 "VectorModule.cs"
                            float csharp2cuda_temp_172;
#line 567 "VectorModule.cs"
                            if (((opcode) == (27)))
                            {
#line 567 "VectorModule.cs"
                                float csharp2cuda_temp_173 = (a)[index];
#line 567 "VectorModule.cs"
                                csharp2cuda_temp_172 = mathblocks_natural_logarithm(csharp2cuda_temp_173);
                            }
                            else
                            {
#line 568 "VectorModule.cs"
                                float csharp2cuda_temp_174 = (a)[index];
#line 567 "VectorModule.cs"
                                csharp2cuda_temp_172 = mathblocks_square_root(csharp2cuda_temp_174);
                            }
#line 566 "VectorModule.cs"
                            csharp2cuda_temp_170 = csharp2cuda_temp_172;
                        }
#line 566 "VectorModule.cs"
                        float value = csharp2cuda_temp_170;
#line 569 "VectorModule.cs"
#line 569 "VectorModule.cs"
                        float* csharp2cuda_temp_175 = &((result)[index]);
                        (*(csharp2cuda_temp_175) = value);
#line 570 "VectorModule.cs"
#line 570 "VectorModule.cs"
                        float csharp2cuda_temp_176 = (a)[index];
#line 570 "VectorModule.cs"
                        bool csharp2cuda_temp_177;
#line 570 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_176)))))
                        {
#line 570 "VectorModule.cs"
                            csharp2cuda_temp_177 = (!(isfinite(value)));
                        }
                        else
                        {
#line 570 "VectorModule.cs"
                            csharp2cuda_temp_177 = true;
                        }
                        if (csharp2cuda_temp_177)
                        {
#line 570 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 564 "VectorModule.cs"
                    int* csharp2cuda_temp_165 = &(index);
#line 564 "VectorModule.cs"
                    int csharp2cuda_temp_166 = *(csharp2cuda_temp_165);
                    (*(csharp2cuda_temp_165) = csharp2cuda_i32_add(csharp2cuda_temp_166, blockDim.x));
                }
            }
#line 572 "VectorModule.cs"
            break;
#line 573 "VectorModule.cs"
        case 13:
#line 574 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 574 "VectorModule.cs"
#line 574 "VectorModule.cs"
                int csharp2cuda_temp_178 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_178);
            }
#line 575 "VectorModule.cs"
            __syncthreads();
#line 576 "VectorModule.cs"
            {
#line 576 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 576 "VectorModule.cs"
                    bool csharp2cuda_temp_181 = (output)->valid;
#line 576 "VectorModule.cs"
                    bool csharp2cuda_temp_182;
#line 576 "VectorModule.cs"
                    if (csharp2cuda_temp_181)
                    {
#line 576 "VectorModule.cs"
                        int csharp2cuda_temp_183 = (second)->count;
#line 576 "VectorModule.cs"
                        csharp2cuda_temp_182 = ((index) < (csharp2cuda_temp_183));
                    }
                    else
                    {
#line 576 "VectorModule.cs"
                        csharp2cuda_temp_182 = false;
                    }
                    if (!(csharp2cuda_temp_182))
                        break;
#line 577 "VectorModule.cs"
                    {
#line 578 "VectorModule.cs"
                        int source_index = 0;
#line 579 "VectorModule.cs"
#line 579 "VectorModule.cs"
                        float csharp2cuda_temp_184 = (b)[index];
#line 579 "VectorModule.cs"
                        int* csharp2cuda_temp_185 = &(source_index);
#line 579 "VectorModule.cs"
                        bool csharp2cuda_temp_186 = mathblocks_nonnegative_integer(csharp2cuda_temp_184, csharp2cuda_temp_185);
#line 579 "VectorModule.cs"
                        bool csharp2cuda_temp_187;
#line 579 "VectorModule.cs"
                        if (!((!(csharp2cuda_temp_186))))
                        {
#line 579 "VectorModule.cs"
                            int csharp2cuda_temp_188 = (first)->count;
#line 579 "VectorModule.cs"
                            csharp2cuda_temp_187 = ((source_index) >= (csharp2cuda_temp_188));
                        }
                        else
                        {
#line 579 "VectorModule.cs"
                            csharp2cuda_temp_187 = true;
                        }
                        if (csharp2cuda_temp_187)
                        {
#line 580 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                        else
#line 582 "VectorModule.cs"
                        {
#line 583 "VectorModule.cs"
#line 583 "VectorModule.cs"
                            float* csharp2cuda_temp_189 = &((result)[index]);
#line 583 "VectorModule.cs"
                            float csharp2cuda_temp_190 = (a)[source_index];
                            (*(csharp2cuda_temp_189) = csharp2cuda_temp_190);
#line 584 "VectorModule.cs"
#line 584 "VectorModule.cs"
                            float csharp2cuda_temp_191 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_191))))
                            {
#line 584 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
                    }
#line 576 "VectorModule.cs"
                    int* csharp2cuda_temp_179 = &(index);
#line 576 "VectorModule.cs"
                    int csharp2cuda_temp_180 = *(csharp2cuda_temp_179);
                    (*(csharp2cuda_temp_179) = csharp2cuda_i32_add(csharp2cuda_temp_180, blockDim.x));
                }
            }
#line 588 "VectorModule.cs"
            {
#line 588 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 588 "VectorModule.cs"
                    bool csharp2cuda_temp_194 = (output)->valid;
#line 588 "VectorModule.cs"
                    bool csharp2cuda_temp_195;
#line 588 "VectorModule.cs"
                    if (csharp2cuda_temp_194)
                    {
#line 588 "VectorModule.cs"
                        int csharp2cuda_temp_196 = (first)->count;
#line 588 "VectorModule.cs"
                        csharp2cuda_temp_195 = ((index) < (csharp2cuda_temp_196));
                    }
                    else
                    {
#line 588 "VectorModule.cs"
                        csharp2cuda_temp_195 = false;
                    }
                    if (!(csharp2cuda_temp_195))
                        break;
#line 589 "VectorModule.cs"
#line 589 "VectorModule.cs"
                    float csharp2cuda_temp_197 = (a)[index];
                    if ((!(isfinite(csharp2cuda_temp_197))))
                    {
#line 589 "VectorModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
#line 588 "VectorModule.cs"
                    int* csharp2cuda_temp_192 = &(index);
#line 588 "VectorModule.cs"
                    int csharp2cuda_temp_193 = *(csharp2cuda_temp_192);
                    (*(csharp2cuda_temp_192) = csharp2cuda_i32_add(csharp2cuda_temp_193, blockDim.x));
                }
            }
#line 590 "VectorModule.cs"
            break;
#line 591 "VectorModule.cs"
        case 14:
#line 592 "VectorModule.cs"
#line 592 "VectorModule.cs"
            bool csharp2cuda_temp_198;
#line 592 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 593 "VectorModule.cs"
                unsigned long long csharp2cuda_temp_199 = (output)->scratch_pointer;
#line 593 "VectorModule.cs"
                bool csharp2cuda_temp_200;
#line 593 "VectorModule.cs"
                if (!(((csharp2cuda_temp_199) == (((unsigned long long)(0))))))
                {
#line 594 "VectorModule.cs"
                    int csharp2cuda_temp_201 = (first)->count;
#line 594 "VectorModule.cs"
                    float* csharp2cuda_temp_202 = &((output)->scalar_value);
#line 594 "VectorModule.cs"
                    bool csharp2cuda_temp_203 = mathblocks_vector_geometric_mean_value(a, csharp2cuda_temp_201, result, csharp2cuda_temp_202);
#line 593 "VectorModule.cs"
                    csharp2cuda_temp_200 = (!(csharp2cuda_temp_203));
                }
                else
                {
#line 593 "VectorModule.cs"
                    csharp2cuda_temp_200 = true;
                }
#line 592 "VectorModule.cs"
                csharp2cuda_temp_198 = csharp2cuda_temp_200;
            }
            else
            {
#line 592 "VectorModule.cs"
                csharp2cuda_temp_198 = false;
            }
            if (csharp2cuda_temp_198)
            {
#line 595 "VectorModule.cs"
#line 595 "VectorModule.cs"
                int* csharp2cuda_temp_204 = &((output)->valid);
                (*(csharp2cuda_temp_204) = 0);
            }
#line 596 "VectorModule.cs"
            break;
#line 597 "VectorModule.cs"
        case 16:
#line 598 "VectorModule.cs"
            if (((thread) == (0)))
#line 599 "VectorModule.cs"
            {
#line 600 "VectorModule.cs"
                int index = 0;
#line 601 "VectorModule.cs"
#line 601 "VectorModule.cs"
                float csharp2cuda_temp_205 = (second)->scalar_value;
#line 601 "VectorModule.cs"
                int* csharp2cuda_temp_206 = &(index);
#line 601 "VectorModule.cs"
                bool csharp2cuda_temp_207 = mathblocks_nonnegative_integer(csharp2cuda_temp_205, csharp2cuda_temp_206);
#line 601 "VectorModule.cs"
                bool csharp2cuda_temp_208;
#line 601 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_207))))
                {
#line 601 "VectorModule.cs"
                    int csharp2cuda_temp_209 = (first)->count;
#line 601 "VectorModule.cs"
                    csharp2cuda_temp_208 = ((index) >= (csharp2cuda_temp_209));
                }
                else
                {
#line 601 "VectorModule.cs"
                    csharp2cuda_temp_208 = true;
                }
                if (csharp2cuda_temp_208)
                {
#line 602 "VectorModule.cs"
#line 602 "VectorModule.cs"
                    int* csharp2cuda_temp_210 = &((output)->valid);
                    (*(csharp2cuda_temp_210) = 0);
                }
                else
                {
#line 604 "VectorModule.cs"
#line 604 "VectorModule.cs"
                    float* csharp2cuda_temp_211 = &((output)->scalar_value);
#line 604 "VectorModule.cs"
                    float csharp2cuda_temp_212 = (a)[index];
                    (*(csharp2cuda_temp_211) = csharp2cuda_temp_212);
                }
            }
#line 606 "VectorModule.cs"
            break;
#line 607 "VectorModule.cs"
        case 17:
        case 18:
#line 609 "VectorModule.cs"
            if (((thread) == (0)))
#line 610 "VectorModule.cs"
            {
#line 611 "VectorModule.cs"
                float csharp2cuda_temp_213;
#line 611 "VectorModule.cs"
                if (((opcode) == (17)))
                {
#line 612 "VectorModule.cs"
                    int csharp2cuda_temp_214 = (first)->count;
#line 611 "VectorModule.cs"
                    csharp2cuda_temp_213 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_214);
                }
                else
                {
#line 613 "VectorModule.cs"
                    int csharp2cuda_temp_215 = (first)->count;
#line 613 "VectorModule.cs"
                    float csharp2cuda_temp_216 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_215);
#line 611 "VectorModule.cs"
                    csharp2cuda_temp_213 = mathblocks_square_root(csharp2cuda_temp_216);
                }
#line 611 "VectorModule.cs"
                float norm = csharp2cuda_temp_213;
#line 614 "VectorModule.cs"
#line 614 "VectorModule.cs"
                float* csharp2cuda_temp_217 = &((output)->scalar_value);
                (*(csharp2cuda_temp_217) = norm);
#line 615 "VectorModule.cs"
                if ((!(isfinite(norm))))
                {
#line 615 "VectorModule.cs"
#line 615 "VectorModule.cs"
                    int* csharp2cuda_temp_218 = &((output)->valid);
                    (*(csharp2cuda_temp_218) = 0);
                }
            }
#line 617 "VectorModule.cs"
            break;
#line 618 "VectorModule.cs"
        case 19:
#line 619 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 619 "VectorModule.cs"
#line 619 "VectorModule.cs"
                float* csharp2cuda_temp_219 = &((output)->scalar_value);
#line 619 "VectorModule.cs"
                int csharp2cuda_temp_220 = (first)->count;
                (*(csharp2cuda_temp_219) = ((float)(csharp2cuda_temp_220)));
            }
#line 620 "VectorModule.cs"
            break;
#line 621 "VectorModule.cs"
        case 21:
#line 622 "VectorModule.cs"
            if (((thread) == (0)))
#line 623 "VectorModule.cs"
            {
#line 624 "VectorModule.cs"
                int count = 0;
#line 625 "VectorModule.cs"
#line 625 "VectorModule.cs"
                float csharp2cuda_temp_221 = (third)->scalar_value;
#line 625 "VectorModule.cs"
                int* csharp2cuda_temp_222 = &(count);
#line 625 "VectorModule.cs"
                bool csharp2cuda_temp_223 = mathblocks_nonnegative_integer(csharp2cuda_temp_221, csharp2cuda_temp_222);
#line 625 "VectorModule.cs"
                bool csharp2cuda_temp_224;
#line 625 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_223))))
                {
#line 625 "VectorModule.cs"
                    csharp2cuda_temp_224 = ((count) <= (0));
                }
                else
                {
#line 625 "VectorModule.cs"
                    csharp2cuda_temp_224 = true;
                }
#line 625 "VectorModule.cs"
                bool csharp2cuda_temp_225;
#line 625 "VectorModule.cs"
                if (!(csharp2cuda_temp_224))
                {
#line 625 "VectorModule.cs"
                    csharp2cuda_temp_225 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 625 "VectorModule.cs"
                    csharp2cuda_temp_225 = true;
                }
                if (csharp2cuda_temp_225)
                {
#line 626 "VectorModule.cs"
#line 626 "VectorModule.cs"
                    int* csharp2cuda_temp_226 = &((output)->valid);
                    (*(csharp2cuda_temp_226) = 0);
                }
                else
                {
#line 628 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 630 "VectorModule.cs"
            __syncthreads();
#line 631 "VectorModule.cs"
            if ((output)->valid)
#line 632 "VectorModule.cs"
            {
#line 633 "VectorModule.cs"
                float start = (first)->scalar_value;
#line 634 "VectorModule.cs"
                float end = (second)->scalar_value;
#line 635 "VectorModule.cs"
                int csharp2cuda_temp_227 = (output)->count;
#line 635 "VectorModule.cs"
                float csharp2cuda_temp_228;
#line 635 "VectorModule.cs"
                if (((csharp2cuda_temp_227) == (1)))
                {
#line 635 "VectorModule.cs"
                    csharp2cuda_temp_228 = 0.0f;
                }
                else
                {
#line 635 "VectorModule.cs"
                    int csharp2cuda_temp_229 = (output)->count;
#line 635 "VectorModule.cs"
                    csharp2cuda_temp_228 = __fdiv_rn(__fsub_rn(end, start), ((float)(csharp2cuda_i32_sub(csharp2cuda_temp_229, 1))));
                }
#line 635 "VectorModule.cs"
                float step = csharp2cuda_temp_228;
#line 636 "VectorModule.cs"
                {
#line 636 "VectorModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 636 "VectorModule.cs"
                        int csharp2cuda_temp_232 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_232))))
                            break;
#line 637 "VectorModule.cs"
                        {
#line 639 "VectorModule.cs"
#line 639 "VectorModule.cs"
                            float* csharp2cuda_temp_233 = &((result)[index]);
#line 639 "VectorModule.cs"
                            int csharp2cuda_temp_234 = (output)->count;
#line 639 "VectorModule.cs"
                            float csharp2cuda_temp_235;
#line 639 "VectorModule.cs"
                            if (((csharp2cuda_temp_234) == (1)))
                            {
#line 639 "VectorModule.cs"
                                csharp2cuda_temp_235 = start;
                            }
                            else
                            {
#line 639 "VectorModule.cs"
                                int csharp2cuda_temp_236 = (output)->count;
#line 639 "VectorModule.cs"
                                float csharp2cuda_temp_237;
#line 639 "VectorModule.cs"
                                if (((index) == (csharp2cuda_i32_sub(csharp2cuda_temp_236, 1))))
                                {
#line 639 "VectorModule.cs"
                                    csharp2cuda_temp_237 = end;
                                }
                                else
                                {
#line 639 "VectorModule.cs"
                                    csharp2cuda_temp_237 = __fadd_rn(start, __fmul_rn(step, ((float)(index))));
                                }
#line 639 "VectorModule.cs"
                                csharp2cuda_temp_235 = csharp2cuda_temp_237;
                            }
                            (*(csharp2cuda_temp_233) = csharp2cuda_temp_235);
#line 640 "VectorModule.cs"
#line 640 "VectorModule.cs"
                            float csharp2cuda_temp_238 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_238))))
                            {
#line 640 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 636 "VectorModule.cs"
                        int* csharp2cuda_temp_230 = &(index);
#line 636 "VectorModule.cs"
                        int csharp2cuda_temp_231 = *(csharp2cuda_temp_230);
                        (*(csharp2cuda_temp_230) = csharp2cuda_i32_add(csharp2cuda_temp_231, blockDim.x));
                    }
                }
            }
#line 643 "VectorModule.cs"
            break;
#line 644 "VectorModule.cs"
        case 22:
        case 25:
#line 646 "VectorModule.cs"
            if (((thread) == (0)))
#line 647 "VectorModule.cs"
            {
#line 648 "VectorModule.cs"
#line 648 "VectorModule.cs"
                int csharp2cuda_temp_239 = (first)->count;
                if (((csharp2cuda_temp_239) <= (0)))
#line 649 "VectorModule.cs"
                {
#line 650 "VectorModule.cs"
#line 650 "VectorModule.cs"
                    int* csharp2cuda_temp_240 = &((output)->valid);
                    (*(csharp2cuda_temp_240) = 0);
#line 651 "VectorModule.cs"
                    break;
                }
#line 653 "VectorModule.cs"
                float selected = (a)[0];
#line 654 "VectorModule.cs"
                {
#line 654 "VectorModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 654 "VectorModule.cs"
                        int csharp2cuda_temp_242 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_242))))
                            break;
#line 655 "VectorModule.cs"
#line 655 "VectorModule.cs"
                        float* csharp2cuda_temp_243 = &(selected);
#line 655 "VectorModule.cs"
                        float csharp2cuda_temp_244;
#line 655 "VectorModule.cs"
                        if (((opcode) == (22)))
                        {
#line 656 "VectorModule.cs"
                            float csharp2cuda_temp_245 = (a)[index];
#line 655 "VectorModule.cs"
                            csharp2cuda_temp_244 = mathblocks_maximum(selected, csharp2cuda_temp_245);
                        }
                        else
                        {
#line 657 "VectorModule.cs"
                            float csharp2cuda_temp_246 = (a)[index];
#line 655 "VectorModule.cs"
                            csharp2cuda_temp_244 = mathblocks_minimum(selected, csharp2cuda_temp_246);
                        }
                        (*(csharp2cuda_temp_243) = csharp2cuda_temp_244);
#line 654 "VectorModule.cs"
                        int* csharp2cuda_temp_241 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_241));
                    }
                }
#line 658 "VectorModule.cs"
#line 658 "VectorModule.cs"
                float* csharp2cuda_temp_247 = &((output)->scalar_value);
                (*(csharp2cuda_temp_247) = selected);
            }
#line 660 "VectorModule.cs"
            break;
#line 661 "VectorModule.cs"
        case 23:
        case 48:
#line 663 "VectorModule.cs"
            if (((thread) == (0)))
#line 664 "VectorModule.cs"
            {
#line 665 "VectorModule.cs"
                int csharp2cuda_temp_248 = (first)->count;
#line 665 "VectorModule.cs"
                float sum = mathblocks_compensated_sum(a, csharp2cuda_temp_248);
#line 666 "VectorModule.cs"
#line 666 "VectorModule.cs"
                float* csharp2cuda_temp_249 = &((output)->scalar_value);
#line 666 "VectorModule.cs"
                float csharp2cuda_temp_250;
#line 666 "VectorModule.cs"
                if (((opcode) == (23)))
                {
#line 666 "VectorModule.cs"
                    int csharp2cuda_temp_251 = (first)->count;
#line 666 "VectorModule.cs"
                    csharp2cuda_temp_250 = __fdiv_rn(sum, ((float)(csharp2cuda_temp_251)));
                }
                else
                {
#line 666 "VectorModule.cs"
                    csharp2cuda_temp_250 = sum;
                }
                (*(csharp2cuda_temp_249) = csharp2cuda_temp_250);
#line 667 "VectorModule.cs"
#line 667 "VectorModule.cs"
                float csharp2cuda_temp_252 = (output)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_252))))
                {
#line 667 "VectorModule.cs"
#line 667 "VectorModule.cs"
                    int* csharp2cuda_temp_253 = &((output)->valid);
                    (*(csharp2cuda_temp_253) = 0);
                }
            }
#line 669 "VectorModule.cs"
            break;
#line 670 "VectorModule.cs"
        case 24:
        case 35:
#line 672 "VectorModule.cs"
            if (((thread) == (0)))
#line 673 "VectorModule.cs"
            {
#line 674 "VectorModule.cs"
                float csharp2cuda_temp_254;
#line 674 "VectorModule.cs"
                if (((opcode) == (24)))
                {
#line 674 "VectorModule.cs"
                    csharp2cuda_temp_254 = 0.5f;
                }
                else
                {
#line 674 "VectorModule.cs"
                    csharp2cuda_temp_254 = (second)->scalar_value;
                }
#line 674 "VectorModule.cs"
                float probability = csharp2cuda_temp_254;
#line 675 "VectorModule.cs"
#line 675 "VectorModule.cs"
                int csharp2cuda_temp_255 = (first)->count;
#line 675 "VectorModule.cs"
                bool csharp2cuda_temp_256;
#line 675 "VectorModule.cs"
                if (!(((csharp2cuda_temp_255) <= (0))))
                {
#line 675 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_257 = (output)->scratch_pointer;
#line 675 "VectorModule.cs"
                    csharp2cuda_temp_256 = ((csharp2cuda_temp_257) == (((unsigned long long)(0))));
                }
                else
                {
#line 675 "VectorModule.cs"
                    csharp2cuda_temp_256 = true;
                }
#line 675 "VectorModule.cs"
                bool csharp2cuda_temp_258;
#line 675 "VectorModule.cs"
                if (!(csharp2cuda_temp_256))
                {
#line 675 "VectorModule.cs"
                    csharp2cuda_temp_258 = ((probability) < (0.0f));
                }
                else
                {
#line 675 "VectorModule.cs"
                    csharp2cuda_temp_258 = true;
                }
#line 675 "VectorModule.cs"
                bool csharp2cuda_temp_259;
#line 675 "VectorModule.cs"
                if (!(csharp2cuda_temp_258))
                {
#line 675 "VectorModule.cs"
                    csharp2cuda_temp_259 = ((probability) > (1.0f));
                }
                else
                {
#line 675 "VectorModule.cs"
                    csharp2cuda_temp_259 = true;
                }
                if (csharp2cuda_temp_259)
                {
#line 677 "VectorModule.cs"
#line 677 "VectorModule.cs"
                    int* csharp2cuda_temp_260 = &((output)->valid);
                    (*(csharp2cuda_temp_260) = 0);
                }
                else
#line 679 "VectorModule.cs"
                {
#line 680 "VectorModule.cs"
#line 680 "VectorModule.cs"
                    float* csharp2cuda_temp_261 = &((output)->scalar_value);
#line 680 "VectorModule.cs"
                    float csharp2cuda_temp_262 = mathblocks_quantile(first, output, probability);
                    (*(csharp2cuda_temp_261) = csharp2cuda_temp_262);
#line 681 "VectorModule.cs"
#line 681 "VectorModule.cs"
                    float csharp2cuda_temp_263 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_263))))
                    {
#line 681 "VectorModule.cs"
#line 681 "VectorModule.cs"
                        int* csharp2cuda_temp_264 = &((output)->valid);
                        (*(csharp2cuda_temp_264) = 0);
                    }
                }
            }
#line 684 "VectorModule.cs"
            break;
#line 685 "VectorModule.cs"
        case 28:
        case 29:
#line 687 "VectorModule.cs"
            if (((thread) == (0)))
#line 688 "VectorModule.cs"
            {
#line 689 "VectorModule.cs"
#line 689 "VectorModule.cs"
                int csharp2cuda_temp_265 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_265);
#line 690 "VectorModule.cs"
#line 690 "VectorModule.cs"
                float* csharp2cuda_temp_266 = &((output)->scalar_value);
#line 690 "VectorModule.cs"
                float csharp2cuda_temp_267;
#line 690 "VectorModule.cs"
                if (((opcode) == (28)))
                {
#line 691 "VectorModule.cs"
                    int csharp2cuda_temp_268 = (first)->count;
#line 690 "VectorModule.cs"
                    csharp2cuda_temp_267 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_268);
                }
                else
                {
#line 692 "VectorModule.cs"
                    int csharp2cuda_temp_269 = (first)->count;
#line 692 "VectorModule.cs"
                    float csharp2cuda_temp_270 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_269);
#line 690 "VectorModule.cs"
                    csharp2cuda_temp_267 = mathblocks_square_root(csharp2cuda_temp_270);
                }
                (*(csharp2cuda_temp_266) = csharp2cuda_temp_267);
            }
#line 697 "VectorModule.cs"
            __syncthreads();
#line 698 "VectorModule.cs"
            {
#line 698 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 698 "VectorModule.cs"
                    bool csharp2cuda_temp_273 = (output)->valid;
#line 698 "VectorModule.cs"
                    bool csharp2cuda_temp_274;
#line 698 "VectorModule.cs"
                    if (csharp2cuda_temp_273)
                    {
#line 698 "VectorModule.cs"
                        int csharp2cuda_temp_275 = (first)->count;
#line 698 "VectorModule.cs"
                        csharp2cuda_temp_274 = ((index) < (csharp2cuda_temp_275));
                    }
                    else
                    {
#line 698 "VectorModule.cs"
                        csharp2cuda_temp_274 = false;
                    }
                    if (!(csharp2cuda_temp_274))
                        break;
#line 699 "VectorModule.cs"
                    {
#line 700 "VectorModule.cs"
#line 700 "VectorModule.cs"
                        float* csharp2cuda_temp_276 = &((result)[index]);
#line 700 "VectorModule.cs"
                        float csharp2cuda_temp_277 = (a)[index];
#line 700 "VectorModule.cs"
                        float csharp2cuda_temp_278 = (output)->scalar_value;
#line 700 "VectorModule.cs"
                        float csharp2cuda_temp_279 = __fdiv_rn(1.0f, csharp2cuda_temp_278);
                        (*(csharp2cuda_temp_276) = __fmul_rn(csharp2cuda_temp_277, csharp2cuda_temp_279));
#line 701 "VectorModule.cs"
#line 701 "VectorModule.cs"
                        float csharp2cuda_temp_280 = (a)[index];
#line 701 "VectorModule.cs"
                        bool csharp2cuda_temp_281;
#line 701 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_280)))))
                        {
#line 701 "VectorModule.cs"
                            float csharp2cuda_temp_282 = (result)[index];
#line 701 "VectorModule.cs"
                            csharp2cuda_temp_281 = (!(isfinite(csharp2cuda_temp_282)));
                        }
                        else
                        {
#line 701 "VectorModule.cs"
                            csharp2cuda_temp_281 = true;
                        }
                        if (csharp2cuda_temp_281)
                        {
#line 701 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 698 "VectorModule.cs"
                    int* csharp2cuda_temp_271 = &(index);
#line 698 "VectorModule.cs"
                    int csharp2cuda_temp_272 = *(csharp2cuda_temp_271);
                    (*(csharp2cuda_temp_271) = csharp2cuda_i32_add(csharp2cuda_temp_272, blockDim.x));
                }
            }
#line 703 "VectorModule.cs"
            break;
#line 704 "VectorModule.cs"
        case 30:
#line 705 "VectorModule.cs"
            if (((thread) == (0)))
#line 706 "VectorModule.cs"
            {
#line 707 "VectorModule.cs"
                mathblocks_set_vector_shape(output, 2);
#line 708 "VectorModule.cs"
                if ((output)->valid)
#line 709 "VectorModule.cs"
                {
#line 710 "VectorModule.cs"
#line 710 "VectorModule.cs"
                    float* csharp2cuda_temp_283 = &((result)[0]);
#line 710 "VectorModule.cs"
                    float csharp2cuda_temp_284 = (first)->scalar_value;
                    (*(csharp2cuda_temp_283) = csharp2cuda_temp_284);
#line 711 "VectorModule.cs"
#line 711 "VectorModule.cs"
                    float* csharp2cuda_temp_285 = &((result)[1]);
#line 711 "VectorModule.cs"
                    float csharp2cuda_temp_286 = (second)->scalar_value;
                    (*(csharp2cuda_temp_285) = csharp2cuda_temp_286);
                }
            }
#line 714 "VectorModule.cs"
            break;
#line 715 "VectorModule.cs"
        case 31:
        case 41:
        case 45:
#line 718 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 718 "VectorModule.cs"
#line 718 "VectorModule.cs"
                int csharp2cuda_temp_287 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_287);
            }
#line 719 "VectorModule.cs"
            __syncthreads();
#line 720 "VectorModule.cs"
            {
#line 720 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 720 "VectorModule.cs"
                    bool csharp2cuda_temp_290 = (output)->valid;
#line 720 "VectorModule.cs"
                    bool csharp2cuda_temp_291;
#line 720 "VectorModule.cs"
                    if (csharp2cuda_temp_290)
                    {
#line 720 "VectorModule.cs"
                        int csharp2cuda_temp_292 = (first)->count;
#line 720 "VectorModule.cs"
                        csharp2cuda_temp_291 = ((index) < (csharp2cuda_temp_292));
                    }
                    else
                    {
#line 720 "VectorModule.cs"
                        csharp2cuda_temp_291 = false;
                    }
                    if (!(csharp2cuda_temp_291))
                        break;
#line 721 "VectorModule.cs"
                    {
#line 722 "VectorModule.cs"
                        float csharp2cuda_temp_293;
#line 722 "VectorModule.cs"
                        if (((opcode) == (31)))
                        {
#line 722 "VectorModule.cs"
                            float csharp2cuda_temp_294 = (a)[index];
#line 722 "VectorModule.cs"
                            csharp2cuda_temp_293 = mathblocks_maximum(csharp2cuda_temp_294, 0.0f);
                        }
                        else
                        {
#line 723 "VectorModule.cs"
                            float csharp2cuda_temp_295;
#line 723 "VectorModule.cs"
                            if (((opcode) == (41)))
                            {
#line 723 "VectorModule.cs"
                                float csharp2cuda_temp_296 = (a)[index];
#line 723 "VectorModule.cs"
                                float csharp2cuda_temp_297 = (a)[index];
#line 723 "VectorModule.cs"
                                csharp2cuda_temp_295 = ((float)(csharp2cuda_i32_sub(((((csharp2cuda_temp_296) > (0.0f))) ? 1 : 0), ((((csharp2cuda_temp_297) < (0.0f))) ? 1 : 0))));
                            }
                            else
                            {
#line 724 "VectorModule.cs"
                                float csharp2cuda_temp_298 = (a)[index];
#line 724 "VectorModule.cs"
                                float csharp2cuda_temp_299 = (a)[index];
#line 723 "VectorModule.cs"
                                csharp2cuda_temp_295 = __fmul_rn(csharp2cuda_temp_298, csharp2cuda_temp_299);
                            }
#line 722 "VectorModule.cs"
                            csharp2cuda_temp_293 = csharp2cuda_temp_295;
                        }
#line 722 "VectorModule.cs"
                        float value = csharp2cuda_temp_293;
#line 725 "VectorModule.cs"
#line 725 "VectorModule.cs"
                        float* csharp2cuda_temp_300 = &((result)[index]);
                        (*(csharp2cuda_temp_300) = value);
#line 726 "VectorModule.cs"
#line 726 "VectorModule.cs"
                        float csharp2cuda_temp_301 = (a)[index];
#line 726 "VectorModule.cs"
                        bool csharp2cuda_temp_302;
#line 726 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_301)))))
                        {
#line 726 "VectorModule.cs"
                            csharp2cuda_temp_302 = (!(isfinite(value)));
                        }
                        else
                        {
#line 726 "VectorModule.cs"
                            csharp2cuda_temp_302 = true;
                        }
                        if (csharp2cuda_temp_302)
                        {
#line 726 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 720 "VectorModule.cs"
                    int* csharp2cuda_temp_288 = &(index);
#line 720 "VectorModule.cs"
                    int csharp2cuda_temp_289 = *(csharp2cuda_temp_288);
                    (*(csharp2cuda_temp_288) = csharp2cuda_i32_add(csharp2cuda_temp_289, blockDim.x));
                }
            }
#line 728 "VectorModule.cs"
            break;
#line 729 "VectorModule.cs"
        case 32:
#line 730 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 730 "VectorModule.cs"
#line 730 "VectorModule.cs"
                int csharp2cuda_temp_303 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_303);
            }
#line 731 "VectorModule.cs"
            __syncthreads();
#line 732 "VectorModule.cs"
            {
#line 732 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 732 "VectorModule.cs"
                    bool csharp2cuda_temp_306 = (output)->valid;
#line 732 "VectorModule.cs"
                    bool csharp2cuda_temp_307;
#line 732 "VectorModule.cs"
                    if (csharp2cuda_temp_306)
                    {
#line 732 "VectorModule.cs"
                        int csharp2cuda_temp_308 = (first)->count;
#line 732 "VectorModule.cs"
                        csharp2cuda_temp_307 = ((index) < (csharp2cuda_temp_308));
                    }
                    else
                    {
#line 732 "VectorModule.cs"
                        csharp2cuda_temp_307 = false;
                    }
                    if (!(csharp2cuda_temp_307))
                        break;
#line 733 "VectorModule.cs"
                    {
#line 734 "VectorModule.cs"
#line 734 "VectorModule.cs"
                        float* csharp2cuda_temp_309 = &((result)[index]);
#line 734 "VectorModule.cs"
                        float csharp2cuda_temp_310 = (a)[index];
#line 734 "VectorModule.cs"
                        float csharp2cuda_temp_311 = (second)->scalar_value;
                        (*(csharp2cuda_temp_309) = mathblocks_power(csharp2cuda_temp_310, csharp2cuda_temp_311));
#line 735 "VectorModule.cs"
#line 735 "VectorModule.cs"
                        float csharp2cuda_temp_312 = (a)[index];
#line 735 "VectorModule.cs"
                        bool csharp2cuda_temp_313;
#line 735 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_312)))))
                        {
#line 735 "VectorModule.cs"
                            float csharp2cuda_temp_314 = (result)[index];
#line 735 "VectorModule.cs"
                            csharp2cuda_temp_313 = (!(isfinite(csharp2cuda_temp_314)));
                        }
                        else
                        {
#line 735 "VectorModule.cs"
                            csharp2cuda_temp_313 = true;
                        }
                        if (csharp2cuda_temp_313)
                        {
#line 735 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 732 "VectorModule.cs"
                    int* csharp2cuda_temp_304 = &(index);
#line 732 "VectorModule.cs"
                    int csharp2cuda_temp_305 = *(csharp2cuda_temp_304);
                    (*(csharp2cuda_temp_304) = csharp2cuda_i32_add(csharp2cuda_temp_305, blockDim.x));
                }
            }
#line 737 "VectorModule.cs"
            break;
#line 738 "VectorModule.cs"
        case 33:
#line 739 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 739 "VectorModule.cs"
#line 739 "VectorModule.cs"
                int csharp2cuda_temp_315 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_315, 1));
            }
#line 740 "VectorModule.cs"
            __syncthreads();
#line 741 "VectorModule.cs"
#line 741 "VectorModule.cs"
            bool csharp2cuda_temp_316;
#line 741 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 741 "VectorModule.cs"
                csharp2cuda_temp_316 = (output)->valid;
            }
            else
            {
#line 741 "VectorModule.cs"
                csharp2cuda_temp_316 = false;
            }
            if (csharp2cuda_temp_316)
#line 742 "VectorModule.cs"
            {
#line 743 "VectorModule.cs"
#line 743 "VectorModule.cs"
                float* csharp2cuda_temp_317 = &((result)[0]);
#line 743 "VectorModule.cs"
                float csharp2cuda_temp_318 = (second)->scalar_value;
                (*(csharp2cuda_temp_317) = csharp2cuda_temp_318);
#line 744 "VectorModule.cs"
#line 744 "VectorModule.cs"
                float csharp2cuda_temp_319 = (second)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_319))))
                {
#line 744 "VectorModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 746 "VectorModule.cs"
            {
#line 746 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 746 "VectorModule.cs"
                    bool csharp2cuda_temp_322 = (output)->valid;
#line 746 "VectorModule.cs"
                    bool csharp2cuda_temp_323;
#line 746 "VectorModule.cs"
                    if (csharp2cuda_temp_322)
                    {
#line 746 "VectorModule.cs"
                        int csharp2cuda_temp_324 = (first)->count;
#line 746 "VectorModule.cs"
                        csharp2cuda_temp_323 = ((index) < (csharp2cuda_temp_324));
                    }
                    else
                    {
#line 746 "VectorModule.cs"
                        csharp2cuda_temp_323 = false;
                    }
                    if (!(csharp2cuda_temp_323))
                        break;
#line 747 "VectorModule.cs"
                    {
#line 748 "VectorModule.cs"
#line 748 "VectorModule.cs"
                        float* csharp2cuda_temp_325 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 748 "VectorModule.cs"
                        float csharp2cuda_temp_326 = (a)[index];
                        (*(csharp2cuda_temp_325) = csharp2cuda_temp_326);
#line 749 "VectorModule.cs"
#line 749 "VectorModule.cs"
                        float csharp2cuda_temp_327 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_327))))
                        {
#line 749 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 746 "VectorModule.cs"
                    int* csharp2cuda_temp_320 = &(index);
#line 746 "VectorModule.cs"
                    int csharp2cuda_temp_321 = *(csharp2cuda_temp_320);
                    (*(csharp2cuda_temp_320) = csharp2cuda_i32_add(csharp2cuda_temp_321, blockDim.x));
                }
            }
#line 751 "VectorModule.cs"
            break;
#line 752 "VectorModule.cs"
        case 34:
#line 753 "VectorModule.cs"
            if (((thread) == (0)))
#line 754 "VectorModule.cs"
            {
#line 755 "VectorModule.cs"
                float product = 1.0f;
#line 756 "VectorModule.cs"
                {
#line 756 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 756 "VectorModule.cs"
                        int csharp2cuda_temp_329 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_329))))
                            break;
#line 756 "VectorModule.cs"
#line 756 "VectorModule.cs"
                        float* csharp2cuda_temp_330 = &(product);
#line 756 "VectorModule.cs"
                        float csharp2cuda_temp_331 = *(csharp2cuda_temp_330);
#line 756 "VectorModule.cs"
                        float csharp2cuda_temp_332 = (a)[index];
                        (*(csharp2cuda_temp_330) = __fmul_rn(csharp2cuda_temp_331, csharp2cuda_temp_332));
#line 756 "VectorModule.cs"
                        int* csharp2cuda_temp_328 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_328));
                    }
                }
#line 757 "VectorModule.cs"
#line 757 "VectorModule.cs"
                float* csharp2cuda_temp_333 = &((output)->scalar_value);
                (*(csharp2cuda_temp_333) = product);
#line 758 "VectorModule.cs"
                if ((!(isfinite(product))))
                {
#line 758 "VectorModule.cs"
#line 758 "VectorModule.cs"
                    int* csharp2cuda_temp_334 = &((output)->valid);
                    (*(csharp2cuda_temp_334) = 0);
                }
            }
#line 760 "VectorModule.cs"
            break;
#line 761 "VectorModule.cs"
        case 36:
#line 762 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 762 "VectorModule.cs"
#line 762 "VectorModule.cs"
                int csharp2cuda_temp_335 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_335);
            }
#line 763 "VectorModule.cs"
            __syncthreads();
#line 764 "VectorModule.cs"
            {
#line 764 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 764 "VectorModule.cs"
                    bool csharp2cuda_temp_338 = (output)->valid;
#line 764 "VectorModule.cs"
                    bool csharp2cuda_temp_339;
#line 764 "VectorModule.cs"
                    if (csharp2cuda_temp_338)
                    {
#line 764 "VectorModule.cs"
                        int csharp2cuda_temp_340 = (first)->count;
#line 764 "VectorModule.cs"
                        csharp2cuda_temp_339 = ((index) < (csharp2cuda_temp_340));
                    }
                    else
                    {
#line 764 "VectorModule.cs"
                        csharp2cuda_temp_339 = false;
                    }
                    if (!(csharp2cuda_temp_339))
                        break;
#line 765 "VectorModule.cs"
                    {
#line 768 "VectorModule.cs"
#line 768 "VectorModule.cs"
                        float* csharp2cuda_temp_341 = &((result)[index]);
#line 768 "VectorModule.cs"
                        int csharp2cuda_temp_342 = (first)->count;
#line 768 "VectorModule.cs"
                        float csharp2cuda_temp_343 = mathblocks_vector_rank_at(a, csharp2cuda_temp_342, index);
                        (*(csharp2cuda_temp_341) = csharp2cuda_temp_343);
#line 769 "VectorModule.cs"
#line 769 "VectorModule.cs"
                        float csharp2cuda_temp_344 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_344))))
                        {
#line 769 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 764 "VectorModule.cs"
                    int* csharp2cuda_temp_336 = &(index);
#line 764 "VectorModule.cs"
                    int csharp2cuda_temp_337 = *(csharp2cuda_temp_336);
                    (*(csharp2cuda_temp_336) = csharp2cuda_i32_add(csharp2cuda_temp_337, blockDim.x));
                }
            }
#line 771 "VectorModule.cs"
            break;
#line 772 "VectorModule.cs"
        case 37:
#line 773 "VectorModule.cs"
            if (((thread) == (0)))
#line 774 "VectorModule.cs"
            {
#line 775 "VectorModule.cs"
                int count = 0;
#line 776 "VectorModule.cs"
#line 776 "VectorModule.cs"
                float csharp2cuda_temp_345 = (second)->scalar_value;
#line 776 "VectorModule.cs"
                int* csharp2cuda_temp_346 = &(count);
#line 776 "VectorModule.cs"
                bool csharp2cuda_temp_347 = mathblocks_nonnegative_integer(csharp2cuda_temp_345, csharp2cuda_temp_346);
#line 776 "VectorModule.cs"
                bool csharp2cuda_temp_348;
#line 776 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_347))))
                {
#line 776 "VectorModule.cs"
                    csharp2cuda_temp_348 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 776 "VectorModule.cs"
                    csharp2cuda_temp_348 = true;
                }
                if (csharp2cuda_temp_348)
                {
#line 777 "VectorModule.cs"
#line 777 "VectorModule.cs"
                    int* csharp2cuda_temp_349 = &((output)->valid);
                    (*(csharp2cuda_temp_349) = 0);
                }
                else
                {
#line 779 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 781 "VectorModule.cs"
            __syncthreads();
#line 782 "VectorModule.cs"
            {
#line 782 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 782 "VectorModule.cs"
                    bool csharp2cuda_temp_352 = (output)->valid;
#line 782 "VectorModule.cs"
                    bool csharp2cuda_temp_353;
#line 782 "VectorModule.cs"
                    if (csharp2cuda_temp_352)
                    {
#line 782 "VectorModule.cs"
                        int csharp2cuda_temp_354 = (output)->count;
#line 782 "VectorModule.cs"
                        csharp2cuda_temp_353 = ((index) < (csharp2cuda_temp_354));
                    }
                    else
                    {
#line 782 "VectorModule.cs"
                        csharp2cuda_temp_353 = false;
                    }
                    if (!(csharp2cuda_temp_353))
                        break;
#line 783 "VectorModule.cs"
#line 783 "VectorModule.cs"
                    float* csharp2cuda_temp_355 = &((result)[index]);
#line 783 "VectorModule.cs"
                    float csharp2cuda_temp_356 = (first)->scalar_value;
                    (*(csharp2cuda_temp_355) = csharp2cuda_temp_356);
#line 782 "VectorModule.cs"
                    int* csharp2cuda_temp_350 = &(index);
#line 782 "VectorModule.cs"
                    int csharp2cuda_temp_351 = *(csharp2cuda_temp_350);
                    (*(csharp2cuda_temp_350) = csharp2cuda_i32_add(csharp2cuda_temp_351, blockDim.x));
                }
            }
#line 784 "VectorModule.cs"
            break;
#line 785 "VectorModule.cs"
        case 38:
#line 786 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 786 "VectorModule.cs"
#line 786 "VectorModule.cs"
                int csharp2cuda_temp_357 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_357);
            }
#line 787 "VectorModule.cs"
            __syncthreads();
#line 788 "VectorModule.cs"
            {
#line 788 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 788 "VectorModule.cs"
                    bool csharp2cuda_temp_360 = (output)->valid;
#line 788 "VectorModule.cs"
                    bool csharp2cuda_temp_361;
#line 788 "VectorModule.cs"
                    if (csharp2cuda_temp_360)
                    {
#line 788 "VectorModule.cs"
                        int csharp2cuda_temp_362 = (first)->count;
#line 788 "VectorModule.cs"
                        csharp2cuda_temp_361 = ((index) < (csharp2cuda_temp_362));
                    }
                    else
                    {
#line 788 "VectorModule.cs"
                        csharp2cuda_temp_361 = false;
                    }
                    if (!(csharp2cuda_temp_361))
                        break;
#line 789 "VectorModule.cs"
                    {
#line 790 "VectorModule.cs"
#line 790 "VectorModule.cs"
                        float* csharp2cuda_temp_363 = &((result)[index]);
#line 790 "VectorModule.cs"
                        int csharp2cuda_temp_364 = (first)->count;
#line 790 "VectorModule.cs"
                        float csharp2cuda_temp_365 = (a)[csharp2cuda_i32_sub(csharp2cuda_i32_sub(csharp2cuda_temp_364, index), 1)];
                        (*(csharp2cuda_temp_363) = csharp2cuda_temp_365);
#line 791 "VectorModule.cs"
#line 791 "VectorModule.cs"
                        float csharp2cuda_temp_366 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_366))))
                        {
#line 791 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 788 "VectorModule.cs"
                    int* csharp2cuda_temp_358 = &(index);
#line 788 "VectorModule.cs"
                    int csharp2cuda_temp_359 = *(csharp2cuda_temp_358);
                    (*(csharp2cuda_temp_358) = csharp2cuda_i32_add(csharp2cuda_temp_359, blockDim.x));
                }
            }
#line 793 "VectorModule.cs"
            break;
#line 794 "VectorModule.cs"
        case 39:
#line 795 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 795 "VectorModule.cs"
#line 795 "VectorModule.cs"
                int csharp2cuda_temp_367 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_367);
            }
#line 796 "VectorModule.cs"
            __syncthreads();
#line 797 "VectorModule.cs"
            {
#line 797 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 797 "VectorModule.cs"
                    bool csharp2cuda_temp_370 = (output)->valid;
#line 797 "VectorModule.cs"
                    bool csharp2cuda_temp_371;
#line 797 "VectorModule.cs"
                    if (csharp2cuda_temp_370)
                    {
#line 797 "VectorModule.cs"
                        int csharp2cuda_temp_372 = (first)->count;
#line 797 "VectorModule.cs"
                        csharp2cuda_temp_371 = ((index) < (csharp2cuda_temp_372));
                    }
                    else
                    {
#line 797 "VectorModule.cs"
                        csharp2cuda_temp_371 = false;
                    }
                    if (!(csharp2cuda_temp_371))
                        break;
#line 798 "VectorModule.cs"
                    {
#line 799 "VectorModule.cs"
#line 799 "VectorModule.cs"
                        float* csharp2cuda_temp_373 = &((result)[index]);
#line 799 "VectorModule.cs"
                        float csharp2cuda_temp_374 = (a)[index];
#line 799 "VectorModule.cs"
                        float csharp2cuda_temp_375 = (second)->scalar_value;
                        (*(csharp2cuda_temp_373) = __fmul_rn(csharp2cuda_temp_374, csharp2cuda_temp_375));
#line 800 "VectorModule.cs"
#line 800 "VectorModule.cs"
                        float csharp2cuda_temp_376 = (a)[index];
#line 800 "VectorModule.cs"
                        bool csharp2cuda_temp_377;
#line 800 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_376)))))
                        {
#line 800 "VectorModule.cs"
                            float csharp2cuda_temp_378 = (result)[index];
#line 800 "VectorModule.cs"
                            csharp2cuda_temp_377 = (!(isfinite(csharp2cuda_temp_378)));
                        }
                        else
                        {
#line 800 "VectorModule.cs"
                            csharp2cuda_temp_377 = true;
                        }
                        if (csharp2cuda_temp_377)
                        {
#line 800 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 797 "VectorModule.cs"
                    int* csharp2cuda_temp_368 = &(index);
#line 797 "VectorModule.cs"
                    int csharp2cuda_temp_369 = *(csharp2cuda_temp_368);
                    (*(csharp2cuda_temp_368) = csharp2cuda_i32_add(csharp2cuda_temp_369, blockDim.x));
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
                int csharp2cuda_temp_379 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_379);
#line 807 "VectorModule.cs"
#line 807 "VectorModule.cs"
                int csharp2cuda_temp_380 = (first)->count;
#line 807 "VectorModule.cs"
                int csharp2cuda_temp_381 = (second)->count;
#line 807 "VectorModule.cs"
                bool csharp2cuda_temp_382;
#line 807 "VectorModule.cs"
                if (!(((csharp2cuda_temp_380) != (csharp2cuda_temp_381))))
                {
#line 807 "VectorModule.cs"
                    int csharp2cuda_temp_383 = (first)->count;
#line 807 "VectorModule.cs"
                    int csharp2cuda_temp_384 = (third)->count;
#line 807 "VectorModule.cs"
                    csharp2cuda_temp_382 = ((csharp2cuda_temp_383) != (csharp2cuda_temp_384));
                }
                else
                {
#line 807 "VectorModule.cs"
                    csharp2cuda_temp_382 = true;
                }
                if (csharp2cuda_temp_382)
                {
#line 807 "VectorModule.cs"
#line 807 "VectorModule.cs"
                    int* csharp2cuda_temp_385 = &((output)->valid);
                    (*(csharp2cuda_temp_385) = 0);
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
                    bool csharp2cuda_temp_388 = (output)->valid;
#line 810 "VectorModule.cs"
                    bool csharp2cuda_temp_389;
#line 810 "VectorModule.cs"
                    if (csharp2cuda_temp_388)
                    {
#line 810 "VectorModule.cs"
                        int csharp2cuda_temp_390 = (first)->count;
#line 810 "VectorModule.cs"
                        csharp2cuda_temp_389 = ((index) < (csharp2cuda_temp_390));
                    }
                    else
                    {
#line 810 "VectorModule.cs"
                        csharp2cuda_temp_389 = false;
                    }
                    if (!(csharp2cuda_temp_389))
                        break;
#line 811 "VectorModule.cs"
                    {
#line 813 "VectorModule.cs"
#line 813 "VectorModule.cs"
                        float csharp2cuda_temp_391 = (b)[index];
#line 813 "VectorModule.cs"
                        bool csharp2cuda_temp_392;
#line 813 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_391)))))
                        {
#line 813 "VectorModule.cs"
                            float csharp2cuda_temp_393 = (c)[index];
#line 813 "VectorModule.cs"
                            csharp2cuda_temp_392 = (!(isfinite(csharp2cuda_temp_393)));
                        }
                        else
                        {
#line 813 "VectorModule.cs"
                            csharp2cuda_temp_392 = true;
                        }
                        if (csharp2cuda_temp_392)
                        {
#line 813 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 814 "VectorModule.cs"
#line 814 "VectorModule.cs"
                        float* csharp2cuda_temp_394 = &((result)[index]);
#line 814 "VectorModule.cs"
                        bool csharp2cuda_temp_395 = (boolean_a)[index];
#line 814 "VectorModule.cs"
                        float csharp2cuda_temp_396;
#line 814 "VectorModule.cs"
                        if (csharp2cuda_temp_395)
                        {
#line 814 "VectorModule.cs"
                            csharp2cuda_temp_396 = (b)[index];
                        }
                        else
                        {
#line 814 "VectorModule.cs"
                            csharp2cuda_temp_396 = (c)[index];
                        }
                        (*(csharp2cuda_temp_394) = csharp2cuda_temp_396);
                    }
#line 810 "VectorModule.cs"
                    int* csharp2cuda_temp_386 = &(index);
#line 810 "VectorModule.cs"
                    int csharp2cuda_temp_387 = *(csharp2cuda_temp_386);
                    (*(csharp2cuda_temp_386) = csharp2cuda_i32_add(csharp2cuda_temp_387, blockDim.x));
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
                float csharp2cuda_temp_397 = (second)->scalar_value;
#line 822 "VectorModule.cs"
                int* csharp2cuda_temp_398 = &(start);
#line 822 "VectorModule.cs"
                bool csharp2cuda_temp_399 = mathblocks_nonnegative_integer(csharp2cuda_temp_397, csharp2cuda_temp_398);
#line 822 "VectorModule.cs"
                bool csharp2cuda_temp_400;
#line 822 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_399))))
                {
#line 823 "VectorModule.cs"
                    float csharp2cuda_temp_401 = (third)->scalar_value;
#line 823 "VectorModule.cs"
                    int* csharp2cuda_temp_402 = &(length);
#line 823 "VectorModule.cs"
                    bool csharp2cuda_temp_403 = mathblocks_nonnegative_integer(csharp2cuda_temp_401, csharp2cuda_temp_402);
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_400 = (!(csharp2cuda_temp_403));
                }
                else
                {
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_400 = true;
                }
#line 822 "VectorModule.cs"
                bool csharp2cuda_temp_404;
#line 822 "VectorModule.cs"
                if (!(csharp2cuda_temp_400))
                {
#line 824 "VectorModule.cs"
                    int csharp2cuda_temp_405 = (first)->count;
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_404 = ((start) > (csharp2cuda_temp_405));
                }
                else
                {
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_404 = true;
                }
#line 822 "VectorModule.cs"
                bool csharp2cuda_temp_406;
#line 822 "VectorModule.cs"
                if (!(csharp2cuda_temp_404))
                {
#line 824 "VectorModule.cs"
                    int csharp2cuda_temp_407 = (first)->count;
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_406 = ((length) > (csharp2cuda_i32_sub(csharp2cuda_temp_407, start)));
                }
                else
                {
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_406 = true;
                }
                if (csharp2cuda_temp_406)
                {
#line 825 "VectorModule.cs"
#line 825 "VectorModule.cs"
                    int* csharp2cuda_temp_408 = &((output)->valid);
                    (*(csharp2cuda_temp_408) = 0);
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
                float csharp2cuda_temp_409 = (second)->scalar_value;
#line 832 "VectorModule.cs"
                int start = csharp2cuda_f64_to_i32(csharp2cuda_temp_409);
#line 833 "VectorModule.cs"
                {
#line 833 "VectorModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 833 "VectorModule.cs"
                        int csharp2cuda_temp_412 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_412))))
                            break;
#line 834 "VectorModule.cs"
                        {
#line 835 "VectorModule.cs"
#line 835 "VectorModule.cs"
                            float* csharp2cuda_temp_413 = &((result)[index]);
#line 835 "VectorModule.cs"
                            float csharp2cuda_temp_414 = (a)[csharp2cuda_i32_add(start, index)];
                            (*(csharp2cuda_temp_413) = csharp2cuda_temp_414);
#line 836 "VectorModule.cs"
#line 836 "VectorModule.cs"
                            float csharp2cuda_temp_415 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_415))))
                            {
#line 836 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 833 "VectorModule.cs"
                        int* csharp2cuda_temp_410 = &(index);
#line 833 "VectorModule.cs"
                        int csharp2cuda_temp_411 = *(csharp2cuda_temp_410);
                        (*(csharp2cuda_temp_410) = csharp2cuda_i32_add(csharp2cuda_temp_411, blockDim.x));
                    }
                }
            }
#line 841 "VectorModule.cs"
            {
#line 841 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 841 "VectorModule.cs"
                    bool csharp2cuda_temp_418 = (output)->valid;
#line 841 "VectorModule.cs"
                    bool csharp2cuda_temp_419;
#line 841 "VectorModule.cs"
                    if (csharp2cuda_temp_418)
                    {
#line 841 "VectorModule.cs"
                        int csharp2cuda_temp_420 = (first)->count;
#line 841 "VectorModule.cs"
                        csharp2cuda_temp_419 = ((index) < (csharp2cuda_temp_420));
                    }
                    else
                    {
#line 841 "VectorModule.cs"
                        csharp2cuda_temp_419 = false;
                    }
                    if (!(csharp2cuda_temp_419))
                        break;
#line 842 "VectorModule.cs"
#line 842 "VectorModule.cs"
                    float csharp2cuda_temp_421 = (a)[index];
                    if ((!(isfinite(csharp2cuda_temp_421))))
                    {
#line 842 "VectorModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
#line 841 "VectorModule.cs"
                    int* csharp2cuda_temp_416 = &(index);
#line 841 "VectorModule.cs"
                    int csharp2cuda_temp_417 = *(csharp2cuda_temp_416);
                    (*(csharp2cuda_temp_416) = csharp2cuda_i32_add(csharp2cuda_temp_417, blockDim.x));
                }
            }
#line 843 "VectorModule.cs"
            break;
#line 844 "VectorModule.cs"
        case 43:
#line 845 "VectorModule.cs"
            if (((thread) == (0)))
#line 846 "VectorModule.cs"
            {
#line 847 "VectorModule.cs"
#line 847 "VectorModule.cs"
                int csharp2cuda_temp_422 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_422);
#line 848 "VectorModule.cs"
                if ((output)->valid)
                {
#line 848 "VectorModule.cs"
                    mathblocks_copy_and_sort(first, output);
                }
            }
#line 850 "VectorModule.cs"
            break;
#line 851 "VectorModule.cs"
        case 46:
#line 852 "VectorModule.cs"
            if (((thread) == (0)))
#line 853 "VectorModule.cs"
            {
#line 854 "VectorModule.cs"
#line 854 "VectorModule.cs"
                int csharp2cuda_temp_423 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_423);
#line 855 "VectorModule.cs"
#line 855 "VectorModule.cs"
                bool csharp2cuda_temp_424 = (output)->valid;
#line 855 "VectorModule.cs"
                bool csharp2cuda_temp_425;
#line 855 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_424))))
                {
#line 855 "VectorModule.cs"
                    int csharp2cuda_temp_426 = (first)->count;
#line 855 "VectorModule.cs"
                    csharp2cuda_temp_425 = ((csharp2cuda_temp_426) <= (0));
                }
                else
                {
#line 855 "VectorModule.cs"
                    csharp2cuda_temp_425 = true;
                }
                if (csharp2cuda_temp_425)
#line 856 "VectorModule.cs"
                {
#line 857 "VectorModule.cs"
#line 857 "VectorModule.cs"
                    int* csharp2cuda_temp_427 = &((output)->valid);
                    (*(csharp2cuda_temp_427) = 0);
#line 858 "VectorModule.cs"
                    break;
                }
#line 860 "VectorModule.cs"
                float mean = 0.0f;
#line 861 "VectorModule.cs"
                float deviation = 0.0f;
#line 862 "VectorModule.cs"
#line 862 "VectorModule.cs"
                int csharp2cuda_temp_428 = (first)->count;
#line 862 "VectorModule.cs"
                float* csharp2cuda_temp_429 = &(mean);
#line 862 "VectorModule.cs"
                float* csharp2cuda_temp_430 = &(deviation);
                mathblocks_vector_standardize_moments(a, csharp2cuda_temp_428, csharp2cuda_temp_429, csharp2cuda_temp_430);
#line 863 "VectorModule.cs"
                {
#line 863 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 863 "VectorModule.cs"
                        int csharp2cuda_temp_432 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_432))))
                            break;
#line 864 "VectorModule.cs"
                        {
#line 865 "VectorModule.cs"
#line 865 "VectorModule.cs"
                            float* csharp2cuda_temp_433 = &((result)[index]);
#line 865 "VectorModule.cs"
                            float csharp2cuda_temp_434 = (a)[index];
#line 865 "VectorModule.cs"
                            float csharp2cuda_temp_435 = __fdiv_rn(__fsub_rn(csharp2cuda_temp_434, mean), deviation);
                            (*(csharp2cuda_temp_433) = csharp2cuda_temp_435);
#line 866 "VectorModule.cs"
#line 866 "VectorModule.cs"
                            float csharp2cuda_temp_436 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_436))))
                            {
#line 866 "VectorModule.cs"
#line 866 "VectorModule.cs"
                                int* csharp2cuda_temp_437 = &((output)->valid);
                                (*(csharp2cuda_temp_437) = 0);
                            }
                        }
#line 863 "VectorModule.cs"
                        int* csharp2cuda_temp_431 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_431));
                    }
                }
            }
#line 869 "VectorModule.cs"
            break;
#line 870 "VectorModule.cs"
        case 49:
#line 871 "VectorModule.cs"
            if (((thread) == (0)))
#line 872 "VectorModule.cs"
            {
#line 873 "VectorModule.cs"
                int count = 0;
#line 874 "VectorModule.cs"
                {
#line 874 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 874 "VectorModule.cs"
                        int csharp2cuda_temp_439 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_439))))
                            break;
#line 875 "VectorModule.cs"
                        {
#line 876 "VectorModule.cs"
                            bool found = false;
#line 877 "VectorModule.cs"
                            {
#line 877 "VectorModule.cs"
                                int prior = 0;
                                while (true)
                                {
                                    if (!(((prior) < (count))))
                                        break;
#line 878 "VectorModule.cs"
#line 878 "VectorModule.cs"
                                    float csharp2cuda_temp_441 = (result)[prior];
#line 878 "VectorModule.cs"
                                    float csharp2cuda_temp_442 = (a)[index];
                                    if (((csharp2cuda_temp_441) == (csharp2cuda_temp_442)))
#line 878 "VectorModule.cs"
                                    {
#line 878 "VectorModule.cs"
#line 878 "VectorModule.cs"
                                        bool* csharp2cuda_temp_443 = &(found);
                                        (*(csharp2cuda_temp_443) = true);
#line 878 "VectorModule.cs"
                                        break;
                                    }
#line 877 "VectorModule.cs"
                                    int* csharp2cuda_temp_440 = &(prior);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_440));
                                }
                            }
#line 879 "VectorModule.cs"
                            if ((!(found)))
                            {
#line 879 "VectorModule.cs"
#line 879 "VectorModule.cs"
                                int* csharp2cuda_temp_444 = &(count);
#line 879 "VectorModule.cs"
                                int csharp2cuda_temp_445 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_444));
#line 879 "VectorModule.cs"
                                float* csharp2cuda_temp_446 = &((result)[csharp2cuda_temp_445]);
#line 879 "VectorModule.cs"
                                float csharp2cuda_temp_447 = (a)[index];
                                (*(csharp2cuda_temp_446) = csharp2cuda_temp_447);
                            }
                        }
#line 874 "VectorModule.cs"
                        int* csharp2cuda_temp_438 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_438));
                    }
                }
#line 881 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 883 "VectorModule.cs"
            break;
#line 884 "VectorModule.cs"
        case 50:
        case 52:
        case 55:
#line 887 "VectorModule.cs"
            {
#line 888 "VectorModule.cs"
                if (((thread) == (0)))
#line 889 "VectorModule.cs"
                {
#line 890 "VectorModule.cs"
#line 890 "VectorModule.cs"
                    int* csharp2cuda_temp_448 = &((output)->boolean_value);
#line 890 "VectorModule.cs"
                    int csharp2cuda_temp_449;
#line 890 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 890 "VectorModule.cs"
                        csharp2cuda_temp_449 = 1;
                    }
                    else
                    {
#line 890 "VectorModule.cs"
                        csharp2cuda_temp_449 = 0;
                    }
                    (*(csharp2cuda_temp_448) = csharp2cuda_temp_449);
#line 891 "VectorModule.cs"
#line 891 "VectorModule.cs"
                    float* csharp2cuda_temp_450 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_450) = 0.0f);
                }
#line 893 "VectorModule.cs"
                __syncthreads();
#line 894 "VectorModule.cs"
                int local_count = 0;
#line 895 "VectorModule.cs"
                bool local_all = true;
#line 896 "VectorModule.cs"
                bool local_any = false;
#line 897 "VectorModule.cs"
                {
#line 897 "VectorModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 897 "VectorModule.cs"
                        int csharp2cuda_temp_453 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_453))))
                            break;
#line 898 "VectorModule.cs"
                        {
#line 899 "VectorModule.cs"
                            int csharp2cuda_temp_454 = (boolean_a)[index];
#line 899 "VectorModule.cs"
                            bool value = ((csharp2cuda_temp_454) != (0));
#line 900 "VectorModule.cs"
                            if (value)
                            {
#line 900 "VectorModule.cs"
#line 900 "VectorModule.cs"
                                int* csharp2cuda_temp_455 = &(local_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_455));
                            }
#line 901 "VectorModule.cs"
#line 901 "VectorModule.cs"
                            bool* csharp2cuda_temp_456 = &(local_all);
#line 901 "VectorModule.cs"
                            bool csharp2cuda_temp_457;
#line 901 "VectorModule.cs"
                            if (local_all)
                            {
#line 901 "VectorModule.cs"
                                csharp2cuda_temp_457 = value;
                            }
                            else
                            {
#line 901 "VectorModule.cs"
                                csharp2cuda_temp_457 = false;
                            }
                            (*(csharp2cuda_temp_456) = csharp2cuda_temp_457);
#line 902 "VectorModule.cs"
#line 902 "VectorModule.cs"
                            bool* csharp2cuda_temp_458 = &(local_any);
#line 902 "VectorModule.cs"
                            bool csharp2cuda_temp_459;
#line 902 "VectorModule.cs"
                            if (!(local_any))
                            {
#line 902 "VectorModule.cs"
                                csharp2cuda_temp_459 = value;
                            }
                            else
                            {
#line 902 "VectorModule.cs"
                                csharp2cuda_temp_459 = true;
                            }
                            (*(csharp2cuda_temp_458) = csharp2cuda_temp_459);
                        }
#line 897 "VectorModule.cs"
                        int* csharp2cuda_temp_451 = &(index);
#line 897 "VectorModule.cs"
                        int csharp2cuda_temp_452 = *(csharp2cuda_temp_451);
                        (*(csharp2cuda_temp_451) = csharp2cuda_i32_add(csharp2cuda_temp_452, blockDim.x));
                    }
                }
#line 904 "VectorModule.cs"
#line 904 "VectorModule.cs"
                bool csharp2cuda_temp_460;
#line 904 "VectorModule.cs"
                if (((opcode) == (55)))
                {
#line 904 "VectorModule.cs"
                    csharp2cuda_temp_460 = ((local_count) != (0));
                }
                else
                {
#line 904 "VectorModule.cs"
                    csharp2cuda_temp_460 = false;
                }
                if (csharp2cuda_temp_460)
                {
#line 905 "VectorModule.cs"
                    atomicAdd(&((output)->boolean_value), local_count);
                }
                else
                {
#line 906 "VectorModule.cs"
#line 906 "VectorModule.cs"
                    bool csharp2cuda_temp_461;
#line 906 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 906 "VectorModule.cs"
                        csharp2cuda_temp_461 = (!(local_all));
                    }
                    else
                    {
#line 906 "VectorModule.cs"
                        csharp2cuda_temp_461 = false;
                    }
                    if (csharp2cuda_temp_461)
                    {
#line 907 "VectorModule.cs"
                        atomicExch(&((output)->boolean_value), 0);
                    }
                    else
                    {
#line 908 "VectorModule.cs"
#line 908 "VectorModule.cs"
                        bool csharp2cuda_temp_462;
#line 908 "VectorModule.cs"
                        if (((opcode) == (52)))
                        {
#line 908 "VectorModule.cs"
                            csharp2cuda_temp_462 = local_any;
                        }
                        else
                        {
#line 908 "VectorModule.cs"
                            csharp2cuda_temp_462 = false;
                        }
                        if (csharp2cuda_temp_462)
                        {
#line 909 "VectorModule.cs"
                            atomicExch(&((output)->boolean_value), 1);
                        }
                    }
                }
#line 910 "VectorModule.cs"
                __syncthreads();
#line 911 "VectorModule.cs"
#line 911 "VectorModule.cs"
                bool csharp2cuda_temp_463;
#line 911 "VectorModule.cs"
                if (((thread) == (0)))
                {
#line 911 "VectorModule.cs"
                    csharp2cuda_temp_463 = ((opcode) == (55));
                }
                else
                {
#line 911 "VectorModule.cs"
                    csharp2cuda_temp_463 = false;
                }
                if (csharp2cuda_temp_463)
#line 912 "VectorModule.cs"
                {
#line 913 "VectorModule.cs"
#line 913 "VectorModule.cs"
                    float* csharp2cuda_temp_464 = &((output)->scalar_value);
#line 913 "VectorModule.cs"
                    int csharp2cuda_temp_465 = (output)->boolean_value;
                    (*(csharp2cuda_temp_464) = ((float)(csharp2cuda_temp_465)));
#line 914 "VectorModule.cs"
#line 914 "VectorModule.cs"
                    int* csharp2cuda_temp_466 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_466) = 0);
                }
#line 916 "VectorModule.cs"
                break;
            }
#line 918 "VectorModule.cs"
        case 51:
        case 54:
        case 57:
#line 921 "VectorModule.cs"
            if (((thread) == (0)))
#line 922 "VectorModule.cs"
            {
#line 923 "VectorModule.cs"
#line 923 "VectorModule.cs"
                int csharp2cuda_temp_467 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_467);
#line 924 "VectorModule.cs"
#line 924 "VectorModule.cs"
                int csharp2cuda_temp_468 = (first)->count;
#line 924 "VectorModule.cs"
                int csharp2cuda_temp_469 = (second)->count;
                if (((csharp2cuda_temp_468) != (csharp2cuda_temp_469)))
                {
#line 924 "VectorModule.cs"
#line 924 "VectorModule.cs"
                    int* csharp2cuda_temp_470 = &((output)->valid);
                    (*(csharp2cuda_temp_470) = 0);
                }
            }
#line 926 "VectorModule.cs"
            __syncthreads();
#line 927 "VectorModule.cs"
            {
#line 927 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 927 "VectorModule.cs"
                    bool csharp2cuda_temp_473 = (output)->valid;
#line 927 "VectorModule.cs"
                    bool csharp2cuda_temp_474;
#line 927 "VectorModule.cs"
                    if (csharp2cuda_temp_473)
                    {
#line 927 "VectorModule.cs"
                        int csharp2cuda_temp_475 = (first)->count;
#line 927 "VectorModule.cs"
                        csharp2cuda_temp_474 = ((index) < (csharp2cuda_temp_475));
                    }
                    else
                    {
#line 927 "VectorModule.cs"
                        csharp2cuda_temp_474 = false;
                    }
                    if (!(csharp2cuda_temp_474))
                        break;
#line 928 "VectorModule.cs"
#line 928 "VectorModule.cs"
                    int* csharp2cuda_temp_476 = &((boolean_result)[index]);
#line 928 "VectorModule.cs"
                    bool csharp2cuda_temp_477;
#line 928 "VectorModule.cs"
                    if (((opcode) == (51)))
                    {
#line 928 "VectorModule.cs"
                        bool csharp2cuda_temp_478 = (boolean_a)[index];
#line 928 "VectorModule.cs"
                        bool csharp2cuda_temp_479;
#line 928 "VectorModule.cs"
                        if (csharp2cuda_temp_478)
                        {
#line 928 "VectorModule.cs"
                            csharp2cuda_temp_479 = (boolean_b)[index];
                        }
                        else
                        {
#line 928 "VectorModule.cs"
                            csharp2cuda_temp_479 = false;
                        }
#line 928 "VectorModule.cs"
                        csharp2cuda_temp_477 = csharp2cuda_temp_479;
                    }
                    else
                    {
#line 929 "VectorModule.cs"
                        bool csharp2cuda_temp_480;
#line 929 "VectorModule.cs"
                        if (((opcode) == (54)))
                        {
#line 929 "VectorModule.cs"
                            bool csharp2cuda_temp_481 = (boolean_a)[index];
#line 929 "VectorModule.cs"
                            bool csharp2cuda_temp_482;
#line 929 "VectorModule.cs"
                            if (!(csharp2cuda_temp_481))
                            {
#line 929 "VectorModule.cs"
                                csharp2cuda_temp_482 = (boolean_b)[index];
                            }
                            else
                            {
#line 929 "VectorModule.cs"
                                csharp2cuda_temp_482 = true;
                            }
#line 929 "VectorModule.cs"
                            csharp2cuda_temp_480 = csharp2cuda_temp_482;
                        }
                        else
                        {
#line 930 "VectorModule.cs"
                            int csharp2cuda_temp_483 = (boolean_a)[index];
#line 930 "VectorModule.cs"
                            int csharp2cuda_temp_484 = (boolean_b)[index];
#line 929 "VectorModule.cs"
                            csharp2cuda_temp_480 = ((csharp2cuda_temp_483) != (csharp2cuda_temp_484));
                        }
#line 928 "VectorModule.cs"
                        csharp2cuda_temp_477 = csharp2cuda_temp_480;
                    }
                    (*(csharp2cuda_temp_476) = csharp2cuda_temp_477);
#line 927 "VectorModule.cs"
                    int* csharp2cuda_temp_471 = &(index);
#line 927 "VectorModule.cs"
                    int csharp2cuda_temp_472 = *(csharp2cuda_temp_471);
                    (*(csharp2cuda_temp_471) = csharp2cuda_i32_add(csharp2cuda_temp_472, blockDim.x));
                }
            }
#line 931 "VectorModule.cs"
            break;
#line 932 "VectorModule.cs"
        case 53:
#line 933 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 933 "VectorModule.cs"
#line 933 "VectorModule.cs"
                int csharp2cuda_temp_485 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_485);
            }
#line 934 "VectorModule.cs"
            __syncthreads();
#line 935 "VectorModule.cs"
            {
#line 935 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 935 "VectorModule.cs"
                    bool csharp2cuda_temp_488 = (output)->valid;
#line 935 "VectorModule.cs"
                    bool csharp2cuda_temp_489;
#line 935 "VectorModule.cs"
                    if (csharp2cuda_temp_488)
                    {
#line 935 "VectorModule.cs"
                        int csharp2cuda_temp_490 = (first)->count;
#line 935 "VectorModule.cs"
                        csharp2cuda_temp_489 = ((index) < (csharp2cuda_temp_490));
                    }
                    else
                    {
#line 935 "VectorModule.cs"
                        csharp2cuda_temp_489 = false;
                    }
                    if (!(csharp2cuda_temp_489))
                        break;
#line 936 "VectorModule.cs"
#line 936 "VectorModule.cs"
                    int* csharp2cuda_temp_491 = &((boolean_result)[index]);
#line 936 "VectorModule.cs"
                    bool csharp2cuda_temp_492 = (boolean_a)[index];
                    (*(csharp2cuda_temp_491) = (!(csharp2cuda_temp_492)));
#line 935 "VectorModule.cs"
                    int* csharp2cuda_temp_486 = &(index);
#line 935 "VectorModule.cs"
                    int csharp2cuda_temp_487 = *(csharp2cuda_temp_486);
                    (*(csharp2cuda_temp_486) = csharp2cuda_i32_add(csharp2cuda_temp_487, blockDim.x));
                }
            }
#line 937 "VectorModule.cs"
            break;
#line 938 "VectorModule.cs"
        case 56:
#line 939 "VectorModule.cs"
            if (((thread) == (0)))
#line 940 "VectorModule.cs"
            {
#line 941 "VectorModule.cs"
                int count = 0;
#line 942 "VectorModule.cs"
                {
#line 942 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 942 "VectorModule.cs"
                        int csharp2cuda_temp_494 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_494))))
                            break;
#line 943 "VectorModule.cs"
                        if ((boolean_a)[index])
                        {
#line 943 "VectorModule.cs"
#line 943 "VectorModule.cs"
                            int* csharp2cuda_temp_495 = &(count);
#line 943 "VectorModule.cs"
                            int csharp2cuda_temp_496 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_495));
#line 943 "VectorModule.cs"
                            float* csharp2cuda_temp_497 = &((result)[csharp2cuda_temp_496]);
                            (*(csharp2cuda_temp_497) = ((float)(index)));
                        }
#line 942 "VectorModule.cs"
                        int* csharp2cuda_temp_493 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_493));
                    }
                }
#line 944 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 946 "VectorModule.cs"
            break;
#line 947 "VectorModule.cs"
        default:
#line 948 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 948 "VectorModule.cs"
#line 948 "VectorModule.cs"
                int* csharp2cuda_temp_498 = &((output)->valid);
                (*(csharp2cuda_temp_498) = 0);
            }
#line 949 "VectorModule.cs"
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