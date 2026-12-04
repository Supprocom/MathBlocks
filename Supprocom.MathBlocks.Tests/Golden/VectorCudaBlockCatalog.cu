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

#line 939 "VectorModule.cs"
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
    int phase);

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

#line 939 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 945 "VectorModule.cs"
{
#line 946 "VectorModule.cs"
    mathblocks_vector_phase(opcode, inputs, input_count, output, 0);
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
    int phase)
#line 418 "VectorModule.cs"
{
#line 422 "VectorModule.cs"
    bool csharp2cuda_temp_0;
#line 422 "VectorModule.cs"
    if (!(((phase) == (0))))
    {
#line 422 "VectorModule.cs"
        csharp2cuda_temp_0 = ((phase) == (1));
    }
    else
    {
#line 422 "VectorModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 422 "VectorModule.cs"
    int csharp2cuda_temp_1;
#line 422 "VectorModule.cs"
    if (csharp2cuda_temp_0)
    {
#line 422 "VectorModule.cs"
        csharp2cuda_temp_1 = threadIdx.x;
    }
    else
    {
#line 422 "VectorModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_neg(1);
    }
#line 422 "VectorModule.cs"
    int thread = csharp2cuda_temp_1;
#line 423 "VectorModule.cs"
    int csharp2cuda_temp_2;
#line 423 "VectorModule.cs"
    if (((phase) == (0)))
    {
#line 423 "VectorModule.cs"
        csharp2cuda_temp_2 = threadIdx.x;
    }
    else
    {
#line 425 "VectorModule.cs"
        int csharp2cuda_temp_3;
#line 425 "VectorModule.cs"
        if (((phase) == (2)))
        {
#line 425 "VectorModule.cs"
            csharp2cuda_temp_3 = csharp2cuda_i32_add(csharp2cuda_i32_mul(blockIdx.x, blockDim.x), threadIdx.x);
        }
        else
        {
#line 425 "VectorModule.cs"
            csharp2cuda_temp_3 = 2147483647;
        }
#line 423 "VectorModule.cs"
        csharp2cuda_temp_2 = csharp2cuda_temp_3;
    }
#line 423 "VectorModule.cs"
    int row = csharp2cuda_temp_2;
#line 428 "VectorModule.cs"
    int csharp2cuda_temp_4;
#line 428 "VectorModule.cs"
    if (((phase) == (2)))
    {
#line 428 "VectorModule.cs"
        csharp2cuda_temp_4 = csharp2cuda_i32_mul(gridDim.x, blockDim.x);
    }
    else
    {
#line 428 "VectorModule.cs"
        csharp2cuda_temp_4 = blockDim.x;
    }
#line 428 "VectorModule.cs"
    int threads = csharp2cuda_temp_4;
#line 431 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_5;
#line 431 "VectorModule.cs"
    if (((input_count) > (0)))
    {
#line 431 "VectorModule.cs"
        csharp2cuda_temp_5 = (inputs)[0];
    }
    else
    {
#line 431 "VectorModule.cs"
        csharp2cuda_temp_5 = ((MathBlockSlot*)(nullptr));
    }
#line 431 "VectorModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_5;
#line 432 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_6;
#line 432 "VectorModule.cs"
    if (((input_count) > (1)))
    {
#line 432 "VectorModule.cs"
        csharp2cuda_temp_6 = (inputs)[1];
    }
    else
    {
#line 432 "VectorModule.cs"
        csharp2cuda_temp_6 = ((MathBlockSlot*)(nullptr));
    }
#line 432 "VectorModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_6;
#line 433 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_7;
#line 433 "VectorModule.cs"
    if (((input_count) > (2)))
    {
#line 433 "VectorModule.cs"
        csharp2cuda_temp_7 = (inputs)[2];
    }
    else
    {
#line 433 "VectorModule.cs"
        csharp2cuda_temp_7 = ((MathBlockSlot*)(nullptr));
    }
#line 433 "VectorModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_7;
#line 435 "VectorModule.cs"
    if (((thread) == (0)))
#line 436 "VectorModule.cs"
    {
#line 437 "VectorModule.cs"
#line 437 "VectorModule.cs"
        float* csharp2cuda_temp_8 = &((output)->scalar_value);
        (*(csharp2cuda_temp_8) = 0.0f);
#line 438 "VectorModule.cs"
#line 438 "VectorModule.cs"
        int* csharp2cuda_temp_9 = &((output)->boolean_value);
        (*(csharp2cuda_temp_9) = 0);
#line 439 "VectorModule.cs"
#line 439 "VectorModule.cs"
        int* csharp2cuda_temp_10 = &((output)->rows);
        (*(csharp2cuda_temp_10) = 0);
#line 440 "VectorModule.cs"
#line 440 "VectorModule.cs"
        int* csharp2cuda_temp_11 = &((output)->columns);
        (*(csharp2cuda_temp_11) = 0);
#line 441 "VectorModule.cs"
#line 441 "VectorModule.cs"
        int* csharp2cuda_temp_12 = &((output)->count);
        (*(csharp2cuda_temp_12) = 0);
#line 442 "VectorModule.cs"
#line 442 "VectorModule.cs"
        int* csharp2cuda_temp_13 = &((output)->valid);
#line 442 "VectorModule.cs"
        bool csharp2cuda_temp_14;
#line 442 "VectorModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 442 "VectorModule.cs"
            csharp2cuda_temp_14 = (first)->valid;
        }
        else
        {
#line 442 "VectorModule.cs"
            csharp2cuda_temp_14 = true;
        }
        (*(csharp2cuda_temp_13) = csharp2cuda_temp_14);
#line 443 "VectorModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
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
                csharp2cuda_temp_17 = (second)->valid;
            }
            else
            {
#line 444 "VectorModule.cs"
                csharp2cuda_temp_17 = false;
            }
            (*(csharp2cuda_temp_15) = csharp2cuda_temp_17);
        }
#line 445 "VectorModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 446 "VectorModule.cs"
#line 446 "VectorModule.cs"
            int* csharp2cuda_temp_18 = &((output)->valid);
#line 446 "VectorModule.cs"
            bool csharp2cuda_temp_19 = (output)->valid;
#line 446 "VectorModule.cs"
            bool csharp2cuda_temp_20;
#line 446 "VectorModule.cs"
            if (csharp2cuda_temp_19)
            {
#line 446 "VectorModule.cs"
                csharp2cuda_temp_20 = (third)->valid;
            }
            else
            {
#line 446 "VectorModule.cs"
                csharp2cuda_temp_20 = false;
            }
            (*(csharp2cuda_temp_18) = csharp2cuda_temp_20);
        }
    }
#line 448 "VectorModule.cs"
    mathblocks_vector_sync(phase);
#line 449 "VectorModule.cs"
#line 449 "VectorModule.cs"
    bool csharp2cuda_temp_21 = (output)->valid;
    if ((!(csharp2cuda_temp_21)))
    {
#line 450 "VectorModule.cs"
        return;
    }
#line 452 "VectorModule.cs"
    float* csharp2cuda_temp_22;
#line 452 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 452 "VectorModule.cs"
        csharp2cuda_temp_22 = ((float*)(nullptr));
    }
    else
    {
#line 452 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_23 = (first)->data_pointer;
#line 452 "VectorModule.cs"
        csharp2cuda_temp_22 = ((float*)(csharp2cuda_temp_23));
    }
#line 452 "VectorModule.cs"
    const float* a = csharp2cuda_temp_22;
#line 453 "VectorModule.cs"
    float* csharp2cuda_temp_24;
#line 453 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 453 "VectorModule.cs"
        csharp2cuda_temp_24 = ((float*)(nullptr));
    }
    else
    {
#line 453 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_25 = (second)->data_pointer;
#line 453 "VectorModule.cs"
        csharp2cuda_temp_24 = ((float*)(csharp2cuda_temp_25));
    }
#line 453 "VectorModule.cs"
    const float* b = csharp2cuda_temp_24;
#line 454 "VectorModule.cs"
    float* csharp2cuda_temp_26;
#line 454 "VectorModule.cs"
    if (((((void*)(third))) == (((void*)(nullptr)))))
    {
#line 454 "VectorModule.cs"
        csharp2cuda_temp_26 = ((float*)(nullptr));
    }
    else
    {
#line 454 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_27 = (third)->data_pointer;
#line 454 "VectorModule.cs"
        csharp2cuda_temp_26 = ((float*)(csharp2cuda_temp_27));
    }
#line 454 "VectorModule.cs"
    const float* c = csharp2cuda_temp_26;
#line 455 "VectorModule.cs"
    int* csharp2cuda_temp_28;
#line 455 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 455 "VectorModule.cs"
        csharp2cuda_temp_28 = ((int*)(nullptr));
    }
    else
    {
#line 455 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_29 = (first)->data_pointer;
#line 455 "VectorModule.cs"
        csharp2cuda_temp_28 = ((int*)(csharp2cuda_temp_29));
    }
#line 455 "VectorModule.cs"
    const int* boolean_a = csharp2cuda_temp_28;
#line 456 "VectorModule.cs"
    int* csharp2cuda_temp_30;
#line 456 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 456 "VectorModule.cs"
        csharp2cuda_temp_30 = ((int*)(nullptr));
    }
    else
    {
#line 456 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_31 = (second)->data_pointer;
#line 456 "VectorModule.cs"
        csharp2cuda_temp_30 = ((int*)(csharp2cuda_temp_31));
    }
#line 456 "VectorModule.cs"
    const int* boolean_b = csharp2cuda_temp_30;
#line 457 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_32 = (output)->data_pointer;
#line 457 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_33;
#line 457 "VectorModule.cs"
    if (((csharp2cuda_temp_32) != (((unsigned long long)(0)))))
    {
#line 457 "VectorModule.cs"
        csharp2cuda_temp_33 = (output)->data_pointer;
    }
    else
    {
#line 457 "VectorModule.cs"
        csharp2cuda_temp_33 = (output)->scratch_pointer;
    }
#line 457 "VectorModule.cs"
    float* result = ((float*)(csharp2cuda_temp_33));
#line 460 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_34 = (output)->data_pointer;
#line 460 "VectorModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_34));
#line 462 "VectorModule.cs"
    switch (opcode)
    {
#line 464 "VectorModule.cs"
        case 0:
#line 465 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 465 "VectorModule.cs"
#line 465 "VectorModule.cs"
                int csharp2cuda_temp_35 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_35);
            }
#line 466 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 467 "VectorModule.cs"
            {
#line 467 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 467 "VectorModule.cs"
                    bool csharp2cuda_temp_38 = (output)->valid;
#line 467 "VectorModule.cs"
                    bool csharp2cuda_temp_39;
#line 467 "VectorModule.cs"
                    if (csharp2cuda_temp_38)
                    {
#line 467 "VectorModule.cs"
                        int csharp2cuda_temp_40 = (first)->count;
#line 467 "VectorModule.cs"
                        csharp2cuda_temp_39 = ((index) < (csharp2cuda_temp_40));
                    }
                    else
                    {
#line 467 "VectorModule.cs"
                        csharp2cuda_temp_39 = false;
                    }
                    if (!(csharp2cuda_temp_39))
                        break;
#line 468 "VectorModule.cs"
#line 468 "VectorModule.cs"
                    float* csharp2cuda_temp_41 = &((result)[index]);
#line 468 "VectorModule.cs"
                    float csharp2cuda_temp_42 = (a)[index];
                    (*(csharp2cuda_temp_41) = fabsf(csharp2cuda_temp_42));
#line 467 "VectorModule.cs"
                    int* csharp2cuda_temp_36 = &(index);
#line 467 "VectorModule.cs"
                    int csharp2cuda_temp_37 = *(csharp2cuda_temp_36);
                    (*(csharp2cuda_temp_36) = csharp2cuda_i32_add(csharp2cuda_temp_37, threads));
                }
            }
#line 469 "VectorModule.cs"
            break;
#line 470 "VectorModule.cs"
        case 1:
#line 471 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 471 "VectorModule.cs"
#line 471 "VectorModule.cs"
                int csharp2cuda_temp_43 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_43);
            }
#line 472 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 473 "VectorModule.cs"
            {
#line 473 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 473 "VectorModule.cs"
                    bool csharp2cuda_temp_46 = (output)->valid;
#line 473 "VectorModule.cs"
                    bool csharp2cuda_temp_47;
#line 473 "VectorModule.cs"
                    if (csharp2cuda_temp_46)
                    {
#line 473 "VectorModule.cs"
                        int csharp2cuda_temp_48 = (first)->count;
#line 473 "VectorModule.cs"
                        csharp2cuda_temp_47 = ((index) < (csharp2cuda_temp_48));
                    }
                    else
                    {
#line 473 "VectorModule.cs"
                        csharp2cuda_temp_47 = false;
                    }
                    if (!(csharp2cuda_temp_47))
                        break;
#line 474 "VectorModule.cs"
                    {
#line 475 "VectorModule.cs"
#line 475 "VectorModule.cs"
                        float* csharp2cuda_temp_49 = &((result)[index]);
#line 475 "VectorModule.cs"
                        float csharp2cuda_temp_50 = (a)[index];
#line 475 "VectorModule.cs"
                        float csharp2cuda_temp_51 = (second)->scalar_value;
                        (*(csharp2cuda_temp_49) = __fadd_rn(csharp2cuda_temp_50, csharp2cuda_temp_51));
#line 476 "VectorModule.cs"
#line 476 "VectorModule.cs"
                        float csharp2cuda_temp_52 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_52))))
                        {
#line 476 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 473 "VectorModule.cs"
                    int* csharp2cuda_temp_44 = &(index);
#line 473 "VectorModule.cs"
                    int csharp2cuda_temp_45 = *(csharp2cuda_temp_44);
                    (*(csharp2cuda_temp_44) = csharp2cuda_i32_add(csharp2cuda_temp_45, threads));
                }
            }
#line 478 "VectorModule.cs"
            break;
#line 479 "VectorModule.cs"
        case 2:
        case 9:
        case 26:
        case 47:
#line 483 "VectorModule.cs"
            if (((thread) == (0)))
#line 484 "VectorModule.cs"
            {
#line 485 "VectorModule.cs"
#line 485 "VectorModule.cs"
                int csharp2cuda_temp_53 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_53);
#line 486 "VectorModule.cs"
#line 486 "VectorModule.cs"
                int csharp2cuda_temp_54 = (first)->count;
#line 486 "VectorModule.cs"
                int csharp2cuda_temp_55 = (second)->count;
                if (((csharp2cuda_temp_54) != (csharp2cuda_temp_55)))
                {
#line 486 "VectorModule.cs"
#line 486 "VectorModule.cs"
                    int* csharp2cuda_temp_56 = &((output)->valid);
                    (*(csharp2cuda_temp_56) = 0);
                }
            }
#line 488 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 489 "VectorModule.cs"
            {
#line 489 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 489 "VectorModule.cs"
                    bool csharp2cuda_temp_59 = (output)->valid;
#line 489 "VectorModule.cs"
                    bool csharp2cuda_temp_60;
#line 489 "VectorModule.cs"
                    if (csharp2cuda_temp_59)
                    {
#line 489 "VectorModule.cs"
                        int csharp2cuda_temp_61 = (first)->count;
#line 489 "VectorModule.cs"
                        csharp2cuda_temp_60 = ((index) < (csharp2cuda_temp_61));
                    }
                    else
                    {
#line 489 "VectorModule.cs"
                        csharp2cuda_temp_60 = false;
                    }
                    if (!(csharp2cuda_temp_60))
                        break;
#line 490 "VectorModule.cs"
                    {
#line 491 "VectorModule.cs"
                        float csharp2cuda_temp_62;
#line 491 "VectorModule.cs"
                        if (((opcode) == (2)))
                        {
#line 491 "VectorModule.cs"
                            float csharp2cuda_temp_63 = (a)[index];
#line 491 "VectorModule.cs"
                            float csharp2cuda_temp_64 = (b)[index];
#line 491 "VectorModule.cs"
                            csharp2cuda_temp_62 = __fadd_rn(csharp2cuda_temp_63, csharp2cuda_temp_64);
                        }
                        else
                        {
#line 492 "VectorModule.cs"
                            float csharp2cuda_temp_65;
#line 492 "VectorModule.cs"
                            if (((opcode) == (9)))
                            {
#line 492 "VectorModule.cs"
                                float csharp2cuda_temp_66 = (a)[index];
#line 492 "VectorModule.cs"
                                float csharp2cuda_temp_67 = (b)[index];
#line 492 "VectorModule.cs"
                                csharp2cuda_temp_65 = __fdiv_rn(csharp2cuda_temp_66, csharp2cuda_temp_67);
                            }
                            else
                            {
#line 493 "VectorModule.cs"
                                float csharp2cuda_temp_68;
#line 493 "VectorModule.cs"
                                if (((opcode) == (26)))
                                {
#line 493 "VectorModule.cs"
                                    float csharp2cuda_temp_69 = (a)[index];
#line 493 "VectorModule.cs"
                                    float csharp2cuda_temp_70 = (b)[index];
#line 493 "VectorModule.cs"
                                    csharp2cuda_temp_68 = __fmul_rn(csharp2cuda_temp_69, csharp2cuda_temp_70);
                                }
                                else
                                {
#line 494 "VectorModule.cs"
                                    float csharp2cuda_temp_71 = (a)[index];
#line 494 "VectorModule.cs"
                                    float csharp2cuda_temp_72 = (b)[index];
#line 493 "VectorModule.cs"
                                    csharp2cuda_temp_68 = __fsub_rn(csharp2cuda_temp_71, csharp2cuda_temp_72);
                                }
#line 492 "VectorModule.cs"
                                csharp2cuda_temp_65 = csharp2cuda_temp_68;
                            }
#line 491 "VectorModule.cs"
                            csharp2cuda_temp_62 = csharp2cuda_temp_65;
                        }
#line 491 "VectorModule.cs"
                        float value = csharp2cuda_temp_62;
#line 495 "VectorModule.cs"
#line 495 "VectorModule.cs"
                        float* csharp2cuda_temp_73 = &((result)[index]);
                        (*(csharp2cuda_temp_73) = value);
#line 496 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 496 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 489 "VectorModule.cs"
                    int* csharp2cuda_temp_57 = &(index);
#line 489 "VectorModule.cs"
                    int csharp2cuda_temp_58 = *(csharp2cuda_temp_57);
                    (*(csharp2cuda_temp_57) = csharp2cuda_i32_add(csharp2cuda_temp_58, threads));
                }
            }
#line 498 "VectorModule.cs"
            break;
#line 499 "VectorModule.cs"
        case 3:
#line 500 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 500 "VectorModule.cs"
#line 500 "VectorModule.cs"
                int csharp2cuda_temp_74 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_74, 1));
            }
#line 501 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 502 "VectorModule.cs"
            {
#line 502 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 502 "VectorModule.cs"
                    bool csharp2cuda_temp_77 = (output)->valid;
#line 502 "VectorModule.cs"
                    bool csharp2cuda_temp_78;
#line 502 "VectorModule.cs"
                    if (csharp2cuda_temp_77)
                    {
#line 502 "VectorModule.cs"
                        int csharp2cuda_temp_79 = (first)->count;
#line 502 "VectorModule.cs"
                        csharp2cuda_temp_78 = ((index) < (csharp2cuda_temp_79));
                    }
                    else
                    {
#line 502 "VectorModule.cs"
                        csharp2cuda_temp_78 = false;
                    }
                    if (!(csharp2cuda_temp_78))
                        break;
#line 503 "VectorModule.cs"
#line 503 "VectorModule.cs"
                    float* csharp2cuda_temp_80 = &((result)[index]);
#line 503 "VectorModule.cs"
                    float csharp2cuda_temp_81 = (a)[index];
                    (*(csharp2cuda_temp_80) = csharp2cuda_temp_81);
#line 502 "VectorModule.cs"
                    int* csharp2cuda_temp_75 = &(index);
#line 502 "VectorModule.cs"
                    int csharp2cuda_temp_76 = *(csharp2cuda_temp_75);
                    (*(csharp2cuda_temp_75) = csharp2cuda_i32_add(csharp2cuda_temp_76, threads));
                }
            }
#line 504 "VectorModule.cs"
#line 504 "VectorModule.cs"
            bool csharp2cuda_temp_82;
#line 504 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 504 "VectorModule.cs"
                csharp2cuda_temp_82 = (output)->valid;
            }
            else
            {
#line 504 "VectorModule.cs"
                csharp2cuda_temp_82 = false;
            }
            if (csharp2cuda_temp_82)
            {
#line 504 "VectorModule.cs"
#line 504 "VectorModule.cs"
                int csharp2cuda_temp_83 = (first)->count;
#line 504 "VectorModule.cs"
                float* csharp2cuda_temp_84 = &((result)[csharp2cuda_temp_83]);
#line 504 "VectorModule.cs"
                float csharp2cuda_temp_85 = (second)->scalar_value;
                (*(csharp2cuda_temp_84) = csharp2cuda_temp_85);
            }
#line 505 "VectorModule.cs"
            break;
#line 506 "VectorModule.cs"
        case 4:
        case 5:
#line 508 "VectorModule.cs"
#line 508 "VectorModule.cs"
            bool csharp2cuda_temp_86;
#line 508 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 509 "VectorModule.cs"
                int csharp2cuda_temp_87 = (first)->count;
#line 509 "VectorModule.cs"
                float* csharp2cuda_temp_88 = &((output)->scalar_value);
#line 509 "VectorModule.cs"
                bool csharp2cuda_temp_89 = mathblocks_vector_arg_extreme_value(a, csharp2cuda_temp_87, ((opcode) == (4)), csharp2cuda_temp_88);
#line 508 "VectorModule.cs"
                csharp2cuda_temp_86 = (!(csharp2cuda_temp_89));
            }
            else
            {
#line 508 "VectorModule.cs"
                csharp2cuda_temp_86 = false;
            }
            if (csharp2cuda_temp_86)
            {
#line 510 "VectorModule.cs"
#line 510 "VectorModule.cs"
                int* csharp2cuda_temp_90 = &((output)->valid);
                (*(csharp2cuda_temp_90) = 0);
            }
#line 511 "VectorModule.cs"
            break;
#line 512 "VectorModule.cs"
        case 6:
#line 513 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 513 "VectorModule.cs"
#line 513 "VectorModule.cs"
                int csharp2cuda_temp_91 = (first)->count;
#line 513 "VectorModule.cs"
                int csharp2cuda_temp_92 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_91, csharp2cuda_temp_92));
            }
#line 514 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 515 "VectorModule.cs"
            {
#line 515 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 515 "VectorModule.cs"
                    bool csharp2cuda_temp_95 = (output)->valid;
#line 515 "VectorModule.cs"
                    bool csharp2cuda_temp_96;
#line 515 "VectorModule.cs"
                    if (csharp2cuda_temp_95)
                    {
#line 515 "VectorModule.cs"
                        int csharp2cuda_temp_97 = (first)->count;
#line 515 "VectorModule.cs"
                        csharp2cuda_temp_96 = ((index) < (csharp2cuda_temp_97));
                    }
                    else
                    {
#line 515 "VectorModule.cs"
                        csharp2cuda_temp_96 = false;
                    }
                    if (!(csharp2cuda_temp_96))
                        break;
#line 516 "VectorModule.cs"
#line 516 "VectorModule.cs"
                    float* csharp2cuda_temp_98 = &((result)[index]);
#line 516 "VectorModule.cs"
                    float csharp2cuda_temp_99 = (a)[index];
                    (*(csharp2cuda_temp_98) = csharp2cuda_temp_99);
#line 515 "VectorModule.cs"
                    int* csharp2cuda_temp_93 = &(index);
#line 515 "VectorModule.cs"
                    int csharp2cuda_temp_94 = *(csharp2cuda_temp_93);
                    (*(csharp2cuda_temp_93) = csharp2cuda_i32_add(csharp2cuda_temp_94, threads));
                }
            }
#line 517 "VectorModule.cs"
            {
#line 517 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 517 "VectorModule.cs"
                    bool csharp2cuda_temp_102 = (output)->valid;
#line 517 "VectorModule.cs"
                    bool csharp2cuda_temp_103;
#line 517 "VectorModule.cs"
                    if (csharp2cuda_temp_102)
                    {
#line 517 "VectorModule.cs"
                        int csharp2cuda_temp_104 = (second)->count;
#line 517 "VectorModule.cs"
                        csharp2cuda_temp_103 = ((index) < (csharp2cuda_temp_104));
                    }
                    else
                    {
#line 517 "VectorModule.cs"
                        csharp2cuda_temp_103 = false;
                    }
                    if (!(csharp2cuda_temp_103))
                        break;
#line 518 "VectorModule.cs"
#line 518 "VectorModule.cs"
                    int csharp2cuda_temp_105 = (first)->count;
#line 518 "VectorModule.cs"
                    float* csharp2cuda_temp_106 = &((result)[csharp2cuda_i32_add(csharp2cuda_temp_105, index)]);
#line 518 "VectorModule.cs"
                    float csharp2cuda_temp_107 = (b)[index];
                    (*(csharp2cuda_temp_106) = csharp2cuda_temp_107);
#line 517 "VectorModule.cs"
                    int* csharp2cuda_temp_100 = &(index);
#line 517 "VectorModule.cs"
                    int csharp2cuda_temp_101 = *(csharp2cuda_temp_100);
                    (*(csharp2cuda_temp_100) = csharp2cuda_i32_add(csharp2cuda_temp_101, threads));
                }
            }
#line 519 "VectorModule.cs"
            break;
#line 520 "VectorModule.cs"
        case 7:
#line 521 "VectorModule.cs"
            if (((thread) == (0)))
#line 522 "VectorModule.cs"
            {
#line 523 "VectorModule.cs"
#line 523 "VectorModule.cs"
                int csharp2cuda_temp_108 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_108);
#line 524 "VectorModule.cs"
                float product = 1.0f;
#line 525 "VectorModule.cs"
                {
#line 525 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 525 "VectorModule.cs"
                        bool csharp2cuda_temp_110 = (output)->valid;
#line 525 "VectorModule.cs"
                        bool csharp2cuda_temp_111;
#line 525 "VectorModule.cs"
                        if (csharp2cuda_temp_110)
                        {
#line 525 "VectorModule.cs"
                            int csharp2cuda_temp_112 = (first)->count;
#line 525 "VectorModule.cs"
                            csharp2cuda_temp_111 = ((index) < (csharp2cuda_temp_112));
                        }
                        else
                        {
#line 525 "VectorModule.cs"
                            csharp2cuda_temp_111 = false;
                        }
                        if (!(csharp2cuda_temp_111))
                            break;
#line 526 "VectorModule.cs"
                        {
#line 527 "VectorModule.cs"
#line 527 "VectorModule.cs"
                            float* csharp2cuda_temp_113 = &(product);
#line 527 "VectorModule.cs"
                            float csharp2cuda_temp_114 = *(csharp2cuda_temp_113);
#line 527 "VectorModule.cs"
                            float csharp2cuda_temp_115 = (a)[index];
                            (*(csharp2cuda_temp_113) = __fmul_rn(csharp2cuda_temp_114, csharp2cuda_temp_115));
#line 528 "VectorModule.cs"
#line 528 "VectorModule.cs"
                            float* csharp2cuda_temp_116 = &((result)[index]);
                            (*(csharp2cuda_temp_116) = product);
#line 529 "VectorModule.cs"
                            if ((!(isfinite(product))))
                            {
#line 529 "VectorModule.cs"
#line 529 "VectorModule.cs"
                                int* csharp2cuda_temp_117 = &((output)->valid);
                                (*(csharp2cuda_temp_117) = 0);
                            }
                        }
#line 525 "VectorModule.cs"
                        int* csharp2cuda_temp_109 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_109));
                    }
                }
            }
#line 532 "VectorModule.cs"
            break;
#line 533 "VectorModule.cs"
        case 8:
#line 534 "VectorModule.cs"
            if (((thread) == (0)))
#line 535 "VectorModule.cs"
            {
#line 536 "VectorModule.cs"
#line 536 "VectorModule.cs"
                int csharp2cuda_temp_118 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_118);
#line 537 "VectorModule.cs"
                float sum = 0.0f;
#line 538 "VectorModule.cs"
                {
#line 538 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 538 "VectorModule.cs"
                        bool csharp2cuda_temp_120 = (output)->valid;
#line 538 "VectorModule.cs"
                        bool csharp2cuda_temp_121;
#line 538 "VectorModule.cs"
                        if (csharp2cuda_temp_120)
                        {
#line 538 "VectorModule.cs"
                            int csharp2cuda_temp_122 = (first)->count;
#line 538 "VectorModule.cs"
                            csharp2cuda_temp_121 = ((index) < (csharp2cuda_temp_122));
                        }
                        else
                        {
#line 538 "VectorModule.cs"
                            csharp2cuda_temp_121 = false;
                        }
                        if (!(csharp2cuda_temp_121))
                            break;
#line 539 "VectorModule.cs"
                        {
#line 540 "VectorModule.cs"
#line 540 "VectorModule.cs"
                            float* csharp2cuda_temp_123 = &(sum);
#line 540 "VectorModule.cs"
                            float csharp2cuda_temp_124 = *(csharp2cuda_temp_123);
#line 540 "VectorModule.cs"
                            float csharp2cuda_temp_125 = (a)[index];
                            (*(csharp2cuda_temp_123) = __fadd_rn(csharp2cuda_temp_124, csharp2cuda_temp_125));
#line 541 "VectorModule.cs"
#line 541 "VectorModule.cs"
                            float* csharp2cuda_temp_126 = &((result)[index]);
                            (*(csharp2cuda_temp_126) = sum);
#line 542 "VectorModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 542 "VectorModule.cs"
#line 542 "VectorModule.cs"
                                int* csharp2cuda_temp_127 = &((output)->valid);
                                (*(csharp2cuda_temp_127) = 0);
                            }
                        }
#line 538 "VectorModule.cs"
                        int* csharp2cuda_temp_119 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_119));
                    }
                }
            }
#line 545 "VectorModule.cs"
            break;
#line 546 "VectorModule.cs"
        case 10:
#line 547 "VectorModule.cs"
            if (((thread) == (0)))
#line 548 "VectorModule.cs"
            {
#line 549 "VectorModule.cs"
#line 549 "VectorModule.cs"
                int csharp2cuda_temp_128 = (first)->count;
#line 549 "VectorModule.cs"
                int csharp2cuda_temp_129 = (second)->count;
                if (((csharp2cuda_temp_128) != (csharp2cuda_temp_129)))
                {
#line 549 "VectorModule.cs"
#line 549 "VectorModule.cs"
                    int* csharp2cuda_temp_130 = &((output)->valid);
                    (*(csharp2cuda_temp_130) = 0);
                }
                else
#line 551 "VectorModule.cs"
                {
#line 552 "VectorModule.cs"
#line 552 "VectorModule.cs"
                    float* csharp2cuda_temp_131 = &((output)->scalar_value);
#line 552 "VectorModule.cs"
                    int csharp2cuda_temp_132 = (first)->count;
#line 552 "VectorModule.cs"
                    float csharp2cuda_temp_133 = mathblocks_compensated_product_sum(a, b, csharp2cuda_temp_132);
                    (*(csharp2cuda_temp_131) = csharp2cuda_temp_133);
#line 553 "VectorModule.cs"
#line 553 "VectorModule.cs"
                    float csharp2cuda_temp_134 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_134))))
                    {
#line 553 "VectorModule.cs"
#line 553 "VectorModule.cs"
                        int* csharp2cuda_temp_135 = &((output)->valid);
                        (*(csharp2cuda_temp_135) = 0);
                    }
                }
            }
#line 556 "VectorModule.cs"
            break;
#line 557 "VectorModule.cs"
        case 11:
        case 15:
        case 20:
#line 560 "VectorModule.cs"
            if (((thread) == (0)))
#line 561 "VectorModule.cs"
            {
#line 562 "VectorModule.cs"
#line 562 "VectorModule.cs"
                int csharp2cuda_temp_136 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_136);
#line 563 "VectorModule.cs"
#line 563 "VectorModule.cs"
                int csharp2cuda_temp_137 = (first)->count;
#line 563 "VectorModule.cs"
                int csharp2cuda_temp_138 = (second)->count;
                if (((csharp2cuda_temp_137) != (csharp2cuda_temp_138)))
                {
#line 563 "VectorModule.cs"
#line 563 "VectorModule.cs"
                    int* csharp2cuda_temp_139 = &((output)->valid);
                    (*(csharp2cuda_temp_139) = 0);
                }
            }
#line 565 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 566 "VectorModule.cs"
            {
#line 566 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 566 "VectorModule.cs"
                    bool csharp2cuda_temp_142 = (output)->valid;
#line 566 "VectorModule.cs"
                    bool csharp2cuda_temp_143;
#line 566 "VectorModule.cs"
                    if (csharp2cuda_temp_142)
                    {
#line 566 "VectorModule.cs"
                        int csharp2cuda_temp_144 = (first)->count;
#line 566 "VectorModule.cs"
                        csharp2cuda_temp_143 = ((index) < (csharp2cuda_temp_144));
                    }
                    else
                    {
#line 566 "VectorModule.cs"
                        csharp2cuda_temp_143 = false;
                    }
                    if (!(csharp2cuda_temp_143))
                        break;
#line 567 "VectorModule.cs"
                    {
#line 569 "VectorModule.cs"
#line 569 "VectorModule.cs"
                        float csharp2cuda_temp_145 = (a)[index];
#line 569 "VectorModule.cs"
                        bool csharp2cuda_temp_146;
#line 569 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_145)))))
                        {
#line 569 "VectorModule.cs"
                            float csharp2cuda_temp_147 = (b)[index];
#line 569 "VectorModule.cs"
                            csharp2cuda_temp_146 = (!(isfinite(csharp2cuda_temp_147)));
                        }
                        else
                        {
#line 569 "VectorModule.cs"
                            csharp2cuda_temp_146 = true;
                        }
                        if (csharp2cuda_temp_146)
                        {
#line 569 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 570 "VectorModule.cs"
#line 570 "VectorModule.cs"
                        int* csharp2cuda_temp_148 = &((boolean_result)[index]);
#line 570 "VectorModule.cs"
                        bool csharp2cuda_temp_149;
#line 570 "VectorModule.cs"
                        if (((opcode) == (11)))
                        {
#line 570 "VectorModule.cs"
                            float csharp2cuda_temp_150 = (a)[index];
#line 570 "VectorModule.cs"
                            float csharp2cuda_temp_151 = (b)[index];
#line 570 "VectorModule.cs"
                            csharp2cuda_temp_149 = ((csharp2cuda_temp_150) == (csharp2cuda_temp_151));
                        }
                        else
                        {
#line 571 "VectorModule.cs"
                            bool csharp2cuda_temp_152;
#line 571 "VectorModule.cs"
                            if (((opcode) == (15)))
                            {
#line 571 "VectorModule.cs"
                                float csharp2cuda_temp_153 = (a)[index];
#line 571 "VectorModule.cs"
                                float csharp2cuda_temp_154 = (b)[index];
#line 571 "VectorModule.cs"
                                csharp2cuda_temp_152 = ((csharp2cuda_temp_153) > (csharp2cuda_temp_154));
                            }
                            else
                            {
#line 572 "VectorModule.cs"
                                float csharp2cuda_temp_155 = (a)[index];
#line 572 "VectorModule.cs"
                                float csharp2cuda_temp_156 = (b)[index];
#line 571 "VectorModule.cs"
                                csharp2cuda_temp_152 = ((csharp2cuda_temp_155) < (csharp2cuda_temp_156));
                            }
#line 570 "VectorModule.cs"
                            csharp2cuda_temp_149 = csharp2cuda_temp_152;
                        }
                        (*(csharp2cuda_temp_148) = csharp2cuda_temp_149);
                    }
#line 566 "VectorModule.cs"
                    int* csharp2cuda_temp_140 = &(index);
#line 566 "VectorModule.cs"
                    int csharp2cuda_temp_141 = *(csharp2cuda_temp_140);
                    (*(csharp2cuda_temp_140) = csharp2cuda_i32_add(csharp2cuda_temp_141, threads));
                }
            }
#line 574 "VectorModule.cs"
            break;
#line 575 "VectorModule.cs"
        case 12:
        case 27:
        case 44:
#line 578 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 578 "VectorModule.cs"
#line 578 "VectorModule.cs"
                int csharp2cuda_temp_157 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_157);
            }
#line 579 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 580 "VectorModule.cs"
            {
#line 580 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 580 "VectorModule.cs"
                    bool csharp2cuda_temp_160 = (output)->valid;
#line 580 "VectorModule.cs"
                    bool csharp2cuda_temp_161;
#line 580 "VectorModule.cs"
                    if (csharp2cuda_temp_160)
                    {
#line 580 "VectorModule.cs"
                        int csharp2cuda_temp_162 = (first)->count;
#line 580 "VectorModule.cs"
                        csharp2cuda_temp_161 = ((index) < (csharp2cuda_temp_162));
                    }
                    else
                    {
#line 580 "VectorModule.cs"
                        csharp2cuda_temp_161 = false;
                    }
                    if (!(csharp2cuda_temp_161))
                        break;
#line 581 "VectorModule.cs"
                    {
#line 582 "VectorModule.cs"
                        float csharp2cuda_temp_163;
#line 582 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 582 "VectorModule.cs"
                            float csharp2cuda_temp_164 = (a)[index];
#line 582 "VectorModule.cs"
                            csharp2cuda_temp_163 = mathblocks_exponential(csharp2cuda_temp_164);
                        }
                        else
                        {
#line 583 "VectorModule.cs"
                            float csharp2cuda_temp_165;
#line 583 "VectorModule.cs"
                            if (((opcode) == (27)))
                            {
#line 583 "VectorModule.cs"
                                float csharp2cuda_temp_166 = (a)[index];
#line 583 "VectorModule.cs"
                                csharp2cuda_temp_165 = mathblocks_natural_logarithm(csharp2cuda_temp_166);
                            }
                            else
                            {
#line 584 "VectorModule.cs"
                                float csharp2cuda_temp_167 = (a)[index];
#line 583 "VectorModule.cs"
                                csharp2cuda_temp_165 = mathblocks_square_root(csharp2cuda_temp_167);
                            }
#line 582 "VectorModule.cs"
                            csharp2cuda_temp_163 = csharp2cuda_temp_165;
                        }
#line 582 "VectorModule.cs"
                        float value = csharp2cuda_temp_163;
#line 585 "VectorModule.cs"
#line 585 "VectorModule.cs"
                        float* csharp2cuda_temp_168 = &((result)[index]);
                        (*(csharp2cuda_temp_168) = value);
#line 586 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 586 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 580 "VectorModule.cs"
                    int* csharp2cuda_temp_158 = &(index);
#line 580 "VectorModule.cs"
                    int csharp2cuda_temp_159 = *(csharp2cuda_temp_158);
                    (*(csharp2cuda_temp_158) = csharp2cuda_i32_add(csharp2cuda_temp_159, threads));
                }
            }
#line 588 "VectorModule.cs"
            break;
#line 589 "VectorModule.cs"
        case 13:
#line 590 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 590 "VectorModule.cs"
#line 590 "VectorModule.cs"
                int csharp2cuda_temp_169 = (second)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_169);
            }
#line 591 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 592 "VectorModule.cs"
            {
#line 592 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 592 "VectorModule.cs"
                    bool csharp2cuda_temp_172 = (output)->valid;
#line 592 "VectorModule.cs"
                    bool csharp2cuda_temp_173;
#line 592 "VectorModule.cs"
                    if (csharp2cuda_temp_172)
                    {
#line 592 "VectorModule.cs"
                        int csharp2cuda_temp_174 = (second)->count;
#line 592 "VectorModule.cs"
                        csharp2cuda_temp_173 = ((index) < (csharp2cuda_temp_174));
                    }
                    else
                    {
#line 592 "VectorModule.cs"
                        csharp2cuda_temp_173 = false;
                    }
                    if (!(csharp2cuda_temp_173))
                        break;
#line 593 "VectorModule.cs"
                    {
#line 594 "VectorModule.cs"
                        int source_index = 0;
#line 595 "VectorModule.cs"
#line 595 "VectorModule.cs"
                        float csharp2cuda_temp_175 = (b)[index];
#line 595 "VectorModule.cs"
                        int* csharp2cuda_temp_176 = &(source_index);
#line 595 "VectorModule.cs"
                        bool csharp2cuda_temp_177 = mathblocks_nonnegative_integer(csharp2cuda_temp_175, csharp2cuda_temp_176);
#line 595 "VectorModule.cs"
                        bool csharp2cuda_temp_178;
#line 595 "VectorModule.cs"
                        if (!((!(csharp2cuda_temp_177))))
                        {
#line 595 "VectorModule.cs"
                            int csharp2cuda_temp_179 = (first)->count;
#line 595 "VectorModule.cs"
                            csharp2cuda_temp_178 = ((source_index) >= (csharp2cuda_temp_179));
                        }
                        else
                        {
#line 595 "VectorModule.cs"
                            csharp2cuda_temp_178 = true;
                        }
                        if (csharp2cuda_temp_178)
                        {
#line 596 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                        else
                        {
#line 598 "VectorModule.cs"
#line 598 "VectorModule.cs"
                            float* csharp2cuda_temp_180 = &((result)[index]);
#line 598 "VectorModule.cs"
                            float csharp2cuda_temp_181 = (a)[source_index];
                            (*(csharp2cuda_temp_180) = csharp2cuda_temp_181);
                        }
                    }
#line 592 "VectorModule.cs"
                    int* csharp2cuda_temp_170 = &(index);
#line 592 "VectorModule.cs"
                    int csharp2cuda_temp_171 = *(csharp2cuda_temp_170);
                    (*(csharp2cuda_temp_170) = csharp2cuda_i32_add(csharp2cuda_temp_171, threads));
                }
            }
#line 600 "VectorModule.cs"
            break;
#line 601 "VectorModule.cs"
        case 14:
#line 602 "VectorModule.cs"
#line 602 "VectorModule.cs"
            bool csharp2cuda_temp_182;
#line 602 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 603 "VectorModule.cs"
                unsigned long long csharp2cuda_temp_183 = (output)->scratch_pointer;
#line 603 "VectorModule.cs"
                bool csharp2cuda_temp_184;
#line 603 "VectorModule.cs"
                if (!(((csharp2cuda_temp_183) == (((unsigned long long)(0))))))
                {
#line 604 "VectorModule.cs"
                    int csharp2cuda_temp_185 = (first)->count;
#line 604 "VectorModule.cs"
                    float* csharp2cuda_temp_186 = &((output)->scalar_value);
#line 604 "VectorModule.cs"
                    bool csharp2cuda_temp_187 = mathblocks_vector_geometric_mean_value(a, csharp2cuda_temp_185, result, csharp2cuda_temp_186);
#line 603 "VectorModule.cs"
                    csharp2cuda_temp_184 = (!(csharp2cuda_temp_187));
                }
                else
                {
#line 603 "VectorModule.cs"
                    csharp2cuda_temp_184 = true;
                }
#line 602 "VectorModule.cs"
                csharp2cuda_temp_182 = csharp2cuda_temp_184;
            }
            else
            {
#line 602 "VectorModule.cs"
                csharp2cuda_temp_182 = false;
            }
            if (csharp2cuda_temp_182)
            {
#line 605 "VectorModule.cs"
#line 605 "VectorModule.cs"
                int* csharp2cuda_temp_188 = &((output)->valid);
                (*(csharp2cuda_temp_188) = 0);
            }
#line 606 "VectorModule.cs"
            break;
#line 607 "VectorModule.cs"
        case 16:
#line 608 "VectorModule.cs"
            if (((thread) == (0)))
#line 609 "VectorModule.cs"
            {
#line 610 "VectorModule.cs"
                int index = 0;
#line 611 "VectorModule.cs"
#line 611 "VectorModule.cs"
                float csharp2cuda_temp_189 = (second)->scalar_value;
#line 611 "VectorModule.cs"
                int* csharp2cuda_temp_190 = &(index);
#line 611 "VectorModule.cs"
                bool csharp2cuda_temp_191 = mathblocks_nonnegative_integer(csharp2cuda_temp_189, csharp2cuda_temp_190);
#line 611 "VectorModule.cs"
                bool csharp2cuda_temp_192;
#line 611 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_191))))
                {
#line 611 "VectorModule.cs"
                    int csharp2cuda_temp_193 = (first)->count;
#line 611 "VectorModule.cs"
                    csharp2cuda_temp_192 = ((index) >= (csharp2cuda_temp_193));
                }
                else
                {
#line 611 "VectorModule.cs"
                    csharp2cuda_temp_192 = true;
                }
                if (csharp2cuda_temp_192)
                {
#line 612 "VectorModule.cs"
#line 612 "VectorModule.cs"
                    int* csharp2cuda_temp_194 = &((output)->valid);
                    (*(csharp2cuda_temp_194) = 0);
                }
                else
                {
#line 614 "VectorModule.cs"
#line 614 "VectorModule.cs"
                    float* csharp2cuda_temp_195 = &((output)->scalar_value);
#line 614 "VectorModule.cs"
                    float csharp2cuda_temp_196 = (a)[index];
                    (*(csharp2cuda_temp_195) = csharp2cuda_temp_196);
                }
            }
#line 616 "VectorModule.cs"
            break;
#line 617 "VectorModule.cs"
        case 17:
        case 18:
#line 619 "VectorModule.cs"
            if (((thread) == (0)))
#line 620 "VectorModule.cs"
            {
#line 621 "VectorModule.cs"
                float csharp2cuda_temp_197;
#line 621 "VectorModule.cs"
                if (((opcode) == (17)))
                {
#line 622 "VectorModule.cs"
                    int csharp2cuda_temp_198 = (first)->count;
#line 621 "VectorModule.cs"
                    csharp2cuda_temp_197 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_198);
                }
                else
                {
#line 623 "VectorModule.cs"
                    int csharp2cuda_temp_199 = (first)->count;
#line 623 "VectorModule.cs"
                    float csharp2cuda_temp_200 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_199);
#line 621 "VectorModule.cs"
                    csharp2cuda_temp_197 = mathblocks_square_root(csharp2cuda_temp_200);
                }
#line 621 "VectorModule.cs"
                float norm = csharp2cuda_temp_197;
#line 624 "VectorModule.cs"
#line 624 "VectorModule.cs"
                float* csharp2cuda_temp_201 = &((output)->scalar_value);
                (*(csharp2cuda_temp_201) = norm);
#line 625 "VectorModule.cs"
                if ((!(isfinite(norm))))
                {
#line 625 "VectorModule.cs"
#line 625 "VectorModule.cs"
                    int* csharp2cuda_temp_202 = &((output)->valid);
                    (*(csharp2cuda_temp_202) = 0);
                }
            }
#line 627 "VectorModule.cs"
            break;
#line 628 "VectorModule.cs"
        case 19:
#line 629 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 629 "VectorModule.cs"
#line 629 "VectorModule.cs"
                float* csharp2cuda_temp_203 = &((output)->scalar_value);
#line 629 "VectorModule.cs"
                int csharp2cuda_temp_204 = (first)->count;
                (*(csharp2cuda_temp_203) = ((float)(csharp2cuda_temp_204)));
            }
#line 630 "VectorModule.cs"
            break;
#line 631 "VectorModule.cs"
        case 21:
#line 632 "VectorModule.cs"
            if (((thread) == (0)))
#line 633 "VectorModule.cs"
            {
#line 634 "VectorModule.cs"
                int count = 0;
#line 635 "VectorModule.cs"
#line 635 "VectorModule.cs"
                float csharp2cuda_temp_205 = (third)->scalar_value;
#line 635 "VectorModule.cs"
                int* csharp2cuda_temp_206 = &(count);
#line 635 "VectorModule.cs"
                bool csharp2cuda_temp_207 = mathblocks_nonnegative_integer(csharp2cuda_temp_205, csharp2cuda_temp_206);
#line 635 "VectorModule.cs"
                bool csharp2cuda_temp_208;
#line 635 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_207))))
                {
#line 635 "VectorModule.cs"
                    csharp2cuda_temp_208 = ((count) <= (0));
                }
                else
                {
#line 635 "VectorModule.cs"
                    csharp2cuda_temp_208 = true;
                }
#line 635 "VectorModule.cs"
                bool csharp2cuda_temp_209;
#line 635 "VectorModule.cs"
                if (!(csharp2cuda_temp_208))
                {
#line 635 "VectorModule.cs"
                    csharp2cuda_temp_209 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 635 "VectorModule.cs"
                    csharp2cuda_temp_209 = true;
                }
                if (csharp2cuda_temp_209)
                {
#line 636 "VectorModule.cs"
#line 636 "VectorModule.cs"
                    int* csharp2cuda_temp_210 = &((output)->valid);
                    (*(csharp2cuda_temp_210) = 0);
                }
                else
                {
#line 638 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 640 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 641 "VectorModule.cs"
            if ((output)->valid)
#line 642 "VectorModule.cs"
            {
#line 643 "VectorModule.cs"
                float start = (first)->scalar_value;
#line 644 "VectorModule.cs"
                float end = (second)->scalar_value;
#line 645 "VectorModule.cs"
                int csharp2cuda_temp_211 = (output)->count;
#line 645 "VectorModule.cs"
                float csharp2cuda_temp_212;
#line 645 "VectorModule.cs"
                if (((csharp2cuda_temp_211) == (1)))
                {
#line 645 "VectorModule.cs"
                    csharp2cuda_temp_212 = 0.0f;
                }
                else
                {
#line 645 "VectorModule.cs"
                    int csharp2cuda_temp_213 = (output)->count;
#line 645 "VectorModule.cs"
                    csharp2cuda_temp_212 = __fdiv_rn(__fsub_rn(end, start), ((float)(csharp2cuda_i32_sub(csharp2cuda_temp_213, 1))));
                }
#line 645 "VectorModule.cs"
                float step = csharp2cuda_temp_212;
#line 646 "VectorModule.cs"
                {
#line 646 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
#line 646 "VectorModule.cs"
                        int csharp2cuda_temp_216 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_216))))
                            break;
#line 647 "VectorModule.cs"
                        {
#line 648 "VectorModule.cs"
#line 648 "VectorModule.cs"
                            float* csharp2cuda_temp_217 = &((result)[index]);
#line 648 "VectorModule.cs"
                            int csharp2cuda_temp_218 = (output)->count;
#line 648 "VectorModule.cs"
                            float csharp2cuda_temp_219;
#line 648 "VectorModule.cs"
                            if (((index) == (csharp2cuda_i32_sub(csharp2cuda_temp_218, 1))))
                            {
#line 648 "VectorModule.cs"
                                csharp2cuda_temp_219 = end;
                            }
                            else
                            {
#line 648 "VectorModule.cs"
                                csharp2cuda_temp_219 = __fadd_rn(start, __fmul_rn(step, ((float)(index))));
                            }
                            (*(csharp2cuda_temp_217) = csharp2cuda_temp_219);
#line 649 "VectorModule.cs"
#line 649 "VectorModule.cs"
                            float csharp2cuda_temp_220 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_220))))
                            {
#line 649 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
                            }
                        }
#line 646 "VectorModule.cs"
                        int* csharp2cuda_temp_214 = &(index);
#line 646 "VectorModule.cs"
                        int csharp2cuda_temp_215 = *(csharp2cuda_temp_214);
                        (*(csharp2cuda_temp_214) = csharp2cuda_i32_add(csharp2cuda_temp_215, threads));
                    }
                }
            }
#line 652 "VectorModule.cs"
            break;
#line 653 "VectorModule.cs"
        case 22:
        case 25:
#line 655 "VectorModule.cs"
            if (((thread) == (0)))
#line 656 "VectorModule.cs"
            {
#line 657 "VectorModule.cs"
#line 657 "VectorModule.cs"
                int csharp2cuda_temp_221 = (first)->count;
                if (((csharp2cuda_temp_221) <= (0)))
#line 658 "VectorModule.cs"
                {
#line 659 "VectorModule.cs"
#line 659 "VectorModule.cs"
                    int* csharp2cuda_temp_222 = &((output)->valid);
                    (*(csharp2cuda_temp_222) = 0);
#line 660 "VectorModule.cs"
                    break;
                }
#line 662 "VectorModule.cs"
                float selected = (a)[0];
#line 663 "VectorModule.cs"
                {
#line 663 "VectorModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 663 "VectorModule.cs"
                        int csharp2cuda_temp_224 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_224))))
                            break;
#line 664 "VectorModule.cs"
#line 664 "VectorModule.cs"
                        float* csharp2cuda_temp_225 = &(selected);
#line 664 "VectorModule.cs"
                        float csharp2cuda_temp_226;
#line 664 "VectorModule.cs"
                        if (((opcode) == (22)))
                        {
#line 665 "VectorModule.cs"
                            float csharp2cuda_temp_227 = (a)[index];
#line 664 "VectorModule.cs"
                            csharp2cuda_temp_226 = mathblocks_maximum(selected, csharp2cuda_temp_227);
                        }
                        else
                        {
#line 666 "VectorModule.cs"
                            float csharp2cuda_temp_228 = (a)[index];
#line 664 "VectorModule.cs"
                            csharp2cuda_temp_226 = mathblocks_minimum(selected, csharp2cuda_temp_228);
                        }
                        (*(csharp2cuda_temp_225) = csharp2cuda_temp_226);
#line 663 "VectorModule.cs"
                        int* csharp2cuda_temp_223 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_223));
                    }
                }
#line 667 "VectorModule.cs"
#line 667 "VectorModule.cs"
                float* csharp2cuda_temp_229 = &((output)->scalar_value);
                (*(csharp2cuda_temp_229) = selected);
            }
#line 669 "VectorModule.cs"
            break;
#line 670 "VectorModule.cs"
        case 23:
        case 48:
#line 672 "VectorModule.cs"
            if (((thread) == (0)))
#line 673 "VectorModule.cs"
            {
#line 674 "VectorModule.cs"
                int csharp2cuda_temp_230 = (first)->count;
#line 674 "VectorModule.cs"
                float sum = mathblocks_compensated_sum(a, csharp2cuda_temp_230);
#line 675 "VectorModule.cs"
#line 675 "VectorModule.cs"
                float* csharp2cuda_temp_231 = &((output)->scalar_value);
#line 675 "VectorModule.cs"
                float csharp2cuda_temp_232;
#line 675 "VectorModule.cs"
                if (((opcode) == (23)))
                {
#line 675 "VectorModule.cs"
                    int csharp2cuda_temp_233 = (first)->count;
#line 675 "VectorModule.cs"
                    csharp2cuda_temp_232 = __fdiv_rn(sum, ((float)(csharp2cuda_temp_233)));
                }
                else
                {
#line 675 "VectorModule.cs"
                    csharp2cuda_temp_232 = sum;
                }
                (*(csharp2cuda_temp_231) = csharp2cuda_temp_232);
#line 676 "VectorModule.cs"
#line 676 "VectorModule.cs"
                float csharp2cuda_temp_234 = (output)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_234))))
                {
#line 676 "VectorModule.cs"
#line 676 "VectorModule.cs"
                    int* csharp2cuda_temp_235 = &((output)->valid);
                    (*(csharp2cuda_temp_235) = 0);
                }
            }
#line 678 "VectorModule.cs"
            break;
#line 679 "VectorModule.cs"
        case 24:
        case 35:
#line 681 "VectorModule.cs"
            if (((thread) == (0)))
#line 682 "VectorModule.cs"
            {
#line 683 "VectorModule.cs"
                float csharp2cuda_temp_236;
#line 683 "VectorModule.cs"
                if (((opcode) == (24)))
                {
#line 683 "VectorModule.cs"
                    csharp2cuda_temp_236 = 0.5f;
                }
                else
                {
#line 683 "VectorModule.cs"
                    csharp2cuda_temp_236 = (second)->scalar_value;
                }
#line 683 "VectorModule.cs"
                float probability = csharp2cuda_temp_236;
#line 684 "VectorModule.cs"
#line 684 "VectorModule.cs"
                int csharp2cuda_temp_237 = (first)->count;
#line 684 "VectorModule.cs"
                bool csharp2cuda_temp_238;
#line 684 "VectorModule.cs"
                if (!(((csharp2cuda_temp_237) <= (0))))
                {
#line 684 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_239 = (output)->scratch_pointer;
#line 684 "VectorModule.cs"
                    csharp2cuda_temp_238 = ((csharp2cuda_temp_239) == (((unsigned long long)(0))));
                }
                else
                {
#line 684 "VectorModule.cs"
                    csharp2cuda_temp_238 = true;
                }
#line 684 "VectorModule.cs"
                bool csharp2cuda_temp_240;
#line 684 "VectorModule.cs"
                if (!(csharp2cuda_temp_238))
                {
#line 684 "VectorModule.cs"
                    csharp2cuda_temp_240 = ((probability) < (0.0f));
                }
                else
                {
#line 684 "VectorModule.cs"
                    csharp2cuda_temp_240 = true;
                }
#line 684 "VectorModule.cs"
                bool csharp2cuda_temp_241;
#line 684 "VectorModule.cs"
                if (!(csharp2cuda_temp_240))
                {
#line 684 "VectorModule.cs"
                    csharp2cuda_temp_241 = ((probability) > (1.0f));
                }
                else
                {
#line 684 "VectorModule.cs"
                    csharp2cuda_temp_241 = true;
                }
                if (csharp2cuda_temp_241)
                {
#line 686 "VectorModule.cs"
#line 686 "VectorModule.cs"
                    int* csharp2cuda_temp_242 = &((output)->valid);
                    (*(csharp2cuda_temp_242) = 0);
                }
                else
#line 688 "VectorModule.cs"
                {
#line 689 "VectorModule.cs"
#line 689 "VectorModule.cs"
                    float* csharp2cuda_temp_243 = &((output)->scalar_value);
#line 689 "VectorModule.cs"
                    float csharp2cuda_temp_244 = mathblocks_quantile(first, output, probability);
                    (*(csharp2cuda_temp_243) = csharp2cuda_temp_244);
#line 690 "VectorModule.cs"
#line 690 "VectorModule.cs"
                    float csharp2cuda_temp_245 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_245))))
                    {
#line 690 "VectorModule.cs"
#line 690 "VectorModule.cs"
                        int* csharp2cuda_temp_246 = &((output)->valid);
                        (*(csharp2cuda_temp_246) = 0);
                    }
                }
            }
#line 693 "VectorModule.cs"
            break;
#line 694 "VectorModule.cs"
        case 28:
        case 29:
#line 696 "VectorModule.cs"
            if (((thread) == (0)))
#line 697 "VectorModule.cs"
            {
#line 698 "VectorModule.cs"
#line 698 "VectorModule.cs"
                int csharp2cuda_temp_247 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_247);
#line 699 "VectorModule.cs"
#line 699 "VectorModule.cs"
                float* csharp2cuda_temp_248 = &((output)->scalar_value);
#line 699 "VectorModule.cs"
                float csharp2cuda_temp_249;
#line 699 "VectorModule.cs"
                if (((opcode) == (28)))
                {
#line 700 "VectorModule.cs"
                    int csharp2cuda_temp_250 = (first)->count;
#line 699 "VectorModule.cs"
                    csharp2cuda_temp_249 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_250);
                }
                else
                {
#line 701 "VectorModule.cs"
                    int csharp2cuda_temp_251 = (first)->count;
#line 701 "VectorModule.cs"
                    float csharp2cuda_temp_252 = mathblocks_compensated_product_sum(a, a, csharp2cuda_temp_251);
#line 699 "VectorModule.cs"
                    csharp2cuda_temp_249 = mathblocks_square_root(csharp2cuda_temp_252);
                }
                (*(csharp2cuda_temp_248) = csharp2cuda_temp_249);
#line 702 "VectorModule.cs"
#line 702 "VectorModule.cs"
                float csharp2cuda_temp_253 = (output)->scalar_value;
#line 702 "VectorModule.cs"
                bool csharp2cuda_temp_254;
#line 702 "VectorModule.cs"
                if (!((!(isfinite(csharp2cuda_temp_253)))))
                {
#line 702 "VectorModule.cs"
                    float csharp2cuda_temp_255 = (output)->scalar_value;
#line 702 "VectorModule.cs"
                    csharp2cuda_temp_254 = ((csharp2cuda_temp_255) == (0.0f));
                }
                else
                {
#line 702 "VectorModule.cs"
                    csharp2cuda_temp_254 = true;
                }
                if (csharp2cuda_temp_254)
                {
#line 702 "VectorModule.cs"
#line 702 "VectorModule.cs"
                    int* csharp2cuda_temp_256 = &((output)->valid);
                    (*(csharp2cuda_temp_256) = 0);
                }
            }
#line 704 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 705 "VectorModule.cs"
            {
#line 705 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 705 "VectorModule.cs"
                    bool csharp2cuda_temp_259 = (output)->valid;
#line 705 "VectorModule.cs"
                    bool csharp2cuda_temp_260;
#line 705 "VectorModule.cs"
                    if (csharp2cuda_temp_259)
                    {
#line 705 "VectorModule.cs"
                        int csharp2cuda_temp_261 = (first)->count;
#line 705 "VectorModule.cs"
                        csharp2cuda_temp_260 = ((index) < (csharp2cuda_temp_261));
                    }
                    else
                    {
#line 705 "VectorModule.cs"
                        csharp2cuda_temp_260 = false;
                    }
                    if (!(csharp2cuda_temp_260))
                        break;
#line 706 "VectorModule.cs"
                    {
#line 707 "VectorModule.cs"
#line 707 "VectorModule.cs"
                        float* csharp2cuda_temp_262 = &((result)[index]);
#line 707 "VectorModule.cs"
                        float csharp2cuda_temp_263 = (a)[index];
#line 707 "VectorModule.cs"
                        float csharp2cuda_temp_264 = (output)->scalar_value;
#line 707 "VectorModule.cs"
                        float csharp2cuda_temp_265 = __fdiv_rn(1.0f, csharp2cuda_temp_264);
                        (*(csharp2cuda_temp_262) = __fmul_rn(csharp2cuda_temp_263, csharp2cuda_temp_265));
#line 708 "VectorModule.cs"
#line 708 "VectorModule.cs"
                        float csharp2cuda_temp_266 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_266))))
                        {
#line 708 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 705 "VectorModule.cs"
                    int* csharp2cuda_temp_257 = &(index);
#line 705 "VectorModule.cs"
                    int csharp2cuda_temp_258 = *(csharp2cuda_temp_257);
                    (*(csharp2cuda_temp_257) = csharp2cuda_i32_add(csharp2cuda_temp_258, threads));
                }
            }
#line 710 "VectorModule.cs"
            break;
#line 711 "VectorModule.cs"
        case 30:
#line 712 "VectorModule.cs"
            if (((thread) == (0)))
#line 713 "VectorModule.cs"
            {
#line 714 "VectorModule.cs"
                mathblocks_set_vector_shape(output, 2);
#line 715 "VectorModule.cs"
                if ((output)->valid)
#line 716 "VectorModule.cs"
                {
#line 717 "VectorModule.cs"
#line 717 "VectorModule.cs"
                    float* csharp2cuda_temp_267 = &((result)[0]);
#line 717 "VectorModule.cs"
                    float csharp2cuda_temp_268 = (first)->scalar_value;
                    (*(csharp2cuda_temp_267) = csharp2cuda_temp_268);
#line 718 "VectorModule.cs"
#line 718 "VectorModule.cs"
                    float* csharp2cuda_temp_269 = &((result)[1]);
#line 718 "VectorModule.cs"
                    float csharp2cuda_temp_270 = (second)->scalar_value;
                    (*(csharp2cuda_temp_269) = csharp2cuda_temp_270);
                }
            }
#line 721 "VectorModule.cs"
            break;
#line 722 "VectorModule.cs"
        case 31:
        case 41:
        case 45:
#line 725 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 725 "VectorModule.cs"
#line 725 "VectorModule.cs"
                int csharp2cuda_temp_271 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_271);
            }
#line 726 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 727 "VectorModule.cs"
            {
#line 727 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 727 "VectorModule.cs"
                    bool csharp2cuda_temp_274 = (output)->valid;
#line 727 "VectorModule.cs"
                    bool csharp2cuda_temp_275;
#line 727 "VectorModule.cs"
                    if (csharp2cuda_temp_274)
                    {
#line 727 "VectorModule.cs"
                        int csharp2cuda_temp_276 = (first)->count;
#line 727 "VectorModule.cs"
                        csharp2cuda_temp_275 = ((index) < (csharp2cuda_temp_276));
                    }
                    else
                    {
#line 727 "VectorModule.cs"
                        csharp2cuda_temp_275 = false;
                    }
                    if (!(csharp2cuda_temp_275))
                        break;
#line 728 "VectorModule.cs"
                    {
#line 729 "VectorModule.cs"
                        float csharp2cuda_temp_277;
#line 729 "VectorModule.cs"
                        if (((opcode) == (31)))
                        {
#line 729 "VectorModule.cs"
                            float csharp2cuda_temp_278 = (a)[index];
#line 729 "VectorModule.cs"
                            csharp2cuda_temp_277 = mathblocks_maximum(csharp2cuda_temp_278, 0.0f);
                        }
                        else
                        {
#line 730 "VectorModule.cs"
                            float csharp2cuda_temp_279;
#line 730 "VectorModule.cs"
                            if (((opcode) == (41)))
                            {
#line 730 "VectorModule.cs"
                                float csharp2cuda_temp_280 = (a)[index];
#line 730 "VectorModule.cs"
                                float csharp2cuda_temp_281 = (a)[index];
#line 730 "VectorModule.cs"
                                csharp2cuda_temp_279 = ((float)(csharp2cuda_i32_sub(((((csharp2cuda_temp_280) > (0.0f))) ? 1 : 0), ((((csharp2cuda_temp_281) < (0.0f))) ? 1 : 0))));
                            }
                            else
                            {
#line 731 "VectorModule.cs"
                                float csharp2cuda_temp_282 = (a)[index];
#line 731 "VectorModule.cs"
                                float csharp2cuda_temp_283 = (a)[index];
#line 730 "VectorModule.cs"
                                csharp2cuda_temp_279 = __fmul_rn(csharp2cuda_temp_282, csharp2cuda_temp_283);
                            }
#line 729 "VectorModule.cs"
                            csharp2cuda_temp_277 = csharp2cuda_temp_279;
                        }
#line 729 "VectorModule.cs"
                        float value = csharp2cuda_temp_277;
#line 732 "VectorModule.cs"
#line 732 "VectorModule.cs"
                        float* csharp2cuda_temp_284 = &((result)[index]);
                        (*(csharp2cuda_temp_284) = value);
#line 733 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 733 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 727 "VectorModule.cs"
                    int* csharp2cuda_temp_272 = &(index);
#line 727 "VectorModule.cs"
                    int csharp2cuda_temp_273 = *(csharp2cuda_temp_272);
                    (*(csharp2cuda_temp_272) = csharp2cuda_i32_add(csharp2cuda_temp_273, threads));
                }
            }
#line 735 "VectorModule.cs"
            break;
#line 736 "VectorModule.cs"
        case 32:
#line 737 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 737 "VectorModule.cs"
#line 737 "VectorModule.cs"
                int csharp2cuda_temp_285 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_285);
            }
#line 738 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 739 "VectorModule.cs"
            {
#line 739 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 739 "VectorModule.cs"
                    bool csharp2cuda_temp_288 = (output)->valid;
#line 739 "VectorModule.cs"
                    bool csharp2cuda_temp_289;
#line 739 "VectorModule.cs"
                    if (csharp2cuda_temp_288)
                    {
#line 739 "VectorModule.cs"
                        int csharp2cuda_temp_290 = (first)->count;
#line 739 "VectorModule.cs"
                        csharp2cuda_temp_289 = ((index) < (csharp2cuda_temp_290));
                    }
                    else
                    {
#line 739 "VectorModule.cs"
                        csharp2cuda_temp_289 = false;
                    }
                    if (!(csharp2cuda_temp_289))
                        break;
#line 740 "VectorModule.cs"
                    {
#line 741 "VectorModule.cs"
#line 741 "VectorModule.cs"
                        float* csharp2cuda_temp_291 = &((result)[index]);
#line 741 "VectorModule.cs"
                        float csharp2cuda_temp_292 = (a)[index];
#line 741 "VectorModule.cs"
                        float csharp2cuda_temp_293 = (second)->scalar_value;
                        (*(csharp2cuda_temp_291) = mathblocks_power(csharp2cuda_temp_292, csharp2cuda_temp_293));
#line 742 "VectorModule.cs"
#line 742 "VectorModule.cs"
                        float csharp2cuda_temp_294 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_294))))
                        {
#line 742 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 739 "VectorModule.cs"
                    int* csharp2cuda_temp_286 = &(index);
#line 739 "VectorModule.cs"
                    int csharp2cuda_temp_287 = *(csharp2cuda_temp_286);
                    (*(csharp2cuda_temp_286) = csharp2cuda_i32_add(csharp2cuda_temp_287, threads));
                }
            }
#line 744 "VectorModule.cs"
            break;
#line 745 "VectorModule.cs"
        case 33:
#line 746 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 746 "VectorModule.cs"
#line 746 "VectorModule.cs"
                int csharp2cuda_temp_295 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_295, 1));
            }
#line 747 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 748 "VectorModule.cs"
#line 748 "VectorModule.cs"
            bool csharp2cuda_temp_296;
#line 748 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 748 "VectorModule.cs"
                csharp2cuda_temp_296 = (output)->valid;
            }
            else
            {
#line 748 "VectorModule.cs"
                csharp2cuda_temp_296 = false;
            }
            if (csharp2cuda_temp_296)
            {
#line 748 "VectorModule.cs"
#line 748 "VectorModule.cs"
                float* csharp2cuda_temp_297 = &((result)[0]);
#line 748 "VectorModule.cs"
                float csharp2cuda_temp_298 = (second)->scalar_value;
                (*(csharp2cuda_temp_297) = csharp2cuda_temp_298);
            }
#line 749 "VectorModule.cs"
            {
#line 749 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 749 "VectorModule.cs"
                    bool csharp2cuda_temp_301 = (output)->valid;
#line 749 "VectorModule.cs"
                    bool csharp2cuda_temp_302;
#line 749 "VectorModule.cs"
                    if (csharp2cuda_temp_301)
                    {
#line 749 "VectorModule.cs"
                        int csharp2cuda_temp_303 = (first)->count;
#line 749 "VectorModule.cs"
                        csharp2cuda_temp_302 = ((index) < (csharp2cuda_temp_303));
                    }
                    else
                    {
#line 749 "VectorModule.cs"
                        csharp2cuda_temp_302 = false;
                    }
                    if (!(csharp2cuda_temp_302))
                        break;
#line 750 "VectorModule.cs"
#line 750 "VectorModule.cs"
                    float* csharp2cuda_temp_304 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 750 "VectorModule.cs"
                    float csharp2cuda_temp_305 = (a)[index];
                    (*(csharp2cuda_temp_304) = csharp2cuda_temp_305);
#line 749 "VectorModule.cs"
                    int* csharp2cuda_temp_299 = &(index);
#line 749 "VectorModule.cs"
                    int csharp2cuda_temp_300 = *(csharp2cuda_temp_299);
                    (*(csharp2cuda_temp_299) = csharp2cuda_i32_add(csharp2cuda_temp_300, threads));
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
                        int csharp2cuda_temp_307 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_307))))
                            break;
#line 756 "VectorModule.cs"
#line 756 "VectorModule.cs"
                        float* csharp2cuda_temp_308 = &(product);
#line 756 "VectorModule.cs"
                        float csharp2cuda_temp_309 = *(csharp2cuda_temp_308);
#line 756 "VectorModule.cs"
                        float csharp2cuda_temp_310 = (a)[index];
                        (*(csharp2cuda_temp_308) = __fmul_rn(csharp2cuda_temp_309, csharp2cuda_temp_310));
#line 756 "VectorModule.cs"
                        int* csharp2cuda_temp_306 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_306));
                    }
                }
#line 757 "VectorModule.cs"
#line 757 "VectorModule.cs"
                float* csharp2cuda_temp_311 = &((output)->scalar_value);
                (*(csharp2cuda_temp_311) = product);
#line 758 "VectorModule.cs"
                if ((!(isfinite(product))))
                {
#line 758 "VectorModule.cs"
#line 758 "VectorModule.cs"
                    int* csharp2cuda_temp_312 = &((output)->valid);
                    (*(csharp2cuda_temp_312) = 0);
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
                int csharp2cuda_temp_313 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_313);
            }
#line 763 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 764 "VectorModule.cs"
            {
#line 764 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 764 "VectorModule.cs"
                    bool csharp2cuda_temp_316 = (output)->valid;
#line 764 "VectorModule.cs"
                    bool csharp2cuda_temp_317;
#line 764 "VectorModule.cs"
                    if (csharp2cuda_temp_316)
                    {
#line 764 "VectorModule.cs"
                        int csharp2cuda_temp_318 = (first)->count;
#line 764 "VectorModule.cs"
                        csharp2cuda_temp_317 = ((index) < (csharp2cuda_temp_318));
                    }
                    else
                    {
#line 764 "VectorModule.cs"
                        csharp2cuda_temp_317 = false;
                    }
                    if (!(csharp2cuda_temp_317))
                        break;
#line 765 "VectorModule.cs"
#line 765 "VectorModule.cs"
                    float* csharp2cuda_temp_319 = &((result)[index]);
#line 765 "VectorModule.cs"
                    int csharp2cuda_temp_320 = (first)->count;
#line 765 "VectorModule.cs"
                    float csharp2cuda_temp_321 = mathblocks_vector_rank_at(a, csharp2cuda_temp_320, index);
                    (*(csharp2cuda_temp_319) = csharp2cuda_temp_321);
#line 764 "VectorModule.cs"
                    int* csharp2cuda_temp_314 = &(index);
#line 764 "VectorModule.cs"
                    int csharp2cuda_temp_315 = *(csharp2cuda_temp_314);
                    (*(csharp2cuda_temp_314) = csharp2cuda_i32_add(csharp2cuda_temp_315, threads));
                }
            }
#line 766 "VectorModule.cs"
            break;
#line 767 "VectorModule.cs"
        case 37:
#line 768 "VectorModule.cs"
            if (((thread) == (0)))
#line 769 "VectorModule.cs"
            {
#line 770 "VectorModule.cs"
                int count = 0;
#line 771 "VectorModule.cs"
#line 771 "VectorModule.cs"
                float csharp2cuda_temp_322 = (second)->scalar_value;
#line 771 "VectorModule.cs"
                int* csharp2cuda_temp_323 = &(count);
#line 771 "VectorModule.cs"
                bool csharp2cuda_temp_324 = mathblocks_nonnegative_integer(csharp2cuda_temp_322, csharp2cuda_temp_323);
#line 771 "VectorModule.cs"
                bool csharp2cuda_temp_325;
#line 771 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_324))))
                {
#line 771 "VectorModule.cs"
                    csharp2cuda_temp_325 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 771 "VectorModule.cs"
                    csharp2cuda_temp_325 = true;
                }
                if (csharp2cuda_temp_325)
                {
#line 772 "VectorModule.cs"
#line 772 "VectorModule.cs"
                    int* csharp2cuda_temp_326 = &((output)->valid);
                    (*(csharp2cuda_temp_326) = 0);
                }
                else
                {
#line 774 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, count);
                }
            }
#line 776 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 777 "VectorModule.cs"
            {
#line 777 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 777 "VectorModule.cs"
                    bool csharp2cuda_temp_329 = (output)->valid;
#line 777 "VectorModule.cs"
                    bool csharp2cuda_temp_330;
#line 777 "VectorModule.cs"
                    if (csharp2cuda_temp_329)
                    {
#line 777 "VectorModule.cs"
                        int csharp2cuda_temp_331 = (output)->count;
#line 777 "VectorModule.cs"
                        csharp2cuda_temp_330 = ((index) < (csharp2cuda_temp_331));
                    }
                    else
                    {
#line 777 "VectorModule.cs"
                        csharp2cuda_temp_330 = false;
                    }
                    if (!(csharp2cuda_temp_330))
                        break;
#line 778 "VectorModule.cs"
#line 778 "VectorModule.cs"
                    float* csharp2cuda_temp_332 = &((result)[index]);
#line 778 "VectorModule.cs"
                    float csharp2cuda_temp_333 = (first)->scalar_value;
                    (*(csharp2cuda_temp_332) = csharp2cuda_temp_333);
#line 777 "VectorModule.cs"
                    int* csharp2cuda_temp_327 = &(index);
#line 777 "VectorModule.cs"
                    int csharp2cuda_temp_328 = *(csharp2cuda_temp_327);
                    (*(csharp2cuda_temp_327) = csharp2cuda_i32_add(csharp2cuda_temp_328, threads));
                }
            }
#line 779 "VectorModule.cs"
            break;
#line 780 "VectorModule.cs"
        case 38:
#line 781 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 781 "VectorModule.cs"
#line 781 "VectorModule.cs"
                int csharp2cuda_temp_334 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_334);
            }
#line 782 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 783 "VectorModule.cs"
            {
#line 783 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 783 "VectorModule.cs"
                    bool csharp2cuda_temp_337 = (output)->valid;
#line 783 "VectorModule.cs"
                    bool csharp2cuda_temp_338;
#line 783 "VectorModule.cs"
                    if (csharp2cuda_temp_337)
                    {
#line 783 "VectorModule.cs"
                        int csharp2cuda_temp_339 = (first)->count;
#line 783 "VectorModule.cs"
                        csharp2cuda_temp_338 = ((index) < (csharp2cuda_temp_339));
                    }
                    else
                    {
#line 783 "VectorModule.cs"
                        csharp2cuda_temp_338 = false;
                    }
                    if (!(csharp2cuda_temp_338))
                        break;
#line 784 "VectorModule.cs"
#line 784 "VectorModule.cs"
                    float* csharp2cuda_temp_340 = &((result)[index]);
#line 784 "VectorModule.cs"
                    int csharp2cuda_temp_341 = (first)->count;
#line 784 "VectorModule.cs"
                    float csharp2cuda_temp_342 = (a)[csharp2cuda_i32_sub(csharp2cuda_i32_sub(csharp2cuda_temp_341, index), 1)];
                    (*(csharp2cuda_temp_340) = csharp2cuda_temp_342);
#line 783 "VectorModule.cs"
                    int* csharp2cuda_temp_335 = &(index);
#line 783 "VectorModule.cs"
                    int csharp2cuda_temp_336 = *(csharp2cuda_temp_335);
                    (*(csharp2cuda_temp_335) = csharp2cuda_i32_add(csharp2cuda_temp_336, threads));
                }
            }
#line 785 "VectorModule.cs"
            break;
#line 786 "VectorModule.cs"
        case 39:
#line 787 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 787 "VectorModule.cs"
#line 787 "VectorModule.cs"
                int csharp2cuda_temp_343 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_343);
            }
#line 788 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 789 "VectorModule.cs"
            {
#line 789 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 789 "VectorModule.cs"
                    bool csharp2cuda_temp_346 = (output)->valid;
#line 789 "VectorModule.cs"
                    bool csharp2cuda_temp_347;
#line 789 "VectorModule.cs"
                    if (csharp2cuda_temp_346)
                    {
#line 789 "VectorModule.cs"
                        int csharp2cuda_temp_348 = (first)->count;
#line 789 "VectorModule.cs"
                        csharp2cuda_temp_347 = ((index) < (csharp2cuda_temp_348));
                    }
                    else
                    {
#line 789 "VectorModule.cs"
                        csharp2cuda_temp_347 = false;
                    }
                    if (!(csharp2cuda_temp_347))
                        break;
#line 790 "VectorModule.cs"
                    {
#line 791 "VectorModule.cs"
#line 791 "VectorModule.cs"
                        float* csharp2cuda_temp_349 = &((result)[index]);
#line 791 "VectorModule.cs"
                        float csharp2cuda_temp_350 = (a)[index];
#line 791 "VectorModule.cs"
                        float csharp2cuda_temp_351 = (second)->scalar_value;
                        (*(csharp2cuda_temp_349) = __fmul_rn(csharp2cuda_temp_350, csharp2cuda_temp_351));
#line 792 "VectorModule.cs"
#line 792 "VectorModule.cs"
                        float csharp2cuda_temp_352 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_352))))
                        {
#line 792 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 789 "VectorModule.cs"
                    int* csharp2cuda_temp_344 = &(index);
#line 789 "VectorModule.cs"
                    int csharp2cuda_temp_345 = *(csharp2cuda_temp_344);
                    (*(csharp2cuda_temp_344) = csharp2cuda_i32_add(csharp2cuda_temp_345, threads));
                }
            }
#line 794 "VectorModule.cs"
            break;
#line 795 "VectorModule.cs"
        case 40:
#line 796 "VectorModule.cs"
            if (((thread) == (0)))
#line 797 "VectorModule.cs"
            {
#line 798 "VectorModule.cs"
#line 798 "VectorModule.cs"
                int csharp2cuda_temp_353 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_353);
#line 799 "VectorModule.cs"
#line 799 "VectorModule.cs"
                int csharp2cuda_temp_354 = (first)->count;
#line 799 "VectorModule.cs"
                int csharp2cuda_temp_355 = (second)->count;
#line 799 "VectorModule.cs"
                bool csharp2cuda_temp_356;
#line 799 "VectorModule.cs"
                if (!(((csharp2cuda_temp_354) != (csharp2cuda_temp_355))))
                {
#line 799 "VectorModule.cs"
                    int csharp2cuda_temp_357 = (first)->count;
#line 799 "VectorModule.cs"
                    int csharp2cuda_temp_358 = (third)->count;
#line 799 "VectorModule.cs"
                    csharp2cuda_temp_356 = ((csharp2cuda_temp_357) != (csharp2cuda_temp_358));
                }
                else
                {
#line 799 "VectorModule.cs"
                    csharp2cuda_temp_356 = true;
                }
                if (csharp2cuda_temp_356)
                {
#line 799 "VectorModule.cs"
#line 799 "VectorModule.cs"
                    int* csharp2cuda_temp_359 = &((output)->valid);
                    (*(csharp2cuda_temp_359) = 0);
                }
            }
#line 801 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 802 "VectorModule.cs"
            {
#line 802 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 802 "VectorModule.cs"
                    bool csharp2cuda_temp_362 = (output)->valid;
#line 802 "VectorModule.cs"
                    bool csharp2cuda_temp_363;
#line 802 "VectorModule.cs"
                    if (csharp2cuda_temp_362)
                    {
#line 802 "VectorModule.cs"
                        int csharp2cuda_temp_364 = (first)->count;
#line 802 "VectorModule.cs"
                        csharp2cuda_temp_363 = ((index) < (csharp2cuda_temp_364));
                    }
                    else
                    {
#line 802 "VectorModule.cs"
                        csharp2cuda_temp_363 = false;
                    }
                    if (!(csharp2cuda_temp_363))
                        break;
#line 803 "VectorModule.cs"
                    {
#line 805 "VectorModule.cs"
#line 805 "VectorModule.cs"
                        float csharp2cuda_temp_365 = (b)[index];
#line 805 "VectorModule.cs"
                        bool csharp2cuda_temp_366;
#line 805 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_365)))))
                        {
#line 805 "VectorModule.cs"
                            float csharp2cuda_temp_367 = (c)[index];
#line 805 "VectorModule.cs"
                            csharp2cuda_temp_366 = (!(isfinite(csharp2cuda_temp_367)));
                        }
                        else
                        {
#line 805 "VectorModule.cs"
                            csharp2cuda_temp_366 = true;
                        }
                        if (csharp2cuda_temp_366)
                        {
#line 805 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 806 "VectorModule.cs"
#line 806 "VectorModule.cs"
                        float* csharp2cuda_temp_368 = &((result)[index]);
#line 806 "VectorModule.cs"
                        bool csharp2cuda_temp_369 = (boolean_a)[index];
#line 806 "VectorModule.cs"
                        float csharp2cuda_temp_370;
#line 806 "VectorModule.cs"
                        if (csharp2cuda_temp_369)
                        {
#line 806 "VectorModule.cs"
                            csharp2cuda_temp_370 = (b)[index];
                        }
                        else
                        {
#line 806 "VectorModule.cs"
                            csharp2cuda_temp_370 = (c)[index];
                        }
                        (*(csharp2cuda_temp_368) = csharp2cuda_temp_370);
                    }
#line 802 "VectorModule.cs"
                    int* csharp2cuda_temp_360 = &(index);
#line 802 "VectorModule.cs"
                    int csharp2cuda_temp_361 = *(csharp2cuda_temp_360);
                    (*(csharp2cuda_temp_360) = csharp2cuda_i32_add(csharp2cuda_temp_361, threads));
                }
            }
#line 808 "VectorModule.cs"
            break;
#line 809 "VectorModule.cs"
        case 42:
#line 810 "VectorModule.cs"
            if (((thread) == (0)))
#line 811 "VectorModule.cs"
            {
#line 812 "VectorModule.cs"
                int start = 0;
#line 813 "VectorModule.cs"
                int length = 0;
#line 814 "VectorModule.cs"
#line 814 "VectorModule.cs"
                float csharp2cuda_temp_371 = (second)->scalar_value;
#line 814 "VectorModule.cs"
                int* csharp2cuda_temp_372 = &(start);
#line 814 "VectorModule.cs"
                bool csharp2cuda_temp_373 = mathblocks_nonnegative_integer(csharp2cuda_temp_371, csharp2cuda_temp_372);
#line 814 "VectorModule.cs"
                bool csharp2cuda_temp_374;
#line 814 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_373))))
                {
#line 815 "VectorModule.cs"
                    float csharp2cuda_temp_375 = (third)->scalar_value;
#line 815 "VectorModule.cs"
                    int* csharp2cuda_temp_376 = &(length);
#line 815 "VectorModule.cs"
                    bool csharp2cuda_temp_377 = mathblocks_nonnegative_integer(csharp2cuda_temp_375, csharp2cuda_temp_376);
#line 814 "VectorModule.cs"
                    csharp2cuda_temp_374 = (!(csharp2cuda_temp_377));
                }
                else
                {
#line 814 "VectorModule.cs"
                    csharp2cuda_temp_374 = true;
                }
#line 814 "VectorModule.cs"
                bool csharp2cuda_temp_378;
#line 814 "VectorModule.cs"
                if (!(csharp2cuda_temp_374))
                {
#line 816 "VectorModule.cs"
                    int csharp2cuda_temp_379 = (first)->count;
#line 814 "VectorModule.cs"
                    csharp2cuda_temp_378 = ((start) > (csharp2cuda_temp_379));
                }
                else
                {
#line 814 "VectorModule.cs"
                    csharp2cuda_temp_378 = true;
                }
#line 814 "VectorModule.cs"
                bool csharp2cuda_temp_380;
#line 814 "VectorModule.cs"
                if (!(csharp2cuda_temp_378))
                {
#line 816 "VectorModule.cs"
                    int csharp2cuda_temp_381 = (first)->count;
#line 814 "VectorModule.cs"
                    csharp2cuda_temp_380 = ((length) > (csharp2cuda_i32_sub(csharp2cuda_temp_381, start)));
                }
                else
                {
#line 814 "VectorModule.cs"
                    csharp2cuda_temp_380 = true;
                }
                if (csharp2cuda_temp_380)
                {
#line 817 "VectorModule.cs"
#line 817 "VectorModule.cs"
                    int* csharp2cuda_temp_382 = &((output)->valid);
                    (*(csharp2cuda_temp_382) = 0);
                }
                else
                {
#line 819 "VectorModule.cs"
                    mathblocks_set_vector_shape(output, length);
                }
            }
#line 821 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 822 "VectorModule.cs"
            if ((output)->valid)
#line 823 "VectorModule.cs"
            {
#line 824 "VectorModule.cs"
                float csharp2cuda_temp_383 = (second)->scalar_value;
#line 824 "VectorModule.cs"
                int start = csharp2cuda_f64_to_i32(csharp2cuda_temp_383);
#line 825 "VectorModule.cs"
                {
#line 825 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
#line 825 "VectorModule.cs"
                        int csharp2cuda_temp_386 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_386))))
                            break;
#line 826 "VectorModule.cs"
#line 826 "VectorModule.cs"
                        float* csharp2cuda_temp_387 = &((result)[index]);
#line 826 "VectorModule.cs"
                        float csharp2cuda_temp_388 = (a)[csharp2cuda_i32_add(start, index)];
                        (*(csharp2cuda_temp_387) = csharp2cuda_temp_388);
#line 825 "VectorModule.cs"
                        int* csharp2cuda_temp_384 = &(index);
#line 825 "VectorModule.cs"
                        int csharp2cuda_temp_385 = *(csharp2cuda_temp_384);
                        (*(csharp2cuda_temp_384) = csharp2cuda_i32_add(csharp2cuda_temp_385, threads));
                    }
                }
            }
#line 828 "VectorModule.cs"
            break;
#line 829 "VectorModule.cs"
        case 43:
#line 830 "VectorModule.cs"
            if (((thread) == (0)))
#line 831 "VectorModule.cs"
            {
#line 832 "VectorModule.cs"
#line 832 "VectorModule.cs"
                int csharp2cuda_temp_389 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_389);
#line 833 "VectorModule.cs"
                if ((output)->valid)
                {
#line 833 "VectorModule.cs"
                    mathblocks_copy_and_sort(first, output);
                }
            }
#line 835 "VectorModule.cs"
            break;
#line 836 "VectorModule.cs"
        case 46:
#line 837 "VectorModule.cs"
            if (((thread) == (0)))
#line 838 "VectorModule.cs"
            {
#line 839 "VectorModule.cs"
#line 839 "VectorModule.cs"
                int csharp2cuda_temp_390 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_390);
#line 840 "VectorModule.cs"
#line 840 "VectorModule.cs"
                bool csharp2cuda_temp_391 = (output)->valid;
#line 840 "VectorModule.cs"
                bool csharp2cuda_temp_392;
#line 840 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_391))))
                {
#line 840 "VectorModule.cs"
                    int csharp2cuda_temp_393 = (first)->count;
#line 840 "VectorModule.cs"
                    csharp2cuda_temp_392 = ((csharp2cuda_temp_393) <= (0));
                }
                else
                {
#line 840 "VectorModule.cs"
                    csharp2cuda_temp_392 = true;
                }
                if (csharp2cuda_temp_392)
#line 841 "VectorModule.cs"
                {
#line 842 "VectorModule.cs"
#line 842 "VectorModule.cs"
                    int* csharp2cuda_temp_394 = &((output)->valid);
                    (*(csharp2cuda_temp_394) = 0);
#line 843 "VectorModule.cs"
                    break;
                }
#line 845 "VectorModule.cs"
                float mean = 0.0f;
#line 846 "VectorModule.cs"
                float deviation = 0.0f;
#line 847 "VectorModule.cs"
#line 847 "VectorModule.cs"
                int csharp2cuda_temp_395 = (first)->count;
#line 847 "VectorModule.cs"
                float* csharp2cuda_temp_396 = &(mean);
#line 847 "VectorModule.cs"
                float* csharp2cuda_temp_397 = &(deviation);
                mathblocks_vector_standardize_moments(a, csharp2cuda_temp_395, csharp2cuda_temp_396, csharp2cuda_temp_397);
#line 848 "VectorModule.cs"
                {
#line 848 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 848 "VectorModule.cs"
                        int csharp2cuda_temp_399 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_399))))
                            break;
#line 849 "VectorModule.cs"
                        {
#line 850 "VectorModule.cs"
#line 850 "VectorModule.cs"
                            float* csharp2cuda_temp_400 = &((result)[index]);
#line 850 "VectorModule.cs"
                            float csharp2cuda_temp_401 = (a)[index];
#line 850 "VectorModule.cs"
                            float csharp2cuda_temp_402 = __fdiv_rn(__fsub_rn(csharp2cuda_temp_401, mean), deviation);
                            (*(csharp2cuda_temp_400) = csharp2cuda_temp_402);
#line 851 "VectorModule.cs"
#line 851 "VectorModule.cs"
                            float csharp2cuda_temp_403 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_403))))
                            {
#line 851 "VectorModule.cs"
#line 851 "VectorModule.cs"
                                int* csharp2cuda_temp_404 = &((output)->valid);
                                (*(csharp2cuda_temp_404) = 0);
                            }
                        }
#line 848 "VectorModule.cs"
                        int* csharp2cuda_temp_398 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_398));
                    }
                }
            }
#line 854 "VectorModule.cs"
            break;
#line 855 "VectorModule.cs"
        case 49:
#line 856 "VectorModule.cs"
            if (((thread) == (0)))
#line 857 "VectorModule.cs"
            {
#line 858 "VectorModule.cs"
                int count = 0;
#line 859 "VectorModule.cs"
                {
#line 859 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 859 "VectorModule.cs"
                        int csharp2cuda_temp_406 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_406))))
                            break;
#line 860 "VectorModule.cs"
                        {
#line 861 "VectorModule.cs"
                            bool found = false;
#line 862 "VectorModule.cs"
                            {
#line 862 "VectorModule.cs"
                                int prior = 0;
                                while (true)
                                {
                                    if (!(((prior) < (count))))
                                        break;
#line 863 "VectorModule.cs"
#line 863 "VectorModule.cs"
                                    float csharp2cuda_temp_408 = (result)[prior];
#line 863 "VectorModule.cs"
                                    float csharp2cuda_temp_409 = (a)[index];
                                    if (((csharp2cuda_temp_408) == (csharp2cuda_temp_409)))
#line 863 "VectorModule.cs"
                                    {
#line 863 "VectorModule.cs"
#line 863 "VectorModule.cs"
                                        bool* csharp2cuda_temp_410 = &(found);
                                        (*(csharp2cuda_temp_410) = true);
#line 863 "VectorModule.cs"
                                        break;
                                    }
#line 862 "VectorModule.cs"
                                    int* csharp2cuda_temp_407 = &(prior);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_407));
                                }
                            }
#line 864 "VectorModule.cs"
                            if ((!(found)))
                            {
#line 864 "VectorModule.cs"
#line 864 "VectorModule.cs"
                                int* csharp2cuda_temp_411 = &(count);
#line 864 "VectorModule.cs"
                                int csharp2cuda_temp_412 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_411));
#line 864 "VectorModule.cs"
                                float* csharp2cuda_temp_413 = &((result)[csharp2cuda_temp_412]);
#line 864 "VectorModule.cs"
                                float csharp2cuda_temp_414 = (a)[index];
                                (*(csharp2cuda_temp_413) = csharp2cuda_temp_414);
                            }
                        }
#line 859 "VectorModule.cs"
                        int* csharp2cuda_temp_405 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_405));
                    }
                }
#line 866 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 868 "VectorModule.cs"
            break;
#line 869 "VectorModule.cs"
        case 50:
        case 52:
        case 55:
#line 872 "VectorModule.cs"
            {
#line 873 "VectorModule.cs"
                if (((thread) == (0)))
#line 874 "VectorModule.cs"
                {
#line 875 "VectorModule.cs"
#line 875 "VectorModule.cs"
                    int* csharp2cuda_temp_415 = &((output)->boolean_value);
#line 875 "VectorModule.cs"
                    int csharp2cuda_temp_416;
#line 875 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 875 "VectorModule.cs"
                        csharp2cuda_temp_416 = 1;
                    }
                    else
                    {
#line 875 "VectorModule.cs"
                        csharp2cuda_temp_416 = 0;
                    }
                    (*(csharp2cuda_temp_415) = csharp2cuda_temp_416);
#line 876 "VectorModule.cs"
#line 876 "VectorModule.cs"
                    float* csharp2cuda_temp_417 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_417) = 0.0f);
                }
#line 878 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 879 "VectorModule.cs"
                int local_count = 0;
#line 880 "VectorModule.cs"
                bool local_all = true;
#line 881 "VectorModule.cs"
                bool local_any = false;
#line 882 "VectorModule.cs"
                {
#line 882 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
#line 882 "VectorModule.cs"
                        int csharp2cuda_temp_420 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_420))))
                            break;
#line 883 "VectorModule.cs"
                        {
#line 884 "VectorModule.cs"
                            int csharp2cuda_temp_421 = (boolean_a)[index];
#line 884 "VectorModule.cs"
                            bool value = ((csharp2cuda_temp_421) != (0));
#line 885 "VectorModule.cs"
                            if (value)
                            {
#line 885 "VectorModule.cs"
#line 885 "VectorModule.cs"
                                int* csharp2cuda_temp_422 = &(local_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_422));
                            }
#line 886 "VectorModule.cs"
#line 886 "VectorModule.cs"
                            bool* csharp2cuda_temp_423 = &(local_all);
#line 886 "VectorModule.cs"
                            bool csharp2cuda_temp_424;
#line 886 "VectorModule.cs"
                            if (local_all)
                            {
#line 886 "VectorModule.cs"
                                csharp2cuda_temp_424 = value;
                            }
                            else
                            {
#line 886 "VectorModule.cs"
                                csharp2cuda_temp_424 = false;
                            }
                            (*(csharp2cuda_temp_423) = csharp2cuda_temp_424);
#line 887 "VectorModule.cs"
#line 887 "VectorModule.cs"
                            bool* csharp2cuda_temp_425 = &(local_any);
#line 887 "VectorModule.cs"
                            bool csharp2cuda_temp_426;
#line 887 "VectorModule.cs"
                            if (!(local_any))
                            {
#line 887 "VectorModule.cs"
                                csharp2cuda_temp_426 = value;
                            }
                            else
                            {
#line 887 "VectorModule.cs"
                                csharp2cuda_temp_426 = true;
                            }
                            (*(csharp2cuda_temp_425) = csharp2cuda_temp_426);
                        }
#line 882 "VectorModule.cs"
                        int* csharp2cuda_temp_418 = &(index);
#line 882 "VectorModule.cs"
                        int csharp2cuda_temp_419 = *(csharp2cuda_temp_418);
                        (*(csharp2cuda_temp_418) = csharp2cuda_i32_add(csharp2cuda_temp_419, threads));
                    }
                }
#line 889 "VectorModule.cs"
#line 889 "VectorModule.cs"
                bool csharp2cuda_temp_427;
#line 889 "VectorModule.cs"
                if (((opcode) == (55)))
                {
#line 889 "VectorModule.cs"
                    csharp2cuda_temp_427 = ((local_count) != (0));
                }
                else
                {
#line 889 "VectorModule.cs"
                    csharp2cuda_temp_427 = false;
                }
                if (csharp2cuda_temp_427)
                {
#line 890 "VectorModule.cs"
                    atomicAdd(&((output)->boolean_value), local_count);
                }
                else
                {
#line 891 "VectorModule.cs"
#line 891 "VectorModule.cs"
                    bool csharp2cuda_temp_428;
#line 891 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 891 "VectorModule.cs"
                        csharp2cuda_temp_428 = (!(local_all));
                    }
                    else
                    {
#line 891 "VectorModule.cs"
                        csharp2cuda_temp_428 = false;
                    }
                    if (csharp2cuda_temp_428)
                    {
#line 892 "VectorModule.cs"
                        atomicExch(&((output)->boolean_value), 0);
                    }
                    else
                    {
#line 893 "VectorModule.cs"
#line 893 "VectorModule.cs"
                        bool csharp2cuda_temp_429;
#line 893 "VectorModule.cs"
                        if (((opcode) == (52)))
                        {
#line 893 "VectorModule.cs"
                            csharp2cuda_temp_429 = local_any;
                        }
                        else
                        {
#line 893 "VectorModule.cs"
                            csharp2cuda_temp_429 = false;
                        }
                        if (csharp2cuda_temp_429)
                        {
#line 894 "VectorModule.cs"
                            atomicExch(&((output)->boolean_value), 1);
                        }
                    }
                }
#line 895 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 896 "VectorModule.cs"
#line 896 "VectorModule.cs"
                bool csharp2cuda_temp_430;
#line 896 "VectorModule.cs"
                if (!(((phase) == (0))))
                {
#line 896 "VectorModule.cs"
                    csharp2cuda_temp_430 = ((phase) == (3));
                }
                else
                {
#line 896 "VectorModule.cs"
                    csharp2cuda_temp_430 = true;
                }
#line 896 "VectorModule.cs"
                bool csharp2cuda_temp_431;
#line 896 "VectorModule.cs"
                if (csharp2cuda_temp_430)
                {
#line 896 "VectorModule.cs"
                    csharp2cuda_temp_431 = ((threadIdx.x) == (0));
                }
                else
                {
#line 896 "VectorModule.cs"
                    csharp2cuda_temp_431 = false;
                }
#line 896 "VectorModule.cs"
                bool csharp2cuda_temp_432;
#line 896 "VectorModule.cs"
                if (csharp2cuda_temp_431)
                {
#line 896 "VectorModule.cs"
                    csharp2cuda_temp_432 = ((opcode) == (55));
                }
                else
                {
#line 896 "VectorModule.cs"
                    csharp2cuda_temp_432 = false;
                }
                if (csharp2cuda_temp_432)
#line 897 "VectorModule.cs"
                {
#line 898 "VectorModule.cs"
#line 898 "VectorModule.cs"
                    float* csharp2cuda_temp_433 = &((output)->scalar_value);
#line 898 "VectorModule.cs"
                    int csharp2cuda_temp_434 = (output)->boolean_value;
                    (*(csharp2cuda_temp_433) = ((float)(csharp2cuda_temp_434)));
#line 899 "VectorModule.cs"
#line 899 "VectorModule.cs"
                    int* csharp2cuda_temp_435 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_435) = 0);
                }
#line 901 "VectorModule.cs"
                break;
            }
#line 903 "VectorModule.cs"
        case 51:
        case 54:
        case 57:
#line 906 "VectorModule.cs"
            if (((thread) == (0)))
#line 907 "VectorModule.cs"
            {
#line 908 "VectorModule.cs"
#line 908 "VectorModule.cs"
                int csharp2cuda_temp_436 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_436);
#line 909 "VectorModule.cs"
#line 909 "VectorModule.cs"
                int csharp2cuda_temp_437 = (first)->count;
#line 909 "VectorModule.cs"
                int csharp2cuda_temp_438 = (second)->count;
                if (((csharp2cuda_temp_437) != (csharp2cuda_temp_438)))
                {
#line 909 "VectorModule.cs"
#line 909 "VectorModule.cs"
                    int* csharp2cuda_temp_439 = &((output)->valid);
                    (*(csharp2cuda_temp_439) = 0);
                }
            }
#line 911 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 912 "VectorModule.cs"
            {
#line 912 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 912 "VectorModule.cs"
                    bool csharp2cuda_temp_442 = (output)->valid;
#line 912 "VectorModule.cs"
                    bool csharp2cuda_temp_443;
#line 912 "VectorModule.cs"
                    if (csharp2cuda_temp_442)
                    {
#line 912 "VectorModule.cs"
                        int csharp2cuda_temp_444 = (first)->count;
#line 912 "VectorModule.cs"
                        csharp2cuda_temp_443 = ((index) < (csharp2cuda_temp_444));
                    }
                    else
                    {
#line 912 "VectorModule.cs"
                        csharp2cuda_temp_443 = false;
                    }
                    if (!(csharp2cuda_temp_443))
                        break;
#line 913 "VectorModule.cs"
#line 913 "VectorModule.cs"
                    int* csharp2cuda_temp_445 = &((boolean_result)[index]);
#line 913 "VectorModule.cs"
                    bool csharp2cuda_temp_446;
#line 913 "VectorModule.cs"
                    if (((opcode) == (51)))
                    {
#line 913 "VectorModule.cs"
                        bool csharp2cuda_temp_447 = (boolean_a)[index];
#line 913 "VectorModule.cs"
                        bool csharp2cuda_temp_448;
#line 913 "VectorModule.cs"
                        if (csharp2cuda_temp_447)
                        {
#line 913 "VectorModule.cs"
                            csharp2cuda_temp_448 = (boolean_b)[index];
                        }
                        else
                        {
#line 913 "VectorModule.cs"
                            csharp2cuda_temp_448 = false;
                        }
#line 913 "VectorModule.cs"
                        csharp2cuda_temp_446 = csharp2cuda_temp_448;
                    }
                    else
                    {
#line 914 "VectorModule.cs"
                        bool csharp2cuda_temp_449;
#line 914 "VectorModule.cs"
                        if (((opcode) == (54)))
                        {
#line 914 "VectorModule.cs"
                            bool csharp2cuda_temp_450 = (boolean_a)[index];
#line 914 "VectorModule.cs"
                            bool csharp2cuda_temp_451;
#line 914 "VectorModule.cs"
                            if (!(csharp2cuda_temp_450))
                            {
#line 914 "VectorModule.cs"
                                csharp2cuda_temp_451 = (boolean_b)[index];
                            }
                            else
                            {
#line 914 "VectorModule.cs"
                                csharp2cuda_temp_451 = true;
                            }
#line 914 "VectorModule.cs"
                            csharp2cuda_temp_449 = csharp2cuda_temp_451;
                        }
                        else
                        {
#line 915 "VectorModule.cs"
                            int csharp2cuda_temp_452 = (boolean_a)[index];
#line 915 "VectorModule.cs"
                            int csharp2cuda_temp_453 = (boolean_b)[index];
#line 914 "VectorModule.cs"
                            csharp2cuda_temp_449 = ((csharp2cuda_temp_452) != (csharp2cuda_temp_453));
                        }
#line 913 "VectorModule.cs"
                        csharp2cuda_temp_446 = csharp2cuda_temp_449;
                    }
                    (*(csharp2cuda_temp_445) = csharp2cuda_temp_446);
#line 912 "VectorModule.cs"
                    int* csharp2cuda_temp_440 = &(index);
#line 912 "VectorModule.cs"
                    int csharp2cuda_temp_441 = *(csharp2cuda_temp_440);
                    (*(csharp2cuda_temp_440) = csharp2cuda_i32_add(csharp2cuda_temp_441, threads));
                }
            }
#line 916 "VectorModule.cs"
            break;
#line 917 "VectorModule.cs"
        case 53:
#line 918 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 918 "VectorModule.cs"
#line 918 "VectorModule.cs"
                int csharp2cuda_temp_454 = (first)->count;
                mathblocks_set_vector_shape(output, csharp2cuda_temp_454);
            }
#line 919 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 920 "VectorModule.cs"
            {
#line 920 "VectorModule.cs"
                int index = row;
                while (true)
                {
#line 920 "VectorModule.cs"
                    bool csharp2cuda_temp_457 = (output)->valid;
#line 920 "VectorModule.cs"
                    bool csharp2cuda_temp_458;
#line 920 "VectorModule.cs"
                    if (csharp2cuda_temp_457)
                    {
#line 920 "VectorModule.cs"
                        int csharp2cuda_temp_459 = (first)->count;
#line 920 "VectorModule.cs"
                        csharp2cuda_temp_458 = ((index) < (csharp2cuda_temp_459));
                    }
                    else
                    {
#line 920 "VectorModule.cs"
                        csharp2cuda_temp_458 = false;
                    }
                    if (!(csharp2cuda_temp_458))
                        break;
#line 921 "VectorModule.cs"
#line 921 "VectorModule.cs"
                    int* csharp2cuda_temp_460 = &((boolean_result)[index]);
#line 921 "VectorModule.cs"
                    bool csharp2cuda_temp_461 = (boolean_a)[index];
                    (*(csharp2cuda_temp_460) = (!(csharp2cuda_temp_461)));
#line 920 "VectorModule.cs"
                    int* csharp2cuda_temp_455 = &(index);
#line 920 "VectorModule.cs"
                    int csharp2cuda_temp_456 = *(csharp2cuda_temp_455);
                    (*(csharp2cuda_temp_455) = csharp2cuda_i32_add(csharp2cuda_temp_456, threads));
                }
            }
#line 922 "VectorModule.cs"
            break;
#line 923 "VectorModule.cs"
        case 56:
#line 924 "VectorModule.cs"
            if (((thread) == (0)))
#line 925 "VectorModule.cs"
            {
#line 926 "VectorModule.cs"
                int count = 0;
#line 927 "VectorModule.cs"
                {
#line 927 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 927 "VectorModule.cs"
                        int csharp2cuda_temp_463 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_463))))
                            break;
#line 928 "VectorModule.cs"
                        if ((boolean_a)[index])
                        {
#line 928 "VectorModule.cs"
#line 928 "VectorModule.cs"
                            int* csharp2cuda_temp_464 = &(count);
#line 928 "VectorModule.cs"
                            int csharp2cuda_temp_465 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_464));
#line 928 "VectorModule.cs"
                            float* csharp2cuda_temp_466 = &((result)[csharp2cuda_temp_465]);
                            (*(csharp2cuda_temp_466) = ((float)(index)));
                        }
#line 927 "VectorModule.cs"
                        int* csharp2cuda_temp_462 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_462));
                    }
                }
#line 929 "VectorModule.cs"
                mathblocks_set_vector_shape(output, count);
            }
#line 931 "VectorModule.cs"
            break;
#line 932 "VectorModule.cs"
        default:
#line 933 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 933 "VectorModule.cs"
#line 933 "VectorModule.cs"
                int* csharp2cuda_temp_467 = &((output)->valid);
                (*(csharp2cuda_temp_467) = 0);
            }
#line 934 "VectorModule.cs"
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