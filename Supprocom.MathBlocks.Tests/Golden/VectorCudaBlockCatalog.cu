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

#line 215 "VectorModule.cs"
__device__ float mathblocks_compensated_absolute_sum(const float* values, int count);

#line 97 "VectorModule.cs"
__device__ float mathblocks_compensated_product_sum(
    const float* first,
    const float* second,
    int count);

#line 80 "VectorModule.cs"
__device__ float mathblocks_compensated_sum(const float* values, int count);

#line 529 "VectorModule.cs"
__device__ void mathblocks_copy_and_sort(
    const MathBlockSlot* input,
    MathBlockSlot* output);

#line 132 "VectorModule.cs"
__device__ float mathblocks_divide_scales(float value, float first, float second);

#line 145 "VectorModule.cs"
__device__ float mathblocks_even_scale(float largest, int high_exponent);

#line 201 "VectorModule.cs"
__device__ float mathblocks_l2_norm(const float* values, int count);

#line 57 "VectorModule.cs"
__device__ float mathblocks_maximum(float first, float second);

#line 43 "VectorModule.cs"
__device__ float mathblocks_minimum(float first, float second);

#line 71 "VectorModule.cs"
__device__ bool mathblocks_nonnegative_integer(float value, int* result);

#line 562 "VectorModule.cs"
__device__ float mathblocks_quantile(
    const MathBlockSlot* input,
    MathBlockSlot* output,
    float probability);

#line 543 "VectorModule.cs"
__device__ float mathblocks_quantile_values(
    const float* values,
    int count,
    float* sorted,
    float probability);

#line 138 "VectorModule.cs"
__device__ float mathblocks_rescale(float value, float up, float down);

#line 234 "VectorModule.cs"
__device__ bool mathblocks_result_fits(MathBlockSlot* output, long long count);

#line 208 "VectorModule.cs"
__device__ float mathblocks_root_mean_square(const float* values, int count);

#line 165 "VectorModule.cs"
__device__ float mathblocks_scaled_square_sum(const float* values, int count, float scale);

#line 184 "VectorModule.cs"
__device__ float mathblocks_scaled_sum(const float* values, int count, float scale);

#line 242 "VectorModule.cs"
__device__ bool mathblocks_set_vector_shape(MathBlockSlot* output, int count, int thread);

#line 471 "VectorModule.cs"
__device__ void mathblocks_sort_copy_values(
    const float* source,
    int count,
    float* sorted);

#line 120 "VectorModule.cs"
__device__ float mathblocks_square_scale(float largest, int high_exponent);

#line 152 "VectorModule.cs"
__device__ float mathblocks_square_values_scale(const float* values, int count, int high_exponent);

#line 492 "VectorModule.cs"
__device__ void mathblocks_stable_index_order(const float* keys, int count, int* order, int* buffer);

#line 312 "VectorModule.cs"
__device__ int* mathblocks_stable_index_sort(
    const float* values,
    int count,
    int* index_source,
    int* index_target,
    int stride,
    bool descending);

#line 261 "VectorModule.cs"
__device__ float* mathblocks_stable_merge_sort(float* values, float* buffer, int count, bool descending);

#line 389 "VectorModule.cs"
__device__ int* mathblocks_stable_pair_index_sort(
    const float* left_values,
    const float* right_values,
    int count,
    int* index_source,
    int* index_target,
    int stride);

#line 294 "VectorModule.cs"
__device__ void mathblocks_stable_sort_into(
    const float* values,
    int count,
    float* result,
    float* buffer,
    bool descending);

#line 604 "VectorModule.cs"
__device__ bool mathblocks_vector_arg_extreme_value(
    const float* values,
    int count,
    bool maximum,
    float* value);

#line 1335 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 581 "VectorModule.cs"
__device__ bool mathblocks_vector_geometric_mean_value(
    const float* values,
    int count,
    float* logarithms,
    float* value);

#line 689 "VectorModule.cs"
__device__ void mathblocks_vector_phase(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int phase,
    int row_start,
    int row_stride);

#line 625 "VectorModule.cs"
__device__ float mathblocks_vector_rank_at(
    const float* values,
    int count,
    int position);

#line 641 "VectorModule.cs"
__device__ void mathblocks_vector_standardize_moments(
    const float* values,
    int count,
    float* mean,
    float* deviation,
    float* scale);

#line 668 "VectorModule.cs"
__device__ void mathblocks_vector_sync(int phase);

#line 215 "VectorModule.cs"
__device__ float mathblocks_compensated_absolute_sum(const float* values, int count)
#line 217 "VectorModule.cs"
{
#line 218 "VectorModule.cs"
    float sum = 0.0f;
#line 219 "VectorModule.cs"
    float correction = 0.0f;
#line 220 "VectorModule.cs"
    {
#line 220 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 221 "VectorModule.cs"
            {
#line 222 "VectorModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 222 "VectorModule.cs"
                float value = fabsf(csharp2cuda_temp_1);
#line 223 "VectorModule.cs"
                float next = __fadd_rn(sum, value);
#line 224 "VectorModule.cs"
#line 224 "VectorModule.cs"
                float* csharp2cuda_temp_2 = &(correction);
#line 224 "VectorModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 224 "VectorModule.cs"
                float csharp2cuda_temp_4;
#line 224 "VectorModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
                {
#line 224 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(sum, next), value);
                }
                else
                {
#line 224 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 227 "VectorModule.cs"
#line 227 "VectorModule.cs"
                float* csharp2cuda_temp_5 = &(sum);
                (*(csharp2cuda_temp_5) = next);
            }
#line 220 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 229 "VectorModule.cs"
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

#line 529 "VectorModule.cs"
__device__ void mathblocks_copy_and_sort(
    const MathBlockSlot* input,
    MathBlockSlot* output)
#line 533 "VectorModule.cs"
{
#line 534 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_0 = (output)->scratch_pointer;
#line 534 "VectorModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_0));
#line 535 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_1 = (input)->data_pointer;
#line 535 "VectorModule.cs"
    const float* source = ((float*)(csharp2cuda_temp_1));
#line 536 "VectorModule.cs"
#line 536 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_2 = (output)->data_pointer;
    if (((csharp2cuda_temp_2) != (((unsigned long long)(0)))))
    {
#line 537 "VectorModule.cs"
#line 537 "VectorModule.cs"
        int csharp2cuda_temp_3 = (input)->count;
#line 537 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_4 = (output)->data_pointer;
        mathblocks_stable_sort_into(source, csharp2cuda_temp_3, ((float*)(csharp2cuda_temp_4)), scratch, false);
    }
    else
    {
#line 539 "VectorModule.cs"
#line 539 "VectorModule.cs"
        int csharp2cuda_temp_5 = (input)->count;
#line 539 "VectorModule.cs"
        int csharp2cuda_temp_6 = (input)->count;
        mathblocks_stable_sort_into(source, csharp2cuda_temp_5, scratch, csharp2cuda_pointer_add(scratch, csharp2cuda_temp_6), false);
    }
}

#line 132 "VectorModule.cs"
__device__ float mathblocks_divide_scales(float value, float first, float second)
#line 134 "VectorModule.cs"
{
#line 135 "VectorModule.cs"
#line 135 "VectorModule.cs"
    float csharp2cuda_temp_0;
#line 135 "VectorModule.cs"
    if (((((first) > (1.0f))) == (((second) > (1.0f)))))
    {
#line 135 "VectorModule.cs"
        float csharp2cuda_temp_1 = __fdiv_rn(value, first);
#line 135 "VectorModule.cs"
        csharp2cuda_temp_0 = __fdiv_rn(csharp2cuda_temp_1, second);
    }
    else
    {
#line 135 "VectorModule.cs"
        csharp2cuda_temp_0 = __fdiv_rn(value, __fmul_rn(first, second));
    }
    return csharp2cuda_temp_0;
}

#line 145 "VectorModule.cs"
__device__ float mathblocks_even_scale(float largest, int high_exponent)
#line 147 "VectorModule.cs"
{
#line 148 "VectorModule.cs"
    float scale = mathblocks_square_scale(largest, high_exponent);
#line 149 "VectorModule.cs"
#line 149 "VectorModule.cs"
    float csharp2cuda_temp_0;
#line 149 "VectorModule.cs"
    if (((csharp2cuda_i32_and(csharp2cuda_i32_shr(__float_as_int(scale), 23), 1)) == (0)))
    {
#line 149 "VectorModule.cs"
        csharp2cuda_temp_0 = __fmul_rn(scale, 0.5f);
    }
    else
    {
#line 149 "VectorModule.cs"
        csharp2cuda_temp_0 = scale;
    }
    return csharp2cuda_temp_0;
}

#line 201 "VectorModule.cs"
__device__ float mathblocks_l2_norm(const float* values, int count)
#line 203 "VectorModule.cs"
{
#line 204 "VectorModule.cs"
    float scale = mathblocks_square_values_scale(values, count, 16);
#line 205 "VectorModule.cs"
#line 205 "VectorModule.cs"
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

#line 562 "VectorModule.cs"
__device__ float mathblocks_quantile(
    const MathBlockSlot* input,
    MathBlockSlot* output,
    float probability)
#line 567 "VectorModule.cs"
{
#line 568 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_0 = (output)->scratch_pointer;
#line 568 "VectorModule.cs"
    float* sorted = ((float*)(csharp2cuda_temp_0));
#line 569 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_1 = (input)->data_pointer;
#line 569 "VectorModule.cs"
    const float* source = ((float*)(csharp2cuda_temp_1));
#line 570 "VectorModule.cs"
    int count = (input)->count;
#line 571 "VectorModule.cs"
    mathblocks_stable_sort_into(source, count, sorted, csharp2cuda_pointer_add(sorted, count), false);
#line 572 "VectorModule.cs"
    if (((count) == (1)))
    {
#line 573 "VectorModule.cs"
        return (sorted)[0];
    }
#line 574 "VectorModule.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(count, 1))));
#line 575 "VectorModule.cs"
    int lower = csharp2cuda_f64_to_i32(floorf(position));
#line 576 "VectorModule.cs"
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
#line 577 "VectorModule.cs"
    float weight = __fsub_rn(position, ((float)(lower)));
#line 578 "VectorModule.cs"
#line 578 "VectorModule.cs"
    float csharp2cuda_temp_2 = (sorted)[lower];
#line 578 "VectorModule.cs"
    float csharp2cuda_temp_3 = (sorted)[upper];
    return __fadd_rn(__fmul_rn(csharp2cuda_temp_2, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_3, weight));
}

#line 543 "VectorModule.cs"
__device__ float mathblocks_quantile_values(
    const float* values,
    int count,
    float* sorted,
    float probability)
#line 549 "VectorModule.cs"
{
#line 550 "VectorModule.cs"
    mathblocks_sort_copy_values(values, count, sorted);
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
    float csharp2cuda_temp_0 = (sorted)[lower];
#line 557 "VectorModule.cs"
    float csharp2cuda_temp_1 = (sorted)[upper];
    return __fadd_rn(__fmul_rn(csharp2cuda_temp_0, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_1, weight));
}

#line 138 "VectorModule.cs"
__device__ float mathblocks_rescale(float value, float up, float down)
#line 140 "VectorModule.cs"
{
#line 141 "VectorModule.cs"
#line 141 "VectorModule.cs"
    float csharp2cuda_temp_0;
#line 141 "VectorModule.cs"
    if (((((up) > (1.0f))) == (((down) > (1.0f)))))
    {
#line 141 "VectorModule.cs"
        float csharp2cuda_temp_1 = __fdiv_rn(up, down);
#line 141 "VectorModule.cs"
        csharp2cuda_temp_0 = __fmul_rn(value, csharp2cuda_temp_1);
    }
    else
    {
#line 141 "VectorModule.cs"
        csharp2cuda_temp_0 = __fdiv_rn(__fmul_rn(value, up), down);
    }
    return csharp2cuda_temp_0;
}

#line 234 "VectorModule.cs"
__device__ bool mathblocks_result_fits(MathBlockSlot* output, long long count)
#line 236 "VectorModule.cs"
{
#line 237 "VectorModule.cs"
#line 237 "VectorModule.cs"
    bool csharp2cuda_temp_0;
#line 237 "VectorModule.cs"
    if (((count) >= (((long long)(0)))))
    {
#line 237 "VectorModule.cs"
        int csharp2cuda_temp_1 = (output)->capacity;
#line 237 "VectorModule.cs"
        csharp2cuda_temp_0 = ((count) <= (((long long)(csharp2cuda_temp_1))));
    }
    else
    {
#line 237 "VectorModule.cs"
        csharp2cuda_temp_0 = false;
    }
    return csharp2cuda_temp_0;
}

#line 208 "VectorModule.cs"
__device__ float mathblocks_root_mean_square(const float* values, int count)
#line 210 "VectorModule.cs"
{
#line 211 "VectorModule.cs"
    float scale = mathblocks_square_values_scale(values, count, 16);
#line 212 "VectorModule.cs"
#line 212 "VectorModule.cs"
    float csharp2cuda_temp_0 = mathblocks_scaled_square_sum(values, count, scale);
#line 212 "VectorModule.cs"
    float csharp2cuda_temp_1 = __fdiv_rn(csharp2cuda_temp_0, ((float)(count)));
    return __fdiv_rn(mathblocks_square_root(csharp2cuda_temp_1), scale);
}

#line 165 "VectorModule.cs"
__device__ float mathblocks_scaled_square_sum(const float* values, int count, float scale)
#line 167 "VectorModule.cs"
{
#line 168 "VectorModule.cs"
    float sum = 0.0f;
#line 169 "VectorModule.cs"
    float correction = 0.0f;
#line 170 "VectorModule.cs"
    {
#line 170 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 171 "VectorModule.cs"
            {
#line 172 "VectorModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 172 "VectorModule.cs"
                float scaled = __fmul_rn(csharp2cuda_temp_1, scale);
#line 173 "VectorModule.cs"
                float value = __fmul_rn(scaled, scaled);
#line 174 "VectorModule.cs"
                float next = __fadd_rn(sum, value);
#line 175 "VectorModule.cs"
#line 175 "VectorModule.cs"
                float* csharp2cuda_temp_2 = &(correction);
#line 175 "VectorModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 175 "VectorModule.cs"
                float csharp2cuda_temp_4;
#line 175 "VectorModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
                {
#line 175 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(sum, next), value);
                }
                else
                {
#line 175 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 178 "VectorModule.cs"
#line 178 "VectorModule.cs"
                float* csharp2cuda_temp_5 = &(sum);
                (*(csharp2cuda_temp_5) = next);
            }
#line 170 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 180 "VectorModule.cs"
    return __fadd_rn(sum, correction);
}

#line 184 "VectorModule.cs"
__device__ float mathblocks_scaled_sum(const float* values, int count, float scale)
#line 186 "VectorModule.cs"
{
#line 187 "VectorModule.cs"
    float sum = 0.0f;
#line 188 "VectorModule.cs"
    float correction = 0.0f;
#line 189 "VectorModule.cs"
    {
#line 189 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 190 "VectorModule.cs"
            {
#line 191 "VectorModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 191 "VectorModule.cs"
                float value = __fmul_rn(csharp2cuda_temp_1, scale);
#line 192 "VectorModule.cs"
                float next = __fadd_rn(sum, value);
#line 193 "VectorModule.cs"
#line 193 "VectorModule.cs"
                float* csharp2cuda_temp_2 = &(correction);
#line 193 "VectorModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 193 "VectorModule.cs"
                float csharp2cuda_temp_4;
#line 193 "VectorModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
                {
#line 193 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(sum, next), value);
                }
                else
                {
#line 193 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 196 "VectorModule.cs"
#line 196 "VectorModule.cs"
                float* csharp2cuda_temp_5 = &(sum);
                (*(csharp2cuda_temp_5) = next);
            }
#line 189 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 198 "VectorModule.cs"
    return __fadd_rn(sum, correction);
}

#line 242 "VectorModule.cs"
__device__ bool mathblocks_set_vector_shape(MathBlockSlot* output, int count, int thread)
#line 244 "VectorModule.cs"
{
#line 245 "VectorModule.cs"
    bool fits = mathblocks_result_fits(output, ((long long)(count)));
#line 246 "VectorModule.cs"
    if (((thread) == (0)))
#line 247 "VectorModule.cs"
    {
#line 248 "VectorModule.cs"
#line 248 "VectorModule.cs"
        int* csharp2cuda_temp_0 = &((output)->rows);
        (*(csharp2cuda_temp_0) = count);
#line 249 "VectorModule.cs"
#line 249 "VectorModule.cs"
        int* csharp2cuda_temp_1 = &((output)->count);
        (*(csharp2cuda_temp_1) = count);
#line 250 "VectorModule.cs"
        if ((!(fits)))
        {
#line 251 "VectorModule.cs"
#line 251 "VectorModule.cs"
            int* csharp2cuda_temp_2 = &((output)->valid);
            (*(csharp2cuda_temp_2) = 0);
        }
    }
#line 253 "VectorModule.cs"
    return fits;
}

#line 471 "VectorModule.cs"
__device__ void mathblocks_sort_copy_values(
    const float* source,
    int count,
    float* sorted)
#line 476 "VectorModule.cs"
{
#line 477 "VectorModule.cs"
    {
#line 477 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 478 "VectorModule.cs"
            {
#line 479 "VectorModule.cs"
                float value = (source)[index];
#line 480 "VectorModule.cs"
                int position = index;
#line 481 "VectorModule.cs"
                while (true)
                {
#line 481 "VectorModule.cs"
                    bool csharp2cuda_temp_1;
#line 481 "VectorModule.cs"
                    if (((position) > (0)))
                    {
#line 481 "VectorModule.cs"
                        float csharp2cuda_temp_2 = (sorted)[csharp2cuda_i32_sub(position, 1)];
#line 481 "VectorModule.cs"
                        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) > (value));
                    }
                    else
                    {
#line 481 "VectorModule.cs"
                        csharp2cuda_temp_1 = false;
                    }
                    if (!(csharp2cuda_temp_1))
                        break;
#line 482 "VectorModule.cs"
                    {
#line 483 "VectorModule.cs"
#line 483 "VectorModule.cs"
                        float* csharp2cuda_temp_3 = &((sorted)[position]);
#line 483 "VectorModule.cs"
                        float csharp2cuda_temp_4 = (sorted)[csharp2cuda_i32_sub(position, 1)];
                        (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 484 "VectorModule.cs"
#line 484 "VectorModule.cs"
                        int* csharp2cuda_temp_5 = &(position);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
                    }
                }
#line 486 "VectorModule.cs"
#line 486 "VectorModule.cs"
                float* csharp2cuda_temp_6 = &((sorted)[position]);
                (*(csharp2cuda_temp_6) = value);
            }
#line 477 "VectorModule.cs"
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

#line 152 "VectorModule.cs"
__device__ float mathblocks_square_values_scale(const float* values, int count, int high_exponent)
#line 154 "VectorModule.cs"
{
#line 155 "VectorModule.cs"
    float largest = 0.0f;
#line 156 "VectorModule.cs"
    {
#line 156 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 157 "VectorModule.cs"
            {
#line 158 "VectorModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 158 "VectorModule.cs"
                float magnitude = fabsf(csharp2cuda_temp_1);
#line 159 "VectorModule.cs"
#line 159 "VectorModule.cs"
                float* csharp2cuda_temp_2 = &(largest);
#line 159 "VectorModule.cs"
                float csharp2cuda_temp_3;
#line 159 "VectorModule.cs"
                if (((magnitude) > (largest)))
                {
#line 159 "VectorModule.cs"
                    csharp2cuda_temp_3 = magnitude;
                }
                else
                {
#line 159 "VectorModule.cs"
                    csharp2cuda_temp_3 = largest;
                }
                (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
            }
#line 156 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 161 "VectorModule.cs"
    return mathblocks_square_scale(largest, high_exponent);
}

#line 492 "VectorModule.cs"
__device__ void mathblocks_stable_index_order(const float* keys, int count, int* order, int* buffer)
#line 494 "VectorModule.cs"
{
#line 495 "VectorModule.cs"
    {
#line 495 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 496 "VectorModule.cs"
#line 496 "VectorModule.cs"
            int* csharp2cuda_temp_1 = &((order)[index]);
            (*(csharp2cuda_temp_1) = index);
#line 495 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 497 "VectorModule.cs"
    int* source = order;
#line 498 "VectorModule.cs"
    int* target = buffer;
#line 499 "VectorModule.cs"
    {
#line 499 "VectorModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 500 "VectorModule.cs"
            {
#line 501 "VectorModule.cs"
                {
#line 501 "VectorModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 502 "VectorModule.cs"
                        {
#line 503 "VectorModule.cs"
                            int csharp2cuda_temp_6;
#line 503 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 503 "VectorModule.cs"
                                csharp2cuda_temp_6 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 503 "VectorModule.cs"
                                csharp2cuda_temp_6 = count;
                            }
#line 503 "VectorModule.cs"
                            int middle = csharp2cuda_temp_6;
#line 504 "VectorModule.cs"
                            int csharp2cuda_temp_7;
#line 504 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 504 "VectorModule.cs"
                                csharp2cuda_temp_7 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 504 "VectorModule.cs"
                                csharp2cuda_temp_7 = count;
                            }
#line 504 "VectorModule.cs"
                            int end = csharp2cuda_temp_7;
#line 505 "VectorModule.cs"
                            int left = start;
#line 506 "VectorModule.cs"
                            int right = middle;
#line 507 "VectorModule.cs"
                            int position = start;
#line 508 "VectorModule.cs"
                            while (true)
                            {
#line 508 "VectorModule.cs"
                                bool csharp2cuda_temp_8;
#line 508 "VectorModule.cs"
                                if (((left) < (middle)))
                                {
#line 508 "VectorModule.cs"
                                    csharp2cuda_temp_8 = ((right) < (end));
                                }
                                else
                                {
#line 508 "VectorModule.cs"
                                    csharp2cuda_temp_8 = false;
                                }
                                if (!(csharp2cuda_temp_8))
                                    break;
#line 509 "VectorModule.cs"
                                {
#line 510 "VectorModule.cs"
                                    int csharp2cuda_temp_9 = (source)[right];
#line 510 "VectorModule.cs"
                                    float csharp2cuda_temp_10 = (keys)[csharp2cuda_temp_9];
#line 510 "VectorModule.cs"
                                    int csharp2cuda_temp_11 = (source)[left];
#line 510 "VectorModule.cs"
                                    float csharp2cuda_temp_12 = (keys)[csharp2cuda_temp_11];
#line 510 "VectorModule.cs"
                                    bool take_right = ((csharp2cuda_temp_10) < (csharp2cuda_temp_12));
#line 511 "VectorModule.cs"
#line 511 "VectorModule.cs"
                                    int* csharp2cuda_temp_13 = &(position);
#line 511 "VectorModule.cs"
                                    int csharp2cuda_temp_14 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
#line 511 "VectorModule.cs"
                                    int* csharp2cuda_temp_15 = &((target)[csharp2cuda_temp_14]);
#line 511 "VectorModule.cs"
                                    int csharp2cuda_temp_16;
#line 511 "VectorModule.cs"
                                    if (take_right)
                                    {
#line 511 "VectorModule.cs"
                                        int* csharp2cuda_temp_17 = &(right);
#line 511 "VectorModule.cs"
                                        int csharp2cuda_temp_18 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_17));
#line 511 "VectorModule.cs"
                                        csharp2cuda_temp_16 = (source)[csharp2cuda_temp_18];
                                    }
                                    else
                                    {
#line 511 "VectorModule.cs"
                                        int* csharp2cuda_temp_19 = &(left);
#line 511 "VectorModule.cs"
                                        int csharp2cuda_temp_20 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_19));
#line 511 "VectorModule.cs"
                                        csharp2cuda_temp_16 = (source)[csharp2cuda_temp_20];
                                    }
                                    (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
                                }
                            }
#line 513 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 514 "VectorModule.cs"
#line 514 "VectorModule.cs"
                                int* csharp2cuda_temp_21 = &(position);
#line 514 "VectorModule.cs"
                                int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 514 "VectorModule.cs"
                                int* csharp2cuda_temp_23 = &((target)[csharp2cuda_temp_22]);
#line 514 "VectorModule.cs"
                                int* csharp2cuda_temp_24 = &(left);
#line 514 "VectorModule.cs"
                                int csharp2cuda_temp_25 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
#line 514 "VectorModule.cs"
                                int csharp2cuda_temp_26 = (source)[csharp2cuda_temp_25];
                                (*(csharp2cuda_temp_23) = csharp2cuda_temp_26);
                            }
#line 515 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 516 "VectorModule.cs"
#line 516 "VectorModule.cs"
                                int* csharp2cuda_temp_27 = &(position);
#line 516 "VectorModule.cs"
                                int csharp2cuda_temp_28 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 516 "VectorModule.cs"
                                int* csharp2cuda_temp_29 = &((target)[csharp2cuda_temp_28]);
#line 516 "VectorModule.cs"
                                int* csharp2cuda_temp_30 = &(right);
#line 516 "VectorModule.cs"
                                int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 516 "VectorModule.cs"
                                int csharp2cuda_temp_32 = (source)[csharp2cuda_temp_31];
                                (*(csharp2cuda_temp_29) = csharp2cuda_temp_32);
                            }
                        }
#line 501 "VectorModule.cs"
                        int* csharp2cuda_temp_4 = &(start);
#line 501 "VectorModule.cs"
                        int csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
                        (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(csharp2cuda_temp_5, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 518 "VectorModule.cs"
                int* sorted = target;
#line 519 "VectorModule.cs"
#line 519 "VectorModule.cs"
                int** csharp2cuda_temp_33 = &(target);
                (*(csharp2cuda_temp_33) = source);
#line 520 "VectorModule.cs"
#line 520 "VectorModule.cs"
                int** csharp2cuda_temp_34 = &(source);
                (*(csharp2cuda_temp_34) = sorted);
            }
#line 499 "VectorModule.cs"
            int* csharp2cuda_temp_2 = &(width);
#line 499 "VectorModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, width));
        }
    }
#line 522 "VectorModule.cs"
    if (((((void*)(source))) != (((void*)(order)))))
    {
#line 523 "VectorModule.cs"
        {
#line 523 "VectorModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 524 "VectorModule.cs"
#line 524 "VectorModule.cs"
                int* csharp2cuda_temp_36 = &((order)[index]);
#line 524 "VectorModule.cs"
                int csharp2cuda_temp_37 = (source)[index];
                (*(csharp2cuda_temp_36) = csharp2cuda_temp_37);
#line 523 "VectorModule.cs"
                int* csharp2cuda_temp_35 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
            }
        }
    }
}

#line 312 "VectorModule.cs"
__device__ int* mathblocks_stable_index_sort(
    const float* values,
    int count,
    int* index_source,
    int* index_target,
    int stride,
    bool descending)
#line 320 "VectorModule.cs"
{
#line 321 "VectorModule.cs"
    if (((count) <= (0)))
    {
#line 322 "VectorModule.cs"
        return index_source;
    }
#line 323 "VectorModule.cs"
    const int run_width = 8;
#line 324 "VectorModule.cs"
    {
#line 324 "VectorModule.cs"
        int chunk_start = 0;
        while (true)
        {
            if (!(((chunk_start) < (count))))
                break;
#line 325 "VectorModule.cs"
            {
#line 326 "VectorModule.cs"
                int csharp2cuda_temp_2;
#line 326 "VectorModule.cs"
                if (((csharp2cuda_i32_sub(count, chunk_start)) < (run_width)))
                {
#line 326 "VectorModule.cs"
                    csharp2cuda_temp_2 = count;
                }
                else
                {
#line 326 "VectorModule.cs"
                    csharp2cuda_temp_2 = csharp2cuda_i32_add(chunk_start, run_width);
                }
#line 326 "VectorModule.cs"
                int chunk_end = csharp2cuda_temp_2;
#line 327 "VectorModule.cs"
#line 327 "VectorModule.cs"
                int* csharp2cuda_temp_3 = &((index_source)[csharp2cuda_i32_mul(chunk_start, stride)]);
                (*(csharp2cuda_temp_3) = chunk_start);
#line 328 "VectorModule.cs"
                {
#line 328 "VectorModule.cs"
                    int index = csharp2cuda_i32_add(chunk_start, 1);
                    while (true)
                    {
                        if (!(((index) < (chunk_end))))
                            break;
#line 329 "VectorModule.cs"
                        {
#line 330 "VectorModule.cs"
                            float current = (values)[index];
#line 331 "VectorModule.cs"
                            int position = index;
#line 332 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((position) > (chunk_start))))
                                    break;
#line 333 "VectorModule.cs"
                                {
#line 334 "VectorModule.cs"
                                    int previous_index = (index_source)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
#line 335 "VectorModule.cs"
                                    bool csharp2cuda_temp_5;
#line 335 "VectorModule.cs"
                                    if (descending)
                                    {
#line 335 "VectorModule.cs"
                                        float csharp2cuda_temp_6 = (values)[previous_index];
#line 335 "VectorModule.cs"
                                        csharp2cuda_temp_5 = ((current) > (csharp2cuda_temp_6));
                                    }
                                    else
                                    {
#line 335 "VectorModule.cs"
                                        float csharp2cuda_temp_7 = (values)[previous_index];
#line 335 "VectorModule.cs"
                                        csharp2cuda_temp_5 = ((current) < (csharp2cuda_temp_7));
                                    }
#line 335 "VectorModule.cs"
                                    bool precedes = csharp2cuda_temp_5;
#line 336 "VectorModule.cs"
                                    if ((!(precedes)))
                                    {
#line 337 "VectorModule.cs"
                                        break;
                                    }
#line 338 "VectorModule.cs"
#line 338 "VectorModule.cs"
                                    int* csharp2cuda_temp_8 = &((index_source)[csharp2cuda_i32_mul(position, stride)]);
                                    (*(csharp2cuda_temp_8) = previous_index);
#line 339 "VectorModule.cs"
#line 339 "VectorModule.cs"
                                    int* csharp2cuda_temp_9 = &(position);
                                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_9));
                                }
                            }
#line 341 "VectorModule.cs"
#line 341 "VectorModule.cs"
                            int* csharp2cuda_temp_10 = &((index_source)[csharp2cuda_i32_mul(position, stride)]);
                            (*(csharp2cuda_temp_10) = index);
                        }
#line 328 "VectorModule.cs"
                        int* csharp2cuda_temp_4 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
                    }
                }
            }
#line 324 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(chunk_start);
#line 324 "VectorModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, run_width));
        }
    }
#line 344 "VectorModule.cs"
    if (((count) <= (run_width)))
    {
#line 345 "VectorModule.cs"
        return index_source;
    }
#line 346 "VectorModule.cs"
    int* source = index_source;
#line 347 "VectorModule.cs"
    int* target = index_target;
#line 348 "VectorModule.cs"
    {
#line 348 "VectorModule.cs"
        int width = run_width;
        while (true)
        {
#line 349 "VectorModule.cs"
            {
#line 350 "VectorModule.cs"
                int start = 0;
#line 351 "VectorModule.cs"
                while (true)
                {
                    if (!(((start) < (count))))
                        break;
#line 352 "VectorModule.cs"
                    {
#line 353 "VectorModule.cs"
                        int remaining = csharp2cuda_i32_sub(count, start);
#line 354 "VectorModule.cs"
                        int csharp2cuda_temp_13;
#line 354 "VectorModule.cs"
                        if (((width) < (remaining)))
                        {
#line 354 "VectorModule.cs"
                            csharp2cuda_temp_13 = csharp2cuda_i32_add(start, width);
                        }
                        else
                        {
#line 354 "VectorModule.cs"
                            csharp2cuda_temp_13 = count;
                        }
#line 354 "VectorModule.cs"
                        int middle = csharp2cuda_temp_13;
#line 355 "VectorModule.cs"
                        int csharp2cuda_temp_14;
#line 355 "VectorModule.cs"
                        if (((width) > (csharp2cuda_i32_sub(2147483647, width))))
                        {
#line 355 "VectorModule.cs"
                            csharp2cuda_temp_14 = 2147483647;
                        }
                        else
                        {
#line 355 "VectorModule.cs"
                            csharp2cuda_temp_14 = csharp2cuda_i32_add(width, width);
                        }
#line 355 "VectorModule.cs"
                        int pair_width = csharp2cuda_temp_14;
#line 356 "VectorModule.cs"
                        int csharp2cuda_temp_15;
#line 356 "VectorModule.cs"
                        if (((pair_width) < (remaining)))
                        {
#line 356 "VectorModule.cs"
                            csharp2cuda_temp_15 = csharp2cuda_i32_add(start, pair_width);
                        }
                        else
                        {
#line 356 "VectorModule.cs"
                            csharp2cuda_temp_15 = count;
                        }
#line 356 "VectorModule.cs"
                        int end = csharp2cuda_temp_15;
#line 357 "VectorModule.cs"
                        int left = start;
#line 358 "VectorModule.cs"
                        int right = middle;
#line 359 "VectorModule.cs"
                        int position = start;
#line 360 "VectorModule.cs"
                        while (true)
                        {
#line 360 "VectorModule.cs"
                            bool csharp2cuda_temp_16;
#line 360 "VectorModule.cs"
                            if (((left) < (middle)))
                            {
#line 360 "VectorModule.cs"
                                csharp2cuda_temp_16 = ((right) < (end));
                            }
                            else
                            {
#line 360 "VectorModule.cs"
                                csharp2cuda_temp_16 = false;
                            }
                            if (!(csharp2cuda_temp_16))
                                break;
#line 361 "VectorModule.cs"
                            {
#line 362 "VectorModule.cs"
                                int left_index = (source)[csharp2cuda_i32_mul(left, stride)];
#line 363 "VectorModule.cs"
                                int right_index = (source)[csharp2cuda_i32_mul(right, stride)];
#line 364 "VectorModule.cs"
                                bool csharp2cuda_temp_17;
#line 364 "VectorModule.cs"
                                if (descending)
                                {
#line 365 "VectorModule.cs"
                                    float csharp2cuda_temp_18 = (values)[right_index];
#line 365 "VectorModule.cs"
                                    float csharp2cuda_temp_19 = (values)[left_index];
#line 364 "VectorModule.cs"
                                    csharp2cuda_temp_17 = ((csharp2cuda_temp_18) > (csharp2cuda_temp_19));
                                }
                                else
                                {
#line 366 "VectorModule.cs"
                                    float csharp2cuda_temp_20 = (values)[right_index];
#line 366 "VectorModule.cs"
                                    float csharp2cuda_temp_21 = (values)[left_index];
#line 364 "VectorModule.cs"
                                    csharp2cuda_temp_17 = ((csharp2cuda_temp_20) < (csharp2cuda_temp_21));
                                }
#line 364 "VectorModule.cs"
                                bool take_right = csharp2cuda_temp_17;
#line 367 "VectorModule.cs"
#line 367 "VectorModule.cs"
                                int* csharp2cuda_temp_22 = &(position);
#line 367 "VectorModule.cs"
                                int csharp2cuda_temp_23 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_22));
#line 367 "VectorModule.cs"
                                int* csharp2cuda_temp_24 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_23, stride)]);
#line 367 "VectorModule.cs"
                                int csharp2cuda_temp_25;
#line 367 "VectorModule.cs"
                                if (take_right)
                                {
#line 368 "VectorModule.cs"
                                    int* csharp2cuda_temp_26 = &(right);
#line 368 "VectorModule.cs"
                                    int csharp2cuda_temp_27 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_26));
#line 367 "VectorModule.cs"
                                    csharp2cuda_temp_25 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_27, stride)];
                                }
                                else
                                {
#line 369 "VectorModule.cs"
                                    int* csharp2cuda_temp_28 = &(left);
#line 369 "VectorModule.cs"
                                    int csharp2cuda_temp_29 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
#line 367 "VectorModule.cs"
                                    csharp2cuda_temp_25 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_29, stride)];
                                }
                                (*(csharp2cuda_temp_24) = csharp2cuda_temp_25);
                            }
                        }
#line 371 "VectorModule.cs"
                        while (true)
                        {
                            if (!(((left) < (middle))))
                                break;
#line 372 "VectorModule.cs"
#line 372 "VectorModule.cs"
                            int* csharp2cuda_temp_30 = &(position);
#line 372 "VectorModule.cs"
                            int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 372 "VectorModule.cs"
                            int* csharp2cuda_temp_32 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_31, stride)]);
#line 372 "VectorModule.cs"
                            int* csharp2cuda_temp_33 = &(left);
#line 372 "VectorModule.cs"
                            int csharp2cuda_temp_34 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_33));
#line 372 "VectorModule.cs"
                            int csharp2cuda_temp_35 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_34, stride)];
                            (*(csharp2cuda_temp_32) = csharp2cuda_temp_35);
                        }
#line 373 "VectorModule.cs"
                        while (true)
                        {
                            if (!(((right) < (end))))
                                break;
#line 374 "VectorModule.cs"
#line 374 "VectorModule.cs"
                            int* csharp2cuda_temp_36 = &(position);
#line 374 "VectorModule.cs"
                            int csharp2cuda_temp_37 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_36));
#line 374 "VectorModule.cs"
                            int* csharp2cuda_temp_38 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_37, stride)]);
#line 374 "VectorModule.cs"
                            int* csharp2cuda_temp_39 = &(right);
#line 374 "VectorModule.cs"
                            int csharp2cuda_temp_40 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_39));
#line 374 "VectorModule.cs"
                            int csharp2cuda_temp_41 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_40, stride)];
                            (*(csharp2cuda_temp_38) = csharp2cuda_temp_41);
                        }
#line 375 "VectorModule.cs"
#line 375 "VectorModule.cs"
                        int* csharp2cuda_temp_42 = &(start);
                        (*(csharp2cuda_temp_42) = end);
                    }
                }
#line 377 "VectorModule.cs"
                int* sorted = target;
#line 378 "VectorModule.cs"
#line 378 "VectorModule.cs"
                int** csharp2cuda_temp_43 = &(target);
                (*(csharp2cuda_temp_43) = source);
#line 379 "VectorModule.cs"
#line 379 "VectorModule.cs"
                int** csharp2cuda_temp_44 = &(source);
                (*(csharp2cuda_temp_44) = sorted);
#line 380 "VectorModule.cs"
                if (((width) >= (csharp2cuda_i32_sub(count, width))))
                {
#line 381 "VectorModule.cs"
                    break;
                }
            }
#line 348 "VectorModule.cs"
            int* csharp2cuda_temp_11 = &(width);
#line 348 "VectorModule.cs"
            int csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
            (*(csharp2cuda_temp_11) = csharp2cuda_i32_add(csharp2cuda_temp_12, width));
        }
    }
#line 383 "VectorModule.cs"
    return source;
}

#line 261 "VectorModule.cs"
__device__ float* mathblocks_stable_merge_sort(float* values, float* buffer, int count, bool descending)
#line 263 "VectorModule.cs"
{
#line 264 "VectorModule.cs"
    float* source = values;
#line 265 "VectorModule.cs"
    float* target = buffer;
#line 266 "VectorModule.cs"
    {
#line 266 "VectorModule.cs"
        int width = 1;
        while (true)
        {
            if (!(((width) < (count))))
                break;
#line 267 "VectorModule.cs"
            {
#line 268 "VectorModule.cs"
                {
#line 268 "VectorModule.cs"
                    int start = 0;
                    while (true)
                    {
                        if (!(((start) < (count))))
                            break;
#line 269 "VectorModule.cs"
                        {
#line 270 "VectorModule.cs"
                            int csharp2cuda_temp_4;
#line 270 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
                            {
#line 270 "VectorModule.cs"
                                csharp2cuda_temp_4 = csharp2cuda_i32_add(start, width);
                            }
                            else
                            {
#line 270 "VectorModule.cs"
                                csharp2cuda_temp_4 = count;
                            }
#line 270 "VectorModule.cs"
                            int middle = csharp2cuda_temp_4;
#line 271 "VectorModule.cs"
                            int csharp2cuda_temp_5;
#line 271 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
                            {
#line 271 "VectorModule.cs"
                                csharp2cuda_temp_5 = csharp2cuda_i32_add(middle, width);
                            }
                            else
                            {
#line 271 "VectorModule.cs"
                                csharp2cuda_temp_5 = count;
                            }
#line 271 "VectorModule.cs"
                            int end = csharp2cuda_temp_5;
#line 272 "VectorModule.cs"
                            int left = start;
#line 273 "VectorModule.cs"
                            int right = middle;
#line 274 "VectorModule.cs"
                            int position = start;
#line 275 "VectorModule.cs"
                            while (true)
                            {
#line 275 "VectorModule.cs"
                                bool csharp2cuda_temp_6;
#line 275 "VectorModule.cs"
                                if (((left) < (middle)))
                                {
#line 275 "VectorModule.cs"
                                    csharp2cuda_temp_6 = ((right) < (end));
                                }
                                else
                                {
#line 275 "VectorModule.cs"
                                    csharp2cuda_temp_6 = false;
                                }
                                if (!(csharp2cuda_temp_6))
                                    break;
#line 276 "VectorModule.cs"
                                {
#line 277 "VectorModule.cs"
                                    bool csharp2cuda_temp_7;
#line 277 "VectorModule.cs"
                                    if (descending)
                                    {
#line 277 "VectorModule.cs"
                                        float csharp2cuda_temp_8 = (source)[right];
#line 277 "VectorModule.cs"
                                        float csharp2cuda_temp_9 = (source)[left];
#line 277 "VectorModule.cs"
                                        csharp2cuda_temp_7 = ((csharp2cuda_temp_8) > (csharp2cuda_temp_9));
                                    }
                                    else
                                    {
#line 277 "VectorModule.cs"
                                        float csharp2cuda_temp_10 = (source)[right];
#line 277 "VectorModule.cs"
                                        float csharp2cuda_temp_11 = (source)[left];
#line 277 "VectorModule.cs"
                                        csharp2cuda_temp_7 = ((csharp2cuda_temp_10) < (csharp2cuda_temp_11));
                                    }
#line 277 "VectorModule.cs"
                                    bool take_right = csharp2cuda_temp_7;
#line 278 "VectorModule.cs"
#line 278 "VectorModule.cs"
                                    int* csharp2cuda_temp_12 = &(position);
#line 278 "VectorModule.cs"
                                    int csharp2cuda_temp_13 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 278 "VectorModule.cs"
                                    float* csharp2cuda_temp_14 = &((target)[csharp2cuda_temp_13]);
#line 278 "VectorModule.cs"
                                    float csharp2cuda_temp_15;
#line 278 "VectorModule.cs"
                                    if (take_right)
                                    {
#line 278 "VectorModule.cs"
                                        int* csharp2cuda_temp_16 = &(right);
#line 278 "VectorModule.cs"
                                        int csharp2cuda_temp_17 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
#line 278 "VectorModule.cs"
                                        csharp2cuda_temp_15 = (source)[csharp2cuda_temp_17];
                                    }
                                    else
                                    {
#line 278 "VectorModule.cs"
                                        int* csharp2cuda_temp_18 = &(left);
#line 278 "VectorModule.cs"
                                        int csharp2cuda_temp_19 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
#line 278 "VectorModule.cs"
                                        csharp2cuda_temp_15 = (source)[csharp2cuda_temp_19];
                                    }
                                    (*(csharp2cuda_temp_14) = csharp2cuda_temp_15);
                                }
                            }
#line 280 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((left) < (middle))))
                                    break;
#line 281 "VectorModule.cs"
#line 281 "VectorModule.cs"
                                int* csharp2cuda_temp_20 = &(position);
#line 281 "VectorModule.cs"
                                int csharp2cuda_temp_21 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_20));
#line 281 "VectorModule.cs"
                                float* csharp2cuda_temp_22 = &((target)[csharp2cuda_temp_21]);
#line 281 "VectorModule.cs"
                                int* csharp2cuda_temp_23 = &(left);
#line 281 "VectorModule.cs"
                                int csharp2cuda_temp_24 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_23));
#line 281 "VectorModule.cs"
                                float csharp2cuda_temp_25 = (source)[csharp2cuda_temp_24];
                                (*(csharp2cuda_temp_22) = csharp2cuda_temp_25);
                            }
#line 282 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((right) < (end))))
                                    break;
#line 283 "VectorModule.cs"
#line 283 "VectorModule.cs"
                                int* csharp2cuda_temp_26 = &(position);
#line 283 "VectorModule.cs"
                                int csharp2cuda_temp_27 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_26));
#line 283 "VectorModule.cs"
                                float* csharp2cuda_temp_28 = &((target)[csharp2cuda_temp_27]);
#line 283 "VectorModule.cs"
                                int* csharp2cuda_temp_29 = &(right);
#line 283 "VectorModule.cs"
                                int csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
#line 283 "VectorModule.cs"
                                float csharp2cuda_temp_31 = (source)[csharp2cuda_temp_30];
                                (*(csharp2cuda_temp_28) = csharp2cuda_temp_31);
                            }
                        }
#line 268 "VectorModule.cs"
                        int* csharp2cuda_temp_2 = &(start);
#line 268 "VectorModule.cs"
                        int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                        (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_add(width, width)));
                    }
                }
#line 285 "VectorModule.cs"
                float* sorted = target;
#line 286 "VectorModule.cs"
#line 286 "VectorModule.cs"
                float** csharp2cuda_temp_32 = &(target);
                (*(csharp2cuda_temp_32) = source);
#line 287 "VectorModule.cs"
#line 287 "VectorModule.cs"
                float** csharp2cuda_temp_33 = &(source);
                (*(csharp2cuda_temp_33) = sorted);
            }
#line 266 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(width);
#line 266 "VectorModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, width));
        }
    }
#line 289 "VectorModule.cs"
    return source;
}

#line 389 "VectorModule.cs"
__device__ int* mathblocks_stable_pair_index_sort(
    const float* left_values,
    const float* right_values,
    int count,
    int* index_source,
    int* index_target,
    int stride)
#line 397 "VectorModule.cs"
{
#line 398 "VectorModule.cs"
    if (((count) <= (0)))
    {
#line 399 "VectorModule.cs"
        return index_source;
    }
#line 400 "VectorModule.cs"
    const int run_width = 8;
#line 401 "VectorModule.cs"
    {
#line 401 "VectorModule.cs"
        int chunk_start = 0;
        while (true)
        {
            if (!(((chunk_start) < (count))))
                break;
#line 402 "VectorModule.cs"
            {
#line 403 "VectorModule.cs"
                int csharp2cuda_temp_2;
#line 403 "VectorModule.cs"
                if (((csharp2cuda_i32_sub(count, chunk_start)) < (run_width)))
                {
#line 403 "VectorModule.cs"
                    csharp2cuda_temp_2 = count;
                }
                else
                {
#line 403 "VectorModule.cs"
                    csharp2cuda_temp_2 = csharp2cuda_i32_add(chunk_start, run_width);
                }
#line 403 "VectorModule.cs"
                int chunk_end = csharp2cuda_temp_2;
#line 404 "VectorModule.cs"
#line 404 "VectorModule.cs"
                int* csharp2cuda_temp_3 = &((index_source)[csharp2cuda_i32_mul(chunk_start, stride)]);
                (*(csharp2cuda_temp_3) = chunk_start);
#line 405 "VectorModule.cs"
                {
#line 405 "VectorModule.cs"
                    int index = csharp2cuda_i32_add(chunk_start, 1);
                    while (true)
                    {
                        if (!(((index) < (chunk_end))))
                            break;
#line 406 "VectorModule.cs"
                        {
#line 407 "VectorModule.cs"
                            float current_x = (left_values)[index];
#line 408 "VectorModule.cs"
                            float current_y = (right_values)[index];
#line 409 "VectorModule.cs"
                            int position = index;
#line 410 "VectorModule.cs"
                            while (true)
                            {
                                if (!(((position) > (chunk_start))))
                                    break;
#line 411 "VectorModule.cs"
                                {
#line 412 "VectorModule.cs"
                                    int previous_index = (index_source)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
#line 413 "VectorModule.cs"
                                    float previous_x = (left_values)[previous_index];
#line 414 "VectorModule.cs"
#line 414 "VectorModule.cs"
                                    bool csharp2cuda_temp_5;
#line 414 "VectorModule.cs"
                                    if (!(((current_x) < (previous_x))))
                                    {
#line 414 "VectorModule.cs"
                                        bool csharp2cuda_temp_6;
#line 414 "VectorModule.cs"
                                        if (((current_x) == (previous_x)))
                                        {
#line 414 "VectorModule.cs"
                                            float csharp2cuda_temp_7 = (right_values)[previous_index];
#line 414 "VectorModule.cs"
                                            csharp2cuda_temp_6 = ((current_y) < (csharp2cuda_temp_7));
                                        }
                                        else
                                        {
#line 414 "VectorModule.cs"
                                            csharp2cuda_temp_6 = false;
                                        }
#line 414 "VectorModule.cs"
                                        csharp2cuda_temp_5 = csharp2cuda_temp_6;
                                    }
                                    else
                                    {
#line 414 "VectorModule.cs"
                                        csharp2cuda_temp_5 = true;
                                    }
                                    if (csharp2cuda_temp_5)
#line 415 "VectorModule.cs"
                                    {
#line 416 "VectorModule.cs"
#line 416 "VectorModule.cs"
                                        int* csharp2cuda_temp_8 = &((index_source)[csharp2cuda_i32_mul(position, stride)]);
                                        (*(csharp2cuda_temp_8) = previous_index);
#line 417 "VectorModule.cs"
#line 417 "VectorModule.cs"
                                        int* csharp2cuda_temp_9 = &(position);
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_9));
                                    }
                                    else
#line 420 "VectorModule.cs"
                                    {
#line 421 "VectorModule.cs"
                                        break;
                                    }
                                }
                            }
#line 424 "VectorModule.cs"
#line 424 "VectorModule.cs"
                            int* csharp2cuda_temp_10 = &((index_source)[csharp2cuda_i32_mul(position, stride)]);
                            (*(csharp2cuda_temp_10) = index);
                        }
#line 405 "VectorModule.cs"
                        int* csharp2cuda_temp_4 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
                    }
                }
            }
#line 401 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(chunk_start);
#line 401 "VectorModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, run_width));
        }
    }
#line 427 "VectorModule.cs"
    if (((count) <= (run_width)))
    {
#line 428 "VectorModule.cs"
        return index_source;
    }
#line 429 "VectorModule.cs"
    int* source = index_source;
#line 430 "VectorModule.cs"
    int* target = index_target;
#line 431 "VectorModule.cs"
    {
#line 431 "VectorModule.cs"
        int width = run_width;
        while (true)
        {
#line 432 "VectorModule.cs"
            {
#line 433 "VectorModule.cs"
                int start = 0;
#line 434 "VectorModule.cs"
                while (true)
                {
                    if (!(((start) < (count))))
                        break;
#line 435 "VectorModule.cs"
                    {
#line 436 "VectorModule.cs"
                        int remaining = csharp2cuda_i32_sub(count, start);
#line 437 "VectorModule.cs"
                        int csharp2cuda_temp_13;
#line 437 "VectorModule.cs"
                        if (((width) < (remaining)))
                        {
#line 437 "VectorModule.cs"
                            csharp2cuda_temp_13 = csharp2cuda_i32_add(start, width);
                        }
                        else
                        {
#line 437 "VectorModule.cs"
                            csharp2cuda_temp_13 = count;
                        }
#line 437 "VectorModule.cs"
                        int middle = csharp2cuda_temp_13;
#line 438 "VectorModule.cs"
                        int csharp2cuda_temp_14;
#line 438 "VectorModule.cs"
                        if (((width) > (csharp2cuda_i32_sub(2147483647, width))))
                        {
#line 438 "VectorModule.cs"
                            csharp2cuda_temp_14 = 2147483647;
                        }
                        else
                        {
#line 438 "VectorModule.cs"
                            csharp2cuda_temp_14 = csharp2cuda_i32_add(width, width);
                        }
#line 438 "VectorModule.cs"
                        int pair_width = csharp2cuda_temp_14;
#line 439 "VectorModule.cs"
                        int csharp2cuda_temp_15;
#line 439 "VectorModule.cs"
                        if (((pair_width) < (remaining)))
                        {
#line 439 "VectorModule.cs"
                            csharp2cuda_temp_15 = csharp2cuda_i32_add(start, pair_width);
                        }
                        else
                        {
#line 439 "VectorModule.cs"
                            csharp2cuda_temp_15 = count;
                        }
#line 439 "VectorModule.cs"
                        int end = csharp2cuda_temp_15;
#line 440 "VectorModule.cs"
                        int left = start;
#line 441 "VectorModule.cs"
                        int right = middle;
#line 442 "VectorModule.cs"
                        int position = start;
#line 443 "VectorModule.cs"
                        while (true)
                        {
#line 443 "VectorModule.cs"
                            bool csharp2cuda_temp_16;
#line 443 "VectorModule.cs"
                            if (((left) < (middle)))
                            {
#line 443 "VectorModule.cs"
                                csharp2cuda_temp_16 = ((right) < (end));
                            }
                            else
                            {
#line 443 "VectorModule.cs"
                                csharp2cuda_temp_16 = false;
                            }
                            if (!(csharp2cuda_temp_16))
                                break;
#line 444 "VectorModule.cs"
                            {
#line 445 "VectorModule.cs"
                                int left_index = (source)[csharp2cuda_i32_mul(left, stride)];
#line 446 "VectorModule.cs"
                                int right_index = (source)[csharp2cuda_i32_mul(right, stride)];
#line 447 "VectorModule.cs"
                                float left_x = (left_values)[left_index];
#line 448 "VectorModule.cs"
                                float right_x = (left_values)[right_index];
#line 449 "VectorModule.cs"
                                bool csharp2cuda_temp_17;
#line 449 "VectorModule.cs"
                                if (!(((right_x) < (left_x))))
                                {
#line 450 "VectorModule.cs"
                                    bool csharp2cuda_temp_18;
#line 450 "VectorModule.cs"
                                    if (((right_x) == (left_x)))
                                    {
#line 450 "VectorModule.cs"
                                        float csharp2cuda_temp_19 = (right_values)[right_index];
#line 450 "VectorModule.cs"
                                        float csharp2cuda_temp_20 = (right_values)[left_index];
#line 450 "VectorModule.cs"
                                        csharp2cuda_temp_18 = ((csharp2cuda_temp_19) < (csharp2cuda_temp_20));
                                    }
                                    else
                                    {
#line 450 "VectorModule.cs"
                                        csharp2cuda_temp_18 = false;
                                    }
#line 449 "VectorModule.cs"
                                    csharp2cuda_temp_17 = csharp2cuda_temp_18;
                                }
                                else
                                {
#line 449 "VectorModule.cs"
                                    csharp2cuda_temp_17 = true;
                                }
#line 449 "VectorModule.cs"
                                bool take_right = csharp2cuda_temp_17;
#line 451 "VectorModule.cs"
#line 451 "VectorModule.cs"
                                int* csharp2cuda_temp_21 = &(position);
#line 451 "VectorModule.cs"
                                int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 451 "VectorModule.cs"
                                int* csharp2cuda_temp_23 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_22, stride)]);
#line 451 "VectorModule.cs"
                                int csharp2cuda_temp_24;
#line 451 "VectorModule.cs"
                                if (take_right)
                                {
#line 452 "VectorModule.cs"
                                    int* csharp2cuda_temp_25 = &(right);
#line 452 "VectorModule.cs"
                                    int csharp2cuda_temp_26 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_25));
#line 451 "VectorModule.cs"
                                    csharp2cuda_temp_24 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_26, stride)];
                                }
                                else
                                {
#line 453 "VectorModule.cs"
                                    int* csharp2cuda_temp_27 = &(left);
#line 453 "VectorModule.cs"
                                    int csharp2cuda_temp_28 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 451 "VectorModule.cs"
                                    csharp2cuda_temp_24 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_28, stride)];
                                }
                                (*(csharp2cuda_temp_23) = csharp2cuda_temp_24);
                            }
                        }
#line 455 "VectorModule.cs"
                        while (true)
                        {
                            if (!(((left) < (middle))))
                                break;
#line 456 "VectorModule.cs"
#line 456 "VectorModule.cs"
                            int* csharp2cuda_temp_29 = &(position);
#line 456 "VectorModule.cs"
                            int csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
#line 456 "VectorModule.cs"
                            int* csharp2cuda_temp_31 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_30, stride)]);
#line 456 "VectorModule.cs"
                            int* csharp2cuda_temp_32 = &(left);
#line 456 "VectorModule.cs"
                            int csharp2cuda_temp_33 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_32));
#line 456 "VectorModule.cs"
                            int csharp2cuda_temp_34 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_33, stride)];
                            (*(csharp2cuda_temp_31) = csharp2cuda_temp_34);
                        }
#line 457 "VectorModule.cs"
                        while (true)
                        {
                            if (!(((right) < (end))))
                                break;
#line 458 "VectorModule.cs"
#line 458 "VectorModule.cs"
                            int* csharp2cuda_temp_35 = &(position);
#line 458 "VectorModule.cs"
                            int csharp2cuda_temp_36 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
#line 458 "VectorModule.cs"
                            int* csharp2cuda_temp_37 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_36, stride)]);
#line 458 "VectorModule.cs"
                            int* csharp2cuda_temp_38 = &(right);
#line 458 "VectorModule.cs"
                            int csharp2cuda_temp_39 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
#line 458 "VectorModule.cs"
                            int csharp2cuda_temp_40 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_39, stride)];
                            (*(csharp2cuda_temp_37) = csharp2cuda_temp_40);
                        }
#line 459 "VectorModule.cs"
#line 459 "VectorModule.cs"
                        int* csharp2cuda_temp_41 = &(start);
                        (*(csharp2cuda_temp_41) = end);
                    }
                }
#line 461 "VectorModule.cs"
                int* sorted = target;
#line 462 "VectorModule.cs"
#line 462 "VectorModule.cs"
                int** csharp2cuda_temp_42 = &(target);
                (*(csharp2cuda_temp_42) = source);
#line 463 "VectorModule.cs"
#line 463 "VectorModule.cs"
                int** csharp2cuda_temp_43 = &(source);
                (*(csharp2cuda_temp_43) = sorted);
#line 464 "VectorModule.cs"
                if (((width) >= (csharp2cuda_i32_sub(count, width))))
                {
#line 465 "VectorModule.cs"
                    break;
                }
            }
#line 431 "VectorModule.cs"
            int* csharp2cuda_temp_11 = &(width);
#line 431 "VectorModule.cs"
            int csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
            (*(csharp2cuda_temp_11) = csharp2cuda_i32_add(csharp2cuda_temp_12, width));
        }
    }
#line 467 "VectorModule.cs"
    return source;
}

#line 294 "VectorModule.cs"
__device__ void mathblocks_stable_sort_into(
    const float* values,
    int count,
    float* result,
    float* buffer,
    bool descending)
#line 301 "VectorModule.cs"
{
#line 302 "VectorModule.cs"
    {
#line 302 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 303 "VectorModule.cs"
#line 303 "VectorModule.cs"
            float* csharp2cuda_temp_1 = &((result)[index]);
#line 303 "VectorModule.cs"
            float csharp2cuda_temp_2 = (values)[index];
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 302 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 304 "VectorModule.cs"
    float* sorted = mathblocks_stable_merge_sort(result, buffer, count, descending);
#line 305 "VectorModule.cs"
    if (((((void*)(sorted))) != (((void*)(result)))))
    {
#line 306 "VectorModule.cs"
        {
#line 306 "VectorModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 307 "VectorModule.cs"
#line 307 "VectorModule.cs"
                float* csharp2cuda_temp_4 = &((result)[index]);
#line 307 "VectorModule.cs"
                float csharp2cuda_temp_5 = (sorted)[index];
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 306 "VectorModule.cs"
                int* csharp2cuda_temp_3 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
            }
        }
    }
}

#line 604 "VectorModule.cs"
__device__ bool mathblocks_vector_arg_extreme_value(
    const float* values,
    int count,
    bool maximum,
    float* value)
#line 610 "VectorModule.cs"
{
#line 612 "VectorModule.cs"
    if (((count) <= (0)))
#line 613 "VectorModule.cs"
    {
#line 614 "VectorModule.cs"
#line 614 "VectorModule.cs"
        float* csharp2cuda_temp_0 = value;
        (*(csharp2cuda_temp_0) = 0.0f);
#line 615 "VectorModule.cs"
        return true;
    }
#line 617 "VectorModule.cs"
    int selected = 0;
#line 618 "VectorModule.cs"
    {
#line 618 "VectorModule.cs"
        int index = 1;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 619 "VectorModule.cs"
#line 619 "VectorModule.cs"
            bool csharp2cuda_temp_2;
#line 619 "VectorModule.cs"
            if (maximum)
            {
#line 619 "VectorModule.cs"
                float csharp2cuda_temp_3 = (values)[index];
#line 619 "VectorModule.cs"
                float csharp2cuda_temp_4 = (values)[selected];
#line 619 "VectorModule.cs"
                csharp2cuda_temp_2 = ((csharp2cuda_temp_3) > (csharp2cuda_temp_4));
            }
            else
            {
#line 619 "VectorModule.cs"
                float csharp2cuda_temp_5 = (values)[index];
#line 619 "VectorModule.cs"
                float csharp2cuda_temp_6 = (values)[selected];
#line 619 "VectorModule.cs"
                csharp2cuda_temp_2 = ((csharp2cuda_temp_5) < (csharp2cuda_temp_6));
            }
            if (csharp2cuda_temp_2)
            {
#line 619 "VectorModule.cs"
#line 619 "VectorModule.cs"
                int* csharp2cuda_temp_7 = &(selected);
                (*(csharp2cuda_temp_7) = index);
            }
#line 618 "VectorModule.cs"
            int* csharp2cuda_temp_1 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 620 "VectorModule.cs"
#line 620 "VectorModule.cs"
    float* csharp2cuda_temp_8 = value;
    (*(csharp2cuda_temp_8) = ((float)(selected)));
#line 621 "VectorModule.cs"
    return true;
}

#line 1335 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 1341 "VectorModule.cs"
{
#line 1342 "VectorModule.cs"
    mathblocks_vector_phase(opcode, inputs, input_count, output, 0, threadIdx.x, blockDim.x);
}

#line 581 "VectorModule.cs"
__device__ bool mathblocks_vector_geometric_mean_value(
    const float* values,
    int count,
    float* logarithms,
    float* value)
#line 587 "VectorModule.cs"
{
#line 588 "VectorModule.cs"
    if (((count) <= (0)))
    {
#line 589 "VectorModule.cs"
        return false;
    }
#line 590 "VectorModule.cs"
    bool finite = true;
#line 591 "VectorModule.cs"
    {
#line 591 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 592 "VectorModule.cs"
            {
#line 593 "VectorModule.cs"
#line 593 "VectorModule.cs"
                float* csharp2cuda_temp_1 = &((logarithms)[index]);
#line 593 "VectorModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
                (*(csharp2cuda_temp_1) = mathblocks_natural_logarithm(csharp2cuda_temp_2));
#line 594 "VectorModule.cs"
#line 594 "VectorModule.cs"
                float csharp2cuda_temp_3 = (logarithms)[index];
                if ((!(isfinite(csharp2cuda_temp_3))))
                {
#line 595 "VectorModule.cs"
#line 595 "VectorModule.cs"
                    bool* csharp2cuda_temp_4 = &(finite);
                    (*(csharp2cuda_temp_4) = false);
                }
            }
#line 591 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 597 "VectorModule.cs"
    if ((!(finite)))
    {
#line 598 "VectorModule.cs"
        return false;
    }
#line 599 "VectorModule.cs"
#line 599 "VectorModule.cs"
    float* csharp2cuda_temp_5 = value;
#line 599 "VectorModule.cs"
    float csharp2cuda_temp_6 = mathblocks_compensated_sum(logarithms, count);
#line 599 "VectorModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(csharp2cuda_temp_6, ((float)(count)));
    (*(csharp2cuda_temp_5) = mathblocks_exponential(csharp2cuda_temp_7));
#line 600 "VectorModule.cs"
#line 600 "VectorModule.cs"
    float csharp2cuda_temp_8 = *(value);
    return isfinite(csharp2cuda_temp_8);
}

#line 689 "VectorModule.cs"
__device__ void mathblocks_vector_phase(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int phase,
    int row_start,
    int row_stride)
#line 698 "VectorModule.cs"
{
#line 704 "VectorModule.cs"
    bool csharp2cuda_temp_0;
#line 704 "VectorModule.cs"
    if (!(((phase) == (0))))
    {
#line 704 "VectorModule.cs"
        csharp2cuda_temp_0 = ((phase) == (1));
    }
    else
    {
#line 704 "VectorModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 704 "VectorModule.cs"
    int csharp2cuda_temp_1;
#line 704 "VectorModule.cs"
    if (csharp2cuda_temp_0)
    {
#line 704 "VectorModule.cs"
        csharp2cuda_temp_1 = threadIdx.x;
    }
    else
    {
#line 704 "VectorModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_neg(1);
    }
#line 704 "VectorModule.cs"
    int thread = csharp2cuda_temp_1;
#line 705 "VectorModule.cs"
    int row = row_start;
#line 706 "VectorModule.cs"
    int threads = row_stride;
#line 707 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 707 "VectorModule.cs"
    if (((input_count) > (0)))
    {
#line 707 "VectorModule.cs"
        csharp2cuda_temp_2 = (inputs)[0];
    }
    else
    {
#line 707 "VectorModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 707 "VectorModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_2;
#line 708 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_3;
#line 708 "VectorModule.cs"
    if (((input_count) > (1)))
    {
#line 708 "VectorModule.cs"
        csharp2cuda_temp_3 = (inputs)[1];
    }
    else
    {
#line 708 "VectorModule.cs"
        csharp2cuda_temp_3 = ((MathBlockSlot*)(nullptr));
    }
#line 708 "VectorModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_3;
#line 709 "VectorModule.cs"
    MathBlockSlot* csharp2cuda_temp_4;
#line 709 "VectorModule.cs"
    if (((input_count) > (2)))
    {
#line 709 "VectorModule.cs"
        csharp2cuda_temp_4 = (inputs)[2];
    }
    else
    {
#line 709 "VectorModule.cs"
        csharp2cuda_temp_4 = ((MathBlockSlot*)(nullptr));
    }
#line 709 "VectorModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_4;
#line 711 "VectorModule.cs"
    if (((thread) == (0)))
#line 712 "VectorModule.cs"
    {
#line 713 "VectorModule.cs"
#line 713 "VectorModule.cs"
        float* csharp2cuda_temp_5 = &((output)->scalar_value);
        (*(csharp2cuda_temp_5) = 0.0f);
#line 714 "VectorModule.cs"
#line 714 "VectorModule.cs"
        int* csharp2cuda_temp_6 = &((output)->boolean_value);
        (*(csharp2cuda_temp_6) = 0);
#line 715 "VectorModule.cs"
#line 715 "VectorModule.cs"
        int* csharp2cuda_temp_7 = &((output)->rows);
        (*(csharp2cuda_temp_7) = 0);
#line 716 "VectorModule.cs"
#line 716 "VectorModule.cs"
        int* csharp2cuda_temp_8 = &((output)->count);
        (*(csharp2cuda_temp_8) = 0);
#line 717 "VectorModule.cs"
#line 717 "VectorModule.cs"
        int* csharp2cuda_temp_9 = &((output)->valid);
#line 717 "VectorModule.cs"
        bool csharp2cuda_temp_10;
#line 717 "VectorModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 717 "VectorModule.cs"
            csharp2cuda_temp_10 = (first)->valid;
        }
        else
        {
#line 717 "VectorModule.cs"
            csharp2cuda_temp_10 = true;
        }
        (*(csharp2cuda_temp_9) = csharp2cuda_temp_10);
#line 718 "VectorModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 719 "VectorModule.cs"
#line 719 "VectorModule.cs"
            int* csharp2cuda_temp_11 = &((output)->valid);
#line 719 "VectorModule.cs"
            bool csharp2cuda_temp_12 = (output)->valid;
#line 719 "VectorModule.cs"
            bool csharp2cuda_temp_13;
#line 719 "VectorModule.cs"
            if (csharp2cuda_temp_12)
            {
#line 719 "VectorModule.cs"
                csharp2cuda_temp_13 = (second)->valid;
            }
            else
            {
#line 719 "VectorModule.cs"
                csharp2cuda_temp_13 = false;
            }
            (*(csharp2cuda_temp_11) = csharp2cuda_temp_13);
        }
#line 720 "VectorModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 721 "VectorModule.cs"
#line 721 "VectorModule.cs"
            int* csharp2cuda_temp_14 = &((output)->valid);
#line 721 "VectorModule.cs"
            bool csharp2cuda_temp_15 = (output)->valid;
#line 721 "VectorModule.cs"
            bool csharp2cuda_temp_16;
#line 721 "VectorModule.cs"
            if (csharp2cuda_temp_15)
            {
#line 721 "VectorModule.cs"
                csharp2cuda_temp_16 = (third)->valid;
            }
            else
            {
#line 721 "VectorModule.cs"
                csharp2cuda_temp_16 = false;
            }
            (*(csharp2cuda_temp_14) = csharp2cuda_temp_16);
        }
    }
#line 723 "VectorModule.cs"
    mathblocks_vector_sync(phase);
#line 724 "VectorModule.cs"
#line 724 "VectorModule.cs"
    bool csharp2cuda_temp_17 = (output)->valid;
    if ((!(csharp2cuda_temp_17)))
    {
#line 725 "VectorModule.cs"
        return;
    }
#line 729 "VectorModule.cs"
    int csharp2cuda_temp_18;
#line 729 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 729 "VectorModule.cs"
        csharp2cuda_temp_18 = 0;
    }
    else
    {
#line 729 "VectorModule.cs"
        csharp2cuda_temp_18 = (first)->count;
    }
#line 729 "VectorModule.cs"
    int first_count = csharp2cuda_temp_18;
#line 730 "VectorModule.cs"
    int csharp2cuda_temp_19;
#line 730 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 730 "VectorModule.cs"
        csharp2cuda_temp_19 = 0;
    }
    else
    {
#line 730 "VectorModule.cs"
        csharp2cuda_temp_19 = (second)->count;
    }
#line 730 "VectorModule.cs"
    int second_count = csharp2cuda_temp_19;
#line 731 "VectorModule.cs"
    float csharp2cuda_temp_20;
#line 731 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 731 "VectorModule.cs"
        csharp2cuda_temp_20 = 0.0f;
    }
    else
    {
#line 731 "VectorModule.cs"
        csharp2cuda_temp_20 = (first)->scalar_value;
    }
#line 731 "VectorModule.cs"
    float first_scalar = csharp2cuda_temp_20;
#line 732 "VectorModule.cs"
    float csharp2cuda_temp_21;
#line 732 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 732 "VectorModule.cs"
        csharp2cuda_temp_21 = 0.0f;
    }
    else
    {
#line 732 "VectorModule.cs"
        csharp2cuda_temp_21 = (second)->scalar_value;
    }
#line 732 "VectorModule.cs"
    float second_scalar = csharp2cuda_temp_21;
#line 733 "VectorModule.cs"
    float* csharp2cuda_temp_22;
#line 733 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 733 "VectorModule.cs"
        csharp2cuda_temp_22 = ((float*)(nullptr));
    }
    else
    {
#line 733 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_23 = (first)->data_pointer;
#line 733 "VectorModule.cs"
        csharp2cuda_temp_22 = ((float*)(csharp2cuda_temp_23));
    }
#line 733 "VectorModule.cs"
    const float* a = csharp2cuda_temp_22;
#line 734 "VectorModule.cs"
    float* csharp2cuda_temp_24;
#line 734 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 734 "VectorModule.cs"
        csharp2cuda_temp_24 = ((float*)(nullptr));
    }
    else
    {
#line 734 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_25 = (second)->data_pointer;
#line 734 "VectorModule.cs"
        csharp2cuda_temp_24 = ((float*)(csharp2cuda_temp_25));
    }
#line 734 "VectorModule.cs"
    const float* b = csharp2cuda_temp_24;
#line 735 "VectorModule.cs"
    float* csharp2cuda_temp_26;
#line 735 "VectorModule.cs"
    if (((((void*)(third))) == (((void*)(nullptr)))))
    {
#line 735 "VectorModule.cs"
        csharp2cuda_temp_26 = ((float*)(nullptr));
    }
    else
    {
#line 735 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_27 = (third)->data_pointer;
#line 735 "VectorModule.cs"
        csharp2cuda_temp_26 = ((float*)(csharp2cuda_temp_27));
    }
#line 735 "VectorModule.cs"
    const float* c = csharp2cuda_temp_26;
#line 736 "VectorModule.cs"
    int* csharp2cuda_temp_28;
#line 736 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
    {
#line 736 "VectorModule.cs"
        csharp2cuda_temp_28 = ((int*)(nullptr));
    }
    else
    {
#line 736 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_29 = (first)->data_pointer;
#line 736 "VectorModule.cs"
        csharp2cuda_temp_28 = ((int*)(csharp2cuda_temp_29));
    }
#line 736 "VectorModule.cs"
    const int* boolean_a = csharp2cuda_temp_28;
#line 737 "VectorModule.cs"
    int* csharp2cuda_temp_30;
#line 737 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 737 "VectorModule.cs"
        csharp2cuda_temp_30 = ((int*)(nullptr));
    }
    else
    {
#line 737 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_31 = (second)->data_pointer;
#line 737 "VectorModule.cs"
        csharp2cuda_temp_30 = ((int*)(csharp2cuda_temp_31));
    }
#line 737 "VectorModule.cs"
    const int* boolean_b = csharp2cuda_temp_30;
#line 738 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_32 = (output)->data_pointer;
#line 738 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_33;
#line 738 "VectorModule.cs"
    if (((csharp2cuda_temp_32) != (((unsigned long long)(0)))))
    {
#line 738 "VectorModule.cs"
        csharp2cuda_temp_33 = (output)->data_pointer;
    }
    else
    {
#line 738 "VectorModule.cs"
        csharp2cuda_temp_33 = (output)->scratch_pointer;
    }
#line 738 "VectorModule.cs"
    float* result = ((float*)(csharp2cuda_temp_33));
#line 741 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_34 = (output)->data_pointer;
#line 741 "VectorModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_34));
#line 743 "VectorModule.cs"
    switch (opcode)
    {
#line 745 "VectorModule.cs"
        case 0:
#line 746 "VectorModule.cs"
#line 746 "VectorModule.cs"
            int csharp2cuda_temp_35 = (first)->count;
#line 746 "VectorModule.cs"
            bool csharp2cuda_temp_36 = mathblocks_set_vector_shape(output, csharp2cuda_temp_35, thread);
            if ((!(csharp2cuda_temp_36)))
            {
#line 747 "VectorModule.cs"
                break;
            }
#line 748 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 749 "VectorModule.cs"
            {
#line 749 "VectorModule.cs"
                bool csharp2cuda_temp_37 = (output)->valid;
#line 749 "VectorModule.cs"
                int csharp2cuda_temp_38;
#line 749 "VectorModule.cs"
                if (csharp2cuda_temp_37)
                {
#line 749 "VectorModule.cs"
                    csharp2cuda_temp_38 = row;
                }
                else
                {
#line 749 "VectorModule.cs"
                    csharp2cuda_temp_38 = 2147483647;
                }
#line 749 "VectorModule.cs"
                int index = csharp2cuda_temp_38;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 750 "VectorModule.cs"
                    {
#line 753 "VectorModule.cs"
                        float csharp2cuda_temp_41 = (a)[index];
#line 753 "VectorModule.cs"
                        float value = fabsf(csharp2cuda_temp_41);
#line 754 "VectorModule.cs"
#line 754 "VectorModule.cs"
                        float* csharp2cuda_temp_42 = &((result)[index]);
                        (*(csharp2cuda_temp_42) = value);
#line 755 "VectorModule.cs"
                        if ((!(isfinite(value))))
                        {
#line 755 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 749 "VectorModule.cs"
                    int* csharp2cuda_temp_39 = &(index);
#line 749 "VectorModule.cs"
                    int csharp2cuda_temp_40 = *(csharp2cuda_temp_39);
                    (*(csharp2cuda_temp_39) = csharp2cuda_i32_add(csharp2cuda_temp_40, threads));
                }
            }
#line 757 "VectorModule.cs"
            break;
#line 758 "VectorModule.cs"
        case 1:
#line 759 "VectorModule.cs"
#line 759 "VectorModule.cs"
            int csharp2cuda_temp_43 = (first)->count;
#line 759 "VectorModule.cs"
            bool csharp2cuda_temp_44 = mathblocks_set_vector_shape(output, csharp2cuda_temp_43, thread);
            if ((!(csharp2cuda_temp_44)))
            {
#line 760 "VectorModule.cs"
                break;
            }
#line 761 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 762 "VectorModule.cs"
            {
#line 762 "VectorModule.cs"
                bool csharp2cuda_temp_45 = (output)->valid;
#line 762 "VectorModule.cs"
                int csharp2cuda_temp_46;
#line 762 "VectorModule.cs"
                if (csharp2cuda_temp_45)
                {
#line 762 "VectorModule.cs"
                    csharp2cuda_temp_46 = row;
                }
                else
                {
#line 762 "VectorModule.cs"
                    csharp2cuda_temp_46 = 2147483647;
                }
#line 762 "VectorModule.cs"
                int index = csharp2cuda_temp_46;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 763 "VectorModule.cs"
                    {
#line 764 "VectorModule.cs"
#line 764 "VectorModule.cs"
                        float* csharp2cuda_temp_49 = &((result)[index]);
#line 764 "VectorModule.cs"
                        float csharp2cuda_temp_50 = (a)[index];
                        (*(csharp2cuda_temp_49) = __fadd_rn(csharp2cuda_temp_50, second_scalar));
#line 765 "VectorModule.cs"
#line 765 "VectorModule.cs"
                        float csharp2cuda_temp_51 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_51))))
                        {
#line 765 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 762 "VectorModule.cs"
                    int* csharp2cuda_temp_47 = &(index);
#line 762 "VectorModule.cs"
                    int csharp2cuda_temp_48 = *(csharp2cuda_temp_47);
                    (*(csharp2cuda_temp_47) = csharp2cuda_i32_add(csharp2cuda_temp_48, threads));
                }
            }
#line 767 "VectorModule.cs"
            break;
#line 768 "VectorModule.cs"
        case 2:
        case 9:
        case 26:
        case 47:
#line 772 "VectorModule.cs"
#line 772 "VectorModule.cs"
            int csharp2cuda_temp_52 = (first)->count;
#line 772 "VectorModule.cs"
            bool csharp2cuda_temp_53 = mathblocks_set_vector_shape(output, csharp2cuda_temp_52, thread);
            if ((!(csharp2cuda_temp_53)))
            {
#line 773 "VectorModule.cs"
                break;
            }
#line 774 "VectorModule.cs"
            if (((thread) == (0)))
#line 775 "VectorModule.cs"
            {
#line 776 "VectorModule.cs"
#line 776 "VectorModule.cs"
                int csharp2cuda_temp_54 = (first)->count;
#line 776 "VectorModule.cs"
                int csharp2cuda_temp_55 = (second)->count;
                if (((csharp2cuda_temp_54) != (csharp2cuda_temp_55)))
                {
#line 776 "VectorModule.cs"
#line 776 "VectorModule.cs"
                    int* csharp2cuda_temp_56 = &((output)->valid);
                    (*(csharp2cuda_temp_56) = 0);
                }
            }
#line 778 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 779 "VectorModule.cs"
            {
#line 779 "VectorModule.cs"
                bool csharp2cuda_temp_57 = (output)->valid;
#line 779 "VectorModule.cs"
                int csharp2cuda_temp_58;
#line 779 "VectorModule.cs"
                if (csharp2cuda_temp_57)
                {
#line 779 "VectorModule.cs"
                    csharp2cuda_temp_58 = row;
                }
                else
                {
#line 779 "VectorModule.cs"
                    csharp2cuda_temp_58 = 2147483647;
                }
#line 779 "VectorModule.cs"
                int index = csharp2cuda_temp_58;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 780 "VectorModule.cs"
                    {
#line 781 "VectorModule.cs"
                        float csharp2cuda_temp_61;
#line 781 "VectorModule.cs"
                        if (((opcode) == (2)))
                        {
#line 781 "VectorModule.cs"
                            float csharp2cuda_temp_62 = (a)[index];
#line 781 "VectorModule.cs"
                            float csharp2cuda_temp_63 = (b)[index];
#line 781 "VectorModule.cs"
                            csharp2cuda_temp_61 = __fadd_rn(csharp2cuda_temp_62, csharp2cuda_temp_63);
                        }
                        else
                        {
#line 782 "VectorModule.cs"
                            float csharp2cuda_temp_64;
#line 782 "VectorModule.cs"
                            if (((opcode) == (9)))
                            {
#line 782 "VectorModule.cs"
                                float csharp2cuda_temp_65 = (a)[index];
#line 782 "VectorModule.cs"
                                float csharp2cuda_temp_66 = (b)[index];
#line 782 "VectorModule.cs"
                                csharp2cuda_temp_64 = __fdiv_rn(csharp2cuda_temp_65, csharp2cuda_temp_66);
                            }
                            else
                            {
#line 783 "VectorModule.cs"
                                float csharp2cuda_temp_67;
#line 783 "VectorModule.cs"
                                if (((opcode) == (26)))
                                {
#line 783 "VectorModule.cs"
                                    float csharp2cuda_temp_68 = (a)[index];
#line 783 "VectorModule.cs"
                                    float csharp2cuda_temp_69 = (b)[index];
#line 783 "VectorModule.cs"
                                    csharp2cuda_temp_67 = __fmul_rn(csharp2cuda_temp_68, csharp2cuda_temp_69);
                                }
                                else
                                {
#line 784 "VectorModule.cs"
                                    float csharp2cuda_temp_70 = (a)[index];
#line 784 "VectorModule.cs"
                                    float csharp2cuda_temp_71 = (b)[index];
#line 783 "VectorModule.cs"
                                    csharp2cuda_temp_67 = __fsub_rn(csharp2cuda_temp_70, csharp2cuda_temp_71);
                                }
#line 782 "VectorModule.cs"
                                csharp2cuda_temp_64 = csharp2cuda_temp_67;
                            }
#line 781 "VectorModule.cs"
                            csharp2cuda_temp_61 = csharp2cuda_temp_64;
                        }
#line 781 "VectorModule.cs"
                        float value = csharp2cuda_temp_61;
#line 785 "VectorModule.cs"
#line 785 "VectorModule.cs"
                        float* csharp2cuda_temp_72 = &((result)[index]);
                        (*(csharp2cuda_temp_72) = value);
#line 788 "VectorModule.cs"
#line 788 "VectorModule.cs"
                        bool csharp2cuda_temp_73;
#line 788 "VectorModule.cs"
                        if (((opcode) == (9)))
                        {
#line 788 "VectorModule.cs"
                            float csharp2cuda_temp_74 = (b)[index];
#line 788 "VectorModule.cs"
                            csharp2cuda_temp_73 = (!(isfinite(csharp2cuda_temp_74)));
                        }
                        else
                        {
#line 788 "VectorModule.cs"
                            csharp2cuda_temp_73 = false;
                        }
#line 788 "VectorModule.cs"
                        bool csharp2cuda_temp_75;
#line 788 "VectorModule.cs"
                        if (!(csharp2cuda_temp_73))
                        {
#line 788 "VectorModule.cs"
                            csharp2cuda_temp_75 = (!(isfinite(value)));
                        }
                        else
                        {
#line 788 "VectorModule.cs"
                            csharp2cuda_temp_75 = true;
                        }
                        if (csharp2cuda_temp_75)
                        {
#line 789 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 779 "VectorModule.cs"
                    int* csharp2cuda_temp_59 = &(index);
#line 779 "VectorModule.cs"
                    int csharp2cuda_temp_60 = *(csharp2cuda_temp_59);
                    (*(csharp2cuda_temp_59) = csharp2cuda_i32_add(csharp2cuda_temp_60, threads));
                }
            }
#line 791 "VectorModule.cs"
            break;
#line 792 "VectorModule.cs"
        case 3:
#line 793 "VectorModule.cs"
#line 793 "VectorModule.cs"
            int csharp2cuda_temp_76 = (first)->count;
#line 793 "VectorModule.cs"
            bool csharp2cuda_temp_77 = mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_76, 1), thread);
            if ((!(csharp2cuda_temp_77)))
            {
#line 794 "VectorModule.cs"
                break;
            }
#line 795 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 796 "VectorModule.cs"
            {
#line 796 "VectorModule.cs"
                bool csharp2cuda_temp_78 = (output)->valid;
#line 796 "VectorModule.cs"
                int csharp2cuda_temp_79;
#line 796 "VectorModule.cs"
                if (csharp2cuda_temp_78)
                {
#line 796 "VectorModule.cs"
                    csharp2cuda_temp_79 = row;
                }
                else
                {
#line 796 "VectorModule.cs"
                    csharp2cuda_temp_79 = 2147483647;
                }
#line 796 "VectorModule.cs"
                int index = csharp2cuda_temp_79;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 797 "VectorModule.cs"
                    {
#line 798 "VectorModule.cs"
#line 798 "VectorModule.cs"
                        float* csharp2cuda_temp_82 = &((result)[index]);
#line 798 "VectorModule.cs"
                        float csharp2cuda_temp_83 = (a)[index];
                        (*(csharp2cuda_temp_82) = csharp2cuda_temp_83);
#line 799 "VectorModule.cs"
#line 799 "VectorModule.cs"
                        float csharp2cuda_temp_84 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_84))))
                        {
#line 799 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 796 "VectorModule.cs"
                    int* csharp2cuda_temp_80 = &(index);
#line 796 "VectorModule.cs"
                    int csharp2cuda_temp_81 = *(csharp2cuda_temp_80);
                    (*(csharp2cuda_temp_80) = csharp2cuda_i32_add(csharp2cuda_temp_81, threads));
                }
            }
#line 801 "VectorModule.cs"
#line 801 "VectorModule.cs"
            bool csharp2cuda_temp_85;
#line 801 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 801 "VectorModule.cs"
                csharp2cuda_temp_85 = (output)->valid;
            }
            else
            {
#line 801 "VectorModule.cs"
                csharp2cuda_temp_85 = false;
            }
            if (csharp2cuda_temp_85)
#line 802 "VectorModule.cs"
            {
#line 803 "VectorModule.cs"
#line 803 "VectorModule.cs"
                int csharp2cuda_temp_86 = (first)->count;
#line 803 "VectorModule.cs"
                float* csharp2cuda_temp_87 = &((result)[csharp2cuda_temp_86]);
#line 803 "VectorModule.cs"
                float csharp2cuda_temp_88 = (second)->scalar_value;
                (*(csharp2cuda_temp_87) = csharp2cuda_temp_88);
#line 804 "VectorModule.cs"
#line 804 "VectorModule.cs"
                float csharp2cuda_temp_89 = (second)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_89))))
                {
#line 804 "VectorModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 806 "VectorModule.cs"
            break;
#line 807 "VectorModule.cs"
        case 4:
        case 5:
#line 809 "VectorModule.cs"
#line 809 "VectorModule.cs"
            bool csharp2cuda_temp_90;
#line 809 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 810 "VectorModule.cs"
                int csharp2cuda_temp_91 = (first)->count;
#line 810 "VectorModule.cs"
                float* csharp2cuda_temp_92 = &((output)->scalar_value);
#line 810 "VectorModule.cs"
                bool csharp2cuda_temp_93 = mathblocks_vector_arg_extreme_value(a, csharp2cuda_temp_91, ((opcode) == (4)), csharp2cuda_temp_92);
#line 809 "VectorModule.cs"
                csharp2cuda_temp_90 = (!(csharp2cuda_temp_93));
            }
            else
            {
#line 809 "VectorModule.cs"
                csharp2cuda_temp_90 = false;
            }
            if (csharp2cuda_temp_90)
            {
#line 811 "VectorModule.cs"
#line 811 "VectorModule.cs"
                int* csharp2cuda_temp_94 = &((output)->valid);
                (*(csharp2cuda_temp_94) = 0);
            }
#line 812 "VectorModule.cs"
            break;
#line 813 "VectorModule.cs"
        case 6:
#line 814 "VectorModule.cs"
#line 814 "VectorModule.cs"
            int csharp2cuda_temp_95 = (first)->count;
#line 814 "VectorModule.cs"
            int csharp2cuda_temp_96 = (second)->count;
#line 814 "VectorModule.cs"
            bool csharp2cuda_temp_97 = mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_95, csharp2cuda_temp_96), thread);
            if ((!(csharp2cuda_temp_97)))
            {
#line 815 "VectorModule.cs"
                break;
            }
#line 816 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 817 "VectorModule.cs"
            {
#line 817 "VectorModule.cs"
                bool csharp2cuda_temp_98 = (output)->valid;
#line 817 "VectorModule.cs"
                int csharp2cuda_temp_99;
#line 817 "VectorModule.cs"
                if (csharp2cuda_temp_98)
                {
#line 817 "VectorModule.cs"
                    csharp2cuda_temp_99 = row;
                }
                else
                {
#line 817 "VectorModule.cs"
                    csharp2cuda_temp_99 = 2147483647;
                }
#line 817 "VectorModule.cs"
                int index = csharp2cuda_temp_99;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 818 "VectorModule.cs"
                    {
#line 819 "VectorModule.cs"
#line 819 "VectorModule.cs"
                        float* csharp2cuda_temp_102 = &((result)[index]);
#line 819 "VectorModule.cs"
                        float csharp2cuda_temp_103 = (a)[index];
                        (*(csharp2cuda_temp_102) = csharp2cuda_temp_103);
#line 820 "VectorModule.cs"
#line 820 "VectorModule.cs"
                        float csharp2cuda_temp_104 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_104))))
                        {
#line 820 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 817 "VectorModule.cs"
                    int* csharp2cuda_temp_100 = &(index);
#line 817 "VectorModule.cs"
                    int csharp2cuda_temp_101 = *(csharp2cuda_temp_100);
                    (*(csharp2cuda_temp_100) = csharp2cuda_i32_add(csharp2cuda_temp_101, threads));
                }
            }
#line 822 "VectorModule.cs"
            {
#line 822 "VectorModule.cs"
                bool csharp2cuda_temp_105 = (output)->valid;
#line 822 "VectorModule.cs"
                int csharp2cuda_temp_106;
#line 822 "VectorModule.cs"
                if (csharp2cuda_temp_105)
                {
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_106 = row;
                }
                else
                {
#line 822 "VectorModule.cs"
                    csharp2cuda_temp_106 = 2147483647;
                }
#line 822 "VectorModule.cs"
                int index = csharp2cuda_temp_106;
                while (true)
                {
                    if (!(((index) < (second_count))))
                        break;
#line 823 "VectorModule.cs"
                    {
#line 824 "VectorModule.cs"
#line 824 "VectorModule.cs"
                        float* csharp2cuda_temp_109 = &((result)[csharp2cuda_i32_add(first_count, index)]);
#line 824 "VectorModule.cs"
                        float csharp2cuda_temp_110 = (b)[index];
                        (*(csharp2cuda_temp_109) = csharp2cuda_temp_110);
#line 825 "VectorModule.cs"
#line 825 "VectorModule.cs"
                        float csharp2cuda_temp_111 = (b)[index];
                        if ((!(isfinite(csharp2cuda_temp_111))))
                        {
#line 825 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 822 "VectorModule.cs"
                    int* csharp2cuda_temp_107 = &(index);
#line 822 "VectorModule.cs"
                    int csharp2cuda_temp_108 = *(csharp2cuda_temp_107);
                    (*(csharp2cuda_temp_107) = csharp2cuda_i32_add(csharp2cuda_temp_108, threads));
                }
            }
#line 827 "VectorModule.cs"
            break;
#line 828 "VectorModule.cs"
        case 7:
#line 829 "VectorModule.cs"
#line 829 "VectorModule.cs"
            int csharp2cuda_temp_112 = (first)->count;
#line 829 "VectorModule.cs"
            bool csharp2cuda_temp_113 = mathblocks_set_vector_shape(output, csharp2cuda_temp_112, thread);
            if ((!(csharp2cuda_temp_113)))
            {
#line 830 "VectorModule.cs"
                break;
            }
#line 831 "VectorModule.cs"
            if (((thread) == (0)))
#line 832 "VectorModule.cs"
            {
#line 833 "VectorModule.cs"
                float product = 1.0f;
#line 834 "VectorModule.cs"
                {
#line 834 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 834 "VectorModule.cs"
                        bool csharp2cuda_temp_115 = (output)->valid;
#line 834 "VectorModule.cs"
                        bool csharp2cuda_temp_116;
#line 834 "VectorModule.cs"
                        if (csharp2cuda_temp_115)
                        {
#line 834 "VectorModule.cs"
                            int csharp2cuda_temp_117 = (first)->count;
#line 834 "VectorModule.cs"
                            csharp2cuda_temp_116 = ((index) < (csharp2cuda_temp_117));
                        }
                        else
                        {
#line 834 "VectorModule.cs"
                            csharp2cuda_temp_116 = false;
                        }
                        if (!(csharp2cuda_temp_116))
                            break;
#line 835 "VectorModule.cs"
                        {
#line 836 "VectorModule.cs"
#line 836 "VectorModule.cs"
                            float* csharp2cuda_temp_118 = &(product);
#line 836 "VectorModule.cs"
                            float csharp2cuda_temp_119 = *(csharp2cuda_temp_118);
#line 836 "VectorModule.cs"
                            float csharp2cuda_temp_120 = (a)[index];
                            (*(csharp2cuda_temp_118) = __fmul_rn(csharp2cuda_temp_119, csharp2cuda_temp_120));
#line 837 "VectorModule.cs"
#line 837 "VectorModule.cs"
                            float* csharp2cuda_temp_121 = &((result)[index]);
                            (*(csharp2cuda_temp_121) = product);
#line 838 "VectorModule.cs"
                            if ((!(isfinite(product))))
                            {
#line 838 "VectorModule.cs"
#line 838 "VectorModule.cs"
                                int* csharp2cuda_temp_122 = &((output)->valid);
                                (*(csharp2cuda_temp_122) = 0);
                            }
                        }
#line 834 "VectorModule.cs"
                        int* csharp2cuda_temp_114 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_114));
                    }
                }
            }
#line 841 "VectorModule.cs"
            break;
#line 842 "VectorModule.cs"
        case 8:
#line 843 "VectorModule.cs"
#line 843 "VectorModule.cs"
            int csharp2cuda_temp_123 = (first)->count;
#line 843 "VectorModule.cs"
            bool csharp2cuda_temp_124 = mathblocks_set_vector_shape(output, csharp2cuda_temp_123, thread);
            if ((!(csharp2cuda_temp_124)))
            {
#line 844 "VectorModule.cs"
                break;
            }
#line 845 "VectorModule.cs"
            if (((thread) == (0)))
#line 846 "VectorModule.cs"
            {
#line 847 "VectorModule.cs"
                float sum = 0.0f;
#line 848 "VectorModule.cs"
                {
#line 848 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 848 "VectorModule.cs"
                        bool csharp2cuda_temp_126 = (output)->valid;
#line 848 "VectorModule.cs"
                        bool csharp2cuda_temp_127;
#line 848 "VectorModule.cs"
                        if (csharp2cuda_temp_126)
                        {
#line 848 "VectorModule.cs"
                            int csharp2cuda_temp_128 = (first)->count;
#line 848 "VectorModule.cs"
                            csharp2cuda_temp_127 = ((index) < (csharp2cuda_temp_128));
                        }
                        else
                        {
#line 848 "VectorModule.cs"
                            csharp2cuda_temp_127 = false;
                        }
                        if (!(csharp2cuda_temp_127))
                            break;
#line 849 "VectorModule.cs"
                        {
#line 850 "VectorModule.cs"
#line 850 "VectorModule.cs"
                            float* csharp2cuda_temp_129 = &(sum);
#line 850 "VectorModule.cs"
                            float csharp2cuda_temp_130 = *(csharp2cuda_temp_129);
#line 850 "VectorModule.cs"
                            float csharp2cuda_temp_131 = (a)[index];
                            (*(csharp2cuda_temp_129) = __fadd_rn(csharp2cuda_temp_130, csharp2cuda_temp_131));
#line 851 "VectorModule.cs"
#line 851 "VectorModule.cs"
                            float* csharp2cuda_temp_132 = &((result)[index]);
                            (*(csharp2cuda_temp_132) = sum);
#line 852 "VectorModule.cs"
                            if ((!(isfinite(sum))))
                            {
#line 852 "VectorModule.cs"
#line 852 "VectorModule.cs"
                                int* csharp2cuda_temp_133 = &((output)->valid);
                                (*(csharp2cuda_temp_133) = 0);
                            }
                        }
#line 848 "VectorModule.cs"
                        int* csharp2cuda_temp_125 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_125));
                    }
                }
            }
#line 855 "VectorModule.cs"
            break;
#line 856 "VectorModule.cs"
        case 10:
#line 857 "VectorModule.cs"
            if (((thread) == (0)))
#line 858 "VectorModule.cs"
            {
#line 859 "VectorModule.cs"
#line 859 "VectorModule.cs"
                int csharp2cuda_temp_134 = (first)->count;
#line 859 "VectorModule.cs"
                int csharp2cuda_temp_135 = (second)->count;
                if (((csharp2cuda_temp_134) != (csharp2cuda_temp_135)))
                {
#line 859 "VectorModule.cs"
#line 859 "VectorModule.cs"
                    int* csharp2cuda_temp_136 = &((output)->valid);
                    (*(csharp2cuda_temp_136) = 0);
                }
                else
#line 861 "VectorModule.cs"
                {
#line 862 "VectorModule.cs"
#line 862 "VectorModule.cs"
                    float* csharp2cuda_temp_137 = &((output)->scalar_value);
#line 862 "VectorModule.cs"
                    int csharp2cuda_temp_138 = (first)->count;
#line 862 "VectorModule.cs"
                    float csharp2cuda_temp_139 = mathblocks_compensated_product_sum(a, b, csharp2cuda_temp_138);
                    (*(csharp2cuda_temp_137) = csharp2cuda_temp_139);
#line 863 "VectorModule.cs"
#line 863 "VectorModule.cs"
                    float csharp2cuda_temp_140 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_140))))
                    {
#line 863 "VectorModule.cs"
#line 863 "VectorModule.cs"
                        int* csharp2cuda_temp_141 = &((output)->valid);
                        (*(csharp2cuda_temp_141) = 0);
                    }
                }
            }
#line 866 "VectorModule.cs"
            break;
#line 867 "VectorModule.cs"
        case 11:
        case 15:
        case 20:
#line 870 "VectorModule.cs"
#line 870 "VectorModule.cs"
            int csharp2cuda_temp_142 = (first)->count;
#line 870 "VectorModule.cs"
            bool csharp2cuda_temp_143 = mathblocks_set_vector_shape(output, csharp2cuda_temp_142, thread);
            if ((!(csharp2cuda_temp_143)))
            {
#line 871 "VectorModule.cs"
                break;
            }
#line 872 "VectorModule.cs"
            if (((thread) == (0)))
#line 873 "VectorModule.cs"
            {
#line 874 "VectorModule.cs"
#line 874 "VectorModule.cs"
                int csharp2cuda_temp_144 = (first)->count;
#line 874 "VectorModule.cs"
                int csharp2cuda_temp_145 = (second)->count;
                if (((csharp2cuda_temp_144) != (csharp2cuda_temp_145)))
                {
#line 874 "VectorModule.cs"
#line 874 "VectorModule.cs"
                    int* csharp2cuda_temp_146 = &((output)->valid);
                    (*(csharp2cuda_temp_146) = 0);
                }
            }
#line 876 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 877 "VectorModule.cs"
            {
#line 877 "VectorModule.cs"
                bool csharp2cuda_temp_147 = (output)->valid;
#line 877 "VectorModule.cs"
                int csharp2cuda_temp_148;
#line 877 "VectorModule.cs"
                if (csharp2cuda_temp_147)
                {
#line 877 "VectorModule.cs"
                    csharp2cuda_temp_148 = row;
                }
                else
                {
#line 877 "VectorModule.cs"
                    csharp2cuda_temp_148 = 2147483647;
                }
#line 877 "VectorModule.cs"
                int index = csharp2cuda_temp_148;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 878 "VectorModule.cs"
                    {
#line 880 "VectorModule.cs"
#line 880 "VectorModule.cs"
                        float csharp2cuda_temp_151 = (a)[index];
#line 880 "VectorModule.cs"
                        bool csharp2cuda_temp_152;
#line 880 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_151)))))
                        {
#line 880 "VectorModule.cs"
                            float csharp2cuda_temp_153 = (b)[index];
#line 880 "VectorModule.cs"
                            csharp2cuda_temp_152 = (!(isfinite(csharp2cuda_temp_153)));
                        }
                        else
                        {
#line 880 "VectorModule.cs"
                            csharp2cuda_temp_152 = true;
                        }
                        if (csharp2cuda_temp_152)
                        {
#line 880 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 881 "VectorModule.cs"
#line 881 "VectorModule.cs"
                        int* csharp2cuda_temp_154 = &((boolean_result)[index]);
#line 881 "VectorModule.cs"
                        bool csharp2cuda_temp_155;
#line 881 "VectorModule.cs"
                        if (((opcode) == (11)))
                        {
#line 881 "VectorModule.cs"
                            float csharp2cuda_temp_156 = (a)[index];
#line 881 "VectorModule.cs"
                            float csharp2cuda_temp_157 = (b)[index];
#line 881 "VectorModule.cs"
                            csharp2cuda_temp_155 = ((csharp2cuda_temp_156) == (csharp2cuda_temp_157));
                        }
                        else
                        {
#line 882 "VectorModule.cs"
                            bool csharp2cuda_temp_158;
#line 882 "VectorModule.cs"
                            if (((opcode) == (15)))
                            {
#line 882 "VectorModule.cs"
                                float csharp2cuda_temp_159 = (a)[index];
#line 882 "VectorModule.cs"
                                float csharp2cuda_temp_160 = (b)[index];
#line 882 "VectorModule.cs"
                                csharp2cuda_temp_158 = ((csharp2cuda_temp_159) > (csharp2cuda_temp_160));
                            }
                            else
                            {
#line 883 "VectorModule.cs"
                                float csharp2cuda_temp_161 = (a)[index];
#line 883 "VectorModule.cs"
                                float csharp2cuda_temp_162 = (b)[index];
#line 882 "VectorModule.cs"
                                csharp2cuda_temp_158 = ((csharp2cuda_temp_161) < (csharp2cuda_temp_162));
                            }
#line 881 "VectorModule.cs"
                            csharp2cuda_temp_155 = csharp2cuda_temp_158;
                        }
                        (*(csharp2cuda_temp_154) = csharp2cuda_temp_155);
                    }
#line 877 "VectorModule.cs"
                    int* csharp2cuda_temp_149 = &(index);
#line 877 "VectorModule.cs"
                    int csharp2cuda_temp_150 = *(csharp2cuda_temp_149);
                    (*(csharp2cuda_temp_149) = csharp2cuda_i32_add(csharp2cuda_temp_150, threads));
                }
            }
#line 885 "VectorModule.cs"
            break;
#line 886 "VectorModule.cs"
        case 12:
        case 27:
        case 44:
#line 889 "VectorModule.cs"
#line 889 "VectorModule.cs"
            int csharp2cuda_temp_163 = (first)->count;
#line 889 "VectorModule.cs"
            bool csharp2cuda_temp_164 = mathblocks_set_vector_shape(output, csharp2cuda_temp_163, thread);
            if ((!(csharp2cuda_temp_164)))
            {
#line 890 "VectorModule.cs"
                break;
            }
#line 891 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 892 "VectorModule.cs"
            {
#line 892 "VectorModule.cs"
                bool csharp2cuda_temp_165 = (output)->valid;
#line 892 "VectorModule.cs"
                int csharp2cuda_temp_166;
#line 892 "VectorModule.cs"
                if (csharp2cuda_temp_165)
                {
#line 892 "VectorModule.cs"
                    csharp2cuda_temp_166 = row;
                }
                else
                {
#line 892 "VectorModule.cs"
                    csharp2cuda_temp_166 = 2147483647;
                }
#line 892 "VectorModule.cs"
                int index = csharp2cuda_temp_166;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 893 "VectorModule.cs"
                    {
#line 894 "VectorModule.cs"
                        float csharp2cuda_temp_169;
#line 894 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 894 "VectorModule.cs"
                            float csharp2cuda_temp_170 = (a)[index];
#line 894 "VectorModule.cs"
                            csharp2cuda_temp_169 = mathblocks_exponential(csharp2cuda_temp_170);
                        }
                        else
                        {
#line 895 "VectorModule.cs"
                            float csharp2cuda_temp_171;
#line 895 "VectorModule.cs"
                            if (((opcode) == (27)))
                            {
#line 895 "VectorModule.cs"
                                float csharp2cuda_temp_172 = (a)[index];
#line 895 "VectorModule.cs"
                                csharp2cuda_temp_171 = mathblocks_natural_logarithm(csharp2cuda_temp_172);
                            }
                            else
                            {
#line 896 "VectorModule.cs"
                                float csharp2cuda_temp_173 = (a)[index];
#line 895 "VectorModule.cs"
                                csharp2cuda_temp_171 = mathblocks_square_root(csharp2cuda_temp_173);
                            }
#line 894 "VectorModule.cs"
                            csharp2cuda_temp_169 = csharp2cuda_temp_171;
                        }
#line 894 "VectorModule.cs"
                        float value = csharp2cuda_temp_169;
#line 897 "VectorModule.cs"
#line 897 "VectorModule.cs"
                        float* csharp2cuda_temp_174 = &((result)[index]);
                        (*(csharp2cuda_temp_174) = value);
#line 898 "VectorModule.cs"
#line 898 "VectorModule.cs"
                        bool csharp2cuda_temp_175;
#line 898 "VectorModule.cs"
                        if (((opcode) == (12)))
                        {
#line 898 "VectorModule.cs"
                            float csharp2cuda_temp_176 = (a)[index];
#line 898 "VectorModule.cs"
                            csharp2cuda_temp_175 = (!(isfinite(csharp2cuda_temp_176)));
                        }
                        else
                        {
#line 898 "VectorModule.cs"
                            csharp2cuda_temp_175 = false;
                        }
#line 898 "VectorModule.cs"
                        bool csharp2cuda_temp_177;
#line 898 "VectorModule.cs"
                        if (!(csharp2cuda_temp_175))
                        {
#line 898 "VectorModule.cs"
                            csharp2cuda_temp_177 = (!(isfinite(value)));
                        }
                        else
                        {
#line 898 "VectorModule.cs"
                            csharp2cuda_temp_177 = true;
                        }
                        if (csharp2cuda_temp_177)
                        {
#line 898 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 892 "VectorModule.cs"
                    int* csharp2cuda_temp_167 = &(index);
#line 892 "VectorModule.cs"
                    int csharp2cuda_temp_168 = *(csharp2cuda_temp_167);
                    (*(csharp2cuda_temp_167) = csharp2cuda_i32_add(csharp2cuda_temp_168, threads));
                }
            }
#line 900 "VectorModule.cs"
            break;
#line 901 "VectorModule.cs"
        case 13:
#line 902 "VectorModule.cs"
#line 902 "VectorModule.cs"
            int csharp2cuda_temp_178 = (second)->count;
#line 902 "VectorModule.cs"
            bool csharp2cuda_temp_179 = mathblocks_set_vector_shape(output, csharp2cuda_temp_178, thread);
            if ((!(csharp2cuda_temp_179)))
            {
#line 903 "VectorModule.cs"
                break;
            }
#line 904 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 905 "VectorModule.cs"
            {
#line 905 "VectorModule.cs"
                bool csharp2cuda_temp_180 = (output)->valid;
#line 905 "VectorModule.cs"
                int csharp2cuda_temp_181;
#line 905 "VectorModule.cs"
                if (csharp2cuda_temp_180)
                {
#line 905 "VectorModule.cs"
                    csharp2cuda_temp_181 = row;
                }
                else
                {
#line 905 "VectorModule.cs"
                    csharp2cuda_temp_181 = 2147483647;
                }
#line 905 "VectorModule.cs"
                int index = csharp2cuda_temp_181;
                while (true)
                {
                    if (!(((index) < (second_count))))
                        break;
#line 906 "VectorModule.cs"
                    {
#line 907 "VectorModule.cs"
                        int source_index = 0;
#line 908 "VectorModule.cs"
#line 908 "VectorModule.cs"
                        float csharp2cuda_temp_184 = (b)[index];
#line 908 "VectorModule.cs"
                        int* csharp2cuda_temp_185 = &(source_index);
#line 908 "VectorModule.cs"
                        bool csharp2cuda_temp_186 = mathblocks_nonnegative_integer(csharp2cuda_temp_184, csharp2cuda_temp_185);
#line 908 "VectorModule.cs"
                        bool csharp2cuda_temp_187;
#line 908 "VectorModule.cs"
                        if (!((!(csharp2cuda_temp_186))))
                        {
#line 908 "VectorModule.cs"
                            csharp2cuda_temp_187 = ((source_index) >= (first_count));
                        }
                        else
                        {
#line 908 "VectorModule.cs"
                            csharp2cuda_temp_187 = true;
                        }
                        if (csharp2cuda_temp_187)
                        {
#line 909 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                        else
                        {
#line 911 "VectorModule.cs"
#line 911 "VectorModule.cs"
                            float* csharp2cuda_temp_188 = &((result)[index]);
#line 911 "VectorModule.cs"
                            float csharp2cuda_temp_189 = (a)[source_index];
                            (*(csharp2cuda_temp_188) = csharp2cuda_temp_189);
                        }
                    }
#line 905 "VectorModule.cs"
                    int* csharp2cuda_temp_182 = &(index);
#line 905 "VectorModule.cs"
                    int csharp2cuda_temp_183 = *(csharp2cuda_temp_182);
                    (*(csharp2cuda_temp_182) = csharp2cuda_i32_add(csharp2cuda_temp_183, threads));
                }
            }
#line 914 "VectorModule.cs"
            {
#line 914 "VectorModule.cs"
                bool csharp2cuda_temp_190 = (output)->valid;
#line 914 "VectorModule.cs"
                int csharp2cuda_temp_191;
#line 914 "VectorModule.cs"
                if (csharp2cuda_temp_190)
                {
#line 914 "VectorModule.cs"
                    csharp2cuda_temp_191 = row;
                }
                else
                {
#line 914 "VectorModule.cs"
                    csharp2cuda_temp_191 = 2147483647;
                }
#line 914 "VectorModule.cs"
                int index = csharp2cuda_temp_191;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 915 "VectorModule.cs"
#line 915 "VectorModule.cs"
                    float csharp2cuda_temp_194 = (a)[index];
                    if ((!(isfinite(csharp2cuda_temp_194))))
                    {
#line 915 "VectorModule.cs"
                        atomicExch(&((output)->valid), 0);
                    }
#line 914 "VectorModule.cs"
                    int* csharp2cuda_temp_192 = &(index);
#line 914 "VectorModule.cs"
                    int csharp2cuda_temp_193 = *(csharp2cuda_temp_192);
                    (*(csharp2cuda_temp_192) = csharp2cuda_i32_add(csharp2cuda_temp_193, threads));
                }
            }
#line 916 "VectorModule.cs"
            break;
#line 917 "VectorModule.cs"
        case 14:
#line 918 "VectorModule.cs"
#line 918 "VectorModule.cs"
            bool csharp2cuda_temp_195;
#line 918 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 919 "VectorModule.cs"
                unsigned long long csharp2cuda_temp_196 = (output)->scratch_pointer;
#line 919 "VectorModule.cs"
                bool csharp2cuda_temp_197;
#line 919 "VectorModule.cs"
                if (!(((csharp2cuda_temp_196) == (((unsigned long long)(0))))))
                {
#line 920 "VectorModule.cs"
                    int csharp2cuda_temp_198 = (first)->count;
#line 920 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_199 = (output)->scratch_pointer;
#line 920 "VectorModule.cs"
                    float* csharp2cuda_temp_200 = &((output)->scalar_value);
#line 920 "VectorModule.cs"
                    bool csharp2cuda_temp_201 = mathblocks_vector_geometric_mean_value(a, csharp2cuda_temp_198, ((float*)(csharp2cuda_temp_199)), csharp2cuda_temp_200);
#line 919 "VectorModule.cs"
                    csharp2cuda_temp_197 = (!(csharp2cuda_temp_201));
                }
                else
                {
#line 919 "VectorModule.cs"
                    csharp2cuda_temp_197 = true;
                }
#line 918 "VectorModule.cs"
                csharp2cuda_temp_195 = csharp2cuda_temp_197;
            }
            else
            {
#line 918 "VectorModule.cs"
                csharp2cuda_temp_195 = false;
            }
            if (csharp2cuda_temp_195)
            {
#line 921 "VectorModule.cs"
#line 921 "VectorModule.cs"
                int* csharp2cuda_temp_202 = &((output)->valid);
                (*(csharp2cuda_temp_202) = 0);
            }
#line 922 "VectorModule.cs"
            break;
#line 923 "VectorModule.cs"
        case 16:
#line 924 "VectorModule.cs"
            if (((thread) == (0)))
#line 925 "VectorModule.cs"
            {
#line 926 "VectorModule.cs"
                int index = 0;
#line 927 "VectorModule.cs"
#line 927 "VectorModule.cs"
                float csharp2cuda_temp_203 = (second)->scalar_value;
#line 927 "VectorModule.cs"
                int* csharp2cuda_temp_204 = &(index);
#line 927 "VectorModule.cs"
                bool csharp2cuda_temp_205 = mathblocks_nonnegative_integer(csharp2cuda_temp_203, csharp2cuda_temp_204);
#line 927 "VectorModule.cs"
                bool csharp2cuda_temp_206;
#line 927 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_205))))
                {
#line 927 "VectorModule.cs"
                    int csharp2cuda_temp_207 = (first)->count;
#line 927 "VectorModule.cs"
                    csharp2cuda_temp_206 = ((index) >= (csharp2cuda_temp_207));
                }
                else
                {
#line 927 "VectorModule.cs"
                    csharp2cuda_temp_206 = true;
                }
                if (csharp2cuda_temp_206)
                {
#line 928 "VectorModule.cs"
#line 928 "VectorModule.cs"
                    int* csharp2cuda_temp_208 = &((output)->valid);
                    (*(csharp2cuda_temp_208) = 0);
                }
                else
                {
#line 930 "VectorModule.cs"
#line 930 "VectorModule.cs"
                    float* csharp2cuda_temp_209 = &((output)->scalar_value);
#line 930 "VectorModule.cs"
                    float csharp2cuda_temp_210 = (a)[index];
                    (*(csharp2cuda_temp_209) = csharp2cuda_temp_210);
                }
            }
#line 932 "VectorModule.cs"
            break;
#line 933 "VectorModule.cs"
        case 17:
        case 18:
#line 935 "VectorModule.cs"
            if (((thread) == (0)))
#line 936 "VectorModule.cs"
            {
#line 937 "VectorModule.cs"
                float csharp2cuda_temp_211;
#line 937 "VectorModule.cs"
                if (((opcode) == (17)))
                {
#line 938 "VectorModule.cs"
                    int csharp2cuda_temp_212 = (first)->count;
#line 937 "VectorModule.cs"
                    csharp2cuda_temp_211 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_212);
                }
                else
                {
#line 939 "VectorModule.cs"
                    int csharp2cuda_temp_213 = (first)->count;
#line 937 "VectorModule.cs"
                    csharp2cuda_temp_211 = mathblocks_l2_norm(a, csharp2cuda_temp_213);
                }
#line 937 "VectorModule.cs"
                float norm = csharp2cuda_temp_211;
#line 940 "VectorModule.cs"
#line 940 "VectorModule.cs"
                float* csharp2cuda_temp_214 = &((output)->scalar_value);
                (*(csharp2cuda_temp_214) = norm);
#line 941 "VectorModule.cs"
                if ((!(isfinite(norm))))
                {
#line 941 "VectorModule.cs"
#line 941 "VectorModule.cs"
                    int* csharp2cuda_temp_215 = &((output)->valid);
                    (*(csharp2cuda_temp_215) = 0);
                }
            }
#line 943 "VectorModule.cs"
            break;
#line 944 "VectorModule.cs"
        case 19:
#line 945 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 945 "VectorModule.cs"
#line 945 "VectorModule.cs"
                float* csharp2cuda_temp_216 = &((output)->scalar_value);
#line 945 "VectorModule.cs"
                int csharp2cuda_temp_217 = (first)->count;
                (*(csharp2cuda_temp_216) = ((float)(csharp2cuda_temp_217)));
            }
#line 946 "VectorModule.cs"
            break;
#line 947 "VectorModule.cs"
        case 21:
#line 948 "VectorModule.cs"
            {
#line 949 "VectorModule.cs"
                int count = 0;
#line 950 "VectorModule.cs"
#line 950 "VectorModule.cs"
                float csharp2cuda_temp_218 = (third)->scalar_value;
#line 950 "VectorModule.cs"
                int* csharp2cuda_temp_219 = &(count);
#line 950 "VectorModule.cs"
                bool csharp2cuda_temp_220 = mathblocks_nonnegative_integer(csharp2cuda_temp_218, csharp2cuda_temp_219);
#line 950 "VectorModule.cs"
                bool csharp2cuda_temp_221;
#line 950 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_220))))
                {
#line 950 "VectorModule.cs"
                    csharp2cuda_temp_221 = ((count) <= (0));
                }
                else
                {
#line 950 "VectorModule.cs"
                    csharp2cuda_temp_221 = true;
                }
#line 950 "VectorModule.cs"
                bool csharp2cuda_temp_222;
#line 950 "VectorModule.cs"
                if (!(csharp2cuda_temp_221))
                {
#line 950 "VectorModule.cs"
                    csharp2cuda_temp_222 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 950 "VectorModule.cs"
                    csharp2cuda_temp_222 = true;
                }
                if (csharp2cuda_temp_222)
#line 951 "VectorModule.cs"
                {
#line 952 "VectorModule.cs"
                    if (((thread) == (0)))
                    {
#line 952 "VectorModule.cs"
#line 952 "VectorModule.cs"
                        int* csharp2cuda_temp_223 = &((output)->valid);
                        (*(csharp2cuda_temp_223) = 0);
                    }
#line 953 "VectorModule.cs"
                    break;
                }
#line 955 "VectorModule.cs"
#line 955 "VectorModule.cs"
                bool csharp2cuda_temp_224 = mathblocks_set_vector_shape(output, count, thread);
                if ((!(csharp2cuda_temp_224)))
                {
#line 956 "VectorModule.cs"
                    break;
                }
#line 957 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 958 "VectorModule.cs"
                if ((output)->valid)
#line 959 "VectorModule.cs"
                {
#line 960 "VectorModule.cs"
                    float start = (first)->scalar_value;
#line 961 "VectorModule.cs"
                    float end = (second)->scalar_value;
#line 962 "VectorModule.cs"
                    int csharp2cuda_temp_225 = (output)->count;
#line 962 "VectorModule.cs"
                    float csharp2cuda_temp_226;
#line 962 "VectorModule.cs"
                    if (((csharp2cuda_temp_225) == (1)))
                    {
#line 962 "VectorModule.cs"
                        csharp2cuda_temp_226 = 0.0f;
                    }
                    else
                    {
#line 962 "VectorModule.cs"
                        int csharp2cuda_temp_227 = (output)->count;
#line 962 "VectorModule.cs"
                        csharp2cuda_temp_226 = __fdiv_rn(__fsub_rn(end, start), ((float)(csharp2cuda_i32_sub(csharp2cuda_temp_227, 1))));
                    }
#line 962 "VectorModule.cs"
                    float step = csharp2cuda_temp_226;
#line 963 "VectorModule.cs"
                    {
#line 963 "VectorModule.cs"
                        int index = row;
                        while (true)
                        {
#line 963 "VectorModule.cs"
                            int csharp2cuda_temp_230 = (output)->count;
                            if (!(((index) < (csharp2cuda_temp_230))))
                                break;
#line 964 "VectorModule.cs"
                            {
#line 966 "VectorModule.cs"
#line 966 "VectorModule.cs"
                                float* csharp2cuda_temp_231 = &((result)[index]);
#line 966 "VectorModule.cs"
                                int csharp2cuda_temp_232 = (output)->count;
#line 966 "VectorModule.cs"
                                float csharp2cuda_temp_233;
#line 966 "VectorModule.cs"
                                if (((csharp2cuda_temp_232) == (1)))
                                {
#line 966 "VectorModule.cs"
                                    csharp2cuda_temp_233 = start;
                                }
                                else
                                {
#line 966 "VectorModule.cs"
                                    int csharp2cuda_temp_234 = (output)->count;
#line 966 "VectorModule.cs"
                                    float csharp2cuda_temp_235;
#line 966 "VectorModule.cs"
                                    if (((index) == (csharp2cuda_i32_sub(csharp2cuda_temp_234, 1))))
                                    {
#line 966 "VectorModule.cs"
                                        csharp2cuda_temp_235 = end;
                                    }
                                    else
                                    {
#line 966 "VectorModule.cs"
                                        csharp2cuda_temp_235 = __fadd_rn(start, __fmul_rn(step, ((float)(index))));
                                    }
#line 966 "VectorModule.cs"
                                    csharp2cuda_temp_233 = csharp2cuda_temp_235;
                                }
                                (*(csharp2cuda_temp_231) = csharp2cuda_temp_233);
#line 967 "VectorModule.cs"
#line 967 "VectorModule.cs"
                                float csharp2cuda_temp_236 = (result)[index];
                                if ((!(isfinite(csharp2cuda_temp_236))))
                                {
#line 967 "VectorModule.cs"
                                    atomicExch(&((output)->valid), 0);
                                }
                            }
#line 963 "VectorModule.cs"
                            int* csharp2cuda_temp_228 = &(index);
#line 963 "VectorModule.cs"
                            int csharp2cuda_temp_229 = *(csharp2cuda_temp_228);
                            (*(csharp2cuda_temp_228) = csharp2cuda_i32_add(csharp2cuda_temp_229, threads));
                        }
                    }
                }
#line 970 "VectorModule.cs"
                break;
            }
#line 972 "VectorModule.cs"
        case 22:
        case 25:
#line 974 "VectorModule.cs"
            if (((thread) == (0)))
#line 975 "VectorModule.cs"
            {
#line 976 "VectorModule.cs"
#line 976 "VectorModule.cs"
                int csharp2cuda_temp_237 = (first)->count;
                if (((csharp2cuda_temp_237) <= (0)))
#line 977 "VectorModule.cs"
                {
#line 978 "VectorModule.cs"
#line 978 "VectorModule.cs"
                    int* csharp2cuda_temp_238 = &((output)->valid);
                    (*(csharp2cuda_temp_238) = 0);
#line 979 "VectorModule.cs"
                    break;
                }
#line 981 "VectorModule.cs"
                float selected = (a)[0];
#line 982 "VectorModule.cs"
                {
#line 982 "VectorModule.cs"
                    int index = 1;
                    while (true)
                    {
#line 982 "VectorModule.cs"
                        int csharp2cuda_temp_240 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_240))))
                            break;
#line 983 "VectorModule.cs"
#line 983 "VectorModule.cs"
                        float* csharp2cuda_temp_241 = &(selected);
#line 983 "VectorModule.cs"
                        float csharp2cuda_temp_242;
#line 983 "VectorModule.cs"
                        if (((opcode) == (22)))
                        {
#line 984 "VectorModule.cs"
                            float csharp2cuda_temp_243 = (a)[index];
#line 983 "VectorModule.cs"
                            csharp2cuda_temp_242 = mathblocks_maximum(selected, csharp2cuda_temp_243);
                        }
                        else
                        {
#line 985 "VectorModule.cs"
                            float csharp2cuda_temp_244 = (a)[index];
#line 983 "VectorModule.cs"
                            csharp2cuda_temp_242 = mathblocks_minimum(selected, csharp2cuda_temp_244);
                        }
                        (*(csharp2cuda_temp_241) = csharp2cuda_temp_242);
#line 982 "VectorModule.cs"
                        int* csharp2cuda_temp_239 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_239));
                    }
                }
#line 986 "VectorModule.cs"
#line 986 "VectorModule.cs"
                float* csharp2cuda_temp_245 = &((output)->scalar_value);
                (*(csharp2cuda_temp_245) = selected);
            }
#line 988 "VectorModule.cs"
            break;
#line 989 "VectorModule.cs"
        case 23:
        case 48:
#line 991 "VectorModule.cs"
            if (((thread) == (0)))
#line 992 "VectorModule.cs"
            {
#line 993 "VectorModule.cs"
                int csharp2cuda_temp_246 = (first)->count;
#line 993 "VectorModule.cs"
                float sum = mathblocks_compensated_sum(a, csharp2cuda_temp_246);
#line 994 "VectorModule.cs"
#line 994 "VectorModule.cs"
                float* csharp2cuda_temp_247 = &((output)->scalar_value);
#line 994 "VectorModule.cs"
                float csharp2cuda_temp_248;
#line 994 "VectorModule.cs"
                if (((opcode) == (23)))
                {
#line 994 "VectorModule.cs"
                    int csharp2cuda_temp_249 = (first)->count;
#line 994 "VectorModule.cs"
                    csharp2cuda_temp_248 = __fdiv_rn(sum, ((float)(csharp2cuda_temp_249)));
                }
                else
                {
#line 994 "VectorModule.cs"
                    csharp2cuda_temp_248 = sum;
                }
                (*(csharp2cuda_temp_247) = csharp2cuda_temp_248);
#line 995 "VectorModule.cs"
#line 995 "VectorModule.cs"
                float csharp2cuda_temp_250 = (output)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_250))))
                {
#line 995 "VectorModule.cs"
#line 995 "VectorModule.cs"
                    int* csharp2cuda_temp_251 = &((output)->valid);
                    (*(csharp2cuda_temp_251) = 0);
                }
            }
#line 997 "VectorModule.cs"
            break;
#line 998 "VectorModule.cs"
        case 24:
        case 35:
#line 1000 "VectorModule.cs"
            if (((thread) == (0)))
#line 1001 "VectorModule.cs"
            {
#line 1002 "VectorModule.cs"
                float csharp2cuda_temp_252;
#line 1002 "VectorModule.cs"
                if (((opcode) == (24)))
                {
#line 1002 "VectorModule.cs"
                    csharp2cuda_temp_252 = 0.5f;
                }
                else
                {
#line 1002 "VectorModule.cs"
                    csharp2cuda_temp_252 = (second)->scalar_value;
                }
#line 1002 "VectorModule.cs"
                float probability = csharp2cuda_temp_252;
#line 1003 "VectorModule.cs"
#line 1003 "VectorModule.cs"
                int csharp2cuda_temp_253 = (first)->count;
#line 1003 "VectorModule.cs"
                bool csharp2cuda_temp_254;
#line 1003 "VectorModule.cs"
                if (!(((csharp2cuda_temp_253) <= (0))))
                {
#line 1003 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_255 = (output)->scratch_pointer;
#line 1003 "VectorModule.cs"
                    csharp2cuda_temp_254 = ((csharp2cuda_temp_255) == (((unsigned long long)(0))));
                }
                else
                {
#line 1003 "VectorModule.cs"
                    csharp2cuda_temp_254 = true;
                }
#line 1003 "VectorModule.cs"
                bool csharp2cuda_temp_256;
#line 1003 "VectorModule.cs"
                if (!(csharp2cuda_temp_254))
                {
#line 1003 "VectorModule.cs"
                    csharp2cuda_temp_256 = ((probability) < (0.0f));
                }
                else
                {
#line 1003 "VectorModule.cs"
                    csharp2cuda_temp_256 = true;
                }
#line 1003 "VectorModule.cs"
                bool csharp2cuda_temp_257;
#line 1003 "VectorModule.cs"
                if (!(csharp2cuda_temp_256))
                {
#line 1003 "VectorModule.cs"
                    csharp2cuda_temp_257 = ((probability) > (1.0f));
                }
                else
                {
#line 1003 "VectorModule.cs"
                    csharp2cuda_temp_257 = true;
                }
                if (csharp2cuda_temp_257)
                {
#line 1005 "VectorModule.cs"
#line 1005 "VectorModule.cs"
                    int* csharp2cuda_temp_258 = &((output)->valid);
                    (*(csharp2cuda_temp_258) = 0);
                }
                else
#line 1007 "VectorModule.cs"
                {
#line 1008 "VectorModule.cs"
#line 1008 "VectorModule.cs"
                    float* csharp2cuda_temp_259 = &((output)->scalar_value);
#line 1008 "VectorModule.cs"
                    float csharp2cuda_temp_260 = mathblocks_quantile(first, output, probability);
                    (*(csharp2cuda_temp_259) = csharp2cuda_temp_260);
#line 1009 "VectorModule.cs"
#line 1009 "VectorModule.cs"
                    float csharp2cuda_temp_261 = (output)->scalar_value;
                    if ((!(isfinite(csharp2cuda_temp_261))))
                    {
#line 1009 "VectorModule.cs"
#line 1009 "VectorModule.cs"
                        int* csharp2cuda_temp_262 = &((output)->valid);
                        (*(csharp2cuda_temp_262) = 0);
                    }
                }
            }
#line 1012 "VectorModule.cs"
            break;
#line 1013 "VectorModule.cs"
        case 28:
        case 29:
#line 1015 "VectorModule.cs"
#line 1015 "VectorModule.cs"
            int csharp2cuda_temp_263 = (first)->count;
#line 1015 "VectorModule.cs"
            bool csharp2cuda_temp_264 = mathblocks_set_vector_shape(output, csharp2cuda_temp_263, thread);
            if ((!(csharp2cuda_temp_264)))
            {
#line 1016 "VectorModule.cs"
                break;
            }
#line 1017 "VectorModule.cs"
            if (((thread) == (0)))
#line 1018 "VectorModule.cs"
            {
#line 1019 "VectorModule.cs"
#line 1019 "VectorModule.cs"
                float* csharp2cuda_temp_265 = &((output)->scalar_value);
#line 1019 "VectorModule.cs"
                float csharp2cuda_temp_266;
#line 1019 "VectorModule.cs"
                if (((opcode) == (28)))
                {
#line 1020 "VectorModule.cs"
                    int csharp2cuda_temp_267 = (first)->count;
#line 1019 "VectorModule.cs"
                    csharp2cuda_temp_266 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_267);
                }
                else
                {
#line 1021 "VectorModule.cs"
                    int csharp2cuda_temp_268 = (first)->count;
#line 1019 "VectorModule.cs"
                    csharp2cuda_temp_266 = mathblocks_l2_norm(a, csharp2cuda_temp_268);
                }
                (*(csharp2cuda_temp_265) = csharp2cuda_temp_266);
            }
#line 1026 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1027 "VectorModule.cs"
            float norm_value = (output)->scalar_value;
#line 1028 "VectorModule.cs"
            {
#line 1028 "VectorModule.cs"
                bool csharp2cuda_temp_269 = (output)->valid;
#line 1028 "VectorModule.cs"
                int csharp2cuda_temp_270;
#line 1028 "VectorModule.cs"
                if (csharp2cuda_temp_269)
                {
#line 1028 "VectorModule.cs"
                    csharp2cuda_temp_270 = row;
                }
                else
                {
#line 1028 "VectorModule.cs"
                    csharp2cuda_temp_270 = 2147483647;
                }
#line 1028 "VectorModule.cs"
                int index = csharp2cuda_temp_270;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1029 "VectorModule.cs"
                    {
#line 1030 "VectorModule.cs"
#line 1030 "VectorModule.cs"
                        float* csharp2cuda_temp_273 = &((result)[index]);
#line 1030 "VectorModule.cs"
                        float csharp2cuda_temp_274 = (a)[index];
#line 1030 "VectorModule.cs"
                        float csharp2cuda_temp_275 = __fdiv_rn(1.0f, norm_value);
                        (*(csharp2cuda_temp_273) = __fmul_rn(csharp2cuda_temp_274, csharp2cuda_temp_275));
#line 1031 "VectorModule.cs"
#line 1031 "VectorModule.cs"
                        float csharp2cuda_temp_276 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_276))))
                        {
#line 1031 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 1028 "VectorModule.cs"
                    int* csharp2cuda_temp_271 = &(index);
#line 1028 "VectorModule.cs"
                    int csharp2cuda_temp_272 = *(csharp2cuda_temp_271);
                    (*(csharp2cuda_temp_271) = csharp2cuda_i32_add(csharp2cuda_temp_272, threads));
                }
            }
#line 1033 "VectorModule.cs"
            break;
#line 1034 "VectorModule.cs"
        case 30:
#line 1035 "VectorModule.cs"
#line 1035 "VectorModule.cs"
            bool csharp2cuda_temp_277 = mathblocks_set_vector_shape(output, 2, thread);
            if ((!(csharp2cuda_temp_277)))
            {
#line 1036 "VectorModule.cs"
                break;
            }
#line 1037 "VectorModule.cs"
            if (((thread) == (0)))
#line 1038 "VectorModule.cs"
            {
#line 1039 "VectorModule.cs"
#line 1039 "VectorModule.cs"
                float* csharp2cuda_temp_278 = &((result)[0]);
#line 1039 "VectorModule.cs"
                float csharp2cuda_temp_279 = (first)->scalar_value;
                (*(csharp2cuda_temp_278) = csharp2cuda_temp_279);
#line 1040 "VectorModule.cs"
#line 1040 "VectorModule.cs"
                float* csharp2cuda_temp_280 = &((result)[1]);
#line 1040 "VectorModule.cs"
                float csharp2cuda_temp_281 = (second)->scalar_value;
                (*(csharp2cuda_temp_280) = csharp2cuda_temp_281);
            }
#line 1042 "VectorModule.cs"
            break;
#line 1043 "VectorModule.cs"
        case 31:
        case 41:
        case 45:
#line 1046 "VectorModule.cs"
#line 1046 "VectorModule.cs"
            int csharp2cuda_temp_282 = (first)->count;
#line 1046 "VectorModule.cs"
            bool csharp2cuda_temp_283 = mathblocks_set_vector_shape(output, csharp2cuda_temp_282, thread);
            if ((!(csharp2cuda_temp_283)))
            {
#line 1047 "VectorModule.cs"
                break;
            }
#line 1048 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1049 "VectorModule.cs"
            {
#line 1049 "VectorModule.cs"
                bool csharp2cuda_temp_284 = (output)->valid;
#line 1049 "VectorModule.cs"
                int csharp2cuda_temp_285;
#line 1049 "VectorModule.cs"
                if (csharp2cuda_temp_284)
                {
#line 1049 "VectorModule.cs"
                    csharp2cuda_temp_285 = row;
                }
                else
                {
#line 1049 "VectorModule.cs"
                    csharp2cuda_temp_285 = 2147483647;
                }
#line 1049 "VectorModule.cs"
                int index = csharp2cuda_temp_285;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1050 "VectorModule.cs"
                    {
#line 1051 "VectorModule.cs"
                        float csharp2cuda_temp_288;
#line 1051 "VectorModule.cs"
                        if (((opcode) == (31)))
                        {
#line 1051 "VectorModule.cs"
                            float csharp2cuda_temp_289 = (a)[index];
#line 1051 "VectorModule.cs"
                            csharp2cuda_temp_288 = mathblocks_maximum(csharp2cuda_temp_289, 0.0f);
                        }
                        else
                        {
#line 1052 "VectorModule.cs"
                            float csharp2cuda_temp_290;
#line 1052 "VectorModule.cs"
                            if (((opcode) == (41)))
                            {
#line 1052 "VectorModule.cs"
                                float csharp2cuda_temp_291 = (a)[index];
#line 1052 "VectorModule.cs"
                                float csharp2cuda_temp_292 = (a)[index];
#line 1052 "VectorModule.cs"
                                csharp2cuda_temp_290 = ((float)(csharp2cuda_i32_sub(((((csharp2cuda_temp_291) > (0.0f))) ? 1 : 0), ((((csharp2cuda_temp_292) < (0.0f))) ? 1 : 0))));
                            }
                            else
                            {
#line 1053 "VectorModule.cs"
                                float csharp2cuda_temp_293 = (a)[index];
#line 1053 "VectorModule.cs"
                                float csharp2cuda_temp_294 = (a)[index];
#line 1052 "VectorModule.cs"
                                csharp2cuda_temp_290 = __fmul_rn(csharp2cuda_temp_293, csharp2cuda_temp_294);
                            }
#line 1051 "VectorModule.cs"
                            csharp2cuda_temp_288 = csharp2cuda_temp_290;
                        }
#line 1051 "VectorModule.cs"
                        float value = csharp2cuda_temp_288;
#line 1054 "VectorModule.cs"
#line 1054 "VectorModule.cs"
                        float* csharp2cuda_temp_295 = &((result)[index]);
                        (*(csharp2cuda_temp_295) = value);
#line 1055 "VectorModule.cs"
#line 1055 "VectorModule.cs"
                        bool csharp2cuda_temp_296;
#line 1055 "VectorModule.cs"
                        if (((opcode) != (45)))
                        {
#line 1055 "VectorModule.cs"
                            float csharp2cuda_temp_297 = (a)[index];
#line 1055 "VectorModule.cs"
                            csharp2cuda_temp_296 = (!(isfinite(csharp2cuda_temp_297)));
                        }
                        else
                        {
#line 1055 "VectorModule.cs"
                            csharp2cuda_temp_296 = false;
                        }
#line 1055 "VectorModule.cs"
                        bool csharp2cuda_temp_298;
#line 1055 "VectorModule.cs"
                        if (!(csharp2cuda_temp_296))
                        {
#line 1055 "VectorModule.cs"
                            csharp2cuda_temp_298 = (!(isfinite(value)));
                        }
                        else
                        {
#line 1055 "VectorModule.cs"
                            csharp2cuda_temp_298 = true;
                        }
                        if (csharp2cuda_temp_298)
                        {
#line 1055 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 1049 "VectorModule.cs"
                    int* csharp2cuda_temp_286 = &(index);
#line 1049 "VectorModule.cs"
                    int csharp2cuda_temp_287 = *(csharp2cuda_temp_286);
                    (*(csharp2cuda_temp_286) = csharp2cuda_i32_add(csharp2cuda_temp_287, threads));
                }
            }
#line 1057 "VectorModule.cs"
            break;
#line 1058 "VectorModule.cs"
        case 32:
#line 1059 "VectorModule.cs"
#line 1059 "VectorModule.cs"
            int csharp2cuda_temp_299 = (first)->count;
#line 1059 "VectorModule.cs"
            bool csharp2cuda_temp_300 = mathblocks_set_vector_shape(output, csharp2cuda_temp_299, thread);
            if ((!(csharp2cuda_temp_300)))
            {
#line 1060 "VectorModule.cs"
                break;
            }
#line 1061 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1062 "VectorModule.cs"
            {
#line 1062 "VectorModule.cs"
                bool csharp2cuda_temp_301 = (output)->valid;
#line 1062 "VectorModule.cs"
                int csharp2cuda_temp_302;
#line 1062 "VectorModule.cs"
                if (csharp2cuda_temp_301)
                {
#line 1062 "VectorModule.cs"
                    csharp2cuda_temp_302 = row;
                }
                else
                {
#line 1062 "VectorModule.cs"
                    csharp2cuda_temp_302 = 2147483647;
                }
#line 1062 "VectorModule.cs"
                int index = csharp2cuda_temp_302;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1063 "VectorModule.cs"
                    {
#line 1064 "VectorModule.cs"
#line 1064 "VectorModule.cs"
                        float* csharp2cuda_temp_305 = &((result)[index]);
#line 1064 "VectorModule.cs"
                        float csharp2cuda_temp_306 = (a)[index];
                        (*(csharp2cuda_temp_305) = mathblocks_power(csharp2cuda_temp_306, second_scalar));
#line 1065 "VectorModule.cs"
#line 1065 "VectorModule.cs"
                        float csharp2cuda_temp_307 = (a)[index];
#line 1065 "VectorModule.cs"
                        bool csharp2cuda_temp_308;
#line 1065 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_307)))))
                        {
#line 1065 "VectorModule.cs"
                            float csharp2cuda_temp_309 = (result)[index];
#line 1065 "VectorModule.cs"
                            csharp2cuda_temp_308 = (!(isfinite(csharp2cuda_temp_309)));
                        }
                        else
                        {
#line 1065 "VectorModule.cs"
                            csharp2cuda_temp_308 = true;
                        }
                        if (csharp2cuda_temp_308)
                        {
#line 1065 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 1062 "VectorModule.cs"
                    int* csharp2cuda_temp_303 = &(index);
#line 1062 "VectorModule.cs"
                    int csharp2cuda_temp_304 = *(csharp2cuda_temp_303);
                    (*(csharp2cuda_temp_303) = csharp2cuda_i32_add(csharp2cuda_temp_304, threads));
                }
            }
#line 1067 "VectorModule.cs"
            break;
#line 1068 "VectorModule.cs"
        case 33:
#line 1069 "VectorModule.cs"
#line 1069 "VectorModule.cs"
            int csharp2cuda_temp_310 = (first)->count;
#line 1069 "VectorModule.cs"
            bool csharp2cuda_temp_311 = mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_310, 1), thread);
            if ((!(csharp2cuda_temp_311)))
            {
#line 1070 "VectorModule.cs"
                break;
            }
#line 1071 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1072 "VectorModule.cs"
#line 1072 "VectorModule.cs"
            bool csharp2cuda_temp_312;
#line 1072 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 1072 "VectorModule.cs"
                csharp2cuda_temp_312 = (output)->valid;
            }
            else
            {
#line 1072 "VectorModule.cs"
                csharp2cuda_temp_312 = false;
            }
            if (csharp2cuda_temp_312)
#line 1073 "VectorModule.cs"
            {
#line 1074 "VectorModule.cs"
#line 1074 "VectorModule.cs"
                float* csharp2cuda_temp_313 = &((result)[0]);
#line 1074 "VectorModule.cs"
                float csharp2cuda_temp_314 = (second)->scalar_value;
                (*(csharp2cuda_temp_313) = csharp2cuda_temp_314);
#line 1075 "VectorModule.cs"
#line 1075 "VectorModule.cs"
                float csharp2cuda_temp_315 = (second)->scalar_value;
                if ((!(isfinite(csharp2cuda_temp_315))))
                {
#line 1075 "VectorModule.cs"
                    atomicExch(&((output)->valid), 0);
                }
            }
#line 1077 "VectorModule.cs"
            {
#line 1077 "VectorModule.cs"
                bool csharp2cuda_temp_316 = (output)->valid;
#line 1077 "VectorModule.cs"
                int csharp2cuda_temp_317;
#line 1077 "VectorModule.cs"
                if (csharp2cuda_temp_316)
                {
#line 1077 "VectorModule.cs"
                    csharp2cuda_temp_317 = row;
                }
                else
                {
#line 1077 "VectorModule.cs"
                    csharp2cuda_temp_317 = 2147483647;
                }
#line 1077 "VectorModule.cs"
                int index = csharp2cuda_temp_317;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1078 "VectorModule.cs"
                    {
#line 1079 "VectorModule.cs"
#line 1079 "VectorModule.cs"
                        float* csharp2cuda_temp_320 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 1079 "VectorModule.cs"
                        float csharp2cuda_temp_321 = (a)[index];
                        (*(csharp2cuda_temp_320) = csharp2cuda_temp_321);
#line 1080 "VectorModule.cs"
#line 1080 "VectorModule.cs"
                        float csharp2cuda_temp_322 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_322))))
                        {
#line 1080 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 1077 "VectorModule.cs"
                    int* csharp2cuda_temp_318 = &(index);
#line 1077 "VectorModule.cs"
                    int csharp2cuda_temp_319 = *(csharp2cuda_temp_318);
                    (*(csharp2cuda_temp_318) = csharp2cuda_i32_add(csharp2cuda_temp_319, threads));
                }
            }
#line 1082 "VectorModule.cs"
            break;
#line 1083 "VectorModule.cs"
        case 34:
#line 1084 "VectorModule.cs"
            if (((thread) == (0)))
#line 1085 "VectorModule.cs"
            {
#line 1086 "VectorModule.cs"
                float product = 1.0f;
#line 1087 "VectorModule.cs"
                {
#line 1087 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1087 "VectorModule.cs"
                        int csharp2cuda_temp_324 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_324))))
                            break;
#line 1087 "VectorModule.cs"
#line 1087 "VectorModule.cs"
                        float* csharp2cuda_temp_325 = &(product);
#line 1087 "VectorModule.cs"
                        float csharp2cuda_temp_326 = *(csharp2cuda_temp_325);
#line 1087 "VectorModule.cs"
                        float csharp2cuda_temp_327 = (a)[index];
                        (*(csharp2cuda_temp_325) = __fmul_rn(csharp2cuda_temp_326, csharp2cuda_temp_327));
#line 1087 "VectorModule.cs"
                        int* csharp2cuda_temp_323 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_323));
                    }
                }
#line 1088 "VectorModule.cs"
#line 1088 "VectorModule.cs"
                float* csharp2cuda_temp_328 = &((output)->scalar_value);
                (*(csharp2cuda_temp_328) = product);
#line 1089 "VectorModule.cs"
                if ((!(isfinite(product))))
                {
#line 1089 "VectorModule.cs"
#line 1089 "VectorModule.cs"
                    int* csharp2cuda_temp_329 = &((output)->valid);
                    (*(csharp2cuda_temp_329) = 0);
                }
            }
#line 1091 "VectorModule.cs"
            break;
#line 1092 "VectorModule.cs"
        case 36:
#line 1093 "VectorModule.cs"
#line 1093 "VectorModule.cs"
            int csharp2cuda_temp_330 = (first)->count;
#line 1093 "VectorModule.cs"
            bool csharp2cuda_temp_331 = mathblocks_set_vector_shape(output, csharp2cuda_temp_330, thread);
            if ((!(csharp2cuda_temp_331)))
            {
#line 1094 "VectorModule.cs"
                break;
            }
#line 1095 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1096 "VectorModule.cs"
            {
#line 1096 "VectorModule.cs"
                bool csharp2cuda_temp_332 = (output)->valid;
#line 1096 "VectorModule.cs"
                int csharp2cuda_temp_333;
#line 1096 "VectorModule.cs"
                if (csharp2cuda_temp_332)
                {
#line 1096 "VectorModule.cs"
                    csharp2cuda_temp_333 = row;
                }
                else
                {
#line 1096 "VectorModule.cs"
                    csharp2cuda_temp_333 = 2147483647;
                }
#line 1096 "VectorModule.cs"
                int index = csharp2cuda_temp_333;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1097 "VectorModule.cs"
                    {
#line 1100 "VectorModule.cs"
#line 1100 "VectorModule.cs"
                        float* csharp2cuda_temp_336 = &((result)[index]);
#line 1100 "VectorModule.cs"
                        float csharp2cuda_temp_337 = mathblocks_vector_rank_at(a, first_count, index);
                        (*(csharp2cuda_temp_336) = csharp2cuda_temp_337);
#line 1101 "VectorModule.cs"
#line 1101 "VectorModule.cs"
                        float csharp2cuda_temp_338 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_338))))
                        {
#line 1101 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 1096 "VectorModule.cs"
                    int* csharp2cuda_temp_334 = &(index);
#line 1096 "VectorModule.cs"
                    int csharp2cuda_temp_335 = *(csharp2cuda_temp_334);
                    (*(csharp2cuda_temp_334) = csharp2cuda_i32_add(csharp2cuda_temp_335, threads));
                }
            }
#line 1103 "VectorModule.cs"
            break;
#line 1104 "VectorModule.cs"
        case 37:
#line 1105 "VectorModule.cs"
            {
#line 1106 "VectorModule.cs"
                int count = 0;
#line 1107 "VectorModule.cs"
#line 1107 "VectorModule.cs"
                float csharp2cuda_temp_339 = (second)->scalar_value;
#line 1107 "VectorModule.cs"
                int* csharp2cuda_temp_340 = &(count);
#line 1107 "VectorModule.cs"
                bool csharp2cuda_temp_341 = mathblocks_nonnegative_integer(csharp2cuda_temp_339, csharp2cuda_temp_340);
#line 1107 "VectorModule.cs"
                bool csharp2cuda_temp_342;
#line 1107 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_341))))
                {
#line 1107 "VectorModule.cs"
                    csharp2cuda_temp_342 = ((count) > (mathblocks_limit_generated_vector_length()));
                }
                else
                {
#line 1107 "VectorModule.cs"
                    csharp2cuda_temp_342 = true;
                }
                if (csharp2cuda_temp_342)
#line 1108 "VectorModule.cs"
                {
#line 1109 "VectorModule.cs"
                    if (((thread) == (0)))
                    {
#line 1109 "VectorModule.cs"
#line 1109 "VectorModule.cs"
                        int* csharp2cuda_temp_343 = &((output)->valid);
                        (*(csharp2cuda_temp_343) = 0);
                    }
#line 1110 "VectorModule.cs"
                    break;
                }
#line 1112 "VectorModule.cs"
#line 1112 "VectorModule.cs"
                bool csharp2cuda_temp_344 = mathblocks_set_vector_shape(output, count, thread);
                if ((!(csharp2cuda_temp_344)))
                {
#line 1113 "VectorModule.cs"
                    break;
                }
#line 1114 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 1115 "VectorModule.cs"
                {
#line 1115 "VectorModule.cs"
                    bool csharp2cuda_temp_345 = (output)->valid;
#line 1115 "VectorModule.cs"
                    int csharp2cuda_temp_346;
#line 1115 "VectorModule.cs"
                    if (csharp2cuda_temp_345)
                    {
#line 1115 "VectorModule.cs"
                        csharp2cuda_temp_346 = row;
                    }
                    else
                    {
#line 1115 "VectorModule.cs"
                        csharp2cuda_temp_346 = 2147483647;
                    }
#line 1115 "VectorModule.cs"
                    int index = csharp2cuda_temp_346;
                    while (true)
                    {
#line 1115 "VectorModule.cs"
                        int csharp2cuda_temp_349 = (output)->count;
                        if (!(((index) < (csharp2cuda_temp_349))))
                            break;
#line 1116 "VectorModule.cs"
#line 1116 "VectorModule.cs"
                        float* csharp2cuda_temp_350 = &((result)[index]);
                        (*(csharp2cuda_temp_350) = first_scalar);
#line 1115 "VectorModule.cs"
                        int* csharp2cuda_temp_347 = &(index);
#line 1115 "VectorModule.cs"
                        int csharp2cuda_temp_348 = *(csharp2cuda_temp_347);
                        (*(csharp2cuda_temp_347) = csharp2cuda_i32_add(csharp2cuda_temp_348, threads));
                    }
                }
#line 1117 "VectorModule.cs"
                break;
            }
#line 1119 "VectorModule.cs"
        case 38:
#line 1120 "VectorModule.cs"
#line 1120 "VectorModule.cs"
            int csharp2cuda_temp_351 = (first)->count;
#line 1120 "VectorModule.cs"
            bool csharp2cuda_temp_352 = mathblocks_set_vector_shape(output, csharp2cuda_temp_351, thread);
            if ((!(csharp2cuda_temp_352)))
            {
#line 1121 "VectorModule.cs"
                break;
            }
#line 1122 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1123 "VectorModule.cs"
            {
#line 1123 "VectorModule.cs"
                bool csharp2cuda_temp_353 = (output)->valid;
#line 1123 "VectorModule.cs"
                int csharp2cuda_temp_354;
#line 1123 "VectorModule.cs"
                if (csharp2cuda_temp_353)
                {
#line 1123 "VectorModule.cs"
                    csharp2cuda_temp_354 = row;
                }
                else
                {
#line 1123 "VectorModule.cs"
                    csharp2cuda_temp_354 = 2147483647;
                }
#line 1123 "VectorModule.cs"
                int index = csharp2cuda_temp_354;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1124 "VectorModule.cs"
                    {
#line 1125 "VectorModule.cs"
#line 1125 "VectorModule.cs"
                        float* csharp2cuda_temp_357 = &((result)[index]);
#line 1125 "VectorModule.cs"
                        float csharp2cuda_temp_358 = (a)[csharp2cuda_i32_sub(csharp2cuda_i32_sub(first_count, index), 1)];
                        (*(csharp2cuda_temp_357) = csharp2cuda_temp_358);
#line 1126 "VectorModule.cs"
#line 1126 "VectorModule.cs"
                        float csharp2cuda_temp_359 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_359))))
                        {
#line 1126 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 1123 "VectorModule.cs"
                    int* csharp2cuda_temp_355 = &(index);
#line 1123 "VectorModule.cs"
                    int csharp2cuda_temp_356 = *(csharp2cuda_temp_355);
                    (*(csharp2cuda_temp_355) = csharp2cuda_i32_add(csharp2cuda_temp_356, threads));
                }
            }
#line 1128 "VectorModule.cs"
            break;
#line 1129 "VectorModule.cs"
        case 39:
#line 1130 "VectorModule.cs"
#line 1130 "VectorModule.cs"
            int csharp2cuda_temp_360 = (first)->count;
#line 1130 "VectorModule.cs"
            bool csharp2cuda_temp_361 = mathblocks_set_vector_shape(output, csharp2cuda_temp_360, thread);
            if ((!(csharp2cuda_temp_361)))
            {
#line 1131 "VectorModule.cs"
                break;
            }
#line 1132 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1133 "VectorModule.cs"
            {
#line 1133 "VectorModule.cs"
                bool csharp2cuda_temp_362 = (output)->valid;
#line 1133 "VectorModule.cs"
                int csharp2cuda_temp_363;
#line 1133 "VectorModule.cs"
                if (csharp2cuda_temp_362)
                {
#line 1133 "VectorModule.cs"
                    csharp2cuda_temp_363 = row;
                }
                else
                {
#line 1133 "VectorModule.cs"
                    csharp2cuda_temp_363 = 2147483647;
                }
#line 1133 "VectorModule.cs"
                int index = csharp2cuda_temp_363;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1134 "VectorModule.cs"
                    {
#line 1135 "VectorModule.cs"
#line 1135 "VectorModule.cs"
                        float* csharp2cuda_temp_366 = &((result)[index]);
#line 1135 "VectorModule.cs"
                        float csharp2cuda_temp_367 = (a)[index];
                        (*(csharp2cuda_temp_366) = __fmul_rn(csharp2cuda_temp_367, second_scalar));
#line 1136 "VectorModule.cs"
#line 1136 "VectorModule.cs"
                        float csharp2cuda_temp_368 = (result)[index];
                        if ((!(isfinite(csharp2cuda_temp_368))))
                        {
#line 1136 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
                    }
#line 1133 "VectorModule.cs"
                    int* csharp2cuda_temp_364 = &(index);
#line 1133 "VectorModule.cs"
                    int csharp2cuda_temp_365 = *(csharp2cuda_temp_364);
                    (*(csharp2cuda_temp_364) = csharp2cuda_i32_add(csharp2cuda_temp_365, threads));
                }
            }
#line 1138 "VectorModule.cs"
            break;
#line 1139 "VectorModule.cs"
        case 40:
#line 1140 "VectorModule.cs"
#line 1140 "VectorModule.cs"
            int csharp2cuda_temp_369 = (first)->count;
#line 1140 "VectorModule.cs"
            bool csharp2cuda_temp_370 = mathblocks_set_vector_shape(output, csharp2cuda_temp_369, thread);
            if ((!(csharp2cuda_temp_370)))
            {
#line 1141 "VectorModule.cs"
                break;
            }
#line 1142 "VectorModule.cs"
            if (((thread) == (0)))
#line 1143 "VectorModule.cs"
            {
#line 1144 "VectorModule.cs"
#line 1144 "VectorModule.cs"
                int csharp2cuda_temp_371 = (first)->count;
#line 1144 "VectorModule.cs"
                int csharp2cuda_temp_372 = (second)->count;
#line 1144 "VectorModule.cs"
                bool csharp2cuda_temp_373;
#line 1144 "VectorModule.cs"
                if (!(((csharp2cuda_temp_371) != (csharp2cuda_temp_372))))
                {
#line 1144 "VectorModule.cs"
                    int csharp2cuda_temp_374 = (first)->count;
#line 1144 "VectorModule.cs"
                    int csharp2cuda_temp_375 = (third)->count;
#line 1144 "VectorModule.cs"
                    csharp2cuda_temp_373 = ((csharp2cuda_temp_374) != (csharp2cuda_temp_375));
                }
                else
                {
#line 1144 "VectorModule.cs"
                    csharp2cuda_temp_373 = true;
                }
                if (csharp2cuda_temp_373)
                {
#line 1144 "VectorModule.cs"
#line 1144 "VectorModule.cs"
                    int* csharp2cuda_temp_376 = &((output)->valid);
                    (*(csharp2cuda_temp_376) = 0);
                }
            }
#line 1146 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1147 "VectorModule.cs"
            {
#line 1147 "VectorModule.cs"
                bool csharp2cuda_temp_377 = (output)->valid;
#line 1147 "VectorModule.cs"
                int csharp2cuda_temp_378;
#line 1147 "VectorModule.cs"
                if (csharp2cuda_temp_377)
                {
#line 1147 "VectorModule.cs"
                    csharp2cuda_temp_378 = row;
                }
                else
                {
#line 1147 "VectorModule.cs"
                    csharp2cuda_temp_378 = 2147483647;
                }
#line 1147 "VectorModule.cs"
                int index = csharp2cuda_temp_378;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1148 "VectorModule.cs"
                    {
#line 1150 "VectorModule.cs"
#line 1150 "VectorModule.cs"
                        float csharp2cuda_temp_381 = (b)[index];
#line 1150 "VectorModule.cs"
                        bool csharp2cuda_temp_382;
#line 1150 "VectorModule.cs"
                        if (!((!(isfinite(csharp2cuda_temp_381)))))
                        {
#line 1150 "VectorModule.cs"
                            float csharp2cuda_temp_383 = (c)[index];
#line 1150 "VectorModule.cs"
                            csharp2cuda_temp_382 = (!(isfinite(csharp2cuda_temp_383)));
                        }
                        else
                        {
#line 1150 "VectorModule.cs"
                            csharp2cuda_temp_382 = true;
                        }
                        if (csharp2cuda_temp_382)
                        {
#line 1150 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 1151 "VectorModule.cs"
#line 1151 "VectorModule.cs"
                        float* csharp2cuda_temp_384 = &((result)[index]);
#line 1151 "VectorModule.cs"
                        bool csharp2cuda_temp_385 = (boolean_a)[index];
#line 1151 "VectorModule.cs"
                        float csharp2cuda_temp_386;
#line 1151 "VectorModule.cs"
                        if (csharp2cuda_temp_385)
                        {
#line 1151 "VectorModule.cs"
                            csharp2cuda_temp_386 = (b)[index];
                        }
                        else
                        {
#line 1151 "VectorModule.cs"
                            csharp2cuda_temp_386 = (c)[index];
                        }
                        (*(csharp2cuda_temp_384) = csharp2cuda_temp_386);
                    }
#line 1147 "VectorModule.cs"
                    int* csharp2cuda_temp_379 = &(index);
#line 1147 "VectorModule.cs"
                    int csharp2cuda_temp_380 = *(csharp2cuda_temp_379);
                    (*(csharp2cuda_temp_379) = csharp2cuda_i32_add(csharp2cuda_temp_380, threads));
                }
            }
#line 1153 "VectorModule.cs"
            break;
#line 1154 "VectorModule.cs"
        case 42:
#line 1155 "VectorModule.cs"
            {
#line 1156 "VectorModule.cs"
                int slice_start = 0;
#line 1157 "VectorModule.cs"
                int length = 0;
#line 1158 "VectorModule.cs"
#line 1158 "VectorModule.cs"
                float csharp2cuda_temp_387 = (second)->scalar_value;
#line 1158 "VectorModule.cs"
                int* csharp2cuda_temp_388 = &(slice_start);
#line 1158 "VectorModule.cs"
                bool csharp2cuda_temp_389 = mathblocks_nonnegative_integer(csharp2cuda_temp_387, csharp2cuda_temp_388);
#line 1158 "VectorModule.cs"
                bool csharp2cuda_temp_390;
#line 1158 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_389))))
                {
#line 1159 "VectorModule.cs"
                    float csharp2cuda_temp_391 = (third)->scalar_value;
#line 1159 "VectorModule.cs"
                    int* csharp2cuda_temp_392 = &(length);
#line 1159 "VectorModule.cs"
                    bool csharp2cuda_temp_393 = mathblocks_nonnegative_integer(csharp2cuda_temp_391, csharp2cuda_temp_392);
#line 1158 "VectorModule.cs"
                    csharp2cuda_temp_390 = (!(csharp2cuda_temp_393));
                }
                else
                {
#line 1158 "VectorModule.cs"
                    csharp2cuda_temp_390 = true;
                }
#line 1158 "VectorModule.cs"
                bool csharp2cuda_temp_394;
#line 1158 "VectorModule.cs"
                if (!(csharp2cuda_temp_390))
                {
#line 1160 "VectorModule.cs"
                    int csharp2cuda_temp_395 = (first)->count;
#line 1158 "VectorModule.cs"
                    csharp2cuda_temp_394 = ((slice_start) > (csharp2cuda_temp_395));
                }
                else
                {
#line 1158 "VectorModule.cs"
                    csharp2cuda_temp_394 = true;
                }
#line 1158 "VectorModule.cs"
                bool csharp2cuda_temp_396;
#line 1158 "VectorModule.cs"
                if (!(csharp2cuda_temp_394))
                {
#line 1160 "VectorModule.cs"
                    int csharp2cuda_temp_397 = (first)->count;
#line 1158 "VectorModule.cs"
                    csharp2cuda_temp_396 = ((length) > (csharp2cuda_i32_sub(csharp2cuda_temp_397, slice_start)));
                }
                else
                {
#line 1158 "VectorModule.cs"
                    csharp2cuda_temp_396 = true;
                }
                if (csharp2cuda_temp_396)
#line 1161 "VectorModule.cs"
                {
#line 1162 "VectorModule.cs"
                    if (((thread) == (0)))
                    {
#line 1162 "VectorModule.cs"
#line 1162 "VectorModule.cs"
                        int* csharp2cuda_temp_398 = &((output)->valid);
                        (*(csharp2cuda_temp_398) = 0);
                    }
#line 1163 "VectorModule.cs"
                    break;
                }
#line 1165 "VectorModule.cs"
#line 1165 "VectorModule.cs"
                bool csharp2cuda_temp_399 = mathblocks_set_vector_shape(output, length, thread);
                if ((!(csharp2cuda_temp_399)))
                {
#line 1166 "VectorModule.cs"
                    break;
                }
#line 1167 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 1168 "VectorModule.cs"
                if ((output)->valid)
#line 1169 "VectorModule.cs"
                {
#line 1170 "VectorModule.cs"
                    float csharp2cuda_temp_400 = (second)->scalar_value;
#line 1170 "VectorModule.cs"
                    int start = csharp2cuda_f64_to_i32(csharp2cuda_temp_400);
#line 1171 "VectorModule.cs"
                    {
#line 1171 "VectorModule.cs"
                        int index = row;
                        while (true)
                        {
#line 1171 "VectorModule.cs"
                            int csharp2cuda_temp_403 = (output)->count;
                            if (!(((index) < (csharp2cuda_temp_403))))
                                break;
#line 1172 "VectorModule.cs"
#line 1172 "VectorModule.cs"
                            float* csharp2cuda_temp_404 = &((result)[index]);
#line 1172 "VectorModule.cs"
                            float csharp2cuda_temp_405 = (a)[csharp2cuda_i32_add(start, index)];
                            (*(csharp2cuda_temp_404) = csharp2cuda_temp_405);
#line 1171 "VectorModule.cs"
                            int* csharp2cuda_temp_401 = &(index);
#line 1171 "VectorModule.cs"
                            int csharp2cuda_temp_402 = *(csharp2cuda_temp_401);
                            (*(csharp2cuda_temp_401) = csharp2cuda_i32_add(csharp2cuda_temp_402, threads));
                        }
                    }
                }
#line 1176 "VectorModule.cs"
                {
#line 1176 "VectorModule.cs"
                    bool csharp2cuda_temp_406 = (output)->valid;
#line 1176 "VectorModule.cs"
                    int csharp2cuda_temp_407;
#line 1176 "VectorModule.cs"
                    if (csharp2cuda_temp_406)
                    {
#line 1176 "VectorModule.cs"
                        csharp2cuda_temp_407 = row;
                    }
                    else
                    {
#line 1176 "VectorModule.cs"
                        csharp2cuda_temp_407 = 2147483647;
                    }
#line 1176 "VectorModule.cs"
                    int index = csharp2cuda_temp_407;
                    while (true)
                    {
                        if (!(((index) < (first_count))))
                            break;
#line 1177 "VectorModule.cs"
#line 1177 "VectorModule.cs"
                        float csharp2cuda_temp_410 = (a)[index];
                        if ((!(isfinite(csharp2cuda_temp_410))))
                        {
#line 1177 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
                        }
#line 1176 "VectorModule.cs"
                        int* csharp2cuda_temp_408 = &(index);
#line 1176 "VectorModule.cs"
                        int csharp2cuda_temp_409 = *(csharp2cuda_temp_408);
                        (*(csharp2cuda_temp_408) = csharp2cuda_i32_add(csharp2cuda_temp_409, threads));
                    }
                }
#line 1178 "VectorModule.cs"
                break;
            }
#line 1180 "VectorModule.cs"
        case 43:
#line 1181 "VectorModule.cs"
#line 1181 "VectorModule.cs"
            int csharp2cuda_temp_411 = (first)->count;
#line 1181 "VectorModule.cs"
            bool csharp2cuda_temp_412 = mathblocks_set_vector_shape(output, csharp2cuda_temp_411, thread);
            if ((!(csharp2cuda_temp_412)))
            {
#line 1182 "VectorModule.cs"
                break;
            }
#line 1183 "VectorModule.cs"
            if (((thread) == (0)))
#line 1184 "VectorModule.cs"
            {
#line 1186 "VectorModule.cs"
#line 1186 "VectorModule.cs"
                int csharp2cuda_temp_413 = (first)->count;
#line 1186 "VectorModule.cs"
                bool csharp2cuda_temp_414;
#line 1186 "VectorModule.cs"
                if (((csharp2cuda_temp_413) > (0)))
                {
#line 1186 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_415 = (output)->scratch_pointer;
#line 1186 "VectorModule.cs"
                    csharp2cuda_temp_414 = ((csharp2cuda_temp_415) == (((unsigned long long)(0))));
                }
                else
                {
#line 1186 "VectorModule.cs"
                    csharp2cuda_temp_414 = false;
                }
                if (csharp2cuda_temp_414)
                {
#line 1187 "VectorModule.cs"
#line 1187 "VectorModule.cs"
                    int* csharp2cuda_temp_416 = &((output)->valid);
                    (*(csharp2cuda_temp_416) = 0);
                }
                else
                {
#line 1189 "VectorModule.cs"
                    mathblocks_copy_and_sort(first, output);
                }
            }
#line 1191 "VectorModule.cs"
            break;
#line 1192 "VectorModule.cs"
        case 46:
#line 1193 "VectorModule.cs"
#line 1193 "VectorModule.cs"
            int csharp2cuda_temp_417 = (first)->count;
#line 1193 "VectorModule.cs"
            bool csharp2cuda_temp_418 = mathblocks_set_vector_shape(output, csharp2cuda_temp_417, thread);
            if ((!(csharp2cuda_temp_418)))
            {
#line 1194 "VectorModule.cs"
                break;
            }
#line 1195 "VectorModule.cs"
            if (((thread) == (0)))
#line 1196 "VectorModule.cs"
            {
#line 1198 "VectorModule.cs"
#line 1198 "VectorModule.cs"
                int csharp2cuda_temp_419 = (first)->count;
                if (((csharp2cuda_temp_419) <= (0)))
                {
#line 1199 "VectorModule.cs"
                    break;
                }
#line 1200 "VectorModule.cs"
                float mean = 0.0f;
#line 1201 "VectorModule.cs"
                float deviation = 0.0f;
#line 1202 "VectorModule.cs"
                float scale = 1.0f;
#line 1203 "VectorModule.cs"
#line 1203 "VectorModule.cs"
                int csharp2cuda_temp_420 = (first)->count;
#line 1203 "VectorModule.cs"
                float* csharp2cuda_temp_421 = &(mean);
#line 1203 "VectorModule.cs"
                float* csharp2cuda_temp_422 = &(deviation);
#line 1203 "VectorModule.cs"
                float* csharp2cuda_temp_423 = &(scale);
                mathblocks_vector_standardize_moments(a, csharp2cuda_temp_420, csharp2cuda_temp_421, csharp2cuda_temp_422, csharp2cuda_temp_423);
#line 1204 "VectorModule.cs"
                {
#line 1204 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1204 "VectorModule.cs"
                        int csharp2cuda_temp_425 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_425))))
                            break;
#line 1205 "VectorModule.cs"
                        {
#line 1206 "VectorModule.cs"
#line 1206 "VectorModule.cs"
                            float* csharp2cuda_temp_426 = &((result)[index]);
#line 1206 "VectorModule.cs"
                            float csharp2cuda_temp_427 = (a)[index];
#line 1206 "VectorModule.cs"
                            float csharp2cuda_temp_428 = __fdiv_rn(__fsub_rn(__fmul_rn(csharp2cuda_temp_427, scale), mean), deviation);
                            (*(csharp2cuda_temp_426) = csharp2cuda_temp_428);
#line 1207 "VectorModule.cs"
#line 1207 "VectorModule.cs"
                            float csharp2cuda_temp_429 = (result)[index];
                            if ((!(isfinite(csharp2cuda_temp_429))))
                            {
#line 1207 "VectorModule.cs"
#line 1207 "VectorModule.cs"
                                int* csharp2cuda_temp_430 = &((output)->valid);
                                (*(csharp2cuda_temp_430) = 0);
                            }
                        }
#line 1204 "VectorModule.cs"
                        int* csharp2cuda_temp_424 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_424));
                    }
                }
            }
#line 1210 "VectorModule.cs"
            break;
#line 1211 "VectorModule.cs"
        case 49:
#line 1212 "VectorModule.cs"
            if (((thread) == (0)))
#line 1213 "VectorModule.cs"
            {
#line 1214 "VectorModule.cs"
                int count = 0;
#line 1215 "VectorModule.cs"
                {
#line 1215 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1215 "VectorModule.cs"
                        int csharp2cuda_temp_432 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_432))))
                            break;
#line 1216 "VectorModule.cs"
                        {
#line 1218 "VectorModule.cs"
                            bool stored = mathblocks_result_fits(output, ((long long)(count)));
#line 1219 "VectorModule.cs"
                            int csharp2cuda_temp_433;
#line 1219 "VectorModule.cs"
                            if (stored)
                            {
#line 1219 "VectorModule.cs"
                                csharp2cuda_temp_433 = count;
                            }
                            else
                            {
#line 1219 "VectorModule.cs"
                                csharp2cuda_temp_433 = index;
                            }
#line 1219 "VectorModule.cs"
                            int seen_count = csharp2cuda_temp_433;
#line 1220 "VectorModule.cs"
                            bool found = false;
#line 1221 "VectorModule.cs"
                            {
#line 1221 "VectorModule.cs"
                                int prior = 0;
                                while (true)
                                {
                                    if (!(((prior) < (seen_count))))
                                        break;
#line 1222 "VectorModule.cs"
                                    {
#line 1223 "VectorModule.cs"
                                        float csharp2cuda_temp_435;
#line 1223 "VectorModule.cs"
                                        if (stored)
                                        {
#line 1223 "VectorModule.cs"
                                            csharp2cuda_temp_435 = (result)[prior];
                                        }
                                        else
                                        {
#line 1223 "VectorModule.cs"
                                            csharp2cuda_temp_435 = (a)[prior];
                                        }
#line 1223 "VectorModule.cs"
                                        float earlier = csharp2cuda_temp_435;
#line 1224 "VectorModule.cs"
#line 1224 "VectorModule.cs"
                                        float csharp2cuda_temp_436 = (a)[index];
                                        if (((earlier) == (csharp2cuda_temp_436)))
#line 1224 "VectorModule.cs"
                                        {
#line 1224 "VectorModule.cs"
#line 1224 "VectorModule.cs"
                                            bool* csharp2cuda_temp_437 = &(found);
                                            (*(csharp2cuda_temp_437) = true);
#line 1224 "VectorModule.cs"
                                            break;
                                        }
                                    }
#line 1221 "VectorModule.cs"
                                    int* csharp2cuda_temp_434 = &(prior);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_434));
                                }
                            }
#line 1226 "VectorModule.cs"
                            if (found)
                            {
#line 1227 "VectorModule.cs"
                                goto csharp2cuda_for_continue_28;
                            }
#line 1228 "VectorModule.cs"
                            if (mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(count)), ((long long)(1)))))
                            {
#line 1229 "VectorModule.cs"
#line 1229 "VectorModule.cs"
                                float* csharp2cuda_temp_438 = &((result)[count]);
#line 1229 "VectorModule.cs"
                                float csharp2cuda_temp_439 = (a)[index];
                                (*(csharp2cuda_temp_438) = csharp2cuda_temp_439);
                            }
#line 1230 "VectorModule.cs"
#line 1230 "VectorModule.cs"
                            int* csharp2cuda_temp_440 = &(count);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_440));
                        }
                        csharp2cuda_for_continue_28:
#line 1215 "VectorModule.cs"
                        int* csharp2cuda_temp_431 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_431));
                    }
                }
#line 1232 "VectorModule.cs"
#line 1232 "VectorModule.cs"
                bool csharp2cuda_temp_441 = mathblocks_set_vector_shape(output, count, thread);
                if ((!(csharp2cuda_temp_441)))
                {
#line 1233 "VectorModule.cs"
                    break;
                }
            }
#line 1235 "VectorModule.cs"
            break;
#line 1236 "VectorModule.cs"
        case 50:
        case 52:
        case 55:
#line 1239 "VectorModule.cs"
            {
#line 1240 "VectorModule.cs"
                if (((thread) == (0)))
#line 1241 "VectorModule.cs"
                {
#line 1242 "VectorModule.cs"
#line 1242 "VectorModule.cs"
                    int* csharp2cuda_temp_442 = &((output)->boolean_value);
#line 1242 "VectorModule.cs"
                    int csharp2cuda_temp_443;
#line 1242 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 1242 "VectorModule.cs"
                        csharp2cuda_temp_443 = 1;
                    }
                    else
                    {
#line 1242 "VectorModule.cs"
                        csharp2cuda_temp_443 = 0;
                    }
                    (*(csharp2cuda_temp_442) = csharp2cuda_temp_443);
#line 1243 "VectorModule.cs"
#line 1243 "VectorModule.cs"
                    float* csharp2cuda_temp_444 = &((output)->scalar_value);
                    (*(csharp2cuda_temp_444) = 0.0f);
                }
#line 1245 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 1246 "VectorModule.cs"
                int local_count = 0;
#line 1247 "VectorModule.cs"
                bool local_all = true;
#line 1248 "VectorModule.cs"
                bool local_any = false;
#line 1249 "VectorModule.cs"
                {
#line 1249 "VectorModule.cs"
                    int index = row;
                    while (true)
                    {
                        if (!(((index) < (first_count))))
                            break;
#line 1250 "VectorModule.cs"
                        {
#line 1251 "VectorModule.cs"
                            int csharp2cuda_temp_447 = (boolean_a)[index];
#line 1251 "VectorModule.cs"
                            bool value = ((csharp2cuda_temp_447) != (0));
#line 1252 "VectorModule.cs"
                            if (value)
                            {
#line 1252 "VectorModule.cs"
#line 1252 "VectorModule.cs"
                                int* csharp2cuda_temp_448 = &(local_count);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_448));
                            }
#line 1253 "VectorModule.cs"
#line 1253 "VectorModule.cs"
                            bool* csharp2cuda_temp_449 = &(local_all);
#line 1253 "VectorModule.cs"
                            bool csharp2cuda_temp_450;
#line 1253 "VectorModule.cs"
                            if (local_all)
                            {
#line 1253 "VectorModule.cs"
                                csharp2cuda_temp_450 = value;
                            }
                            else
                            {
#line 1253 "VectorModule.cs"
                                csharp2cuda_temp_450 = false;
                            }
                            (*(csharp2cuda_temp_449) = csharp2cuda_temp_450);
#line 1254 "VectorModule.cs"
#line 1254 "VectorModule.cs"
                            bool* csharp2cuda_temp_451 = &(local_any);
#line 1254 "VectorModule.cs"
                            bool csharp2cuda_temp_452;
#line 1254 "VectorModule.cs"
                            if (!(local_any))
                            {
#line 1254 "VectorModule.cs"
                                csharp2cuda_temp_452 = value;
                            }
                            else
                            {
#line 1254 "VectorModule.cs"
                                csharp2cuda_temp_452 = true;
                            }
                            (*(csharp2cuda_temp_451) = csharp2cuda_temp_452);
                        }
#line 1249 "VectorModule.cs"
                        int* csharp2cuda_temp_445 = &(index);
#line 1249 "VectorModule.cs"
                        int csharp2cuda_temp_446 = *(csharp2cuda_temp_445);
                        (*(csharp2cuda_temp_445) = csharp2cuda_i32_add(csharp2cuda_temp_446, threads));
                    }
                }
#line 1262 "VectorModule.cs"
                int lane = csharp2cuda_i32_rem(threadIdx.x, 32);
#line 1263 "VectorModule.cs"
                if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(threadIdx.x, lane), 32)) <= (blockDim.x)))
#line 1264 "VectorModule.cs"
                {
#line 1265 "VectorModule.cs"
                    int csharp2cuda_temp_453;
#line 1265 "VectorModule.cs"
                    if (((opcode) == (55)))
                    {
#line 1265 "VectorModule.cs"
                        csharp2cuda_temp_453 = local_count;
                    }
                    else
                    {
#line 1265 "VectorModule.cs"
                        int csharp2cuda_temp_454;
#line 1265 "VectorModule.cs"
                        if (((opcode) == (50)))
                        {
#line 1265 "VectorModule.cs"
                            int csharp2cuda_temp_455;
#line 1265 "VectorModule.cs"
                            if (local_all)
                            {
#line 1265 "VectorModule.cs"
                                csharp2cuda_temp_455 = 1;
                            }
                            else
                            {
#line 1265 "VectorModule.cs"
                                csharp2cuda_temp_455 = 0;
                            }
#line 1265 "VectorModule.cs"
                            csharp2cuda_temp_454 = csharp2cuda_temp_455;
                        }
                        else
                        {
#line 1265 "VectorModule.cs"
                            int csharp2cuda_temp_456;
#line 1265 "VectorModule.cs"
                            if (local_any)
                            {
#line 1265 "VectorModule.cs"
                                csharp2cuda_temp_456 = 1;
                            }
                            else
                            {
#line 1265 "VectorModule.cs"
                                csharp2cuda_temp_456 = 0;
                            }
#line 1265 "VectorModule.cs"
                            csharp2cuda_temp_454 = csharp2cuda_temp_456;
                        }
#line 1265 "VectorModule.cs"
                        csharp2cuda_temp_453 = csharp2cuda_temp_454;
                    }
#line 1265 "VectorModule.cs"
                    int combined = csharp2cuda_temp_453;
#line 1266 "VectorModule.cs"
                    {
#line 1266 "VectorModule.cs"
                        int offset = 16;
                        while (true)
                        {
                            if (!(((offset) > (0))))
                                break;
#line 1267 "VectorModule.cs"
                            {
#line 1268 "VectorModule.cs"
                                int other = __shfl_down_sync(4294967295u, combined, ((unsigned int)(offset)), 32);
#line 1269 "VectorModule.cs"
#line 1269 "VectorModule.cs"
                                int* csharp2cuda_temp_459 = &(combined);
#line 1269 "VectorModule.cs"
                                int csharp2cuda_temp_460;
#line 1269 "VectorModule.cs"
                                if (((opcode) == (55)))
                                {
#line 1269 "VectorModule.cs"
                                    csharp2cuda_temp_460 = csharp2cuda_i32_add(combined, other);
                                }
                                else
                                {
#line 1269 "VectorModule.cs"
                                    int csharp2cuda_temp_461;
#line 1269 "VectorModule.cs"
                                    if (((opcode) == (50)))
                                    {
#line 1269 "VectorModule.cs"
                                        csharp2cuda_temp_461 = csharp2cuda_i32_and(combined, other);
                                    }
                                    else
                                    {
#line 1269 "VectorModule.cs"
                                        csharp2cuda_temp_461 = csharp2cuda_i32_or(combined, other);
                                    }
#line 1269 "VectorModule.cs"
                                    csharp2cuda_temp_460 = csharp2cuda_temp_461;
                                }
                                (*(csharp2cuda_temp_459) = csharp2cuda_temp_460);
                            }
#line 1266 "VectorModule.cs"
                            int* csharp2cuda_temp_457 = &(offset);
#line 1266 "VectorModule.cs"
                            int csharp2cuda_temp_458 = *(csharp2cuda_temp_457);
                            (*(csharp2cuda_temp_457) = csharp2cuda_i32_div(csharp2cuda_temp_458, 2));
                        }
                    }
#line 1271 "VectorModule.cs"
#line 1271 "VectorModule.cs"
                    int* csharp2cuda_temp_462 = &(local_count);
#line 1271 "VectorModule.cs"
                    int csharp2cuda_temp_463;
#line 1271 "VectorModule.cs"
                    if (((lane) == (0)))
                    {
#line 1271 "VectorModule.cs"
                        csharp2cuda_temp_463 = combined;
                    }
                    else
                    {
#line 1271 "VectorModule.cs"
                        csharp2cuda_temp_463 = 0;
                    }
                    (*(csharp2cuda_temp_462) = csharp2cuda_temp_463);
#line 1272 "VectorModule.cs"
#line 1272 "VectorModule.cs"
                    bool* csharp2cuda_temp_464 = &(local_all);
#line 1272 "VectorModule.cs"
                    bool csharp2cuda_temp_465;
#line 1272 "VectorModule.cs"
                    if (!(((lane) != (0))))
                    {
#line 1272 "VectorModule.cs"
                        csharp2cuda_temp_465 = ((combined) != (0));
                    }
                    else
                    {
#line 1272 "VectorModule.cs"
                        csharp2cuda_temp_465 = true;
                    }
                    (*(csharp2cuda_temp_464) = csharp2cuda_temp_465);
#line 1273 "VectorModule.cs"
#line 1273 "VectorModule.cs"
                    bool* csharp2cuda_temp_466 = &(local_any);
#line 1273 "VectorModule.cs"
                    bool csharp2cuda_temp_467;
#line 1273 "VectorModule.cs"
                    if (((lane) == (0)))
                    {
#line 1273 "VectorModule.cs"
                        csharp2cuda_temp_467 = ((combined) != (0));
                    }
                    else
                    {
#line 1273 "VectorModule.cs"
                        csharp2cuda_temp_467 = false;
                    }
                    (*(csharp2cuda_temp_466) = csharp2cuda_temp_467);
                }
#line 1275 "VectorModule.cs"
#line 1275 "VectorModule.cs"
                bool csharp2cuda_temp_468;
#line 1275 "VectorModule.cs"
                if (((opcode) == (55)))
                {
#line 1275 "VectorModule.cs"
                    csharp2cuda_temp_468 = ((local_count) != (0));
                }
                else
                {
#line 1275 "VectorModule.cs"
                    csharp2cuda_temp_468 = false;
                }
                if (csharp2cuda_temp_468)
                {
#line 1276 "VectorModule.cs"
                    atomicAdd(&((output)->boolean_value), local_count);
                }
                else
                {
#line 1277 "VectorModule.cs"
#line 1277 "VectorModule.cs"
                    bool csharp2cuda_temp_469;
#line 1277 "VectorModule.cs"
                    if (((opcode) == (50)))
                    {
#line 1277 "VectorModule.cs"
                        csharp2cuda_temp_469 = (!(local_all));
                    }
                    else
                    {
#line 1277 "VectorModule.cs"
                        csharp2cuda_temp_469 = false;
                    }
                    if (csharp2cuda_temp_469)
                    {
#line 1278 "VectorModule.cs"
                        atomicExch(&((output)->boolean_value), 0);
                    }
                    else
                    {
#line 1279 "VectorModule.cs"
#line 1279 "VectorModule.cs"
                        bool csharp2cuda_temp_470;
#line 1279 "VectorModule.cs"
                        if (((opcode) == (52)))
                        {
#line 1279 "VectorModule.cs"
                            csharp2cuda_temp_470 = local_any;
                        }
                        else
                        {
#line 1279 "VectorModule.cs"
                            csharp2cuda_temp_470 = false;
                        }
                        if (csharp2cuda_temp_470)
                        {
#line 1280 "VectorModule.cs"
                            atomicExch(&((output)->boolean_value), 1);
                        }
                    }
                }
#line 1281 "VectorModule.cs"
                mathblocks_vector_sync(phase);
#line 1282 "VectorModule.cs"
#line 1282 "VectorModule.cs"
                bool csharp2cuda_temp_471;
#line 1282 "VectorModule.cs"
                if (!(((phase) == (0))))
                {
#line 1282 "VectorModule.cs"
                    csharp2cuda_temp_471 = ((phase) == (3));
                }
                else
                {
#line 1282 "VectorModule.cs"
                    csharp2cuda_temp_471 = true;
                }
#line 1282 "VectorModule.cs"
                bool csharp2cuda_temp_472;
#line 1282 "VectorModule.cs"
                if (csharp2cuda_temp_471)
                {
#line 1282 "VectorModule.cs"
                    csharp2cuda_temp_472 = ((threadIdx.x) == (0));
                }
                else
                {
#line 1282 "VectorModule.cs"
                    csharp2cuda_temp_472 = false;
                }
#line 1282 "VectorModule.cs"
                bool csharp2cuda_temp_473;
#line 1282 "VectorModule.cs"
                if (csharp2cuda_temp_472)
                {
#line 1282 "VectorModule.cs"
                    csharp2cuda_temp_473 = ((opcode) == (55));
                }
                else
                {
#line 1282 "VectorModule.cs"
                    csharp2cuda_temp_473 = false;
                }
                if (csharp2cuda_temp_473)
#line 1283 "VectorModule.cs"
                {
#line 1284 "VectorModule.cs"
#line 1284 "VectorModule.cs"
                    float* csharp2cuda_temp_474 = &((output)->scalar_value);
#line 1284 "VectorModule.cs"
                    int csharp2cuda_temp_475 = (output)->boolean_value;
                    (*(csharp2cuda_temp_474) = ((float)(csharp2cuda_temp_475)));
#line 1285 "VectorModule.cs"
#line 1285 "VectorModule.cs"
                    int* csharp2cuda_temp_476 = &((output)->boolean_value);
                    (*(csharp2cuda_temp_476) = 0);
                }
#line 1287 "VectorModule.cs"
                break;
            }
#line 1289 "VectorModule.cs"
        case 51:
        case 54:
        case 57:
#line 1292 "VectorModule.cs"
#line 1292 "VectorModule.cs"
            int csharp2cuda_temp_477 = (first)->count;
#line 1292 "VectorModule.cs"
            bool csharp2cuda_temp_478 = mathblocks_set_vector_shape(output, csharp2cuda_temp_477, thread);
            if ((!(csharp2cuda_temp_478)))
            {
#line 1293 "VectorModule.cs"
                break;
            }
#line 1294 "VectorModule.cs"
            if (((thread) == (0)))
#line 1295 "VectorModule.cs"
            {
#line 1296 "VectorModule.cs"
#line 1296 "VectorModule.cs"
                int csharp2cuda_temp_479 = (first)->count;
#line 1296 "VectorModule.cs"
                int csharp2cuda_temp_480 = (second)->count;
                if (((csharp2cuda_temp_479) != (csharp2cuda_temp_480)))
                {
#line 1296 "VectorModule.cs"
#line 1296 "VectorModule.cs"
                    int* csharp2cuda_temp_481 = &((output)->valid);
                    (*(csharp2cuda_temp_481) = 0);
                }
            }
#line 1298 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1299 "VectorModule.cs"
            {
#line 1299 "VectorModule.cs"
                bool csharp2cuda_temp_482 = (output)->valid;
#line 1299 "VectorModule.cs"
                int csharp2cuda_temp_483;
#line 1299 "VectorModule.cs"
                if (csharp2cuda_temp_482)
                {
#line 1299 "VectorModule.cs"
                    csharp2cuda_temp_483 = row;
                }
                else
                {
#line 1299 "VectorModule.cs"
                    csharp2cuda_temp_483 = 2147483647;
                }
#line 1299 "VectorModule.cs"
                int index = csharp2cuda_temp_483;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1300 "VectorModule.cs"
#line 1300 "VectorModule.cs"
                    int* csharp2cuda_temp_486 = &((boolean_result)[index]);
#line 1300 "VectorModule.cs"
                    bool csharp2cuda_temp_487;
#line 1300 "VectorModule.cs"
                    if (((opcode) == (51)))
                    {
#line 1300 "VectorModule.cs"
                        bool csharp2cuda_temp_488 = (boolean_a)[index];
#line 1300 "VectorModule.cs"
                        bool csharp2cuda_temp_489;
#line 1300 "VectorModule.cs"
                        if (csharp2cuda_temp_488)
                        {
#line 1300 "VectorModule.cs"
                            csharp2cuda_temp_489 = (boolean_b)[index];
                        }
                        else
                        {
#line 1300 "VectorModule.cs"
                            csharp2cuda_temp_489 = false;
                        }
#line 1300 "VectorModule.cs"
                        csharp2cuda_temp_487 = csharp2cuda_temp_489;
                    }
                    else
                    {
#line 1301 "VectorModule.cs"
                        bool csharp2cuda_temp_490;
#line 1301 "VectorModule.cs"
                        if (((opcode) == (54)))
                        {
#line 1301 "VectorModule.cs"
                            bool csharp2cuda_temp_491 = (boolean_a)[index];
#line 1301 "VectorModule.cs"
                            bool csharp2cuda_temp_492;
#line 1301 "VectorModule.cs"
                            if (!(csharp2cuda_temp_491))
                            {
#line 1301 "VectorModule.cs"
                                csharp2cuda_temp_492 = (boolean_b)[index];
                            }
                            else
                            {
#line 1301 "VectorModule.cs"
                                csharp2cuda_temp_492 = true;
                            }
#line 1301 "VectorModule.cs"
                            csharp2cuda_temp_490 = csharp2cuda_temp_492;
                        }
                        else
                        {
#line 1302 "VectorModule.cs"
                            int csharp2cuda_temp_493 = (boolean_a)[index];
#line 1302 "VectorModule.cs"
                            int csharp2cuda_temp_494 = (boolean_b)[index];
#line 1301 "VectorModule.cs"
                            csharp2cuda_temp_490 = ((csharp2cuda_temp_493) != (csharp2cuda_temp_494));
                        }
#line 1300 "VectorModule.cs"
                        csharp2cuda_temp_487 = csharp2cuda_temp_490;
                    }
                    (*(csharp2cuda_temp_486) = csharp2cuda_temp_487);
#line 1299 "VectorModule.cs"
                    int* csharp2cuda_temp_484 = &(index);
#line 1299 "VectorModule.cs"
                    int csharp2cuda_temp_485 = *(csharp2cuda_temp_484);
                    (*(csharp2cuda_temp_484) = csharp2cuda_i32_add(csharp2cuda_temp_485, threads));
                }
            }
#line 1303 "VectorModule.cs"
            break;
#line 1304 "VectorModule.cs"
        case 53:
#line 1305 "VectorModule.cs"
#line 1305 "VectorModule.cs"
            int csharp2cuda_temp_495 = (first)->count;
#line 1305 "VectorModule.cs"
            bool csharp2cuda_temp_496 = mathblocks_set_vector_shape(output, csharp2cuda_temp_495, thread);
            if ((!(csharp2cuda_temp_496)))
            {
#line 1306 "VectorModule.cs"
                break;
            }
#line 1307 "VectorModule.cs"
            mathblocks_vector_sync(phase);
#line 1308 "VectorModule.cs"
            {
#line 1308 "VectorModule.cs"
                bool csharp2cuda_temp_497 = (output)->valid;
#line 1308 "VectorModule.cs"
                int csharp2cuda_temp_498;
#line 1308 "VectorModule.cs"
                if (csharp2cuda_temp_497)
                {
#line 1308 "VectorModule.cs"
                    csharp2cuda_temp_498 = row;
                }
                else
                {
#line 1308 "VectorModule.cs"
                    csharp2cuda_temp_498 = 2147483647;
                }
#line 1308 "VectorModule.cs"
                int index = csharp2cuda_temp_498;
                while (true)
                {
                    if (!(((index) < (first_count))))
                        break;
#line 1309 "VectorModule.cs"
#line 1309 "VectorModule.cs"
                    int* csharp2cuda_temp_501 = &((boolean_result)[index]);
#line 1309 "VectorModule.cs"
                    bool csharp2cuda_temp_502 = (boolean_a)[index];
                    (*(csharp2cuda_temp_501) = (!(csharp2cuda_temp_502)));
#line 1308 "VectorModule.cs"
                    int* csharp2cuda_temp_499 = &(index);
#line 1308 "VectorModule.cs"
                    int csharp2cuda_temp_500 = *(csharp2cuda_temp_499);
                    (*(csharp2cuda_temp_499) = csharp2cuda_i32_add(csharp2cuda_temp_500, threads));
                }
            }
#line 1310 "VectorModule.cs"
            break;
#line 1311 "VectorModule.cs"
        case 56:
#line 1312 "VectorModule.cs"
            if (((thread) == (0)))
#line 1313 "VectorModule.cs"
            {
#line 1314 "VectorModule.cs"
                int count = 0;
#line 1316 "VectorModule.cs"
                {
#line 1316 "VectorModule.cs"
                    int index = 0;
                    while (true)
                    {
#line 1316 "VectorModule.cs"
                        int csharp2cuda_temp_504 = (first)->count;
                        if (!(((index) < (csharp2cuda_temp_504))))
                            break;
#line 1317 "VectorModule.cs"
                        {
#line 1318 "VectorModule.cs"
#line 1318 "VectorModule.cs"
                            bool csharp2cuda_temp_505 = (boolean_a)[index];
                            if ((!(csharp2cuda_temp_505)))
                            {
#line 1319 "VectorModule.cs"
                                goto csharp2cuda_for_continue_33;
                            }
#line 1320 "VectorModule.cs"
                            if (mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(count)), ((long long)(1)))))
                            {
#line 1321 "VectorModule.cs"
#line 1321 "VectorModule.cs"
                                float* csharp2cuda_temp_506 = &((result)[count]);
                                (*(csharp2cuda_temp_506) = ((float)(index)));
                            }
#line 1322 "VectorModule.cs"
#line 1322 "VectorModule.cs"
                            int* csharp2cuda_temp_507 = &(count);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_507));
                        }
                        csharp2cuda_for_continue_33:
#line 1316 "VectorModule.cs"
                        int* csharp2cuda_temp_503 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_503));
                    }
                }
#line 1324 "VectorModule.cs"
#line 1324 "VectorModule.cs"
                bool csharp2cuda_temp_508 = mathblocks_set_vector_shape(output, count, thread);
                if ((!(csharp2cuda_temp_508)))
                {
#line 1325 "VectorModule.cs"
                    break;
                }
            }
#line 1327 "VectorModule.cs"
            break;
#line 1328 "VectorModule.cs"
        default:
#line 1329 "VectorModule.cs"
            if (((thread) == (0)))
            {
#line 1329 "VectorModule.cs"
#line 1329 "VectorModule.cs"
                int* csharp2cuda_temp_509 = &((output)->valid);
                (*(csharp2cuda_temp_509) = 0);
            }
#line 1330 "VectorModule.cs"
            break;
    }
}

#line 625 "VectorModule.cs"
__device__ float mathblocks_vector_rank_at(
    const float* values,
    int count,
    int position)
#line 630 "VectorModule.cs"
{
#line 631 "VectorModule.cs"
    int less = 0;
#line 632 "VectorModule.cs"
    int equal = 0;
#line 633 "VectorModule.cs"
    {
#line 633 "VectorModule.cs"
        int other = 0;
        while (true)
        {
            if (!(((other) < (count))))
                break;
#line 634 "VectorModule.cs"
            {
#line 635 "VectorModule.cs"
#line 635 "VectorModule.cs"
                float csharp2cuda_temp_1 = (values)[other];
#line 635 "VectorModule.cs"
                float csharp2cuda_temp_2 = (values)[position];
                if (((csharp2cuda_temp_1) < (csharp2cuda_temp_2)))
                {
#line 635 "VectorModule.cs"
#line 635 "VectorModule.cs"
                    int* csharp2cuda_temp_3 = &(less);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                }
                else
                {
#line 636 "VectorModule.cs"
#line 636 "VectorModule.cs"
                    float csharp2cuda_temp_4 = (values)[other];
#line 636 "VectorModule.cs"
                    float csharp2cuda_temp_5 = (values)[position];
                    if (((csharp2cuda_temp_4) == (csharp2cuda_temp_5)))
                    {
#line 636 "VectorModule.cs"
#line 636 "VectorModule.cs"
                        int* csharp2cuda_temp_6 = &(equal);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                    }
                }
            }
#line 633 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(other);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 638 "VectorModule.cs"
#line 638 "VectorModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(__fadd_rn(((float)(equal)), 1.0f), 2.0f);
    return __fadd_rn(((float)(less)), csharp2cuda_temp_7);
}

#line 641 "VectorModule.cs"
__device__ void mathblocks_vector_standardize_moments(
    const float* values,
    int count,
    float* mean,
    float* deviation,
    float* scale)
#line 648 "VectorModule.cs"
{
#line 650 "VectorModule.cs"
    float power = mathblocks_square_values_scale(values, count, 16);
#line 651 "VectorModule.cs"
    float csharp2cuda_temp_0 = mathblocks_scaled_sum(values, count, power);
#line 651 "VectorModule.cs"
    float average = __fdiv_rn(csharp2cuda_temp_0, ((float)(count)));
#line 652 "VectorModule.cs"
    float variance = 0.0f;
#line 653 "VectorModule.cs"
    {
#line 653 "VectorModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 654 "VectorModule.cs"
            {
#line 655 "VectorModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
#line 655 "VectorModule.cs"
                float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_2, power), average);
#line 656 "VectorModule.cs"
#line 656 "VectorModule.cs"
                float* csharp2cuda_temp_3 = &(variance);
#line 656 "VectorModule.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, __fmul_rn(difference, difference)));
            }
#line 653 "VectorModule.cs"
            int* csharp2cuda_temp_1 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 658 "VectorModule.cs"
#line 658 "VectorModule.cs"
    float* csharp2cuda_temp_5 = &(variance);
#line 658 "VectorModule.cs"
    float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
    (*(csharp2cuda_temp_5) = __fdiv_rn(csharp2cuda_temp_6, ((float)(count))));
#line 659 "VectorModule.cs"
#line 659 "VectorModule.cs"
    float* csharp2cuda_temp_7 = mean;
    (*(csharp2cuda_temp_7) = average);
#line 660 "VectorModule.cs"
#line 660 "VectorModule.cs"
    float* csharp2cuda_temp_8 = scale;
    (*(csharp2cuda_temp_8) = power);
#line 662 "VectorModule.cs"
#line 662 "VectorModule.cs"
    float* csharp2cuda_temp_9 = deviation;
    (*(csharp2cuda_temp_9) = mathblocks_square_root(variance));
}

#line 668 "VectorModule.cs"
__device__ void mathblocks_vector_sync(int phase)
#line 670 "VectorModule.cs"
{
#line 671 "VectorModule.cs"
    if (((phase) != (2)))
    {
#line 672 "VectorModule.cs"
        __syncthreads();
    }
}