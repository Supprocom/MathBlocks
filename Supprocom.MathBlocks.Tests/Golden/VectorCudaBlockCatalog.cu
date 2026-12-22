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

#line 117 "VectorModule.cs"
__device__ float mathblocks_compensated_absolute_sum(const float* values, int count);

#line 97 "VectorModule.cs"
__device__ float mathblocks_compensated_product_sum(
    const float* first,
    const float* second,
    int count);

#line 80 "VectorModule.cs"
__device__ float mathblocks_compensated_sum(const float* values, int count);

#line 271 "VectorModule.cs"
__device__ void mathblocks_copy_and_sort(
    const MathBlockSlot* input,
    MathBlockSlot* output);

#line 57 "VectorModule.cs"
__device__ float mathblocks_maximum(float first, float second);

#line 43 "VectorModule.cs"
__device__ float mathblocks_minimum(float first, float second);

#line 71 "VectorModule.cs"
__device__ bool mathblocks_nonnegative_integer(float value, int* result);

#line 304 "VectorModule.cs"
__device__ float mathblocks_quantile(
    const MathBlockSlot* input,
    MathBlockSlot* output,
    float probability);

#line 285 "VectorModule.cs"
__device__ float mathblocks_quantile_values(
    const float* values,
    int count,
    float* sorted,
    float probability);

#line 136 "VectorModule.cs"
__device__ bool mathblocks_result_fits(MathBlockSlot* output, long long count);

#line 144 "VectorModule.cs"
__device__ bool mathblocks_set_vector_shape(MathBlockSlot* output, int count);

#line 213 "VectorModule.cs"
__device__ void mathblocks_sort_copy_values(
    const float* source,
    int count,
    float* sorted);

#line 234 "VectorModule.cs"
__device__ void mathblocks_stable_index_order(const float* keys, int count, int* order, int* buffer);

#line 163 "VectorModule.cs"
__device__ float* mathblocks_stable_merge_sort(float* values, float* buffer, int count, bool descending);

#line 196 "VectorModule.cs"
__device__ void mathblocks_stable_sort_into(
    const float* values,
    int count,
    float* result,
    float* buffer,
    bool descending);

#line 346 "VectorModule.cs"
__device__ bool mathblocks_vector_arg_extreme_value(
    const float* values,
    int count,
    bool maximum,
    float* value);

#line 399 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 323 "VectorModule.cs"
__device__ bool mathblocks_vector_geometric_mean_value(
    const float* values,
    int count,
    float* logarithms,
    float* value);

#line 363 "VectorModule.cs"
__device__ float mathblocks_vector_rank_at(
    const float* values,
    int count,
    int position);

#line 379 "VectorModule.cs"
__device__ void mathblocks_vector_standardize_moments(
    const float* values,
    int count,
    float* mean,
    float* deviation);

#line 117 "VectorModule.cs"
__device__ float mathblocks_compensated_absolute_sum(const float* values, int count)
#line 119 "VectorModule.cs"
{
#line 120 "VectorModule.cs"
    float sum = 0.0f;
#line 121 "VectorModule.cs"
    float correction = 0.0f;
#line 122 "VectorModule.cs"
    {
#line 122 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 123 "VectorModule.cs"
            {
#line 124 "VectorModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 124 "VectorModule.cs"
                float value = fabsf(csharp2cuda_temp_1);
#line 125 "VectorModule.cs"
                float next = __fadd_rn(sum, value);
#line 126 "VectorModule.cs"
#line 126 "VectorModule.cs"
                float* csharp2cuda_temp_2 = &(correction);
#line 126 "VectorModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 126 "VectorModule.cs"
                float csharp2cuda_temp_4;
#line 126 "VectorModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
                {
#line 126 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(sum, next), value);
                }
                else
                {
#line 126 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 129 "VectorModule.cs"
#line 129 "VectorModule.cs"
                float* csharp2cuda_temp_5 = &(sum);
                (*(csharp2cuda_temp_5) = next);
            }
#line 122 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 131 "VectorModule.cs"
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

#line 271 "VectorModule.cs"
__device__ void mathblocks_copy_and_sort(
    const MathBlockSlot* input,
    MathBlockSlot* output)
#line 275 "VectorModule.cs"
{
#line 276 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_0 = (output)->scratch_pointer;
#line 276 "VectorModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_0));
#line 277 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_1 = (input)->data_pointer;
#line 277 "VectorModule.cs"
    const float* source = ((float*)(csharp2cuda_temp_1));
#line 278 "VectorModule.cs"
#line 278 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_2 = (output)->data_pointer;
    if (((csharp2cuda_temp_2) != (((unsigned long long)(0)))))
    {
#line 279 "VectorModule.cs"
#line 279 "VectorModule.cs"
        int csharp2cuda_temp_3 = (input)->count;
#line 279 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_4 = (output)->data_pointer;
        mathblocks_stable_sort_into(source, csharp2cuda_temp_3, ((float*)(csharp2cuda_temp_4)), scratch, false);
    }
    else
    {
#line 281 "VectorModule.cs"
#line 281 "VectorModule.cs"
        int csharp2cuda_temp_5 = (input)->count;
#line 281 "VectorModule.cs"
        int csharp2cuda_temp_6 = (input)->count;
        mathblocks_stable_sort_into(source, csharp2cuda_temp_5, scratch, csharp2cuda_pointer_add(scratch, csharp2cuda_temp_6), false);
    }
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

#line 304 "VectorModule.cs"
__device__ float mathblocks_quantile(
    const MathBlockSlot* input,
    MathBlockSlot* output,
    float probability)
#line 309 "VectorModule.cs"
{
#line 310 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_0 = (output)->scratch_pointer;
#line 310 "VectorModule.cs"
    float* sorted = ((float*)(csharp2cuda_temp_0));
#line 311 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_1 = (input)->data_pointer;
#line 311 "VectorModule.cs"
    const float* source = ((float*)(csharp2cuda_temp_1));
#line 312 "VectorModule.cs"
    int count = (input)->count;
#line 313 "VectorModule.cs"
    mathblocks_stable_sort_into(source, count, sorted, csharp2cuda_pointer_add(sorted, count), false);
#line 314 "VectorModule.cs"
    if (((count) == (1)))
    {
#line 315 "VectorModule.cs"
        return (sorted)[0];
    }
#line 316 "VectorModule.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(count, 1))));
#line 317 "VectorModule.cs"
    int lower = csharp2cuda_f64_to_i32(floorf(position));
#line 318 "VectorModule.cs"
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
#line 319 "VectorModule.cs"
    float weight = __fsub_rn(position, ((float)(lower)));
#line 320 "VectorModule.cs"
#line 320 "VectorModule.cs"
    float csharp2cuda_temp_2 = (sorted)[lower];
#line 320 "VectorModule.cs"
    float csharp2cuda_temp_3 = (sorted)[upper];
    return __fadd_rn(__fmul_rn(csharp2cuda_temp_2, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_3, weight));
}

#line 285 "VectorModule.cs"
__device__ float mathblocks_quantile_values(
    const float* values,
    int count,
    float* sorted,
    float probability)
#line 291 "VectorModule.cs"
{
#line 292 "VectorModule.cs"
    mathblocks_sort_copy_values(values, count, sorted);
#line 293 "VectorModule.cs"
    if (((count) == (1)))
    {
#line 294 "VectorModule.cs"
        return (sorted)[0];
    }
#line 295 "VectorModule.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(count, 1))));
#line 296 "VectorModule.cs"
    int lower = csharp2cuda_f64_to_i32(floorf(position));
#line 297 "VectorModule.cs"
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
#line 298 "VectorModule.cs"
    float weight = __fsub_rn(position, ((float)(lower)));
#line 299 "VectorModule.cs"
#line 299 "VectorModule.cs"
    float csharp2cuda_temp_0 = (sorted)[lower];
#line 299 "VectorModule.cs"
    float csharp2cuda_temp_1 = (sorted)[upper];
    return __fadd_rn(__fmul_rn(csharp2cuda_temp_0, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_1, weight));
}

#line 136 "VectorModule.cs"
__device__ bool mathblocks_result_fits(MathBlockSlot* output, long long count)
#line 138 "VectorModule.cs"
{
#line 139 "VectorModule.cs"
#line 139 "VectorModule.cs"
    bool csharp2cuda_temp_0;
#line 139 "VectorModule.cs"
    if (((count) >= (((long long)(0)))))
    {
#line 139 "VectorModule.cs"
        int csharp2cuda_temp_1 = (output)->capacity;
#line 139 "VectorModule.cs"
        csharp2cuda_temp_0 = ((count) <= (((long long)(csharp2cuda_temp_1))));
    }
    else
    {
#line 139 "VectorModule.cs"
        csharp2cuda_temp_0 = false;
    }
    return csharp2cuda_temp_0;
}

#line 144 "VectorModule.cs"
__device__ bool mathblocks_set_vector_shape(MathBlockSlot* output, int count)
#line 146 "VectorModule.cs"
{
#line 147 "VectorModule.cs"
    bool fits = mathblocks_result_fits(output, ((long long)(count)));
#line 148 "VectorModule.cs"
    if (((threadIdx.x) == (0)))
#line 149 "VectorModule.cs"
    {
#line 150 "VectorModule.cs"
#line 150 "VectorModule.cs"
        int* csharp2cuda_temp_0 = &((output)->rows);
        (*(csharp2cuda_temp_0) = count);
#line 151 "VectorModule.cs"
#line 151 "VectorModule.cs"
        int* csharp2cuda_temp_1 = &((output)->count);
        (*(csharp2cuda_temp_1) = count);
#line 152 "VectorModule.cs"
        if ((!(fits)))
        {
#line 153 "VectorModule.cs"
#line 153 "VectorModule.cs"
            int* csharp2cuda_temp_2 = &((output)->valid);
            (*(csharp2cuda_temp_2) = 0);
        }
    }
#line 155 "VectorModule.cs"
    return fits;
}

#line 213 "VectorModule.cs"
__device__ void mathblocks_sort_copy_values(
    const float* source,
    int count,
    float* sorted)
#line 218 "VectorModule.cs"
{
#line 219 "VectorModule.cs"
    {
#line 219 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 220 "VectorModule.cs"
            {
#line 221 "VectorModule.cs"
                float value = (source)[index];
#line 222 "VectorModule.cs"
                int position = index;
#line 223 "VectorModule.cs"
                while (true)
                {
#line 223 "VectorModule.cs"
                    bool csharp2cuda_temp_1;
#line 223 "VectorModule.cs"
                    if (((position) > (0)))
                    {
#line 223 "VectorModule.cs"
                        float csharp2cuda_temp_2 = (sorted)[csharp2cuda_i32_sub(position, 1)];
#line 223 "VectorModule.cs"
                        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) > (value));
                    }
                    else
                    {
#line 223 "VectorModule.cs"
                        csharp2cuda_temp_1 = false;
                    }
                    if (!(csharp2cuda_temp_1))
                        break;
#line 224 "VectorModule.cs"
                    {
#line 225 "VectorModule.cs"
#line 225 "VectorModule.cs"
                        float* csharp2cuda_temp_3 = &((sorted)[position]);
#line 225 "VectorModule.cs"
                        float csharp2cuda_temp_4 = (sorted)[csharp2cuda_i32_sub(position, 1)];
                        (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 226 "VectorModule.cs"
#line 226 "VectorModule.cs"
                        int* csharp2cuda_temp_5 = &(position);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
                    }
                }
#line 228 "VectorModule.cs"
#line 228 "VectorModule.cs"
                float* csharp2cuda_temp_6 = &((sorted)[position]);
                (*(csharp2cuda_temp_6) = value);
            }
#line 219 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 234 "VectorModule.cs"
__device__ void mathblocks_stable_index_order(const float* keys, int count, int* order, int* buffer)
#line 236 "VectorModule.cs"
{
#line 237 "VectorModule.cs"
    {
#line 237 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 238 "VectorModule.cs"
#line 238 "VectorModule.cs"
            int* csharp2cuda_temp_1 = &((order)[index]);
            (*(csharp2cuda_temp_1) = index);
#line 237 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 239 "VectorModule.cs"
    int* source = order;
#line 240 "VectorModule.cs"
    int* target = buffer;
#line 241 "VectorModule.cs"
    {
#line 241 "VectorModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 242 "VectorModule.cs"
            {
#line 243 "VectorModule.cs"
                {
#line 243 "VectorModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 244 "VectorModule.cs"
                        {
#line 245 "VectorModule.cs"
                            int csharp2cuda_temp_6;
#line 245 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 245 "VectorModule.cs"
                                csharp2cuda_temp_6 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 245 "VectorModule.cs"
                                csharp2cuda_temp_6 = count;
                            }
#line 245 "VectorModule.cs"
                            int middle = csharp2cuda_temp_6;
#line 246 "VectorModule.cs"
                            int csharp2cuda_temp_7;
#line 246 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 246 "VectorModule.cs"
                                csharp2cuda_temp_7 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 246 "VectorModule.cs"
                                csharp2cuda_temp_7 = count;
                            }
#line 246 "VectorModule.cs"
                            int end = csharp2cuda_temp_7;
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
                                bool csharp2cuda_temp_8;
#line 250 "VectorModule.cs"
                                if (((left) < (middle)))
                                {
#line 250 "VectorModule.cs"
                                    csharp2cuda_temp_8 = ((right) < (end));
                                }
                                else
                                {
#line 250 "VectorModule.cs"
                                    csharp2cuda_temp_8 = false;
                                }
                                if (!(csharp2cuda_temp_8))
                                    break;
#line 251 "VectorModule.cs"
                                {
#line 252 "VectorModule.cs"
                                    int csharp2cuda_temp_9 = (source)[right];
#line 252 "VectorModule.cs"
                                    float csharp2cuda_temp_10 = (keys)[csharp2cuda_temp_9];
#line 252 "VectorModule.cs"
                                    int csharp2cuda_temp_11 = (source)[left];
#line 252 "VectorModule.cs"
                                    float csharp2cuda_temp_12 = (keys)[csharp2cuda_temp_11];
#line 252 "VectorModule.cs"
                                    bool take_right = ((csharp2cuda_temp_10) < (csharp2cuda_temp_12));
#line 253 "VectorModule.cs"
#line 253 "VectorModule.cs"
                                    int* csharp2cuda_temp_13 = &(position);
#line 253 "VectorModule.cs"
                                    int csharp2cuda_temp_14 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
#line 253 "VectorModule.cs"
                                    int* csharp2cuda_temp_15 = &((target)[csharp2cuda_temp_14]);
#line 253 "VectorModule.cs"
                                    int csharp2cuda_temp_16;
#line 253 "VectorModule.cs"
                                    if (take_right)
                                    {
#line 253 "VectorModule.cs"
                                        int* csharp2cuda_temp_17 = &(right);
#line 253 "VectorModule.cs"
                                        int csharp2cuda_temp_18 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_17));
#line 253 "VectorModule.cs"
                                        csharp2cuda_temp_16 = (source)[csharp2cuda_temp_18];
                                    }
                                    else
                                    {
#line 253 "VectorModule.cs"
                                        int* csharp2cuda_temp_19 = &(left);
#line 253 "VectorModule.cs"
                                        int csharp2cuda_temp_20 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_19));
#line 253 "VectorModule.cs"
                                        csharp2cuda_temp_16 = (source)[csharp2cuda_temp_20];
                                    }
                                    (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
                                }
                            }
#line 255 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 256 "VectorModule.cs"
#line 256 "VectorModule.cs"
                                int* csharp2cuda_temp_21 = &(position);
#line 256 "VectorModule.cs"
                                int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 256 "VectorModule.cs"
                                int* csharp2cuda_temp_23 = &((target)[csharp2cuda_temp_22]);
#line 256 "VectorModule.cs"
                                int* csharp2cuda_temp_24 = &(left);
#line 256 "VectorModule.cs"
                                int csharp2cuda_temp_25 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
#line 256 "VectorModule.cs"
                                int csharp2cuda_temp_26 = (source)[csharp2cuda_temp_25];
                                (*(csharp2cuda_temp_23) = csharp2cuda_temp_26);
                            }
#line 257 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 258 "VectorModule.cs"
#line 258 "VectorModule.cs"
                                int* csharp2cuda_temp_27 = &(position);
#line 258 "VectorModule.cs"
                                int csharp2cuda_temp_28 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 258 "VectorModule.cs"
                                int* csharp2cuda_temp_29 = &((target)[csharp2cuda_temp_28]);
#line 258 "VectorModule.cs"
                                int* csharp2cuda_temp_30 = &(right);
#line 258 "VectorModule.cs"
                                int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 258 "VectorModule.cs"
                                int csharp2cuda_temp_32 = (source)[csharp2cuda_temp_31];
                                (*(csharp2cuda_temp_29) = csharp2cuda_temp_32);
                            }
                        }
#line 243 "VectorModule.cs"
                        int* csharp2cuda_temp_4 = &(start);
#line 243 "VectorModule.cs"
                        int csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
                        (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(csharp2cuda_temp_5, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 260 "VectorModule.cs"
                int* sorted = target;
#line 261 "VectorModule.cs"
#line 261 "VectorModule.cs"
                int** csharp2cuda_temp_33 = &(target);
                (*(csharp2cuda_temp_33) = source);
#line 262 "VectorModule.cs"
#line 262 "VectorModule.cs"
                int** csharp2cuda_temp_34 = &(source);
                (*(csharp2cuda_temp_34) = sorted);
            }
#line 241 "VectorModule.cs"
            int* csharp2cuda_temp_2 = &(width);
#line 241 "VectorModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, width));
        }
    }
#line 264 "VectorModule.cs"
    if (((((void*)(source))) != (((void*)(order)))))
    {
#line 265 "VectorModule.cs"
        {
#line 265 "VectorModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 266 "VectorModule.cs"
#line 266 "VectorModule.cs"
                int* csharp2cuda_temp_36 = &((order)[index]);
#line 266 "VectorModule.cs"
                int csharp2cuda_temp_37 = (source)[index];
                (*(csharp2cuda_temp_36) = csharp2cuda_temp_37);
#line 265 "VectorModule.cs"
                int* csharp2cuda_temp_35 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
            }
        }
    }
}

#line 163 "VectorModule.cs"
__device__ float* mathblocks_stable_merge_sort(float* values, float* buffer, int count, bool descending)
#line 165 "VectorModule.cs"
{
#line 166 "VectorModule.cs"
    float* source = values;
#line 167 "VectorModule.cs"
    float* target = buffer;
#line 168 "VectorModule.cs"
    {
#line 168 "VectorModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 169 "VectorModule.cs"
            {
#line 170 "VectorModule.cs"
                {
#line 170 "VectorModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 171 "VectorModule.cs"
                        {
#line 172 "VectorModule.cs"
                            int csharp2cuda_temp_4;
#line 172 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 172 "VectorModule.cs"
                                csharp2cuda_temp_4 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 172 "VectorModule.cs"
                                csharp2cuda_temp_4 = count;
                            }
#line 172 "VectorModule.cs"
                            int middle = csharp2cuda_temp_4;
#line 173 "VectorModule.cs"
                            int csharp2cuda_temp_5;
#line 173 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 173 "VectorModule.cs"
                                csharp2cuda_temp_5 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 173 "VectorModule.cs"
                                csharp2cuda_temp_5 = count;
                            }
#line 173 "VectorModule.cs"
                            int end = csharp2cuda_temp_5;
#line 174 "VectorModule.cs"
                            int left = start;
#line 175 "VectorModule.cs"
                            int right = middle;
#line 176 "VectorModule.cs"
                            int position = start;
#line 177 "VectorModule.cs"
                            while (true)
                            {
#line 177 "VectorModule.cs"
                                bool csharp2cuda_temp_6;
#line 177 "VectorModule.cs"
                                if (((left) < (middle)))
                                {
#line 177 "VectorModule.cs"
                                    csharp2cuda_temp_6 = ((right) < (end));
                                }
                                else
                                {
#line 177 "VectorModule.cs"
                                    csharp2cuda_temp_6 = false;
                                }
                                if (!(csharp2cuda_temp_6))
                                    break;
#line 178 "VectorModule.cs"
                                {
#line 179 "VectorModule.cs"
                                    bool csharp2cuda_temp_7;
#line 179 "VectorModule.cs"
                                    if (descending)
                                    {
#line 179 "VectorModule.cs"
                                        float csharp2cuda_temp_8 = (source)[right];
#line 179 "VectorModule.cs"
                                        float csharp2cuda_temp_9 = (source)[left];
#line 179 "VectorModule.cs"
                                        csharp2cuda_temp_7 = ((csharp2cuda_temp_8) > (csharp2cuda_temp_9));
                                    }
                                    else
                                    {
#line 179 "VectorModule.cs"
                                        float csharp2cuda_temp_10 = (source)[right];
#line 179 "VectorModule.cs"
                                        float csharp2cuda_temp_11 = (source)[left];
#line 179 "VectorModule.cs"
                                        csharp2cuda_temp_7 = ((csharp2cuda_temp_10) < (csharp2cuda_temp_11));
                                    }
#line 179 "VectorModule.cs"
                                    bool take_right = csharp2cuda_temp_7;
#line 180 "VectorModule.cs"
#line 180 "VectorModule.cs"
                                    int* csharp2cuda_temp_12 = &(position);
#line 180 "VectorModule.cs"
                                    int csharp2cuda_temp_13 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 180 "VectorModule.cs"
                                    float* csharp2cuda_temp_14 = &((target)[csharp2cuda_temp_13]);
#line 180 "VectorModule.cs"
                                    float csharp2cuda_temp_15;
#line 180 "VectorModule.cs"
                                    if (take_right)
                                    {
#line 180 "VectorModule.cs"
                                        int* csharp2cuda_temp_16 = &(right);
#line 180 "VectorModule.cs"
                                        int csharp2cuda_temp_17 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
#line 180 "VectorModule.cs"
                                        csharp2cuda_temp_15 = (source)[csharp2cuda_temp_17];
                                    }
                                    else
                                    {
#line 180 "VectorModule.cs"
                                        int* csharp2cuda_temp_18 = &(left);
#line 180 "VectorModule.cs"
                                        int csharp2cuda_temp_19 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
#line 180 "VectorModule.cs"
                                        csharp2cuda_temp_15 = (source)[csharp2cuda_temp_19];
                                    }
                                    (*(csharp2cuda_temp_14) = csharp2cuda_temp_15);
                                }
                            }
#line 182 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 183 "VectorModule.cs"
#line 183 "VectorModule.cs"
                                int* csharp2cuda_temp_20 = &(position);
#line 183 "VectorModule.cs"
                                int csharp2cuda_temp_21 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_20));
#line 183 "VectorModule.cs"
                                float* csharp2cuda_temp_22 = &((target)[csharp2cuda_temp_21]);
#line 183 "VectorModule.cs"
                                int* csharp2cuda_temp_23 = &(left);
#line 183 "VectorModule.cs"
                                int csharp2cuda_temp_24 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_23));
#line 183 "VectorModule.cs"
                                float csharp2cuda_temp_25 = (source)[csharp2cuda_temp_24];
                                (*(csharp2cuda_temp_22) = csharp2cuda_temp_25);
                            }
#line 184 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 185 "VectorModule.cs"
#line 185 "VectorModule.cs"
                                int* csharp2cuda_temp_26 = &(position);
#line 185 "VectorModule.cs"
                                int csharp2cuda_temp_27 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_26));
#line 185 "VectorModule.cs"
                                float* csharp2cuda_temp_28 = &((target)[csharp2cuda_temp_27]);
#line 185 "VectorModule.cs"
                                int* csharp2cuda_temp_29 = &(right);
#line 185 "VectorModule.cs"
                                int csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
#line 185 "VectorModule.cs"
                                float csharp2cuda_temp_31 = (source)[csharp2cuda_temp_30];
                                (*(csharp2cuda_temp_28) = csharp2cuda_temp_31);
                            }
                        }
#line 170 "VectorModule.cs"
                        int* csharp2cuda_temp_2 = &(start);
#line 170 "VectorModule.cs"
                        int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                        (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 187 "VectorModule.cs"
                float* sorted = target;
#line 188 "VectorModule.cs"
#line 188 "VectorModule.cs"
                float** csharp2cuda_temp_32 = &(target);
                (*(csharp2cuda_temp_32) = source);
#line 189 "VectorModule.cs"
#line 189 "VectorModule.cs"
                float** csharp2cuda_temp_33 = &(source);
                (*(csharp2cuda_temp_33) = sorted);
            }
#line 168 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(width);
#line 168 "VectorModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, width));
        }
    }
#line 191 "VectorModule.cs"
    return source;
}

#line 196 "VectorModule.cs"
__device__ void mathblocks_stable_sort_into(
    const float* values,
    int count,
    float* result,
    float* buffer,
    bool descending)
#line 203 "VectorModule.cs"
{
#line 204 "VectorModule.cs"
    {
#line 204 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 205 "VectorModule.cs"
#line 205 "VectorModule.cs"
            float* csharp2cuda_temp_1 = &((result)[index]);
#line 205 "VectorModule.cs"
            float csharp2cuda_temp_2 = (values)[index];
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 204 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 206 "VectorModule.cs"
    float* sorted = mathblocks_stable_merge_sort(result, buffer, count, descending);
#line 207 "VectorModule.cs"
    if (((((void*)(sorted))) != (((void*)(result)))))
    {
#line 208 "VectorModule.cs"
        {
#line 208 "VectorModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 209 "VectorModule.cs"
#line 209 "VectorModule.cs"
                float* csharp2cuda_temp_4 = &((result)[index]);
#line 209 "VectorModule.cs"
                float csharp2cuda_temp_5 = (sorted)[index];
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 208 "VectorModule.cs"
                int* csharp2cuda_temp_3 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
            }
        }
    }
}

#line 346 "VectorModule.cs"
__device__ bool mathblocks_vector_arg_extreme_value(
    const float* values,
    int count,
    bool maximum,
    float* value)
#line 352 "VectorModule.cs"
{
#line 353 "VectorModule.cs"
    if (((count) <= (0)))
    {
#line 354 "VectorModule.cs"
        return false;
    }
#line 355 "VectorModule.cs"
    int selected = 0;
#line 356 "VectorModule.cs"
    {
#line 356 "VectorModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 357 "VectorModule.cs"
#line 357 "VectorModule.cs"
            bool csharp2cuda_temp_1;
#line 357 "VectorModule.cs"
            if (maximum)
            {
#line 357 "VectorModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
#line 357 "VectorModule.cs"
                float csharp2cuda_temp_3 = (values)[selected];
#line 357 "VectorModule.cs"
                csharp2cuda_temp_1 = ((csharp2cuda_temp_2) > (csharp2cuda_temp_3));
            }
            else
            {
#line 357 "VectorModule.cs"
                float csharp2cuda_temp_4 = (values)[index];
#line 357 "VectorModule.cs"
                float csharp2cuda_temp_5 = (values)[selected];
#line 357 "VectorModule.cs"
                csharp2cuda_temp_1 = ((csharp2cuda_temp_4) < (csharp2cuda_temp_5));
            }
            if (csharp2cuda_temp_1)
            {
#line 357 "VectorModule.cs"
#line 357 "VectorModule.cs"
                int* csharp2cuda_temp_6 = &(selected);
                (*(csharp2cuda_temp_6) = index);
            }
#line 356 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 358 "VectorModule.cs"
#line 358 "VectorModule.cs"
    float* csharp2cuda_temp_7 = value;
    (*(csharp2cuda_temp_7) = ((float)(selected)));
#line 359 "VectorModule.cs"
    return true;
}

#line 399 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 405 "VectorModule.cs"
{
#line 406 "VectorModule.cs"
    int thread = threadIdx.x;
#line 407 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 407 "VectorModule.cs"
    if (((input_count) > (0)))
    {
#line 407 "VectorModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 407 "VectorModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 407 "VectorModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 408 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 408 "VectorModule.cs"
    if (((input_count) > (1)))
    {
#line 408 "VectorModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 408 "VectorModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 408 "VectorModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 409 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 409 "VectorModule.cs"
    if (((input_count) > (2)))
    {
#line 409 "VectorModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 409 "VectorModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 409 "VectorModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 411 "VectorModule.cs"
    if (((thread) == (0)))
#line 412 "VectorModule.cs"
    {
#line 413 "VectorModule.cs"
#line 413 "VectorModule.cs"
        float* csharp2cuda_temp_3 = &((output)->scalar_value);
        (*(csharp2cuda_temp_3) = 0.0f);
#line 414 "VectorModule.cs"
#line 414 "VectorModule.cs"
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
        (*(csharp2cuda_temp_4) = 0);
#line 415 "VectorModule.cs"
#line 415 "VectorModule.cs"
        int* csharp2cuda_temp_5 = &((output)->rows);
        (*(csharp2cuda_temp_5) = 0);
#line 416 "VectorModule.cs"
#line 416 "VectorModule.cs"
        int* csharp2cuda_temp_6 = &((output)->count);
        (*(csharp2cuda_temp_6) = 0);
#line 417 "VectorModule.cs"
#line 417 "VectorModule.cs"
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 417 "VectorModule.cs"
        bool csharp2cuda_temp_8;
#line 417 "VectorModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 417 "VectorModule.cs"
            csharp2cuda_temp_8 = (first)->valid;
        }
        else
        {
#line 417 "VectorModule.cs"
            csharp2cuda_temp_8 = true;
        }
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 418 "VectorModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 419 "VectorModule.cs"
#line 419 "VectorModule.cs"
            int* csharp2cuda_temp_9 = &((output)->valid);
#line 419 "VectorModule.cs"
            bool csharp2cuda_temp_10 = (output)->valid;
#line 419 "VectorModule.cs"
            bool csharp2cuda_temp_11;
#line 419 "VectorModule.cs"
            if (csharp2cuda_temp_10)
            {
#line 419 "VectorModule.cs"
                csharp2cuda_temp_11 = (second)->valid;
            }
            else
            {
#line 419 "VectorModule.cs"
                csharp2cuda_temp_11 = false;
            }
            (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
        }
#line 420 "VectorModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 421 "VectorModule.cs"
#line 421 "VectorModule.cs"
            int* csharp2cuda_temp_12 = &((output)->valid);
#line 421 "VectorModule.cs"
            bool csharp2cuda_temp_13 = (output)->valid;
#line 421 "VectorModule.cs"
            bool csharp2cuda_temp_14;
#line 421 "VectorModule.cs"
            if (csharp2cuda_temp_13)
            {
#line 421 "VectorModule.cs"
                csharp2cuda_temp_14 = (third)->valid;
            }
            else
            {
#line 421 "VectorModule.cs"
                csharp2cuda_temp_14 = false;
            }
            (*(csharp2cuda_temp_12) = csharp2cuda_temp_14);
        }
    }
#line 423 "VectorModule.cs"
    __syncthreads();
#line 424 "VectorModule.cs"
#line 424 "VectorModule.cs"
    bool csharp2cuda_temp_15 = (output)->valid;
    if ((!(csharp2cuda_temp_15)))
    {
#line 425 "VectorModule.cs"
        return;
    }
#line 427 "VectorModule.cs"
    float* csharp2cuda_temp_16;
#line 427 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 427 "VectorModule.cs"
        csharp2cuda_temp_16 = ((float*)(nullptr));
    }
    else
    {
#line 427 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_17 = (first)->data_pointer;
#line 427 "VectorModule.cs"
        csharp2cuda_temp_16 = ((float*)(csharp2cuda_temp_17));
    }
#line 427 "VectorModule.cs"
    const float* a = csharp2cuda_temp_16;
#line 428 "VectorModule.cs"
    float* csharp2cuda_temp_18;
#line 428 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 428 "VectorModule.cs"
        csharp2cuda_temp_18 = ((float*)(nullptr));
    }
    else
    {
#line 428 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_19 = (second)->data_pointer;
#line 428 "VectorModule.cs"
        csharp2cuda_temp_18 = ((float*)(csharp2cuda_temp_19));
    }
#line 428 "VectorModule.cs"
    const float* b = csharp2cuda_temp_18;
#line 429 "VectorModule.cs"
    float* csharp2cuda_temp_20;
#line 429 "VectorModule.cs"
    if (((((void*)(third))) == (((void*)(nullptr)))))
    {
#line 429 "VectorModule.cs"
        csharp2cuda_temp_20 = ((float*)(nullptr));
    }
    else
    {
#line 429 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_21 = (third)->data_pointer;
#line 429 "VectorModule.cs"
        csharp2cuda_temp_20 = ((float*)(csharp2cuda_temp_21));
    }
#line 429 "VectorModule.cs"
    const float* c = csharp2cuda_temp_20;
#line 430 "VectorModule.cs"
    int* csharp2cuda_temp_22;
#line 430 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 430 "VectorModule.cs"
        csharp2cuda_temp_22 = ((int*)(nullptr));
    }
    else
    {
#line 430 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_23 = (first)->data_pointer;
#line 430 "VectorModule.cs"
        csharp2cuda_temp_22 = ((int*)(csharp2cuda_temp_23));
    }
#line 430 "VectorModule.cs"
    const int* boolean_a = csharp2cuda_temp_22;
#line 431 "VectorModule.cs"
    int* csharp2cuda_temp_24;
#line 431 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 431 "VectorModule.cs"
        csharp2cuda_temp_24 = ((int*)(nullptr));
    }
    else
    {
#line 431 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_25 = (second)->data_pointer;
#line 431 "VectorModule.cs"
        csharp2cuda_temp_24 = ((int*)(csharp2cuda_temp_25));
    }
#line 431 "VectorModule.cs"
    const int* boolean_b = csharp2cuda_temp_24;
#line 432 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_26 = (output)->data_pointer;
#line 432 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_27;
#line 432 "VectorModule.cs"
    if (((csharp2cuda_temp_26) != (((unsigned long long)(0)))))
    {
#line 432 "VectorModule.cs"
        csharp2cuda_temp_27 = (output)->data_pointer;
    }
    else
    {
#line 432 "VectorModule.cs"
        csharp2cuda_temp_27 = (output)->scratch_pointer;
    }
#line 432 "VectorModule.cs"
    float* result = ((float*)(csharp2cuda_temp_27));
#line 435 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_28 = (output)->data_pointer;
#line 435 "VectorModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_28));
#line 437 "VectorModule.cs"
    switch (opcode)
    {
#line 439 "VectorModule.cs"
        case 0:
#line 440 "VectorModule.cs"
#line 440 "VectorModule.cs"
            int csharp2cuda_temp_29 = (first)->count;
#line 440 "VectorModule.cs"
            bool csharp2cuda_temp_30 = mathblocks_set_vector_shape(output, csharp2cuda_temp_29);
            if ((!(csharp2cuda_temp_30)))
            {
#line 441 "VectorModule.cs"
                break;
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
                    bool csharp2cuda_temp_33 = (output)->valid;
#line 443 "VectorModule.cs"
                    bool csharp2cuda_temp_34;
#line 443 "VectorModule.cs"
                    if (csharp2cuda_temp_33)
                    {
#line 443 "VectorModule.cs"
                        int csharp2cuda_temp_35 = (first)->count;
#line 443 "VectorModule.cs"
                        csharp2cuda_temp_34 = ((index) < (csharp2cuda_temp_35));
                    }
                    else
                    {
#line 443 "VectorModule.cs"
                        csharp2cuda_temp_34 = false;
                    }
                    if (!(csharp2cuda_temp_34))
                        break;
#line 444 "VectorModule.cs"
                    {
#line 447 "VectorModule.cs"
                        float csharp2cuda_temp_36 = (a)[index];
#line 447 "VectorModule.cs"
                        float value = fabsf(csharp2cuda_temp_36);
#line 448 "VectorModule.cs"
#line 448 "VectorModule.cs"
                        float* csharp2cuda_temp_37 = &((result)[index]);
                        (*(csharp2cuda_temp_37) = value);
#line 449 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 449 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 443 "VectorModule.cs"
                    int* csharp2cuda_temp_31 = &(index);
#line 443 "VectorModule.cs"
                    int csharp2cuda_temp_32 = *(csharp2cuda_temp_31);
                    (*(csharp2cuda_temp_31) = csharp2cuda_i32_add(csharp2cuda_temp_32, blockDim.x));
                }
            }
#line 451 "VectorModule.cs"
            break;
#line 452 "VectorModule.cs"
        case 1:
#line 453 "VectorModule.cs"
#line 453 "VectorModule.cs"
            int csharp2cuda_temp_38 = (first)->count;
#line 453 "VectorModule.cs"
            bool csharp2cuda_temp_39 = mathblocks_set_vector_shape(output, csharp2cuda_temp_38);
            if ((!(csharp2cuda_temp_39)))
            {
#line 454 "VectorModule.cs"
                break;
            }
#line 455 "VectorModule.cs"
            __syncthreads();
#line 456 "VectorModule.cs"
            {
#line 456 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 456 "VectorModule.cs"
                    bool csharp2cuda_temp_42 = (output)->valid;
#line 456 "VectorModule.cs"
                    bool csharp2cuda_temp_43;
#line 456 "VectorModule.cs"
                    if (csharp2cuda_temp_42)
                    {
#line 456 "VectorModule.cs"
                        int csharp2cuda_temp_44 = (first)->count;
#line 456 "VectorModule.cs"
                        csharp2cuda_temp_43 = ((index) < (csharp2cuda_temp_44));
                    }
                    else
                    {
#line 456 "VectorModule.cs"
                        csharp2cuda_temp_43 = false;
                    }
                    if (!(csharp2cuda_temp_43))
                        break;
#line 457 "VectorModule.cs"
                    {
#line 458 "VectorModule.cs"
#line 458 "VectorModule.cs"
                        float* csharp2cuda_temp_45 = &((result)[index]);
#line 458 "VectorModule.cs"
                        float csharp2cuda_temp_46 = (a)[index];
#line 458 "VectorModule.cs"
                        float csharp2cuda_temp_47 = (second)->scalar_value;
                        (*(csharp2cuda_temp_45) = __fadd_rn(csharp2cuda_temp_46, csharp2cuda_temp_47));
#line 460 "VectorModule.cs"
#line 460 "VectorModule.cs"
                        float csharp2cuda_temp_48 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_48))))
                        {
#line 460 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 456 "VectorModule.cs"
                    int* csharp2cuda_temp_40 = &(index);
#line 456 "VectorModule.cs"
                    int csharp2cuda_temp_41 = *(csharp2cuda_temp_40);
                    (*(csharp2cuda_temp_40) = csharp2cuda_i32_add(csharp2cuda_temp_41, blockDim.x));
                }
            }
#line 462 "VectorModule.cs"
            break;
#line 463 "VectorModule.cs"
        case 2:
        case 9:
        case 26:
        case 47:
#line 467 "VectorModule.cs"
#line 467 "VectorModule.cs"
            int csharp2cuda_temp_49 = (first)->count;
#line 467 "VectorModule.cs"
            bool csharp2cuda_temp_50 = mathblocks_set_vector_shape(output, csharp2cuda_temp_49);
            if ((!(csharp2cuda_temp_50)))
            {
#line 468 "VectorModule.cs"
                break;
            }
#line 469 "VectorModule.cs"
            if (((thread) == (0)))
#line 470 "VectorModule.cs"
            {
#line 471 "VectorModule.cs"
#line 471 "VectorModule.cs"
                int csharp2cuda_temp_51 = (first)->count;
#line 471 "VectorModule.cs"
                int csharp2cuda_temp_52 = (second)->count;
                if (((csharp2cuda_temp_51) != (csharp2cuda_temp_52)))
                {
#line 471 "VectorModule.cs"
#line 471 "VectorModule.cs"
                    int* csharp2cuda_temp_53 = &((output)->valid);
                    (*(csharp2cuda_temp_53) = 0);
                }
            }
#line 473 "VectorModule.cs"
            __syncthreads();
#line 474 "VectorModule.cs"
            {
#line 474 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 474 "VectorModule.cs"
                    bool csharp2cuda_temp_56 = (output)->valid;
#line 474 "VectorModule.cs"
                    bool csharp2cuda_temp_57;
#line 474 "VectorModule.cs"
                    if (csharp2cuda_temp_56)
                    {
#line 474 "VectorModule.cs"
                        int csharp2cuda_temp_58 = (first)->count;
#line 474 "VectorModule.cs"
                        csharp2cuda_temp_57 = ((index) < (csharp2cuda_temp_58));
                    }
                    else
                    {
#line 474 "VectorModule.cs"
                        csharp2cuda_temp_57 = false;
                    }
                    if (!(csharp2cuda_temp_57))
                        break;
#line 475 "VectorModule.cs"
                    {
#line 476 "VectorModule.cs"
                        float csharp2cuda_temp_59;
#line 476 "VectorModule.cs"
                        if (((opcode) == (2)))
                        {
#line 476 "VectorModule.cs"
                            float csharp2cuda_temp_60 = (a)[index];
#line 476 "VectorModule.cs"
                            float csharp2cuda_temp_61 = (b)[index];
#line 476 "VectorModule.cs"
                            csharp2cuda_temp_59 = __fadd_rn(csharp2cuda_temp_60, csharp2cuda_temp_61);
                        }
                        else
                        {
#line 477 "VectorModule.cs"
                            float csharp2cuda_temp_62;
#line 477 "VectorModule.cs"
                            if (((opcode) == (9)))
                            {
#line 477 "VectorModule.cs"
                                float csharp2cuda_temp_63 = (a)[index];
#line 477 "VectorModule.cs"
                                float csharp2cuda_temp_64 = (b)[index];
#line 477 "VectorModule.cs"
                                csharp2cuda_temp_62 = __fdiv_rn(csharp2cuda_temp_63, csharp2cuda_temp_64);
                            }
                            else
                            {
#line 478 "VectorModule.cs"
                                float csharp2cuda_temp_65;
#line 478 "VectorModule.cs"
                                if (((opcode) == (26)))
                                {
#line 478 "VectorModule.cs"
                                    float csharp2cuda_temp_66 = (a)[index];
#line 478 "VectorModule.cs"
                                    float csharp2cuda_temp_67 = (b)[index];
#line 478 "VectorModule.cs"
                                    csharp2cuda_temp_65 = __fmul_rn(csharp2cuda_temp_66, csharp2cuda_temp_67);
                                }
                                else
                                {
#line 479 "VectorModule.cs"
                                    float csharp2cuda_temp_68 = (a)[index];
#line 479 "VectorModule.cs"
                                    float csharp2cuda_temp_69 = (b)[index];
#line 478 "VectorModule.cs"
                                    csharp2cuda_temp_65 = __fsub_rn(csharp2cuda_temp_68, csharp2cuda_temp_69);
                                }
#line 477 "VectorModule.cs"
                                csharp2cuda_temp_62 = csharp2cuda_temp_65;
                            }
#line 476 "VectorModule.cs"
                            csharp2cuda_temp_59 = csharp2cuda_temp_62;
                        }
#line 476 "VectorModule.cs"
                        float value = csharp2cuda_temp_59;
#line 480 "VectorModule.cs"
#line 480 "VectorModule.cs"
                        float* csharp2cuda_temp_70 = &((result)[index]);
                        (*(csharp2cuda_temp_70) = value);
#line 482 "VectorModule.cs"
#line 482 "VectorModule.cs"
                        bool csharp2cuda_temp_71;
#line 482 "VectorModule.cs"
                        if (((opcode) == (9)))
                        {
#line 482 "VectorModule.cs"
                            float csharp2cuda_temp_72 = (a)[index];
#line 482 "VectorModule.cs"
                            bool csharp2cuda_temp_73;
#line 482 "VectorModule.cs"
                            if (!((!(isfinite(csharp2cuda_temp_72)))))
                            {
#line 482 "VectorModule.cs"
                                float csharp2cuda_temp_74 = (b)[index];
#line 482 "VectorModule.cs"
                                csharp2cuda_temp_73 = (!(isfinite(csharp2cuda_temp_74)));
                            }
                            else
                            {
#line 482 "VectorModule.cs"
                                csharp2cuda_temp_73 = true;
                            }
#line 482 "VectorModule.cs"
                            csharp2cuda_temp_71 = csharp2cuda_temp_73;
                        }
                        else
                        {
#line 482 "VectorModule.cs"
                            csharp2cuda_temp_71 = false;
                        }
#line 482 "VectorModule.cs"
                        bool csharp2cuda_temp_75;
#line 482 "VectorModule.cs"
                        if (!(csharp2cuda_temp_71))
                        {
#line 482 "VectorModule.cs"
                            csharp2cuda_temp_75 = (!(isfinite(value)));
                        }
                        else
                        {
#line 482 "VectorModule.cs"
                            csharp2cuda_temp_75 = true;
                        }
                        if (csharp2cuda_temp_75)
                        {
#line 483 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 474 "VectorModule.cs"
                    int* csharp2cuda_temp_54 = &(index);
#line 474 "VectorModule.cs"
                    int csharp2cuda_temp_55 = *(csharp2cuda_temp_54);
                    (*(csharp2cuda_temp_54) = csharp2cuda_i32_add(csharp2cuda_temp_55, blockDim.x));
                }
            }
#line 485 "VectorModule.cs"
            break;
#line 486 "VectorModule.cs"
        case 3:
#line 487 "VectorModule.cs"
#line 487 "VectorModule.cs"
            int csharp2cuda_temp_76 = (first)->count;
#line 487 "VectorModule.cs"
            bool csharp2cuda_temp_77 = mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_76, 1));
            if ((!(csharp2cuda_temp_77)))
            {
#line 488 "VectorModule.cs"
                break;
            }
#line 489 "VectorModule.cs"
            __syncthreads();
#line 490 "VectorModule.cs"
            {
#line 490 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 490 "VectorModule.cs"
                    bool csharp2cuda_temp_80 = (output)->valid;
#line 490 "VectorModule.cs"
                    bool csharp2cuda_temp_81;
#line 490 "VectorModule.cs"
                    if (csharp2cuda_temp_80)
                    {
#line 490 "VectorModule.cs"
                        int csharp2cuda_temp_82 = (first)->count;
#line 490 "VectorModule.cs"
                        csharp2cuda_temp_81 = ((index) < (csharp2cuda_temp_82));
                    }
                    else
                    {
#line 490 "VectorModule.cs"
                        csharp2cuda_temp_81 = false;
                    }
                    if (!(csharp2cuda_temp_81))
                        break;
#line 491 "VectorModule.cs"
                    {
#line 492 "VectorModule.cs"
#line 492 "VectorModule.cs"
                        float* csharp2cuda_temp_83 = &((result)[index]);
#line 492 "VectorModule.cs"
                        float csharp2cuda_temp_84 = (a)[index];
                        (*(csharp2cuda_temp_83) = csharp2cuda_temp_84);
#line 493 "VectorModule.cs"
#line 493 "VectorModule.cs"
                        float csharp2cuda_temp_85 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_85))))
                        {
#line 493 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 490 "VectorModule.cs"
                    int* csharp2cuda_temp_78 = &(index);
#line 490 "VectorModule.cs"
                    int csharp2cuda_temp_79 = *(csharp2cuda_temp_78);
                    (*(csharp2cuda_temp_78) = csharp2cuda_i32_add(csharp2cuda_temp_79, blockDim.x));
                }
            }
#line 495 "VectorModule.cs"
#line 495 "VectorModule.cs"
            bool csharp2cuda_temp_86;
#line 495 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 495 "VectorModule.cs"
                csharp2cuda_temp_86 = (output)->valid;
            }
            else
            {
#line 495 "VectorModule.cs"
                csharp2cuda_temp_86 = false;
            }
            if (csharp2cuda_temp_86)
#line 496 "VectorModule.cs"
            {
#line 497 "VectorModule.cs"
#line 497 "VectorModule.cs"
                int csharp2cuda_temp_87 = (first)->count;
#line 497 "VectorModule.cs"
                float* csharp2cuda_temp_88 = &((result)[csharp2cuda_temp_87]);
#line 497 "VectorModule.cs"
                float csharp2cuda_temp_89 = (second)->scalar_value;
                (*(csharp2cuda_temp_88) = csharp2cuda_temp_89);
#line 498 "VectorModule.cs"
#line 498 "VectorModule.cs"
                float csharp2cuda_temp_90 = (second)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_90))))
                {
#line 498 "VectorModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 500 "VectorModule.cs"
            break;
#line 501 "VectorModule.cs"
        case 4:
        case 5:
#line 503 "VectorModule.cs"
#line 503 "VectorModule.cs"
            bool csharp2cuda_temp_91;
#line 503 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 504 "VectorModule.cs"
                int csharp2cuda_temp_92 = (first)->count;
#line 504 "VectorModule.cs"
                float* csharp2cuda_temp_93 = &((output)->scalar_value);
#line 504 "VectorModule.cs"
                bool csharp2cuda_temp_94 = mathblocks_vector_arg_extreme_value(a, csharp2cuda_temp_92, ((opcode) == (4)), csharp2cuda_temp_93);
#line 503 "VectorModule.cs"
                csharp2cuda_temp_91 = (!(csharp2cuda_temp_94));
            }
            else
            {
#line 503 "VectorModule.cs"
                csharp2cuda_temp_91 = false;
            }
            if (csharp2cuda_temp_91)
            {
#line 505 "VectorModule.cs"
#line 505 "VectorModule.cs"
                int* csharp2cuda_temp_95 = &((output)->valid);
                (*(csharp2cuda_temp_95) = 0);
            }
#line 506 "VectorModule.cs"
            break;
#line 507 "VectorModule.cs"
        case 6:
#line 508 "VectorModule.cs"
#line 508 "VectorModule.cs"
            int csharp2cuda_temp_96 = (first)->count;
#line 508 "VectorModule.cs"
            int csharp2cuda_temp_97 = (second)->count;
#line 508 "VectorModule.cs"
            bool csharp2cuda_temp_98 = mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_96, csharp2cuda_temp_97));
            if ((!(csharp2cuda_temp_98)))
            {
#line 509 "VectorModule.cs"
                break;
            }
#line 510 "VectorModule.cs"
            __syncthreads();
#line 511 "VectorModule.cs"
            {
#line 511 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 511 "VectorModule.cs"
                    bool csharp2cuda_temp_101 = (output)->valid;
#line 511 "VectorModule.cs"
                    bool csharp2cuda_temp_102;
#line 511 "VectorModule.cs"
                    if (csharp2cuda_temp_101)
                    {
#line 511 "VectorModule.cs"
                        int csharp2cuda_temp_103 = (first)->count;
#line 511 "VectorModule.cs"
                        csharp2cuda_temp_102 = ((index) < (csharp2cuda_temp_103));
                    }
                    else
                    {
#line 511 "VectorModule.cs"
                        csharp2cuda_temp_102 = false;
                    }
                    if (!(csharp2cuda_temp_102))
                        break;
#line 512 "VectorModule.cs"
                    {
#line 513 "VectorModule.cs"
#line 513 "VectorModule.cs"
                        float* csharp2cuda_temp_104 = &((result)[index]);
#line 513 "VectorModule.cs"
                        float csharp2cuda_temp_105 = (a)[index];
                        (*(csharp2cuda_temp_104) = csharp2cuda_temp_105);
#line 514 "VectorModule.cs"
#line 514 "VectorModule.cs"
                        float csharp2cuda_temp_106 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_106))))
                        {
#line 514 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 511 "VectorModule.cs"
                    int* csharp2cuda_temp_99 = &(index);
#line 511 "VectorModule.cs"
                    int csharp2cuda_temp_100 = *(csharp2cuda_temp_99);
                    (*(csharp2cuda_temp_99) = csharp2cuda_i32_add(csharp2cuda_temp_100, blockDim.x));
                }
            }
#line 516 "VectorModule.cs"
            {
#line 516 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 516 "VectorModule.cs"
                    bool csharp2cuda_temp_109 = (output)->valid;
#line 516 "VectorModule.cs"
                    bool csharp2cuda_temp_110;
#line 516 "VectorModule.cs"
                    if (csharp2cuda_temp_109)
                    {
#line 516 "VectorModule.cs"
                        int csharp2cuda_temp_111 = (second)->count;
#line 516 "VectorModule.cs"
                        csharp2cuda_temp_110 = ((index) < (csharp2cuda_temp_111));
                    }
                    else
                    {
#line 516 "VectorModule.cs"
                        csharp2cuda_temp_110 = false;
                    }
                    if (!(csharp2cuda_temp_110))
                        break;
#line 517 "VectorModule.cs"
                    {
#line 518 "VectorModule.cs"
#line 518 "VectorModule.cs"
                        int csharp2cuda_temp_112 = (first)->count;
#line 518 "VectorModule.cs"
                        float* csharp2cuda_temp_113 = &((result)[csharp2cuda_i32_add(csharp2cuda_temp_112, index)]);
#line 518 "VectorModule.cs"
                        float csharp2cuda_temp_114 = (b)[index];
                        (*(csharp2cuda_temp_113) = csharp2cuda_temp_114);
#line 519 "VectorModule.cs"
#line 519 "VectorModule.cs"
                        float csharp2cuda_temp_115 = (b)[index];
                        if ((!(isfinite(csharp2cuda_temp_115))))
                        {
#line 519 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 516 "VectorModule.cs"
                    int* csharp2cuda_temp_107 = &(index);
#line 516 "VectorModule.cs"
                    int csharp2cuda_temp_108 = *(csharp2cuda_temp_107);
                    (*(csharp2cuda_temp_107) = csharp2cuda_i32_add(csharp2cuda_temp_108, blockDim.x));
                }
            }
#line 521 "VectorModule.cs"
            break;
#line 522 "VectorModule.cs"
        case 7:
#line 523 "VectorModule.cs"
#line 523 "VectorModule.cs"
            int csharp2cuda_temp_116 = (first)->count;
#line 523 "VectorModule.cs"
            bool csharp2cuda_temp_117 = mathblocks_set_vector_shape(output, csharp2cuda_temp_116);
            if ((!(csharp2cuda_temp_117)))
            {
#line 524 "VectorModule.cs"
                break;
            }
#line 525 "VectorModule.cs"
            if (((thread) == (0)))
#line 526 "VectorModule.cs"
            {
#line 527 "VectorModule.cs"
                float product = 1.0f;
#line 528 "VectorModule.cs"
                {
#line 528 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 528 "VectorModule.cs"
                        bool csharp2cuda_temp_119 = (output)->valid;
#line 528 "VectorModule.cs"
                        bool csharp2cuda_temp_120;
#line 528 "VectorModule.cs"
                        if (csharp2cuda_temp_119)
                        {
#line 528 "VectorModule.cs"
                            int csharp2cuda_temp_121 = (first)->count;
#line 528 "VectorModule.cs"
                            csharp2cuda_temp_120 = ((index) < (csharp2cuda_temp_121));
                        }
                        else
                        {
#line 528 "VectorModule.cs"
                            csharp2cuda_temp_120 = false;
                        }
                        if (!(csharp2cuda_temp_120))
                            break;
#line 529 "VectorModule.cs"
                        {
#line 530 "VectorModule.cs"
#line 530 "VectorModule.cs"
                            float* csharp2cuda_temp_122 = &(product);
#line 530 "VectorModule.cs"
                            float csharp2cuda_temp_123 = *(csharp2cuda_temp_122);
#line 530 "VectorModule.cs"
                            float csharp2cuda_temp_124 = (a)[index];
                            (*(csharp2cuda_temp_122) = __fmul_rn(csharp2cuda_temp_123, csharp2cuda_temp_124));
#line 531 "VectorModule.cs"
#line 531 "VectorModule.cs"
                            float* csharp2cuda_temp_125 = &((result)[index]);
                            (*(csharp2cuda_temp_125) = product);
#line 532 "VectorModule.cs"
                            if ((!(isfinite(product))))
                            {
#line 532 "VectorModule.cs"
#line 532 "VectorModule.cs"
                                int* csharp2cuda_temp_126 = &((output)->valid);
                                (*(csharp2cuda_temp_126) = 0);
                            }
                        }
#line 528 "VectorModule.cs"
                        int* csharp2cuda_temp_118 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_118));
                    }
                }
            }
#line 535 "VectorModule.cs"
            break;
#line 536 "VectorModule.cs"
        case 8:
#line 537 "VectorModule.cs"
#line 537 "VectorModule.cs"
            int csharp2cuda_temp_127 = (first)->count;
#line 537 "VectorModule.cs"
            bool csharp2cuda_temp_128 = mathblocks_set_vector_shape(output, csharp2cuda_temp_127);
            if ((!(csharp2cuda_temp_128)))
            {
#line 538 "VectorModule.cs"
                break;
            }
#line 539 "VectorModule.cs"
            if (((thread) == (0)))
#line 540 "VectorModule.cs"
            {
#line 541 "VectorModule.cs"
                float sum = 0.0f;
#line 542 "VectorModule.cs"
                {
#line 542 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 542 "VectorModule.cs"
                        bool csharp2cuda_temp_130 = (output)->valid;
#line 542 "VectorModule.cs"
                        bool csharp2cuda_temp_131;
#line 542 "VectorModule.cs"
                        if (csharp2cuda_temp_130)
                        {
#line 542 "VectorModule.cs"
                            int csharp2cuda_temp_132 = (first)->count;
#line 542 "VectorModule.cs"
                            csharp2cuda_temp_131 = ((index) < (csharp2cuda_temp_132));
                        }
                        else
                        {
#line 542 "VectorModule.cs"
                            csharp2cuda_temp_131 = false;
                        }
                        if (!(csharp2cuda_temp_131))
                            break;
#line 543 "VectorModule.cs"
                        {
#line 544 "VectorModule.cs"
#line 544 "VectorModule.cs"
                            float* csharp2cuda_temp_133 = &(sum);
#line 544 "VectorModule.cs"
                            float csharp2cuda_temp_134 = *(csharp2cuda_temp_133);
#line 544 "VectorModule.cs"
                            float csharp2cuda_temp_135 = (a)[index];
                            (*(csharp2cuda_temp_133) = __fadd_rn(csharp2cuda_temp_134, csharp2cuda_temp_135));
#line 545 "VectorModule.cs"
#line 545 "VectorModule.cs"
                            float* csharp2cuda_temp_136 = &((result)[index]);
                            (*(csharp2cuda_temp_136) = sum);
#line 546 "VectorModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 546 "VectorModule.cs"
#line 546 "VectorModule.cs"
                                int* csharp2cuda_temp_137 = &((output)->valid);
                                (*(csharp2cuda_temp_137) = 0);
                            }
                        }
#line 542 "VectorModule.cs"
                        int* csharp2cuda_temp_129 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_129));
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
                int csharp2cuda_temp_138 = (first)->count;
#line 553 "VectorModule.cs"
                int csharp2cuda_temp_139 = (second)->count;
                if (((csharp2cuda_temp_138) != (csharp2cuda_temp_139)))
                {
#line 553 "VectorModule.cs"
#line 553 "VectorModule.cs"
                    int* csharp2cuda_temp_140 = &((output)->valid);
                    (*(csharp2cuda_temp_140) = 0);
                }
                else
#line 555 "VectorModule.cs"
                {
#line 556 "VectorModule.cs"
#line 556 "VectorModule.cs"
                    float* csharp2cuda_temp_141 = &((output)->scalar_value);
#line 556 "VectorModule.cs"
                    int csharp2cuda_temp_142 = (first)->count;
#line 556 "VectorModule.cs"
                    float csharp2cuda_temp_143 = mathblocks_compensated_product_sum(a, b, csharp2cuda_temp_142);
                    (*(csharp2cuda_temp_141) = csharp2cuda_temp_143);
#line 557 "VectorModule.cs"
#line 557 "VectorModule.cs"
                    float csharp2cuda_temp_144 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_144))))
                    {
#line 557 "VectorModule.cs"
#line 557 "VectorModule.cs"
                        int* csharp2cuda_temp_145 = &((output)->valid);
                        (*(csharp2cuda_temp_145) = 0);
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
#line 564 "VectorModule.cs"
            int csharp2cuda_temp_146 = (first)->count;
#line 564 "VectorModule.cs"
            bool csharp2cuda_temp_147 = mathblocks_set_vector_shape(output, csharp2cuda_temp_146);
            if ((!(csharp2cuda_temp_147)))
            {
#line 565 "VectorModule.cs"
                break;
            }
#line 566 "VectorModule.cs"
            if (((thread) == (0)))
#line 567 "VectorModule.cs"
            {
#line 568 "VectorModule.cs"
#line 568 "VectorModule.cs"
                int csharp2cuda_temp_148 = (first)->count;
#line 568 "VectorModule.cs"
                int csharp2cuda_temp_149 = (second)->count;
                if (((csharp2cuda_temp_148) != (csharp2cuda_temp_149)))
                {
#line 568 "VectorModule.cs"
#line 568 "VectorModule.cs"
                    int* csharp2cuda_temp_150 = &((output)->valid);
                    (*(csharp2cuda_temp_150) = 0);
                }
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
                    bool csharp2cuda_temp_153 = (output)->valid;
#line 571 "VectorModule.cs"
                    bool csharp2cuda_temp_154;
#line 571 "VectorModule.cs"
                    if (csharp2cuda_temp_153)
                    {
#line 571 "VectorModule.cs"
                        int csharp2cuda_temp_155 = (first)->count;
#line 571 "VectorModule.cs"
                        csharp2cuda_temp_154 = ((index) < (csharp2cuda_temp_155));
                    }
                    else
                    {
#line 571 "VectorModule.cs"
                        csharp2cuda_temp_154 = false;
                    }
                    if (!(csharp2cuda_temp_154))
                        break;
#line 572 "VectorModule.cs"
                    {
#line 574 "VectorModule.cs"
#line 574 "VectorModule.cs"
                        float csharp2cuda_temp_156 = (a)[index];
#line 574 "VectorModule.cs"
                        bool csharp2cuda_temp_157;
#line 574 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_156)))))
                        {
#line 574 "VectorModule.cs"
                            float csharp2cuda_temp_158 = (b)[index];
#line 574 "VectorModule.cs"
                            csharp2cuda_temp_157 = (!(isfinite(csharp2cuda_temp_158)));
                        }
                        else
                        {
#line 574 "VectorModule.cs"
                            csharp2cuda_temp_157 = true;
                        }
                        if (csharp2cuda_temp_157)
                        {
#line 574 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 575 "VectorModule.cs"
#line 575 "VectorModule.cs"
                        int* csharp2cuda_temp_159 = &((boolean_result)[index]);
#line 575 "VectorModule.cs"
                        bool csharp2cuda_temp_160;
#line 575 "VectorModule.cs"
                        if (((opcode) == (11)))
                        {
#line 575 "VectorModule.cs"
                            float csharp2cuda_temp_161 = (a)[index];
#line 575 "VectorModule.cs"
                            float csharp2cuda_temp_162 = (b)[index];
#line 575 "VectorModule.cs"
                            csharp2cuda_temp_160 = ((csharp2cuda_temp_161) == (csharp2cuda_temp_162));
                        }
                        else
                        {
#line 576 "VectorModule.cs"
                            bool csharp2cuda_temp_163;
#line 576 "VectorModule.cs"
                            if (((opcode) == (15)))
                            {
#line 576 "VectorModule.cs"
                                float csharp2cuda_temp_164 = (a)[index];
#line 576 "VectorModule.cs"
                                float csharp2cuda_temp_165 = (b)[index];
#line 576 "VectorModule.cs"
                                csharp2cuda_temp_163 = ((csharp2cuda_temp_164) > (csharp2cuda_temp_165));
                            }
                            else
                            {
#line 577 "VectorModule.cs"
                                float csharp2cuda_temp_166 = (a)[index];
#line 577 "VectorModule.cs"
                                float csharp2cuda_temp_167 = (b)[index];
#line 576 "VectorModule.cs"
                                csharp2cuda_temp_163 = ((csharp2cuda_temp_166) < (csharp2cuda_temp_167));
                            }
#line 575 "VectorModule.cs"
                            csharp2cuda_temp_160 = csharp2cuda_temp_163;
                        }
                        (*(csharp2cuda_temp_159) = csharp2cuda_temp_160);
                    }
#line 571 "VectorModule.cs"
                    int* csharp2cuda_temp_151 = &(index);
#line 571 "VectorModule.cs"
                    int csharp2cuda_temp_152 = *(csharp2cuda_temp_151);
                    (*(csharp2cuda_temp_151) = csharp2cuda_i32_add(csharp2cuda_temp_152, blockDim.x));
                }
            }
#line 579 "VectorModule.cs"
            break;
#line 580 "VectorModule.cs"
        case 12:
        case 27:
        case 44:
#line 583 "VectorModule.cs"
#line 583 "VectorModule.cs"
            int csharp2cuda_temp_168 = (first)->count;
#line 583 "VectorModule.cs"
            bool csharp2cuda_temp_169 = mathblocks_set_vector_shape(output, csharp2cuda_temp_168);
            if ((!(csharp2cuda_temp_169)))
            {
#line 584 "VectorModule.cs"
                break;
            }
#line 585 "VectorModule.cs"
            __syncthreads();
#line 586 "VectorModule.cs"
            {
#line 586 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 586 "VectorModule.cs"
                    bool csharp2cuda_temp_172 = (output)->valid;
#line 586 "VectorModule.cs"
                    bool csharp2cuda_temp_173;
#line 586 "VectorModule.cs"
                    if (csharp2cuda_temp_172)
                    {
#line 586 "VectorModule.cs"
                        int csharp2cuda_temp_174 = (first)->count;
#line 586 "VectorModule.cs"
                        csharp2cuda_temp_173 = ((index) < (csharp2cuda_temp_174));
                    }
                    else
                    {
#line 586 "VectorModule.cs"
                        csharp2cuda_temp_173 = false;
                    }
                    if (!(csharp2cuda_temp_173))
                        break;
#line 587 "VectorModule.cs"
                    {
#line 588 "VectorModule.cs"
                        float csharp2cuda_temp_175;
#line 588 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 588 "VectorModule.cs"
                            float csharp2cuda_temp_176 = (a)[index];
#line 588 "VectorModule.cs"
                            csharp2cuda_temp_175 = mathblocks_exponential(csharp2cuda_temp_176);
                        }
                        else
                        {
#line 589 "VectorModule.cs"
                            float csharp2cuda_temp_177;
#line 589 "VectorModule.cs"
                            if (((opcode) == (27)))
                            {
#line 589 "VectorModule.cs"
                                float csharp2cuda_temp_178 = (a)[index];
#line 589 "VectorModule.cs"
                                csharp2cuda_temp_177 = mathblocks_natural_logarithm(csharp2cuda_temp_178);
                            }
                            else
                            {
#line 590 "VectorModule.cs"
                                float csharp2cuda_temp_179 = (a)[index];
#line 589 "VectorModule.cs"
                                csharp2cuda_temp_177 = mathblocks_square_root(csharp2cuda_temp_179);
                            }
#line 588 "VectorModule.cs"
                            csharp2cuda_temp_175 = csharp2cuda_temp_177;
                        }
#line 588 "VectorModule.cs"
                        float value = csharp2cuda_temp_175;
#line 591 "VectorModule.cs"
#line 591 "VectorModule.cs"
                        float* csharp2cuda_temp_180 = &((result)[index]);
                        (*(csharp2cuda_temp_180) = value);
#line 592 "VectorModule.cs"
#line 592 "VectorModule.cs"
                        bool csharp2cuda_temp_181;
#line 592 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 592 "VectorModule.cs"
                            float csharp2cuda_temp_182 = (a)[index];
#line 592 "VectorModule.cs"
                            csharp2cuda_temp_181 = (!(isfinite(csharp2cuda_temp_182)));
                        }
                        else
                        {
#line 592 "VectorModule.cs"
                            csharp2cuda_temp_181 = false;
                        }
#line 592 "VectorModule.cs"
                        bool csharp2cuda_temp_183;
#line 592 "VectorModule.cs"
                        if (!(csharp2cuda_temp_181))
                        {
#line 592 "VectorModule.cs"
                            csharp2cuda_temp_183 = (!(isfinite(value)));
                        }
                        else
                        {
#line 592 "VectorModule.cs"
                            csharp2cuda_temp_183 = true;
                        }
                        if (csharp2cuda_temp_183)
                        {
#line 592 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 586 "VectorModule.cs"
                    int* csharp2cuda_temp_170 = &(index);
#line 586 "VectorModule.cs"
                    int csharp2cuda_temp_171 = *(csharp2cuda_temp_170);
                    (*(csharp2cuda_temp_170) = csharp2cuda_i32_add(csharp2cuda_temp_171, blockDim.x));
                }
            }
#line 594 "VectorModule.cs"
            break;
#line 595 "VectorModule.cs"
        case 13:
#line 596 "VectorModule.cs"
#line 596 "VectorModule.cs"
            int csharp2cuda_temp_184 = (second)->count;
#line 596 "VectorModule.cs"
            bool csharp2cuda_temp_185 = mathblocks_set_vector_shape(output, csharp2cuda_temp_184);
            if ((!(csharp2cuda_temp_185)))
            {
#line 597 "VectorModule.cs"
                break;
            }
#line 598 "VectorModule.cs"
            __syncthreads();
#line 599 "VectorModule.cs"
            {
#line 599 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 599 "VectorModule.cs"
                    bool csharp2cuda_temp_188 = (output)->valid;
#line 599 "VectorModule.cs"
                    bool csharp2cuda_temp_189;
#line 599 "VectorModule.cs"
                    if (csharp2cuda_temp_188)
                    {
#line 599 "VectorModule.cs"
                        int csharp2cuda_temp_190 = (second)->count;
#line 599 "VectorModule.cs"
                        csharp2cuda_temp_189 = ((index) < (csharp2cuda_temp_190));
                    }
                    else
                    {
#line 599 "VectorModule.cs"
                        csharp2cuda_temp_189 = false;
                    }
                    if (!(csharp2cuda_temp_189))
                        break;
#line 600 "VectorModule.cs"
                    {
#line 601 "VectorModule.cs"
                        int source_index = 0;
#line 602 "VectorModule.cs"
#line 602 "VectorModule.cs"
                        float csharp2cuda_temp_191 = (b)[index];
#line 602 "VectorModule.cs"
                        int* csharp2cuda_temp_192 = &(source_index);
#line 602 "VectorModule.cs"
                        bool csharp2cuda_temp_193 = mathblocks_nonnegative_integer(csharp2cuda_temp_191, csharp2cuda_temp_192);
#line 602 "VectorModule.cs"
                        bool csharp2cuda_temp_194;
#line 602 "VectorModule.cs"
                        if (!((!(csharp2cuda_temp_193))))
                        {
#line 602 "VectorModule.cs"
                            int csharp2cuda_temp_195 = (first)->count;
#line 602 "VectorModule.cs"
                            csharp2cuda_temp_194 = ((source_index) >= (csharp2cuda_temp_195));
                        }
                        else
                        {
#line 602 "VectorModule.cs"
                            csharp2cuda_temp_194 = true;
                        }
                        if (csharp2cuda_temp_194)
                        {
#line 603 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                        else
                        {
#line 605 "VectorModule.cs"
#line 605 "VectorModule.cs"
                            float* csharp2cuda_temp_196 = &((result)[index]);
#line 605 "VectorModule.cs"
                            float csharp2cuda_temp_197 = (a)[source_index];
                            (*(csharp2cuda_temp_196) = csharp2cuda_temp_197);
                        }
                    }
#line 599 "VectorModule.cs"
                    int* csharp2cuda_temp_186 = &(index);
#line 599 "VectorModule.cs"
                    int csharp2cuda_temp_187 = *(csharp2cuda_temp_186);
                    (*(csharp2cuda_temp_186) = csharp2cuda_i32_add(csharp2cuda_temp_187, blockDim.x));
                }
            }
#line 608 "VectorModule.cs"
            {
#line 608 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 608 "VectorModule.cs"
                    bool csharp2cuda_temp_200 = (output)->valid;
#line 608 "VectorModule.cs"
                    bool csharp2cuda_temp_201;
#line 608 "VectorModule.cs"
                    if (csharp2cuda_temp_200)
                    {
#line 608 "VectorModule.cs"
                        int csharp2cuda_temp_202 = (first)->count;
#line 608 "VectorModule.cs"
                        csharp2cuda_temp_201 = ((index) < (csharp2cuda_temp_202));
                    }
                    else
                    {
#line 608 "VectorModule.cs"
                        csharp2cuda_temp_201 = false;
                    }
                    if (!(csharp2cuda_temp_201))
                        break;
#line 609 "VectorModule.cs"
#line 609 "VectorModule.cs"
                    float csharp2cuda_temp_203 = (a)[index];
                    if ((!(isfinite(csharp2cuda_temp_203))))
                    {
#line 609 "VectorModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
#line 608 "VectorModule.cs"
                    int* csharp2cuda_temp_198 = &(index);
#line 608 "VectorModule.cs"
                    int csharp2cuda_temp_199 = *(csharp2cuda_temp_198);
                    (*(csharp2cuda_temp_198) = csharp2cuda_i32_add(csharp2cuda_temp_199, blockDim.x));
                }
            }
#line 610 "VectorModule.cs"
            break;
#line 611 "VectorModule.cs"
        case 14:
#line 612 "VectorModule.cs"
#line 612 "VectorModule.cs"
            bool csharp2cuda_temp_204;
#line 612 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 613 "VectorModule.cs"
                unsigned long long csharp2cuda_temp_205 = (output)->scratch_pointer;
#line 613 "VectorModule.cs"
                bool csharp2cuda_temp_206;
#line 613 "VectorModule.cs"
                if (!(((csharp2cuda_temp_205) == (((unsigned long long)(0))))))
                {
#line 614 "VectorModule.cs"
                    int csharp2cuda_temp_207 = (first)->count;
#line 614 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_208 = (output)->scratch_pointer;
#line 614 "VectorModule.cs"
                    float* csharp2cuda_temp_209 = &((output)->scalar_value);
#line 614 "VectorModule.cs"
                    bool csharp2cuda_temp_210 = mathblocks_vector_geometric_mean_value(a, csharp2cuda_temp_207, ((float*)(csharp2cuda_temp_208)), csharp2cuda_temp_209);
#line 613 "VectorModule.cs"
                    csharp2cuda_temp_206 = (!(csharp2cuda_temp_210));
                }
                else
                {
#line 613 "VectorModule.cs"
                    csharp2cuda_temp_206 = true;
                }
#line 612 "VectorModule.cs"
                csharp2cuda_temp_204 = csharp2cuda_temp_206;
            }
            else
            {
#line 612 "VectorModule.cs"
                csharp2cuda_temp_204 = false;
            }
            if (csharp2cuda_temp_204)
            {
#line 615 "VectorModule.cs"
#line 615 "VectorModule.cs"
                int* csharp2cuda_temp_211 = &((output)->valid);
                (*(csharp2cuda_temp_211) = 0);
            }
#line 616 "VectorModule.cs"
            break;
#line 617 "VectorModule.cs"
        case 16:
#line 618 "VectorModule.cs"
            if (((thread) == (0)))
#line 619 "VectorModule.cs"
            {
#line 620 "VectorModule.cs"
                int index = 0;
#line 621 "VectorModule.cs"
#line 621 "VectorModule.cs"
                float csharp2cuda_temp_212 = (second)->scalar_value;
#line 621 "VectorModule.cs"
                int* csharp2cuda_temp_213 = &(index);
#line 621 "VectorModule.cs"
                bool csharp2cuda_temp_214 = mathblocks_nonnegative_integer(csharp2cuda_temp_212, csharp2cuda_temp_213);
#line 621 "VectorModule.cs"
                bool csharp2cuda_temp_215;
#line 621 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_214))))
                {
#line 621 "VectorModule.cs"
                    int csharp2cuda_temp_216 = (first)->count;
#line 621 "VectorModule.cs"
                    csharp2cuda_temp_215 = ((index) >= (csharp2cuda_temp_216));
                }
                else
                {
#line 621 "VectorModule.cs"
                    csharp2cuda_temp_215 = true;
                }
                if (csharp2cuda_temp_215)
                {
#line 622 "VectorModule.cs"
#line 622 "VectorModule.cs"
                    int* csharp2cuda_temp_217 = &((output)->valid);
                    (*(csharp2cuda_temp_217) = 0);
                }
                else
                {
#line 624 "VectorModule.cs"
#line 624 "VectorModule.cs"
                    float* csharp2cuda_temp_218 = &((output)->scalar_value);
#line 624 "VectorModule.cs"
                    float csharp2cuda_temp_219 = (a)[index];
                    (*(csharp2cuda_temp_218) = csharp2cuda_temp_219);
                }
            }
#line 626 "VectorModule.cs"
            break;
#line 627 "VectorModule.cs"
        case 17:
        case 18:
#line 629 "VectorModule.cs"
            if (((thread) == (0)))
#line 630 "VectorModule.cs"
            {
#line 631 "VectorModule.cs"
                float csharp2cuda_temp_220;
#line 631 "VectorModule.cs"
                if (((opcode) == (17)))
                {
#line 632 "VectorModule.cs"
                    int csharp2cuda_temp_221 = (first)->count;
#line 631 "VectorModule.cs"
                    csharp2cuda_temp_220 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_221);
                }
                else
                {
#line 633 "VectorModule.cs"
                    int csharp2cuda_temp_222 = (first)->count;
#line 633 "VectorModule.cs"
                    float csharp2cuda_temp_223 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_222);
#line 631 "VectorModule.cs"
                    csharp2cuda_temp_220 = mathblocks_square_root(csharp2cuda_temp_223);
                }
#line 631 "VectorModule.cs"
                float norm = csharp2cuda_temp_220;
#line 634 "VectorModule.cs"
#line 634 "VectorModule.cs"
                float* csharp2cuda_temp_224 = &((output)->scalar_value);
                (*(csharp2cuda_temp_224) = norm);
#line 635 "VectorModule.cs"
                if ((!(isfinite(norm))))
                {
#line 635 "VectorModule.cs"
#line 635 "VectorModule.cs"
                    int* csharp2cuda_temp_225 = &((output)->valid);
                    (*(csharp2cuda_temp_225) = 0);
                }
            }
#line 637 "VectorModule.cs"
            break;
#line 638 "VectorModule.cs"
        case 19:
#line 639 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 639 "VectorModule.cs"
#line 639 "VectorModule.cs"
                float* csharp2cuda_temp_226 = &((output)->scalar_value);
#line 639 "VectorModule.cs"
                int csharp2cuda_temp_227 = (first)->count;
                (*(csharp2cuda_temp_226) = ((float)(csharp2cuda_temp_227)));
            }
#line 640 "VectorModule.cs"
            break;
#line 641 "VectorModule.cs"
        case 21:
#line 642 "VectorModule.cs"
            {
#line 643 "VectorModule.cs"
                int count = 0;
#line 644 "VectorModule.cs"
#line 644 "VectorModule.cs"
                float csharp2cuda_temp_228 = (third)->scalar_value;
#line 644 "VectorModule.cs"
                int* csharp2cuda_temp_229 = &(count);
#line 644 "VectorModule.cs"
                bool csharp2cuda_temp_230 = mathblocks_nonnegative_integer(csharp2cuda_temp_228, csharp2cuda_temp_229);
#line 644 "VectorModule.cs"
                bool csharp2cuda_temp_231;
#line 644 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_230))))
                {
#line 644 "VectorModule.cs"
                    csharp2cuda_temp_231 = ((count) <= (0));
                }
                else
                {
#line 644 "VectorModule.cs"
                    csharp2cuda_temp_231 = true;
                }
#line 644 "VectorModule.cs"
                bool csharp2cuda_temp_232;
#line 644 "VectorModule.cs"
                if (!(csharp2cuda_temp_231))
                {
#line 644 "VectorModule.cs"
                    csharp2cuda_temp_232 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 644 "VectorModule.cs"
                    csharp2cuda_temp_232 = true;
                }
                if (csharp2cuda_temp_232)
#line 645 "VectorModule.cs"
                {
#line 646 "VectorModule.cs"
                    if (((thread) == (0)))
                    {
#line 646 "VectorModule.cs"
#line 646 "VectorModule.cs"
                        int* csharp2cuda_temp_233 = &((output)->valid);
                        (*(csharp2cuda_temp_233) = 0);
                    }
#line 647 "VectorModule.cs"
                    break;
                }
#line 649 "VectorModule.cs"
#line 649 "VectorModule.cs"
                bool csharp2cuda_temp_234 = mathblocks_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_234)))
                {
#line 650 "VectorModule.cs"
                    break;
                }
#line 651 "VectorModule.cs"
                __syncthreads();
#line 652 "VectorModule.cs"
                if ((output)->valid)
#line 653 "VectorModule.cs"
                {
#line 654 "VectorModule.cs"
                    float start = (first)->scalar_value;
#line 655 "VectorModule.cs"
                    float end = (second)->scalar_value;
#line 656 "VectorModule.cs"
                    int csharp2cuda_temp_235 = (output)->count;
#line 656 "VectorModule.cs"
                    float csharp2cuda_temp_236;
#line 656 "VectorModule.cs"
                    if (((csharp2cuda_temp_235) == (1)))
                    {
#line 656 "VectorModule.cs"
                        csharp2cuda_temp_236 = 0.0f;
                    }
                    else
                    {
#line 656 "VectorModule.cs"
                        int csharp2cuda_temp_237 = (output)->count;
#line 656 "VectorModule.cs"
                        csharp2cuda_temp_236 = __fdiv_rn(__fsub_rn(end, start), ((float)(csharp2cuda_i32_sub(csharp2cuda_temp_237, 1))));
                    }
#line 656 "VectorModule.cs"
                    float step = csharp2cuda_temp_236;
#line 657 "VectorModule.cs"
                    {
#line 657 "VectorModule.cs"
                        int index = thread;
                        while (true)
                        {
#line 657 "VectorModule.cs"
                            int csharp2cuda_temp_240 = (output)->count;
                            if (!(((index) < (csharp2cuda_temp_240))))
                                break;
#line 658 "VectorModule.cs"
                            {
#line 660 "VectorModule.cs"
#line 660 "VectorModule.cs"
                                float* csharp2cuda_temp_241 = &((result)[index]);
#line 660 "VectorModule.cs"
                                int csharp2cuda_temp_242 = (output)->count;
#line 660 "VectorModule.cs"
                                float csharp2cuda_temp_243;
#line 660 "VectorModule.cs"
                                if (((csharp2cuda_temp_242) == (1)))
                                {
#line 660 "VectorModule.cs"
                                    csharp2cuda_temp_243 = start;
                                }
                                else
                                {
#line 660 "VectorModule.cs"
                                    int csharp2cuda_temp_244 = (output)->count;
#line 660 "VectorModule.cs"
                                    float csharp2cuda_temp_245;
#line 660 "VectorModule.cs"
                                    if (((index) == (csharp2cuda_i32_sub(csharp2cuda_temp_244, 1))))
                                    {
#line 660 "VectorModule.cs"
                                        csharp2cuda_temp_245 = end;
                                    }
                                    else
                                    {
#line 660 "VectorModule.cs"
                                        csharp2cuda_temp_245 = __fadd_rn(start, __fmul_rn(step, ((float)(index))));
                                    }
#line 660 "VectorModule.cs"
                                    csharp2cuda_temp_243 = csharp2cuda_temp_245;
                                }
                                (*(csharp2cuda_temp_241) = csharp2cuda_temp_243);
#line 661 "VectorModule.cs"
#line 661 "VectorModule.cs"
                                float csharp2cuda_temp_246 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_246))))
                                {
#line 661 "VectorModule.cs"
                                    atomicExch(&((output)->valid), 0);
                                }
                            }
#line 657 "VectorModule.cs"
                            int* csharp2cuda_temp_238 = &(index);
#line 657 "VectorModule.cs"
                            int csharp2cuda_temp_239 = *(csharp2cuda_temp_238);
                            (*(csharp2cuda_temp_238) = csharp2cuda_i32_add(csharp2cuda_temp_239, blockDim.x));
                        }
                    }
                }
#line 664 "VectorModule.cs"
                break;
            }
#line 666 "VectorModule.cs"
        case 22:
        case 25:
#line 668 "VectorModule.cs"
            if (((thread) == (0)))
#line 669 "VectorModule.cs"
            {
#line 670 "VectorModule.cs"
#line 670 "VectorModule.cs"
                int csharp2cuda_temp_247 = (first)->count;
                if (((csharp2cuda_temp_247) <= (0)))
#line 671 "VectorModule.cs"
                {
#line 672 "VectorModule.cs"
#line 672 "VectorModule.cs"
                    int* csharp2cuda_temp_248 = &((output)->valid);
                    (*(csharp2cuda_temp_248) = 0);
#line 673 "VectorModule.cs"
                    break;
                }
#line 675 "VectorModule.cs"
                float selected = (a)[0];
#line 676 "VectorModule.cs"
                {
#line 676 "VectorModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 676 "VectorModule.cs"
                        int csharp2cuda_temp_250 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_250))))
                            break;
#line 677 "VectorModule.cs"
#line 677 "VectorModule.cs"
                        float* csharp2cuda_temp_251 = &(selected);
#line 677 "VectorModule.cs"
                        float csharp2cuda_temp_252;
#line 677 "VectorModule.cs"
                        if (((opcode) == (22)))
                        {
#line 678 "VectorModule.cs"
                            float csharp2cuda_temp_253 = (a)[index];
#line 677 "VectorModule.cs"
                            csharp2cuda_temp_252 = mathblocks_maximum(selected, csharp2cuda_temp_253);
                        }
                        else
                        {
#line 679 "VectorModule.cs"
                            float csharp2cuda_temp_254 = (a)[index];
#line 677 "VectorModule.cs"
                            csharp2cuda_temp_252 = mathblocks_minimum(selected, csharp2cuda_temp_254);
                        }
                        (*(csharp2cuda_temp_251) = csharp2cuda_temp_252);
#line 676 "VectorModule.cs"
                        int* csharp2cuda_temp_249 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_249));
                    }
                }
#line 680 "VectorModule.cs"
#line 680 "VectorModule.cs"
                float* csharp2cuda_temp_255 = &((output)->scalar_value);
                (*(csharp2cuda_temp_255) = selected);
            }
#line 682 "VectorModule.cs"
            break;
#line 683 "VectorModule.cs"
        case 23:
        case 48:
#line 685 "VectorModule.cs"
            if (((thread) == (0)))
#line 686 "VectorModule.cs"
            {
#line 687 "VectorModule.cs"
                int csharp2cuda_temp_256 = (first)->count;
#line 687 "VectorModule.cs"
                float sum = mathblocks_compensated_sum(a, csharp2cuda_temp_256);
#line 688 "VectorModule.cs"
#line 688 "VectorModule.cs"
                float* csharp2cuda_temp_257 = &((output)->scalar_value);
#line 688 "VectorModule.cs"
                float csharp2cuda_temp_258;
#line 688 "VectorModule.cs"
                if (((opcode) == (23)))
                {
#line 688 "VectorModule.cs"
                    int csharp2cuda_temp_259 = (first)->count;
#line 688 "VectorModule.cs"
                    csharp2cuda_temp_258 = __fdiv_rn(sum, ((float)(csharp2cuda_temp_259)));
                }
                else
                {
#line 688 "VectorModule.cs"
                    csharp2cuda_temp_258 = sum;
                }
                (*(csharp2cuda_temp_257) = csharp2cuda_temp_258);
#line 689 "VectorModule.cs"
#line 689 "VectorModule.cs"
                float csharp2cuda_temp_260 = (output)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_260))))
                {
#line 689 "VectorModule.cs"
#line 689 "VectorModule.cs"
                    int* csharp2cuda_temp_261 = &((output)->valid);
                    (*(csharp2cuda_temp_261) = 0);
                }
            }
#line 691 "VectorModule.cs"
            break;
#line 692 "VectorModule.cs"
        case 24:
        case 35:
#line 694 "VectorModule.cs"
            if (((thread) == (0)))
#line 695 "VectorModule.cs"
            {
#line 696 "VectorModule.cs"
                float csharp2cuda_temp_262;
#line 696 "VectorModule.cs"
                if (((opcode) == (24)))
                {
#line 696 "VectorModule.cs"
                    csharp2cuda_temp_262 = 0.5f;
                }
                else
                {
#line 696 "VectorModule.cs"
                    csharp2cuda_temp_262 = (second)->scalar_value;
                }
#line 696 "VectorModule.cs"
                float probability = csharp2cuda_temp_262;
#line 697 "VectorModule.cs"
#line 697 "VectorModule.cs"
                int csharp2cuda_temp_263 = (first)->count;
#line 697 "VectorModule.cs"
                bool csharp2cuda_temp_264;
#line 697 "VectorModule.cs"
                if (!(((csharp2cuda_temp_263) <= (0))))
                {
#line 697 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_265 = (output)->scratch_pointer;
#line 697 "VectorModule.cs"
                    csharp2cuda_temp_264 = ((csharp2cuda_temp_265) == (((unsigned long long)(0))));
                }
                else
                {
#line 697 "VectorModule.cs"
                    csharp2cuda_temp_264 = true;
                }
#line 697 "VectorModule.cs"
                bool csharp2cuda_temp_266;
#line 697 "VectorModule.cs"
                if (!(csharp2cuda_temp_264))
                {
#line 697 "VectorModule.cs"
                    csharp2cuda_temp_266 = ((probability) < (0.0f));
                }
                else
                {
#line 697 "VectorModule.cs"
                    csharp2cuda_temp_266 = true;
                }
#line 697 "VectorModule.cs"
                bool csharp2cuda_temp_267;
#line 697 "VectorModule.cs"
                if (!(csharp2cuda_temp_266))
                {
#line 697 "VectorModule.cs"
                    csharp2cuda_temp_267 = ((probability) > (1.0f));
                }
                else
                {
#line 697 "VectorModule.cs"
                    csharp2cuda_temp_267 = true;
                }
                if (csharp2cuda_temp_267)
                {
#line 699 "VectorModule.cs"
#line 699 "VectorModule.cs"
                    int* csharp2cuda_temp_268 = &((output)->valid);
                    (*(csharp2cuda_temp_268) = 0);
                }
                else
#line 701 "VectorModule.cs"
                {
#line 702 "VectorModule.cs"
#line 702 "VectorModule.cs"
                    float* csharp2cuda_temp_269 = &((output)->scalar_value);
#line 702 "VectorModule.cs"
                    float csharp2cuda_temp_270 = mathblocks_quantile(first, output, probability);
                    (*(csharp2cuda_temp_269) = csharp2cuda_temp_270);
#line 703 "VectorModule.cs"
#line 703 "VectorModule.cs"
                    float csharp2cuda_temp_271 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_271))))
                    {
#line 703 "VectorModule.cs"
#line 703 "VectorModule.cs"
                        int* csharp2cuda_temp_272 = &((output)->valid);
                        (*(csharp2cuda_temp_272) = 0);
                    }
                }
            }
#line 706 "VectorModule.cs"
            break;
#line 707 "VectorModule.cs"
        case 28:
        case 29:
#line 709 "VectorModule.cs"
#line 709 "VectorModule.cs"
            int csharp2cuda_temp_273 = (first)->count;
#line 709 "VectorModule.cs"
            bool csharp2cuda_temp_274 = mathblocks_set_vector_shape(output, csharp2cuda_temp_273);
            if ((!(csharp2cuda_temp_274)))
            {
#line 710 "VectorModule.cs"
                break;
            }
#line 711 "VectorModule.cs"
            if (((thread) == (0)))
#line 712 "VectorModule.cs"
            {
#line 713 "VectorModule.cs"
#line 713 "VectorModule.cs"
                float* csharp2cuda_temp_275 = &((output)->scalar_value);
#line 713 "VectorModule.cs"
                float csharp2cuda_temp_276;
#line 713 "VectorModule.cs"
                if (((opcode) == (28)))
                {
#line 714 "VectorModule.cs"
                    int csharp2cuda_temp_277 = (first)->count;
#line 713 "VectorModule.cs"
                    csharp2cuda_temp_276 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_277);
                }
                else
                {
#line 715 "VectorModule.cs"
                    int csharp2cuda_temp_278 = (first)->count;
#line 715 "VectorModule.cs"
                    float csharp2cuda_temp_279 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_278);
#line 713 "VectorModule.cs"
                    csharp2cuda_temp_276 = mathblocks_square_root(csharp2cuda_temp_279);
                }
                (*(csharp2cuda_temp_275) = csharp2cuda_temp_276);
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
                    bool csharp2cuda_temp_282 = (output)->valid;
#line 721 "VectorModule.cs"
                    bool csharp2cuda_temp_283;
#line 721 "VectorModule.cs"
                    if (csharp2cuda_temp_282)
                    {
#line 721 "VectorModule.cs"
                        int csharp2cuda_temp_284 = (first)->count;
#line 721 "VectorModule.cs"
                        csharp2cuda_temp_283 = ((index) < (csharp2cuda_temp_284));
                    }
                    else
                    {
#line 721 "VectorModule.cs"
                        csharp2cuda_temp_283 = false;
                    }
                    if (!(csharp2cuda_temp_283))
                        break;
#line 722 "VectorModule.cs"
                    {
#line 723 "VectorModule.cs"
#line 723 "VectorModule.cs"
                        float* csharp2cuda_temp_285 = &((result)[index]);
#line 723 "VectorModule.cs"
                        float csharp2cuda_temp_286 = (a)[index];
#line 723 "VectorModule.cs"
                        float csharp2cuda_temp_287 = (output)->scalar_value;
#line 723 "VectorModule.cs"
                        float csharp2cuda_temp_288 = __fdiv_rn(1.0f, csharp2cuda_temp_287);
                        (*(csharp2cuda_temp_285) = __fmul_rn(csharp2cuda_temp_286, csharp2cuda_temp_288));
#line 724 "VectorModule.cs"
#line 724 "VectorModule.cs"
                        float csharp2cuda_temp_289 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_289))))
                        {
#line 724 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 721 "VectorModule.cs"
                    int* csharp2cuda_temp_280 = &(index);
#line 721 "VectorModule.cs"
                    int csharp2cuda_temp_281 = *(csharp2cuda_temp_280);
                    (*(csharp2cuda_temp_280) = csharp2cuda_i32_add(csharp2cuda_temp_281, blockDim.x));
                }
            }
#line 726 "VectorModule.cs"
            break;
#line 727 "VectorModule.cs"
        case 30:
#line 728 "VectorModule.cs"
#line 728 "VectorModule.cs"
            bool csharp2cuda_temp_290 = mathblocks_set_vector_shape(output, 2);
            if ((!(csharp2cuda_temp_290)))
            {
#line 729 "VectorModule.cs"
                break;
            }
#line 730 "VectorModule.cs"
            if (((thread) == (0)))
#line 731 "VectorModule.cs"
            {
#line 732 "VectorModule.cs"
#line 732 "VectorModule.cs"
                float* csharp2cuda_temp_291 = &((result)[0]);
#line 732 "VectorModule.cs"
                float csharp2cuda_temp_292 = (first)->scalar_value;
                (*(csharp2cuda_temp_291) = csharp2cuda_temp_292);
#line 733 "VectorModule.cs"
#line 733 "VectorModule.cs"
                float* csharp2cuda_temp_293 = &((result)[1]);
#line 733 "VectorModule.cs"
                float csharp2cuda_temp_294 = (second)->scalar_value;
                (*(csharp2cuda_temp_293) = csharp2cuda_temp_294);
            }
#line 735 "VectorModule.cs"
            break;
#line 736 "VectorModule.cs"
        case 31:
        case 41:
        case 45:
#line 739 "VectorModule.cs"
#line 739 "VectorModule.cs"
            int csharp2cuda_temp_295 = (first)->count;
#line 739 "VectorModule.cs"
            bool csharp2cuda_temp_296 = mathblocks_set_vector_shape(output, csharp2cuda_temp_295);
            if ((!(csharp2cuda_temp_296)))
            {
#line 740 "VectorModule.cs"
                break;
            }
#line 741 "VectorModule.cs"
            __syncthreads();
#line 742 "VectorModule.cs"
            {
#line 742 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 742 "VectorModule.cs"
                    bool csharp2cuda_temp_299 = (output)->valid;
#line 742 "VectorModule.cs"
                    bool csharp2cuda_temp_300;
#line 742 "VectorModule.cs"
                    if (csharp2cuda_temp_299)
                    {
#line 742 "VectorModule.cs"
                        int csharp2cuda_temp_301 = (first)->count;
#line 742 "VectorModule.cs"
                        csharp2cuda_temp_300 = ((index) < (csharp2cuda_temp_301));
                    }
                    else
                    {
#line 742 "VectorModule.cs"
                        csharp2cuda_temp_300 = false;
                    }
                    if (!(csharp2cuda_temp_300))
                        break;
#line 743 "VectorModule.cs"
                    {
#line 744 "VectorModule.cs"
                        float csharp2cuda_temp_302;
#line 744 "VectorModule.cs"
                        if (((opcode) == (31)))
                        {
#line 744 "VectorModule.cs"
                            float csharp2cuda_temp_303 = (a)[index];
#line 744 "VectorModule.cs"
                            csharp2cuda_temp_302 = mathblocks_maximum(csharp2cuda_temp_303, 0.0f);
                        }
                        else
                        {
#line 745 "VectorModule.cs"
                            float csharp2cuda_temp_304;
#line 745 "VectorModule.cs"
                            if (((opcode) == (41)))
                            {
#line 745 "VectorModule.cs"
                                float csharp2cuda_temp_305 = (a)[index];
#line 745 "VectorModule.cs"
                                float csharp2cuda_temp_306 = (a)[index];
#line 745 "VectorModule.cs"
                                csharp2cuda_temp_304 = ((float)(csharp2cuda_i32_sub(((((csharp2cuda_temp_305) > (0.0f))) ? 1 : 0), ((((csharp2cuda_temp_306) < (0.0f))) ? 1 : 0))));
                            }
                            else
                            {
#line 746 "VectorModule.cs"
                                float csharp2cuda_temp_307 = (a)[index];
#line 746 "VectorModule.cs"
                                float csharp2cuda_temp_308 = (a)[index];
#line 745 "VectorModule.cs"
                                csharp2cuda_temp_304 = __fmul_rn(csharp2cuda_temp_307, csharp2cuda_temp_308);
                            }
#line 744 "VectorModule.cs"
                            csharp2cuda_temp_302 = csharp2cuda_temp_304;
                        }
#line 744 "VectorModule.cs"
                        float value = csharp2cuda_temp_302;
#line 747 "VectorModule.cs"
#line 747 "VectorModule.cs"
                        float* csharp2cuda_temp_309 = &((result)[index]);
                        (*(csharp2cuda_temp_309) = value);
#line 748 "VectorModule.cs"
#line 748 "VectorModule.cs"
                        bool csharp2cuda_temp_310;
#line 748 "VectorModule.cs"
                        if (((opcode) != (45)))
                        {
#line 748 "VectorModule.cs"
                            float csharp2cuda_temp_311 = (a)[index];
#line 748 "VectorModule.cs"
                            csharp2cuda_temp_310 = (!(isfinite(csharp2cuda_temp_311)));
                        }
                        else
                        {
#line 748 "VectorModule.cs"
                            csharp2cuda_temp_310 = false;
                        }
#line 748 "VectorModule.cs"
                        bool csharp2cuda_temp_312;
#line 748 "VectorModule.cs"
                        if (!(csharp2cuda_temp_310))
                        {
#line 748 "VectorModule.cs"
                            csharp2cuda_temp_312 = (!(isfinite(value)));
                        }
                        else
                        {
#line 748 "VectorModule.cs"
                            csharp2cuda_temp_312 = true;
                        }
                        if (csharp2cuda_temp_312)
                        {
#line 748 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 742 "VectorModule.cs"
                    int* csharp2cuda_temp_297 = &(index);
#line 742 "VectorModule.cs"
                    int csharp2cuda_temp_298 = *(csharp2cuda_temp_297);
                    (*(csharp2cuda_temp_297) = csharp2cuda_i32_add(csharp2cuda_temp_298, blockDim.x));
                }
            }
#line 750 "VectorModule.cs"
            break;
#line 751 "VectorModule.cs"
        case 32:
#line 752 "VectorModule.cs"
#line 752 "VectorModule.cs"
            int csharp2cuda_temp_313 = (first)->count;
#line 752 "VectorModule.cs"
            bool csharp2cuda_temp_314 = mathblocks_set_vector_shape(output, csharp2cuda_temp_313);
            if ((!(csharp2cuda_temp_314)))
            {
#line 753 "VectorModule.cs"
                break;
            }
#line 754 "VectorModule.cs"
            __syncthreads();
#line 755 "VectorModule.cs"
            {
#line 755 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 755 "VectorModule.cs"
                    bool csharp2cuda_temp_317 = (output)->valid;
#line 755 "VectorModule.cs"
                    bool csharp2cuda_temp_318;
#line 755 "VectorModule.cs"
                    if (csharp2cuda_temp_317)
                    {
#line 755 "VectorModule.cs"
                        int csharp2cuda_temp_319 = (first)->count;
#line 755 "VectorModule.cs"
                        csharp2cuda_temp_318 = ((index) < (csharp2cuda_temp_319));
                    }
                    else
                    {
#line 755 "VectorModule.cs"
                        csharp2cuda_temp_318 = false;
                    }
                    if (!(csharp2cuda_temp_318))
                        break;
#line 756 "VectorModule.cs"
                    {
#line 757 "VectorModule.cs"
#line 757 "VectorModule.cs"
                        float* csharp2cuda_temp_320 = &((result)[index]);
#line 757 "VectorModule.cs"
                        float csharp2cuda_temp_321 = (a)[index];
#line 757 "VectorModule.cs"
                        float csharp2cuda_temp_322 = (second)->scalar_value;
                        (*(csharp2cuda_temp_320) = mathblocks_power(csharp2cuda_temp_321, csharp2cuda_temp_322));
#line 758 "VectorModule.cs"
#line 758 "VectorModule.cs"
                        float csharp2cuda_temp_323 = (a)[index];
#line 758 "VectorModule.cs"
                        bool csharp2cuda_temp_324;
#line 758 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_323)))))
                        {
#line 758 "VectorModule.cs"
                            float csharp2cuda_temp_325 = (result)[index];
#line 758 "VectorModule.cs"
                            csharp2cuda_temp_324 = (!(isfinite(csharp2cuda_temp_325)));
                        }
                        else
                        {
#line 758 "VectorModule.cs"
                            csharp2cuda_temp_324 = true;
                        }
                        if (csharp2cuda_temp_324)
                        {
#line 758 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 755 "VectorModule.cs"
                    int* csharp2cuda_temp_315 = &(index);
#line 755 "VectorModule.cs"
                    int csharp2cuda_temp_316 = *(csharp2cuda_temp_315);
                    (*(csharp2cuda_temp_315) = csharp2cuda_i32_add(csharp2cuda_temp_316, blockDim.x));
                }
            }
#line 760 "VectorModule.cs"
            break;
#line 761 "VectorModule.cs"
        case 33:
#line 762 "VectorModule.cs"
#line 762 "VectorModule.cs"
            int csharp2cuda_temp_326 = (first)->count;
#line 762 "VectorModule.cs"
            bool csharp2cuda_temp_327 = mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_326, 1));
            if ((!(csharp2cuda_temp_327)))
            {
#line 763 "VectorModule.cs"
                break;
            }
#line 764 "VectorModule.cs"
            __syncthreads();
#line 765 "VectorModule.cs"
#line 765 "VectorModule.cs"
            bool csharp2cuda_temp_328;
#line 765 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 765 "VectorModule.cs"
                csharp2cuda_temp_328 = (output)->valid;
            }
            else
            {
#line 765 "VectorModule.cs"
                csharp2cuda_temp_328 = false;
            }
            if (csharp2cuda_temp_328)
#line 766 "VectorModule.cs"
            {
#line 767 "VectorModule.cs"
#line 767 "VectorModule.cs"
                float* csharp2cuda_temp_329 = &((result)[0]);
#line 767 "VectorModule.cs"
                float csharp2cuda_temp_330 = (second)->scalar_value;
                (*(csharp2cuda_temp_329) = csharp2cuda_temp_330);
#line 768 "VectorModule.cs"
#line 768 "VectorModule.cs"
                float csharp2cuda_temp_331 = (second)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_331))))
                {
#line 768 "VectorModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 770 "VectorModule.cs"
            {
#line 770 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 770 "VectorModule.cs"
                    bool csharp2cuda_temp_334 = (output)->valid;
#line 770 "VectorModule.cs"
                    bool csharp2cuda_temp_335;
#line 770 "VectorModule.cs"
                    if (csharp2cuda_temp_334)
                    {
#line 770 "VectorModule.cs"
                        int csharp2cuda_temp_336 = (first)->count;
#line 770 "VectorModule.cs"
                        csharp2cuda_temp_335 = ((index) < (csharp2cuda_temp_336));
                    }
                    else
                    {
#line 770 "VectorModule.cs"
                        csharp2cuda_temp_335 = false;
                    }
                    if (!(csharp2cuda_temp_335))
                        break;
#line 771 "VectorModule.cs"
                    {
#line 772 "VectorModule.cs"
#line 772 "VectorModule.cs"
                        float* csharp2cuda_temp_337 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 772 "VectorModule.cs"
                        float csharp2cuda_temp_338 = (a)[index];
                        (*(csharp2cuda_temp_337) = csharp2cuda_temp_338);
#line 773 "VectorModule.cs"
#line 773 "VectorModule.cs"
                        float csharp2cuda_temp_339 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_339))))
                        {
#line 773 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 770 "VectorModule.cs"
                    int* csharp2cuda_temp_332 = &(index);
#line 770 "VectorModule.cs"
                    int csharp2cuda_temp_333 = *(csharp2cuda_temp_332);
                    (*(csharp2cuda_temp_332) = csharp2cuda_i32_add(csharp2cuda_temp_333, blockDim.x));
                }
            }
#line 775 "VectorModule.cs"
            break;
#line 776 "VectorModule.cs"
        case 34:
#line 777 "VectorModule.cs"
            if (((thread) == (0)))
#line 778 "VectorModule.cs"
            {
#line 779 "VectorModule.cs"
                float product = 1.0f;
#line 780 "VectorModule.cs"
                {
#line 780 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 780 "VectorModule.cs"
                        int csharp2cuda_temp_341 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_341))))
                            break;
#line 780 "VectorModule.cs"
#line 780 "VectorModule.cs"
                        float* csharp2cuda_temp_342 = &(product);
#line 780 "VectorModule.cs"
                        float csharp2cuda_temp_343 = *(csharp2cuda_temp_342);
#line 780 "VectorModule.cs"
                        float csharp2cuda_temp_344 = (a)[index];
                        (*(csharp2cuda_temp_342) = __fmul_rn(csharp2cuda_temp_343, csharp2cuda_temp_344));
#line 780 "VectorModule.cs"
                        int* csharp2cuda_temp_340 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_340));
                    }
                }
#line 781 "VectorModule.cs"
#line 781 "VectorModule.cs"
                float* csharp2cuda_temp_345 = &((output)->scalar_value);
                (*(csharp2cuda_temp_345) = product);
#line 782 "VectorModule.cs"
                if ((!(isfinite(product))))
                {
#line 782 "VectorModule.cs"
#line 782 "VectorModule.cs"
                    int* csharp2cuda_temp_346 = &((output)->valid);
                    (*(csharp2cuda_temp_346) = 0);
                }
            }
#line 784 "VectorModule.cs"
            break;
#line 785 "VectorModule.cs"
        case 36:
#line 786 "VectorModule.cs"
#line 786 "VectorModule.cs"
            int csharp2cuda_temp_347 = (first)->count;
#line 786 "VectorModule.cs"
            bool csharp2cuda_temp_348 = mathblocks_set_vector_shape(output, csharp2cuda_temp_347);
            if ((!(csharp2cuda_temp_348)))
            {
#line 787 "VectorModule.cs"
                break;
            }
#line 788 "VectorModule.cs"
            __syncthreads();
#line 789 "VectorModule.cs"
            {
#line 789 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 789 "VectorModule.cs"
                    bool csharp2cuda_temp_351 = (output)->valid;
#line 789 "VectorModule.cs"
                    bool csharp2cuda_temp_352;
#line 789 "VectorModule.cs"
                    if (csharp2cuda_temp_351)
                    {
#line 789 "VectorModule.cs"
                        int csharp2cuda_temp_353 = (first)->count;
#line 789 "VectorModule.cs"
                        csharp2cuda_temp_352 = ((index) < (csharp2cuda_temp_353));
                    }
                    else
                    {
#line 789 "VectorModule.cs"
                        csharp2cuda_temp_352 = false;
                    }
                    if (!(csharp2cuda_temp_352))
                        break;
#line 790 "VectorModule.cs"
                    {
#line 793 "VectorModule.cs"
#line 793 "VectorModule.cs"
                        float* csharp2cuda_temp_354 = &((result)[index]);
#line 793 "VectorModule.cs"
                        int csharp2cuda_temp_355 = (first)->count;
#line 793 "VectorModule.cs"
                        float csharp2cuda_temp_356 = mathblocks_vector_rank_at(a, csharp2cuda_temp_355, index);
                        (*(csharp2cuda_temp_354) = csharp2cuda_temp_356);
#line 794 "VectorModule.cs"
#line 794 "VectorModule.cs"
                        float csharp2cuda_temp_357 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_357))))
                        {
#line 794 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 789 "VectorModule.cs"
                    int* csharp2cuda_temp_349 = &(index);
#line 789 "VectorModule.cs"
                    int csharp2cuda_temp_350 = *(csharp2cuda_temp_349);
                    (*(csharp2cuda_temp_349) = csharp2cuda_i32_add(csharp2cuda_temp_350, blockDim.x));
                }
            }
#line 796 "VectorModule.cs"
            break;
#line 797 "VectorModule.cs"
        case 37:
#line 798 "VectorModule.cs"
            {
#line 799 "VectorModule.cs"
                int count = 0;
#line 800 "VectorModule.cs"
#line 800 "VectorModule.cs"
                float csharp2cuda_temp_358 = (second)->scalar_value;
#line 800 "VectorModule.cs"
                int* csharp2cuda_temp_359 = &(count);
#line 800 "VectorModule.cs"
                bool csharp2cuda_temp_360 = mathblocks_nonnegative_integer(csharp2cuda_temp_358, csharp2cuda_temp_359);
#line 800 "VectorModule.cs"
                bool csharp2cuda_temp_361;
#line 800 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_360))))
                {
#line 800 "VectorModule.cs"
                    csharp2cuda_temp_361 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 800 "VectorModule.cs"
                    csharp2cuda_temp_361 = true;
                }
                if (csharp2cuda_temp_361)
#line 801 "VectorModule.cs"
                {
#line 802 "VectorModule.cs"
                    if (((thread) == (0)))
                    {
#line 802 "VectorModule.cs"
#line 802 "VectorModule.cs"
                        int* csharp2cuda_temp_362 = &((output)->valid);
                        (*(csharp2cuda_temp_362) = 0);
                    }
#line 803 "VectorModule.cs"
                    break;
                }
#line 805 "VectorModule.cs"
#line 805 "VectorModule.cs"
                bool csharp2cuda_temp_363 = mathblocks_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_363)))
                {
#line 806 "VectorModule.cs"
                    break;
                }
#line 807 "VectorModule.cs"
                __syncthreads();
#line 808 "VectorModule.cs"
                {
#line 808 "VectorModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 808 "VectorModule.cs"
                        bool csharp2cuda_temp_366 = (output)->valid;
#line 808 "VectorModule.cs"
                        bool csharp2cuda_temp_367;
#line 808 "VectorModule.cs"
                        if (csharp2cuda_temp_366)
                        {
#line 808 "VectorModule.cs"
                            int csharp2cuda_temp_368 = (output)->count;
#line 808 "VectorModule.cs"
                            csharp2cuda_temp_367 = ((index) < (csharp2cuda_temp_368));
                        }
                        else
                        {
#line 808 "VectorModule.cs"
                            csharp2cuda_temp_367 = false;
                        }
                        if (!(csharp2cuda_temp_367))
                            break;
#line 809 "VectorModule.cs"
#line 809 "VectorModule.cs"
                        float* csharp2cuda_temp_369 = &((result)[index]);
#line 809 "VectorModule.cs"
                        float csharp2cuda_temp_370 = (first)->scalar_value;
                        (*(csharp2cuda_temp_369) = csharp2cuda_temp_370);
#line 808 "VectorModule.cs"
                        int* csharp2cuda_temp_364 = &(index);
#line 808 "VectorModule.cs"
                        int csharp2cuda_temp_365 = *(csharp2cuda_temp_364);
                        (*(csharp2cuda_temp_364) = csharp2cuda_i32_add(csharp2cuda_temp_365, blockDim.x));
                    }
                }
#line 810 "VectorModule.cs"
                break;
            }
#line 812 "VectorModule.cs"
        case 38:
#line 813 "VectorModule.cs"
#line 813 "VectorModule.cs"
            int csharp2cuda_temp_371 = (first)->count;
#line 813 "VectorModule.cs"
            bool csharp2cuda_temp_372 = mathblocks_set_vector_shape(output, csharp2cuda_temp_371);
            if ((!(csharp2cuda_temp_372)))
            {
#line 814 "VectorModule.cs"
                break;
            }
#line 815 "VectorModule.cs"
            __syncthreads();
#line 816 "VectorModule.cs"
            {
#line 816 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 816 "VectorModule.cs"
                    bool csharp2cuda_temp_375 = (output)->valid;
#line 816 "VectorModule.cs"
                    bool csharp2cuda_temp_376;
#line 816 "VectorModule.cs"
                    if (csharp2cuda_temp_375)
                    {
#line 816 "VectorModule.cs"
                        int csharp2cuda_temp_377 = (first)->count;
#line 816 "VectorModule.cs"
                        csharp2cuda_temp_376 = ((index) < (csharp2cuda_temp_377));
                    }
                    else
                    {
#line 816 "VectorModule.cs"
                        csharp2cuda_temp_376 = false;
                    }
                    if (!(csharp2cuda_temp_376))
                        break;
#line 817 "VectorModule.cs"
                    {
#line 818 "VectorModule.cs"
#line 818 "VectorModule.cs"
                        float* csharp2cuda_temp_378 = &((result)[index]);
#line 818 "VectorModule.cs"
                        int csharp2cuda_temp_379 = (first)->count;
#line 818 "VectorModule.cs"
                        float csharp2cuda_temp_380 = (a)[csharp2cuda_i32_sub(csharp2cuda_i32_sub(csharp2cuda_temp_379, index), 1)];
                        (*(csharp2cuda_temp_378) = csharp2cuda_temp_380);
#line 819 "VectorModule.cs"
#line 819 "VectorModule.cs"
                        float csharp2cuda_temp_381 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_381))))
                        {
#line 819 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 816 "VectorModule.cs"
                    int* csharp2cuda_temp_373 = &(index);
#line 816 "VectorModule.cs"
                    int csharp2cuda_temp_374 = *(csharp2cuda_temp_373);
                    (*(csharp2cuda_temp_373) = csharp2cuda_i32_add(csharp2cuda_temp_374, blockDim.x));
                }
            }
#line 821 "VectorModule.cs"
            break;
#line 822 "VectorModule.cs"
        case 39:
#line 823 "VectorModule.cs"
#line 823 "VectorModule.cs"
            int csharp2cuda_temp_382 = (first)->count;
#line 823 "VectorModule.cs"
            bool csharp2cuda_temp_383 = mathblocks_set_vector_shape(output, csharp2cuda_temp_382);
            if ((!(csharp2cuda_temp_383)))
            {
#line 824 "VectorModule.cs"
                break;
            }
#line 825 "VectorModule.cs"
            __syncthreads();
#line 826 "VectorModule.cs"
            {
#line 826 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 826 "VectorModule.cs"
                    bool csharp2cuda_temp_386 = (output)->valid;
#line 826 "VectorModule.cs"
                    bool csharp2cuda_temp_387;
#line 826 "VectorModule.cs"
                    if (csharp2cuda_temp_386)
                    {
#line 826 "VectorModule.cs"
                        int csharp2cuda_temp_388 = (first)->count;
#line 826 "VectorModule.cs"
                        csharp2cuda_temp_387 = ((index) < (csharp2cuda_temp_388));
                    }
                    else
                    {
#line 826 "VectorModule.cs"
                        csharp2cuda_temp_387 = false;
                    }
                    if (!(csharp2cuda_temp_387))
                        break;
#line 827 "VectorModule.cs"
                    {
#line 828 "VectorModule.cs"
#line 828 "VectorModule.cs"
                        float* csharp2cuda_temp_389 = &((result)[index]);
#line 828 "VectorModule.cs"
                        float csharp2cuda_temp_390 = (a)[index];
#line 828 "VectorModule.cs"
                        float csharp2cuda_temp_391 = (second)->scalar_value;
                        (*(csharp2cuda_temp_389) = __fmul_rn(csharp2cuda_temp_390, csharp2cuda_temp_391));
#line 830 "VectorModule.cs"
#line 830 "VectorModule.cs"
                        float csharp2cuda_temp_392 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_392))))
                        {
#line 830 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 826 "VectorModule.cs"
                    int* csharp2cuda_temp_384 = &(index);
#line 826 "VectorModule.cs"
                    int csharp2cuda_temp_385 = *(csharp2cuda_temp_384);
                    (*(csharp2cuda_temp_384) = csharp2cuda_i32_add(csharp2cuda_temp_385, blockDim.x));
                }
            }
#line 832 "VectorModule.cs"
            break;
#line 833 "VectorModule.cs"
        case 40:
#line 834 "VectorModule.cs"
#line 834 "VectorModule.cs"
            int csharp2cuda_temp_393 = (first)->count;
#line 834 "VectorModule.cs"
            bool csharp2cuda_temp_394 = mathblocks_set_vector_shape(output, csharp2cuda_temp_393);
            if ((!(csharp2cuda_temp_394)))
            {
#line 835 "VectorModule.cs"
                break;
            }
#line 836 "VectorModule.cs"
            if (((thread) == (0)))
#line 837 "VectorModule.cs"
            {
#line 838 "VectorModule.cs"
#line 838 "VectorModule.cs"
                int csharp2cuda_temp_395 = (first)->count;
#line 838 "VectorModule.cs"
                int csharp2cuda_temp_396 = (second)->count;
#line 838 "VectorModule.cs"
                bool csharp2cuda_temp_397;
#line 838 "VectorModule.cs"
                if (!(((csharp2cuda_temp_395) != (csharp2cuda_temp_396))))
                {
#line 838 "VectorModule.cs"
                    int csharp2cuda_temp_398 = (first)->count;
#line 838 "VectorModule.cs"
                    int csharp2cuda_temp_399 = (third)->count;
#line 838 "VectorModule.cs"
                    csharp2cuda_temp_397 = ((csharp2cuda_temp_398) != (csharp2cuda_temp_399));
                }
                else
                {
#line 838 "VectorModule.cs"
                    csharp2cuda_temp_397 = true;
                }
                if (csharp2cuda_temp_397)
                {
#line 838 "VectorModule.cs"
#line 838 "VectorModule.cs"
                    int* csharp2cuda_temp_400 = &((output)->valid);
                    (*(csharp2cuda_temp_400) = 0);
                }
            }
#line 840 "VectorModule.cs"
            __syncthreads();
#line 841 "VectorModule.cs"
            {
#line 841 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 841 "VectorModule.cs"
                    bool csharp2cuda_temp_403 = (output)->valid;
#line 841 "VectorModule.cs"
                    bool csharp2cuda_temp_404;
#line 841 "VectorModule.cs"
                    if (csharp2cuda_temp_403)
                    {
#line 841 "VectorModule.cs"
                        int csharp2cuda_temp_405 = (first)->count;
#line 841 "VectorModule.cs"
                        csharp2cuda_temp_404 = ((index) < (csharp2cuda_temp_405));
                    }
                    else
                    {
#line 841 "VectorModule.cs"
                        csharp2cuda_temp_404 = false;
                    }
                    if (!(csharp2cuda_temp_404))
                        break;
#line 842 "VectorModule.cs"
                    {
#line 844 "VectorModule.cs"
#line 844 "VectorModule.cs"
                        float csharp2cuda_temp_406 = (b)[index];
#line 844 "VectorModule.cs"
                        bool csharp2cuda_temp_407;
#line 844 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_406)))))
                        {
#line 844 "VectorModule.cs"
                            float csharp2cuda_temp_408 = (c)[index];
#line 844 "VectorModule.cs"
                            csharp2cuda_temp_407 = (!(isfinite(csharp2cuda_temp_408)));
                        }
                        else
                        {
#line 844 "VectorModule.cs"
                            csharp2cuda_temp_407 = true;
                        }
                        if (csharp2cuda_temp_407)
                        {
#line 844 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 845 "VectorModule.cs"
#line 845 "VectorModule.cs"
                        float* csharp2cuda_temp_409 = &((result)[index]);
#line 845 "VectorModule.cs"
                        bool csharp2cuda_temp_410 = (boolean_a)[index];
#line 845 "VectorModule.cs"
                        float csharp2cuda_temp_411;
#line 845 "VectorModule.cs"
                        if (csharp2cuda_temp_410)
                        {
#line 845 "VectorModule.cs"
                            csharp2cuda_temp_411 = (b)[index];
                        }
                        else
                        {
#line 845 "VectorModule.cs"
                            csharp2cuda_temp_411 = (c)[index];
                        }
                        (*(csharp2cuda_temp_409) = csharp2cuda_temp_411);
                    }
#line 841 "VectorModule.cs"
                    int* csharp2cuda_temp_401 = &(index);
#line 841 "VectorModule.cs"
                    int csharp2cuda_temp_402 = *(csharp2cuda_temp_401);
                    (*(csharp2cuda_temp_401) = csharp2cuda_i32_add(csharp2cuda_temp_402, blockDim.x));
                }
            }
#line 847 "VectorModule.cs"
            break;
#line 848 "VectorModule.cs"
        case 42:
#line 849 "VectorModule.cs"
            {
#line 850 "VectorModule.cs"
                int slice_start = 0;
#line 851 "VectorModule.cs"
                int length = 0;
#line 852 "VectorModule.cs"
#line 852 "VectorModule.cs"
                float csharp2cuda_temp_412 = (second)->scalar_value;
#line 852 "VectorModule.cs"
                int* csharp2cuda_temp_413 = &(slice_start);
#line 852 "VectorModule.cs"
                bool csharp2cuda_temp_414 = mathblocks_nonnegative_integer(csharp2cuda_temp_412, csharp2cuda_temp_413);
#line 852 "VectorModule.cs"
                bool csharp2cuda_temp_415;
#line 852 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_414))))
                {
#line 853 "VectorModule.cs"
                    float csharp2cuda_temp_416 = (third)->scalar_value;
#line 853 "VectorModule.cs"
                    int* csharp2cuda_temp_417 = &(length);
#line 853 "VectorModule.cs"
                    bool csharp2cuda_temp_418 = mathblocks_nonnegative_integer(csharp2cuda_temp_416, csharp2cuda_temp_417);
#line 852 "VectorModule.cs"
                    csharp2cuda_temp_415 = (!(csharp2cuda_temp_418));
                }
                else
                {
#line 852 "VectorModule.cs"
                    csharp2cuda_temp_415 = true;
                }
#line 852 "VectorModule.cs"
                bool csharp2cuda_temp_419;
#line 852 "VectorModule.cs"
                if (!(csharp2cuda_temp_415))
                {
#line 854 "VectorModule.cs"
                    int csharp2cuda_temp_420 = (first)->count;
#line 852 "VectorModule.cs"
                    csharp2cuda_temp_419 = ((slice_start) > (csharp2cuda_temp_420));
                }
                else
                {
#line 852 "VectorModule.cs"
                    csharp2cuda_temp_419 = true;
                }
#line 852 "VectorModule.cs"
                bool csharp2cuda_temp_421;
#line 852 "VectorModule.cs"
                if (!(csharp2cuda_temp_419))
                {
#line 854 "VectorModule.cs"
                    int csharp2cuda_temp_422 = (first)->count;
#line 852 "VectorModule.cs"
                    csharp2cuda_temp_421 = ((length) > (csharp2cuda_i32_sub(csharp2cuda_temp_422, slice_start)));
                }
                else
                {
#line 852 "VectorModule.cs"
                    csharp2cuda_temp_421 = true;
                }
                if (csharp2cuda_temp_421)
#line 855 "VectorModule.cs"
                {
#line 856 "VectorModule.cs"
                    if (((thread) == (0)))
                    {
#line 856 "VectorModule.cs"
#line 856 "VectorModule.cs"
                        int* csharp2cuda_temp_423 = &((output)->valid);
                        (*(csharp2cuda_temp_423) = 0);
                    }
#line 857 "VectorModule.cs"
                    break;
                }
#line 859 "VectorModule.cs"
#line 859 "VectorModule.cs"
                bool csharp2cuda_temp_424 = mathblocks_set_vector_shape(output, length);
                if ((!(csharp2cuda_temp_424)))
                {
#line 860 "VectorModule.cs"
                    break;
                }
#line 861 "VectorModule.cs"
                __syncthreads();
#line 862 "VectorModule.cs"
                if ((output)->valid)
#line 863 "VectorModule.cs"
                {
#line 864 "VectorModule.cs"
                    float csharp2cuda_temp_425 = (second)->scalar_value;
#line 864 "VectorModule.cs"
                    int start = csharp2cuda_f64_to_i32(csharp2cuda_temp_425);
#line 865 "VectorModule.cs"
                    {
#line 865 "VectorModule.cs"
                        int index = thread;
                        while (true)
                        {
#line 865 "VectorModule.cs"
                            int csharp2cuda_temp_428 = (output)->count;
                            if (!(((index) < (csharp2cuda_temp_428))))
                                break;
#line 866 "VectorModule.cs"
#line 866 "VectorModule.cs"
                            float* csharp2cuda_temp_429 = &((result)[index]);
#line 866 "VectorModule.cs"
                            float csharp2cuda_temp_430 = (a)[csharp2cuda_i32_add(start, index)];
                            (*(csharp2cuda_temp_429) = csharp2cuda_temp_430);
#line 865 "VectorModule.cs"
                            int* csharp2cuda_temp_426 = &(index);
#line 865 "VectorModule.cs"
                            int csharp2cuda_temp_427 = *(csharp2cuda_temp_426);
                            (*(csharp2cuda_temp_426) = csharp2cuda_i32_add(csharp2cuda_temp_427, blockDim.x));
                        }
                    }
                }
#line 870 "VectorModule.cs"
                {
#line 870 "VectorModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 870 "VectorModule.cs"
                        bool csharp2cuda_temp_433 = (output)->valid;
#line 870 "VectorModule.cs"
                        bool csharp2cuda_temp_434;
#line 870 "VectorModule.cs"
                        if (csharp2cuda_temp_433)
                        {
#line 870 "VectorModule.cs"
                            int csharp2cuda_temp_435 = (first)->count;
#line 870 "VectorModule.cs"
                            csharp2cuda_temp_434 = ((index) < (csharp2cuda_temp_435));
                        }
                        else
                        {
#line 870 "VectorModule.cs"
                            csharp2cuda_temp_434 = false;
                        }
                        if (!(csharp2cuda_temp_434))
                            break;
#line 871 "VectorModule.cs"
#line 871 "VectorModule.cs"
                        float csharp2cuda_temp_436 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_436))))
                        {
#line 871 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 870 "VectorModule.cs"
                        int* csharp2cuda_temp_431 = &(index);
#line 870 "VectorModule.cs"
                        int csharp2cuda_temp_432 = *(csharp2cuda_temp_431);
                        (*(csharp2cuda_temp_431) = csharp2cuda_i32_add(csharp2cuda_temp_432, blockDim.x));
                    }
                }
#line 872 "VectorModule.cs"
                break;
            }
#line 874 "VectorModule.cs"
        case 43:
#line 875 "VectorModule.cs"
#line 875 "VectorModule.cs"
            int csharp2cuda_temp_437 = (first)->count;
#line 875 "VectorModule.cs"
            bool csharp2cuda_temp_438 = mathblocks_set_vector_shape(output, csharp2cuda_temp_437);
            if ((!(csharp2cuda_temp_438)))
            {
#line 876 "VectorModule.cs"
                break;
            }
#line 877 "VectorModule.cs"
            if (((thread) == (0)))
#line 878 "VectorModule.cs"
            {
#line 880 "VectorModule.cs"
#line 880 "VectorModule.cs"
                int csharp2cuda_temp_439 = (first)->count;
#line 880 "VectorModule.cs"
                bool csharp2cuda_temp_440;
#line 880 "VectorModule.cs"
                if (((csharp2cuda_temp_439) > (0)))
                {
#line 880 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_441 = (output)->scratch_pointer;
#line 880 "VectorModule.cs"
                    csharp2cuda_temp_440 = ((csharp2cuda_temp_441) == (((unsigned long long)(0))));
                }
                else
                {
#line 880 "VectorModule.cs"
                    csharp2cuda_temp_440 = false;
                }
                if (csharp2cuda_temp_440)
                {
#line 881 "VectorModule.cs"
#line 881 "VectorModule.cs"
                    int* csharp2cuda_temp_442 = &((output)->valid);
                    (*(csharp2cuda_temp_442) = 0);
                }
                else
                {
#line 883 "VectorModule.cs"
                    mathblocks_copy_and_sort(first, output);
                }
            }
#line 885 "VectorModule.cs"
            break;
#line 886 "VectorModule.cs"
        case 46:
#line 887 "VectorModule.cs"
#line 887 "VectorModule.cs"
            int csharp2cuda_temp_443 = (first)->count;
#line 887 "VectorModule.cs"
            bool csharp2cuda_temp_444 = mathblocks_set_vector_shape(output, csharp2cuda_temp_443);
            if ((!(csharp2cuda_temp_444)))
            {
#line 888 "VectorModule.cs"
                break;
            }
#line 889 "VectorModule.cs"
            if (((thread) == (0)))
#line 890 "VectorModule.cs"
            {
#line 891 "VectorModule.cs"
#line 891 "VectorModule.cs"
                int csharp2cuda_temp_445 = (first)->count;
                if (((csharp2cuda_temp_445) <= (0)))
#line 892 "VectorModule.cs"
                {
#line 893 "VectorModule.cs"
#line 893 "VectorModule.cs"
                    int* csharp2cuda_temp_446 = &((output)->valid);
                    (*(csharp2cuda_temp_446) = 0);
#line 894 "VectorModule.cs"
                    break;
                }
#line 896 "VectorModule.cs"
                float mean = 0.0f;
#line 897 "VectorModule.cs"
                float deviation = 0.0f;
#line 898 "VectorModule.cs"
#line 898 "VectorModule.cs"
                int csharp2cuda_temp_447 = (first)->count;
#line 898 "VectorModule.cs"
                float* csharp2cuda_temp_448 = &(mean);
#line 898 "VectorModule.cs"
                float* csharp2cuda_temp_449 = &(deviation);
                mathblocks_vector_standardize_moments(a, csharp2cuda_temp_447, csharp2cuda_temp_448, csharp2cuda_temp_449);
#line 899 "VectorModule.cs"
                {
#line 899 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 899 "VectorModule.cs"
                        int csharp2cuda_temp_451 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_451))))
                            break;
#line 900 "VectorModule.cs"
                        {
#line 901 "VectorModule.cs"
#line 901 "VectorModule.cs"
                            float* csharp2cuda_temp_452 = &((result)[index]);
#line 901 "VectorModule.cs"
                            float csharp2cuda_temp_453 = (a)[index];
#line 901 "VectorModule.cs"
                            float csharp2cuda_temp_454 = __fdiv_rn(__fsub_rn(csharp2cuda_temp_453, mean), deviation);
                            (*(csharp2cuda_temp_452) = csharp2cuda_temp_454);
#line 902 "VectorModule.cs"
#line 902 "VectorModule.cs"
                            float csharp2cuda_temp_455 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_455))))
                            {
#line 902 "VectorModule.cs"
#line 902 "VectorModule.cs"
                                int* csharp2cuda_temp_456 = &((output)->valid);
                                (*(csharp2cuda_temp_456) = 0);
                            }
                        }
#line 899 "VectorModule.cs"
                        int* csharp2cuda_temp_450 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_450));
                    }
                }
            }
#line 905 "VectorModule.cs"
            break;
#line 906 "VectorModule.cs"
        case 49:
#line 907 "VectorModule.cs"
            if (((thread) == (0)))
#line 908 "VectorModule.cs"
            {
#line 909 "VectorModule.cs"
                int count = 0;
#line 910 "VectorModule.cs"
                {
#line 910 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 910 "VectorModule.cs"
                        int csharp2cuda_temp_458 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_458))))
                            break;
#line 911 "VectorModule.cs"
                        {
#line 913 "VectorModule.cs"
                            bool stored = mathblocks_result_fits(output, ((long long)(count)));
#line 914 "VectorModule.cs"
                            int csharp2cuda_temp_459;
#line 914 "VectorModule.cs"
                            if (stored)
                            {
#line 914 "VectorModule.cs"
                                csharp2cuda_temp_459 = count;
                            }
                            else
                            {
#line 914 "VectorModule.cs"
                                csharp2cuda_temp_459 = index;
                            }
#line 914 "VectorModule.cs"
                            int seen_count = csharp2cuda_temp_459;
#line 915 "VectorModule.cs"
                            bool found = false;
#line 916 "VectorModule.cs"
                            {
#line 916 "VectorModule.cs"
                                int prior = 0;
                                while (true)
                                {
                                    if (!(((prior) < (seen_count))))
                                        break;
#line 917 "VectorModule.cs"
                                    {
#line 918 "VectorModule.cs"
                                        float csharp2cuda_temp_461;
#line 918 "VectorModule.cs"
                                        if (stored)
                                        {
#line 918 "VectorModule.cs"
                                            csharp2cuda_temp_461 = (result)[prior];
                                        }
                                        else
                                        {
#line 918 "VectorModule.cs"
                                            csharp2cuda_temp_461 = (a)[prior];
                                        }
#line 918 "VectorModule.cs"
                                        float earlier = csharp2cuda_temp_461;
#line 919 "VectorModule.cs"
#line 919 "VectorModule.cs"
                                        float csharp2cuda_temp_462 = (a)[index];
                                        if (((earlier) == (csharp2cuda_temp_462)))
#line 919 "VectorModule.cs"
                                        {
#line 919 "VectorModule.cs"
#line 919 "VectorModule.cs"
                                            bool* csharp2cuda_temp_463 = &(found);
                                            (*(csharp2cuda_temp_463) = true);
#line 919 "VectorModule.cs"
                                            break;
                                        }
                                    }
#line 916 "VectorModule.cs"
                                    int* csharp2cuda_temp_460 = &(prior);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_460));
                                }
                            }
#line 921 "VectorModule.cs"
                            if (found)
                            {
#line 922 "VectorModule.cs"
                                goto csharp2cuda_for_continue_28;
                            }
#line 923 "VectorModule.cs"
                            if (mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(count)), ((long long)(1)))))
                            {
#line 924 "VectorModule.cs"
#line 924 "VectorModule.cs"
                                float* csharp2cuda_temp_464 = &((result)[count]);
#line 924 "VectorModule.cs"
                                float csharp2cuda_temp_465 = (a)[index];
                                (*(csharp2cuda_temp_464) = csharp2cuda_temp_465);
                            }
#line 925 "VectorModule.cs"
#line 925 "VectorModule.cs"
                            int* csharp2cuda_temp_466 = &(count);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_466));
                        }
                        csharp2cuda_for_continue_28:
#line 910 "VectorModule.cs"
                        int* csharp2cuda_temp_457 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_457));
                    }
                }
#line 927 "VectorModule.cs"
#line 927 "VectorModule.cs"
                bool csharp2cuda_temp_467 = mathblocks_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_467)))
                {
#line 928 "VectorModule.cs"
                    break;
                }
            }
#line 930 "VectorModule.cs"
            break;
#line 931 "VectorModule.cs"
        case 50:
        case 52:
        case 55:
#line 934 "VectorModule.cs"
            {
#line 935 "VectorModule.cs"
                if (((thread) == (0)))
#line 936 "VectorModule.cs"
                {
#line 937 "VectorModule.cs"
#line 937 "VectorModule.cs"
                    int* csharp2cuda_temp_468 = &((output)->boolean_value);
#line 937 "VectorModule.cs"
                    int csharp2cuda_temp_469;
#line 937 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 937 "VectorModule.cs"
                        csharp2cuda_temp_469 = 1;
                    }
                    else
                    {
#line 937 "VectorModule.cs"
                        csharp2cuda_temp_469 = 0;
                    }
                    (*(csharp2cuda_temp_468) = csharp2cuda_temp_469);
#line 938 "VectorModule.cs"
#line 938 "VectorModule.cs"
                    float* csharp2cuda_temp_470 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_470) = 0.0f);
                }
#line 940 "VectorModule.cs"
                __syncthreads();
#line 941 "VectorModule.cs"
                int local_count = 0;
#line 942 "VectorModule.cs"
                bool local_all = true;
#line 943 "VectorModule.cs"
                bool local_any = false;
#line 944 "VectorModule.cs"
                {
#line 944 "VectorModule.cs"
                    int index = thread;
                    while (true)
                    {
#line 944 "VectorModule.cs"
                        int csharp2cuda_temp_473 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_473))))
                            break;
#line 945 "VectorModule.cs"
                        {
#line 946 "VectorModule.cs"
                            int csharp2cuda_temp_474 = (boolean_a)[index];
#line 946 "VectorModule.cs"
                            bool value = ((csharp2cuda_temp_474) != (0));
#line 947 "VectorModule.cs"
                            if (value)
                            {
#line 947 "VectorModule.cs"
#line 947 "VectorModule.cs"
                                int* csharp2cuda_temp_475 = &(local_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_475));
                            }
#line 948 "VectorModule.cs"
#line 948 "VectorModule.cs"
                            bool* csharp2cuda_temp_476 = &(local_all);
#line 948 "VectorModule.cs"
                            bool csharp2cuda_temp_477;
#line 948 "VectorModule.cs"
                            if (local_all)
                            {
#line 948 "VectorModule.cs"
                                csharp2cuda_temp_477 = value;
                            }
                            else
                            {
#line 948 "VectorModule.cs"
                                csharp2cuda_temp_477 = false;
                            }
                            (*(csharp2cuda_temp_476) = csharp2cuda_temp_477);
#line 949 "VectorModule.cs"
#line 949 "VectorModule.cs"
                            bool* csharp2cuda_temp_478 = &(local_any);
#line 949 "VectorModule.cs"
                            bool csharp2cuda_temp_479;
#line 949 "VectorModule.cs"
                            if (!(local_any))
                            {
#line 949 "VectorModule.cs"
                                csharp2cuda_temp_479 = value;
                            }
                            else
                            {
#line 949 "VectorModule.cs"
                                csharp2cuda_temp_479 = true;
                            }
                            (*(csharp2cuda_temp_478) = csharp2cuda_temp_479);
                        }
#line 944 "VectorModule.cs"
                        int* csharp2cuda_temp_471 = &(index);
#line 944 "VectorModule.cs"
                        int csharp2cuda_temp_472 = *(csharp2cuda_temp_471);
                        (*(csharp2cuda_temp_471) = csharp2cuda_i32_add(csharp2cuda_temp_472, blockDim.x));
                    }
                }
#line 951 "VectorModule.cs"
#line 951 "VectorModule.cs"
                bool csharp2cuda_temp_480;
#line 951 "VectorModule.cs"
                if (((opcode) == (55)))
                {
#line 951 "VectorModule.cs"
                    csharp2cuda_temp_480 = ((local_count) != (0));
                }
                else
                {
#line 951 "VectorModule.cs"
                    csharp2cuda_temp_480 = false;
                }
                if (csharp2cuda_temp_480)
                {
#line 952 "VectorModule.cs"
                    atomicAdd(&((output)->boolean_value), local_count);
                }
                else
                {
#line 953 "VectorModule.cs"
#line 953 "VectorModule.cs"
                    bool csharp2cuda_temp_481;
#line 953 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 953 "VectorModule.cs"
                        csharp2cuda_temp_481 = (!(local_all));
                    }
                    else
                    {
#line 953 "VectorModule.cs"
                        csharp2cuda_temp_481 = false;
                    }
                    if (csharp2cuda_temp_481)
                    {
#line 954 "VectorModule.cs"
                        atomicExch(&((output)->boolean_value), 0);
                    }
                    else
                    {
#line 955 "VectorModule.cs"
#line 955 "VectorModule.cs"
                        bool csharp2cuda_temp_482;
#line 955 "VectorModule.cs"
                        if (((opcode) == (52)))
                        {
#line 955 "VectorModule.cs"
                            csharp2cuda_temp_482 = local_any;
                        }
                        else
                        {
#line 955 "VectorModule.cs"
                            csharp2cuda_temp_482 = false;
                        }
                        if (csharp2cuda_temp_482)
                        {
#line 956 "VectorModule.cs"
                            atomicExch(&((output)->boolean_value), 1);
                        }
                    }
                }
#line 957 "VectorModule.cs"
                __syncthreads();
#line 958 "VectorModule.cs"
#line 958 "VectorModule.cs"
                bool csharp2cuda_temp_483;
#line 958 "VectorModule.cs"
                if (((thread) == (0)))
                {
#line 958 "VectorModule.cs"
                    csharp2cuda_temp_483 = ((opcode) == (55));
                }
                else
                {
#line 958 "VectorModule.cs"
                    csharp2cuda_temp_483 = false;
                }
                if (csharp2cuda_temp_483)
#line 959 "VectorModule.cs"
                {
#line 960 "VectorModule.cs"
#line 960 "VectorModule.cs"
                    float* csharp2cuda_temp_484 = &((output)->scalar_value);
#line 960 "VectorModule.cs"
                    int csharp2cuda_temp_485 = (output)->boolean_value;
                    (*(csharp2cuda_temp_484) = ((float)(csharp2cuda_temp_485)));
#line 961 "VectorModule.cs"
#line 961 "VectorModule.cs"
                    int* csharp2cuda_temp_486 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_486) = 0);
                }
#line 963 "VectorModule.cs"
                break;
            }
#line 965 "VectorModule.cs"
        case 51:
        case 54:
        case 57:
#line 968 "VectorModule.cs"
#line 968 "VectorModule.cs"
            int csharp2cuda_temp_487 = (first)->count;
#line 968 "VectorModule.cs"
            bool csharp2cuda_temp_488 = mathblocks_set_vector_shape(output, csharp2cuda_temp_487);
            if ((!(csharp2cuda_temp_488)))
            {
#line 969 "VectorModule.cs"
                break;
            }
#line 970 "VectorModule.cs"
            if (((thread) == (0)))
#line 971 "VectorModule.cs"
            {
#line 972 "VectorModule.cs"
#line 972 "VectorModule.cs"
                int csharp2cuda_temp_489 = (first)->count;
#line 972 "VectorModule.cs"
                int csharp2cuda_temp_490 = (second)->count;
                if (((csharp2cuda_temp_489) != (csharp2cuda_temp_490)))
                {
#line 972 "VectorModule.cs"
#line 972 "VectorModule.cs"
                    int* csharp2cuda_temp_491 = &((output)->valid);
                    (*(csharp2cuda_temp_491) = 0);
                }
            }
#line 974 "VectorModule.cs"
            __syncthreads();
#line 975 "VectorModule.cs"
            {
#line 975 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 975 "VectorModule.cs"
                    bool csharp2cuda_temp_494 = (output)->valid;
#line 975 "VectorModule.cs"
                    bool csharp2cuda_temp_495;
#line 975 "VectorModule.cs"
                    if (csharp2cuda_temp_494)
                    {
#line 975 "VectorModule.cs"
                        int csharp2cuda_temp_496 = (first)->count;
#line 975 "VectorModule.cs"
                        csharp2cuda_temp_495 = ((index) < (csharp2cuda_temp_496));
                    }
                    else
                    {
#line 975 "VectorModule.cs"
                        csharp2cuda_temp_495 = false;
                    }
                    if (!(csharp2cuda_temp_495))
                        break;
#line 976 "VectorModule.cs"
#line 976 "VectorModule.cs"
                    int* csharp2cuda_temp_497 = &((boolean_result)[index]);
#line 976 "VectorModule.cs"
                    bool csharp2cuda_temp_498;
#line 976 "VectorModule.cs"
                    if (((opcode) == (51)))
                    {
#line 976 "VectorModule.cs"
                        bool csharp2cuda_temp_499 = (boolean_a)[index];
#line 976 "VectorModule.cs"
                        bool csharp2cuda_temp_500;
#line 976 "VectorModule.cs"
                        if (csharp2cuda_temp_499)
                        {
#line 976 "VectorModule.cs"
                            csharp2cuda_temp_500 = (boolean_b)[index];
                        }
                        else
                        {
#line 976 "VectorModule.cs"
                            csharp2cuda_temp_500 = false;
                        }
#line 976 "VectorModule.cs"
                        csharp2cuda_temp_498 = csharp2cuda_temp_500;
                    }
                    else
                    {
#line 977 "VectorModule.cs"
                        bool csharp2cuda_temp_501;
#line 977 "VectorModule.cs"
                        if (((opcode) == (54)))
                        {
#line 977 "VectorModule.cs"
                            bool csharp2cuda_temp_502 = (boolean_a)[index];
#line 977 "VectorModule.cs"
                            bool csharp2cuda_temp_503;
#line 977 "VectorModule.cs"
                            if (!(csharp2cuda_temp_502))
                            {
#line 977 "VectorModule.cs"
                                csharp2cuda_temp_503 = (boolean_b)[index];
                            }
                            else
                            {
#line 977 "VectorModule.cs"
                                csharp2cuda_temp_503 = true;
                            }
#line 977 "VectorModule.cs"
                            csharp2cuda_temp_501 = csharp2cuda_temp_503;
                        }
                        else
                        {
#line 978 "VectorModule.cs"
                            int csharp2cuda_temp_504 = (boolean_a)[index];
#line 978 "VectorModule.cs"
                            int csharp2cuda_temp_505 = (boolean_b)[index];
#line 977 "VectorModule.cs"
                            csharp2cuda_temp_501 = ((csharp2cuda_temp_504) != (csharp2cuda_temp_505));
                        }
#line 976 "VectorModule.cs"
                        csharp2cuda_temp_498 = csharp2cuda_temp_501;
                    }
                    (*(csharp2cuda_temp_497) = csharp2cuda_temp_498);
#line 975 "VectorModule.cs"
                    int* csharp2cuda_temp_492 = &(index);
#line 975 "VectorModule.cs"
                    int csharp2cuda_temp_493 = *(csharp2cuda_temp_492);
                    (*(csharp2cuda_temp_492) = csharp2cuda_i32_add(csharp2cuda_temp_493, blockDim.x));
                }
            }
#line 979 "VectorModule.cs"
            break;
#line 980 "VectorModule.cs"
        case 53:
#line 981 "VectorModule.cs"
#line 981 "VectorModule.cs"
            int csharp2cuda_temp_506 = (first)->count;
#line 981 "VectorModule.cs"
            bool csharp2cuda_temp_507 = mathblocks_set_vector_shape(output, csharp2cuda_temp_506);
            if ((!(csharp2cuda_temp_507)))
            {
#line 982 "VectorModule.cs"
                break;
            }
#line 983 "VectorModule.cs"
            __syncthreads();
#line 984 "VectorModule.cs"
            {
#line 984 "VectorModule.cs"
                int index = thread;
                while (true)
                {
#line 984 "VectorModule.cs"
                    bool csharp2cuda_temp_510 = (output)->valid;
#line 984 "VectorModule.cs"
                    bool csharp2cuda_temp_511;
#line 984 "VectorModule.cs"
                    if (csharp2cuda_temp_510)
                    {
#line 984 "VectorModule.cs"
                        int csharp2cuda_temp_512 = (first)->count;
#line 984 "VectorModule.cs"
                        csharp2cuda_temp_511 = ((index) < (csharp2cuda_temp_512));
                    }
                    else
                    {
#line 984 "VectorModule.cs"
                        csharp2cuda_temp_511 = false;
                    }
                    if (!(csharp2cuda_temp_511))
                        break;
#line 985 "VectorModule.cs"
#line 985 "VectorModule.cs"
                    int* csharp2cuda_temp_513 = &((boolean_result)[index]);
#line 985 "VectorModule.cs"
                    bool csharp2cuda_temp_514 = (boolean_a)[index];
                    (*(csharp2cuda_temp_513) = (!(csharp2cuda_temp_514)));
#line 984 "VectorModule.cs"
                    int* csharp2cuda_temp_508 = &(index);
#line 984 "VectorModule.cs"
                    int csharp2cuda_temp_509 = *(csharp2cuda_temp_508);
                    (*(csharp2cuda_temp_508) = csharp2cuda_i32_add(csharp2cuda_temp_509, blockDim.x));
                }
            }
#line 986 "VectorModule.cs"
            break;
#line 987 "VectorModule.cs"
        case 56:
#line 988 "VectorModule.cs"
            if (((thread) == (0)))
#line 989 "VectorModule.cs"
            {
#line 990 "VectorModule.cs"
                int count = 0;
#line 992 "VectorModule.cs"
                {
#line 992 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 992 "VectorModule.cs"
                        int csharp2cuda_temp_516 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_516))))
                            break;
#line 993 "VectorModule.cs"
                        {
#line 994 "VectorModule.cs"
#line 994 "VectorModule.cs"
                            bool csharp2cuda_temp_517 = (boolean_a)[index];
                            if ((!(csharp2cuda_temp_517)))
                            {
#line 995 "VectorModule.cs"
                                goto csharp2cuda_for_continue_32;
                            }
#line 996 "VectorModule.cs"
                            if (mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(count)), ((long long)(1)))))
                            {
#line 997 "VectorModule.cs"
#line 997 "VectorModule.cs"
                                float* csharp2cuda_temp_518 = &((result)[count]);
                                (*(csharp2cuda_temp_518) = ((float)(index)));
                            }
#line 998 "VectorModule.cs"
#line 998 "VectorModule.cs"
                            int* csharp2cuda_temp_519 = &(count);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_519));
                        }
                        csharp2cuda_for_continue_32:
#line 992 "VectorModule.cs"
                        int* csharp2cuda_temp_515 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_515));
                    }
                }
#line 1000 "VectorModule.cs"
#line 1000 "VectorModule.cs"
                bool csharp2cuda_temp_520 = mathblocks_set_vector_shape(output, count);
                if ((!(csharp2cuda_temp_520)))
                {
#line 1001 "VectorModule.cs"
                    break;
                }
            }
#line 1003 "VectorModule.cs"
            break;
#line 1004 "VectorModule.cs"
        default:
#line 1005 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 1005 "VectorModule.cs"
#line 1005 "VectorModule.cs"
                int* csharp2cuda_temp_521 = &((output)->valid);
                (*(csharp2cuda_temp_521) = 0);
            }
#line 1006 "VectorModule.cs"
            break;
    }
}

#line 323 "VectorModule.cs"
__device__ bool mathblocks_vector_geometric_mean_value(
    const float* values,
    int count,
    float* logarithms,
    float* value)
#line 329 "VectorModule.cs"
{
#line 330 "VectorModule.cs"
    if (((count) <= (0)))
    {
#line 331 "VectorModule.cs"
        return false;
    }
#line 332 "VectorModule.cs"
    bool finite = true;
#line 333 "VectorModule.cs"
    {
#line 333 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 334 "VectorModule.cs"
            {
#line 335 "VectorModule.cs"
#line 335 "VectorModule.cs"
                float* csharp2cuda_temp_1 = &((logarithms)[index]);
#line 335 "VectorModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
                (*(csharp2cuda_temp_1) = mathblocks_natural_logarithm(csharp2cuda_temp_2));
#line 336 "VectorModule.cs"
#line 336 "VectorModule.cs"
                float csharp2cuda_temp_3 = (logarithms)[index];
                if ((!(isfinite(csharp2cuda_temp_3))))
                {
#line 337 "VectorModule.cs"
#line 337 "VectorModule.cs"
                    bool* csharp2cuda_temp_4 = &(finite);
                    (*(csharp2cuda_temp_4) = false);
                }
            }
#line 333 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 339 "VectorModule.cs"
    if ((!(finite)))
    {
#line 340 "VectorModule.cs"
        return false;
    }
#line 341 "VectorModule.cs"
#line 341 "VectorModule.cs"
    float* csharp2cuda_temp_5 = value;
#line 341 "VectorModule.cs"
    float csharp2cuda_temp_6 = mathblocks_compensated_sum(logarithms, count);
#line 341 "VectorModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(csharp2cuda_temp_6, ((float)(count)));
    (*(csharp2cuda_temp_5) = mathblocks_exponential(csharp2cuda_temp_7));
#line 342 "VectorModule.cs"
#line 342 "VectorModule.cs"
    float csharp2cuda_temp_8 = *(value);
    return isfinite(csharp2cuda_temp_8);
}

#line 363 "VectorModule.cs"
__device__ float mathblocks_vector_rank_at(
    const float* values,
    int count,
    int position)
#line 368 "VectorModule.cs"
{
#line 369 "VectorModule.cs"
    int less = 0;
#line 370 "VectorModule.cs"
    int equal = 0;
#line 371 "VectorModule.cs"
    {
#line 371 "VectorModule.cs"
        int other = 0;
        while (true)
        {
            if (!(((other) < (count))))
                break;
#line 372 "VectorModule.cs"
            {
#line 373 "VectorModule.cs"
#line 373 "VectorModule.cs"
                float csharp2cuda_temp_1 = (values)[other];
#line 373 "VectorModule.cs"
                float csharp2cuda_temp_2 = (values)[position];
                if (((csharp2cuda_temp_1) < (csharp2cuda_temp_2)))
                {
#line 373 "VectorModule.cs"
#line 373 "VectorModule.cs"
                    int* csharp2cuda_temp_3 = &(less);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                }
                else
                {
#line 374 "VectorModule.cs"
#line 374 "VectorModule.cs"
                    float csharp2cuda_temp_4 = (values)[other];
#line 374 "VectorModule.cs"
                    float csharp2cuda_temp_5 = (values)[position];
                    if (((csharp2cuda_temp_4) == (csharp2cuda_temp_5)))
                    {
#line 374 "VectorModule.cs"
#line 374 "VectorModule.cs"
                        int* csharp2cuda_temp_6 = &(equal);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                    }
                }
            }
#line 371 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(other);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 376 "VectorModule.cs"
#line 376 "VectorModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(__fadd_rn(((float)(equal)), 1.0f), 2.0f);
    return __fadd_rn(((float)(less)), csharp2cuda_temp_7);
}

#line 379 "VectorModule.cs"
__device__ void mathblocks_vector_standardize_moments(
    const float* values,
    int count,
    float* mean,
    float* deviation)
#line 385 "VectorModule.cs"
{
#line 386 "VectorModule.cs"
    float csharp2cuda_temp_0 = mathblocks_compensated_sum(values, count);
#line 386 "VectorModule.cs"
    float average = __fdiv_rn(csharp2cuda_temp_0, ((float)(count)));
#line 387 "VectorModule.cs"
    float variance = 0.0f;
#line 388 "VectorModule.cs"
    {
#line 388 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 389 "VectorModule.cs"
            {
#line 390 "VectorModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
#line 390 "VectorModule.cs"
                float difference = __fsub_rn(csharp2cuda_temp_2, average);
#line 391 "VectorModule.cs"
#line 391 "VectorModule.cs"
                float* csharp2cuda_temp_3 = &(variance);
#line 391 "VectorModule.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, __fmul_rn(difference, difference)));
            }
#line 388 "VectorModule.cs"
            int* csharp2cuda_temp_1 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 393 "VectorModule.cs"
#line 393 "VectorModule.cs"
    float* csharp2cuda_temp_5 = &(variance);
#line 393 "VectorModule.cs"
    float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
    (*(csharp2cuda_temp_5) = __fdiv_rn(csharp2cuda_temp_6, ((float)(count))));
#line 394 "VectorModule.cs"
#line 394 "VectorModule.cs"
    float* csharp2cuda_temp_7 = mean;
    (*(csharp2cuda_temp_7) = average);
#line 396 "VectorModule.cs"
#line 396 "VectorModule.cs"
    float* csharp2cuda_temp_8 = deviation;
#line 396 "VectorModule.cs"
    float csharp2cuda_temp_9;
#line 396 "VectorModule.cs"
    if (isfinite(variance))
    {
#line 396 "VectorModule.cs"
        csharp2cuda_temp_9 = mathblocks_square_root(variance);
    }
    else
    {
#line 396 "VectorModule.cs"
        csharp2cuda_temp_9 = mathblocks_quiet_nan();
    }
    (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
}