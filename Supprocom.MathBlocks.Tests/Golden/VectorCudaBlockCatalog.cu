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

#line 194 "VectorModule.cs"
__device__ float mathblocks_compensated_absolute_sum(const float* values, int count);

#line 97 "VectorModule.cs"
__device__ float mathblocks_compensated_product_sum(
    const float* first,
    const float* second,
    int count);

#line 80 "VectorModule.cs"
__device__ float mathblocks_compensated_sum(const float* values, int count);

#line 508 "VectorModule.cs"
__device__ void mathblocks_copy_and_sort(
    const MathBlockSlot* input,
    MathBlockSlot* output);

#line 180 "VectorModule.cs"
__device__ float mathblocks_l2_norm(const float* values, int count);

#line 57 "VectorModule.cs"
__device__ float mathblocks_maximum(float first, float second);

#line 43 "VectorModule.cs"
__device__ float mathblocks_minimum(float first, float second);

#line 71 "VectorModule.cs"
__device__ bool mathblocks_nonnegative_integer(float value, int* result);

#line 541 "VectorModule.cs"
__device__ float mathblocks_quantile(
    const MathBlockSlot* input,
    MathBlockSlot* output,
    float probability);

#line 522 "VectorModule.cs"
__device__ float mathblocks_quantile_values(
    const float* values,
    int count,
    float* sorted,
    float probability);

#line 213 "VectorModule.cs"
__device__ bool mathblocks_result_fits(MathBlockSlot* output, long long count);

#line 187 "VectorModule.cs"
__device__ float mathblocks_root_mean_square(const float* values, int count);

#line 144 "VectorModule.cs"
__device__ float mathblocks_scaled_square_sum(const float* values, int count, float scale);

#line 163 "VectorModule.cs"
__device__ float mathblocks_scaled_sum(const float* values, int count, float scale);

#line 221 "VectorModule.cs"
__device__ bool mathblocks_set_vector_shape(MathBlockSlot* output, int count, int thread);

#line 450 "VectorModule.cs"
__device__ void mathblocks_sort_copy_values(
    const float* source,
    int count,
    float* sorted);

#line 120 "VectorModule.cs"
__device__ float mathblocks_square_scale(float largest, int high_exponent);

#line 131 "VectorModule.cs"
__device__ float mathblocks_square_values_scale(const float* values, int count, int high_exponent);

#line 471 "VectorModule.cs"
__device__ void mathblocks_stable_index_order(const float* keys, int count, int* order, int* buffer);

#line 291 "VectorModule.cs"
__device__ int* mathblocks_stable_index_sort(
    const float* values,
    int count,
    int* index_source,
    int* index_target,
    int stride,
    bool descending);

#line 240 "VectorModule.cs"
__device__ float* mathblocks_stable_merge_sort(float* values, float* buffer, int count, bool descending);

#line 368 "VectorModule.cs"
__device__ int* mathblocks_stable_pair_index_sort(
    const float* left_values,
    const float* right_values,
    int count,
    int* index_source,
    int* index_target,
    int stride);

#line 273 "VectorModule.cs"
__device__ void mathblocks_stable_sort_into(
    const float* values,
    int count,
    float* result,
    float* buffer,
    bool descending);

#line 583 "VectorModule.cs"
__device__ bool mathblocks_vector_arg_extreme_value(
    const float* values,
    int count,
    bool maximum,
    float* value);

#line 1321 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 560 "VectorModule.cs"
__device__ bool mathblocks_vector_geometric_mean_value(
    const float* values,
    int count,
    float* logarithms,
    float* value);

#line 668 "VectorModule.cs"
__device__ void mathblocks_vector_phase(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int phase,
    int row_start,
    int row_stride);

#line 604 "VectorModule.cs"
__device__ float mathblocks_vector_rank_at(
    const float* values,
    int count,
    int position);

#line 620 "VectorModule.cs"
__device__ void mathblocks_vector_standardize_moments(
    const float* values,
    int count,
    float* mean,
    float* deviation,
    float* scale);

#line 647 "VectorModule.cs"
__device__ void mathblocks_vector_sync(int phase);

#line 194 "VectorModule.cs"
__device__ float mathblocks_compensated_absolute_sum(const float* values, int count)
#line 196 "VectorModule.cs"
{
#line 197 "VectorModule.cs"
    float sum = 0.0f;
#line 198 "VectorModule.cs"
    float correction = 0.0f;
#line 199 "VectorModule.cs"
    {
#line 199 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 200 "VectorModule.cs"
            {
#line 201 "VectorModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 201 "VectorModule.cs"
                float value = fabsf(csharp2cuda_temp_1);
#line 202 "VectorModule.cs"
                float next = __fadd_rn(sum, value);
#line 203 "VectorModule.cs"
#line 203 "VectorModule.cs"
                float* csharp2cuda_temp_2 = &(correction);
#line 203 "VectorModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 203 "VectorModule.cs"
                float csharp2cuda_temp_4;
#line 203 "VectorModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
                {
#line 203 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(sum, next), value);
                }
                else
                {
#line 203 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 206 "VectorModule.cs"
#line 206 "VectorModule.cs"
                float* csharp2cuda_temp_5 = &(sum);
                (*(csharp2cuda_temp_5) = next);
            }
#line 199 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 208 "VectorModule.cs"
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

#line 508 "VectorModule.cs"
__device__ void mathblocks_copy_and_sort(
    const MathBlockSlot* input,
    MathBlockSlot* output)
#line 512 "VectorModule.cs"
{
#line 513 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_0 = (output)->scratch_pointer;
#line 513 "VectorModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_0));
#line 514 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_1 = (input)->data_pointer;
#line 514 "VectorModule.cs"
    const float* source = ((float*)(csharp2cuda_temp_1));
#line 515 "VectorModule.cs"
#line 515 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_2 = (output)->data_pointer;
    if (((csharp2cuda_temp_2) != (((unsigned long long)(0)))))
    {
#line 516 "VectorModule.cs"
#line 516 "VectorModule.cs"
        int csharp2cuda_temp_3 = (input)->count;
#line 516 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_4 = (output)->data_pointer;
        mathblocks_stable_sort_into(source, csharp2cuda_temp_3, ((float*)(csharp2cuda_temp_4)), scratch, false);
    }
    else
    {
#line 518 "VectorModule.cs"
#line 518 "VectorModule.cs"
        int csharp2cuda_temp_5 = (input)->count;
#line 518 "VectorModule.cs"
        int csharp2cuda_temp_6 = (input)->count;
        mathblocks_stable_sort_into(source, csharp2cuda_temp_5, scratch, csharp2cuda_pointer_add(scratch, csharp2cuda_temp_6), false);
    }
}

#line 180 "VectorModule.cs"
__device__ float mathblocks_l2_norm(const float* values, int count)
#line 182 "VectorModule.cs"
{
#line 183 "VectorModule.cs"
    float scale = mathblocks_square_values_scale(values, count, 16);
#line 184 "VectorModule.cs"
#line 184 "VectorModule.cs"
    float csharp2cuda_temp_0 = mathblocks_scaled_square_sum(values, count, scale);
    return __fdiv_rn(mathblocks_square_root(csharp2cuda_temp_0), scale);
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

#line 541 "VectorModule.cs"
__device__ float mathblocks_quantile(
    const MathBlockSlot* input,
    MathBlockSlot* output,
    float probability)
#line 546 "VectorModule.cs"
{
#line 547 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_0 = (output)->scratch_pointer;
#line 547 "VectorModule.cs"
    float* sorted = ((float*)(csharp2cuda_temp_0));
#line 548 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_1 = (input)->data_pointer;
#line 548 "VectorModule.cs"
    const float* source = ((float*)(csharp2cuda_temp_1));
#line 549 "VectorModule.cs"
    int count = (input)->count;
#line 550 "VectorModule.cs"
    mathblocks_stable_sort_into(source, count, sorted, csharp2cuda_pointer_add(sorted, count), false);
#line 551 "VectorModule.cs"
    if (((count) == (1)))
    {
#line 552 "VectorModule.cs"
        return (sorted)[0];
    }
#line 553 "VectorModule.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(count, 1))));
#line 554 "VectorModule.cs"
    int lower = csharp2cuda_f64_to_i32(floorf(position));
#line 555 "VectorModule.cs"
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
#line 556 "VectorModule.cs"
    float weight = __fsub_rn(position, ((float)(lower)));
#line 557 "VectorModule.cs"
#line 557 "VectorModule.cs"
    float csharp2cuda_temp_2 = (sorted)[lower];
#line 557 "VectorModule.cs"
    float csharp2cuda_temp_3 = (sorted)[upper];
    return __fadd_rn(__fmul_rn(csharp2cuda_temp_2, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_3, weight));
}

#line 522 "VectorModule.cs"
__device__ float mathblocks_quantile_values(
    const float* values,
    int count,
    float* sorted,
    float probability)
#line 528 "VectorModule.cs"
{
#line 529 "VectorModule.cs"
    mathblocks_sort_copy_values(values, count, sorted);
#line 530 "VectorModule.cs"
    if (((count) == (1)))
    {
#line 531 "VectorModule.cs"
        return (sorted)[0];
    }
#line 532 "VectorModule.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(count, 1))));
#line 533 "VectorModule.cs"
    int lower = csharp2cuda_f64_to_i32(floorf(position));
#line 534 "VectorModule.cs"
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
#line 535 "VectorModule.cs"
    float weight = __fsub_rn(position, ((float)(lower)));
#line 536 "VectorModule.cs"
#line 536 "VectorModule.cs"
    float csharp2cuda_temp_0 = (sorted)[lower];
#line 536 "VectorModule.cs"
    float csharp2cuda_temp_1 = (sorted)[upper];
    return __fadd_rn(__fmul_rn(csharp2cuda_temp_0, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_1, weight));
}

#line 213 "VectorModule.cs"
__device__ bool mathblocks_result_fits(MathBlockSlot* output, long long count)
#line 215 "VectorModule.cs"
{
#line 216 "VectorModule.cs"
#line 216 "VectorModule.cs"
    bool csharp2cuda_temp_0;
#line 216 "VectorModule.cs"
    if (((count) >= (((long long)(0)))))
    {
#line 216 "VectorModule.cs"
        int csharp2cuda_temp_1 = (output)->capacity;
#line 216 "VectorModule.cs"
        csharp2cuda_temp_0 = ((count) <= (((long long)(csharp2cuda_temp_1))));
    }
    else
    {
#line 216 "VectorModule.cs"
        csharp2cuda_temp_0 = false;
    }
    return csharp2cuda_temp_0;
}

#line 187 "VectorModule.cs"
__device__ float mathblocks_root_mean_square(const float* values, int count)
#line 189 "VectorModule.cs"
{
#line 190 "VectorModule.cs"
    float scale = mathblocks_square_values_scale(values, count, 16);
#line 191 "VectorModule.cs"
#line 191 "VectorModule.cs"
    float csharp2cuda_temp_0 = mathblocks_scaled_square_sum(values, count, scale);
#line 191 "VectorModule.cs"
    float csharp2cuda_temp_1 = __fdiv_rn(csharp2cuda_temp_0, ((float)(count)));
    return __fdiv_rn(mathblocks_square_root(csharp2cuda_temp_1), scale);
}

#line 144 "VectorModule.cs"
__device__ float mathblocks_scaled_square_sum(const float* values, int count, float scale)
#line 146 "VectorModule.cs"
{
#line 147 "VectorModule.cs"
    float sum = 0.0f;
#line 148 "VectorModule.cs"
    float correction = 0.0f;
#line 149 "VectorModule.cs"
    {
#line 149 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 150 "VectorModule.cs"
            {
#line 151 "VectorModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 151 "VectorModule.cs"
                float scaled = __fmul_rn(csharp2cuda_temp_1, scale);
#line 152 "VectorModule.cs"
                float value = __fmul_rn(scaled, scaled);
#line 153 "VectorModule.cs"
                float next = __fadd_rn(sum, value);
#line 154 "VectorModule.cs"
#line 154 "VectorModule.cs"
                float* csharp2cuda_temp_2 = &(correction);
#line 154 "VectorModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 154 "VectorModule.cs"
                float csharp2cuda_temp_4;
#line 154 "VectorModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
                {
#line 154 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(sum, next), value);
                }
                else
                {
#line 154 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 157 "VectorModule.cs"
#line 157 "VectorModule.cs"
                float* csharp2cuda_temp_5 = &(sum);
                (*(csharp2cuda_temp_5) = next);
            }
#line 149 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 159 "VectorModule.cs"
    return __fadd_rn(sum, correction);
}

#line 163 "VectorModule.cs"
__device__ float mathblocks_scaled_sum(const float* values, int count, float scale)
#line 165 "VectorModule.cs"
{
#line 166 "VectorModule.cs"
    float sum = 0.0f;
#line 167 "VectorModule.cs"
    float correction = 0.0f;
#line 168 "VectorModule.cs"
    {
#line 168 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 169 "VectorModule.cs"
            {
#line 170 "VectorModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 170 "VectorModule.cs"
                float value = __fmul_rn(csharp2cuda_temp_1, scale);
#line 171 "VectorModule.cs"
                float next = __fadd_rn(sum, value);
#line 172 "VectorModule.cs"
#line 172 "VectorModule.cs"
                float* csharp2cuda_temp_2 = &(correction);
#line 172 "VectorModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 172 "VectorModule.cs"
                float csharp2cuda_temp_4;
#line 172 "VectorModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
                {
#line 172 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(sum, next), value);
                }
                else
                {
#line 172 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 175 "VectorModule.cs"
#line 175 "VectorModule.cs"
                float* csharp2cuda_temp_5 = &(sum);
                (*(csharp2cuda_temp_5) = next);
            }
#line 168 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 177 "VectorModule.cs"
    return __fadd_rn(sum, correction);
}

#line 221 "VectorModule.cs"
__device__ bool mathblocks_set_vector_shape(MathBlockSlot* output, int count, int thread)
#line 223 "VectorModule.cs"
{
#line 224 "VectorModule.cs"
    bool fits = mathblocks_result_fits(output, ((long long)(count)));
#line 225 "VectorModule.cs"
    if (((thread) == (0)))
#line 226 "VectorModule.cs"
    {
#line 227 "VectorModule.cs"
#line 227 "VectorModule.cs"
        int* csharp2cuda_temp_0 = &((output)->rows);
        (*(csharp2cuda_temp_0) = count);
#line 228 "VectorModule.cs"
#line 228 "VectorModule.cs"
        int* csharp2cuda_temp_1 = &((output)->count);
        (*(csharp2cuda_temp_1) = count);
#line 229 "VectorModule.cs"
        if ((!(fits)))
        {
#line 230 "VectorModule.cs"
#line 230 "VectorModule.cs"
            int* csharp2cuda_temp_2 = &((output)->valid);
            (*(csharp2cuda_temp_2) = 0);
        }
    }
#line 232 "VectorModule.cs"
    return fits;
}

#line 450 "VectorModule.cs"
__device__ void mathblocks_sort_copy_values(
    const float* source,
    int count,
    float* sorted)
#line 455 "VectorModule.cs"
{
#line 456 "VectorModule.cs"
    {
#line 456 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 457 "VectorModule.cs"
            {
#line 458 "VectorModule.cs"
                float value = (source)[index];
#line 459 "VectorModule.cs"
                int position = index;
#line 460 "VectorModule.cs"
                while (true)
                {
#line 460 "VectorModule.cs"
                    bool csharp2cuda_temp_1;
#line 460 "VectorModule.cs"
                    if (((position) > (0)))
                    {
#line 460 "VectorModule.cs"
                        float csharp2cuda_temp_2 = (sorted)[csharp2cuda_i32_sub(position, 1)];
#line 460 "VectorModule.cs"
                        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) > (value));
                    }
                    else
                    {
#line 460 "VectorModule.cs"
                        csharp2cuda_temp_1 = false;
                    }
                    if (!(csharp2cuda_temp_1))
                        break;
#line 461 "VectorModule.cs"
                    {
#line 462 "VectorModule.cs"
#line 462 "VectorModule.cs"
                        float* csharp2cuda_temp_3 = &((sorted)[position]);
#line 462 "VectorModule.cs"
                        float csharp2cuda_temp_4 = (sorted)[csharp2cuda_i32_sub(position, 1)];
                        (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 463 "VectorModule.cs"
#line 463 "VectorModule.cs"
                        int* csharp2cuda_temp_5 = &(position);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
                    }
                }
#line 465 "VectorModule.cs"
#line 465 "VectorModule.cs"
                float* csharp2cuda_temp_6 = &((sorted)[position]);
                (*(csharp2cuda_temp_6) = value);
            }
#line 456 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 120 "VectorModule.cs"
__device__ float mathblocks_square_scale(float largest, int high_exponent)
#line 122 "VectorModule.cs"
{
#line 124 "VectorModule.cs"
    const int ExponentShift = 23;
#line 124 "VectorModule.cs"
    const int Bias = 127;
#line 124 "VectorModule.cs"
    const int LowExponent = -7;
#line 125 "VectorModule.cs"
    int exponent = csharp2cuda_i32_sub(csharp2cuda_i32_shr(__float_as_int(largest), ExponentShift), Bias);
#line 126 "VectorModule.cs"
    int csharp2cuda_temp_0;
#line 126 "VectorModule.cs"
    if (((exponent) > (Bias)))
    {
#line 126 "VectorModule.cs"
        csharp2cuda_temp_0 = 0;
    }
    else
    {
#line 126 "VectorModule.cs"
        int csharp2cuda_temp_1;
#line 126 "VectorModule.cs"
        if (((exponent) >= (high_exponent)))
        {
#line 126 "VectorModule.cs"
            csharp2cuda_temp_1 = csharp2cuda_i32_sub(csharp2cuda_i32_sub(high_exponent, 1), exponent);
        }
        else
        {
#line 126 "VectorModule.cs"
            int csharp2cuda_temp_2;
#line 126 "VectorModule.cs"
            if (((exponent) < (LowExponent)))
            {
#line 126 "VectorModule.cs"
                csharp2cuda_temp_2 = csharp2cuda_i32_neg(exponent);
            }
            else
            {
#line 126 "VectorModule.cs"
                csharp2cuda_temp_2 = 0;
            }
#line 126 "VectorModule.cs"
            csharp2cuda_temp_1 = csharp2cuda_temp_2;
        }
#line 126 "VectorModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
    }
#line 126 "VectorModule.cs"
    int power = csharp2cuda_temp_0;
#line 127 "VectorModule.cs"
    return __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_add(Bias, power), ExponentShift));
}

#line 131 "VectorModule.cs"
__device__ float mathblocks_square_values_scale(const float* values, int count, int high_exponent)
#line 133 "VectorModule.cs"
{
#line 134 "VectorModule.cs"
    float largest = 0.0f;
#line 135 "VectorModule.cs"
    {
#line 135 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 136 "VectorModule.cs"
            {
#line 137 "VectorModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 137 "VectorModule.cs"
                float magnitude = fabsf(csharp2cuda_temp_1);
#line 138 "VectorModule.cs"
#line 138 "VectorModule.cs"
                float* csharp2cuda_temp_2 = &(largest);
#line 138 "VectorModule.cs"
                float csharp2cuda_temp_3;
#line 138 "VectorModule.cs"
                if (((magnitude) > (largest)))
                {
#line 138 "VectorModule.cs"
                    csharp2cuda_temp_3 = magnitude;
                }
                else
                {
#line 138 "VectorModule.cs"
                    csharp2cuda_temp_3 = largest;
                }
                (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
            }
#line 135 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 140 "VectorModule.cs"
    return mathblocks_square_scale(largest, high_exponent);
}

#line 471 "VectorModule.cs"
__device__ void mathblocks_stable_index_order(const float* keys, int count, int* order, int* buffer)
#line 473 "VectorModule.cs"
{
#line 474 "VectorModule.cs"
    {
#line 474 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 475 "VectorModule.cs"
#line 475 "VectorModule.cs"
            int* csharp2cuda_temp_1 = &((order)[index]);
            (*(csharp2cuda_temp_1) = index);
#line 474 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 476 "VectorModule.cs"
    int* source = order;
#line 477 "VectorModule.cs"
    int* target = buffer;
#line 478 "VectorModule.cs"
    {
#line 478 "VectorModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 479 "VectorModule.cs"
            {
#line 480 "VectorModule.cs"
                {
#line 480 "VectorModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 481 "VectorModule.cs"
                        {
#line 482 "VectorModule.cs"
                            int csharp2cuda_temp_6;
#line 482 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 482 "VectorModule.cs"
                                csharp2cuda_temp_6 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 482 "VectorModule.cs"
                                csharp2cuda_temp_6 = count;
                            }
#line 482 "VectorModule.cs"
                            int middle = csharp2cuda_temp_6;
#line 483 "VectorModule.cs"
                            int csharp2cuda_temp_7;
#line 483 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 483 "VectorModule.cs"
                                csharp2cuda_temp_7 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 483 "VectorModule.cs"
                                csharp2cuda_temp_7 = count;
                            }
#line 483 "VectorModule.cs"
                            int end = csharp2cuda_temp_7;
#line 484 "VectorModule.cs"
                            int left = start;
#line 485 "VectorModule.cs"
                            int right = middle;
#line 486 "VectorModule.cs"
                            int position = start;
#line 487 "VectorModule.cs"
                            while (true)
                            {
#line 487 "VectorModule.cs"
                                bool csharp2cuda_temp_8;
#line 487 "VectorModule.cs"
                                if (((left) < (middle)))
                                {
#line 487 "VectorModule.cs"
                                    csharp2cuda_temp_8 = ((right) < (end));
                                }
                                else
                                {
#line 487 "VectorModule.cs"
                                    csharp2cuda_temp_8 = false;
                                }
                                if (!(csharp2cuda_temp_8))
                                    break;
#line 488 "VectorModule.cs"
                                {
#line 489 "VectorModule.cs"
                                    int csharp2cuda_temp_9 = (source)[right];
#line 489 "VectorModule.cs"
                                    float csharp2cuda_temp_10 = (keys)[csharp2cuda_temp_9];
#line 489 "VectorModule.cs"
                                    int csharp2cuda_temp_11 = (source)[left];
#line 489 "VectorModule.cs"
                                    float csharp2cuda_temp_12 = (keys)[csharp2cuda_temp_11];
#line 489 "VectorModule.cs"
                                    bool take_right = ((csharp2cuda_temp_10) < (csharp2cuda_temp_12));
#line 490 "VectorModule.cs"
#line 490 "VectorModule.cs"
                                    int* csharp2cuda_temp_13 = &(position);
#line 490 "VectorModule.cs"
                                    int csharp2cuda_temp_14 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
#line 490 "VectorModule.cs"
                                    int* csharp2cuda_temp_15 = &((target)[csharp2cuda_temp_14]);
#line 490 "VectorModule.cs"
                                    int csharp2cuda_temp_16;
#line 490 "VectorModule.cs"
                                    if (take_right)
                                    {
#line 490 "VectorModule.cs"
                                        int* csharp2cuda_temp_17 = &(right);
#line 490 "VectorModule.cs"
                                        int csharp2cuda_temp_18 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_17));
#line 490 "VectorModule.cs"
                                        csharp2cuda_temp_16 = (source)[csharp2cuda_temp_18];
                                    }
                                    else
                                    {
#line 490 "VectorModule.cs"
                                        int* csharp2cuda_temp_19 = &(left);
#line 490 "VectorModule.cs"
                                        int csharp2cuda_temp_20 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_19));
#line 490 "VectorModule.cs"
                                        csharp2cuda_temp_16 = (source)[csharp2cuda_temp_20];
                                    }
                                    (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
                                }
                            }
#line 492 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 493 "VectorModule.cs"
#line 493 "VectorModule.cs"
                                int* csharp2cuda_temp_21 = &(position);
#line 493 "VectorModule.cs"
                                int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 493 "VectorModule.cs"
                                int* csharp2cuda_temp_23 = &((target)[csharp2cuda_temp_22]);
#line 493 "VectorModule.cs"
                                int* csharp2cuda_temp_24 = &(left);
#line 493 "VectorModule.cs"
                                int csharp2cuda_temp_25 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
#line 493 "VectorModule.cs"
                                int csharp2cuda_temp_26 = (source)[csharp2cuda_temp_25];
                                (*(csharp2cuda_temp_23) = csharp2cuda_temp_26);
                            }
#line 494 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 495 "VectorModule.cs"
#line 495 "VectorModule.cs"
                                int* csharp2cuda_temp_27 = &(position);
#line 495 "VectorModule.cs"
                                int csharp2cuda_temp_28 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 495 "VectorModule.cs"
                                int* csharp2cuda_temp_29 = &((target)[csharp2cuda_temp_28]);
#line 495 "VectorModule.cs"
                                int* csharp2cuda_temp_30 = &(right);
#line 495 "VectorModule.cs"
                                int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 495 "VectorModule.cs"
                                int csharp2cuda_temp_32 = (source)[csharp2cuda_temp_31];
                                (*(csharp2cuda_temp_29) = csharp2cuda_temp_32);
                            }
                        }
#line 480 "VectorModule.cs"
                        int* csharp2cuda_temp_4 = &(start);
#line 480 "VectorModule.cs"
                        int csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
                        (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(csharp2cuda_temp_5, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 497 "VectorModule.cs"
                int* sorted = target;
#line 498 "VectorModule.cs"
#line 498 "VectorModule.cs"
                int** csharp2cuda_temp_33 = &(target);
                (*(csharp2cuda_temp_33) = source);
#line 499 "VectorModule.cs"
#line 499 "VectorModule.cs"
                int** csharp2cuda_temp_34 = &(source);
                (*(csharp2cuda_temp_34) = sorted);
            }
#line 478 "VectorModule.cs"
            int* csharp2cuda_temp_2 = &(width);
#line 478 "VectorModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, width));
        }
    }
#line 501 "VectorModule.cs"
    if (((((void*)(source))) != (((void*)(order)))))
    {
#line 502 "VectorModule.cs"
        {
#line 502 "VectorModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 503 "VectorModule.cs"
#line 503 "VectorModule.cs"
                int* csharp2cuda_temp_36 = &((order)[index]);
#line 503 "VectorModule.cs"
                int csharp2cuda_temp_37 = (source)[index];
                (*(csharp2cuda_temp_36) = csharp2cuda_temp_37);
#line 502 "VectorModule.cs"
                int* csharp2cuda_temp_35 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
            }
        }
    }
}

#line 291 "VectorModule.cs"
__device__ int* mathblocks_stable_index_sort(
    const float* values,
    int count,
    int* index_source,
    int* index_target,
    int stride,
    bool descending)
#line 299 "VectorModule.cs"
{
#line 300 "VectorModule.cs"
    if (((count) <= (0)))
    {
#line 301 "VectorModule.cs"
        return index_source;
    }
#line 302 "VectorModule.cs"
    const int run_width = 8;
#line 303 "VectorModule.cs"
    {
#line 303 "VectorModule.cs"
        int chunk_start = 0;
        while (true)
        {
            if (!(((chunk_start) < (count))))
                break;
#line 304 "VectorModule.cs"
            {
#line 305 "VectorModule.cs"
                int csharp2cuda_temp_2;
#line 305 "VectorModule.cs"
                if (((csharp2cuda_i32_sub(count, chunk_start)) < (run_width)))
                {
#line 305 "VectorModule.cs"
                    csharp2cuda_temp_2 = count;
                }
                else
                {
#line 305 "VectorModule.cs"
                    csharp2cuda_temp_2 = csharp2cuda_i32_add(chunk_start, run_width);
                }
#line 305 "VectorModule.cs"
                int chunk_end = csharp2cuda_temp_2;
#line 306 "VectorModule.cs"
#line 306 "VectorModule.cs"
                int* csharp2cuda_temp_3 = &((index_source)[csharp2cuda_i32_mul(chunk_start, stride)]);
                (*(csharp2cuda_temp_3) = chunk_start);
#line 307 "VectorModule.cs"
                {
#line 307 "VectorModule.cs"
                    int index = csharp2cuda_i32_add(chunk_start, 1);
                    while (true)
                    {
                        if (!(((index) < (chunk_end))))
                            break;
#line 308 "VectorModule.cs"
                        {
#line 309 "VectorModule.cs"
                            float current = (values)[index];
#line 310 "VectorModule.cs"
                            int position = index;
#line 311 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((position) > (chunk_start))))
                                    break;
#line 312 "VectorModule.cs"
                                {
#line 313 "VectorModule.cs"
                                    int previous_index = (index_source)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
#line 314 "VectorModule.cs"
                                    bool csharp2cuda_temp_5;
#line 314 "VectorModule.cs"
                                    if (descending)
                                    {
#line 314 "VectorModule.cs"
                                        float csharp2cuda_temp_6 = (values)[previous_index];
#line 314 "VectorModule.cs"
                                        csharp2cuda_temp_5 = ((current) > (csharp2cuda_temp_6));
                                    }
                                    else
                                    {
#line 314 "VectorModule.cs"
                                        float csharp2cuda_temp_7 = (values)[previous_index];
#line 314 "VectorModule.cs"
                                        csharp2cuda_temp_5 = ((current) < (csharp2cuda_temp_7));
                                    }
#line 314 "VectorModule.cs"
                                    bool precedes = csharp2cuda_temp_5;
#line 315 "VectorModule.cs"
                                    if ((!(precedes)))
                                    {
#line 316 "VectorModule.cs"
                                        break;
                                    }
#line 317 "VectorModule.cs"
#line 317 "VectorModule.cs"
                                    int* csharp2cuda_temp_8 = &((index_source)[csharp2cuda_i32_mul(position, stride)]);
                                    (*(csharp2cuda_temp_8) = previous_index);
#line 318 "VectorModule.cs"
#line 318 "VectorModule.cs"
                                    int* csharp2cuda_temp_9 = &(position);
                                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_9));
                                }
                            }
#line 320 "VectorModule.cs"
#line 320 "VectorModule.cs"
                            int* csharp2cuda_temp_10 = &((index_source)[csharp2cuda_i32_mul(position, stride)]);
                            (*(csharp2cuda_temp_10) = index);
                        }
#line 307 "VectorModule.cs"
                        int* csharp2cuda_temp_4 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
                    }
                }
            }
#line 303 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(chunk_start);
#line 303 "VectorModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, run_width));
        }
    }
#line 323 "VectorModule.cs"
    if (((count) <= (run_width)))
    {
#line 324 "VectorModule.cs"
        return index_source;
    }
#line 325 "VectorModule.cs"
    int* source = index_source;
#line 326 "VectorModule.cs"
    int* target = index_target;
#line 327 "VectorModule.cs"
    {
#line 327 "VectorModule.cs"
        int width = run_width;
        while (true)
        {
#line 328 "VectorModule.cs"
            {
#line 329 "VectorModule.cs"
                int start = 0;
#line 330 "VectorModule.cs"
                while (true)
                {
                    if (!(((start) < (count))))
                        break;
#line 331 "VectorModule.cs"
                    {
#line 332 "VectorModule.cs"
                        int remaining = csharp2cuda_i32_sub(count, start);
#line 333 "VectorModule.cs"
                        int csharp2cuda_temp_13;
#line 333 "VectorModule.cs"
                        if (((width) < (remaining)))
                        {
#line 333 "VectorModule.cs"
                            csharp2cuda_temp_13 = csharp2cuda_i32_add(start, width);
                        }
                        else
                        {
#line 333 "VectorModule.cs"
                            csharp2cuda_temp_13 = count;
                        }
#line 333 "VectorModule.cs"
                        int middle = csharp2cuda_temp_13;
#line 334 "VectorModule.cs"
                        int csharp2cuda_temp_14;
#line 334 "VectorModule.cs"
                        if (((width) > (csharp2cuda_i32_sub(2147483647, width))))
                        {
#line 334 "VectorModule.cs"
                            csharp2cuda_temp_14 = 2147483647;
                        }
                        else
                        {
#line 334 "VectorModule.cs"
                            csharp2cuda_temp_14 = csharp2cuda_i32_add(width, width);
                        }
#line 334 "VectorModule.cs"
                        int pair_width = csharp2cuda_temp_14;
#line 335 "VectorModule.cs"
                        int csharp2cuda_temp_15;
#line 335 "VectorModule.cs"
                        if (((pair_width) < (remaining)))
                        {
#line 335 "VectorModule.cs"
                            csharp2cuda_temp_15 = csharp2cuda_i32_add(start, pair_width);
                        }
                        else
                        {
#line 335 "VectorModule.cs"
                            csharp2cuda_temp_15 = count;
                        }
#line 335 "VectorModule.cs"
                        int end = csharp2cuda_temp_15;
#line 336 "VectorModule.cs"
                        int left = start;
#line 337 "VectorModule.cs"
                        int right = middle;
#line 338 "VectorModule.cs"
                        int position = start;
#line 339 "VectorModule.cs"
                        while (true)
                        {
#line 339 "VectorModule.cs"
                            bool csharp2cuda_temp_16;
#line 339 "VectorModule.cs"
                            if (((left) < (middle)))
                            {
#line 339 "VectorModule.cs"
                                csharp2cuda_temp_16 = ((right) < (end));
                            }
                            else
                            {
#line 339 "VectorModule.cs"
                                csharp2cuda_temp_16 = false;
                            }
                            if (!(csharp2cuda_temp_16))
                                break;
#line 340 "VectorModule.cs"
                            {
#line 341 "VectorModule.cs"
                                int left_index = (source)[csharp2cuda_i32_mul(left, stride)];
#line 342 "VectorModule.cs"
                                int right_index = (source)[csharp2cuda_i32_mul(right, stride)];
#line 343 "VectorModule.cs"
                                bool csharp2cuda_temp_17;
#line 343 "VectorModule.cs"
                                if (descending)
                                {
#line 344 "VectorModule.cs"
                                    float csharp2cuda_temp_18 = (values)[right_index];
#line 344 "VectorModule.cs"
                                    float csharp2cuda_temp_19 = (values)[left_index];
#line 343 "VectorModule.cs"
                                    csharp2cuda_temp_17 = ((csharp2cuda_temp_18) > (csharp2cuda_temp_19));
                                }
                                else
                                {
#line 345 "VectorModule.cs"
                                    float csharp2cuda_temp_20 = (values)[right_index];
#line 345 "VectorModule.cs"
                                    float csharp2cuda_temp_21 = (values)[left_index];
#line 343 "VectorModule.cs"
                                    csharp2cuda_temp_17 = ((csharp2cuda_temp_20) < (csharp2cuda_temp_21));
                                }
#line 343 "VectorModule.cs"
                                bool take_right = csharp2cuda_temp_17;
#line 346 "VectorModule.cs"
#line 346 "VectorModule.cs"
                                int* csharp2cuda_temp_22 = &(position);
#line 346 "VectorModule.cs"
                                int csharp2cuda_temp_23 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_22));
#line 346 "VectorModule.cs"
                                int* csharp2cuda_temp_24 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_23, stride)]);
#line 346 "VectorModule.cs"
                                int csharp2cuda_temp_25;
#line 346 "VectorModule.cs"
                                if (take_right)
                                {
#line 347 "VectorModule.cs"
                                    int* csharp2cuda_temp_26 = &(right);
#line 347 "VectorModule.cs"
                                    int csharp2cuda_temp_27 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_26));
#line 346 "VectorModule.cs"
                                    csharp2cuda_temp_25 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_27, stride)];
                                }
                                else
                                {
#line 348 "VectorModule.cs"
                                    int* csharp2cuda_temp_28 = &(left);
#line 348 "VectorModule.cs"
                                    int csharp2cuda_temp_29 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
#line 346 "VectorModule.cs"
                                    csharp2cuda_temp_25 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_29, stride)];
                                }
                                (*(csharp2cuda_temp_24) = csharp2cuda_temp_25);
                            }
                        }
#line 350 "VectorModule.cs"
                        while (true)
                        {
                            if (!(((left) < (middle))))
                                break;
#line 351 "VectorModule.cs"
#line 351 "VectorModule.cs"
                            int* csharp2cuda_temp_30 = &(position);
#line 351 "VectorModule.cs"
                            int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 351 "VectorModule.cs"
                            int* csharp2cuda_temp_32 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_31, stride)]);
#line 351 "VectorModule.cs"
                            int* csharp2cuda_temp_33 = &(left);
#line 351 "VectorModule.cs"
                            int csharp2cuda_temp_34 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_33));
#line 351 "VectorModule.cs"
                            int csharp2cuda_temp_35 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_34, stride)];
                            (*(csharp2cuda_temp_32) = csharp2cuda_temp_35);
                        }
#line 352 "VectorModule.cs"
                        while (true)
                        {
                            if (!(((right) < (end))))
                                break;
#line 353 "VectorModule.cs"
#line 353 "VectorModule.cs"
                            int* csharp2cuda_temp_36 = &(position);
#line 353 "VectorModule.cs"
                            int csharp2cuda_temp_37 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_36));
#line 353 "VectorModule.cs"
                            int* csharp2cuda_temp_38 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_37, stride)]);
#line 353 "VectorModule.cs"
                            int* csharp2cuda_temp_39 = &(right);
#line 353 "VectorModule.cs"
                            int csharp2cuda_temp_40 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_39));
#line 353 "VectorModule.cs"
                            int csharp2cuda_temp_41 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_40, stride)];
                            (*(csharp2cuda_temp_38) = csharp2cuda_temp_41);
                        }
#line 354 "VectorModule.cs"
#line 354 "VectorModule.cs"
                        int* csharp2cuda_temp_42 = &(start);
                        (*(csharp2cuda_temp_42) = end);
                    }
                }
#line 356 "VectorModule.cs"
                int* sorted = target;
#line 357 "VectorModule.cs"
#line 357 "VectorModule.cs"
                int** csharp2cuda_temp_43 = &(target);
                (*(csharp2cuda_temp_43) = source);
#line 358 "VectorModule.cs"
#line 358 "VectorModule.cs"
                int** csharp2cuda_temp_44 = &(source);
                (*(csharp2cuda_temp_44) = sorted);
#line 359 "VectorModule.cs"
                if (((width) >= (csharp2cuda_i32_sub(count, width))))
                {
#line 360 "VectorModule.cs"
                    break;
                }
            }
#line 327 "VectorModule.cs"
            int* csharp2cuda_temp_11 = &(width);
#line 327 "VectorModule.cs"
            int csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
            (*(csharp2cuda_temp_11) = csharp2cuda_i32_add(csharp2cuda_temp_12, width));
        }
    }
#line 362 "VectorModule.cs"
    return source;
}

#line 240 "VectorModule.cs"
__device__ float* mathblocks_stable_merge_sort(float* values, float* buffer, int count, bool descending)
#line 242 "VectorModule.cs"
{
#line 243 "VectorModule.cs"
    float* source = values;
#line 244 "VectorModule.cs"
    float* target = buffer;
#line 245 "VectorModule.cs"
    {
#line 245 "VectorModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 246 "VectorModule.cs"
            {
#line 247 "VectorModule.cs"
                {
#line 247 "VectorModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 248 "VectorModule.cs"
                        {
#line 249 "VectorModule.cs"
                            int csharp2cuda_temp_4;
#line 249 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 249 "VectorModule.cs"
                                csharp2cuda_temp_4 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 249 "VectorModule.cs"
                                csharp2cuda_temp_4 = count;
                            }
#line 249 "VectorModule.cs"
                            int middle = csharp2cuda_temp_4;
#line 250 "VectorModule.cs"
                            int csharp2cuda_temp_5;
#line 250 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 250 "VectorModule.cs"
                                csharp2cuda_temp_5 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 250 "VectorModule.cs"
                                csharp2cuda_temp_5 = count;
                            }
#line 250 "VectorModule.cs"
                            int end = csharp2cuda_temp_5;
#line 251 "VectorModule.cs"
                            int left = start;
#line 252 "VectorModule.cs"
                            int right = middle;
#line 253 "VectorModule.cs"
                            int position = start;
#line 254 "VectorModule.cs"
                            while (true)
                            {
#line 254 "VectorModule.cs"
                                bool csharp2cuda_temp_6;
#line 254 "VectorModule.cs"
                                if (((left) < (middle)))
                                {
#line 254 "VectorModule.cs"
                                    csharp2cuda_temp_6 = ((right) < (end));
                                }
                                else
                                {
#line 254 "VectorModule.cs"
                                    csharp2cuda_temp_6 = false;
                                }
                                if (!(csharp2cuda_temp_6))
                                    break;
#line 255 "VectorModule.cs"
                                {
#line 256 "VectorModule.cs"
                                    bool csharp2cuda_temp_7;
#line 256 "VectorModule.cs"
                                    if (descending)
                                    {
#line 256 "VectorModule.cs"
                                        float csharp2cuda_temp_8 = (source)[right];
#line 256 "VectorModule.cs"
                                        float csharp2cuda_temp_9 = (source)[left];
#line 256 "VectorModule.cs"
                                        csharp2cuda_temp_7 = ((csharp2cuda_temp_8) > (csharp2cuda_temp_9));
                                    }
                                    else
                                    {
#line 256 "VectorModule.cs"
                                        float csharp2cuda_temp_10 = (source)[right];
#line 256 "VectorModule.cs"
                                        float csharp2cuda_temp_11 = (source)[left];
#line 256 "VectorModule.cs"
                                        csharp2cuda_temp_7 = ((csharp2cuda_temp_10) < (csharp2cuda_temp_11));
                                    }
#line 256 "VectorModule.cs"
                                    bool take_right = csharp2cuda_temp_7;
#line 257 "VectorModule.cs"
#line 257 "VectorModule.cs"
                                    int* csharp2cuda_temp_12 = &(position);
#line 257 "VectorModule.cs"
                                    int csharp2cuda_temp_13 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 257 "VectorModule.cs"
                                    float* csharp2cuda_temp_14 = &((target)[csharp2cuda_temp_13]);
#line 257 "VectorModule.cs"
                                    float csharp2cuda_temp_15;
#line 257 "VectorModule.cs"
                                    if (take_right)
                                    {
#line 257 "VectorModule.cs"
                                        int* csharp2cuda_temp_16 = &(right);
#line 257 "VectorModule.cs"
                                        int csharp2cuda_temp_17 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
#line 257 "VectorModule.cs"
                                        csharp2cuda_temp_15 = (source)[csharp2cuda_temp_17];
                                    }
                                    else
                                    {
#line 257 "VectorModule.cs"
                                        int* csharp2cuda_temp_18 = &(left);
#line 257 "VectorModule.cs"
                                        int csharp2cuda_temp_19 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
#line 257 "VectorModule.cs"
                                        csharp2cuda_temp_15 = (source)[csharp2cuda_temp_19];
                                    }
                                    (*(csharp2cuda_temp_14) = csharp2cuda_temp_15);
                                }
                            }
#line 259 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 260 "VectorModule.cs"
#line 260 "VectorModule.cs"
                                int* csharp2cuda_temp_20 = &(position);
#line 260 "VectorModule.cs"
                                int csharp2cuda_temp_21 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_20));
#line 260 "VectorModule.cs"
                                float* csharp2cuda_temp_22 = &((target)[csharp2cuda_temp_21]);
#line 260 "VectorModule.cs"
                                int* csharp2cuda_temp_23 = &(left);
#line 260 "VectorModule.cs"
                                int csharp2cuda_temp_24 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_23));
#line 260 "VectorModule.cs"
                                float csharp2cuda_temp_25 = (source)[csharp2cuda_temp_24];
                                (*(csharp2cuda_temp_22) = csharp2cuda_temp_25);
                            }
#line 261 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 262 "VectorModule.cs"
#line 262 "VectorModule.cs"
                                int* csharp2cuda_temp_26 = &(position);
#line 262 "VectorModule.cs"
                                int csharp2cuda_temp_27 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_26));
#line 262 "VectorModule.cs"
                                float* csharp2cuda_temp_28 = &((target)[csharp2cuda_temp_27]);
#line 262 "VectorModule.cs"
                                int* csharp2cuda_temp_29 = &(right);
#line 262 "VectorModule.cs"
                                int csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
#line 262 "VectorModule.cs"
                                float csharp2cuda_temp_31 = (source)[csharp2cuda_temp_30];
                                (*(csharp2cuda_temp_28) = csharp2cuda_temp_31);
                            }
                        }
#line 247 "VectorModule.cs"
                        int* csharp2cuda_temp_2 = &(start);
#line 247 "VectorModule.cs"
                        int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                        (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 264 "VectorModule.cs"
                float* sorted = target;
#line 265 "VectorModule.cs"
#line 265 "VectorModule.cs"
                float** csharp2cuda_temp_32 = &(target);
                (*(csharp2cuda_temp_32) = source);
#line 266 "VectorModule.cs"
#line 266 "VectorModule.cs"
                float** csharp2cuda_temp_33 = &(source);
                (*(csharp2cuda_temp_33) = sorted);
            }
#line 245 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(width);
#line 245 "VectorModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, width));
        }
    }
#line 268 "VectorModule.cs"
    return source;
}

#line 368 "VectorModule.cs"
__device__ int* mathblocks_stable_pair_index_sort(
    const float* left_values,
    const float* right_values,
    int count,
    int* index_source,
    int* index_target,
    int stride)
#line 376 "VectorModule.cs"
{
#line 377 "VectorModule.cs"
    if (((count) <= (0)))
    {
#line 378 "VectorModule.cs"
        return index_source;
    }
#line 379 "VectorModule.cs"
    const int run_width = 8;
#line 380 "VectorModule.cs"
    {
#line 380 "VectorModule.cs"
        int chunk_start = 0;
        while (true)
        {
            if (!(((chunk_start) < (count))))
                break;
#line 381 "VectorModule.cs"
            {
#line 382 "VectorModule.cs"
                int csharp2cuda_temp_2;
#line 382 "VectorModule.cs"
                if (((csharp2cuda_i32_sub(count, chunk_start)) < (run_width)))
                {
#line 382 "VectorModule.cs"
                    csharp2cuda_temp_2 = count;
                }
                else
                {
#line 382 "VectorModule.cs"
                    csharp2cuda_temp_2 = csharp2cuda_i32_add(chunk_start, run_width);
                }
#line 382 "VectorModule.cs"
                int chunk_end = csharp2cuda_temp_2;
#line 383 "VectorModule.cs"
#line 383 "VectorModule.cs"
                int* csharp2cuda_temp_3 = &((index_source)[csharp2cuda_i32_mul(chunk_start, stride)]);
                (*(csharp2cuda_temp_3) = chunk_start);
#line 384 "VectorModule.cs"
                {
#line 384 "VectorModule.cs"
                    int index = csharp2cuda_i32_add(chunk_start, 1);
                    while (true)
                    {
                        if (!(((index) < (chunk_end))))
                            break;
#line 385 "VectorModule.cs"
                        {
#line 386 "VectorModule.cs"
                            float current_x = (left_values)[index];
#line 387 "VectorModule.cs"
                            float current_y = (right_values)[index];
#line 388 "VectorModule.cs"
                            int position = index;
#line 389 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((position) > (chunk_start))))
                                    break;
#line 390 "VectorModule.cs"
                                {
#line 391 "VectorModule.cs"
                                    int previous_index = (index_source)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
#line 392 "VectorModule.cs"
                                    float previous_x = (left_values)[previous_index];
#line 393 "VectorModule.cs"
#line 393 "VectorModule.cs"
                                    bool csharp2cuda_temp_5;
#line 393 "VectorModule.cs"
                                    if (!(((current_x) < (previous_x))))
                                    {
#line 393 "VectorModule.cs"
                                        bool csharp2cuda_temp_6;
#line 393 "VectorModule.cs"
                                        if (((current_x) == (previous_x)))
                                        {
#line 393 "VectorModule.cs"
                                            float csharp2cuda_temp_7 = (right_values)[previous_index];
#line 393 "VectorModule.cs"
                                            csharp2cuda_temp_6 = ((current_y) < (csharp2cuda_temp_7));
                                        }
                                        else
                                        {
#line 393 "VectorModule.cs"
                                            csharp2cuda_temp_6 = false;
                                        }
#line 393 "VectorModule.cs"
                                        csharp2cuda_temp_5 = csharp2cuda_temp_6;
                                    }
                                    else
                                    {
#line 393 "VectorModule.cs"
                                        csharp2cuda_temp_5 = true;
                                    }
                                    if (csharp2cuda_temp_5)
#line 394 "VectorModule.cs"
                                    {
#line 395 "VectorModule.cs"
#line 395 "VectorModule.cs"
                                        int* csharp2cuda_temp_8 = &((index_source)[csharp2cuda_i32_mul(position, stride)]);
                                        (*(csharp2cuda_temp_8) = previous_index);
#line 396 "VectorModule.cs"
#line 396 "VectorModule.cs"
                                        int* csharp2cuda_temp_9 = &(position);
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_9));
                                    }
                                    else
#line 399 "VectorModule.cs"
                                    {
#line 400 "VectorModule.cs"
                                        break;
                                    }
                                }
                            }
#line 403 "VectorModule.cs"
#line 403 "VectorModule.cs"
                            int* csharp2cuda_temp_10 = &((index_source)[csharp2cuda_i32_mul(position, stride)]);
                            (*(csharp2cuda_temp_10) = index);
                        }
#line 384 "VectorModule.cs"
                        int* csharp2cuda_temp_4 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
                    }
                }
            }
#line 380 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(chunk_start);
#line 380 "VectorModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, run_width));
        }
    }
#line 406 "VectorModule.cs"
    if (((count) <= (run_width)))
    {
#line 407 "VectorModule.cs"
        return index_source;
    }
#line 408 "VectorModule.cs"
    int* source = index_source;
#line 409 "VectorModule.cs"
    int* target = index_target;
#line 410 "VectorModule.cs"
    {
#line 410 "VectorModule.cs"
        int width = run_width;
        while (true)
        {
#line 411 "VectorModule.cs"
            {
#line 412 "VectorModule.cs"
                int start = 0;
#line 413 "VectorModule.cs"
                while (true)
                {
                    if (!(((start) < (count))))
                        break;
#line 414 "VectorModule.cs"
                    {
#line 415 "VectorModule.cs"
                        int remaining = csharp2cuda_i32_sub(count, start);
#line 416 "VectorModule.cs"
                        int csharp2cuda_temp_13;
#line 416 "VectorModule.cs"
                        if (((width) < (remaining)))
                        {
#line 416 "VectorModule.cs"
                            csharp2cuda_temp_13 = csharp2cuda_i32_add(start, width);
                        }
                        else
                        {
#line 416 "VectorModule.cs"
                            csharp2cuda_temp_13 = count;
                        }
#line 416 "VectorModule.cs"
                        int middle = csharp2cuda_temp_13;
#line 417 "VectorModule.cs"
                        int csharp2cuda_temp_14;
#line 417 "VectorModule.cs"
                        if (((width) > (csharp2cuda_i32_sub(2147483647, width))))
                        {
#line 417 "VectorModule.cs"
                            csharp2cuda_temp_14 = 2147483647;
                        }
                        else
                        {
#line 417 "VectorModule.cs"
                            csharp2cuda_temp_14 = csharp2cuda_i32_add(width, width);
                        }
#line 417 "VectorModule.cs"
                        int pair_width = csharp2cuda_temp_14;
#line 418 "VectorModule.cs"
                        int csharp2cuda_temp_15;
#line 418 "VectorModule.cs"
                        if (((pair_width) < (remaining)))
                        {
#line 418 "VectorModule.cs"
                            csharp2cuda_temp_15 = csharp2cuda_i32_add(start, pair_width);
                        }
                        else
                        {
#line 418 "VectorModule.cs"
                            csharp2cuda_temp_15 = count;
                        }
#line 418 "VectorModule.cs"
                        int end = csharp2cuda_temp_15;
#line 419 "VectorModule.cs"
                        int left = start;
#line 420 "VectorModule.cs"
                        int right = middle;
#line 421 "VectorModule.cs"
                        int position = start;
#line 422 "VectorModule.cs"
                        while (true)
                        {
#line 422 "VectorModule.cs"
                            bool csharp2cuda_temp_16;
#line 422 "VectorModule.cs"
                            if (((left) < (middle)))
                            {
#line 422 "VectorModule.cs"
                                csharp2cuda_temp_16 = ((right) < (end));
                            }
                            else
                            {
#line 422 "VectorModule.cs"
                                csharp2cuda_temp_16 = false;
                            }
                            if (!(csharp2cuda_temp_16))
                                break;
#line 423 "VectorModule.cs"
                            {
#line 424 "VectorModule.cs"
                                int left_index = (source)[csharp2cuda_i32_mul(left, stride)];
#line 425 "VectorModule.cs"
                                int right_index = (source)[csharp2cuda_i32_mul(right, stride)];
#line 426 "VectorModule.cs"
                                float left_x = (left_values)[left_index];
#line 427 "VectorModule.cs"
                                float right_x = (left_values)[right_index];
#line 428 "VectorModule.cs"
                                bool csharp2cuda_temp_17;
#line 428 "VectorModule.cs"
                                if (!(((right_x) < (left_x))))
                                {
#line 429 "VectorModule.cs"
                                    bool csharp2cuda_temp_18;
#line 429 "VectorModule.cs"
                                    if (((right_x) == (left_x)))
                                    {
#line 429 "VectorModule.cs"
                                        float csharp2cuda_temp_19 = (right_values)[right_index];
#line 429 "VectorModule.cs"
                                        float csharp2cuda_temp_20 = (right_values)[left_index];
#line 429 "VectorModule.cs"
                                        csharp2cuda_temp_18 = ((csharp2cuda_temp_19) < (csharp2cuda_temp_20));
                                    }
                                    else
                                    {
#line 429 "VectorModule.cs"
                                        csharp2cuda_temp_18 = false;
                                    }
#line 428 "VectorModule.cs"
                                    csharp2cuda_temp_17 = csharp2cuda_temp_18;
                                }
                                else
                                {
#line 428 "VectorModule.cs"
                                    csharp2cuda_temp_17 = true;
                                }
#line 428 "VectorModule.cs"
                                bool take_right = csharp2cuda_temp_17;
#line 430 "VectorModule.cs"
#line 430 "VectorModule.cs"
                                int* csharp2cuda_temp_21 = &(position);
#line 430 "VectorModule.cs"
                                int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 430 "VectorModule.cs"
                                int* csharp2cuda_temp_23 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_22, stride)]);
#line 430 "VectorModule.cs"
                                int csharp2cuda_temp_24;
#line 430 "VectorModule.cs"
                                if (take_right)
                                {
#line 431 "VectorModule.cs"
                                    int* csharp2cuda_temp_25 = &(right);
#line 431 "VectorModule.cs"
                                    int csharp2cuda_temp_26 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_25));
#line 430 "VectorModule.cs"
                                    csharp2cuda_temp_24 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_26, stride)];
                                }
                                else
                                {
#line 432 "VectorModule.cs"
                                    int* csharp2cuda_temp_27 = &(left);
#line 432 "VectorModule.cs"
                                    int csharp2cuda_temp_28 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 430 "VectorModule.cs"
                                    csharp2cuda_temp_24 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_28, stride)];
                                }
                                (*(csharp2cuda_temp_23) = csharp2cuda_temp_24);
                            }
                        }
#line 434 "VectorModule.cs"
                        while (true)
                        {
                            if (!(((left) < (middle))))
                                break;
#line 435 "VectorModule.cs"
#line 435 "VectorModule.cs"
                            int* csharp2cuda_temp_29 = &(position);
#line 435 "VectorModule.cs"
                            int csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
#line 435 "VectorModule.cs"
                            int* csharp2cuda_temp_31 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_30, stride)]);
#line 435 "VectorModule.cs"
                            int* csharp2cuda_temp_32 = &(left);
#line 435 "VectorModule.cs"
                            int csharp2cuda_temp_33 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_32));
#line 435 "VectorModule.cs"
                            int csharp2cuda_temp_34 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_33, stride)];
                            (*(csharp2cuda_temp_31) = csharp2cuda_temp_34);
                        }
#line 436 "VectorModule.cs"
                        while (true)
                        {
                            if (!(((right) < (end))))
                                break;
#line 437 "VectorModule.cs"
#line 437 "VectorModule.cs"
                            int* csharp2cuda_temp_35 = &(position);
#line 437 "VectorModule.cs"
                            int csharp2cuda_temp_36 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
#line 437 "VectorModule.cs"
                            int* csharp2cuda_temp_37 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_36, stride)]);
#line 437 "VectorModule.cs"
                            int* csharp2cuda_temp_38 = &(right);
#line 437 "VectorModule.cs"
                            int csharp2cuda_temp_39 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
#line 437 "VectorModule.cs"
                            int csharp2cuda_temp_40 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_39, stride)];
                            (*(csharp2cuda_temp_37) = csharp2cuda_temp_40);
                        }
#line 438 "VectorModule.cs"
#line 438 "VectorModule.cs"
                        int* csharp2cuda_temp_41 = &(start);
                        (*(csharp2cuda_temp_41) = end);
                    }
                }
#line 440 "VectorModule.cs"
                int* sorted = target;
#line 441 "VectorModule.cs"
#line 441 "VectorModule.cs"
                int** csharp2cuda_temp_42 = &(target);
                (*(csharp2cuda_temp_42) = source);
#line 442 "VectorModule.cs"
#line 442 "VectorModule.cs"
                int** csharp2cuda_temp_43 = &(source);
                (*(csharp2cuda_temp_43) = sorted);
#line 443 "VectorModule.cs"
                if (((width) >= (csharp2cuda_i32_sub(count, width))))
                {
#line 444 "VectorModule.cs"
                    break;
                }
            }
#line 410 "VectorModule.cs"
            int* csharp2cuda_temp_11 = &(width);
#line 410 "VectorModule.cs"
            int csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
            (*(csharp2cuda_temp_11) = csharp2cuda_i32_add(csharp2cuda_temp_12, width));
        }
    }
#line 446 "VectorModule.cs"
    return source;
}

#line 273 "VectorModule.cs"
__device__ void mathblocks_stable_sort_into(
    const float* values,
    int count,
    float* result,
    float* buffer,
    bool descending)
#line 280 "VectorModule.cs"
{
#line 281 "VectorModule.cs"
    {
#line 281 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 282 "VectorModule.cs"
#line 282 "VectorModule.cs"
            float* csharp2cuda_temp_1 = &((result)[index]);
#line 282 "VectorModule.cs"
            float csharp2cuda_temp_2 = (values)[index];
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 281 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 283 "VectorModule.cs"
    float* sorted = mathblocks_stable_merge_sort(result, buffer, count, descending);
#line 284 "VectorModule.cs"
    if (((((void*)(sorted))) != (((void*)(result)))))
    {
#line 285 "VectorModule.cs"
        {
#line 285 "VectorModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 286 "VectorModule.cs"
#line 286 "VectorModule.cs"
                float* csharp2cuda_temp_4 = &((result)[index]);
#line 286 "VectorModule.cs"
                float csharp2cuda_temp_5 = (sorted)[index];
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 285 "VectorModule.cs"
                int* csharp2cuda_temp_3 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
            }
        }
    }
}

#line 583 "VectorModule.cs"
__device__ bool mathblocks_vector_arg_extreme_value(
    const float* values,
    int count,
    bool maximum,
    float* value)
#line 589 "VectorModule.cs"
{
#line 591 "VectorModule.cs"
    if (((count) <= (0)))
#line 592 "VectorModule.cs"
    {
#line 593 "VectorModule.cs"
#line 593 "VectorModule.cs"
        float* csharp2cuda_temp_0 = value;
        (*(csharp2cuda_temp_0) = 0.0f);
#line 594 "VectorModule.cs"
        return true;
    }
#line 596 "VectorModule.cs"
    int selected = 0;
#line 597 "VectorModule.cs"
    {
#line 597 "VectorModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 598 "VectorModule.cs"
#line 598 "VectorModule.cs"
            bool csharp2cuda_temp_2;
#line 598 "VectorModule.cs"
            if (maximum)
            {
#line 598 "VectorModule.cs"
                float csharp2cuda_temp_3 = (values)[index];
#line 598 "VectorModule.cs"
                float csharp2cuda_temp_4 = (values)[selected];
#line 598 "VectorModule.cs"
                csharp2cuda_temp_2 = ((csharp2cuda_temp_3) > (csharp2cuda_temp_4));
            }
            else
            {
#line 598 "VectorModule.cs"
                float csharp2cuda_temp_5 = (values)[index];
#line 598 "VectorModule.cs"
                float csharp2cuda_temp_6 = (values)[selected];
#line 598 "VectorModule.cs"
                csharp2cuda_temp_2 = ((csharp2cuda_temp_5) < (csharp2cuda_temp_6));
            }
            if (csharp2cuda_temp_2)
            {
#line 598 "VectorModule.cs"
#line 598 "VectorModule.cs"
                int* csharp2cuda_temp_7 = &(selected);
                (*(csharp2cuda_temp_7) = index);
            }
#line 597 "VectorModule.cs"
            int* csharp2cuda_temp_1 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 599 "VectorModule.cs"
#line 599 "VectorModule.cs"
    float* csharp2cuda_temp_8 = value;
    (*(csharp2cuda_temp_8) = ((float)(selected)));
#line 600 "VectorModule.cs"
    return true;
}

#line 1321 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 1327 "VectorModule.cs"
{
#line 1328 "VectorModule.cs"
    mathblocks_vector_phase(opcode, inputs, input_count, output, 0, threadIdx.x, blockDim.x);
}

#line 560 "VectorModule.cs"
__device__ bool mathblocks_vector_geometric_mean_value(
    const float* values,
    int count,
    float* logarithms,
    float* value)
#line 566 "VectorModule.cs"
{
#line 567 "VectorModule.cs"
    if (((count) <= (0)))
    {
#line 568 "VectorModule.cs"
        return false;
    }
#line 569 "VectorModule.cs"
    bool finite = true;
#line 570 "VectorModule.cs"
    {
#line 570 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 571 "VectorModule.cs"
            {
#line 572 "VectorModule.cs"
#line 572 "VectorModule.cs"
                float* csharp2cuda_temp_1 = &((logarithms)[index]);
#line 572 "VectorModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
                (*(csharp2cuda_temp_1) = mathblocks_natural_logarithm(csharp2cuda_temp_2));
#line 573 "VectorModule.cs"
#line 573 "VectorModule.cs"
                float csharp2cuda_temp_3 = (logarithms)[index];
                if ((!(isfinite(csharp2cuda_temp_3))))
                {
#line 574 "VectorModule.cs"
#line 574 "VectorModule.cs"
                    bool* csharp2cuda_temp_4 = &(finite);
                    (*(csharp2cuda_temp_4) = false);
                }
            }
#line 570 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 576 "VectorModule.cs"
    if ((!(finite)))
    {
#line 577 "VectorModule.cs"
        return false;
    }
#line 578 "VectorModule.cs"
#line 578 "VectorModule.cs"
    float* csharp2cuda_temp_5 = value;
#line 578 "VectorModule.cs"
    float csharp2cuda_temp_6 = mathblocks_compensated_sum(logarithms, count);
#line 578 "VectorModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(csharp2cuda_temp_6, ((float)(count)));
    (*(csharp2cuda_temp_5) = mathblocks_exponential(csharp2cuda_temp_7));
#line 579 "VectorModule.cs"
#line 579 "VectorModule.cs"
    float csharp2cuda_temp_8 = *(value);
    return isfinite(csharp2cuda_temp_8);
}

#line 668 "VectorModule.cs"
__device__ void mathblocks_vector_phase(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int phase,
    int row_start,
    int row_stride)
#line 677 "VectorModule.cs"
{
#line 683 "VectorModule.cs"
    bool csharp2cuda_temp_0;
#line 683 "VectorModule.cs"
    if (!(((phase) == (0))))
    {
#line 683 "VectorModule.cs"
        csharp2cuda_temp_0 = ((phase) == (1));
    }
    else
    {
#line 683 "VectorModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 683 "VectorModule.cs"
    int csharp2cuda_temp_1;
#line 683 "VectorModule.cs"
    if (csharp2cuda_temp_0)
    {
#line 683 "VectorModule.cs"
        csharp2cuda_temp_1 = threadIdx.x;
    }
    else
    {
#line 683 "VectorModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_neg(1);
    }
#line 683 "VectorModule.cs"
    int thread = csharp2cuda_temp_1;
#line 684 "VectorModule.cs"
    int row = row_start;
#line 685 "VectorModule.cs"
    int threads = row_stride;
#line 686 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 686 "VectorModule.cs"
    if (((input_count) > (0)))
    {
#line 686 "VectorModule.cs"
        csharp2cuda_temp_2 = (inputs)[0];
    }
    else
    {
#line 686 "VectorModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 686 "VectorModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_2;
#line 687 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_3;
#line 687 "VectorModule.cs"
    if (((input_count) > (1)))
    {
#line 687 "VectorModule.cs"
        csharp2cuda_temp_3 = (inputs)[1];
    }
    else
    {
#line 687 "VectorModule.cs"
        csharp2cuda_temp_3 = ((MathBlockSlot*)(nullptr));
    }
#line 687 "VectorModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_3;
#line 688 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_4;
#line 688 "VectorModule.cs"
    if (((input_count) > (2)))
    {
#line 688 "VectorModule.cs"
        csharp2cuda_temp_4 = (inputs)[2];
    }
    else
    {
#line 688 "VectorModule.cs"
        csharp2cuda_temp_4 = ((MathBlockSlot*)(nullptr));
    }
#line 688 "VectorModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_4;
#line 690 "VectorModule.cs"
    if (((thread) == (0)))
#line 691 "VectorModule.cs"
    {
#line 692 "VectorModule.cs"
#line 692 "VectorModule.cs"
        float* csharp2cuda_temp_5 = &((output)->scalar_value);
        (*(csharp2cuda_temp_5) = 0.0f);
#line 693 "VectorModule.cs"
#line 693 "VectorModule.cs"
        int* csharp2cuda_temp_6 = &((output)->boolean_value);
        (*(csharp2cuda_temp_6) = 0);
#line 694 "VectorModule.cs"
#line 694 "VectorModule.cs"
        int* csharp2cuda_temp_7 = &((output)->rows);
        (*(csharp2cuda_temp_7) = 0);
#line 695 "VectorModule.cs"
#line 695 "VectorModule.cs"
        int* csharp2cuda_temp_8 = &((output)->count);
        (*(csharp2cuda_temp_8) = 0);
#line 696 "VectorModule.cs"
#line 696 "VectorModule.cs"
        int* csharp2cuda_temp_9 = &((output)->valid);
#line 696 "VectorModule.cs"
        bool csharp2cuda_temp_10;
#line 696 "VectorModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 696 "VectorModule.cs"
            csharp2cuda_temp_10 = (first)->valid;
        }
        else
        {
#line 696 "VectorModule.cs"
            csharp2cuda_temp_10 = true;
        }
        (*(csharp2cuda_temp_9) = csharp2cuda_temp_10);
#line 697 "VectorModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 698 "VectorModule.cs"
#line 698 "VectorModule.cs"
            int* csharp2cuda_temp_11 = &((output)->valid);
#line 698 "VectorModule.cs"
            bool csharp2cuda_temp_12 = (output)->valid;
#line 698 "VectorModule.cs"
            bool csharp2cuda_temp_13;
#line 698 "VectorModule.cs"
            if (csharp2cuda_temp_12)
            {
#line 698 "VectorModule.cs"
                csharp2cuda_temp_13 = (second)->valid;
            }
            else
            {
#line 698 "VectorModule.cs"
                csharp2cuda_temp_13 = false;
            }
            (*(csharp2cuda_temp_11) = csharp2cuda_temp_13);
        }
#line 699 "VectorModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 700 "VectorModule.cs"
#line 700 "VectorModule.cs"
            int* csharp2cuda_temp_14 = &((output)->valid);
#line 700 "VectorModule.cs"
            bool csharp2cuda_temp_15 = (output)->valid;
#line 700 "VectorModule.cs"
            bool csharp2cuda_temp_16;
#line 700 "VectorModule.cs"
            if (csharp2cuda_temp_15)
            {
#line 700 "VectorModule.cs"
                csharp2cuda_temp_16 = (third)->valid;
            }
            else
            {
#line 700 "VectorModule.cs"
                csharp2cuda_temp_16 = false;
            }
            (*(csharp2cuda_temp_14) = csharp2cuda_temp_16);
        }
    }
#line 702 "VectorModule.cs"
    mathblocks_vector_sync(phase);
#line 703 "VectorModule.cs"
#line 703 "VectorModule.cs"
    bool csharp2cuda_temp_17 = (output)->valid;
    if ((!(csharp2cuda_temp_17)))
    {
#line 704 "VectorModule.cs"
        return;
    }
#line 708 "VectorModule.cs"
    int csharp2cuda_temp_18;
#line 708 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 708 "VectorModule.cs"
        csharp2cuda_temp_18 = 0;
    }
    else
    {
#line 708 "VectorModule.cs"
        csharp2cuda_temp_18 = (first)->count;
    }
#line 708 "VectorModule.cs"
    int first_count = csharp2cuda_temp_18;
#line 709 "VectorModule.cs"
    int csharp2cuda_temp_19;
#line 709 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 709 "VectorModule.cs"
        csharp2cuda_temp_19 = 0;
    }
    else
    {
#line 709 "VectorModule.cs"
        csharp2cuda_temp_19 = (second)->count;
    }
#line 709 "VectorModule.cs"
    int second_count = csharp2cuda_temp_19;
#line 710 "VectorModule.cs"
    float csharp2cuda_temp_20;
#line 710 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 710 "VectorModule.cs"
        csharp2cuda_temp_20 = 0.0f;
    }
    else
    {
#line 710 "VectorModule.cs"
        csharp2cuda_temp_20 = (first)->scalar_value;
    }
#line 710 "VectorModule.cs"
    float first_scalar = csharp2cuda_temp_20;
#line 711 "VectorModule.cs"
    float csharp2cuda_temp_21;
#line 711 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 711 "VectorModule.cs"
        csharp2cuda_temp_21 = 0.0f;
    }
    else
    {
#line 711 "VectorModule.cs"
        csharp2cuda_temp_21 = (second)->scalar_value;
    }
#line 711 "VectorModule.cs"
    float second_scalar = csharp2cuda_temp_21;
#line 712 "VectorModule.cs"
    float* csharp2cuda_temp_22;
#line 712 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 712 "VectorModule.cs"
        csharp2cuda_temp_22 = ((float*)(nullptr));
    }
    else
    {
#line 712 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_23 = (first)->data_pointer;
#line 712 "VectorModule.cs"
        csharp2cuda_temp_22 = ((float*)(csharp2cuda_temp_23));
    }
#line 712 "VectorModule.cs"
    const float* a = csharp2cuda_temp_22;
#line 713 "VectorModule.cs"
    float* csharp2cuda_temp_24;
#line 713 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 713 "VectorModule.cs"
        csharp2cuda_temp_24 = ((float*)(nullptr));
    }
    else
    {
#line 713 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_25 = (second)->data_pointer;
#line 713 "VectorModule.cs"
        csharp2cuda_temp_24 = ((float*)(csharp2cuda_temp_25));
    }
#line 713 "VectorModule.cs"
    const float* b = csharp2cuda_temp_24;
#line 714 "VectorModule.cs"
    float* csharp2cuda_temp_26;
#line 714 "VectorModule.cs"
    if (((((void*)(third))) == (((void*)(nullptr)))))
    {
#line 714 "VectorModule.cs"
        csharp2cuda_temp_26 = ((float*)(nullptr));
    }
    else
    {
#line 714 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_27 = (third)->data_pointer;
#line 714 "VectorModule.cs"
        csharp2cuda_temp_26 = ((float*)(csharp2cuda_temp_27));
    }
#line 714 "VectorModule.cs"
    const float* c = csharp2cuda_temp_26;
#line 715 "VectorModule.cs"
    int* csharp2cuda_temp_28;
#line 715 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 715 "VectorModule.cs"
        csharp2cuda_temp_28 = ((int*)(nullptr));
    }
    else
    {
#line 715 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_29 = (first)->data_pointer;
#line 715 "VectorModule.cs"
        csharp2cuda_temp_28 = ((int*)(csharp2cuda_temp_29));
    }
#line 715 "VectorModule.cs"
    const int* boolean_a = csharp2cuda_temp_28;
#line 716 "VectorModule.cs"
    int* csharp2cuda_temp_30;
#line 716 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 716 "VectorModule.cs"
        csharp2cuda_temp_30 = ((int*)(nullptr));
    }
    else
    {
#line 716 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_31 = (second)->data_pointer;
#line 716 "VectorModule.cs"
        csharp2cuda_temp_30 = ((int*)(csharp2cuda_temp_31));
    }
#line 716 "VectorModule.cs"
    const int* boolean_b = csharp2cuda_temp_30;
#line 717 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_32 = (output)->data_pointer;
#line 717 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_33;
#line 717 "VectorModule.cs"
    if (((csharp2cuda_temp_32) != (((unsigned long long)(0)))))
    {
#line 717 "VectorModule.cs"
        csharp2cuda_temp_33 = (output)->data_pointer;
    }
    else
    {
#line 717 "VectorModule.cs"
        csharp2cuda_temp_33 = (output)->scratch_pointer;
    }
#line 717 "VectorModule.cs"
    float* result = ((float*)(csharp2cuda_temp_33));
#line 720 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_34 = (output)->data_pointer;
#line 720 "VectorModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_34));
#line 722 "VectorModule.cs"
    switch (opcode)
    {
#line 724 "VectorModule.cs"
        case 0:
#line 725 "VectorModule.cs"
#line 725 "VectorModule.cs"
            int csharp2cuda_temp_35 = (first)->count;
#line 725 "VectorModule.cs"
            bool csharp2cuda_temp_36 = mathblocks_set_vector_shape(output, csharp2cuda_temp_35, thread);
            if ((!(csharp2cuda_temp_36)))
            {
#line 726 "VectorModule.cs"
                break;
            }
#line 727 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 728 "VectorModule.cs"
            {
#line 728 "VectorModule.cs"
                bool csharp2cuda_temp_37 = (output)->valid;
#line 728 "VectorModule.cs"
                int csharp2cuda_temp_38;
#line 728 "VectorModule.cs"
                if (csharp2cuda_temp_37)
                {
#line 728 "VectorModule.cs"
                    csharp2cuda_temp_38 = row;
                }
                else
                {
#line 728 "VectorModule.cs"
                    csharp2cuda_temp_38 = 2147483647;
                }
#line 728 "VectorModule.cs"
                int index = csharp2cuda_temp_38;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 729 "VectorModule.cs"
                    {
#line 732 "VectorModule.cs"
                        float csharp2cuda_temp_41 = (a)[index];
#line 732 "VectorModule.cs"
                        float value = fabsf(csharp2cuda_temp_41);
#line 733 "VectorModule.cs"
#line 733 "VectorModule.cs"
                        float* csharp2cuda_temp_42 = &((result)[index]);
                        (*(csharp2cuda_temp_42) = value);
#line 734 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 734 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 728 "VectorModule.cs"
                    int* csharp2cuda_temp_39 = &(index);
#line 728 "VectorModule.cs"
                    int csharp2cuda_temp_40 = *(csharp2cuda_temp_39);
                    (*(csharp2cuda_temp_39) = csharp2cuda_i32_add(csharp2cuda_temp_40, threads));
                }
            }
#line 736 "VectorModule.cs"
            break;
#line 737 "VectorModule.cs"
        case 1:
#line 738 "VectorModule.cs"
#line 738 "VectorModule.cs"
            int csharp2cuda_temp_43 = (first)->count;
#line 738 "VectorModule.cs"
            bool csharp2cuda_temp_44 = mathblocks_set_vector_shape(output, csharp2cuda_temp_43, thread);
            if ((!(csharp2cuda_temp_44)))
            {
#line 739 "VectorModule.cs"
                break;
            }
#line 740 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 741 "VectorModule.cs"
            {
#line 741 "VectorModule.cs"
                bool csharp2cuda_temp_45 = (output)->valid;
#line 741 "VectorModule.cs"
                int csharp2cuda_temp_46;
#line 741 "VectorModule.cs"
                if (csharp2cuda_temp_45)
                {
#line 741 "VectorModule.cs"
                    csharp2cuda_temp_46 = row;
                }
                else
                {
#line 741 "VectorModule.cs"
                    csharp2cuda_temp_46 = 2147483647;
                }
#line 741 "VectorModule.cs"
                int index = csharp2cuda_temp_46;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 742 "VectorModule.cs"
                    {
#line 743 "VectorModule.cs"
#line 743 "VectorModule.cs"
                        float* csharp2cuda_temp_49 = &((result)[index]);
#line 743 "VectorModule.cs"
                        float csharp2cuda_temp_50 = (a)[index];
                        (*(csharp2cuda_temp_49) = __fadd_rn(csharp2cuda_temp_50, second_scalar));
#line 744 "VectorModule.cs"
#line 744 "VectorModule.cs"
                        float csharp2cuda_temp_51 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_51))))
                        {
#line 744 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 741 "VectorModule.cs"
                    int* csharp2cuda_temp_47 = &(index);
#line 741 "VectorModule.cs"
                    int csharp2cuda_temp_48 = *(csharp2cuda_temp_47);
                    (*(csharp2cuda_temp_47) = csharp2cuda_i32_add(csharp2cuda_temp_48, threads));
                }
            }
#line 746 "VectorModule.cs"
            break;
#line 747 "VectorModule.cs"
        case 2:
        case 9:
        case 26:
        case 47:
#line 751 "VectorModule.cs"
#line 751 "VectorModule.cs"
            int csharp2cuda_temp_52 = (first)->count;
#line 751 "VectorModule.cs"
            int csharp2cuda_temp_53 = (second)->count;
            if (((csharp2cuda_temp_52) != (csharp2cuda_temp_53)))
#line 752 "VectorModule.cs"
            {
#line 753 "VectorModule.cs"
                if (((thread) == (0)))
                {
#line 753 "VectorModule.cs"
#line 753 "VectorModule.cs"
                    int* csharp2cuda_temp_54 = &((output)->valid);
                    (*(csharp2cuda_temp_54) = 0);
                }
#line 754 "VectorModule.cs"
                break;
            }
#line 756 "VectorModule.cs"
#line 756 "VectorModule.cs"
            int csharp2cuda_temp_55 = (first)->count;
#line 756 "VectorModule.cs"
            bool csharp2cuda_temp_56 = mathblocks_set_vector_shape(output, csharp2cuda_temp_55, thread);
            if ((!(csharp2cuda_temp_56)))
            {
#line 757 "VectorModule.cs"
                break;
            }
#line 758 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 759 "VectorModule.cs"
            {
#line 759 "VectorModule.cs"
                bool csharp2cuda_temp_57 = (output)->valid;
#line 759 "VectorModule.cs"
                int csharp2cuda_temp_58;
#line 759 "VectorModule.cs"
                if (csharp2cuda_temp_57)
                {
#line 759 "VectorModule.cs"
                    csharp2cuda_temp_58 = row;
                }
                else
                {
#line 759 "VectorModule.cs"
                    csharp2cuda_temp_58 = 2147483647;
                }
#line 759 "VectorModule.cs"
                int index = csharp2cuda_temp_58;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 760 "VectorModule.cs"
                    {
#line 761 "VectorModule.cs"
                        float csharp2cuda_temp_61;
#line 761 "VectorModule.cs"
                        if (((opcode) == (2)))
                        {
#line 761 "VectorModule.cs"
                            float csharp2cuda_temp_62 = (a)[index];
#line 761 "VectorModule.cs"
                            float csharp2cuda_temp_63 = (b)[index];
#line 761 "VectorModule.cs"
                            csharp2cuda_temp_61 = __fadd_rn(csharp2cuda_temp_62, csharp2cuda_temp_63);
                        }
                        else
                        {
#line 762 "VectorModule.cs"
                            float csharp2cuda_temp_64;
#line 762 "VectorModule.cs"
                            if (((opcode) == (9)))
                            {
#line 762 "VectorModule.cs"
                                float csharp2cuda_temp_65 = (a)[index];
#line 762 "VectorModule.cs"
                                float csharp2cuda_temp_66 = (b)[index];
#line 762 "VectorModule.cs"
                                csharp2cuda_temp_64 = __fdiv_rn(csharp2cuda_temp_65, csharp2cuda_temp_66);
                            }
                            else
                            {
#line 763 "VectorModule.cs"
                                float csharp2cuda_temp_67;
#line 763 "VectorModule.cs"
                                if (((opcode) == (26)))
                                {
#line 763 "VectorModule.cs"
                                    float csharp2cuda_temp_68 = (a)[index];
#line 763 "VectorModule.cs"
                                    float csharp2cuda_temp_69 = (b)[index];
#line 763 "VectorModule.cs"
                                    csharp2cuda_temp_67 = __fmul_rn(csharp2cuda_temp_68, csharp2cuda_temp_69);
                                }
                                else
                                {
#line 764 "VectorModule.cs"
                                    float csharp2cuda_temp_70 = (a)[index];
#line 764 "VectorModule.cs"
                                    float csharp2cuda_temp_71 = (b)[index];
#line 763 "VectorModule.cs"
                                    csharp2cuda_temp_67 = __fsub_rn(csharp2cuda_temp_70, csharp2cuda_temp_71);
                                }
#line 762 "VectorModule.cs"
                                csharp2cuda_temp_64 = csharp2cuda_temp_67;
                            }
#line 761 "VectorModule.cs"
                            csharp2cuda_temp_61 = csharp2cuda_temp_64;
                        }
#line 761 "VectorModule.cs"
                        float value = csharp2cuda_temp_61;
#line 765 "VectorModule.cs"
#line 765 "VectorModule.cs"
                        float* csharp2cuda_temp_72 = &((result)[index]);
                        (*(csharp2cuda_temp_72) = value);
#line 768 "VectorModule.cs"
#line 768 "VectorModule.cs"
                        bool csharp2cuda_temp_73;
#line 768 "VectorModule.cs"
                        if (((opcode) == (9)))
                        {
#line 768 "VectorModule.cs"
                            float csharp2cuda_temp_74 = (b)[index];
#line 768 "VectorModule.cs"
                            csharp2cuda_temp_73 = (!(isfinite(csharp2cuda_temp_74)));
                        }
                        else
                        {
#line 768 "VectorModule.cs"
                            csharp2cuda_temp_73 = false;
                        }
#line 768 "VectorModule.cs"
                        bool csharp2cuda_temp_75;
#line 768 "VectorModule.cs"
                        if (!(csharp2cuda_temp_73))
                        {
#line 768 "VectorModule.cs"
                            csharp2cuda_temp_75 = (!(isfinite(value)));
                        }
                        else
                        {
#line 768 "VectorModule.cs"
                            csharp2cuda_temp_75 = true;
                        }
                        if (csharp2cuda_temp_75)
                        {
#line 769 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 759 "VectorModule.cs"
                    int* csharp2cuda_temp_59 = &(index);
#line 759 "VectorModule.cs"
                    int csharp2cuda_temp_60 = *(csharp2cuda_temp_59);
                    (*(csharp2cuda_temp_59) = csharp2cuda_i32_add(csharp2cuda_temp_60, threads));
                }
            }
#line 771 "VectorModule.cs"
            break;
#line 772 "VectorModule.cs"
        case 3:
#line 773 "VectorModule.cs"
#line 773 "VectorModule.cs"
            int csharp2cuda_temp_76 = (first)->count;
#line 773 "VectorModule.cs"
            bool csharp2cuda_temp_77 = mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_76, 1), thread);
            if ((!(csharp2cuda_temp_77)))
            {
#line 774 "VectorModule.cs"
                break;
            }
#line 775 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 776 "VectorModule.cs"
            {
#line 776 "VectorModule.cs"
                bool csharp2cuda_temp_78 = (output)->valid;
#line 776 "VectorModule.cs"
                int csharp2cuda_temp_79;
#line 776 "VectorModule.cs"
                if (csharp2cuda_temp_78)
                {
#line 776 "VectorModule.cs"
                    csharp2cuda_temp_79 = row;
                }
                else
                {
#line 776 "VectorModule.cs"
                    csharp2cuda_temp_79 = 2147483647;
                }
#line 776 "VectorModule.cs"
                int index = csharp2cuda_temp_79;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 777 "VectorModule.cs"
                    {
#line 778 "VectorModule.cs"
#line 778 "VectorModule.cs"
                        float* csharp2cuda_temp_82 = &((result)[index]);
#line 778 "VectorModule.cs"
                        float csharp2cuda_temp_83 = (a)[index];
                        (*(csharp2cuda_temp_82) = csharp2cuda_temp_83);
#line 779 "VectorModule.cs"
#line 779 "VectorModule.cs"
                        float csharp2cuda_temp_84 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_84))))
                        {
#line 779 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 776 "VectorModule.cs"
                    int* csharp2cuda_temp_80 = &(index);
#line 776 "VectorModule.cs"
                    int csharp2cuda_temp_81 = *(csharp2cuda_temp_80);
                    (*(csharp2cuda_temp_80) = csharp2cuda_i32_add(csharp2cuda_temp_81, threads));
                }
            }
#line 781 "VectorModule.cs"
#line 781 "VectorModule.cs"
            bool csharp2cuda_temp_85;
#line 781 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 781 "VectorModule.cs"
                csharp2cuda_temp_85 = (output)->valid;
            }
            else
            {
#line 781 "VectorModule.cs"
                csharp2cuda_temp_85 = false;
            }
            if (csharp2cuda_temp_85)
#line 782 "VectorModule.cs"
            {
#line 783 "VectorModule.cs"
#line 783 "VectorModule.cs"
                int csharp2cuda_temp_86 = (first)->count;
#line 783 "VectorModule.cs"
                float* csharp2cuda_temp_87 = &((result)[csharp2cuda_temp_86]);
#line 783 "VectorModule.cs"
                float csharp2cuda_temp_88 = (second)->scalar_value;
                (*(csharp2cuda_temp_87) = csharp2cuda_temp_88);
#line 784 "VectorModule.cs"
#line 784 "VectorModule.cs"
                float csharp2cuda_temp_89 = (second)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_89))))
                {
#line 784 "VectorModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 786 "VectorModule.cs"
            break;
#line 787 "VectorModule.cs"
        case 4:
        case 5:
#line 789 "VectorModule.cs"
#line 789 "VectorModule.cs"
            bool csharp2cuda_temp_90;
#line 789 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 790 "VectorModule.cs"
                int csharp2cuda_temp_91 = (first)->count;
#line 790 "VectorModule.cs"
                float* csharp2cuda_temp_92 = &((output)->scalar_value);
#line 790 "VectorModule.cs"
                bool csharp2cuda_temp_93 = mathblocks_vector_arg_extreme_value(a, csharp2cuda_temp_91, ((opcode) == (4)), csharp2cuda_temp_92);
#line 789 "VectorModule.cs"
                csharp2cuda_temp_90 = (!(csharp2cuda_temp_93));
            }
            else
            {
#line 789 "VectorModule.cs"
                csharp2cuda_temp_90 = false;
            }
            if (csharp2cuda_temp_90)
            {
#line 791 "VectorModule.cs"
#line 791 "VectorModule.cs"
                int* csharp2cuda_temp_94 = &((output)->valid);
                (*(csharp2cuda_temp_94) = 0);
            }
#line 792 "VectorModule.cs"
            break;
#line 793 "VectorModule.cs"
        case 6:
#line 794 "VectorModule.cs"
            {
#line 795 "VectorModule.cs"
                int csharp2cuda_temp_95 = (first)->count;
#line 795 "VectorModule.cs"
                int csharp2cuda_temp_96 = (second)->count;
#line 795 "VectorModule.cs"
                long long total = csharp2cuda_i64_add(((long long)(csharp2cuda_temp_95)), ((long long)(csharp2cuda_temp_96)));
#line 796 "VectorModule.cs"
#line 796 "VectorModule.cs"
                int csharp2cuda_temp_97;
#line 796 "VectorModule.cs"
                if (((total) > (2147483647LL)))
                {
#line 796 "VectorModule.cs"
                    csharp2cuda_temp_97 = 2147483647;
                }
                else
                {
#line 796 "VectorModule.cs"
                    csharp2cuda_temp_97 = csharp2cuda_i32_from_bits(total);
                }
#line 796 "VectorModule.cs"
                bool csharp2cuda_temp_98 = mathblocks_set_vector_shape(output, csharp2cuda_temp_97, thread);
                if ((!(csharp2cuda_temp_98)))
                {
#line 797 "VectorModule.cs"
                    break;
                }
#line 798 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 799 "VectorModule.cs"
                {
#line 799 "VectorModule.cs"
                    bool csharp2cuda_temp_99 = (output)->valid;
#line 799 "VectorModule.cs"
                    int csharp2cuda_temp_100;
#line 799 "VectorModule.cs"
                    if (csharp2cuda_temp_99)
                    {
#line 799 "VectorModule.cs"
                        csharp2cuda_temp_100 = row;
                    }
                    else
                    {
#line 799 "VectorModule.cs"
                        csharp2cuda_temp_100 = 2147483647;
                    }
#line 799 "VectorModule.cs"
                    int index = csharp2cuda_temp_100;
                    while (true)
                    {
                        if (!(((index) < (first_count))))
                            break;
#line 800 "VectorModule.cs"
                        {
#line 801 "VectorModule.cs"
#line 801 "VectorModule.cs"
                            float* csharp2cuda_temp_103 = &((result)[index]);
#line 801 "VectorModule.cs"
                            float csharp2cuda_temp_104 = (a)[index];
                            (*(csharp2cuda_temp_103) = csharp2cuda_temp_104);
#line 802 "VectorModule.cs"
#line 802 "VectorModule.cs"
                            float csharp2cuda_temp_105 = (a)[index];
                            if ((!(isfinite(csharp2cuda_temp_105))))
                            {
#line 802 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 799 "VectorModule.cs"
                        int* csharp2cuda_temp_101 = &(index);
#line 799 "VectorModule.cs"
                        int csharp2cuda_temp_102 = *(csharp2cuda_temp_101);
                        (*(csharp2cuda_temp_101) = csharp2cuda_i32_add(csharp2cuda_temp_102, threads));
                    }
                }
#line 804 "VectorModule.cs"
                {
#line 804 "VectorModule.cs"
                    bool csharp2cuda_temp_106 = (output)->valid;
#line 804 "VectorModule.cs"
                    int csharp2cuda_temp_107;
#line 804 "VectorModule.cs"
                    if (csharp2cuda_temp_106)
                    {
#line 804 "VectorModule.cs"
                        csharp2cuda_temp_107 = row;
                    }
                    else
                    {
#line 804 "VectorModule.cs"
                        csharp2cuda_temp_107 = 2147483647;
                    }
#line 804 "VectorModule.cs"
                    int index = csharp2cuda_temp_107;
                    while (true)
                    {
                        if (!(((index) < (second_count))))
                            break;
#line 805 "VectorModule.cs"
                        {
#line 806 "VectorModule.cs"
#line 806 "VectorModule.cs"
                            float* csharp2cuda_temp_110 = &((result)[csharp2cuda_i32_add(first_count, index)]);
#line 806 "VectorModule.cs"
                            float csharp2cuda_temp_111 = (b)[index];
                            (*(csharp2cuda_temp_110) = csharp2cuda_temp_111);
#line 807 "VectorModule.cs"
#line 807 "VectorModule.cs"
                            float csharp2cuda_temp_112 = (b)[index];
                            if ((!(isfinite(csharp2cuda_temp_112))))
                            {
#line 807 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 804 "VectorModule.cs"
                        int* csharp2cuda_temp_108 = &(index);
#line 804 "VectorModule.cs"
                        int csharp2cuda_temp_109 = *(csharp2cuda_temp_108);
                        (*(csharp2cuda_temp_108) = csharp2cuda_i32_add(csharp2cuda_temp_109, threads));
                    }
                }
#line 809 "VectorModule.cs"
                break;
            }
#line 811 "VectorModule.cs"
        case 7:
#line 812 "VectorModule.cs"
#line 812 "VectorModule.cs"
            int csharp2cuda_temp_113 = (first)->count;
#line 812 "VectorModule.cs"
            bool csharp2cuda_temp_114 = mathblocks_set_vector_shape(output, csharp2cuda_temp_113, thread);
            if ((!(csharp2cuda_temp_114)))
            {
#line 813 "VectorModule.cs"
                break;
            }
#line 814 "VectorModule.cs"
            if (((thread) == (0)))
#line 815 "VectorModule.cs"
            {
#line 816 "VectorModule.cs"
                float product = 1.0f;
#line 817 "VectorModule.cs"
                {
#line 817 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 817 "VectorModule.cs"
                        bool csharp2cuda_temp_116 = (output)->valid;
#line 817 "VectorModule.cs"
                        bool csharp2cuda_temp_117;
#line 817 "VectorModule.cs"
                        if (csharp2cuda_temp_116)
                        {
#line 817 "VectorModule.cs"
                            int csharp2cuda_temp_118 = (first)->count;
#line 817 "VectorModule.cs"
                            csharp2cuda_temp_117 = ((index) < (csharp2cuda_temp_118));
                        }
                        else
                        {
#line 817 "VectorModule.cs"
                            csharp2cuda_temp_117 = false;
                        }
                        if (!(csharp2cuda_temp_117))
                            break;
#line 818 "VectorModule.cs"
                        {
#line 819 "VectorModule.cs"
#line 819 "VectorModule.cs"
                            float* csharp2cuda_temp_119 = &(product);
#line 819 "VectorModule.cs"
                            float csharp2cuda_temp_120 = *(csharp2cuda_temp_119);
#line 819 "VectorModule.cs"
                            float csharp2cuda_temp_121 = (a)[index];
                            (*(csharp2cuda_temp_119) = __fmul_rn(csharp2cuda_temp_120, csharp2cuda_temp_121));
#line 820 "VectorModule.cs"
#line 820 "VectorModule.cs"
                            float* csharp2cuda_temp_122 = &((result)[index]);
                            (*(csharp2cuda_temp_122) = product);
#line 821 "VectorModule.cs"
                            if ((!(isfinite(product))))
                            {
#line 821 "VectorModule.cs"
#line 821 "VectorModule.cs"
                                int* csharp2cuda_temp_123 = &((output)->valid);
                                (*(csharp2cuda_temp_123) = 0);
                            }
                        }
#line 817 "VectorModule.cs"
                        int* csharp2cuda_temp_115 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_115));
                    }
                }
            }
#line 824 "VectorModule.cs"
            break;
#line 825 "VectorModule.cs"
        case 8:
#line 826 "VectorModule.cs"
#line 826 "VectorModule.cs"
            int csharp2cuda_temp_124 = (first)->count;
#line 826 "VectorModule.cs"
            bool csharp2cuda_temp_125 = mathblocks_set_vector_shape(output, csharp2cuda_temp_124, thread);
            if ((!(csharp2cuda_temp_125)))
            {
#line 827 "VectorModule.cs"
                break;
            }
#line 828 "VectorModule.cs"
            if (((thread) == (0)))
#line 829 "VectorModule.cs"
            {
#line 830 "VectorModule.cs"
                float sum = 0.0f;
#line 831 "VectorModule.cs"
                {
#line 831 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 831 "VectorModule.cs"
                        bool csharp2cuda_temp_127 = (output)->valid;
#line 831 "VectorModule.cs"
                        bool csharp2cuda_temp_128;
#line 831 "VectorModule.cs"
                        if (csharp2cuda_temp_127)
                        {
#line 831 "VectorModule.cs"
                            int csharp2cuda_temp_129 = (first)->count;
#line 831 "VectorModule.cs"
                            csharp2cuda_temp_128 = ((index) < (csharp2cuda_temp_129));
                        }
                        else
                        {
#line 831 "VectorModule.cs"
                            csharp2cuda_temp_128 = false;
                        }
                        if (!(csharp2cuda_temp_128))
                            break;
#line 832 "VectorModule.cs"
                        {
#line 833 "VectorModule.cs"
#line 833 "VectorModule.cs"
                            float* csharp2cuda_temp_130 = &(sum);
#line 833 "VectorModule.cs"
                            float csharp2cuda_temp_131 = *(csharp2cuda_temp_130);
#line 833 "VectorModule.cs"
                            float csharp2cuda_temp_132 = (a)[index];
                            (*(csharp2cuda_temp_130) = __fadd_rn(csharp2cuda_temp_131, csharp2cuda_temp_132));
#line 834 "VectorModule.cs"
#line 834 "VectorModule.cs"
                            float* csharp2cuda_temp_133 = &((result)[index]);
                            (*(csharp2cuda_temp_133) = sum);
#line 835 "VectorModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 835 "VectorModule.cs"
#line 835 "VectorModule.cs"
                                int* csharp2cuda_temp_134 = &((output)->valid);
                                (*(csharp2cuda_temp_134) = 0);
                            }
                        }
#line 831 "VectorModule.cs"
                        int* csharp2cuda_temp_126 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_126));
                    }
                }
            }
#line 838 "VectorModule.cs"
            break;
#line 839 "VectorModule.cs"
        case 10:
#line 840 "VectorModule.cs"
            if (((thread) == (0)))
#line 841 "VectorModule.cs"
            {
#line 842 "VectorModule.cs"
#line 842 "VectorModule.cs"
                int csharp2cuda_temp_135 = (first)->count;
#line 842 "VectorModule.cs"
                int csharp2cuda_temp_136 = (second)->count;
                if (((csharp2cuda_temp_135) != (csharp2cuda_temp_136)))
                {
#line 842 "VectorModule.cs"
#line 842 "VectorModule.cs"
                    int* csharp2cuda_temp_137 = &((output)->valid);
                    (*(csharp2cuda_temp_137) = 0);
                }
                else
#line 844 "VectorModule.cs"
                {
#line 845 "VectorModule.cs"
#line 845 "VectorModule.cs"
                    float* csharp2cuda_temp_138 = &((output)->scalar_value);
#line 845 "VectorModule.cs"
                    int csharp2cuda_temp_139 = (first)->count;
#line 845 "VectorModule.cs"
                    float csharp2cuda_temp_140 = mathblocks_compensated_product_sum(a, b, csharp2cuda_temp_139);
                    (*(csharp2cuda_temp_138) = csharp2cuda_temp_140);
#line 846 "VectorModule.cs"
#line 846 "VectorModule.cs"
                    float csharp2cuda_temp_141 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_141))))
                    {
#line 846 "VectorModule.cs"
#line 846 "VectorModule.cs"
                        int* csharp2cuda_temp_142 = &((output)->valid);
                        (*(csharp2cuda_temp_142) = 0);
                    }
                }
            }
#line 849 "VectorModule.cs"
            break;
#line 850 "VectorModule.cs"
        case 11:
        case 15:
        case 20:
#line 853 "VectorModule.cs"
#line 853 "VectorModule.cs"
            int csharp2cuda_temp_143 = (first)->count;
#line 853 "VectorModule.cs"
            int csharp2cuda_temp_144 = (second)->count;
            if (((csharp2cuda_temp_143) != (csharp2cuda_temp_144)))
#line 854 "VectorModule.cs"
            {
#line 855 "VectorModule.cs"
                if (((thread) == (0)))
                {
#line 855 "VectorModule.cs"
#line 855 "VectorModule.cs"
                    int* csharp2cuda_temp_145 = &((output)->valid);
                    (*(csharp2cuda_temp_145) = 0);
                }
#line 856 "VectorModule.cs"
                break;
            }
#line 858 "VectorModule.cs"
#line 858 "VectorModule.cs"
            int csharp2cuda_temp_146 = (first)->count;
#line 858 "VectorModule.cs"
            bool csharp2cuda_temp_147 = mathblocks_set_vector_shape(output, csharp2cuda_temp_146, thread);
            if ((!(csharp2cuda_temp_147)))
            {
#line 859 "VectorModule.cs"
                break;
            }
#line 860 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 861 "VectorModule.cs"
            {
#line 861 "VectorModule.cs"
                bool csharp2cuda_temp_148 = (output)->valid;
#line 861 "VectorModule.cs"
                int csharp2cuda_temp_149;
#line 861 "VectorModule.cs"
                if (csharp2cuda_temp_148)
                {
#line 861 "VectorModule.cs"
                    csharp2cuda_temp_149 = row;
                }
                else
                {
#line 861 "VectorModule.cs"
                    csharp2cuda_temp_149 = 2147483647;
                }
#line 861 "VectorModule.cs"
                int index = csharp2cuda_temp_149;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 862 "VectorModule.cs"
                    {
#line 864 "VectorModule.cs"
#line 864 "VectorModule.cs"
                        float csharp2cuda_temp_152 = (a)[index];
#line 864 "VectorModule.cs"
                        bool csharp2cuda_temp_153;
#line 864 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_152)))))
                        {
#line 864 "VectorModule.cs"
                            float csharp2cuda_temp_154 = (b)[index];
#line 864 "VectorModule.cs"
                            csharp2cuda_temp_153 = (!(isfinite(csharp2cuda_temp_154)));
                        }
                        else
                        {
#line 864 "VectorModule.cs"
                            csharp2cuda_temp_153 = true;
                        }
                        if (csharp2cuda_temp_153)
                        {
#line 864 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 865 "VectorModule.cs"
#line 865 "VectorModule.cs"
                        int* csharp2cuda_temp_155 = &((boolean_result)[index]);
#line 865 "VectorModule.cs"
                        bool csharp2cuda_temp_156;
#line 865 "VectorModule.cs"
                        if (((opcode) == (11)))
                        {
#line 865 "VectorModule.cs"
                            float csharp2cuda_temp_157 = (a)[index];
#line 865 "VectorModule.cs"
                            float csharp2cuda_temp_158 = (b)[index];
#line 865 "VectorModule.cs"
                            csharp2cuda_temp_156 = ((csharp2cuda_temp_157) == (csharp2cuda_temp_158));
                        }
                        else
                        {
#line 866 "VectorModule.cs"
                            bool csharp2cuda_temp_159;
#line 866 "VectorModule.cs"
                            if (((opcode) == (15)))
                            {
#line 866 "VectorModule.cs"
                                float csharp2cuda_temp_160 = (a)[index];
#line 866 "VectorModule.cs"
                                float csharp2cuda_temp_161 = (b)[index];
#line 866 "VectorModule.cs"
                                csharp2cuda_temp_159 = ((csharp2cuda_temp_160) > (csharp2cuda_temp_161));
                            }
                            else
                            {
#line 867 "VectorModule.cs"
                                float csharp2cuda_temp_162 = (a)[index];
#line 867 "VectorModule.cs"
                                float csharp2cuda_temp_163 = (b)[index];
#line 866 "VectorModule.cs"
                                csharp2cuda_temp_159 = ((csharp2cuda_temp_162) < (csharp2cuda_temp_163));
                            }
#line 865 "VectorModule.cs"
                            csharp2cuda_temp_156 = csharp2cuda_temp_159;
                        }
                        (*(csharp2cuda_temp_155) = csharp2cuda_temp_156);
                    }
#line 861 "VectorModule.cs"
                    int* csharp2cuda_temp_150 = &(index);
#line 861 "VectorModule.cs"
                    int csharp2cuda_temp_151 = *(csharp2cuda_temp_150);
                    (*(csharp2cuda_temp_150) = csharp2cuda_i32_add(csharp2cuda_temp_151, threads));
                }
            }
#line 869 "VectorModule.cs"
            break;
#line 870 "VectorModule.cs"
        case 12:
        case 27:
        case 44:
#line 873 "VectorModule.cs"
#line 873 "VectorModule.cs"
            int csharp2cuda_temp_164 = (first)->count;
#line 873 "VectorModule.cs"
            bool csharp2cuda_temp_165 = mathblocks_set_vector_shape(output, csharp2cuda_temp_164, thread);
            if ((!(csharp2cuda_temp_165)))
            {
#line 874 "VectorModule.cs"
                break;
            }
#line 875 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 876 "VectorModule.cs"
            {
#line 876 "VectorModule.cs"
                bool csharp2cuda_temp_166 = (output)->valid;
#line 876 "VectorModule.cs"
                int csharp2cuda_temp_167;
#line 876 "VectorModule.cs"
                if (csharp2cuda_temp_166)
                {
#line 876 "VectorModule.cs"
                    csharp2cuda_temp_167 = row;
                }
                else
                {
#line 876 "VectorModule.cs"
                    csharp2cuda_temp_167 = 2147483647;
                }
#line 876 "VectorModule.cs"
                int index = csharp2cuda_temp_167;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 877 "VectorModule.cs"
                    {
#line 878 "VectorModule.cs"
                        float csharp2cuda_temp_170;
#line 878 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 878 "VectorModule.cs"
                            float csharp2cuda_temp_171 = (a)[index];
#line 878 "VectorModule.cs"
                            csharp2cuda_temp_170 = mathblocks_exponential(csharp2cuda_temp_171);
                        }
                        else
                        {
#line 879 "VectorModule.cs"
                            float csharp2cuda_temp_172;
#line 879 "VectorModule.cs"
                            if (((opcode) == (27)))
                            {
#line 879 "VectorModule.cs"
                                float csharp2cuda_temp_173 = (a)[index];
#line 879 "VectorModule.cs"
                                csharp2cuda_temp_172 = mathblocks_natural_logarithm(csharp2cuda_temp_173);
                            }
                            else
                            {
#line 880 "VectorModule.cs"
                                float csharp2cuda_temp_174 = (a)[index];
#line 879 "VectorModule.cs"
                                csharp2cuda_temp_172 = mathblocks_square_root(csharp2cuda_temp_174);
                            }
#line 878 "VectorModule.cs"
                            csharp2cuda_temp_170 = csharp2cuda_temp_172;
                        }
#line 878 "VectorModule.cs"
                        float value = csharp2cuda_temp_170;
#line 881 "VectorModule.cs"
#line 881 "VectorModule.cs"
                        float* csharp2cuda_temp_175 = &((result)[index]);
                        (*(csharp2cuda_temp_175) = value);
#line 882 "VectorModule.cs"
#line 882 "VectorModule.cs"
                        bool csharp2cuda_temp_176;
#line 882 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 882 "VectorModule.cs"
                            float csharp2cuda_temp_177 = (a)[index];
#line 882 "VectorModule.cs"
                            csharp2cuda_temp_176 = (!(isfinite(csharp2cuda_temp_177)));
                        }
                        else
                        {
#line 882 "VectorModule.cs"
                            csharp2cuda_temp_176 = false;
                        }
#line 882 "VectorModule.cs"
                        bool csharp2cuda_temp_178;
#line 882 "VectorModule.cs"
                        if (!(csharp2cuda_temp_176))
                        {
#line 882 "VectorModule.cs"
                            csharp2cuda_temp_178 = (!(isfinite(value)));
                        }
                        else
                        {
#line 882 "VectorModule.cs"
                            csharp2cuda_temp_178 = true;
                        }
                        if (csharp2cuda_temp_178)
                        {
#line 882 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 876 "VectorModule.cs"
                    int* csharp2cuda_temp_168 = &(index);
#line 876 "VectorModule.cs"
                    int csharp2cuda_temp_169 = *(csharp2cuda_temp_168);
                    (*(csharp2cuda_temp_168) = csharp2cuda_i32_add(csharp2cuda_temp_169, threads));
                }
            }
#line 884 "VectorModule.cs"
            break;
#line 885 "VectorModule.cs"
        case 13:
#line 886 "VectorModule.cs"
#line 886 "VectorModule.cs"
            int csharp2cuda_temp_179 = (second)->count;
#line 886 "VectorModule.cs"
            bool csharp2cuda_temp_180 = mathblocks_set_vector_shape(output, csharp2cuda_temp_179, thread);
            if ((!(csharp2cuda_temp_180)))
            {
#line 887 "VectorModule.cs"
                break;
            }
#line 888 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 889 "VectorModule.cs"
            {
#line 889 "VectorModule.cs"
                bool csharp2cuda_temp_181 = (output)->valid;
#line 889 "VectorModule.cs"
                int csharp2cuda_temp_182;
#line 889 "VectorModule.cs"
                if (csharp2cuda_temp_181)
                {
#line 889 "VectorModule.cs"
                    csharp2cuda_temp_182 = row;
                }
                else
                {
#line 889 "VectorModule.cs"
                    csharp2cuda_temp_182 = 2147483647;
                }
#line 889 "VectorModule.cs"
                int index = csharp2cuda_temp_182;
                while (true)
                {
                    if (!(((index) < (second_count))))
                        break;
#line 890 "VectorModule.cs"
                    {
#line 891 "VectorModule.cs"
                        int source_index = 0;
#line 892 "VectorModule.cs"
#line 892 "VectorModule.cs"
                        float csharp2cuda_temp_185 = (b)[index];
#line 892 "VectorModule.cs"
                        int* csharp2cuda_temp_186 = &(source_index);
#line 892 "VectorModule.cs"
                        bool csharp2cuda_temp_187 = mathblocks_nonnegative_integer(csharp2cuda_temp_185, csharp2cuda_temp_186);
#line 892 "VectorModule.cs"
                        bool csharp2cuda_temp_188;
#line 892 "VectorModule.cs"
                        if (!((!(csharp2cuda_temp_187))))
                        {
#line 892 "VectorModule.cs"
                            csharp2cuda_temp_188 = ((source_index) >= (first_count));
                        }
                        else
                        {
#line 892 "VectorModule.cs"
                            csharp2cuda_temp_188 = true;
                        }
                        if (csharp2cuda_temp_188)
                        {
#line 893 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                        else
                        {
#line 895 "VectorModule.cs"
#line 895 "VectorModule.cs"
                            float* csharp2cuda_temp_189 = &((result)[index]);
#line 895 "VectorModule.cs"
                            float csharp2cuda_temp_190 = (a)[source_index];
                            (*(csharp2cuda_temp_189) = csharp2cuda_temp_190);
                        }
                    }
#line 889 "VectorModule.cs"
                    int* csharp2cuda_temp_183 = &(index);
#line 889 "VectorModule.cs"
                    int csharp2cuda_temp_184 = *(csharp2cuda_temp_183);
                    (*(csharp2cuda_temp_183) = csharp2cuda_i32_add(csharp2cuda_temp_184, threads));
                }
            }
#line 898 "VectorModule.cs"
            {
#line 898 "VectorModule.cs"
                bool csharp2cuda_temp_191 = (output)->valid;
#line 898 "VectorModule.cs"
                int csharp2cuda_temp_192;
#line 898 "VectorModule.cs"
                if (csharp2cuda_temp_191)
                {
#line 898 "VectorModule.cs"
                    csharp2cuda_temp_192 = row;
                }
                else
                {
#line 898 "VectorModule.cs"
                    csharp2cuda_temp_192 = 2147483647;
                }
#line 898 "VectorModule.cs"
                int index = csharp2cuda_temp_192;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 899 "VectorModule.cs"
#line 899 "VectorModule.cs"
                    float csharp2cuda_temp_195 = (a)[index];
                    if ((!(isfinite(csharp2cuda_temp_195))))
                    {
#line 899 "VectorModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
#line 898 "VectorModule.cs"
                    int* csharp2cuda_temp_193 = &(index);
#line 898 "VectorModule.cs"
                    int csharp2cuda_temp_194 = *(csharp2cuda_temp_193);
                    (*(csharp2cuda_temp_193) = csharp2cuda_i32_add(csharp2cuda_temp_194, threads));
                }
            }
#line 900 "VectorModule.cs"
            break;
#line 901 "VectorModule.cs"
        case 14:
#line 902 "VectorModule.cs"
#line 902 "VectorModule.cs"
            bool csharp2cuda_temp_196;
#line 902 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 903 "VectorModule.cs"
                unsigned long long csharp2cuda_temp_197 = (output)->scratch_pointer;
#line 903 "VectorModule.cs"
                bool csharp2cuda_temp_198;
#line 903 "VectorModule.cs"
                if (!(((csharp2cuda_temp_197) == (((unsigned long long)(0))))))
                {
#line 904 "VectorModule.cs"
                    int csharp2cuda_temp_199 = (first)->count;
#line 904 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_200 = (output)->scratch_pointer;
#line 904 "VectorModule.cs"
                    float* csharp2cuda_temp_201 = &((output)->scalar_value);
#line 904 "VectorModule.cs"
                    bool csharp2cuda_temp_202 = mathblocks_vector_geometric_mean_value(a, csharp2cuda_temp_199, ((float*)(csharp2cuda_temp_200)), csharp2cuda_temp_201);
#line 903 "VectorModule.cs"
                    csharp2cuda_temp_198 = (!(csharp2cuda_temp_202));
                }
                else
                {
#line 903 "VectorModule.cs"
                    csharp2cuda_temp_198 = true;
                }
#line 902 "VectorModule.cs"
                csharp2cuda_temp_196 = csharp2cuda_temp_198;
            }
            else
            {
#line 902 "VectorModule.cs"
                csharp2cuda_temp_196 = false;
            }
            if (csharp2cuda_temp_196)
            {
#line 905 "VectorModule.cs"
#line 905 "VectorModule.cs"
                int* csharp2cuda_temp_203 = &((output)->valid);
                (*(csharp2cuda_temp_203) = 0);
            }
#line 906 "VectorModule.cs"
            break;
#line 907 "VectorModule.cs"
        case 16:
#line 908 "VectorModule.cs"
            if (((thread) == (0)))
#line 909 "VectorModule.cs"
            {
#line 910 "VectorModule.cs"
                int index = 0;
#line 911 "VectorModule.cs"
#line 911 "VectorModule.cs"
                float csharp2cuda_temp_204 = (second)->scalar_value;
#line 911 "VectorModule.cs"
                int* csharp2cuda_temp_205 = &(index);
#line 911 "VectorModule.cs"
                bool csharp2cuda_temp_206 = mathblocks_nonnegative_integer(csharp2cuda_temp_204, csharp2cuda_temp_205);
#line 911 "VectorModule.cs"
                bool csharp2cuda_temp_207;
#line 911 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_206))))
                {
#line 911 "VectorModule.cs"
                    int csharp2cuda_temp_208 = (first)->count;
#line 911 "VectorModule.cs"
                    csharp2cuda_temp_207 = ((index) >= (csharp2cuda_temp_208));
                }
                else
                {
#line 911 "VectorModule.cs"
                    csharp2cuda_temp_207 = true;
                }
                if (csharp2cuda_temp_207)
                {
#line 912 "VectorModule.cs"
#line 912 "VectorModule.cs"
                    int* csharp2cuda_temp_209 = &((output)->valid);
                    (*(csharp2cuda_temp_209) = 0);
                }
                else
                {
#line 914 "VectorModule.cs"
#line 914 "VectorModule.cs"
                    float* csharp2cuda_temp_210 = &((output)->scalar_value);
#line 914 "VectorModule.cs"
                    float csharp2cuda_temp_211 = (a)[index];
                    (*(csharp2cuda_temp_210) = csharp2cuda_temp_211);
                }
            }
#line 916 "VectorModule.cs"
            break;
#line 917 "VectorModule.cs"
        case 17:
        case 18:
#line 919 "VectorModule.cs"
            if (((thread) == (0)))
#line 920 "VectorModule.cs"
            {
#line 921 "VectorModule.cs"
                float csharp2cuda_temp_212;
#line 921 "VectorModule.cs"
                if (((opcode) == (17)))
                {
#line 922 "VectorModule.cs"
                    int csharp2cuda_temp_213 = (first)->count;
#line 921 "VectorModule.cs"
                    csharp2cuda_temp_212 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_213);
                }
                else
                {
#line 923 "VectorModule.cs"
                    int csharp2cuda_temp_214 = (first)->count;
#line 921 "VectorModule.cs"
                    csharp2cuda_temp_212 = mathblocks_l2_norm(a, csharp2cuda_temp_214);
                }
#line 921 "VectorModule.cs"
                float norm = csharp2cuda_temp_212;
#line 924 "VectorModule.cs"
#line 924 "VectorModule.cs"
                float* csharp2cuda_temp_215 = &((output)->scalar_value);
                (*(csharp2cuda_temp_215) = norm);
#line 925 "VectorModule.cs"
                if ((!(isfinite(norm))))
                {
#line 925 "VectorModule.cs"
#line 925 "VectorModule.cs"
                    int* csharp2cuda_temp_216 = &((output)->valid);
                    (*(csharp2cuda_temp_216) = 0);
                }
            }
#line 927 "VectorModule.cs"
            break;
#line 928 "VectorModule.cs"
        case 19:
#line 929 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 929 "VectorModule.cs"
#line 929 "VectorModule.cs"
                float* csharp2cuda_temp_217 = &((output)->scalar_value);
#line 929 "VectorModule.cs"
                int csharp2cuda_temp_218 = (first)->count;
                (*(csharp2cuda_temp_217) = ((float)(csharp2cuda_temp_218)));
            }
#line 930 "VectorModule.cs"
            break;
#line 931 "VectorModule.cs"
        case 21:
#line 932 "VectorModule.cs"
            {
#line 933 "VectorModule.cs"
                int count = 0;
#line 934 "VectorModule.cs"
#line 934 "VectorModule.cs"
                float csharp2cuda_temp_219 = (third)->scalar_value;
#line 934 "VectorModule.cs"
                int* csharp2cuda_temp_220 = &(count);
#line 934 "VectorModule.cs"
                bool csharp2cuda_temp_221 = mathblocks_nonnegative_integer(csharp2cuda_temp_219, csharp2cuda_temp_220);
#line 934 "VectorModule.cs"
                bool csharp2cuda_temp_222;
#line 934 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_221))))
                {
#line 934 "VectorModule.cs"
                    csharp2cuda_temp_222 = ((count) <= (0));
                }
                else
                {
#line 934 "VectorModule.cs"
                    csharp2cuda_temp_222 = true;
                }
#line 934 "VectorModule.cs"
                bool csharp2cuda_temp_223;
#line 934 "VectorModule.cs"
                if (!(csharp2cuda_temp_222))
                {
#line 934 "VectorModule.cs"
                    csharp2cuda_temp_223 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 934 "VectorModule.cs"
                    csharp2cuda_temp_223 = true;
                }
                if (csharp2cuda_temp_223)
#line 935 "VectorModule.cs"
                {
#line 936 "VectorModule.cs"
                    if (((thread) == (0)))
                    {
#line 936 "VectorModule.cs"
#line 936 "VectorModule.cs"
                        int* csharp2cuda_temp_224 = &((output)->valid);
                        (*(csharp2cuda_temp_224) = 0);
                    }
#line 937 "VectorModule.cs"
                    break;
                }
#line 939 "VectorModule.cs"
#line 939 "VectorModule.cs"
                bool csharp2cuda_temp_225 = mathblocks_set_vector_shape(output, count, thread);
                if ((!(csharp2cuda_temp_225)))
                {
#line 940 "VectorModule.cs"
                    break;
                }
#line 941 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 942 "VectorModule.cs"
                if ((output)->valid)
#line 943 "VectorModule.cs"
                {
#line 944 "VectorModule.cs"
                    float start = (first)->scalar_value;
#line 945 "VectorModule.cs"
                    float end = (second)->scalar_value;
#line 946 "VectorModule.cs"
                    int csharp2cuda_temp_226 = (output)->count;
#line 946 "VectorModule.cs"
                    float csharp2cuda_temp_227;
#line 946 "VectorModule.cs"
                    if (((csharp2cuda_temp_226) == (1)))
                    {
#line 946 "VectorModule.cs"
                        csharp2cuda_temp_227 = 0.0f;
                    }
                    else
                    {
#line 946 "VectorModule.cs"
                        int csharp2cuda_temp_228 = (output)->count;
#line 946 "VectorModule.cs"
                        csharp2cuda_temp_227 = __fdiv_rn(__fsub_rn(end, start), ((float)(csharp2cuda_i32_sub(csharp2cuda_temp_228, 1))));
                    }
#line 946 "VectorModule.cs"
                    float step = csharp2cuda_temp_227;
#line 947 "VectorModule.cs"
                    {
#line 947 "VectorModule.cs"
                        int index = row;
                        while (true)
                        {
#line 947 "VectorModule.cs"
                            int csharp2cuda_temp_231 = (output)->count;
                            if (!(((index) < (csharp2cuda_temp_231))))
                                break;
#line 948 "VectorModule.cs"
                            {
#line 950 "VectorModule.cs"
#line 950 "VectorModule.cs"
                                float* csharp2cuda_temp_232 = &((result)[index]);
#line 950 "VectorModule.cs"
                                int csharp2cuda_temp_233 = (output)->count;
#line 950 "VectorModule.cs"
                                float csharp2cuda_temp_234;
#line 950 "VectorModule.cs"
                                if (((csharp2cuda_temp_233) == (1)))
                                {
#line 950 "VectorModule.cs"
                                    csharp2cuda_temp_234 = start;
                                }
                                else
                                {
#line 950 "VectorModule.cs"
                                    int csharp2cuda_temp_235 = (output)->count;
#line 950 "VectorModule.cs"
                                    float csharp2cuda_temp_236;
#line 950 "VectorModule.cs"
                                    if (((index) == (csharp2cuda_i32_sub(csharp2cuda_temp_235, 1))))
                                    {
#line 950 "VectorModule.cs"
                                        csharp2cuda_temp_236 = end;
                                    }
                                    else
                                    {
#line 950 "VectorModule.cs"
                                        csharp2cuda_temp_236 = __fadd_rn(start, __fmul_rn(step, ((float)(index))));
                                    }
#line 950 "VectorModule.cs"
                                    csharp2cuda_temp_234 = csharp2cuda_temp_236;
                                }
                                (*(csharp2cuda_temp_232) = csharp2cuda_temp_234);
#line 951 "VectorModule.cs"
#line 951 "VectorModule.cs"
                                float csharp2cuda_temp_237 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_237))))
                                {
#line 951 "VectorModule.cs"
                                    atomicExch(&((output)->valid), 0);
                                }
                            }
#line 947 "VectorModule.cs"
                            int* csharp2cuda_temp_229 = &(index);
#line 947 "VectorModule.cs"
                            int csharp2cuda_temp_230 = *(csharp2cuda_temp_229);
                            (*(csharp2cuda_temp_229) = csharp2cuda_i32_add(csharp2cuda_temp_230, threads));
                        }
                    }
                }
#line 954 "VectorModule.cs"
                break;
            }
#line 956 "VectorModule.cs"
        case 22:
        case 25:
#line 958 "VectorModule.cs"
            if (((thread) == (0)))
#line 959 "VectorModule.cs"
            {
#line 960 "VectorModule.cs"
#line 960 "VectorModule.cs"
                int csharp2cuda_temp_238 = (first)->count;
                if (((csharp2cuda_temp_238) <= (0)))
#line 961 "VectorModule.cs"
                {
#line 962 "VectorModule.cs"
#line 962 "VectorModule.cs"
                    int* csharp2cuda_temp_239 = &((output)->valid);
                    (*(csharp2cuda_temp_239) = 0);
#line 963 "VectorModule.cs"
                    break;
                }
#line 965 "VectorModule.cs"
                float selected = (a)[0];
#line 966 "VectorModule.cs"
                {
#line 966 "VectorModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 966 "VectorModule.cs"
                        int csharp2cuda_temp_241 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_241))))
                            break;
#line 967 "VectorModule.cs"
#line 967 "VectorModule.cs"
                        float* csharp2cuda_temp_242 = &(selected);
#line 967 "VectorModule.cs"
                        float csharp2cuda_temp_243;
#line 967 "VectorModule.cs"
                        if (((opcode) == (22)))
                        {
#line 968 "VectorModule.cs"
                            float csharp2cuda_temp_244 = (a)[index];
#line 967 "VectorModule.cs"
                            csharp2cuda_temp_243 = mathblocks_maximum(selected, csharp2cuda_temp_244);
                        }
                        else
                        {
#line 969 "VectorModule.cs"
                            float csharp2cuda_temp_245 = (a)[index];
#line 967 "VectorModule.cs"
                            csharp2cuda_temp_243 = mathblocks_minimum(selected, csharp2cuda_temp_245);
                        }
                        (*(csharp2cuda_temp_242) = csharp2cuda_temp_243);
#line 966 "VectorModule.cs"
                        int* csharp2cuda_temp_240 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_240));
                    }
                }
#line 970 "VectorModule.cs"
#line 970 "VectorModule.cs"
                float* csharp2cuda_temp_246 = &((output)->scalar_value);
                (*(csharp2cuda_temp_246) = selected);
            }
#line 972 "VectorModule.cs"
            break;
#line 973 "VectorModule.cs"
        case 23:
        case 48:
#line 975 "VectorModule.cs"
            if (((thread) == (0)))
#line 976 "VectorModule.cs"
            {
#line 977 "VectorModule.cs"
                int csharp2cuda_temp_247 = (first)->count;
#line 977 "VectorModule.cs"
                float sum = mathblocks_compensated_sum(a, csharp2cuda_temp_247);
#line 978 "VectorModule.cs"
#line 978 "VectorModule.cs"
                float* csharp2cuda_temp_248 = &((output)->scalar_value);
#line 978 "VectorModule.cs"
                float csharp2cuda_temp_249;
#line 978 "VectorModule.cs"
                if (((opcode) == (23)))
                {
#line 978 "VectorModule.cs"
                    int csharp2cuda_temp_250 = (first)->count;
#line 978 "VectorModule.cs"
                    csharp2cuda_temp_249 = __fdiv_rn(sum, ((float)(csharp2cuda_temp_250)));
                }
                else
                {
#line 978 "VectorModule.cs"
                    csharp2cuda_temp_249 = sum;
                }
                (*(csharp2cuda_temp_248) = csharp2cuda_temp_249);
#line 979 "VectorModule.cs"
#line 979 "VectorModule.cs"
                float csharp2cuda_temp_251 = (output)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_251))))
                {
#line 979 "VectorModule.cs"
#line 979 "VectorModule.cs"
                    int* csharp2cuda_temp_252 = &((output)->valid);
                    (*(csharp2cuda_temp_252) = 0);
                }
            }
#line 981 "VectorModule.cs"
            break;
#line 982 "VectorModule.cs"
        case 24:
        case 35:
#line 984 "VectorModule.cs"
            if (((thread) == (0)))
#line 985 "VectorModule.cs"
            {
#line 986 "VectorModule.cs"
                float csharp2cuda_temp_253;
#line 986 "VectorModule.cs"
                if (((opcode) == (24)))
                {
#line 986 "VectorModule.cs"
                    csharp2cuda_temp_253 = 0.5f;
                }
                else
                {
#line 986 "VectorModule.cs"
                    csharp2cuda_temp_253 = (second)->scalar_value;
                }
#line 986 "VectorModule.cs"
                float probability = csharp2cuda_temp_253;
#line 987 "VectorModule.cs"
#line 987 "VectorModule.cs"
                int csharp2cuda_temp_254 = (first)->count;
#line 987 "VectorModule.cs"
                bool csharp2cuda_temp_255;
#line 987 "VectorModule.cs"
                if (!(((csharp2cuda_temp_254) <= (0))))
                {
#line 987 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_256 = (output)->scratch_pointer;
#line 987 "VectorModule.cs"
                    csharp2cuda_temp_255 = ((csharp2cuda_temp_256) == (((unsigned long long)(0))));
                }
                else
                {
#line 987 "VectorModule.cs"
                    csharp2cuda_temp_255 = true;
                }
#line 987 "VectorModule.cs"
                bool csharp2cuda_temp_257;
#line 987 "VectorModule.cs"
                if (!(csharp2cuda_temp_255))
                {
#line 987 "VectorModule.cs"
                    csharp2cuda_temp_257 = ((probability) < (0.0f));
                }
                else
                {
#line 987 "VectorModule.cs"
                    csharp2cuda_temp_257 = true;
                }
#line 987 "VectorModule.cs"
                bool csharp2cuda_temp_258;
#line 987 "VectorModule.cs"
                if (!(csharp2cuda_temp_257))
                {
#line 987 "VectorModule.cs"
                    csharp2cuda_temp_258 = ((probability) > (1.0f));
                }
                else
                {
#line 987 "VectorModule.cs"
                    csharp2cuda_temp_258 = true;
                }
                if (csharp2cuda_temp_258)
                {
#line 989 "VectorModule.cs"
#line 989 "VectorModule.cs"
                    int* csharp2cuda_temp_259 = &((output)->valid);
                    (*(csharp2cuda_temp_259) = 0);
                }
                else
#line 991 "VectorModule.cs"
                {
#line 992 "VectorModule.cs"
#line 992 "VectorModule.cs"
                    float* csharp2cuda_temp_260 = &((output)->scalar_value);
#line 992 "VectorModule.cs"
                    float csharp2cuda_temp_261 = mathblocks_quantile(first, output, probability);
                    (*(csharp2cuda_temp_260) = csharp2cuda_temp_261);
#line 993 "VectorModule.cs"
#line 993 "VectorModule.cs"
                    float csharp2cuda_temp_262 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_262))))
                    {
#line 993 "VectorModule.cs"
#line 993 "VectorModule.cs"
                        int* csharp2cuda_temp_263 = &((output)->valid);
                        (*(csharp2cuda_temp_263) = 0);
                    }
                }
            }
#line 996 "VectorModule.cs"
            break;
#line 997 "VectorModule.cs"
        case 28:
        case 29:
#line 999 "VectorModule.cs"
#line 999 "VectorModule.cs"
            int csharp2cuda_temp_264 = (first)->count;
#line 999 "VectorModule.cs"
            bool csharp2cuda_temp_265 = mathblocks_set_vector_shape(output, csharp2cuda_temp_264, thread);
            if ((!(csharp2cuda_temp_265)))
            {
#line 1000 "VectorModule.cs"
                break;
            }
#line 1001 "VectorModule.cs"
            if (((thread) == (0)))
#line 1002 "VectorModule.cs"
            {
#line 1003 "VectorModule.cs"
#line 1003 "VectorModule.cs"
                float* csharp2cuda_temp_266 = &((output)->scalar_value);
#line 1003 "VectorModule.cs"
                float csharp2cuda_temp_267;
#line 1003 "VectorModule.cs"
                if (((opcode) == (28)))
                {
#line 1004 "VectorModule.cs"
                    int csharp2cuda_temp_268 = (first)->count;
#line 1003 "VectorModule.cs"
                    csharp2cuda_temp_267 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_268);
                }
                else
                {
#line 1005 "VectorModule.cs"
                    int csharp2cuda_temp_269 = (first)->count;
#line 1003 "VectorModule.cs"
                    csharp2cuda_temp_267 = mathblocks_l2_norm(a, csharp2cuda_temp_269);
                }
                (*(csharp2cuda_temp_266) = csharp2cuda_temp_267);
            }
#line 1010 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1011 "VectorModule.cs"
            float norm_value = (output)->scalar_value;
#line 1012 "VectorModule.cs"
            {
#line 1012 "VectorModule.cs"
                bool csharp2cuda_temp_270 = (output)->valid;
#line 1012 "VectorModule.cs"
                int csharp2cuda_temp_271;
#line 1012 "VectorModule.cs"
                if (csharp2cuda_temp_270)
                {
#line 1012 "VectorModule.cs"
                    csharp2cuda_temp_271 = row;
                }
                else
                {
#line 1012 "VectorModule.cs"
                    csharp2cuda_temp_271 = 2147483647;
                }
#line 1012 "VectorModule.cs"
                int index = csharp2cuda_temp_271;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1013 "VectorModule.cs"
                    {
#line 1014 "VectorModule.cs"
#line 1014 "VectorModule.cs"
                        float* csharp2cuda_temp_274 = &((result)[index]);
#line 1014 "VectorModule.cs"
                        float csharp2cuda_temp_275 = (a)[index];
#line 1014 "VectorModule.cs"
                        float csharp2cuda_temp_276 = __fdiv_rn(1.0f, norm_value);
                        (*(csharp2cuda_temp_274) = __fmul_rn(csharp2cuda_temp_275, csharp2cuda_temp_276));
#line 1015 "VectorModule.cs"
#line 1015 "VectorModule.cs"
                        float csharp2cuda_temp_277 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_277))))
                        {
#line 1015 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 1012 "VectorModule.cs"
                    int* csharp2cuda_temp_272 = &(index);
#line 1012 "VectorModule.cs"
                    int csharp2cuda_temp_273 = *(csharp2cuda_temp_272);
                    (*(csharp2cuda_temp_272) = csharp2cuda_i32_add(csharp2cuda_temp_273, threads));
                }
            }
#line 1017 "VectorModule.cs"
            break;
#line 1018 "VectorModule.cs"
        case 30:
#line 1019 "VectorModule.cs"
#line 1019 "VectorModule.cs"
            bool csharp2cuda_temp_278 = mathblocks_set_vector_shape(output, 2, thread);
            if ((!(csharp2cuda_temp_278)))
            {
#line 1020 "VectorModule.cs"
                break;
            }
#line 1021 "VectorModule.cs"
            if (((thread) == (0)))
#line 1022 "VectorModule.cs"
            {
#line 1023 "VectorModule.cs"
#line 1023 "VectorModule.cs"
                float* csharp2cuda_temp_279 = &((result)[0]);
#line 1023 "VectorModule.cs"
                float csharp2cuda_temp_280 = (first)->scalar_value;
                (*(csharp2cuda_temp_279) = csharp2cuda_temp_280);
#line 1024 "VectorModule.cs"
#line 1024 "VectorModule.cs"
                float* csharp2cuda_temp_281 = &((result)[1]);
#line 1024 "VectorModule.cs"
                float csharp2cuda_temp_282 = (second)->scalar_value;
                (*(csharp2cuda_temp_281) = csharp2cuda_temp_282);
            }
#line 1026 "VectorModule.cs"
            break;
#line 1027 "VectorModule.cs"
        case 31:
        case 41:
        case 45:
#line 1030 "VectorModule.cs"
#line 1030 "VectorModule.cs"
            int csharp2cuda_temp_283 = (first)->count;
#line 1030 "VectorModule.cs"
            bool csharp2cuda_temp_284 = mathblocks_set_vector_shape(output, csharp2cuda_temp_283, thread);
            if ((!(csharp2cuda_temp_284)))
            {
#line 1031 "VectorModule.cs"
                break;
            }
#line 1032 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1033 "VectorModule.cs"
            {
#line 1033 "VectorModule.cs"
                bool csharp2cuda_temp_285 = (output)->valid;
#line 1033 "VectorModule.cs"
                int csharp2cuda_temp_286;
#line 1033 "VectorModule.cs"
                if (csharp2cuda_temp_285)
                {
#line 1033 "VectorModule.cs"
                    csharp2cuda_temp_286 = row;
                }
                else
                {
#line 1033 "VectorModule.cs"
                    csharp2cuda_temp_286 = 2147483647;
                }
#line 1033 "VectorModule.cs"
                int index = csharp2cuda_temp_286;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1034 "VectorModule.cs"
                    {
#line 1035 "VectorModule.cs"
                        float csharp2cuda_temp_289;
#line 1035 "VectorModule.cs"
                        if (((opcode) == (31)))
                        {
#line 1035 "VectorModule.cs"
                            float csharp2cuda_temp_290 = (a)[index];
#line 1035 "VectorModule.cs"
                            csharp2cuda_temp_289 = mathblocks_maximum(csharp2cuda_temp_290, 0.0f);
                        }
                        else
                        {
#line 1036 "VectorModule.cs"
                            float csharp2cuda_temp_291;
#line 1036 "VectorModule.cs"
                            if (((opcode) == (41)))
                            {
#line 1036 "VectorModule.cs"
                                float csharp2cuda_temp_292 = (a)[index];
#line 1036 "VectorModule.cs"
                                float csharp2cuda_temp_293 = (a)[index];
#line 1036 "VectorModule.cs"
                                csharp2cuda_temp_291 = ((float)(csharp2cuda_i32_sub(((((csharp2cuda_temp_292) > (0.0f))) ? 1 : 0), ((((csharp2cuda_temp_293) < (0.0f))) ? 1 : 0))));
                            }
                            else
                            {
#line 1037 "VectorModule.cs"
                                float csharp2cuda_temp_294 = (a)[index];
#line 1037 "VectorModule.cs"
                                float csharp2cuda_temp_295 = (a)[index];
#line 1036 "VectorModule.cs"
                                csharp2cuda_temp_291 = __fmul_rn(csharp2cuda_temp_294, csharp2cuda_temp_295);
                            }
#line 1035 "VectorModule.cs"
                            csharp2cuda_temp_289 = csharp2cuda_temp_291;
                        }
#line 1035 "VectorModule.cs"
                        float value = csharp2cuda_temp_289;
#line 1038 "VectorModule.cs"
#line 1038 "VectorModule.cs"
                        float* csharp2cuda_temp_296 = &((result)[index]);
                        (*(csharp2cuda_temp_296) = value);
#line 1039 "VectorModule.cs"
#line 1039 "VectorModule.cs"
                        bool csharp2cuda_temp_297;
#line 1039 "VectorModule.cs"
                        if (((opcode) != (45)))
                        {
#line 1039 "VectorModule.cs"
                            float csharp2cuda_temp_298 = (a)[index];
#line 1039 "VectorModule.cs"
                            csharp2cuda_temp_297 = (!(isfinite(csharp2cuda_temp_298)));
                        }
                        else
                        {
#line 1039 "VectorModule.cs"
                            csharp2cuda_temp_297 = false;
                        }
#line 1039 "VectorModule.cs"
                        bool csharp2cuda_temp_299;
#line 1039 "VectorModule.cs"
                        if (!(csharp2cuda_temp_297))
                        {
#line 1039 "VectorModule.cs"
                            csharp2cuda_temp_299 = (!(isfinite(value)));
                        }
                        else
                        {
#line 1039 "VectorModule.cs"
                            csharp2cuda_temp_299 = true;
                        }
                        if (csharp2cuda_temp_299)
                        {
#line 1039 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 1033 "VectorModule.cs"
                    int* csharp2cuda_temp_287 = &(index);
#line 1033 "VectorModule.cs"
                    int csharp2cuda_temp_288 = *(csharp2cuda_temp_287);
                    (*(csharp2cuda_temp_287) = csharp2cuda_i32_add(csharp2cuda_temp_288, threads));
                }
            }
#line 1041 "VectorModule.cs"
            break;
#line 1042 "VectorModule.cs"
        case 32:
#line 1043 "VectorModule.cs"
#line 1043 "VectorModule.cs"
            int csharp2cuda_temp_300 = (first)->count;
#line 1043 "VectorModule.cs"
            bool csharp2cuda_temp_301 = mathblocks_set_vector_shape(output, csharp2cuda_temp_300, thread);
            if ((!(csharp2cuda_temp_301)))
            {
#line 1044 "VectorModule.cs"
                break;
            }
#line 1045 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1046 "VectorModule.cs"
            {
#line 1046 "VectorModule.cs"
                bool csharp2cuda_temp_302 = (output)->valid;
#line 1046 "VectorModule.cs"
                int csharp2cuda_temp_303;
#line 1046 "VectorModule.cs"
                if (csharp2cuda_temp_302)
                {
#line 1046 "VectorModule.cs"
                    csharp2cuda_temp_303 = row;
                }
                else
                {
#line 1046 "VectorModule.cs"
                    csharp2cuda_temp_303 = 2147483647;
                }
#line 1046 "VectorModule.cs"
                int index = csharp2cuda_temp_303;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1047 "VectorModule.cs"
                    {
#line 1048 "VectorModule.cs"
#line 1048 "VectorModule.cs"
                        float* csharp2cuda_temp_306 = &((result)[index]);
#line 1048 "VectorModule.cs"
                        float csharp2cuda_temp_307 = (a)[index];
                        (*(csharp2cuda_temp_306) = mathblocks_power(csharp2cuda_temp_307, second_scalar));
#line 1049 "VectorModule.cs"
#line 1049 "VectorModule.cs"
                        float csharp2cuda_temp_308 = (a)[index];
#line 1049 "VectorModule.cs"
                        bool csharp2cuda_temp_309;
#line 1049 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_308)))))
                        {
#line 1049 "VectorModule.cs"
                            float csharp2cuda_temp_310 = (result)[index];
#line 1049 "VectorModule.cs"
                            csharp2cuda_temp_309 = (!(isfinite(csharp2cuda_temp_310)));
                        }
                        else
                        {
#line 1049 "VectorModule.cs"
                            csharp2cuda_temp_309 = true;
                        }
                        if (csharp2cuda_temp_309)
                        {
#line 1049 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 1046 "VectorModule.cs"
                    int* csharp2cuda_temp_304 = &(index);
#line 1046 "VectorModule.cs"
                    int csharp2cuda_temp_305 = *(csharp2cuda_temp_304);
                    (*(csharp2cuda_temp_304) = csharp2cuda_i32_add(csharp2cuda_temp_305, threads));
                }
            }
#line 1051 "VectorModule.cs"
            break;
#line 1052 "VectorModule.cs"
        case 33:
#line 1053 "VectorModule.cs"
#line 1053 "VectorModule.cs"
            int csharp2cuda_temp_311 = (first)->count;
#line 1053 "VectorModule.cs"
            bool csharp2cuda_temp_312 = mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_311, 1), thread);
            if ((!(csharp2cuda_temp_312)))
            {
#line 1054 "VectorModule.cs"
                break;
            }
#line 1055 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1056 "VectorModule.cs"
#line 1056 "VectorModule.cs"
            bool csharp2cuda_temp_313;
#line 1056 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 1056 "VectorModule.cs"
                csharp2cuda_temp_313 = (output)->valid;
            }
            else
            {
#line 1056 "VectorModule.cs"
                csharp2cuda_temp_313 = false;
            }
            if (csharp2cuda_temp_313)
#line 1057 "VectorModule.cs"
            {
#line 1058 "VectorModule.cs"
#line 1058 "VectorModule.cs"
                float* csharp2cuda_temp_314 = &((result)[0]);
#line 1058 "VectorModule.cs"
                float csharp2cuda_temp_315 = (second)->scalar_value;
                (*(csharp2cuda_temp_314) = csharp2cuda_temp_315);
#line 1059 "VectorModule.cs"
#line 1059 "VectorModule.cs"
                float csharp2cuda_temp_316 = (second)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_316))))
                {
#line 1059 "VectorModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 1061 "VectorModule.cs"
            {
#line 1061 "VectorModule.cs"
                bool csharp2cuda_temp_317 = (output)->valid;
#line 1061 "VectorModule.cs"
                int csharp2cuda_temp_318;
#line 1061 "VectorModule.cs"
                if (csharp2cuda_temp_317)
                {
#line 1061 "VectorModule.cs"
                    csharp2cuda_temp_318 = row;
                }
                else
                {
#line 1061 "VectorModule.cs"
                    csharp2cuda_temp_318 = 2147483647;
                }
#line 1061 "VectorModule.cs"
                int index = csharp2cuda_temp_318;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1062 "VectorModule.cs"
                    {
#line 1063 "VectorModule.cs"
#line 1063 "VectorModule.cs"
                        float* csharp2cuda_temp_321 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 1063 "VectorModule.cs"
                        float csharp2cuda_temp_322 = (a)[index];
                        (*(csharp2cuda_temp_321) = csharp2cuda_temp_322);
#line 1064 "VectorModule.cs"
#line 1064 "VectorModule.cs"
                        float csharp2cuda_temp_323 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_323))))
                        {
#line 1064 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 1061 "VectorModule.cs"
                    int* csharp2cuda_temp_319 = &(index);
#line 1061 "VectorModule.cs"
                    int csharp2cuda_temp_320 = *(csharp2cuda_temp_319);
                    (*(csharp2cuda_temp_319) = csharp2cuda_i32_add(csharp2cuda_temp_320, threads));
                }
            }
#line 1066 "VectorModule.cs"
            break;
#line 1067 "VectorModule.cs"
        case 34:
#line 1068 "VectorModule.cs"
            if (((thread) == (0)))
#line 1069 "VectorModule.cs"
            {
#line 1070 "VectorModule.cs"
                float product = 1.0f;
#line 1071 "VectorModule.cs"
                {
#line 1071 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1071 "VectorModule.cs"
                        int csharp2cuda_temp_325 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_325))))
                            break;
#line 1071 "VectorModule.cs"
#line 1071 "VectorModule.cs"
                        float* csharp2cuda_temp_326 = &(product);
#line 1071 "VectorModule.cs"
                        float csharp2cuda_temp_327 = *(csharp2cuda_temp_326);
#line 1071 "VectorModule.cs"
                        float csharp2cuda_temp_328 = (a)[index];
                        (*(csharp2cuda_temp_326) = __fmul_rn(csharp2cuda_temp_327, csharp2cuda_temp_328));
#line 1071 "VectorModule.cs"
                        int* csharp2cuda_temp_324 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_324));
                    }
                }
#line 1072 "VectorModule.cs"
#line 1072 "VectorModule.cs"
                float* csharp2cuda_temp_329 = &((output)->scalar_value);
                (*(csharp2cuda_temp_329) = product);
#line 1073 "VectorModule.cs"
                if ((!(isfinite(product))))
                {
#line 1073 "VectorModule.cs"
#line 1073 "VectorModule.cs"
                    int* csharp2cuda_temp_330 = &((output)->valid);
                    (*(csharp2cuda_temp_330) = 0);
                }
            }
#line 1075 "VectorModule.cs"
            break;
#line 1076 "VectorModule.cs"
        case 36:
#line 1077 "VectorModule.cs"
#line 1077 "VectorModule.cs"
            int csharp2cuda_temp_331 = (first)->count;
#line 1077 "VectorModule.cs"
            bool csharp2cuda_temp_332 = mathblocks_set_vector_shape(output, csharp2cuda_temp_331, thread);
            if ((!(csharp2cuda_temp_332)))
            {
#line 1078 "VectorModule.cs"
                break;
            }
#line 1079 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1080 "VectorModule.cs"
            {
#line 1080 "VectorModule.cs"
                bool csharp2cuda_temp_333 = (output)->valid;
#line 1080 "VectorModule.cs"
                int csharp2cuda_temp_334;
#line 1080 "VectorModule.cs"
                if (csharp2cuda_temp_333)
                {
#line 1080 "VectorModule.cs"
                    csharp2cuda_temp_334 = row;
                }
                else
                {
#line 1080 "VectorModule.cs"
                    csharp2cuda_temp_334 = 2147483647;
                }
#line 1080 "VectorModule.cs"
                int index = csharp2cuda_temp_334;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1081 "VectorModule.cs"
                    {
#line 1084 "VectorModule.cs"
#line 1084 "VectorModule.cs"
                        float* csharp2cuda_temp_337 = &((result)[index]);
#line 1084 "VectorModule.cs"
                        float csharp2cuda_temp_338 = mathblocks_vector_rank_at(a, first_count, index);
                        (*(csharp2cuda_temp_337) = csharp2cuda_temp_338);
#line 1085 "VectorModule.cs"
#line 1085 "VectorModule.cs"
                        float csharp2cuda_temp_339 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_339))))
                        {
#line 1085 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 1080 "VectorModule.cs"
                    int* csharp2cuda_temp_335 = &(index);
#line 1080 "VectorModule.cs"
                    int csharp2cuda_temp_336 = *(csharp2cuda_temp_335);
                    (*(csharp2cuda_temp_335) = csharp2cuda_i32_add(csharp2cuda_temp_336, threads));
                }
            }
#line 1087 "VectorModule.cs"
            break;
#line 1088 "VectorModule.cs"
        case 37:
#line 1089 "VectorModule.cs"
            {
#line 1090 "VectorModule.cs"
                int count = 0;
#line 1091 "VectorModule.cs"
#line 1091 "VectorModule.cs"
                float csharp2cuda_temp_340 = (second)->scalar_value;
#line 1091 "VectorModule.cs"
                int* csharp2cuda_temp_341 = &(count);
#line 1091 "VectorModule.cs"
                bool csharp2cuda_temp_342 = mathblocks_nonnegative_integer(csharp2cuda_temp_340, csharp2cuda_temp_341);
#line 1091 "VectorModule.cs"
                bool csharp2cuda_temp_343;
#line 1091 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_342))))
                {
#line 1091 "VectorModule.cs"
                    csharp2cuda_temp_343 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 1091 "VectorModule.cs"
                    csharp2cuda_temp_343 = true;
                }
                if (csharp2cuda_temp_343)
#line 1092 "VectorModule.cs"
                {
#line 1093 "VectorModule.cs"
                    if (((thread) == (0)))
                    {
#line 1093 "VectorModule.cs"
#line 1093 "VectorModule.cs"
                        int* csharp2cuda_temp_344 = &((output)->valid);
                        (*(csharp2cuda_temp_344) = 0);
                    }
#line 1094 "VectorModule.cs"
                    break;
                }
#line 1096 "VectorModule.cs"
#line 1096 "VectorModule.cs"
                bool csharp2cuda_temp_345 = mathblocks_set_vector_shape(output, count, thread);
                if ((!(csharp2cuda_temp_345)))
                {
#line 1097 "VectorModule.cs"
                    break;
                }
#line 1098 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 1099 "VectorModule.cs"
                {
#line 1099 "VectorModule.cs"
                    bool csharp2cuda_temp_346 = (output)->valid;
#line 1099 "VectorModule.cs"
                    int csharp2cuda_temp_347;
#line 1099 "VectorModule.cs"
                    if (csharp2cuda_temp_346)
                    {
#line 1099 "VectorModule.cs"
                        csharp2cuda_temp_347 = row;
                    }
                    else
                    {
#line 1099 "VectorModule.cs"
                        csharp2cuda_temp_347 = 2147483647;
                    }
#line 1099 "VectorModule.cs"
                    int index = csharp2cuda_temp_347;
                    while (true)
                    {
#line 1099 "VectorModule.cs"
                        int csharp2cuda_temp_350 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_350))))
                            break;
#line 1100 "VectorModule.cs"
#line 1100 "VectorModule.cs"
                        float* csharp2cuda_temp_351 = &((result)[index]);
                        (*(csharp2cuda_temp_351) = first_scalar);
#line 1099 "VectorModule.cs"
                        int* csharp2cuda_temp_348 = &(index);
#line 1099 "VectorModule.cs"
                        int csharp2cuda_temp_349 = *(csharp2cuda_temp_348);
                        (*(csharp2cuda_temp_348) = csharp2cuda_i32_add(csharp2cuda_temp_349, threads));
                    }
                }
#line 1101 "VectorModule.cs"
                break;
            }
#line 1103 "VectorModule.cs"
        case 38:
#line 1104 "VectorModule.cs"
#line 1104 "VectorModule.cs"
            int csharp2cuda_temp_352 = (first)->count;
#line 1104 "VectorModule.cs"
            bool csharp2cuda_temp_353 = mathblocks_set_vector_shape(output, csharp2cuda_temp_352, thread);
            if ((!(csharp2cuda_temp_353)))
            {
#line 1105 "VectorModule.cs"
                break;
            }
#line 1106 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1107 "VectorModule.cs"
            {
#line 1107 "VectorModule.cs"
                bool csharp2cuda_temp_354 = (output)->valid;
#line 1107 "VectorModule.cs"
                int csharp2cuda_temp_355;
#line 1107 "VectorModule.cs"
                if (csharp2cuda_temp_354)
                {
#line 1107 "VectorModule.cs"
                    csharp2cuda_temp_355 = row;
                }
                else
                {
#line 1107 "VectorModule.cs"
                    csharp2cuda_temp_355 = 2147483647;
                }
#line 1107 "VectorModule.cs"
                int index = csharp2cuda_temp_355;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1108 "VectorModule.cs"
                    {
#line 1109 "VectorModule.cs"
#line 1109 "VectorModule.cs"
                        float* csharp2cuda_temp_358 = &((result)[index]);
#line 1109 "VectorModule.cs"
                        float csharp2cuda_temp_359 = (a)[csharp2cuda_i32_sub(csharp2cuda_i32_sub(first_count, index), 1)];
                        (*(csharp2cuda_temp_358) = csharp2cuda_temp_359);
#line 1110 "VectorModule.cs"
#line 1110 "VectorModule.cs"
                        float csharp2cuda_temp_360 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_360))))
                        {
#line 1110 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 1107 "VectorModule.cs"
                    int* csharp2cuda_temp_356 = &(index);
#line 1107 "VectorModule.cs"
                    int csharp2cuda_temp_357 = *(csharp2cuda_temp_356);
                    (*(csharp2cuda_temp_356) = csharp2cuda_i32_add(csharp2cuda_temp_357, threads));
                }
            }
#line 1112 "VectorModule.cs"
            break;
#line 1113 "VectorModule.cs"
        case 39:
#line 1114 "VectorModule.cs"
#line 1114 "VectorModule.cs"
            int csharp2cuda_temp_361 = (first)->count;
#line 1114 "VectorModule.cs"
            bool csharp2cuda_temp_362 = mathblocks_set_vector_shape(output, csharp2cuda_temp_361, thread);
            if ((!(csharp2cuda_temp_362)))
            {
#line 1115 "VectorModule.cs"
                break;
            }
#line 1116 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1117 "VectorModule.cs"
            {
#line 1117 "VectorModule.cs"
                bool csharp2cuda_temp_363 = (output)->valid;
#line 1117 "VectorModule.cs"
                int csharp2cuda_temp_364;
#line 1117 "VectorModule.cs"
                if (csharp2cuda_temp_363)
                {
#line 1117 "VectorModule.cs"
                    csharp2cuda_temp_364 = row;
                }
                else
                {
#line 1117 "VectorModule.cs"
                    csharp2cuda_temp_364 = 2147483647;
                }
#line 1117 "VectorModule.cs"
                int index = csharp2cuda_temp_364;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1118 "VectorModule.cs"
                    {
#line 1119 "VectorModule.cs"
#line 1119 "VectorModule.cs"
                        float* csharp2cuda_temp_367 = &((result)[index]);
#line 1119 "VectorModule.cs"
                        float csharp2cuda_temp_368 = (a)[index];
                        (*(csharp2cuda_temp_367) = __fmul_rn(csharp2cuda_temp_368, second_scalar));
#line 1120 "VectorModule.cs"
#line 1120 "VectorModule.cs"
                        float csharp2cuda_temp_369 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_369))))
                        {
#line 1120 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 1117 "VectorModule.cs"
                    int* csharp2cuda_temp_365 = &(index);
#line 1117 "VectorModule.cs"
                    int csharp2cuda_temp_366 = *(csharp2cuda_temp_365);
                    (*(csharp2cuda_temp_365) = csharp2cuda_i32_add(csharp2cuda_temp_366, threads));
                }
            }
#line 1122 "VectorModule.cs"
            break;
#line 1123 "VectorModule.cs"
        case 40:
#line 1124 "VectorModule.cs"
#line 1124 "VectorModule.cs"
            int csharp2cuda_temp_370 = (first)->count;
#line 1124 "VectorModule.cs"
            int csharp2cuda_temp_371 = (second)->count;
#line 1124 "VectorModule.cs"
            bool csharp2cuda_temp_372;
#line 1124 "VectorModule.cs"
            if (!(((csharp2cuda_temp_370) != (csharp2cuda_temp_371))))
            {
#line 1124 "VectorModule.cs"
                int csharp2cuda_temp_373 = (first)->count;
#line 1124 "VectorModule.cs"
                int csharp2cuda_temp_374 = (third)->count;
#line 1124 "VectorModule.cs"
                csharp2cuda_temp_372 = ((csharp2cuda_temp_373) != (csharp2cuda_temp_374));
            }
            else
            {
#line 1124 "VectorModule.cs"
                csharp2cuda_temp_372 = true;
            }
            if (csharp2cuda_temp_372)
#line 1125 "VectorModule.cs"
            {
#line 1126 "VectorModule.cs"
                if (((thread) == (0)))
                {
#line 1126 "VectorModule.cs"
#line 1126 "VectorModule.cs"
                    int* csharp2cuda_temp_375 = &((output)->valid);
                    (*(csharp2cuda_temp_375) = 0);
                }
#line 1127 "VectorModule.cs"
                break;
            }
#line 1129 "VectorModule.cs"
#line 1129 "VectorModule.cs"
            int csharp2cuda_temp_376 = (first)->count;
#line 1129 "VectorModule.cs"
            bool csharp2cuda_temp_377 = mathblocks_set_vector_shape(output, csharp2cuda_temp_376, thread);
            if ((!(csharp2cuda_temp_377)))
            {
#line 1130 "VectorModule.cs"
                break;
            }
#line 1131 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1132 "VectorModule.cs"
            {
#line 1132 "VectorModule.cs"
                bool csharp2cuda_temp_378 = (output)->valid;
#line 1132 "VectorModule.cs"
                int csharp2cuda_temp_379;
#line 1132 "VectorModule.cs"
                if (csharp2cuda_temp_378)
                {
#line 1132 "VectorModule.cs"
                    csharp2cuda_temp_379 = row;
                }
                else
                {
#line 1132 "VectorModule.cs"
                    csharp2cuda_temp_379 = 2147483647;
                }
#line 1132 "VectorModule.cs"
                int index = csharp2cuda_temp_379;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1133 "VectorModule.cs"
                    {
#line 1135 "VectorModule.cs"
#line 1135 "VectorModule.cs"
                        float csharp2cuda_temp_382 = (b)[index];
#line 1135 "VectorModule.cs"
                        bool csharp2cuda_temp_383;
#line 1135 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_382)))))
                        {
#line 1135 "VectorModule.cs"
                            float csharp2cuda_temp_384 = (c)[index];
#line 1135 "VectorModule.cs"
                            csharp2cuda_temp_383 = (!(isfinite(csharp2cuda_temp_384)));
                        }
                        else
                        {
#line 1135 "VectorModule.cs"
                            csharp2cuda_temp_383 = true;
                        }
                        if (csharp2cuda_temp_383)
                        {
#line 1135 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 1136 "VectorModule.cs"
#line 1136 "VectorModule.cs"
                        float* csharp2cuda_temp_385 = &((result)[index]);
#line 1136 "VectorModule.cs"
                        bool csharp2cuda_temp_386 = (boolean_a)[index];
#line 1136 "VectorModule.cs"
                        float csharp2cuda_temp_387;
#line 1136 "VectorModule.cs"
                        if (csharp2cuda_temp_386)
                        {
#line 1136 "VectorModule.cs"
                            csharp2cuda_temp_387 = (b)[index];
                        }
                        else
                        {
#line 1136 "VectorModule.cs"
                            csharp2cuda_temp_387 = (c)[index];
                        }
                        (*(csharp2cuda_temp_385) = csharp2cuda_temp_387);
                    }
#line 1132 "VectorModule.cs"
                    int* csharp2cuda_temp_380 = &(index);
#line 1132 "VectorModule.cs"
                    int csharp2cuda_temp_381 = *(csharp2cuda_temp_380);
                    (*(csharp2cuda_temp_380) = csharp2cuda_i32_add(csharp2cuda_temp_381, threads));
                }
            }
#line 1138 "VectorModule.cs"
            break;
#line 1139 "VectorModule.cs"
        case 42:
#line 1140 "VectorModule.cs"
            {
#line 1141 "VectorModule.cs"
                int slice_start = 0;
#line 1142 "VectorModule.cs"
                int length = 0;
#line 1143 "VectorModule.cs"
#line 1143 "VectorModule.cs"
                float csharp2cuda_temp_388 = (second)->scalar_value;
#line 1143 "VectorModule.cs"
                int* csharp2cuda_temp_389 = &(slice_start);
#line 1143 "VectorModule.cs"
                bool csharp2cuda_temp_390 = mathblocks_nonnegative_integer(csharp2cuda_temp_388, csharp2cuda_temp_389);
#line 1143 "VectorModule.cs"
                bool csharp2cuda_temp_391;
#line 1143 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_390))))
                {
#line 1144 "VectorModule.cs"
                    float csharp2cuda_temp_392 = (third)->scalar_value;
#line 1144 "VectorModule.cs"
                    int* csharp2cuda_temp_393 = &(length);
#line 1144 "VectorModule.cs"
                    bool csharp2cuda_temp_394 = mathblocks_nonnegative_integer(csharp2cuda_temp_392, csharp2cuda_temp_393);
#line 1143 "VectorModule.cs"
                    csharp2cuda_temp_391 = (!(csharp2cuda_temp_394));
                }
                else
                {
#line 1143 "VectorModule.cs"
                    csharp2cuda_temp_391 = true;
                }
#line 1143 "VectorModule.cs"
                bool csharp2cuda_temp_395;
#line 1143 "VectorModule.cs"
                if (!(csharp2cuda_temp_391))
                {
#line 1145 "VectorModule.cs"
                    int csharp2cuda_temp_396 = (first)->count;
#line 1143 "VectorModule.cs"
                    csharp2cuda_temp_395 = ((slice_start) > (csharp2cuda_temp_396));
                }
                else
                {
#line 1143 "VectorModule.cs"
                    csharp2cuda_temp_395 = true;
                }
#line 1143 "VectorModule.cs"
                bool csharp2cuda_temp_397;
#line 1143 "VectorModule.cs"
                if (!(csharp2cuda_temp_395))
                {
#line 1145 "VectorModule.cs"
                    int csharp2cuda_temp_398 = (first)->count;
#line 1143 "VectorModule.cs"
                    csharp2cuda_temp_397 = ((length) > (csharp2cuda_i32_sub(csharp2cuda_temp_398, slice_start)));
                }
                else
                {
#line 1143 "VectorModule.cs"
                    csharp2cuda_temp_397 = true;
                }
                if (csharp2cuda_temp_397)
#line 1146 "VectorModule.cs"
                {
#line 1147 "VectorModule.cs"
                    if (((thread) == (0)))
                    {
#line 1147 "VectorModule.cs"
#line 1147 "VectorModule.cs"
                        int* csharp2cuda_temp_399 = &((output)->valid);
                        (*(csharp2cuda_temp_399) = 0);
                    }
#line 1148 "VectorModule.cs"
                    break;
                }
#line 1150 "VectorModule.cs"
#line 1150 "VectorModule.cs"
                bool csharp2cuda_temp_400 = mathblocks_set_vector_shape(output, length, thread);
                if ((!(csharp2cuda_temp_400)))
                {
#line 1151 "VectorModule.cs"
                    break;
                }
#line 1152 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 1153 "VectorModule.cs"
                if ((output)->valid)
#line 1154 "VectorModule.cs"
                {
#line 1155 "VectorModule.cs"
                    float csharp2cuda_temp_401 = (second)->scalar_value;
#line 1155 "VectorModule.cs"
                    int start = csharp2cuda_f64_to_i32(csharp2cuda_temp_401);
#line 1156 "VectorModule.cs"
                    {
#line 1156 "VectorModule.cs"
                        int index = row;
                        while (true)
                        {
#line 1156 "VectorModule.cs"
                            int csharp2cuda_temp_404 = (output)->count;
                            if (!(((index) < (csharp2cuda_temp_404))))
                                break;
#line 1157 "VectorModule.cs"
#line 1157 "VectorModule.cs"
                            float* csharp2cuda_temp_405 = &((result)[index]);
#line 1157 "VectorModule.cs"
                            float csharp2cuda_temp_406 = (a)[csharp2cuda_i32_add(start, index)];
                            (*(csharp2cuda_temp_405) = csharp2cuda_temp_406);
#line 1156 "VectorModule.cs"
                            int* csharp2cuda_temp_402 = &(index);
#line 1156 "VectorModule.cs"
                            int csharp2cuda_temp_403 = *(csharp2cuda_temp_402);
                            (*(csharp2cuda_temp_402) = csharp2cuda_i32_add(csharp2cuda_temp_403, threads));
                        }
                    }
                }
#line 1161 "VectorModule.cs"
                {
#line 1161 "VectorModule.cs"
                    bool csharp2cuda_temp_407 = (output)->valid;
#line 1161 "VectorModule.cs"
                    int csharp2cuda_temp_408;
#line 1161 "VectorModule.cs"
                    if (csharp2cuda_temp_407)
                    {
#line 1161 "VectorModule.cs"
                        csharp2cuda_temp_408 = row;
                    }
                    else
                    {
#line 1161 "VectorModule.cs"
                        csharp2cuda_temp_408 = 2147483647;
                    }
#line 1161 "VectorModule.cs"
                    int index = csharp2cuda_temp_408;
                    while (true)
                    {
                        if (!(((index) < (first_count))))
                            break;
#line 1162 "VectorModule.cs"
#line 1162 "VectorModule.cs"
                        float csharp2cuda_temp_411 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_411))))
                        {
#line 1162 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 1161 "VectorModule.cs"
                        int* csharp2cuda_temp_409 = &(index);
#line 1161 "VectorModule.cs"
                        int csharp2cuda_temp_410 = *(csharp2cuda_temp_409);
                        (*(csharp2cuda_temp_409) = csharp2cuda_i32_add(csharp2cuda_temp_410, threads));
                    }
                }
#line 1163 "VectorModule.cs"
                break;
            }
#line 1165 "VectorModule.cs"
        case 43:
#line 1166 "VectorModule.cs"
#line 1166 "VectorModule.cs"
            int csharp2cuda_temp_412 = (first)->count;
#line 1166 "VectorModule.cs"
            bool csharp2cuda_temp_413 = mathblocks_set_vector_shape(output, csharp2cuda_temp_412, thread);
            if ((!(csharp2cuda_temp_413)))
            {
#line 1167 "VectorModule.cs"
                break;
            }
#line 1168 "VectorModule.cs"
            if (((thread) == (0)))
#line 1169 "VectorModule.cs"
            {
#line 1171 "VectorModule.cs"
#line 1171 "VectorModule.cs"
                int csharp2cuda_temp_414 = (first)->count;
#line 1171 "VectorModule.cs"
                bool csharp2cuda_temp_415;
#line 1171 "VectorModule.cs"
                if (((csharp2cuda_temp_414) > (0)))
                {
#line 1171 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_416 = (output)->scratch_pointer;
#line 1171 "VectorModule.cs"
                    csharp2cuda_temp_415 = ((csharp2cuda_temp_416) == (((unsigned long long)(0))));
                }
                else
                {
#line 1171 "VectorModule.cs"
                    csharp2cuda_temp_415 = false;
                }
                if (csharp2cuda_temp_415)
                {
#line 1172 "VectorModule.cs"
#line 1172 "VectorModule.cs"
                    int* csharp2cuda_temp_417 = &((output)->valid);
                    (*(csharp2cuda_temp_417) = 0);
                }
                else
                {
#line 1174 "VectorModule.cs"
                    mathblocks_copy_and_sort(first, output);
                }
            }
#line 1176 "VectorModule.cs"
            break;
#line 1177 "VectorModule.cs"
        case 46:
#line 1178 "VectorModule.cs"
#line 1178 "VectorModule.cs"
            int csharp2cuda_temp_418 = (first)->count;
#line 1178 "VectorModule.cs"
            bool csharp2cuda_temp_419 = mathblocks_set_vector_shape(output, csharp2cuda_temp_418, thread);
            if ((!(csharp2cuda_temp_419)))
            {
#line 1179 "VectorModule.cs"
                break;
            }
#line 1180 "VectorModule.cs"
            if (((thread) == (0)))
#line 1181 "VectorModule.cs"
            {
#line 1183 "VectorModule.cs"
#line 1183 "VectorModule.cs"
                int csharp2cuda_temp_420 = (first)->count;
                if (((csharp2cuda_temp_420) <= (0)))
                {
#line 1184 "VectorModule.cs"
                    break;
                }
#line 1185 "VectorModule.cs"
                float mean = 0.0f;
#line 1186 "VectorModule.cs"
                float deviation = 0.0f;
#line 1187 "VectorModule.cs"
                float scale = 1.0f;
#line 1188 "VectorModule.cs"
#line 1188 "VectorModule.cs"
                int csharp2cuda_temp_421 = (first)->count;
#line 1188 "VectorModule.cs"
                float* csharp2cuda_temp_422 = &(mean);
#line 1188 "VectorModule.cs"
                float* csharp2cuda_temp_423 = &(deviation);
#line 1188 "VectorModule.cs"
                float* csharp2cuda_temp_424 = &(scale);
                mathblocks_vector_standardize_moments(a, csharp2cuda_temp_421, csharp2cuda_temp_422, csharp2cuda_temp_423, csharp2cuda_temp_424);
#line 1189 "VectorModule.cs"
                {
#line 1189 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1189 "VectorModule.cs"
                        int csharp2cuda_temp_426 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_426))))
                            break;
#line 1190 "VectorModule.cs"
                        {
#line 1191 "VectorModule.cs"
#line 1191 "VectorModule.cs"
                            float* csharp2cuda_temp_427 = &((result)[index]);
#line 1191 "VectorModule.cs"
                            float csharp2cuda_temp_428 = (a)[index];
#line 1191 "VectorModule.cs"
                            float csharp2cuda_temp_429 = __fdiv_rn(__fsub_rn(__fmul_rn(csharp2cuda_temp_428, scale), mean), deviation);
                            (*(csharp2cuda_temp_427) = csharp2cuda_temp_429);
#line 1192 "VectorModule.cs"
#line 1192 "VectorModule.cs"
                            float csharp2cuda_temp_430 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_430))))
                            {
#line 1192 "VectorModule.cs"
#line 1192 "VectorModule.cs"
                                int* csharp2cuda_temp_431 = &((output)->valid);
                                (*(csharp2cuda_temp_431) = 0);
                            }
                        }
#line 1189 "VectorModule.cs"
                        int* csharp2cuda_temp_425 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_425));
                    }
                }
            }
#line 1195 "VectorModule.cs"
            break;
#line 1196 "VectorModule.cs"
        case 49:
#line 1197 "VectorModule.cs"
            if (((thread) == (0)))
#line 1198 "VectorModule.cs"
            {
#line 1199 "VectorModule.cs"
                int count = 0;
#line 1200 "VectorModule.cs"
                {
#line 1200 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1200 "VectorModule.cs"
                        int csharp2cuda_temp_433 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_433))))
                            break;
#line 1201 "VectorModule.cs"
                        {
#line 1203 "VectorModule.cs"
                            bool stored = mathblocks_result_fits(output, ((long long)(count)));
#line 1204 "VectorModule.cs"
                            int csharp2cuda_temp_434;
#line 1204 "VectorModule.cs"
                            if (stored)
                            {
#line 1204 "VectorModule.cs"
                                csharp2cuda_temp_434 = count;
                            }
                            else
                            {
#line 1204 "VectorModule.cs"
                                csharp2cuda_temp_434 = index;
                            }
#line 1204 "VectorModule.cs"
                            int seen_count = csharp2cuda_temp_434;
#line 1205 "VectorModule.cs"
                            bool found = false;
#line 1206 "VectorModule.cs"
                            {
#line 1206 "VectorModule.cs"
                                int prior = 0;
                                while (true)
                                {
                                    if (!(((prior) < (seen_count))))
                                        break;
#line 1207 "VectorModule.cs"
                                    {
#line 1208 "VectorModule.cs"
                                        float csharp2cuda_temp_436;
#line 1208 "VectorModule.cs"
                                        if (stored)
                                        {
#line 1208 "VectorModule.cs"
                                            csharp2cuda_temp_436 = (result)[prior];
                                        }
                                        else
                                        {
#line 1208 "VectorModule.cs"
                                            csharp2cuda_temp_436 = (a)[prior];
                                        }
#line 1208 "VectorModule.cs"
                                        float earlier = csharp2cuda_temp_436;
#line 1209 "VectorModule.cs"
#line 1209 "VectorModule.cs"
                                        float csharp2cuda_temp_437 = (a)[index];
                                        if (((earlier) == (csharp2cuda_temp_437)))
#line 1209 "VectorModule.cs"
                                        {
#line 1209 "VectorModule.cs"
#line 1209 "VectorModule.cs"
                                            bool* csharp2cuda_temp_438 = &(found);
                                            (*(csharp2cuda_temp_438) = true);
#line 1209 "VectorModule.cs"
                                            break;
                                        }
                                    }
#line 1206 "VectorModule.cs"
                                    int* csharp2cuda_temp_435 = &(prior);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_435));
                                }
                            }
#line 1211 "VectorModule.cs"
                            if (found)
                            {
#line 1212 "VectorModule.cs"
                                goto csharp2cuda_for_continue_28;
                            }
#line 1213 "VectorModule.cs"
                            if (mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(count)), ((long long)(1)))))
                            {
#line 1214 "VectorModule.cs"
#line 1214 "VectorModule.cs"
                                float* csharp2cuda_temp_439 = &((result)[count]);
#line 1214 "VectorModule.cs"
                                float csharp2cuda_temp_440 = (a)[index];
                                (*(csharp2cuda_temp_439) = csharp2cuda_temp_440);
                            }
#line 1215 "VectorModule.cs"
#line 1215 "VectorModule.cs"
                            int* csharp2cuda_temp_441 = &(count);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_441));
                        }
                        csharp2cuda_for_continue_28:
#line 1200 "VectorModule.cs"
                        int* csharp2cuda_temp_432 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_432));
                    }
                }
#line 1217 "VectorModule.cs"
#line 1217 "VectorModule.cs"
                bool csharp2cuda_temp_442 = mathblocks_set_vector_shape(output, count, thread);
                if ((!(csharp2cuda_temp_442)))
                {
#line 1218 "VectorModule.cs"
                    break;
                }
            }
#line 1220 "VectorModule.cs"
            break;
#line 1221 "VectorModule.cs"
        case 50:
        case 52:
        case 55:
#line 1224 "VectorModule.cs"
            {
#line 1225 "VectorModule.cs"
                if (((thread) == (0)))
#line 1226 "VectorModule.cs"
                {
#line 1227 "VectorModule.cs"
#line 1227 "VectorModule.cs"
                    int* csharp2cuda_temp_443 = &((output)->boolean_value);
#line 1227 "VectorModule.cs"
                    int csharp2cuda_temp_444;
#line 1227 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 1227 "VectorModule.cs"
                        csharp2cuda_temp_444 = 1;
                    }
                    else
                    {
#line 1227 "VectorModule.cs"
                        csharp2cuda_temp_444 = 0;
                    }
                    (*(csharp2cuda_temp_443) = csharp2cuda_temp_444);
#line 1228 "VectorModule.cs"
#line 1228 "VectorModule.cs"
                    float* csharp2cuda_temp_445 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_445) = 0.0f);
                }
#line 1230 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 1231 "VectorModule.cs"
                int local_count = 0;
#line 1232 "VectorModule.cs"
                bool local_all = true;
#line 1233 "VectorModule.cs"
                bool local_any = false;
#line 1234 "VectorModule.cs"
                {
#line 1234 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
                        if (!(((index) < (first_count))))
                            break;
#line 1235 "VectorModule.cs"
                        {
#line 1236 "VectorModule.cs"
                            int csharp2cuda_temp_448 = (boolean_a)[index];
#line 1236 "VectorModule.cs"
                            bool value = ((csharp2cuda_temp_448) != (0));
#line 1237 "VectorModule.cs"
                            if (value)
                            {
#line 1237 "VectorModule.cs"
#line 1237 "VectorModule.cs"
                                int* csharp2cuda_temp_449 = &(local_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_449));
                            }
#line 1238 "VectorModule.cs"
#line 1238 "VectorModule.cs"
                            bool* csharp2cuda_temp_450 = &(local_all);
#line 1238 "VectorModule.cs"
                            bool csharp2cuda_temp_451;
#line 1238 "VectorModule.cs"
                            if (local_all)
                            {
#line 1238 "VectorModule.cs"
                                csharp2cuda_temp_451 = value;
                            }
                            else
                            {
#line 1238 "VectorModule.cs"
                                csharp2cuda_temp_451 = false;
                            }
                            (*(csharp2cuda_temp_450) = csharp2cuda_temp_451);
#line 1239 "VectorModule.cs"
#line 1239 "VectorModule.cs"
                            bool* csharp2cuda_temp_452 = &(local_any);
#line 1239 "VectorModule.cs"
                            bool csharp2cuda_temp_453;
#line 1239 "VectorModule.cs"
                            if (!(local_any))
                            {
#line 1239 "VectorModule.cs"
                                csharp2cuda_temp_453 = value;
                            }
                            else
                            {
#line 1239 "VectorModule.cs"
                                csharp2cuda_temp_453 = true;
                            }
                            (*(csharp2cuda_temp_452) = csharp2cuda_temp_453);
                        }
#line 1234 "VectorModule.cs"
                        int* csharp2cuda_temp_446 = &(index);
#line 1234 "VectorModule.cs"
                        int csharp2cuda_temp_447 = *(csharp2cuda_temp_446);
                        (*(csharp2cuda_temp_446) = csharp2cuda_i32_add(csharp2cuda_temp_447, threads));
                    }
                }
#line 1247 "VectorModule.cs"
                int lane = csharp2cuda_i32_rem(threadIdx.x, 32);
#line 1248 "VectorModule.cs"
                if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(threadIdx.x, lane), 32)) <= (blockDim.x)))
#line 1249 "VectorModule.cs"
                {
#line 1250 "VectorModule.cs"
                    int csharp2cuda_temp_454;
#line 1250 "VectorModule.cs"
                    if (((opcode) == (55)))
                    {
#line 1250 "VectorModule.cs"
                        csharp2cuda_temp_454 = local_count;
                    }
                    else
                    {
#line 1250 "VectorModule.cs"
                        int csharp2cuda_temp_455;
#line 1250 "VectorModule.cs"
                        if (((opcode) == (50)))
                        {
#line 1250 "VectorModule.cs"
                            int csharp2cuda_temp_456;
#line 1250 "VectorModule.cs"
                            if (local_all)
                            {
#line 1250 "VectorModule.cs"
                                csharp2cuda_temp_456 = 1;
                            }
                            else
                            {
#line 1250 "VectorModule.cs"
                                csharp2cuda_temp_456 = 0;
                            }
#line 1250 "VectorModule.cs"
                            csharp2cuda_temp_455 = csharp2cuda_temp_456;
                        }
                        else
                        {
#line 1250 "VectorModule.cs"
                            int csharp2cuda_temp_457;
#line 1250 "VectorModule.cs"
                            if (local_any)
                            {
#line 1250 "VectorModule.cs"
                                csharp2cuda_temp_457 = 1;
                            }
                            else
                            {
#line 1250 "VectorModule.cs"
                                csharp2cuda_temp_457 = 0;
                            }
#line 1250 "VectorModule.cs"
                            csharp2cuda_temp_455 = csharp2cuda_temp_457;
                        }
#line 1250 "VectorModule.cs"
                        csharp2cuda_temp_454 = csharp2cuda_temp_455;
                    }
#line 1250 "VectorModule.cs"
                    int combined = csharp2cuda_temp_454;
#line 1251 "VectorModule.cs"
                    {
#line 1251 "VectorModule.cs"
                        int offset = 16;
                        while (true)
                        {
                            if (!(((offset) > (0))))
                                break;
#line 1252 "VectorModule.cs"
                            {
#line 1253 "VectorModule.cs"
                                int other = __shfl_down_sync(4294967295u, combined, ((unsigned int)(offset)), 32);
#line 1254 "VectorModule.cs"
#line 1254 "VectorModule.cs"
                                int* csharp2cuda_temp_460 = &(combined);
#line 1254 "VectorModule.cs"
                                int csharp2cuda_temp_461;
#line 1254 "VectorModule.cs"
                                if (((opcode) == (55)))
                                {
#line 1254 "VectorModule.cs"
                                    csharp2cuda_temp_461 = csharp2cuda_i32_add(combined, other);
                                }
                                else
                                {
#line 1254 "VectorModule.cs"
                                    int csharp2cuda_temp_462;
#line 1254 "VectorModule.cs"
                                    if (((opcode) == (50)))
                                    {
#line 1254 "VectorModule.cs"
                                        csharp2cuda_temp_462 = csharp2cuda_i32_and(combined, other);
                                    }
                                    else
                                    {
#line 1254 "VectorModule.cs"
                                        csharp2cuda_temp_462 = csharp2cuda_i32_or(combined, other);
                                    }
#line 1254 "VectorModule.cs"
                                    csharp2cuda_temp_461 = csharp2cuda_temp_462;
                                }
                                (*(csharp2cuda_temp_460) = csharp2cuda_temp_461);
                            }
#line 1251 "VectorModule.cs"
                            int* csharp2cuda_temp_458 = &(offset);
#line 1251 "VectorModule.cs"
                            int csharp2cuda_temp_459 = *(csharp2cuda_temp_458);
                            (*(csharp2cuda_temp_458) = csharp2cuda_i32_div(csharp2cuda_temp_459, 2));
                        }
                    }
#line 1256 "VectorModule.cs"
#line 1256 "VectorModule.cs"
                    int* csharp2cuda_temp_463 = &(local_count);
#line 1256 "VectorModule.cs"
                    int csharp2cuda_temp_464;
#line 1256 "VectorModule.cs"
                    if (((lane) == (0)))
                    {
#line 1256 "VectorModule.cs"
                        csharp2cuda_temp_464 = combined;
                    }
                    else
                    {
#line 1256 "VectorModule.cs"
                        csharp2cuda_temp_464 = 0;
                    }
                    (*(csharp2cuda_temp_463) = csharp2cuda_temp_464);
#line 1257 "VectorModule.cs"
#line 1257 "VectorModule.cs"
                    bool* csharp2cuda_temp_465 = &(local_all);
#line 1257 "VectorModule.cs"
                    bool csharp2cuda_temp_466;
#line 1257 "VectorModule.cs"
                    if (!(((lane) != (0))))
                    {
#line 1257 "VectorModule.cs"
                        csharp2cuda_temp_466 = ((combined) != (0));
                    }
                    else
                    {
#line 1257 "VectorModule.cs"
                        csharp2cuda_temp_466 = true;
                    }
                    (*(csharp2cuda_temp_465) = csharp2cuda_temp_466);
#line 1258 "VectorModule.cs"
#line 1258 "VectorModule.cs"
                    bool* csharp2cuda_temp_467 = &(local_any);
#line 1258 "VectorModule.cs"
                    bool csharp2cuda_temp_468;
#line 1258 "VectorModule.cs"
                    if (((lane) == (0)))
                    {
#line 1258 "VectorModule.cs"
                        csharp2cuda_temp_468 = ((combined) != (0));
                    }
                    else
                    {
#line 1258 "VectorModule.cs"
                        csharp2cuda_temp_468 = false;
                    }
                    (*(csharp2cuda_temp_467) = csharp2cuda_temp_468);
                }
#line 1260 "VectorModule.cs"
#line 1260 "VectorModule.cs"
                bool csharp2cuda_temp_469;
#line 1260 "VectorModule.cs"
                if (((opcode) == (55)))
                {
#line 1260 "VectorModule.cs"
                    csharp2cuda_temp_469 = ((local_count) != (0));
                }
                else
                {
#line 1260 "VectorModule.cs"
                    csharp2cuda_temp_469 = false;
                }
                if (csharp2cuda_temp_469)
                {
#line 1261 "VectorModule.cs"
                    atomicAdd(&((output)->boolean_value), local_count);
                }
                else
                {
#line 1262 "VectorModule.cs"
#line 1262 "VectorModule.cs"
                    bool csharp2cuda_temp_470;
#line 1262 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 1262 "VectorModule.cs"
                        csharp2cuda_temp_470 = (!(local_all));
                    }
                    else
                    {
#line 1262 "VectorModule.cs"
                        csharp2cuda_temp_470 = false;
                    }
                    if (csharp2cuda_temp_470)
                    {
#line 1263 "VectorModule.cs"
                        atomicExch(&((output)->boolean_value), 0);
                    }
                    else
                    {
#line 1264 "VectorModule.cs"
#line 1264 "VectorModule.cs"
                        bool csharp2cuda_temp_471;
#line 1264 "VectorModule.cs"
                        if (((opcode) == (52)))
                        {
#line 1264 "VectorModule.cs"
                            csharp2cuda_temp_471 = local_any;
                        }
                        else
                        {
#line 1264 "VectorModule.cs"
                            csharp2cuda_temp_471 = false;
                        }
                        if (csharp2cuda_temp_471)
                        {
#line 1265 "VectorModule.cs"
                            atomicExch(&((output)->boolean_value), 1);
                        }
                    }
                }
#line 1266 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 1267 "VectorModule.cs"
#line 1267 "VectorModule.cs"
                bool csharp2cuda_temp_472;
#line 1267 "VectorModule.cs"
                if (!(((phase) == (0))))
                {
#line 1267 "VectorModule.cs"
                    csharp2cuda_temp_472 = ((phase) == (3));
                }
                else
                {
#line 1267 "VectorModule.cs"
                    csharp2cuda_temp_472 = true;
                }
#line 1267 "VectorModule.cs"
                bool csharp2cuda_temp_473;
#line 1267 "VectorModule.cs"
                if (csharp2cuda_temp_472)
                {
#line 1267 "VectorModule.cs"
                    csharp2cuda_temp_473 = ((threadIdx.x) == (0));
                }
                else
                {
#line 1267 "VectorModule.cs"
                    csharp2cuda_temp_473 = false;
                }
#line 1267 "VectorModule.cs"
                bool csharp2cuda_temp_474;
#line 1267 "VectorModule.cs"
                if (csharp2cuda_temp_473)
                {
#line 1267 "VectorModule.cs"
                    csharp2cuda_temp_474 = ((opcode) == (55));
                }
                else
                {
#line 1267 "VectorModule.cs"
                    csharp2cuda_temp_474 = false;
                }
                if (csharp2cuda_temp_474)
#line 1268 "VectorModule.cs"
                {
#line 1269 "VectorModule.cs"
#line 1269 "VectorModule.cs"
                    float* csharp2cuda_temp_475 = &((output)->scalar_value);
#line 1269 "VectorModule.cs"
                    int csharp2cuda_temp_476 = (output)->boolean_value;
                    (*(csharp2cuda_temp_475) = ((float)(csharp2cuda_temp_476)));
#line 1270 "VectorModule.cs"
#line 1270 "VectorModule.cs"
                    int* csharp2cuda_temp_477 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_477) = 0);
                }
#line 1272 "VectorModule.cs"
                break;
            }
#line 1274 "VectorModule.cs"
        case 51:
        case 54:
        case 57:
#line 1277 "VectorModule.cs"
#line 1277 "VectorModule.cs"
            int csharp2cuda_temp_478 = (first)->count;
#line 1277 "VectorModule.cs"
            int csharp2cuda_temp_479 = (second)->count;
            if (((csharp2cuda_temp_478) != (csharp2cuda_temp_479)))
#line 1278 "VectorModule.cs"
            {
#line 1279 "VectorModule.cs"
                if (((thread) == (0)))
                {
#line 1279 "VectorModule.cs"
#line 1279 "VectorModule.cs"
                    int* csharp2cuda_temp_480 = &((output)->valid);
                    (*(csharp2cuda_temp_480) = 0);
                }
#line 1280 "VectorModule.cs"
                break;
            }
#line 1282 "VectorModule.cs"
#line 1282 "VectorModule.cs"
            int csharp2cuda_temp_481 = (first)->count;
#line 1282 "VectorModule.cs"
            bool csharp2cuda_temp_482 = mathblocks_set_vector_shape(output, csharp2cuda_temp_481, thread);
            if ((!(csharp2cuda_temp_482)))
            {
#line 1283 "VectorModule.cs"
                break;
            }
#line 1284 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1285 "VectorModule.cs"
            {
#line 1285 "VectorModule.cs"
                bool csharp2cuda_temp_483 = (output)->valid;
#line 1285 "VectorModule.cs"
                int csharp2cuda_temp_484;
#line 1285 "VectorModule.cs"
                if (csharp2cuda_temp_483)
                {
#line 1285 "VectorModule.cs"
                    csharp2cuda_temp_484 = row;
                }
                else
                {
#line 1285 "VectorModule.cs"
                    csharp2cuda_temp_484 = 2147483647;
                }
#line 1285 "VectorModule.cs"
                int index = csharp2cuda_temp_484;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1286 "VectorModule.cs"
#line 1286 "VectorModule.cs"
                    int* csharp2cuda_temp_487 = &((boolean_result)[index]);
#line 1286 "VectorModule.cs"
                    bool csharp2cuda_temp_488;
#line 1286 "VectorModule.cs"
                    if (((opcode) == (51)))
                    {
#line 1286 "VectorModule.cs"
                        bool csharp2cuda_temp_489 = (boolean_a)[index];
#line 1286 "VectorModule.cs"
                        bool csharp2cuda_temp_490;
#line 1286 "VectorModule.cs"
                        if (csharp2cuda_temp_489)
                        {
#line 1286 "VectorModule.cs"
                            csharp2cuda_temp_490 = (boolean_b)[index];
                        }
                        else
                        {
#line 1286 "VectorModule.cs"
                            csharp2cuda_temp_490 = false;
                        }
#line 1286 "VectorModule.cs"
                        csharp2cuda_temp_488 = csharp2cuda_temp_490;
                    }
                    else
                    {
#line 1287 "VectorModule.cs"
                        bool csharp2cuda_temp_491;
#line 1287 "VectorModule.cs"
                        if (((opcode) == (54)))
                        {
#line 1287 "VectorModule.cs"
                            bool csharp2cuda_temp_492 = (boolean_a)[index];
#line 1287 "VectorModule.cs"
                            bool csharp2cuda_temp_493;
#line 1287 "VectorModule.cs"
                            if (!(csharp2cuda_temp_492))
                            {
#line 1287 "VectorModule.cs"
                                csharp2cuda_temp_493 = (boolean_b)[index];
                            }
                            else
                            {
#line 1287 "VectorModule.cs"
                                csharp2cuda_temp_493 = true;
                            }
#line 1287 "VectorModule.cs"
                            csharp2cuda_temp_491 = csharp2cuda_temp_493;
                        }
                        else
                        {
#line 1288 "VectorModule.cs"
                            int csharp2cuda_temp_494 = (boolean_a)[index];
#line 1288 "VectorModule.cs"
                            int csharp2cuda_temp_495 = (boolean_b)[index];
#line 1287 "VectorModule.cs"
                            csharp2cuda_temp_491 = ((csharp2cuda_temp_494) != (csharp2cuda_temp_495));
                        }
#line 1286 "VectorModule.cs"
                        csharp2cuda_temp_488 = csharp2cuda_temp_491;
                    }
                    (*(csharp2cuda_temp_487) = csharp2cuda_temp_488);
#line 1285 "VectorModule.cs"
                    int* csharp2cuda_temp_485 = &(index);
#line 1285 "VectorModule.cs"
                    int csharp2cuda_temp_486 = *(csharp2cuda_temp_485);
                    (*(csharp2cuda_temp_485) = csharp2cuda_i32_add(csharp2cuda_temp_486, threads));
                }
            }
#line 1289 "VectorModule.cs"
            break;
#line 1290 "VectorModule.cs"
        case 53:
#line 1291 "VectorModule.cs"
#line 1291 "VectorModule.cs"
            int csharp2cuda_temp_496 = (first)->count;
#line 1291 "VectorModule.cs"
            bool csharp2cuda_temp_497 = mathblocks_set_vector_shape(output, csharp2cuda_temp_496, thread);
            if ((!(csharp2cuda_temp_497)))
            {
#line 1292 "VectorModule.cs"
                break;
            }
#line 1293 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1294 "VectorModule.cs"
            {
#line 1294 "VectorModule.cs"
                bool csharp2cuda_temp_498 = (output)->valid;
#line 1294 "VectorModule.cs"
                int csharp2cuda_temp_499;
#line 1294 "VectorModule.cs"
                if (csharp2cuda_temp_498)
                {
#line 1294 "VectorModule.cs"
                    csharp2cuda_temp_499 = row;
                }
                else
                {
#line 1294 "VectorModule.cs"
                    csharp2cuda_temp_499 = 2147483647;
                }
#line 1294 "VectorModule.cs"
                int index = csharp2cuda_temp_499;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1295 "VectorModule.cs"
#line 1295 "VectorModule.cs"
                    int* csharp2cuda_temp_502 = &((boolean_result)[index]);
#line 1295 "VectorModule.cs"
                    bool csharp2cuda_temp_503 = (boolean_a)[index];
                    (*(csharp2cuda_temp_502) = (!(csharp2cuda_temp_503)));
#line 1294 "VectorModule.cs"
                    int* csharp2cuda_temp_500 = &(index);
#line 1294 "VectorModule.cs"
                    int csharp2cuda_temp_501 = *(csharp2cuda_temp_500);
                    (*(csharp2cuda_temp_500) = csharp2cuda_i32_add(csharp2cuda_temp_501, threads));
                }
            }
#line 1296 "VectorModule.cs"
            break;
#line 1297 "VectorModule.cs"
        case 56:
#line 1298 "VectorModule.cs"
            if (((thread) == (0)))
#line 1299 "VectorModule.cs"
            {
#line 1300 "VectorModule.cs"
                int count = 0;
#line 1302 "VectorModule.cs"
                {
#line 1302 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1302 "VectorModule.cs"
                        int csharp2cuda_temp_505 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_505))))
                            break;
#line 1303 "VectorModule.cs"
                        {
#line 1304 "VectorModule.cs"
#line 1304 "VectorModule.cs"
                            bool csharp2cuda_temp_506 = (boolean_a)[index];
                            if ((!(csharp2cuda_temp_506)))
                            {
#line 1305 "VectorModule.cs"
                                goto csharp2cuda_for_continue_33;
                            }
#line 1306 "VectorModule.cs"
                            if (mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(count)), ((long long)(1)))))
                            {
#line 1307 "VectorModule.cs"
#line 1307 "VectorModule.cs"
                                float* csharp2cuda_temp_507 = &((result)[count]);
                                (*(csharp2cuda_temp_507) = ((float)(index)));
                            }
#line 1308 "VectorModule.cs"
#line 1308 "VectorModule.cs"
                            int* csharp2cuda_temp_508 = &(count);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_508));
                        }
                        csharp2cuda_for_continue_33:
#line 1302 "VectorModule.cs"
                        int* csharp2cuda_temp_504 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_504));
                    }
                }
#line 1310 "VectorModule.cs"
#line 1310 "VectorModule.cs"
                bool csharp2cuda_temp_509 = mathblocks_set_vector_shape(output, count, thread);
                if ((!(csharp2cuda_temp_509)))
                {
#line 1311 "VectorModule.cs"
                    break;
                }
            }
#line 1313 "VectorModule.cs"
            break;
#line 1314 "VectorModule.cs"
        default:
#line 1315 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 1315 "VectorModule.cs"
#line 1315 "VectorModule.cs"
                int* csharp2cuda_temp_510 = &((output)->valid);
                (*(csharp2cuda_temp_510) = 0);
            }
#line 1316 "VectorModule.cs"
            break;
    }
}

#line 604 "VectorModule.cs"
__device__ float mathblocks_vector_rank_at(
    const float* values,
    int count,
    int position)
#line 609 "VectorModule.cs"
{
#line 610 "VectorModule.cs"
    int less = 0;
#line 611 "VectorModule.cs"
    int equal = 0;
#line 612 "VectorModule.cs"
    {
#line 612 "VectorModule.cs"
        int other = 0;
        while (true)
        {
            if (!(((other) < (count))))
                break;
#line 613 "VectorModule.cs"
            {
#line 614 "VectorModule.cs"
#line 614 "VectorModule.cs"
                float csharp2cuda_temp_1 = (values)[other];
#line 614 "VectorModule.cs"
                float csharp2cuda_temp_2 = (values)[position];
                if (((csharp2cuda_temp_1) < (csharp2cuda_temp_2)))
                {
#line 614 "VectorModule.cs"
#line 614 "VectorModule.cs"
                    int* csharp2cuda_temp_3 = &(less);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                }
                else
                {
#line 615 "VectorModule.cs"
#line 615 "VectorModule.cs"
                    float csharp2cuda_temp_4 = (values)[other];
#line 615 "VectorModule.cs"
                    float csharp2cuda_temp_5 = (values)[position];
                    if (((csharp2cuda_temp_4) == (csharp2cuda_temp_5)))
                    {
#line 615 "VectorModule.cs"
#line 615 "VectorModule.cs"
                        int* csharp2cuda_temp_6 = &(equal);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                    }
                }
            }
#line 612 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(other);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 617 "VectorModule.cs"
#line 617 "VectorModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(__fadd_rn(((float)(equal)), 1.0f), 2.0f);
    return __fadd_rn(((float)(less)), csharp2cuda_temp_7);
}

#line 620 "VectorModule.cs"
__device__ void mathblocks_vector_standardize_moments(
    const float* values,
    int count,
    float* mean,
    float* deviation,
    float* scale)
#line 627 "VectorModule.cs"
{
#line 629 "VectorModule.cs"
    float power = mathblocks_square_values_scale(values, count, 16);
#line 630 "VectorModule.cs"
    float csharp2cuda_temp_0 = mathblocks_scaled_sum(values, count, power);
#line 630 "VectorModule.cs"
    float average = __fdiv_rn(csharp2cuda_temp_0, ((float)(count)));
#line 631 "VectorModule.cs"
    float variance = 0.0f;
#line 632 "VectorModule.cs"
    {
#line 632 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 633 "VectorModule.cs"
            {
#line 634 "VectorModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
#line 634 "VectorModule.cs"
                float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_2, power), average);
#line 635 "VectorModule.cs"
#line 635 "VectorModule.cs"
                float* csharp2cuda_temp_3 = &(variance);
#line 635 "VectorModule.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, __fmul_rn(difference, difference)));
            }
#line 632 "VectorModule.cs"
            int* csharp2cuda_temp_1 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 637 "VectorModule.cs"
#line 637 "VectorModule.cs"
    float* csharp2cuda_temp_5 = &(variance);
#line 637 "VectorModule.cs"
    float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
    (*(csharp2cuda_temp_5) = __fdiv_rn(csharp2cuda_temp_6, ((float)(count))));
#line 638 "VectorModule.cs"
#line 638 "VectorModule.cs"
    float* csharp2cuda_temp_7 = mean;
    (*(csharp2cuda_temp_7) = average);
#line 639 "VectorModule.cs"
#line 639 "VectorModule.cs"
    float* csharp2cuda_temp_8 = scale;
    (*(csharp2cuda_temp_8) = power);
#line 641 "VectorModule.cs"
#line 641 "VectorModule.cs"
    float* csharp2cuda_temp_9 = deviation;
    (*(csharp2cuda_temp_9) = mathblocks_square_root(variance));
}

#line 647 "VectorModule.cs"
__device__ void mathblocks_vector_sync(int phase)
#line 649 "VectorModule.cs"
{
#line 650 "VectorModule.cs"
    if (((phase) != (2)))
    {
#line 651 "VectorModule.cs"
        __syncthreads();
    }
}