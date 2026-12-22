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

#line 113 "VectorModule.cs"
__device__ double mathblocks_compensated_absolute_sum(const double* values, int count);

#line 93 "VectorModule.cs"
__device__ double mathblocks_compensated_product_sum(
    const double* first,
    const double* second,
    int count);

#line 76 "VectorModule.cs"
__device__ double mathblocks_compensated_sum(const double* values, int count);

#line 268 "VectorModule.cs"
__device__ void mathblocks_copy_and_sort(
    const MathBlockSlot* input,
    MathBlockSlot* output);

#line 53 "VectorModule.cs"
__device__ double mathblocks_maximum(double first, double second);

#line 39 "VectorModule.cs"
__device__ double mathblocks_minimum(double first, double second);

#line 67 "VectorModule.cs"
__device__ bool mathblocks_nonnegative_integer(double value, int* result);

#line 301 "VectorModule.cs"
__device__ double mathblocks_quantile(
    const MathBlockSlot* input,
    MathBlockSlot* output,
    double probability);

#line 282 "VectorModule.cs"
__device__ double mathblocks_quantile_values(
    const double* values,
    int count,
    double* sorted,
    double probability);

#line 132 "VectorModule.cs"
__device__ bool mathblocks_result_fits(MathBlockSlot* output, long long count);

#line 140 "VectorModule.cs"
__device__ bool mathblocks_set_vector_shape(MathBlockSlot* output, int count);

#line 210 "VectorModule.cs"
__device__ void mathblocks_sort_copy_values(
    const double* source,
    int count,
    double* sorted);

#line 231 "VectorModule.cs"
__device__ void mathblocks_stable_index_order(const double* keys, int count, int* order, int* buffer);

#line 160 "VectorModule.cs"
__device__ double* mathblocks_stable_merge_sort(double* values, double* buffer, int count, bool descending);

#line 193 "VectorModule.cs"
__device__ void mathblocks_stable_sort_into(
    const double* values,
    int count,
    double* result,
    double* buffer,
    bool descending);

#line 343 "VectorModule.cs"
__device__ bool mathblocks_vector_arg_extreme_value(
    const double* values,
    int count,
    bool maximum,
    double* value);

#line 396 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 320 "VectorModule.cs"
__device__ bool mathblocks_vector_geometric_mean_value(
    const double* values,
    int count,
    double* logarithms,
    double* value);

#line 360 "VectorModule.cs"
__device__ double mathblocks_vector_rank_at(
    const double* values,
    int count,
    int position);

#line 376 "VectorModule.cs"
__device__ void mathblocks_vector_standardize_moments(
    const double* values,
    int count,
    double* mean,
    double* deviation);

#line 113 "VectorModule.cs"
__device__ double mathblocks_compensated_absolute_sum(const double* values, int count)
#line 115 "VectorModule.cs"
{
#line 116 "VectorModule.cs"
    double sum = 0.0;
#line 117 "VectorModule.cs"
    double correction = 0.0;
#line 118 "VectorModule.cs"
    {
#line 118 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 119 "VectorModule.cs"
            {
#line 120 "VectorModule.cs"
                double csharp2cuda_temp_1 = (values)[index];
#line 120 "VectorModule.cs"
                double value = fabs(csharp2cuda_temp_1);
#line 121 "VectorModule.cs"
                double next = __dadd_rn(sum, value);
#line 122 "VectorModule.cs"
#line 122 "VectorModule.cs"
                double* csharp2cuda_temp_2 = &(correction);
#line 122 "VectorModule.cs"
                double csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 122 "VectorModule.cs"
                double csharp2cuda_temp_4;
#line 122 "VectorModule.cs"
                if (((fabs(sum)) >= (fabs(value))))
                {
#line 122 "VectorModule.cs"
                    csharp2cuda_temp_4 = __dadd_rn(__dsub_rn(sum, next), value);
                }
                else
                {
#line 122 "VectorModule.cs"
                    csharp2cuda_temp_4 = __dadd_rn(__dsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_2) = __dadd_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 125 "VectorModule.cs"
#line 125 "VectorModule.cs"
                double* csharp2cuda_temp_5 = &(sum);
                (*(csharp2cuda_temp_5) = next);
            }
#line 118 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 127 "VectorModule.cs"
    return __dadd_rn(sum, correction);
}

#line 93 "VectorModule.cs"
__device__ double mathblocks_compensated_product_sum(
    const double* first,
    const double* second,
    int count)
#line 98 "VectorModule.cs"
{
#line 99 "VectorModule.cs"
    double sum = 0.0;
#line 100 "VectorModule.cs"
    double correction = 0.0;
#line 101 "VectorModule.cs"
    {
#line 101 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 102 "VectorModule.cs"
            {
#line 103 "VectorModule.cs"
                double csharp2cuda_temp_1 = (first)[index];
#line 103 "VectorModule.cs"
                double csharp2cuda_temp_2 = (second)[index];
#line 103 "VectorModule.cs"
                double value = __dmul_rn(csharp2cuda_temp_1, csharp2cuda_temp_2);
#line 104 "VectorModule.cs"
                double next = __dadd_rn(sum, value);
#line 105 "VectorModule.cs"
#line 105 "VectorModule.cs"
                double* csharp2cuda_temp_3 = &(correction);
#line 105 "VectorModule.cs"
                double csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 105 "VectorModule.cs"
                double csharp2cuda_temp_5;
#line 105 "VectorModule.cs"
                if (((fabs(sum)) >= (fabs(value))))
                {
#line 105 "VectorModule.cs"
                    csharp2cuda_temp_5 = __dadd_rn(__dsub_rn(sum, next), value);
                }
                else
                {
#line 105 "VectorModule.cs"
                    csharp2cuda_temp_5 = __dadd_rn(__dsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_3) = __dadd_rn(csharp2cuda_temp_4, csharp2cuda_temp_5));
#line 108 "VectorModule.cs"
#line 108 "VectorModule.cs"
                double* csharp2cuda_temp_6 = &(sum);
                (*(csharp2cuda_temp_6) = next);
            }
#line 101 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 110 "VectorModule.cs"
    return __dadd_rn(sum, correction);
}

#line 76 "VectorModule.cs"
__device__ double mathblocks_compensated_sum(const double* values, int count)
#line 78 "VectorModule.cs"
{
#line 79 "VectorModule.cs"
    double sum = 0.0;
#line 80 "VectorModule.cs"
    double correction = 0.0;
#line 81 "VectorModule.cs"
    {
#line 81 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 82 "VectorModule.cs"
            {
#line 83 "VectorModule.cs"
                double value = (values)[index];
#line 84 "VectorModule.cs"
                double next = __dadd_rn(sum, value);
#line 85 "VectorModule.cs"
#line 85 "VectorModule.cs"
                double* csharp2cuda_temp_1 = &(correction);
#line 85 "VectorModule.cs"
                double csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 85 "VectorModule.cs"
                double csharp2cuda_temp_3;
#line 85 "VectorModule.cs"
                if (((fabs(sum)) >= (fabs(value))))
                {
#line 85 "VectorModule.cs"
                    csharp2cuda_temp_3 = __dadd_rn(__dsub_rn(sum, next), value);
                }
                else
                {
#line 85 "VectorModule.cs"
                    csharp2cuda_temp_3 = __dadd_rn(__dsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_1) = __dadd_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 88 "VectorModule.cs"
#line 88 "VectorModule.cs"
                double* csharp2cuda_temp_4 = &(sum);
                (*(csharp2cuda_temp_4) = next);
            }
#line 81 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 90 "VectorModule.cs"
    return __dadd_rn(sum, correction);
}

#line 268 "VectorModule.cs"
__device__ void mathblocks_copy_and_sort(
    const MathBlockSlot* input,
    MathBlockSlot* output)
#line 272 "VectorModule.cs"
{
#line 273 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_0 = (output)->scratch_pointer;
#line 273 "VectorModule.cs"
    double* scratch = ((double*)(csharp2cuda_temp_0));
#line 274 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_1 = (input)->data_pointer;
#line 274 "VectorModule.cs"
    const double* source = ((double*)(csharp2cuda_temp_1));
#line 275 "VectorModule.cs"
#line 275 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_2 = (output)->data_pointer;
    if (((csharp2cuda_temp_2) != (((unsigned long long)(0)))))
    {
#line 276 "VectorModule.cs"
#line 276 "VectorModule.cs"
        int csharp2cuda_temp_3 = (input)->count;
#line 276 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_4 = (output)->data_pointer;
        mathblocks_stable_sort_into(source, csharp2cuda_temp_3, ((double*)(csharp2cuda_temp_4)), scratch, false);
    }
    else
    {
#line 278 "VectorModule.cs"
#line 278 "VectorModule.cs"
        int csharp2cuda_temp_5 = (input)->count;
#line 278 "VectorModule.cs"
        int csharp2cuda_temp_6 = (input)->count;
        mathblocks_stable_sort_into(source, csharp2cuda_temp_5, scratch, csharp2cuda_pointer_add(scratch, csharp2cuda_temp_6), false);
    }
}

#line 53 "VectorModule.cs"
__device__ double mathblocks_maximum(double first, double second)
#line 55 "VectorModule.cs"
{
#line 56 "VectorModule.cs"
#line 56 "VectorModule.cs"
    bool csharp2cuda_temp_0;
#line 56 "VectorModule.cs"
    if (!(isnan(first)))
    {
#line 56 "VectorModule.cs"
        csharp2cuda_temp_0 = isnan(second);
    }
    else
    {
#line 56 "VectorModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 57 "VectorModule.cs"
        return mathblocks_quiet_nan();
    }
#line 58 "VectorModule.cs"
    if (((first) > (second)))
    {
#line 59 "VectorModule.cs"
        return first;
    }
#line 60 "VectorModule.cs"
    if (((second) > (first)))
    {
#line 61 "VectorModule.cs"
        return second;
    }
#line 62 "VectorModule.cs"
    if (((first) == (0.0)))
    {
#line 63 "VectorModule.cs"
#line 63 "VectorModule.cs"
        double csharp2cuda_temp_1;
#line 63 "VectorModule.cs"
        if (signbit(first))
        {
#line 63 "VectorModule.cs"
            csharp2cuda_temp_1 = second;
        }
        else
        {
#line 63 "VectorModule.cs"
            csharp2cuda_temp_1 = first;
        }
        return csharp2cuda_temp_1;
    }
#line 64 "VectorModule.cs"
    return first;
}

#line 39 "VectorModule.cs"
__device__ double mathblocks_minimum(double first, double second)
#line 41 "VectorModule.cs"
{
#line 42 "VectorModule.cs"
#line 42 "VectorModule.cs"
    bool csharp2cuda_temp_0;
#line 42 "VectorModule.cs"
    if (!(isnan(first)))
    {
#line 42 "VectorModule.cs"
        csharp2cuda_temp_0 = isnan(second);
    }
    else
    {
#line 42 "VectorModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 43 "VectorModule.cs"
        return mathblocks_quiet_nan();
    }
#line 44 "VectorModule.cs"
    if (((first) < (second)))
    {
#line 45 "VectorModule.cs"
        return first;
    }
#line 46 "VectorModule.cs"
    if (((second) < (first)))
    {
#line 47 "VectorModule.cs"
        return second;
    }
#line 48 "VectorModule.cs"
    if (((first) == (0.0)))
    {
#line 49 "VectorModule.cs"
#line 49 "VectorModule.cs"
        double csharp2cuda_temp_1;
#line 49 "VectorModule.cs"
        if (signbit(first))
        {
#line 49 "VectorModule.cs"
            csharp2cuda_temp_1 = first;
        }
        else
        {
#line 49 "VectorModule.cs"
            csharp2cuda_temp_1 = second;
        }
        return csharp2cuda_temp_1;
    }
#line 50 "VectorModule.cs"
    return first;
}

#line 67 "VectorModule.cs"
__device__ bool mathblocks_nonnegative_integer(double value, int* result)
#line 69 "VectorModule.cs"
{
#line 70 "VectorModule.cs"
#line 70 "VectorModule.cs"
    bool csharp2cuda_temp_0;
#line 70 "VectorModule.cs"
    if (!(((value) < (0.0))))
    {
#line 70 "VectorModule.cs"
        csharp2cuda_temp_0 = ((value) > (2147483647.0));
    }
    else
    {
#line 70 "VectorModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 70 "VectorModule.cs"
    bool csharp2cuda_temp_1;
#line 70 "VectorModule.cs"
    if (!(csharp2cuda_temp_0))
    {
#line 70 "VectorModule.cs"
        csharp2cuda_temp_1 = ((value) != (trunc(value)));
    }
    else
    {
#line 70 "VectorModule.cs"
        csharp2cuda_temp_1 = true;
    }
    if (csharp2cuda_temp_1)
    {
#line 71 "VectorModule.cs"
        return false;
    }
#line 72 "VectorModule.cs"
#line 72 "VectorModule.cs"
    int* csharp2cuda_temp_2 = result;
    (*(csharp2cuda_temp_2) = csharp2cuda_f64_to_i32(value));
#line 73 "VectorModule.cs"
    return true;
}

#line 301 "VectorModule.cs"
__device__ double mathblocks_quantile(
    const MathBlockSlot* input,
    MathBlockSlot* output,
    double probability)
#line 306 "VectorModule.cs"
{
#line 307 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_0 = (output)->scratch_pointer;
#line 307 "VectorModule.cs"
    double* sorted = ((double*)(csharp2cuda_temp_0));
#line 308 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_1 = (input)->data_pointer;
#line 308 "VectorModule.cs"
    const double* source = ((double*)(csharp2cuda_temp_1));
#line 309 "VectorModule.cs"
    int count = (input)->count;
#line 310 "VectorModule.cs"
    mathblocks_stable_sort_into(source, count, sorted, csharp2cuda_pointer_add(sorted, count), false);
#line 311 "VectorModule.cs"
    if (((count) == (1)))
    {
#line 312 "VectorModule.cs"
        return (sorted)[0];
    }
#line 313 "VectorModule.cs"
    double position = __dmul_rn(probability, ((double)(csharp2cuda_i32_sub(count, 1))));
#line 314 "VectorModule.cs"
    int lower = csharp2cuda_f64_to_i32(floor(position));
#line 315 "VectorModule.cs"
    int upper = csharp2cuda_f64_to_i32(ceil(position));
#line 316 "VectorModule.cs"
    double weight = __dsub_rn(position, ((double)(lower)));
#line 317 "VectorModule.cs"
#line 317 "VectorModule.cs"
    double csharp2cuda_temp_2 = (sorted)[lower];
#line 317 "VectorModule.cs"
    double csharp2cuda_temp_3 = (sorted)[upper];
    return __dadd_rn(__dmul_rn(csharp2cuda_temp_2, __dsub_rn(1.0, weight)), __dmul_rn(csharp2cuda_temp_3, weight));
}

#line 282 "VectorModule.cs"
__device__ double mathblocks_quantile_values(
    const double* values,
    int count,
    double* sorted,
    double probability)
#line 288 "VectorModule.cs"
{
#line 289 "VectorModule.cs"
    mathblocks_sort_copy_values(values, count, sorted);
#line 290 "VectorModule.cs"
    if (((count) == (1)))
    {
#line 291 "VectorModule.cs"
        return (sorted)[0];
    }
#line 292 "VectorModule.cs"
    double position = __dmul_rn(probability, ((double)(csharp2cuda_i32_sub(count, 1))));
#line 293 "VectorModule.cs"
    int lower = csharp2cuda_f64_to_i32(floor(position));
#line 294 "VectorModule.cs"
    int upper = csharp2cuda_f64_to_i32(ceil(position));
#line 295 "VectorModule.cs"
    double weight = __dsub_rn(position, ((double)(lower)));
#line 296 "VectorModule.cs"
#line 296 "VectorModule.cs"
    double csharp2cuda_temp_0 = (sorted)[lower];
#line 296 "VectorModule.cs"
    double csharp2cuda_temp_1 = (sorted)[upper];
    return __dadd_rn(__dmul_rn(csharp2cuda_temp_0, __dsub_rn(1.0, weight)), __dmul_rn(csharp2cuda_temp_1, weight));
}

#line 132 "VectorModule.cs"
__device__ bool mathblocks_result_fits(MathBlockSlot* output, long long count)
#line 134 "VectorModule.cs"
{
#line 135 "VectorModule.cs"
#line 135 "VectorModule.cs"
    bool csharp2cuda_temp_0;
#line 135 "VectorModule.cs"
    if (((count) >= (((long long)(0)))))
    {
#line 135 "VectorModule.cs"
        int csharp2cuda_temp_1 = (output)->capacity;
#line 135 "VectorModule.cs"
        csharp2cuda_temp_0 = ((count) <= (((long long)(csharp2cuda_temp_1))));
    }
    else
    {
#line 135 "VectorModule.cs"
        csharp2cuda_temp_0 = false;
    }
    return csharp2cuda_temp_0;
}

#line 140 "VectorModule.cs"
__device__ bool mathblocks_set_vector_shape(MathBlockSlot* output, int count)
#line 142 "VectorModule.cs"
{
#line 143 "VectorModule.cs"
    bool fits = mathblocks_result_fits(output, ((long long)(count)));
#line 144 "VectorModule.cs"
    if (((threadIdx.x) == (0)))
#line 145 "VectorModule.cs"
    {
#line 146 "VectorModule.cs"
#line 146 "VectorModule.cs"
        int* csharp2cuda_temp_0 = &((output)->rows);
        (*(csharp2cuda_temp_0) = count);
#line 147 "VectorModule.cs"
#line 147 "VectorModule.cs"
        int* csharp2cuda_temp_1 = &((output)->columns);
        (*(csharp2cuda_temp_1) = 0);
#line 148 "VectorModule.cs"
#line 148 "VectorModule.cs"
        int* csharp2cuda_temp_2 = &((output)->count);
        (*(csharp2cuda_temp_2) = count);
#line 149 "VectorModule.cs"
        if ((!(fits)))
        {
#line 150 "VectorModule.cs"
#line 150 "VectorModule.cs"
            int* csharp2cuda_temp_3 = &((output)->valid);
            (*(csharp2cuda_temp_3) = 0);
        }
    }
#line 152 "VectorModule.cs"
    return fits;
}

#line 210 "VectorModule.cs"
__device__ void mathblocks_sort_copy_values(
    const double* source,
    int count,
    double* sorted)
#line 215 "VectorModule.cs"
{
#line 216 "VectorModule.cs"
    {
#line 216 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 217 "VectorModule.cs"
            {
#line 218 "VectorModule.cs"
                double value = (source)[index];
#line 219 "VectorModule.cs"
                int position = index;
#line 220 "VectorModule.cs"
                while (true)
                {
#line 220 "VectorModule.cs"
                    bool csharp2cuda_temp_1;
#line 220 "VectorModule.cs"
                    if (((position) > (0)))
                    {
#line 220 "VectorModule.cs"
                        double csharp2cuda_temp_2 = (sorted)[csharp2cuda_i32_sub(position, 1)];
#line 220 "VectorModule.cs"
                        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) > (value));
                    }
                    else
                    {
#line 220 "VectorModule.cs"
                        csharp2cuda_temp_1 = false;
                    }
                    if (!(csharp2cuda_temp_1))
                        break;
#line 221 "VectorModule.cs"
                    {
#line 222 "VectorModule.cs"
#line 222 "VectorModule.cs"
                        double* csharp2cuda_temp_3 = &((sorted)[position]);
#line 222 "VectorModule.cs"
                        double csharp2cuda_temp_4 = (sorted)[csharp2cuda_i32_sub(position, 1)];
                        (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 223 "VectorModule.cs"
#line 223 "VectorModule.cs"
                        int* csharp2cuda_temp_5 = &(position);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
                    }
                }
#line 225 "VectorModule.cs"
#line 225 "VectorModule.cs"
                double* csharp2cuda_temp_6 = &((sorted)[position]);
                (*(csharp2cuda_temp_6) = value);
            }
#line 216 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 231 "VectorModule.cs"
__device__ void mathblocks_stable_index_order(const double* keys, int count, int* order, int* buffer)
#line 233 "VectorModule.cs"
{
#line 234 "VectorModule.cs"
    {
#line 234 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 235 "VectorModule.cs"
#line 235 "VectorModule.cs"
            int* csharp2cuda_temp_1 = &((order)[index]);
            (*(csharp2cuda_temp_1) = index);
#line 234 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 236 "VectorModule.cs"
    int* source = order;
#line 237 "VectorModule.cs"
    int* target = buffer;
#line 238 "VectorModule.cs"
    {
#line 238 "VectorModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 239 "VectorModule.cs"
            {
#line 240 "VectorModule.cs"
                {
#line 240 "VectorModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 241 "VectorModule.cs"
                        {
#line 242 "VectorModule.cs"
                            int csharp2cuda_temp_6;
#line 242 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 242 "VectorModule.cs"
                                csharp2cuda_temp_6 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 242 "VectorModule.cs"
                                csharp2cuda_temp_6 = count;
                            }
#line 242 "VectorModule.cs"
                            int middle = csharp2cuda_temp_6;
#line 243 "VectorModule.cs"
                            int csharp2cuda_temp_7;
#line 243 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 243 "VectorModule.cs"
                                csharp2cuda_temp_7 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 243 "VectorModule.cs"
                                csharp2cuda_temp_7 = count;
                            }
#line 243 "VectorModule.cs"
                            int end = csharp2cuda_temp_7;
#line 244 "VectorModule.cs"
                            int left = start;
#line 245 "VectorModule.cs"
                            int right = middle;
#line 246 "VectorModule.cs"
                            int position = start;
#line 247 "VectorModule.cs"
                            while (true)
                            {
#line 247 "VectorModule.cs"
                                bool csharp2cuda_temp_8;
#line 247 "VectorModule.cs"
                                if (((left) < (middle)))
                                {
#line 247 "VectorModule.cs"
                                    csharp2cuda_temp_8 = ((right) < (end));
                                }
                                else
                                {
#line 247 "VectorModule.cs"
                                    csharp2cuda_temp_8 = false;
                                }
                                if (!(csharp2cuda_temp_8))
                                    break;
#line 248 "VectorModule.cs"
                                {
#line 249 "VectorModule.cs"
                                    int csharp2cuda_temp_9 = (source)[right];
#line 249 "VectorModule.cs"
                                    double csharp2cuda_temp_10 = (keys)[csharp2cuda_temp_9];
#line 249 "VectorModule.cs"
                                    int csharp2cuda_temp_11 = (source)[left];
#line 249 "VectorModule.cs"
                                    double csharp2cuda_temp_12 = (keys)[csharp2cuda_temp_11];
#line 249 "VectorModule.cs"
                                    bool take_right = ((csharp2cuda_temp_10) < (csharp2cuda_temp_12));
#line 250 "VectorModule.cs"
#line 250 "VectorModule.cs"
                                    int* csharp2cuda_temp_13 = &(position);
#line 250 "VectorModule.cs"
                                    int csharp2cuda_temp_14 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
#line 250 "VectorModule.cs"
                                    int* csharp2cuda_temp_15 = &((target)[csharp2cuda_temp_14]);
#line 250 "VectorModule.cs"
                                    int csharp2cuda_temp_16;
#line 250 "VectorModule.cs"
                                    if (take_right)
                                    {
#line 250 "VectorModule.cs"
                                        int* csharp2cuda_temp_17 = &(right);
#line 250 "VectorModule.cs"
                                        int csharp2cuda_temp_18 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_17));
#line 250 "VectorModule.cs"
                                        csharp2cuda_temp_16 = (source)[csharp2cuda_temp_18];
                                    }
                                    else
                                    {
#line 250 "VectorModule.cs"
                                        int* csharp2cuda_temp_19 = &(left);
#line 250 "VectorModule.cs"
                                        int csharp2cuda_temp_20 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_19));
#line 250 "VectorModule.cs"
                                        csharp2cuda_temp_16 = (source)[csharp2cuda_temp_20];
                                    }
                                    (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
                                }
                            }
#line 252 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 253 "VectorModule.cs"
#line 253 "VectorModule.cs"
                                int* csharp2cuda_temp_21 = &(position);
#line 253 "VectorModule.cs"
                                int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 253 "VectorModule.cs"
                                int* csharp2cuda_temp_23 = &((target)[csharp2cuda_temp_22]);
#line 253 "VectorModule.cs"
                                int* csharp2cuda_temp_24 = &(left);
#line 253 "VectorModule.cs"
                                int csharp2cuda_temp_25 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
#line 253 "VectorModule.cs"
                                int csharp2cuda_temp_26 = (source)[csharp2cuda_temp_25];
                                (*(csharp2cuda_temp_23) = csharp2cuda_temp_26);
                            }
#line 254 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 255 "VectorModule.cs"
#line 255 "VectorModule.cs"
                                int* csharp2cuda_temp_27 = &(position);
#line 255 "VectorModule.cs"
                                int csharp2cuda_temp_28 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 255 "VectorModule.cs"
                                int* csharp2cuda_temp_29 = &((target)[csharp2cuda_temp_28]);
#line 255 "VectorModule.cs"
                                int* csharp2cuda_temp_30 = &(right);
#line 255 "VectorModule.cs"
                                int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 255 "VectorModule.cs"
                                int csharp2cuda_temp_32 = (source)[csharp2cuda_temp_31];
                                (*(csharp2cuda_temp_29) = csharp2cuda_temp_32);
                            }
                        }
#line 240 "VectorModule.cs"
                        int* csharp2cuda_temp_4 = &(start);
#line 240 "VectorModule.cs"
                        int csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
                        (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(csharp2cuda_temp_5, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 257 "VectorModule.cs"
                int* sorted = target;
#line 258 "VectorModule.cs"
#line 258 "VectorModule.cs"
                int** csharp2cuda_temp_33 = &(target);
                (*(csharp2cuda_temp_33) = source);
#line 259 "VectorModule.cs"
#line 259 "VectorModule.cs"
                int** csharp2cuda_temp_34 = &(source);
                (*(csharp2cuda_temp_34) = sorted);
            }
#line 238 "VectorModule.cs"
            int* csharp2cuda_temp_2 = &(width);
#line 238 "VectorModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, width));
        }
    }
#line 261 "VectorModule.cs"
    if (((((void*)(source))) != (((void*)(order)))))
    {
#line 262 "VectorModule.cs"
        {
#line 262 "VectorModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 263 "VectorModule.cs"
#line 263 "VectorModule.cs"
                int* csharp2cuda_temp_36 = &((order)[index]);
#line 263 "VectorModule.cs"
                int csharp2cuda_temp_37 = (source)[index];
                (*(csharp2cuda_temp_36) = csharp2cuda_temp_37);
#line 262 "VectorModule.cs"
                int* csharp2cuda_temp_35 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
            }
        }
    }
}

#line 160 "VectorModule.cs"
__device__ double* mathblocks_stable_merge_sort(double* values, double* buffer, int count, bool descending)
#line 162 "VectorModule.cs"
{
#line 163 "VectorModule.cs"
    double* source = values;
#line 164 "VectorModule.cs"
    double* target = buffer;
#line 165 "VectorModule.cs"
    {
#line 165 "VectorModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 166 "VectorModule.cs"
            {
#line 167 "VectorModule.cs"
                {
#line 167 "VectorModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 168 "VectorModule.cs"
                        {
#line 169 "VectorModule.cs"
                            int csharp2cuda_temp_4;
#line 169 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 169 "VectorModule.cs"
                                csharp2cuda_temp_4 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 169 "VectorModule.cs"
                                csharp2cuda_temp_4 = count;
                            }
#line 169 "VectorModule.cs"
                            int middle = csharp2cuda_temp_4;
#line 170 "VectorModule.cs"
                            int csharp2cuda_temp_5;
#line 170 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 170 "VectorModule.cs"
                                csharp2cuda_temp_5 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 170 "VectorModule.cs"
                                csharp2cuda_temp_5 = count;
                            }
#line 170 "VectorModule.cs"
                            int end = csharp2cuda_temp_5;
#line 171 "VectorModule.cs"
                            int left = start;
#line 172 "VectorModule.cs"
                            int right = middle;
#line 173 "VectorModule.cs"
                            int position = start;
#line 174 "VectorModule.cs"
                            while (true)
                            {
#line 174 "VectorModule.cs"
                                bool csharp2cuda_temp_6;
#line 174 "VectorModule.cs"
                                if (((left) < (middle)))
                                {
#line 174 "VectorModule.cs"
                                    csharp2cuda_temp_6 = ((right) < (end));
                                }
                                else
                                {
#line 174 "VectorModule.cs"
                                    csharp2cuda_temp_6 = false;
                                }
                                if (!(csharp2cuda_temp_6))
                                    break;
#line 175 "VectorModule.cs"
                                {
#line 176 "VectorModule.cs"
                                    bool csharp2cuda_temp_7;
#line 176 "VectorModule.cs"
                                    if (descending)
                                    {
#line 176 "VectorModule.cs"
                                        double csharp2cuda_temp_8 = (source)[right];
#line 176 "VectorModule.cs"
                                        double csharp2cuda_temp_9 = (source)[left];
#line 176 "VectorModule.cs"
                                        csharp2cuda_temp_7 = ((csharp2cuda_temp_8) > (csharp2cuda_temp_9));
                                    }
                                    else
                                    {
#line 176 "VectorModule.cs"
                                        double csharp2cuda_temp_10 = (source)[right];
#line 176 "VectorModule.cs"
                                        double csharp2cuda_temp_11 = (source)[left];
#line 176 "VectorModule.cs"
                                        csharp2cuda_temp_7 = ((csharp2cuda_temp_10) < (csharp2cuda_temp_11));
                                    }
#line 176 "VectorModule.cs"
                                    bool take_right = csharp2cuda_temp_7;
#line 177 "VectorModule.cs"
#line 177 "VectorModule.cs"
                                    int* csharp2cuda_temp_12 = &(position);
#line 177 "VectorModule.cs"
                                    int csharp2cuda_temp_13 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 177 "VectorModule.cs"
                                    double* csharp2cuda_temp_14 = &((target)[csharp2cuda_temp_13]);
#line 177 "VectorModule.cs"
                                    double csharp2cuda_temp_15;
#line 177 "VectorModule.cs"
                                    if (take_right)
                                    {
#line 177 "VectorModule.cs"
                                        int* csharp2cuda_temp_16 = &(right);
#line 177 "VectorModule.cs"
                                        int csharp2cuda_temp_17 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
#line 177 "VectorModule.cs"
                                        csharp2cuda_temp_15 = (source)[csharp2cuda_temp_17];
                                    }
                                    else
                                    {
#line 177 "VectorModule.cs"
                                        int* csharp2cuda_temp_18 = &(left);
#line 177 "VectorModule.cs"
                                        int csharp2cuda_temp_19 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
#line 177 "VectorModule.cs"
                                        csharp2cuda_temp_15 = (source)[csharp2cuda_temp_19];
                                    }
                                    (*(csharp2cuda_temp_14) = csharp2cuda_temp_15);
                                }
                            }
#line 179 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 180 "VectorModule.cs"
#line 180 "VectorModule.cs"
                                int* csharp2cuda_temp_20 = &(position);
#line 180 "VectorModule.cs"
                                int csharp2cuda_temp_21 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_20));
#line 180 "VectorModule.cs"
                                double* csharp2cuda_temp_22 = &((target)[csharp2cuda_temp_21]);
#line 180 "VectorModule.cs"
                                int* csharp2cuda_temp_23 = &(left);
#line 180 "VectorModule.cs"
                                int csharp2cuda_temp_24 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_23));
#line 180 "VectorModule.cs"
                                double csharp2cuda_temp_25 = (source)[csharp2cuda_temp_24];
                                (*(csharp2cuda_temp_22) = csharp2cuda_temp_25);
                            }
#line 181 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 182 "VectorModule.cs"
#line 182 "VectorModule.cs"
                                int* csharp2cuda_temp_26 = &(position);
#line 182 "VectorModule.cs"
                                int csharp2cuda_temp_27 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_26));
#line 182 "VectorModule.cs"
                                double* csharp2cuda_temp_28 = &((target)[csharp2cuda_temp_27]);
#line 182 "VectorModule.cs"
                                int* csharp2cuda_temp_29 = &(right);
#line 182 "VectorModule.cs"
                                int csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
#line 182 "VectorModule.cs"
                                double csharp2cuda_temp_31 = (source)[csharp2cuda_temp_30];
                                (*(csharp2cuda_temp_28) = csharp2cuda_temp_31);
                            }
                        }
#line 167 "VectorModule.cs"
                        int* csharp2cuda_temp_2 = &(start);
#line 167 "VectorModule.cs"
                        int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                        (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 184 "VectorModule.cs"
                double* sorted = target;
#line 185 "VectorModule.cs"
#line 185 "VectorModule.cs"
                double** csharp2cuda_temp_32 = &(target);
                (*(csharp2cuda_temp_32) = source);
#line 186 "VectorModule.cs"
#line 186 "VectorModule.cs"
                double** csharp2cuda_temp_33 = &(source);
                (*(csharp2cuda_temp_33) = sorted);
            }
#line 165 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(width);
#line 165 "VectorModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, width));
        }
    }
#line 188 "VectorModule.cs"
    return source;
}

#line 193 "VectorModule.cs"
__device__ void mathblocks_stable_sort_into(
    const double* values,
    int count,
    double* result,
    double* buffer,
    bool descending)
#line 200 "VectorModule.cs"
{
#line 201 "VectorModule.cs"
    {
#line 201 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 202 "VectorModule.cs"
#line 202 "VectorModule.cs"
            double* csharp2cuda_temp_1 = &((result)[index]);
#line 202 "VectorModule.cs"
            double csharp2cuda_temp_2 = (values)[index];
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 201 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 203 "VectorModule.cs"
    double* sorted = mathblocks_stable_merge_sort(result, buffer, count, descending);
#line 204 "VectorModule.cs"
    if (((((void*)(sorted))) != (((void*)(result)))))
    {
#line 205 "VectorModule.cs"
        {
#line 205 "VectorModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 206 "VectorModule.cs"
#line 206 "VectorModule.cs"
                double* csharp2cuda_temp_4 = &((result)[index]);
#line 206 "VectorModule.cs"
                double csharp2cuda_temp_5 = (sorted)[index];
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 205 "VectorModule.cs"
                int* csharp2cuda_temp_3 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
            }
        }
    }
}

#line 343 "VectorModule.cs"
__device__ bool mathblocks_vector_arg_extreme_value(
    const double* values,
    int count,
    bool maximum,
    double* value)
#line 349 "VectorModule.cs"
{
#line 350 "VectorModule.cs"
    if (((count) <= (0)))
    {
#line 351 "VectorModule.cs"
        return false;
    }
#line 352 "VectorModule.cs"
    int selected = 0;
#line 353 "VectorModule.cs"
    {
#line 353 "VectorModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 354 "VectorModule.cs"
#line 354 "VectorModule.cs"
            bool csharp2cuda_temp_1;
#line 354 "VectorModule.cs"
            if (maximum)
            {
#line 354 "VectorModule.cs"
                double csharp2cuda_temp_2 = (values)[index];
#line 354 "VectorModule.cs"
                double csharp2cuda_temp_3 = (values)[selected];
#line 354 "VectorModule.cs"
                csharp2cuda_temp_1 = ((csharp2cuda_temp_2) > (csharp2cuda_temp_3));
            }
            else
            {
#line 354 "VectorModule.cs"
                double csharp2cuda_temp_4 = (values)[index];
#line 354 "VectorModule.cs"
                double csharp2cuda_temp_5 = (values)[selected];
#line 354 "VectorModule.cs"
                csharp2cuda_temp_1 = ((csharp2cuda_temp_4) < (csharp2cuda_temp_5));
            }
            if (csharp2cuda_temp_1)
            {
#line 354 "VectorModule.cs"
#line 354 "VectorModule.cs"
                int* csharp2cuda_temp_6 = &(selected);
                (*(csharp2cuda_temp_6) = index);
            }
#line 353 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 355 "VectorModule.cs"
#line 355 "VectorModule.cs"
    double* csharp2cuda_temp_7 = value;
    (*(csharp2cuda_temp_7) = ((double)(selected)));
#line 356 "VectorModule.cs"
    return true;
}

#line 396 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 402 "VectorModule.cs"
{
#line 403 "VectorModule.cs"
    int thread = threadIdx.x;
#line 404 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 404 "VectorModule.cs"
    if (((input_count) > (0)))
    {
#line 404 "VectorModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 404 "VectorModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 404 "VectorModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 405 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 405 "VectorModule.cs"
    if (((input_count) > (1)))
    {
#line 405 "VectorModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 405 "VectorModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 405 "VectorModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 406 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 406 "VectorModule.cs"
    if (((input_count) > (2)))
    {
#line 406 "VectorModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 406 "VectorModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 406 "VectorModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 408 "VectorModule.cs"
    if (((thread) == (0)))
#line 409 "VectorModule.cs"
    {
#line 410 "VectorModule.cs"
#line 410 "VectorModule.cs"
        double* csharp2cuda_temp_3 = &((output)->scalar_value);
        (*(csharp2cuda_temp_3) = 0.0);
#line 411 "VectorModule.cs"
#line 411 "VectorModule.cs"
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
        (*(csharp2cuda_temp_4) = 0);
#line 412 "VectorModule.cs"
#line 412 "VectorModule.cs"
        int* csharp2cuda_temp_5 = &((output)->rows);
        (*(csharp2cuda_temp_5) = 0);
#line 413 "VectorModule.cs"
#line 413 "VectorModule.cs"
        int* csharp2cuda_temp_6 = &((output)->columns);
        (*(csharp2cuda_temp_6) = 0);
#line 414 "VectorModule.cs"
#line 414 "VectorModule.cs"
        int* csharp2cuda_temp_7 = &((output)->count);
        (*(csharp2cuda_temp_7) = 0);
#line 415 "VectorModule.cs"
#line 415 "VectorModule.cs"
        int* csharp2cuda_temp_8 = &((output)->valid);
#line 415 "VectorModule.cs"
        bool csharp2cuda_temp_9;
#line 415 "VectorModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 415 "VectorModule.cs"
            csharp2cuda_temp_9 = (first)->valid;
        }
        else
        {
#line 415 "VectorModule.cs"
            csharp2cuda_temp_9 = true;
        }
        (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
#line 416 "VectorModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 417 "VectorModule.cs"
#line 417 "VectorModule.cs"
            int* csharp2cuda_temp_10 = &((output)->valid);
#line 417 "VectorModule.cs"
            bool csharp2cuda_temp_11 = (output)->valid;
#line 417 "VectorModule.cs"
            bool csharp2cuda_temp_12;
#line 417 "VectorModule.cs"
            if (csharp2cuda_temp_11)
            {
#line 417 "VectorModule.cs"
                csharp2cuda_temp_12 = (second)->valid;
            }
            else
            {
#line 417 "VectorModule.cs"
                csharp2cuda_temp_12 = false;
            }
            (*(csharp2cuda_temp_10) = csharp2cuda_temp_12);
        }
#line 418 "VectorModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 419 "VectorModule.cs"
#line 419 "VectorModule.cs"
            int* csharp2cuda_temp_13 = &((output)->valid);
#line 419 "VectorModule.cs"
            bool csharp2cuda_temp_14 = (output)->valid;
#line 419 "VectorModule.cs"
            bool csharp2cuda_temp_15;
#line 419 "VectorModule.cs"
            if (csharp2cuda_temp_14)
            {
#line 419 "VectorModule.cs"
                csharp2cuda_temp_15 = (third)->valid;
            }
            else
            {
#line 419 "VectorModule.cs"
                csharp2cuda_temp_15 = false;
            }
            (*(csharp2cuda_temp_13) = csharp2cuda_temp_15);
        }
    }
#line 421 "VectorModule.cs"
    __syncthreads();
#line 422 "VectorModule.cs"
#line 422 "VectorModule.cs"
    bool csharp2cuda_temp_16 = (output)->valid;
    if ((!(csharp2cuda_temp_16)))
    {
#line 423 "VectorModule.cs"
        return;
    }
#line 425 "VectorModule.cs"
    double* csharp2cuda_temp_17;
#line 425 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 425 "VectorModule.cs"
        csharp2cuda_temp_17 = ((double*)(nullptr));
    }
    else
    {
#line 425 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_18 = (first)->data_pointer;
#line 425 "VectorModule.cs"
        csharp2cuda_temp_17 = ((double*)(csharp2cuda_temp_18));
    }
#line 425 "VectorModule.cs"
    const double* a = csharp2cuda_temp_17;
#line 426 "VectorModule.cs"
    double* csharp2cuda_temp_19;
#line 426 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 426 "VectorModule.cs"
        csharp2cuda_temp_19 = ((double*)(nullptr));
    }
    else
    {
#line 426 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_20 = (second)->data_pointer;
#line 426 "VectorModule.cs"
        csharp2cuda_temp_19 = ((double*)(csharp2cuda_temp_20));
    }
#line 426 "VectorModule.cs"
    const double* b = csharp2cuda_temp_19;
#line 427 "VectorModule.cs"
    double* csharp2cuda_temp_21;
#line 427 "VectorModule.cs"
    if (((((void*)(third))) == (((void*)(nullptr)))))
    {
#line 427 "VectorModule.cs"
        csharp2cuda_temp_21 = ((double*)(nullptr));
    }
    else
    {
#line 427 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_22 = (third)->data_pointer;
#line 427 "VectorModule.cs"
        csharp2cuda_temp_21 = ((double*)(csharp2cuda_temp_22));
    }
#line 427 "VectorModule.cs"
    const double* c = csharp2cuda_temp_21;
#line 428 "VectorModule.cs"
    int* csharp2cuda_temp_23;
#line 428 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 428 "VectorModule.cs"
        csharp2cuda_temp_23 = ((int*)(nullptr));
    }
    else
    {
#line 428 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_24 = (first)->data_pointer;
#line 428 "VectorModule.cs"
        csharp2cuda_temp_23 = ((int*)(csharp2cuda_temp_24));
    }
#line 428 "VectorModule.cs"
    const int* boolean_a = csharp2cuda_temp_23;
#line 429 "VectorModule.cs"
    int* csharp2cuda_temp_25;
#line 429 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 429 "VectorModule.cs"
        csharp2cuda_temp_25 = ((int*)(nullptr));
    }
    else
    {
#line 429 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_26 = (second)->data_pointer;
#line 429 "VectorModule.cs"
        csharp2cuda_temp_25 = ((int*)(csharp2cuda_temp_26));
    }
#line 429 "VectorModule.cs"
    const int* boolean_b = csharp2cuda_temp_25;
#line 430 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_27 = (output)->data_pointer;
#line 430 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_28;
#line 430 "VectorModule.cs"
    if (((csharp2cuda_temp_27) != (((unsigned long long)(0)))))
    {
#line 430 "VectorModule.cs"
        csharp2cuda_temp_28 = (output)->data_pointer;
    }
    else
    {
#line 430 "VectorModule.cs"
        csharp2cuda_temp_28 = (output)->scratch_pointer;
    }
#line 430 "VectorModule.cs"
    double* result = ((double*)(csharp2cuda_temp_28));
#line 433 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_29 = (output)->data_pointer;
#line 433 "VectorModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_29));
#line 435 "VectorModule.cs"
    switch (opcode)
    {
#line 437 "VectorModule.cs"
        case 0:
#line 438 "VectorModule.cs"
#line 438 "VectorModule.cs"
            int csharp2cuda_temp_30 = (first)->count;
#line 438 "VectorModule.cs"
            bool csharp2cuda_temp_31 = mathblocks_set_vector_shape(output, csharp2cuda_temp_30);
            if ((!(csharp2cuda_temp_31)))
            {
#line 439 "VectorModule.cs"
                break;
            }
#line 440 "VectorModule.cs"
            __syncthreads();
#line 441 "VectorModule.cs"
            {
#line 441 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 441 "VectorModule.cs"
                    bool csharp2cuda_temp_34 = (output)->valid;
#line 441 "VectorModule.cs"
                    bool csharp2cuda_temp_35;
#line 441 "VectorModule.cs"
                    if (csharp2cuda_temp_34)
                    {
#line 441 "VectorModule.cs"
                        int csharp2cuda_temp_36 = (first)->count;
#line 441 "VectorModule.cs"
                        csharp2cuda_temp_35 = ((index) < (csharp2cuda_temp_36));
                    }
                    else
                    {
#line 441 "VectorModule.cs"
                        csharp2cuda_temp_35 = false;
                    }
                    if (!(csharp2cuda_temp_35))
                        break;
#line 442 "VectorModule.cs"
#line 442 "VectorModule.cs"
                    double* csharp2cuda_temp_37 = &((result)[index]);
#line 442 "VectorModule.cs"
                    double csharp2cuda_temp_38 = (a)[index];
                    (*(csharp2cuda_temp_37) = fabs(csharp2cuda_temp_38));
#line 441 "VectorModule.cs"
                    int* csharp2cuda_temp_32 = &(index);
#line 441 "VectorModule.cs"
                    int csharp2cuda_temp_33 = *(csharp2cuda_temp_32);
                    (*(csharp2cuda_temp_32) = csharp2cuda_i32_add(csharp2cuda_temp_33, blockDim.x));
                }
            }
#line 443 "VectorModule.cs"
            break;
#line 444 "VectorModule.cs"
        case 1:
#line 445 "VectorModule.cs"
#line 445 "VectorModule.cs"
            int csharp2cuda_temp_39 = (first)->count;
#line 445 "VectorModule.cs"
            bool csharp2cuda_temp_40 = mathblocks_set_vector_shape(output, csharp2cuda_temp_39);
            if ((!(csharp2cuda_temp_40)))
            {
#line 446 "VectorModule.cs"
                break;
            }
#line 447 "VectorModule.cs"
            __syncthreads();
#line 448 "VectorModule.cs"
            {
#line 448 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 448 "VectorModule.cs"
                    bool csharp2cuda_temp_43 = (output)->valid;
#line 448 "VectorModule.cs"
                    bool csharp2cuda_temp_44;
#line 448 "VectorModule.cs"
                    if (csharp2cuda_temp_43)
                    {
#line 448 "VectorModule.cs"
                        int csharp2cuda_temp_45 = (first)->count;
#line 448 "VectorModule.cs"
                        csharp2cuda_temp_44 = ((index) < (csharp2cuda_temp_45));
                    }
                    else
                    {
#line 448 "VectorModule.cs"
                        csharp2cuda_temp_44 = false;
                    }
                    if (!(csharp2cuda_temp_44))
                        break;
#line 449 "VectorModule.cs"
                    {
#line 450 "VectorModule.cs"
#line 450 "VectorModule.cs"
                        double* csharp2cuda_temp_46 = &((result)[index]);
#line 450 "VectorModule.cs"
                        double csharp2cuda_temp_47 = (a)[index];
#line 450 "VectorModule.cs"
                        double csharp2cuda_temp_48 = (second)->scalar_value;
                        (*(csharp2cuda_temp_46) = __dadd_rn(csharp2cuda_temp_47, csharp2cuda_temp_48));
#line 451 "VectorModule.cs"
#line 451 "VectorModule.cs"
                        double csharp2cuda_temp_49 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_49))))
                        {
#line 451 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 448 "VectorModule.cs"
                    int* csharp2cuda_temp_41 = &(index);
#line 448 "VectorModule.cs"
                    int csharp2cuda_temp_42 = *(csharp2cuda_temp_41);
                    (*(csharp2cuda_temp_41) = csharp2cuda_i32_add(csharp2cuda_temp_42, blockDim.x));
                }
            }
#line 453 "VectorModule.cs"
            break;
#line 454 "VectorModule.cs"
        case 2:
        case 9:
        case 26:
        case 47:
#line 458 "VectorModule.cs"
#line 458 "VectorModule.cs"
            int csharp2cuda_temp_50 = (first)->count;
#line 458 "VectorModule.cs"
            bool csharp2cuda_temp_51 = mathblocks_set_vector_shape(output, csharp2cuda_temp_50);
            if ((!(csharp2cuda_temp_51)))
            {
#line 459 "VectorModule.cs"
                break;
            }
#line 460 "VectorModule.cs"
            if (((thread) == (0)))
#line 461 "VectorModule.cs"
            {
#line 462 "VectorModule.cs"
#line 462 "VectorModule.cs"
                int csharp2cuda_temp_52 = (first)->count;
#line 462 "VectorModule.cs"
                int csharp2cuda_temp_53 = (second)->count;
                if (((csharp2cuda_temp_52) != (csharp2cuda_temp_53)))
                {
#line 462 "VectorModule.cs"
#line 462 "VectorModule.cs"
                    int* csharp2cuda_temp_54 = &((output)->valid);
                    (*(csharp2cuda_temp_54) = 0);
                }
            }
#line 464 "VectorModule.cs"
            __syncthreads();
#line 465 "VectorModule.cs"
            {
#line 465 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 465 "VectorModule.cs"
                    bool csharp2cuda_temp_57 = (output)->valid;
#line 465 "VectorModule.cs"
                    bool csharp2cuda_temp_58;
#line 465 "VectorModule.cs"
                    if (csharp2cuda_temp_57)
                    {
#line 465 "VectorModule.cs"
                        int csharp2cuda_temp_59 = (first)->count;
#line 465 "VectorModule.cs"
                        csharp2cuda_temp_58 = ((index) < (csharp2cuda_temp_59));
                    }
                    else
                    {
#line 465 "VectorModule.cs"
                        csharp2cuda_temp_58 = false;
                    }
                    if (!(csharp2cuda_temp_58))
                        break;
#line 466 "VectorModule.cs"
                    {
#line 467 "VectorModule.cs"
                        double csharp2cuda_temp_60;
#line 467 "VectorModule.cs"
                        if (((opcode) == (2)))
                        {
#line 467 "VectorModule.cs"
                            double csharp2cuda_temp_61 = (a)[index];
#line 467 "VectorModule.cs"
                            double csharp2cuda_temp_62 = (b)[index];
#line 467 "VectorModule.cs"
                            csharp2cuda_temp_60 = __dadd_rn(csharp2cuda_temp_61, csharp2cuda_temp_62);
                        }
                        else
                        {
#line 468 "VectorModule.cs"
                            double csharp2cuda_temp_63;
#line 468 "VectorModule.cs"
                            if (((opcode) == (9)))
                            {
#line 468 "VectorModule.cs"
                                double csharp2cuda_temp_64 = (a)[index];
#line 468 "VectorModule.cs"
                                double csharp2cuda_temp_65 = (b)[index];
#line 468 "VectorModule.cs"
                                csharp2cuda_temp_63 = __ddiv_rn(csharp2cuda_temp_64, csharp2cuda_temp_65);
                            }
                            else
                            {
#line 469 "VectorModule.cs"
                                double csharp2cuda_temp_66;
#line 469 "VectorModule.cs"
                                if (((opcode) == (26)))
                                {
#line 469 "VectorModule.cs"
                                    double csharp2cuda_temp_67 = (a)[index];
#line 469 "VectorModule.cs"
                                    double csharp2cuda_temp_68 = (b)[index];
#line 469 "VectorModule.cs"
                                    csharp2cuda_temp_66 = __dmul_rn(csharp2cuda_temp_67, csharp2cuda_temp_68);
                                }
                                else
                                {
#line 470 "VectorModule.cs"
                                    double csharp2cuda_temp_69 = (a)[index];
#line 470 "VectorModule.cs"
                                    double csharp2cuda_temp_70 = (b)[index];
#line 469 "VectorModule.cs"
                                    csharp2cuda_temp_66 = __dsub_rn(csharp2cuda_temp_69, csharp2cuda_temp_70);
                                }
#line 468 "VectorModule.cs"
                                csharp2cuda_temp_63 = csharp2cuda_temp_66;
                            }
#line 467 "VectorModule.cs"
                            csharp2cuda_temp_60 = csharp2cuda_temp_63;
                        }
#line 467 "VectorModule.cs"
                        double value = csharp2cuda_temp_60;
#line 471 "VectorModule.cs"
#line 471 "VectorModule.cs"
                        double* csharp2cuda_temp_71 = &((result)[index]);
                        (*(csharp2cuda_temp_71) = value);
#line 472 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 472 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 465 "VectorModule.cs"
                    int* csharp2cuda_temp_55 = &(index);
#line 465 "VectorModule.cs"
                    int csharp2cuda_temp_56 = *(csharp2cuda_temp_55);
                    (*(csharp2cuda_temp_55) = csharp2cuda_i32_add(csharp2cuda_temp_56, blockDim.x));
                }
            }
#line 474 "VectorModule.cs"
            break;
#line 475 "VectorModule.cs"
        case 3:
#line 476 "VectorModule.cs"
#line 476 "VectorModule.cs"
            int csharp2cuda_temp_72 = (first)->count;
#line 476 "VectorModule.cs"
            bool csharp2cuda_temp_73 = mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_72, 1));
            if ((!(csharp2cuda_temp_73)))
            {
#line 477 "VectorModule.cs"
                break;
            }
#line 478 "VectorModule.cs"
            __syncthreads();
#line 479 "VectorModule.cs"
            {
#line 479 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 479 "VectorModule.cs"
                    bool csharp2cuda_temp_76 = (output)->valid;
#line 479 "VectorModule.cs"
                    bool csharp2cuda_temp_77;
#line 479 "VectorModule.cs"
                    if (csharp2cuda_temp_76)
                    {
#line 479 "VectorModule.cs"
                        int csharp2cuda_temp_78 = (first)->count;
#line 479 "VectorModule.cs"
                        csharp2cuda_temp_77 = ((index) < (csharp2cuda_temp_78));
                    }
                    else
                    {
#line 479 "VectorModule.cs"
                        csharp2cuda_temp_77 = false;
                    }
                    if (!(csharp2cuda_temp_77))
                        break;
#line 480 "VectorModule.cs"
#line 480 "VectorModule.cs"
                    double* csharp2cuda_temp_79 = &((result)[index]);
#line 480 "VectorModule.cs"
                    double csharp2cuda_temp_80 = (a)[index];
                    (*(csharp2cuda_temp_79) = csharp2cuda_temp_80);
#line 479 "VectorModule.cs"
                    int* csharp2cuda_temp_74 = &(index);
#line 479 "VectorModule.cs"
                    int csharp2cuda_temp_75 = *(csharp2cuda_temp_74);
                    (*(csharp2cuda_temp_74) = csharp2cuda_i32_add(csharp2cuda_temp_75, blockDim.x));
                }
            }
#line 481 "VectorModule.cs"
#line 481 "VectorModule.cs"
            bool csharp2cuda_temp_81;
#line 481 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 481 "VectorModule.cs"
                csharp2cuda_temp_81 = (output)->valid;
            }
            else
            {
#line 481 "VectorModule.cs"
                csharp2cuda_temp_81 = false;
            }
            if (csharp2cuda_temp_81)
            {
#line 481 "VectorModule.cs"
#line 481 "VectorModule.cs"
                int csharp2cuda_temp_82 = (first)->count;
#line 481 "VectorModule.cs"
                double* csharp2cuda_temp_83 = &((result)[csharp2cuda_temp_82]);
#line 481 "VectorModule.cs"
                double csharp2cuda_temp_84 = (second)->scalar_value;
                (*(csharp2cuda_temp_83) = csharp2cuda_temp_84);
            }
#line 482 "VectorModule.cs"
            break;
#line 483 "VectorModule.cs"
        case 4:
        case 5:
#line 485 "VectorModule.cs"
#line 485 "VectorModule.cs"
            bool csharp2cuda_temp_85;
#line 485 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 486 "VectorModule.cs"
                int csharp2cuda_temp_86 = (first)->count;
#line 486 "VectorModule.cs"
                double* csharp2cuda_temp_87 = &((output)->scalar_value);
#line 486 "VectorModule.cs"
                bool csharp2cuda_temp_88 = mathblocks_vector_arg_extreme_value(a, csharp2cuda_temp_86, ((opcode) == (4)), csharp2cuda_temp_87);
#line 485 "VectorModule.cs"
                csharp2cuda_temp_85 = (!(csharp2cuda_temp_88));
            }
            else
            {
#line 485 "VectorModule.cs"
                csharp2cuda_temp_85 = false;
            }
            if (csharp2cuda_temp_85)
            {
#line 487 "VectorModule.cs"
#line 487 "VectorModule.cs"
                int* csharp2cuda_temp_89 = &((output)->valid);
                (*(csharp2cuda_temp_89) = 0);
            }
#line 488 "VectorModule.cs"
            break;
#line 489 "VectorModule.cs"
        case 6:
#line 490 "VectorModule.cs"
#line 490 "VectorModule.cs"
            int csharp2cuda_temp_90 = (first)->count;
#line 490 "VectorModule.cs"
            int csharp2cuda_temp_91 = (second)->count;
#line 490 "VectorModule.cs"
            bool csharp2cuda_temp_92 = mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_90, csharp2cuda_temp_91));
            if ((!(csharp2cuda_temp_92)))
            {
#line 491 "VectorModule.cs"
                break;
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
                    bool csharp2cuda_temp_95 = (output)->valid;
#line 493 "VectorModule.cs"
                    bool csharp2cuda_temp_96;
#line 493 "VectorModule.cs"
                    if (csharp2cuda_temp_95)
                    {
#line 493 "VectorModule.cs"
                        int csharp2cuda_temp_97 = (first)->count;
#line 493 "VectorModule.cs"
                        csharp2cuda_temp_96 = ((index) < (csharp2cuda_temp_97));
                    }
                    else
                    {
#line 493 "VectorModule.cs"
                        csharp2cuda_temp_96 = false;
                    }
                    if (!(csharp2cuda_temp_96))
                        break;
#line 494 "VectorModule.cs"
#line 494 "VectorModule.cs"
                    double* csharp2cuda_temp_98 = &((result)[index]);
#line 494 "VectorModule.cs"
                    double csharp2cuda_temp_99 = (a)[index];
                    (*(csharp2cuda_temp_98) = csharp2cuda_temp_99);
#line 493 "VectorModule.cs"
                    int* csharp2cuda_temp_93 = &(index);
#line 493 "VectorModule.cs"
                    int csharp2cuda_temp_94 = *(csharp2cuda_temp_93);
                    (*(csharp2cuda_temp_93) = csharp2cuda_i32_add(csharp2cuda_temp_94, blockDim.x));
                }
            }
#line 495 "VectorModule.cs"
            {
#line 495 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 495 "VectorModule.cs"
                    bool csharp2cuda_temp_102 = (output)->valid;
#line 495 "VectorModule.cs"
                    bool csharp2cuda_temp_103;
#line 495 "VectorModule.cs"
                    if (csharp2cuda_temp_102)
                    {
#line 495 "VectorModule.cs"
                        int csharp2cuda_temp_104 = (second)->count;
#line 495 "VectorModule.cs"
                        csharp2cuda_temp_103 = ((index) < (csharp2cuda_temp_104));
                    }
                    else
                    {
#line 495 "VectorModule.cs"
                        csharp2cuda_temp_103 = false;
                    }
                    if (!(csharp2cuda_temp_103))
                        break;
#line 496 "VectorModule.cs"
#line 496 "VectorModule.cs"
                    int csharp2cuda_temp_105 = (first)->count;
#line 496 "VectorModule.cs"
                    double* csharp2cuda_temp_106 = &((result)[csharp2cuda_i32_add(csharp2cuda_temp_105, index)]);
#line 496 "VectorModule.cs"
                    double csharp2cuda_temp_107 = (b)[index];
                    (*(csharp2cuda_temp_106) = csharp2cuda_temp_107);
#line 495 "VectorModule.cs"
                    int* csharp2cuda_temp_100 = &(index);
#line 495 "VectorModule.cs"
                    int csharp2cuda_temp_101 = *(csharp2cuda_temp_100);
                    (*(csharp2cuda_temp_100) = csharp2cuda_i32_add(csharp2cuda_temp_101, blockDim.x));
                }
            }
#line 497 "VectorModule.cs"
            break;
#line 498 "VectorModule.cs"
        case 7:
#line 499 "VectorModule.cs"
#line 499 "VectorModule.cs"
            int csharp2cuda_temp_108 = (first)->count;
#line 499 "VectorModule.cs"
            bool csharp2cuda_temp_109 = mathblocks_set_vector_shape(output, csharp2cuda_temp_108);
            if ((!(csharp2cuda_temp_109)))
            {
#line 500 "VectorModule.cs"
                break;
            }
#line 501 "VectorModule.cs"
            if (((thread) == (0)))
#line 502 "VectorModule.cs"
            {
#line 503 "VectorModule.cs"
                double product = 1.0;
#line 504 "VectorModule.cs"
                {
#line 504 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 504 "VectorModule.cs"
                        bool csharp2cuda_temp_111 = (output)->valid;
#line 504 "VectorModule.cs"
                        bool csharp2cuda_temp_112;
#line 504 "VectorModule.cs"
                        if (csharp2cuda_temp_111)
                        {
#line 504 "VectorModule.cs"
                            int csharp2cuda_temp_113 = (first)->count;
#line 504 "VectorModule.cs"
                            csharp2cuda_temp_112 = ((index) < (csharp2cuda_temp_113));
                        }
                        else
                        {
#line 504 "VectorModule.cs"
                            csharp2cuda_temp_112 = false;
                        }
                        if (!(csharp2cuda_temp_112))
                            break;
#line 505 "VectorModule.cs"
                        {
#line 506 "VectorModule.cs"
#line 506 "VectorModule.cs"
                            double* csharp2cuda_temp_114 = &(product);
#line 506 "VectorModule.cs"
                            double csharp2cuda_temp_115 = *(csharp2cuda_temp_114);
#line 506 "VectorModule.cs"
                            double csharp2cuda_temp_116 = (a)[index];
                            (*(csharp2cuda_temp_114) = __dmul_rn(csharp2cuda_temp_115, csharp2cuda_temp_116));
#line 507 "VectorModule.cs"
#line 507 "VectorModule.cs"
                            double* csharp2cuda_temp_117 = &((result)[index]);
                            (*(csharp2cuda_temp_117) = product);
#line 508 "VectorModule.cs"
                            if ((!(isfinite(product))))
                            {
#line 508 "VectorModule.cs"
#line 508 "VectorModule.cs"
                                int* csharp2cuda_temp_118 = &((output)->valid);
                                (*(csharp2cuda_temp_118) = 0);
                            }
                        }
#line 504 "VectorModule.cs"
                        int* csharp2cuda_temp_110 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_110));
                    }
                }
            }
#line 511 "VectorModule.cs"
            break;
#line 512 "VectorModule.cs"
        case 8:
#line 513 "VectorModule.cs"
#line 513 "VectorModule.cs"
            int csharp2cuda_temp_119 = (first)->count;
#line 513 "VectorModule.cs"
            bool csharp2cuda_temp_120 = mathblocks_set_vector_shape(output, csharp2cuda_temp_119);
            if ((!(csharp2cuda_temp_120)))
            {
#line 514 "VectorModule.cs"
                break;
            }
#line 515 "VectorModule.cs"
            if (((thread) == (0)))
#line 516 "VectorModule.cs"
            {
#line 517 "VectorModule.cs"
                double sum = 0.0;
#line 518 "VectorModule.cs"
                {
#line 518 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 518 "VectorModule.cs"
                        bool csharp2cuda_temp_122 = (output)->valid;
#line 518 "VectorModule.cs"
                        bool csharp2cuda_temp_123;
#line 518 "VectorModule.cs"
                        if (csharp2cuda_temp_122)
                        {
#line 518 "VectorModule.cs"
                            int csharp2cuda_temp_124 = (first)->count;
#line 518 "VectorModule.cs"
                            csharp2cuda_temp_123 = ((index) < (csharp2cuda_temp_124));
                        }
                        else
                        {
#line 518 "VectorModule.cs"
                            csharp2cuda_temp_123 = false;
                        }
                        if (!(csharp2cuda_temp_123))
                            break;
#line 519 "VectorModule.cs"
                        {
#line 520 "VectorModule.cs"
#line 520 "VectorModule.cs"
                            double* csharp2cuda_temp_125 = &(sum);
#line 520 "VectorModule.cs"
                            double csharp2cuda_temp_126 = *(csharp2cuda_temp_125);
#line 520 "VectorModule.cs"
                            double csharp2cuda_temp_127 = (a)[index];
                            (*(csharp2cuda_temp_125) = __dadd_rn(csharp2cuda_temp_126, csharp2cuda_temp_127));
#line 521 "VectorModule.cs"
#line 521 "VectorModule.cs"
                            double* csharp2cuda_temp_128 = &((result)[index]);
                            (*(csharp2cuda_temp_128) = sum);
#line 522 "VectorModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 522 "VectorModule.cs"
#line 522 "VectorModule.cs"
                                int* csharp2cuda_temp_129 = &((output)->valid);
                                (*(csharp2cuda_temp_129) = 0);
                            }
                        }
#line 518 "VectorModule.cs"
                        int* csharp2cuda_temp_121 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_121));
                    }
                }
            }
#line 525 "VectorModule.cs"
            break;
#line 526 "VectorModule.cs"
        case 10:
#line 527 "VectorModule.cs"
            if (((thread) == (0)))
#line 528 "VectorModule.cs"
            {
#line 529 "VectorModule.cs"
#line 529 "VectorModule.cs"
                int csharp2cuda_temp_130 = (first)->count;
#line 529 "VectorModule.cs"
                int csharp2cuda_temp_131 = (second)->count;
                if (((csharp2cuda_temp_130) != (csharp2cuda_temp_131)))
                {
#line 529 "VectorModule.cs"
#line 529 "VectorModule.cs"
                    int* csharp2cuda_temp_132 = &((output)->valid);
                    (*(csharp2cuda_temp_132) = 0);
                }
                else
#line 531 "VectorModule.cs"
                {
#line 532 "VectorModule.cs"
#line 532 "VectorModule.cs"
                    double* csharp2cuda_temp_133 = &((output)->scalar_value);
#line 532 "VectorModule.cs"
                    int csharp2cuda_temp_134 = (first)->count;
#line 532 "VectorModule.cs"
                    double csharp2cuda_temp_135 = mathblocks_compensated_product_sum(a, b, csharp2cuda_temp_134);
                    (*(csharp2cuda_temp_133) = csharp2cuda_temp_135);
#line 533 "VectorModule.cs"
#line 533 "VectorModule.cs"
                    double csharp2cuda_temp_136 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_136))))
                    {
#line 533 "VectorModule.cs"
#line 533 "VectorModule.cs"
                        int* csharp2cuda_temp_137 = &((output)->valid);
                        (*(csharp2cuda_temp_137) = 0);
                    }
                }
            }
#line 536 "VectorModule.cs"
            break;
#line 537 "VectorModule.cs"
        case 11:
        case 15:
        case 20:
#line 540 "VectorModule.cs"
#line 540 "VectorModule.cs"
            int csharp2cuda_temp_138 = (first)->count;
#line 540 "VectorModule.cs"
            bool csharp2cuda_temp_139 = mathblocks_set_vector_shape(output, csharp2cuda_temp_138);
            if ((!(csharp2cuda_temp_139)))
            {
#line 541 "VectorModule.cs"
                break;
            }
#line 542 "VectorModule.cs"
            if (((thread) == (0)))
#line 543 "VectorModule.cs"
            {
#line 544 "VectorModule.cs"
#line 544 "VectorModule.cs"
                int csharp2cuda_temp_140 = (first)->count;
#line 544 "VectorModule.cs"
                int csharp2cuda_temp_141 = (second)->count;
                if (((csharp2cuda_temp_140) != (csharp2cuda_temp_141)))
                {
#line 544 "VectorModule.cs"
#line 544 "VectorModule.cs"
                    int* csharp2cuda_temp_142 = &((output)->valid);
                    (*(csharp2cuda_temp_142) = 0);
                }
            }
#line 546 "VectorModule.cs"
            __syncthreads();
#line 547 "VectorModule.cs"
            {
#line 547 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 547 "VectorModule.cs"
                    bool csharp2cuda_temp_145 = (output)->valid;
#line 547 "VectorModule.cs"
                    bool csharp2cuda_temp_146;
#line 547 "VectorModule.cs"
                    if (csharp2cuda_temp_145)
                    {
#line 547 "VectorModule.cs"
                        int csharp2cuda_temp_147 = (first)->count;
#line 547 "VectorModule.cs"
                        csharp2cuda_temp_146 = ((index) < (csharp2cuda_temp_147));
                    }
                    else
                    {
#line 547 "VectorModule.cs"
                        csharp2cuda_temp_146 = false;
                    }
                    if (!(csharp2cuda_temp_146))
                        break;
#line 548 "VectorModule.cs"
#line 548 "VectorModule.cs"
                    int* csharp2cuda_temp_148 = &((boolean_result)[index]);
#line 548 "VectorModule.cs"
                    bool csharp2cuda_temp_149;
#line 548 "VectorModule.cs"
                    if (((opcode) == (11)))
                    {
#line 548 "VectorModule.cs"
                        double csharp2cuda_temp_150 = (a)[index];
#line 548 "VectorModule.cs"
                        double csharp2cuda_temp_151 = (b)[index];
#line 548 "VectorModule.cs"
                        csharp2cuda_temp_149 = ((csharp2cuda_temp_150) == (csharp2cuda_temp_151));
                    }
                    else
                    {
#line 549 "VectorModule.cs"
                        bool csharp2cuda_temp_152;
#line 549 "VectorModule.cs"
                        if (((opcode) == (15)))
                        {
#line 549 "VectorModule.cs"
                            double csharp2cuda_temp_153 = (a)[index];
#line 549 "VectorModule.cs"
                            double csharp2cuda_temp_154 = (b)[index];
#line 549 "VectorModule.cs"
                            csharp2cuda_temp_152 = ((csharp2cuda_temp_153) > (csharp2cuda_temp_154));
                        }
                        else
                        {
#line 550 "VectorModule.cs"
                            double csharp2cuda_temp_155 = (a)[index];
#line 550 "VectorModule.cs"
                            double csharp2cuda_temp_156 = (b)[index];
#line 549 "VectorModule.cs"
                            csharp2cuda_temp_152 = ((csharp2cuda_temp_155) < (csharp2cuda_temp_156));
                        }
#line 548 "VectorModule.cs"
                        csharp2cuda_temp_149 = csharp2cuda_temp_152;
                    }
                    (*(csharp2cuda_temp_148) = csharp2cuda_temp_149);
#line 547 "VectorModule.cs"
                    int* csharp2cuda_temp_143 = &(index);
#line 547 "VectorModule.cs"
                    int csharp2cuda_temp_144 = *(csharp2cuda_temp_143);
                    (*(csharp2cuda_temp_143) = csharp2cuda_i32_add(csharp2cuda_temp_144, blockDim.x));
                }
            }
#line 551 "VectorModule.cs"
            break;
#line 552 "VectorModule.cs"
        case 12:
        case 27:
        case 44:
#line 555 "VectorModule.cs"
#line 555 "VectorModule.cs"
            int csharp2cuda_temp_157 = (first)->count;
#line 555 "VectorModule.cs"
            bool csharp2cuda_temp_158 = mathblocks_set_vector_shape(output, csharp2cuda_temp_157);
            if ((!(csharp2cuda_temp_158)))
            {
#line 556 "VectorModule.cs"
                break;
            }
#line 557 "VectorModule.cs"
            __syncthreads();
#line 558 "VectorModule.cs"
            {
#line 558 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 558 "VectorModule.cs"
                    bool csharp2cuda_temp_161 = (output)->valid;
#line 558 "VectorModule.cs"
                    bool csharp2cuda_temp_162;
#line 558 "VectorModule.cs"
                    if (csharp2cuda_temp_161)
                    {
#line 558 "VectorModule.cs"
                        int csharp2cuda_temp_163 = (first)->count;
#line 558 "VectorModule.cs"
                        csharp2cuda_temp_162 = ((index) < (csharp2cuda_temp_163));
                    }
                    else
                    {
#line 558 "VectorModule.cs"
                        csharp2cuda_temp_162 = false;
                    }
                    if (!(csharp2cuda_temp_162))
                        break;
#line 559 "VectorModule.cs"
                    {
#line 560 "VectorModule.cs"
                        double csharp2cuda_temp_164;
#line 560 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 560 "VectorModule.cs"
                            double csharp2cuda_temp_165 = (a)[index];
#line 560 "VectorModule.cs"
                            csharp2cuda_temp_164 = mathblocks_exponential(csharp2cuda_temp_165);
                        }
                        else
                        {
#line 561 "VectorModule.cs"
                            double csharp2cuda_temp_166;
#line 561 "VectorModule.cs"
                            if (((opcode) == (27)))
                            {
#line 561 "VectorModule.cs"
                                double csharp2cuda_temp_167 = (a)[index];
#line 561 "VectorModule.cs"
                                csharp2cuda_temp_166 = mathblocks_natural_logarithm(csharp2cuda_temp_167);
                            }
                            else
                            {
#line 562 "VectorModule.cs"
                                double csharp2cuda_temp_168 = (a)[index];
#line 561 "VectorModule.cs"
                                csharp2cuda_temp_166 = mathblocks_square_root(csharp2cuda_temp_168);
                            }
#line 560 "VectorModule.cs"
                            csharp2cuda_temp_164 = csharp2cuda_temp_166;
                        }
#line 560 "VectorModule.cs"
                        double value = csharp2cuda_temp_164;
#line 563 "VectorModule.cs"
#line 563 "VectorModule.cs"
                        double* csharp2cuda_temp_169 = &((result)[index]);
                        (*(csharp2cuda_temp_169) = value);
#line 564 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 564 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 558 "VectorModule.cs"
                    int* csharp2cuda_temp_159 = &(index);
#line 558 "VectorModule.cs"
                    int csharp2cuda_temp_160 = *(csharp2cuda_temp_159);
                    (*(csharp2cuda_temp_159) = csharp2cuda_i32_add(csharp2cuda_temp_160, blockDim.x));
                }
            }
#line 566 "VectorModule.cs"
            break;
#line 567 "VectorModule.cs"
        case 13:
#line 568 "VectorModule.cs"
#line 568 "VectorModule.cs"
            int csharp2cuda_temp_170 = (second)->count;
#line 568 "VectorModule.cs"
            bool csharp2cuda_temp_171 = mathblocks_set_vector_shape(output, csharp2cuda_temp_170);
            if ((!(csharp2cuda_temp_171)))
            {
#line 569 "VectorModule.cs"
                break;
            }
#line 570 "VectorModule.cs"
            __syncthreads();
#line 571 "VectorModule.cs"
            {
#line 571 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 571 "VectorModule.cs"
                    bool csharp2cuda_temp_174 = (output)->valid;
#line 571 "VectorModule.cs"
                    bool csharp2cuda_temp_175;
#line 571 "VectorModule.cs"
                    if (csharp2cuda_temp_174)
                    {
#line 571 "VectorModule.cs"
                        int csharp2cuda_temp_176 = (second)->count;
#line 571 "VectorModule.cs"
                        csharp2cuda_temp_175 = ((index) < (csharp2cuda_temp_176));
                    }
                    else
                    {
#line 571 "VectorModule.cs"
                        csharp2cuda_temp_175 = false;
                    }
                    if (!(csharp2cuda_temp_175))
                        break;
#line 572 "VectorModule.cs"
                    {
#line 573 "VectorModule.cs"
                        int source_index = 0;
#line 574 "VectorModule.cs"
#line 574 "VectorModule.cs"
                        double csharp2cuda_temp_177 = (b)[index];
#line 574 "VectorModule.cs"
                        int* csharp2cuda_temp_178 = &(source_index);
#line 574 "VectorModule.cs"
                        bool csharp2cuda_temp_179 = mathblocks_nonnegative_integer(csharp2cuda_temp_177, csharp2cuda_temp_178);
#line 574 "VectorModule.cs"
                        bool csharp2cuda_temp_180;
#line 574 "VectorModule.cs"
                        if (!((!(csharp2cuda_temp_179))))
                        {
#line 574 "VectorModule.cs"
                            int csharp2cuda_temp_181 = (first)->count;
#line 574 "VectorModule.cs"
                            csharp2cuda_temp_180 = ((source_index) >= (csharp2cuda_temp_181));
                        }
                        else
                        {
#line 574 "VectorModule.cs"
                            csharp2cuda_temp_180 = true;
                        }
                        if (csharp2cuda_temp_180)
                        {
#line 575 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                        else
                        {
#line 577 "VectorModule.cs"
#line 577 "VectorModule.cs"
                            double* csharp2cuda_temp_182 = &((result)[index]);
#line 577 "VectorModule.cs"
                            double csharp2cuda_temp_183 = (a)[source_index];
                            (*(csharp2cuda_temp_182) = csharp2cuda_temp_183);
                        }
                    }
#line 571 "VectorModule.cs"
                    int* csharp2cuda_temp_172 = &(index);
#line 571 "VectorModule.cs"
                    int csharp2cuda_temp_173 = *(csharp2cuda_temp_172);
                    (*(csharp2cuda_temp_172) = csharp2cuda_i32_add(csharp2cuda_temp_173, blockDim.x));
                }
            }
#line 579 "VectorModule.cs"
            break;
#line 580 "VectorModule.cs"
        case 14:
#line 581 "VectorModule.cs"
#line 581 "VectorModule.cs"
            bool csharp2cuda_temp_184;
#line 581 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 582 "VectorModule.cs"
                unsigned long long csharp2cuda_temp_185 = (output)->scratch_pointer;
#line 582 "VectorModule.cs"
                bool csharp2cuda_temp_186;
#line 582 "VectorModule.cs"
                if (!(((csharp2cuda_temp_185) == (((unsigned long long)(0))))))
                {
#line 583 "VectorModule.cs"
                    int csharp2cuda_temp_187 = (first)->count;
#line 583 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_188 = (output)->scratch_pointer;
#line 583 "VectorModule.cs"
                    double* csharp2cuda_temp_189 = &((output)->scalar_value);
#line 583 "VectorModule.cs"
                    bool csharp2cuda_temp_190 = mathblocks_vector_geometric_mean_value(a, csharp2cuda_temp_187, ((double*)(csharp2cuda_temp_188)), csharp2cuda_temp_189);
#line 582 "VectorModule.cs"
                    csharp2cuda_temp_186 = (!(csharp2cuda_temp_190));
                }
                else
                {
#line 582 "VectorModule.cs"
                    csharp2cuda_temp_186 = true;
                }
#line 581 "VectorModule.cs"
                csharp2cuda_temp_184 = csharp2cuda_temp_186;
            }
            else
            {
#line 581 "VectorModule.cs"
                csharp2cuda_temp_184 = false;
            }
            if (csharp2cuda_temp_184)
            {
#line 584 "VectorModule.cs"
#line 584 "VectorModule.cs"
                int* csharp2cuda_temp_191 = &((output)->valid);
                (*(csharp2cuda_temp_191) = 0);
            }
#line 585 "VectorModule.cs"
            break;
#line 586 "VectorModule.cs"
        case 16:
#line 587 "VectorModule.cs"
            if (((thread) == (0)))
#line 588 "VectorModule.cs"
            {
#line 589 "VectorModule.cs"
                int index = 0;
#line 590 "VectorModule.cs"
#line 590 "VectorModule.cs"
                double csharp2cuda_temp_192 = (second)->scalar_value;
#line 590 "VectorModule.cs"
                int* csharp2cuda_temp_193 = &(index);
#line 590 "VectorModule.cs"
                bool csharp2cuda_temp_194 = mathblocks_nonnegative_integer(csharp2cuda_temp_192, csharp2cuda_temp_193);
#line 590 "VectorModule.cs"
                bool csharp2cuda_temp_195;
#line 590 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_194))))
                {
#line 590 "VectorModule.cs"
                    int csharp2cuda_temp_196 = (first)->count;
#line 590 "VectorModule.cs"
                    csharp2cuda_temp_195 = ((index) >= (csharp2cuda_temp_196));
                }
                else
                {
#line 590 "VectorModule.cs"
                    csharp2cuda_temp_195 = true;
                }
                if (csharp2cuda_temp_195)
                {
#line 591 "VectorModule.cs"
#line 591 "VectorModule.cs"
                    int* csharp2cuda_temp_197 = &((output)->valid);
                    (*(csharp2cuda_temp_197) = 0);
                }
                else
                {
#line 593 "VectorModule.cs"
#line 593 "VectorModule.cs"
                    double* csharp2cuda_temp_198 = &((output)->scalar_value);
#line 593 "VectorModule.cs"
                    double csharp2cuda_temp_199 = (a)[index];
                    (*(csharp2cuda_temp_198) = csharp2cuda_temp_199);
                }
            }
#line 595 "VectorModule.cs"
            break;
#line 596 "VectorModule.cs"
        case 17:
        case 18:
#line 598 "VectorModule.cs"
            if (((thread) == (0)))
#line 599 "VectorModule.cs"
            {
#line 600 "VectorModule.cs"
                double csharp2cuda_temp_200;
#line 600 "VectorModule.cs"
                if (((opcode) == (17)))
                {
#line 601 "VectorModule.cs"
                    int csharp2cuda_temp_201 = (first)->count;
#line 600 "VectorModule.cs"
                    csharp2cuda_temp_200 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_201);
                }
                else
                {
#line 602 "VectorModule.cs"
                    int csharp2cuda_temp_202 = (first)->count;
#line 602 "VectorModule.cs"
                    double csharp2cuda_temp_203 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_202);
#line 600 "VectorModule.cs"
                    csharp2cuda_temp_200 = mathblocks_square_root(csharp2cuda_temp_203);
                }
#line 600 "VectorModule.cs"
                double norm = csharp2cuda_temp_200;
#line 603 "VectorModule.cs"
#line 603 "VectorModule.cs"
                double* csharp2cuda_temp_204 = &((output)->scalar_value);
                (*(csharp2cuda_temp_204) = norm);
#line 604 "VectorModule.cs"
                if ((!(isfinite(norm))))
                {
#line 604 "VectorModule.cs"
#line 604 "VectorModule.cs"
                    int* csharp2cuda_temp_205 = &((output)->valid);
                    (*(csharp2cuda_temp_205) = 0);
                }
            }
#line 606 "VectorModule.cs"
            break;
#line 607 "VectorModule.cs"
        case 19:
#line 608 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 608 "VectorModule.cs"
#line 608 "VectorModule.cs"
                double* csharp2cuda_temp_206 = &((output)->scalar_value);
#line 608 "VectorModule.cs"
                int csharp2cuda_temp_207 = (first)->count;
                (*(csharp2cuda_temp_206) = ((double)(csharp2cuda_temp_207)));
            }
#line 609 "VectorModule.cs"
            break;
#line 610 "VectorModule.cs"
        case 21:
#line 611 "VectorModule.cs"
            {
#line 612 "VectorModule.cs"
                int count = 0;
#line 613 "VectorModule.cs"
#line 613 "VectorModule.cs"
                double csharp2cuda_temp_208 = (third)->scalar_value;
#line 613 "VectorModule.cs"
                int* csharp2cuda_temp_209 = &(count);
#line 613 "VectorModule.cs"
                bool csharp2cuda_temp_210 = mathblocks_nonnegative_integer(csharp2cuda_temp_208, csharp2cuda_temp_209);
#line 613 "VectorModule.cs"
                bool csharp2cuda_temp_211;
#line 613 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_210))))
                {
#line 613 "VectorModule.cs"
                    csharp2cuda_temp_211 = ((count) <= (0));
                }
                else
                {
#line 613 "VectorModule.cs"
                    csharp2cuda_temp_211 = true;
                }
#line 613 "VectorModule.cs"
                bool csharp2cuda_temp_212;
#line 613 "VectorModule.cs"
                if (!(csharp2cuda_temp_211))
                {
#line 613 "VectorModule.cs"
                    csharp2cuda_temp_212 = ((count) > (1000000));
                }
                else
                {
#line 613 "VectorModule.cs"
                    csharp2cuda_temp_212 = true;
                }
                if (csharp2cuda_temp_212)
#line 614 "VectorModule.cs"
                {
#line 615 "VectorModule.cs"
                    if (((thread) == (0)))
                    {
#line 615 "VectorModule.cs"
#line 615 "VectorModule.cs"
                        int* csharp2cuda_temp_213 = &((output)->valid);
                        (*(csharp2cuda_temp_213) = 0);
                    }
#line 616 "VectorModule.cs"
                    break;
                }
#line 618 "VectorModule.cs"
#line 618 "VectorModule.cs"
                bool csharp2cuda_temp_214 = mathblocks_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_214)))
                {
#line 619 "VectorModule.cs"
                    break;
                }
#line 620 "VectorModule.cs"
                __syncthreads();
#line 621 "VectorModule.cs"
                if ((output)->valid)
#line 622 "VectorModule.cs"
                {
#line 623 "VectorModule.cs"
                    double start = (first)->scalar_value;
#line 624 "VectorModule.cs"
                    double end = (second)->scalar_value;
#line 625 "VectorModule.cs"
                    int csharp2cuda_temp_215 = (output)->count;
#line 625 "VectorModule.cs"
                    double csharp2cuda_temp_216;
#line 625 "VectorModule.cs"
                    if (((csharp2cuda_temp_215) == (1)))
                    {
#line 625 "VectorModule.cs"
                        csharp2cuda_temp_216 = 0.0;
                    }
                    else
                    {
#line 625 "VectorModule.cs"
                        int csharp2cuda_temp_217 = (output)->count;
#line 625 "VectorModule.cs"
                        csharp2cuda_temp_216 = __ddiv_rn(__dsub_rn(end, start), ((double)(csharp2cuda_i32_sub(csharp2cuda_temp_217, 1))));
                    }
#line 625 "VectorModule.cs"
                    double step = csharp2cuda_temp_216;
#line 626 "VectorModule.cs"
                    {
#line 626 "VectorModule.cs"
                        int index = thread;
                        while (true)
                        {
#line 626 "VectorModule.cs"
                            int csharp2cuda_temp_220 = (output)->count;
                            if (!(((index) < (csharp2cuda_temp_220))))
                                break;
#line 627 "VectorModule.cs"
                            {
#line 628 "VectorModule.cs"
#line 628 "VectorModule.cs"
                                double* csharp2cuda_temp_221 = &((result)[index]);
#line 628 "VectorModule.cs"
                                int csharp2cuda_temp_222 = (output)->count;
#line 628 "VectorModule.cs"
                                double csharp2cuda_temp_223;
#line 628 "VectorModule.cs"
                                if (((index) == (csharp2cuda_i32_sub(csharp2cuda_temp_222, 1))))
                                {
#line 628 "VectorModule.cs"
                                    csharp2cuda_temp_223 = end;
                                }
                                else
                                {
#line 628 "VectorModule.cs"
                                    csharp2cuda_temp_223 = __dadd_rn(start, __dmul_rn(step, ((double)(index))));
                                }
                                (*(csharp2cuda_temp_221) = csharp2cuda_temp_223);
#line 629 "VectorModule.cs"
#line 629 "VectorModule.cs"
                                double csharp2cuda_temp_224 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_224))))
                                {
#line 629 "VectorModule.cs"
                                    atomicExch(&((output)->valid), 0);
                                }
                            }
#line 626 "VectorModule.cs"
                            int* csharp2cuda_temp_218 = &(index);
#line 626 "VectorModule.cs"
                            int csharp2cuda_temp_219 = *(csharp2cuda_temp_218);
                            (*(csharp2cuda_temp_218) = csharp2cuda_i32_add(csharp2cuda_temp_219, blockDim.x));
                        }
                    }
                }
#line 632 "VectorModule.cs"
                break;
            }
#line 634 "VectorModule.cs"
        case 22:
        case 25:
#line 636 "VectorModule.cs"
            if (((thread) == (0)))
#line 637 "VectorModule.cs"
            {
#line 638 "VectorModule.cs"
#line 638 "VectorModule.cs"
                int csharp2cuda_temp_225 = (first)->count;
                if (((csharp2cuda_temp_225) <= (0)))
#line 639 "VectorModule.cs"
                {
#line 640 "VectorModule.cs"
#line 640 "VectorModule.cs"
                    int* csharp2cuda_temp_226 = &((output)->valid);
                    (*(csharp2cuda_temp_226) = 0);
#line 641 "VectorModule.cs"
                    break;
                }
#line 643 "VectorModule.cs"
                double selected = (a)[0];
#line 644 "VectorModule.cs"
                {
#line 644 "VectorModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 644 "VectorModule.cs"
                        int csharp2cuda_temp_228 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_228))))
                            break;
#line 645 "VectorModule.cs"
#line 645 "VectorModule.cs"
                        double* csharp2cuda_temp_229 = &(selected);
#line 645 "VectorModule.cs"
                        double csharp2cuda_temp_230;
#line 645 "VectorModule.cs"
                        if (((opcode) == (22)))
                        {
#line 646 "VectorModule.cs"
                            double csharp2cuda_temp_231 = (a)[index];
#line 645 "VectorModule.cs"
                            csharp2cuda_temp_230 = mathblocks_maximum(selected, csharp2cuda_temp_231);
                        }
                        else
                        {
#line 647 "VectorModule.cs"
                            double csharp2cuda_temp_232 = (a)[index];
#line 645 "VectorModule.cs"
                            csharp2cuda_temp_230 = mathblocks_minimum(selected, csharp2cuda_temp_232);
                        }
                        (*(csharp2cuda_temp_229) = csharp2cuda_temp_230);
#line 644 "VectorModule.cs"
                        int* csharp2cuda_temp_227 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_227));
                    }
                }
#line 648 "VectorModule.cs"
#line 648 "VectorModule.cs"
                double* csharp2cuda_temp_233 = &((output)->scalar_value);
                (*(csharp2cuda_temp_233) = selected);
            }
#line 650 "VectorModule.cs"
            break;
#line 651 "VectorModule.cs"
        case 23:
        case 48:
#line 653 "VectorModule.cs"
            if (((thread) == (0)))
#line 654 "VectorModule.cs"
            {
#line 655 "VectorModule.cs"
                int csharp2cuda_temp_234 = (first)->count;
#line 655 "VectorModule.cs"
                double sum = mathblocks_compensated_sum(a, csharp2cuda_temp_234);
#line 656 "VectorModule.cs"
#line 656 "VectorModule.cs"
                double* csharp2cuda_temp_235 = &((output)->scalar_value);
#line 656 "VectorModule.cs"
                double csharp2cuda_temp_236;
#line 656 "VectorModule.cs"
                if (((opcode) == (23)))
                {
#line 656 "VectorModule.cs"
                    int csharp2cuda_temp_237 = (first)->count;
#line 656 "VectorModule.cs"
                    csharp2cuda_temp_236 = __ddiv_rn(sum, ((double)(csharp2cuda_temp_237)));
                }
                else
                {
#line 656 "VectorModule.cs"
                    csharp2cuda_temp_236 = sum;
                }
                (*(csharp2cuda_temp_235) = csharp2cuda_temp_236);
#line 657 "VectorModule.cs"
#line 657 "VectorModule.cs"
                double csharp2cuda_temp_238 = (output)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_238))))
                {
#line 657 "VectorModule.cs"
#line 657 "VectorModule.cs"
                    int* csharp2cuda_temp_239 = &((output)->valid);
                    (*(csharp2cuda_temp_239) = 0);
                }
            }
#line 659 "VectorModule.cs"
            break;
#line 660 "VectorModule.cs"
        case 24:
        case 35:
#line 662 "VectorModule.cs"
            if (((thread) == (0)))
#line 663 "VectorModule.cs"
            {
#line 664 "VectorModule.cs"
                double csharp2cuda_temp_240;
#line 664 "VectorModule.cs"
                if (((opcode) == (24)))
                {
#line 664 "VectorModule.cs"
                    csharp2cuda_temp_240 = 0.5;
                }
                else
                {
#line 664 "VectorModule.cs"
                    csharp2cuda_temp_240 = (second)->scalar_value;
                }
#line 664 "VectorModule.cs"
                double probability = csharp2cuda_temp_240;
#line 665 "VectorModule.cs"
#line 665 "VectorModule.cs"
                int csharp2cuda_temp_241 = (first)->count;
#line 665 "VectorModule.cs"
                bool csharp2cuda_temp_242;
#line 665 "VectorModule.cs"
                if (!(((csharp2cuda_temp_241) <= (0))))
                {
#line 665 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_243 = (output)->scratch_pointer;
#line 665 "VectorModule.cs"
                    csharp2cuda_temp_242 = ((csharp2cuda_temp_243) == (((unsigned long long)(0))));
                }
                else
                {
#line 665 "VectorModule.cs"
                    csharp2cuda_temp_242 = true;
                }
#line 665 "VectorModule.cs"
                bool csharp2cuda_temp_244;
#line 665 "VectorModule.cs"
                if (!(csharp2cuda_temp_242))
                {
#line 665 "VectorModule.cs"
                    csharp2cuda_temp_244 = ((probability) < (0.0));
                }
                else
                {
#line 665 "VectorModule.cs"
                    csharp2cuda_temp_244 = true;
                }
#line 665 "VectorModule.cs"
                bool csharp2cuda_temp_245;
#line 665 "VectorModule.cs"
                if (!(csharp2cuda_temp_244))
                {
#line 665 "VectorModule.cs"
                    csharp2cuda_temp_245 = ((probability) > (1.0));
                }
                else
                {
#line 665 "VectorModule.cs"
                    csharp2cuda_temp_245 = true;
                }
                if (csharp2cuda_temp_245)
                {
#line 667 "VectorModule.cs"
#line 667 "VectorModule.cs"
                    int* csharp2cuda_temp_246 = &((output)->valid);
                    (*(csharp2cuda_temp_246) = 0);
                }
                else
#line 669 "VectorModule.cs"
                {
#line 670 "VectorModule.cs"
#line 670 "VectorModule.cs"
                    double* csharp2cuda_temp_247 = &((output)->scalar_value);
#line 670 "VectorModule.cs"
                    double csharp2cuda_temp_248 = mathblocks_quantile(first, output, probability);
                    (*(csharp2cuda_temp_247) = csharp2cuda_temp_248);
#line 671 "VectorModule.cs"
#line 671 "VectorModule.cs"
                    double csharp2cuda_temp_249 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_249))))
                    {
#line 671 "VectorModule.cs"
#line 671 "VectorModule.cs"
                        int* csharp2cuda_temp_250 = &((output)->valid);
                        (*(csharp2cuda_temp_250) = 0);
                    }
                }
            }
#line 674 "VectorModule.cs"
            break;
#line 675 "VectorModule.cs"
        case 28:
        case 29:
#line 677 "VectorModule.cs"
#line 677 "VectorModule.cs"
            int csharp2cuda_temp_251 = (first)->count;
#line 677 "VectorModule.cs"
            bool csharp2cuda_temp_252 = mathblocks_set_vector_shape(output, csharp2cuda_temp_251);
            if ((!(csharp2cuda_temp_252)))
            {
#line 678 "VectorModule.cs"
                break;
            }
#line 679 "VectorModule.cs"
            if (((thread) == (0)))
#line 680 "VectorModule.cs"
            {
#line 681 "VectorModule.cs"
#line 681 "VectorModule.cs"
                double* csharp2cuda_temp_253 = &((output)->scalar_value);
#line 681 "VectorModule.cs"
                double csharp2cuda_temp_254;
#line 681 "VectorModule.cs"
                if (((opcode) == (28)))
                {
#line 682 "VectorModule.cs"
                    int csharp2cuda_temp_255 = (first)->count;
#line 681 "VectorModule.cs"
                    csharp2cuda_temp_254 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_255);
                }
                else
                {
#line 683 "VectorModule.cs"
                    int csharp2cuda_temp_256 = (first)->count;
#line 683 "VectorModule.cs"
                    double csharp2cuda_temp_257 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_256);
#line 681 "VectorModule.cs"
                    csharp2cuda_temp_254 = mathblocks_square_root(csharp2cuda_temp_257);
                }
                (*(csharp2cuda_temp_253) = csharp2cuda_temp_254);
#line 684 "VectorModule.cs"
#line 684 "VectorModule.cs"
                double csharp2cuda_temp_258 = (output)->scalar_value;
#line 684 "VectorModule.cs"
                bool csharp2cuda_temp_259;
#line 684 "VectorModule.cs"
                if (!((!(isfinite(csharp2cuda_temp_258)))))
                {
#line 684 "VectorModule.cs"
                    double csharp2cuda_temp_260 = (output)->scalar_value;
#line 684 "VectorModule.cs"
                    csharp2cuda_temp_259 = ((csharp2cuda_temp_260) == (0.0));
                }
                else
                {
#line 684 "VectorModule.cs"
                    csharp2cuda_temp_259 = true;
                }
                if (csharp2cuda_temp_259)
                {
#line 684 "VectorModule.cs"
#line 684 "VectorModule.cs"
                    int* csharp2cuda_temp_261 = &((output)->valid);
                    (*(csharp2cuda_temp_261) = 0);
                }
            }
#line 686 "VectorModule.cs"
            __syncthreads();
#line 687 "VectorModule.cs"
            {
#line 687 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 687 "VectorModule.cs"
                    bool csharp2cuda_temp_264 = (output)->valid;
#line 687 "VectorModule.cs"
                    bool csharp2cuda_temp_265;
#line 687 "VectorModule.cs"
                    if (csharp2cuda_temp_264)
                    {
#line 687 "VectorModule.cs"
                        int csharp2cuda_temp_266 = (first)->count;
#line 687 "VectorModule.cs"
                        csharp2cuda_temp_265 = ((index) < (csharp2cuda_temp_266));
                    }
                    else
                    {
#line 687 "VectorModule.cs"
                        csharp2cuda_temp_265 = false;
                    }
                    if (!(csharp2cuda_temp_265))
                        break;
#line 688 "VectorModule.cs"
                    {
#line 689 "VectorModule.cs"
#line 689 "VectorModule.cs"
                        double* csharp2cuda_temp_267 = &((result)[index]);
#line 689 "VectorModule.cs"
                        double csharp2cuda_temp_268 = (a)[index];
#line 689 "VectorModule.cs"
                        double csharp2cuda_temp_269 = (output)->scalar_value;
#line 689 "VectorModule.cs"
                        double csharp2cuda_temp_270 = __ddiv_rn(1.0, csharp2cuda_temp_269);
                        (*(csharp2cuda_temp_267) = __dmul_rn(csharp2cuda_temp_268, csharp2cuda_temp_270));
#line 690 "VectorModule.cs"
#line 690 "VectorModule.cs"
                        double csharp2cuda_temp_271 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_271))))
                        {
#line 690 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 687 "VectorModule.cs"
                    int* csharp2cuda_temp_262 = &(index);
#line 687 "VectorModule.cs"
                    int csharp2cuda_temp_263 = *(csharp2cuda_temp_262);
                    (*(csharp2cuda_temp_262) = csharp2cuda_i32_add(csharp2cuda_temp_263, blockDim.x));
                }
            }
#line 692 "VectorModule.cs"
            break;
#line 693 "VectorModule.cs"
        case 30:
#line 694 "VectorModule.cs"
#line 694 "VectorModule.cs"
            bool csharp2cuda_temp_272 = mathblocks_set_vector_shape(output, 2);
            if ((!(csharp2cuda_temp_272)))
            {
#line 695 "VectorModule.cs"
                break;
            }
#line 696 "VectorModule.cs"
            if (((thread) == (0)))
#line 697 "VectorModule.cs"
            {
#line 698 "VectorModule.cs"
#line 698 "VectorModule.cs"
                double* csharp2cuda_temp_273 = &((result)[0]);
#line 698 "VectorModule.cs"
                double csharp2cuda_temp_274 = (first)->scalar_value;
                (*(csharp2cuda_temp_273) = csharp2cuda_temp_274);
#line 699 "VectorModule.cs"
#line 699 "VectorModule.cs"
                double* csharp2cuda_temp_275 = &((result)[1]);
#line 699 "VectorModule.cs"
                double csharp2cuda_temp_276 = (second)->scalar_value;
                (*(csharp2cuda_temp_275) = csharp2cuda_temp_276);
            }
#line 701 "VectorModule.cs"
            break;
#line 702 "VectorModule.cs"
        case 31:
        case 41:
        case 45:
#line 705 "VectorModule.cs"
#line 705 "VectorModule.cs"
            int csharp2cuda_temp_277 = (first)->count;
#line 705 "VectorModule.cs"
            bool csharp2cuda_temp_278 = mathblocks_set_vector_shape(output, csharp2cuda_temp_277);
            if ((!(csharp2cuda_temp_278)))
            {
#line 706 "VectorModule.cs"
                break;
            }
#line 707 "VectorModule.cs"
            __syncthreads();
#line 708 "VectorModule.cs"
            {
#line 708 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 708 "VectorModule.cs"
                    bool csharp2cuda_temp_281 = (output)->valid;
#line 708 "VectorModule.cs"
                    bool csharp2cuda_temp_282;
#line 708 "VectorModule.cs"
                    if (csharp2cuda_temp_281)
                    {
#line 708 "VectorModule.cs"
                        int csharp2cuda_temp_283 = (first)->count;
#line 708 "VectorModule.cs"
                        csharp2cuda_temp_282 = ((index) < (csharp2cuda_temp_283));
                    }
                    else
                    {
#line 708 "VectorModule.cs"
                        csharp2cuda_temp_282 = false;
                    }
                    if (!(csharp2cuda_temp_282))
                        break;
#line 709 "VectorModule.cs"
                    {
#line 710 "VectorModule.cs"
                        double csharp2cuda_temp_284;
#line 710 "VectorModule.cs"
                        if (((opcode) == (31)))
                        {
#line 710 "VectorModule.cs"
                            double csharp2cuda_temp_285 = (a)[index];
#line 710 "VectorModule.cs"
                            csharp2cuda_temp_284 = mathblocks_maximum(csharp2cuda_temp_285, 0.0);
                        }
                        else
                        {
#line 711 "VectorModule.cs"
                            double csharp2cuda_temp_286;
#line 711 "VectorModule.cs"
                            if (((opcode) == (41)))
                            {
#line 711 "VectorModule.cs"
                                double csharp2cuda_temp_287 = (a)[index];
#line 711 "VectorModule.cs"
                                double csharp2cuda_temp_288 = (a)[index];
#line 711 "VectorModule.cs"
                                csharp2cuda_temp_286 = ((double)(csharp2cuda_i32_sub(((((csharp2cuda_temp_287) > (0.0))) ? 1 : 0), ((((csharp2cuda_temp_288) < (0.0))) ? 1 : 0))));
                            }
                            else
                            {
#line 712 "VectorModule.cs"
                                double csharp2cuda_temp_289 = (a)[index];
#line 712 "VectorModule.cs"
                                double csharp2cuda_temp_290 = (a)[index];
#line 711 "VectorModule.cs"
                                csharp2cuda_temp_286 = __dmul_rn(csharp2cuda_temp_289, csharp2cuda_temp_290);
                            }
#line 710 "VectorModule.cs"
                            csharp2cuda_temp_284 = csharp2cuda_temp_286;
                        }
#line 710 "VectorModule.cs"
                        double value = csharp2cuda_temp_284;
#line 713 "VectorModule.cs"
#line 713 "VectorModule.cs"
                        double* csharp2cuda_temp_291 = &((result)[index]);
                        (*(csharp2cuda_temp_291) = value);
#line 714 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 714 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 708 "VectorModule.cs"
                    int* csharp2cuda_temp_279 = &(index);
#line 708 "VectorModule.cs"
                    int csharp2cuda_temp_280 = *(csharp2cuda_temp_279);
                    (*(csharp2cuda_temp_279) = csharp2cuda_i32_add(csharp2cuda_temp_280, blockDim.x));
                }
            }
#line 716 "VectorModule.cs"
            break;
#line 717 "VectorModule.cs"
        case 32:
#line 718 "VectorModule.cs"
#line 718 "VectorModule.cs"
            int csharp2cuda_temp_292 = (first)->count;
#line 718 "VectorModule.cs"
            bool csharp2cuda_temp_293 = mathblocks_set_vector_shape(output, csharp2cuda_temp_292);
            if ((!(csharp2cuda_temp_293)))
            {
#line 719 "VectorModule.cs"
                break;
            }
#line 720 "VectorModule.cs"
            __syncthreads();
#line 721 "VectorModule.cs"
            {
#line 721 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 721 "VectorModule.cs"
                    bool csharp2cuda_temp_296 = (output)->valid;
#line 721 "VectorModule.cs"
                    bool csharp2cuda_temp_297;
#line 721 "VectorModule.cs"
                    if (csharp2cuda_temp_296)
                    {
#line 721 "VectorModule.cs"
                        int csharp2cuda_temp_298 = (first)->count;
#line 721 "VectorModule.cs"
                        csharp2cuda_temp_297 = ((index) < (csharp2cuda_temp_298));
                    }
                    else
                    {
#line 721 "VectorModule.cs"
                        csharp2cuda_temp_297 = false;
                    }
                    if (!(csharp2cuda_temp_297))
                        break;
#line 722 "VectorModule.cs"
                    {
#line 723 "VectorModule.cs"
#line 723 "VectorModule.cs"
                        double* csharp2cuda_temp_299 = &((result)[index]);
#line 723 "VectorModule.cs"
                        double csharp2cuda_temp_300 = (a)[index];
#line 723 "VectorModule.cs"
                        double csharp2cuda_temp_301 = (second)->scalar_value;
                        (*(csharp2cuda_temp_299) = mathblocks_power(csharp2cuda_temp_300, csharp2cuda_temp_301));
#line 724 "VectorModule.cs"
#line 724 "VectorModule.cs"
                        double csharp2cuda_temp_302 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_302))))
                        {
#line 724 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 721 "VectorModule.cs"
                    int* csharp2cuda_temp_294 = &(index);
#line 721 "VectorModule.cs"
                    int csharp2cuda_temp_295 = *(csharp2cuda_temp_294);
                    (*(csharp2cuda_temp_294) = csharp2cuda_i32_add(csharp2cuda_temp_295, blockDim.x));
                }
            }
#line 726 "VectorModule.cs"
            break;
#line 727 "VectorModule.cs"
        case 33:
#line 728 "VectorModule.cs"
#line 728 "VectorModule.cs"
            int csharp2cuda_temp_303 = (first)->count;
#line 728 "VectorModule.cs"
            bool csharp2cuda_temp_304 = mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_303, 1));
            if ((!(csharp2cuda_temp_304)))
            {
#line 729 "VectorModule.cs"
                break;
            }
#line 730 "VectorModule.cs"
            __syncthreads();
#line 731 "VectorModule.cs"
#line 731 "VectorModule.cs"
            bool csharp2cuda_temp_305;
#line 731 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 731 "VectorModule.cs"
                csharp2cuda_temp_305 = (output)->valid;
            }
            else
            {
#line 731 "VectorModule.cs"
                csharp2cuda_temp_305 = false;
            }
            if (csharp2cuda_temp_305)
            {
#line 731 "VectorModule.cs"
#line 731 "VectorModule.cs"
                double* csharp2cuda_temp_306 = &((result)[0]);
#line 731 "VectorModule.cs"
                double csharp2cuda_temp_307 = (second)->scalar_value;
                (*(csharp2cuda_temp_306) = csharp2cuda_temp_307);
            }
#line 732 "VectorModule.cs"
            {
#line 732 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 732 "VectorModule.cs"
                    bool csharp2cuda_temp_310 = (output)->valid;
#line 732 "VectorModule.cs"
                    bool csharp2cuda_temp_311;
#line 732 "VectorModule.cs"
                    if (csharp2cuda_temp_310)
                    {
#line 732 "VectorModule.cs"
                        int csharp2cuda_temp_312 = (first)->count;
#line 732 "VectorModule.cs"
                        csharp2cuda_temp_311 = ((index) < (csharp2cuda_temp_312));
                    }
                    else
                    {
#line 732 "VectorModule.cs"
                        csharp2cuda_temp_311 = false;
                    }
                    if (!(csharp2cuda_temp_311))
                        break;
#line 733 "VectorModule.cs"
#line 733 "VectorModule.cs"
                    double* csharp2cuda_temp_313 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 733 "VectorModule.cs"
                    double csharp2cuda_temp_314 = (a)[index];
                    (*(csharp2cuda_temp_313) = csharp2cuda_temp_314);
#line 732 "VectorModule.cs"
                    int* csharp2cuda_temp_308 = &(index);
#line 732 "VectorModule.cs"
                    int csharp2cuda_temp_309 = *(csharp2cuda_temp_308);
                    (*(csharp2cuda_temp_308) = csharp2cuda_i32_add(csharp2cuda_temp_309, blockDim.x));
                }
            }
#line 734 "VectorModule.cs"
            break;
#line 735 "VectorModule.cs"
        case 34:
#line 736 "VectorModule.cs"
            if (((thread) == (0)))
#line 737 "VectorModule.cs"
            {
#line 738 "VectorModule.cs"
                double product = 1.0;
#line 739 "VectorModule.cs"
                {
#line 739 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 739 "VectorModule.cs"
                        int csharp2cuda_temp_316 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_316))))
                            break;
#line 739 "VectorModule.cs"
#line 739 "VectorModule.cs"
                        double* csharp2cuda_temp_317 = &(product);
#line 739 "VectorModule.cs"
                        double csharp2cuda_temp_318 = *(csharp2cuda_temp_317);
#line 739 "VectorModule.cs"
                        double csharp2cuda_temp_319 = (a)[index];
                        (*(csharp2cuda_temp_317) = __dmul_rn(csharp2cuda_temp_318, csharp2cuda_temp_319));
#line 739 "VectorModule.cs"
                        int* csharp2cuda_temp_315 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_315));
                    }
                }
#line 740 "VectorModule.cs"
#line 740 "VectorModule.cs"
                double* csharp2cuda_temp_320 = &((output)->scalar_value);
                (*(csharp2cuda_temp_320) = product);
#line 741 "VectorModule.cs"
                if ((!(isfinite(product))))
                {
#line 741 "VectorModule.cs"
#line 741 "VectorModule.cs"
                    int* csharp2cuda_temp_321 = &((output)->valid);
                    (*(csharp2cuda_temp_321) = 0);
                }
            }
#line 743 "VectorModule.cs"
            break;
#line 744 "VectorModule.cs"
        case 36:
#line 745 "VectorModule.cs"
#line 745 "VectorModule.cs"
            int csharp2cuda_temp_322 = (first)->count;
#line 745 "VectorModule.cs"
            bool csharp2cuda_temp_323 = mathblocks_set_vector_shape(output, csharp2cuda_temp_322);
            if ((!(csharp2cuda_temp_323)))
            {
#line 746 "VectorModule.cs"
                break;
            }
#line 747 "VectorModule.cs"
            __syncthreads();
#line 748 "VectorModule.cs"
            {
#line 748 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 748 "VectorModule.cs"
                    bool csharp2cuda_temp_326 = (output)->valid;
#line 748 "VectorModule.cs"
                    bool csharp2cuda_temp_327;
#line 748 "VectorModule.cs"
                    if (csharp2cuda_temp_326)
                    {
#line 748 "VectorModule.cs"
                        int csharp2cuda_temp_328 = (first)->count;
#line 748 "VectorModule.cs"
                        csharp2cuda_temp_327 = ((index) < (csharp2cuda_temp_328));
                    }
                    else
                    {
#line 748 "VectorModule.cs"
                        csharp2cuda_temp_327 = false;
                    }
                    if (!(csharp2cuda_temp_327))
                        break;
#line 749 "VectorModule.cs"
#line 749 "VectorModule.cs"
                    double* csharp2cuda_temp_329 = &((result)[index]);
#line 749 "VectorModule.cs"
                    int csharp2cuda_temp_330 = (first)->count;
#line 749 "VectorModule.cs"
                    double csharp2cuda_temp_331 = mathblocks_vector_rank_at(a, csharp2cuda_temp_330, index);
                    (*(csharp2cuda_temp_329) = csharp2cuda_temp_331);
#line 748 "VectorModule.cs"
                    int* csharp2cuda_temp_324 = &(index);
#line 748 "VectorModule.cs"
                    int csharp2cuda_temp_325 = *(csharp2cuda_temp_324);
                    (*(csharp2cuda_temp_324) = csharp2cuda_i32_add(csharp2cuda_temp_325, blockDim.x));
                }
            }
#line 750 "VectorModule.cs"
            break;
#line 751 "VectorModule.cs"
        case 37:
#line 752 "VectorModule.cs"
            {
#line 753 "VectorModule.cs"
                int count = 0;
#line 754 "VectorModule.cs"
#line 754 "VectorModule.cs"
                double csharp2cuda_temp_332 = (second)->scalar_value;
#line 754 "VectorModule.cs"
                int* csharp2cuda_temp_333 = &(count);
#line 754 "VectorModule.cs"
                bool csharp2cuda_temp_334 = mathblocks_nonnegative_integer(csharp2cuda_temp_332, csharp2cuda_temp_333);
#line 754 "VectorModule.cs"
                bool csharp2cuda_temp_335;
#line 754 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_334))))
                {
#line 754 "VectorModule.cs"
                    csharp2cuda_temp_335 = ((count) > (1000000));
                }
                else
                {
#line 754 "VectorModule.cs"
                    csharp2cuda_temp_335 = true;
                }
                if (csharp2cuda_temp_335)
#line 755 "VectorModule.cs"
                {
#line 756 "VectorModule.cs"
                    if (((thread) == (0)))
                    {
#line 756 "VectorModule.cs"
#line 756 "VectorModule.cs"
                        int* csharp2cuda_temp_336 = &((output)->valid);
                        (*(csharp2cuda_temp_336) = 0);
                    }
#line 757 "VectorModule.cs"
                    break;
                }
#line 759 "VectorModule.cs"
#line 759 "VectorModule.cs"
                bool csharp2cuda_temp_337 = mathblocks_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_337)))
                {
#line 760 "VectorModule.cs"
                    break;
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
                        bool csharp2cuda_temp_340 = (output)->valid;
#line 762 "VectorModule.cs"
                        bool csharp2cuda_temp_341;
#line 762 "VectorModule.cs"
                        if (csharp2cuda_temp_340)
                        {
#line 762 "VectorModule.cs"
                            int csharp2cuda_temp_342 = (output)->count;
#line 762 "VectorModule.cs"
                            csharp2cuda_temp_341 = ((index) < (csharp2cuda_temp_342));
                        }
                        else
                        {
#line 762 "VectorModule.cs"
                            csharp2cuda_temp_341 = false;
                        }
                        if (!(csharp2cuda_temp_341))
                            break;
#line 763 "VectorModule.cs"
#line 763 "VectorModule.cs"
                        double* csharp2cuda_temp_343 = &((result)[index]);
#line 763 "VectorModule.cs"
                        double csharp2cuda_temp_344 = (first)->scalar_value;
                        (*(csharp2cuda_temp_343) = csharp2cuda_temp_344);
#line 762 "VectorModule.cs"
                        int* csharp2cuda_temp_338 = &(index);
#line 762 "VectorModule.cs"
                        int csharp2cuda_temp_339 = *(csharp2cuda_temp_338);
                        (*(csharp2cuda_temp_338) = csharp2cuda_i32_add(csharp2cuda_temp_339, blockDim.x));
                    }
                }
#line 764 "VectorModule.cs"
                break;
            }
#line 766 "VectorModule.cs"
        case 38:
#line 767 "VectorModule.cs"
#line 767 "VectorModule.cs"
            int csharp2cuda_temp_345 = (first)->count;
#line 767 "VectorModule.cs"
            bool csharp2cuda_temp_346 = mathblocks_set_vector_shape(output, csharp2cuda_temp_345);
            if ((!(csharp2cuda_temp_346)))
            {
#line 768 "VectorModule.cs"
                break;
            }
#line 769 "VectorModule.cs"
            __syncthreads();
#line 770 "VectorModule.cs"
            {
#line 770 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 770 "VectorModule.cs"
                    bool csharp2cuda_temp_349 = (output)->valid;
#line 770 "VectorModule.cs"
                    bool csharp2cuda_temp_350;
#line 770 "VectorModule.cs"
                    if (csharp2cuda_temp_349)
                    {
#line 770 "VectorModule.cs"
                        int csharp2cuda_temp_351 = (first)->count;
#line 770 "VectorModule.cs"
                        csharp2cuda_temp_350 = ((index) < (csharp2cuda_temp_351));
                    }
                    else
                    {
#line 770 "VectorModule.cs"
                        csharp2cuda_temp_350 = false;
                    }
                    if (!(csharp2cuda_temp_350))
                        break;
#line 771 "VectorModule.cs"
#line 771 "VectorModule.cs"
                    double* csharp2cuda_temp_352 = &((result)[index]);
#line 771 "VectorModule.cs"
                    int csharp2cuda_temp_353 = (first)->count;
#line 771 "VectorModule.cs"
                    double csharp2cuda_temp_354 = (a)[csharp2cuda_i32_sub(csharp2cuda_i32_sub(csharp2cuda_temp_353, index), 1)];
                    (*(csharp2cuda_temp_352) = csharp2cuda_temp_354);
#line 770 "VectorModule.cs"
                    int* csharp2cuda_temp_347 = &(index);
#line 770 "VectorModule.cs"
                    int csharp2cuda_temp_348 = *(csharp2cuda_temp_347);
                    (*(csharp2cuda_temp_347) = csharp2cuda_i32_add(csharp2cuda_temp_348, blockDim.x));
                }
            }
#line 772 "VectorModule.cs"
            break;
#line 773 "VectorModule.cs"
        case 39:
#line 774 "VectorModule.cs"
#line 774 "VectorModule.cs"
            int csharp2cuda_temp_355 = (first)->count;
#line 774 "VectorModule.cs"
            bool csharp2cuda_temp_356 = mathblocks_set_vector_shape(output, csharp2cuda_temp_355);
            if ((!(csharp2cuda_temp_356)))
            {
#line 775 "VectorModule.cs"
                break;
            }
#line 776 "VectorModule.cs"
            __syncthreads();
#line 777 "VectorModule.cs"
            {
#line 777 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 777 "VectorModule.cs"
                    bool csharp2cuda_temp_359 = (output)->valid;
#line 777 "VectorModule.cs"
                    bool csharp2cuda_temp_360;
#line 777 "VectorModule.cs"
                    if (csharp2cuda_temp_359)
                    {
#line 777 "VectorModule.cs"
                        int csharp2cuda_temp_361 = (first)->count;
#line 777 "VectorModule.cs"
                        csharp2cuda_temp_360 = ((index) < (csharp2cuda_temp_361));
                    }
                    else
                    {
#line 777 "VectorModule.cs"
                        csharp2cuda_temp_360 = false;
                    }
                    if (!(csharp2cuda_temp_360))
                        break;
#line 778 "VectorModule.cs"
                    {
#line 779 "VectorModule.cs"
#line 779 "VectorModule.cs"
                        double* csharp2cuda_temp_362 = &((result)[index]);
#line 779 "VectorModule.cs"
                        double csharp2cuda_temp_363 = (a)[index];
#line 779 "VectorModule.cs"
                        double csharp2cuda_temp_364 = (second)->scalar_value;
                        (*(csharp2cuda_temp_362) = __dmul_rn(csharp2cuda_temp_363, csharp2cuda_temp_364));
#line 780 "VectorModule.cs"
#line 780 "VectorModule.cs"
                        double csharp2cuda_temp_365 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_365))))
                        {
#line 780 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 777 "VectorModule.cs"
                    int* csharp2cuda_temp_357 = &(index);
#line 777 "VectorModule.cs"
                    int csharp2cuda_temp_358 = *(csharp2cuda_temp_357);
                    (*(csharp2cuda_temp_357) = csharp2cuda_i32_add(csharp2cuda_temp_358, blockDim.x));
                }
            }
#line 782 "VectorModule.cs"
            break;
#line 783 "VectorModule.cs"
        case 40:
#line 784 "VectorModule.cs"
#line 784 "VectorModule.cs"
            int csharp2cuda_temp_366 = (first)->count;
#line 784 "VectorModule.cs"
            bool csharp2cuda_temp_367 = mathblocks_set_vector_shape(output, csharp2cuda_temp_366);
            if ((!(csharp2cuda_temp_367)))
            {
#line 785 "VectorModule.cs"
                break;
            }
#line 786 "VectorModule.cs"
            if (((thread) == (0)))
#line 787 "VectorModule.cs"
            {
#line 788 "VectorModule.cs"
#line 788 "VectorModule.cs"
                int csharp2cuda_temp_368 = (first)->count;
#line 788 "VectorModule.cs"
                int csharp2cuda_temp_369 = (second)->count;
#line 788 "VectorModule.cs"
                bool csharp2cuda_temp_370;
#line 788 "VectorModule.cs"
                if (!(((csharp2cuda_temp_368) != (csharp2cuda_temp_369))))
                {
#line 788 "VectorModule.cs"
                    int csharp2cuda_temp_371 = (first)->count;
#line 788 "VectorModule.cs"
                    int csharp2cuda_temp_372 = (third)->count;
#line 788 "VectorModule.cs"
                    csharp2cuda_temp_370 = ((csharp2cuda_temp_371) != (csharp2cuda_temp_372));
                }
                else
                {
#line 788 "VectorModule.cs"
                    csharp2cuda_temp_370 = true;
                }
                if (csharp2cuda_temp_370)
                {
#line 788 "VectorModule.cs"
#line 788 "VectorModule.cs"
                    int* csharp2cuda_temp_373 = &((output)->valid);
                    (*(csharp2cuda_temp_373) = 0);
                }
            }
#line 790 "VectorModule.cs"
            __syncthreads();
#line 791 "VectorModule.cs"
            {
#line 791 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 791 "VectorModule.cs"
                    bool csharp2cuda_temp_376 = (output)->valid;
#line 791 "VectorModule.cs"
                    bool csharp2cuda_temp_377;
#line 791 "VectorModule.cs"
                    if (csharp2cuda_temp_376)
                    {
#line 791 "VectorModule.cs"
                        int csharp2cuda_temp_378 = (first)->count;
#line 791 "VectorModule.cs"
                        csharp2cuda_temp_377 = ((index) < (csharp2cuda_temp_378));
                    }
                    else
                    {
#line 791 "VectorModule.cs"
                        csharp2cuda_temp_377 = false;
                    }
                    if (!(csharp2cuda_temp_377))
                        break;
#line 792 "VectorModule.cs"
#line 792 "VectorModule.cs"
                    double* csharp2cuda_temp_379 = &((result)[index]);
#line 792 "VectorModule.cs"
                    bool csharp2cuda_temp_380 = (boolean_a)[index];
#line 792 "VectorModule.cs"
                    double csharp2cuda_temp_381;
#line 792 "VectorModule.cs"
                    if (csharp2cuda_temp_380)
                    {
#line 792 "VectorModule.cs"
                        csharp2cuda_temp_381 = (b)[index];
                    }
                    else
                    {
#line 792 "VectorModule.cs"
                        csharp2cuda_temp_381 = (c)[index];
                    }
                    (*(csharp2cuda_temp_379) = csharp2cuda_temp_381);
#line 791 "VectorModule.cs"
                    int* csharp2cuda_temp_374 = &(index);
#line 791 "VectorModule.cs"
                    int csharp2cuda_temp_375 = *(csharp2cuda_temp_374);
                    (*(csharp2cuda_temp_374) = csharp2cuda_i32_add(csharp2cuda_temp_375, blockDim.x));
                }
            }
#line 793 "VectorModule.cs"
            break;
#line 794 "VectorModule.cs"
        case 42:
#line 795 "VectorModule.cs"
            {
#line 796 "VectorModule.cs"
                int slice_start = 0;
#line 797 "VectorModule.cs"
                int length = 0;
#line 798 "VectorModule.cs"
#line 798 "VectorModule.cs"
                double csharp2cuda_temp_382 = (second)->scalar_value;
#line 798 "VectorModule.cs"
                int* csharp2cuda_temp_383 = &(slice_start);
#line 798 "VectorModule.cs"
                bool csharp2cuda_temp_384 = mathblocks_nonnegative_integer(csharp2cuda_temp_382, csharp2cuda_temp_383);
#line 798 "VectorModule.cs"
                bool csharp2cuda_temp_385;
#line 798 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_384))))
                {
#line 799 "VectorModule.cs"
                    double csharp2cuda_temp_386 = (third)->scalar_value;
#line 799 "VectorModule.cs"
                    int* csharp2cuda_temp_387 = &(length);
#line 799 "VectorModule.cs"
                    bool csharp2cuda_temp_388 = mathblocks_nonnegative_integer(csharp2cuda_temp_386, csharp2cuda_temp_387);
#line 798 "VectorModule.cs"
                    csharp2cuda_temp_385 = (!(csharp2cuda_temp_388));
                }
                else
                {
#line 798 "VectorModule.cs"
                    csharp2cuda_temp_385 = true;
                }
#line 798 "VectorModule.cs"
                bool csharp2cuda_temp_389;
#line 798 "VectorModule.cs"
                if (!(csharp2cuda_temp_385))
                {
#line 800 "VectorModule.cs"
                    int csharp2cuda_temp_390 = (first)->count;
#line 798 "VectorModule.cs"
                    csharp2cuda_temp_389 = ((slice_start) > (csharp2cuda_temp_390));
                }
                else
                {
#line 798 "VectorModule.cs"
                    csharp2cuda_temp_389 = true;
                }
#line 798 "VectorModule.cs"
                bool csharp2cuda_temp_391;
#line 798 "VectorModule.cs"
                if (!(csharp2cuda_temp_389))
                {
#line 800 "VectorModule.cs"
                    int csharp2cuda_temp_392 = (first)->count;
#line 798 "VectorModule.cs"
                    csharp2cuda_temp_391 = ((length) > (csharp2cuda_i32_sub(csharp2cuda_temp_392, slice_start)));
                }
                else
                {
#line 798 "VectorModule.cs"
                    csharp2cuda_temp_391 = true;
                }
                if (csharp2cuda_temp_391)
#line 801 "VectorModule.cs"
                {
#line 802 "VectorModule.cs"
                    if (((thread) == (0)))
                    {
#line 802 "VectorModule.cs"
#line 802 "VectorModule.cs"
                        int* csharp2cuda_temp_393 = &((output)->valid);
                        (*(csharp2cuda_temp_393) = 0);
                    }
#line 803 "VectorModule.cs"
                    break;
                }
#line 805 "VectorModule.cs"
#line 805 "VectorModule.cs"
                bool csharp2cuda_temp_394 = mathblocks_set_vector_shape(output, length);
                if ((!(csharp2cuda_temp_394)))
                {
#line 806 "VectorModule.cs"
                    break;
                }
#line 807 "VectorModule.cs"
                __syncthreads();
#line 808 "VectorModule.cs"
                if ((output)->valid)
#line 809 "VectorModule.cs"
                {
#line 810 "VectorModule.cs"
                    double csharp2cuda_temp_395 = (second)->scalar_value;
#line 810 "VectorModule.cs"
                    int start = csharp2cuda_f64_to_i32(csharp2cuda_temp_395);
#line 811 "VectorModule.cs"
                    {
#line 811 "VectorModule.cs"
                        int index = thread;
                        while (true)
                        {
#line 811 "VectorModule.cs"
                            int csharp2cuda_temp_398 = (output)->count;
                            if (!(((index) < (csharp2cuda_temp_398))))
                                break;
#line 812 "VectorModule.cs"
#line 812 "VectorModule.cs"
                            double* csharp2cuda_temp_399 = &((result)[index]);
#line 812 "VectorModule.cs"
                            double csharp2cuda_temp_400 = (a)[csharp2cuda_i32_add(start, index)];
                            (*(csharp2cuda_temp_399) = csharp2cuda_temp_400);
#line 811 "VectorModule.cs"
                            int* csharp2cuda_temp_396 = &(index);
#line 811 "VectorModule.cs"
                            int csharp2cuda_temp_397 = *(csharp2cuda_temp_396);
                            (*(csharp2cuda_temp_396) = csharp2cuda_i32_add(csharp2cuda_temp_397, blockDim.x));
                        }
                    }
                }
#line 814 "VectorModule.cs"
                break;
            }
#line 816 "VectorModule.cs"
        case 43:
#line 817 "VectorModule.cs"
#line 817 "VectorModule.cs"
            int csharp2cuda_temp_401 = (first)->count;
#line 817 "VectorModule.cs"
            bool csharp2cuda_temp_402 = mathblocks_set_vector_shape(output, csharp2cuda_temp_401);
            if ((!(csharp2cuda_temp_402)))
            {
#line 818 "VectorModule.cs"
                break;
            }
#line 819 "VectorModule.cs"
            if (((thread) == (0)))
#line 820 "VectorModule.cs"
            {
#line 822 "VectorModule.cs"
#line 822 "VectorModule.cs"
                int csharp2cuda_temp_403 = (first)->count;
#line 822 "VectorModule.cs"
                bool csharp2cuda_temp_404;
#line 822 "VectorModule.cs"
                if (((csharp2cuda_temp_403) > (0)))
                {
#line 822 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_405 = (output)->scratch_pointer;
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_404 = ((csharp2cuda_temp_405) == (((unsigned long long)(0))));
                }
                else
                {
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_404 = false;
                }
                if (csharp2cuda_temp_404)
                {
#line 823 "VectorModule.cs"
#line 823 "VectorModule.cs"
                    int* csharp2cuda_temp_406 = &((output)->valid);
                    (*(csharp2cuda_temp_406) = 0);
                }
                else
                {
#line 825 "VectorModule.cs"
                    mathblocks_copy_and_sort(first, output);
                }
            }
#line 827 "VectorModule.cs"
            break;
#line 828 "VectorModule.cs"
        case 46:
#line 829 "VectorModule.cs"
#line 829 "VectorModule.cs"
            int csharp2cuda_temp_407 = (first)->count;
#line 829 "VectorModule.cs"
            bool csharp2cuda_temp_408 = mathblocks_set_vector_shape(output, csharp2cuda_temp_407);
            if ((!(csharp2cuda_temp_408)))
            {
#line 830 "VectorModule.cs"
                break;
            }
#line 831 "VectorModule.cs"
            if (((thread) == (0)))
#line 832 "VectorModule.cs"
            {
#line 833 "VectorModule.cs"
#line 833 "VectorModule.cs"
                int csharp2cuda_temp_409 = (first)->count;
                if (((csharp2cuda_temp_409) <= (0)))
#line 834 "VectorModule.cs"
                {
#line 835 "VectorModule.cs"
#line 835 "VectorModule.cs"
                    int* csharp2cuda_temp_410 = &((output)->valid);
                    (*(csharp2cuda_temp_410) = 0);
#line 836 "VectorModule.cs"
                    break;
                }
#line 838 "VectorModule.cs"
                double mean = 0.0;
#line 839 "VectorModule.cs"
                double deviation = 0.0;
#line 840 "VectorModule.cs"
#line 840 "VectorModule.cs"
                int csharp2cuda_temp_411 = (first)->count;
#line 840 "VectorModule.cs"
                double* csharp2cuda_temp_412 = &(mean);
#line 840 "VectorModule.cs"
                double* csharp2cuda_temp_413 = &(deviation);
                mathblocks_vector_standardize_moments(a, csharp2cuda_temp_411, csharp2cuda_temp_412, csharp2cuda_temp_413);
#line 841 "VectorModule.cs"
                {
#line 841 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 841 "VectorModule.cs"
                        int csharp2cuda_temp_415 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_415))))
                            break;
#line 842 "VectorModule.cs"
                        {
#line 843 "VectorModule.cs"
#line 843 "VectorModule.cs"
                            double* csharp2cuda_temp_416 = &((result)[index]);
#line 843 "VectorModule.cs"
                            double csharp2cuda_temp_417 = (a)[index];
#line 843 "VectorModule.cs"
                            double csharp2cuda_temp_418 = __ddiv_rn(__dsub_rn(csharp2cuda_temp_417, mean), deviation);
                            (*(csharp2cuda_temp_416) = csharp2cuda_temp_418);
#line 844 "VectorModule.cs"
#line 844 "VectorModule.cs"
                            double csharp2cuda_temp_419 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_419))))
                            {
#line 844 "VectorModule.cs"
#line 844 "VectorModule.cs"
                                int* csharp2cuda_temp_420 = &((output)->valid);
                                (*(csharp2cuda_temp_420) = 0);
                            }
                        }
#line 841 "VectorModule.cs"
                        int* csharp2cuda_temp_414 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_414));
                    }
                }
            }
#line 847 "VectorModule.cs"
            break;
#line 848 "VectorModule.cs"
        case 49:
#line 849 "VectorModule.cs"
            if (((thread) == (0)))
#line 850 "VectorModule.cs"
            {
#line 851 "VectorModule.cs"
                int count = 0;
#line 852 "VectorModule.cs"
                {
#line 852 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 852 "VectorModule.cs"
                        int csharp2cuda_temp_422 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_422))))
                            break;
#line 853 "VectorModule.cs"
                        {
#line 855 "VectorModule.cs"
                            bool stored = mathblocks_result_fits(output, ((long long)(count)));
#line 856 "VectorModule.cs"
                            int csharp2cuda_temp_423;
#line 856 "VectorModule.cs"
                            if (stored)
                            {
#line 856 "VectorModule.cs"
                                csharp2cuda_temp_423 = count;
                            }
                            else
                            {
#line 856 "VectorModule.cs"
                                csharp2cuda_temp_423 = index;
                            }
#line 856 "VectorModule.cs"
                            int seen_count = csharp2cuda_temp_423;
#line 857 "VectorModule.cs"
                            bool found = false;
#line 858 "VectorModule.cs"
                            {
#line 858 "VectorModule.cs"
                                int prior = 0;
                                while (true)
                                {
                                    if (!(((prior) < (seen_count))))
                                        break;
#line 859 "VectorModule.cs"
                                    {
#line 860 "VectorModule.cs"
                                        double csharp2cuda_temp_425;
#line 860 "VectorModule.cs"
                                        if (stored)
                                        {
#line 860 "VectorModule.cs"
                                            csharp2cuda_temp_425 = (result)[prior];
                                        }
                                        else
                                        {
#line 860 "VectorModule.cs"
                                            csharp2cuda_temp_425 = (a)[prior];
                                        }
#line 860 "VectorModule.cs"
                                        double earlier = csharp2cuda_temp_425;
#line 861 "VectorModule.cs"
#line 861 "VectorModule.cs"
                                        double csharp2cuda_temp_426 = (a)[index];
                                        if (((earlier) == (csharp2cuda_temp_426)))
#line 861 "VectorModule.cs"
                                        {
#line 861 "VectorModule.cs"
#line 861 "VectorModule.cs"
                                            bool* csharp2cuda_temp_427 = &(found);
                                            (*(csharp2cuda_temp_427) = true);
#line 861 "VectorModule.cs"
                                            break;
                                        }
                                    }
#line 858 "VectorModule.cs"
                                    int* csharp2cuda_temp_424 = &(prior);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_424));
                                }
                            }
#line 863 "VectorModule.cs"
                            if (found)
                            {
#line 864 "VectorModule.cs"
                                goto csharp2cuda_for_continue_26;
                            }
#line 865 "VectorModule.cs"
                            if (mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(count)), ((long long)(1)))))
                            {
#line 866 "VectorModule.cs"
#line 866 "VectorModule.cs"
                                double* csharp2cuda_temp_428 = &((result)[count]);
#line 866 "VectorModule.cs"
                                double csharp2cuda_temp_429 = (a)[index];
                                (*(csharp2cuda_temp_428) = csharp2cuda_temp_429);
                            }
#line 867 "VectorModule.cs"
#line 867 "VectorModule.cs"
                            int* csharp2cuda_temp_430 = &(count);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_430));
                        }
                        csharp2cuda_for_continue_26:
#line 852 "VectorModule.cs"
                        int* csharp2cuda_temp_421 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_421));
                    }
                }
#line 869 "VectorModule.cs"
#line 869 "VectorModule.cs"
                bool csharp2cuda_temp_431 = mathblocks_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_431)))
                {
#line 870 "VectorModule.cs"
                    break;
                }
            }
#line 872 "VectorModule.cs"
            break;
#line 873 "VectorModule.cs"
        case 50:
        case 52:
        case 55:
#line 876 "VectorModule.cs"
            {
#line 877 "VectorModule.cs"
                if (((thread) == (0)))
#line 878 "VectorModule.cs"
                {
#line 879 "VectorModule.cs"
#line 879 "VectorModule.cs"
                    int* csharp2cuda_temp_432 = &((output)->boolean_value);
#line 879 "VectorModule.cs"
                    int csharp2cuda_temp_433;
#line 879 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 879 "VectorModule.cs"
                        csharp2cuda_temp_433 = 1;
                    }
                    else
                    {
#line 879 "VectorModule.cs"
                        csharp2cuda_temp_433 = 0;
                    }
                    (*(csharp2cuda_temp_432) = csharp2cuda_temp_433);
#line 880 "VectorModule.cs"
#line 880 "VectorModule.cs"
                    double* csharp2cuda_temp_434 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_434) = 0.0);
                }
#line 882 "VectorModule.cs"
                __syncthreads();
#line 883 "VectorModule.cs"
                int local_count = 0;
#line 884 "VectorModule.cs"
                bool local_all = true;
#line 885 "VectorModule.cs"
                bool local_any = false;
#line 886 "VectorModule.cs"
                {
#line 886 "VectorModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 886 "VectorModule.cs"
                        int csharp2cuda_temp_437 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_437))))
                            break;
#line 887 "VectorModule.cs"
                        {
#line 888 "VectorModule.cs"
                            int csharp2cuda_temp_438 = (boolean_a)[index];
#line 888 "VectorModule.cs"
                            bool value = ((csharp2cuda_temp_438) != (0));
#line 889 "VectorModule.cs"
                            if (value)
                            {
#line 889 "VectorModule.cs"
#line 889 "VectorModule.cs"
                                int* csharp2cuda_temp_439 = &(local_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_439));
                            }
#line 890 "VectorModule.cs"
#line 890 "VectorModule.cs"
                            bool* csharp2cuda_temp_440 = &(local_all);
#line 890 "VectorModule.cs"
                            bool csharp2cuda_temp_441;
#line 890 "VectorModule.cs"
                            if (local_all)
                            {
#line 890 "VectorModule.cs"
                                csharp2cuda_temp_441 = value;
                            }
                            else
                            {
#line 890 "VectorModule.cs"
                                csharp2cuda_temp_441 = false;
                            }
                            (*(csharp2cuda_temp_440) = csharp2cuda_temp_441);
#line 891 "VectorModule.cs"
#line 891 "VectorModule.cs"
                            bool* csharp2cuda_temp_442 = &(local_any);
#line 891 "VectorModule.cs"
                            bool csharp2cuda_temp_443;
#line 891 "VectorModule.cs"
                            if (!(local_any))
                            {
#line 891 "VectorModule.cs"
                                csharp2cuda_temp_443 = value;
                            }
                            else
                            {
#line 891 "VectorModule.cs"
                                csharp2cuda_temp_443 = true;
                            }
                            (*(csharp2cuda_temp_442) = csharp2cuda_temp_443);
                        }
#line 886 "VectorModule.cs"
                        int* csharp2cuda_temp_435 = &(index);
#line 886 "VectorModule.cs"
                        int csharp2cuda_temp_436 = *(csharp2cuda_temp_435);
                        (*(csharp2cuda_temp_435) = csharp2cuda_i32_add(csharp2cuda_temp_436, blockDim.x));
                    }
                }
#line 893 "VectorModule.cs"
#line 893 "VectorModule.cs"
                bool csharp2cuda_temp_444;
#line 893 "VectorModule.cs"
                if (((opcode) == (55)))
                {
#line 893 "VectorModule.cs"
                    csharp2cuda_temp_444 = ((local_count) != (0));
                }
                else
                {
#line 893 "VectorModule.cs"
                    csharp2cuda_temp_444 = false;
                }
                if (csharp2cuda_temp_444)
                {
#line 894 "VectorModule.cs"
                    atomicAdd(&((output)->boolean_value), local_count);
                }
                else
                {
#line 895 "VectorModule.cs"
#line 895 "VectorModule.cs"
                    bool csharp2cuda_temp_445;
#line 895 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 895 "VectorModule.cs"
                        csharp2cuda_temp_445 = (!(local_all));
                    }
                    else
                    {
#line 895 "VectorModule.cs"
                        csharp2cuda_temp_445 = false;
                    }
                    if (csharp2cuda_temp_445)
                    {
#line 896 "VectorModule.cs"
                        atomicExch(&((output)->boolean_value), 0);
                    }
                    else
                    {
#line 897 "VectorModule.cs"
#line 897 "VectorModule.cs"
                        bool csharp2cuda_temp_446;
#line 897 "VectorModule.cs"
                        if (((opcode) == (52)))
                        {
#line 897 "VectorModule.cs"
                            csharp2cuda_temp_446 = local_any;
                        }
                        else
                        {
#line 897 "VectorModule.cs"
                            csharp2cuda_temp_446 = false;
                        }
                        if (csharp2cuda_temp_446)
                        {
#line 898 "VectorModule.cs"
                            atomicExch(&((output)->boolean_value), 1);
                        }
                    }
                }
#line 899 "VectorModule.cs"
                __syncthreads();
#line 900 "VectorModule.cs"
#line 900 "VectorModule.cs"
                bool csharp2cuda_temp_447;
#line 900 "VectorModule.cs"
                if (((thread) == (0)))
                {
#line 900 "VectorModule.cs"
                    csharp2cuda_temp_447 = ((opcode) == (55));
                }
                else
                {
#line 900 "VectorModule.cs"
                    csharp2cuda_temp_447 = false;
                }
                if (csharp2cuda_temp_447)
#line 901 "VectorModule.cs"
                {
#line 902 "VectorModule.cs"
#line 902 "VectorModule.cs"
                    double* csharp2cuda_temp_448 = &((output)->scalar_value);
#line 902 "VectorModule.cs"
                    int csharp2cuda_temp_449 = (output)->boolean_value;
                    (*(csharp2cuda_temp_448) = ((double)(csharp2cuda_temp_449)));
#line 903 "VectorModule.cs"
#line 903 "VectorModule.cs"
                    int* csharp2cuda_temp_450 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_450) = 0);
                }
#line 905 "VectorModule.cs"
                break;
            }
#line 907 "VectorModule.cs"
        case 51:
        case 54:
        case 57:
#line 910 "VectorModule.cs"
#line 910 "VectorModule.cs"
            int csharp2cuda_temp_451 = (first)->count;
#line 910 "VectorModule.cs"
            bool csharp2cuda_temp_452 = mathblocks_set_vector_shape(output, csharp2cuda_temp_451);
            if ((!(csharp2cuda_temp_452)))
            {
#line 911 "VectorModule.cs"
                break;
            }
#line 912 "VectorModule.cs"
            if (((thread) == (0)))
#line 913 "VectorModule.cs"
            {
#line 914 "VectorModule.cs"
#line 914 "VectorModule.cs"
                int csharp2cuda_temp_453 = (first)->count;
#line 914 "VectorModule.cs"
                int csharp2cuda_temp_454 = (second)->count;
                if (((csharp2cuda_temp_453) != (csharp2cuda_temp_454)))
                {
#line 914 "VectorModule.cs"
#line 914 "VectorModule.cs"
                    int* csharp2cuda_temp_455 = &((output)->valid);
                    (*(csharp2cuda_temp_455) = 0);
                }
            }
#line 916 "VectorModule.cs"
            __syncthreads();
#line 917 "VectorModule.cs"
            {
#line 917 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 917 "VectorModule.cs"
                    bool csharp2cuda_temp_458 = (output)->valid;
#line 917 "VectorModule.cs"
                    bool csharp2cuda_temp_459;
#line 917 "VectorModule.cs"
                    if (csharp2cuda_temp_458)
                    {
#line 917 "VectorModule.cs"
                        int csharp2cuda_temp_460 = (first)->count;
#line 917 "VectorModule.cs"
                        csharp2cuda_temp_459 = ((index) < (csharp2cuda_temp_460));
                    }
                    else
                    {
#line 917 "VectorModule.cs"
                        csharp2cuda_temp_459 = false;
                    }
                    if (!(csharp2cuda_temp_459))
                        break;
#line 918 "VectorModule.cs"
#line 918 "VectorModule.cs"
                    int* csharp2cuda_temp_461 = &((boolean_result)[index]);
#line 918 "VectorModule.cs"
                    bool csharp2cuda_temp_462;
#line 918 "VectorModule.cs"
                    if (((opcode) == (51)))
                    {
#line 918 "VectorModule.cs"
                        bool csharp2cuda_temp_463 = (boolean_a)[index];
#line 918 "VectorModule.cs"
                        bool csharp2cuda_temp_464;
#line 918 "VectorModule.cs"
                        if (csharp2cuda_temp_463)
                        {
#line 918 "VectorModule.cs"
                            csharp2cuda_temp_464 = (boolean_b)[index];
                        }
                        else
                        {
#line 918 "VectorModule.cs"
                            csharp2cuda_temp_464 = false;
                        }
#line 918 "VectorModule.cs"
                        csharp2cuda_temp_462 = csharp2cuda_temp_464;
                    }
                    else
                    {
#line 919 "VectorModule.cs"
                        bool csharp2cuda_temp_465;
#line 919 "VectorModule.cs"
                        if (((opcode) == (54)))
                        {
#line 919 "VectorModule.cs"
                            bool csharp2cuda_temp_466 = (boolean_a)[index];
#line 919 "VectorModule.cs"
                            bool csharp2cuda_temp_467;
#line 919 "VectorModule.cs"
                            if (!(csharp2cuda_temp_466))
                            {
#line 919 "VectorModule.cs"
                                csharp2cuda_temp_467 = (boolean_b)[index];
                            }
                            else
                            {
#line 919 "VectorModule.cs"
                                csharp2cuda_temp_467 = true;
                            }
#line 919 "VectorModule.cs"
                            csharp2cuda_temp_465 = csharp2cuda_temp_467;
                        }
                        else
                        {
#line 920 "VectorModule.cs"
                            int csharp2cuda_temp_468 = (boolean_a)[index];
#line 920 "VectorModule.cs"
                            int csharp2cuda_temp_469 = (boolean_b)[index];
#line 919 "VectorModule.cs"
                            csharp2cuda_temp_465 = ((csharp2cuda_temp_468) != (csharp2cuda_temp_469));
                        }
#line 918 "VectorModule.cs"
                        csharp2cuda_temp_462 = csharp2cuda_temp_465;
                    }
                    (*(csharp2cuda_temp_461) = csharp2cuda_temp_462);
#line 917 "VectorModule.cs"
                    int* csharp2cuda_temp_456 = &(index);
#line 917 "VectorModule.cs"
                    int csharp2cuda_temp_457 = *(csharp2cuda_temp_456);
                    (*(csharp2cuda_temp_456) = csharp2cuda_i32_add(csharp2cuda_temp_457, blockDim.x));
                }
            }
#line 921 "VectorModule.cs"
            break;
#line 922 "VectorModule.cs"
        case 53:
#line 923 "VectorModule.cs"
#line 923 "VectorModule.cs"
            int csharp2cuda_temp_470 = (first)->count;
#line 923 "VectorModule.cs"
            bool csharp2cuda_temp_471 = mathblocks_set_vector_shape(output, csharp2cuda_temp_470);
            if ((!(csharp2cuda_temp_471)))
            {
#line 924 "VectorModule.cs"
                break;
            }
#line 925 "VectorModule.cs"
            __syncthreads();
#line 926 "VectorModule.cs"
            {
#line 926 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 926 "VectorModule.cs"
                    bool csharp2cuda_temp_474 = (output)->valid;
#line 926 "VectorModule.cs"
                    bool csharp2cuda_temp_475;
#line 926 "VectorModule.cs"
                    if (csharp2cuda_temp_474)
                    {
#line 926 "VectorModule.cs"
                        int csharp2cuda_temp_476 = (first)->count;
#line 926 "VectorModule.cs"
                        csharp2cuda_temp_475 = ((index) < (csharp2cuda_temp_476));
                    }
                    else
                    {
#line 926 "VectorModule.cs"
                        csharp2cuda_temp_475 = false;
                    }
                    if (!(csharp2cuda_temp_475))
                        break;
#line 927 "VectorModule.cs"
#line 927 "VectorModule.cs"
                    int* csharp2cuda_temp_477 = &((boolean_result)[index]);
#line 927 "VectorModule.cs"
                    bool csharp2cuda_temp_478 = (boolean_a)[index];
                    (*(csharp2cuda_temp_477) = (!(csharp2cuda_temp_478)));
#line 926 "VectorModule.cs"
                    int* csharp2cuda_temp_472 = &(index);
#line 926 "VectorModule.cs"
                    int csharp2cuda_temp_473 = *(csharp2cuda_temp_472);
                    (*(csharp2cuda_temp_472) = csharp2cuda_i32_add(csharp2cuda_temp_473, blockDim.x));
                }
            }
#line 928 "VectorModule.cs"
            break;
#line 929 "VectorModule.cs"
        case 56:
#line 930 "VectorModule.cs"
            if (((thread) == (0)))
#line 931 "VectorModule.cs"
            {
#line 932 "VectorModule.cs"
                int count = 0;
#line 934 "VectorModule.cs"
                {
#line 934 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 934 "VectorModule.cs"
                        int csharp2cuda_temp_480 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_480))))
                            break;
#line 935 "VectorModule.cs"
                        {
#line 936 "VectorModule.cs"
#line 936 "VectorModule.cs"
                            bool csharp2cuda_temp_481 = (boolean_a)[index];
                            if ((!(csharp2cuda_temp_481)))
                            {
#line 937 "VectorModule.cs"
                                goto csharp2cuda_for_continue_30;
                            }
#line 938 "VectorModule.cs"
                            if (mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(count)), ((long long)(1)))))
                            {
#line 939 "VectorModule.cs"
#line 939 "VectorModule.cs"
                                double* csharp2cuda_temp_482 = &((result)[count]);
                                (*(csharp2cuda_temp_482) = ((double)(index)));
                            }
#line 940 "VectorModule.cs"
#line 940 "VectorModule.cs"
                            int* csharp2cuda_temp_483 = &(count);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_483));
                        }
                        csharp2cuda_for_continue_30:
#line 934 "VectorModule.cs"
                        int* csharp2cuda_temp_479 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_479));
                    }
                }
#line 942 "VectorModule.cs"
#line 942 "VectorModule.cs"
                bool csharp2cuda_temp_484 = mathblocks_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_484)))
                {
#line 943 "VectorModule.cs"
                    break;
                }
            }
#line 945 "VectorModule.cs"
            break;
#line 946 "VectorModule.cs"
        default:
#line 947 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 947 "VectorModule.cs"
#line 947 "VectorModule.cs"
                int* csharp2cuda_temp_485 = &((output)->valid);
                (*(csharp2cuda_temp_485) = 0);
            }
#line 948 "VectorModule.cs"
            break;
    }
}

#line 320 "VectorModule.cs"
__device__ bool mathblocks_vector_geometric_mean_value(
    const double* values,
    int count,
    double* logarithms,
    double* value)
#line 326 "VectorModule.cs"
{
#line 327 "VectorModule.cs"
    if (((count) <= (0)))
    {
#line 328 "VectorModule.cs"
        return false;
    }
#line 329 "VectorModule.cs"
    bool finite = true;
#line 330 "VectorModule.cs"
    {
#line 330 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 331 "VectorModule.cs"
            {
#line 332 "VectorModule.cs"
#line 332 "VectorModule.cs"
                double* csharp2cuda_temp_1 = &((logarithms)[index]);
#line 332 "VectorModule.cs"
                double csharp2cuda_temp_2 = (values)[index];
                (*(csharp2cuda_temp_1) = mathblocks_natural_logarithm(csharp2cuda_temp_2));
#line 333 "VectorModule.cs"
#line 333 "VectorModule.cs"
                double csharp2cuda_temp_3 = (logarithms)[index];
                if ((!(isfinite(csharp2cuda_temp_3))))
                {
#line 334 "VectorModule.cs"
#line 334 "VectorModule.cs"
                    bool* csharp2cuda_temp_4 = &(finite);
                    (*(csharp2cuda_temp_4) = false);
                }
            }
#line 330 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 336 "VectorModule.cs"
    if ((!(finite)))
    {
#line 337 "VectorModule.cs"
        return false;
    }
#line 338 "VectorModule.cs"
#line 338 "VectorModule.cs"
    double* csharp2cuda_temp_5 = value;
#line 338 "VectorModule.cs"
    double csharp2cuda_temp_6 = mathblocks_compensated_sum(logarithms, count);
#line 338 "VectorModule.cs"
    double csharp2cuda_temp_7 = __ddiv_rn(csharp2cuda_temp_6, ((double)(count)));
    (*(csharp2cuda_temp_5) = mathblocks_exponential(csharp2cuda_temp_7));
#line 339 "VectorModule.cs"
#line 339 "VectorModule.cs"
    double csharp2cuda_temp_8 = *(value);
    return isfinite(csharp2cuda_temp_8);
}

#line 360 "VectorModule.cs"
__device__ double mathblocks_vector_rank_at(
    const double* values,
    int count,
    int position)
#line 365 "VectorModule.cs"
{
#line 366 "VectorModule.cs"
    int less = 0;
#line 367 "VectorModule.cs"
    int equal = 0;
#line 368 "VectorModule.cs"
    {
#line 368 "VectorModule.cs"
        int other = 0;
        while (true)
        {
            if (!(((other) < (count))))
                break;
#line 369 "VectorModule.cs"
            {
#line 370 "VectorModule.cs"
#line 370 "VectorModule.cs"
                double csharp2cuda_temp_1 = (values)[other];
#line 370 "VectorModule.cs"
                double csharp2cuda_temp_2 = (values)[position];
                if (((csharp2cuda_temp_1) < (csharp2cuda_temp_2)))
                {
#line 370 "VectorModule.cs"
#line 370 "VectorModule.cs"
                    int* csharp2cuda_temp_3 = &(less);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                }
                else
                {
#line 371 "VectorModule.cs"
#line 371 "VectorModule.cs"
                    double csharp2cuda_temp_4 = (values)[other];
#line 371 "VectorModule.cs"
                    double csharp2cuda_temp_5 = (values)[position];
                    if (((csharp2cuda_temp_4) == (csharp2cuda_temp_5)))
                    {
#line 371 "VectorModule.cs"
#line 371 "VectorModule.cs"
                        int* csharp2cuda_temp_6 = &(equal);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                    }
                }
            }
#line 368 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(other);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 373 "VectorModule.cs"
#line 373 "VectorModule.cs"
    double csharp2cuda_temp_7 = __ddiv_rn(__dadd_rn(((double)(equal)), 1.0), 2.0);
    return __dadd_rn(((double)(less)), csharp2cuda_temp_7);
}

#line 376 "VectorModule.cs"
__device__ void mathblocks_vector_standardize_moments(
    const double* values,
    int count,
    double* mean,
    double* deviation)
#line 382 "VectorModule.cs"
{
#line 383 "VectorModule.cs"
    double csharp2cuda_temp_0 = mathblocks_compensated_sum(values, count);
#line 383 "VectorModule.cs"
    double average = __ddiv_rn(csharp2cuda_temp_0, ((double)(count)));
#line 384 "VectorModule.cs"
    double variance = 0.0;
#line 385 "VectorModule.cs"
    {
#line 385 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 386 "VectorModule.cs"
            {
#line 387 "VectorModule.cs"
                double csharp2cuda_temp_2 = (values)[index];
#line 387 "VectorModule.cs"
                double difference = __dsub_rn(csharp2cuda_temp_2, average);
#line 388 "VectorModule.cs"
#line 388 "VectorModule.cs"
                double* csharp2cuda_temp_3 = &(variance);
#line 388 "VectorModule.cs"
                double csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
                (*(csharp2cuda_temp_3) = __dadd_rn(csharp2cuda_temp_4, __dmul_rn(difference, difference)));
            }
#line 385 "VectorModule.cs"
            int* csharp2cuda_temp_1 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 390 "VectorModule.cs"
#line 390 "VectorModule.cs"
    double* csharp2cuda_temp_5 = &(variance);
#line 390 "VectorModule.cs"
    double csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
    (*(csharp2cuda_temp_5) = __ddiv_rn(csharp2cuda_temp_6, ((double)(count))));
#line 391 "VectorModule.cs"
#line 391 "VectorModule.cs"
    double* csharp2cuda_temp_7 = mean;
    (*(csharp2cuda_temp_7) = average);
#line 393 "VectorModule.cs"
#line 393 "VectorModule.cs"
    double* csharp2cuda_temp_8 = deviation;
#line 393 "VectorModule.cs"
    double csharp2cuda_temp_9;
#line 393 "VectorModule.cs"
    if (isfinite(variance))
    {
#line 393 "VectorModule.cs"
        csharp2cuda_temp_9 = mathblocks_square_root(variance);
    }
    else
    {
#line 393 "VectorModule.cs"
        csharp2cuda_temp_9 = mathblocks_quiet_nan();
    }
    (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
}