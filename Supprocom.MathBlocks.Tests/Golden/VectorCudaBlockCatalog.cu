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

#line 966 "VectorModule.cs"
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

#line 966 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 972 "VectorModule.cs"
{
#line 973 "VectorModule.cs"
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
#line 472 "VectorModule.cs"
                    float* csharp2cuda_temp_41 = &((result)[index]);
#line 472 "VectorModule.cs"
                    float csharp2cuda_temp_42 = (a)[index];
                    (*(csharp2cuda_temp_41) = fabsf(csharp2cuda_temp_42));
#line 471 "VectorModule.cs"
                    int* csharp2cuda_temp_39 = &(index);
#line 471 "VectorModule.cs"
                    int csharp2cuda_temp_40 = *(csharp2cuda_temp_39);
                    (*(csharp2cuda_temp_39) = csharp2cuda_i32_add(csharp2cuda_temp_40, threads));
                }
            }
#line 473 "VectorModule.cs"
            break;
#line 474 "VectorModule.cs"
        case 1:
#line 475 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 475 "VectorModule.cs"
#line 475 "VectorModule.cs"
                int csharp2cuda_temp_43 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_43);
            }
#line 476 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 477 "VectorModule.cs"
            {
#line 477 "VectorModule.cs"
                bool csharp2cuda_temp_44 = (output)->valid;
#line 477 "VectorModule.cs"
                int csharp2cuda_temp_45;
#line 477 "VectorModule.cs"
                if (csharp2cuda_temp_44)
                {
#line 477 "VectorModule.cs"
                    csharp2cuda_temp_45 = row;
                }
                else
                {
#line 477 "VectorModule.cs"
                    csharp2cuda_temp_45 = 2147483647;
                }
#line 477 "VectorModule.cs"
                int index = csharp2cuda_temp_45;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 478 "VectorModule.cs"
                    {
#line 479 "VectorModule.cs"
#line 479 "VectorModule.cs"
                        float* csharp2cuda_temp_48 = &((result)[index]);
#line 479 "VectorModule.cs"
                        float csharp2cuda_temp_49 = (a)[index];
                        (*(csharp2cuda_temp_48) = __fadd_rn(csharp2cuda_temp_49, second_scalar));
#line 480 "VectorModule.cs"
#line 480 "VectorModule.cs"
                        float csharp2cuda_temp_50 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_50))))
                        {
#line 480 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 477 "VectorModule.cs"
                    int* csharp2cuda_temp_46 = &(index);
#line 477 "VectorModule.cs"
                    int csharp2cuda_temp_47 = *(csharp2cuda_temp_46);
                    (*(csharp2cuda_temp_46) = csharp2cuda_i32_add(csharp2cuda_temp_47, threads));
                }
            }
#line 482 "VectorModule.cs"
            break;
#line 483 "VectorModule.cs"
        case 2:
        case 9:
        case 26:
        case 47:
#line 487 "VectorModule.cs"
            if (((thread) == (0)))
#line 488 "VectorModule.cs"
            {
#line 489 "VectorModule.cs"
#line 489 "VectorModule.cs"
                int csharp2cuda_temp_51 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_51);
#line 490 "VectorModule.cs"
#line 490 "VectorModule.cs"
                int csharp2cuda_temp_52 = (first)->count;
#line 490 "VectorModule.cs"
                int csharp2cuda_temp_53 = (second)->count;
                if (((csharp2cuda_temp_52) != (csharp2cuda_temp_53)))
                {
#line 490 "VectorModule.cs"
#line 490 "VectorModule.cs"
                    int* csharp2cuda_temp_54 = &((output)->valid);
                    (*(csharp2cuda_temp_54) = 0);
                }
            }
#line 492 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 493 "VectorModule.cs"
            {
#line 493 "VectorModule.cs"
                bool csharp2cuda_temp_55 = (output)->valid;
#line 493 "VectorModule.cs"
                int csharp2cuda_temp_56;
#line 493 "VectorModule.cs"
                if (csharp2cuda_temp_55)
                {
#line 493 "VectorModule.cs"
                    csharp2cuda_temp_56 = row;
                }
                else
                {
#line 493 "VectorModule.cs"
                    csharp2cuda_temp_56 = 2147483647;
                }
#line 493 "VectorModule.cs"
                int index = csharp2cuda_temp_56;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 494 "VectorModule.cs"
                    {
#line 495 "VectorModule.cs"
                        float csharp2cuda_temp_59;
#line 495 "VectorModule.cs"
                        if (((opcode) == (2)))
                        {
#line 495 "VectorModule.cs"
                            float csharp2cuda_temp_60 = (a)[index];
#line 495 "VectorModule.cs"
                            float csharp2cuda_temp_61 = (b)[index];
#line 495 "VectorModule.cs"
                            csharp2cuda_temp_59 = __fadd_rn(csharp2cuda_temp_60, csharp2cuda_temp_61);
                        }
                        else
                        {
#line 496 "VectorModule.cs"
                            float csharp2cuda_temp_62;
#line 496 "VectorModule.cs"
                            if (((opcode) == (9)))
                            {
#line 496 "VectorModule.cs"
                                float csharp2cuda_temp_63 = (a)[index];
#line 496 "VectorModule.cs"
                                float csharp2cuda_temp_64 = (b)[index];
#line 496 "VectorModule.cs"
                                csharp2cuda_temp_62 = __fdiv_rn(csharp2cuda_temp_63, csharp2cuda_temp_64);
                            }
                            else
                            {
#line 497 "VectorModule.cs"
                                float csharp2cuda_temp_65;
#line 497 "VectorModule.cs"
                                if (((opcode) == (26)))
                                {
#line 497 "VectorModule.cs"
                                    float csharp2cuda_temp_66 = (a)[index];
#line 497 "VectorModule.cs"
                                    float csharp2cuda_temp_67 = (b)[index];
#line 497 "VectorModule.cs"
                                    csharp2cuda_temp_65 = __fmul_rn(csharp2cuda_temp_66, csharp2cuda_temp_67);
                                }
                                else
                                {
#line 498 "VectorModule.cs"
                                    float csharp2cuda_temp_68 = (a)[index];
#line 498 "VectorModule.cs"
                                    float csharp2cuda_temp_69 = (b)[index];
#line 497 "VectorModule.cs"
                                    csharp2cuda_temp_65 = __fsub_rn(csharp2cuda_temp_68, csharp2cuda_temp_69);
                                }
#line 496 "VectorModule.cs"
                                csharp2cuda_temp_62 = csharp2cuda_temp_65;
                            }
#line 495 "VectorModule.cs"
                            csharp2cuda_temp_59 = csharp2cuda_temp_62;
                        }
#line 495 "VectorModule.cs"
                        float value = csharp2cuda_temp_59;
#line 499 "VectorModule.cs"
#line 499 "VectorModule.cs"
                        float* csharp2cuda_temp_70 = &((result)[index]);
                        (*(csharp2cuda_temp_70) = value);
#line 500 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 500 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 493 "VectorModule.cs"
                    int* csharp2cuda_temp_57 = &(index);
#line 493 "VectorModule.cs"
                    int csharp2cuda_temp_58 = *(csharp2cuda_temp_57);
                    (*(csharp2cuda_temp_57) = csharp2cuda_i32_add(csharp2cuda_temp_58, threads));
                }
            }
#line 502 "VectorModule.cs"
            break;
#line 503 "VectorModule.cs"
        case 3:
#line 504 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 504 "VectorModule.cs"
#line 504 "VectorModule.cs"
                int csharp2cuda_temp_71 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_71, 1));
            }
#line 505 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 506 "VectorModule.cs"
            {
#line 506 "VectorModule.cs"
                bool csharp2cuda_temp_72 = (output)->valid;
#line 506 "VectorModule.cs"
                int csharp2cuda_temp_73;
#line 506 "VectorModule.cs"
                if (csharp2cuda_temp_72)
                {
#line 506 "VectorModule.cs"
                    csharp2cuda_temp_73 = row;
                }
                else
                {
#line 506 "VectorModule.cs"
                    csharp2cuda_temp_73 = 2147483647;
                }
#line 506 "VectorModule.cs"
                int index = csharp2cuda_temp_73;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 507 "VectorModule.cs"
#line 507 "VectorModule.cs"
                    float* csharp2cuda_temp_76 = &((result)[index]);
#line 507 "VectorModule.cs"
                    float csharp2cuda_temp_77 = (a)[index];
                    (*(csharp2cuda_temp_76) = csharp2cuda_temp_77);
#line 506 "VectorModule.cs"
                    int* csharp2cuda_temp_74 = &(index);
#line 506 "VectorModule.cs"
                    int csharp2cuda_temp_75 = *(csharp2cuda_temp_74);
                    (*(csharp2cuda_temp_74) = csharp2cuda_i32_add(csharp2cuda_temp_75, threads));
                }
            }
#line 508 "VectorModule.cs"
#line 508 "VectorModule.cs"
            bool csharp2cuda_temp_78;
#line 508 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 508 "VectorModule.cs"
                csharp2cuda_temp_78 = (output)->valid;
            }
            else
            {
#line 508 "VectorModule.cs"
                csharp2cuda_temp_78 = false;
            }
            if (csharp2cuda_temp_78)
            {
#line 508 "VectorModule.cs"
#line 508 "VectorModule.cs"
                int csharp2cuda_temp_79 = (first)->count;
#line 508 "VectorModule.cs"
                float* csharp2cuda_temp_80 = &((result)[csharp2cuda_temp_79]);
#line 508 "VectorModule.cs"
                float csharp2cuda_temp_81 = (second)->scalar_value;
                (*(csharp2cuda_temp_80) = csharp2cuda_temp_81);
            }
#line 509 "VectorModule.cs"
            break;
#line 510 "VectorModule.cs"
        case 4:
        case 5:
#line 512 "VectorModule.cs"
#line 512 "VectorModule.cs"
            bool csharp2cuda_temp_82;
#line 512 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 513 "VectorModule.cs"
                int csharp2cuda_temp_83 = (first)->count;
#line 513 "VectorModule.cs"
                float* csharp2cuda_temp_84 = &((output)->scalar_value);
#line 513 "VectorModule.cs"
                bool csharp2cuda_temp_85 = mathblocks_vector_arg_extreme_value(a, csharp2cuda_temp_83, ((opcode) == (4)), csharp2cuda_temp_84);
#line 512 "VectorModule.cs"
                csharp2cuda_temp_82 = (!(csharp2cuda_temp_85));
            }
            else
            {
#line 512 "VectorModule.cs"
                csharp2cuda_temp_82 = false;
            }
            if (csharp2cuda_temp_82)
            {
#line 514 "VectorModule.cs"
#line 514 "VectorModule.cs"
                int* csharp2cuda_temp_86 = &((output)->valid);
                (*(csharp2cuda_temp_86) = 0);
            }
#line 515 "VectorModule.cs"
            break;
#line 516 "VectorModule.cs"
        case 6:
#line 517 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 517 "VectorModule.cs"
#line 517 "VectorModule.cs"
                int csharp2cuda_temp_87 = (first)->count;
#line 517 "VectorModule.cs"
                int csharp2cuda_temp_88 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_87, csharp2cuda_temp_88));
            }
#line 518 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 519 "VectorModule.cs"
            {
#line 519 "VectorModule.cs"
                bool csharp2cuda_temp_89 = (output)->valid;
#line 519 "VectorModule.cs"
                int csharp2cuda_temp_90;
#line 519 "VectorModule.cs"
                if (csharp2cuda_temp_89)
                {
#line 519 "VectorModule.cs"
                    csharp2cuda_temp_90 = row;
                }
                else
                {
#line 519 "VectorModule.cs"
                    csharp2cuda_temp_90 = 2147483647;
                }
#line 519 "VectorModule.cs"
                int index = csharp2cuda_temp_90;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 520 "VectorModule.cs"
#line 520 "VectorModule.cs"
                    float* csharp2cuda_temp_93 = &((result)[index]);
#line 520 "VectorModule.cs"
                    float csharp2cuda_temp_94 = (a)[index];
                    (*(csharp2cuda_temp_93) = csharp2cuda_temp_94);
#line 519 "VectorModule.cs"
                    int* csharp2cuda_temp_91 = &(index);
#line 519 "VectorModule.cs"
                    int csharp2cuda_temp_92 = *(csharp2cuda_temp_91);
                    (*(csharp2cuda_temp_91) = csharp2cuda_i32_add(csharp2cuda_temp_92, threads));
                }
            }
#line 521 "VectorModule.cs"
            {
#line 521 "VectorModule.cs"
                bool csharp2cuda_temp_95 = (output)->valid;
#line 521 "VectorModule.cs"
                int csharp2cuda_temp_96;
#line 521 "VectorModule.cs"
                if (csharp2cuda_temp_95)
                {
#line 521 "VectorModule.cs"
                    csharp2cuda_temp_96 = row;
                }
                else
                {
#line 521 "VectorModule.cs"
                    csharp2cuda_temp_96 = 2147483647;
                }
#line 521 "VectorModule.cs"
                int index = csharp2cuda_temp_96;
                while (true)
                {
                    if (!(((index) < (second_count))))
                        break;
#line 522 "VectorModule.cs"
#line 522 "VectorModule.cs"
                    float* csharp2cuda_temp_99 = &((result)[csharp2cuda_i32_add(first_count, index)]);
#line 522 "VectorModule.cs"
                    float csharp2cuda_temp_100 = (b)[index];
                    (*(csharp2cuda_temp_99) = csharp2cuda_temp_100);
#line 521 "VectorModule.cs"
                    int* csharp2cuda_temp_97 = &(index);
#line 521 "VectorModule.cs"
                    int csharp2cuda_temp_98 = *(csharp2cuda_temp_97);
                    (*(csharp2cuda_temp_97) = csharp2cuda_i32_add(csharp2cuda_temp_98, threads));
                }
            }
#line 523 "VectorModule.cs"
            break;
#line 524 "VectorModule.cs"
        case 7:
#line 525 "VectorModule.cs"
            if (((thread) == (0)))
#line 526 "VectorModule.cs"
            {
#line 527 "VectorModule.cs"
#line 527 "VectorModule.cs"
                int csharp2cuda_temp_101 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_101);
#line 528 "VectorModule.cs"
                float product = 1.0f;
#line 529 "VectorModule.cs"
                {
#line 529 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 529 "VectorModule.cs"
                        bool csharp2cuda_temp_103 = (output)->valid;
#line 529 "VectorModule.cs"
                        bool csharp2cuda_temp_104;
#line 529 "VectorModule.cs"
                        if (csharp2cuda_temp_103)
                        {
#line 529 "VectorModule.cs"
                            int csharp2cuda_temp_105 = (first)->count;
#line 529 "VectorModule.cs"
                            csharp2cuda_temp_104 = ((index) < (csharp2cuda_temp_105));
                        }
                        else
                        {
#line 529 "VectorModule.cs"
                            csharp2cuda_temp_104 = false;
                        }
                        if (!(csharp2cuda_temp_104))
                            break;
#line 530 "VectorModule.cs"
                        {
#line 531 "VectorModule.cs"
#line 531 "VectorModule.cs"
                            float* csharp2cuda_temp_106 = &(product);
#line 531 "VectorModule.cs"
                            float csharp2cuda_temp_107 = *(csharp2cuda_temp_106);
#line 531 "VectorModule.cs"
                            float csharp2cuda_temp_108 = (a)[index];
                            (*(csharp2cuda_temp_106) = __fmul_rn(csharp2cuda_temp_107, csharp2cuda_temp_108));
#line 532 "VectorModule.cs"
#line 532 "VectorModule.cs"
                            float* csharp2cuda_temp_109 = &((result)[index]);
                            (*(csharp2cuda_temp_109) = product);
#line 533 "VectorModule.cs"
                            if ((!(isfinite(product))))
                            {
#line 533 "VectorModule.cs"
#line 533 "VectorModule.cs"
                                int* csharp2cuda_temp_110 = &((output)->valid);
                                (*(csharp2cuda_temp_110) = 0);
                            }
                        }
#line 529 "VectorModule.cs"
                        int* csharp2cuda_temp_102 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_102));
                    }
                }
            }
#line 536 "VectorModule.cs"
            break;
#line 537 "VectorModule.cs"
        case 8:
#line 538 "VectorModule.cs"
            if (((thread) == (0)))
#line 539 "VectorModule.cs"
            {
#line 540 "VectorModule.cs"
#line 540 "VectorModule.cs"
                int csharp2cuda_temp_111 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_111);
#line 541 "VectorModule.cs"
                float sum = 0.0f;
#line 542 "VectorModule.cs"
                {
#line 542 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 542 "VectorModule.cs"
                        bool csharp2cuda_temp_113 = (output)->valid;
#line 542 "VectorModule.cs"
                        bool csharp2cuda_temp_114;
#line 542 "VectorModule.cs"
                        if (csharp2cuda_temp_113)
                        {
#line 542 "VectorModule.cs"
                            int csharp2cuda_temp_115 = (first)->count;
#line 542 "VectorModule.cs"
                            csharp2cuda_temp_114 = ((index) < (csharp2cuda_temp_115));
                        }
                        else
                        {
#line 542 "VectorModule.cs"
                            csharp2cuda_temp_114 = false;
                        }
                        if (!(csharp2cuda_temp_114))
                            break;
#line 543 "VectorModule.cs"
                        {
#line 544 "VectorModule.cs"
#line 544 "VectorModule.cs"
                            float* csharp2cuda_temp_116 = &(sum);
#line 544 "VectorModule.cs"
                            float csharp2cuda_temp_117 = *(csharp2cuda_temp_116);
#line 544 "VectorModule.cs"
                            float csharp2cuda_temp_118 = (a)[index];
                            (*(csharp2cuda_temp_116) = __fadd_rn(csharp2cuda_temp_117, csharp2cuda_temp_118));
#line 545 "VectorModule.cs"
#line 545 "VectorModule.cs"
                            float* csharp2cuda_temp_119 = &((result)[index]);
                            (*(csharp2cuda_temp_119) = sum);
#line 546 "VectorModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 546 "VectorModule.cs"
#line 546 "VectorModule.cs"
                                int* csharp2cuda_temp_120 = &((output)->valid);
                                (*(csharp2cuda_temp_120) = 0);
                            }
                        }
#line 542 "VectorModule.cs"
                        int* csharp2cuda_temp_112 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_112));
                    }
                }
            }
#line 549 "VectorModule.cs"
            break;
#line 550 "VectorModule.cs"
        case 10:
#line 551 "VectorModule.cs"
            if (((thread) == (0)))
#line 552 "VectorModule.cs"
            {
#line 553 "VectorModule.cs"
#line 553 "VectorModule.cs"
                int csharp2cuda_temp_121 = (first)->count;
#line 553 "VectorModule.cs"
                int csharp2cuda_temp_122 = (second)->count;
                if (((csharp2cuda_temp_121) != (csharp2cuda_temp_122)))
                {
#line 553 "VectorModule.cs"
#line 553 "VectorModule.cs"
                    int* csharp2cuda_temp_123 = &((output)->valid);
                    (*(csharp2cuda_temp_123) = 0);
                }
                else
#line 555 "VectorModule.cs"
                {
#line 556 "VectorModule.cs"
#line 556 "VectorModule.cs"
                    float* csharp2cuda_temp_124 = &((output)->scalar_value);
#line 556 "VectorModule.cs"
                    int csharp2cuda_temp_125 = (first)->count;
#line 556 "VectorModule.cs"
                    float csharp2cuda_temp_126 = mathblocks_compensated_product_sum(a, b, csharp2cuda_temp_125);
                    (*(csharp2cuda_temp_124) = csharp2cuda_temp_126);
#line 557 "VectorModule.cs"
#line 557 "VectorModule.cs"
                    float csharp2cuda_temp_127 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_127))))
                    {
#line 557 "VectorModule.cs"
#line 557 "VectorModule.cs"
                        int* csharp2cuda_temp_128 = &((output)->valid);
                        (*(csharp2cuda_temp_128) = 0);
                    }
                }
            }
#line 560 "VectorModule.cs"
            break;
#line 561 "VectorModule.cs"
        case 11:
        case 15:
        case 20:
#line 564 "VectorModule.cs"
            if (((thread) == (0)))
#line 565 "VectorModule.cs"
            {
#line 566 "VectorModule.cs"
#line 566 "VectorModule.cs"
                int csharp2cuda_temp_129 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_129);
#line 567 "VectorModule.cs"
#line 567 "VectorModule.cs"
                int csharp2cuda_temp_130 = (first)->count;
#line 567 "VectorModule.cs"
                int csharp2cuda_temp_131 = (second)->count;
                if (((csharp2cuda_temp_130) != (csharp2cuda_temp_131)))
                {
#line 567 "VectorModule.cs"
#line 567 "VectorModule.cs"
                    int* csharp2cuda_temp_132 = &((output)->valid);
                    (*(csharp2cuda_temp_132) = 0);
                }
            }
#line 569 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 570 "VectorModule.cs"
            {
#line 570 "VectorModule.cs"
                bool csharp2cuda_temp_133 = (output)->valid;
#line 570 "VectorModule.cs"
                int csharp2cuda_temp_134;
#line 570 "VectorModule.cs"
                if (csharp2cuda_temp_133)
                {
#line 570 "VectorModule.cs"
                    csharp2cuda_temp_134 = row;
                }
                else
                {
#line 570 "VectorModule.cs"
                    csharp2cuda_temp_134 = 2147483647;
                }
#line 570 "VectorModule.cs"
                int index = csharp2cuda_temp_134;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 571 "VectorModule.cs"
                    {
#line 573 "VectorModule.cs"
#line 573 "VectorModule.cs"
                        float csharp2cuda_temp_137 = (a)[index];
#line 573 "VectorModule.cs"
                        bool csharp2cuda_temp_138;
#line 573 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_137)))))
                        {
#line 573 "VectorModule.cs"
                            float csharp2cuda_temp_139 = (b)[index];
#line 573 "VectorModule.cs"
                            csharp2cuda_temp_138 = (!(isfinite(csharp2cuda_temp_139)));
                        }
                        else
                        {
#line 573 "VectorModule.cs"
                            csharp2cuda_temp_138 = true;
                        }
                        if (csharp2cuda_temp_138)
                        {
#line 573 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 574 "VectorModule.cs"
#line 574 "VectorModule.cs"
                        int* csharp2cuda_temp_140 = &((boolean_result)[index]);
#line 574 "VectorModule.cs"
                        bool csharp2cuda_temp_141;
#line 574 "VectorModule.cs"
                        if (((opcode) == (11)))
                        {
#line 574 "VectorModule.cs"
                            float csharp2cuda_temp_142 = (a)[index];
#line 574 "VectorModule.cs"
                            float csharp2cuda_temp_143 = (b)[index];
#line 574 "VectorModule.cs"
                            csharp2cuda_temp_141 = ((csharp2cuda_temp_142) == (csharp2cuda_temp_143));
                        }
                        else
                        {
#line 575 "VectorModule.cs"
                            bool csharp2cuda_temp_144;
#line 575 "VectorModule.cs"
                            if (((opcode) == (15)))
                            {
#line 575 "VectorModule.cs"
                                float csharp2cuda_temp_145 = (a)[index];
#line 575 "VectorModule.cs"
                                float csharp2cuda_temp_146 = (b)[index];
#line 575 "VectorModule.cs"
                                csharp2cuda_temp_144 = ((csharp2cuda_temp_145) > (csharp2cuda_temp_146));
                            }
                            else
                            {
#line 576 "VectorModule.cs"
                                float csharp2cuda_temp_147 = (a)[index];
#line 576 "VectorModule.cs"
                                float csharp2cuda_temp_148 = (b)[index];
#line 575 "VectorModule.cs"
                                csharp2cuda_temp_144 = ((csharp2cuda_temp_147) < (csharp2cuda_temp_148));
                            }
#line 574 "VectorModule.cs"
                            csharp2cuda_temp_141 = csharp2cuda_temp_144;
                        }
                        (*(csharp2cuda_temp_140) = csharp2cuda_temp_141);
                    }
#line 570 "VectorModule.cs"
                    int* csharp2cuda_temp_135 = &(index);
#line 570 "VectorModule.cs"
                    int csharp2cuda_temp_136 = *(csharp2cuda_temp_135);
                    (*(csharp2cuda_temp_135) = csharp2cuda_i32_add(csharp2cuda_temp_136, threads));
                }
            }
#line 578 "VectorModule.cs"
            break;
#line 579 "VectorModule.cs"
        case 12:
        case 27:
        case 44:
#line 582 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 582 "VectorModule.cs"
#line 582 "VectorModule.cs"
                int csharp2cuda_temp_149 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_149);
            }
#line 583 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 584 "VectorModule.cs"
            {
#line 584 "VectorModule.cs"
                bool csharp2cuda_temp_150 = (output)->valid;
#line 584 "VectorModule.cs"
                int csharp2cuda_temp_151;
#line 584 "VectorModule.cs"
                if (csharp2cuda_temp_150)
                {
#line 584 "VectorModule.cs"
                    csharp2cuda_temp_151 = row;
                }
                else
                {
#line 584 "VectorModule.cs"
                    csharp2cuda_temp_151 = 2147483647;
                }
#line 584 "VectorModule.cs"
                int index = csharp2cuda_temp_151;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 585 "VectorModule.cs"
                    {
#line 586 "VectorModule.cs"
                        float csharp2cuda_temp_154;
#line 586 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 586 "VectorModule.cs"
                            float csharp2cuda_temp_155 = (a)[index];
#line 586 "VectorModule.cs"
                            csharp2cuda_temp_154 = mathblocks_exponential(csharp2cuda_temp_155);
                        }
                        else
                        {
#line 587 "VectorModule.cs"
                            float csharp2cuda_temp_156;
#line 587 "VectorModule.cs"
                            if (((opcode) == (27)))
                            {
#line 587 "VectorModule.cs"
                                float csharp2cuda_temp_157 = (a)[index];
#line 587 "VectorModule.cs"
                                csharp2cuda_temp_156 = mathblocks_natural_logarithm(csharp2cuda_temp_157);
                            }
                            else
                            {
#line 588 "VectorModule.cs"
                                float csharp2cuda_temp_158 = (a)[index];
#line 587 "VectorModule.cs"
                                csharp2cuda_temp_156 = mathblocks_square_root(csharp2cuda_temp_158);
                            }
#line 586 "VectorModule.cs"
                            csharp2cuda_temp_154 = csharp2cuda_temp_156;
                        }
#line 586 "VectorModule.cs"
                        float value = csharp2cuda_temp_154;
#line 589 "VectorModule.cs"
#line 589 "VectorModule.cs"
                        float* csharp2cuda_temp_159 = &((result)[index]);
                        (*(csharp2cuda_temp_159) = value);
#line 590 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 590 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 584 "VectorModule.cs"
                    int* csharp2cuda_temp_152 = &(index);
#line 584 "VectorModule.cs"
                    int csharp2cuda_temp_153 = *(csharp2cuda_temp_152);
                    (*(csharp2cuda_temp_152) = csharp2cuda_i32_add(csharp2cuda_temp_153, threads));
                }
            }
#line 592 "VectorModule.cs"
            break;
#line 593 "VectorModule.cs"
        case 13:
#line 594 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 594 "VectorModule.cs"
#line 594 "VectorModule.cs"
                int csharp2cuda_temp_160 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_160);
            }
#line 595 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 596 "VectorModule.cs"
            {
#line 596 "VectorModule.cs"
                bool csharp2cuda_temp_161 = (output)->valid;
#line 596 "VectorModule.cs"
                int csharp2cuda_temp_162;
#line 596 "VectorModule.cs"
                if (csharp2cuda_temp_161)
                {
#line 596 "VectorModule.cs"
                    csharp2cuda_temp_162 = row;
                }
                else
                {
#line 596 "VectorModule.cs"
                    csharp2cuda_temp_162 = 2147483647;
                }
#line 596 "VectorModule.cs"
                int index = csharp2cuda_temp_162;
                while (true)
                {
                    if (!(((index) < (second_count))))
                        break;
#line 597 "VectorModule.cs"
                    {
#line 598 "VectorModule.cs"
                        int source_index = 0;
#line 599 "VectorModule.cs"
#line 599 "VectorModule.cs"
                        float csharp2cuda_temp_165 = (b)[index];
#line 599 "VectorModule.cs"
                        int* csharp2cuda_temp_166 = &(source_index);
#line 599 "VectorModule.cs"
                        bool csharp2cuda_temp_167 = mathblocks_nonnegative_integer(csharp2cuda_temp_165, csharp2cuda_temp_166);
#line 599 "VectorModule.cs"
                        bool csharp2cuda_temp_168;
#line 599 "VectorModule.cs"
                        if (!((!(csharp2cuda_temp_167))))
                        {
#line 599 "VectorModule.cs"
                            csharp2cuda_temp_168 = ((source_index) >= (first_count));
                        }
                        else
                        {
#line 599 "VectorModule.cs"
                            csharp2cuda_temp_168 = true;
                        }
                        if (csharp2cuda_temp_168)
                        {
#line 600 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                        else
                        {
#line 602 "VectorModule.cs"
#line 602 "VectorModule.cs"
                            float* csharp2cuda_temp_169 = &((result)[index]);
#line 602 "VectorModule.cs"
                            float csharp2cuda_temp_170 = (a)[source_index];
                            (*(csharp2cuda_temp_169) = csharp2cuda_temp_170);
                        }
                    }
#line 596 "VectorModule.cs"
                    int* csharp2cuda_temp_163 = &(index);
#line 596 "VectorModule.cs"
                    int csharp2cuda_temp_164 = *(csharp2cuda_temp_163);
                    (*(csharp2cuda_temp_163) = csharp2cuda_i32_add(csharp2cuda_temp_164, threads));
                }
            }
#line 604 "VectorModule.cs"
            break;
#line 605 "VectorModule.cs"
        case 14:
#line 606 "VectorModule.cs"
#line 606 "VectorModule.cs"
            bool csharp2cuda_temp_171;
#line 606 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 607 "VectorModule.cs"
                unsigned long long csharp2cuda_temp_172 = (output)->scratch_pointer;
#line 607 "VectorModule.cs"
                bool csharp2cuda_temp_173;
#line 607 "VectorModule.cs"
                if (!(((csharp2cuda_temp_172) == (((unsigned long long)(0))))))
                {
#line 608 "VectorModule.cs"
                    int csharp2cuda_temp_174 = (first)->count;
#line 608 "VectorModule.cs"
                    float* csharp2cuda_temp_175 = &((output)->scalar_value);
#line 608 "VectorModule.cs"
                    bool csharp2cuda_temp_176 = mathblocks_vector_geometric_mean_value(a, csharp2cuda_temp_174, result, csharp2cuda_temp_175);
#line 607 "VectorModule.cs"
                    csharp2cuda_temp_173 = (!(csharp2cuda_temp_176));
                }
                else
                {
#line 607 "VectorModule.cs"
                    csharp2cuda_temp_173 = true;
                }
#line 606 "VectorModule.cs"
                csharp2cuda_temp_171 = csharp2cuda_temp_173;
            }
            else
            {
#line 606 "VectorModule.cs"
                csharp2cuda_temp_171 = false;
            }
            if (csharp2cuda_temp_171)
            {
#line 609 "VectorModule.cs"
#line 609 "VectorModule.cs"
                int* csharp2cuda_temp_177 = &((output)->valid);
                (*(csharp2cuda_temp_177) = 0);
            }
#line 610 "VectorModule.cs"
            break;
#line 611 "VectorModule.cs"
        case 16:
#line 612 "VectorModule.cs"
            if (((thread) == (0)))
#line 613 "VectorModule.cs"
            {
#line 614 "VectorModule.cs"
                int index = 0;
#line 615 "VectorModule.cs"
#line 615 "VectorModule.cs"
                float csharp2cuda_temp_178 = (second)->scalar_value;
#line 615 "VectorModule.cs"
                int* csharp2cuda_temp_179 = &(index);
#line 615 "VectorModule.cs"
                bool csharp2cuda_temp_180 = mathblocks_nonnegative_integer(csharp2cuda_temp_178, csharp2cuda_temp_179);
#line 615 "VectorModule.cs"
                bool csharp2cuda_temp_181;
#line 615 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_180))))
                {
#line 615 "VectorModule.cs"
                    int csharp2cuda_temp_182 = (first)->count;
#line 615 "VectorModule.cs"
                    csharp2cuda_temp_181 = ((index) >= (csharp2cuda_temp_182));
                }
                else
                {
#line 615 "VectorModule.cs"
                    csharp2cuda_temp_181 = true;
                }
                if (csharp2cuda_temp_181)
                {
#line 616 "VectorModule.cs"
#line 616 "VectorModule.cs"
                    int* csharp2cuda_temp_183 = &((output)->valid);
                    (*(csharp2cuda_temp_183) = 0);
                }
                else
                {
#line 618 "VectorModule.cs"
#line 618 "VectorModule.cs"
                    float* csharp2cuda_temp_184 = &((output)->scalar_value);
#line 618 "VectorModule.cs"
                    float csharp2cuda_temp_185 = (a)[index];
                    (*(csharp2cuda_temp_184) = csharp2cuda_temp_185);
                }
            }
#line 620 "VectorModule.cs"
            break;
#line 621 "VectorModule.cs"
        case 17:
        case 18:
#line 623 "VectorModule.cs"
            if (((thread) == (0)))
#line 624 "VectorModule.cs"
            {
#line 625 "VectorModule.cs"
                float csharp2cuda_temp_186;
#line 625 "VectorModule.cs"
                if (((opcode) == (17)))
                {
#line 626 "VectorModule.cs"
                    int csharp2cuda_temp_187 = (first)->count;
#line 625 "VectorModule.cs"
                    csharp2cuda_temp_186 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_187);
                }
                else
                {
#line 627 "VectorModule.cs"
                    int csharp2cuda_temp_188 = (first)->count;
#line 627 "VectorModule.cs"
                    float csharp2cuda_temp_189 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_188);
#line 625 "VectorModule.cs"
                    csharp2cuda_temp_186 = mathblocks_square_root(csharp2cuda_temp_189);
                }
#line 625 "VectorModule.cs"
                float norm = csharp2cuda_temp_186;
#line 628 "VectorModule.cs"
#line 628 "VectorModule.cs"
                float* csharp2cuda_temp_190 = &((output)->scalar_value);
                (*(csharp2cuda_temp_190) = norm);
#line 629 "VectorModule.cs"
                if ((!(isfinite(norm))))
                {
#line 629 "VectorModule.cs"
#line 629 "VectorModule.cs"
                    int* csharp2cuda_temp_191 = &((output)->valid);
                    (*(csharp2cuda_temp_191) = 0);
                }
            }
#line 631 "VectorModule.cs"
            break;
#line 632 "VectorModule.cs"
        case 19:
#line 633 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 633 "VectorModule.cs"
#line 633 "VectorModule.cs"
                float* csharp2cuda_temp_192 = &((output)->scalar_value);
#line 633 "VectorModule.cs"
                int csharp2cuda_temp_193 = (first)->count;
                (*(csharp2cuda_temp_192) = ((float)(csharp2cuda_temp_193)));
            }
#line 634 "VectorModule.cs"
            break;
#line 635 "VectorModule.cs"
        case 21:
#line 636 "VectorModule.cs"
            if (((thread) == (0)))
#line 637 "VectorModule.cs"
            {
#line 638 "VectorModule.cs"
                int count = 0;
#line 639 "VectorModule.cs"
#line 639 "VectorModule.cs"
                float csharp2cuda_temp_194 = (third)->scalar_value;
#line 639 "VectorModule.cs"
                int* csharp2cuda_temp_195 = &(count);
#line 639 "VectorModule.cs"
                bool csharp2cuda_temp_196 = mathblocks_nonnegative_integer(csharp2cuda_temp_194, csharp2cuda_temp_195);
#line 639 "VectorModule.cs"
                bool csharp2cuda_temp_197;
#line 639 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_196))))
                {
#line 639 "VectorModule.cs"
                    csharp2cuda_temp_197 = ((count) <= (0));
                }
                else
                {
#line 639 "VectorModule.cs"
                    csharp2cuda_temp_197 = true;
                }
#line 639 "VectorModule.cs"
                bool csharp2cuda_temp_198;
#line 639 "VectorModule.cs"
                if (!(csharp2cuda_temp_197))
                {
#line 639 "VectorModule.cs"
                    csharp2cuda_temp_198 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 639 "VectorModule.cs"
                    csharp2cuda_temp_198 = true;
                }
                if (csharp2cuda_temp_198)
                {
#line 640 "VectorModule.cs"
#line 640 "VectorModule.cs"
                    int* csharp2cuda_temp_199 = &((output)->valid);
                    (*(csharp2cuda_temp_199) = 0);
                }
                else
                {
#line 642 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 644 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 645 "VectorModule.cs"
            if ((output)->valid)
#line 646 "VectorModule.cs"
            {
#line 647 "VectorModule.cs"
                float start = (first)->scalar_value;
#line 648 "VectorModule.cs"
                float end = (second)->scalar_value;
#line 649 "VectorModule.cs"
                int csharp2cuda_temp_200 = (output)->count;
#line 649 "VectorModule.cs"
                float csharp2cuda_temp_201;
#line 649 "VectorModule.cs"
                if (((csharp2cuda_temp_200) == (1)))
                {
#line 649 "VectorModule.cs"
                    csharp2cuda_temp_201 = 0.0f;
                }
                else
                {
#line 649 "VectorModule.cs"
                    int csharp2cuda_temp_202 = (output)->count;
#line 649 "VectorModule.cs"
                    csharp2cuda_temp_201 = __fdiv_rn(__fsub_rn(end, start), ((float)(csharp2cuda_i32_sub(csharp2cuda_temp_202, 1))));
                }
#line 649 "VectorModule.cs"
                float step = csharp2cuda_temp_201;
#line 650 "VectorModule.cs"
                {
#line 650 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
#line 650 "VectorModule.cs"
                        int csharp2cuda_temp_205 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_205))))
                            break;
#line 651 "VectorModule.cs"
                        {
#line 653 "VectorModule.cs"
#line 653 "VectorModule.cs"
                            float* csharp2cuda_temp_206 = &((result)[index]);
#line 653 "VectorModule.cs"
                            int csharp2cuda_temp_207 = (output)->count;
#line 653 "VectorModule.cs"
                            float csharp2cuda_temp_208;
#line 653 "VectorModule.cs"
                            if (((csharp2cuda_temp_207) == (1)))
                            {
#line 653 "VectorModule.cs"
                                csharp2cuda_temp_208 = start;
                            }
                            else
                            {
#line 653 "VectorModule.cs"
                                int csharp2cuda_temp_209 = (output)->count;
#line 653 "VectorModule.cs"
                                float csharp2cuda_temp_210;
#line 653 "VectorModule.cs"
                                if (((index) == (csharp2cuda_i32_sub(csharp2cuda_temp_209, 1))))
                                {
#line 653 "VectorModule.cs"
                                    csharp2cuda_temp_210 = end;
                                }
                                else
                                {
#line 653 "VectorModule.cs"
                                    csharp2cuda_temp_210 = __fadd_rn(start, __fmul_rn(step, ((float)(index))));
                                }
#line 653 "VectorModule.cs"
                                csharp2cuda_temp_208 = csharp2cuda_temp_210;
                            }
                            (*(csharp2cuda_temp_206) = csharp2cuda_temp_208);
#line 654 "VectorModule.cs"
#line 654 "VectorModule.cs"
                            float csharp2cuda_temp_211 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_211))))
                            {
#line 654 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 650 "VectorModule.cs"
                        int* csharp2cuda_temp_203 = &(index);
#line 650 "VectorModule.cs"
                        int csharp2cuda_temp_204 = *(csharp2cuda_temp_203);
                        (*(csharp2cuda_temp_203) = csharp2cuda_i32_add(csharp2cuda_temp_204, threads));
                    }
                }
            }
#line 657 "VectorModule.cs"
            break;
#line 658 "VectorModule.cs"
        case 22:
        case 25:
#line 660 "VectorModule.cs"
            if (((thread) == (0)))
#line 661 "VectorModule.cs"
            {
#line 662 "VectorModule.cs"
#line 662 "VectorModule.cs"
                int csharp2cuda_temp_212 = (first)->count;
                if (((csharp2cuda_temp_212) <= (0)))
#line 663 "VectorModule.cs"
                {
#line 664 "VectorModule.cs"
#line 664 "VectorModule.cs"
                    int* csharp2cuda_temp_213 = &((output)->valid);
                    (*(csharp2cuda_temp_213) = 0);
#line 665 "VectorModule.cs"
                    break;
                }
#line 667 "VectorModule.cs"
                float selected = (a)[0];
#line 668 "VectorModule.cs"
                {
#line 668 "VectorModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 668 "VectorModule.cs"
                        int csharp2cuda_temp_215 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_215))))
                            break;
#line 669 "VectorModule.cs"
#line 669 "VectorModule.cs"
                        float* csharp2cuda_temp_216 = &(selected);
#line 669 "VectorModule.cs"
                        float csharp2cuda_temp_217;
#line 669 "VectorModule.cs"
                        if (((opcode) == (22)))
                        {
#line 670 "VectorModule.cs"
                            float csharp2cuda_temp_218 = (a)[index];
#line 669 "VectorModule.cs"
                            csharp2cuda_temp_217 = mathblocks_maximum(selected, csharp2cuda_temp_218);
                        }
                        else
                        {
#line 671 "VectorModule.cs"
                            float csharp2cuda_temp_219 = (a)[index];
#line 669 "VectorModule.cs"
                            csharp2cuda_temp_217 = mathblocks_minimum(selected, csharp2cuda_temp_219);
                        }
                        (*(csharp2cuda_temp_216) = csharp2cuda_temp_217);
#line 668 "VectorModule.cs"
                        int* csharp2cuda_temp_214 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_214));
                    }
                }
#line 672 "VectorModule.cs"
#line 672 "VectorModule.cs"
                float* csharp2cuda_temp_220 = &((output)->scalar_value);
                (*(csharp2cuda_temp_220) = selected);
            }
#line 674 "VectorModule.cs"
            break;
#line 675 "VectorModule.cs"
        case 23:
        case 48:
#line 677 "VectorModule.cs"
            if (((thread) == (0)))
#line 678 "VectorModule.cs"
            {
#line 679 "VectorModule.cs"
                int csharp2cuda_temp_221 = (first)->count;
#line 679 "VectorModule.cs"
                float sum = mathblocks_compensated_sum(a, csharp2cuda_temp_221);
#line 680 "VectorModule.cs"
#line 680 "VectorModule.cs"
                float* csharp2cuda_temp_222 = &((output)->scalar_value);
#line 680 "VectorModule.cs"
                float csharp2cuda_temp_223;
#line 680 "VectorModule.cs"
                if (((opcode) == (23)))
                {
#line 680 "VectorModule.cs"
                    int csharp2cuda_temp_224 = (first)->count;
#line 680 "VectorModule.cs"
                    csharp2cuda_temp_223 = __fdiv_rn(sum, ((float)(csharp2cuda_temp_224)));
                }
                else
                {
#line 680 "VectorModule.cs"
                    csharp2cuda_temp_223 = sum;
                }
                (*(csharp2cuda_temp_222) = csharp2cuda_temp_223);
#line 681 "VectorModule.cs"
#line 681 "VectorModule.cs"
                float csharp2cuda_temp_225 = (output)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_225))))
                {
#line 681 "VectorModule.cs"
#line 681 "VectorModule.cs"
                    int* csharp2cuda_temp_226 = &((output)->valid);
                    (*(csharp2cuda_temp_226) = 0);
                }
            }
#line 683 "VectorModule.cs"
            break;
#line 684 "VectorModule.cs"
        case 24:
        case 35:
#line 686 "VectorModule.cs"
            if (((thread) == (0)))
#line 687 "VectorModule.cs"
            {
#line 688 "VectorModule.cs"
                float csharp2cuda_temp_227;
#line 688 "VectorModule.cs"
                if (((opcode) == (24)))
                {
#line 688 "VectorModule.cs"
                    csharp2cuda_temp_227 = 0.5f;
                }
                else
                {
#line 688 "VectorModule.cs"
                    csharp2cuda_temp_227 = (second)->scalar_value;
                }
#line 688 "VectorModule.cs"
                float probability = csharp2cuda_temp_227;
#line 689 "VectorModule.cs"
#line 689 "VectorModule.cs"
                int csharp2cuda_temp_228 = (first)->count;
#line 689 "VectorModule.cs"
                bool csharp2cuda_temp_229;
#line 689 "VectorModule.cs"
                if (!(((csharp2cuda_temp_228) <= (0))))
                {
#line 689 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_230 = (output)->scratch_pointer;
#line 689 "VectorModule.cs"
                    csharp2cuda_temp_229 = ((csharp2cuda_temp_230) == (((unsigned long long)(0))));
                }
                else
                {
#line 689 "VectorModule.cs"
                    csharp2cuda_temp_229 = true;
                }
#line 689 "VectorModule.cs"
                bool csharp2cuda_temp_231;
#line 689 "VectorModule.cs"
                if (!(csharp2cuda_temp_229))
                {
#line 689 "VectorModule.cs"
                    csharp2cuda_temp_231 = ((probability) < (0.0f));
                }
                else
                {
#line 689 "VectorModule.cs"
                    csharp2cuda_temp_231 = true;
                }
#line 689 "VectorModule.cs"
                bool csharp2cuda_temp_232;
#line 689 "VectorModule.cs"
                if (!(csharp2cuda_temp_231))
                {
#line 689 "VectorModule.cs"
                    csharp2cuda_temp_232 = ((probability) > (1.0f));
                }
                else
                {
#line 689 "VectorModule.cs"
                    csharp2cuda_temp_232 = true;
                }
                if (csharp2cuda_temp_232)
                {
#line 691 "VectorModule.cs"
#line 691 "VectorModule.cs"
                    int* csharp2cuda_temp_233 = &((output)->valid);
                    (*(csharp2cuda_temp_233) = 0);
                }
                else
#line 693 "VectorModule.cs"
                {
#line 694 "VectorModule.cs"
#line 694 "VectorModule.cs"
                    float* csharp2cuda_temp_234 = &((output)->scalar_value);
#line 694 "VectorModule.cs"
                    float csharp2cuda_temp_235 = mathblocks_quantile(first, output, probability);
                    (*(csharp2cuda_temp_234) = csharp2cuda_temp_235);
#line 695 "VectorModule.cs"
#line 695 "VectorModule.cs"
                    float csharp2cuda_temp_236 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_236))))
                    {
#line 695 "VectorModule.cs"
#line 695 "VectorModule.cs"
                        int* csharp2cuda_temp_237 = &((output)->valid);
                        (*(csharp2cuda_temp_237) = 0);
                    }
                }
            }
#line 698 "VectorModule.cs"
            break;
#line 699 "VectorModule.cs"
        case 28:
        case 29:
#line 701 "VectorModule.cs"
            if (((thread) == (0)))
#line 702 "VectorModule.cs"
            {
#line 703 "VectorModule.cs"
#line 703 "VectorModule.cs"
                int csharp2cuda_temp_238 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_238);
#line 704 "VectorModule.cs"
#line 704 "VectorModule.cs"
                float* csharp2cuda_temp_239 = &((output)->scalar_value);
#line 704 "VectorModule.cs"
                float csharp2cuda_temp_240;
#line 704 "VectorModule.cs"
                if (((opcode) == (28)))
                {
#line 705 "VectorModule.cs"
                    int csharp2cuda_temp_241 = (first)->count;
#line 704 "VectorModule.cs"
                    csharp2cuda_temp_240 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_241);
                }
                else
                {
#line 706 "VectorModule.cs"
                    int csharp2cuda_temp_242 = (first)->count;
#line 706 "VectorModule.cs"
                    float csharp2cuda_temp_243 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_242);
#line 704 "VectorModule.cs"
                    csharp2cuda_temp_240 = mathblocks_square_root(csharp2cuda_temp_243);
                }
                (*(csharp2cuda_temp_239) = csharp2cuda_temp_240);
            }
#line 711 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 712 "VectorModule.cs"
            float norm_value = (output)->scalar_value;
#line 713 "VectorModule.cs"
            {
#line 713 "VectorModule.cs"
                bool csharp2cuda_temp_244 = (output)->valid;
#line 713 "VectorModule.cs"
                int csharp2cuda_temp_245;
#line 713 "VectorModule.cs"
                if (csharp2cuda_temp_244)
                {
#line 713 "VectorModule.cs"
                    csharp2cuda_temp_245 = row;
                }
                else
                {
#line 713 "VectorModule.cs"
                    csharp2cuda_temp_245 = 2147483647;
                }
#line 713 "VectorModule.cs"
                int index = csharp2cuda_temp_245;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 714 "VectorModule.cs"
                    {
#line 715 "VectorModule.cs"
#line 715 "VectorModule.cs"
                        float* csharp2cuda_temp_248 = &((result)[index]);
#line 715 "VectorModule.cs"
                        float csharp2cuda_temp_249 = (a)[index];
#line 715 "VectorModule.cs"
                        float csharp2cuda_temp_250 = __fdiv_rn(1.0f, norm_value);
                        (*(csharp2cuda_temp_248) = __fmul_rn(csharp2cuda_temp_249, csharp2cuda_temp_250));
#line 716 "VectorModule.cs"
#line 716 "VectorModule.cs"
                        float csharp2cuda_temp_251 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_251))))
                        {
#line 716 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 713 "VectorModule.cs"
                    int* csharp2cuda_temp_246 = &(index);
#line 713 "VectorModule.cs"
                    int csharp2cuda_temp_247 = *(csharp2cuda_temp_246);
                    (*(csharp2cuda_temp_246) = csharp2cuda_i32_add(csharp2cuda_temp_247, threads));
                }
            }
#line 718 "VectorModule.cs"
            break;
#line 719 "VectorModule.cs"
        case 30:
#line 720 "VectorModule.cs"
            if (((thread) == (0)))
#line 721 "VectorModule.cs"
            {
#line 722 "VectorModule.cs"
                mathblocks_set_vector_shape(output, 2);
#line 723 "VectorModule.cs"
                if ((output)->valid)
#line 724 "VectorModule.cs"
                {
#line 725 "VectorModule.cs"
#line 725 "VectorModule.cs"
                    float* csharp2cuda_temp_252 = &((result)[0]);
#line 725 "VectorModule.cs"
                    float csharp2cuda_temp_253 = (first)->scalar_value;
                    (*(csharp2cuda_temp_252) = csharp2cuda_temp_253);
#line 726 "VectorModule.cs"
#line 726 "VectorModule.cs"
                    float* csharp2cuda_temp_254 = &((result)[1]);
#line 726 "VectorModule.cs"
                    float csharp2cuda_temp_255 = (second)->scalar_value;
                    (*(csharp2cuda_temp_254) = csharp2cuda_temp_255);
                }
            }
#line 729 "VectorModule.cs"
            break;
#line 730 "VectorModule.cs"
        case 31:
        case 41:
        case 45:
#line 733 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 733 "VectorModule.cs"
#line 733 "VectorModule.cs"
                int csharp2cuda_temp_256 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_256);
            }
#line 734 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 735 "VectorModule.cs"
            {
#line 735 "VectorModule.cs"
                bool csharp2cuda_temp_257 = (output)->valid;
#line 735 "VectorModule.cs"
                int csharp2cuda_temp_258;
#line 735 "VectorModule.cs"
                if (csharp2cuda_temp_257)
                {
#line 735 "VectorModule.cs"
                    csharp2cuda_temp_258 = row;
                }
                else
                {
#line 735 "VectorModule.cs"
                    csharp2cuda_temp_258 = 2147483647;
                }
#line 735 "VectorModule.cs"
                int index = csharp2cuda_temp_258;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 736 "VectorModule.cs"
                    {
#line 737 "VectorModule.cs"
                        float csharp2cuda_temp_261;
#line 737 "VectorModule.cs"
                        if (((opcode) == (31)))
                        {
#line 737 "VectorModule.cs"
                            float csharp2cuda_temp_262 = (a)[index];
#line 737 "VectorModule.cs"
                            csharp2cuda_temp_261 = mathblocks_maximum(csharp2cuda_temp_262, 0.0f);
                        }
                        else
                        {
#line 738 "VectorModule.cs"
                            float csharp2cuda_temp_263;
#line 738 "VectorModule.cs"
                            if (((opcode) == (41)))
                            {
#line 738 "VectorModule.cs"
                                float csharp2cuda_temp_264 = (a)[index];
#line 738 "VectorModule.cs"
                                float csharp2cuda_temp_265 = (a)[index];
#line 738 "VectorModule.cs"
                                csharp2cuda_temp_263 = ((float)(csharp2cuda_i32_sub(((((csharp2cuda_temp_264) > (0.0f))) ? 1 : 0), ((((csharp2cuda_temp_265) < (0.0f))) ? 1 : 0))));
                            }
                            else
                            {
#line 739 "VectorModule.cs"
                                float csharp2cuda_temp_266 = (a)[index];
#line 739 "VectorModule.cs"
                                float csharp2cuda_temp_267 = (a)[index];
#line 738 "VectorModule.cs"
                                csharp2cuda_temp_263 = __fmul_rn(csharp2cuda_temp_266, csharp2cuda_temp_267);
                            }
#line 737 "VectorModule.cs"
                            csharp2cuda_temp_261 = csharp2cuda_temp_263;
                        }
#line 737 "VectorModule.cs"
                        float value = csharp2cuda_temp_261;
#line 740 "VectorModule.cs"
#line 740 "VectorModule.cs"
                        float* csharp2cuda_temp_268 = &((result)[index]);
                        (*(csharp2cuda_temp_268) = value);
#line 741 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 741 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 735 "VectorModule.cs"
                    int* csharp2cuda_temp_259 = &(index);
#line 735 "VectorModule.cs"
                    int csharp2cuda_temp_260 = *(csharp2cuda_temp_259);
                    (*(csharp2cuda_temp_259) = csharp2cuda_i32_add(csharp2cuda_temp_260, threads));
                }
            }
#line 743 "VectorModule.cs"
            break;
#line 744 "VectorModule.cs"
        case 32:
#line 745 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 745 "VectorModule.cs"
#line 745 "VectorModule.cs"
                int csharp2cuda_temp_269 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_269);
            }
#line 746 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 747 "VectorModule.cs"
            {
#line 747 "VectorModule.cs"
                bool csharp2cuda_temp_270 = (output)->valid;
#line 747 "VectorModule.cs"
                int csharp2cuda_temp_271;
#line 747 "VectorModule.cs"
                if (csharp2cuda_temp_270)
                {
#line 747 "VectorModule.cs"
                    csharp2cuda_temp_271 = row;
                }
                else
                {
#line 747 "VectorModule.cs"
                    csharp2cuda_temp_271 = 2147483647;
                }
#line 747 "VectorModule.cs"
                int index = csharp2cuda_temp_271;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 748 "VectorModule.cs"
                    {
#line 749 "VectorModule.cs"
#line 749 "VectorModule.cs"
                        float* csharp2cuda_temp_274 = &((result)[index]);
#line 749 "VectorModule.cs"
                        float csharp2cuda_temp_275 = (a)[index];
                        (*(csharp2cuda_temp_274) = mathblocks_power(csharp2cuda_temp_275, second_scalar));
#line 750 "VectorModule.cs"
#line 750 "VectorModule.cs"
                        float csharp2cuda_temp_276 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_276))))
                        {
#line 750 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 747 "VectorModule.cs"
                    int* csharp2cuda_temp_272 = &(index);
#line 747 "VectorModule.cs"
                    int csharp2cuda_temp_273 = *(csharp2cuda_temp_272);
                    (*(csharp2cuda_temp_272) = csharp2cuda_i32_add(csharp2cuda_temp_273, threads));
                }
            }
#line 752 "VectorModule.cs"
            break;
#line 753 "VectorModule.cs"
        case 33:
#line 754 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 754 "VectorModule.cs"
#line 754 "VectorModule.cs"
                int csharp2cuda_temp_277 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_277, 1));
            }
#line 755 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 756 "VectorModule.cs"
#line 756 "VectorModule.cs"
            bool csharp2cuda_temp_278;
#line 756 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 756 "VectorModule.cs"
                csharp2cuda_temp_278 = (output)->valid;
            }
            else
            {
#line 756 "VectorModule.cs"
                csharp2cuda_temp_278 = false;
            }
            if (csharp2cuda_temp_278)
            {
#line 756 "VectorModule.cs"
#line 756 "VectorModule.cs"
                float* csharp2cuda_temp_279 = &((result)[0]);
#line 756 "VectorModule.cs"
                float csharp2cuda_temp_280 = (second)->scalar_value;
                (*(csharp2cuda_temp_279) = csharp2cuda_temp_280);
            }
#line 757 "VectorModule.cs"
            {
#line 757 "VectorModule.cs"
                bool csharp2cuda_temp_281 = (output)->valid;
#line 757 "VectorModule.cs"
                int csharp2cuda_temp_282;
#line 757 "VectorModule.cs"
                if (csharp2cuda_temp_281)
                {
#line 757 "VectorModule.cs"
                    csharp2cuda_temp_282 = row;
                }
                else
                {
#line 757 "VectorModule.cs"
                    csharp2cuda_temp_282 = 2147483647;
                }
#line 757 "VectorModule.cs"
                int index = csharp2cuda_temp_282;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 758 "VectorModule.cs"
#line 758 "VectorModule.cs"
                    float* csharp2cuda_temp_285 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 758 "VectorModule.cs"
                    float csharp2cuda_temp_286 = (a)[index];
                    (*(csharp2cuda_temp_285) = csharp2cuda_temp_286);
#line 757 "VectorModule.cs"
                    int* csharp2cuda_temp_283 = &(index);
#line 757 "VectorModule.cs"
                    int csharp2cuda_temp_284 = *(csharp2cuda_temp_283);
                    (*(csharp2cuda_temp_283) = csharp2cuda_i32_add(csharp2cuda_temp_284, threads));
                }
            }
#line 759 "VectorModule.cs"
            break;
#line 760 "VectorModule.cs"
        case 34:
#line 761 "VectorModule.cs"
            if (((thread) == (0)))
#line 762 "VectorModule.cs"
            {
#line 763 "VectorModule.cs"
                float product = 1.0f;
#line 764 "VectorModule.cs"
                {
#line 764 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 764 "VectorModule.cs"
                        int csharp2cuda_temp_288 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_288))))
                            break;
#line 764 "VectorModule.cs"
#line 764 "VectorModule.cs"
                        float* csharp2cuda_temp_289 = &(product);
#line 764 "VectorModule.cs"
                        float csharp2cuda_temp_290 = *(csharp2cuda_temp_289);
#line 764 "VectorModule.cs"
                        float csharp2cuda_temp_291 = (a)[index];
                        (*(csharp2cuda_temp_289) = __fmul_rn(csharp2cuda_temp_290, csharp2cuda_temp_291));
#line 764 "VectorModule.cs"
                        int* csharp2cuda_temp_287 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_287));
                    }
                }
#line 765 "VectorModule.cs"
#line 765 "VectorModule.cs"
                float* csharp2cuda_temp_292 = &((output)->scalar_value);
                (*(csharp2cuda_temp_292) = product);
#line 766 "VectorModule.cs"
                if ((!(isfinite(product))))
                {
#line 766 "VectorModule.cs"
#line 766 "VectorModule.cs"
                    int* csharp2cuda_temp_293 = &((output)->valid);
                    (*(csharp2cuda_temp_293) = 0);
                }
            }
#line 768 "VectorModule.cs"
            break;
#line 769 "VectorModule.cs"
        case 36:
#line 770 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 770 "VectorModule.cs"
#line 770 "VectorModule.cs"
                int csharp2cuda_temp_294 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_294);
            }
#line 771 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 772 "VectorModule.cs"
            {
#line 772 "VectorModule.cs"
                bool csharp2cuda_temp_295 = (output)->valid;
#line 772 "VectorModule.cs"
                int csharp2cuda_temp_296;
#line 772 "VectorModule.cs"
                if (csharp2cuda_temp_295)
                {
#line 772 "VectorModule.cs"
                    csharp2cuda_temp_296 = row;
                }
                else
                {
#line 772 "VectorModule.cs"
                    csharp2cuda_temp_296 = 2147483647;
                }
#line 772 "VectorModule.cs"
                int index = csharp2cuda_temp_296;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 773 "VectorModule.cs"
#line 773 "VectorModule.cs"
                    float* csharp2cuda_temp_299 = &((result)[index]);
#line 773 "VectorModule.cs"
                    float csharp2cuda_temp_300 = mathblocks_vector_rank_at(a, first_count, index);
                    (*(csharp2cuda_temp_299) = csharp2cuda_temp_300);
#line 772 "VectorModule.cs"
                    int* csharp2cuda_temp_297 = &(index);
#line 772 "VectorModule.cs"
                    int csharp2cuda_temp_298 = *(csharp2cuda_temp_297);
                    (*(csharp2cuda_temp_297) = csharp2cuda_i32_add(csharp2cuda_temp_298, threads));
                }
            }
#line 774 "VectorModule.cs"
            break;
#line 775 "VectorModule.cs"
        case 37:
#line 776 "VectorModule.cs"
            if (((thread) == (0)))
#line 777 "VectorModule.cs"
            {
#line 778 "VectorModule.cs"
                int count = 0;
#line 779 "VectorModule.cs"
#line 779 "VectorModule.cs"
                float csharp2cuda_temp_301 = (second)->scalar_value;
#line 779 "VectorModule.cs"
                int* csharp2cuda_temp_302 = &(count);
#line 779 "VectorModule.cs"
                bool csharp2cuda_temp_303 = mathblocks_nonnegative_integer(csharp2cuda_temp_301, csharp2cuda_temp_302);
#line 779 "VectorModule.cs"
                bool csharp2cuda_temp_304;
#line 779 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_303))))
                {
#line 779 "VectorModule.cs"
                    csharp2cuda_temp_304 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 779 "VectorModule.cs"
                    csharp2cuda_temp_304 = true;
                }
                if (csharp2cuda_temp_304)
                {
#line 780 "VectorModule.cs"
#line 780 "VectorModule.cs"
                    int* csharp2cuda_temp_305 = &((output)->valid);
                    (*(csharp2cuda_temp_305) = 0);
                }
                else
                {
#line 782 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 784 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 785 "VectorModule.cs"
            {
#line 785 "VectorModule.cs"
                bool csharp2cuda_temp_306 = (output)->valid;
#line 785 "VectorModule.cs"
                int csharp2cuda_temp_307;
#line 785 "VectorModule.cs"
                if (csharp2cuda_temp_306)
                {
#line 785 "VectorModule.cs"
                    csharp2cuda_temp_307 = row;
                }
                else
                {
#line 785 "VectorModule.cs"
                    csharp2cuda_temp_307 = 2147483647;
                }
#line 785 "VectorModule.cs"
                int index = csharp2cuda_temp_307;
                while (true)
                {
#line 785 "VectorModule.cs"
                    int csharp2cuda_temp_310 = (output)->count;
                    if (!(((index) < (csharp2cuda_temp_310))))
                        break;
#line 786 "VectorModule.cs"
#line 786 "VectorModule.cs"
                    float* csharp2cuda_temp_311 = &((result)[index]);
                    (*(csharp2cuda_temp_311) = first_scalar);
#line 785 "VectorModule.cs"
                    int* csharp2cuda_temp_308 = &(index);
#line 785 "VectorModule.cs"
                    int csharp2cuda_temp_309 = *(csharp2cuda_temp_308);
                    (*(csharp2cuda_temp_308) = csharp2cuda_i32_add(csharp2cuda_temp_309, threads));
                }
            }
#line 787 "VectorModule.cs"
            break;
#line 788 "VectorModule.cs"
        case 38:
#line 789 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 789 "VectorModule.cs"
#line 789 "VectorModule.cs"
                int csharp2cuda_temp_312 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_312);
            }
#line 790 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 791 "VectorModule.cs"
            {
#line 791 "VectorModule.cs"
                bool csharp2cuda_temp_313 = (output)->valid;
#line 791 "VectorModule.cs"
                int csharp2cuda_temp_314;
#line 791 "VectorModule.cs"
                if (csharp2cuda_temp_313)
                {
#line 791 "VectorModule.cs"
                    csharp2cuda_temp_314 = row;
                }
                else
                {
#line 791 "VectorModule.cs"
                    csharp2cuda_temp_314 = 2147483647;
                }
#line 791 "VectorModule.cs"
                int index = csharp2cuda_temp_314;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 792 "VectorModule.cs"
#line 792 "VectorModule.cs"
                    float* csharp2cuda_temp_317 = &((result)[index]);
#line 792 "VectorModule.cs"
                    float csharp2cuda_temp_318 = (a)[csharp2cuda_i32_sub(csharp2cuda_i32_sub(first_count, index), 1)];
                    (*(csharp2cuda_temp_317) = csharp2cuda_temp_318);
#line 791 "VectorModule.cs"
                    int* csharp2cuda_temp_315 = &(index);
#line 791 "VectorModule.cs"
                    int csharp2cuda_temp_316 = *(csharp2cuda_temp_315);
                    (*(csharp2cuda_temp_315) = csharp2cuda_i32_add(csharp2cuda_temp_316, threads));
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
                int csharp2cuda_temp_319 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_319);
            }
#line 796 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 797 "VectorModule.cs"
            {
#line 797 "VectorModule.cs"
                bool csharp2cuda_temp_320 = (output)->valid;
#line 797 "VectorModule.cs"
                int csharp2cuda_temp_321;
#line 797 "VectorModule.cs"
                if (csharp2cuda_temp_320)
                {
#line 797 "VectorModule.cs"
                    csharp2cuda_temp_321 = row;
                }
                else
                {
#line 797 "VectorModule.cs"
                    csharp2cuda_temp_321 = 2147483647;
                }
#line 797 "VectorModule.cs"
                int index = csharp2cuda_temp_321;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 798 "VectorModule.cs"
                    {
#line 799 "VectorModule.cs"
#line 799 "VectorModule.cs"
                        float* csharp2cuda_temp_324 = &((result)[index]);
#line 799 "VectorModule.cs"
                        float csharp2cuda_temp_325 = (a)[index];
                        (*(csharp2cuda_temp_324) = __fmul_rn(csharp2cuda_temp_325, second_scalar));
#line 800 "VectorModule.cs"
#line 800 "VectorModule.cs"
                        float csharp2cuda_temp_326 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_326))))
                        {
#line 800 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 797 "VectorModule.cs"
                    int* csharp2cuda_temp_322 = &(index);
#line 797 "VectorModule.cs"
                    int csharp2cuda_temp_323 = *(csharp2cuda_temp_322);
                    (*(csharp2cuda_temp_322) = csharp2cuda_i32_add(csharp2cuda_temp_323, threads));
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
                int csharp2cuda_temp_327 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_327);
#line 807 "VectorModule.cs"
#line 807 "VectorModule.cs"
                int csharp2cuda_temp_328 = (first)->count;
#line 807 "VectorModule.cs"
                int csharp2cuda_temp_329 = (second)->count;
#line 807 "VectorModule.cs"
                bool csharp2cuda_temp_330;
#line 807 "VectorModule.cs"
                if (!(((csharp2cuda_temp_328) != (csharp2cuda_temp_329))))
                {
#line 807 "VectorModule.cs"
                    int csharp2cuda_temp_331 = (first)->count;
#line 807 "VectorModule.cs"
                    int csharp2cuda_temp_332 = (third)->count;
#line 807 "VectorModule.cs"
                    csharp2cuda_temp_330 = ((csharp2cuda_temp_331) != (csharp2cuda_temp_332));
                }
                else
                {
#line 807 "VectorModule.cs"
                    csharp2cuda_temp_330 = true;
                }
                if (csharp2cuda_temp_330)
                {
#line 807 "VectorModule.cs"
#line 807 "VectorModule.cs"
                    int* csharp2cuda_temp_333 = &((output)->valid);
                    (*(csharp2cuda_temp_333) = 0);
                }
            }
#line 809 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 810 "VectorModule.cs"
            {
#line 810 "VectorModule.cs"
                bool csharp2cuda_temp_334 = (output)->valid;
#line 810 "VectorModule.cs"
                int csharp2cuda_temp_335;
#line 810 "VectorModule.cs"
                if (csharp2cuda_temp_334)
                {
#line 810 "VectorModule.cs"
                    csharp2cuda_temp_335 = row;
                }
                else
                {
#line 810 "VectorModule.cs"
                    csharp2cuda_temp_335 = 2147483647;
                }
#line 810 "VectorModule.cs"
                int index = csharp2cuda_temp_335;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 811 "VectorModule.cs"
                    {
#line 813 "VectorModule.cs"
#line 813 "VectorModule.cs"
                        float csharp2cuda_temp_338 = (b)[index];
#line 813 "VectorModule.cs"
                        bool csharp2cuda_temp_339;
#line 813 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_338)))))
                        {
#line 813 "VectorModule.cs"
                            float csharp2cuda_temp_340 = (c)[index];
#line 813 "VectorModule.cs"
                            csharp2cuda_temp_339 = (!(isfinite(csharp2cuda_temp_340)));
                        }
                        else
                        {
#line 813 "VectorModule.cs"
                            csharp2cuda_temp_339 = true;
                        }
                        if (csharp2cuda_temp_339)
                        {
#line 813 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 814 "VectorModule.cs"
#line 814 "VectorModule.cs"
                        float* csharp2cuda_temp_341 = &((result)[index]);
#line 814 "VectorModule.cs"
                        bool csharp2cuda_temp_342 = (boolean_a)[index];
#line 814 "VectorModule.cs"
                        float csharp2cuda_temp_343;
#line 814 "VectorModule.cs"
                        if (csharp2cuda_temp_342)
                        {
#line 814 "VectorModule.cs"
                            csharp2cuda_temp_343 = (b)[index];
                        }
                        else
                        {
#line 814 "VectorModule.cs"
                            csharp2cuda_temp_343 = (c)[index];
                        }
                        (*(csharp2cuda_temp_341) = csharp2cuda_temp_343);
                    }
#line 810 "VectorModule.cs"
                    int* csharp2cuda_temp_336 = &(index);
#line 810 "VectorModule.cs"
                    int csharp2cuda_temp_337 = *(csharp2cuda_temp_336);
                    (*(csharp2cuda_temp_336) = csharp2cuda_i32_add(csharp2cuda_temp_337, threads));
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
                float csharp2cuda_temp_344 = (second)->scalar_value;
#line 822 "VectorModule.cs"
                int* csharp2cuda_temp_345 = &(start);
#line 822 "VectorModule.cs"
                bool csharp2cuda_temp_346 = mathblocks_nonnegative_integer(csharp2cuda_temp_344, csharp2cuda_temp_345);
#line 822 "VectorModule.cs"
                bool csharp2cuda_temp_347;
#line 822 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_346))))
                {
#line 823 "VectorModule.cs"
                    float csharp2cuda_temp_348 = (third)->scalar_value;
#line 823 "VectorModule.cs"
                    int* csharp2cuda_temp_349 = &(length);
#line 823 "VectorModule.cs"
                    bool csharp2cuda_temp_350 = mathblocks_nonnegative_integer(csharp2cuda_temp_348, csharp2cuda_temp_349);
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_347 = (!(csharp2cuda_temp_350));
                }
                else
                {
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_347 = true;
                }
#line 822 "VectorModule.cs"
                bool csharp2cuda_temp_351;
#line 822 "VectorModule.cs"
                if (!(csharp2cuda_temp_347))
                {
#line 824 "VectorModule.cs"
                    int csharp2cuda_temp_352 = (first)->count;
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_351 = ((start) > (csharp2cuda_temp_352));
                }
                else
                {
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_351 = true;
                }
#line 822 "VectorModule.cs"
                bool csharp2cuda_temp_353;
#line 822 "VectorModule.cs"
                if (!(csharp2cuda_temp_351))
                {
#line 824 "VectorModule.cs"
                    int csharp2cuda_temp_354 = (first)->count;
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_353 = ((length) > (csharp2cuda_i32_sub(csharp2cuda_temp_354, start)));
                }
                else
                {
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_353 = true;
                }
                if (csharp2cuda_temp_353)
                {
#line 825 "VectorModule.cs"
#line 825 "VectorModule.cs"
                    int* csharp2cuda_temp_355 = &((output)->valid);
                    (*(csharp2cuda_temp_355) = 0);
                }
                else
                {
#line 827 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, length);
                }
            }
#line 829 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 830 "VectorModule.cs"
            if ((output)->valid)
#line 831 "VectorModule.cs"
            {
#line 832 "VectorModule.cs"
                float csharp2cuda_temp_356 = (second)->scalar_value;
#line 832 "VectorModule.cs"
                int start = csharp2cuda_f64_to_i32(csharp2cuda_temp_356);
#line 833 "VectorModule.cs"
                {
#line 833 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
#line 833 "VectorModule.cs"
                        int csharp2cuda_temp_359 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_359))))
                            break;
#line 834 "VectorModule.cs"
#line 834 "VectorModule.cs"
                        float* csharp2cuda_temp_360 = &((result)[index]);
#line 834 "VectorModule.cs"
                        float csharp2cuda_temp_361 = (a)[csharp2cuda_i32_add(start, index)];
                        (*(csharp2cuda_temp_360) = csharp2cuda_temp_361);
#line 833 "VectorModule.cs"
                        int* csharp2cuda_temp_357 = &(index);
#line 833 "VectorModule.cs"
                        int csharp2cuda_temp_358 = *(csharp2cuda_temp_357);
                        (*(csharp2cuda_temp_357) = csharp2cuda_i32_add(csharp2cuda_temp_358, threads));
                    }
                }
            }
#line 836 "VectorModule.cs"
            break;
#line 837 "VectorModule.cs"
        case 43:
#line 838 "VectorModule.cs"
            if (((thread) == (0)))
#line 839 "VectorModule.cs"
            {
#line 840 "VectorModule.cs"
#line 840 "VectorModule.cs"
                int csharp2cuda_temp_362 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_362);
#line 841 "VectorModule.cs"
                if ((output)->valid)
                {
#line 841 "VectorModule.cs"
                    mathblocks_copy_and_sort(first, output);
                }
            }
#line 843 "VectorModule.cs"
            break;
#line 844 "VectorModule.cs"
        case 46:
#line 845 "VectorModule.cs"
            if (((thread) == (0)))
#line 846 "VectorModule.cs"
            {
#line 847 "VectorModule.cs"
#line 847 "VectorModule.cs"
                int csharp2cuda_temp_363 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_363);
#line 848 "VectorModule.cs"
#line 848 "VectorModule.cs"
                bool csharp2cuda_temp_364 = (output)->valid;
#line 848 "VectorModule.cs"
                bool csharp2cuda_temp_365;
#line 848 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_364))))
                {
#line 848 "VectorModule.cs"
                    int csharp2cuda_temp_366 = (first)->count;
#line 848 "VectorModule.cs"
                    csharp2cuda_temp_365 = ((csharp2cuda_temp_366) <= (0));
                }
                else
                {
#line 848 "VectorModule.cs"
                    csharp2cuda_temp_365 = true;
                }
                if (csharp2cuda_temp_365)
#line 849 "VectorModule.cs"
                {
#line 850 "VectorModule.cs"
#line 850 "VectorModule.cs"
                    int* csharp2cuda_temp_367 = &((output)->valid);
                    (*(csharp2cuda_temp_367) = 0);
#line 851 "VectorModule.cs"
                    break;
                }
#line 853 "VectorModule.cs"
                float mean = 0.0f;
#line 854 "VectorModule.cs"
                float deviation = 0.0f;
#line 855 "VectorModule.cs"
#line 855 "VectorModule.cs"
                int csharp2cuda_temp_368 = (first)->count;
#line 855 "VectorModule.cs"
                float* csharp2cuda_temp_369 = &(mean);
#line 855 "VectorModule.cs"
                float* csharp2cuda_temp_370 = &(deviation);
                mathblocks_vector_standardize_moments(a, csharp2cuda_temp_368, csharp2cuda_temp_369, csharp2cuda_temp_370);
#line 856 "VectorModule.cs"
                {
#line 856 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 856 "VectorModule.cs"
                        int csharp2cuda_temp_372 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_372))))
                            break;
#line 857 "VectorModule.cs"
                        {
#line 858 "VectorModule.cs"
#line 858 "VectorModule.cs"
                            float* csharp2cuda_temp_373 = &((result)[index]);
#line 858 "VectorModule.cs"
                            float csharp2cuda_temp_374 = (a)[index];
#line 858 "VectorModule.cs"
                            float csharp2cuda_temp_375 = __fdiv_rn(__fsub_rn(csharp2cuda_temp_374, mean), deviation);
                            (*(csharp2cuda_temp_373) = csharp2cuda_temp_375);
#line 859 "VectorModule.cs"
#line 859 "VectorModule.cs"
                            float csharp2cuda_temp_376 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_376))))
                            {
#line 859 "VectorModule.cs"
#line 859 "VectorModule.cs"
                                int* csharp2cuda_temp_377 = &((output)->valid);
                                (*(csharp2cuda_temp_377) = 0);
                            }
                        }
#line 856 "VectorModule.cs"
                        int* csharp2cuda_temp_371 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_371));
                    }
                }
            }
#line 862 "VectorModule.cs"
            break;
#line 863 "VectorModule.cs"
        case 49:
#line 864 "VectorModule.cs"
            if (((thread) == (0)))
#line 865 "VectorModule.cs"
            {
#line 866 "VectorModule.cs"
                int count = 0;
#line 867 "VectorModule.cs"
                {
#line 867 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 867 "VectorModule.cs"
                        int csharp2cuda_temp_379 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_379))))
                            break;
#line 868 "VectorModule.cs"
                        {
#line 869 "VectorModule.cs"
                            bool found = false;
#line 870 "VectorModule.cs"
                            {
#line 870 "VectorModule.cs"
                                int prior = 0;
                                while (true)
                                {
                                    if (!(((prior) < (count))))
                                        break;
#line 871 "VectorModule.cs"
#line 871 "VectorModule.cs"
                                    float csharp2cuda_temp_381 = (result)[prior];
#line 871 "VectorModule.cs"
                                    float csharp2cuda_temp_382 = (a)[index];
                                    if (((csharp2cuda_temp_381) == (csharp2cuda_temp_382)))
#line 871 "VectorModule.cs"
                                    {
#line 871 "VectorModule.cs"
#line 871 "VectorModule.cs"
                                        bool* csharp2cuda_temp_383 = &(found);
                                        (*(csharp2cuda_temp_383) = true);
#line 871 "VectorModule.cs"
                                        break;
                                    }
#line 870 "VectorModule.cs"
                                    int* csharp2cuda_temp_380 = &(prior);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_380));
                                }
                            }
#line 872 "VectorModule.cs"
                            if ((!(found)))
                            {
#line 872 "VectorModule.cs"
#line 872 "VectorModule.cs"
                                int* csharp2cuda_temp_384 = &(count);
#line 872 "VectorModule.cs"
                                int csharp2cuda_temp_385 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_384));
#line 872 "VectorModule.cs"
                                float* csharp2cuda_temp_386 = &((result)[csharp2cuda_temp_385]);
#line 872 "VectorModule.cs"
                                float csharp2cuda_temp_387 = (a)[index];
                                (*(csharp2cuda_temp_386) = csharp2cuda_temp_387);
                            }
                        }
#line 867 "VectorModule.cs"
                        int* csharp2cuda_temp_378 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_378));
                    }
                }
#line 874 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 876 "VectorModule.cs"
            break;
#line 877 "VectorModule.cs"
        case 50:
        case 52:
        case 55:
#line 880 "VectorModule.cs"
            {
#line 881 "VectorModule.cs"
                if (((thread) == (0)))
#line 882 "VectorModule.cs"
                {
#line 883 "VectorModule.cs"
#line 883 "VectorModule.cs"
                    int* csharp2cuda_temp_388 = &((output)->boolean_value);
#line 883 "VectorModule.cs"
                    int csharp2cuda_temp_389;
#line 883 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 883 "VectorModule.cs"
                        csharp2cuda_temp_389 = 1;
                    }
                    else
                    {
#line 883 "VectorModule.cs"
                        csharp2cuda_temp_389 = 0;
                    }
                    (*(csharp2cuda_temp_388) = csharp2cuda_temp_389);
#line 884 "VectorModule.cs"
#line 884 "VectorModule.cs"
                    float* csharp2cuda_temp_390 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_390) = 0.0f);
                }
#line 886 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 887 "VectorModule.cs"
                int local_count = 0;
#line 888 "VectorModule.cs"
                bool local_all = true;
#line 889 "VectorModule.cs"
                bool local_any = false;
#line 890 "VectorModule.cs"
                {
#line 890 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
                        if (!(((index) < (first_count))))
                            break;
#line 891 "VectorModule.cs"
                        {
#line 892 "VectorModule.cs"
                            int csharp2cuda_temp_393 = (boolean_a)[index];
#line 892 "VectorModule.cs"
                            bool value = ((csharp2cuda_temp_393) != (0));
#line 893 "VectorModule.cs"
                            if (value)
                            {
#line 893 "VectorModule.cs"
#line 893 "VectorModule.cs"
                                int* csharp2cuda_temp_394 = &(local_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_394));
                            }
#line 894 "VectorModule.cs"
#line 894 "VectorModule.cs"
                            bool* csharp2cuda_temp_395 = &(local_all);
#line 894 "VectorModule.cs"
                            bool csharp2cuda_temp_396;
#line 894 "VectorModule.cs"
                            if (local_all)
                            {
#line 894 "VectorModule.cs"
                                csharp2cuda_temp_396 = value;
                            }
                            else
                            {
#line 894 "VectorModule.cs"
                                csharp2cuda_temp_396 = false;
                            }
                            (*(csharp2cuda_temp_395) = csharp2cuda_temp_396);
#line 895 "VectorModule.cs"
#line 895 "VectorModule.cs"
                            bool* csharp2cuda_temp_397 = &(local_any);
#line 895 "VectorModule.cs"
                            bool csharp2cuda_temp_398;
#line 895 "VectorModule.cs"
                            if (!(local_any))
                            {
#line 895 "VectorModule.cs"
                                csharp2cuda_temp_398 = value;
                            }
                            else
                            {
#line 895 "VectorModule.cs"
                                csharp2cuda_temp_398 = true;
                            }
                            (*(csharp2cuda_temp_397) = csharp2cuda_temp_398);
                        }
#line 890 "VectorModule.cs"
                        int* csharp2cuda_temp_391 = &(index);
#line 890 "VectorModule.cs"
                        int csharp2cuda_temp_392 = *(csharp2cuda_temp_391);
                        (*(csharp2cuda_temp_391) = csharp2cuda_i32_add(csharp2cuda_temp_392, threads));
                    }
                }
#line 903 "VectorModule.cs"
                int lane = csharp2cuda_i32_rem(threadIdx.x, 32);
#line 904 "VectorModule.cs"
                if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(threadIdx.x, lane), 32)) <= (blockDim.x)))
#line 905 "VectorModule.cs"
                {
#line 906 "VectorModule.cs"
                    int csharp2cuda_temp_399;
#line 906 "VectorModule.cs"
                    if (((opcode) == (55)))
                    {
#line 906 "VectorModule.cs"
                        csharp2cuda_temp_399 = local_count;
                    }
                    else
                    {
#line 906 "VectorModule.cs"
                        int csharp2cuda_temp_400;
#line 906 "VectorModule.cs"
                        if (((opcode) == (50)))
                        {
#line 906 "VectorModule.cs"
                            int csharp2cuda_temp_401;
#line 906 "VectorModule.cs"
                            if (local_all)
                            {
#line 906 "VectorModule.cs"
                                csharp2cuda_temp_401 = 1;
                            }
                            else
                            {
#line 906 "VectorModule.cs"
                                csharp2cuda_temp_401 = 0;
                            }
#line 906 "VectorModule.cs"
                            csharp2cuda_temp_400 = csharp2cuda_temp_401;
                        }
                        else
                        {
#line 906 "VectorModule.cs"
                            int csharp2cuda_temp_402;
#line 906 "VectorModule.cs"
                            if (local_any)
                            {
#line 906 "VectorModule.cs"
                                csharp2cuda_temp_402 = 1;
                            }
                            else
                            {
#line 906 "VectorModule.cs"
                                csharp2cuda_temp_402 = 0;
                            }
#line 906 "VectorModule.cs"
                            csharp2cuda_temp_400 = csharp2cuda_temp_402;
                        }
#line 906 "VectorModule.cs"
                        csharp2cuda_temp_399 = csharp2cuda_temp_400;
                    }
#line 906 "VectorModule.cs"
                    int combined = csharp2cuda_temp_399;
#line 907 "VectorModule.cs"
                    {
#line 907 "VectorModule.cs"
                        int offset = 16;
                        while (true)
                        {
                            if (!(((offset) > (0))))
                                break;
#line 908 "VectorModule.cs"
                            {
#line 909 "VectorModule.cs"
                                int other = __shfl_down_sync(4294967295u, combined, ((unsigned int)(offset)), 32);
#line 910 "VectorModule.cs"
#line 910 "VectorModule.cs"
                                int* csharp2cuda_temp_405 = &(combined);
#line 910 "VectorModule.cs"
                                int csharp2cuda_temp_406;
#line 910 "VectorModule.cs"
                                if (((opcode) == (55)))
                                {
#line 910 "VectorModule.cs"
                                    csharp2cuda_temp_406 = csharp2cuda_i32_add(combined, other);
                                }
                                else
                                {
#line 910 "VectorModule.cs"
                                    int csharp2cuda_temp_407;
#line 910 "VectorModule.cs"
                                    if (((opcode) == (50)))
                                    {
#line 910 "VectorModule.cs"
                                        csharp2cuda_temp_407 = csharp2cuda_i32_and(combined, other);
                                    }
                                    else
                                    {
#line 910 "VectorModule.cs"
                                        csharp2cuda_temp_407 = csharp2cuda_i32_or(combined, other);
                                    }
#line 910 "VectorModule.cs"
                                    csharp2cuda_temp_406 = csharp2cuda_temp_407;
                                }
                                (*(csharp2cuda_temp_405) = csharp2cuda_temp_406);
                            }
#line 907 "VectorModule.cs"
                            int* csharp2cuda_temp_403 = &(offset);
#line 907 "VectorModule.cs"
                            int csharp2cuda_temp_404 = *(csharp2cuda_temp_403);
                            (*(csharp2cuda_temp_403) = csharp2cuda_i32_div(csharp2cuda_temp_404, 2));
                        }
                    }
#line 912 "VectorModule.cs"
#line 912 "VectorModule.cs"
                    int* csharp2cuda_temp_408 = &(local_count);
#line 912 "VectorModule.cs"
                    int csharp2cuda_temp_409;
#line 912 "VectorModule.cs"
                    if (((lane) == (0)))
                    {
#line 912 "VectorModule.cs"
                        csharp2cuda_temp_409 = combined;
                    }
                    else
                    {
#line 912 "VectorModule.cs"
                        csharp2cuda_temp_409 = 0;
                    }
                    (*(csharp2cuda_temp_408) = csharp2cuda_temp_409);
#line 913 "VectorModule.cs"
#line 913 "VectorModule.cs"
                    bool* csharp2cuda_temp_410 = &(local_all);
#line 913 "VectorModule.cs"
                    bool csharp2cuda_temp_411;
#line 913 "VectorModule.cs"
                    if (!(((lane) != (0))))
                    {
#line 913 "VectorModule.cs"
                        csharp2cuda_temp_411 = ((combined) != (0));
                    }
                    else
                    {
#line 913 "VectorModule.cs"
                        csharp2cuda_temp_411 = true;
                    }
                    (*(csharp2cuda_temp_410) = csharp2cuda_temp_411);
#line 914 "VectorModule.cs"
#line 914 "VectorModule.cs"
                    bool* csharp2cuda_temp_412 = &(local_any);
#line 914 "VectorModule.cs"
                    bool csharp2cuda_temp_413;
#line 914 "VectorModule.cs"
                    if (((lane) == (0)))
                    {
#line 914 "VectorModule.cs"
                        csharp2cuda_temp_413 = ((combined) != (0));
                    }
                    else
                    {
#line 914 "VectorModule.cs"
                        csharp2cuda_temp_413 = false;
                    }
                    (*(csharp2cuda_temp_412) = csharp2cuda_temp_413);
                }
#line 916 "VectorModule.cs"
#line 916 "VectorModule.cs"
                bool csharp2cuda_temp_414;
#line 916 "VectorModule.cs"
                if (((opcode) == (55)))
                {
#line 916 "VectorModule.cs"
                    csharp2cuda_temp_414 = ((local_count) != (0));
                }
                else
                {
#line 916 "VectorModule.cs"
                    csharp2cuda_temp_414 = false;
                }
                if (csharp2cuda_temp_414)
                {
#line 917 "VectorModule.cs"
                    atomicAdd(&((output)->boolean_value), local_count);
                }
                else
                {
#line 918 "VectorModule.cs"
#line 918 "VectorModule.cs"
                    bool csharp2cuda_temp_415;
#line 918 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 918 "VectorModule.cs"
                        csharp2cuda_temp_415 = (!(local_all));
                    }
                    else
                    {
#line 918 "VectorModule.cs"
                        csharp2cuda_temp_415 = false;
                    }
                    if (csharp2cuda_temp_415)
                    {
#line 919 "VectorModule.cs"
                        atomicExch(&((output)->boolean_value), 0);
                    }
                    else
                    {
#line 920 "VectorModule.cs"
#line 920 "VectorModule.cs"
                        bool csharp2cuda_temp_416;
#line 920 "VectorModule.cs"
                        if (((opcode) == (52)))
                        {
#line 920 "VectorModule.cs"
                            csharp2cuda_temp_416 = local_any;
                        }
                        else
                        {
#line 920 "VectorModule.cs"
                            csharp2cuda_temp_416 = false;
                        }
                        if (csharp2cuda_temp_416)
                        {
#line 921 "VectorModule.cs"
                            atomicExch(&((output)->boolean_value), 1);
                        }
                    }
                }
#line 922 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 923 "VectorModule.cs"
#line 923 "VectorModule.cs"
                bool csharp2cuda_temp_417;
#line 923 "VectorModule.cs"
                if (!(((phase) == (0))))
                {
#line 923 "VectorModule.cs"
                    csharp2cuda_temp_417 = ((phase) == (3));
                }
                else
                {
#line 923 "VectorModule.cs"
                    csharp2cuda_temp_417 = true;
                }
#line 923 "VectorModule.cs"
                bool csharp2cuda_temp_418;
#line 923 "VectorModule.cs"
                if (csharp2cuda_temp_417)
                {
#line 923 "VectorModule.cs"
                    csharp2cuda_temp_418 = ((threadIdx.x) == (0));
                }
                else
                {
#line 923 "VectorModule.cs"
                    csharp2cuda_temp_418 = false;
                }
#line 923 "VectorModule.cs"
                bool csharp2cuda_temp_419;
#line 923 "VectorModule.cs"
                if (csharp2cuda_temp_418)
                {
#line 923 "VectorModule.cs"
                    csharp2cuda_temp_419 = ((opcode) == (55));
                }
                else
                {
#line 923 "VectorModule.cs"
                    csharp2cuda_temp_419 = false;
                }
                if (csharp2cuda_temp_419)
#line 924 "VectorModule.cs"
                {
#line 925 "VectorModule.cs"
#line 925 "VectorModule.cs"
                    float* csharp2cuda_temp_420 = &((output)->scalar_value);
#line 925 "VectorModule.cs"
                    int csharp2cuda_temp_421 = (output)->boolean_value;
                    (*(csharp2cuda_temp_420) = ((float)(csharp2cuda_temp_421)));
#line 926 "VectorModule.cs"
#line 926 "VectorModule.cs"
                    int* csharp2cuda_temp_422 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_422) = 0);
                }
#line 928 "VectorModule.cs"
                break;
            }
#line 930 "VectorModule.cs"
        case 51:
        case 54:
        case 57:
#line 933 "VectorModule.cs"
            if (((thread) == (0)))
#line 934 "VectorModule.cs"
            {
#line 935 "VectorModule.cs"
#line 935 "VectorModule.cs"
                int csharp2cuda_temp_423 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_423);
#line 936 "VectorModule.cs"
#line 936 "VectorModule.cs"
                int csharp2cuda_temp_424 = (first)->count;
#line 936 "VectorModule.cs"
                int csharp2cuda_temp_425 = (second)->count;
                if (((csharp2cuda_temp_424) != (csharp2cuda_temp_425)))
                {
#line 936 "VectorModule.cs"
#line 936 "VectorModule.cs"
                    int* csharp2cuda_temp_426 = &((output)->valid);
                    (*(csharp2cuda_temp_426) = 0);
                }
            }
#line 938 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 939 "VectorModule.cs"
            {
#line 939 "VectorModule.cs"
                bool csharp2cuda_temp_427 = (output)->valid;
#line 939 "VectorModule.cs"
                int csharp2cuda_temp_428;
#line 939 "VectorModule.cs"
                if (csharp2cuda_temp_427)
                {
#line 939 "VectorModule.cs"
                    csharp2cuda_temp_428 = row;
                }
                else
                {
#line 939 "VectorModule.cs"
                    csharp2cuda_temp_428 = 2147483647;
                }
#line 939 "VectorModule.cs"
                int index = csharp2cuda_temp_428;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 940 "VectorModule.cs"
#line 940 "VectorModule.cs"
                    int* csharp2cuda_temp_431 = &((boolean_result)[index]);
#line 940 "VectorModule.cs"
                    bool csharp2cuda_temp_432;
#line 940 "VectorModule.cs"
                    if (((opcode) == (51)))
                    {
#line 940 "VectorModule.cs"
                        bool csharp2cuda_temp_433 = (boolean_a)[index];
#line 940 "VectorModule.cs"
                        bool csharp2cuda_temp_434;
#line 940 "VectorModule.cs"
                        if (csharp2cuda_temp_433)
                        {
#line 940 "VectorModule.cs"
                            csharp2cuda_temp_434 = (boolean_b)[index];
                        }
                        else
                        {
#line 940 "VectorModule.cs"
                            csharp2cuda_temp_434 = false;
                        }
#line 940 "VectorModule.cs"
                        csharp2cuda_temp_432 = csharp2cuda_temp_434;
                    }
                    else
                    {
#line 941 "VectorModule.cs"
                        bool csharp2cuda_temp_435;
#line 941 "VectorModule.cs"
                        if (((opcode) == (54)))
                        {
#line 941 "VectorModule.cs"
                            bool csharp2cuda_temp_436 = (boolean_a)[index];
#line 941 "VectorModule.cs"
                            bool csharp2cuda_temp_437;
#line 941 "VectorModule.cs"
                            if (!(csharp2cuda_temp_436))
                            {
#line 941 "VectorModule.cs"
                                csharp2cuda_temp_437 = (boolean_b)[index];
                            }
                            else
                            {
#line 941 "VectorModule.cs"
                                csharp2cuda_temp_437 = true;
                            }
#line 941 "VectorModule.cs"
                            csharp2cuda_temp_435 = csharp2cuda_temp_437;
                        }
                        else
                        {
#line 942 "VectorModule.cs"
                            int csharp2cuda_temp_438 = (boolean_a)[index];
#line 942 "VectorModule.cs"
                            int csharp2cuda_temp_439 = (boolean_b)[index];
#line 941 "VectorModule.cs"
                            csharp2cuda_temp_435 = ((csharp2cuda_temp_438) != (csharp2cuda_temp_439));
                        }
#line 940 "VectorModule.cs"
                        csharp2cuda_temp_432 = csharp2cuda_temp_435;
                    }
                    (*(csharp2cuda_temp_431) = csharp2cuda_temp_432);
#line 939 "VectorModule.cs"
                    int* csharp2cuda_temp_429 = &(index);
#line 939 "VectorModule.cs"
                    int csharp2cuda_temp_430 = *(csharp2cuda_temp_429);
                    (*(csharp2cuda_temp_429) = csharp2cuda_i32_add(csharp2cuda_temp_430, threads));
                }
            }
#line 943 "VectorModule.cs"
            break;
#line 944 "VectorModule.cs"
        case 53:
#line 945 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 945 "VectorModule.cs"
#line 945 "VectorModule.cs"
                int csharp2cuda_temp_440 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_440);
            }
#line 946 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 947 "VectorModule.cs"
            {
#line 947 "VectorModule.cs"
                bool csharp2cuda_temp_441 = (output)->valid;
#line 947 "VectorModule.cs"
                int csharp2cuda_temp_442;
#line 947 "VectorModule.cs"
                if (csharp2cuda_temp_441)
                {
#line 947 "VectorModule.cs"
                    csharp2cuda_temp_442 = row;
                }
                else
                {
#line 947 "VectorModule.cs"
                    csharp2cuda_temp_442 = 2147483647;
                }
#line 947 "VectorModule.cs"
                int index = csharp2cuda_temp_442;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 948 "VectorModule.cs"
#line 948 "VectorModule.cs"
                    int* csharp2cuda_temp_445 = &((boolean_result)[index]);
#line 948 "VectorModule.cs"
                    bool csharp2cuda_temp_446 = (boolean_a)[index];
                    (*(csharp2cuda_temp_445) = (!(csharp2cuda_temp_446)));
#line 947 "VectorModule.cs"
                    int* csharp2cuda_temp_443 = &(index);
#line 947 "VectorModule.cs"
                    int csharp2cuda_temp_444 = *(csharp2cuda_temp_443);
                    (*(csharp2cuda_temp_443) = csharp2cuda_i32_add(csharp2cuda_temp_444, threads));
                }
            }
#line 949 "VectorModule.cs"
            break;
#line 950 "VectorModule.cs"
        case 56:
#line 951 "VectorModule.cs"
            if (((thread) == (0)))
#line 952 "VectorModule.cs"
            {
#line 953 "VectorModule.cs"
                int count = 0;
#line 954 "VectorModule.cs"
                {
#line 954 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 954 "VectorModule.cs"
                        int csharp2cuda_temp_448 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_448))))
                            break;
#line 955 "VectorModule.cs"
                        if ((boolean_a)[index])
                        {
#line 955 "VectorModule.cs"
#line 955 "VectorModule.cs"
                            int* csharp2cuda_temp_449 = &(count);
#line 955 "VectorModule.cs"
                            int csharp2cuda_temp_450 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_449));
#line 955 "VectorModule.cs"
                            float* csharp2cuda_temp_451 = &((result)[csharp2cuda_temp_450]);
                            (*(csharp2cuda_temp_451) = ((float)(index)));
                        }
#line 954 "VectorModule.cs"
                        int* csharp2cuda_temp_447 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_447));
                    }
                }
#line 956 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 958 "VectorModule.cs"
            break;
#line 959 "VectorModule.cs"
        default:
#line 960 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 960 "VectorModule.cs"
#line 960 "VectorModule.cs"
                int* csharp2cuda_temp_452 = &((output)->valid);
                (*(csharp2cuda_temp_452) = 0);
            }
#line 961 "VectorModule.cs"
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