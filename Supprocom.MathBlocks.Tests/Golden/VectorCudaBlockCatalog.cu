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

#line 1014 "VectorModule.cs"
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

#line 1014 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 1020 "VectorModule.cs"
{
#line 1021 "VectorModule.cs"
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
#line 519 "VectorModule.cs"
            {
#line 520 "VectorModule.cs"
#line 520 "VectorModule.cs"
                int csharp2cuda_temp_88 = (first)->count;
#line 520 "VectorModule.cs"
                float* csharp2cuda_temp_89 = &((result)[csharp2cuda_temp_88]);
#line 520 "VectorModule.cs"
                float csharp2cuda_temp_90 = (second)->scalar_value;
                (*(csharp2cuda_temp_89) = csharp2cuda_temp_90);
#line 521 "VectorModule.cs"
#line 521 "VectorModule.cs"
                float csharp2cuda_temp_91 = (second)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_91))))
                {
#line 521 "VectorModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 523 "VectorModule.cs"
            break;
#line 524 "VectorModule.cs"
        case 4:
        case 5:
#line 526 "VectorModule.cs"
#line 526 "VectorModule.cs"
            bool csharp2cuda_temp_92;
#line 526 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 527 "VectorModule.cs"
                int csharp2cuda_temp_93 = (first)->count;
#line 527 "VectorModule.cs"
                float* csharp2cuda_temp_94 = &((output)->scalar_value);
#line 527 "VectorModule.cs"
                bool csharp2cuda_temp_95 = mathblocks_vector_arg_extreme_value(a, csharp2cuda_temp_93, ((opcode) == (4)), csharp2cuda_temp_94);
#line 526 "VectorModule.cs"
                csharp2cuda_temp_92 = (!(csharp2cuda_temp_95));
            }
            else
            {
#line 526 "VectorModule.cs"
                csharp2cuda_temp_92 = false;
            }
            if (csharp2cuda_temp_92)
            {
#line 528 "VectorModule.cs"
#line 528 "VectorModule.cs"
                int* csharp2cuda_temp_96 = &((output)->valid);
                (*(csharp2cuda_temp_96) = 0);
            }
#line 529 "VectorModule.cs"
            break;
#line 530 "VectorModule.cs"
        case 6:
#line 531 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 531 "VectorModule.cs"
#line 531 "VectorModule.cs"
                int csharp2cuda_temp_97 = (first)->count;
#line 531 "VectorModule.cs"
                int csharp2cuda_temp_98 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_97, csharp2cuda_temp_98));
            }
#line 532 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 533 "VectorModule.cs"
            {
#line 533 "VectorModule.cs"
                bool csharp2cuda_temp_99 = (output)->valid;
#line 533 "VectorModule.cs"
                int csharp2cuda_temp_100;
#line 533 "VectorModule.cs"
                if (csharp2cuda_temp_99)
                {
#line 533 "VectorModule.cs"
                    csharp2cuda_temp_100 = row;
                }
                else
                {
#line 533 "VectorModule.cs"
                    csharp2cuda_temp_100 = 2147483647;
                }
#line 533 "VectorModule.cs"
                int index = csharp2cuda_temp_100;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 534 "VectorModule.cs"
                    {
#line 535 "VectorModule.cs"
#line 535 "VectorModule.cs"
                        float* csharp2cuda_temp_103 = &((result)[index]);
#line 535 "VectorModule.cs"
                        float csharp2cuda_temp_104 = (a)[index];
                        (*(csharp2cuda_temp_103) = csharp2cuda_temp_104);
#line 536 "VectorModule.cs"
#line 536 "VectorModule.cs"
                        float csharp2cuda_temp_105 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_105))))
                        {
#line 536 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 533 "VectorModule.cs"
                    int* csharp2cuda_temp_101 = &(index);
#line 533 "VectorModule.cs"
                    int csharp2cuda_temp_102 = *(csharp2cuda_temp_101);
                    (*(csharp2cuda_temp_101) = csharp2cuda_i32_add(csharp2cuda_temp_102, threads));
                }
            }
#line 538 "VectorModule.cs"
            {
#line 538 "VectorModule.cs"
                bool csharp2cuda_temp_106 = (output)->valid;
#line 538 "VectorModule.cs"
                int csharp2cuda_temp_107;
#line 538 "VectorModule.cs"
                if (csharp2cuda_temp_106)
                {
#line 538 "VectorModule.cs"
                    csharp2cuda_temp_107 = row;
                }
                else
                {
#line 538 "VectorModule.cs"
                    csharp2cuda_temp_107 = 2147483647;
                }
#line 538 "VectorModule.cs"
                int index = csharp2cuda_temp_107;
                while (true)
                {
                    if (!(((index) < (second_count))))
                        break;
#line 539 "VectorModule.cs"
                    {
#line 540 "VectorModule.cs"
#line 540 "VectorModule.cs"
                        float* csharp2cuda_temp_110 = &((result)[csharp2cuda_i32_add(first_count, index)]);
#line 540 "VectorModule.cs"
                        float csharp2cuda_temp_111 = (b)[index];
                        (*(csharp2cuda_temp_110) = csharp2cuda_temp_111);
#line 541 "VectorModule.cs"
#line 541 "VectorModule.cs"
                        float csharp2cuda_temp_112 = (b)[index];
                        if ((!(isfinite(csharp2cuda_temp_112))))
                        {
#line 541 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 538 "VectorModule.cs"
                    int* csharp2cuda_temp_108 = &(index);
#line 538 "VectorModule.cs"
                    int csharp2cuda_temp_109 = *(csharp2cuda_temp_108);
                    (*(csharp2cuda_temp_108) = csharp2cuda_i32_add(csharp2cuda_temp_109, threads));
                }
            }
#line 543 "VectorModule.cs"
            break;
#line 544 "VectorModule.cs"
        case 7:
#line 545 "VectorModule.cs"
            if (((thread) == (0)))
#line 546 "VectorModule.cs"
            {
#line 547 "VectorModule.cs"
#line 547 "VectorModule.cs"
                int csharp2cuda_temp_113 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_113);
#line 548 "VectorModule.cs"
                float product = 1.0f;
#line 549 "VectorModule.cs"
                {
#line 549 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 549 "VectorModule.cs"
                        bool csharp2cuda_temp_115 = (output)->valid;
#line 549 "VectorModule.cs"
                        bool csharp2cuda_temp_116;
#line 549 "VectorModule.cs"
                        if (csharp2cuda_temp_115)
                        {
#line 549 "VectorModule.cs"
                            int csharp2cuda_temp_117 = (first)->count;
#line 549 "VectorModule.cs"
                            csharp2cuda_temp_116 = ((index) < (csharp2cuda_temp_117));
                        }
                        else
                        {
#line 549 "VectorModule.cs"
                            csharp2cuda_temp_116 = false;
                        }
                        if (!(csharp2cuda_temp_116))
                            break;
#line 550 "VectorModule.cs"
                        {
#line 551 "VectorModule.cs"
#line 551 "VectorModule.cs"
                            float* csharp2cuda_temp_118 = &(product);
#line 551 "VectorModule.cs"
                            float csharp2cuda_temp_119 = *(csharp2cuda_temp_118);
#line 551 "VectorModule.cs"
                            float csharp2cuda_temp_120 = (a)[index];
                            (*(csharp2cuda_temp_118) = __fmul_rn(csharp2cuda_temp_119, csharp2cuda_temp_120));
#line 552 "VectorModule.cs"
#line 552 "VectorModule.cs"
                            float* csharp2cuda_temp_121 = &((result)[index]);
                            (*(csharp2cuda_temp_121) = product);
#line 553 "VectorModule.cs"
                            if ((!(isfinite(product))))
                            {
#line 553 "VectorModule.cs"
#line 553 "VectorModule.cs"
                                int* csharp2cuda_temp_122 = &((output)->valid);
                                (*(csharp2cuda_temp_122) = 0);
                            }
                        }
#line 549 "VectorModule.cs"
                        int* csharp2cuda_temp_114 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_114));
                    }
                }
            }
#line 556 "VectorModule.cs"
            break;
#line 557 "VectorModule.cs"
        case 8:
#line 558 "VectorModule.cs"
            if (((thread) == (0)))
#line 559 "VectorModule.cs"
            {
#line 560 "VectorModule.cs"
#line 560 "VectorModule.cs"
                int csharp2cuda_temp_123 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_123);
#line 561 "VectorModule.cs"
                float sum = 0.0f;
#line 562 "VectorModule.cs"
                {
#line 562 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 562 "VectorModule.cs"
                        bool csharp2cuda_temp_125 = (output)->valid;
#line 562 "VectorModule.cs"
                        bool csharp2cuda_temp_126;
#line 562 "VectorModule.cs"
                        if (csharp2cuda_temp_125)
                        {
#line 562 "VectorModule.cs"
                            int csharp2cuda_temp_127 = (first)->count;
#line 562 "VectorModule.cs"
                            csharp2cuda_temp_126 = ((index) < (csharp2cuda_temp_127));
                        }
                        else
                        {
#line 562 "VectorModule.cs"
                            csharp2cuda_temp_126 = false;
                        }
                        if (!(csharp2cuda_temp_126))
                            break;
#line 563 "VectorModule.cs"
                        {
#line 564 "VectorModule.cs"
#line 564 "VectorModule.cs"
                            float* csharp2cuda_temp_128 = &(sum);
#line 564 "VectorModule.cs"
                            float csharp2cuda_temp_129 = *(csharp2cuda_temp_128);
#line 564 "VectorModule.cs"
                            float csharp2cuda_temp_130 = (a)[index];
                            (*(csharp2cuda_temp_128) = __fadd_rn(csharp2cuda_temp_129, csharp2cuda_temp_130));
#line 565 "VectorModule.cs"
#line 565 "VectorModule.cs"
                            float* csharp2cuda_temp_131 = &((result)[index]);
                            (*(csharp2cuda_temp_131) = sum);
#line 566 "VectorModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 566 "VectorModule.cs"
#line 566 "VectorModule.cs"
                                int* csharp2cuda_temp_132 = &((output)->valid);
                                (*(csharp2cuda_temp_132) = 0);
                            }
                        }
#line 562 "VectorModule.cs"
                        int* csharp2cuda_temp_124 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_124));
                    }
                }
            }
#line 569 "VectorModule.cs"
            break;
#line 570 "VectorModule.cs"
        case 10:
#line 571 "VectorModule.cs"
            if (((thread) == (0)))
#line 572 "VectorModule.cs"
            {
#line 573 "VectorModule.cs"
#line 573 "VectorModule.cs"
                int csharp2cuda_temp_133 = (first)->count;
#line 573 "VectorModule.cs"
                int csharp2cuda_temp_134 = (second)->count;
                if (((csharp2cuda_temp_133) != (csharp2cuda_temp_134)))
                {
#line 573 "VectorModule.cs"
#line 573 "VectorModule.cs"
                    int* csharp2cuda_temp_135 = &((output)->valid);
                    (*(csharp2cuda_temp_135) = 0);
                }
                else
#line 575 "VectorModule.cs"
                {
#line 576 "VectorModule.cs"
#line 576 "VectorModule.cs"
                    float* csharp2cuda_temp_136 = &((output)->scalar_value);
#line 576 "VectorModule.cs"
                    int csharp2cuda_temp_137 = (first)->count;
#line 576 "VectorModule.cs"
                    float csharp2cuda_temp_138 = mathblocks_compensated_product_sum(a, b, csharp2cuda_temp_137);
                    (*(csharp2cuda_temp_136) = csharp2cuda_temp_138);
#line 577 "VectorModule.cs"
#line 577 "VectorModule.cs"
                    float csharp2cuda_temp_139 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_139))))
                    {
#line 577 "VectorModule.cs"
#line 577 "VectorModule.cs"
                        int* csharp2cuda_temp_140 = &((output)->valid);
                        (*(csharp2cuda_temp_140) = 0);
                    }
                }
            }
#line 580 "VectorModule.cs"
            break;
#line 581 "VectorModule.cs"
        case 11:
        case 15:
        case 20:
#line 584 "VectorModule.cs"
            if (((thread) == (0)))
#line 585 "VectorModule.cs"
            {
#line 586 "VectorModule.cs"
#line 586 "VectorModule.cs"
                int csharp2cuda_temp_141 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_141);
#line 587 "VectorModule.cs"
#line 587 "VectorModule.cs"
                int csharp2cuda_temp_142 = (first)->count;
#line 587 "VectorModule.cs"
                int csharp2cuda_temp_143 = (second)->count;
                if (((csharp2cuda_temp_142) != (csharp2cuda_temp_143)))
                {
#line 587 "VectorModule.cs"
#line 587 "VectorModule.cs"
                    int* csharp2cuda_temp_144 = &((output)->valid);
                    (*(csharp2cuda_temp_144) = 0);
                }
            }
#line 589 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 590 "VectorModule.cs"
            {
#line 590 "VectorModule.cs"
                bool csharp2cuda_temp_145 = (output)->valid;
#line 590 "VectorModule.cs"
                int csharp2cuda_temp_146;
#line 590 "VectorModule.cs"
                if (csharp2cuda_temp_145)
                {
#line 590 "VectorModule.cs"
                    csharp2cuda_temp_146 = row;
                }
                else
                {
#line 590 "VectorModule.cs"
                    csharp2cuda_temp_146 = 2147483647;
                }
#line 590 "VectorModule.cs"
                int index = csharp2cuda_temp_146;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 591 "VectorModule.cs"
                    {
#line 593 "VectorModule.cs"
#line 593 "VectorModule.cs"
                        float csharp2cuda_temp_149 = (a)[index];
#line 593 "VectorModule.cs"
                        bool csharp2cuda_temp_150;
#line 593 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_149)))))
                        {
#line 593 "VectorModule.cs"
                            float csharp2cuda_temp_151 = (b)[index];
#line 593 "VectorModule.cs"
                            csharp2cuda_temp_150 = (!(isfinite(csharp2cuda_temp_151)));
                        }
                        else
                        {
#line 593 "VectorModule.cs"
                            csharp2cuda_temp_150 = true;
                        }
                        if (csharp2cuda_temp_150)
                        {
#line 593 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 594 "VectorModule.cs"
#line 594 "VectorModule.cs"
                        int* csharp2cuda_temp_152 = &((boolean_result)[index]);
#line 594 "VectorModule.cs"
                        bool csharp2cuda_temp_153;
#line 594 "VectorModule.cs"
                        if (((opcode) == (11)))
                        {
#line 594 "VectorModule.cs"
                            float csharp2cuda_temp_154 = (a)[index];
#line 594 "VectorModule.cs"
                            float csharp2cuda_temp_155 = (b)[index];
#line 594 "VectorModule.cs"
                            csharp2cuda_temp_153 = ((csharp2cuda_temp_154) == (csharp2cuda_temp_155));
                        }
                        else
                        {
#line 595 "VectorModule.cs"
                            bool csharp2cuda_temp_156;
#line 595 "VectorModule.cs"
                            if (((opcode) == (15)))
                            {
#line 595 "VectorModule.cs"
                                float csharp2cuda_temp_157 = (a)[index];
#line 595 "VectorModule.cs"
                                float csharp2cuda_temp_158 = (b)[index];
#line 595 "VectorModule.cs"
                                csharp2cuda_temp_156 = ((csharp2cuda_temp_157) > (csharp2cuda_temp_158));
                            }
                            else
                            {
#line 596 "VectorModule.cs"
                                float csharp2cuda_temp_159 = (a)[index];
#line 596 "VectorModule.cs"
                                float csharp2cuda_temp_160 = (b)[index];
#line 595 "VectorModule.cs"
                                csharp2cuda_temp_156 = ((csharp2cuda_temp_159) < (csharp2cuda_temp_160));
                            }
#line 594 "VectorModule.cs"
                            csharp2cuda_temp_153 = csharp2cuda_temp_156;
                        }
                        (*(csharp2cuda_temp_152) = csharp2cuda_temp_153);
                    }
#line 590 "VectorModule.cs"
                    int* csharp2cuda_temp_147 = &(index);
#line 590 "VectorModule.cs"
                    int csharp2cuda_temp_148 = *(csharp2cuda_temp_147);
                    (*(csharp2cuda_temp_147) = csharp2cuda_i32_add(csharp2cuda_temp_148, threads));
                }
            }
#line 598 "VectorModule.cs"
            break;
#line 599 "VectorModule.cs"
        case 12:
        case 27:
        case 44:
#line 602 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 602 "VectorModule.cs"
#line 602 "VectorModule.cs"
                int csharp2cuda_temp_161 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_161);
            }
#line 603 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 604 "VectorModule.cs"
            {
#line 604 "VectorModule.cs"
                bool csharp2cuda_temp_162 = (output)->valid;
#line 604 "VectorModule.cs"
                int csharp2cuda_temp_163;
#line 604 "VectorModule.cs"
                if (csharp2cuda_temp_162)
                {
#line 604 "VectorModule.cs"
                    csharp2cuda_temp_163 = row;
                }
                else
                {
#line 604 "VectorModule.cs"
                    csharp2cuda_temp_163 = 2147483647;
                }
#line 604 "VectorModule.cs"
                int index = csharp2cuda_temp_163;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 605 "VectorModule.cs"
                    {
#line 606 "VectorModule.cs"
                        float csharp2cuda_temp_166;
#line 606 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 606 "VectorModule.cs"
                            float csharp2cuda_temp_167 = (a)[index];
#line 606 "VectorModule.cs"
                            csharp2cuda_temp_166 = mathblocks_exponential(csharp2cuda_temp_167);
                        }
                        else
                        {
#line 607 "VectorModule.cs"
                            float csharp2cuda_temp_168;
#line 607 "VectorModule.cs"
                            if (((opcode) == (27)))
                            {
#line 607 "VectorModule.cs"
                                float csharp2cuda_temp_169 = (a)[index];
#line 607 "VectorModule.cs"
                                csharp2cuda_temp_168 = mathblocks_natural_logarithm(csharp2cuda_temp_169);
                            }
                            else
                            {
#line 608 "VectorModule.cs"
                                float csharp2cuda_temp_170 = (a)[index];
#line 607 "VectorModule.cs"
                                csharp2cuda_temp_168 = mathblocks_square_root(csharp2cuda_temp_170);
                            }
#line 606 "VectorModule.cs"
                            csharp2cuda_temp_166 = csharp2cuda_temp_168;
                        }
#line 606 "VectorModule.cs"
                        float value = csharp2cuda_temp_166;
#line 609 "VectorModule.cs"
#line 609 "VectorModule.cs"
                        float* csharp2cuda_temp_171 = &((result)[index]);
                        (*(csharp2cuda_temp_171) = value);
#line 610 "VectorModule.cs"
#line 610 "VectorModule.cs"
                        float csharp2cuda_temp_172 = (a)[index];
#line 610 "VectorModule.cs"
                        bool csharp2cuda_temp_173;
#line 610 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_172)))))
                        {
#line 610 "VectorModule.cs"
                            csharp2cuda_temp_173 = (!(isfinite(value)));
                        }
                        else
                        {
#line 610 "VectorModule.cs"
                            csharp2cuda_temp_173 = true;
                        }
                        if (csharp2cuda_temp_173)
                        {
#line 610 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 604 "VectorModule.cs"
                    int* csharp2cuda_temp_164 = &(index);
#line 604 "VectorModule.cs"
                    int csharp2cuda_temp_165 = *(csharp2cuda_temp_164);
                    (*(csharp2cuda_temp_164) = csharp2cuda_i32_add(csharp2cuda_temp_165, threads));
                }
            }
#line 612 "VectorModule.cs"
            break;
#line 613 "VectorModule.cs"
        case 13:
#line 614 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 614 "VectorModule.cs"
#line 614 "VectorModule.cs"
                int csharp2cuda_temp_174 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_174);
            }
#line 615 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 616 "VectorModule.cs"
            {
#line 616 "VectorModule.cs"
                bool csharp2cuda_temp_175 = (output)->valid;
#line 616 "VectorModule.cs"
                int csharp2cuda_temp_176;
#line 616 "VectorModule.cs"
                if (csharp2cuda_temp_175)
                {
#line 616 "VectorModule.cs"
                    csharp2cuda_temp_176 = row;
                }
                else
                {
#line 616 "VectorModule.cs"
                    csharp2cuda_temp_176 = 2147483647;
                }
#line 616 "VectorModule.cs"
                int index = csharp2cuda_temp_176;
                while (true)
                {
                    if (!(((index) < (second_count))))
                        break;
#line 617 "VectorModule.cs"
                    {
#line 618 "VectorModule.cs"
                        int source_index = 0;
#line 619 "VectorModule.cs"
#line 619 "VectorModule.cs"
                        float csharp2cuda_temp_179 = (b)[index];
#line 619 "VectorModule.cs"
                        int* csharp2cuda_temp_180 = &(source_index);
#line 619 "VectorModule.cs"
                        bool csharp2cuda_temp_181 = mathblocks_nonnegative_integer(csharp2cuda_temp_179, csharp2cuda_temp_180);
#line 619 "VectorModule.cs"
                        bool csharp2cuda_temp_182;
#line 619 "VectorModule.cs"
                        if (!((!(csharp2cuda_temp_181))))
                        {
#line 619 "VectorModule.cs"
                            csharp2cuda_temp_182 = ((source_index) >= (first_count));
                        }
                        else
                        {
#line 619 "VectorModule.cs"
                            csharp2cuda_temp_182 = true;
                        }
                        if (csharp2cuda_temp_182)
                        {
#line 620 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                        else
#line 622 "VectorModule.cs"
                        {
#line 623 "VectorModule.cs"
#line 623 "VectorModule.cs"
                            float* csharp2cuda_temp_183 = &((result)[index]);
#line 623 "VectorModule.cs"
                            float csharp2cuda_temp_184 = (a)[source_index];
                            (*(csharp2cuda_temp_183) = csharp2cuda_temp_184);
#line 624 "VectorModule.cs"
#line 624 "VectorModule.cs"
                            float csharp2cuda_temp_185 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_185))))
                            {
#line 624 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
                    }
#line 616 "VectorModule.cs"
                    int* csharp2cuda_temp_177 = &(index);
#line 616 "VectorModule.cs"
                    int csharp2cuda_temp_178 = *(csharp2cuda_temp_177);
                    (*(csharp2cuda_temp_177) = csharp2cuda_i32_add(csharp2cuda_temp_178, threads));
                }
            }
#line 628 "VectorModule.cs"
            {
#line 628 "VectorModule.cs"
                bool csharp2cuda_temp_186 = (output)->valid;
#line 628 "VectorModule.cs"
                int csharp2cuda_temp_187;
#line 628 "VectorModule.cs"
                if (csharp2cuda_temp_186)
                {
#line 628 "VectorModule.cs"
                    csharp2cuda_temp_187 = row;
                }
                else
                {
#line 628 "VectorModule.cs"
                    csharp2cuda_temp_187 = 2147483647;
                }
#line 628 "VectorModule.cs"
                int index = csharp2cuda_temp_187;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 629 "VectorModule.cs"
#line 629 "VectorModule.cs"
                    float csharp2cuda_temp_190 = (a)[index];
                    if ((!(isfinite(csharp2cuda_temp_190))))
                    {
#line 629 "VectorModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
#line 628 "VectorModule.cs"
                    int* csharp2cuda_temp_188 = &(index);
#line 628 "VectorModule.cs"
                    int csharp2cuda_temp_189 = *(csharp2cuda_temp_188);
                    (*(csharp2cuda_temp_188) = csharp2cuda_i32_add(csharp2cuda_temp_189, threads));
                }
            }
#line 630 "VectorModule.cs"
            break;
#line 631 "VectorModule.cs"
        case 14:
#line 632 "VectorModule.cs"
#line 632 "VectorModule.cs"
            bool csharp2cuda_temp_191;
#line 632 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 633 "VectorModule.cs"
                unsigned long long csharp2cuda_temp_192 = (output)->scratch_pointer;
#line 633 "VectorModule.cs"
                bool csharp2cuda_temp_193;
#line 633 "VectorModule.cs"
                if (!(((csharp2cuda_temp_192) == (((unsigned long long)(0))))))
                {
#line 634 "VectorModule.cs"
                    int csharp2cuda_temp_194 = (first)->count;
#line 634 "VectorModule.cs"
                    float* csharp2cuda_temp_195 = &((output)->scalar_value);
#line 634 "VectorModule.cs"
                    bool csharp2cuda_temp_196 = mathblocks_vector_geometric_mean_value(a, csharp2cuda_temp_194, result, csharp2cuda_temp_195);
#line 633 "VectorModule.cs"
                    csharp2cuda_temp_193 = (!(csharp2cuda_temp_196));
                }
                else
                {
#line 633 "VectorModule.cs"
                    csharp2cuda_temp_193 = true;
                }
#line 632 "VectorModule.cs"
                csharp2cuda_temp_191 = csharp2cuda_temp_193;
            }
            else
            {
#line 632 "VectorModule.cs"
                csharp2cuda_temp_191 = false;
            }
            if (csharp2cuda_temp_191)
            {
#line 635 "VectorModule.cs"
#line 635 "VectorModule.cs"
                int* csharp2cuda_temp_197 = &((output)->valid);
                (*(csharp2cuda_temp_197) = 0);
            }
#line 636 "VectorModule.cs"
            break;
#line 637 "VectorModule.cs"
        case 16:
#line 638 "VectorModule.cs"
            if (((thread) == (0)))
#line 639 "VectorModule.cs"
            {
#line 640 "VectorModule.cs"
                int index = 0;
#line 641 "VectorModule.cs"
#line 641 "VectorModule.cs"
                float csharp2cuda_temp_198 = (second)->scalar_value;
#line 641 "VectorModule.cs"
                int* csharp2cuda_temp_199 = &(index);
#line 641 "VectorModule.cs"
                bool csharp2cuda_temp_200 = mathblocks_nonnegative_integer(csharp2cuda_temp_198, csharp2cuda_temp_199);
#line 641 "VectorModule.cs"
                bool csharp2cuda_temp_201;
#line 641 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_200))))
                {
#line 641 "VectorModule.cs"
                    int csharp2cuda_temp_202 = (first)->count;
#line 641 "VectorModule.cs"
                    csharp2cuda_temp_201 = ((index) >= (csharp2cuda_temp_202));
                }
                else
                {
#line 641 "VectorModule.cs"
                    csharp2cuda_temp_201 = true;
                }
                if (csharp2cuda_temp_201)
                {
#line 642 "VectorModule.cs"
#line 642 "VectorModule.cs"
                    int* csharp2cuda_temp_203 = &((output)->valid);
                    (*(csharp2cuda_temp_203) = 0);
                }
                else
                {
#line 644 "VectorModule.cs"
#line 644 "VectorModule.cs"
                    float* csharp2cuda_temp_204 = &((output)->scalar_value);
#line 644 "VectorModule.cs"
                    float csharp2cuda_temp_205 = (a)[index];
                    (*(csharp2cuda_temp_204) = csharp2cuda_temp_205);
                }
            }
#line 646 "VectorModule.cs"
            break;
#line 647 "VectorModule.cs"
        case 17:
        case 18:
#line 649 "VectorModule.cs"
            if (((thread) == (0)))
#line 650 "VectorModule.cs"
            {
#line 651 "VectorModule.cs"
                float csharp2cuda_temp_206;
#line 651 "VectorModule.cs"
                if (((opcode) == (17)))
                {
#line 652 "VectorModule.cs"
                    int csharp2cuda_temp_207 = (first)->count;
#line 651 "VectorModule.cs"
                    csharp2cuda_temp_206 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_207);
                }
                else
                {
#line 653 "VectorModule.cs"
                    int csharp2cuda_temp_208 = (first)->count;
#line 653 "VectorModule.cs"
                    float csharp2cuda_temp_209 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_208);
#line 651 "VectorModule.cs"
                    csharp2cuda_temp_206 = mathblocks_square_root(csharp2cuda_temp_209);
                }
#line 651 "VectorModule.cs"
                float norm = csharp2cuda_temp_206;
#line 654 "VectorModule.cs"
#line 654 "VectorModule.cs"
                float* csharp2cuda_temp_210 = &((output)->scalar_value);
                (*(csharp2cuda_temp_210) = norm);
#line 655 "VectorModule.cs"
                if ((!(isfinite(norm))))
                {
#line 655 "VectorModule.cs"
#line 655 "VectorModule.cs"
                    int* csharp2cuda_temp_211 = &((output)->valid);
                    (*(csharp2cuda_temp_211) = 0);
                }
            }
#line 657 "VectorModule.cs"
            break;
#line 658 "VectorModule.cs"
        case 19:
#line 659 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 659 "VectorModule.cs"
#line 659 "VectorModule.cs"
                float* csharp2cuda_temp_212 = &((output)->scalar_value);
#line 659 "VectorModule.cs"
                int csharp2cuda_temp_213 = (first)->count;
                (*(csharp2cuda_temp_212) = ((float)(csharp2cuda_temp_213)));
            }
#line 660 "VectorModule.cs"
            break;
#line 661 "VectorModule.cs"
        case 21:
#line 662 "VectorModule.cs"
            if (((thread) == (0)))
#line 663 "VectorModule.cs"
            {
#line 664 "VectorModule.cs"
                int count = 0;
#line 665 "VectorModule.cs"
#line 665 "VectorModule.cs"
                float csharp2cuda_temp_214 = (third)->scalar_value;
#line 665 "VectorModule.cs"
                int* csharp2cuda_temp_215 = &(count);
#line 665 "VectorModule.cs"
                bool csharp2cuda_temp_216 = mathblocks_nonnegative_integer(csharp2cuda_temp_214, csharp2cuda_temp_215);
#line 665 "VectorModule.cs"
                bool csharp2cuda_temp_217;
#line 665 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_216))))
                {
#line 665 "VectorModule.cs"
                    csharp2cuda_temp_217 = ((count) <= (0));
                }
                else
                {
#line 665 "VectorModule.cs"
                    csharp2cuda_temp_217 = true;
                }
#line 665 "VectorModule.cs"
                bool csharp2cuda_temp_218;
#line 665 "VectorModule.cs"
                if (!(csharp2cuda_temp_217))
                {
#line 665 "VectorModule.cs"
                    csharp2cuda_temp_218 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 665 "VectorModule.cs"
                    csharp2cuda_temp_218 = true;
                }
                if (csharp2cuda_temp_218)
                {
#line 666 "VectorModule.cs"
#line 666 "VectorModule.cs"
                    int* csharp2cuda_temp_219 = &((output)->valid);
                    (*(csharp2cuda_temp_219) = 0);
                }
                else
                {
#line 668 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 670 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 671 "VectorModule.cs"
            if ((output)->valid)
#line 672 "VectorModule.cs"
            {
#line 673 "VectorModule.cs"
                float start = (first)->scalar_value;
#line 674 "VectorModule.cs"
                float end = (second)->scalar_value;
#line 675 "VectorModule.cs"
                int csharp2cuda_temp_220 = (output)->count;
#line 675 "VectorModule.cs"
                float csharp2cuda_temp_221;
#line 675 "VectorModule.cs"
                if (((csharp2cuda_temp_220) == (1)))
                {
#line 675 "VectorModule.cs"
                    csharp2cuda_temp_221 = 0.0f;
                }
                else
                {
#line 675 "VectorModule.cs"
                    int csharp2cuda_temp_222 = (output)->count;
#line 675 "VectorModule.cs"
                    csharp2cuda_temp_221 = __fdiv_rn(__fsub_rn(end, start), ((float)(csharp2cuda_i32_sub(csharp2cuda_temp_222, 1))));
                }
#line 675 "VectorModule.cs"
                float step = csharp2cuda_temp_221;
#line 676 "VectorModule.cs"
                {
#line 676 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
#line 676 "VectorModule.cs"
                        int csharp2cuda_temp_225 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_225))))
                            break;
#line 677 "VectorModule.cs"
                        {
#line 679 "VectorModule.cs"
#line 679 "VectorModule.cs"
                            float* csharp2cuda_temp_226 = &((result)[index]);
#line 679 "VectorModule.cs"
                            int csharp2cuda_temp_227 = (output)->count;
#line 679 "VectorModule.cs"
                            float csharp2cuda_temp_228;
#line 679 "VectorModule.cs"
                            if (((csharp2cuda_temp_227) == (1)))
                            {
#line 679 "VectorModule.cs"
                                csharp2cuda_temp_228 = start;
                            }
                            else
                            {
#line 679 "VectorModule.cs"
                                int csharp2cuda_temp_229 = (output)->count;
#line 679 "VectorModule.cs"
                                float csharp2cuda_temp_230;
#line 679 "VectorModule.cs"
                                if (((index) == (csharp2cuda_i32_sub(csharp2cuda_temp_229, 1))))
                                {
#line 679 "VectorModule.cs"
                                    csharp2cuda_temp_230 = end;
                                }
                                else
                                {
#line 679 "VectorModule.cs"
                                    csharp2cuda_temp_230 = __fadd_rn(start, __fmul_rn(step, ((float)(index))));
                                }
#line 679 "VectorModule.cs"
                                csharp2cuda_temp_228 = csharp2cuda_temp_230;
                            }
                            (*(csharp2cuda_temp_226) = csharp2cuda_temp_228);
#line 680 "VectorModule.cs"
#line 680 "VectorModule.cs"
                            float csharp2cuda_temp_231 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_231))))
                            {
#line 680 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 676 "VectorModule.cs"
                        int* csharp2cuda_temp_223 = &(index);
#line 676 "VectorModule.cs"
                        int csharp2cuda_temp_224 = *(csharp2cuda_temp_223);
                        (*(csharp2cuda_temp_223) = csharp2cuda_i32_add(csharp2cuda_temp_224, threads));
                    }
                }
            }
#line 683 "VectorModule.cs"
            break;
#line 684 "VectorModule.cs"
        case 22:
        case 25:
#line 686 "VectorModule.cs"
            if (((thread) == (0)))
#line 687 "VectorModule.cs"
            {
#line 688 "VectorModule.cs"
#line 688 "VectorModule.cs"
                int csharp2cuda_temp_232 = (first)->count;
                if (((csharp2cuda_temp_232) <= (0)))
#line 689 "VectorModule.cs"
                {
#line 690 "VectorModule.cs"
#line 690 "VectorModule.cs"
                    int* csharp2cuda_temp_233 = &((output)->valid);
                    (*(csharp2cuda_temp_233) = 0);
#line 691 "VectorModule.cs"
                    break;
                }
#line 693 "VectorModule.cs"
                float selected = (a)[0];
#line 694 "VectorModule.cs"
                {
#line 694 "VectorModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 694 "VectorModule.cs"
                        int csharp2cuda_temp_235 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_235))))
                            break;
#line 695 "VectorModule.cs"
#line 695 "VectorModule.cs"
                        float* csharp2cuda_temp_236 = &(selected);
#line 695 "VectorModule.cs"
                        float csharp2cuda_temp_237;
#line 695 "VectorModule.cs"
                        if (((opcode) == (22)))
                        {
#line 696 "VectorModule.cs"
                            float csharp2cuda_temp_238 = (a)[index];
#line 695 "VectorModule.cs"
                            csharp2cuda_temp_237 = mathblocks_maximum(selected, csharp2cuda_temp_238);
                        }
                        else
                        {
#line 697 "VectorModule.cs"
                            float csharp2cuda_temp_239 = (a)[index];
#line 695 "VectorModule.cs"
                            csharp2cuda_temp_237 = mathblocks_minimum(selected, csharp2cuda_temp_239);
                        }
                        (*(csharp2cuda_temp_236) = csharp2cuda_temp_237);
#line 694 "VectorModule.cs"
                        int* csharp2cuda_temp_234 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_234));
                    }
                }
#line 698 "VectorModule.cs"
#line 698 "VectorModule.cs"
                float* csharp2cuda_temp_240 = &((output)->scalar_value);
                (*(csharp2cuda_temp_240) = selected);
            }
#line 700 "VectorModule.cs"
            break;
#line 701 "VectorModule.cs"
        case 23:
        case 48:
#line 703 "VectorModule.cs"
            if (((thread) == (0)))
#line 704 "VectorModule.cs"
            {
#line 705 "VectorModule.cs"
                int csharp2cuda_temp_241 = (first)->count;
#line 705 "VectorModule.cs"
                float sum = mathblocks_compensated_sum(a, csharp2cuda_temp_241);
#line 706 "VectorModule.cs"
#line 706 "VectorModule.cs"
                float* csharp2cuda_temp_242 = &((output)->scalar_value);
#line 706 "VectorModule.cs"
                float csharp2cuda_temp_243;
#line 706 "VectorModule.cs"
                if (((opcode) == (23)))
                {
#line 706 "VectorModule.cs"
                    int csharp2cuda_temp_244 = (first)->count;
#line 706 "VectorModule.cs"
                    csharp2cuda_temp_243 = __fdiv_rn(sum, ((float)(csharp2cuda_temp_244)));
                }
                else
                {
#line 706 "VectorModule.cs"
                    csharp2cuda_temp_243 = sum;
                }
                (*(csharp2cuda_temp_242) = csharp2cuda_temp_243);
#line 707 "VectorModule.cs"
#line 707 "VectorModule.cs"
                float csharp2cuda_temp_245 = (output)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_245))))
                {
#line 707 "VectorModule.cs"
#line 707 "VectorModule.cs"
                    int* csharp2cuda_temp_246 = &((output)->valid);
                    (*(csharp2cuda_temp_246) = 0);
                }
            }
#line 709 "VectorModule.cs"
            break;
#line 710 "VectorModule.cs"
        case 24:
        case 35:
#line 712 "VectorModule.cs"
            if (((thread) == (0)))
#line 713 "VectorModule.cs"
            {
#line 714 "VectorModule.cs"
                float csharp2cuda_temp_247;
#line 714 "VectorModule.cs"
                if (((opcode) == (24)))
                {
#line 714 "VectorModule.cs"
                    csharp2cuda_temp_247 = 0.5f;
                }
                else
                {
#line 714 "VectorModule.cs"
                    csharp2cuda_temp_247 = (second)->scalar_value;
                }
#line 714 "VectorModule.cs"
                float probability = csharp2cuda_temp_247;
#line 715 "VectorModule.cs"
#line 715 "VectorModule.cs"
                int csharp2cuda_temp_248 = (first)->count;
#line 715 "VectorModule.cs"
                bool csharp2cuda_temp_249;
#line 715 "VectorModule.cs"
                if (!(((csharp2cuda_temp_248) <= (0))))
                {
#line 715 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_250 = (output)->scratch_pointer;
#line 715 "VectorModule.cs"
                    csharp2cuda_temp_249 = ((csharp2cuda_temp_250) == (((unsigned long long)(0))));
                }
                else
                {
#line 715 "VectorModule.cs"
                    csharp2cuda_temp_249 = true;
                }
#line 715 "VectorModule.cs"
                bool csharp2cuda_temp_251;
#line 715 "VectorModule.cs"
                if (!(csharp2cuda_temp_249))
                {
#line 715 "VectorModule.cs"
                    csharp2cuda_temp_251 = ((probability) < (0.0f));
                }
                else
                {
#line 715 "VectorModule.cs"
                    csharp2cuda_temp_251 = true;
                }
#line 715 "VectorModule.cs"
                bool csharp2cuda_temp_252;
#line 715 "VectorModule.cs"
                if (!(csharp2cuda_temp_251))
                {
#line 715 "VectorModule.cs"
                    csharp2cuda_temp_252 = ((probability) > (1.0f));
                }
                else
                {
#line 715 "VectorModule.cs"
                    csharp2cuda_temp_252 = true;
                }
                if (csharp2cuda_temp_252)
                {
#line 717 "VectorModule.cs"
#line 717 "VectorModule.cs"
                    int* csharp2cuda_temp_253 = &((output)->valid);
                    (*(csharp2cuda_temp_253) = 0);
                }
                else
#line 719 "VectorModule.cs"
                {
#line 720 "VectorModule.cs"
#line 720 "VectorModule.cs"
                    float* csharp2cuda_temp_254 = &((output)->scalar_value);
#line 720 "VectorModule.cs"
                    float csharp2cuda_temp_255 = mathblocks_quantile(first, output, probability);
                    (*(csharp2cuda_temp_254) = csharp2cuda_temp_255);
#line 721 "VectorModule.cs"
#line 721 "VectorModule.cs"
                    float csharp2cuda_temp_256 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_256))))
                    {
#line 721 "VectorModule.cs"
#line 721 "VectorModule.cs"
                        int* csharp2cuda_temp_257 = &((output)->valid);
                        (*(csharp2cuda_temp_257) = 0);
                    }
                }
            }
#line 724 "VectorModule.cs"
            break;
#line 725 "VectorModule.cs"
        case 28:
        case 29:
#line 727 "VectorModule.cs"
            if (((thread) == (0)))
#line 728 "VectorModule.cs"
            {
#line 729 "VectorModule.cs"
#line 729 "VectorModule.cs"
                int csharp2cuda_temp_258 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_258);
#line 730 "VectorModule.cs"
#line 730 "VectorModule.cs"
                float* csharp2cuda_temp_259 = &((output)->scalar_value);
#line 730 "VectorModule.cs"
                float csharp2cuda_temp_260;
#line 730 "VectorModule.cs"
                if (((opcode) == (28)))
                {
#line 731 "VectorModule.cs"
                    int csharp2cuda_temp_261 = (first)->count;
#line 730 "VectorModule.cs"
                    csharp2cuda_temp_260 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_261);
                }
                else
                {
#line 732 "VectorModule.cs"
                    int csharp2cuda_temp_262 = (first)->count;
#line 732 "VectorModule.cs"
                    float csharp2cuda_temp_263 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_262);
#line 730 "VectorModule.cs"
                    csharp2cuda_temp_260 = mathblocks_square_root(csharp2cuda_temp_263);
                }
                (*(csharp2cuda_temp_259) = csharp2cuda_temp_260);
            }
#line 737 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 738 "VectorModule.cs"
            float norm_value = (output)->scalar_value;
#line 739 "VectorModule.cs"
            {
#line 739 "VectorModule.cs"
                bool csharp2cuda_temp_264 = (output)->valid;
#line 739 "VectorModule.cs"
                int csharp2cuda_temp_265;
#line 739 "VectorModule.cs"
                if (csharp2cuda_temp_264)
                {
#line 739 "VectorModule.cs"
                    csharp2cuda_temp_265 = row;
                }
                else
                {
#line 739 "VectorModule.cs"
                    csharp2cuda_temp_265 = 2147483647;
                }
#line 739 "VectorModule.cs"
                int index = csharp2cuda_temp_265;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 740 "VectorModule.cs"
                    {
#line 741 "VectorModule.cs"
#line 741 "VectorModule.cs"
                        float* csharp2cuda_temp_268 = &((result)[index]);
#line 741 "VectorModule.cs"
                        float csharp2cuda_temp_269 = (a)[index];
#line 741 "VectorModule.cs"
                        float csharp2cuda_temp_270 = __fdiv_rn(1.0f, norm_value);
                        (*(csharp2cuda_temp_268) = __fmul_rn(csharp2cuda_temp_269, csharp2cuda_temp_270));
#line 742 "VectorModule.cs"
#line 742 "VectorModule.cs"
                        float csharp2cuda_temp_271 = (a)[index];
#line 742 "VectorModule.cs"
                        bool csharp2cuda_temp_272;
#line 742 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_271)))))
                        {
#line 742 "VectorModule.cs"
                            float csharp2cuda_temp_273 = (result)[index];
#line 742 "VectorModule.cs"
                            csharp2cuda_temp_272 = (!(isfinite(csharp2cuda_temp_273)));
                        }
                        else
                        {
#line 742 "VectorModule.cs"
                            csharp2cuda_temp_272 = true;
                        }
                        if (csharp2cuda_temp_272)
                        {
#line 742 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 739 "VectorModule.cs"
                    int* csharp2cuda_temp_266 = &(index);
#line 739 "VectorModule.cs"
                    int csharp2cuda_temp_267 = *(csharp2cuda_temp_266);
                    (*(csharp2cuda_temp_266) = csharp2cuda_i32_add(csharp2cuda_temp_267, threads));
                }
            }
#line 744 "VectorModule.cs"
            break;
#line 745 "VectorModule.cs"
        case 30:
#line 746 "VectorModule.cs"
            if (((thread) == (0)))
#line 747 "VectorModule.cs"
            {
#line 748 "VectorModule.cs"
                mathblocks_set_vector_shape(output, 2);
#line 749 "VectorModule.cs"
                if ((output)->valid)
#line 750 "VectorModule.cs"
                {
#line 751 "VectorModule.cs"
#line 751 "VectorModule.cs"
                    float* csharp2cuda_temp_274 = &((result)[0]);
#line 751 "VectorModule.cs"
                    float csharp2cuda_temp_275 = (first)->scalar_value;
                    (*(csharp2cuda_temp_274) = csharp2cuda_temp_275);
#line 752 "VectorModule.cs"
#line 752 "VectorModule.cs"
                    float* csharp2cuda_temp_276 = &((result)[1]);
#line 752 "VectorModule.cs"
                    float csharp2cuda_temp_277 = (second)->scalar_value;
                    (*(csharp2cuda_temp_276) = csharp2cuda_temp_277);
                }
            }
#line 755 "VectorModule.cs"
            break;
#line 756 "VectorModule.cs"
        case 31:
        case 41:
        case 45:
#line 759 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 759 "VectorModule.cs"
#line 759 "VectorModule.cs"
                int csharp2cuda_temp_278 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_278);
            }
#line 760 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 761 "VectorModule.cs"
            {
#line 761 "VectorModule.cs"
                bool csharp2cuda_temp_279 = (output)->valid;
#line 761 "VectorModule.cs"
                int csharp2cuda_temp_280;
#line 761 "VectorModule.cs"
                if (csharp2cuda_temp_279)
                {
#line 761 "VectorModule.cs"
                    csharp2cuda_temp_280 = row;
                }
                else
                {
#line 761 "VectorModule.cs"
                    csharp2cuda_temp_280 = 2147483647;
                }
#line 761 "VectorModule.cs"
                int index = csharp2cuda_temp_280;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 762 "VectorModule.cs"
                    {
#line 763 "VectorModule.cs"
                        float csharp2cuda_temp_283;
#line 763 "VectorModule.cs"
                        if (((opcode) == (31)))
                        {
#line 763 "VectorModule.cs"
                            float csharp2cuda_temp_284 = (a)[index];
#line 763 "VectorModule.cs"
                            csharp2cuda_temp_283 = mathblocks_maximum(csharp2cuda_temp_284, 0.0f);
                        }
                        else
                        {
#line 764 "VectorModule.cs"
                            float csharp2cuda_temp_285;
#line 764 "VectorModule.cs"
                            if (((opcode) == (41)))
                            {
#line 764 "VectorModule.cs"
                                float csharp2cuda_temp_286 = (a)[index];
#line 764 "VectorModule.cs"
                                float csharp2cuda_temp_287 = (a)[index];
#line 764 "VectorModule.cs"
                                csharp2cuda_temp_285 = ((float)(csharp2cuda_i32_sub(((((csharp2cuda_temp_286) > (0.0f))) ? 1 : 0), ((((csharp2cuda_temp_287) < (0.0f))) ? 1 : 0))));
                            }
                            else
                            {
#line 765 "VectorModule.cs"
                                float csharp2cuda_temp_288 = (a)[index];
#line 765 "VectorModule.cs"
                                float csharp2cuda_temp_289 = (a)[index];
#line 764 "VectorModule.cs"
                                csharp2cuda_temp_285 = __fmul_rn(csharp2cuda_temp_288, csharp2cuda_temp_289);
                            }
#line 763 "VectorModule.cs"
                            csharp2cuda_temp_283 = csharp2cuda_temp_285;
                        }
#line 763 "VectorModule.cs"
                        float value = csharp2cuda_temp_283;
#line 766 "VectorModule.cs"
#line 766 "VectorModule.cs"
                        float* csharp2cuda_temp_290 = &((result)[index]);
                        (*(csharp2cuda_temp_290) = value);
#line 767 "VectorModule.cs"
#line 767 "VectorModule.cs"
                        float csharp2cuda_temp_291 = (a)[index];
#line 767 "VectorModule.cs"
                        bool csharp2cuda_temp_292;
#line 767 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_291)))))
                        {
#line 767 "VectorModule.cs"
                            csharp2cuda_temp_292 = (!(isfinite(value)));
                        }
                        else
                        {
#line 767 "VectorModule.cs"
                            csharp2cuda_temp_292 = true;
                        }
                        if (csharp2cuda_temp_292)
                        {
#line 767 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 761 "VectorModule.cs"
                    int* csharp2cuda_temp_281 = &(index);
#line 761 "VectorModule.cs"
                    int csharp2cuda_temp_282 = *(csharp2cuda_temp_281);
                    (*(csharp2cuda_temp_281) = csharp2cuda_i32_add(csharp2cuda_temp_282, threads));
                }
            }
#line 769 "VectorModule.cs"
            break;
#line 770 "VectorModule.cs"
        case 32:
#line 771 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 771 "VectorModule.cs"
#line 771 "VectorModule.cs"
                int csharp2cuda_temp_293 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_293);
            }
#line 772 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 773 "VectorModule.cs"
            {
#line 773 "VectorModule.cs"
                bool csharp2cuda_temp_294 = (output)->valid;
#line 773 "VectorModule.cs"
                int csharp2cuda_temp_295;
#line 773 "VectorModule.cs"
                if (csharp2cuda_temp_294)
                {
#line 773 "VectorModule.cs"
                    csharp2cuda_temp_295 = row;
                }
                else
                {
#line 773 "VectorModule.cs"
                    csharp2cuda_temp_295 = 2147483647;
                }
#line 773 "VectorModule.cs"
                int index = csharp2cuda_temp_295;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 774 "VectorModule.cs"
                    {
#line 775 "VectorModule.cs"
#line 775 "VectorModule.cs"
                        float* csharp2cuda_temp_298 = &((result)[index]);
#line 775 "VectorModule.cs"
                        float csharp2cuda_temp_299 = (a)[index];
                        (*(csharp2cuda_temp_298) = mathblocks_power(csharp2cuda_temp_299, second_scalar));
#line 776 "VectorModule.cs"
#line 776 "VectorModule.cs"
                        float csharp2cuda_temp_300 = (a)[index];
#line 776 "VectorModule.cs"
                        bool csharp2cuda_temp_301;
#line 776 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_300)))))
                        {
#line 776 "VectorModule.cs"
                            float csharp2cuda_temp_302 = (result)[index];
#line 776 "VectorModule.cs"
                            csharp2cuda_temp_301 = (!(isfinite(csharp2cuda_temp_302)));
                        }
                        else
                        {
#line 776 "VectorModule.cs"
                            csharp2cuda_temp_301 = true;
                        }
                        if (csharp2cuda_temp_301)
                        {
#line 776 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 773 "VectorModule.cs"
                    int* csharp2cuda_temp_296 = &(index);
#line 773 "VectorModule.cs"
                    int csharp2cuda_temp_297 = *(csharp2cuda_temp_296);
                    (*(csharp2cuda_temp_296) = csharp2cuda_i32_add(csharp2cuda_temp_297, threads));
                }
            }
#line 778 "VectorModule.cs"
            break;
#line 779 "VectorModule.cs"
        case 33:
#line 780 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 780 "VectorModule.cs"
#line 780 "VectorModule.cs"
                int csharp2cuda_temp_303 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_303, 1));
            }
#line 781 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 782 "VectorModule.cs"
#line 782 "VectorModule.cs"
            bool csharp2cuda_temp_304;
#line 782 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 782 "VectorModule.cs"
                csharp2cuda_temp_304 = (output)->valid;
            }
            else
            {
#line 782 "VectorModule.cs"
                csharp2cuda_temp_304 = false;
            }
            if (csharp2cuda_temp_304)
#line 783 "VectorModule.cs"
            {
#line 784 "VectorModule.cs"
#line 784 "VectorModule.cs"
                float* csharp2cuda_temp_305 = &((result)[0]);
#line 784 "VectorModule.cs"
                float csharp2cuda_temp_306 = (second)->scalar_value;
                (*(csharp2cuda_temp_305) = csharp2cuda_temp_306);
#line 785 "VectorModule.cs"
#line 785 "VectorModule.cs"
                float csharp2cuda_temp_307 = (second)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_307))))
                {
#line 785 "VectorModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 787 "VectorModule.cs"
            {
#line 787 "VectorModule.cs"
                bool csharp2cuda_temp_308 = (output)->valid;
#line 787 "VectorModule.cs"
                int csharp2cuda_temp_309;
#line 787 "VectorModule.cs"
                if (csharp2cuda_temp_308)
                {
#line 787 "VectorModule.cs"
                    csharp2cuda_temp_309 = row;
                }
                else
                {
#line 787 "VectorModule.cs"
                    csharp2cuda_temp_309 = 2147483647;
                }
#line 787 "VectorModule.cs"
                int index = csharp2cuda_temp_309;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 788 "VectorModule.cs"
                    {
#line 789 "VectorModule.cs"
#line 789 "VectorModule.cs"
                        float* csharp2cuda_temp_312 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 789 "VectorModule.cs"
                        float csharp2cuda_temp_313 = (a)[index];
                        (*(csharp2cuda_temp_312) = csharp2cuda_temp_313);
#line 790 "VectorModule.cs"
#line 790 "VectorModule.cs"
                        float csharp2cuda_temp_314 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_314))))
                        {
#line 790 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 787 "VectorModule.cs"
                    int* csharp2cuda_temp_310 = &(index);
#line 787 "VectorModule.cs"
                    int csharp2cuda_temp_311 = *(csharp2cuda_temp_310);
                    (*(csharp2cuda_temp_310) = csharp2cuda_i32_add(csharp2cuda_temp_311, threads));
                }
            }
#line 792 "VectorModule.cs"
            break;
#line 793 "VectorModule.cs"
        case 34:
#line 794 "VectorModule.cs"
            if (((thread) == (0)))
#line 795 "VectorModule.cs"
            {
#line 796 "VectorModule.cs"
                float product = 1.0f;
#line 797 "VectorModule.cs"
                {
#line 797 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 797 "VectorModule.cs"
                        int csharp2cuda_temp_316 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_316))))
                            break;
#line 797 "VectorModule.cs"
#line 797 "VectorModule.cs"
                        float* csharp2cuda_temp_317 = &(product);
#line 797 "VectorModule.cs"
                        float csharp2cuda_temp_318 = *(csharp2cuda_temp_317);
#line 797 "VectorModule.cs"
                        float csharp2cuda_temp_319 = (a)[index];
                        (*(csharp2cuda_temp_317) = __fmul_rn(csharp2cuda_temp_318, csharp2cuda_temp_319));
#line 797 "VectorModule.cs"
                        int* csharp2cuda_temp_315 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_315));
                    }
                }
#line 798 "VectorModule.cs"
#line 798 "VectorModule.cs"
                float* csharp2cuda_temp_320 = &((output)->scalar_value);
                (*(csharp2cuda_temp_320) = product);
#line 799 "VectorModule.cs"
                if ((!(isfinite(product))))
                {
#line 799 "VectorModule.cs"
#line 799 "VectorModule.cs"
                    int* csharp2cuda_temp_321 = &((output)->valid);
                    (*(csharp2cuda_temp_321) = 0);
                }
            }
#line 801 "VectorModule.cs"
            break;
#line 802 "VectorModule.cs"
        case 36:
#line 803 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 803 "VectorModule.cs"
#line 803 "VectorModule.cs"
                int csharp2cuda_temp_322 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_322);
            }
#line 804 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 805 "VectorModule.cs"
            {
#line 805 "VectorModule.cs"
                bool csharp2cuda_temp_323 = (output)->valid;
#line 805 "VectorModule.cs"
                int csharp2cuda_temp_324;
#line 805 "VectorModule.cs"
                if (csharp2cuda_temp_323)
                {
#line 805 "VectorModule.cs"
                    csharp2cuda_temp_324 = row;
                }
                else
                {
#line 805 "VectorModule.cs"
                    csharp2cuda_temp_324 = 2147483647;
                }
#line 805 "VectorModule.cs"
                int index = csharp2cuda_temp_324;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 806 "VectorModule.cs"
                    {
#line 809 "VectorModule.cs"
#line 809 "VectorModule.cs"
                        float* csharp2cuda_temp_327 = &((result)[index]);
#line 809 "VectorModule.cs"
                        float csharp2cuda_temp_328 = mathblocks_vector_rank_at(a, first_count, index);
                        (*(csharp2cuda_temp_327) = csharp2cuda_temp_328);
#line 810 "VectorModule.cs"
#line 810 "VectorModule.cs"
                        float csharp2cuda_temp_329 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_329))))
                        {
#line 810 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 805 "VectorModule.cs"
                    int* csharp2cuda_temp_325 = &(index);
#line 805 "VectorModule.cs"
                    int csharp2cuda_temp_326 = *(csharp2cuda_temp_325);
                    (*(csharp2cuda_temp_325) = csharp2cuda_i32_add(csharp2cuda_temp_326, threads));
                }
            }
#line 812 "VectorModule.cs"
            break;
#line 813 "VectorModule.cs"
        case 37:
#line 814 "VectorModule.cs"
            if (((thread) == (0)))
#line 815 "VectorModule.cs"
            {
#line 816 "VectorModule.cs"
                int count = 0;
#line 817 "VectorModule.cs"
#line 817 "VectorModule.cs"
                float csharp2cuda_temp_330 = (second)->scalar_value;
#line 817 "VectorModule.cs"
                int* csharp2cuda_temp_331 = &(count);
#line 817 "VectorModule.cs"
                bool csharp2cuda_temp_332 = mathblocks_nonnegative_integer(csharp2cuda_temp_330, csharp2cuda_temp_331);
#line 817 "VectorModule.cs"
                bool csharp2cuda_temp_333;
#line 817 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_332))))
                {
#line 817 "VectorModule.cs"
                    csharp2cuda_temp_333 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 817 "VectorModule.cs"
                    csharp2cuda_temp_333 = true;
                }
                if (csharp2cuda_temp_333)
                {
#line 818 "VectorModule.cs"
#line 818 "VectorModule.cs"
                    int* csharp2cuda_temp_334 = &((output)->valid);
                    (*(csharp2cuda_temp_334) = 0);
                }
                else
                {
#line 820 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 822 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 823 "VectorModule.cs"
            {
#line 823 "VectorModule.cs"
                bool csharp2cuda_temp_335 = (output)->valid;
#line 823 "VectorModule.cs"
                int csharp2cuda_temp_336;
#line 823 "VectorModule.cs"
                if (csharp2cuda_temp_335)
                {
#line 823 "VectorModule.cs"
                    csharp2cuda_temp_336 = row;
                }
                else
                {
#line 823 "VectorModule.cs"
                    csharp2cuda_temp_336 = 2147483647;
                }
#line 823 "VectorModule.cs"
                int index = csharp2cuda_temp_336;
                while (true)
                {
#line 823 "VectorModule.cs"
                    int csharp2cuda_temp_339 = (output)->count;
                    if (!(((index) < (csharp2cuda_temp_339))))
                        break;
#line 824 "VectorModule.cs"
#line 824 "VectorModule.cs"
                    float* csharp2cuda_temp_340 = &((result)[index]);
                    (*(csharp2cuda_temp_340) = first_scalar);
#line 823 "VectorModule.cs"
                    int* csharp2cuda_temp_337 = &(index);
#line 823 "VectorModule.cs"
                    int csharp2cuda_temp_338 = *(csharp2cuda_temp_337);
                    (*(csharp2cuda_temp_337) = csharp2cuda_i32_add(csharp2cuda_temp_338, threads));
                }
            }
#line 825 "VectorModule.cs"
            break;
#line 826 "VectorModule.cs"
        case 38:
#line 827 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 827 "VectorModule.cs"
#line 827 "VectorModule.cs"
                int csharp2cuda_temp_341 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_341);
            }
#line 828 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 829 "VectorModule.cs"
            {
#line 829 "VectorModule.cs"
                bool csharp2cuda_temp_342 = (output)->valid;
#line 829 "VectorModule.cs"
                int csharp2cuda_temp_343;
#line 829 "VectorModule.cs"
                if (csharp2cuda_temp_342)
                {
#line 829 "VectorModule.cs"
                    csharp2cuda_temp_343 = row;
                }
                else
                {
#line 829 "VectorModule.cs"
                    csharp2cuda_temp_343 = 2147483647;
                }
#line 829 "VectorModule.cs"
                int index = csharp2cuda_temp_343;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 830 "VectorModule.cs"
                    {
#line 831 "VectorModule.cs"
#line 831 "VectorModule.cs"
                        float* csharp2cuda_temp_346 = &((result)[index]);
#line 831 "VectorModule.cs"
                        float csharp2cuda_temp_347 = (a)[csharp2cuda_i32_sub(csharp2cuda_i32_sub(first_count, index), 1)];
                        (*(csharp2cuda_temp_346) = csharp2cuda_temp_347);
#line 832 "VectorModule.cs"
#line 832 "VectorModule.cs"
                        float csharp2cuda_temp_348 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_348))))
                        {
#line 832 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 829 "VectorModule.cs"
                    int* csharp2cuda_temp_344 = &(index);
#line 829 "VectorModule.cs"
                    int csharp2cuda_temp_345 = *(csharp2cuda_temp_344);
                    (*(csharp2cuda_temp_344) = csharp2cuda_i32_add(csharp2cuda_temp_345, threads));
                }
            }
#line 834 "VectorModule.cs"
            break;
#line 835 "VectorModule.cs"
        case 39:
#line 836 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 836 "VectorModule.cs"
#line 836 "VectorModule.cs"
                int csharp2cuda_temp_349 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_349);
            }
#line 837 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 838 "VectorModule.cs"
            {
#line 838 "VectorModule.cs"
                bool csharp2cuda_temp_350 = (output)->valid;
#line 838 "VectorModule.cs"
                int csharp2cuda_temp_351;
#line 838 "VectorModule.cs"
                if (csharp2cuda_temp_350)
                {
#line 838 "VectorModule.cs"
                    csharp2cuda_temp_351 = row;
                }
                else
                {
#line 838 "VectorModule.cs"
                    csharp2cuda_temp_351 = 2147483647;
                }
#line 838 "VectorModule.cs"
                int index = csharp2cuda_temp_351;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 839 "VectorModule.cs"
                    {
#line 840 "VectorModule.cs"
#line 840 "VectorModule.cs"
                        float* csharp2cuda_temp_354 = &((result)[index]);
#line 840 "VectorModule.cs"
                        float csharp2cuda_temp_355 = (a)[index];
                        (*(csharp2cuda_temp_354) = __fmul_rn(csharp2cuda_temp_355, second_scalar));
#line 841 "VectorModule.cs"
#line 841 "VectorModule.cs"
                        float csharp2cuda_temp_356 = (a)[index];
#line 841 "VectorModule.cs"
                        bool csharp2cuda_temp_357;
#line 841 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_356)))))
                        {
#line 841 "VectorModule.cs"
                            float csharp2cuda_temp_358 = (result)[index];
#line 841 "VectorModule.cs"
                            csharp2cuda_temp_357 = (!(isfinite(csharp2cuda_temp_358)));
                        }
                        else
                        {
#line 841 "VectorModule.cs"
                            csharp2cuda_temp_357 = true;
                        }
                        if (csharp2cuda_temp_357)
                        {
#line 841 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 838 "VectorModule.cs"
                    int* csharp2cuda_temp_352 = &(index);
#line 838 "VectorModule.cs"
                    int csharp2cuda_temp_353 = *(csharp2cuda_temp_352);
                    (*(csharp2cuda_temp_352) = csharp2cuda_i32_add(csharp2cuda_temp_353, threads));
                }
            }
#line 843 "VectorModule.cs"
            break;
#line 844 "VectorModule.cs"
        case 40:
#line 845 "VectorModule.cs"
            if (((thread) == (0)))
#line 846 "VectorModule.cs"
            {
#line 847 "VectorModule.cs"
#line 847 "VectorModule.cs"
                int csharp2cuda_temp_359 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_359);
#line 848 "VectorModule.cs"
#line 848 "VectorModule.cs"
                int csharp2cuda_temp_360 = (first)->count;
#line 848 "VectorModule.cs"
                int csharp2cuda_temp_361 = (second)->count;
#line 848 "VectorModule.cs"
                bool csharp2cuda_temp_362;
#line 848 "VectorModule.cs"
                if (!(((csharp2cuda_temp_360) != (csharp2cuda_temp_361))))
                {
#line 848 "VectorModule.cs"
                    int csharp2cuda_temp_363 = (first)->count;
#line 848 "VectorModule.cs"
                    int csharp2cuda_temp_364 = (third)->count;
#line 848 "VectorModule.cs"
                    csharp2cuda_temp_362 = ((csharp2cuda_temp_363) != (csharp2cuda_temp_364));
                }
                else
                {
#line 848 "VectorModule.cs"
                    csharp2cuda_temp_362 = true;
                }
                if (csharp2cuda_temp_362)
                {
#line 848 "VectorModule.cs"
#line 848 "VectorModule.cs"
                    int* csharp2cuda_temp_365 = &((output)->valid);
                    (*(csharp2cuda_temp_365) = 0);
                }
            }
#line 850 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 851 "VectorModule.cs"
            {
#line 851 "VectorModule.cs"
                bool csharp2cuda_temp_366 = (output)->valid;
#line 851 "VectorModule.cs"
                int csharp2cuda_temp_367;
#line 851 "VectorModule.cs"
                if (csharp2cuda_temp_366)
                {
#line 851 "VectorModule.cs"
                    csharp2cuda_temp_367 = row;
                }
                else
                {
#line 851 "VectorModule.cs"
                    csharp2cuda_temp_367 = 2147483647;
                }
#line 851 "VectorModule.cs"
                int index = csharp2cuda_temp_367;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 852 "VectorModule.cs"
                    {
#line 854 "VectorModule.cs"
#line 854 "VectorModule.cs"
                        float csharp2cuda_temp_370 = (b)[index];
#line 854 "VectorModule.cs"
                        bool csharp2cuda_temp_371;
#line 854 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_370)))))
                        {
#line 854 "VectorModule.cs"
                            float csharp2cuda_temp_372 = (c)[index];
#line 854 "VectorModule.cs"
                            csharp2cuda_temp_371 = (!(isfinite(csharp2cuda_temp_372)));
                        }
                        else
                        {
#line 854 "VectorModule.cs"
                            csharp2cuda_temp_371 = true;
                        }
                        if (csharp2cuda_temp_371)
                        {
#line 854 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 855 "VectorModule.cs"
#line 855 "VectorModule.cs"
                        float* csharp2cuda_temp_373 = &((result)[index]);
#line 855 "VectorModule.cs"
                        bool csharp2cuda_temp_374 = (boolean_a)[index];
#line 855 "VectorModule.cs"
                        float csharp2cuda_temp_375;
#line 855 "VectorModule.cs"
                        if (csharp2cuda_temp_374)
                        {
#line 855 "VectorModule.cs"
                            csharp2cuda_temp_375 = (b)[index];
                        }
                        else
                        {
#line 855 "VectorModule.cs"
                            csharp2cuda_temp_375 = (c)[index];
                        }
                        (*(csharp2cuda_temp_373) = csharp2cuda_temp_375);
                    }
#line 851 "VectorModule.cs"
                    int* csharp2cuda_temp_368 = &(index);
#line 851 "VectorModule.cs"
                    int csharp2cuda_temp_369 = *(csharp2cuda_temp_368);
                    (*(csharp2cuda_temp_368) = csharp2cuda_i32_add(csharp2cuda_temp_369, threads));
                }
            }
#line 857 "VectorModule.cs"
            break;
#line 858 "VectorModule.cs"
        case 42:
#line 859 "VectorModule.cs"
            if (((thread) == (0)))
#line 860 "VectorModule.cs"
            {
#line 861 "VectorModule.cs"
                int start = 0;
#line 862 "VectorModule.cs"
                int length = 0;
#line 863 "VectorModule.cs"
#line 863 "VectorModule.cs"
                float csharp2cuda_temp_376 = (second)->scalar_value;
#line 863 "VectorModule.cs"
                int* csharp2cuda_temp_377 = &(start);
#line 863 "VectorModule.cs"
                bool csharp2cuda_temp_378 = mathblocks_nonnegative_integer(csharp2cuda_temp_376, csharp2cuda_temp_377);
#line 863 "VectorModule.cs"
                bool csharp2cuda_temp_379;
#line 863 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_378))))
                {
#line 864 "VectorModule.cs"
                    float csharp2cuda_temp_380 = (third)->scalar_value;
#line 864 "VectorModule.cs"
                    int* csharp2cuda_temp_381 = &(length);
#line 864 "VectorModule.cs"
                    bool csharp2cuda_temp_382 = mathblocks_nonnegative_integer(csharp2cuda_temp_380, csharp2cuda_temp_381);
#line 863 "VectorModule.cs"
                    csharp2cuda_temp_379 = (!(csharp2cuda_temp_382));
                }
                else
                {
#line 863 "VectorModule.cs"
                    csharp2cuda_temp_379 = true;
                }
#line 863 "VectorModule.cs"
                bool csharp2cuda_temp_383;
#line 863 "VectorModule.cs"
                if (!(csharp2cuda_temp_379))
                {
#line 865 "VectorModule.cs"
                    int csharp2cuda_temp_384 = (first)->count;
#line 863 "VectorModule.cs"
                    csharp2cuda_temp_383 = ((start) > (csharp2cuda_temp_384));
                }
                else
                {
#line 863 "VectorModule.cs"
                    csharp2cuda_temp_383 = true;
                }
#line 863 "VectorModule.cs"
                bool csharp2cuda_temp_385;
#line 863 "VectorModule.cs"
                if (!(csharp2cuda_temp_383))
                {
#line 865 "VectorModule.cs"
                    int csharp2cuda_temp_386 = (first)->count;
#line 863 "VectorModule.cs"
                    csharp2cuda_temp_385 = ((length) > (csharp2cuda_i32_sub(csharp2cuda_temp_386, start)));
                }
                else
                {
#line 863 "VectorModule.cs"
                    csharp2cuda_temp_385 = true;
                }
                if (csharp2cuda_temp_385)
                {
#line 866 "VectorModule.cs"
#line 866 "VectorModule.cs"
                    int* csharp2cuda_temp_387 = &((output)->valid);
                    (*(csharp2cuda_temp_387) = 0);
                }
                else
                {
#line 868 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, length);
                }
            }
#line 870 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 871 "VectorModule.cs"
            if ((output)->valid)
#line 872 "VectorModule.cs"
            {
#line 873 "VectorModule.cs"
                float csharp2cuda_temp_388 = (second)->scalar_value;
#line 873 "VectorModule.cs"
                int start = csharp2cuda_f64_to_i32(csharp2cuda_temp_388);
#line 874 "VectorModule.cs"
                {
#line 874 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
#line 874 "VectorModule.cs"
                        int csharp2cuda_temp_391 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_391))))
                            break;
#line 875 "VectorModule.cs"
                        {
#line 876 "VectorModule.cs"
#line 876 "VectorModule.cs"
                            float* csharp2cuda_temp_392 = &((result)[index]);
#line 876 "VectorModule.cs"
                            float csharp2cuda_temp_393 = (a)[csharp2cuda_i32_add(start, index)];
                            (*(csharp2cuda_temp_392) = csharp2cuda_temp_393);
#line 877 "VectorModule.cs"
#line 877 "VectorModule.cs"
                            float csharp2cuda_temp_394 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_394))))
                            {
#line 877 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 874 "VectorModule.cs"
                        int* csharp2cuda_temp_389 = &(index);
#line 874 "VectorModule.cs"
                        int csharp2cuda_temp_390 = *(csharp2cuda_temp_389);
                        (*(csharp2cuda_temp_389) = csharp2cuda_i32_add(csharp2cuda_temp_390, threads));
                    }
                }
            }
#line 882 "VectorModule.cs"
            {
#line 882 "VectorModule.cs"
                bool csharp2cuda_temp_395 = (output)->valid;
#line 882 "VectorModule.cs"
                int csharp2cuda_temp_396;
#line 882 "VectorModule.cs"
                if (csharp2cuda_temp_395)
                {
#line 882 "VectorModule.cs"
                    csharp2cuda_temp_396 = row;
                }
                else
                {
#line 882 "VectorModule.cs"
                    csharp2cuda_temp_396 = 2147483647;
                }
#line 882 "VectorModule.cs"
                int index = csharp2cuda_temp_396;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 883 "VectorModule.cs"
#line 883 "VectorModule.cs"
                    float csharp2cuda_temp_399 = (a)[index];
                    if ((!(isfinite(csharp2cuda_temp_399))))
                    {
#line 883 "VectorModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
#line 882 "VectorModule.cs"
                    int* csharp2cuda_temp_397 = &(index);
#line 882 "VectorModule.cs"
                    int csharp2cuda_temp_398 = *(csharp2cuda_temp_397);
                    (*(csharp2cuda_temp_397) = csharp2cuda_i32_add(csharp2cuda_temp_398, threads));
                }
            }
#line 884 "VectorModule.cs"
            break;
#line 885 "VectorModule.cs"
        case 43:
#line 886 "VectorModule.cs"
            if (((thread) == (0)))
#line 887 "VectorModule.cs"
            {
#line 888 "VectorModule.cs"
#line 888 "VectorModule.cs"
                int csharp2cuda_temp_400 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_400);
#line 889 "VectorModule.cs"
                if ((output)->valid)
                {
#line 889 "VectorModule.cs"
                    mathblocks_copy_and_sort(first, output);
                }
            }
#line 891 "VectorModule.cs"
            break;
#line 892 "VectorModule.cs"
        case 46:
#line 893 "VectorModule.cs"
            if (((thread) == (0)))
#line 894 "VectorModule.cs"
            {
#line 895 "VectorModule.cs"
#line 895 "VectorModule.cs"
                int csharp2cuda_temp_401 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_401);
#line 896 "VectorModule.cs"
#line 896 "VectorModule.cs"
                bool csharp2cuda_temp_402 = (output)->valid;
#line 896 "VectorModule.cs"
                bool csharp2cuda_temp_403;
#line 896 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_402))))
                {
#line 896 "VectorModule.cs"
                    int csharp2cuda_temp_404 = (first)->count;
#line 896 "VectorModule.cs"
                    csharp2cuda_temp_403 = ((csharp2cuda_temp_404) <= (0));
                }
                else
                {
#line 896 "VectorModule.cs"
                    csharp2cuda_temp_403 = true;
                }
                if (csharp2cuda_temp_403)
#line 897 "VectorModule.cs"
                {
#line 898 "VectorModule.cs"
#line 898 "VectorModule.cs"
                    int* csharp2cuda_temp_405 = &((output)->valid);
                    (*(csharp2cuda_temp_405) = 0);
#line 899 "VectorModule.cs"
                    break;
                }
#line 901 "VectorModule.cs"
                float mean = 0.0f;
#line 902 "VectorModule.cs"
                float deviation = 0.0f;
#line 903 "VectorModule.cs"
#line 903 "VectorModule.cs"
                int csharp2cuda_temp_406 = (first)->count;
#line 903 "VectorModule.cs"
                float* csharp2cuda_temp_407 = &(mean);
#line 903 "VectorModule.cs"
                float* csharp2cuda_temp_408 = &(deviation);
                mathblocks_vector_standardize_moments(a, csharp2cuda_temp_406, csharp2cuda_temp_407, csharp2cuda_temp_408);
#line 904 "VectorModule.cs"
                {
#line 904 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 904 "VectorModule.cs"
                        int csharp2cuda_temp_410 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_410))))
                            break;
#line 905 "VectorModule.cs"
                        {
#line 906 "VectorModule.cs"
#line 906 "VectorModule.cs"
                            float* csharp2cuda_temp_411 = &((result)[index]);
#line 906 "VectorModule.cs"
                            float csharp2cuda_temp_412 = (a)[index];
#line 906 "VectorModule.cs"
                            float csharp2cuda_temp_413 = __fdiv_rn(__fsub_rn(csharp2cuda_temp_412, mean), deviation);
                            (*(csharp2cuda_temp_411) = csharp2cuda_temp_413);
#line 907 "VectorModule.cs"
#line 907 "VectorModule.cs"
                            float csharp2cuda_temp_414 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_414))))
                            {
#line 907 "VectorModule.cs"
#line 907 "VectorModule.cs"
                                int* csharp2cuda_temp_415 = &((output)->valid);
                                (*(csharp2cuda_temp_415) = 0);
                            }
                        }
#line 904 "VectorModule.cs"
                        int* csharp2cuda_temp_409 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_409));
                    }
                }
            }
#line 910 "VectorModule.cs"
            break;
#line 911 "VectorModule.cs"
        case 49:
#line 912 "VectorModule.cs"
            if (((thread) == (0)))
#line 913 "VectorModule.cs"
            {
#line 914 "VectorModule.cs"
                int count = 0;
#line 915 "VectorModule.cs"
                {
#line 915 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 915 "VectorModule.cs"
                        int csharp2cuda_temp_417 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_417))))
                            break;
#line 916 "VectorModule.cs"
                        {
#line 917 "VectorModule.cs"
                            bool found = false;
#line 918 "VectorModule.cs"
                            {
#line 918 "VectorModule.cs"
                                int prior = 0;
                                while (true)
                                {
                                    if (!(((prior) < (count))))
                                        break;
#line 919 "VectorModule.cs"
#line 919 "VectorModule.cs"
                                    float csharp2cuda_temp_419 = (result)[prior];
#line 919 "VectorModule.cs"
                                    float csharp2cuda_temp_420 = (a)[index];
                                    if (((csharp2cuda_temp_419) == (csharp2cuda_temp_420)))
#line 919 "VectorModule.cs"
                                    {
#line 919 "VectorModule.cs"
#line 919 "VectorModule.cs"
                                        bool* csharp2cuda_temp_421 = &(found);
                                        (*(csharp2cuda_temp_421) = true);
#line 919 "VectorModule.cs"
                                        break;
                                    }
#line 918 "VectorModule.cs"
                                    int* csharp2cuda_temp_418 = &(prior);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_418));
                                }
                            }
#line 920 "VectorModule.cs"
                            if ((!(found)))
                            {
#line 920 "VectorModule.cs"
#line 920 "VectorModule.cs"
                                int* csharp2cuda_temp_422 = &(count);
#line 920 "VectorModule.cs"
                                int csharp2cuda_temp_423 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_422));
#line 920 "VectorModule.cs"
                                float* csharp2cuda_temp_424 = &((result)[csharp2cuda_temp_423]);
#line 920 "VectorModule.cs"
                                float csharp2cuda_temp_425 = (a)[index];
                                (*(csharp2cuda_temp_424) = csharp2cuda_temp_425);
                            }
                        }
#line 915 "VectorModule.cs"
                        int* csharp2cuda_temp_416 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_416));
                    }
                }
#line 922 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 924 "VectorModule.cs"
            break;
#line 925 "VectorModule.cs"
        case 50:
        case 52:
        case 55:
#line 928 "VectorModule.cs"
            {
#line 929 "VectorModule.cs"
                if (((thread) == (0)))
#line 930 "VectorModule.cs"
                {
#line 931 "VectorModule.cs"
#line 931 "VectorModule.cs"
                    int* csharp2cuda_temp_426 = &((output)->boolean_value);
#line 931 "VectorModule.cs"
                    int csharp2cuda_temp_427;
#line 931 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 931 "VectorModule.cs"
                        csharp2cuda_temp_427 = 1;
                    }
                    else
                    {
#line 931 "VectorModule.cs"
                        csharp2cuda_temp_427 = 0;
                    }
                    (*(csharp2cuda_temp_426) = csharp2cuda_temp_427);
#line 932 "VectorModule.cs"
#line 932 "VectorModule.cs"
                    float* csharp2cuda_temp_428 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_428) = 0.0f);
                }
#line 934 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 935 "VectorModule.cs"
                int local_count = 0;
#line 936 "VectorModule.cs"
                bool local_all = true;
#line 937 "VectorModule.cs"
                bool local_any = false;
#line 938 "VectorModule.cs"
                {
#line 938 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
                        if (!(((index) < (first_count))))
                            break;
#line 939 "VectorModule.cs"
                        {
#line 940 "VectorModule.cs"
                            int csharp2cuda_temp_431 = (boolean_a)[index];
#line 940 "VectorModule.cs"
                            bool value = ((csharp2cuda_temp_431) != (0));
#line 941 "VectorModule.cs"
                            if (value)
                            {
#line 941 "VectorModule.cs"
#line 941 "VectorModule.cs"
                                int* csharp2cuda_temp_432 = &(local_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_432));
                            }
#line 942 "VectorModule.cs"
#line 942 "VectorModule.cs"
                            bool* csharp2cuda_temp_433 = &(local_all);
#line 942 "VectorModule.cs"
                            bool csharp2cuda_temp_434;
#line 942 "VectorModule.cs"
                            if (local_all)
                            {
#line 942 "VectorModule.cs"
                                csharp2cuda_temp_434 = value;
                            }
                            else
                            {
#line 942 "VectorModule.cs"
                                csharp2cuda_temp_434 = false;
                            }
                            (*(csharp2cuda_temp_433) = csharp2cuda_temp_434);
#line 943 "VectorModule.cs"
#line 943 "VectorModule.cs"
                            bool* csharp2cuda_temp_435 = &(local_any);
#line 943 "VectorModule.cs"
                            bool csharp2cuda_temp_436;
#line 943 "VectorModule.cs"
                            if (!(local_any))
                            {
#line 943 "VectorModule.cs"
                                csharp2cuda_temp_436 = value;
                            }
                            else
                            {
#line 943 "VectorModule.cs"
                                csharp2cuda_temp_436 = true;
                            }
                            (*(csharp2cuda_temp_435) = csharp2cuda_temp_436);
                        }
#line 938 "VectorModule.cs"
                        int* csharp2cuda_temp_429 = &(index);
#line 938 "VectorModule.cs"
                        int csharp2cuda_temp_430 = *(csharp2cuda_temp_429);
                        (*(csharp2cuda_temp_429) = csharp2cuda_i32_add(csharp2cuda_temp_430, threads));
                    }
                }
#line 951 "VectorModule.cs"
                int lane = csharp2cuda_i32_rem(threadIdx.x, 32);
#line 952 "VectorModule.cs"
                if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(threadIdx.x, lane), 32)) <= (blockDim.x)))
#line 953 "VectorModule.cs"
                {
#line 954 "VectorModule.cs"
                    int csharp2cuda_temp_437;
#line 954 "VectorModule.cs"
                    if (((opcode) == (55)))
                    {
#line 954 "VectorModule.cs"
                        csharp2cuda_temp_437 = local_count;
                    }
                    else
                    {
#line 954 "VectorModule.cs"
                        int csharp2cuda_temp_438;
#line 954 "VectorModule.cs"
                        if (((opcode) == (50)))
                        {
#line 954 "VectorModule.cs"
                            int csharp2cuda_temp_439;
#line 954 "VectorModule.cs"
                            if (local_all)
                            {
#line 954 "VectorModule.cs"
                                csharp2cuda_temp_439 = 1;
                            }
                            else
                            {
#line 954 "VectorModule.cs"
                                csharp2cuda_temp_439 = 0;
                            }
#line 954 "VectorModule.cs"
                            csharp2cuda_temp_438 = csharp2cuda_temp_439;
                        }
                        else
                        {
#line 954 "VectorModule.cs"
                            int csharp2cuda_temp_440;
#line 954 "VectorModule.cs"
                            if (local_any)
                            {
#line 954 "VectorModule.cs"
                                csharp2cuda_temp_440 = 1;
                            }
                            else
                            {
#line 954 "VectorModule.cs"
                                csharp2cuda_temp_440 = 0;
                            }
#line 954 "VectorModule.cs"
                            csharp2cuda_temp_438 = csharp2cuda_temp_440;
                        }
#line 954 "VectorModule.cs"
                        csharp2cuda_temp_437 = csharp2cuda_temp_438;
                    }
#line 954 "VectorModule.cs"
                    int combined = csharp2cuda_temp_437;
#line 955 "VectorModule.cs"
                    {
#line 955 "VectorModule.cs"
                        int offset = 16;
                        while (true)
                        {
                            if (!(((offset) > (0))))
                                break;
#line 956 "VectorModule.cs"
                            {
#line 957 "VectorModule.cs"
                                int other = __shfl_down_sync(4294967295u, combined, ((unsigned int)(offset)), 32);
#line 958 "VectorModule.cs"
#line 958 "VectorModule.cs"
                                int* csharp2cuda_temp_443 = &(combined);
#line 958 "VectorModule.cs"
                                int csharp2cuda_temp_444;
#line 958 "VectorModule.cs"
                                if (((opcode) == (55)))
                                {
#line 958 "VectorModule.cs"
                                    csharp2cuda_temp_444 = csharp2cuda_i32_add(combined, other);
                                }
                                else
                                {
#line 958 "VectorModule.cs"
                                    int csharp2cuda_temp_445;
#line 958 "VectorModule.cs"
                                    if (((opcode) == (50)))
                                    {
#line 958 "VectorModule.cs"
                                        csharp2cuda_temp_445 = csharp2cuda_i32_and(combined, other);
                                    }
                                    else
                                    {
#line 958 "VectorModule.cs"
                                        csharp2cuda_temp_445 = csharp2cuda_i32_or(combined, other);
                                    }
#line 958 "VectorModule.cs"
                                    csharp2cuda_temp_444 = csharp2cuda_temp_445;
                                }
                                (*(csharp2cuda_temp_443) = csharp2cuda_temp_444);
                            }
#line 955 "VectorModule.cs"
                            int* csharp2cuda_temp_441 = &(offset);
#line 955 "VectorModule.cs"
                            int csharp2cuda_temp_442 = *(csharp2cuda_temp_441);
                            (*(csharp2cuda_temp_441) = csharp2cuda_i32_div(csharp2cuda_temp_442, 2));
                        }
                    }
#line 960 "VectorModule.cs"
#line 960 "VectorModule.cs"
                    int* csharp2cuda_temp_446 = &(local_count);
#line 960 "VectorModule.cs"
                    int csharp2cuda_temp_447;
#line 960 "VectorModule.cs"
                    if (((lane) == (0)))
                    {
#line 960 "VectorModule.cs"
                        csharp2cuda_temp_447 = combined;
                    }
                    else
                    {
#line 960 "VectorModule.cs"
                        csharp2cuda_temp_447 = 0;
                    }
                    (*(csharp2cuda_temp_446) = csharp2cuda_temp_447);
#line 961 "VectorModule.cs"
#line 961 "VectorModule.cs"
                    bool* csharp2cuda_temp_448 = &(local_all);
#line 961 "VectorModule.cs"
                    bool csharp2cuda_temp_449;
#line 961 "VectorModule.cs"
                    if (!(((lane) != (0))))
                    {
#line 961 "VectorModule.cs"
                        csharp2cuda_temp_449 = ((combined) != (0));
                    }
                    else
                    {
#line 961 "VectorModule.cs"
                        csharp2cuda_temp_449 = true;
                    }
                    (*(csharp2cuda_temp_448) = csharp2cuda_temp_449);
#line 962 "VectorModule.cs"
#line 962 "VectorModule.cs"
                    bool* csharp2cuda_temp_450 = &(local_any);
#line 962 "VectorModule.cs"
                    bool csharp2cuda_temp_451;
#line 962 "VectorModule.cs"
                    if (((lane) == (0)))
                    {
#line 962 "VectorModule.cs"
                        csharp2cuda_temp_451 = ((combined) != (0));
                    }
                    else
                    {
#line 962 "VectorModule.cs"
                        csharp2cuda_temp_451 = false;
                    }
                    (*(csharp2cuda_temp_450) = csharp2cuda_temp_451);
                }
#line 964 "VectorModule.cs"
#line 964 "VectorModule.cs"
                bool csharp2cuda_temp_452;
#line 964 "VectorModule.cs"
                if (((opcode) == (55)))
                {
#line 964 "VectorModule.cs"
                    csharp2cuda_temp_452 = ((local_count) != (0));
                }
                else
                {
#line 964 "VectorModule.cs"
                    csharp2cuda_temp_452 = false;
                }
                if (csharp2cuda_temp_452)
                {
#line 965 "VectorModule.cs"
                    atomicAdd(&((output)->boolean_value), local_count);
                }
                else
                {
#line 966 "VectorModule.cs"
#line 966 "VectorModule.cs"
                    bool csharp2cuda_temp_453;
#line 966 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 966 "VectorModule.cs"
                        csharp2cuda_temp_453 = (!(local_all));
                    }
                    else
                    {
#line 966 "VectorModule.cs"
                        csharp2cuda_temp_453 = false;
                    }
                    if (csharp2cuda_temp_453)
                    {
#line 967 "VectorModule.cs"
                        atomicExch(&((output)->boolean_value), 0);
                    }
                    else
                    {
#line 968 "VectorModule.cs"
#line 968 "VectorModule.cs"
                        bool csharp2cuda_temp_454;
#line 968 "VectorModule.cs"
                        if (((opcode) == (52)))
                        {
#line 968 "VectorModule.cs"
                            csharp2cuda_temp_454 = local_any;
                        }
                        else
                        {
#line 968 "VectorModule.cs"
                            csharp2cuda_temp_454 = false;
                        }
                        if (csharp2cuda_temp_454)
                        {
#line 969 "VectorModule.cs"
                            atomicExch(&((output)->boolean_value), 1);
                        }
                    }
                }
#line 970 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 971 "VectorModule.cs"
#line 971 "VectorModule.cs"
                bool csharp2cuda_temp_455;
#line 971 "VectorModule.cs"
                if (!(((phase) == (0))))
                {
#line 971 "VectorModule.cs"
                    csharp2cuda_temp_455 = ((phase) == (3));
                }
                else
                {
#line 971 "VectorModule.cs"
                    csharp2cuda_temp_455 = true;
                }
#line 971 "VectorModule.cs"
                bool csharp2cuda_temp_456;
#line 971 "VectorModule.cs"
                if (csharp2cuda_temp_455)
                {
#line 971 "VectorModule.cs"
                    csharp2cuda_temp_456 = ((threadIdx.x) == (0));
                }
                else
                {
#line 971 "VectorModule.cs"
                    csharp2cuda_temp_456 = false;
                }
#line 971 "VectorModule.cs"
                bool csharp2cuda_temp_457;
#line 971 "VectorModule.cs"
                if (csharp2cuda_temp_456)
                {
#line 971 "VectorModule.cs"
                    csharp2cuda_temp_457 = ((opcode) == (55));
                }
                else
                {
#line 971 "VectorModule.cs"
                    csharp2cuda_temp_457 = false;
                }
                if (csharp2cuda_temp_457)
#line 972 "VectorModule.cs"
                {
#line 973 "VectorModule.cs"
#line 973 "VectorModule.cs"
                    float* csharp2cuda_temp_458 = &((output)->scalar_value);
#line 973 "VectorModule.cs"
                    int csharp2cuda_temp_459 = (output)->boolean_value;
                    (*(csharp2cuda_temp_458) = ((float)(csharp2cuda_temp_459)));
#line 974 "VectorModule.cs"
#line 974 "VectorModule.cs"
                    int* csharp2cuda_temp_460 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_460) = 0);
                }
#line 976 "VectorModule.cs"
                break;
            }
#line 978 "VectorModule.cs"
        case 51:
        case 54:
        case 57:
#line 981 "VectorModule.cs"
            if (((thread) == (0)))
#line 982 "VectorModule.cs"
            {
#line 983 "VectorModule.cs"
#line 983 "VectorModule.cs"
                int csharp2cuda_temp_461 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_461);
#line 984 "VectorModule.cs"
#line 984 "VectorModule.cs"
                int csharp2cuda_temp_462 = (first)->count;
#line 984 "VectorModule.cs"
                int csharp2cuda_temp_463 = (second)->count;
                if (((csharp2cuda_temp_462) != (csharp2cuda_temp_463)))
                {
#line 984 "VectorModule.cs"
#line 984 "VectorModule.cs"
                    int* csharp2cuda_temp_464 = &((output)->valid);
                    (*(csharp2cuda_temp_464) = 0);
                }
            }
#line 986 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 987 "VectorModule.cs"
            {
#line 987 "VectorModule.cs"
                bool csharp2cuda_temp_465 = (output)->valid;
#line 987 "VectorModule.cs"
                int csharp2cuda_temp_466;
#line 987 "VectorModule.cs"
                if (csharp2cuda_temp_465)
                {
#line 987 "VectorModule.cs"
                    csharp2cuda_temp_466 = row;
                }
                else
                {
#line 987 "VectorModule.cs"
                    csharp2cuda_temp_466 = 2147483647;
                }
#line 987 "VectorModule.cs"
                int index = csharp2cuda_temp_466;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 988 "VectorModule.cs"
#line 988 "VectorModule.cs"
                    int* csharp2cuda_temp_469 = &((boolean_result)[index]);
#line 988 "VectorModule.cs"
                    bool csharp2cuda_temp_470;
#line 988 "VectorModule.cs"
                    if (((opcode) == (51)))
                    {
#line 988 "VectorModule.cs"
                        bool csharp2cuda_temp_471 = (boolean_a)[index];
#line 988 "VectorModule.cs"
                        bool csharp2cuda_temp_472;
#line 988 "VectorModule.cs"
                        if (csharp2cuda_temp_471)
                        {
#line 988 "VectorModule.cs"
                            csharp2cuda_temp_472 = (boolean_b)[index];
                        }
                        else
                        {
#line 988 "VectorModule.cs"
                            csharp2cuda_temp_472 = false;
                        }
#line 988 "VectorModule.cs"
                        csharp2cuda_temp_470 = csharp2cuda_temp_472;
                    }
                    else
                    {
#line 989 "VectorModule.cs"
                        bool csharp2cuda_temp_473;
#line 989 "VectorModule.cs"
                        if (((opcode) == (54)))
                        {
#line 989 "VectorModule.cs"
                            bool csharp2cuda_temp_474 = (boolean_a)[index];
#line 989 "VectorModule.cs"
                            bool csharp2cuda_temp_475;
#line 989 "VectorModule.cs"
                            if (!(csharp2cuda_temp_474))
                            {
#line 989 "VectorModule.cs"
                                csharp2cuda_temp_475 = (boolean_b)[index];
                            }
                            else
                            {
#line 989 "VectorModule.cs"
                                csharp2cuda_temp_475 = true;
                            }
#line 989 "VectorModule.cs"
                            csharp2cuda_temp_473 = csharp2cuda_temp_475;
                        }
                        else
                        {
#line 990 "VectorModule.cs"
                            int csharp2cuda_temp_476 = (boolean_a)[index];
#line 990 "VectorModule.cs"
                            int csharp2cuda_temp_477 = (boolean_b)[index];
#line 989 "VectorModule.cs"
                            csharp2cuda_temp_473 = ((csharp2cuda_temp_476) != (csharp2cuda_temp_477));
                        }
#line 988 "VectorModule.cs"
                        csharp2cuda_temp_470 = csharp2cuda_temp_473;
                    }
                    (*(csharp2cuda_temp_469) = csharp2cuda_temp_470);
#line 987 "VectorModule.cs"
                    int* csharp2cuda_temp_467 = &(index);
#line 987 "VectorModule.cs"
                    int csharp2cuda_temp_468 = *(csharp2cuda_temp_467);
                    (*(csharp2cuda_temp_467) = csharp2cuda_i32_add(csharp2cuda_temp_468, threads));
                }
            }
#line 991 "VectorModule.cs"
            break;
#line 992 "VectorModule.cs"
        case 53:
#line 993 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 993 "VectorModule.cs"
#line 993 "VectorModule.cs"
                int csharp2cuda_temp_478 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_478);
            }
#line 994 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 995 "VectorModule.cs"
            {
#line 995 "VectorModule.cs"
                bool csharp2cuda_temp_479 = (output)->valid;
#line 995 "VectorModule.cs"
                int csharp2cuda_temp_480;
#line 995 "VectorModule.cs"
                if (csharp2cuda_temp_479)
                {
#line 995 "VectorModule.cs"
                    csharp2cuda_temp_480 = row;
                }
                else
                {
#line 995 "VectorModule.cs"
                    csharp2cuda_temp_480 = 2147483647;
                }
#line 995 "VectorModule.cs"
                int index = csharp2cuda_temp_480;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 996 "VectorModule.cs"
#line 996 "VectorModule.cs"
                    int* csharp2cuda_temp_483 = &((boolean_result)[index]);
#line 996 "VectorModule.cs"
                    bool csharp2cuda_temp_484 = (boolean_a)[index];
                    (*(csharp2cuda_temp_483) = (!(csharp2cuda_temp_484)));
#line 995 "VectorModule.cs"
                    int* csharp2cuda_temp_481 = &(index);
#line 995 "VectorModule.cs"
                    int csharp2cuda_temp_482 = *(csharp2cuda_temp_481);
                    (*(csharp2cuda_temp_481) = csharp2cuda_i32_add(csharp2cuda_temp_482, threads));
                }
            }
#line 997 "VectorModule.cs"
            break;
#line 998 "VectorModule.cs"
        case 56:
#line 999 "VectorModule.cs"
            if (((thread) == (0)))
#line 1000 "VectorModule.cs"
            {
#line 1001 "VectorModule.cs"
                int count = 0;
#line 1002 "VectorModule.cs"
                {
#line 1002 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1002 "VectorModule.cs"
                        int csharp2cuda_temp_486 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_486))))
                            break;
#line 1003 "VectorModule.cs"
                        if ((boolean_a)[index])
                        {
#line 1003 "VectorModule.cs"
#line 1003 "VectorModule.cs"
                            int* csharp2cuda_temp_487 = &(count);
#line 1003 "VectorModule.cs"
                            int csharp2cuda_temp_488 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_487));
#line 1003 "VectorModule.cs"
                            float* csharp2cuda_temp_489 = &((result)[csharp2cuda_temp_488]);
                            (*(csharp2cuda_temp_489) = ((float)(index)));
                        }
#line 1002 "VectorModule.cs"
                        int* csharp2cuda_temp_485 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_485));
                    }
                }
#line 1004 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 1006 "VectorModule.cs"
            break;
#line 1007 "VectorModule.cs"
        default:
#line 1008 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 1008 "VectorModule.cs"
#line 1008 "VectorModule.cs"
                int* csharp2cuda_temp_490 = &((output)->valid);
                (*(csharp2cuda_temp_490) = 0);
            }
#line 1009 "VectorModule.cs"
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