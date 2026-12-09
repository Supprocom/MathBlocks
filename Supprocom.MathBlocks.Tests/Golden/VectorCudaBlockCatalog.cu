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

#line 419 "VectorModule.cs"
__device__ void mathblocks_copy_and_sort(
    const MathBlockSlot* input,
    MathBlockSlot* output);

#line 56 "VectorModule.cs"
__device__ float mathblocks_maximum(float first, float second);

#line 42 "VectorModule.cs"
__device__ float mathblocks_minimum(float first, float second);

#line 70 "VectorModule.cs"
__device__ bool mathblocks_nonnegative_integer(float value, int* result);

#line 452 "VectorModule.cs"
__device__ float mathblocks_quantile(
    const MathBlockSlot* input,
    MathBlockSlot* output,
    float probability);

#line 433 "VectorModule.cs"
__device__ float mathblocks_quantile_values(
    const float* values,
    int count,
    float* sorted,
    float probability);

#line 133 "VectorModule.cs"
__device__ void mathblocks_set_vector_shape(MathBlockSlot* output, int count);

#line 361 "VectorModule.cs"
__device__ void mathblocks_sort_copy_values(
    const float* source,
    int count,
    float* sorted);

#line 382 "VectorModule.cs"
__device__ void mathblocks_stable_index_order(const float* keys, int count, int* order, int* buffer);

#line 202 "VectorModule.cs"
__device__ int* mathblocks_stable_index_sort(
    const float* values,
    int count,
    int* index_source,
    int* index_target,
    int stride,
    bool descending);

#line 151 "VectorModule.cs"
__device__ float* mathblocks_stable_merge_sort(float* values, float* buffer, int count, bool descending);

#line 279 "VectorModule.cs"
__device__ int* mathblocks_stable_pair_index_sort(
    const float* left_values,
    const float* right_values,
    int count,
    int* index_source,
    int* index_target,
    int stride);

#line 184 "VectorModule.cs"
__device__ void mathblocks_stable_sort_into(
    const float* values,
    int count,
    float* result,
    float* buffer,
    bool descending);

#line 494 "VectorModule.cs"
__device__ bool mathblocks_vector_arg_extreme_value(
    const float* values,
    int count,
    bool maximum,
    float* value);

#line 1170 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 471 "VectorModule.cs"
__device__ bool mathblocks_vector_geometric_mean_value(
    const float* values,
    int count,
    float* logarithms,
    float* value);

#line 571 "VectorModule.cs"
__device__ void mathblocks_vector_phase(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int phase,
    int row_start,
    int row_stride);

#line 511 "VectorModule.cs"
__device__ float mathblocks_vector_rank_at(
    const float* values,
    int count,
    int position);

#line 527 "VectorModule.cs"
__device__ void mathblocks_vector_standardize_moments(
    const float* values,
    int count,
    float* mean,
    float* deviation);

#line 550 "VectorModule.cs"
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

#line 419 "VectorModule.cs"
__device__ void mathblocks_copy_and_sort(
    const MathBlockSlot* input,
    MathBlockSlot* output)
#line 423 "VectorModule.cs"
{
#line 424 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_0 = (output)->scratch_pointer;
#line 424 "VectorModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_0));
#line 425 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_1 = (input)->data_pointer;
#line 425 "VectorModule.cs"
    const float* source = ((float*)(csharp2cuda_temp_1));
#line 426 "VectorModule.cs"
#line 426 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_2 = (output)->data_pointer;
    if (((csharp2cuda_temp_2) != (((unsigned long long)(0)))))
    {
#line 427 "VectorModule.cs"
#line 427 "VectorModule.cs"
        int csharp2cuda_temp_3 = (input)->count;
#line 427 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_4 = (output)->data_pointer;
        mathblocks_stable_sort_into(source, csharp2cuda_temp_3, ((float*)(csharp2cuda_temp_4)), scratch, false);
    }
    else
    {
#line 429 "VectorModule.cs"
#line 429 "VectorModule.cs"
        int csharp2cuda_temp_5 = (input)->count;
#line 429 "VectorModule.cs"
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

#line 452 "VectorModule.cs"
__device__ float mathblocks_quantile(
    const MathBlockSlot* input,
    MathBlockSlot* output,
    float probability)
#line 457 "VectorModule.cs"
{
#line 458 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_0 = (output)->scratch_pointer;
#line 458 "VectorModule.cs"
    float* sorted = ((float*)(csharp2cuda_temp_0));
#line 459 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_1 = (input)->data_pointer;
#line 459 "VectorModule.cs"
    const float* source = ((float*)(csharp2cuda_temp_1));
#line 460 "VectorModule.cs"
    int count = (input)->count;
#line 461 "VectorModule.cs"
    mathblocks_stable_sort_into(source, count, sorted, csharp2cuda_pointer_add(sorted, count), false);
#line 462 "VectorModule.cs"
    if (((count) == (1)))
    {
#line 463 "VectorModule.cs"
        return (sorted)[0];
    }
#line 464 "VectorModule.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(count, 1))));
#line 465 "VectorModule.cs"
    int lower = csharp2cuda_f64_to_i32(floorf(position));
#line 466 "VectorModule.cs"
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
#line 467 "VectorModule.cs"
    float weight = __fsub_rn(position, ((float)(lower)));
#line 468 "VectorModule.cs"
#line 468 "VectorModule.cs"
    float csharp2cuda_temp_2 = (sorted)[lower];
#line 468 "VectorModule.cs"
    float csharp2cuda_temp_3 = (sorted)[upper];
    return __fadd_rn(__fmul_rn(csharp2cuda_temp_2, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_3, weight));
}

#line 433 "VectorModule.cs"
__device__ float mathblocks_quantile_values(
    const float* values,
    int count,
    float* sorted,
    float probability)
#line 439 "VectorModule.cs"
{
#line 440 "VectorModule.cs"
    mathblocks_sort_copy_values(values, count, sorted);
#line 441 "VectorModule.cs"
    if (((count) == (1)))
    {
#line 442 "VectorModule.cs"
        return (sorted)[0];
    }
#line 443 "VectorModule.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(count, 1))));
#line 444 "VectorModule.cs"
    int lower = csharp2cuda_f64_to_i32(floorf(position));
#line 445 "VectorModule.cs"
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
#line 446 "VectorModule.cs"
    float weight = __fsub_rn(position, ((float)(lower)));
#line 447 "VectorModule.cs"
#line 447 "VectorModule.cs"
    float csharp2cuda_temp_0 = (sorted)[lower];
#line 447 "VectorModule.cs"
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

#line 361 "VectorModule.cs"
__device__ void mathblocks_sort_copy_values(
    const float* source,
    int count,
    float* sorted)
#line 366 "VectorModule.cs"
{
#line 367 "VectorModule.cs"
    {
#line 367 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 368 "VectorModule.cs"
            {
#line 369 "VectorModule.cs"
                float value = (source)[index];
#line 370 "VectorModule.cs"
                int position = index;
#line 371 "VectorModule.cs"
                while (true)
                {
#line 371 "VectorModule.cs"
                    bool csharp2cuda_temp_1;
#line 371 "VectorModule.cs"
                    if (((position) > (0)))
                    {
#line 371 "VectorModule.cs"
                        float csharp2cuda_temp_2 = (sorted)[csharp2cuda_i32_sub(position, 1)];
#line 371 "VectorModule.cs"
                        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) > (value));
                    }
                    else
                    {
#line 371 "VectorModule.cs"
                        csharp2cuda_temp_1 = false;
                    }
                    if (!(csharp2cuda_temp_1))
                        break;
#line 372 "VectorModule.cs"
                    {
#line 373 "VectorModule.cs"
#line 373 "VectorModule.cs"
                        float* csharp2cuda_temp_3 = &((sorted)[position]);
#line 373 "VectorModule.cs"
                        float csharp2cuda_temp_4 = (sorted)[csharp2cuda_i32_sub(position, 1)];
                        (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 374 "VectorModule.cs"
#line 374 "VectorModule.cs"
                        int* csharp2cuda_temp_5 = &(position);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
                    }
                }
#line 376 "VectorModule.cs"
#line 376 "VectorModule.cs"
                float* csharp2cuda_temp_6 = &((sorted)[position]);
                (*(csharp2cuda_temp_6) = value);
            }
#line 367 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 382 "VectorModule.cs"
__device__ void mathblocks_stable_index_order(const float* keys, int count, int* order, int* buffer)
#line 384 "VectorModule.cs"
{
#line 385 "VectorModule.cs"
    {
#line 385 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 386 "VectorModule.cs"
#line 386 "VectorModule.cs"
            int* csharp2cuda_temp_1 = &((order)[index]);
            (*(csharp2cuda_temp_1) = index);
#line 385 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 387 "VectorModule.cs"
    int* source = order;
#line 388 "VectorModule.cs"
    int* target = buffer;
#line 389 "VectorModule.cs"
    {
#line 389 "VectorModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 390 "VectorModule.cs"
            {
#line 391 "VectorModule.cs"
                {
#line 391 "VectorModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 392 "VectorModule.cs"
                        {
#line 393 "VectorModule.cs"
                            int csharp2cuda_temp_6;
#line 393 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 393 "VectorModule.cs"
                                csharp2cuda_temp_6 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 393 "VectorModule.cs"
                                csharp2cuda_temp_6 = count;
                            }
#line 393 "VectorModule.cs"
                            int middle = csharp2cuda_temp_6;
#line 394 "VectorModule.cs"
                            int csharp2cuda_temp_7;
#line 394 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 394 "VectorModule.cs"
                                csharp2cuda_temp_7 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 394 "VectorModule.cs"
                                csharp2cuda_temp_7 = count;
                            }
#line 394 "VectorModule.cs"
                            int end = csharp2cuda_temp_7;
#line 395 "VectorModule.cs"
                            int left = start;
#line 396 "VectorModule.cs"
                            int right = middle;
#line 397 "VectorModule.cs"
                            int position = start;
#line 398 "VectorModule.cs"
                            while (true)
                            {
#line 398 "VectorModule.cs"
                                bool csharp2cuda_temp_8;
#line 398 "VectorModule.cs"
                                if (((left) < (middle)))
                                {
#line 398 "VectorModule.cs"
                                    csharp2cuda_temp_8 = ((right) < (end));
                                }
                                else
                                {
#line 398 "VectorModule.cs"
                                    csharp2cuda_temp_8 = false;
                                }
                                if (!(csharp2cuda_temp_8))
                                    break;
#line 399 "VectorModule.cs"
                                {
#line 400 "VectorModule.cs"
                                    int csharp2cuda_temp_9 = (source)[right];
#line 400 "VectorModule.cs"
                                    float csharp2cuda_temp_10 = (keys)[csharp2cuda_temp_9];
#line 400 "VectorModule.cs"
                                    int csharp2cuda_temp_11 = (source)[left];
#line 400 "VectorModule.cs"
                                    float csharp2cuda_temp_12 = (keys)[csharp2cuda_temp_11];
#line 400 "VectorModule.cs"
                                    bool take_right = ((csharp2cuda_temp_10) < (csharp2cuda_temp_12));
#line 401 "VectorModule.cs"
#line 401 "VectorModule.cs"
                                    int* csharp2cuda_temp_13 = &(position);
#line 401 "VectorModule.cs"
                                    int csharp2cuda_temp_14 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
#line 401 "VectorModule.cs"
                                    int* csharp2cuda_temp_15 = &((target)[csharp2cuda_temp_14]);
#line 401 "VectorModule.cs"
                                    int csharp2cuda_temp_16;
#line 401 "VectorModule.cs"
                                    if (take_right)
                                    {
#line 401 "VectorModule.cs"
                                        int* csharp2cuda_temp_17 = &(right);
#line 401 "VectorModule.cs"
                                        int csharp2cuda_temp_18 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_17));
#line 401 "VectorModule.cs"
                                        csharp2cuda_temp_16 = (source)[csharp2cuda_temp_18];
                                    }
                                    else
                                    {
#line 401 "VectorModule.cs"
                                        int* csharp2cuda_temp_19 = &(left);
#line 401 "VectorModule.cs"
                                        int csharp2cuda_temp_20 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_19));
#line 401 "VectorModule.cs"
                                        csharp2cuda_temp_16 = (source)[csharp2cuda_temp_20];
                                    }
                                    (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
                                }
                            }
#line 403 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 404 "VectorModule.cs"
#line 404 "VectorModule.cs"
                                int* csharp2cuda_temp_21 = &(position);
#line 404 "VectorModule.cs"
                                int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 404 "VectorModule.cs"
                                int* csharp2cuda_temp_23 = &((target)[csharp2cuda_temp_22]);
#line 404 "VectorModule.cs"
                                int* csharp2cuda_temp_24 = &(left);
#line 404 "VectorModule.cs"
                                int csharp2cuda_temp_25 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
#line 404 "VectorModule.cs"
                                int csharp2cuda_temp_26 = (source)[csharp2cuda_temp_25];
                                (*(csharp2cuda_temp_23) = csharp2cuda_temp_26);
                            }
#line 405 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 406 "VectorModule.cs"
#line 406 "VectorModule.cs"
                                int* csharp2cuda_temp_27 = &(position);
#line 406 "VectorModule.cs"
                                int csharp2cuda_temp_28 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 406 "VectorModule.cs"
                                int* csharp2cuda_temp_29 = &((target)[csharp2cuda_temp_28]);
#line 406 "VectorModule.cs"
                                int* csharp2cuda_temp_30 = &(right);
#line 406 "VectorModule.cs"
                                int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 406 "VectorModule.cs"
                                int csharp2cuda_temp_32 = (source)[csharp2cuda_temp_31];
                                (*(csharp2cuda_temp_29) = csharp2cuda_temp_32);
                            }
                        }
#line 391 "VectorModule.cs"
                        int* csharp2cuda_temp_4 = &(start);
#line 391 "VectorModule.cs"
                        int csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
                        (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(csharp2cuda_temp_5, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 408 "VectorModule.cs"
                int* sorted = target;
#line 409 "VectorModule.cs"
#line 409 "VectorModule.cs"
                int** csharp2cuda_temp_33 = &(target);
                (*(csharp2cuda_temp_33) = source);
#line 410 "VectorModule.cs"
#line 410 "VectorModule.cs"
                int** csharp2cuda_temp_34 = &(source);
                (*(csharp2cuda_temp_34) = sorted);
            }
#line 389 "VectorModule.cs"
            int* csharp2cuda_temp_2 = &(width);
#line 389 "VectorModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, width));
        }
    }
#line 412 "VectorModule.cs"
    if (((((void*)(source))) != (((void*)(order)))))
    {
#line 413 "VectorModule.cs"
        {
#line 413 "VectorModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 414 "VectorModule.cs"
#line 414 "VectorModule.cs"
                int* csharp2cuda_temp_36 = &((order)[index]);
#line 414 "VectorModule.cs"
                int csharp2cuda_temp_37 = (source)[index];
                (*(csharp2cuda_temp_36) = csharp2cuda_temp_37);
#line 413 "VectorModule.cs"
                int* csharp2cuda_temp_35 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
            }
        }
    }
}

#line 202 "VectorModule.cs"
__device__ int* mathblocks_stable_index_sort(
    const float* values,
    int count,
    int* index_source,
    int* index_target,
    int stride,
    bool descending)
#line 210 "VectorModule.cs"
{
#line 211 "VectorModule.cs"
    if (((count) <= (0)))
    {
#line 212 "VectorModule.cs"
        return index_source;
    }
#line 213 "VectorModule.cs"
    const int run_width = 8;
#line 214 "VectorModule.cs"
    {
#line 214 "VectorModule.cs"
        int chunk_start = 0;
        while (true)
        {
            if (!(((chunk_start) < (count))))
                break;
#line 215 "VectorModule.cs"
            {
#line 216 "VectorModule.cs"
                int csharp2cuda_temp_2;
#line 216 "VectorModule.cs"
                if (((csharp2cuda_i32_sub(count, chunk_start)) < (run_width)))
                {
#line 216 "VectorModule.cs"
                    csharp2cuda_temp_2 = count;
                }
                else
                {
#line 216 "VectorModule.cs"
                    csharp2cuda_temp_2 = csharp2cuda_i32_add(chunk_start, run_width);
                }
#line 216 "VectorModule.cs"
                int chunk_end = csharp2cuda_temp_2;
#line 217 "VectorModule.cs"
#line 217 "VectorModule.cs"
                int* csharp2cuda_temp_3 = &((index_source)[csharp2cuda_i32_mul(chunk_start, stride)]);
                (*(csharp2cuda_temp_3) = chunk_start);
#line 218 "VectorModule.cs"
                {
#line 218 "VectorModule.cs"
                    int index = csharp2cuda_i32_add(chunk_start, 1);
                    while (true)
                    {
                        if (!(((index) < (chunk_end))))
                            break;
#line 219 "VectorModule.cs"
                        {
#line 220 "VectorModule.cs"
                            float current = (values)[index];
#line 221 "VectorModule.cs"
                            int position = index;
#line 222 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((position) > (chunk_start))))
                                    break;
#line 223 "VectorModule.cs"
                                {
#line 224 "VectorModule.cs"
                                    int previous_index = (index_source)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
#line 225 "VectorModule.cs"
                                    bool csharp2cuda_temp_5;
#line 225 "VectorModule.cs"
                                    if (descending)
                                    {
#line 225 "VectorModule.cs"
                                        float csharp2cuda_temp_6 = (values)[previous_index];
#line 225 "VectorModule.cs"
                                        csharp2cuda_temp_5 = ((current) > (csharp2cuda_temp_6));
                                    }
                                    else
                                    {
#line 225 "VectorModule.cs"
                                        float csharp2cuda_temp_7 = (values)[previous_index];
#line 225 "VectorModule.cs"
                                        csharp2cuda_temp_5 = ((current) < (csharp2cuda_temp_7));
                                    }
#line 225 "VectorModule.cs"
                                    bool precedes = csharp2cuda_temp_5;
#line 226 "VectorModule.cs"
                                    if ((!(precedes)))
                                    {
#line 227 "VectorModule.cs"
                                        break;
                                    }
#line 228 "VectorModule.cs"
#line 228 "VectorModule.cs"
                                    int* csharp2cuda_temp_8 = &((index_source)[csharp2cuda_i32_mul(position, stride)]);
                                    (*(csharp2cuda_temp_8) = previous_index);
#line 229 "VectorModule.cs"
#line 229 "VectorModule.cs"
                                    int* csharp2cuda_temp_9 = &(position);
                                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_9));
                                }
                            }
#line 231 "VectorModule.cs"
#line 231 "VectorModule.cs"
                            int* csharp2cuda_temp_10 = &((index_source)[csharp2cuda_i32_mul(position, stride)]);
                            (*(csharp2cuda_temp_10) = index);
                        }
#line 218 "VectorModule.cs"
                        int* csharp2cuda_temp_4 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
                    }
                }
            }
#line 214 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(chunk_start);
#line 214 "VectorModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, run_width));
        }
    }
#line 234 "VectorModule.cs"
    if (((count) <= (run_width)))
    {
#line 235 "VectorModule.cs"
        return index_source;
    }
#line 236 "VectorModule.cs"
    int* source = index_source;
#line 237 "VectorModule.cs"
    int* target = index_target;
#line 238 "VectorModule.cs"
    {
#line 238 "VectorModule.cs"
        int width = run_width;
        while (true)
        {
#line 239 "VectorModule.cs"
            {
#line 240 "VectorModule.cs"
                int start = 0;
#line 241 "VectorModule.cs"
                while (true)
                {
                    if (!(((start) < (count))))
                        break;
#line 242 "VectorModule.cs"
                    {
#line 243 "VectorModule.cs"
                        int remaining = csharp2cuda_i32_sub(count, start);
#line 244 "VectorModule.cs"
                        int csharp2cuda_temp_13;
#line 244 "VectorModule.cs"
                        if (((width) < (remaining)))
                        {
#line 244 "VectorModule.cs"
                            csharp2cuda_temp_13 = csharp2cuda_i32_add(start, width);
                        }
                        else
                        {
#line 244 "VectorModule.cs"
                            csharp2cuda_temp_13 = count;
                        }
#line 244 "VectorModule.cs"
                        int middle = csharp2cuda_temp_13;
#line 245 "VectorModule.cs"
                        int csharp2cuda_temp_14;
#line 245 "VectorModule.cs"
                        if (((width) > (csharp2cuda_i32_sub(2147483647, width))))
                        {
#line 245 "VectorModule.cs"
                            csharp2cuda_temp_14 = 2147483647;
                        }
                        else
                        {
#line 245 "VectorModule.cs"
                            csharp2cuda_temp_14 = csharp2cuda_i32_add(width, width);
                        }
#line 245 "VectorModule.cs"
                        int pair_width = csharp2cuda_temp_14;
#line 246 "VectorModule.cs"
                        int csharp2cuda_temp_15;
#line 246 "VectorModule.cs"
                        if (((pair_width) < (remaining)))
                        {
#line 246 "VectorModule.cs"
                            csharp2cuda_temp_15 = csharp2cuda_i32_add(start, pair_width);
                        }
                        else
                        {
#line 246 "VectorModule.cs"
                            csharp2cuda_temp_15 = count;
                        }
#line 246 "VectorModule.cs"
                        int end = csharp2cuda_temp_15;
#line 247 "VectorModule.cs"
                        int left = start;
#line 248 "VectorModule.cs"
                        int right = middle;
#line 249 "VectorModule.cs"
                        int position = start;
#line 250 "VectorModule.cs"
                        while (true)
                        {
#line 250 "VectorModule.cs"
                            bool csharp2cuda_temp_16;
#line 250 "VectorModule.cs"
                            if (((left) < (middle)))
                            {
#line 250 "VectorModule.cs"
                                csharp2cuda_temp_16 = ((right) < (end));
                            }
                            else
                            {
#line 250 "VectorModule.cs"
                                csharp2cuda_temp_16 = false;
                            }
                            if (!(csharp2cuda_temp_16))
                                break;
#line 251 "VectorModule.cs"
                            {
#line 252 "VectorModule.cs"
                                int left_index = (source)[csharp2cuda_i32_mul(left, stride)];
#line 253 "VectorModule.cs"
                                int right_index = (source)[csharp2cuda_i32_mul(right, stride)];
#line 254 "VectorModule.cs"
                                bool csharp2cuda_temp_17;
#line 254 "VectorModule.cs"
                                if (descending)
                                {
#line 255 "VectorModule.cs"
                                    float csharp2cuda_temp_18 = (values)[right_index];
#line 255 "VectorModule.cs"
                                    float csharp2cuda_temp_19 = (values)[left_index];
#line 254 "VectorModule.cs"
                                    csharp2cuda_temp_17 = ((csharp2cuda_temp_18) > (csharp2cuda_temp_19));
                                }
                                else
                                {
#line 256 "VectorModule.cs"
                                    float csharp2cuda_temp_20 = (values)[right_index];
#line 256 "VectorModule.cs"
                                    float csharp2cuda_temp_21 = (values)[left_index];
#line 254 "VectorModule.cs"
                                    csharp2cuda_temp_17 = ((csharp2cuda_temp_20) < (csharp2cuda_temp_21));
                                }
#line 254 "VectorModule.cs"
                                bool take_right = csharp2cuda_temp_17;
#line 257 "VectorModule.cs"
#line 257 "VectorModule.cs"
                                int* csharp2cuda_temp_22 = &(position);
#line 257 "VectorModule.cs"
                                int csharp2cuda_temp_23 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_22));
#line 257 "VectorModule.cs"
                                int* csharp2cuda_temp_24 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_23, stride)]);
#line 257 "VectorModule.cs"
                                int csharp2cuda_temp_25;
#line 257 "VectorModule.cs"
                                if (take_right)
                                {
#line 258 "VectorModule.cs"
                                    int* csharp2cuda_temp_26 = &(right);
#line 258 "VectorModule.cs"
                                    int csharp2cuda_temp_27 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_26));
#line 257 "VectorModule.cs"
                                    csharp2cuda_temp_25 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_27, stride)];
                                }
                                else
                                {
#line 259 "VectorModule.cs"
                                    int* csharp2cuda_temp_28 = &(left);
#line 259 "VectorModule.cs"
                                    int csharp2cuda_temp_29 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
#line 257 "VectorModule.cs"
                                    csharp2cuda_temp_25 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_29, stride)];
                                }
                                (*(csharp2cuda_temp_24) = csharp2cuda_temp_25);
                            }
                        }
#line 261 "VectorModule.cs"
                        while (true)
                        {
                            if (!(((left) < (middle))))
                                break;
#line 262 "VectorModule.cs"
#line 262 "VectorModule.cs"
                            int* csharp2cuda_temp_30 = &(position);
#line 262 "VectorModule.cs"
                            int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 262 "VectorModule.cs"
                            int* csharp2cuda_temp_32 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_31, stride)]);
#line 262 "VectorModule.cs"
                            int* csharp2cuda_temp_33 = &(left);
#line 262 "VectorModule.cs"
                            int csharp2cuda_temp_34 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_33));
#line 262 "VectorModule.cs"
                            int csharp2cuda_temp_35 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_34, stride)];
                            (*(csharp2cuda_temp_32) = csharp2cuda_temp_35);
                        }
#line 263 "VectorModule.cs"
                        while (true)
                        {
                            if (!(((right) < (end))))
                                break;
#line 264 "VectorModule.cs"
#line 264 "VectorModule.cs"
                            int* csharp2cuda_temp_36 = &(position);
#line 264 "VectorModule.cs"
                            int csharp2cuda_temp_37 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_36));
#line 264 "VectorModule.cs"
                            int* csharp2cuda_temp_38 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_37, stride)]);
#line 264 "VectorModule.cs"
                            int* csharp2cuda_temp_39 = &(right);
#line 264 "VectorModule.cs"
                            int csharp2cuda_temp_40 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_39));
#line 264 "VectorModule.cs"
                            int csharp2cuda_temp_41 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_40, stride)];
                            (*(csharp2cuda_temp_38) = csharp2cuda_temp_41);
                        }
#line 265 "VectorModule.cs"
#line 265 "VectorModule.cs"
                        int* csharp2cuda_temp_42 = &(start);
                        (*(csharp2cuda_temp_42) = end);
                    }
                }
#line 267 "VectorModule.cs"
                int* sorted = target;
#line 268 "VectorModule.cs"
#line 268 "VectorModule.cs"
                int** csharp2cuda_temp_43 = &(target);
                (*(csharp2cuda_temp_43) = source);
#line 269 "VectorModule.cs"
#line 269 "VectorModule.cs"
                int** csharp2cuda_temp_44 = &(source);
                (*(csharp2cuda_temp_44) = sorted);
#line 270 "VectorModule.cs"
                if (((width) >= (csharp2cuda_i32_sub(count, width))))
                {
#line 271 "VectorModule.cs"
                    break;
                }
            }
#line 238 "VectorModule.cs"
            int* csharp2cuda_temp_11 = &(width);
#line 238 "VectorModule.cs"
            int csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
            (*(csharp2cuda_temp_11) = csharp2cuda_i32_add(csharp2cuda_temp_12, width));
        }
    }
#line 273 "VectorModule.cs"
    return source;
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

#line 279 "VectorModule.cs"
__device__ int* mathblocks_stable_pair_index_sort(
    const float* left_values,
    const float* right_values,
    int count,
    int* index_source,
    int* index_target,
    int stride)
#line 287 "VectorModule.cs"
{
#line 288 "VectorModule.cs"
    if (((count) <= (0)))
    {
#line 289 "VectorModule.cs"
        return index_source;
    }
#line 290 "VectorModule.cs"
    const int run_width = 8;
#line 291 "VectorModule.cs"
    {
#line 291 "VectorModule.cs"
        int chunk_start = 0;
        while (true)
        {
            if (!(((chunk_start) < (count))))
                break;
#line 292 "VectorModule.cs"
            {
#line 293 "VectorModule.cs"
                int csharp2cuda_temp_2;
#line 293 "VectorModule.cs"
                if (((csharp2cuda_i32_sub(count, chunk_start)) < (run_width)))
                {
#line 293 "VectorModule.cs"
                    csharp2cuda_temp_2 = count;
                }
                else
                {
#line 293 "VectorModule.cs"
                    csharp2cuda_temp_2 = csharp2cuda_i32_add(chunk_start, run_width);
                }
#line 293 "VectorModule.cs"
                int chunk_end = csharp2cuda_temp_2;
#line 294 "VectorModule.cs"
#line 294 "VectorModule.cs"
                int* csharp2cuda_temp_3 = &((index_source)[csharp2cuda_i32_mul(chunk_start, stride)]);
                (*(csharp2cuda_temp_3) = chunk_start);
#line 295 "VectorModule.cs"
                {
#line 295 "VectorModule.cs"
                    int index = csharp2cuda_i32_add(chunk_start, 1);
                    while (true)
                    {
                        if (!(((index) < (chunk_end))))
                            break;
#line 296 "VectorModule.cs"
                        {
#line 297 "VectorModule.cs"
                            float current_x = (left_values)[index];
#line 298 "VectorModule.cs"
                            float current_y = (right_values)[index];
#line 299 "VectorModule.cs"
                            int position = index;
#line 300 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((position) > (chunk_start))))
                                    break;
#line 301 "VectorModule.cs"
                                {
#line 302 "VectorModule.cs"
                                    int previous_index = (index_source)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
#line 303 "VectorModule.cs"
                                    float previous_x = (left_values)[previous_index];
#line 304 "VectorModule.cs"
#line 304 "VectorModule.cs"
                                    bool csharp2cuda_temp_5;
#line 304 "VectorModule.cs"
                                    if (!(((current_x) < (previous_x))))
                                    {
#line 304 "VectorModule.cs"
                                        bool csharp2cuda_temp_6;
#line 304 "VectorModule.cs"
                                        if (((current_x) == (previous_x)))
                                        {
#line 304 "VectorModule.cs"
                                            float csharp2cuda_temp_7 = (right_values)[previous_index];
#line 304 "VectorModule.cs"
                                            csharp2cuda_temp_6 = ((current_y) < (csharp2cuda_temp_7));
                                        }
                                        else
                                        {
#line 304 "VectorModule.cs"
                                            csharp2cuda_temp_6 = false;
                                        }
#line 304 "VectorModule.cs"
                                        csharp2cuda_temp_5 = csharp2cuda_temp_6;
                                    }
                                    else
                                    {
#line 304 "VectorModule.cs"
                                        csharp2cuda_temp_5 = true;
                                    }
                                    if (csharp2cuda_temp_5)
#line 305 "VectorModule.cs"
                                    {
#line 306 "VectorModule.cs"
#line 306 "VectorModule.cs"
                                        int* csharp2cuda_temp_8 = &((index_source)[csharp2cuda_i32_mul(position, stride)]);
                                        (*(csharp2cuda_temp_8) = previous_index);
#line 307 "VectorModule.cs"
#line 307 "VectorModule.cs"
                                        int* csharp2cuda_temp_9 = &(position);
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_9));
                                    }
                                    else
#line 310 "VectorModule.cs"
                                    {
#line 311 "VectorModule.cs"
                                        break;
                                    }
                                }
                            }
#line 314 "VectorModule.cs"
#line 314 "VectorModule.cs"
                            int* csharp2cuda_temp_10 = &((index_source)[csharp2cuda_i32_mul(position, stride)]);
                            (*(csharp2cuda_temp_10) = index);
                        }
#line 295 "VectorModule.cs"
                        int* csharp2cuda_temp_4 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
                    }
                }
            }
#line 291 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(chunk_start);
#line 291 "VectorModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, run_width));
        }
    }
#line 317 "VectorModule.cs"
    if (((count) <= (run_width)))
    {
#line 318 "VectorModule.cs"
        return index_source;
    }
#line 319 "VectorModule.cs"
    int* source = index_source;
#line 320 "VectorModule.cs"
    int* target = index_target;
#line 321 "VectorModule.cs"
    {
#line 321 "VectorModule.cs"
        int width = run_width;
        while (true)
        {
#line 322 "VectorModule.cs"
            {
#line 323 "VectorModule.cs"
                int start = 0;
#line 324 "VectorModule.cs"
                while (true)
                {
                    if (!(((start) < (count))))
                        break;
#line 325 "VectorModule.cs"
                    {
#line 326 "VectorModule.cs"
                        int remaining = csharp2cuda_i32_sub(count, start);
#line 327 "VectorModule.cs"
                        int csharp2cuda_temp_13;
#line 327 "VectorModule.cs"
                        if (((width) < (remaining)))
                        {
#line 327 "VectorModule.cs"
                            csharp2cuda_temp_13 = csharp2cuda_i32_add(start, width);
                        }
                        else
                        {
#line 327 "VectorModule.cs"
                            csharp2cuda_temp_13 = count;
                        }
#line 327 "VectorModule.cs"
                        int middle = csharp2cuda_temp_13;
#line 328 "VectorModule.cs"
                        int csharp2cuda_temp_14;
#line 328 "VectorModule.cs"
                        if (((width) > (csharp2cuda_i32_sub(2147483647, width))))
                        {
#line 328 "VectorModule.cs"
                            csharp2cuda_temp_14 = 2147483647;
                        }
                        else
                        {
#line 328 "VectorModule.cs"
                            csharp2cuda_temp_14 = csharp2cuda_i32_add(width, width);
                        }
#line 328 "VectorModule.cs"
                        int pair_width = csharp2cuda_temp_14;
#line 329 "VectorModule.cs"
                        int csharp2cuda_temp_15;
#line 329 "VectorModule.cs"
                        if (((pair_width) < (remaining)))
                        {
#line 329 "VectorModule.cs"
                            csharp2cuda_temp_15 = csharp2cuda_i32_add(start, pair_width);
                        }
                        else
                        {
#line 329 "VectorModule.cs"
                            csharp2cuda_temp_15 = count;
                        }
#line 329 "VectorModule.cs"
                        int end = csharp2cuda_temp_15;
#line 330 "VectorModule.cs"
                        int left = start;
#line 331 "VectorModule.cs"
                        int right = middle;
#line 332 "VectorModule.cs"
                        int position = start;
#line 333 "VectorModule.cs"
                        while (true)
                        {
#line 333 "VectorModule.cs"
                            bool csharp2cuda_temp_16;
#line 333 "VectorModule.cs"
                            if (((left) < (middle)))
                            {
#line 333 "VectorModule.cs"
                                csharp2cuda_temp_16 = ((right) < (end));
                            }
                            else
                            {
#line 333 "VectorModule.cs"
                                csharp2cuda_temp_16 = false;
                            }
                            if (!(csharp2cuda_temp_16))
                                break;
#line 334 "VectorModule.cs"
                            {
#line 335 "VectorModule.cs"
                                int left_index = (source)[csharp2cuda_i32_mul(left, stride)];
#line 336 "VectorModule.cs"
                                int right_index = (source)[csharp2cuda_i32_mul(right, stride)];
#line 337 "VectorModule.cs"
                                float left_x = (left_values)[left_index];
#line 338 "VectorModule.cs"
                                float right_x = (left_values)[right_index];
#line 339 "VectorModule.cs"
                                bool csharp2cuda_temp_17;
#line 339 "VectorModule.cs"
                                if (!(((right_x) < (left_x))))
                                {
#line 340 "VectorModule.cs"
                                    bool csharp2cuda_temp_18;
#line 340 "VectorModule.cs"
                                    if (((right_x) == (left_x)))
                                    {
#line 340 "VectorModule.cs"
                                        float csharp2cuda_temp_19 = (right_values)[right_index];
#line 340 "VectorModule.cs"
                                        float csharp2cuda_temp_20 = (right_values)[left_index];
#line 340 "VectorModule.cs"
                                        csharp2cuda_temp_18 = ((csharp2cuda_temp_19) < (csharp2cuda_temp_20));
                                    }
                                    else
                                    {
#line 340 "VectorModule.cs"
                                        csharp2cuda_temp_18 = false;
                                    }
#line 339 "VectorModule.cs"
                                    csharp2cuda_temp_17 = csharp2cuda_temp_18;
                                }
                                else
                                {
#line 339 "VectorModule.cs"
                                    csharp2cuda_temp_17 = true;
                                }
#line 339 "VectorModule.cs"
                                bool take_right = csharp2cuda_temp_17;
#line 341 "VectorModule.cs"
#line 341 "VectorModule.cs"
                                int* csharp2cuda_temp_21 = &(position);
#line 341 "VectorModule.cs"
                                int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 341 "VectorModule.cs"
                                int* csharp2cuda_temp_23 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_22, stride)]);
#line 341 "VectorModule.cs"
                                int csharp2cuda_temp_24;
#line 341 "VectorModule.cs"
                                if (take_right)
                                {
#line 342 "VectorModule.cs"
                                    int* csharp2cuda_temp_25 = &(right);
#line 342 "VectorModule.cs"
                                    int csharp2cuda_temp_26 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_25));
#line 341 "VectorModule.cs"
                                    csharp2cuda_temp_24 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_26, stride)];
                                }
                                else
                                {
#line 343 "VectorModule.cs"
                                    int* csharp2cuda_temp_27 = &(left);
#line 343 "VectorModule.cs"
                                    int csharp2cuda_temp_28 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 341 "VectorModule.cs"
                                    csharp2cuda_temp_24 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_28, stride)];
                                }
                                (*(csharp2cuda_temp_23) = csharp2cuda_temp_24);
                            }
                        }
#line 345 "VectorModule.cs"
                        while (true)
                        {
                            if (!(((left) < (middle))))
                                break;
#line 346 "VectorModule.cs"
#line 346 "VectorModule.cs"
                            int* csharp2cuda_temp_29 = &(position);
#line 346 "VectorModule.cs"
                            int csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
#line 346 "VectorModule.cs"
                            int* csharp2cuda_temp_31 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_30, stride)]);
#line 346 "VectorModule.cs"
                            int* csharp2cuda_temp_32 = &(left);
#line 346 "VectorModule.cs"
                            int csharp2cuda_temp_33 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_32));
#line 346 "VectorModule.cs"
                            int csharp2cuda_temp_34 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_33, stride)];
                            (*(csharp2cuda_temp_31) = csharp2cuda_temp_34);
                        }
#line 347 "VectorModule.cs"
                        while (true)
                        {
                            if (!(((right) < (end))))
                                break;
#line 348 "VectorModule.cs"
#line 348 "VectorModule.cs"
                            int* csharp2cuda_temp_35 = &(position);
#line 348 "VectorModule.cs"
                            int csharp2cuda_temp_36 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
#line 348 "VectorModule.cs"
                            int* csharp2cuda_temp_37 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_36, stride)]);
#line 348 "VectorModule.cs"
                            int* csharp2cuda_temp_38 = &(right);
#line 348 "VectorModule.cs"
                            int csharp2cuda_temp_39 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
#line 348 "VectorModule.cs"
                            int csharp2cuda_temp_40 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_39, stride)];
                            (*(csharp2cuda_temp_37) = csharp2cuda_temp_40);
                        }
#line 349 "VectorModule.cs"
#line 349 "VectorModule.cs"
                        int* csharp2cuda_temp_41 = &(start);
                        (*(csharp2cuda_temp_41) = end);
                    }
                }
#line 351 "VectorModule.cs"
                int* sorted = target;
#line 352 "VectorModule.cs"
#line 352 "VectorModule.cs"
                int** csharp2cuda_temp_42 = &(target);
                (*(csharp2cuda_temp_42) = source);
#line 353 "VectorModule.cs"
#line 353 "VectorModule.cs"
                int** csharp2cuda_temp_43 = &(source);
                (*(csharp2cuda_temp_43) = sorted);
#line 354 "VectorModule.cs"
                if (((width) >= (csharp2cuda_i32_sub(count, width))))
                {
#line 355 "VectorModule.cs"
                    break;
                }
            }
#line 321 "VectorModule.cs"
            int* csharp2cuda_temp_11 = &(width);
#line 321 "VectorModule.cs"
            int csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
            (*(csharp2cuda_temp_11) = csharp2cuda_i32_add(csharp2cuda_temp_12, width));
        }
    }
#line 357 "VectorModule.cs"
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

#line 494 "VectorModule.cs"
__device__ bool mathblocks_vector_arg_extreme_value(
    const float* values,
    int count,
    bool maximum,
    float* value)
#line 500 "VectorModule.cs"
{
#line 501 "VectorModule.cs"
    if (((count) <= (0)))
    {
#line 502 "VectorModule.cs"
        return false;
    }
#line 503 "VectorModule.cs"
    int selected = 0;
#line 504 "VectorModule.cs"
    {
#line 504 "VectorModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 505 "VectorModule.cs"
#line 505 "VectorModule.cs"
            bool csharp2cuda_temp_1;
#line 505 "VectorModule.cs"
            if (maximum)
            {
#line 505 "VectorModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
#line 505 "VectorModule.cs"
                float csharp2cuda_temp_3 = (values)[selected];
#line 505 "VectorModule.cs"
                csharp2cuda_temp_1 = ((csharp2cuda_temp_2) > (csharp2cuda_temp_3));
            }
            else
            {
#line 505 "VectorModule.cs"
                float csharp2cuda_temp_4 = (values)[index];
#line 505 "VectorModule.cs"
                float csharp2cuda_temp_5 = (values)[selected];
#line 505 "VectorModule.cs"
                csharp2cuda_temp_1 = ((csharp2cuda_temp_4) < (csharp2cuda_temp_5));
            }
            if (csharp2cuda_temp_1)
            {
#line 505 "VectorModule.cs"
#line 505 "VectorModule.cs"
                int* csharp2cuda_temp_6 = &(selected);
                (*(csharp2cuda_temp_6) = index);
            }
#line 504 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 506 "VectorModule.cs"
#line 506 "VectorModule.cs"
    float* csharp2cuda_temp_7 = value;
    (*(csharp2cuda_temp_7) = ((float)(selected)));
#line 507 "VectorModule.cs"
    return true;
}

#line 1170 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 1176 "VectorModule.cs"
{
#line 1177 "VectorModule.cs"
    mathblocks_vector_phase(opcode, inputs, input_count, output, 0, threadIdx.x, blockDim.x);
}

#line 471 "VectorModule.cs"
__device__ bool mathblocks_vector_geometric_mean_value(
    const float* values,
    int count,
    float* logarithms,
    float* value)
#line 477 "VectorModule.cs"
{
#line 478 "VectorModule.cs"
    if (((count) <= (0)))
    {
#line 479 "VectorModule.cs"
        return false;
    }
#line 480 "VectorModule.cs"
    bool finite = true;
#line 481 "VectorModule.cs"
    {
#line 481 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 482 "VectorModule.cs"
            {
#line 483 "VectorModule.cs"
#line 483 "VectorModule.cs"
                float* csharp2cuda_temp_1 = &((logarithms)[index]);
#line 483 "VectorModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
                (*(csharp2cuda_temp_1) = mathblocks_natural_logarithm(csharp2cuda_temp_2));
#line 484 "VectorModule.cs"
#line 484 "VectorModule.cs"
                float csharp2cuda_temp_3 = (logarithms)[index];
                if ((!(isfinite(csharp2cuda_temp_3))))
                {
#line 485 "VectorModule.cs"
#line 485 "VectorModule.cs"
                    bool* csharp2cuda_temp_4 = &(finite);
                    (*(csharp2cuda_temp_4) = false);
                }
            }
#line 481 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 487 "VectorModule.cs"
    if ((!(finite)))
    {
#line 488 "VectorModule.cs"
        return false;
    }
#line 489 "VectorModule.cs"
#line 489 "VectorModule.cs"
    float* csharp2cuda_temp_5 = value;
#line 489 "VectorModule.cs"
    float csharp2cuda_temp_6 = mathblocks_compensated_sum(logarithms, count);
#line 489 "VectorModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(csharp2cuda_temp_6, ((float)(count)));
    (*(csharp2cuda_temp_5) = mathblocks_exponential(csharp2cuda_temp_7));
#line 490 "VectorModule.cs"
#line 490 "VectorModule.cs"
    float csharp2cuda_temp_8 = *(value);
    return isfinite(csharp2cuda_temp_8);
}

#line 571 "VectorModule.cs"
__device__ void mathblocks_vector_phase(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int phase,
    int row_start,
    int row_stride)
#line 580 "VectorModule.cs"
{
#line 586 "VectorModule.cs"
    bool csharp2cuda_temp_0;
#line 586 "VectorModule.cs"
    if (!(((phase) == (0))))
    {
#line 586 "VectorModule.cs"
        csharp2cuda_temp_0 = ((phase) == (1));
    }
    else
    {
#line 586 "VectorModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 586 "VectorModule.cs"
    int csharp2cuda_temp_1;
#line 586 "VectorModule.cs"
    if (csharp2cuda_temp_0)
    {
#line 586 "VectorModule.cs"
        csharp2cuda_temp_1 = threadIdx.x;
    }
    else
    {
#line 586 "VectorModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_neg(1);
    }
#line 586 "VectorModule.cs"
    int thread = csharp2cuda_temp_1;
#line 587 "VectorModule.cs"
    int row = row_start;
#line 588 "VectorModule.cs"
    int threads = row_stride;
#line 589 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 589 "VectorModule.cs"
    if (((input_count) > (0)))
    {
#line 589 "VectorModule.cs"
        csharp2cuda_temp_2 = (inputs)[0];
    }
    else
    {
#line 589 "VectorModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 589 "VectorModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_2;
#line 590 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_3;
#line 590 "VectorModule.cs"
    if (((input_count) > (1)))
    {
#line 590 "VectorModule.cs"
        csharp2cuda_temp_3 = (inputs)[1];
    }
    else
    {
#line 590 "VectorModule.cs"
        csharp2cuda_temp_3 = ((MathBlockSlot*)(nullptr));
    }
#line 590 "VectorModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_3;
#line 591 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_4;
#line 591 "VectorModule.cs"
    if (((input_count) > (2)))
    {
#line 591 "VectorModule.cs"
        csharp2cuda_temp_4 = (inputs)[2];
    }
    else
    {
#line 591 "VectorModule.cs"
        csharp2cuda_temp_4 = ((MathBlockSlot*)(nullptr));
    }
#line 591 "VectorModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_4;
#line 593 "VectorModule.cs"
    if (((thread) == (0)))
#line 594 "VectorModule.cs"
    {
#line 595 "VectorModule.cs"
#line 595 "VectorModule.cs"
        float* csharp2cuda_temp_5 = &((output)->scalar_value);
        (*(csharp2cuda_temp_5) = 0.0f);
#line 596 "VectorModule.cs"
#line 596 "VectorModule.cs"
        int* csharp2cuda_temp_6 = &((output)->boolean_value);
        (*(csharp2cuda_temp_6) = 0);
#line 597 "VectorModule.cs"
#line 597 "VectorModule.cs"
        int* csharp2cuda_temp_7 = &((output)->rows);
        (*(csharp2cuda_temp_7) = 0);
#line 598 "VectorModule.cs"
#line 598 "VectorModule.cs"
        int* csharp2cuda_temp_8 = &((output)->columns);
        (*(csharp2cuda_temp_8) = 0);
#line 599 "VectorModule.cs"
#line 599 "VectorModule.cs"
        int* csharp2cuda_temp_9 = &((output)->count);
        (*(csharp2cuda_temp_9) = 0);
#line 600 "VectorModule.cs"
#line 600 "VectorModule.cs"
        int* csharp2cuda_temp_10 = &((output)->valid);
#line 600 "VectorModule.cs"
        bool csharp2cuda_temp_11;
#line 600 "VectorModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 600 "VectorModule.cs"
            csharp2cuda_temp_11 = (first)->valid;
        }
        else
        {
#line 600 "VectorModule.cs"
            csharp2cuda_temp_11 = true;
        }
        (*(csharp2cuda_temp_10) = csharp2cuda_temp_11);
#line 601 "VectorModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 602 "VectorModule.cs"
#line 602 "VectorModule.cs"
            int* csharp2cuda_temp_12 = &((output)->valid);
#line 602 "VectorModule.cs"
            bool csharp2cuda_temp_13 = (output)->valid;
#line 602 "VectorModule.cs"
            bool csharp2cuda_temp_14;
#line 602 "VectorModule.cs"
            if (csharp2cuda_temp_13)
            {
#line 602 "VectorModule.cs"
                csharp2cuda_temp_14 = (second)->valid;
            }
            else
            {
#line 602 "VectorModule.cs"
                csharp2cuda_temp_14 = false;
            }
            (*(csharp2cuda_temp_12) = csharp2cuda_temp_14);
        }
#line 603 "VectorModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 604 "VectorModule.cs"
#line 604 "VectorModule.cs"
            int* csharp2cuda_temp_15 = &((output)->valid);
#line 604 "VectorModule.cs"
            bool csharp2cuda_temp_16 = (output)->valid;
#line 604 "VectorModule.cs"
            bool csharp2cuda_temp_17;
#line 604 "VectorModule.cs"
            if (csharp2cuda_temp_16)
            {
#line 604 "VectorModule.cs"
                csharp2cuda_temp_17 = (third)->valid;
            }
            else
            {
#line 604 "VectorModule.cs"
                csharp2cuda_temp_17 = false;
            }
            (*(csharp2cuda_temp_15) = csharp2cuda_temp_17);
        }
    }
#line 606 "VectorModule.cs"
    mathblocks_vector_sync(phase);
#line 607 "VectorModule.cs"
#line 607 "VectorModule.cs"
    bool csharp2cuda_temp_18 = (output)->valid;
    if ((!(csharp2cuda_temp_18)))
    {
#line 608 "VectorModule.cs"
        return;
    }
#line 612 "VectorModule.cs"
    int csharp2cuda_temp_19;
#line 612 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 612 "VectorModule.cs"
        csharp2cuda_temp_19 = 0;
    }
    else
    {
#line 612 "VectorModule.cs"
        csharp2cuda_temp_19 = (first)->count;
    }
#line 612 "VectorModule.cs"
    int first_count = csharp2cuda_temp_19;
#line 613 "VectorModule.cs"
    int csharp2cuda_temp_20;
#line 613 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 613 "VectorModule.cs"
        csharp2cuda_temp_20 = 0;
    }
    else
    {
#line 613 "VectorModule.cs"
        csharp2cuda_temp_20 = (second)->count;
    }
#line 613 "VectorModule.cs"
    int second_count = csharp2cuda_temp_20;
#line 614 "VectorModule.cs"
    float csharp2cuda_temp_21;
#line 614 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 614 "VectorModule.cs"
        csharp2cuda_temp_21 = 0.0f;
    }
    else
    {
#line 614 "VectorModule.cs"
        csharp2cuda_temp_21 = (first)->scalar_value;
    }
#line 614 "VectorModule.cs"
    float first_scalar = csharp2cuda_temp_21;
#line 615 "VectorModule.cs"
    float csharp2cuda_temp_22;
#line 615 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 615 "VectorModule.cs"
        csharp2cuda_temp_22 = 0.0f;
    }
    else
    {
#line 615 "VectorModule.cs"
        csharp2cuda_temp_22 = (second)->scalar_value;
    }
#line 615 "VectorModule.cs"
    float second_scalar = csharp2cuda_temp_22;
#line 616 "VectorModule.cs"
    float* csharp2cuda_temp_23;
#line 616 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 616 "VectorModule.cs"
        csharp2cuda_temp_23 = ((float*)(nullptr));
    }
    else
    {
#line 616 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_24 = (first)->data_pointer;
#line 616 "VectorModule.cs"
        csharp2cuda_temp_23 = ((float*)(csharp2cuda_temp_24));
    }
#line 616 "VectorModule.cs"
    const float* a = csharp2cuda_temp_23;
#line 617 "VectorModule.cs"
    float* csharp2cuda_temp_25;
#line 617 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 617 "VectorModule.cs"
        csharp2cuda_temp_25 = ((float*)(nullptr));
    }
    else
    {
#line 617 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_26 = (second)->data_pointer;
#line 617 "VectorModule.cs"
        csharp2cuda_temp_25 = ((float*)(csharp2cuda_temp_26));
    }
#line 617 "VectorModule.cs"
    const float* b = csharp2cuda_temp_25;
#line 618 "VectorModule.cs"
    float* csharp2cuda_temp_27;
#line 618 "VectorModule.cs"
    if (((((void*)(third))) == (((void*)(nullptr)))))
    {
#line 618 "VectorModule.cs"
        csharp2cuda_temp_27 = ((float*)(nullptr));
    }
    else
    {
#line 618 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_28 = (third)->data_pointer;
#line 618 "VectorModule.cs"
        csharp2cuda_temp_27 = ((float*)(csharp2cuda_temp_28));
    }
#line 618 "VectorModule.cs"
    const float* c = csharp2cuda_temp_27;
#line 619 "VectorModule.cs"
    int* csharp2cuda_temp_29;
#line 619 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 619 "VectorModule.cs"
        csharp2cuda_temp_29 = ((int*)(nullptr));
    }
    else
    {
#line 619 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_30 = (first)->data_pointer;
#line 619 "VectorModule.cs"
        csharp2cuda_temp_29 = ((int*)(csharp2cuda_temp_30));
    }
#line 619 "VectorModule.cs"
    const int* boolean_a = csharp2cuda_temp_29;
#line 620 "VectorModule.cs"
    int* csharp2cuda_temp_31;
#line 620 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 620 "VectorModule.cs"
        csharp2cuda_temp_31 = ((int*)(nullptr));
    }
    else
    {
#line 620 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_32 = (second)->data_pointer;
#line 620 "VectorModule.cs"
        csharp2cuda_temp_31 = ((int*)(csharp2cuda_temp_32));
    }
#line 620 "VectorModule.cs"
    const int* boolean_b = csharp2cuda_temp_31;
#line 621 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_33 = (output)->data_pointer;
#line 621 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_34;
#line 621 "VectorModule.cs"
    if (((csharp2cuda_temp_33) != (((unsigned long long)(0)))))
    {
#line 621 "VectorModule.cs"
        csharp2cuda_temp_34 = (output)->data_pointer;
    }
    else
    {
#line 621 "VectorModule.cs"
        csharp2cuda_temp_34 = (output)->scratch_pointer;
    }
#line 621 "VectorModule.cs"
    float* result = ((float*)(csharp2cuda_temp_34));
#line 624 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_35 = (output)->data_pointer;
#line 624 "VectorModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_35));
#line 626 "VectorModule.cs"
    switch (opcode)
    {
#line 628 "VectorModule.cs"
        case 0:
#line 629 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 629 "VectorModule.cs"
#line 629 "VectorModule.cs"
                int csharp2cuda_temp_36 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_36);
            }
#line 630 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 631 "VectorModule.cs"
            {
#line 631 "VectorModule.cs"
                bool csharp2cuda_temp_37 = (output)->valid;
#line 631 "VectorModule.cs"
                int csharp2cuda_temp_38;
#line 631 "VectorModule.cs"
                if (csharp2cuda_temp_37)
                {
#line 631 "VectorModule.cs"
                    csharp2cuda_temp_38 = row;
                }
                else
                {
#line 631 "VectorModule.cs"
                    csharp2cuda_temp_38 = 2147483647;
                }
#line 631 "VectorModule.cs"
                int index = csharp2cuda_temp_38;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 632 "VectorModule.cs"
                    {
#line 635 "VectorModule.cs"
                        float csharp2cuda_temp_41 = (a)[index];
#line 635 "VectorModule.cs"
                        float value = fabsf(csharp2cuda_temp_41);
#line 636 "VectorModule.cs"
#line 636 "VectorModule.cs"
                        float* csharp2cuda_temp_42 = &((result)[index]);
                        (*(csharp2cuda_temp_42) = value);
#line 637 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 637 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 631 "VectorModule.cs"
                    int* csharp2cuda_temp_39 = &(index);
#line 631 "VectorModule.cs"
                    int csharp2cuda_temp_40 = *(csharp2cuda_temp_39);
                    (*(csharp2cuda_temp_39) = csharp2cuda_i32_add(csharp2cuda_temp_40, threads));
                }
            }
#line 639 "VectorModule.cs"
            break;
#line 640 "VectorModule.cs"
        case 1:
#line 641 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 641 "VectorModule.cs"
#line 641 "VectorModule.cs"
                int csharp2cuda_temp_43 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_43);
            }
#line 642 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 643 "VectorModule.cs"
            {
#line 643 "VectorModule.cs"
                bool csharp2cuda_temp_44 = (output)->valid;
#line 643 "VectorModule.cs"
                int csharp2cuda_temp_45;
#line 643 "VectorModule.cs"
                if (csharp2cuda_temp_44)
                {
#line 643 "VectorModule.cs"
                    csharp2cuda_temp_45 = row;
                }
                else
                {
#line 643 "VectorModule.cs"
                    csharp2cuda_temp_45 = 2147483647;
                }
#line 643 "VectorModule.cs"
                int index = csharp2cuda_temp_45;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 644 "VectorModule.cs"
                    {
#line 645 "VectorModule.cs"
#line 645 "VectorModule.cs"
                        float* csharp2cuda_temp_48 = &((result)[index]);
#line 645 "VectorModule.cs"
                        float csharp2cuda_temp_49 = (a)[index];
                        (*(csharp2cuda_temp_48) = __fadd_rn(csharp2cuda_temp_49, second_scalar));
#line 646 "VectorModule.cs"
#line 646 "VectorModule.cs"
                        float csharp2cuda_temp_50 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_50))))
                        {
#line 646 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 643 "VectorModule.cs"
                    int* csharp2cuda_temp_46 = &(index);
#line 643 "VectorModule.cs"
                    int csharp2cuda_temp_47 = *(csharp2cuda_temp_46);
                    (*(csharp2cuda_temp_46) = csharp2cuda_i32_add(csharp2cuda_temp_47, threads));
                }
            }
#line 648 "VectorModule.cs"
            break;
#line 649 "VectorModule.cs"
        case 2:
        case 9:
        case 26:
        case 47:
#line 653 "VectorModule.cs"
            if (((thread) == (0)))
#line 654 "VectorModule.cs"
            {
#line 655 "VectorModule.cs"
#line 655 "VectorModule.cs"
                int csharp2cuda_temp_51 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_51);
#line 656 "VectorModule.cs"
#line 656 "VectorModule.cs"
                int csharp2cuda_temp_52 = (first)->count;
#line 656 "VectorModule.cs"
                int csharp2cuda_temp_53 = (second)->count;
                if (((csharp2cuda_temp_52) != (csharp2cuda_temp_53)))
                {
#line 656 "VectorModule.cs"
#line 656 "VectorModule.cs"
                    int* csharp2cuda_temp_54 = &((output)->valid);
                    (*(csharp2cuda_temp_54) = 0);
                }
            }
#line 658 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 659 "VectorModule.cs"
            {
#line 659 "VectorModule.cs"
                bool csharp2cuda_temp_55 = (output)->valid;
#line 659 "VectorModule.cs"
                int csharp2cuda_temp_56;
#line 659 "VectorModule.cs"
                if (csharp2cuda_temp_55)
                {
#line 659 "VectorModule.cs"
                    csharp2cuda_temp_56 = row;
                }
                else
                {
#line 659 "VectorModule.cs"
                    csharp2cuda_temp_56 = 2147483647;
                }
#line 659 "VectorModule.cs"
                int index = csharp2cuda_temp_56;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 660 "VectorModule.cs"
                    {
#line 661 "VectorModule.cs"
                        float csharp2cuda_temp_59;
#line 661 "VectorModule.cs"
                        if (((opcode) == (2)))
                        {
#line 661 "VectorModule.cs"
                            float csharp2cuda_temp_60 = (a)[index];
#line 661 "VectorModule.cs"
                            float csharp2cuda_temp_61 = (b)[index];
#line 661 "VectorModule.cs"
                            csharp2cuda_temp_59 = __fadd_rn(csharp2cuda_temp_60, csharp2cuda_temp_61);
                        }
                        else
                        {
#line 662 "VectorModule.cs"
                            float csharp2cuda_temp_62;
#line 662 "VectorModule.cs"
                            if (((opcode) == (9)))
                            {
#line 662 "VectorModule.cs"
                                float csharp2cuda_temp_63 = (a)[index];
#line 662 "VectorModule.cs"
                                float csharp2cuda_temp_64 = (b)[index];
#line 662 "VectorModule.cs"
                                csharp2cuda_temp_62 = __fdiv_rn(csharp2cuda_temp_63, csharp2cuda_temp_64);
                            }
                            else
                            {
#line 663 "VectorModule.cs"
                                float csharp2cuda_temp_65;
#line 663 "VectorModule.cs"
                                if (((opcode) == (26)))
                                {
#line 663 "VectorModule.cs"
                                    float csharp2cuda_temp_66 = (a)[index];
#line 663 "VectorModule.cs"
                                    float csharp2cuda_temp_67 = (b)[index];
#line 663 "VectorModule.cs"
                                    csharp2cuda_temp_65 = __fmul_rn(csharp2cuda_temp_66, csharp2cuda_temp_67);
                                }
                                else
                                {
#line 664 "VectorModule.cs"
                                    float csharp2cuda_temp_68 = (a)[index];
#line 664 "VectorModule.cs"
                                    float csharp2cuda_temp_69 = (b)[index];
#line 663 "VectorModule.cs"
                                    csharp2cuda_temp_65 = __fsub_rn(csharp2cuda_temp_68, csharp2cuda_temp_69);
                                }
#line 662 "VectorModule.cs"
                                csharp2cuda_temp_62 = csharp2cuda_temp_65;
                            }
#line 661 "VectorModule.cs"
                            csharp2cuda_temp_59 = csharp2cuda_temp_62;
                        }
#line 661 "VectorModule.cs"
                        float value = csharp2cuda_temp_59;
#line 665 "VectorModule.cs"
#line 665 "VectorModule.cs"
                        float* csharp2cuda_temp_70 = &((result)[index]);
                        (*(csharp2cuda_temp_70) = value);
#line 668 "VectorModule.cs"
#line 668 "VectorModule.cs"
                        bool csharp2cuda_temp_71;
#line 668 "VectorModule.cs"
                        if (((opcode) == (9)))
                        {
#line 668 "VectorModule.cs"
                            float csharp2cuda_temp_72 = (b)[index];
#line 668 "VectorModule.cs"
                            csharp2cuda_temp_71 = (!(isfinite(csharp2cuda_temp_72)));
                        }
                        else
                        {
#line 668 "VectorModule.cs"
                            csharp2cuda_temp_71 = false;
                        }
#line 668 "VectorModule.cs"
                        bool csharp2cuda_temp_73;
#line 668 "VectorModule.cs"
                        if (!(csharp2cuda_temp_71))
                        {
#line 668 "VectorModule.cs"
                            csharp2cuda_temp_73 = (!(isfinite(value)));
                        }
                        else
                        {
#line 668 "VectorModule.cs"
                            csharp2cuda_temp_73 = true;
                        }
                        if (csharp2cuda_temp_73)
                        {
#line 669 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 659 "VectorModule.cs"
                    int* csharp2cuda_temp_57 = &(index);
#line 659 "VectorModule.cs"
                    int csharp2cuda_temp_58 = *(csharp2cuda_temp_57);
                    (*(csharp2cuda_temp_57) = csharp2cuda_i32_add(csharp2cuda_temp_58, threads));
                }
            }
#line 671 "VectorModule.cs"
            break;
#line 672 "VectorModule.cs"
        case 3:
#line 673 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 673 "VectorModule.cs"
#line 673 "VectorModule.cs"
                int csharp2cuda_temp_74 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_74, 1));
            }
#line 674 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 675 "VectorModule.cs"
            {
#line 675 "VectorModule.cs"
                bool csharp2cuda_temp_75 = (output)->valid;
#line 675 "VectorModule.cs"
                int csharp2cuda_temp_76;
#line 675 "VectorModule.cs"
                if (csharp2cuda_temp_75)
                {
#line 675 "VectorModule.cs"
                    csharp2cuda_temp_76 = row;
                }
                else
                {
#line 675 "VectorModule.cs"
                    csharp2cuda_temp_76 = 2147483647;
                }
#line 675 "VectorModule.cs"
                int index = csharp2cuda_temp_76;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 676 "VectorModule.cs"
                    {
#line 677 "VectorModule.cs"
#line 677 "VectorModule.cs"
                        float* csharp2cuda_temp_79 = &((result)[index]);
#line 677 "VectorModule.cs"
                        float csharp2cuda_temp_80 = (a)[index];
                        (*(csharp2cuda_temp_79) = csharp2cuda_temp_80);
#line 678 "VectorModule.cs"
#line 678 "VectorModule.cs"
                        float csharp2cuda_temp_81 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_81))))
                        {
#line 678 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 675 "VectorModule.cs"
                    int* csharp2cuda_temp_77 = &(index);
#line 675 "VectorModule.cs"
                    int csharp2cuda_temp_78 = *(csharp2cuda_temp_77);
                    (*(csharp2cuda_temp_77) = csharp2cuda_i32_add(csharp2cuda_temp_78, threads));
                }
            }
#line 680 "VectorModule.cs"
#line 680 "VectorModule.cs"
            bool csharp2cuda_temp_82;
#line 680 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 680 "VectorModule.cs"
                csharp2cuda_temp_82 = (output)->valid;
            }
            else
            {
#line 680 "VectorModule.cs"
                csharp2cuda_temp_82 = false;
            }
            if (csharp2cuda_temp_82)
#line 681 "VectorModule.cs"
            {
#line 682 "VectorModule.cs"
#line 682 "VectorModule.cs"
                int csharp2cuda_temp_83 = (first)->count;
#line 682 "VectorModule.cs"
                float* csharp2cuda_temp_84 = &((result)[csharp2cuda_temp_83]);
#line 682 "VectorModule.cs"
                float csharp2cuda_temp_85 = (second)->scalar_value;
                (*(csharp2cuda_temp_84) = csharp2cuda_temp_85);
#line 683 "VectorModule.cs"
#line 683 "VectorModule.cs"
                float csharp2cuda_temp_86 = (second)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_86))))
                {
#line 683 "VectorModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 685 "VectorModule.cs"
            break;
#line 686 "VectorModule.cs"
        case 4:
        case 5:
#line 688 "VectorModule.cs"
#line 688 "VectorModule.cs"
            bool csharp2cuda_temp_87;
#line 688 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 689 "VectorModule.cs"
                int csharp2cuda_temp_88 = (first)->count;
#line 689 "VectorModule.cs"
                float* csharp2cuda_temp_89 = &((output)->scalar_value);
#line 689 "VectorModule.cs"
                bool csharp2cuda_temp_90 = mathblocks_vector_arg_extreme_value(a, csharp2cuda_temp_88, ((opcode) == (4)), csharp2cuda_temp_89);
#line 688 "VectorModule.cs"
                csharp2cuda_temp_87 = (!(csharp2cuda_temp_90));
            }
            else
            {
#line 688 "VectorModule.cs"
                csharp2cuda_temp_87 = false;
            }
            if (csharp2cuda_temp_87)
            {
#line 690 "VectorModule.cs"
#line 690 "VectorModule.cs"
                int* csharp2cuda_temp_91 = &((output)->valid);
                (*(csharp2cuda_temp_91) = 0);
            }
#line 691 "VectorModule.cs"
            break;
#line 692 "VectorModule.cs"
        case 6:
#line 693 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 693 "VectorModule.cs"
#line 693 "VectorModule.cs"
                int csharp2cuda_temp_92 = (first)->count;
#line 693 "VectorModule.cs"
                int csharp2cuda_temp_93 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_92, csharp2cuda_temp_93));
            }
#line 694 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 695 "VectorModule.cs"
            {
#line 695 "VectorModule.cs"
                bool csharp2cuda_temp_94 = (output)->valid;
#line 695 "VectorModule.cs"
                int csharp2cuda_temp_95;
#line 695 "VectorModule.cs"
                if (csharp2cuda_temp_94)
                {
#line 695 "VectorModule.cs"
                    csharp2cuda_temp_95 = row;
                }
                else
                {
#line 695 "VectorModule.cs"
                    csharp2cuda_temp_95 = 2147483647;
                }
#line 695 "VectorModule.cs"
                int index = csharp2cuda_temp_95;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 696 "VectorModule.cs"
                    {
#line 697 "VectorModule.cs"
#line 697 "VectorModule.cs"
                        float* csharp2cuda_temp_98 = &((result)[index]);
#line 697 "VectorModule.cs"
                        float csharp2cuda_temp_99 = (a)[index];
                        (*(csharp2cuda_temp_98) = csharp2cuda_temp_99);
#line 698 "VectorModule.cs"
#line 698 "VectorModule.cs"
                        float csharp2cuda_temp_100 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_100))))
                        {
#line 698 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 695 "VectorModule.cs"
                    int* csharp2cuda_temp_96 = &(index);
#line 695 "VectorModule.cs"
                    int csharp2cuda_temp_97 = *(csharp2cuda_temp_96);
                    (*(csharp2cuda_temp_96) = csharp2cuda_i32_add(csharp2cuda_temp_97, threads));
                }
            }
#line 700 "VectorModule.cs"
            {
#line 700 "VectorModule.cs"
                bool csharp2cuda_temp_101 = (output)->valid;
#line 700 "VectorModule.cs"
                int csharp2cuda_temp_102;
#line 700 "VectorModule.cs"
                if (csharp2cuda_temp_101)
                {
#line 700 "VectorModule.cs"
                    csharp2cuda_temp_102 = row;
                }
                else
                {
#line 700 "VectorModule.cs"
                    csharp2cuda_temp_102 = 2147483647;
                }
#line 700 "VectorModule.cs"
                int index = csharp2cuda_temp_102;
                while (true)
                {
                    if (!(((index) < (second_count))))
                        break;
#line 701 "VectorModule.cs"
                    {
#line 702 "VectorModule.cs"
#line 702 "VectorModule.cs"
                        float* csharp2cuda_temp_105 = &((result)[csharp2cuda_i32_add(first_count, index)]);
#line 702 "VectorModule.cs"
                        float csharp2cuda_temp_106 = (b)[index];
                        (*(csharp2cuda_temp_105) = csharp2cuda_temp_106);
#line 703 "VectorModule.cs"
#line 703 "VectorModule.cs"
                        float csharp2cuda_temp_107 = (b)[index];
                        if ((!(isfinite(csharp2cuda_temp_107))))
                        {
#line 703 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 700 "VectorModule.cs"
                    int* csharp2cuda_temp_103 = &(index);
#line 700 "VectorModule.cs"
                    int csharp2cuda_temp_104 = *(csharp2cuda_temp_103);
                    (*(csharp2cuda_temp_103) = csharp2cuda_i32_add(csharp2cuda_temp_104, threads));
                }
            }
#line 705 "VectorModule.cs"
            break;
#line 706 "VectorModule.cs"
        case 7:
#line 707 "VectorModule.cs"
            if (((thread) == (0)))
#line 708 "VectorModule.cs"
            {
#line 709 "VectorModule.cs"
#line 709 "VectorModule.cs"
                int csharp2cuda_temp_108 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_108);
#line 710 "VectorModule.cs"
                float product = 1.0f;
#line 711 "VectorModule.cs"
                {
#line 711 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 711 "VectorModule.cs"
                        bool csharp2cuda_temp_110 = (output)->valid;
#line 711 "VectorModule.cs"
                        bool csharp2cuda_temp_111;
#line 711 "VectorModule.cs"
                        if (csharp2cuda_temp_110)
                        {
#line 711 "VectorModule.cs"
                            int csharp2cuda_temp_112 = (first)->count;
#line 711 "VectorModule.cs"
                            csharp2cuda_temp_111 = ((index) < (csharp2cuda_temp_112));
                        }
                        else
                        {
#line 711 "VectorModule.cs"
                            csharp2cuda_temp_111 = false;
                        }
                        if (!(csharp2cuda_temp_111))
                            break;
#line 712 "VectorModule.cs"
                        {
#line 713 "VectorModule.cs"
#line 713 "VectorModule.cs"
                            float* csharp2cuda_temp_113 = &(product);
#line 713 "VectorModule.cs"
                            float csharp2cuda_temp_114 = *(csharp2cuda_temp_113);
#line 713 "VectorModule.cs"
                            float csharp2cuda_temp_115 = (a)[index];
                            (*(csharp2cuda_temp_113) = __fmul_rn(csharp2cuda_temp_114, csharp2cuda_temp_115));
#line 714 "VectorModule.cs"
#line 714 "VectorModule.cs"
                            float* csharp2cuda_temp_116 = &((result)[index]);
                            (*(csharp2cuda_temp_116) = product);
#line 715 "VectorModule.cs"
                            if ((!(isfinite(product))))
                            {
#line 715 "VectorModule.cs"
#line 715 "VectorModule.cs"
                                int* csharp2cuda_temp_117 = &((output)->valid);
                                (*(csharp2cuda_temp_117) = 0);
                            }
                        }
#line 711 "VectorModule.cs"
                        int* csharp2cuda_temp_109 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_109));
                    }
                }
            }
#line 718 "VectorModule.cs"
            break;
#line 719 "VectorModule.cs"
        case 8:
#line 720 "VectorModule.cs"
            if (((thread) == (0)))
#line 721 "VectorModule.cs"
            {
#line 722 "VectorModule.cs"
#line 722 "VectorModule.cs"
                int csharp2cuda_temp_118 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_118);
#line 723 "VectorModule.cs"
                float sum = 0.0f;
#line 724 "VectorModule.cs"
                {
#line 724 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 724 "VectorModule.cs"
                        bool csharp2cuda_temp_120 = (output)->valid;
#line 724 "VectorModule.cs"
                        bool csharp2cuda_temp_121;
#line 724 "VectorModule.cs"
                        if (csharp2cuda_temp_120)
                        {
#line 724 "VectorModule.cs"
                            int csharp2cuda_temp_122 = (first)->count;
#line 724 "VectorModule.cs"
                            csharp2cuda_temp_121 = ((index) < (csharp2cuda_temp_122));
                        }
                        else
                        {
#line 724 "VectorModule.cs"
                            csharp2cuda_temp_121 = false;
                        }
                        if (!(csharp2cuda_temp_121))
                            break;
#line 725 "VectorModule.cs"
                        {
#line 726 "VectorModule.cs"
#line 726 "VectorModule.cs"
                            float* csharp2cuda_temp_123 = &(sum);
#line 726 "VectorModule.cs"
                            float csharp2cuda_temp_124 = *(csharp2cuda_temp_123);
#line 726 "VectorModule.cs"
                            float csharp2cuda_temp_125 = (a)[index];
                            (*(csharp2cuda_temp_123) = __fadd_rn(csharp2cuda_temp_124, csharp2cuda_temp_125));
#line 727 "VectorModule.cs"
#line 727 "VectorModule.cs"
                            float* csharp2cuda_temp_126 = &((result)[index]);
                            (*(csharp2cuda_temp_126) = sum);
#line 728 "VectorModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 728 "VectorModule.cs"
#line 728 "VectorModule.cs"
                                int* csharp2cuda_temp_127 = &((output)->valid);
                                (*(csharp2cuda_temp_127) = 0);
                            }
                        }
#line 724 "VectorModule.cs"
                        int* csharp2cuda_temp_119 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_119));
                    }
                }
            }
#line 731 "VectorModule.cs"
            break;
#line 732 "VectorModule.cs"
        case 10:
#line 733 "VectorModule.cs"
            if (((thread) == (0)))
#line 734 "VectorModule.cs"
            {
#line 735 "VectorModule.cs"
#line 735 "VectorModule.cs"
                int csharp2cuda_temp_128 = (first)->count;
#line 735 "VectorModule.cs"
                int csharp2cuda_temp_129 = (second)->count;
                if (((csharp2cuda_temp_128) != (csharp2cuda_temp_129)))
                {
#line 735 "VectorModule.cs"
#line 735 "VectorModule.cs"
                    int* csharp2cuda_temp_130 = &((output)->valid);
                    (*(csharp2cuda_temp_130) = 0);
                }
                else
#line 737 "VectorModule.cs"
                {
#line 738 "VectorModule.cs"
#line 738 "VectorModule.cs"
                    float* csharp2cuda_temp_131 = &((output)->scalar_value);
#line 738 "VectorModule.cs"
                    int csharp2cuda_temp_132 = (first)->count;
#line 738 "VectorModule.cs"
                    float csharp2cuda_temp_133 = mathblocks_compensated_product_sum(a, b, csharp2cuda_temp_132);
                    (*(csharp2cuda_temp_131) = csharp2cuda_temp_133);
#line 739 "VectorModule.cs"
#line 739 "VectorModule.cs"
                    float csharp2cuda_temp_134 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_134))))
                    {
#line 739 "VectorModule.cs"
#line 739 "VectorModule.cs"
                        int* csharp2cuda_temp_135 = &((output)->valid);
                        (*(csharp2cuda_temp_135) = 0);
                    }
                }
            }
#line 742 "VectorModule.cs"
            break;
#line 743 "VectorModule.cs"
        case 11:
        case 15:
        case 20:
#line 746 "VectorModule.cs"
            if (((thread) == (0)))
#line 747 "VectorModule.cs"
            {
#line 748 "VectorModule.cs"
#line 748 "VectorModule.cs"
                int csharp2cuda_temp_136 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_136);
#line 749 "VectorModule.cs"
#line 749 "VectorModule.cs"
                int csharp2cuda_temp_137 = (first)->count;
#line 749 "VectorModule.cs"
                int csharp2cuda_temp_138 = (second)->count;
                if (((csharp2cuda_temp_137) != (csharp2cuda_temp_138)))
                {
#line 749 "VectorModule.cs"
#line 749 "VectorModule.cs"
                    int* csharp2cuda_temp_139 = &((output)->valid);
                    (*(csharp2cuda_temp_139) = 0);
                }
            }
#line 751 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 752 "VectorModule.cs"
            {
#line 752 "VectorModule.cs"
                bool csharp2cuda_temp_140 = (output)->valid;
#line 752 "VectorModule.cs"
                int csharp2cuda_temp_141;
#line 752 "VectorModule.cs"
                if (csharp2cuda_temp_140)
                {
#line 752 "VectorModule.cs"
                    csharp2cuda_temp_141 = row;
                }
                else
                {
#line 752 "VectorModule.cs"
                    csharp2cuda_temp_141 = 2147483647;
                }
#line 752 "VectorModule.cs"
                int index = csharp2cuda_temp_141;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 753 "VectorModule.cs"
                    {
#line 755 "VectorModule.cs"
#line 755 "VectorModule.cs"
                        float csharp2cuda_temp_144 = (a)[index];
#line 755 "VectorModule.cs"
                        bool csharp2cuda_temp_145;
#line 755 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_144)))))
                        {
#line 755 "VectorModule.cs"
                            float csharp2cuda_temp_146 = (b)[index];
#line 755 "VectorModule.cs"
                            csharp2cuda_temp_145 = (!(isfinite(csharp2cuda_temp_146)));
                        }
                        else
                        {
#line 755 "VectorModule.cs"
                            csharp2cuda_temp_145 = true;
                        }
                        if (csharp2cuda_temp_145)
                        {
#line 755 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 756 "VectorModule.cs"
#line 756 "VectorModule.cs"
                        int* csharp2cuda_temp_147 = &((boolean_result)[index]);
#line 756 "VectorModule.cs"
                        bool csharp2cuda_temp_148;
#line 756 "VectorModule.cs"
                        if (((opcode) == (11)))
                        {
#line 756 "VectorModule.cs"
                            float csharp2cuda_temp_149 = (a)[index];
#line 756 "VectorModule.cs"
                            float csharp2cuda_temp_150 = (b)[index];
#line 756 "VectorModule.cs"
                            csharp2cuda_temp_148 = ((csharp2cuda_temp_149) == (csharp2cuda_temp_150));
                        }
                        else
                        {
#line 757 "VectorModule.cs"
                            bool csharp2cuda_temp_151;
#line 757 "VectorModule.cs"
                            if (((opcode) == (15)))
                            {
#line 757 "VectorModule.cs"
                                float csharp2cuda_temp_152 = (a)[index];
#line 757 "VectorModule.cs"
                                float csharp2cuda_temp_153 = (b)[index];
#line 757 "VectorModule.cs"
                                csharp2cuda_temp_151 = ((csharp2cuda_temp_152) > (csharp2cuda_temp_153));
                            }
                            else
                            {
#line 758 "VectorModule.cs"
                                float csharp2cuda_temp_154 = (a)[index];
#line 758 "VectorModule.cs"
                                float csharp2cuda_temp_155 = (b)[index];
#line 757 "VectorModule.cs"
                                csharp2cuda_temp_151 = ((csharp2cuda_temp_154) < (csharp2cuda_temp_155));
                            }
#line 756 "VectorModule.cs"
                            csharp2cuda_temp_148 = csharp2cuda_temp_151;
                        }
                        (*(csharp2cuda_temp_147) = csharp2cuda_temp_148);
                    }
#line 752 "VectorModule.cs"
                    int* csharp2cuda_temp_142 = &(index);
#line 752 "VectorModule.cs"
                    int csharp2cuda_temp_143 = *(csharp2cuda_temp_142);
                    (*(csharp2cuda_temp_142) = csharp2cuda_i32_add(csharp2cuda_temp_143, threads));
                }
            }
#line 760 "VectorModule.cs"
            break;
#line 761 "VectorModule.cs"
        case 12:
        case 27:
        case 44:
#line 764 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 764 "VectorModule.cs"
#line 764 "VectorModule.cs"
                int csharp2cuda_temp_156 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_156);
            }
#line 765 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 766 "VectorModule.cs"
            {
#line 766 "VectorModule.cs"
                bool csharp2cuda_temp_157 = (output)->valid;
#line 766 "VectorModule.cs"
                int csharp2cuda_temp_158;
#line 766 "VectorModule.cs"
                if (csharp2cuda_temp_157)
                {
#line 766 "VectorModule.cs"
                    csharp2cuda_temp_158 = row;
                }
                else
                {
#line 766 "VectorModule.cs"
                    csharp2cuda_temp_158 = 2147483647;
                }
#line 766 "VectorModule.cs"
                int index = csharp2cuda_temp_158;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 767 "VectorModule.cs"
                    {
#line 768 "VectorModule.cs"
                        float csharp2cuda_temp_161;
#line 768 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 768 "VectorModule.cs"
                            float csharp2cuda_temp_162 = (a)[index];
#line 768 "VectorModule.cs"
                            csharp2cuda_temp_161 = mathblocks_exponential(csharp2cuda_temp_162);
                        }
                        else
                        {
#line 769 "VectorModule.cs"
                            float csharp2cuda_temp_163;
#line 769 "VectorModule.cs"
                            if (((opcode) == (27)))
                            {
#line 769 "VectorModule.cs"
                                float csharp2cuda_temp_164 = (a)[index];
#line 769 "VectorModule.cs"
                                csharp2cuda_temp_163 = mathblocks_natural_logarithm(csharp2cuda_temp_164);
                            }
                            else
                            {
#line 770 "VectorModule.cs"
                                float csharp2cuda_temp_165 = (a)[index];
#line 769 "VectorModule.cs"
                                csharp2cuda_temp_163 = mathblocks_square_root(csharp2cuda_temp_165);
                            }
#line 768 "VectorModule.cs"
                            csharp2cuda_temp_161 = csharp2cuda_temp_163;
                        }
#line 768 "VectorModule.cs"
                        float value = csharp2cuda_temp_161;
#line 771 "VectorModule.cs"
#line 771 "VectorModule.cs"
                        float* csharp2cuda_temp_166 = &((result)[index]);
                        (*(csharp2cuda_temp_166) = value);
#line 772 "VectorModule.cs"
#line 772 "VectorModule.cs"
                        bool csharp2cuda_temp_167;
#line 772 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 772 "VectorModule.cs"
                            float csharp2cuda_temp_168 = (a)[index];
#line 772 "VectorModule.cs"
                            csharp2cuda_temp_167 = (!(isfinite(csharp2cuda_temp_168)));
                        }
                        else
                        {
#line 772 "VectorModule.cs"
                            csharp2cuda_temp_167 = false;
                        }
#line 772 "VectorModule.cs"
                        bool csharp2cuda_temp_169;
#line 772 "VectorModule.cs"
                        if (!(csharp2cuda_temp_167))
                        {
#line 772 "VectorModule.cs"
                            csharp2cuda_temp_169 = (!(isfinite(value)));
                        }
                        else
                        {
#line 772 "VectorModule.cs"
                            csharp2cuda_temp_169 = true;
                        }
                        if (csharp2cuda_temp_169)
                        {
#line 772 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 766 "VectorModule.cs"
                    int* csharp2cuda_temp_159 = &(index);
#line 766 "VectorModule.cs"
                    int csharp2cuda_temp_160 = *(csharp2cuda_temp_159);
                    (*(csharp2cuda_temp_159) = csharp2cuda_i32_add(csharp2cuda_temp_160, threads));
                }
            }
#line 774 "VectorModule.cs"
            break;
#line 775 "VectorModule.cs"
        case 13:
#line 776 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 776 "VectorModule.cs"
#line 776 "VectorModule.cs"
                int csharp2cuda_temp_170 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_170);
            }
#line 777 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 778 "VectorModule.cs"
            {
#line 778 "VectorModule.cs"
                bool csharp2cuda_temp_171 = (output)->valid;
#line 778 "VectorModule.cs"
                int csharp2cuda_temp_172;
#line 778 "VectorModule.cs"
                if (csharp2cuda_temp_171)
                {
#line 778 "VectorModule.cs"
                    csharp2cuda_temp_172 = row;
                }
                else
                {
#line 778 "VectorModule.cs"
                    csharp2cuda_temp_172 = 2147483647;
                }
#line 778 "VectorModule.cs"
                int index = csharp2cuda_temp_172;
                while (true)
                {
                    if (!(((index) < (second_count))))
                        break;
#line 779 "VectorModule.cs"
                    {
#line 780 "VectorModule.cs"
                        int source_index = 0;
#line 781 "VectorModule.cs"
#line 781 "VectorModule.cs"
                        float csharp2cuda_temp_175 = (b)[index];
#line 781 "VectorModule.cs"
                        int* csharp2cuda_temp_176 = &(source_index);
#line 781 "VectorModule.cs"
                        bool csharp2cuda_temp_177 = mathblocks_nonnegative_integer(csharp2cuda_temp_175, csharp2cuda_temp_176);
#line 781 "VectorModule.cs"
                        bool csharp2cuda_temp_178;
#line 781 "VectorModule.cs"
                        if (!((!(csharp2cuda_temp_177))))
                        {
#line 781 "VectorModule.cs"
                            csharp2cuda_temp_178 = ((source_index) >= (first_count));
                        }
                        else
                        {
#line 781 "VectorModule.cs"
                            csharp2cuda_temp_178 = true;
                        }
                        if (csharp2cuda_temp_178)
                        {
#line 782 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                        else
                        {
#line 784 "VectorModule.cs"
#line 784 "VectorModule.cs"
                            float* csharp2cuda_temp_179 = &((result)[index]);
#line 784 "VectorModule.cs"
                            float csharp2cuda_temp_180 = (a)[source_index];
                            (*(csharp2cuda_temp_179) = csharp2cuda_temp_180);
                        }
                    }
#line 778 "VectorModule.cs"
                    int* csharp2cuda_temp_173 = &(index);
#line 778 "VectorModule.cs"
                    int csharp2cuda_temp_174 = *(csharp2cuda_temp_173);
                    (*(csharp2cuda_temp_173) = csharp2cuda_i32_add(csharp2cuda_temp_174, threads));
                }
            }
#line 787 "VectorModule.cs"
            {
#line 787 "VectorModule.cs"
                bool csharp2cuda_temp_181 = (output)->valid;
#line 787 "VectorModule.cs"
                int csharp2cuda_temp_182;
#line 787 "VectorModule.cs"
                if (csharp2cuda_temp_181)
                {
#line 787 "VectorModule.cs"
                    csharp2cuda_temp_182 = row;
                }
                else
                {
#line 787 "VectorModule.cs"
                    csharp2cuda_temp_182 = 2147483647;
                }
#line 787 "VectorModule.cs"
                int index = csharp2cuda_temp_182;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 788 "VectorModule.cs"
#line 788 "VectorModule.cs"
                    float csharp2cuda_temp_185 = (a)[index];
                    if ((!(isfinite(csharp2cuda_temp_185))))
                    {
#line 788 "VectorModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
#line 787 "VectorModule.cs"
                    int* csharp2cuda_temp_183 = &(index);
#line 787 "VectorModule.cs"
                    int csharp2cuda_temp_184 = *(csharp2cuda_temp_183);
                    (*(csharp2cuda_temp_183) = csharp2cuda_i32_add(csharp2cuda_temp_184, threads));
                }
            }
#line 789 "VectorModule.cs"
            break;
#line 790 "VectorModule.cs"
        case 14:
#line 791 "VectorModule.cs"
#line 791 "VectorModule.cs"
            bool csharp2cuda_temp_186;
#line 791 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 792 "VectorModule.cs"
                unsigned long long csharp2cuda_temp_187 = (output)->scratch_pointer;
#line 792 "VectorModule.cs"
                bool csharp2cuda_temp_188;
#line 792 "VectorModule.cs"
                if (!(((csharp2cuda_temp_187) == (((unsigned long long)(0))))))
                {
#line 793 "VectorModule.cs"
                    int csharp2cuda_temp_189 = (first)->count;
#line 793 "VectorModule.cs"
                    float* csharp2cuda_temp_190 = &((output)->scalar_value);
#line 793 "VectorModule.cs"
                    bool csharp2cuda_temp_191 = mathblocks_vector_geometric_mean_value(a, csharp2cuda_temp_189, result, csharp2cuda_temp_190);
#line 792 "VectorModule.cs"
                    csharp2cuda_temp_188 = (!(csharp2cuda_temp_191));
                }
                else
                {
#line 792 "VectorModule.cs"
                    csharp2cuda_temp_188 = true;
                }
#line 791 "VectorModule.cs"
                csharp2cuda_temp_186 = csharp2cuda_temp_188;
            }
            else
            {
#line 791 "VectorModule.cs"
                csharp2cuda_temp_186 = false;
            }
            if (csharp2cuda_temp_186)
            {
#line 794 "VectorModule.cs"
#line 794 "VectorModule.cs"
                int* csharp2cuda_temp_192 = &((output)->valid);
                (*(csharp2cuda_temp_192) = 0);
            }
#line 795 "VectorModule.cs"
            break;
#line 796 "VectorModule.cs"
        case 16:
#line 797 "VectorModule.cs"
            if (((thread) == (0)))
#line 798 "VectorModule.cs"
            {
#line 799 "VectorModule.cs"
                int index = 0;
#line 800 "VectorModule.cs"
#line 800 "VectorModule.cs"
                float csharp2cuda_temp_193 = (second)->scalar_value;
#line 800 "VectorModule.cs"
                int* csharp2cuda_temp_194 = &(index);
#line 800 "VectorModule.cs"
                bool csharp2cuda_temp_195 = mathblocks_nonnegative_integer(csharp2cuda_temp_193, csharp2cuda_temp_194);
#line 800 "VectorModule.cs"
                bool csharp2cuda_temp_196;
#line 800 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_195))))
                {
#line 800 "VectorModule.cs"
                    int csharp2cuda_temp_197 = (first)->count;
#line 800 "VectorModule.cs"
                    csharp2cuda_temp_196 = ((index) >= (csharp2cuda_temp_197));
                }
                else
                {
#line 800 "VectorModule.cs"
                    csharp2cuda_temp_196 = true;
                }
                if (csharp2cuda_temp_196)
                {
#line 801 "VectorModule.cs"
#line 801 "VectorModule.cs"
                    int* csharp2cuda_temp_198 = &((output)->valid);
                    (*(csharp2cuda_temp_198) = 0);
                }
                else
                {
#line 803 "VectorModule.cs"
#line 803 "VectorModule.cs"
                    float* csharp2cuda_temp_199 = &((output)->scalar_value);
#line 803 "VectorModule.cs"
                    float csharp2cuda_temp_200 = (a)[index];
                    (*(csharp2cuda_temp_199) = csharp2cuda_temp_200);
                }
            }
#line 805 "VectorModule.cs"
            break;
#line 806 "VectorModule.cs"
        case 17:
        case 18:
#line 808 "VectorModule.cs"
            if (((thread) == (0)))
#line 809 "VectorModule.cs"
            {
#line 810 "VectorModule.cs"
                float csharp2cuda_temp_201;
#line 810 "VectorModule.cs"
                if (((opcode) == (17)))
                {
#line 811 "VectorModule.cs"
                    int csharp2cuda_temp_202 = (first)->count;
#line 810 "VectorModule.cs"
                    csharp2cuda_temp_201 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_202);
                }
                else
                {
#line 812 "VectorModule.cs"
                    int csharp2cuda_temp_203 = (first)->count;
#line 812 "VectorModule.cs"
                    float csharp2cuda_temp_204 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_203);
#line 810 "VectorModule.cs"
                    csharp2cuda_temp_201 = mathblocks_square_root(csharp2cuda_temp_204);
                }
#line 810 "VectorModule.cs"
                float norm = csharp2cuda_temp_201;
#line 813 "VectorModule.cs"
#line 813 "VectorModule.cs"
                float* csharp2cuda_temp_205 = &((output)->scalar_value);
                (*(csharp2cuda_temp_205) = norm);
#line 814 "VectorModule.cs"
                if ((!(isfinite(norm))))
                {
#line 814 "VectorModule.cs"
#line 814 "VectorModule.cs"
                    int* csharp2cuda_temp_206 = &((output)->valid);
                    (*(csharp2cuda_temp_206) = 0);
                }
            }
#line 816 "VectorModule.cs"
            break;
#line 817 "VectorModule.cs"
        case 19:
#line 818 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 818 "VectorModule.cs"
#line 818 "VectorModule.cs"
                float* csharp2cuda_temp_207 = &((output)->scalar_value);
#line 818 "VectorModule.cs"
                int csharp2cuda_temp_208 = (first)->count;
                (*(csharp2cuda_temp_207) = ((float)(csharp2cuda_temp_208)));
            }
#line 819 "VectorModule.cs"
            break;
#line 820 "VectorModule.cs"
        case 21:
#line 821 "VectorModule.cs"
            if (((thread) == (0)))
#line 822 "VectorModule.cs"
            {
#line 823 "VectorModule.cs"
                int count = 0;
#line 824 "VectorModule.cs"
#line 824 "VectorModule.cs"
                float csharp2cuda_temp_209 = (third)->scalar_value;
#line 824 "VectorModule.cs"
                int* csharp2cuda_temp_210 = &(count);
#line 824 "VectorModule.cs"
                bool csharp2cuda_temp_211 = mathblocks_nonnegative_integer(csharp2cuda_temp_209, csharp2cuda_temp_210);
#line 824 "VectorModule.cs"
                bool csharp2cuda_temp_212;
#line 824 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_211))))
                {
#line 824 "VectorModule.cs"
                    csharp2cuda_temp_212 = ((count) <= (0));
                }
                else
                {
#line 824 "VectorModule.cs"
                    csharp2cuda_temp_212 = true;
                }
#line 824 "VectorModule.cs"
                bool csharp2cuda_temp_213;
#line 824 "VectorModule.cs"
                if (!(csharp2cuda_temp_212))
                {
#line 824 "VectorModule.cs"
                    csharp2cuda_temp_213 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 824 "VectorModule.cs"
                    csharp2cuda_temp_213 = true;
                }
                if (csharp2cuda_temp_213)
                {
#line 825 "VectorModule.cs"
#line 825 "VectorModule.cs"
                    int* csharp2cuda_temp_214 = &((output)->valid);
                    (*(csharp2cuda_temp_214) = 0);
                }
                else
                {
#line 827 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 829 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 830 "VectorModule.cs"
            if ((output)->valid)
#line 831 "VectorModule.cs"
            {
#line 832 "VectorModule.cs"
                float start = (first)->scalar_value;
#line 833 "VectorModule.cs"
                float end = (second)->scalar_value;
#line 834 "VectorModule.cs"
                int csharp2cuda_temp_215 = (output)->count;
#line 834 "VectorModule.cs"
                float csharp2cuda_temp_216;
#line 834 "VectorModule.cs"
                if (((csharp2cuda_temp_215) == (1)))
                {
#line 834 "VectorModule.cs"
                    csharp2cuda_temp_216 = 0.0f;
                }
                else
                {
#line 834 "VectorModule.cs"
                    int csharp2cuda_temp_217 = (output)->count;
#line 834 "VectorModule.cs"
                    csharp2cuda_temp_216 = __fdiv_rn(__fsub_rn(end, start), ((float)(csharp2cuda_i32_sub(csharp2cuda_temp_217, 1))));
                }
#line 834 "VectorModule.cs"
                float step = csharp2cuda_temp_216;
#line 835 "VectorModule.cs"
                {
#line 835 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
#line 835 "VectorModule.cs"
                        int csharp2cuda_temp_220 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_220))))
                            break;
#line 836 "VectorModule.cs"
                        {
#line 838 "VectorModule.cs"
#line 838 "VectorModule.cs"
                            float* csharp2cuda_temp_221 = &((result)[index]);
#line 838 "VectorModule.cs"
                            int csharp2cuda_temp_222 = (output)->count;
#line 838 "VectorModule.cs"
                            float csharp2cuda_temp_223;
#line 838 "VectorModule.cs"
                            if (((csharp2cuda_temp_222) == (1)))
                            {
#line 838 "VectorModule.cs"
                                csharp2cuda_temp_223 = start;
                            }
                            else
                            {
#line 838 "VectorModule.cs"
                                int csharp2cuda_temp_224 = (output)->count;
#line 838 "VectorModule.cs"
                                float csharp2cuda_temp_225;
#line 838 "VectorModule.cs"
                                if (((index) == (csharp2cuda_i32_sub(csharp2cuda_temp_224, 1))))
                                {
#line 838 "VectorModule.cs"
                                    csharp2cuda_temp_225 = end;
                                }
                                else
                                {
#line 838 "VectorModule.cs"
                                    csharp2cuda_temp_225 = __fadd_rn(start, __fmul_rn(step, ((float)(index))));
                                }
#line 838 "VectorModule.cs"
                                csharp2cuda_temp_223 = csharp2cuda_temp_225;
                            }
                            (*(csharp2cuda_temp_221) = csharp2cuda_temp_223);
#line 839 "VectorModule.cs"
#line 839 "VectorModule.cs"
                            float csharp2cuda_temp_226 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_226))))
                            {
#line 839 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 835 "VectorModule.cs"
                        int* csharp2cuda_temp_218 = &(index);
#line 835 "VectorModule.cs"
                        int csharp2cuda_temp_219 = *(csharp2cuda_temp_218);
                        (*(csharp2cuda_temp_218) = csharp2cuda_i32_add(csharp2cuda_temp_219, threads));
                    }
                }
            }
#line 842 "VectorModule.cs"
            break;
#line 843 "VectorModule.cs"
        case 22:
        case 25:
#line 845 "VectorModule.cs"
            if (((thread) == (0)))
#line 846 "VectorModule.cs"
            {
#line 847 "VectorModule.cs"
#line 847 "VectorModule.cs"
                int csharp2cuda_temp_227 = (first)->count;
                if (((csharp2cuda_temp_227) <= (0)))
#line 848 "VectorModule.cs"
                {
#line 849 "VectorModule.cs"
#line 849 "VectorModule.cs"
                    int* csharp2cuda_temp_228 = &((output)->valid);
                    (*(csharp2cuda_temp_228) = 0);
#line 850 "VectorModule.cs"
                    break;
                }
#line 852 "VectorModule.cs"
                float selected = (a)[0];
#line 853 "VectorModule.cs"
                {
#line 853 "VectorModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 853 "VectorModule.cs"
                        int csharp2cuda_temp_230 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_230))))
                            break;
#line 854 "VectorModule.cs"
#line 854 "VectorModule.cs"
                        float* csharp2cuda_temp_231 = &(selected);
#line 854 "VectorModule.cs"
                        float csharp2cuda_temp_232;
#line 854 "VectorModule.cs"
                        if (((opcode) == (22)))
                        {
#line 855 "VectorModule.cs"
                            float csharp2cuda_temp_233 = (a)[index];
#line 854 "VectorModule.cs"
                            csharp2cuda_temp_232 = mathblocks_maximum(selected, csharp2cuda_temp_233);
                        }
                        else
                        {
#line 856 "VectorModule.cs"
                            float csharp2cuda_temp_234 = (a)[index];
#line 854 "VectorModule.cs"
                            csharp2cuda_temp_232 = mathblocks_minimum(selected, csharp2cuda_temp_234);
                        }
                        (*(csharp2cuda_temp_231) = csharp2cuda_temp_232);
#line 853 "VectorModule.cs"
                        int* csharp2cuda_temp_229 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_229));
                    }
                }
#line 857 "VectorModule.cs"
#line 857 "VectorModule.cs"
                float* csharp2cuda_temp_235 = &((output)->scalar_value);
                (*(csharp2cuda_temp_235) = selected);
            }
#line 859 "VectorModule.cs"
            break;
#line 860 "VectorModule.cs"
        case 23:
        case 48:
#line 862 "VectorModule.cs"
            if (((thread) == (0)))
#line 863 "VectorModule.cs"
            {
#line 864 "VectorModule.cs"
                int csharp2cuda_temp_236 = (first)->count;
#line 864 "VectorModule.cs"
                float sum = mathblocks_compensated_sum(a, csharp2cuda_temp_236);
#line 865 "VectorModule.cs"
#line 865 "VectorModule.cs"
                float* csharp2cuda_temp_237 = &((output)->scalar_value);
#line 865 "VectorModule.cs"
                float csharp2cuda_temp_238;
#line 865 "VectorModule.cs"
                if (((opcode) == (23)))
                {
#line 865 "VectorModule.cs"
                    int csharp2cuda_temp_239 = (first)->count;
#line 865 "VectorModule.cs"
                    csharp2cuda_temp_238 = __fdiv_rn(sum, ((float)(csharp2cuda_temp_239)));
                }
                else
                {
#line 865 "VectorModule.cs"
                    csharp2cuda_temp_238 = sum;
                }
                (*(csharp2cuda_temp_237) = csharp2cuda_temp_238);
#line 866 "VectorModule.cs"
#line 866 "VectorModule.cs"
                float csharp2cuda_temp_240 = (output)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_240))))
                {
#line 866 "VectorModule.cs"
#line 866 "VectorModule.cs"
                    int* csharp2cuda_temp_241 = &((output)->valid);
                    (*(csharp2cuda_temp_241) = 0);
                }
            }
#line 868 "VectorModule.cs"
            break;
#line 869 "VectorModule.cs"
        case 24:
        case 35:
#line 871 "VectorModule.cs"
            if (((thread) == (0)))
#line 872 "VectorModule.cs"
            {
#line 873 "VectorModule.cs"
                float csharp2cuda_temp_242;
#line 873 "VectorModule.cs"
                if (((opcode) == (24)))
                {
#line 873 "VectorModule.cs"
                    csharp2cuda_temp_242 = 0.5f;
                }
                else
                {
#line 873 "VectorModule.cs"
                    csharp2cuda_temp_242 = (second)->scalar_value;
                }
#line 873 "VectorModule.cs"
                float probability = csharp2cuda_temp_242;
#line 874 "VectorModule.cs"
#line 874 "VectorModule.cs"
                int csharp2cuda_temp_243 = (first)->count;
#line 874 "VectorModule.cs"
                bool csharp2cuda_temp_244;
#line 874 "VectorModule.cs"
                if (!(((csharp2cuda_temp_243) <= (0))))
                {
#line 874 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_245 = (output)->scratch_pointer;
#line 874 "VectorModule.cs"
                    csharp2cuda_temp_244 = ((csharp2cuda_temp_245) == (((unsigned long long)(0))));
                }
                else
                {
#line 874 "VectorModule.cs"
                    csharp2cuda_temp_244 = true;
                }
#line 874 "VectorModule.cs"
                bool csharp2cuda_temp_246;
#line 874 "VectorModule.cs"
                if (!(csharp2cuda_temp_244))
                {
#line 874 "VectorModule.cs"
                    csharp2cuda_temp_246 = ((probability) < (0.0f));
                }
                else
                {
#line 874 "VectorModule.cs"
                    csharp2cuda_temp_246 = true;
                }
#line 874 "VectorModule.cs"
                bool csharp2cuda_temp_247;
#line 874 "VectorModule.cs"
                if (!(csharp2cuda_temp_246))
                {
#line 874 "VectorModule.cs"
                    csharp2cuda_temp_247 = ((probability) > (1.0f));
                }
                else
                {
#line 874 "VectorModule.cs"
                    csharp2cuda_temp_247 = true;
                }
                if (csharp2cuda_temp_247)
                {
#line 876 "VectorModule.cs"
#line 876 "VectorModule.cs"
                    int* csharp2cuda_temp_248 = &((output)->valid);
                    (*(csharp2cuda_temp_248) = 0);
                }
                else
#line 878 "VectorModule.cs"
                {
#line 879 "VectorModule.cs"
#line 879 "VectorModule.cs"
                    float* csharp2cuda_temp_249 = &((output)->scalar_value);
#line 879 "VectorModule.cs"
                    float csharp2cuda_temp_250 = mathblocks_quantile(first, output, probability);
                    (*(csharp2cuda_temp_249) = csharp2cuda_temp_250);
#line 880 "VectorModule.cs"
#line 880 "VectorModule.cs"
                    float csharp2cuda_temp_251 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_251))))
                    {
#line 880 "VectorModule.cs"
#line 880 "VectorModule.cs"
                        int* csharp2cuda_temp_252 = &((output)->valid);
                        (*(csharp2cuda_temp_252) = 0);
                    }
                }
            }
#line 883 "VectorModule.cs"
            break;
#line 884 "VectorModule.cs"
        case 28:
        case 29:
#line 886 "VectorModule.cs"
            if (((thread) == (0)))
#line 887 "VectorModule.cs"
            {
#line 888 "VectorModule.cs"
#line 888 "VectorModule.cs"
                int csharp2cuda_temp_253 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_253);
#line 889 "VectorModule.cs"
#line 889 "VectorModule.cs"
                float* csharp2cuda_temp_254 = &((output)->scalar_value);
#line 889 "VectorModule.cs"
                float csharp2cuda_temp_255;
#line 889 "VectorModule.cs"
                if (((opcode) == (28)))
                {
#line 890 "VectorModule.cs"
                    int csharp2cuda_temp_256 = (first)->count;
#line 889 "VectorModule.cs"
                    csharp2cuda_temp_255 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_256);
                }
                else
                {
#line 891 "VectorModule.cs"
                    int csharp2cuda_temp_257 = (first)->count;
#line 891 "VectorModule.cs"
                    float csharp2cuda_temp_258 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_257);
#line 889 "VectorModule.cs"
                    csharp2cuda_temp_255 = mathblocks_square_root(csharp2cuda_temp_258);
                }
                (*(csharp2cuda_temp_254) = csharp2cuda_temp_255);
            }
#line 896 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 897 "VectorModule.cs"
            float norm_value = (output)->scalar_value;
#line 898 "VectorModule.cs"
            {
#line 898 "VectorModule.cs"
                bool csharp2cuda_temp_259 = (output)->valid;
#line 898 "VectorModule.cs"
                int csharp2cuda_temp_260;
#line 898 "VectorModule.cs"
                if (csharp2cuda_temp_259)
                {
#line 898 "VectorModule.cs"
                    csharp2cuda_temp_260 = row;
                }
                else
                {
#line 898 "VectorModule.cs"
                    csharp2cuda_temp_260 = 2147483647;
                }
#line 898 "VectorModule.cs"
                int index = csharp2cuda_temp_260;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 899 "VectorModule.cs"
                    {
#line 900 "VectorModule.cs"
#line 900 "VectorModule.cs"
                        float* csharp2cuda_temp_263 = &((result)[index]);
#line 900 "VectorModule.cs"
                        float csharp2cuda_temp_264 = (a)[index];
#line 900 "VectorModule.cs"
                        float csharp2cuda_temp_265 = __fdiv_rn(1.0f, norm_value);
                        (*(csharp2cuda_temp_263) = __fmul_rn(csharp2cuda_temp_264, csharp2cuda_temp_265));
#line 901 "VectorModule.cs"
#line 901 "VectorModule.cs"
                        float csharp2cuda_temp_266 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_266))))
                        {
#line 901 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 898 "VectorModule.cs"
                    int* csharp2cuda_temp_261 = &(index);
#line 898 "VectorModule.cs"
                    int csharp2cuda_temp_262 = *(csharp2cuda_temp_261);
                    (*(csharp2cuda_temp_261) = csharp2cuda_i32_add(csharp2cuda_temp_262, threads));
                }
            }
#line 903 "VectorModule.cs"
            break;
#line 904 "VectorModule.cs"
        case 30:
#line 905 "VectorModule.cs"
            if (((thread) == (0)))
#line 906 "VectorModule.cs"
            {
#line 907 "VectorModule.cs"
                mathblocks_set_vector_shape(output, 2);
#line 908 "VectorModule.cs"
                if ((output)->valid)
#line 909 "VectorModule.cs"
                {
#line 910 "VectorModule.cs"
#line 910 "VectorModule.cs"
                    float* csharp2cuda_temp_267 = &((result)[0]);
#line 910 "VectorModule.cs"
                    float csharp2cuda_temp_268 = (first)->scalar_value;
                    (*(csharp2cuda_temp_267) = csharp2cuda_temp_268);
#line 911 "VectorModule.cs"
#line 911 "VectorModule.cs"
                    float* csharp2cuda_temp_269 = &((result)[1]);
#line 911 "VectorModule.cs"
                    float csharp2cuda_temp_270 = (second)->scalar_value;
                    (*(csharp2cuda_temp_269) = csharp2cuda_temp_270);
                }
            }
#line 914 "VectorModule.cs"
            break;
#line 915 "VectorModule.cs"
        case 31:
        case 41:
        case 45:
#line 918 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 918 "VectorModule.cs"
#line 918 "VectorModule.cs"
                int csharp2cuda_temp_271 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_271);
            }
#line 919 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 920 "VectorModule.cs"
            {
#line 920 "VectorModule.cs"
                bool csharp2cuda_temp_272 = (output)->valid;
#line 920 "VectorModule.cs"
                int csharp2cuda_temp_273;
#line 920 "VectorModule.cs"
                if (csharp2cuda_temp_272)
                {
#line 920 "VectorModule.cs"
                    csharp2cuda_temp_273 = row;
                }
                else
                {
#line 920 "VectorModule.cs"
                    csharp2cuda_temp_273 = 2147483647;
                }
#line 920 "VectorModule.cs"
                int index = csharp2cuda_temp_273;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 921 "VectorModule.cs"
                    {
#line 922 "VectorModule.cs"
                        float csharp2cuda_temp_276;
#line 922 "VectorModule.cs"
                        if (((opcode) == (31)))
                        {
#line 922 "VectorModule.cs"
                            float csharp2cuda_temp_277 = (a)[index];
#line 922 "VectorModule.cs"
                            csharp2cuda_temp_276 = mathblocks_maximum(csharp2cuda_temp_277, 0.0f);
                        }
                        else
                        {
#line 923 "VectorModule.cs"
                            float csharp2cuda_temp_278;
#line 923 "VectorModule.cs"
                            if (((opcode) == (41)))
                            {
#line 923 "VectorModule.cs"
                                float csharp2cuda_temp_279 = (a)[index];
#line 923 "VectorModule.cs"
                                float csharp2cuda_temp_280 = (a)[index];
#line 923 "VectorModule.cs"
                                csharp2cuda_temp_278 = ((float)(csharp2cuda_i32_sub(((((csharp2cuda_temp_279) > (0.0f))) ? 1 : 0), ((((csharp2cuda_temp_280) < (0.0f))) ? 1 : 0))));
                            }
                            else
                            {
#line 924 "VectorModule.cs"
                                float csharp2cuda_temp_281 = (a)[index];
#line 924 "VectorModule.cs"
                                float csharp2cuda_temp_282 = (a)[index];
#line 923 "VectorModule.cs"
                                csharp2cuda_temp_278 = __fmul_rn(csharp2cuda_temp_281, csharp2cuda_temp_282);
                            }
#line 922 "VectorModule.cs"
                            csharp2cuda_temp_276 = csharp2cuda_temp_278;
                        }
#line 922 "VectorModule.cs"
                        float value = csharp2cuda_temp_276;
#line 925 "VectorModule.cs"
#line 925 "VectorModule.cs"
                        float* csharp2cuda_temp_283 = &((result)[index]);
                        (*(csharp2cuda_temp_283) = value);
#line 926 "VectorModule.cs"
#line 926 "VectorModule.cs"
                        bool csharp2cuda_temp_284;
#line 926 "VectorModule.cs"
                        if (((opcode) != (45)))
                        {
#line 926 "VectorModule.cs"
                            float csharp2cuda_temp_285 = (a)[index];
#line 926 "VectorModule.cs"
                            csharp2cuda_temp_284 = (!(isfinite(csharp2cuda_temp_285)));
                        }
                        else
                        {
#line 926 "VectorModule.cs"
                            csharp2cuda_temp_284 = false;
                        }
#line 926 "VectorModule.cs"
                        bool csharp2cuda_temp_286;
#line 926 "VectorModule.cs"
                        if (!(csharp2cuda_temp_284))
                        {
#line 926 "VectorModule.cs"
                            csharp2cuda_temp_286 = (!(isfinite(value)));
                        }
                        else
                        {
#line 926 "VectorModule.cs"
                            csharp2cuda_temp_286 = true;
                        }
                        if (csharp2cuda_temp_286)
                        {
#line 926 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 920 "VectorModule.cs"
                    int* csharp2cuda_temp_274 = &(index);
#line 920 "VectorModule.cs"
                    int csharp2cuda_temp_275 = *(csharp2cuda_temp_274);
                    (*(csharp2cuda_temp_274) = csharp2cuda_i32_add(csharp2cuda_temp_275, threads));
                }
            }
#line 928 "VectorModule.cs"
            break;
#line 929 "VectorModule.cs"
        case 32:
#line 930 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 930 "VectorModule.cs"
#line 930 "VectorModule.cs"
                int csharp2cuda_temp_287 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_287);
            }
#line 931 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 932 "VectorModule.cs"
            {
#line 932 "VectorModule.cs"
                bool csharp2cuda_temp_288 = (output)->valid;
#line 932 "VectorModule.cs"
                int csharp2cuda_temp_289;
#line 932 "VectorModule.cs"
                if (csharp2cuda_temp_288)
                {
#line 932 "VectorModule.cs"
                    csharp2cuda_temp_289 = row;
                }
                else
                {
#line 932 "VectorModule.cs"
                    csharp2cuda_temp_289 = 2147483647;
                }
#line 932 "VectorModule.cs"
                int index = csharp2cuda_temp_289;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 933 "VectorModule.cs"
                    {
#line 934 "VectorModule.cs"
#line 934 "VectorModule.cs"
                        float* csharp2cuda_temp_292 = &((result)[index]);
#line 934 "VectorModule.cs"
                        float csharp2cuda_temp_293 = (a)[index];
                        (*(csharp2cuda_temp_292) = mathblocks_power(csharp2cuda_temp_293, second_scalar));
#line 935 "VectorModule.cs"
#line 935 "VectorModule.cs"
                        float csharp2cuda_temp_294 = (a)[index];
#line 935 "VectorModule.cs"
                        bool csharp2cuda_temp_295;
#line 935 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_294)))))
                        {
#line 935 "VectorModule.cs"
                            float csharp2cuda_temp_296 = (result)[index];
#line 935 "VectorModule.cs"
                            csharp2cuda_temp_295 = (!(isfinite(csharp2cuda_temp_296)));
                        }
                        else
                        {
#line 935 "VectorModule.cs"
                            csharp2cuda_temp_295 = true;
                        }
                        if (csharp2cuda_temp_295)
                        {
#line 935 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 932 "VectorModule.cs"
                    int* csharp2cuda_temp_290 = &(index);
#line 932 "VectorModule.cs"
                    int csharp2cuda_temp_291 = *(csharp2cuda_temp_290);
                    (*(csharp2cuda_temp_290) = csharp2cuda_i32_add(csharp2cuda_temp_291, threads));
                }
            }
#line 937 "VectorModule.cs"
            break;
#line 938 "VectorModule.cs"
        case 33:
#line 939 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 939 "VectorModule.cs"
#line 939 "VectorModule.cs"
                int csharp2cuda_temp_297 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_297, 1));
            }
#line 940 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 941 "VectorModule.cs"
#line 941 "VectorModule.cs"
            bool csharp2cuda_temp_298;
#line 941 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 941 "VectorModule.cs"
                csharp2cuda_temp_298 = (output)->valid;
            }
            else
            {
#line 941 "VectorModule.cs"
                csharp2cuda_temp_298 = false;
            }
            if (csharp2cuda_temp_298)
#line 942 "VectorModule.cs"
            {
#line 943 "VectorModule.cs"
#line 943 "VectorModule.cs"
                float* csharp2cuda_temp_299 = &((result)[0]);
#line 943 "VectorModule.cs"
                float csharp2cuda_temp_300 = (second)->scalar_value;
                (*(csharp2cuda_temp_299) = csharp2cuda_temp_300);
#line 944 "VectorModule.cs"
#line 944 "VectorModule.cs"
                float csharp2cuda_temp_301 = (second)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_301))))
                {
#line 944 "VectorModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 946 "VectorModule.cs"
            {
#line 946 "VectorModule.cs"
                bool csharp2cuda_temp_302 = (output)->valid;
#line 946 "VectorModule.cs"
                int csharp2cuda_temp_303;
#line 946 "VectorModule.cs"
                if (csharp2cuda_temp_302)
                {
#line 946 "VectorModule.cs"
                    csharp2cuda_temp_303 = row;
                }
                else
                {
#line 946 "VectorModule.cs"
                    csharp2cuda_temp_303 = 2147483647;
                }
#line 946 "VectorModule.cs"
                int index = csharp2cuda_temp_303;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 947 "VectorModule.cs"
                    {
#line 948 "VectorModule.cs"
#line 948 "VectorModule.cs"
                        float* csharp2cuda_temp_306 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 948 "VectorModule.cs"
                        float csharp2cuda_temp_307 = (a)[index];
                        (*(csharp2cuda_temp_306) = csharp2cuda_temp_307);
#line 949 "VectorModule.cs"
#line 949 "VectorModule.cs"
                        float csharp2cuda_temp_308 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_308))))
                        {
#line 949 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 946 "VectorModule.cs"
                    int* csharp2cuda_temp_304 = &(index);
#line 946 "VectorModule.cs"
                    int csharp2cuda_temp_305 = *(csharp2cuda_temp_304);
                    (*(csharp2cuda_temp_304) = csharp2cuda_i32_add(csharp2cuda_temp_305, threads));
                }
            }
#line 951 "VectorModule.cs"
            break;
#line 952 "VectorModule.cs"
        case 34:
#line 953 "VectorModule.cs"
            if (((thread) == (0)))
#line 954 "VectorModule.cs"
            {
#line 955 "VectorModule.cs"
                float product = 1.0f;
#line 956 "VectorModule.cs"
                {
#line 956 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 956 "VectorModule.cs"
                        int csharp2cuda_temp_310 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_310))))
                            break;
#line 956 "VectorModule.cs"
#line 956 "VectorModule.cs"
                        float* csharp2cuda_temp_311 = &(product);
#line 956 "VectorModule.cs"
                        float csharp2cuda_temp_312 = *(csharp2cuda_temp_311);
#line 956 "VectorModule.cs"
                        float csharp2cuda_temp_313 = (a)[index];
                        (*(csharp2cuda_temp_311) = __fmul_rn(csharp2cuda_temp_312, csharp2cuda_temp_313));
#line 956 "VectorModule.cs"
                        int* csharp2cuda_temp_309 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_309));
                    }
                }
#line 957 "VectorModule.cs"
#line 957 "VectorModule.cs"
                float* csharp2cuda_temp_314 = &((output)->scalar_value);
                (*(csharp2cuda_temp_314) = product);
#line 958 "VectorModule.cs"
                if ((!(isfinite(product))))
                {
#line 958 "VectorModule.cs"
#line 958 "VectorModule.cs"
                    int* csharp2cuda_temp_315 = &((output)->valid);
                    (*(csharp2cuda_temp_315) = 0);
                }
            }
#line 960 "VectorModule.cs"
            break;
#line 961 "VectorModule.cs"
        case 36:
#line 962 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 962 "VectorModule.cs"
#line 962 "VectorModule.cs"
                int csharp2cuda_temp_316 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_316);
            }
#line 963 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 964 "VectorModule.cs"
            {
#line 964 "VectorModule.cs"
                bool csharp2cuda_temp_317 = (output)->valid;
#line 964 "VectorModule.cs"
                int csharp2cuda_temp_318;
#line 964 "VectorModule.cs"
                if (csharp2cuda_temp_317)
                {
#line 964 "VectorModule.cs"
                    csharp2cuda_temp_318 = row;
                }
                else
                {
#line 964 "VectorModule.cs"
                    csharp2cuda_temp_318 = 2147483647;
                }
#line 964 "VectorModule.cs"
                int index = csharp2cuda_temp_318;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 965 "VectorModule.cs"
                    {
#line 968 "VectorModule.cs"
#line 968 "VectorModule.cs"
                        float* csharp2cuda_temp_321 = &((result)[index]);
#line 968 "VectorModule.cs"
                        float csharp2cuda_temp_322 = mathblocks_vector_rank_at(a, first_count, index);
                        (*(csharp2cuda_temp_321) = csharp2cuda_temp_322);
#line 969 "VectorModule.cs"
#line 969 "VectorModule.cs"
                        float csharp2cuda_temp_323 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_323))))
                        {
#line 969 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 964 "VectorModule.cs"
                    int* csharp2cuda_temp_319 = &(index);
#line 964 "VectorModule.cs"
                    int csharp2cuda_temp_320 = *(csharp2cuda_temp_319);
                    (*(csharp2cuda_temp_319) = csharp2cuda_i32_add(csharp2cuda_temp_320, threads));
                }
            }
#line 971 "VectorModule.cs"
            break;
#line 972 "VectorModule.cs"
        case 37:
#line 973 "VectorModule.cs"
            if (((thread) == (0)))
#line 974 "VectorModule.cs"
            {
#line 975 "VectorModule.cs"
                int count = 0;
#line 976 "VectorModule.cs"
#line 976 "VectorModule.cs"
                float csharp2cuda_temp_324 = (second)->scalar_value;
#line 976 "VectorModule.cs"
                int* csharp2cuda_temp_325 = &(count);
#line 976 "VectorModule.cs"
                bool csharp2cuda_temp_326 = mathblocks_nonnegative_integer(csharp2cuda_temp_324, csharp2cuda_temp_325);
#line 976 "VectorModule.cs"
                bool csharp2cuda_temp_327;
#line 976 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_326))))
                {
#line 976 "VectorModule.cs"
                    csharp2cuda_temp_327 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 976 "VectorModule.cs"
                    csharp2cuda_temp_327 = true;
                }
                if (csharp2cuda_temp_327)
                {
#line 977 "VectorModule.cs"
#line 977 "VectorModule.cs"
                    int* csharp2cuda_temp_328 = &((output)->valid);
                    (*(csharp2cuda_temp_328) = 0);
                }
                else
                {
#line 979 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 981 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 982 "VectorModule.cs"
            {
#line 982 "VectorModule.cs"
                bool csharp2cuda_temp_329 = (output)->valid;
#line 982 "VectorModule.cs"
                int csharp2cuda_temp_330;
#line 982 "VectorModule.cs"
                if (csharp2cuda_temp_329)
                {
#line 982 "VectorModule.cs"
                    csharp2cuda_temp_330 = row;
                }
                else
                {
#line 982 "VectorModule.cs"
                    csharp2cuda_temp_330 = 2147483647;
                }
#line 982 "VectorModule.cs"
                int index = csharp2cuda_temp_330;
                while (true)
                {
#line 982 "VectorModule.cs"
                    int csharp2cuda_temp_333 = (output)->count;
                    if (!(((index) < (csharp2cuda_temp_333))))
                        break;
#line 983 "VectorModule.cs"
#line 983 "VectorModule.cs"
                    float* csharp2cuda_temp_334 = &((result)[index]);
                    (*(csharp2cuda_temp_334) = first_scalar);
#line 982 "VectorModule.cs"
                    int* csharp2cuda_temp_331 = &(index);
#line 982 "VectorModule.cs"
                    int csharp2cuda_temp_332 = *(csharp2cuda_temp_331);
                    (*(csharp2cuda_temp_331) = csharp2cuda_i32_add(csharp2cuda_temp_332, threads));
                }
            }
#line 984 "VectorModule.cs"
            break;
#line 985 "VectorModule.cs"
        case 38:
#line 986 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 986 "VectorModule.cs"
#line 986 "VectorModule.cs"
                int csharp2cuda_temp_335 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_335);
            }
#line 987 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 988 "VectorModule.cs"
            {
#line 988 "VectorModule.cs"
                bool csharp2cuda_temp_336 = (output)->valid;
#line 988 "VectorModule.cs"
                int csharp2cuda_temp_337;
#line 988 "VectorModule.cs"
                if (csharp2cuda_temp_336)
                {
#line 988 "VectorModule.cs"
                    csharp2cuda_temp_337 = row;
                }
                else
                {
#line 988 "VectorModule.cs"
                    csharp2cuda_temp_337 = 2147483647;
                }
#line 988 "VectorModule.cs"
                int index = csharp2cuda_temp_337;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 989 "VectorModule.cs"
                    {
#line 990 "VectorModule.cs"
#line 990 "VectorModule.cs"
                        float* csharp2cuda_temp_340 = &((result)[index]);
#line 990 "VectorModule.cs"
                        float csharp2cuda_temp_341 = (a)[csharp2cuda_i32_sub(csharp2cuda_i32_sub(first_count, index), 1)];
                        (*(csharp2cuda_temp_340) = csharp2cuda_temp_341);
#line 991 "VectorModule.cs"
#line 991 "VectorModule.cs"
                        float csharp2cuda_temp_342 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_342))))
                        {
#line 991 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 988 "VectorModule.cs"
                    int* csharp2cuda_temp_338 = &(index);
#line 988 "VectorModule.cs"
                    int csharp2cuda_temp_339 = *(csharp2cuda_temp_338);
                    (*(csharp2cuda_temp_338) = csharp2cuda_i32_add(csharp2cuda_temp_339, threads));
                }
            }
#line 993 "VectorModule.cs"
            break;
#line 994 "VectorModule.cs"
        case 39:
#line 995 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 995 "VectorModule.cs"
#line 995 "VectorModule.cs"
                int csharp2cuda_temp_343 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_343);
            }
#line 996 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 997 "VectorModule.cs"
            {
#line 997 "VectorModule.cs"
                bool csharp2cuda_temp_344 = (output)->valid;
#line 997 "VectorModule.cs"
                int csharp2cuda_temp_345;
#line 997 "VectorModule.cs"
                if (csharp2cuda_temp_344)
                {
#line 997 "VectorModule.cs"
                    csharp2cuda_temp_345 = row;
                }
                else
                {
#line 997 "VectorModule.cs"
                    csharp2cuda_temp_345 = 2147483647;
                }
#line 997 "VectorModule.cs"
                int index = csharp2cuda_temp_345;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 998 "VectorModule.cs"
                    {
#line 999 "VectorModule.cs"
#line 999 "VectorModule.cs"
                        float* csharp2cuda_temp_348 = &((result)[index]);
#line 999 "VectorModule.cs"
                        float csharp2cuda_temp_349 = (a)[index];
                        (*(csharp2cuda_temp_348) = __fmul_rn(csharp2cuda_temp_349, second_scalar));
#line 1000 "VectorModule.cs"
#line 1000 "VectorModule.cs"
                        float csharp2cuda_temp_350 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_350))))
                        {
#line 1000 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 997 "VectorModule.cs"
                    int* csharp2cuda_temp_346 = &(index);
#line 997 "VectorModule.cs"
                    int csharp2cuda_temp_347 = *(csharp2cuda_temp_346);
                    (*(csharp2cuda_temp_346) = csharp2cuda_i32_add(csharp2cuda_temp_347, threads));
                }
            }
#line 1002 "VectorModule.cs"
            break;
#line 1003 "VectorModule.cs"
        case 40:
#line 1004 "VectorModule.cs"
            if (((thread) == (0)))
#line 1005 "VectorModule.cs"
            {
#line 1006 "VectorModule.cs"
#line 1006 "VectorModule.cs"
                int csharp2cuda_temp_351 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_351);
#line 1007 "VectorModule.cs"
#line 1007 "VectorModule.cs"
                int csharp2cuda_temp_352 = (first)->count;
#line 1007 "VectorModule.cs"
                int csharp2cuda_temp_353 = (second)->count;
#line 1007 "VectorModule.cs"
                bool csharp2cuda_temp_354;
#line 1007 "VectorModule.cs"
                if (!(((csharp2cuda_temp_352) != (csharp2cuda_temp_353))))
                {
#line 1007 "VectorModule.cs"
                    int csharp2cuda_temp_355 = (first)->count;
#line 1007 "VectorModule.cs"
                    int csharp2cuda_temp_356 = (third)->count;
#line 1007 "VectorModule.cs"
                    csharp2cuda_temp_354 = ((csharp2cuda_temp_355) != (csharp2cuda_temp_356));
                }
                else
                {
#line 1007 "VectorModule.cs"
                    csharp2cuda_temp_354 = true;
                }
                if (csharp2cuda_temp_354)
                {
#line 1007 "VectorModule.cs"
#line 1007 "VectorModule.cs"
                    int* csharp2cuda_temp_357 = &((output)->valid);
                    (*(csharp2cuda_temp_357) = 0);
                }
            }
#line 1009 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1010 "VectorModule.cs"
            {
#line 1010 "VectorModule.cs"
                bool csharp2cuda_temp_358 = (output)->valid;
#line 1010 "VectorModule.cs"
                int csharp2cuda_temp_359;
#line 1010 "VectorModule.cs"
                if (csharp2cuda_temp_358)
                {
#line 1010 "VectorModule.cs"
                    csharp2cuda_temp_359 = row;
                }
                else
                {
#line 1010 "VectorModule.cs"
                    csharp2cuda_temp_359 = 2147483647;
                }
#line 1010 "VectorModule.cs"
                int index = csharp2cuda_temp_359;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1011 "VectorModule.cs"
                    {
#line 1013 "VectorModule.cs"
#line 1013 "VectorModule.cs"
                        float csharp2cuda_temp_362 = (b)[index];
#line 1013 "VectorModule.cs"
                        bool csharp2cuda_temp_363;
#line 1013 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_362)))))
                        {
#line 1013 "VectorModule.cs"
                            float csharp2cuda_temp_364 = (c)[index];
#line 1013 "VectorModule.cs"
                            csharp2cuda_temp_363 = (!(isfinite(csharp2cuda_temp_364)));
                        }
                        else
                        {
#line 1013 "VectorModule.cs"
                            csharp2cuda_temp_363 = true;
                        }
                        if (csharp2cuda_temp_363)
                        {
#line 1013 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 1014 "VectorModule.cs"
#line 1014 "VectorModule.cs"
                        float* csharp2cuda_temp_365 = &((result)[index]);
#line 1014 "VectorModule.cs"
                        bool csharp2cuda_temp_366 = (boolean_a)[index];
#line 1014 "VectorModule.cs"
                        float csharp2cuda_temp_367;
#line 1014 "VectorModule.cs"
                        if (csharp2cuda_temp_366)
                        {
#line 1014 "VectorModule.cs"
                            csharp2cuda_temp_367 = (b)[index];
                        }
                        else
                        {
#line 1014 "VectorModule.cs"
                            csharp2cuda_temp_367 = (c)[index];
                        }
                        (*(csharp2cuda_temp_365) = csharp2cuda_temp_367);
                    }
#line 1010 "VectorModule.cs"
                    int* csharp2cuda_temp_360 = &(index);
#line 1010 "VectorModule.cs"
                    int csharp2cuda_temp_361 = *(csharp2cuda_temp_360);
                    (*(csharp2cuda_temp_360) = csharp2cuda_i32_add(csharp2cuda_temp_361, threads));
                }
            }
#line 1016 "VectorModule.cs"
            break;
#line 1017 "VectorModule.cs"
        case 42:
#line 1018 "VectorModule.cs"
            if (((thread) == (0)))
#line 1019 "VectorModule.cs"
            {
#line 1020 "VectorModule.cs"
                int start = 0;
#line 1021 "VectorModule.cs"
                int length = 0;
#line 1022 "VectorModule.cs"
#line 1022 "VectorModule.cs"
                float csharp2cuda_temp_368 = (second)->scalar_value;
#line 1022 "VectorModule.cs"
                int* csharp2cuda_temp_369 = &(start);
#line 1022 "VectorModule.cs"
                bool csharp2cuda_temp_370 = mathblocks_nonnegative_integer(csharp2cuda_temp_368, csharp2cuda_temp_369);
#line 1022 "VectorModule.cs"
                bool csharp2cuda_temp_371;
#line 1022 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_370))))
                {
#line 1023 "VectorModule.cs"
                    float csharp2cuda_temp_372 = (third)->scalar_value;
#line 1023 "VectorModule.cs"
                    int* csharp2cuda_temp_373 = &(length);
#line 1023 "VectorModule.cs"
                    bool csharp2cuda_temp_374 = mathblocks_nonnegative_integer(csharp2cuda_temp_372, csharp2cuda_temp_373);
#line 1022 "VectorModule.cs"
                    csharp2cuda_temp_371 = (!(csharp2cuda_temp_374));
                }
                else
                {
#line 1022 "VectorModule.cs"
                    csharp2cuda_temp_371 = true;
                }
#line 1022 "VectorModule.cs"
                bool csharp2cuda_temp_375;
#line 1022 "VectorModule.cs"
                if (!(csharp2cuda_temp_371))
                {
#line 1024 "VectorModule.cs"
                    int csharp2cuda_temp_376 = (first)->count;
#line 1022 "VectorModule.cs"
                    csharp2cuda_temp_375 = ((start) > (csharp2cuda_temp_376));
                }
                else
                {
#line 1022 "VectorModule.cs"
                    csharp2cuda_temp_375 = true;
                }
#line 1022 "VectorModule.cs"
                bool csharp2cuda_temp_377;
#line 1022 "VectorModule.cs"
                if (!(csharp2cuda_temp_375))
                {
#line 1024 "VectorModule.cs"
                    int csharp2cuda_temp_378 = (first)->count;
#line 1022 "VectorModule.cs"
                    csharp2cuda_temp_377 = ((length) > (csharp2cuda_i32_sub(csharp2cuda_temp_378, start)));
                }
                else
                {
#line 1022 "VectorModule.cs"
                    csharp2cuda_temp_377 = true;
                }
                if (csharp2cuda_temp_377)
                {
#line 1025 "VectorModule.cs"
#line 1025 "VectorModule.cs"
                    int* csharp2cuda_temp_379 = &((output)->valid);
                    (*(csharp2cuda_temp_379) = 0);
                }
                else
                {
#line 1027 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, length);
                }
            }
#line 1029 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1030 "VectorModule.cs"
            if ((output)->valid)
#line 1031 "VectorModule.cs"
            {
#line 1032 "VectorModule.cs"
                float csharp2cuda_temp_380 = (second)->scalar_value;
#line 1032 "VectorModule.cs"
                int start = csharp2cuda_f64_to_i32(csharp2cuda_temp_380);
#line 1033 "VectorModule.cs"
                {
#line 1033 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
#line 1033 "VectorModule.cs"
                        int csharp2cuda_temp_383 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_383))))
                            break;
#line 1034 "VectorModule.cs"
#line 1034 "VectorModule.cs"
                        float* csharp2cuda_temp_384 = &((result)[index]);
#line 1034 "VectorModule.cs"
                        float csharp2cuda_temp_385 = (a)[csharp2cuda_i32_add(start, index)];
                        (*(csharp2cuda_temp_384) = csharp2cuda_temp_385);
#line 1033 "VectorModule.cs"
                        int* csharp2cuda_temp_381 = &(index);
#line 1033 "VectorModule.cs"
                        int csharp2cuda_temp_382 = *(csharp2cuda_temp_381);
                        (*(csharp2cuda_temp_381) = csharp2cuda_i32_add(csharp2cuda_temp_382, threads));
                    }
                }
            }
#line 1038 "VectorModule.cs"
            {
#line 1038 "VectorModule.cs"
                bool csharp2cuda_temp_386 = (output)->valid;
#line 1038 "VectorModule.cs"
                int csharp2cuda_temp_387;
#line 1038 "VectorModule.cs"
                if (csharp2cuda_temp_386)
                {
#line 1038 "VectorModule.cs"
                    csharp2cuda_temp_387 = row;
                }
                else
                {
#line 1038 "VectorModule.cs"
                    csharp2cuda_temp_387 = 2147483647;
                }
#line 1038 "VectorModule.cs"
                int index = csharp2cuda_temp_387;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1039 "VectorModule.cs"
#line 1039 "VectorModule.cs"
                    float csharp2cuda_temp_390 = (a)[index];
                    if ((!(isfinite(csharp2cuda_temp_390))))
                    {
#line 1039 "VectorModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
#line 1038 "VectorModule.cs"
                    int* csharp2cuda_temp_388 = &(index);
#line 1038 "VectorModule.cs"
                    int csharp2cuda_temp_389 = *(csharp2cuda_temp_388);
                    (*(csharp2cuda_temp_388) = csharp2cuda_i32_add(csharp2cuda_temp_389, threads));
                }
            }
#line 1040 "VectorModule.cs"
            break;
#line 1041 "VectorModule.cs"
        case 43:
#line 1042 "VectorModule.cs"
            if (((thread) == (0)))
#line 1043 "VectorModule.cs"
            {
#line 1044 "VectorModule.cs"
#line 1044 "VectorModule.cs"
                int csharp2cuda_temp_391 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_391);
#line 1045 "VectorModule.cs"
                if ((output)->valid)
                {
#line 1045 "VectorModule.cs"
                    mathblocks_copy_and_sort(first, output);
                }
            }
#line 1047 "VectorModule.cs"
            break;
#line 1048 "VectorModule.cs"
        case 46:
#line 1049 "VectorModule.cs"
            if (((thread) == (0)))
#line 1050 "VectorModule.cs"
            {
#line 1051 "VectorModule.cs"
#line 1051 "VectorModule.cs"
                int csharp2cuda_temp_392 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_392);
#line 1052 "VectorModule.cs"
#line 1052 "VectorModule.cs"
                bool csharp2cuda_temp_393 = (output)->valid;
#line 1052 "VectorModule.cs"
                bool csharp2cuda_temp_394;
#line 1052 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_393))))
                {
#line 1052 "VectorModule.cs"
                    int csharp2cuda_temp_395 = (first)->count;
#line 1052 "VectorModule.cs"
                    csharp2cuda_temp_394 = ((csharp2cuda_temp_395) <= (0));
                }
                else
                {
#line 1052 "VectorModule.cs"
                    csharp2cuda_temp_394 = true;
                }
                if (csharp2cuda_temp_394)
#line 1053 "VectorModule.cs"
                {
#line 1054 "VectorModule.cs"
#line 1054 "VectorModule.cs"
                    int* csharp2cuda_temp_396 = &((output)->valid);
                    (*(csharp2cuda_temp_396) = 0);
#line 1055 "VectorModule.cs"
                    break;
                }
#line 1057 "VectorModule.cs"
                float mean = 0.0f;
#line 1058 "VectorModule.cs"
                float deviation = 0.0f;
#line 1059 "VectorModule.cs"
#line 1059 "VectorModule.cs"
                int csharp2cuda_temp_397 = (first)->count;
#line 1059 "VectorModule.cs"
                float* csharp2cuda_temp_398 = &(mean);
#line 1059 "VectorModule.cs"
                float* csharp2cuda_temp_399 = &(deviation);
                mathblocks_vector_standardize_moments(a, csharp2cuda_temp_397, csharp2cuda_temp_398, csharp2cuda_temp_399);
#line 1060 "VectorModule.cs"
                {
#line 1060 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1060 "VectorModule.cs"
                        int csharp2cuda_temp_401 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_401))))
                            break;
#line 1061 "VectorModule.cs"
                        {
#line 1062 "VectorModule.cs"
#line 1062 "VectorModule.cs"
                            float* csharp2cuda_temp_402 = &((result)[index]);
#line 1062 "VectorModule.cs"
                            float csharp2cuda_temp_403 = (a)[index];
#line 1062 "VectorModule.cs"
                            float csharp2cuda_temp_404 = __fdiv_rn(__fsub_rn(csharp2cuda_temp_403, mean), deviation);
                            (*(csharp2cuda_temp_402) = csharp2cuda_temp_404);
#line 1063 "VectorModule.cs"
#line 1063 "VectorModule.cs"
                            float csharp2cuda_temp_405 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_405))))
                            {
#line 1063 "VectorModule.cs"
#line 1063 "VectorModule.cs"
                                int* csharp2cuda_temp_406 = &((output)->valid);
                                (*(csharp2cuda_temp_406) = 0);
                            }
                        }
#line 1060 "VectorModule.cs"
                        int* csharp2cuda_temp_400 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_400));
                    }
                }
            }
#line 1066 "VectorModule.cs"
            break;
#line 1067 "VectorModule.cs"
        case 49:
#line 1068 "VectorModule.cs"
            if (((thread) == (0)))
#line 1069 "VectorModule.cs"
            {
#line 1070 "VectorModule.cs"
                int count = 0;
#line 1071 "VectorModule.cs"
                {
#line 1071 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1071 "VectorModule.cs"
                        int csharp2cuda_temp_408 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_408))))
                            break;
#line 1072 "VectorModule.cs"
                        {
#line 1073 "VectorModule.cs"
                            bool found = false;
#line 1074 "VectorModule.cs"
                            {
#line 1074 "VectorModule.cs"
                                int prior = 0;
                                while (true)
                                {
                                    if (!(((prior) < (count))))
                                        break;
#line 1075 "VectorModule.cs"
#line 1075 "VectorModule.cs"
                                    float csharp2cuda_temp_410 = (result)[prior];
#line 1075 "VectorModule.cs"
                                    float csharp2cuda_temp_411 = (a)[index];
                                    if (((csharp2cuda_temp_410) == (csharp2cuda_temp_411)))
#line 1075 "VectorModule.cs"
                                    {
#line 1075 "VectorModule.cs"
#line 1075 "VectorModule.cs"
                                        bool* csharp2cuda_temp_412 = &(found);
                                        (*(csharp2cuda_temp_412) = true);
#line 1075 "VectorModule.cs"
                                        break;
                                    }
#line 1074 "VectorModule.cs"
                                    int* csharp2cuda_temp_409 = &(prior);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_409));
                                }
                            }
#line 1076 "VectorModule.cs"
                            if ((!(found)))
                            {
#line 1076 "VectorModule.cs"
#line 1076 "VectorModule.cs"
                                int* csharp2cuda_temp_413 = &(count);
#line 1076 "VectorModule.cs"
                                int csharp2cuda_temp_414 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_413));
#line 1076 "VectorModule.cs"
                                float* csharp2cuda_temp_415 = &((result)[csharp2cuda_temp_414]);
#line 1076 "VectorModule.cs"
                                float csharp2cuda_temp_416 = (a)[index];
                                (*(csharp2cuda_temp_415) = csharp2cuda_temp_416);
                            }
                        }
#line 1071 "VectorModule.cs"
                        int* csharp2cuda_temp_407 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_407));
                    }
                }
#line 1078 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 1080 "VectorModule.cs"
            break;
#line 1081 "VectorModule.cs"
        case 50:
        case 52:
        case 55:
#line 1084 "VectorModule.cs"
            {
#line 1085 "VectorModule.cs"
                if (((thread) == (0)))
#line 1086 "VectorModule.cs"
                {
#line 1087 "VectorModule.cs"
#line 1087 "VectorModule.cs"
                    int* csharp2cuda_temp_417 = &((output)->boolean_value);
#line 1087 "VectorModule.cs"
                    int csharp2cuda_temp_418;
#line 1087 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 1087 "VectorModule.cs"
                        csharp2cuda_temp_418 = 1;
                    }
                    else
                    {
#line 1087 "VectorModule.cs"
                        csharp2cuda_temp_418 = 0;
                    }
                    (*(csharp2cuda_temp_417) = csharp2cuda_temp_418);
#line 1088 "VectorModule.cs"
#line 1088 "VectorModule.cs"
                    float* csharp2cuda_temp_419 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_419) = 0.0f);
                }
#line 1090 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 1091 "VectorModule.cs"
                int local_count = 0;
#line 1092 "VectorModule.cs"
                bool local_all = true;
#line 1093 "VectorModule.cs"
                bool local_any = false;
#line 1094 "VectorModule.cs"
                {
#line 1094 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
                        if (!(((index) < (first_count))))
                            break;
#line 1095 "VectorModule.cs"
                        {
#line 1096 "VectorModule.cs"
                            int csharp2cuda_temp_422 = (boolean_a)[index];
#line 1096 "VectorModule.cs"
                            bool value = ((csharp2cuda_temp_422) != (0));
#line 1097 "VectorModule.cs"
                            if (value)
                            {
#line 1097 "VectorModule.cs"
#line 1097 "VectorModule.cs"
                                int* csharp2cuda_temp_423 = &(local_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_423));
                            }
#line 1098 "VectorModule.cs"
#line 1098 "VectorModule.cs"
                            bool* csharp2cuda_temp_424 = &(local_all);
#line 1098 "VectorModule.cs"
                            bool csharp2cuda_temp_425;
#line 1098 "VectorModule.cs"
                            if (local_all)
                            {
#line 1098 "VectorModule.cs"
                                csharp2cuda_temp_425 = value;
                            }
                            else
                            {
#line 1098 "VectorModule.cs"
                                csharp2cuda_temp_425 = false;
                            }
                            (*(csharp2cuda_temp_424) = csharp2cuda_temp_425);
#line 1099 "VectorModule.cs"
#line 1099 "VectorModule.cs"
                            bool* csharp2cuda_temp_426 = &(local_any);
#line 1099 "VectorModule.cs"
                            bool csharp2cuda_temp_427;
#line 1099 "VectorModule.cs"
                            if (!(local_any))
                            {
#line 1099 "VectorModule.cs"
                                csharp2cuda_temp_427 = value;
                            }
                            else
                            {
#line 1099 "VectorModule.cs"
                                csharp2cuda_temp_427 = true;
                            }
                            (*(csharp2cuda_temp_426) = csharp2cuda_temp_427);
                        }
#line 1094 "VectorModule.cs"
                        int* csharp2cuda_temp_420 = &(index);
#line 1094 "VectorModule.cs"
                        int csharp2cuda_temp_421 = *(csharp2cuda_temp_420);
                        (*(csharp2cuda_temp_420) = csharp2cuda_i32_add(csharp2cuda_temp_421, threads));
                    }
                }
#line 1107 "VectorModule.cs"
                int lane = csharp2cuda_i32_rem(threadIdx.x, 32);
#line 1108 "VectorModule.cs"
                if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(threadIdx.x, lane), 32)) <= (blockDim.x)))
#line 1109 "VectorModule.cs"
                {
#line 1110 "VectorModule.cs"
                    int csharp2cuda_temp_428;
#line 1110 "VectorModule.cs"
                    if (((opcode) == (55)))
                    {
#line 1110 "VectorModule.cs"
                        csharp2cuda_temp_428 = local_count;
                    }
                    else
                    {
#line 1110 "VectorModule.cs"
                        int csharp2cuda_temp_429;
#line 1110 "VectorModule.cs"
                        if (((opcode) == (50)))
                        {
#line 1110 "VectorModule.cs"
                            int csharp2cuda_temp_430;
#line 1110 "VectorModule.cs"
                            if (local_all)
                            {
#line 1110 "VectorModule.cs"
                                csharp2cuda_temp_430 = 1;
                            }
                            else
                            {
#line 1110 "VectorModule.cs"
                                csharp2cuda_temp_430 = 0;
                            }
#line 1110 "VectorModule.cs"
                            csharp2cuda_temp_429 = csharp2cuda_temp_430;
                        }
                        else
                        {
#line 1110 "VectorModule.cs"
                            int csharp2cuda_temp_431;
#line 1110 "VectorModule.cs"
                            if (local_any)
                            {
#line 1110 "VectorModule.cs"
                                csharp2cuda_temp_431 = 1;
                            }
                            else
                            {
#line 1110 "VectorModule.cs"
                                csharp2cuda_temp_431 = 0;
                            }
#line 1110 "VectorModule.cs"
                            csharp2cuda_temp_429 = csharp2cuda_temp_431;
                        }
#line 1110 "VectorModule.cs"
                        csharp2cuda_temp_428 = csharp2cuda_temp_429;
                    }
#line 1110 "VectorModule.cs"
                    int combined = csharp2cuda_temp_428;
#line 1111 "VectorModule.cs"
                    {
#line 1111 "VectorModule.cs"
                        int offset = 16;
                        while (true)
                        {
                            if (!(((offset) > (0))))
                                break;
#line 1112 "VectorModule.cs"
                            {
#line 1113 "VectorModule.cs"
                                int other = __shfl_down_sync(4294967295u, combined, ((unsigned int)(offset)), 32);
#line 1114 "VectorModule.cs"
#line 1114 "VectorModule.cs"
                                int* csharp2cuda_temp_434 = &(combined);
#line 1114 "VectorModule.cs"
                                int csharp2cuda_temp_435;
#line 1114 "VectorModule.cs"
                                if (((opcode) == (55)))
                                {
#line 1114 "VectorModule.cs"
                                    csharp2cuda_temp_435 = csharp2cuda_i32_add(combined, other);
                                }
                                else
                                {
#line 1114 "VectorModule.cs"
                                    int csharp2cuda_temp_436;
#line 1114 "VectorModule.cs"
                                    if (((opcode) == (50)))
                                    {
#line 1114 "VectorModule.cs"
                                        csharp2cuda_temp_436 = csharp2cuda_i32_and(combined, other);
                                    }
                                    else
                                    {
#line 1114 "VectorModule.cs"
                                        csharp2cuda_temp_436 = csharp2cuda_i32_or(combined, other);
                                    }
#line 1114 "VectorModule.cs"
                                    csharp2cuda_temp_435 = csharp2cuda_temp_436;
                                }
                                (*(csharp2cuda_temp_434) = csharp2cuda_temp_435);
                            }
#line 1111 "VectorModule.cs"
                            int* csharp2cuda_temp_432 = &(offset);
#line 1111 "VectorModule.cs"
                            int csharp2cuda_temp_433 = *(csharp2cuda_temp_432);
                            (*(csharp2cuda_temp_432) = csharp2cuda_i32_div(csharp2cuda_temp_433, 2));
                        }
                    }
#line 1116 "VectorModule.cs"
#line 1116 "VectorModule.cs"
                    int* csharp2cuda_temp_437 = &(local_count);
#line 1116 "VectorModule.cs"
                    int csharp2cuda_temp_438;
#line 1116 "VectorModule.cs"
                    if (((lane) == (0)))
                    {
#line 1116 "VectorModule.cs"
                        csharp2cuda_temp_438 = combined;
                    }
                    else
                    {
#line 1116 "VectorModule.cs"
                        csharp2cuda_temp_438 = 0;
                    }
                    (*(csharp2cuda_temp_437) = csharp2cuda_temp_438);
#line 1117 "VectorModule.cs"
#line 1117 "VectorModule.cs"
                    bool* csharp2cuda_temp_439 = &(local_all);
#line 1117 "VectorModule.cs"
                    bool csharp2cuda_temp_440;
#line 1117 "VectorModule.cs"
                    if (!(((lane) != (0))))
                    {
#line 1117 "VectorModule.cs"
                        csharp2cuda_temp_440 = ((combined) != (0));
                    }
                    else
                    {
#line 1117 "VectorModule.cs"
                        csharp2cuda_temp_440 = true;
                    }
                    (*(csharp2cuda_temp_439) = csharp2cuda_temp_440);
#line 1118 "VectorModule.cs"
#line 1118 "VectorModule.cs"
                    bool* csharp2cuda_temp_441 = &(local_any);
#line 1118 "VectorModule.cs"
                    bool csharp2cuda_temp_442;
#line 1118 "VectorModule.cs"
                    if (((lane) == (0)))
                    {
#line 1118 "VectorModule.cs"
                        csharp2cuda_temp_442 = ((combined) != (0));
                    }
                    else
                    {
#line 1118 "VectorModule.cs"
                        csharp2cuda_temp_442 = false;
                    }
                    (*(csharp2cuda_temp_441) = csharp2cuda_temp_442);
                }
#line 1120 "VectorModule.cs"
#line 1120 "VectorModule.cs"
                bool csharp2cuda_temp_443;
#line 1120 "VectorModule.cs"
                if (((opcode) == (55)))
                {
#line 1120 "VectorModule.cs"
                    csharp2cuda_temp_443 = ((local_count) != (0));
                }
                else
                {
#line 1120 "VectorModule.cs"
                    csharp2cuda_temp_443 = false;
                }
                if (csharp2cuda_temp_443)
                {
#line 1121 "VectorModule.cs"
                    atomicAdd(&((output)->boolean_value), local_count);
                }
                else
                {
#line 1122 "VectorModule.cs"
#line 1122 "VectorModule.cs"
                    bool csharp2cuda_temp_444;
#line 1122 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 1122 "VectorModule.cs"
                        csharp2cuda_temp_444 = (!(local_all));
                    }
                    else
                    {
#line 1122 "VectorModule.cs"
                        csharp2cuda_temp_444 = false;
                    }
                    if (csharp2cuda_temp_444)
                    {
#line 1123 "VectorModule.cs"
                        atomicExch(&((output)->boolean_value), 0);
                    }
                    else
                    {
#line 1124 "VectorModule.cs"
#line 1124 "VectorModule.cs"
                        bool csharp2cuda_temp_445;
#line 1124 "VectorModule.cs"
                        if (((opcode) == (52)))
                        {
#line 1124 "VectorModule.cs"
                            csharp2cuda_temp_445 = local_any;
                        }
                        else
                        {
#line 1124 "VectorModule.cs"
                            csharp2cuda_temp_445 = false;
                        }
                        if (csharp2cuda_temp_445)
                        {
#line 1125 "VectorModule.cs"
                            atomicExch(&((output)->boolean_value), 1);
                        }
                    }
                }
#line 1126 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 1127 "VectorModule.cs"
#line 1127 "VectorModule.cs"
                bool csharp2cuda_temp_446;
#line 1127 "VectorModule.cs"
                if (!(((phase) == (0))))
                {
#line 1127 "VectorModule.cs"
                    csharp2cuda_temp_446 = ((phase) == (3));
                }
                else
                {
#line 1127 "VectorModule.cs"
                    csharp2cuda_temp_446 = true;
                }
#line 1127 "VectorModule.cs"
                bool csharp2cuda_temp_447;
#line 1127 "VectorModule.cs"
                if (csharp2cuda_temp_446)
                {
#line 1127 "VectorModule.cs"
                    csharp2cuda_temp_447 = ((threadIdx.x) == (0));
                }
                else
                {
#line 1127 "VectorModule.cs"
                    csharp2cuda_temp_447 = false;
                }
#line 1127 "VectorModule.cs"
                bool csharp2cuda_temp_448;
#line 1127 "VectorModule.cs"
                if (csharp2cuda_temp_447)
                {
#line 1127 "VectorModule.cs"
                    csharp2cuda_temp_448 = ((opcode) == (55));
                }
                else
                {
#line 1127 "VectorModule.cs"
                    csharp2cuda_temp_448 = false;
                }
                if (csharp2cuda_temp_448)
#line 1128 "VectorModule.cs"
                {
#line 1129 "VectorModule.cs"
#line 1129 "VectorModule.cs"
                    float* csharp2cuda_temp_449 = &((output)->scalar_value);
#line 1129 "VectorModule.cs"
                    int csharp2cuda_temp_450 = (output)->boolean_value;
                    (*(csharp2cuda_temp_449) = ((float)(csharp2cuda_temp_450)));
#line 1130 "VectorModule.cs"
#line 1130 "VectorModule.cs"
                    int* csharp2cuda_temp_451 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_451) = 0);
                }
#line 1132 "VectorModule.cs"
                break;
            }
#line 1134 "VectorModule.cs"
        case 51:
        case 54:
        case 57:
#line 1137 "VectorModule.cs"
            if (((thread) == (0)))
#line 1138 "VectorModule.cs"
            {
#line 1139 "VectorModule.cs"
#line 1139 "VectorModule.cs"
                int csharp2cuda_temp_452 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_452);
#line 1140 "VectorModule.cs"
#line 1140 "VectorModule.cs"
                int csharp2cuda_temp_453 = (first)->count;
#line 1140 "VectorModule.cs"
                int csharp2cuda_temp_454 = (second)->count;
                if (((csharp2cuda_temp_453) != (csharp2cuda_temp_454)))
                {
#line 1140 "VectorModule.cs"
#line 1140 "VectorModule.cs"
                    int* csharp2cuda_temp_455 = &((output)->valid);
                    (*(csharp2cuda_temp_455) = 0);
                }
            }
#line 1142 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1143 "VectorModule.cs"
            {
#line 1143 "VectorModule.cs"
                bool csharp2cuda_temp_456 = (output)->valid;
#line 1143 "VectorModule.cs"
                int csharp2cuda_temp_457;
#line 1143 "VectorModule.cs"
                if (csharp2cuda_temp_456)
                {
#line 1143 "VectorModule.cs"
                    csharp2cuda_temp_457 = row;
                }
                else
                {
#line 1143 "VectorModule.cs"
                    csharp2cuda_temp_457 = 2147483647;
                }
#line 1143 "VectorModule.cs"
                int index = csharp2cuda_temp_457;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1144 "VectorModule.cs"
#line 1144 "VectorModule.cs"
                    int* csharp2cuda_temp_460 = &((boolean_result)[index]);
#line 1144 "VectorModule.cs"
                    bool csharp2cuda_temp_461;
#line 1144 "VectorModule.cs"
                    if (((opcode) == (51)))
                    {
#line 1144 "VectorModule.cs"
                        bool csharp2cuda_temp_462 = (boolean_a)[index];
#line 1144 "VectorModule.cs"
                        bool csharp2cuda_temp_463;
#line 1144 "VectorModule.cs"
                        if (csharp2cuda_temp_462)
                        {
#line 1144 "VectorModule.cs"
                            csharp2cuda_temp_463 = (boolean_b)[index];
                        }
                        else
                        {
#line 1144 "VectorModule.cs"
                            csharp2cuda_temp_463 = false;
                        }
#line 1144 "VectorModule.cs"
                        csharp2cuda_temp_461 = csharp2cuda_temp_463;
                    }
                    else
                    {
#line 1145 "VectorModule.cs"
                        bool csharp2cuda_temp_464;
#line 1145 "VectorModule.cs"
                        if (((opcode) == (54)))
                        {
#line 1145 "VectorModule.cs"
                            bool csharp2cuda_temp_465 = (boolean_a)[index];
#line 1145 "VectorModule.cs"
                            bool csharp2cuda_temp_466;
#line 1145 "VectorModule.cs"
                            if (!(csharp2cuda_temp_465))
                            {
#line 1145 "VectorModule.cs"
                                csharp2cuda_temp_466 = (boolean_b)[index];
                            }
                            else
                            {
#line 1145 "VectorModule.cs"
                                csharp2cuda_temp_466 = true;
                            }
#line 1145 "VectorModule.cs"
                            csharp2cuda_temp_464 = csharp2cuda_temp_466;
                        }
                        else
                        {
#line 1146 "VectorModule.cs"
                            int csharp2cuda_temp_467 = (boolean_a)[index];
#line 1146 "VectorModule.cs"
                            int csharp2cuda_temp_468 = (boolean_b)[index];
#line 1145 "VectorModule.cs"
                            csharp2cuda_temp_464 = ((csharp2cuda_temp_467) != (csharp2cuda_temp_468));
                        }
#line 1144 "VectorModule.cs"
                        csharp2cuda_temp_461 = csharp2cuda_temp_464;
                    }
                    (*(csharp2cuda_temp_460) = csharp2cuda_temp_461);
#line 1143 "VectorModule.cs"
                    int* csharp2cuda_temp_458 = &(index);
#line 1143 "VectorModule.cs"
                    int csharp2cuda_temp_459 = *(csharp2cuda_temp_458);
                    (*(csharp2cuda_temp_458) = csharp2cuda_i32_add(csharp2cuda_temp_459, threads));
                }
            }
#line 1147 "VectorModule.cs"
            break;
#line 1148 "VectorModule.cs"
        case 53:
#line 1149 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 1149 "VectorModule.cs"
#line 1149 "VectorModule.cs"
                int csharp2cuda_temp_469 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_469);
            }
#line 1150 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1151 "VectorModule.cs"
            {
#line 1151 "VectorModule.cs"
                bool csharp2cuda_temp_470 = (output)->valid;
#line 1151 "VectorModule.cs"
                int csharp2cuda_temp_471;
#line 1151 "VectorModule.cs"
                if (csharp2cuda_temp_470)
                {
#line 1151 "VectorModule.cs"
                    csharp2cuda_temp_471 = row;
                }
                else
                {
#line 1151 "VectorModule.cs"
                    csharp2cuda_temp_471 = 2147483647;
                }
#line 1151 "VectorModule.cs"
                int index = csharp2cuda_temp_471;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1152 "VectorModule.cs"
#line 1152 "VectorModule.cs"
                    int* csharp2cuda_temp_474 = &((boolean_result)[index]);
#line 1152 "VectorModule.cs"
                    bool csharp2cuda_temp_475 = (boolean_a)[index];
                    (*(csharp2cuda_temp_474) = (!(csharp2cuda_temp_475)));
#line 1151 "VectorModule.cs"
                    int* csharp2cuda_temp_472 = &(index);
#line 1151 "VectorModule.cs"
                    int csharp2cuda_temp_473 = *(csharp2cuda_temp_472);
                    (*(csharp2cuda_temp_472) = csharp2cuda_i32_add(csharp2cuda_temp_473, threads));
                }
            }
#line 1153 "VectorModule.cs"
            break;
#line 1154 "VectorModule.cs"
        case 56:
#line 1155 "VectorModule.cs"
            if (((thread) == (0)))
#line 1156 "VectorModule.cs"
            {
#line 1157 "VectorModule.cs"
                int count = 0;
#line 1158 "VectorModule.cs"
                {
#line 1158 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1158 "VectorModule.cs"
                        int csharp2cuda_temp_477 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_477))))
                            break;
#line 1159 "VectorModule.cs"
                        if ((boolean_a)[index])
                        {
#line 1159 "VectorModule.cs"
#line 1159 "VectorModule.cs"
                            int* csharp2cuda_temp_478 = &(count);
#line 1159 "VectorModule.cs"
                            int csharp2cuda_temp_479 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_478));
#line 1159 "VectorModule.cs"
                            float* csharp2cuda_temp_480 = &((result)[csharp2cuda_temp_479]);
                            (*(csharp2cuda_temp_480) = ((float)(index)));
                        }
#line 1158 "VectorModule.cs"
                        int* csharp2cuda_temp_476 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_476));
                    }
                }
#line 1160 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 1162 "VectorModule.cs"
            break;
#line 1163 "VectorModule.cs"
        default:
#line 1164 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 1164 "VectorModule.cs"
#line 1164 "VectorModule.cs"
                int* csharp2cuda_temp_481 = &((output)->valid);
                (*(csharp2cuda_temp_481) = 0);
            }
#line 1165 "VectorModule.cs"
            break;
    }
}

#line 511 "VectorModule.cs"
__device__ float mathblocks_vector_rank_at(
    const float* values,
    int count,
    int position)
#line 516 "VectorModule.cs"
{
#line 517 "VectorModule.cs"
    int less = 0;
#line 518 "VectorModule.cs"
    int equal = 0;
#line 519 "VectorModule.cs"
    {
#line 519 "VectorModule.cs"
        int other = 0;
        while (true)
        {
            if (!(((other) < (count))))
                break;
#line 520 "VectorModule.cs"
            {
#line 521 "VectorModule.cs"
#line 521 "VectorModule.cs"
                float csharp2cuda_temp_1 = (values)[other];
#line 521 "VectorModule.cs"
                float csharp2cuda_temp_2 = (values)[position];
                if (((csharp2cuda_temp_1) < (csharp2cuda_temp_2)))
                {
#line 521 "VectorModule.cs"
#line 521 "VectorModule.cs"
                    int* csharp2cuda_temp_3 = &(less);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                }
                else
                {
#line 522 "VectorModule.cs"
#line 522 "VectorModule.cs"
                    float csharp2cuda_temp_4 = (values)[other];
#line 522 "VectorModule.cs"
                    float csharp2cuda_temp_5 = (values)[position];
                    if (((csharp2cuda_temp_4) == (csharp2cuda_temp_5)))
                    {
#line 522 "VectorModule.cs"
#line 522 "VectorModule.cs"
                        int* csharp2cuda_temp_6 = &(equal);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                    }
                }
            }
#line 519 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(other);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 524 "VectorModule.cs"
#line 524 "VectorModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(__fadd_rn(((float)(equal)), 1.0f), 2.0f);
    return __fadd_rn(((float)(less)), csharp2cuda_temp_7);
}

#line 527 "VectorModule.cs"
__device__ void mathblocks_vector_standardize_moments(
    const float* values,
    int count,
    float* mean,
    float* deviation)
#line 533 "VectorModule.cs"
{
#line 534 "VectorModule.cs"
    float csharp2cuda_temp_0 = mathblocks_compensated_sum(values, count);
#line 534 "VectorModule.cs"
    float average = __fdiv_rn(csharp2cuda_temp_0, ((float)(count)));
#line 535 "VectorModule.cs"
    float variance = 0.0f;
#line 536 "VectorModule.cs"
    {
#line 536 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 537 "VectorModule.cs"
            {
#line 538 "VectorModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
#line 538 "VectorModule.cs"
                float difference = __fsub_rn(csharp2cuda_temp_2, average);
#line 539 "VectorModule.cs"
#line 539 "VectorModule.cs"
                float* csharp2cuda_temp_3 = &(variance);
#line 539 "VectorModule.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, __fmul_rn(difference, difference)));
            }
#line 536 "VectorModule.cs"
            int* csharp2cuda_temp_1 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 541 "VectorModule.cs"
#line 541 "VectorModule.cs"
    float* csharp2cuda_temp_5 = &(variance);
#line 541 "VectorModule.cs"
    float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
    (*(csharp2cuda_temp_5) = __fdiv_rn(csharp2cuda_temp_6, ((float)(count))));
#line 542 "VectorModule.cs"
#line 542 "VectorModule.cs"
    float* csharp2cuda_temp_7 = mean;
    (*(csharp2cuda_temp_7) = average);
#line 544 "VectorModule.cs"
#line 544 "VectorModule.cs"
    float* csharp2cuda_temp_8 = deviation;
#line 544 "VectorModule.cs"
    float csharp2cuda_temp_9;
#line 544 "VectorModule.cs"
    if (isfinite(variance))
    {
#line 544 "VectorModule.cs"
        csharp2cuda_temp_9 = mathblocks_square_root(variance);
    }
    else
    {
#line 544 "VectorModule.cs"
        csharp2cuda_temp_9 = mathblocks_quiet_nan();
    }
    (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
}

#line 550 "VectorModule.cs"
__device__ void mathblocks_vector_sync(int phase)
#line 552 "VectorModule.cs"
{
#line 553 "VectorModule.cs"
    if (((phase) != (2)))
    {
#line 554 "VectorModule.cs"
        __syncthreads();
    }
}