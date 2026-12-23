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

#line 115 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockMaskedExtreme_OrderKey_feb6adac3f06fece(float value);

#line 25 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockMaskedExtreme_Rows_cace072bef961918(
    float* x,
    int* presence,
    int width,
    int maxMissing,
    bool maximum,
    bool position,
    int rowBegin,
    int rowEnd,
    int* deque,
    float fill,
    bool emitFlags,
    float* values,
    int* flags);

#line 35 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_GatherFlags_65ed1edc65eb1945(int* values, int start, int* offsets, int count, int* scratch);

#line 28 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_GatherValues_2a8392fabd147ae0(float* values, int start, int* offsets, int count, float* scratch);

#line 42 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_IsAdmissible_1989fd809817ef90(bool lastPresent, int width, int count, int maxMissing);

#line 48 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_OriginalOffset_c05ef3c7cf81e595(int* offsets, int count, int gathered);

#line 13 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_Positions_0a8cf6154aa1153b(int* presence, int start, int width, int* offsets);

#line 68 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_Result_890e983a7be64da4(int mapsIndex, float value, int* offsets, int count);

#line 58 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_Row_a013e119fec906fb(int* presence, int end, int width, int maxMissing, int* offsets);

#line 142 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Deviation_44f02818f1246434(unsigned long long* words, int* counts, int capacity, float* sorted, int width, float median);

#line 136 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(unsigned long long* words, int* counts, int capacity, float* sorted, int k, float median);

#line 115 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_FirstMaximum_eff31c8c83c05e95(unsigned long long* words, int* counts, int capacity, float* sorted, int width);

#line 101 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Interpolate_988dee368cd25490(unsigned long long* words, float* sorted, int rank, int width, float probability);

#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ unsigned long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Key_506b6a19d12f414c(float value, int position);

#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Place_13b3f5afa0862d1c(int kind, int side, int width, float probability);

#line 75 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Seek_5788d924d55d3ff1(unsigned long long* words, int* cursor, int side, int place, int width);

#line 50 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Start_ae1c7f13b7c0c47f(int kind, unsigned long long* words, int* counts, int capacity, int width, float probability, int* cursor);

#line 60 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Track_9e85800d3700e31c(int* cursor, int changed, int change);

#line 28 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Value_41f7dca46d3f1b4a(
    int kind,
    unsigned long long* words,
    int* counts,
    int capacity,
    float* sorted,
    int width,
    float probability,
    int* cursor);

#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Add_f9aee319a006c9b4(unsigned long long* words, int* counts, int capacity, int rank);

#line 21 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Clear_b4f1dffbb6be6302(unsigned long long* words, int* counts, int capacity);

#line 17 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CoarseLength_57503cc394678e48(int capacity);

#line 125 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountBelow_6925fd6819eed9a1(unsigned long long* words, int* counts, int capacity, int rank);

#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountLength_5aa741d781c2c2d8(int capacity);

#line 46 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(unsigned long long* words, int* counts, int capacity, int k);

#line 93 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(unsigned long long* words, int rank);

#line 106 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Previous_f3ff78cc329d3528(unsigned long long* words, int rank);

#line 38 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Remove_ea4f08110bb8f15d(unsigned long long* words, int* counts, int capacity, int rank);

#line 15 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_WordCount_a65a66bb09eb825c(int capacity);

#line 1101 "WindowModule.cs"
__device__ void mathblocks_window_accurate_rows(
    int source,
    const float* x,
    int width,
    int first_row,
    int last_row,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    long long* scratch);

#line 1671 "WindowModule.cs"
__device__ void mathblocks_window_clear_owned(
    const float* a,
    int first_row,
    int last_row,
    MathBlockSlot* output);

#line 1922 "WindowModule.cs"
__device__ void mathblocks_window_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 281 "WindowModule.cs"
__device__ bool mathblocks_window_distance_correlation(
    const float* left_values,
    const float* right_values,
    int count,
    float* row_means,
    float* value);

#line 255 "WindowModule.cs"
__device__ float mathblocks_window_distance_row_means(
    const float* values,
    int count,
    float scale,
    float* row_means);

#line 1057 "WindowModule.cs"
__device__ void mathblocks_window_divide_by_integer(float h, float l, int width, float* qh, float* ql);

#line 804 "WindowModule.cs"
__device__ void mathblocks_window_exact_add(long long* accumulator, float value, int shift, bool subtract);

#line 847 "WindowModule.cs"
__device__ void mathblocks_window_exact_add_square(long long* accumulator, float value, bool subtract);

#line 745 "WindowModule.cs"
__device__ int mathblocks_window_exact_add_to(long long* target, float value, int shift, bool subtract);

#line 908 "WindowModule.cs"
__device__ bool mathblocks_window_exact_any_below(const long long* value, int lowest, int position);

#line 894 "WindowModule.cs"
__device__ long long mathblocks_window_exact_bits(const long long* value, int position, int count);

#line 783 "WindowModule.cs"
__device__ long long mathblocks_window_exact_carry(long long* target, int first, int last);

#line 734 "WindowModule.cs"
__device__ void mathblocks_window_exact_clear(long long* accumulator);

#line 874 "WindowModule.cs"
__device__ int mathblocks_window_exact_load(long long* accumulator, bool* negative);

#line 797 "WindowModule.cs"
__device__ void mathblocks_window_exact_negate(long long* target, int first, int last);

#line 960 "WindowModule.cs"
__device__ void mathblocks_window_exact_read_pair(long long* accumulator, float* high, float* low, bool* zero);

#line 1001 "WindowModule.cs"
__device__ float mathblocks_window_exact_read_quotient(long long* accumulator, int divisor);

#line 924 "WindowModule.cs"
__device__ float mathblocks_window_exact_round(const long long* value, int lowest, int top, bool sticky);

#line 1038 "WindowModule.cs"
__device__ void mathblocks_window_fast_two_sum(float a, float b, float* s, float* e);

#line 1286 "WindowModule.cs"
__device__ void mathblocks_window_group_ranks(
    const float* group,
    int size,
    unsigned char* pool,
    int* rank,
    float* sorted,
    int lane,
    int lanes);

#line 323 "WindowModule.cs"
__device__ void mathblocks_window_heap_sift(float* values, int root, int end);

#line 343 "WindowModule.cs"
__device__ void mathblocks_window_heap_sort(float* values, int count);

#line 1091 "WindowModule.cs"
__device__ bool mathblocks_window_in_range(float value, float largest);

#line 1208 "WindowModule.cs"
__device__ bool mathblocks_window_is_order(int source);

#line 1248 "WindowModule.cs"
__device__ void mathblocks_window_key_sort(unsigned long long* keys, int count);

#line 1652 "WindowModule.cs"
__device__ long long mathblocks_window_masked_scratch_count(int index, int width);

#line 1547 "WindowModule.cs"
__device__ int mathblocks_window_masked_source(int index);

#line 1216 "WindowModule.cs"
__device__ long long mathblocks_window_order_group(int width, int lanes);

#line 1363 "WindowModule.cs"
__device__ void mathblocks_window_order_rows(
    int source,
    const float* x,
    int count,
    int width,
    float probability,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    unsigned char* pool,
    int lane,
    int lanes,
    int block,
    int blocks,
    bool rolling,
    MathBlockSlot* output);

#line 1235 "WindowModule.cs"
__device__ long long mathblocks_window_order_scratch_count(int width, int lanes);

#line 1225 "WindowModule.cs"
__device__ long long mathblocks_window_order_set_bytes(long long capacity);

#line 728 "WindowModule.cs"
__device__ float mathblocks_window_power_of_two(int exponent);

#line 1532 "WindowModule.cs"
__device__ void mathblocks_window_publish(MathBlockSlot* output, bool valid, int count, int thread);

#line 391 "WindowModule.cs"
__device__ void mathblocks_window_ranks(
    const float* a,
    const float* b,
    int count,
    float* scratch);

#line 1464 "WindowModule.cs"
__device__ void mathblocks_window_rolling_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 1695 "WindowModule.cs"
__device__ void mathblocks_window_run(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int thread,
    int threads,
    int scratch_capacity,
    int phase);

#line 220 "WindowModule.cs"
__device__ long long mathblocks_window_scratch_count(int source, int width);

#line 440 "WindowModule.cs"
__device__ float mathblocks_window_scratch_median(float* scratch, int count);

#line 195 "WindowModule.cs"
__device__ int mathblocks_window_series_count(int source);

#line 359 "WindowModule.cs"
__device__ float mathblocks_window_sorted_rank(const float* sorted, int count, float value);

#line 162 "WindowModule.cs"
__device__ int mathblocks_window_source_arity(int source);

#line 823 "WindowModule.cs"
__device__ void mathblocks_window_split(float a, float* high, float* low);

#line 1046 "WindowModule.cs"
__device__ void mathblocks_window_square(float h, float l, float* sh, float* sl);

#line 449 "WindowModule.cs"
__device__ bool mathblocks_window_standardize_last(
    const float* values,
    int count,
    float* value);

#line 1070 "WindowModule.cs"
__device__ float mathblocks_window_subtract_rounded(float ah, float al, float bh, float bl);

#line 832 "WindowModule.cs"
__device__ void mathblocks_window_two_product(float a, float b, float* p, float* e);

#line 1029 "WindowModule.cs"
__device__ void mathblocks_window_two_sum(float a, float b, float* s, float* e);

#line 482 "WindowModule.cs"
__device__ bool mathblocks_window_value(
    int source,
    const float* a,
    const float* b,
    const int* flags,
    int count,
    const MathBlockSlot* first_parameter,
    const MathBlockSlot* second_parameter,
    float* scratch,
    float* strided_scratch,
    int scratch_stride,
    float* value);

#line 115 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockMaskedExtreme_OrderKey_feb6adac3f06fece(float value)
#line 116 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
{
#line 117 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
    int bits = __float_as_int(value);
#line 118 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
#line 118 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
    int csharp2cuda_temp_0;
#line 118 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
    if (((bits) >= (0)))
    {
#line 118 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
        csharp2cuda_temp_0 = bits;
    }
    else
    {
#line 118 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_xor(bits, 2147483647);
    }
    return csharp2cuda_temp_0;
}

#line 25 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockMaskedExtreme_Rows_cace072bef961918(
    float* x,
    int* presence,
    int width,
    int maxMissing,
    bool maximum,
    bool position,
    int rowBegin,
    int rowEnd,
    int* deque,
    float fill,
    bool emitFlags,
    float* values,
    int* flags)
#line 39 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
{
#line 40 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
    int row = rowBegin;
#line 41 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
    while (true)
    {
#line 41 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
        bool csharp2cuda_temp_0;
#line 41 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
        if (((row) < (rowEnd)))
        {
#line 41 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
            csharp2cuda_temp_0 = ((row) < (csharp2cuda_i32_sub(width, 1)));
        }
        else
        {
#line 41 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
            csharp2cuda_temp_0 = false;
        }
        if (!(csharp2cuda_temp_0))
            break;
#line 42 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
        {
#line 43 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
            if (emitFlags)
            {
#line 44 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
#line 44 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                int* csharp2cuda_temp_1 = &((flags)[row]);
                (*(csharp2cuda_temp_1) = 0);
            }
            else
            {
#line 46 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
#line 46 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                float* csharp2cuda_temp_2 = &((values)[row]);
                (*(csharp2cuda_temp_2) = fill);
            }
#line 47 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
#line 47 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
            int* csharp2cuda_temp_3 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
        }
    }
#line 49 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
    if (((row) >= (rowEnd)))
    {
#line 50 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
        return;
    }
#line 52 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
    int firstRow = row;
#line 53 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
    int head = 0;
#line 54 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
    int size = 0;
#line 55 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
    int absent = 0;
#line 56 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
    {
#line 56 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
        int slot = csharp2cuda_i32_add(csharp2cuda_i32_sub(firstRow, width), 1);
        while (true)
        {
            if (!(((slot) < (rowEnd))))
                break;
#line 57 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
            {
#line 58 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                int windowStart = csharp2cuda_i32_add(csharp2cuda_i32_sub(slot, width), 1);
#line 60 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
#line 60 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                bool csharp2cuda_temp_5;
#line 60 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                if (((csharp2cuda_i32_sub(slot, width)) >= (csharp2cuda_i32_add(csharp2cuda_i32_sub(firstRow, width), 1))))
                {
#line 60 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    int csharp2cuda_temp_6 = (presence)[csharp2cuda_i32_sub(slot, width)];
#line 60 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    csharp2cuda_temp_5 = ((csharp2cuda_temp_6) == (0));
                }
                else
                {
#line 60 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    csharp2cuda_temp_5 = false;
                }
                if (csharp2cuda_temp_5)
                {
#line 61 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
#line 61 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    int* csharp2cuda_temp_7 = &(absent);
                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_7));
                }
#line 62 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
#line 62 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                bool csharp2cuda_temp_8;
#line 62 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                if (((size) > (0)))
                {
#line 62 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    int csharp2cuda_temp_9 = (deque)[head];
#line 62 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    csharp2cuda_temp_8 = ((csharp2cuda_temp_9) < (windowStart));
                }
                else
                {
#line 62 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    csharp2cuda_temp_8 = false;
                }
                if (csharp2cuda_temp_8)
#line 63 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                {
#line 64 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
#line 64 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    int* csharp2cuda_temp_10 = &(head);
#line 64 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    int csharp2cuda_temp_11;
#line 64 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    if (((csharp2cuda_i32_add(head, 1)) == (width)))
                    {
#line 64 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                        csharp2cuda_temp_11 = 0;
                    }
                    else
                    {
#line 64 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                        csharp2cuda_temp_11 = csharp2cuda_i32_add(head, 1);
                    }
                    (*(csharp2cuda_temp_10) = csharp2cuda_temp_11);
#line 65 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
#line 65 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    int* csharp2cuda_temp_12 = &(size);
                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_12));
                }
#line 67 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
#line 67 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                int csharp2cuda_temp_13 = (presence)[slot];
                if (((csharp2cuda_temp_13) == (0)))
#line 68 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                {
#line 69 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
#line 69 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    int* csharp2cuda_temp_14 = &(absent);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
                }
                else
#line 72 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                {
#line 73 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    float value = (x)[slot];
#line 74 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    while (true)
                    {
                        if (!(((size) > (0))))
                            break;
#line 75 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                        {
#line 76 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                            int tail = csharp2cuda_i32_sub(csharp2cuda_i32_add(head, size), 1);
#line 77 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                            if (((tail) >= (width)))
                            {
#line 78 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
#line 78 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                                int* csharp2cuda_temp_15 = &(tail);
#line 78 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                                int csharp2cuda_temp_16 = *(csharp2cuda_temp_15);
                                (*(csharp2cuda_temp_15) = csharp2cuda_i32_sub(csharp2cuda_temp_16, width));
                            }
#line 79 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                            int csharp2cuda_temp_17 = (deque)[tail];
#line 79 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                            float last = (x)[csharp2cuda_temp_17];
#line 80 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                            bool pop;
#line 81 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                            if (position)
                            {
#line 82 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
#line 82 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                                bool* csharp2cuda_temp_18 = &(pop);
#line 82 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                                bool csharp2cuda_temp_19;
#line 82 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                                if (maximum)
                                {
#line 82 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                                    csharp2cuda_temp_19 = ((last) < (value));
                                }
                                else
                                {
#line 82 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                                    csharp2cuda_temp_19 = ((last) > (value));
                                }
                                (*(csharp2cuda_temp_18) = csharp2cuda_temp_19);
                            }
                            else
                            {
#line 84 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
#line 84 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                                bool* csharp2cuda_temp_20 = &(pop);
#line 84 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                                bool csharp2cuda_temp_21;
#line 84 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                                if (maximum)
                                {
#line 84 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                                    csharp2cuda_temp_21 = ((cs2cuda_Supprocom_MathBlocks_MathBlockMaskedExtreme_OrderKey_feb6adac3f06fece(last)) <= (cs2cuda_Supprocom_MathBlocks_MathBlockMaskedExtreme_OrderKey_feb6adac3f06fece(value)));
                                }
                                else
                                {
#line 84 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                                    csharp2cuda_temp_21 = ((cs2cuda_Supprocom_MathBlocks_MathBlockMaskedExtreme_OrderKey_feb6adac3f06fece(last)) >= (cs2cuda_Supprocom_MathBlocks_MathBlockMaskedExtreme_OrderKey_feb6adac3f06fece(value)));
                                }
                                (*(csharp2cuda_temp_20) = csharp2cuda_temp_21);
                            }
#line 85 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                            if ((!(pop)))
                            {
#line 86 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                                break;
                            }
#line 87 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
#line 87 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                            int* csharp2cuda_temp_22 = &(size);
                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_22));
                        }
                    }
#line 89 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    int place = csharp2cuda_i32_add(head, size);
#line 90 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    if (((place) >= (width)))
                    {
#line 91 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
#line 91 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                        int* csharp2cuda_temp_23 = &(place);
#line 91 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                        int csharp2cuda_temp_24 = *(csharp2cuda_temp_23);
                        (*(csharp2cuda_temp_23) = csharp2cuda_i32_sub(csharp2cuda_temp_24, width));
                    }
#line 92 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
#line 92 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    int* csharp2cuda_temp_25 = &((deque)[place]);
                    (*(csharp2cuda_temp_25) = slot);
#line 93 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
#line 93 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    int* csharp2cuda_temp_26 = &(size);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_26));
                }
#line 95 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                if (((slot) < (firstRow)))
                {
#line 96 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    goto csharp2cuda_for_continue_0;
                }
#line 97 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                int csharp2cuda_temp_27 = (presence)[slot];
#line 97 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                bool csharp2cuda_temp_28;
#line 97 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                if (((csharp2cuda_temp_27) != (0)))
                {
#line 97 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    csharp2cuda_temp_28 = ((absent) <= (maxMissing));
                }
                else
                {
#line 97 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    csharp2cuda_temp_28 = false;
                }
#line 97 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                bool computed = csharp2cuda_temp_28;
#line 98 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                if (emitFlags)
#line 99 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                {
#line 100 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
#line 100 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    int* csharp2cuda_temp_29 = &((flags)[slot]);
#line 100 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    int csharp2cuda_temp_30;
#line 100 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    if (computed)
                    {
#line 100 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                        csharp2cuda_temp_30 = 1;
                    }
                    else
                    {
#line 100 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                        csharp2cuda_temp_30 = 0;
                    }
                    (*(csharp2cuda_temp_29) = csharp2cuda_temp_30);
                }
                else
                {
#line 102 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    if (computed)
#line 103 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    {
#line 104 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                        int extreme = (deque)[head];
#line 105 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
#line 105 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                        float* csharp2cuda_temp_31 = &((values)[slot]);
#line 105 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                        float csharp2cuda_temp_32;
#line 105 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                        if (position)
                        {
#line 105 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                            csharp2cuda_temp_32 = ((float)(csharp2cuda_i32_sub(extreme, windowStart)));
                        }
                        else
                        {
#line 105 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                            csharp2cuda_temp_32 = (x)[extreme];
                        }
                        (*(csharp2cuda_temp_31) = csharp2cuda_temp_32);
                    }
                    else
#line 108 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                    {
#line 109 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
#line 109 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
                        float* csharp2cuda_temp_33 = &((values)[slot]);
                        (*(csharp2cuda_temp_33) = fill);
                    }
                }
            }
            csharp2cuda_for_continue_0:
#line 56 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedExtreme.cs"
            int* csharp2cuda_temp_4 = &(slot);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
        }
    }
}

#line 35 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_GatherFlags_65ed1edc65eb1945(int* values, int start, int* offsets, int count, int* scratch)
#line 36 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
{
#line 37 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    {
#line 37 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 38 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
#line 38 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
            int* csharp2cuda_temp_1 = &((scratch)[index]);
#line 38 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
            int csharp2cuda_temp_2 = (offsets)[index];
#line 38 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
            int csharp2cuda_temp_3 = (values)[csharp2cuda_i32_add(start, csharp2cuda_temp_2)];
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_3);
#line 37 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 28 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_GatherValues_2a8392fabd147ae0(float* values, int start, int* offsets, int count, float* scratch)
#line 29 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
{
#line 30 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    {
#line 30 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 31 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
#line 31 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
            float* csharp2cuda_temp_1 = &((scratch)[index]);
#line 31 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
            int csharp2cuda_temp_2 = (offsets)[index];
#line 31 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
            float csharp2cuda_temp_3 = (values)[csharp2cuda_i32_add(start, csharp2cuda_temp_2)];
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_3);
#line 30 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 42 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_IsAdmissible_1989fd809817ef90(bool lastPresent, int width, int count, int maxMissing)
#line 43 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
{
#line 44 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
#line 44 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    bool csharp2cuda_temp_0;
#line 44 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    if (lastPresent)
    {
#line 44 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_i32_sub(width, count)) <= (maxMissing));
    }
    else
    {
#line 44 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
        csharp2cuda_temp_0 = false;
    }
    return csharp2cuda_temp_0;
}

#line 48 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_OriginalOffset_c05ef3c7cf81e595(int* offsets, int count, int gathered)
#line 49 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
{
#line 50 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
#line 50 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    bool csharp2cuda_temp_0;
#line 50 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    if (!(((gathered) < (0))))
    {
#line 50 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
        csharp2cuda_temp_0 = ((gathered) >= (count));
    }
    else
    {
#line 50 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 51 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
        return csharp2cuda_i32_neg(1);
    }
#line 52 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    return (offsets)[gathered];
}

#line 13 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_Positions_0a8cf6154aa1153b(int* presence, int start, int width, int* offsets)
#line 14 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
{
#line 15 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    int count = 0;
#line 16 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    {
#line 16 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
        int slot = 0;
        while (true)
        {
            if (!(((slot) < (width))))
                break;
#line 17 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
            {
#line 18 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
#line 18 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
                int csharp2cuda_temp_1 = (presence)[csharp2cuda_i32_add(start, slot)];
                if (((csharp2cuda_temp_1) != (0)))
#line 19 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
                {
#line 20 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
#line 20 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
                    int* csharp2cuda_temp_2 = &((offsets)[count]);
                    (*(csharp2cuda_temp_2) = slot);
#line 21 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
#line 21 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
                    int* csharp2cuda_temp_3 = &(count);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                }
            }
#line 16 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
            int* csharp2cuda_temp_0 = &(slot);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 24 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    return count;
}

#line 68 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_Result_890e983a7be64da4(int mapsIndex, float value, int* offsets, int count)
#line 69 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
{
#line 70 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    if (((mapsIndex) == (0)))
    {
#line 71 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
        return value;
    }
#line 72 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
#line 72 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    int csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_OriginalOffset_c05ef3c7cf81e595(offsets, count, csharp2cuda_f64_to_i32(value));
    return ((float)(csharp2cuda_temp_0));
}

#line 58 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_Row_a013e119fec906fb(int* presence, int end, int width, int maxMissing, int* offsets)
#line 59 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
{
#line 60 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
#line 60 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    int csharp2cuda_temp_0 = (presence)[end];
    if (((csharp2cuda_temp_0) == (0)))
    {
#line 61 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
        return csharp2cuda_i32_neg(1);
    }
#line 62 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    int count = cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_Positions_0a8cf6154aa1153b(presence, csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1), width, offsets);
#line 63 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
#line 63 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    int csharp2cuda_temp_1;
#line 63 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    if (cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_IsAdmissible_1989fd809817ef90(true, width, count, maxMissing))
    {
#line 63 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
        csharp2cuda_temp_1 = count;
    }
    else
    {
#line 63 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_neg(1);
    }
    return csharp2cuda_temp_1;
}

#line 142 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Deviation_44f02818f1246434(unsigned long long* words, int* counts, int capacity, float* sorted, int width, float median)
#line 143 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 144 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float position = __fmul_rn(0.5f, ((float)(csharp2cuda_i32_sub(width, 1))));
#line 145 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int lower = csharp2cuda_f64_to_i32(floorf(position));
#line 146 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
#line 147 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float weight = __fsub_rn(position, ((float)(lower)));
#line 148 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((width) == (1)))
    {
#line 149 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        return cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(words, counts, capacity, sorted, 0, median);
    }
#line 150 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int split = csharp2cuda_i32_add(lower, 1);
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, lower);
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float csharp2cuda_temp_1 = (sorted)[csharp2cuda_temp_0];
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    bool csharp2cuda_temp_2;
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((csharp2cuda_temp_1) <= (median)))
    {
#line 153 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, split);
#line 153 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_4 = (sorted)[csharp2cuda_temp_3];
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_2 = ((csharp2cuda_temp_4) >= (median));
    }
    else
    {
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_2 = false;
    }
    if ((!(csharp2cuda_temp_2)))
#line 154 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 155 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int low = 0;
#line 156 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int high = capacity;
#line 157 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        while (true)
        {
            if (!(((low) < (high))))
                break;
#line 158 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            {
#line 159 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int middle = csharp2cuda_i32_add(low, csharp2cuda_i32_shr(csharp2cuda_i32_sub(high, low), 1));
#line 160 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 160 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                float csharp2cuda_temp_5 = (sorted)[middle];
                if (((csharp2cuda_temp_5) < (median)))
                {
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    int* csharp2cuda_temp_6 = &(low);
                    (*(csharp2cuda_temp_6) = csharp2cuda_i32_add(middle, 1));
                }
                else
                {
#line 163 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 163 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    int* csharp2cuda_temp_7 = &(high);
                    (*(csharp2cuda_temp_7) = middle);
                }
            }
        }
#line 165 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 165 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int* csharp2cuda_temp_8 = &(split);
#line 165 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_9 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountBelow_6925fd6819eed9a1(words, counts, capacity, low);
        (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
    }
#line 167 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int take = csharp2cuda_i32_add(lower, 1);
#line 168 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int right = csharp2cuda_i32_sub(width, split);
#line 169 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_10;
#line 169 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((take) > (right)))
    {
#line 169 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_10 = csharp2cuda_i32_sub(take, right);
    }
    else
    {
#line 169 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_10 = 0;
    }
#line 169 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int from = csharp2cuda_temp_10;
#line 170 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_11;
#line 170 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((take) < (split)))
    {
#line 170 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_11 = take;
    }
    else
    {
#line 170 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_11 = split;
    }
#line 170 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int to = csharp2cuda_temp_11;
#line 171 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    while (true)
    {
        if (!(((from) < (to))))
            break;
#line 172 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 173 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int middle = csharp2cuda_i32_add(from, csharp2cuda_i32_shr(csharp2cuda_i32_sub(to, from), 1));
#line 174 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 174 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float csharp2cuda_temp_12 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(words, counts, capacity, sorted, csharp2cuda_i32_sub(csharp2cuda_i32_sub(split, 1), middle), median);
#line 175 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float csharp2cuda_temp_13 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(words, counts, capacity, sorted, csharp2cuda_i32_sub(csharp2cuda_i32_add(split, lower), middle), median);
            if (((csharp2cuda_temp_12) < (csharp2cuda_temp_13)))
            {
#line 176 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 176 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_14 = &(from);
                (*(csharp2cuda_temp_14) = csharp2cuda_i32_add(middle, 1));
            }
            else
            {
#line 178 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 178 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_15 = &(to);
                (*(csharp2cuda_temp_15) = middle);
            }
        }
    }
#line 180 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int taken = from;
#line 181 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int fromRight = csharp2cuda_i32_sub(take, taken);
#line 182 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float lowerValue = 0.0f;
#line 183 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((taken) > (0)))
    {
#line 184 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 184 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float* csharp2cuda_temp_16 = &(lowerValue);
#line 184 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_17 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(words, counts, capacity, sorted, csharp2cuda_i32_sub(split, taken), median);
        (*(csharp2cuda_temp_16) = csharp2cuda_temp_17);
    }
#line 185 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((fromRight) > (0)))
    {
#line 186 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 186 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float* csharp2cuda_temp_18 = &(lowerValue);
#line 186 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_19 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(words, counts, capacity, sorted, csharp2cuda_i32_sub(csharp2cuda_i32_add(split, fromRight), 1), median);
        (*(csharp2cuda_temp_18) = csharp2cuda_f32_maximum(lowerValue, csharp2cuda_temp_19));
    }
#line 187 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float upperValue = lowerValue;
#line 188 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((upper) != (lower)))
#line 189 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 190 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 190 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float* csharp2cuda_temp_20 = &(upperValue);
        (*(csharp2cuda_temp_20) = __int_as_float(csharp2cuda_i32_from_bits(0x7f800000u)));
#line 191 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (((taken) < (split)))
        {
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float* csharp2cuda_temp_21 = &(upperValue);
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float csharp2cuda_temp_22 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(words, counts, capacity, sorted, csharp2cuda_i32_sub(csharp2cuda_i32_sub(split, 1), taken), median);
            (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
        }
#line 193 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (((fromRight) < (right)))
        {
#line 194 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 194 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float* csharp2cuda_temp_23 = &(upperValue);
#line 194 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float csharp2cuda_temp_24 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(words, counts, capacity, sorted, csharp2cuda_i32_add(split, fromRight), median);
            (*(csharp2cuda_temp_23) = csharp2cuda_f32_minimum(upperValue, csharp2cuda_temp_24));
        }
    }
#line 196 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return __fadd_rn(__fmul_rn(lowerValue, __fsub_rn(1.0f, weight)), __fmul_rn(upperValue, weight));
}

#line 136 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(unsigned long long* words, int* counts, int capacity, float* sorted, int k, float median)
#line 136 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, k);
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float csharp2cuda_temp_1 = (sorted)[csharp2cuda_temp_0];
    return fabsf(__fsub_rn(csharp2cuda_temp_1, median));
}

#line 115 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_FirstMaximum_eff31c8c83c05e95(unsigned long long* words, int* counts, int capacity, float* sorted, int width)
#line 116 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 117 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int rank = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, csharp2cuda_i32_sub(width, 1));
#line 118 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float value = (sorted)[rank];
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((value) != (0.0f)))
    {
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        return value;
    }
#line 121 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int low = 0;
#line 122 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int high = rank;
#line 123 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    while (true)
    {
        if (!(((low) < (high))))
            break;
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 125 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int middle = csharp2cuda_i32_add(low, csharp2cuda_i32_shr(csharp2cuda_i32_sub(high, low), 1));
#line 126 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 126 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float csharp2cuda_temp_0 = (sorted)[middle];
            if (((csharp2cuda_temp_0) < (0.0f)))
            {
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_1 = &(low);
                (*(csharp2cuda_temp_1) = csharp2cuda_i32_add(middle, 1));
            }
            else
            {
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_2 = &(high);
                (*(csharp2cuda_temp_2) = middle);
            }
        }
    }
#line 131 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int earliest = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountBelow_6925fd6819eed9a1(words, counts, capacity, low);
#line 132 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 132 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, earliest);
    return (sorted)[csharp2cuda_temp_3];
}

#line 101 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Interpolate_988dee368cd25490(unsigned long long* words, float* sorted, int rank, int width, float probability)
#line 102 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 103 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(width, 1))));
#line 104 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int lower = csharp2cuda_f64_to_i32(floorf(position));
#line 105 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
#line 106 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float weight = __fsub_rn(position, ((float)(lower)));
#line 107 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float lowerValue = (sorted)[rank];
#line 108 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((width) == (1)))
    {
#line 109 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        return lowerValue;
    }
#line 110 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float csharp2cuda_temp_0;
#line 110 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((upper) == (lower)))
    {
#line 110 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = lowerValue;
    }
    else
    {
#line 110 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(words, rank);
#line 110 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = (sorted)[csharp2cuda_temp_1];
    }
#line 110 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float upperValue = csharp2cuda_temp_0;
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return __fadd_rn(__fmul_rn(lowerValue, __fsub_rn(1.0f, weight)), __fmul_rn(upperValue, weight));
}

#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ unsigned long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Key_506b6a19d12f414c(float value, int position)
#line 20 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 21 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_0;
#line 21 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((value) == (0.0f)))
    {
#line 21 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = 0;
    }
    else
    {
#line 21 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = __float_as_int(value);
    }
#line 21 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int bits = csharp2cuda_temp_0;
#line 22 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    unsigned int csharp2cuda_temp_1;
#line 22 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((bits) < (0)))
    {
#line 22 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_1 = (~(((unsigned int)(bits))));
    }
    else
    {
#line 22 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_1 = ((((unsigned int)(bits))) | (2147483648u));
    }
#line 22 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    unsigned int order = csharp2cuda_temp_1;
#line 23 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (isnan(value))
    {
#line 24 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 24 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        unsigned int* csharp2cuda_temp_2 = &(order);
        (*(csharp2cuda_temp_2) = 0u);
    }
#line 25 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return ((csharp2cuda_u64_shl(((unsigned long long)(order)), 32)) | (((unsigned long long)(((unsigned int)(position))))));
}

#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Place_13b3f5afa0862d1c(int kind, int side, int width, float probability)
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 70 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float csharp2cuda_temp_0;
#line 70 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((kind) == (0)))
    {
#line 70 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = probability;
    }
    else
    {
#line 70 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_1;
#line 70 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (((kind) == (1)))
        {
#line 70 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float csharp2cuda_temp_2;
#line 70 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            if (((side) == (0)))
            {
#line 70 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                csharp2cuda_temp_2 = 0.25f;
            }
            else
            {
#line 70 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                csharp2cuda_temp_2 = 0.75f;
            }
#line 70 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_temp_1 = csharp2cuda_temp_2;
        }
        else
        {
#line 70 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_temp_1 = 0.5f;
        }
#line 70 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
    }
#line 70 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float at = csharp2cuda_temp_0;
#line 71 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return csharp2cuda_f64_to_i32(floorf(__fmul_rn(at, ((float)(csharp2cuda_i32_sub(width, 1))))));
}

#line 75 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Seek_5788d924d55d3ff1(unsigned long long* words, int* cursor, int side, int place, int width)
#line 76 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 77 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int rank = (cursor)[side];
#line 78 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int below = (cursor)[csharp2cuda_i32_add(2, side)];
#line 79 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 79 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    unsigned long long csharp2cuda_temp_0 = (words)[csharp2cuda_i32_shr(rank, 6)];
    if (((((csharp2cuda_temp_0) & (csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(rank, 63))))) == (0ull)))
#line 80 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 81 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (((below) < (width)))
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 83 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 83 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_1 = &(rank);
#line 83 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int csharp2cuda_temp_2 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(words, rank);
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
        }
        else
#line 86 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 87 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 87 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_3 = &(rank);
#line 87 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Previous_f3ff78cc329d3528(words, rank);
            (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_5 = &(below);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
        }
    }
#line 91 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
        while (true)
        {
            if (!(((below) < (place))))
                break;
#line 92 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 92 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_7 = &(rank);
#line 92 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int csharp2cuda_temp_8 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(words, rank);
            (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 91 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_6 = &(below);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 93 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
        while (true)
        {
            if (!(((below) > (place))))
                break;
#line 94 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 94 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_10 = &(rank);
#line 94 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int csharp2cuda_temp_11 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Previous_f3ff78cc329d3528(words, rank);
            (*(csharp2cuda_temp_10) = csharp2cuda_temp_11);
#line 93 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_9 = &(below);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_9));
        }
    }
#line 95 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 95 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int* csharp2cuda_temp_12 = &((cursor)[side]);
    (*(csharp2cuda_temp_12) = rank);
#line 96 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 96 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int* csharp2cuda_temp_13 = &((cursor)[csharp2cuda_i32_add(2, side)]);
    (*(csharp2cuda_temp_13) = below);
#line 97 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return rank;
}

#line 50 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Start_ae1c7f13b7c0c47f(int kind, unsigned long long* words, int* counts, int capacity, int width, float probability, int* cursor)
#line 51 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 52 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 52 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int side = 0;
        while (true)
        {
            if (!(((side) < (2))))
                break;
#line 53 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            {
#line 54 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int place = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Place_13b3f5afa0862d1c(kind, side, width, probability);
#line 55 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 55 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_1 = &((cursor)[side]);
#line 55 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int csharp2cuda_temp_2 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, place);
                (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 56 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 56 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_3 = &((cursor)[csharp2cuda_i32_add(2, side)]);
                (*(csharp2cuda_temp_3) = place);
            }
#line 52 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_0 = &(side);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 60 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Track_9e85800d3700e31c(int* cursor, int changed, int change)
#line 61 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 62 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 62 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_0 = (cursor)[0];
    if (((changed) < (csharp2cuda_temp_0)))
    {
#line 63 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 63 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int* csharp2cuda_temp_1 = &((cursor)[2]);
#line 63 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
        (*(csharp2cuda_temp_1) = csharp2cuda_i32_add(csharp2cuda_temp_2, change));
    }
#line 64 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 64 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_3 = (cursor)[1];
    if (((changed) < (csharp2cuda_temp_3)))
    {
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int* csharp2cuda_temp_4 = &((cursor)[3]);
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
        (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(csharp2cuda_temp_5, change));
    }
}

#line 28 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Value_41f7dca46d3f1b4a(
    int kind,
    unsigned long long* words,
    int* counts,
    int capacity,
    float* sorted,
    int width,
    float probability,
    int* cursor)
#line 30 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float csharp2cuda_temp_0;
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((kind) == (0)))
    {
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = probability;
    }
    else
    {
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_1;
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (((kind) == (1)))
        {
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_temp_1 = 0.25f;
        }
        else
        {
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_temp_1 = 0.5f;
        }
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
    }
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float at = csharp2cuda_temp_0;
#line 32 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int rank = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Seek_5788d924d55d3ff1(words, cursor, 0, cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Place_13b3f5afa0862d1c(kind, 0, width, probability), width);
#line 33 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float first = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Interpolate_988dee368cd25490(words, sorted, rank, width, at);
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((kind) == (0)))
    {
#line 35 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        return first;
    }
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((kind) == (1)))
#line 37 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 38 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 38 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int* csharp2cuda_temp_2 = &(rank);
#line 38 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Seek_5788d924d55d3ff1(words, cursor, 1, cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Place_13b3f5afa0862d1c(kind, 1, width, probability), width);
        (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 39 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 39 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Interpolate_988dee368cd25490(words, sorted, rank, width, 0.75f);
        return __fsub_rn(csharp2cuda_temp_4, first);
    }
#line 41 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Deviation_44f02818f1246434(words, counts, capacity, sorted, width, first);
}

#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Add_f9aee319a006c9b4(unsigned long long* words, int* counts, int capacity, int rank)
#line 32 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 33 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 33 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long* csharp2cuda_temp_0 = &((words)[csharp2cuda_i32_shr(rank, 6)]);
#line 33 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
    (*(csharp2cuda_temp_0) = ((csharp2cuda_temp_1) | (csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(rank, 63)))));
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int* csharp2cuda_temp_2 = &((counts)[csharp2cuda_i32_shr(rank, 14)]);
    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 35 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 35 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CoarseLength_57503cc394678e48(capacity);
#line 35 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int* csharp2cuda_temp_4 = &((counts)[csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_shr(rank, 9))]);
    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
}

#line 21 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Clear_b4f1dffbb6be6302(unsigned long long* words, int* counts, int capacity)
#line 22 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 23 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int wordCount = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_WordCount_a65a66bb09eb825c(capacity);
#line 24 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
#line 24 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (wordCount))))
                break;
#line 25 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 25 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            unsigned long long* csharp2cuda_temp_1 = &((words)[index]);
            (*(csharp2cuda_temp_1) = 0ull);
#line 24 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int countLength = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountLength_5aa741d781c2c2d8(capacity);
#line 27 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
#line 27 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (countLength))))
                break;
#line 28 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 28 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_3 = &((counts)[index]);
            (*(csharp2cuda_temp_3) = 0);
#line 27 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_2 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
}

#line 17 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CoarseLength_57503cc394678e48(int capacity)
#line 17 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 17 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return csharp2cuda_i32_shr(csharp2cuda_i32_add(capacity, 16383), 14);
}

#line 125 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountBelow_6925fd6819eed9a1(unsigned long long* words, int* counts, int capacity, int rank)
#line 126 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int total = 0;
#line 128 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int coarse = csharp2cuda_i32_shr(rank, 14);
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (coarse))))
                break;
#line 130 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 130 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_1 = &(total);
#line 130 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 130 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_3 = (counts)[index];
            (*(csharp2cuda_temp_1) = csharp2cuda_i32_add(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 131 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CoarseLength_57503cc394678e48(capacity);
#line 131 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int* blocks = csharp2cuda_pointer_add(counts, csharp2cuda_temp_4);
#line 132 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int block = csharp2cuda_i32_shr(rank, 9);
#line 133 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
#line 133 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int index = csharp2cuda_i32_shl(coarse, 5);
        while (true)
        {
            if (!(((index) < (block))))
                break;
#line 134 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 134 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_6 = &(total);
#line 134 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 134 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_8 = (blocks)[index];
            (*(csharp2cuda_temp_6) = csharp2cuda_i32_add(csharp2cuda_temp_7, csharp2cuda_temp_8));
#line 133 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_5 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
        }
    }
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int word = csharp2cuda_i32_shr(rank, 6);
#line 136 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
#line 136 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int index = csharp2cuda_i32_shl(block, 3);
        while (true)
        {
            if (!(((index) < (word))))
                break;
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_10 = &(total);
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            unsigned long long csharp2cuda_temp_12 = (words)[index];
            (*(csharp2cuda_temp_10) = csharp2cuda_i32_add(csharp2cuda_temp_11, __popcll(csharp2cuda_temp_12)));
#line 136 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_9 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
        }
    }
#line 138 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    if (((csharp2cuda_i32_and(rank, 63)) != (0)))
    {
#line 139 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 139 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int* csharp2cuda_temp_13 = &(total);
#line 139 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
#line 139 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        unsigned long long csharp2cuda_temp_15 = (words)[word];
        (*(csharp2cuda_temp_13) = csharp2cuda_i32_add(csharp2cuda_temp_14, __popcll(((csharp2cuda_temp_15) & (((csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(rank, 63))) - (1ull)))))));
    }
#line 140 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return total;
}

#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountLength_5aa741d781c2c2d8(int capacity)
#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CoarseLength_57503cc394678e48(capacity);
    return csharp2cuda_i32_add(csharp2cuda_temp_0, csharp2cuda_i32_shr(csharp2cuda_i32_add(capacity, 511), 9));
}

#line 46 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(unsigned long long* words, int* counts, int capacity, int k)
#line 47 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 48 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int coarse = 0;
#line 49 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    while (true)
    {
#line 49 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int csharp2cuda_temp_0 = (counts)[coarse];
        if (!(((k) >= (csharp2cuda_temp_0))))
            break;
#line 50 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        {
#line 51 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 51 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_1 = &(k);
#line 51 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 51 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_3 = (counts)[coarse];
            (*(csharp2cuda_temp_1) = csharp2cuda_i32_sub(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 52 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 52 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_4 = &(coarse);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
        }
    }
#line 54 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int csharp2cuda_temp_5 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CoarseLength_57503cc394678e48(capacity);
#line 54 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int* blocks = csharp2cuda_pointer_add(counts, csharp2cuda_temp_5);
#line 55 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int block = csharp2cuda_i32_shl(coarse, 5);
#line 56 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    while (true)
    {
#line 56 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int csharp2cuda_temp_6 = (blocks)[block];
        if (!(((k) >= (csharp2cuda_temp_6))))
            break;
#line 57 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        {
#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_7 = &(k);
#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_9 = (blocks)[block];
            (*(csharp2cuda_temp_7) = csharp2cuda_i32_sub(csharp2cuda_temp_8, csharp2cuda_temp_9));
#line 59 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 59 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_10 = &(block);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_10));
        }
    }
#line 61 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int word = csharp2cuda_i32_shl(block, 3);
#line 62 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_11 = (words)[word];
#line 62 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int members = __popcll(csharp2cuda_temp_11);
#line 63 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    while (true)
    {
        if (!(((k) >= (members))))
            break;
#line 64 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        {
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_12 = &(k);
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
            (*(csharp2cuda_temp_12) = csharp2cuda_i32_sub(csharp2cuda_temp_13, members));
#line 66 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 66 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_14 = &(word);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
#line 67 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 67 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_15 = &(members);
#line 67 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            unsigned long long csharp2cuda_temp_16 = (words)[word];
            (*(csharp2cuda_temp_15) = __popcll(csharp2cuda_temp_16));
        }
    }
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long bits = (words)[word];
#line 70 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int position = 0;
#line 71 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned int part = ((unsigned int)(bits));
#line 72 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int below = __popc(part);
#line 73 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    if (((k) >= (below)))
#line 74 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
#line 75 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 75 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int* csharp2cuda_temp_17 = &(k);
#line 75 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
        (*(csharp2cuda_temp_17) = csharp2cuda_i32_sub(csharp2cuda_temp_18, below));
#line 76 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 76 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int* csharp2cuda_temp_19 = &(position);
        (*(csharp2cuda_temp_19) = 32);
#line 77 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 77 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        unsigned int* csharp2cuda_temp_20 = &(part);
        (*(csharp2cuda_temp_20) = ((unsigned int)(csharp2cuda_u64_shr(bits, 32))));
    }
#line 79 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
#line 79 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int size = 16;
        while (true)
        {
            if (!(((size) > (0))))
                break;
#line 80 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            {
#line 81 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 81 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                int* csharp2cuda_temp_23 = &(below);
                (*(csharp2cuda_temp_23) = __popc(((part) & (((csharp2cuda_u32_shl(1u, size)) - (1u))))));
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                if (((k) >= (below)))
#line 83 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                {
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                    int* csharp2cuda_temp_24 = &(k);
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                    int csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
                    (*(csharp2cuda_temp_24) = csharp2cuda_i32_sub(csharp2cuda_temp_25, below));
#line 85 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 85 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                    int* csharp2cuda_temp_26 = &(position);
#line 85 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                    int csharp2cuda_temp_27 = *(csharp2cuda_temp_26);
                    (*(csharp2cuda_temp_26) = csharp2cuda_i32_add(csharp2cuda_temp_27, size));
#line 86 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 86 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                    unsigned int* csharp2cuda_temp_28 = &(part);
#line 86 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                    unsigned int csharp2cuda_temp_29 = *(csharp2cuda_temp_28);
                    (*(csharp2cuda_temp_28) = csharp2cuda_u32_shr(csharp2cuda_temp_29, size));
                }
            }
#line 79 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_21 = &(size);
#line 79 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_22 = *(csharp2cuda_temp_21);
            (*(csharp2cuda_temp_21) = csharp2cuda_i32_shr(csharp2cuda_temp_22, 1));
        }
    }
#line 89 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return csharp2cuda_i32_add(csharp2cuda_i32_shl(word, 6), position);
}

#line 93 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(unsigned long long* words, int rank)
#line 94 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 95 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int word = csharp2cuda_i32_shr(rank, 6);
#line 96 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_0 = (words)[word];
#line 96 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long bits = ((csharp2cuda_temp_0) & (csharp2cuda_u64_shl((~(1ull)), csharp2cuda_i32_and(rank, 63))));
#line 97 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    while (true)
    {
        if (!(((bits) == (0ull))))
            break;
#line 98 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        {
#line 99 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 99 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_1 = &(word);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            unsigned long long* csharp2cuda_temp_2 = &(bits);
#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            unsigned long long csharp2cuda_temp_3 = (words)[word];
            (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
        }
    }
#line 102 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return csharp2cuda_i32_add(csharp2cuda_i32_shl(word, 6), __popcll((((~(bits))) & (((bits) - (1ull))))));
}

#line 106 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Previous_f3ff78cc329d3528(unsigned long long* words, int rank)
#line 107 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 108 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int word = csharp2cuda_i32_shr(rank, 6);
#line 109 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_0 = (words)[word];
#line 109 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long bits = ((csharp2cuda_temp_0) & (((csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(rank, 63))) - (1ull))));
#line 110 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    while (true)
    {
        if (!(((bits) == (0ull))))
            break;
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        {
#line 112 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 112 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_1 = &(word);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_1));
#line 113 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 113 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            unsigned long long* csharp2cuda_temp_2 = &(bits);
#line 113 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            unsigned long long csharp2cuda_temp_3 = (words)[word];
            (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
        }
    }
#line 115 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 115 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long* csharp2cuda_temp_4 = &(bits);
#line 115 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
    (*(csharp2cuda_temp_4) = ((csharp2cuda_temp_5) | (csharp2cuda_u64_shr(bits, 1))));
#line 116 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 116 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long* csharp2cuda_temp_6 = &(bits);
#line 116 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
    (*(csharp2cuda_temp_6) = ((csharp2cuda_temp_7) | (csharp2cuda_u64_shr(bits, 2))));
#line 117 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 117 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long* csharp2cuda_temp_8 = &(bits);
#line 117 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
    (*(csharp2cuda_temp_8) = ((csharp2cuda_temp_9) | (csharp2cuda_u64_shr(bits, 4))));
#line 118 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 118 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long* csharp2cuda_temp_10 = &(bits);
#line 118 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
    (*(csharp2cuda_temp_10) = ((csharp2cuda_temp_11) | (csharp2cuda_u64_shr(bits, 8))));
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long* csharp2cuda_temp_12 = &(bits);
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
    (*(csharp2cuda_temp_12) = ((csharp2cuda_temp_13) | (csharp2cuda_u64_shr(bits, 16))));
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long* csharp2cuda_temp_14 = &(bits);
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
    (*(csharp2cuda_temp_14) = ((csharp2cuda_temp_15) | (csharp2cuda_u64_shr(bits, 32))));
#line 121 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_shl(word, 6), __popcll(bits)), 1);
}

#line 38 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Remove_ea4f08110bb8f15d(unsigned long long* words, int* counts, int capacity, int rank)
#line 39 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 40 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 40 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long* csharp2cuda_temp_0 = &((words)[csharp2cuda_i32_shr(rank, 6)]);
#line 40 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
    (*(csharp2cuda_temp_0) = ((csharp2cuda_temp_1) & ((~(csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(rank, 63)))))));
#line 41 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 41 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int* csharp2cuda_temp_2 = &((counts)[csharp2cuda_i32_shr(rank, 14)]);
    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_2));
#line 42 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 42 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CoarseLength_57503cc394678e48(capacity);
#line 42 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int* csharp2cuda_temp_4 = &((counts)[csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_shr(rank, 9))]);
    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_4));
}

#line 15 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_WordCount_a65a66bb09eb825c(int capacity)
#line 15 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 15 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return csharp2cuda_i32_shr(csharp2cuda_i32_add(capacity, 63), 6);
}

#line 1101 "WindowModule.cs"
__device__ void mathblocks_window_accurate_rows(
    int source,
    const float* x,
    int width,
    int first_row,
    int last_row,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    long long* scratch)
#line 1113 "WindowModule.cs"
{
#line 1114 "WindowModule.cs"
    bool variance = ((source) >= (55));
#line 1115 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 1115 "WindowModule.cs"
    if (!(((source) == (56))))
    {
#line 1115 "WindowModule.cs"
        csharp2cuda_temp_0 = ((source) == (58));
    }
    else
    {
#line 1115 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 1115 "WindowModule.cs"
    bool sample = csharp2cuda_temp_0;
#line 1116 "WindowModule.cs"
    bool deviation = ((source) >= (57));
#line 1117 "WindowModule.cs"
    long long* first = scratch;
#line 1118 "WindowModule.cs"
    long long* second = csharp2cuda_pointer_add(scratch, 59);
#line 1119 "WindowModule.cs"
    mathblocks_window_exact_clear(first);
#line 1120 "WindowModule.cs"
    if (variance)
    {
#line 1121 "WindowModule.cs"
        mathblocks_window_exact_clear(second);
    }
#line 1122 "WindowModule.cs"
    float csharp2cuda_temp_1;
#line 1122 "WindowModule.cs"
    if (sample)
    {
#line 1122 "WindowModule.cs"
        csharp2cuda_temp_1 = __fsub_rn(((float)(width)), 1.0f);
    }
    else
    {
#line 1122 "WindowModule.cs"
        csharp2cuda_temp_1 = ((float)(width));
    }
#line 1122 "WindowModule.cs"
    float divisor = csharp2cuda_temp_1;
#line 1123 "WindowModule.cs"
    int csharp2cuda_temp_2;
#line 1123 "WindowModule.cs"
    if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1)) < (0)))
    {
#line 1123 "WindowModule.cs"
        csharp2cuda_temp_2 = 0;
    }
    else
    {
#line 1123 "WindowModule.cs"
        csharp2cuda_temp_2 = csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1);
    }
#line 1123 "WindowModule.cs"
    int begin = csharp2cuda_temp_2;
#line 1124 "WindowModule.cs"
    int changes = 0;
#line 1125 "WindowModule.cs"
    {
#line 1125 "WindowModule.cs"
        int row = begin;
        while (true)
        {
            if (!(((row) < (last_row))))
                break;
#line 1126 "WindowModule.cs"
            {
#line 1127 "WindowModule.cs"
#line 1127 "WindowModule.cs"
                float csharp2cuda_temp_4 = (x)[row];
                mathblocks_window_exact_add(first, csharp2cuda_temp_4, 0, false);
#line 1128 "WindowModule.cs"
                if (variance)
#line 1129 "WindowModule.cs"
                {
#line 1130 "WindowModule.cs"
#line 1130 "WindowModule.cs"
                    float csharp2cuda_temp_5 = (x)[row];
                    mathblocks_window_exact_add_square(second, csharp2cuda_temp_5, false);
#line 1131 "WindowModule.cs"
#line 1131 "WindowModule.cs"
                    bool csharp2cuda_temp_6;
#line 1131 "WindowModule.cs"
                    if (((row) > (begin)))
                    {
#line 1131 "WindowModule.cs"
                        float csharp2cuda_temp_7 = (x)[row];
#line 1131 "WindowModule.cs"
                        float csharp2cuda_temp_8 = (x)[csharp2cuda_i32_sub(row, 1)];
#line 1131 "WindowModule.cs"
                        csharp2cuda_temp_6 = ((csharp2cuda_temp_7) != (csharp2cuda_temp_8));
                    }
                    else
                    {
#line 1131 "WindowModule.cs"
                        csharp2cuda_temp_6 = false;
                    }
                    if (csharp2cuda_temp_6)
                    {
#line 1132 "WindowModule.cs"
#line 1132 "WindowModule.cs"
                        int* csharp2cuda_temp_9 = &(changes);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
                    }
                }
#line 1134 "WindowModule.cs"
                if (((csharp2cuda_i32_sub(row, width)) >= (begin)))
#line 1135 "WindowModule.cs"
                {
#line 1136 "WindowModule.cs"
#line 1136 "WindowModule.cs"
                    float csharp2cuda_temp_10 = (x)[csharp2cuda_i32_sub(row, width)];
                    mathblocks_window_exact_add(first, csharp2cuda_temp_10, 0, true);
#line 1137 "WindowModule.cs"
                    if (variance)
#line 1138 "WindowModule.cs"
                    {
#line 1139 "WindowModule.cs"
#line 1139 "WindowModule.cs"
                        float csharp2cuda_temp_11 = (x)[csharp2cuda_i32_sub(row, width)];
                        mathblocks_window_exact_add_square(second, csharp2cuda_temp_11, true);
#line 1140 "WindowModule.cs"
#line 1140 "WindowModule.cs"
                        float csharp2cuda_temp_12 = (x)[csharp2cuda_i32_add(csharp2cuda_i32_sub(row, width), 1)];
#line 1140 "WindowModule.cs"
                        float csharp2cuda_temp_13 = (x)[csharp2cuda_i32_sub(row, width)];
                        if (((csharp2cuda_temp_12) != (csharp2cuda_temp_13)))
                        {
#line 1141 "WindowModule.cs"
#line 1141 "WindowModule.cs"
                            int* csharp2cuda_temp_14 = &(changes);
                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_14));
                        }
                    }
                }
#line 1144 "WindowModule.cs"
                if (((row) < (first_row)))
                {
#line 1145 "WindowModule.cs"
                    goto csharp2cuda_for_continue_0;
                }
#line 1146 "WindowModule.cs"
                bool computed = false;
#line 1147 "WindowModule.cs"
                float value = 0.0f;
#line 1148 "WindowModule.cs"
                if (((row) >= (csharp2cuda_i32_sub(width, 1))))
#line 1149 "WindowModule.cs"
                {
#line 1150 "WindowModule.cs"
                    if ((!(variance)))
#line 1151 "WindowModule.cs"
                    {
#line 1152 "WindowModule.cs"
                        float low = 0.0f;
#line 1153 "WindowModule.cs"
                        bool zero = true;
#line 1154 "WindowModule.cs"
                        if (((source) == (54)))
                        {
#line 1155 "WindowModule.cs"
#line 1155 "WindowModule.cs"
                            float* csharp2cuda_temp_15 = &(value);
#line 1155 "WindowModule.cs"
                            float csharp2cuda_temp_16 = mathblocks_window_exact_read_quotient(first, width);
                            (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
                        }
                        else
                        {
#line 1157 "WindowModule.cs"
#line 1157 "WindowModule.cs"
                            float* csharp2cuda_temp_17 = &(value);
#line 1157 "WindowModule.cs"
                            float* csharp2cuda_temp_18 = &(low);
#line 1157 "WindowModule.cs"
                            bool* csharp2cuda_temp_19 = &(zero);
                            mathblocks_window_exact_read_pair(first, csharp2cuda_temp_17, csharp2cuda_temp_18, csharp2cuda_temp_19);
                        }
#line 1158 "WindowModule.cs"
#line 1158 "WindowModule.cs"
                        bool* csharp2cuda_temp_20 = &(computed);
                        (*(csharp2cuda_temp_20) = isfinite(value));
                    }
                    else
#line 1161 "WindowModule.cs"
                    {
#line 1162 "WindowModule.cs"
                        float moment = 0.0f;
#line 1163 "WindowModule.cs"
                        bool in_range = true;
#line 1164 "WindowModule.cs"
                        if (((changes) != (0)))
#line 1165 "WindowModule.cs"
                        {
#line 1166 "WindowModule.cs"
                            float s1h = 0.0f;
#line 1167 "WindowModule.cs"
                            float s1l = 0.0f;
#line 1168 "WindowModule.cs"
                            float s2h = 0.0f;
#line 1169 "WindowModule.cs"
                            float s2l = 0.0f;
#line 1170 "WindowModule.cs"
                            float qh = 0.0f;
#line 1171 "WindowModule.cs"
                            float ql = 0.0f;
#line 1172 "WindowModule.cs"
                            float rh = 0.0f;
#line 1173 "WindowModule.cs"
                            float rl = 0.0f;
#line 1174 "WindowModule.cs"
                            bool s1_zero = true;
#line 1175 "WindowModule.cs"
                            bool s2_zero = true;
#line 1176 "WindowModule.cs"
#line 1176 "WindowModule.cs"
                            float* csharp2cuda_temp_21 = &(s1h);
#line 1176 "WindowModule.cs"
                            float* csharp2cuda_temp_22 = &(s1l);
#line 1176 "WindowModule.cs"
                            bool* csharp2cuda_temp_23 = &(s1_zero);
                            mathblocks_window_exact_read_pair(first, csharp2cuda_temp_21, csharp2cuda_temp_22, csharp2cuda_temp_23);
#line 1177 "WindowModule.cs"
#line 1177 "WindowModule.cs"
                            float* csharp2cuda_temp_24 = &(s2h);
#line 1177 "WindowModule.cs"
                            float* csharp2cuda_temp_25 = &(s2l);
#line 1177 "WindowModule.cs"
                            bool* csharp2cuda_temp_26 = &(s2_zero);
                            mathblocks_window_exact_read_pair(second, csharp2cuda_temp_24, csharp2cuda_temp_25, csharp2cuda_temp_26);
#line 1178 "WindowModule.cs"
#line 1178 "WindowModule.cs"
                            float* csharp2cuda_temp_27 = &(qh);
#line 1178 "WindowModule.cs"
                            float* csharp2cuda_temp_28 = &(ql);
                            mathblocks_window_square(s1h, s1l, csharp2cuda_temp_27, csharp2cuda_temp_28);
#line 1179 "WindowModule.cs"
#line 1179 "WindowModule.cs"
                            float* csharp2cuda_temp_29 = &(rh);
#line 1179 "WindowModule.cs"
                            float* csharp2cuda_temp_30 = &(rl);
                            mathblocks_window_divide_by_integer(qh, ql, width, csharp2cuda_temp_29, csharp2cuda_temp_30);
#line 1180 "WindowModule.cs"
#line 1180 "WindowModule.cs"
                            float* csharp2cuda_temp_31 = &(moment);
#line 1180 "WindowModule.cs"
                            float csharp2cuda_temp_32 = mathblocks_window_subtract_rounded(s2h, s2l, rh, rl);
                            (*(csharp2cuda_temp_31) = csharp2cuda_temp_32);
#line 1181 "WindowModule.cs"
                            float largest = __int_as_float(2139095039);
#line 1182 "WindowModule.cs"
#line 1182 "WindowModule.cs"
                            bool csharp2cuda_temp_33;
#line 1182 "WindowModule.cs"
                            if (!((!(mathblocks_window_in_range(s2h, largest)))))
                            {
#line 1182 "WindowModule.cs"
                                csharp2cuda_temp_33 = (!(mathblocks_window_in_range(qh, largest)));
                            }
                            else
                            {
#line 1182 "WindowModule.cs"
                                csharp2cuda_temp_33 = true;
                            }
#line 1182 "WindowModule.cs"
                            bool csharp2cuda_temp_34;
#line 1182 "WindowModule.cs"
                            if (!(csharp2cuda_temp_33))
                            {
#line 1182 "WindowModule.cs"
                                csharp2cuda_temp_34 = (!(mathblocks_window_in_range(rh, mathblocks_window_power_of_two(115))));
                            }
                            else
                            {
#line 1182 "WindowModule.cs"
                                csharp2cuda_temp_34 = true;
                            }
#line 1182 "WindowModule.cs"
                            bool csharp2cuda_temp_35;
#line 1182 "WindowModule.cs"
                            if (!(csharp2cuda_temp_34))
                            {
#line 1185 "WindowModule.cs"
                                bool csharp2cuda_temp_36;
#line 1185 "WindowModule.cs"
                                if (((s2h) == (0.0f)))
                                {
#line 1185 "WindowModule.cs"
                                    csharp2cuda_temp_36 = (!(s2_zero));
                                }
                                else
                                {
#line 1185 "WindowModule.cs"
                                    csharp2cuda_temp_36 = false;
                                }
#line 1182 "WindowModule.cs"
                                csharp2cuda_temp_35 = csharp2cuda_temp_36;
                            }
                            else
                            {
#line 1182 "WindowModule.cs"
                                csharp2cuda_temp_35 = true;
                            }
#line 1182 "WindowModule.cs"
                            bool csharp2cuda_temp_37;
#line 1182 "WindowModule.cs"
                            if (!(csharp2cuda_temp_35))
                            {
#line 1185 "WindowModule.cs"
                                bool csharp2cuda_temp_38;
#line 1185 "WindowModule.cs"
                                if (((qh) == (0.0f)))
                                {
#line 1185 "WindowModule.cs"
                                    csharp2cuda_temp_38 = ((s1h) != (0.0f));
                                }
                                else
                                {
#line 1185 "WindowModule.cs"
                                    csharp2cuda_temp_38 = false;
                                }
#line 1182 "WindowModule.cs"
                                csharp2cuda_temp_37 = csharp2cuda_temp_38;
                            }
                            else
                            {
#line 1182 "WindowModule.cs"
                                csharp2cuda_temp_37 = true;
                            }
#line 1182 "WindowModule.cs"
                            bool csharp2cuda_temp_39;
#line 1182 "WindowModule.cs"
                            if (!(csharp2cuda_temp_37))
                            {
#line 1186 "WindowModule.cs"
                                bool csharp2cuda_temp_40;
#line 1186 "WindowModule.cs"
                                if (((moment) > (0.0f)))
                                {
#line 1186 "WindowModule.cs"
                                    csharp2cuda_temp_40 = ((moment) < (mathblocks_window_power_of_two(csharp2cuda_i32_neg(101))));
                                }
                                else
                                {
#line 1186 "WindowModule.cs"
                                    csharp2cuda_temp_40 = false;
                                }
#line 1182 "WindowModule.cs"
                                csharp2cuda_temp_39 = csharp2cuda_temp_40;
                            }
                            else
                            {
#line 1182 "WindowModule.cs"
                                csharp2cuda_temp_39 = true;
                            }
                            if (csharp2cuda_temp_39)
                            {
#line 1187 "WindowModule.cs"
#line 1187 "WindowModule.cs"
                                bool* csharp2cuda_temp_41 = &(in_range);
                                (*(csharp2cuda_temp_41) = false);
                            }
                            else
                            {
#line 1188 "WindowModule.cs"
                                if (((moment) <= (0.0f)))
                                {
#line 1189 "WindowModule.cs"
#line 1189 "WindowModule.cs"
                                    float* csharp2cuda_temp_42 = &(moment);
                                    (*(csharp2cuda_temp_42) = 0.0f);
                                }
                            }
                        }
#line 1191 "WindowModule.cs"
#line 1191 "WindowModule.cs"
                        float* csharp2cuda_temp_43 = &(value);
#line 1191 "WindowModule.cs"
                        float csharp2cuda_temp_44 = __fdiv_rn(moment, divisor);
                        (*(csharp2cuda_temp_43) = csharp2cuda_temp_44);
#line 1192 "WindowModule.cs"
                        if (deviation)
                        {
#line 1193 "WindowModule.cs"
#line 1193 "WindowModule.cs"
                            float* csharp2cuda_temp_45 = &(value);
                            (*(csharp2cuda_temp_45) = mathblocks_square_root(value));
                        }
#line 1194 "WindowModule.cs"
#line 1194 "WindowModule.cs"
                        bool* csharp2cuda_temp_46 = &(computed);
#line 1194 "WindowModule.cs"
                        bool csharp2cuda_temp_47;
#line 1194 "WindowModule.cs"
                        if (in_range)
                        {
#line 1194 "WindowModule.cs"
                            csharp2cuda_temp_47 = isfinite(value);
                        }
                        else
                        {
#line 1194 "WindowModule.cs"
                            csharp2cuda_temp_47 = false;
                        }
                        (*(csharp2cuda_temp_46) = csharp2cuda_temp_47);
                    }
                }
#line 1197 "WindowModule.cs"
                if (sibling)
                {
#line 1198 "WindowModule.cs"
#line 1198 "WindowModule.cs"
                    int* csharp2cuda_temp_48 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_48) = computed);
                }
                else
                {
#line 1200 "WindowModule.cs"
#line 1200 "WindowModule.cs"
                    float* csharp2cuda_temp_49 = &((result)[row]);
#line 1200 "WindowModule.cs"
                    float csharp2cuda_temp_50;
#line 1200 "WindowModule.cs"
                    if (computed)
                    {
#line 1200 "WindowModule.cs"
                        csharp2cuda_temp_50 = value;
                    }
                    else
                    {
#line 1200 "WindowModule.cs"
                        csharp2cuda_temp_50 = fill;
                    }
                    (*(csharp2cuda_temp_49) = csharp2cuda_temp_50);
                }
            }
            csharp2cuda_for_continue_0:
#line 1125 "WindowModule.cs"
            int* csharp2cuda_temp_3 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
        }
    }
}

#line 1671 "WindowModule.cs"
__device__ void mathblocks_window_clear_owned(
    const float* a,
    int first_row,
    int last_row,
    MathBlockSlot* output)
#line 1677 "WindowModule.cs"
{
#line 1678 "WindowModule.cs"
    bool finite = true;
#line 1679 "WindowModule.cs"
    {
#line 1679 "WindowModule.cs"
        int row = first_row;
        while (true)
        {
            if (!(((row) < (last_row))))
                break;
#line 1680 "WindowModule.cs"
#line 1680 "WindowModule.cs"
            bool* csharp2cuda_temp_1 = &(finite);
#line 1680 "WindowModule.cs"
            bool csharp2cuda_temp_2;
#line 1680 "WindowModule.cs"
            if (finite)
            {
#line 1680 "WindowModule.cs"
                float csharp2cuda_temp_3 = (a)[row];
#line 1680 "WindowModule.cs"
                csharp2cuda_temp_2 = isfinite(csharp2cuda_temp_3);
            }
            else
            {
#line 1680 "WindowModule.cs"
                csharp2cuda_temp_2 = false;
            }
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 1679 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 1681 "WindowModule.cs"
    if ((!(finite)))
    {
#line 1682 "WindowModule.cs"
        atomicExch(&((output)->valid), 0);
    }
}

#line 1922 "WindowModule.cs"
__device__ void mathblocks_window_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 1928 "WindowModule.cs"
{
#line 1929 "WindowModule.cs"
    mathblocks_window_run(opcode, inputs, input_count, output, threadIdx.x, blockDim.x, csharp2cuda_i32_neg(1), 0);
}

#line 281 "WindowModule.cs"
__device__ bool mathblocks_window_distance_correlation(
    const float* left_values,
    const float* right_values,
    int count,
    float* row_means,
    float* value)
#line 288 "WindowModule.cs"
{
#line 289 "WindowModule.cs"
    if (((count) <= (0)))
    {
#line 290 "WindowModule.cs"
        return false;
    }
#line 291 "WindowModule.cs"
    float* left_means = row_means;
#line 292 "WindowModule.cs"
    float* right_means = csharp2cuda_pointer_add(row_means, count);
#line 294 "WindowModule.cs"
    float left_scale = mathblocks_square_values_scale(left_values, count, 16);
#line 295 "WindowModule.cs"
    float right_scale = mathblocks_square_values_scale(right_values, count, 16);
#line 296 "WindowModule.cs"
    float left_total = mathblocks_window_distance_row_means(left_values, count, left_scale, left_means);
#line 297 "WindowModule.cs"
    float right_total = mathblocks_window_distance_row_means(right_values, count, right_scale, right_means);
#line 298 "WindowModule.cs"
    float covariance_square = 0.0f;
#line 299 "WindowModule.cs"
    float left_variance_square = 0.0f;
#line 300 "WindowModule.cs"
    float right_variance_square = 0.0f;
#line 301 "WindowModule.cs"
    {
#line 301 "WindowModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 302 "WindowModule.cs"
            {
#line 303 "WindowModule.cs"
                {
#line 303 "WindowModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (count))))
                            break;
#line 304 "WindowModule.cs"
                        {
#line 305 "WindowModule.cs"
                            float csharp2cuda_temp_2 = (left_values)[row];
#line 305 "WindowModule.cs"
                            float csharp2cuda_temp_3 = (left_values)[column];
#line 306 "WindowModule.cs"
                            float csharp2cuda_temp_4 = (left_means)[row];
#line 306 "WindowModule.cs"
                            float csharp2cuda_temp_5 = (left_means)[column];
#line 305 "WindowModule.cs"
                            float left = __fsub_rn(fabsf(__fsub_rn(__fmul_rn(csharp2cuda_temp_2, left_scale), __fmul_rn(csharp2cuda_temp_3, left_scale))), __fsub_rn(__fadd_rn(csharp2cuda_temp_4, csharp2cuda_temp_5), left_total));
#line 307 "WindowModule.cs"
                            float csharp2cuda_temp_6 = (right_values)[row];
#line 307 "WindowModule.cs"
                            float csharp2cuda_temp_7 = (right_values)[column];
#line 308 "WindowModule.cs"
                            float csharp2cuda_temp_8 = (right_means)[row];
#line 308 "WindowModule.cs"
                            float csharp2cuda_temp_9 = (right_means)[column];
#line 307 "WindowModule.cs"
                            float right = __fsub_rn(fabsf(__fsub_rn(__fmul_rn(csharp2cuda_temp_6, right_scale), __fmul_rn(csharp2cuda_temp_7, right_scale))), __fsub_rn(__fadd_rn(csharp2cuda_temp_8, csharp2cuda_temp_9), right_total));
#line 309 "WindowModule.cs"
#line 309 "WindowModule.cs"
                            float* csharp2cuda_temp_10 = &(covariance_square);
#line 309 "WindowModule.cs"
                            float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                            (*(csharp2cuda_temp_10) = __fadd_rn(csharp2cuda_temp_11, __fmul_rn(left, right)));
#line 310 "WindowModule.cs"
#line 310 "WindowModule.cs"
                            float* csharp2cuda_temp_12 = &(left_variance_square);
#line 310 "WindowModule.cs"
                            float csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
                            (*(csharp2cuda_temp_12) = __fadd_rn(csharp2cuda_temp_13, __fmul_rn(left, left)));
#line 311 "WindowModule.cs"
#line 311 "WindowModule.cs"
                            float* csharp2cuda_temp_14 = &(right_variance_square);
#line 311 "WindowModule.cs"
                            float csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
                            (*(csharp2cuda_temp_14) = __fadd_rn(csharp2cuda_temp_15, __fmul_rn(right, right)));
                        }
#line 303 "WindowModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
            }
#line 301 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 314 "WindowModule.cs"
#line 314 "WindowModule.cs"
    float* csharp2cuda_temp_16 = &(covariance_square);
#line 314 "WindowModule.cs"
    float csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
    (*(csharp2cuda_temp_16) = __fdiv_rn(csharp2cuda_temp_17, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 315 "WindowModule.cs"
#line 315 "WindowModule.cs"
    float* csharp2cuda_temp_18 = &(left_variance_square);
#line 315 "WindowModule.cs"
    float csharp2cuda_temp_19 = *(csharp2cuda_temp_18);
    (*(csharp2cuda_temp_18) = __fdiv_rn(csharp2cuda_temp_19, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 316 "WindowModule.cs"
#line 316 "WindowModule.cs"
    float* csharp2cuda_temp_20 = &(right_variance_square);
#line 316 "WindowModule.cs"
    float csharp2cuda_temp_21 = *(csharp2cuda_temp_20);
    (*(csharp2cuda_temp_20) = __fdiv_rn(csharp2cuda_temp_21, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 317 "WindowModule.cs"
#line 317 "WindowModule.cs"
    float* csharp2cuda_temp_22 = value;
    (*(csharp2cuda_temp_22) = mathblocks_statistics_distance_correlation_value(covariance_square, left_variance_square, right_variance_square));
#line 319 "WindowModule.cs"
#line 319 "WindowModule.cs"
    float csharp2cuda_temp_23 = *(value);
    return isfinite(csharp2cuda_temp_23);
}

#line 255 "WindowModule.cs"
__device__ float mathblocks_window_distance_row_means(
    const float* values,
    int count,
    float scale,
    float* row_means)
#line 261 "WindowModule.cs"
{
#line 262 "WindowModule.cs"
    float total_mean = 0.0f;
#line 263 "WindowModule.cs"
    {
#line 263 "WindowModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 264 "WindowModule.cs"
            {
#line 265 "WindowModule.cs"
#line 265 "WindowModule.cs"
                float* csharp2cuda_temp_1 = &((row_means)[row]);
                (*(csharp2cuda_temp_1) = 0.0f);
#line 266 "WindowModule.cs"
                {
#line 266 "WindowModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (count))))
                            break;
#line 267 "WindowModule.cs"
                        {
#line 268 "WindowModule.cs"
                            float csharp2cuda_temp_3 = (values)[row];
#line 268 "WindowModule.cs"
                            float csharp2cuda_temp_4 = (values)[column];
#line 268 "WindowModule.cs"
                            float distance = fabsf(__fsub_rn(__fmul_rn(csharp2cuda_temp_3, scale), __fmul_rn(csharp2cuda_temp_4, scale)));
#line 269 "WindowModule.cs"
#line 269 "WindowModule.cs"
                            float* csharp2cuda_temp_5 = &((row_means)[row]);
#line 269 "WindowModule.cs"
                            float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
                            (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, distance));
#line 270 "WindowModule.cs"
#line 270 "WindowModule.cs"
                            float* csharp2cuda_temp_7 = &(total_mean);
#line 270 "WindowModule.cs"
                            float csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
                            (*(csharp2cuda_temp_7) = __fadd_rn(csharp2cuda_temp_8, distance));
                        }
#line 266 "WindowModule.cs"
                        int* csharp2cuda_temp_2 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                    }
                }
#line 272 "WindowModule.cs"
#line 272 "WindowModule.cs"
                float* csharp2cuda_temp_9 = &((row_means)[row]);
#line 272 "WindowModule.cs"
                float csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
                (*(csharp2cuda_temp_9) = __fdiv_rn(csharp2cuda_temp_10, ((float)(count))));
            }
#line 263 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 274 "WindowModule.cs"
#line 274 "WindowModule.cs"
    float* csharp2cuda_temp_11 = &(total_mean);
#line 274 "WindowModule.cs"
    float csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
    (*(csharp2cuda_temp_11) = __fdiv_rn(csharp2cuda_temp_12, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 275 "WindowModule.cs"
    return total_mean;
}

#line 1057 "WindowModule.cs"
__device__ void mathblocks_window_divide_by_integer(float h, float l, int width, float* qh, float* ql)
#line 1059 "WindowModule.cs"
{
#line 1060 "WindowModule.cs"
    float divisor = ((float)(width));
#line 1061 "WindowModule.cs"
    float high = __fdiv_rn(h, divisor);
#line 1062 "WindowModule.cs"
    float p = 0.0f;
#line 1063 "WindowModule.cs"
    float e = 0.0f;
#line 1064 "WindowModule.cs"
#line 1064 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &(p);
#line 1064 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(e);
    mathblocks_window_two_product(high, divisor, csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 1065 "WindowModule.cs"
    float low = __fdiv_rn(__fadd_rn(__fsub_rn(__fsub_rn(h, p), e), l), divisor);
#line 1066 "WindowModule.cs"
    mathblocks_window_fast_two_sum(high, low, qh, ql);
}

#line 804 "WindowModule.cs"
__device__ void mathblocks_window_exact_add(long long* accumulator, float value, int shift, bool subtract)
#line 806 "WindowModule.cs"
{
#line 807 "WindowModule.cs"
    if (((value) == (0.0f)))
    {
#line 808 "WindowModule.cs"
        return;
    }
#line 809 "WindowModule.cs"
    int index = mathblocks_window_exact_add_to(accumulator, value, shift, subtract);
#line 810 "WindowModule.cs"
#line 810 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (accumulator)[56];
    if (((((long long)(index))) < (csharp2cuda_temp_0)))
    {
#line 811 "WindowModule.cs"
#line 811 "WindowModule.cs"
        long long* csharp2cuda_temp_1 = &((accumulator)[56]);
        (*(csharp2cuda_temp_1) = ((long long)(index)));
    }
#line 812 "WindowModule.cs"
#line 812 "WindowModule.cs"
    long long csharp2cuda_temp_2 = (accumulator)[57];
    if (((((long long)(csharp2cuda_i32_add(index, 1)))) > (csharp2cuda_temp_2)))
    {
#line 813 "WindowModule.cs"
#line 813 "WindowModule.cs"
        long long* csharp2cuda_temp_3 = &((accumulator)[57]);
        (*(csharp2cuda_temp_3) = ((long long)(csharp2cuda_i32_add(index, 1))));
    }
#line 814 "WindowModule.cs"
#line 814 "WindowModule.cs"
    long long* csharp2cuda_temp_4 = &((accumulator)[58]);
#line 814 "WindowModule.cs"
    long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
    (*(csharp2cuda_temp_4) = csharp2cuda_i64_add(csharp2cuda_temp_5, 1LL));
#line 815 "WindowModule.cs"
#line 815 "WindowModule.cs"
    long long csharp2cuda_temp_6 = (accumulator)[58];
    if (((csharp2cuda_temp_6) == (134217728LL)))
#line 816 "WindowModule.cs"
    {
#line 817 "WindowModule.cs"
#line 817 "WindowModule.cs"
        long long csharp2cuda_temp_7 = (accumulator)[56];
#line 817 "WindowModule.cs"
        long long csharp2cuda_temp_8 = (accumulator)[57];
        mathblocks_window_exact_carry(accumulator, csharp2cuda_i32_from_bits(csharp2cuda_temp_7), csharp2cuda_i32_from_bits(csharp2cuda_temp_8));
#line 818 "WindowModule.cs"
#line 818 "WindowModule.cs"
        long long* csharp2cuda_temp_9 = &((accumulator)[57]);
#line 818 "WindowModule.cs"
        long long csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
        (*(csharp2cuda_temp_9) = csharp2cuda_i64_add(csharp2cuda_temp_10, 1LL));
#line 819 "WindowModule.cs"
#line 819 "WindowModule.cs"
        long long* csharp2cuda_temp_11 = &((accumulator)[58]);
        (*(csharp2cuda_temp_11) = 0LL);
    }
}

#line 847 "WindowModule.cs"
__device__ void mathblocks_window_exact_add_square(long long* accumulator, float value, bool subtract)
#line 849 "WindowModule.cs"
{
#line 850 "WindowModule.cs"
    if (((value) == (0.0f)))
    {
#line 851 "WindowModule.cs"
        return;
    }
#line 852 "WindowModule.cs"
    float magnitude = fabsf(value);
#line 853 "WindowModule.cs"
    float scaled = value;
#line 854 "WindowModule.cs"
    int shift = 0;
#line 855 "WindowModule.cs"
    if (((magnitude) < (mathblocks_window_power_of_two(csharp2cuda_i32_neg(40)))))
#line 856 "WindowModule.cs"
    {
#line 857 "WindowModule.cs"
#line 857 "WindowModule.cs"
        float* csharp2cuda_temp_0 = &(scaled);
        (*(csharp2cuda_temp_0) = __fmul_rn(value, mathblocks_window_power_of_two(90)));
#line 858 "WindowModule.cs"
#line 858 "WindowModule.cs"
        int* csharp2cuda_temp_1 = &(shift);
        (*(csharp2cuda_temp_1) = csharp2cuda_i32_neg(180));
    }
    else
    {
#line 860 "WindowModule.cs"
        if (((magnitude) > (mathblocks_window_power_of_two(40))))
#line 861 "WindowModule.cs"
        {
#line 862 "WindowModule.cs"
#line 862 "WindowModule.cs"
            float* csharp2cuda_temp_2 = &(scaled);
            (*(csharp2cuda_temp_2) = __fmul_rn(value, mathblocks_window_power_of_two(csharp2cuda_i32_neg(70))));
#line 863 "WindowModule.cs"
#line 863 "WindowModule.cs"
            int* csharp2cuda_temp_3 = &(shift);
            (*(csharp2cuda_temp_3) = 140);
        }
    }
#line 865 "WindowModule.cs"
    float product = 0.0f;
#line 866 "WindowModule.cs"
    float error = 0.0f;
#line 867 "WindowModule.cs"
#line 867 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(product);
#line 867 "WindowModule.cs"
    float* csharp2cuda_temp_5 = &(error);
    mathblocks_window_two_product(scaled, scaled, csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 868 "WindowModule.cs"
    mathblocks_window_exact_add(accumulator, product, shift, subtract);
#line 869 "WindowModule.cs"
    mathblocks_window_exact_add(accumulator, error, shift, subtract);
}

#line 745 "WindowModule.cs"
__device__ int mathblocks_window_exact_add_to(long long* target, float value, int shift, bool subtract)
#line 747 "WindowModule.cs"
{
#line 748 "WindowModule.cs"
    int bits = __float_as_int(value);
#line 749 "WindowModule.cs"
    bool negative = ((((bits) < (0))) != (subtract));
#line 750 "WindowModule.cs"
    int biased = csharp2cuda_i32_and(csharp2cuda_i32_shr(bits, 23), 255);
#line 751 "WindowModule.cs"
    long long significand = ((long long)(csharp2cuda_i32_and(bits, 8388607)));
#line 752 "WindowModule.cs"
    int exponent;
#line 753 "WindowModule.cs"
    if (((biased) == (0)))
#line 754 "WindowModule.cs"
    {
#line 755 "WindowModule.cs"
#line 755 "WindowModule.cs"
        int* csharp2cuda_temp_0 = &(exponent);
        (*(csharp2cuda_temp_0) = csharp2cuda_i32_neg(149));
    }
    else
#line 758 "WindowModule.cs"
    {
#line 759 "WindowModule.cs"
#line 759 "WindowModule.cs"
        long long* csharp2cuda_temp_1 = &(significand);
#line 759 "WindowModule.cs"
        long long csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
        (*(csharp2cuda_temp_1) = csharp2cuda_i64_or(csharp2cuda_temp_2, csharp2cuda_i64_shl(1LL, 23)));
#line 760 "WindowModule.cs"
#line 760 "WindowModule.cs"
        int* csharp2cuda_temp_3 = &(exponent);
        (*(csharp2cuda_temp_3) = csharp2cuda_i32_sub(biased, 150));
    }
#line 762 "WindowModule.cs"
    int position = csharp2cuda_i32_add(csharp2cuda_i32_add(exponent, shift), 352);
#line 763 "WindowModule.cs"
    int index = csharp2cuda_i32_shr(position, 5);
#line 764 "WindowModule.cs"
    int offset = csharp2cuda_i32_and(position, 31);
#line 765 "WindowModule.cs"
    long long shifted = csharp2cuda_i64_shl(significand, offset);
#line 766 "WindowModule.cs"
    long long first = csharp2cuda_i64_and(shifted, 4294967295LL);
#line 767 "WindowModule.cs"
    long long second = csharp2cuda_i64_shr(shifted, 32);
#line 768 "WindowModule.cs"
    if (negative)
#line 769 "WindowModule.cs"
    {
#line 770 "WindowModule.cs"
#line 770 "WindowModule.cs"
        long long* csharp2cuda_temp_4 = &((target)[index]);
#line 770 "WindowModule.cs"
        long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
        (*(csharp2cuda_temp_4) = csharp2cuda_i64_sub(csharp2cuda_temp_5, first));
#line 771 "WindowModule.cs"
#line 771 "WindowModule.cs"
        long long* csharp2cuda_temp_6 = &((target)[csharp2cuda_i32_add(index, 1)]);
#line 771 "WindowModule.cs"
        long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
        (*(csharp2cuda_temp_6) = csharp2cuda_i64_sub(csharp2cuda_temp_7, second));
    }
    else
#line 774 "WindowModule.cs"
    {
#line 775 "WindowModule.cs"
#line 775 "WindowModule.cs"
        long long* csharp2cuda_temp_8 = &((target)[index]);
#line 775 "WindowModule.cs"
        long long csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
        (*(csharp2cuda_temp_8) = csharp2cuda_i64_add(csharp2cuda_temp_9, first));
#line 776 "WindowModule.cs"
#line 776 "WindowModule.cs"
        long long* csharp2cuda_temp_10 = &((target)[csharp2cuda_i32_add(index, 1)]);
#line 776 "WindowModule.cs"
        long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
        (*(csharp2cuda_temp_10) = csharp2cuda_i64_add(csharp2cuda_temp_11, second));
    }
#line 778 "WindowModule.cs"
    return index;
}

#line 908 "WindowModule.cs"
__device__ bool mathblocks_window_exact_any_below(const long long* value, int lowest, int position)
#line 910 "WindowModule.cs"
{
#line 911 "WindowModule.cs"
    int relative = csharp2cuda_i32_add(position, 352);
#line 912 "WindowModule.cs"
    int index = csharp2cuda_i32_shr(relative, 5);
#line 913 "WindowModule.cs"
    int offset = csharp2cuda_i32_and(relative, 31);
#line 914 "WindowModule.cs"
#line 914 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (value)[index];
    if (((csharp2cuda_i64_and(csharp2cuda_temp_0, csharp2cuda_i64_sub(csharp2cuda_i64_shl(1LL, offset), 1LL))) != (0LL)))
    {
#line 915 "WindowModule.cs"
        return true;
    }
#line 916 "WindowModule.cs"
    {
#line 916 "WindowModule.cs"
        int chunk = lowest;
        while (true)
        {
            if (!(((chunk) < (index))))
                break;
#line 917 "WindowModule.cs"
#line 917 "WindowModule.cs"
            long long csharp2cuda_temp_2 = (value)[chunk];
            if (((csharp2cuda_temp_2) != (0LL)))
            {
#line 918 "WindowModule.cs"
                return true;
            }
#line 916 "WindowModule.cs"
            int* csharp2cuda_temp_1 = &(chunk);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 919 "WindowModule.cs"
    return false;
}

#line 894 "WindowModule.cs"
__device__ long long mathblocks_window_exact_bits(const long long* value, int position, int count)
#line 896 "WindowModule.cs"
{
#line 897 "WindowModule.cs"
    int relative = csharp2cuda_i32_add(position, 352);
#line 898 "WindowModule.cs"
    int index = csharp2cuda_i32_shr(relative, 5);
#line 899 "WindowModule.cs"
    int offset = csharp2cuda_i32_and(relative, 31);
#line 900 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (value)[index];
#line 900 "WindowModule.cs"
    long long csharp2cuda_temp_1 = (value)[csharp2cuda_i32_add(index, 1)];
#line 900 "WindowModule.cs"
    unsigned long long word = ((((unsigned long long)(csharp2cuda_temp_0))) | (csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_temp_1)), 32)));
#line 901 "WindowModule.cs"
    unsigned long long result = csharp2cuda_u64_shr(word, offset);
#line 902 "WindowModule.cs"
    if (((offset) != (0)))
    {
#line 903 "WindowModule.cs"
#line 903 "WindowModule.cs"
        unsigned long long* csharp2cuda_temp_2 = &(result);
#line 903 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 903 "WindowModule.cs"
        long long csharp2cuda_temp_4 = (value)[csharp2cuda_i32_add(index, 2)];
        (*(csharp2cuda_temp_2) = ((csharp2cuda_temp_3) | (csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_temp_4)), csharp2cuda_i32_sub(64, offset)))));
    }
#line 904 "WindowModule.cs"
    return csharp2cuda_i64_from_bits(((result) & (((csharp2cuda_u64_shl(1ull, count)) - (1ull)))));
}

#line 783 "WindowModule.cs"
__device__ long long mathblocks_window_exact_carry(long long* target, int first, int last)
#line 785 "WindowModule.cs"
{
#line 786 "WindowModule.cs"
    long long carry = 0LL;
#line 787 "WindowModule.cs"
    {
#line 787 "WindowModule.cs"
        int index = first;
        while (true)
        {
            if (!(((index) <= (last))))
                break;
#line 788 "WindowModule.cs"
            {
#line 789 "WindowModule.cs"
                long long csharp2cuda_temp_1 = (target)[index];
#line 789 "WindowModule.cs"
                long long current = csharp2cuda_i64_add(csharp2cuda_temp_1, carry);
#line 790 "WindowModule.cs"
#line 790 "WindowModule.cs"
                long long* csharp2cuda_temp_2 = &(carry);
                (*(csharp2cuda_temp_2) = csharp2cuda_i64_shr(current, 32));
#line 791 "WindowModule.cs"
#line 791 "WindowModule.cs"
                long long* csharp2cuda_temp_3 = &((target)[index]);
                (*(csharp2cuda_temp_3) = csharp2cuda_i64_and(current, 4294967295LL));
            }
#line 787 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 793 "WindowModule.cs"
#line 793 "WindowModule.cs"
    long long* csharp2cuda_temp_4 = &((target)[csharp2cuda_i32_add(last, 1)]);
#line 793 "WindowModule.cs"
    long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
    (*(csharp2cuda_temp_4) = csharp2cuda_i64_add(csharp2cuda_temp_5, carry));
#line 794 "WindowModule.cs"
    return (target)[csharp2cuda_i32_add(last, 1)];
}

#line 734 "WindowModule.cs"
__device__ void mathblocks_window_exact_clear(long long* accumulator)
#line 736 "WindowModule.cs"
{
#line 737 "WindowModule.cs"
    {
#line 737 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (56))))
                break;
#line 738 "WindowModule.cs"
#line 738 "WindowModule.cs"
            long long* csharp2cuda_temp_1 = &((accumulator)[index]);
            (*(csharp2cuda_temp_1) = 0LL);
#line 737 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 739 "WindowModule.cs"
#line 739 "WindowModule.cs"
    long long* csharp2cuda_temp_2 = &((accumulator)[56]);
    (*(csharp2cuda_temp_2) = 28LL);
#line 740 "WindowModule.cs"
#line 740 "WindowModule.cs"
    long long* csharp2cuda_temp_3 = &((accumulator)[57]);
    (*(csharp2cuda_temp_3) = csharp2cuda_i64_neg(1LL));
#line 741 "WindowModule.cs"
#line 741 "WindowModule.cs"
    long long* csharp2cuda_temp_4 = &((accumulator)[58]);
    (*(csharp2cuda_temp_4) = 0LL);
}

#line 874 "WindowModule.cs"
__device__ int mathblocks_window_exact_load(long long* accumulator, bool* negative)
#line 876 "WindowModule.cs"
{
#line 877 "WindowModule.cs"
    long long* scratch = csharp2cuda_pointer_add(accumulator, 28);
#line 878 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (accumulator)[56];
#line 878 "WindowModule.cs"
    int lowest = csharp2cuda_i32_from_bits(csharp2cuda_temp_0);
#line 879 "WindowModule.cs"
    long long csharp2cuda_temp_1 = (accumulator)[57];
#line 879 "WindowModule.cs"
    int highest = csharp2cuda_i32_from_bits(csharp2cuda_temp_1);
#line 880 "WindowModule.cs"
    {
#line 880 "WindowModule.cs"
        int index = lowest;
        while (true)
        {
            if (!(((index) <= (highest))))
                break;
#line 881 "WindowModule.cs"
#line 881 "WindowModule.cs"
            long long* csharp2cuda_temp_3 = &((scratch)[index]);
#line 881 "WindowModule.cs"
            long long csharp2cuda_temp_4 = (accumulator)[index];
            (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 880 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
#line 882 "WindowModule.cs"
    {
#line 882 "WindowModule.cs"
        int index = csharp2cuda_i32_add(highest, 1);
        while (true)
        {
            if (!(((index) <= (csharp2cuda_i32_add(highest, 4)))))
                break;
#line 883 "WindowModule.cs"
#line 883 "WindowModule.cs"
            long long* csharp2cuda_temp_6 = &((scratch)[index]);
            (*(csharp2cuda_temp_6) = 0LL);
#line 882 "WindowModule.cs"
            int* csharp2cuda_temp_5 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
        }
    }
#line 884 "WindowModule.cs"
#line 884 "WindowModule.cs"
    bool* csharp2cuda_temp_7 = negative;
#line 884 "WindowModule.cs"
    long long csharp2cuda_temp_8 = mathblocks_window_exact_carry(scratch, lowest, highest);
    (*(csharp2cuda_temp_7) = ((csharp2cuda_temp_8) < (0LL)));
#line 885 "WindowModule.cs"
    if (*(negative))
#line 886 "WindowModule.cs"
    {
#line 887 "WindowModule.cs"
        mathblocks_window_exact_negate(scratch, lowest, csharp2cuda_i32_add(highest, 1));
#line 888 "WindowModule.cs"
        mathblocks_window_exact_carry(scratch, lowest, csharp2cuda_i32_add(highest, 1));
    }
#line 890 "WindowModule.cs"
    return csharp2cuda_i32_add(highest, 1);
}

#line 797 "WindowModule.cs"
__device__ void mathblocks_window_exact_negate(long long* target, int first, int last)
#line 799 "WindowModule.cs"
{
#line 800 "WindowModule.cs"
    {
#line 800 "WindowModule.cs"
        int index = first;
        while (true)
        {
            if (!(((index) <= (last))))
                break;
#line 801 "WindowModule.cs"
#line 801 "WindowModule.cs"
            long long* csharp2cuda_temp_1 = &((target)[index]);
#line 801 "WindowModule.cs"
            long long csharp2cuda_temp_2 = (target)[index];
            (*(csharp2cuda_temp_1) = csharp2cuda_i64_neg(csharp2cuda_temp_2));
#line 800 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 960 "WindowModule.cs"
__device__ void mathblocks_window_exact_read_pair(long long* accumulator, float* high, float* low, bool* zero)
#line 962 "WindowModule.cs"
{
#line 963 "WindowModule.cs"
#line 963 "WindowModule.cs"
    float* csharp2cuda_temp_0 = high;
    (*(csharp2cuda_temp_0) = 0.0f);
#line 964 "WindowModule.cs"
#line 964 "WindowModule.cs"
    float* csharp2cuda_temp_1 = low;
    (*(csharp2cuda_temp_1) = 0.0f);
#line 965 "WindowModule.cs"
#line 965 "WindowModule.cs"
    bool* csharp2cuda_temp_2 = zero;
    (*(csharp2cuda_temp_2) = true);
#line 966 "WindowModule.cs"
#line 966 "WindowModule.cs"
    long long csharp2cuda_temp_3 = (accumulator)[57];
    if (((csharp2cuda_temp_3) < (0LL)))
    {
#line 967 "WindowModule.cs"
        return;
    }
#line 968 "WindowModule.cs"
    long long* scratch = csharp2cuda_pointer_add(accumulator, 28);
#line 969 "WindowModule.cs"
    long long csharp2cuda_temp_4 = (accumulator)[56];
#line 969 "WindowModule.cs"
    int lowest = csharp2cuda_i32_from_bits(csharp2cuda_temp_4);
#line 970 "WindowModule.cs"
    bool negative = false;
#line 971 "WindowModule.cs"
    bool* csharp2cuda_temp_5 = &(negative);
#line 971 "WindowModule.cs"
    int top = mathblocks_window_exact_load(accumulator, csharp2cuda_temp_5);
#line 972 "WindowModule.cs"
    {
#line 972 "WindowModule.cs"
        int index = lowest;
        while (true)
        {
            if (!(((index) <= (top))))
                break;
#line 973 "WindowModule.cs"
#line 973 "WindowModule.cs"
            long long csharp2cuda_temp_7 = (scratch)[index];
            if (((csharp2cuda_temp_7) != (0LL)))
            {
#line 974 "WindowModule.cs"
#line 974 "WindowModule.cs"
                bool* csharp2cuda_temp_8 = zero;
                (*(csharp2cuda_temp_8) = false);
            }
#line 972 "WindowModule.cs"
            int* csharp2cuda_temp_6 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 975 "WindowModule.cs"
#line 975 "WindowModule.cs"
    float* csharp2cuda_temp_9 = high;
#line 975 "WindowModule.cs"
    float csharp2cuda_temp_10 = mathblocks_window_exact_round(scratch, lowest, top, false);
    (*(csharp2cuda_temp_9) = csharp2cuda_temp_10);
#line 976 "WindowModule.cs"
#line 976 "WindowModule.cs"
    float csharp2cuda_temp_11 = *(high);
    if ((!(isfinite(csharp2cuda_temp_11))))
#line 977 "WindowModule.cs"
    {
#line 978 "WindowModule.cs"
#line 978 "WindowModule.cs"
        float* csharp2cuda_temp_12 = high;
#line 978 "WindowModule.cs"
        float csharp2cuda_temp_13;
#line 978 "WindowModule.cs"
        if (negative)
        {
#line 978 "WindowModule.cs"
            float csharp2cuda_temp_14 = *(high);
#line 978 "WindowModule.cs"
            csharp2cuda_temp_13 = (-(csharp2cuda_temp_14));
        }
        else
        {
#line 978 "WindowModule.cs"
            csharp2cuda_temp_13 = *(high);
        }
        (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
#line 979 "WindowModule.cs"
        return;
    }
#line 981 "WindowModule.cs"
#line 981 "WindowModule.cs"
    float csharp2cuda_temp_15 = *(high);
    mathblocks_window_exact_add_to(scratch, csharp2cuda_temp_15, 0, true);
#line 982 "WindowModule.cs"
    long long csharp2cuda_temp_16 = mathblocks_window_exact_carry(scratch, lowest, top);
#line 982 "WindowModule.cs"
    bool rest_negative = ((csharp2cuda_temp_16) < (0LL));
#line 983 "WindowModule.cs"
    if (rest_negative)
#line 984 "WindowModule.cs"
    {
#line 985 "WindowModule.cs"
        mathblocks_window_exact_negate(scratch, lowest, csharp2cuda_i32_add(top, 1));
#line 986 "WindowModule.cs"
        mathblocks_window_exact_carry(scratch, lowest, csharp2cuda_i32_add(top, 1));
    }
#line 988 "WindowModule.cs"
#line 988 "WindowModule.cs"
    float* csharp2cuda_temp_17 = low;
#line 988 "WindowModule.cs"
    float csharp2cuda_temp_18 = mathblocks_window_exact_round(scratch, lowest, csharp2cuda_i32_add(top, 1), false);
    (*(csharp2cuda_temp_17) = csharp2cuda_temp_18);
#line 989 "WindowModule.cs"
    if (rest_negative)
    {
#line 990 "WindowModule.cs"
#line 990 "WindowModule.cs"
        float* csharp2cuda_temp_19 = low;
#line 990 "WindowModule.cs"
        float csharp2cuda_temp_20 = *(low);
        (*(csharp2cuda_temp_19) = (-(csharp2cuda_temp_20)));
    }
#line 991 "WindowModule.cs"
    if (negative)
#line 992 "WindowModule.cs"
    {
#line 993 "WindowModule.cs"
#line 993 "WindowModule.cs"
        float* csharp2cuda_temp_21 = high;
#line 993 "WindowModule.cs"
        float csharp2cuda_temp_22 = *(high);
        (*(csharp2cuda_temp_21) = (-(csharp2cuda_temp_22)));
#line 994 "WindowModule.cs"
#line 994 "WindowModule.cs"
        float* csharp2cuda_temp_23 = low;
#line 994 "WindowModule.cs"
        float csharp2cuda_temp_24 = *(low);
        (*(csharp2cuda_temp_23) = (-(csharp2cuda_temp_24)));
    }
}

#line 1001 "WindowModule.cs"
__device__ float mathblocks_window_exact_read_quotient(long long* accumulator, int divisor)
#line 1003 "WindowModule.cs"
{
#line 1004 "WindowModule.cs"
#line 1004 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (accumulator)[57];
    if (((csharp2cuda_temp_0) < (0LL)))
    {
#line 1005 "WindowModule.cs"
        return 0.0f;
    }
#line 1006 "WindowModule.cs"
    long long* scratch = csharp2cuda_pointer_add(accumulator, 28);
#line 1007 "WindowModule.cs"
    long long csharp2cuda_temp_1 = (accumulator)[56];
#line 1007 "WindowModule.cs"
    int lowest = csharp2cuda_i32_from_bits(csharp2cuda_temp_1);
#line 1008 "WindowModule.cs"
    bool negative = false;
#line 1009 "WindowModule.cs"
    bool* csharp2cuda_temp_2 = &(negative);
#line 1009 "WindowModule.cs"
    int top = mathblocks_window_exact_load(accumulator, csharp2cuda_temp_2);
#line 1010 "WindowModule.cs"
    int leading = top;
#line 1011 "WindowModule.cs"
    while (true)
    {
#line 1011 "WindowModule.cs"
        bool csharp2cuda_temp_3;
#line 1011 "WindowModule.cs"
        if (((leading) > (lowest)))
        {
#line 1011 "WindowModule.cs"
            long long csharp2cuda_temp_4 = (scratch)[leading];
#line 1011 "WindowModule.cs"
            csharp2cuda_temp_3 = ((csharp2cuda_temp_4) == (0LL));
        }
        else
        {
#line 1011 "WindowModule.cs"
            csharp2cuda_temp_3 = false;
        }
        if (!(csharp2cuda_temp_3))
            break;
#line 1012 "WindowModule.cs"
#line 1012 "WindowModule.cs"
        int* csharp2cuda_temp_5 = &(leading);
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
    }
#line 1013 "WindowModule.cs"
    int csharp2cuda_temp_6;
#line 1013 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(leading, 4)) < (lowest)))
    {
#line 1013 "WindowModule.cs"
        csharp2cuda_temp_6 = csharp2cuda_i32_sub(leading, 4);
    }
    else
    {
#line 1013 "WindowModule.cs"
        csharp2cuda_temp_6 = lowest;
    }
#line 1013 "WindowModule.cs"
    int start = csharp2cuda_temp_6;
#line 1014 "WindowModule.cs"
    if (((start) < (0)))
    {
#line 1015 "WindowModule.cs"
#line 1015 "WindowModule.cs"
        int* csharp2cuda_temp_7 = &(start);
        (*(csharp2cuda_temp_7) = 0);
    }
#line 1016 "WindowModule.cs"
    long long remainder = 0LL;
#line 1017 "WindowModule.cs"
    {
#line 1017 "WindowModule.cs"
        int index = csharp2cuda_i32_add(top, 1);
        while (true)
        {
            if (!(((index) >= (start))))
                break;
#line 1018 "WindowModule.cs"
            {
#line 1019 "WindowModule.cs"
                long long csharp2cuda_temp_9 = (scratch)[index];
#line 1019 "WindowModule.cs"
                long long current = csharp2cuda_i64_or(csharp2cuda_i64_shl(remainder, 32), csharp2cuda_temp_9);
#line 1020 "WindowModule.cs"
#line 1020 "WindowModule.cs"
                long long* csharp2cuda_temp_10 = &((scratch)[index]);
#line 1020 "WindowModule.cs"
                long long csharp2cuda_temp_11 = csharp2cuda_i64_div(current, ((long long)(divisor)));
                (*(csharp2cuda_temp_10) = csharp2cuda_temp_11);
#line 1021 "WindowModule.cs"
#line 1021 "WindowModule.cs"
                long long* csharp2cuda_temp_12 = &(remainder);
#line 1021 "WindowModule.cs"
                long long csharp2cuda_temp_13 = csharp2cuda_i64_rem(current, ((long long)(divisor)));
                (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
            }
#line 1017 "WindowModule.cs"
            int* csharp2cuda_temp_8 = &(index);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_8));
        }
    }
#line 1023 "WindowModule.cs"
    float result = mathblocks_window_exact_round(scratch, start, csharp2cuda_i32_add(top, 1), ((remainder) != (0LL)));
#line 1024 "WindowModule.cs"
    {
#line 1024 "WindowModule.cs"
        int index = start;
        while (true)
        {
            if (!(((index) < (lowest))))
                break;
#line 1025 "WindowModule.cs"
#line 1025 "WindowModule.cs"
            long long* csharp2cuda_temp_15 = &((scratch)[index]);
            (*(csharp2cuda_temp_15) = 0LL);
#line 1024 "WindowModule.cs"
            int* csharp2cuda_temp_14 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
        }
    }
#line 1026 "WindowModule.cs"
#line 1026 "WindowModule.cs"
    float csharp2cuda_temp_16;
#line 1026 "WindowModule.cs"
    if (negative)
    {
#line 1026 "WindowModule.cs"
        csharp2cuda_temp_16 = (-(result));
    }
    else
    {
#line 1026 "WindowModule.cs"
        csharp2cuda_temp_16 = result;
    }
    return csharp2cuda_temp_16;
}

#line 924 "WindowModule.cs"
__device__ float mathblocks_window_exact_round(const long long* value, int lowest, int top, bool sticky)
#line 926 "WindowModule.cs"
{
#line 927 "WindowModule.cs"
    int chunk = top;
#line 928 "WindowModule.cs"
    while (true)
    {
#line 928 "WindowModule.cs"
        bool csharp2cuda_temp_0;
#line 928 "WindowModule.cs"
        if (((chunk) >= (lowest)))
        {
#line 928 "WindowModule.cs"
            long long csharp2cuda_temp_1 = (value)[chunk];
#line 928 "WindowModule.cs"
            csharp2cuda_temp_0 = ((csharp2cuda_temp_1) == (0LL));
        }
        else
        {
#line 928 "WindowModule.cs"
            csharp2cuda_temp_0 = false;
        }
        if (!(csharp2cuda_temp_0))
            break;
#line 929 "WindowModule.cs"
#line 929 "WindowModule.cs"
        int* csharp2cuda_temp_2 = &(chunk);
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_2));
    }
#line 930 "WindowModule.cs"
    if (((chunk) < (lowest)))
    {
#line 931 "WindowModule.cs"
        return 0.0f;
    }
#line 932 "WindowModule.cs"
    int bit = 31;
#line 933 "WindowModule.cs"
    while (true)
    {
#line 933 "WindowModule.cs"
        long long csharp2cuda_temp_3 = (value)[chunk];
        if (!(((csharp2cuda_i64_and(csharp2cuda_i64_shr(csharp2cuda_temp_3, bit), 1LL)) == (0LL))))
            break;
#line 934 "WindowModule.cs"
#line 934 "WindowModule.cs"
        int* csharp2cuda_temp_4 = &(bit);
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_4));
    }
#line 935 "WindowModule.cs"
    int most = csharp2cuda_i32_add(csharp2cuda_i32_add(csharp2cuda_i32_neg(352), csharp2cuda_i32_mul(32, chunk)), bit);
#line 936 "WindowModule.cs"
    int csharp2cuda_temp_5;
#line 936 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(most, 23)) < (csharp2cuda_i32_neg(149))))
    {
#line 936 "WindowModule.cs"
        csharp2cuda_temp_5 = csharp2cuda_i32_neg(149);
    }
    else
    {
#line 936 "WindowModule.cs"
        csharp2cuda_temp_5 = csharp2cuda_i32_sub(most, 23);
    }
#line 936 "WindowModule.cs"
    int least = csharp2cuda_temp_5;
#line 937 "WindowModule.cs"
    int count = csharp2cuda_i32_add(csharp2cuda_i32_sub(most, least), 1);
#line 938 "WindowModule.cs"
    long long csharp2cuda_temp_6;
#line 938 "WindowModule.cs"
    if (((count) > (0)))
    {
#line 938 "WindowModule.cs"
        csharp2cuda_temp_6 = mathblocks_window_exact_bits(value, least, count);
    }
    else
    {
#line 938 "WindowModule.cs"
        csharp2cuda_temp_6 = 0LL;
    }
#line 938 "WindowModule.cs"
    long long significand = csharp2cuda_temp_6;
#line 939 "WindowModule.cs"
    long long csharp2cuda_temp_7 = mathblocks_window_exact_bits(value, csharp2cuda_i32_sub(least, 1), 1);
#line 939 "WindowModule.cs"
    bool round = ((csharp2cuda_temp_7) != (0LL));
#line 940 "WindowModule.cs"
    bool csharp2cuda_temp_8;
#line 940 "WindowModule.cs"
    if (!(sticky))
    {
#line 940 "WindowModule.cs"
        csharp2cuda_temp_8 = mathblocks_window_exact_any_below(value, lowest, csharp2cuda_i32_sub(least, 1));
    }
    else
    {
#line 940 "WindowModule.cs"
        csharp2cuda_temp_8 = true;
    }
#line 940 "WindowModule.cs"
    bool below = csharp2cuda_temp_8;
#line 941 "WindowModule.cs"
#line 941 "WindowModule.cs"
    bool csharp2cuda_temp_9;
#line 941 "WindowModule.cs"
    if (round)
    {
#line 941 "WindowModule.cs"
        bool csharp2cuda_temp_10;
#line 941 "WindowModule.cs"
        if (!(below))
        {
#line 941 "WindowModule.cs"
            csharp2cuda_temp_10 = ((csharp2cuda_i64_and(significand, 1LL)) != (0LL));
        }
        else
        {
#line 941 "WindowModule.cs"
            csharp2cuda_temp_10 = true;
        }
#line 941 "WindowModule.cs"
        csharp2cuda_temp_9 = csharp2cuda_temp_10;
    }
    else
    {
#line 941 "WindowModule.cs"
        csharp2cuda_temp_9 = false;
    }
    if (csharp2cuda_temp_9)
    {
#line 942 "WindowModule.cs"
#line 942 "WindowModule.cs"
        long long* csharp2cuda_temp_11 = &(significand);
        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_11));
    }
#line 943 "WindowModule.cs"
    if (((significand) == (csharp2cuda_i64_shl(1LL, 24))))
#line 944 "WindowModule.cs"
    {
#line 945 "WindowModule.cs"
#line 945 "WindowModule.cs"
        long long* csharp2cuda_temp_12 = &(significand);
        (*(csharp2cuda_temp_12) = csharp2cuda_i64_shl(1LL, 23));
#line 946 "WindowModule.cs"
#line 946 "WindowModule.cs"
        int* csharp2cuda_temp_13 = &(least);
        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
    }
#line 948 "WindowModule.cs"
    if (((significand) >= (csharp2cuda_i64_shl(1LL, 23))))
#line 949 "WindowModule.cs"
    {
#line 950 "WindowModule.cs"
        int biased = csharp2cuda_i32_add(least, 150);
#line 951 "WindowModule.cs"
        if (((biased) >= (255)))
        {
#line 952 "WindowModule.cs"
            return __int_as_float(2139095040);
        }
#line 953 "WindowModule.cs"
        return __int_as_float(csharp2cuda_i32_or(csharp2cuda_i32_shl(biased, 23), csharp2cuda_i32_from_bits(csharp2cuda_i64_sub(significand, csharp2cuda_i64_shl(1LL, 23)))));
    }
#line 955 "WindowModule.cs"
    return __int_as_float(csharp2cuda_i32_from_bits(significand));
}

#line 1038 "WindowModule.cs"
__device__ void mathblocks_window_fast_two_sum(float a, float b, float* s, float* e)
#line 1040 "WindowModule.cs"
{
#line 1041 "WindowModule.cs"
#line 1041 "WindowModule.cs"
    float* csharp2cuda_temp_0 = s;
    (*(csharp2cuda_temp_0) = __fadd_rn(a, b));
#line 1042 "WindowModule.cs"
#line 1042 "WindowModule.cs"
    float* csharp2cuda_temp_1 = e;
#line 1042 "WindowModule.cs"
    float csharp2cuda_temp_2 = *(s);
    (*(csharp2cuda_temp_1) = __fsub_rn(b, __fsub_rn(csharp2cuda_temp_2, a)));
}

#line 1286 "WindowModule.cs"
__device__ void mathblocks_window_group_ranks(
    const float* group,
    int size,
    unsigned char* pool,
    int* rank,
    float* sorted,
    int lane,
    int lanes)
#line 1295 "WindowModule.cs"
{
#line 1296 "WindowModule.cs"
    int chunk = csharp2cuda_i32_div(csharp2cuda_i32_sub(csharp2cuda_i32_add(size, lanes), 1), lanes);
#line 1297 "WindowModule.cs"
    int rounds = 0;
#line 1298 "WindowModule.cs"
    {
#line 1298 "WindowModule.cs"
        long long run = ((long long)(chunk));
        while (true)
        {
            if (!(((run) < (((long long)(size))))))
                break;
#line 1299 "WindowModule.cs"
#line 1299 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(rounds);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 1298 "WindowModule.cs"
            long long* csharp2cuda_temp_0 = &(run);
#line 1298 "WindowModule.cs"
            long long csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i64_mul(csharp2cuda_temp_1, ((long long)(2))));
        }
    }
#line 1301 "WindowModule.cs"
    unsigned long long* first_array = ((unsigned long long*)(pool));
#line 1302 "WindowModule.cs"
    unsigned long long* second_array = csharp2cuda_pointer_add(first_array, size);
#line 1303 "WindowModule.cs"
    int csharp2cuda_temp_3 = csharp2cuda_i32_rem(rounds, 2);
#line 1303 "WindowModule.cs"
    unsigned long long* csharp2cuda_temp_4;
#line 1303 "WindowModule.cs"
    if (((csharp2cuda_temp_3) == (0)))
    {
#line 1303 "WindowModule.cs"
        csharp2cuda_temp_4 = second_array;
    }
    else
    {
#line 1303 "WindowModule.cs"
        csharp2cuda_temp_4 = first_array;
    }
#line 1303 "WindowModule.cs"
    unsigned long long* from = csharp2cuda_temp_4;
#line 1304 "WindowModule.cs"
    int csharp2cuda_temp_5 = csharp2cuda_i32_rem(rounds, 2);
#line 1304 "WindowModule.cs"
    unsigned long long* csharp2cuda_temp_6;
#line 1304 "WindowModule.cs"
    if (((csharp2cuda_temp_5) == (0)))
    {
#line 1304 "WindowModule.cs"
        csharp2cuda_temp_6 = first_array;
    }
    else
    {
#line 1304 "WindowModule.cs"
        csharp2cuda_temp_6 = second_array;
    }
#line 1304 "WindowModule.cs"
    unsigned long long* to = csharp2cuda_temp_6;
#line 1305 "WindowModule.cs"
    long long begin_long = csharp2cuda_i64_mul(((long long)(lane)), ((long long)(chunk)));
#line 1306 "WindowModule.cs"
    int csharp2cuda_temp_7;
#line 1306 "WindowModule.cs"
    if (((begin_long) < (((long long)(size)))))
    {
#line 1306 "WindowModule.cs"
        csharp2cuda_temp_7 = csharp2cuda_i32_from_bits(begin_long);
    }
    else
    {
#line 1306 "WindowModule.cs"
        csharp2cuda_temp_7 = size;
    }
#line 1306 "WindowModule.cs"
    int begin = csharp2cuda_temp_7;
#line 1307 "WindowModule.cs"
    int csharp2cuda_temp_8;
#line 1307 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(size, begin)) < (chunk)))
    {
#line 1307 "WindowModule.cs"
        csharp2cuda_temp_8 = size;
    }
    else
    {
#line 1307 "WindowModule.cs"
        csharp2cuda_temp_8 = csharp2cuda_i32_add(begin, chunk);
    }
#line 1307 "WindowModule.cs"
    int stop = csharp2cuda_temp_8;
#line 1308 "WindowModule.cs"
    {
#line 1308 "WindowModule.cs"
        int position = begin;
        while (true)
        {
            if (!(((position) < (stop))))
                break;
#line 1309 "WindowModule.cs"
#line 1309 "WindowModule.cs"
            unsigned long long* csharp2cuda_temp_10 = &((from)[position]);
#line 1309 "WindowModule.cs"
            float csharp2cuda_temp_11 = (group)[position];
            (*(csharp2cuda_temp_10) = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Key_506b6a19d12f414c(csharp2cuda_temp_11, position));
#line 1308 "WindowModule.cs"
            int* csharp2cuda_temp_9 = &(position);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
        }
    }
#line 1310 "WindowModule.cs"
    mathblocks_window_key_sort(csharp2cuda_pointer_add(from, begin), csharp2cuda_i32_sub(stop, begin));
#line 1311 "WindowModule.cs"
    __syncthreads();
#line 1312 "WindowModule.cs"
    {
#line 1312 "WindowModule.cs"
        long long run = ((long long)(chunk));
        while (true)
        {
            if (!(((run) < (((long long)(size))))))
                break;
#line 1313 "WindowModule.cs"
            {
#line 1314 "WindowModule.cs"
                if (((begin) < (stop)))
#line 1315 "WindowModule.cs"
                {
#line 1316 "WindowModule.cs"
                    long long csharp2cuda_temp_14 = csharp2cuda_i64_div(((long long)(begin)), csharp2cuda_i64_mul(((long long)(2)), run));
#line 1316 "WindowModule.cs"
                    long long pair = csharp2cuda_i64_mul(csharp2cuda_temp_14, csharp2cuda_i64_mul(((long long)(2)), run));
#line 1317 "WindowModule.cs"
                    long long csharp2cuda_temp_15;
#line 1317 "WindowModule.cs"
                    if (((csharp2cuda_i64_add(pair, run)) < (((long long)(size)))))
                    {
#line 1317 "WindowModule.cs"
                        csharp2cuda_temp_15 = csharp2cuda_i64_add(pair, run);
                    }
                    else
                    {
#line 1317 "WindowModule.cs"
                        csharp2cuda_temp_15 = ((long long)(size));
                    }
#line 1317 "WindowModule.cs"
                    long long middle = csharp2cuda_temp_15;
#line 1318 "WindowModule.cs"
                    long long csharp2cuda_temp_16;
#line 1318 "WindowModule.cs"
                    if (((csharp2cuda_i64_add(pair, csharp2cuda_i64_mul(((long long)(2)), run))) < (((long long)(size)))))
                    {
#line 1318 "WindowModule.cs"
                        csharp2cuda_temp_16 = csharp2cuda_i64_add(pair, csharp2cuda_i64_mul(((long long)(2)), run));
                    }
                    else
                    {
#line 1318 "WindowModule.cs"
                        csharp2cuda_temp_16 = ((long long)(size));
                    }
#line 1318 "WindowModule.cs"
                    long long pair_end = csharp2cuda_temp_16;
#line 1319 "WindowModule.cs"
                    unsigned long long* a = csharp2cuda_pointer_add(from, csharp2cuda_i32_from_bits(pair));
#line 1320 "WindowModule.cs"
                    unsigned long long* b = csharp2cuda_pointer_add(from, csharp2cuda_i32_from_bits(middle));
#line 1321 "WindowModule.cs"
                    int a_count = csharp2cuda_i32_from_bits(csharp2cuda_i64_sub(middle, pair));
#line 1322 "WindowModule.cs"
                    int b_count = csharp2cuda_i32_from_bits(csharp2cuda_i64_sub(pair_end, middle));
#line 1323 "WindowModule.cs"
                    int diagonal = csharp2cuda_i32_from_bits(csharp2cuda_i64_sub(((long long)(begin)), pair));
#line 1324 "WindowModule.cs"
                    int csharp2cuda_temp_17;
#line 1324 "WindowModule.cs"
                    if (((diagonal) > (b_count)))
                    {
#line 1324 "WindowModule.cs"
                        csharp2cuda_temp_17 = csharp2cuda_i32_sub(diagonal, b_count);
                    }
                    else
                    {
#line 1324 "WindowModule.cs"
                        csharp2cuda_temp_17 = 0;
                    }
#line 1324 "WindowModule.cs"
                    int low = csharp2cuda_temp_17;
#line 1325 "WindowModule.cs"
                    int csharp2cuda_temp_18;
#line 1325 "WindowModule.cs"
                    if (((diagonal) < (a_count)))
                    {
#line 1325 "WindowModule.cs"
                        csharp2cuda_temp_18 = diagonal;
                    }
                    else
                    {
#line 1325 "WindowModule.cs"
                        csharp2cuda_temp_18 = a_count;
                    }
#line 1325 "WindowModule.cs"
                    int high = csharp2cuda_temp_18;
#line 1326 "WindowModule.cs"
                    while (true)
                    {
                        if (!(((low) < (high))))
                            break;
#line 1327 "WindowModule.cs"
                        {
#line 1328 "WindowModule.cs"
                            int csharp2cuda_temp_19 = csharp2cuda_i32_div(csharp2cuda_i32_sub(high, low), 2);
#line 1328 "WindowModule.cs"
                            int probe = csharp2cuda_i32_add(low, csharp2cuda_temp_19);
#line 1329 "WindowModule.cs"
#line 1329 "WindowModule.cs"
                            unsigned long long csharp2cuda_temp_20 = (a)[probe];
#line 1329 "WindowModule.cs"
                            unsigned long long csharp2cuda_temp_21 = (b)[csharp2cuda_i32_sub(csharp2cuda_i32_sub(diagonal, 1), probe)];
                            if (((csharp2cuda_temp_20) < (csharp2cuda_temp_21)))
                            {
#line 1330 "WindowModule.cs"
#line 1330 "WindowModule.cs"
                                int* csharp2cuda_temp_22 = &(low);
                                (*(csharp2cuda_temp_22) = csharp2cuda_i32_add(probe, 1));
                            }
                            else
                            {
#line 1332 "WindowModule.cs"
#line 1332 "WindowModule.cs"
                                int* csharp2cuda_temp_23 = &(high);
                                (*(csharp2cuda_temp_23) = probe);
                            }
                        }
                    }
#line 1334 "WindowModule.cs"
                    int i = low;
#line 1335 "WindowModule.cs"
                    int j = csharp2cuda_i32_sub(diagonal, low);
#line 1336 "WindowModule.cs"
                    {
#line 1336 "WindowModule.cs"
                        int index = begin;
                        while (true)
                        {
                            if (!(((index) < (stop))))
                                break;
#line 1337 "WindowModule.cs"
                            {
#line 1338 "WindowModule.cs"
#line 1338 "WindowModule.cs"
                                bool csharp2cuda_temp_25;
#line 1338 "WindowModule.cs"
                                if (!(((j) >= (b_count))))
                                {
#line 1338 "WindowModule.cs"
                                    bool csharp2cuda_temp_26;
#line 1338 "WindowModule.cs"
                                    if (((i) < (a_count)))
                                    {
#line 1338 "WindowModule.cs"
                                        unsigned long long csharp2cuda_temp_27 = (a)[i];
#line 1338 "WindowModule.cs"
                                        unsigned long long csharp2cuda_temp_28 = (b)[j];
#line 1338 "WindowModule.cs"
                                        csharp2cuda_temp_26 = ((csharp2cuda_temp_27) < (csharp2cuda_temp_28));
                                    }
                                    else
                                    {
#line 1338 "WindowModule.cs"
                                        csharp2cuda_temp_26 = false;
                                    }
#line 1338 "WindowModule.cs"
                                    csharp2cuda_temp_25 = csharp2cuda_temp_26;
                                }
                                else
                                {
#line 1338 "WindowModule.cs"
                                    csharp2cuda_temp_25 = true;
                                }
                                if (csharp2cuda_temp_25)
                                {
#line 1339 "WindowModule.cs"
#line 1339 "WindowModule.cs"
                                    unsigned long long* csharp2cuda_temp_29 = &((to)[index]);
#line 1339 "WindowModule.cs"
                                    int* csharp2cuda_temp_30 = &(i);
#line 1339 "WindowModule.cs"
                                    int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 1339 "WindowModule.cs"
                                    unsigned long long csharp2cuda_temp_32 = (a)[csharp2cuda_temp_31];
                                    (*(csharp2cuda_temp_29) = csharp2cuda_temp_32);
                                }
                                else
                                {
#line 1341 "WindowModule.cs"
#line 1341 "WindowModule.cs"
                                    unsigned long long* csharp2cuda_temp_33 = &((to)[index]);
#line 1341 "WindowModule.cs"
                                    int* csharp2cuda_temp_34 = &(j);
#line 1341 "WindowModule.cs"
                                    int csharp2cuda_temp_35 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_34));
#line 1341 "WindowModule.cs"
                                    unsigned long long csharp2cuda_temp_36 = (b)[csharp2cuda_temp_35];
                                    (*(csharp2cuda_temp_33) = csharp2cuda_temp_36);
                                }
                            }
#line 1336 "WindowModule.cs"
                            int* csharp2cuda_temp_24 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
                        }
                    }
                }
#line 1344 "WindowModule.cs"
                __syncthreads();
#line 1345 "WindowModule.cs"
                unsigned long long* swap = from;
#line 1346 "WindowModule.cs"
#line 1346 "WindowModule.cs"
                unsigned long long** csharp2cuda_temp_37 = &(from);
                (*(csharp2cuda_temp_37) = to);
#line 1347 "WindowModule.cs"
#line 1347 "WindowModule.cs"
                unsigned long long** csharp2cuda_temp_38 = &(to);
                (*(csharp2cuda_temp_38) = swap);
            }
#line 1312 "WindowModule.cs"
            long long* csharp2cuda_temp_12 = &(run);
#line 1312 "WindowModule.cs"
            long long csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
            (*(csharp2cuda_temp_12) = csharp2cuda_i64_mul(csharp2cuda_temp_13, ((long long)(2))));
        }
    }
#line 1349 "WindowModule.cs"
    {
#line 1349 "WindowModule.cs"
        int index = begin;
        while (true)
        {
            if (!(((index) < (stop))))
                break;
#line 1350 "WindowModule.cs"
            {
#line 1351 "WindowModule.cs"
                unsigned long long csharp2cuda_temp_40 = (from)[index];
#line 1351 "WindowModule.cs"
                int position = csharp2cuda_i32_from_bits(((unsigned int)(csharp2cuda_temp_40)));
#line 1352 "WindowModule.cs"
#line 1352 "WindowModule.cs"
                int* csharp2cuda_temp_41 = &((rank)[position]);
                (*(csharp2cuda_temp_41) = index);
#line 1353 "WindowModule.cs"
#line 1353 "WindowModule.cs"
                float* csharp2cuda_temp_42 = &((sorted)[index]);
#line 1353 "WindowModule.cs"
                float csharp2cuda_temp_43 = (group)[position];
                (*(csharp2cuda_temp_42) = csharp2cuda_temp_43);
            }
#line 1349 "WindowModule.cs"
            int* csharp2cuda_temp_39 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_39));
        }
    }
#line 1355 "WindowModule.cs"
    __syncthreads();
}

#line 323 "WindowModule.cs"
__device__ void mathblocks_window_heap_sift(float* values, int root, int end)
#line 325 "WindowModule.cs"
{
#line 326 "WindowModule.cs"
    int child = csharp2cuda_i32_add(csharp2cuda_i32_mul(2, root), 1);
#line 327 "WindowModule.cs"
    while (true)
    {
        if (!(((child) < (end))))
            break;
#line 328 "WindowModule.cs"
        {
#line 329 "WindowModule.cs"
#line 329 "WindowModule.cs"
            bool csharp2cuda_temp_0;
#line 329 "WindowModule.cs"
            if (((csharp2cuda_i32_add(child, 1)) < (end)))
            {
#line 329 "WindowModule.cs"
                float csharp2cuda_temp_1 = (values)[csharp2cuda_i32_add(child, 1)];
#line 329 "WindowModule.cs"
                float csharp2cuda_temp_2 = (values)[child];
#line 329 "WindowModule.cs"
                csharp2cuda_temp_0 = ((csharp2cuda_temp_1) > (csharp2cuda_temp_2));
            }
            else
            {
#line 329 "WindowModule.cs"
                csharp2cuda_temp_0 = false;
            }
            if (csharp2cuda_temp_0)
            {
#line 330 "WindowModule.cs"
#line 330 "WindowModule.cs"
                int* csharp2cuda_temp_3 = &(child);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
            }
#line 331 "WindowModule.cs"
#line 331 "WindowModule.cs"
            float csharp2cuda_temp_4 = (values)[child];
#line 331 "WindowModule.cs"
            float csharp2cuda_temp_5 = (values)[root];
            if ((!(((csharp2cuda_temp_4) > (csharp2cuda_temp_5)))))
            {
#line 332 "WindowModule.cs"
                break;
            }
#line 333 "WindowModule.cs"
            float moved = (values)[root];
#line 334 "WindowModule.cs"
#line 334 "WindowModule.cs"
            float* csharp2cuda_temp_6 = &((values)[root]);
#line 334 "WindowModule.cs"
            float csharp2cuda_temp_7 = (values)[child];
            (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 335 "WindowModule.cs"
#line 335 "WindowModule.cs"
            float* csharp2cuda_temp_8 = &((values)[child]);
            (*(csharp2cuda_temp_8) = moved);
#line 336 "WindowModule.cs"
#line 336 "WindowModule.cs"
            int* csharp2cuda_temp_9 = &(root);
            (*(csharp2cuda_temp_9) = child);
#line 337 "WindowModule.cs"
#line 337 "WindowModule.cs"
            int* csharp2cuda_temp_10 = &(child);
            (*(csharp2cuda_temp_10) = csharp2cuda_i32_add(csharp2cuda_i32_mul(2, root), 1));
        }
    }
}

#line 343 "WindowModule.cs"
__device__ void mathblocks_window_heap_sort(float* values, int count)
#line 345 "WindowModule.cs"
{
#line 346 "WindowModule.cs"
    {
#line 346 "WindowModule.cs"
        int csharp2cuda_temp_0 = csharp2cuda_i32_div(count, 2);
#line 346 "WindowModule.cs"
        int start = csharp2cuda_i32_sub(csharp2cuda_temp_0, 1);
        while (true)
        {
            if (!(((start) >= (0))))
                break;
#line 347 "WindowModule.cs"
            mathblocks_window_heap_sift(values, start, count);
#line 346 "WindowModule.cs"
            int* csharp2cuda_temp_1 = &(start);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_1));
        }
    }
#line 348 "WindowModule.cs"
    {
#line 348 "WindowModule.cs"
        int end = csharp2cuda_i32_sub(count, 1);
        while (true)
        {
            if (!(((end) > (0))))
                break;
#line 349 "WindowModule.cs"
            {
#line 350 "WindowModule.cs"
                float top = (values)[0];
#line 351 "WindowModule.cs"
#line 351 "WindowModule.cs"
                float* csharp2cuda_temp_3 = &((values)[0]);
#line 351 "WindowModule.cs"
                float csharp2cuda_temp_4 = (values)[end];
                (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 352 "WindowModule.cs"
#line 352 "WindowModule.cs"
                float* csharp2cuda_temp_5 = &((values)[end]);
                (*(csharp2cuda_temp_5) = top);
#line 353 "WindowModule.cs"
                mathblocks_window_heap_sift(values, 0, end);
            }
#line 348 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(end);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_2));
        }
    }
}

#line 1091 "WindowModule.cs"
__device__ bool mathblocks_window_in_range(float value, float largest)
#line 1093 "WindowModule.cs"
{
#line 1094 "WindowModule.cs"
#line 1094 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 1094 "WindowModule.cs"
    if (!(((value) == (0.0f))))
    {
#line 1095 "WindowModule.cs"
        bool csharp2cuda_temp_1;
#line 1095 "WindowModule.cs"
        if (((fabsf(value)) >= (mathblocks_window_power_of_two(csharp2cuda_i32_neg(101)))))
        {
#line 1095 "WindowModule.cs"
            csharp2cuda_temp_1 = ((fabsf(value)) <= (largest));
        }
        else
        {
#line 1095 "WindowModule.cs"
            csharp2cuda_temp_1 = false;
        }
#line 1094 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
    }
    else
    {
#line 1094 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
    return csharp2cuda_temp_0;
}

#line 1208 "WindowModule.cs"
__device__ bool mathblocks_window_is_order(int source)
#line 1210 "WindowModule.cs"
{
#line 1211 "WindowModule.cs"
#line 1211 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 1211 "WindowModule.cs"
    if (!(((source) == (3))))
    {
#line 1211 "WindowModule.cs"
        csharp2cuda_temp_0 = ((source) == (8));
    }
    else
    {
#line 1211 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 1211 "WindowModule.cs"
    bool csharp2cuda_temp_1;
#line 1211 "WindowModule.cs"
    if (!(csharp2cuda_temp_0))
    {
#line 1211 "WindowModule.cs"
        csharp2cuda_temp_1 = ((source) == (47));
    }
    else
    {
#line 1211 "WindowModule.cs"
        csharp2cuda_temp_1 = true;
    }
#line 1211 "WindowModule.cs"
    bool csharp2cuda_temp_2;
#line 1211 "WindowModule.cs"
    if (!(csharp2cuda_temp_1))
    {
#line 1211 "WindowModule.cs"
        csharp2cuda_temp_2 = ((source) == (48));
    }
    else
    {
#line 1211 "WindowModule.cs"
        csharp2cuda_temp_2 = true;
    }
    return csharp2cuda_temp_2;
}

#line 1248 "WindowModule.cs"
__device__ void mathblocks_window_key_sort(unsigned long long* keys, int count)
#line 1250 "WindowModule.cs"
{
#line 1251 "WindowModule.cs"
    int start = csharp2cuda_i32_div(count, 2);
#line 1252 "WindowModule.cs"
    int end = count;
#line 1253 "WindowModule.cs"
    while (true)
    {
        if (!(((end) > (1))))
            break;
#line 1254 "WindowModule.cs"
        {
#line 1255 "WindowModule.cs"
            unsigned long long moved = 0ull;
#line 1256 "WindowModule.cs"
            if (((start) > (0)))
#line 1257 "WindowModule.cs"
            {
#line 1258 "WindowModule.cs"
#line 1258 "WindowModule.cs"
                int* csharp2cuda_temp_0 = &(start);
                csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_0));
#line 1259 "WindowModule.cs"
#line 1259 "WindowModule.cs"
                unsigned long long* csharp2cuda_temp_1 = &(moved);
#line 1259 "WindowModule.cs"
                unsigned long long csharp2cuda_temp_2 = (keys)[start];
                (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
            }
            else
#line 1262 "WindowModule.cs"
            {
#line 1263 "WindowModule.cs"
#line 1263 "WindowModule.cs"
                int* csharp2cuda_temp_3 = &(end);
                csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_3));
#line 1264 "WindowModule.cs"
#line 1264 "WindowModule.cs"
                unsigned long long* csharp2cuda_temp_4 = &(moved);
#line 1264 "WindowModule.cs"
                unsigned long long csharp2cuda_temp_5 = (keys)[end];
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 1265 "WindowModule.cs"
#line 1265 "WindowModule.cs"
                unsigned long long* csharp2cuda_temp_6 = &((keys)[end]);
#line 1265 "WindowModule.cs"
                unsigned long long csharp2cuda_temp_7 = (keys)[0];
                (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
            }
#line 1267 "WindowModule.cs"
            int root = start;
#line 1268 "WindowModule.cs"
            int child = csharp2cuda_i32_add(csharp2cuda_i32_mul(2, root), 1);
#line 1269 "WindowModule.cs"
            while (true)
            {
                if (!(((child) < (end))))
                    break;
#line 1270 "WindowModule.cs"
                {
#line 1271 "WindowModule.cs"
#line 1271 "WindowModule.cs"
                    bool csharp2cuda_temp_8;
#line 1271 "WindowModule.cs"
                    if (((csharp2cuda_i32_add(child, 1)) < (end)))
                    {
#line 1271 "WindowModule.cs"
                        unsigned long long csharp2cuda_temp_9 = (keys)[csharp2cuda_i32_add(child, 1)];
#line 1271 "WindowModule.cs"
                        unsigned long long csharp2cuda_temp_10 = (keys)[child];
#line 1271 "WindowModule.cs"
                        csharp2cuda_temp_8 = ((csharp2cuda_temp_9) > (csharp2cuda_temp_10));
                    }
                    else
                    {
#line 1271 "WindowModule.cs"
                        csharp2cuda_temp_8 = false;
                    }
                    if (csharp2cuda_temp_8)
                    {
#line 1272 "WindowModule.cs"
#line 1272 "WindowModule.cs"
                        int* csharp2cuda_temp_11 = &(child);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
                    }
#line 1273 "WindowModule.cs"
#line 1273 "WindowModule.cs"
                    unsigned long long csharp2cuda_temp_12 = (keys)[child];
                    if (((csharp2cuda_temp_12) <= (moved)))
                    {
#line 1274 "WindowModule.cs"
                        break;
                    }
#line 1275 "WindowModule.cs"
#line 1275 "WindowModule.cs"
                    unsigned long long* csharp2cuda_temp_13 = &((keys)[root]);
#line 1275 "WindowModule.cs"
                    unsigned long long csharp2cuda_temp_14 = (keys)[child];
                    (*(csharp2cuda_temp_13) = csharp2cuda_temp_14);
#line 1276 "WindowModule.cs"
#line 1276 "WindowModule.cs"
                    int* csharp2cuda_temp_15 = &(root);
                    (*(csharp2cuda_temp_15) = child);
#line 1277 "WindowModule.cs"
#line 1277 "WindowModule.cs"
                    int* csharp2cuda_temp_16 = &(child);
                    (*(csharp2cuda_temp_16) = csharp2cuda_i32_add(csharp2cuda_i32_mul(2, root), 1));
                }
            }
#line 1279 "WindowModule.cs"
#line 1279 "WindowModule.cs"
            unsigned long long* csharp2cuda_temp_17 = &((keys)[root]);
            (*(csharp2cuda_temp_17) = moved);
        }
    }
}

#line 1652 "WindowModule.cs"
__device__ long long mathblocks_window_masked_scratch_count(int index, int width)
#line 1654 "WindowModule.cs"
{
#line 1655 "WindowModule.cs"
    int source = mathblocks_window_masked_source(index);
#line 1656 "WindowModule.cs"
    int csharp2cuda_temp_0;
#line 1656 "WindowModule.cs"
    if (((source) == (25)))
    {
#line 1656 "WindowModule.cs"
        csharp2cuda_temp_0 = 0;
    }
    else
    {
#line 1656 "WindowModule.cs"
        csharp2cuda_temp_0 = mathblocks_window_series_count(source);
    }
#line 1656 "WindowModule.cs"
    long long float_series = ((long long)(csharp2cuda_temp_0));
#line 1657 "WindowModule.cs"
    int csharp2cuda_temp_1;
#line 1657 "WindowModule.cs"
    if (((source) == (25)))
    {
#line 1657 "WindowModule.cs"
        csharp2cuda_temp_1 = 2;
    }
    else
    {
#line 1657 "WindowModule.cs"
        csharp2cuda_temp_1 = 1;
    }
#line 1657 "WindowModule.cs"
    long long int_slots = ((long long)(csharp2cuda_temp_1));
#line 1658 "WindowModule.cs"
    return csharp2cuda_i64_add(mathblocks_window_scratch_count(source, width), csharp2cuda_i64_mul(csharp2cuda_i64_add(float_series, int_slots), ((long long)(width))));
}

#line 1547 "WindowModule.cs"
__device__ int mathblocks_window_masked_source(int index)
#line 1549 "WindowModule.cs"
{
#line 1550 "WindowModule.cs"
    switch (index)
    {
#line 1552 "WindowModule.cs"
        case 0:
#line 1553 "WindowModule.cs"
            return 42;
#line 1554 "WindowModule.cs"
        case 1:
#line 1555 "WindowModule.cs"
            return 41;
#line 1556 "WindowModule.cs"
        case 2:
#line 1557 "WindowModule.cs"
            return 17;
#line 1558 "WindowModule.cs"
        case 3:
#line 1559 "WindowModule.cs"
            return 50;
#line 1560 "WindowModule.cs"
        case 4:
#line 1561 "WindowModule.cs"
            return 52;
#line 1562 "WindowModule.cs"
        case 5:
#line 1563 "WindowModule.cs"
            return 19;
#line 1564 "WindowModule.cs"
        case 6:
#line 1565 "WindowModule.cs"
            return 13;
#line 1566 "WindowModule.cs"
        case 7:
#line 1567 "WindowModule.cs"
            return 31;
#line 1568 "WindowModule.cs"
        case 8:
#line 1569 "WindowModule.cs"
            return 26;
#line 1570 "WindowModule.cs"
        case 9:
#line 1571 "WindowModule.cs"
            return 43;
#line 1572 "WindowModule.cs"
        case 10:
#line 1573 "WindowModule.cs"
            return 40;
#line 1574 "WindowModule.cs"
        case 11:
#line 1575 "WindowModule.cs"
            return 27;
#line 1576 "WindowModule.cs"
        case 12:
#line 1577 "WindowModule.cs"
            return 45;
#line 1578 "WindowModule.cs"
        case 13:
#line 1579 "WindowModule.cs"
            return 11;
#line 1580 "WindowModule.cs"
        case 14:
#line 1581 "WindowModule.cs"
            return 38;
#line 1582 "WindowModule.cs"
        case 15:
#line 1583 "WindowModule.cs"
            return 32;
#line 1584 "WindowModule.cs"
        case 16:
#line 1585 "WindowModule.cs"
            return 35;
#line 1586 "WindowModule.cs"
        case 17:
#line 1587 "WindowModule.cs"
            return 39;
#line 1588 "WindowModule.cs"
        case 18:
#line 1589 "WindowModule.cs"
            return 12;
#line 1590 "WindowModule.cs"
        case 19:
#line 1591 "WindowModule.cs"
            return 46;
#line 1592 "WindowModule.cs"
        case 20:
#line 1593 "WindowModule.cs"
            return 49;
#line 1594 "WindowModule.cs"
        case 21:
#line 1595 "WindowModule.cs"
            return 33;
#line 1596 "WindowModule.cs"
        case 22:
#line 1597 "WindowModule.cs"
            return 47;
#line 1598 "WindowModule.cs"
        case 23:
#line 1599 "WindowModule.cs"
            return 48;
#line 1600 "WindowModule.cs"
        case 24:
#line 1601 "WindowModule.cs"
            return 44;
#line 1602 "WindowModule.cs"
        case 25:
#line 1603 "WindowModule.cs"
            return 0;
#line 1604 "WindowModule.cs"
        case 26:
#line 1605 "WindowModule.cs"
            return 1;
#line 1606 "WindowModule.cs"
        case 27:
#line 1607 "WindowModule.cs"
            return 16;
#line 1608 "WindowModule.cs"
        case 28:
#line 1609 "WindowModule.cs"
            return 3;
#line 1610 "WindowModule.cs"
        case 29:
#line 1611 "WindowModule.cs"
            return 8;
#line 1612 "WindowModule.cs"
        case 30:
#line 1613 "WindowModule.cs"
            return 7;
#line 1614 "WindowModule.cs"
        case 31:
#line 1615 "WindowModule.cs"
            return 5;
#line 1616 "WindowModule.cs"
        case 32:
#line 1617 "WindowModule.cs"
            return 6;
#line 1618 "WindowModule.cs"
        case 33:
#line 1619 "WindowModule.cs"
            return 9;
#line 1620 "WindowModule.cs"
        case 34:
#line 1621 "WindowModule.cs"
            return 10;
#line 1622 "WindowModule.cs"
        case 35:
#line 1623 "WindowModule.cs"
            return 18;
#line 1624 "WindowModule.cs"
        case 36:
#line 1625 "WindowModule.cs"
            return 14;
#line 1626 "WindowModule.cs"
        case 37:
#line 1627 "WindowModule.cs"
            return 20;
#line 1628 "WindowModule.cs"
        case 38:
#line 1629 "WindowModule.cs"
            return 23;
#line 1630 "WindowModule.cs"
        case 39:
#line 1631 "WindowModule.cs"
            return 24;
#line 1632 "WindowModule.cs"
        case 40:
#line 1633 "WindowModule.cs"
            return 29;
#line 1634 "WindowModule.cs"
        case 41:
#line 1635 "WindowModule.cs"
            return 28;
#line 1636 "WindowModule.cs"
        case 42:
#line 1637 "WindowModule.cs"
            return 25;
#line 1638 "WindowModule.cs"
        case 43:
#line 1639 "WindowModule.cs"
            return 36;
#line 1640 "WindowModule.cs"
        case 44:
#line 1641 "WindowModule.cs"
            return 37;
#line 1642 "WindowModule.cs"
        case 45:
#line 1643 "WindowModule.cs"
            return 51;
#line 1644 "WindowModule.cs"
        default:
#line 1645 "WindowModule.cs"
            return csharp2cuda_i32_neg(1);
    }
}

#line 1216 "WindowModule.cs"
__device__ long long mathblocks_window_order_group(int width, int lanes)
#line 1218 "WindowModule.cs"
{
#line 1219 "WindowModule.cs"
    long long by_lanes = csharp2cuda_i64_mul(64LL, ((long long)(lanes)));
#line 1220 "WindowModule.cs"
    long long by_width = csharp2cuda_i64_mul(4LL, ((long long)(width)));
#line 1221 "WindowModule.cs"
#line 1221 "WindowModule.cs"
    long long csharp2cuda_temp_0;
#line 1221 "WindowModule.cs"
    if (((by_lanes) > (by_width)))
    {
#line 1221 "WindowModule.cs"
        csharp2cuda_temp_0 = by_lanes;
    }
    else
    {
#line 1221 "WindowModule.cs"
        csharp2cuda_temp_0 = by_width;
    }
    return csharp2cuda_temp_0;
}

#line 1363 "WindowModule.cs"
__device__ void mathblocks_window_order_rows(
    int source,
    const float* x,
    int count,
    int width,
    float probability,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    unsigned char* pool,
    int lane,
    int lanes,
    int block,
    int blocks,
    bool rolling,
    MathBlockSlot* output)
#line 1381 "WindowModule.cs"
{
#line 1382 "WindowModule.cs"
    int csharp2cuda_temp_0;
#line 1382 "WindowModule.cs"
    if (((source) == (3)))
    {
#line 1382 "WindowModule.cs"
        csharp2cuda_temp_0 = 1;
    }
    else
    {
#line 1382 "WindowModule.cs"
        int csharp2cuda_temp_1;
#line 1382 "WindowModule.cs"
        if (((source) == (8)))
        {
#line 1382 "WindowModule.cs"
            csharp2cuda_temp_1 = 2;
        }
        else
        {
#line 1382 "WindowModule.cs"
            csharp2cuda_temp_1 = 0;
        }
#line 1382 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
    }
#line 1382 "WindowModule.cs"
    int kind = csharp2cuda_temp_0;
#line 1383 "WindowModule.cs"
    bool csharp2cuda_temp_2;
#line 1383 "WindowModule.cs"
    if (!(((source) == (3))))
    {
#line 1383 "WindowModule.cs"
        csharp2cuda_temp_2 = ((source) == (8));
    }
    else
    {
#line 1383 "WindowModule.cs"
        csharp2cuda_temp_2 = true;
    }
#line 1383 "WindowModule.cs"
    bool csharp2cuda_temp_3;
#line 1383 "WindowModule.cs"
    if (!(csharp2cuda_temp_2))
    {
#line 1383 "WindowModule.cs"
        bool csharp2cuda_temp_4;
#line 1383 "WindowModule.cs"
        if (!(((probability) < (0.0f))))
        {
#line 1383 "WindowModule.cs"
            csharp2cuda_temp_4 = ((probability) > (1.0f));
        }
        else
        {
#line 1383 "WindowModule.cs"
            csharp2cuda_temp_4 = true;
        }
#line 1383 "WindowModule.cs"
        csharp2cuda_temp_3 = (!(csharp2cuda_temp_4));
    }
    else
    {
#line 1383 "WindowModule.cs"
        csharp2cuda_temp_3 = true;
    }
#line 1383 "WindowModule.cs"
    bool computable = csharp2cuda_temp_3;
#line 1384 "WindowModule.cs"
    bool csharp2cuda_temp_5;
#line 1384 "WindowModule.cs"
    if (rolling)
    {
#line 1384 "WindowModule.cs"
        csharp2cuda_temp_5 = ((probability) == (1.0f));
    }
    else
    {
#line 1384 "WindowModule.cs"
        csharp2cuda_temp_5 = false;
    }
#line 1384 "WindowModule.cs"
    bool first_maximum = csharp2cuda_temp_5;
#line 1385 "WindowModule.cs"
    int csharp2cuda_temp_6;
#line 1385 "WindowModule.cs"
    if (rolling)
    {
#line 1385 "WindowModule.cs"
        csharp2cuda_temp_6 = 0;
    }
    else
    {
#line 1385 "WindowModule.cs"
        csharp2cuda_temp_6 = csharp2cuda_i32_sub(width, 1);
    }
#line 1385 "WindowModule.cs"
    int offset = csharp2cuda_temp_6;
#line 1386 "WindowModule.cs"
    if ((!(rolling)))
#line 1387 "WindowModule.cs"
    {
#line 1388 "WindowModule.cs"
        {
#line 1388 "WindowModule.cs"
            int row = csharp2cuda_i32_add(csharp2cuda_i32_mul(block, lanes), lane);
            while (true)
            {
                if (!(((row) < (csharp2cuda_i32_sub(width, 1)))))
                    break;
#line 1389 "WindowModule.cs"
                {
#line 1390 "WindowModule.cs"
                    if (sibling)
                    {
#line 1391 "WindowModule.cs"
#line 1391 "WindowModule.cs"
                        int* csharp2cuda_temp_9 = &((boolean_result)[row]);
                        (*(csharp2cuda_temp_9) = false);
                    }
                    else
                    {
#line 1393 "WindowModule.cs"
#line 1393 "WindowModule.cs"
                        float* csharp2cuda_temp_10 = &((result)[row]);
                        (*(csharp2cuda_temp_10) = fill);
                    }
                }
#line 1388 "WindowModule.cs"
                int* csharp2cuda_temp_7 = &(row);
#line 1388 "WindowModule.cs"
                int csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
                (*(csharp2cuda_temp_7) = csharp2cuda_i32_add(csharp2cuda_temp_8, csharp2cuda_i32_mul(blocks, lanes)));
            }
        }
#line 1396 "WindowModule.cs"
#line 1396 "WindowModule.cs"
        bool csharp2cuda_temp_11;
#line 1396 "WindowModule.cs"
        if (((block) == (0)))
        {
#line 1396 "WindowModule.cs"
            csharp2cuda_temp_11 = ((lane) == (0));
        }
        else
        {
#line 1396 "WindowModule.cs"
            csharp2cuda_temp_11 = false;
        }
        if (csharp2cuda_temp_11)
        {
#line 1397 "WindowModule.cs"
            mathblocks_window_clear_owned(x, 0, csharp2cuda_i32_sub(width, 1), output);
        }
    }
#line 1399 "WindowModule.cs"
    long long group_rows = mathblocks_window_order_group(width, lanes);
#line 1400 "WindowModule.cs"
    long long ends = csharp2cuda_i64_add(csharp2cuda_i64_sub(((long long)(count)), ((long long)(width))), ((long long)(1)));
#line 1401 "WindowModule.cs"
    {
#line 1401 "WindowModule.cs"
        long long first = csharp2cuda_i64_mul(((long long)(block)), group_rows);
        while (true)
        {
            if (!(((first) < (ends))))
                break;
#line 1402 "WindowModule.cs"
            {
#line 1403 "WindowModule.cs"
                long long csharp2cuda_temp_14;
#line 1403 "WindowModule.cs"
                if (((csharp2cuda_i64_sub(ends, first)) < (group_rows)))
                {
#line 1403 "WindowModule.cs"
                    csharp2cuda_temp_14 = csharp2cuda_i64_sub(ends, first);
                }
                else
                {
#line 1403 "WindowModule.cs"
                    csharp2cuda_temp_14 = group_rows;
                }
#line 1403 "WindowModule.cs"
                int rows = csharp2cuda_i32_from_bits(csharp2cuda_temp_14);
#line 1404 "WindowModule.cs"
                int size = csharp2cuda_i32_sub(csharp2cuda_i32_add(rows, width), 1);
#line 1405 "WindowModule.cs"
                float* group = csharp2cuda_pointer_add(x, csharp2cuda_i32_from_bits(first));
#line 1406 "WindowModule.cs"
                int* rank = ((int*)(pool));
#line 1407 "WindowModule.cs"
                float* sorted = ((float*)(csharp2cuda_pointer_add(pool, csharp2cuda_i32_mul(4, size))));
#line 1409 "WindowModule.cs"
                __syncthreads();
#line 1410 "WindowModule.cs"
                mathblocks_window_group_ranks(group, size, pool, rank, sorted, lane, lanes);
#line 1411 "WindowModule.cs"
                int share = csharp2cuda_i32_div(csharp2cuda_i32_sub(csharp2cuda_i32_add(rows, lanes), 1), lanes);
#line 1412 "WindowModule.cs"
                long long begin_long = csharp2cuda_i64_mul(((long long)(lane)), ((long long)(share)));
#line 1413 "WindowModule.cs"
                if (((begin_long) >= (((long long)(rows)))))
                {
#line 1414 "WindowModule.cs"
                    goto csharp2cuda_for_continue_3;
                }
#line 1415 "WindowModule.cs"
                int begin = csharp2cuda_i32_from_bits(begin_long);
#line 1416 "WindowModule.cs"
                int csharp2cuda_temp_15;
#line 1416 "WindowModule.cs"
                if (((csharp2cuda_i32_sub(rows, begin)) < (share)))
                {
#line 1416 "WindowModule.cs"
                    csharp2cuda_temp_15 = rows;
                }
                else
                {
#line 1416 "WindowModule.cs"
                    csharp2cuda_temp_15 = csharp2cuda_i32_add(begin, share);
                }
#line 1416 "WindowModule.cs"
                int stop = csharp2cuda_temp_15;
#line 1417 "WindowModule.cs"
                unsigned char* set = csharp2cuda_pointer_add(pool, csharp2cuda_i32_from_bits(csharp2cuda_i64_add(csharp2cuda_i64_mul(8LL, ((long long)(size))), csharp2cuda_i64_mul(((long long)(lane)), mathblocks_window_order_set_bytes(((long long)(size)))))));
#line 1418 "WindowModule.cs"
                unsigned long long* words = ((unsigned long long*)(set));
#line 1419 "WindowModule.cs"
                int csharp2cuda_temp_16 = csharp2cuda_i32_div(csharp2cuda_i32_add(size, 63), 64);
#line 1419 "WindowModule.cs"
                int* counts = ((int*)(csharp2cuda_pointer_add(words, csharp2cuda_temp_16)));
#line 1420 "WindowModule.cs"
                int csharp2cuda_temp_17 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountLength_5aa741d781c2c2d8(size);
#line 1420 "WindowModule.cs"
                int* cursor = csharp2cuda_pointer_add(counts, csharp2cuda_temp_17);
#line 1421 "WindowModule.cs"
                cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Clear_b4f1dffbb6be6302(words, counts, size);
#line 1422 "WindowModule.cs"
                {
#line 1422 "WindowModule.cs"
                    int position = begin;
                    while (true)
                    {
                        if (!(((position) < (csharp2cuda_i32_sub(csharp2cuda_i32_add(begin, width), 1)))))
                            break;
#line 1423 "WindowModule.cs"
#line 1423 "WindowModule.cs"
                        int csharp2cuda_temp_19 = (rank)[position];
                        cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Add_f9aee319a006c9b4(words, counts, size, csharp2cuda_temp_19);
#line 1422 "WindowModule.cs"
                        int* csharp2cuda_temp_18 = &(position);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
                    }
                }
#line 1424 "WindowModule.cs"
                {
#line 1424 "WindowModule.cs"
                    int index = begin;
                    while (true)
                    {
                        if (!(((index) < (stop))))
                            break;
#line 1425 "WindowModule.cs"
                        {
#line 1426 "WindowModule.cs"
#line 1426 "WindowModule.cs"
                            int csharp2cuda_temp_21 = (rank)[csharp2cuda_i32_sub(csharp2cuda_i32_add(index, width), 1)];
                            cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Add_f9aee319a006c9b4(words, counts, size, csharp2cuda_temp_21);
#line 1427 "WindowModule.cs"
                            long long row = csharp2cuda_i64_add(csharp2cuda_i64_add(first, ((long long)(offset))), ((long long)(index)));
#line 1428 "WindowModule.cs"
                            bool computed = false;
#line 1429 "WindowModule.cs"
                            float value = 0.0f;
#line 1431 "WindowModule.cs"
                            if (computable)
#line 1432 "WindowModule.cs"
                            {
#line 1433 "WindowModule.cs"
                                if (((index) == (begin)))
                                {
#line 1434 "WindowModule.cs"
                                    cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Start_ae1c7f13b7c0c47f(kind, words, counts, size, width, probability, cursor);
                                }
                                else
                                {
#line 1436 "WindowModule.cs"
#line 1436 "WindowModule.cs"
                                    int csharp2cuda_temp_22 = (rank)[csharp2cuda_i32_sub(csharp2cuda_i32_add(index, width), 1)];
                                    cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Track_9e85800d3700e31c(cursor, csharp2cuda_temp_22, 1);
                                }
#line 1437 "WindowModule.cs"
#line 1437 "WindowModule.cs"
                                float* csharp2cuda_temp_23 = &(value);
#line 1437 "WindowModule.cs"
                                float csharp2cuda_temp_24;
#line 1437 "WindowModule.cs"
                                if (first_maximum)
                                {
#line 1437 "WindowModule.cs"
                                    csharp2cuda_temp_24 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_FirstMaximum_eff31c8c83c05e95(words, counts, size, sorted, width);
                                }
                                else
                                {
#line 1437 "WindowModule.cs"
                                    csharp2cuda_temp_24 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Value_41f7dca46d3f1b4a(kind, words, counts, size, sorted, width, probability, cursor);
                                }
                                (*(csharp2cuda_temp_23) = csharp2cuda_temp_24);
#line 1441 "WindowModule.cs"
#line 1441 "WindowModule.cs"
                                bool* csharp2cuda_temp_25 = &(computed);
                                (*(csharp2cuda_temp_25) = isfinite(value));
                            }
#line 1443 "WindowModule.cs"
                            if (rolling)
#line 1444 "WindowModule.cs"
                            {
#line 1445 "WindowModule.cs"
#line 1445 "WindowModule.cs"
                                float* csharp2cuda_temp_26 = &((result)[row]);
                                (*(csharp2cuda_temp_26) = value);
#line 1446 "WindowModule.cs"
                                if ((!(computed)))
                                {
#line 1447 "WindowModule.cs"
                                    atomicExch(&((output)->valid), 0);
                                }
                            }
                            else
                            {
#line 1449 "WindowModule.cs"
                                if (sibling)
                                {
#line 1450 "WindowModule.cs"
#line 1450 "WindowModule.cs"
                                    int* csharp2cuda_temp_27 = &((boolean_result)[row]);
                                    (*(csharp2cuda_temp_27) = computed);
                                }
                                else
                                {
#line 1452 "WindowModule.cs"
#line 1452 "WindowModule.cs"
                                    float* csharp2cuda_temp_28 = &((result)[row]);
#line 1452 "WindowModule.cs"
                                    float csharp2cuda_temp_29;
#line 1452 "WindowModule.cs"
                                    if (computed)
                                    {
#line 1452 "WindowModule.cs"
                                        csharp2cuda_temp_29 = value;
                                    }
                                    else
                                    {
#line 1452 "WindowModule.cs"
                                        csharp2cuda_temp_29 = fill;
                                    }
                                    (*(csharp2cuda_temp_28) = csharp2cuda_temp_29);
                                }
                            }
#line 1453 "WindowModule.cs"
#line 1453 "WindowModule.cs"
                            int csharp2cuda_temp_30 = (rank)[index];
                            cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Remove_ea4f08110bb8f15d(words, counts, size, csharp2cuda_temp_30);
#line 1454 "WindowModule.cs"
                            if (computable)
                            {
#line 1455 "WindowModule.cs"
#line 1455 "WindowModule.cs"
                                int csharp2cuda_temp_31 = (rank)[index];
                                cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Track_9e85800d3700e31c(cursor, csharp2cuda_temp_31, csharp2cuda_i32_neg(1));
                            }
                        }
#line 1424 "WindowModule.cs"
                        int* csharp2cuda_temp_20 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_20));
                    }
                }
#line 1457 "WindowModule.cs"
                if ((!(rolling)))
                {
#line 1458 "WindowModule.cs"
                    mathblocks_window_clear_owned(x, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_from_bits(first), width), 1), begin), csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_from_bits(first), width), 1), stop), output);
                }
            }
            csharp2cuda_for_continue_3:
#line 1401 "WindowModule.cs"
            long long* csharp2cuda_temp_12 = &(first);
#line 1401 "WindowModule.cs"
            long long csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
            (*(csharp2cuda_temp_12) = csharp2cuda_i64_add(csharp2cuda_temp_13, csharp2cuda_i64_mul(((long long)(blocks)), group_rows)));
        }
    }
}

#line 1235 "WindowModule.cs"
__device__ long long mathblocks_window_order_scratch_count(int width, int lanes)
#line 1237 "WindowModule.cs"
{
#line 1238 "WindowModule.cs"
    long long capacity = csharp2cuda_i64_sub(csharp2cuda_i64_add(mathblocks_window_order_group(width, lanes), ((long long)(width))), ((long long)(1)));
#line 1239 "WindowModule.cs"
    long long bytes = csharp2cuda_i64_mul(((long long)(16)), capacity);
#line 1240 "WindowModule.cs"
    long long sets = csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(8)), capacity), csharp2cuda_i64_mul(((long long)(lanes)), mathblocks_window_order_set_bytes(capacity)));
#line 1241 "WindowModule.cs"
    if (((sets) > (bytes)))
    {
#line 1242 "WindowModule.cs"
#line 1242 "WindowModule.cs"
        long long* csharp2cuda_temp_0 = &(bytes);
        (*(csharp2cuda_temp_0) = sets);
    }
#line 1243 "WindowModule.cs"
    long long floats = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(bytes, csharp2cuda_i64_mul(4LL, ((long long)(lanes)))), ((long long)(1))), csharp2cuda_i64_mul(4LL, ((long long)(lanes))));
#line 1244 "WindowModule.cs"
#line 1244 "WindowModule.cs"
    long long csharp2cuda_temp_1 = csharp2cuda_i64_div(csharp2cuda_i64_add(floats, ((long long)(1))), ((long long)(2)));
    return csharp2cuda_i64_mul(csharp2cuda_temp_1, ((long long)(2)));
}

#line 1225 "WindowModule.cs"
__device__ long long mathblocks_window_order_set_bytes(long long capacity)
#line 1227 "WindowModule.cs"
{
#line 1228 "WindowModule.cs"
    long long words = csharp2cuda_i64_div(csharp2cuda_i64_add(capacity, ((long long)(63))), ((long long)(64)));
#line 1229 "WindowModule.cs"
    long long csharp2cuda_temp_0 = csharp2cuda_i64_div(csharp2cuda_i64_add(capacity, ((long long)(16383))), ((long long)(16384)));
#line 1229 "WindowModule.cs"
    long long csharp2cuda_temp_1 = csharp2cuda_i64_div(csharp2cuda_i64_add(capacity, ((long long)(511))), ((long long)(512)));
#line 1229 "WindowModule.cs"
    long long counts = csharp2cuda_i64_add(csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 1230 "WindowModule.cs"
#line 1230 "WindowModule.cs"
    long long csharp2cuda_temp_2 = csharp2cuda_i64_div(csharp2cuda_i64_add(csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(8)), words), csharp2cuda_i64_mul(((long long)(4)), csharp2cuda_i64_add(counts, ((long long)(4))))), ((long long)(7))), ((long long)(8)));
    return csharp2cuda_i64_mul(csharp2cuda_temp_2, ((long long)(8)));
}

#line 728 "WindowModule.cs"
__device__ float mathblocks_window_power_of_two(int exponent)
#line 730 "WindowModule.cs"
{
#line 731 "WindowModule.cs"
    return __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_add(exponent, 127), 23));
}

#line 1532 "WindowModule.cs"
__device__ void mathblocks_window_publish(MathBlockSlot* output, bool valid, int count, int thread)
#line 1534 "WindowModule.cs"
{
#line 1535 "WindowModule.cs"
    if (((thread) != (0)))
    {
#line 1536 "WindowModule.cs"
        return;
    }
#line 1537 "WindowModule.cs"
#line 1537 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &((output)->scalar_value);
    (*(csharp2cuda_temp_0) = 0.0f);
#line 1538 "WindowModule.cs"
#line 1538 "WindowModule.cs"
    int* csharp2cuda_temp_1 = &((output)->boolean_value);
    (*(csharp2cuda_temp_1) = 0);
#line 1539 "WindowModule.cs"
#line 1539 "WindowModule.cs"
    int* csharp2cuda_temp_2 = &((output)->rows);
#line 1539 "WindowModule.cs"
    int csharp2cuda_temp_3;
#line 1539 "WindowModule.cs"
    if (valid)
    {
#line 1539 "WindowModule.cs"
        csharp2cuda_temp_3 = count;
    }
    else
    {
#line 1539 "WindowModule.cs"
        csharp2cuda_temp_3 = 0;
    }
    (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 1540 "WindowModule.cs"
#line 1540 "WindowModule.cs"
    int* csharp2cuda_temp_4 = &((output)->count);
#line 1540 "WindowModule.cs"
    int csharp2cuda_temp_5;
#line 1540 "WindowModule.cs"
    if (valid)
    {
#line 1540 "WindowModule.cs"
        csharp2cuda_temp_5 = count;
    }
    else
    {
#line 1540 "WindowModule.cs"
        csharp2cuda_temp_5 = 0;
    }
    (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 1541 "WindowModule.cs"
#line 1541 "WindowModule.cs"
    int* csharp2cuda_temp_6 = &((output)->valid);
    (*(csharp2cuda_temp_6) = valid);
}

#line 391 "WindowModule.cs"
__device__ void mathblocks_window_ranks(
    const float* a,
    const float* b,
    int count,
    float* scratch)
#line 397 "WindowModule.cs"
{
#line 398 "WindowModule.cs"
    float* left = scratch;
#line 399 "WindowModule.cs"
    float* right = csharp2cuda_pointer_add(scratch, count);
#line 400 "WindowModule.cs"
    bool fast = ((count) <= (4095));
#line 401 "WindowModule.cs"
    {
#line 401 "WindowModule.cs"
        int index = 0;
        while (true)
        {
#line 401 "WindowModule.cs"
            bool csharp2cuda_temp_1;
#line 401 "WindowModule.cs"
            if (fast)
            {
#line 401 "WindowModule.cs"
                csharp2cuda_temp_1 = ((index) < (count));
            }
            else
            {
#line 401 "WindowModule.cs"
                csharp2cuda_temp_1 = false;
            }
            if (!(csharp2cuda_temp_1))
                break;
#line 402 "WindowModule.cs"
#line 402 "WindowModule.cs"
            float csharp2cuda_temp_2 = (a)[index];
#line 402 "WindowModule.cs"
            bool csharp2cuda_temp_3;
#line 402 "WindowModule.cs"
            if (!(isnan(csharp2cuda_temp_2)))
            {
#line 402 "WindowModule.cs"
                float csharp2cuda_temp_4 = (b)[index];
#line 402 "WindowModule.cs"
                csharp2cuda_temp_3 = isnan(csharp2cuda_temp_4);
            }
            else
            {
#line 402 "WindowModule.cs"
                csharp2cuda_temp_3 = true;
            }
            if (csharp2cuda_temp_3)
            {
#line 403 "WindowModule.cs"
#line 403 "WindowModule.cs"
                bool* csharp2cuda_temp_5 = &(fast);
                (*(csharp2cuda_temp_5) = false);
            }
#line 401 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 404 "WindowModule.cs"
    if ((!(fast)))
#line 405 "WindowModule.cs"
    {
#line 406 "WindowModule.cs"
        mathblocks_statistics_rank(a, count, left);
#line 407 "WindowModule.cs"
        mathblocks_statistics_rank(b, count, right);
#line 408 "WindowModule.cs"
        return;
    }
#line 410 "WindowModule.cs"
    {
#line 410 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 411 "WindowModule.cs"
#line 411 "WindowModule.cs"
            float* csharp2cuda_temp_7 = &((right)[index]);
#line 411 "WindowModule.cs"
            float csharp2cuda_temp_8 = (a)[index];
            (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 410 "WindowModule.cs"
            int* csharp2cuda_temp_6 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 412 "WindowModule.cs"
    mathblocks_window_heap_sort(right, count);
#line 418 "WindowModule.cs"
    {
#line 418 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 419 "WindowModule.cs"
            {
#line 420 "WindowModule.cs"
                float csharp2cuda_temp_10 = (a)[index];
#line 420 "WindowModule.cs"
                float csharp2cuda_temp_11 = mathblocks_window_sorted_rank(right, count, csharp2cuda_temp_10);
#line 420 "WindowModule.cs"
                int twice = csharp2cuda_f64_to_i32(__fmul_rn(csharp2cuda_temp_11, 2.0f));
#line 421 "WindowModule.cs"
#line 421 "WindowModule.cs"
                float* csharp2cuda_temp_12 = &((left)[index]);
                (*(csharp2cuda_temp_12) = __int_as_float(csharp2cuda_i32_shl(twice, 16)));
            }
#line 418 "WindowModule.cs"
            int* csharp2cuda_temp_9 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
        }
    }
#line 423 "WindowModule.cs"
    {
#line 423 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 424 "WindowModule.cs"
#line 424 "WindowModule.cs"
            float* csharp2cuda_temp_14 = &((right)[index]);
#line 424 "WindowModule.cs"
            float csharp2cuda_temp_15 = (b)[index];
            (*(csharp2cuda_temp_14) = csharp2cuda_temp_15);
#line 423 "WindowModule.cs"
            int* csharp2cuda_temp_13 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
        }
    }
#line 425 "WindowModule.cs"
    mathblocks_window_heap_sort(right, count);
#line 426 "WindowModule.cs"
    {
#line 426 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 427 "WindowModule.cs"
            {
#line 428 "WindowModule.cs"
                float csharp2cuda_temp_17 = (b)[index];
#line 428 "WindowModule.cs"
                float csharp2cuda_temp_18 = mathblocks_window_sorted_rank(right, count, csharp2cuda_temp_17);
#line 428 "WindowModule.cs"
                int twice = csharp2cuda_f64_to_i32(__fmul_rn(csharp2cuda_temp_18, 2.0f));
#line 429 "WindowModule.cs"
#line 429 "WindowModule.cs"
                float* csharp2cuda_temp_19 = &((left)[index]);
#line 429 "WindowModule.cs"
                float csharp2cuda_temp_20 = (left)[index];
                (*(csharp2cuda_temp_19) = __int_as_float(csharp2cuda_i32_or(__float_as_int(csharp2cuda_temp_20), twice)));
            }
#line 426 "WindowModule.cs"
            int* csharp2cuda_temp_16 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
        }
    }
#line 431 "WindowModule.cs"
    {
#line 431 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 432 "WindowModule.cs"
            {
#line 433 "WindowModule.cs"
                float csharp2cuda_temp_22 = (left)[index];
#line 433 "WindowModule.cs"
                int packed = __float_as_int(csharp2cuda_temp_22);
#line 434 "WindowModule.cs"
#line 434 "WindowModule.cs"
                float* csharp2cuda_temp_23 = &((right)[index]);
                (*(csharp2cuda_temp_23) = __fmul_rn(((float)(csharp2cuda_i32_and(packed, 65535))), 0.5f));
#line 435 "WindowModule.cs"
#line 435 "WindowModule.cs"
                float* csharp2cuda_temp_24 = &((left)[index]);
                (*(csharp2cuda_temp_24) = __fmul_rn(((float)(csharp2cuda_i32_and(csharp2cuda_i32_shr(packed, 16), 65535))), 0.5f));
            }
#line 431 "WindowModule.cs"
            int* csharp2cuda_temp_21 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
        }
    }
}

#line 1464 "WindowModule.cs"
__device__ void mathblocks_window_rolling_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 1470 "WindowModule.cs"
{
#line 1471 "WindowModule.cs"
    int thread = threadIdx.x;
#line 1472 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 1472 "WindowModule.cs"
    if (((input_count) > (0)))
    {
#line 1472 "WindowModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 1472 "WindowModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 1472 "WindowModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 1473 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 1473 "WindowModule.cs"
    if (((input_count) > (1)))
    {
#line 1473 "WindowModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 1473 "WindowModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 1473 "WindowModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 1474 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 1474 "WindowModule.cs"
    if (((input_count) > (2)))
    {
#line 1474 "WindowModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 1474 "WindowModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 1474 "WindowModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 1475 "WindowModule.cs"
    if (((thread) == (0)))
#line 1476 "WindowModule.cs"
    {
#line 1477 "WindowModule.cs"
#line 1477 "WindowModule.cs"
        float* csharp2cuda_temp_3 = &((output)->scalar_value);
        (*(csharp2cuda_temp_3) = 0.0f);
#line 1478 "WindowModule.cs"
#line 1478 "WindowModule.cs"
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
        (*(csharp2cuda_temp_4) = 0);
#line 1479 "WindowModule.cs"
#line 1479 "WindowModule.cs"
        int* csharp2cuda_temp_5 = &((output)->rows);
        (*(csharp2cuda_temp_5) = 0);
#line 1480 "WindowModule.cs"
#line 1480 "WindowModule.cs"
        int* csharp2cuda_temp_6 = &((output)->count);
        (*(csharp2cuda_temp_6) = 0);
#line 1481 "WindowModule.cs"
#line 1481 "WindowModule.cs"
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 1481 "WindowModule.cs"
        bool csharp2cuda_temp_8;
#line 1481 "WindowModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 1481 "WindowModule.cs"
            csharp2cuda_temp_8 = (first)->valid;
        }
        else
        {
#line 1481 "WindowModule.cs"
            csharp2cuda_temp_8 = true;
        }
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 1482 "WindowModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 1483 "WindowModule.cs"
#line 1483 "WindowModule.cs"
            int* csharp2cuda_temp_9 = &((output)->valid);
#line 1483 "WindowModule.cs"
            bool csharp2cuda_temp_10 = (output)->valid;
#line 1483 "WindowModule.cs"
            bool csharp2cuda_temp_11;
#line 1483 "WindowModule.cs"
            if (csharp2cuda_temp_10)
            {
#line 1483 "WindowModule.cs"
                csharp2cuda_temp_11 = (second)->valid;
            }
            else
            {
#line 1483 "WindowModule.cs"
                csharp2cuda_temp_11 = false;
            }
            (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
        }
#line 1484 "WindowModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 1485 "WindowModule.cs"
#line 1485 "WindowModule.cs"
            int* csharp2cuda_temp_12 = &((output)->valid);
#line 1485 "WindowModule.cs"
            bool csharp2cuda_temp_13 = (output)->valid;
#line 1485 "WindowModule.cs"
            bool csharp2cuda_temp_14;
#line 1485 "WindowModule.cs"
            if (csharp2cuda_temp_13)
            {
#line 1485 "WindowModule.cs"
                csharp2cuda_temp_14 = (third)->valid;
            }
            else
            {
#line 1485 "WindowModule.cs"
                csharp2cuda_temp_14 = false;
            }
            (*(csharp2cuda_temp_12) = csharp2cuda_temp_14);
        }
    }
#line 1487 "WindowModule.cs"
    __syncthreads();
#line 1488 "WindowModule.cs"
#line 1488 "WindowModule.cs"
    bool csharp2cuda_temp_15 = (output)->valid;
    if ((!(csharp2cuda_temp_15)))
    {
#line 1489 "WindowModule.cs"
        return;
    }
#line 1490 "WindowModule.cs"
    int width = 0;
#line 1491 "WindowModule.cs"
    float csharp2cuda_temp_16;
#line 1491 "WindowModule.cs"
    if (((opcode) == (5)))
    {
#line 1491 "WindowModule.cs"
        csharp2cuda_temp_16 = 0.5f;
    }
    else
    {
#line 1491 "WindowModule.cs"
        csharp2cuda_temp_16 = (third)->scalar_value;
    }
#line 1491 "WindowModule.cs"
    float probability = csharp2cuda_temp_16;
#line 1492 "WindowModule.cs"
#line 1492 "WindowModule.cs"
    float csharp2cuda_temp_17 = (second)->scalar_value;
#line 1492 "WindowModule.cs"
    int* csharp2cuda_temp_18 = &(width);
#line 1492 "WindowModule.cs"
    bool csharp2cuda_temp_19 = mathblocks_sequence_positive_integer(csharp2cuda_temp_17, csharp2cuda_temp_18);
#line 1492 "WindowModule.cs"
    bool csharp2cuda_temp_20;
#line 1492 "WindowModule.cs"
    if (!((!(csharp2cuda_temp_19))))
    {
#line 1492 "WindowModule.cs"
        int csharp2cuda_temp_21 = (first)->count;
#line 1492 "WindowModule.cs"
        csharp2cuda_temp_20 = ((width) > (csharp2cuda_temp_21));
    }
    else
    {
#line 1492 "WindowModule.cs"
        csharp2cuda_temp_20 = true;
    }
#line 1492 "WindowModule.cs"
    bool csharp2cuda_temp_22;
#line 1492 "WindowModule.cs"
    if (!(csharp2cuda_temp_20))
    {
#line 1493 "WindowModule.cs"
        bool csharp2cuda_temp_23;
#line 1493 "WindowModule.cs"
        if (((probability) >= (0.0f)))
        {
#line 1493 "WindowModule.cs"
            csharp2cuda_temp_23 = ((probability) <= (1.0f));
        }
        else
        {
#line 1493 "WindowModule.cs"
            csharp2cuda_temp_23 = false;
        }
#line 1492 "WindowModule.cs"
        csharp2cuda_temp_22 = (!(csharp2cuda_temp_23));
    }
    else
    {
#line 1492 "WindowModule.cs"
        csharp2cuda_temp_22 = true;
    }
#line 1492 "WindowModule.cs"
    bool csharp2cuda_temp_24;
#line 1492 "WindowModule.cs"
    if (!(csharp2cuda_temp_22))
    {
#line 1493 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_25 = (output)->scratch_pointer;
#line 1492 "WindowModule.cs"
        csharp2cuda_temp_24 = ((csharp2cuda_temp_25) == (((unsigned long long)(0))));
    }
    else
    {
#line 1492 "WindowModule.cs"
        csharp2cuda_temp_24 = true;
    }
    if (csharp2cuda_temp_24)
#line 1494 "WindowModule.cs"
    {
#line 1495 "WindowModule.cs"
        if (((thread) == (0)))
        {
#line 1496 "WindowModule.cs"
#line 1496 "WindowModule.cs"
            int* csharp2cuda_temp_26 = &((output)->valid);
            (*(csharp2cuda_temp_26) = 0);
        }
#line 1497 "WindowModule.cs"
        return;
    }
#line 1499 "WindowModule.cs"
    int csharp2cuda_temp_27 = (first)->count;
#line 1499 "WindowModule.cs"
    int rows = csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_27, width), 1);
#line 1500 "WindowModule.cs"
    bool fits = mathblocks_result_fits(output, ((long long)(rows)));
#line 1501 "WindowModule.cs"
    if (((thread) == (0)))
#line 1502 "WindowModule.cs"
    {
#line 1503 "WindowModule.cs"
#line 1503 "WindowModule.cs"
        int* csharp2cuda_temp_28 = &((output)->rows);
        (*(csharp2cuda_temp_28) = rows);
#line 1504 "WindowModule.cs"
#line 1504 "WindowModule.cs"
        int* csharp2cuda_temp_29 = &((output)->count);
        (*(csharp2cuda_temp_29) = rows);
#line 1505 "WindowModule.cs"
        if ((!(fits)))
        {
#line 1506 "WindowModule.cs"
#line 1506 "WindowModule.cs"
            int* csharp2cuda_temp_30 = &((output)->valid);
            (*(csharp2cuda_temp_30) = 0);
        }
    }
#line 1508 "WindowModule.cs"
    if ((!(fits)))
    {
#line 1509 "WindowModule.cs"
        return;
    }
#line 1510 "WindowModule.cs"
    __syncthreads();
#line 1511 "WindowModule.cs"
    int csharp2cuda_temp_31;
#line 1511 "WindowModule.cs"
    if (((blockDim.x) < (128)))
    {
#line 1511 "WindowModule.cs"
        csharp2cuda_temp_31 = blockDim.x;
    }
    else
    {
#line 1511 "WindowModule.cs"
        csharp2cuda_temp_31 = 128;
    }
#line 1511 "WindowModule.cs"
    int lanes = csharp2cuda_temp_31;
#line 1512 "WindowModule.cs"
#line 1514 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_32 = (first)->data_pointer;
#line 1515 "WindowModule.cs"
    int csharp2cuda_temp_33 = (first)->count;
#line 1520 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_34 = (output)->data_pointer;
#line 1522 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_35 = (output)->scratch_pointer;
    mathblocks_window_order_rows(48, ((float*)(csharp2cuda_temp_32)), csharp2cuda_temp_33, width, probability, 0.0f, false, ((float*)(csharp2cuda_temp_34)), ((int*)(nullptr)), ((unsigned char*)(csharp2cuda_temp_35)), thread, lanes, 0, 1, true, output);
}

#line 1695 "WindowModule.cs"
__device__ void mathblocks_window_run(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int thread,
    int threads,
    int scratch_capacity,
    int phase)
#line 1705 "WindowModule.cs"
{
#line 1706 "WindowModule.cs"
    bool masked = ((opcode) >= (118));
#line 1707 "WindowModule.cs"
    int masked_index = csharp2cuda_i32_div(csharp2cuda_i32_sub(opcode, 118), 2);
#line 1708 "WindowModule.cs"
    int csharp2cuda_temp_0 = csharp2cuda_i32_rem(opcode, 2);
#line 1708 "WindowModule.cs"
    bool sibling = ((csharp2cuda_temp_0) != (0));
#line 1709 "WindowModule.cs"
    int csharp2cuda_temp_1;
#line 1709 "WindowModule.cs"
    if (masked)
    {
#line 1709 "WindowModule.cs"
        csharp2cuda_temp_1 = mathblocks_window_masked_source(masked_index);
    }
    else
    {
#line 1709 "WindowModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_div(opcode, 2);
    }
#line 1709 "WindowModule.cs"
    int source = csharp2cuda_temp_1;
#line 1710 "WindowModule.cs"
    int csharp2cuda_temp_2;
#line 1710 "WindowModule.cs"
    if (((source) >= (0)))
    {
#line 1710 "WindowModule.cs"
        csharp2cuda_temp_2 = mathblocks_window_source_arity(source);
    }
    else
    {
#line 1710 "WindowModule.cs"
        csharp2cuda_temp_2 = 0;
    }
#line 1710 "WindowModule.cs"
    int arity = csharp2cuda_temp_2;
#line 1711 "WindowModule.cs"
    int csharp2cuda_temp_3;
#line 1711 "WindowModule.cs"
    if (((source) >= (0)))
    {
#line 1711 "WindowModule.cs"
        csharp2cuda_temp_3 = mathblocks_window_series_count(source);
    }
    else
    {
#line 1711 "WindowModule.cs"
        csharp2cuda_temp_3 = 0;
    }
#line 1711 "WindowModule.cs"
    int series = csharp2cuda_temp_3;
#line 1712 "WindowModule.cs"
    bool csharp2cuda_temp_4;
#line 1712 "WindowModule.cs"
    if (masked)
    {
#line 1713 "WindowModule.cs"
        bool csharp2cuda_temp_5;
#line 1713 "WindowModule.cs"
        if (((source) >= (0)))
        {
#line 1713 "WindowModule.cs"
            int csharp2cuda_temp_6;
#line 1713 "WindowModule.cs"
            if (sibling)
            {
#line 1713 "WindowModule.cs"
                csharp2cuda_temp_6 = 3;
            }
            else
            {
#line 1713 "WindowModule.cs"
                csharp2cuda_temp_6 = 4;
            }
#line 1713 "WindowModule.cs"
            csharp2cuda_temp_5 = ((input_count) == (csharp2cuda_i32_add(arity, csharp2cuda_temp_6)));
        }
        else
        {
#line 1713 "WindowModule.cs"
            csharp2cuda_temp_5 = false;
        }
#line 1712 "WindowModule.cs"
        csharp2cuda_temp_4 = csharp2cuda_temp_5;
    }
    else
    {
#line 1714 "WindowModule.cs"
        bool csharp2cuda_temp_7;
#line 1714 "WindowModule.cs"
        if (((opcode) >= (0)))
        {
#line 1714 "WindowModule.cs"
            csharp2cuda_temp_7 = ((source) < (59));
        }
        else
        {
#line 1714 "WindowModule.cs"
            csharp2cuda_temp_7 = false;
        }
#line 1714 "WindowModule.cs"
        bool csharp2cuda_temp_8;
#line 1714 "WindowModule.cs"
        if (csharp2cuda_temp_7)
        {
#line 1714 "WindowModule.cs"
            int csharp2cuda_temp_9;
#line 1714 "WindowModule.cs"
            if (sibling)
            {
#line 1714 "WindowModule.cs"
                csharp2cuda_temp_9 = 1;
            }
            else
            {
#line 1714 "WindowModule.cs"
                csharp2cuda_temp_9 = 2;
            }
#line 1714 "WindowModule.cs"
            csharp2cuda_temp_8 = ((input_count) == (csharp2cuda_i32_add(arity, csharp2cuda_temp_9)));
        }
        else
        {
#line 1714 "WindowModule.cs"
            csharp2cuda_temp_8 = false;
        }
#line 1712 "WindowModule.cs"
        csharp2cuda_temp_4 = csharp2cuda_temp_8;
    }
#line 1712 "WindowModule.cs"
    bool valid = csharp2cuda_temp_4;
#line 1715 "WindowModule.cs"
    {
#line 1715 "WindowModule.cs"
        int index = 0;
        while (true)
        {
#line 1715 "WindowModule.cs"
            bool csharp2cuda_temp_11;
#line 1715 "WindowModule.cs"
            if (valid)
            {
#line 1715 "WindowModule.cs"
                csharp2cuda_temp_11 = ((index) < (input_count));
            }
            else
            {
#line 1715 "WindowModule.cs"
                csharp2cuda_temp_11 = false;
            }
            if (!(csharp2cuda_temp_11))
                break;
#line 1716 "WindowModule.cs"
#line 1716 "WindowModule.cs"
            MathBlockSlot* csharp2cuda_temp_12 = (inputs)[index];
#line 1716 "WindowModule.cs"
            bool csharp2cuda_temp_13;
#line 1716 "WindowModule.cs"
            if (!(((((void*)(csharp2cuda_temp_12))) == (((void*)(nullptr))))))
            {
#line 1716 "WindowModule.cs"
                MathBlockSlot* csharp2cuda_temp_14 = (inputs)[index];
#line 1716 "WindowModule.cs"
                bool csharp2cuda_temp_15 = (csharp2cuda_temp_14)->valid;
#line 1716 "WindowModule.cs"
                csharp2cuda_temp_13 = (!(csharp2cuda_temp_15));
            }
            else
            {
#line 1716 "WindowModule.cs"
                csharp2cuda_temp_13 = true;
            }
            if (csharp2cuda_temp_13)
            {
#line 1717 "WindowModule.cs"
#line 1717 "WindowModule.cs"
                bool* csharp2cuda_temp_16 = &(valid);
                (*(csharp2cuda_temp_16) = false);
            }
#line 1715 "WindowModule.cs"
            int* csharp2cuda_temp_10 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_10));
        }
    }
#line 1721 "WindowModule.cs"
#line 1721 "WindowModule.cs"
    bool csharp2cuda_temp_17;
#line 1721 "WindowModule.cs"
    if (valid)
    {
#line 1721 "WindowModule.cs"
        csharp2cuda_temp_17 = ((arity) > (series));
    }
    else
    {
#line 1721 "WindowModule.cs"
        csharp2cuda_temp_17 = false;
    }
#line 1721 "WindowModule.cs"
    bool csharp2cuda_temp_18;
#line 1721 "WindowModule.cs"
    if (csharp2cuda_temp_17)
    {
#line 1721 "WindowModule.cs"
        int csharp2cuda_temp_19;
#line 1721 "WindowModule.cs"
        if (masked)
        {
#line 1721 "WindowModule.cs"
            csharp2cuda_temp_19 = csharp2cuda_i32_add(series, 1);
        }
        else
        {
#line 1721 "WindowModule.cs"
            csharp2cuda_temp_19 = series;
        }
#line 1721 "WindowModule.cs"
        MathBlockSlot* csharp2cuda_temp_20 = (inputs)[csharp2cuda_temp_19];
#line 1721 "WindowModule.cs"
        float csharp2cuda_temp_21 = (csharp2cuda_temp_20)->scalar_value;
#line 1721 "WindowModule.cs"
        csharp2cuda_temp_18 = (!(isfinite(csharp2cuda_temp_21)));
    }
    else
    {
#line 1721 "WindowModule.cs"
        csharp2cuda_temp_18 = false;
    }
    if (csharp2cuda_temp_18)
    {
#line 1722 "WindowModule.cs"
#line 1722 "WindowModule.cs"
        bool* csharp2cuda_temp_22 = &(valid);
        (*(csharp2cuda_temp_22) = false);
    }
#line 1723 "WindowModule.cs"
#line 1723 "WindowModule.cs"
    bool csharp2cuda_temp_23;
#line 1723 "WindowModule.cs"
    if (valid)
    {
#line 1723 "WindowModule.cs"
        csharp2cuda_temp_23 = (!(sibling));
    }
    else
    {
#line 1723 "WindowModule.cs"
        csharp2cuda_temp_23 = false;
    }
#line 1723 "WindowModule.cs"
    bool csharp2cuda_temp_24;
#line 1723 "WindowModule.cs"
    if (csharp2cuda_temp_23)
    {
#line 1723 "WindowModule.cs"
        MathBlockSlot* csharp2cuda_temp_25 = (inputs)[csharp2cuda_i32_sub(input_count, 1)];
#line 1723 "WindowModule.cs"
        float csharp2cuda_temp_26 = (csharp2cuda_temp_25)->scalar_value;
#line 1723 "WindowModule.cs"
        csharp2cuda_temp_24 = (!(isfinite(csharp2cuda_temp_26)));
    }
    else
    {
#line 1723 "WindowModule.cs"
        csharp2cuda_temp_24 = false;
    }
    if (csharp2cuda_temp_24)
    {
#line 1724 "WindowModule.cs"
#line 1724 "WindowModule.cs"
        bool* csharp2cuda_temp_27 = &(valid);
        (*(csharp2cuda_temp_27) = false);
    }
#line 1725 "WindowModule.cs"
    if ((!(valid)))
#line 1726 "WindowModule.cs"
    {
#line 1727 "WindowModule.cs"
        if (((phase) != (2)))
        {
#line 1728 "WindowModule.cs"
            mathblocks_window_publish(output, false, 0, thread);
        }
#line 1729 "WindowModule.cs"
        return;
    }
#line 1732 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_28;
#line 1732 "WindowModule.cs"
    if (((input_count) > (0)))
    {
#line 1732 "WindowModule.cs"
        csharp2cuda_temp_28 = (inputs)[0];
    }
    else
    {
#line 1732 "WindowModule.cs"
        csharp2cuda_temp_28 = ((MathBlockSlot*)(nullptr));
    }
#line 1732 "WindowModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_28;
#line 1733 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_29;
#line 1733 "WindowModule.cs"
    if (((series) > (1)))
    {
#line 1733 "WindowModule.cs"
        csharp2cuda_temp_29 = (inputs)[1];
    }
    else
    {
#line 1733 "WindowModule.cs"
        csharp2cuda_temp_29 = ((MathBlockSlot*)(nullptr));
    }
#line 1733 "WindowModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_29;
#line 1734 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_30;
#line 1734 "WindowModule.cs"
    if (masked)
    {
#line 1734 "WindowModule.cs"
        csharp2cuda_temp_30 = (inputs)[series];
    }
    else
    {
#line 1734 "WindowModule.cs"
        csharp2cuda_temp_30 = ((MathBlockSlot*)(nullptr));
    }
#line 1734 "WindowModule.cs"
    const MathBlockSlot* presence = csharp2cuda_temp_30;
#line 1735 "WindowModule.cs"
    int csharp2cuda_temp_31;
#line 1735 "WindowModule.cs"
    if (masked)
    {
#line 1735 "WindowModule.cs"
        csharp2cuda_temp_31 = csharp2cuda_i32_add(series, 1);
    }
    else
    {
#line 1735 "WindowModule.cs"
        csharp2cuda_temp_31 = series;
    }
#line 1735 "WindowModule.cs"
    int parameter_base = csharp2cuda_temp_31;
#line 1736 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_32;
#line 1736 "WindowModule.cs"
    if (((arity) > (series)))
    {
#line 1736 "WindowModule.cs"
        csharp2cuda_temp_32 = (inputs)[parameter_base];
    }
    else
    {
#line 1736 "WindowModule.cs"
        csharp2cuda_temp_32 = ((MathBlockSlot*)(nullptr));
    }
#line 1736 "WindowModule.cs"
    const MathBlockSlot* first_parameter = csharp2cuda_temp_32;
#line 1737 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_33;
#line 1737 "WindowModule.cs"
    if (((arity) > (csharp2cuda_i32_add(series, 1))))
    {
#line 1737 "WindowModule.cs"
        csharp2cuda_temp_33 = (inputs)[csharp2cuda_i32_add(parameter_base, 1)];
    }
    else
    {
#line 1737 "WindowModule.cs"
        csharp2cuda_temp_33 = ((MathBlockSlot*)(nullptr));
    }
#line 1737 "WindowModule.cs"
    const MathBlockSlot* second_parameter = csharp2cuda_temp_33;
#line 1738 "WindowModule.cs"
    int csharp2cuda_temp_34;
#line 1738 "WindowModule.cs"
    if (masked)
    {
#line 1738 "WindowModule.cs"
        csharp2cuda_temp_34 = csharp2cuda_i32_add(arity, 1);
    }
    else
    {
#line 1738 "WindowModule.cs"
        csharp2cuda_temp_34 = arity;
    }
#line 1738 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_35 = (inputs)[csharp2cuda_temp_34];
#line 1738 "WindowModule.cs"
    const MathBlockSlot* width_input = csharp2cuda_temp_35;
#line 1739 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_36;
#line 1739 "WindowModule.cs"
    if (masked)
    {
#line 1739 "WindowModule.cs"
        csharp2cuda_temp_36 = (inputs)[csharp2cuda_i32_add(arity, 2)];
    }
    else
    {
#line 1739 "WindowModule.cs"
        csharp2cuda_temp_36 = ((MathBlockSlot*)(nullptr));
    }
#line 1739 "WindowModule.cs"
    const MathBlockSlot* missing_input = csharp2cuda_temp_36;
#line 1740 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_37;
#line 1740 "WindowModule.cs"
    if (sibling)
    {
#line 1740 "WindowModule.cs"
        csharp2cuda_temp_37 = ((MathBlockSlot*)(nullptr));
    }
    else
    {
#line 1740 "WindowModule.cs"
        int csharp2cuda_temp_38;
#line 1740 "WindowModule.cs"
        if (masked)
        {
#line 1740 "WindowModule.cs"
            csharp2cuda_temp_38 = csharp2cuda_i32_add(arity, 3);
        }
        else
        {
#line 1740 "WindowModule.cs"
            csharp2cuda_temp_38 = csharp2cuda_i32_add(arity, 1);
        }
#line 1740 "WindowModule.cs"
        csharp2cuda_temp_37 = (inputs)[csharp2cuda_temp_38];
    }
#line 1740 "WindowModule.cs"
    const MathBlockSlot* fill_input = csharp2cuda_temp_37;
#line 1741 "WindowModule.cs"
    int count = (first)->count;
#line 1742 "WindowModule.cs"
    int width = 0;
#line 1743 "WindowModule.cs"
#line 1743 "WindowModule.cs"
    bool csharp2cuda_temp_39;
#line 1743 "WindowModule.cs"
    if (((((void*)(second))) != (((void*)(nullptr)))))
    {
#line 1743 "WindowModule.cs"
        int csharp2cuda_temp_40 = (second)->count;
#line 1743 "WindowModule.cs"
        csharp2cuda_temp_39 = ((csharp2cuda_temp_40) != (count));
    }
    else
    {
#line 1743 "WindowModule.cs"
        csharp2cuda_temp_39 = false;
    }
#line 1743 "WindowModule.cs"
    bool csharp2cuda_temp_41;
#line 1743 "WindowModule.cs"
    if (!(csharp2cuda_temp_39))
    {
#line 1743 "WindowModule.cs"
        bool csharp2cuda_temp_42;
#line 1743 "WindowModule.cs"
        if (((((void*)(presence))) != (((void*)(nullptr)))))
        {
#line 1743 "WindowModule.cs"
            int csharp2cuda_temp_43 = (presence)->count;
#line 1743 "WindowModule.cs"
            csharp2cuda_temp_42 = ((csharp2cuda_temp_43) != (count));
        }
        else
        {
#line 1743 "WindowModule.cs"
            csharp2cuda_temp_42 = false;
        }
#line 1743 "WindowModule.cs"
        csharp2cuda_temp_41 = csharp2cuda_temp_42;
    }
    else
    {
#line 1743 "WindowModule.cs"
        csharp2cuda_temp_41 = true;
    }
    if (csharp2cuda_temp_41)
    {
#line 1744 "WindowModule.cs"
#line 1744 "WindowModule.cs"
        bool* csharp2cuda_temp_44 = &(valid);
        (*(csharp2cuda_temp_44) = false);
    }
#line 1745 "WindowModule.cs"
#line 1745 "WindowModule.cs"
    float csharp2cuda_temp_45 = (width_input)->scalar_value;
#line 1745 "WindowModule.cs"
    int* csharp2cuda_temp_46 = &(width);
#line 1745 "WindowModule.cs"
    bool csharp2cuda_temp_47 = mathblocks_sequence_positive_integer(csharp2cuda_temp_45, csharp2cuda_temp_46);
#line 1745 "WindowModule.cs"
    bool csharp2cuda_temp_48;
#line 1745 "WindowModule.cs"
    if (!((!(csharp2cuda_temp_47))))
    {
#line 1745 "WindowModule.cs"
        csharp2cuda_temp_48 = ((width) > (count));
    }
    else
    {
#line 1745 "WindowModule.cs"
        csharp2cuda_temp_48 = true;
    }
    if (csharp2cuda_temp_48)
    {
#line 1746 "WindowModule.cs"
#line 1746 "WindowModule.cs"
        bool* csharp2cuda_temp_49 = &(valid);
        (*(csharp2cuda_temp_49) = false);
    }
#line 1747 "WindowModule.cs"
    float csharp2cuda_temp_50;
#line 1747 "WindowModule.cs"
    if (masked)
    {
#line 1747 "WindowModule.cs"
        csharp2cuda_temp_50 = (missing_input)->scalar_value;
    }
    else
    {
#line 1747 "WindowModule.cs"
        csharp2cuda_temp_50 = 0.0f;
    }
#line 1747 "WindowModule.cs"
    float missing_value = csharp2cuda_temp_50;
#line 1748 "WindowModule.cs"
#line 1748 "WindowModule.cs"
    bool csharp2cuda_temp_51;
#line 1748 "WindowModule.cs"
    if (masked)
    {
#line 1748 "WindowModule.cs"
        bool csharp2cuda_temp_52;
#line 1748 "WindowModule.cs"
        if (!((!(((missing_value) >= (0.0f))))))
        {
#line 1748 "WindowModule.cs"
            csharp2cuda_temp_52 = (!(((missing_value) < (((float)(width))))));
        }
        else
        {
#line 1748 "WindowModule.cs"
            csharp2cuda_temp_52 = true;
        }
#line 1748 "WindowModule.cs"
        bool csharp2cuda_temp_53;
#line 1748 "WindowModule.cs"
        if (!(csharp2cuda_temp_52))
        {
#line 1748 "WindowModule.cs"
            csharp2cuda_temp_53 = ((missing_value) != (truncf(missing_value)));
        }
        else
        {
#line 1748 "WindowModule.cs"
            csharp2cuda_temp_53 = true;
        }
#line 1748 "WindowModule.cs"
        csharp2cuda_temp_51 = csharp2cuda_temp_53;
    }
    else
    {
#line 1748 "WindowModule.cs"
        csharp2cuda_temp_51 = false;
    }
    if (csharp2cuda_temp_51)
    {
#line 1749 "WindowModule.cs"
#line 1749 "WindowModule.cs"
        bool* csharp2cuda_temp_54 = &(valid);
        (*(csharp2cuda_temp_54) = false);
    }
#line 1750 "WindowModule.cs"
#line 1750 "WindowModule.cs"
    bool csharp2cuda_temp_55 = mathblocks_result_fits(output, ((long long)(count)));
    if ((!(csharp2cuda_temp_55)))
    {
#line 1751 "WindowModule.cs"
#line 1751 "WindowModule.cs"
        bool* csharp2cuda_temp_56 = &(valid);
        (*(csharp2cuda_temp_56) = false);
    }
#line 1752 "WindowModule.cs"
    bool csharp2cuda_temp_57;
#line 1752 "WindowModule.cs"
    if ((!(masked)))
    {
#line 1752 "WindowModule.cs"
        csharp2cuda_temp_57 = mathblocks_window_is_order(source);
    }
    else
    {
#line 1752 "WindowModule.cs"
        csharp2cuda_temp_57 = false;
    }
#line 1752 "WindowModule.cs"
    bool order = csharp2cuda_temp_57;
#line 1753 "WindowModule.cs"
    long long required = ((long long)(0));
#line 1754 "WindowModule.cs"
    if (valid)
    {
#line 1755 "WindowModule.cs"
#line 1755 "WindowModule.cs"
        long long* csharp2cuda_temp_58 = &(required);
#line 1755 "WindowModule.cs"
        long long csharp2cuda_temp_59;
#line 1755 "WindowModule.cs"
        if (masked)
        {
#line 1755 "WindowModule.cs"
            csharp2cuda_temp_59 = mathblocks_window_masked_scratch_count(masked_index, width);
        }
        else
        {
#line 1757 "WindowModule.cs"
            long long csharp2cuda_temp_60;
#line 1757 "WindowModule.cs"
            if (order)
            {
#line 1757 "WindowModule.cs"
                csharp2cuda_temp_60 = mathblocks_window_order_scratch_count(width, blockDim.x);
            }
            else
            {
#line 1757 "WindowModule.cs"
                csharp2cuda_temp_60 = mathblocks_window_scratch_count(source, width);
            }
#line 1755 "WindowModule.cs"
            csharp2cuda_temp_59 = csharp2cuda_temp_60;
        }
        (*(csharp2cuda_temp_58) = csharp2cuda_temp_59);
    }
#line 1760 "WindowModule.cs"
    long long csharp2cuda_temp_61;
#line 1760 "WindowModule.cs"
    if (((scratch_capacity) < (0)))
    {
#line 1760 "WindowModule.cs"
        csharp2cuda_temp_61 = required;
    }
    else
    {
#line 1760 "WindowModule.cs"
        csharp2cuda_temp_61 = ((long long)(scratch_capacity));
    }
#line 1760 "WindowModule.cs"
    long long capacity = csharp2cuda_temp_61;
#line 1761 "WindowModule.cs"
#line 1761 "WindowModule.cs"
    bool csharp2cuda_temp_62;
#line 1761 "WindowModule.cs"
    if (!(((required) > (capacity))))
    {
#line 1761 "WindowModule.cs"
        bool csharp2cuda_temp_63;
#line 1761 "WindowModule.cs"
        if (((required) > (((long long)(0)))))
        {
#line 1761 "WindowModule.cs"
            unsigned long long csharp2cuda_temp_64 = (output)->scratch_pointer;
#line 1761 "WindowModule.cs"
            csharp2cuda_temp_63 = ((csharp2cuda_temp_64) == (((unsigned long long)(0))));
        }
        else
        {
#line 1761 "WindowModule.cs"
            csharp2cuda_temp_63 = false;
        }
#line 1761 "WindowModule.cs"
        csharp2cuda_temp_62 = csharp2cuda_temp_63;
    }
    else
    {
#line 1761 "WindowModule.cs"
        csharp2cuda_temp_62 = true;
    }
    if (csharp2cuda_temp_62)
    {
#line 1762 "WindowModule.cs"
#line 1762 "WindowModule.cs"
        bool* csharp2cuda_temp_65 = &(valid);
        (*(csharp2cuda_temp_65) = false);
    }
#line 1763 "WindowModule.cs"
    if (((phase) != (2)))
    {
#line 1764 "WindowModule.cs"
        mathblocks_window_publish(output, valid, count, thread);
    }
#line 1765 "WindowModule.cs"
#line 1765 "WindowModule.cs"
    bool csharp2cuda_temp_66;
#line 1765 "WindowModule.cs"
    if (!((!(valid))))
    {
#line 1765 "WindowModule.cs"
        csharp2cuda_temp_66 = ((phase) == (1));
    }
    else
    {
#line 1765 "WindowModule.cs"
        csharp2cuda_temp_66 = true;
    }
    if (csharp2cuda_temp_66)
    {
#line 1766 "WindowModule.cs"
        return;
    }
#line 1769 "WindowModule.cs"
    if (((phase) == (0)))
    {
#line 1770 "WindowModule.cs"
        __syncthreads();
    }
#line 1772 "WindowModule.cs"
    int missing = csharp2cuda_f64_to_i32(missing_value);
#line 1773 "WindowModule.cs"
    float csharp2cuda_temp_67;
#line 1773 "WindowModule.cs"
    if (sibling)
    {
#line 1773 "WindowModule.cs"
        csharp2cuda_temp_67 = 0.0f;
    }
    else
    {
#line 1773 "WindowModule.cs"
        csharp2cuda_temp_67 = (fill_input)->scalar_value;
    }
#line 1773 "WindowModule.cs"
    float fill = csharp2cuda_temp_67;
#line 1774 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_68 = (first)->data_pointer;
#line 1774 "WindowModule.cs"
    float* a = ((float*)(csharp2cuda_temp_68));
#line 1775 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_69 = (first)->data_pointer;
#line 1775 "WindowModule.cs"
    int* flags = ((int*)(csharp2cuda_temp_69));
#line 1776 "WindowModule.cs"
    float* csharp2cuda_temp_70;
#line 1776 "WindowModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 1776 "WindowModule.cs"
        csharp2cuda_temp_70 = ((float*)(nullptr));
    }
    else
    {
#line 1776 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_71 = (second)->data_pointer;
#line 1776 "WindowModule.cs"
        csharp2cuda_temp_70 = ((float*)(csharp2cuda_temp_71));
    }
#line 1776 "WindowModule.cs"
    float* b = csharp2cuda_temp_70;
#line 1777 "WindowModule.cs"
    int* csharp2cuda_temp_72;
#line 1777 "WindowModule.cs"
    if (((((void*)(presence))) == (((void*)(nullptr)))))
    {
#line 1777 "WindowModule.cs"
        csharp2cuda_temp_72 = ((int*)(nullptr));
    }
    else
    {
#line 1777 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_73 = (presence)->data_pointer;
#line 1777 "WindowModule.cs"
        csharp2cuda_temp_72 = ((int*)(csharp2cuda_temp_73));
    }
#line 1777 "WindowModule.cs"
    int* present = csharp2cuda_temp_72;
#line 1778 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_74 = (output)->data_pointer;
#line 1778 "WindowModule.cs"
    float* result = ((float*)(csharp2cuda_temp_74));
#line 1779 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_75 = (output)->data_pointer;
#line 1779 "WindowModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_75));
#line 1780 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_76 = (output)->scratch_pointer;
#line 1780 "WindowModule.cs"
    float* scratch = csharp2cuda_pointer_add(((float*)(csharp2cuda_temp_76)), csharp2cuda_i32_mul(thread, csharp2cuda_i32_from_bits(capacity)));
#line 1781 "WindowModule.cs"
    float* csharp2cuda_temp_77;
#line 1781 "WindowModule.cs"
    if (masked)
    {
#line 1781 "WindowModule.cs"
        csharp2cuda_temp_77 = scratch;
    }
    else
    {
#line 1781 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_78 = (output)->scratch_pointer;
#line 1781 "WindowModule.cs"
        csharp2cuda_temp_77 = csharp2cuda_pointer_add(((float*)(csharp2cuda_temp_78)), thread);
    }
#line 1781 "WindowModule.cs"
    float* strided_scratch = csharp2cuda_temp_77;
#line 1782 "WindowModule.cs"
    int csharp2cuda_temp_79;
#line 1782 "WindowModule.cs"
    if (masked)
    {
#line 1782 "WindowModule.cs"
        csharp2cuda_temp_79 = 1;
    }
    else
    {
#line 1782 "WindowModule.cs"
        csharp2cuda_temp_79 = threads;
    }
#line 1782 "WindowModule.cs"
    int scratch_stride = csharp2cuda_temp_79;
#line 1783 "WindowModule.cs"
    int csharp2cuda_temp_80;
#line 1783 "WindowModule.cs"
    if (masked)
    {
#line 1783 "WindowModule.cs"
        csharp2cuda_temp_80 = csharp2cuda_i32_from_bits(mathblocks_window_scratch_count(source, width));
    }
    else
    {
#line 1783 "WindowModule.cs"
        csharp2cuda_temp_80 = 0;
    }
#line 1783 "WindowModule.cs"
    int base_count = csharp2cuda_temp_80;
#line 1784 "WindowModule.cs"
    int csharp2cuda_temp_81;
#line 1784 "WindowModule.cs"
    if (((source) == (25)))
    {
#line 1784 "WindowModule.cs"
        csharp2cuda_temp_81 = 0;
    }
    else
    {
#line 1784 "WindowModule.cs"
        csharp2cuda_temp_81 = series;
    }
#line 1784 "WindowModule.cs"
    int float_series = csharp2cuda_temp_81;
#line 1785 "WindowModule.cs"
    float* gathered_first = csharp2cuda_pointer_add(scratch, base_count);
#line 1786 "WindowModule.cs"
    float* gathered_second = csharp2cuda_pointer_add(gathered_first, width);
#line 1787 "WindowModule.cs"
    int* offsets = ((int*)(csharp2cuda_pointer_add(gathered_first, csharp2cuda_i32_mul(float_series, width))));
#line 1788 "WindowModule.cs"
    int* gathered_flags = csharp2cuda_pointer_add(offsets, width);
#line 1789 "WindowModule.cs"
    bool csharp2cuda_temp_82;
#line 1789 "WindowModule.cs"
    if (!(((source) == (49))))
    {
#line 1789 "WindowModule.cs"
        csharp2cuda_temp_82 = ((source) == (50));
    }
    else
    {
#line 1789 "WindowModule.cs"
        csharp2cuda_temp_82 = true;
    }
#line 1789 "WindowModule.cs"
    int csharp2cuda_temp_83;
#line 1789 "WindowModule.cs"
    if (csharp2cuda_temp_82)
    {
#line 1789 "WindowModule.cs"
        csharp2cuda_temp_83 = 1;
    }
    else
    {
#line 1789 "WindowModule.cs"
        csharp2cuda_temp_83 = 0;
    }
#line 1789 "WindowModule.cs"
    int maps_index = csharp2cuda_temp_83;
#line 1790 "WindowModule.cs"
#line 1790 "WindowModule.cs"
    bool csharp2cuda_temp_84;
#line 1790 "WindowModule.cs"
    if (masked)
    {
#line 1790 "WindowModule.cs"
        bool csharp2cuda_temp_85;
#line 1790 "WindowModule.cs"
        if (!(((source) == (42))))
        {
#line 1790 "WindowModule.cs"
            csharp2cuda_temp_85 = ((source) == (43));
        }
        else
        {
#line 1790 "WindowModule.cs"
            csharp2cuda_temp_85 = true;
        }
#line 1790 "WindowModule.cs"
        bool csharp2cuda_temp_86;
#line 1790 "WindowModule.cs"
        if (!(csharp2cuda_temp_85))
        {
#line 1790 "WindowModule.cs"
            csharp2cuda_temp_86 = ((source) == (49));
        }
        else
        {
#line 1790 "WindowModule.cs"
            csharp2cuda_temp_86 = true;
        }
#line 1790 "WindowModule.cs"
        bool csharp2cuda_temp_87;
#line 1790 "WindowModule.cs"
        if (!(csharp2cuda_temp_86))
        {
#line 1790 "WindowModule.cs"
            csharp2cuda_temp_87 = ((source) == (50));
        }
        else
        {
#line 1790 "WindowModule.cs"
            csharp2cuda_temp_87 = true;
        }
#line 1790 "WindowModule.cs"
        csharp2cuda_temp_84 = csharp2cuda_temp_87;
    }
    else
    {
#line 1790 "WindowModule.cs"
        csharp2cuda_temp_84 = false;
    }
    if (csharp2cuda_temp_84)
#line 1791 "WindowModule.cs"
    {
#line 1792 "WindowModule.cs"
        int chunk = csharp2cuda_i32_div(csharp2cuda_i32_sub(csharp2cuda_i32_add(count, threads), 1), threads);
#line 1793 "WindowModule.cs"
        int begin = csharp2cuda_i32_mul(thread, chunk);
#line 1794 "WindowModule.cs"
        int stop = csharp2cuda_i32_add(begin, chunk);
#line 1795 "WindowModule.cs"
        if (((stop) > (count)))
        {
#line 1796 "WindowModule.cs"
#line 1796 "WindowModule.cs"
            int* csharp2cuda_temp_88 = &(stop);
            (*(csharp2cuda_temp_88) = count);
        }
#line 1797 "WindowModule.cs"
        if (((begin) < (stop)))
        {
#line 1798 "WindowModule.cs"
#line 1803 "WindowModule.cs"
            bool csharp2cuda_temp_89;
#line 1803 "WindowModule.cs"
            if (!(((source) == (43))))
            {
#line 1803 "WindowModule.cs"
                csharp2cuda_temp_89 = ((source) == (49));
            }
            else
            {
#line 1803 "WindowModule.cs"
                csharp2cuda_temp_89 = true;
            }
#line 1804 "WindowModule.cs"
            bool csharp2cuda_temp_90;
#line 1804 "WindowModule.cs"
            if (!(((source) == (49))))
            {
#line 1804 "WindowModule.cs"
                csharp2cuda_temp_90 = ((source) == (50));
            }
            else
            {
#line 1804 "WindowModule.cs"
                csharp2cuda_temp_90 = true;
            }
#line 1811 "WindowModule.cs"
            unsigned long long csharp2cuda_temp_91 = (output)->data_pointer;
            cs2cuda_Supprocom_MathBlocks_MathBlockMaskedExtreme_Rows_cace072bef961918(a, present, width, missing, csharp2cuda_temp_89, csharp2cuda_temp_90, begin, stop, offsets, fill, sibling, result, ((int*)(csharp2cuda_temp_91)));
        }
#line 1812 "WindowModule.cs"
        if (((begin) < (stop)))
        {
#line 1813 "WindowModule.cs"
            mathblocks_window_clear_owned(a, begin, stop, output);
        }
#line 1814 "WindowModule.cs"
        return;
    }
#line 1816 "WindowModule.cs"
    if (order)
#line 1817 "WindowModule.cs"
    {
#line 1818 "WindowModule.cs"
        int lanes = blockDim.x;
#line 1819 "WindowModule.cs"
        int block = csharp2cuda_i32_div(thread, lanes);
#line 1820 "WindowModule.cs"
#line 1825 "WindowModule.cs"
        float csharp2cuda_temp_92;
#line 1825 "WindowModule.cs"
        if (((source) == (48)))
        {
#line 1825 "WindowModule.cs"
            csharp2cuda_temp_92 = (first_parameter)->scalar_value;
        }
        else
        {
#line 1825 "WindowModule.cs"
            csharp2cuda_temp_92 = 0.5f;
        }
#line 1830 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_93 = (output)->scratch_pointer;
#line 1831 "WindowModule.cs"
        int csharp2cuda_temp_94 = csharp2cuda_i32_rem(thread, lanes);
#line 1834 "WindowModule.cs"
        int csharp2cuda_temp_95 = csharp2cuda_i32_div(threads, lanes);
        mathblocks_window_order_rows(source, a, count, width, csharp2cuda_temp_92, fill, sibling, result, boolean_result, csharp2cuda_pointer_add(((unsigned char*)(csharp2cuda_temp_93)), csharp2cuda_i32_from_bits(csharp2cuda_i64_mul(csharp2cuda_i64_mul(csharp2cuda_i64_mul(((long long)(block)), ((long long)(lanes))), capacity), ((long long)(4))))), csharp2cuda_temp_94, lanes, block, csharp2cuda_temp_95, false, output);
#line 1837 "WindowModule.cs"
        return;
    }
#line 1839 "WindowModule.cs"
#line 1839 "WindowModule.cs"
    bool csharp2cuda_temp_96;
#line 1839 "WindowModule.cs"
    if ((!(masked)))
    {
#line 1839 "WindowModule.cs"
        csharp2cuda_temp_96 = ((source) >= (53));
    }
    else
    {
#line 1839 "WindowModule.cs"
        csharp2cuda_temp_96 = false;
    }
    if (csharp2cuda_temp_96)
#line 1840 "WindowModule.cs"
    {
#line 1842 "WindowModule.cs"
        long long rows_per_thread = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(count)), ((long long)(threads))), ((long long)(1))), ((long long)(threads)));
#line 1843 "WindowModule.cs"
        long long first_row = csharp2cuda_i64_mul(((long long)(thread)), rows_per_thread);
#line 1844 "WindowModule.cs"
        if (((first_row) >= (((long long)(count)))))
        {
#line 1845 "WindowModule.cs"
            return;
        }
#line 1846 "WindowModule.cs"
        long long csharp2cuda_temp_97;
#line 1846 "WindowModule.cs"
        if (((csharp2cuda_i64_sub(((long long)(count)), first_row)) < (rows_per_thread)))
        {
#line 1846 "WindowModule.cs"
            csharp2cuda_temp_97 = ((long long)(count));
        }
        else
        {
#line 1846 "WindowModule.cs"
            csharp2cuda_temp_97 = csharp2cuda_i64_add(first_row, rows_per_thread);
        }
#line 1846 "WindowModule.cs"
        long long last_row = csharp2cuda_temp_97;
#line 1847 "WindowModule.cs"
        mathblocks_window_accurate_rows(source, a, width, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), fill, sibling, result, boolean_result, ((long long*)(scratch)));
#line 1858 "WindowModule.cs"
        mathblocks_window_clear_owned(a, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), output);
#line 1859 "WindowModule.cs"
        return;
    }
#line 1861 "WindowModule.cs"
    bool finite = true;
#line 1862 "WindowModule.cs"
    {
#line 1862 "WindowModule.cs"
        int end = thread;
        while (true)
        {
            if (!(((end) < (count))))
                break;
#line 1863 "WindowModule.cs"
            {
#line 1864 "WindowModule.cs"
                bool row_valid = false;
#line 1865 "WindowModule.cs"
                float value = 0.0f;
#line 1866 "WindowModule.cs"
                if (((end) >= (csharp2cuda_i32_sub(width, 1))))
#line 1867 "WindowModule.cs"
                {
#line 1868 "WindowModule.cs"
                    int start = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
#line 1869 "WindowModule.cs"
                    int csharp2cuda_temp_100;
#line 1869 "WindowModule.cs"
                    if (masked)
                    {
#line 1869 "WindowModule.cs"
                        csharp2cuda_temp_100 = cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_Row_a013e119fec906fb(present, end, width, missing, offsets);
                    }
                    else
                    {
#line 1869 "WindowModule.cs"
                        csharp2cuda_temp_100 = width;
                    }
#line 1869 "WindowModule.cs"
                    int window_count = csharp2cuda_temp_100;
#line 1872 "WindowModule.cs"
                    if (((window_count) >= (0)))
#line 1873 "WindowModule.cs"
                    {
#line 1874 "WindowModule.cs"
                        float* window_a = csharp2cuda_pointer_add(a, start);
#line 1875 "WindowModule.cs"
                        float* csharp2cuda_temp_101;
#line 1875 "WindowModule.cs"
                        if (((((void*)(b))) == (((void*)(nullptr)))))
                        {
#line 1875 "WindowModule.cs"
                            csharp2cuda_temp_101 = a;
                        }
                        else
                        {
#line 1875 "WindowModule.cs"
                            csharp2cuda_temp_101 = csharp2cuda_pointer_add(b, start);
                        }
#line 1875 "WindowModule.cs"
                        float* window_b = csharp2cuda_temp_101;
#line 1876 "WindowModule.cs"
                        int* window_flags = csharp2cuda_pointer_add(flags, start);
#line 1877 "WindowModule.cs"
                        if (masked)
#line 1878 "WindowModule.cs"
                        {
#line 1879 "WindowModule.cs"
                            if (((source) == (25)))
#line 1880 "WindowModule.cs"
                            {
#line 1881 "WindowModule.cs"
#line 1881 "WindowModule.cs"
                                unsigned long long csharp2cuda_temp_102 = (first)->data_pointer;
                                cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_GatherFlags_65ed1edc65eb1945(((int*)(csharp2cuda_temp_102)), start, offsets, window_count, gathered_flags);
#line 1882 "WindowModule.cs"
#line 1882 "WindowModule.cs"
                                int** csharp2cuda_temp_103 = &(window_flags);
                                (*(csharp2cuda_temp_103) = ((int*)(gathered_flags)));
                            }
                            else
#line 1885 "WindowModule.cs"
                            {
#line 1886 "WindowModule.cs"
                                cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_GatherValues_2a8392fabd147ae0(a, start, offsets, window_count, gathered_first);
#line 1887 "WindowModule.cs"
#line 1887 "WindowModule.cs"
                                float** csharp2cuda_temp_104 = &(window_a);
                                (*(csharp2cuda_temp_104) = gathered_first);
#line 1888 "WindowModule.cs"
                                if (((series) > (1)))
#line 1889 "WindowModule.cs"
                                {
#line 1890 "WindowModule.cs"
                                    cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_GatherValues_2a8392fabd147ae0(b, start, offsets, window_count, gathered_second);
#line 1891 "WindowModule.cs"
#line 1891 "WindowModule.cs"
                                    float** csharp2cuda_temp_105 = &(window_b);
                                    (*(csharp2cuda_temp_105) = gathered_second);
                                }
                            }
                        }
#line 1895 "WindowModule.cs"
#line 1895 "WindowModule.cs"
                        bool* csharp2cuda_temp_106 = &(row_valid);
#line 1906 "WindowModule.cs"
                        float* csharp2cuda_temp_107 = &(value);
#line 1895 "WindowModule.cs"
                        bool csharp2cuda_temp_108 = mathblocks_window_value(source, window_a, window_b, window_flags, window_count, first_parameter, second_parameter, scratch, strided_scratch, scratch_stride, csharp2cuda_temp_107);
                        (*(csharp2cuda_temp_106) = csharp2cuda_temp_108);
#line 1907 "WindowModule.cs"
#line 1907 "WindowModule.cs"
                        bool csharp2cuda_temp_109;
#line 1907 "WindowModule.cs"
                        if (masked)
                        {
#line 1907 "WindowModule.cs"
                            csharp2cuda_temp_109 = row_valid;
                        }
                        else
                        {
#line 1907 "WindowModule.cs"
                            csharp2cuda_temp_109 = false;
                        }
                        if (csharp2cuda_temp_109)
                        {
#line 1908 "WindowModule.cs"
#line 1908 "WindowModule.cs"
                            float* csharp2cuda_temp_110 = &(value);
#line 1908 "WindowModule.cs"
                            float csharp2cuda_temp_111 = cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_Result_890e983a7be64da4(maps_index, value, offsets, window_count);
                            (*(csharp2cuda_temp_110) = csharp2cuda_temp_111);
                        }
                    }
                }
#line 1912 "WindowModule.cs"
#line 1912 "WindowModule.cs"
                bool* csharp2cuda_temp_112 = &(finite);
#line 1912 "WindowModule.cs"
                bool csharp2cuda_temp_113;
#line 1912 "WindowModule.cs"
                if (finite)
                {
#line 1912 "WindowModule.cs"
                    bool csharp2cuda_temp_114;
#line 1912 "WindowModule.cs"
                    if (!(((source) == (25))))
                    {
#line 1912 "WindowModule.cs"
                        float csharp2cuda_temp_115 = (a)[end];
#line 1912 "WindowModule.cs"
                        csharp2cuda_temp_114 = isfinite(csharp2cuda_temp_115);
                    }
                    else
                    {
#line 1912 "WindowModule.cs"
                        csharp2cuda_temp_114 = true;
                    }
#line 1912 "WindowModule.cs"
                    csharp2cuda_temp_113 = csharp2cuda_temp_114;
                }
                else
                {
#line 1912 "WindowModule.cs"
                    csharp2cuda_temp_113 = false;
                }
#line 1912 "WindowModule.cs"
                bool csharp2cuda_temp_116;
#line 1912 "WindowModule.cs"
                if (csharp2cuda_temp_113)
                {
#line 1912 "WindowModule.cs"
                    bool csharp2cuda_temp_117;
#line 1912 "WindowModule.cs"
                    if (!(((((void*)(b))) == (((void*)(nullptr))))))
                    {
#line 1912 "WindowModule.cs"
                        float csharp2cuda_temp_118 = (b)[end];
#line 1912 "WindowModule.cs"
                        csharp2cuda_temp_117 = isfinite(csharp2cuda_temp_118);
                    }
                    else
                    {
#line 1912 "WindowModule.cs"
                        csharp2cuda_temp_117 = true;
                    }
#line 1912 "WindowModule.cs"
                    csharp2cuda_temp_116 = csharp2cuda_temp_117;
                }
                else
                {
#line 1912 "WindowModule.cs"
                    csharp2cuda_temp_116 = false;
                }
                (*(csharp2cuda_temp_112) = csharp2cuda_temp_116);
#line 1913 "WindowModule.cs"
                if (sibling)
                {
#line 1914 "WindowModule.cs"
#line 1914 "WindowModule.cs"
                    int* csharp2cuda_temp_119 = &((boolean_result)[end]);
                    (*(csharp2cuda_temp_119) = row_valid);
                }
                else
                {
#line 1916 "WindowModule.cs"
#line 1916 "WindowModule.cs"
                    float* csharp2cuda_temp_120 = &((result)[end]);
#line 1916 "WindowModule.cs"
                    float csharp2cuda_temp_121;
#line 1916 "WindowModule.cs"
                    if (row_valid)
                    {
#line 1916 "WindowModule.cs"
                        csharp2cuda_temp_121 = value;
                    }
                    else
                    {
#line 1916 "WindowModule.cs"
                        csharp2cuda_temp_121 = fill;
                    }
                    (*(csharp2cuda_temp_120) = csharp2cuda_temp_121);
                }
            }
#line 1862 "WindowModule.cs"
            int* csharp2cuda_temp_98 = &(end);
#line 1862 "WindowModule.cs"
            int csharp2cuda_temp_99 = *(csharp2cuda_temp_98);
            (*(csharp2cuda_temp_98) = csharp2cuda_i32_add(csharp2cuda_temp_99, threads));
        }
    }
#line 1918 "WindowModule.cs"
    if ((!(finite)))
    {
#line 1919 "WindowModule.cs"
        atomicExch(&((output)->valid), 0);
    }
}

#line 220 "WindowModule.cs"
__device__ long long mathblocks_window_scratch_count(int source, int width)
#line 222 "WindowModule.cs"
{
#line 223 "WindowModule.cs"
    long long count = ((long long)(width));
#line 224 "WindowModule.cs"
    switch (source)
    {
#line 226 "WindowModule.cs"
        case 44:
        case 47:
        case 48:
#line 229 "WindowModule.cs"
            return count;
#line 230 "WindowModule.cs"
        case 2:
        case 3:
        case 4:
        case 8:
        case 21:
#line 235 "WindowModule.cs"
            return csharp2cuda_i64_mul(count, ((long long)(2)));
#line 236 "WindowModule.cs"
        case 22:
#line 237 "WindowModule.cs"
            return csharp2cuda_i64_mul(count, csharp2cuda_i64_sub(count, ((long long)(1))));
#line 238 "WindowModule.cs"
        case 15:
#line 239 "WindowModule.cs"
            return csharp2cuda_i64_mul(count, csharp2cuda_i64_add(count, ((long long)(1))));
#line 240 "WindowModule.cs"
        case 53:
        case 54:
#line 242 "WindowModule.cs"
            return ((long long)(118));
#line 243 "WindowModule.cs"
        case 55:
        case 56:
        case 57:
        case 58:
#line 247 "WindowModule.cs"
            return ((long long)(236));
#line 248 "WindowModule.cs"
        default:
#line 249 "WindowModule.cs"
            return ((long long)(0));
    }
}

#line 440 "WindowModule.cs"
__device__ float mathblocks_window_scratch_median(float* scratch, int count)
#line 442 "WindowModule.cs"
{
#line 443 "WindowModule.cs"
    float* sorted = mathblocks_stable_merge_sort(scratch, csharp2cuda_pointer_add(scratch, count), count, false);
#line 444 "WindowModule.cs"
    return mathblocks_statistics_sorted_quantile(sorted, count, 0.5f);
}

#line 195 "WindowModule.cs"
__device__ int mathblocks_window_series_count(int source)
#line 197 "WindowModule.cs"
{
#line 198 "WindowModule.cs"
    switch (source)
    {
#line 200 "WindowModule.cs"
        case 2:
        case 4:
        case 5:
        case 6:
        case 7:
        case 9:
        case 10:
        case 18:
        case 21:
        case 22:
        case 23:
        case 24:
#line 212 "WindowModule.cs"
            return 2;
#line 213 "WindowModule.cs"
        default:
#line 214 "WindowModule.cs"
            return 1;
    }
}

#line 359 "WindowModule.cs"
__device__ float mathblocks_window_sorted_rank(const float* sorted, int count, float value)
#line 361 "WindowModule.cs"
{
#line 362 "WindowModule.cs"
    int low = 0;
#line 363 "WindowModule.cs"
    int high = count;
#line 364 "WindowModule.cs"
    while (true)
    {
        if (!(((low) < (high))))
            break;
#line 365 "WindowModule.cs"
        {
#line 366 "WindowModule.cs"
            int csharp2cuda_temp_0 = csharp2cuda_i32_div(csharp2cuda_i32_sub(high, low), 2);
#line 366 "WindowModule.cs"
            int middle = csharp2cuda_i32_add(low, csharp2cuda_temp_0);
#line 367 "WindowModule.cs"
#line 367 "WindowModule.cs"
            float csharp2cuda_temp_1 = (sorted)[middle];
            if (((csharp2cuda_temp_1) < (value)))
            {
#line 368 "WindowModule.cs"
#line 368 "WindowModule.cs"
                int* csharp2cuda_temp_2 = &(low);
                (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(middle, 1));
            }
            else
            {
#line 370 "WindowModule.cs"
#line 370 "WindowModule.cs"
                int* csharp2cuda_temp_3 = &(high);
                (*(csharp2cuda_temp_3) = middle);
            }
        }
    }
#line 372 "WindowModule.cs"
    int lower = low;
#line 373 "WindowModule.cs"
#line 373 "WindowModule.cs"
    int* csharp2cuda_temp_4 = &(high);
    (*(csharp2cuda_temp_4) = count);
#line 374 "WindowModule.cs"
    while (true)
    {
        if (!(((low) < (high))))
            break;
#line 375 "WindowModule.cs"
        {
#line 376 "WindowModule.cs"
            int csharp2cuda_temp_5 = csharp2cuda_i32_div(csharp2cuda_i32_sub(high, low), 2);
#line 376 "WindowModule.cs"
            int middle = csharp2cuda_i32_add(low, csharp2cuda_temp_5);
#line 377 "WindowModule.cs"
#line 377 "WindowModule.cs"
            float csharp2cuda_temp_6 = (sorted)[middle];
            if (((csharp2cuda_temp_6) > (value)))
            {
#line 378 "WindowModule.cs"
#line 378 "WindowModule.cs"
                int* csharp2cuda_temp_7 = &(high);
                (*(csharp2cuda_temp_7) = middle);
            }
            else
            {
#line 380 "WindowModule.cs"
#line 380 "WindowModule.cs"
                int* csharp2cuda_temp_8 = &(low);
                (*(csharp2cuda_temp_8) = csharp2cuda_i32_add(middle, 1));
            }
        }
    }
#line 382 "WindowModule.cs"
    int equal = csharp2cuda_i32_sub(low, lower);
#line 383 "WindowModule.cs"
#line 383 "WindowModule.cs"
    float csharp2cuda_temp_9 = __fdiv_rn(__fadd_rn(((float)(equal)), 1.0f), 2.0f);
    return __fadd_rn(((float)(lower)), csharp2cuda_temp_9);
}

#line 162 "WindowModule.cs"
__device__ int mathblocks_window_source_arity(int source)
#line 164 "WindowModule.cs"
{
#line 165 "WindowModule.cs"
    switch (source)
    {
#line 167 "WindowModule.cs"
        case 34:
#line 168 "WindowModule.cs"
            return 3;
#line 169 "WindowModule.cs"
        case 0:
        case 1:
        case 2:
        case 4:
        case 5:
        case 6:
        case 7:
        case 9:
        case 10:
        case 16:
        case 18:
        case 21:
        case 22:
        case 23:
        case 24:
        case 28:
        case 30:
        case 36:
        case 37:
        case 48:
#line 189 "WindowModule.cs"
            return 2;
#line 190 "WindowModule.cs"
        default:
#line 191 "WindowModule.cs"
            return 1;
    }
}

#line 823 "WindowModule.cs"
__device__ void mathblocks_window_split(float a, float* high, float* low)
#line 825 "WindowModule.cs"
{
#line 826 "WindowModule.cs"
    float c = __fmul_rn(4097.0f, a);
#line 827 "WindowModule.cs"
#line 827 "WindowModule.cs"
    float* csharp2cuda_temp_0 = high;
    (*(csharp2cuda_temp_0) = __fsub_rn(c, __fsub_rn(c, a)));
#line 828 "WindowModule.cs"
#line 828 "WindowModule.cs"
    float* csharp2cuda_temp_1 = low;
#line 828 "WindowModule.cs"
    float csharp2cuda_temp_2 = *(high);
    (*(csharp2cuda_temp_1) = __fsub_rn(a, csharp2cuda_temp_2));
}

#line 1046 "WindowModule.cs"
__device__ void mathblocks_window_square(float h, float l, float* sh, float* sl)
#line 1048 "WindowModule.cs"
{
#line 1049 "WindowModule.cs"
    float p = 0.0f;
#line 1050 "WindowModule.cs"
    float e = 0.0f;
#line 1051 "WindowModule.cs"
#line 1051 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &(p);
#line 1051 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(e);
    mathblocks_window_two_product(h, h, csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 1052 "WindowModule.cs"
    float low = __fadd_rn(e, __fmul_rn(__fadd_rn(h, h), l));
#line 1053 "WindowModule.cs"
    mathblocks_window_fast_two_sum(p, low, sh, sl);
}

#line 449 "WindowModule.cs"
__device__ bool mathblocks_window_standardize_last(
    const float* values,
    int count,
    float* value)
#line 454 "WindowModule.cs"
{
#line 455 "WindowModule.cs"
    if (((count) <= (0)))
    {
#line 456 "WindowModule.cs"
        return false;
    }
#line 460 "WindowModule.cs"
    float scale = mathblocks_square_values_scale(values, count, 16);
#line 461 "WindowModule.cs"
    float mean = __fdiv_rn(mathblocks_scaled_sum(values, count, scale), ((float)(count)));
#line 462 "WindowModule.cs"
    float variance = 0.0f;
#line 463 "WindowModule.cs"
    {
#line 463 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 464 "WindowModule.cs"
            {
#line 465 "WindowModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 465 "WindowModule.cs"
                float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_1, scale), mean);
#line 466 "WindowModule.cs"
#line 466 "WindowModule.cs"
                float* csharp2cuda_temp_2 = &(variance);
#line 466 "WindowModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, __fmul_rn(difference, difference)));
            }
#line 463 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 468 "WindowModule.cs"
#line 468 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(variance);
#line 468 "WindowModule.cs"
    float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
    (*(csharp2cuda_temp_4) = __fdiv_rn(csharp2cuda_temp_5, ((float)(count))));
#line 469 "WindowModule.cs"
    float deviation = sqrtf(variance);
#line 470 "WindowModule.cs"
    bool finite = true;
#line 471 "WindowModule.cs"
    {
#line 471 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 472 "WindowModule.cs"
#line 472 "WindowModule.cs"
            float csharp2cuda_temp_7 = (values)[index];
#line 472 "WindowModule.cs"
            float csharp2cuda_temp_8 = __fdiv_rn(__fsub_rn(__fmul_rn(csharp2cuda_temp_7, scale), mean), deviation);
            if ((!(isfinite(csharp2cuda_temp_8))))
            {
#line 473 "WindowModule.cs"
#line 473 "WindowModule.cs"
                bool* csharp2cuda_temp_9 = &(finite);
                (*(csharp2cuda_temp_9) = false);
            }
#line 471 "WindowModule.cs"
            int* csharp2cuda_temp_6 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 474 "WindowModule.cs"
#line 474 "WindowModule.cs"
    float* csharp2cuda_temp_10 = value;
#line 474 "WindowModule.cs"
    float csharp2cuda_temp_11 = (values)[csharp2cuda_i32_sub(count, 1)];
#line 474 "WindowModule.cs"
    float csharp2cuda_temp_12 = __fdiv_rn(__fsub_rn(__fmul_rn(csharp2cuda_temp_11, scale), mean), deviation);
    (*(csharp2cuda_temp_10) = csharp2cuda_temp_12);
#line 475 "WindowModule.cs"
    return finite;
}

#line 1070 "WindowModule.cs"
__device__ float mathblocks_window_subtract_rounded(float ah, float al, float bh, float bl)
#line 1072 "WindowModule.cs"
{
#line 1073 "WindowModule.cs"
    float sh = 0.0f;
#line 1074 "WindowModule.cs"
    float sl = 0.0f;
#line 1075 "WindowModule.cs"
    float th = 0.0f;
#line 1076 "WindowModule.cs"
    float tl = 0.0f;
#line 1077 "WindowModule.cs"
#line 1077 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &(sh);
#line 1077 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(sl);
    mathblocks_window_two_sum(ah, (-(bh)), csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 1078 "WindowModule.cs"
#line 1078 "WindowModule.cs"
    float* csharp2cuda_temp_2 = &(th);
#line 1078 "WindowModule.cs"
    float* csharp2cuda_temp_3 = &(tl);
    mathblocks_window_two_sum(al, (-(bl)), csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 1079 "WindowModule.cs"
    float c = __fadd_rn(sl, th);
#line 1080 "WindowModule.cs"
    float vh = 0.0f;
#line 1081 "WindowModule.cs"
    float vl = 0.0f;
#line 1082 "WindowModule.cs"
#line 1082 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(vh);
#line 1082 "WindowModule.cs"
    float* csharp2cuda_temp_5 = &(vl);
    mathblocks_window_fast_two_sum(sh, c, csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 1083 "WindowModule.cs"
    float w = __fadd_rn(tl, vl);
#line 1084 "WindowModule.cs"
    float zh = 0.0f;
#line 1085 "WindowModule.cs"
    float zl = 0.0f;
#line 1086 "WindowModule.cs"
#line 1086 "WindowModule.cs"
    float* csharp2cuda_temp_6 = &(zh);
#line 1086 "WindowModule.cs"
    float* csharp2cuda_temp_7 = &(zl);
    mathblocks_window_fast_two_sum(vh, w, csharp2cuda_temp_6, csharp2cuda_temp_7);
#line 1087 "WindowModule.cs"
    return zh;
}

#line 832 "WindowModule.cs"
__device__ void mathblocks_window_two_product(float a, float b, float* p, float* e)
#line 834 "WindowModule.cs"
{
#line 835 "WindowModule.cs"
#line 835 "WindowModule.cs"
    float* csharp2cuda_temp_0 = p;
    (*(csharp2cuda_temp_0) = __fmul_rn(a, b));
#line 836 "WindowModule.cs"
    float ah = 0.0f;
#line 837 "WindowModule.cs"
    float al = 0.0f;
#line 838 "WindowModule.cs"
    float bh = 0.0f;
#line 839 "WindowModule.cs"
    float bl = 0.0f;
#line 840 "WindowModule.cs"
#line 840 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(ah);
#line 840 "WindowModule.cs"
    float* csharp2cuda_temp_2 = &(al);
    mathblocks_window_split(a, csharp2cuda_temp_1, csharp2cuda_temp_2);
#line 841 "WindowModule.cs"
#line 841 "WindowModule.cs"
    float* csharp2cuda_temp_3 = &(bh);
#line 841 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(bl);
    mathblocks_window_split(b, csharp2cuda_temp_3, csharp2cuda_temp_4);
#line 842 "WindowModule.cs"
#line 842 "WindowModule.cs"
    float* csharp2cuda_temp_5 = e;
#line 842 "WindowModule.cs"
    float csharp2cuda_temp_6 = *(p);
    (*(csharp2cuda_temp_5) = __fadd_rn(__fadd_rn(__fadd_rn(__fsub_rn(__fmul_rn(ah, bh), csharp2cuda_temp_6), __fmul_rn(ah, bl)), __fmul_rn(al, bh)), __fmul_rn(al, bl)));
}

#line 1029 "WindowModule.cs"
__device__ void mathblocks_window_two_sum(float a, float b, float* s, float* e)
#line 1031 "WindowModule.cs"
{
#line 1032 "WindowModule.cs"
#line 1032 "WindowModule.cs"
    float* csharp2cuda_temp_0 = s;
    (*(csharp2cuda_temp_0) = __fadd_rn(a, b));
#line 1033 "WindowModule.cs"
    float csharp2cuda_temp_1 = *(s);
#line 1033 "WindowModule.cs"
    float b_virtual = __fsub_rn(csharp2cuda_temp_1, a);
#line 1034 "WindowModule.cs"
    float csharp2cuda_temp_2 = *(s);
#line 1034 "WindowModule.cs"
    float a_virtual = __fsub_rn(csharp2cuda_temp_2, b_virtual);
#line 1035 "WindowModule.cs"
#line 1035 "WindowModule.cs"
    float* csharp2cuda_temp_3 = e;
    (*(csharp2cuda_temp_3) = __fadd_rn(__fsub_rn(a, a_virtual), __fsub_rn(b, b_virtual)));
}

#line 482 "WindowModule.cs"
__device__ bool mathblocks_window_value(
    int source,
    const float* a,
    const float* b,
    const int* flags,
    int count,
    const MathBlockSlot* first_parameter,
    const MathBlockSlot* second_parameter,
    float* scratch,
    float* strided_scratch,
    int scratch_stride,
    float* value)
#line 495 "WindowModule.cs"
{
#line 496 "WindowModule.cs"
    switch (source)
    {
#line 498 "WindowModule.cs"
        case 0:
#line 499 "WindowModule.cs"
            {
#line 500 "WindowModule.cs"
                int lag = 0;
#line 501 "WindowModule.cs"
#line 501 "WindowModule.cs"
                float csharp2cuda_temp_0 = (first_parameter)->scalar_value;
#line 501 "WindowModule.cs"
                int* csharp2cuda_temp_1 = &(lag);
#line 501 "WindowModule.cs"
                bool csharp2cuda_temp_2 = mathblocks_sequence_positive_integer(csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 501 "WindowModule.cs"
                bool csharp2cuda_temp_3;
#line 501 "WindowModule.cs"
                if (!((!(csharp2cuda_temp_2))))
                {
#line 501 "WindowModule.cs"
                    csharp2cuda_temp_3 = ((lag) >= (count));
                }
                else
                {
#line 501 "WindowModule.cs"
                    csharp2cuda_temp_3 = true;
                }
                if (csharp2cuda_temp_3)
                {
#line 502 "WindowModule.cs"
                    return false;
                }
#line 503 "WindowModule.cs"
#line 503 "WindowModule.cs"
                float* csharp2cuda_temp_4 = value;
                (*(csharp2cuda_temp_4) = mathblocks_statistics_pearson(a, csharp2cuda_pointer_add(a, lag), csharp2cuda_i32_sub(count, lag)));
#line 504 "WindowModule.cs"
                break;
            }
#line 506 "WindowModule.cs"
        case 1:
        case 16:
#line 508 "WindowModule.cs"
#line 508 "WindowModule.cs"
            float csharp2cuda_temp_5 = (first_parameter)->scalar_value;
            return mathblocks_statistics_moment_value(a, count, csharp2cuda_temp_5, ((source) == (1)), value);
#line 509 "WindowModule.cs"
        case 2:
#line 510 "WindowModule.cs"
            return mathblocks_window_distance_correlation(a, b, count, scratch, value);
#line 511 "WindowModule.cs"
        case 3:
#line 512 "WindowModule.cs"
#line 512 "WindowModule.cs"
            bool csharp2cuda_temp_6;
#line 512 "WindowModule.cs"
            if (!(((count) <= (0))))
            {
#line 512 "WindowModule.cs"
                csharp2cuda_temp_6 = ((((void*)(scratch))) == (((void*)(nullptr))));
            }
            else
            {
#line 512 "WindowModule.cs"
                csharp2cuda_temp_6 = true;
            }
            if (csharp2cuda_temp_6)
            {
#line 513 "WindowModule.cs"
                return false;
            }
#line 514 "WindowModule.cs"
            mathblocks_statistics_sort_copy(a, count, scratch, false);
#line 515 "WindowModule.cs"
#line 515 "WindowModule.cs"
            float* csharp2cuda_temp_7 = value;
            (*(csharp2cuda_temp_7) = __fsub_rn(mathblocks_statistics_sorted_quantile(scratch, count, 0.75f), mathblocks_statistics_sorted_quantile(scratch, count, 0.25f)));
#line 518 "WindowModule.cs"
            break;
#line 519 "WindowModule.cs"
        case 4:
#line 520 "WindowModule.cs"
            return mathblocks_statistics_kendall_value(a, b, count, strided_scratch, scratch_stride, value);
#line 521 "WindowModule.cs"
        case 5:
        case 6:
        case 7:
        case 9:
        case 10:
        case 18:
#line 527 "WindowModule.cs"
            {
#line 528 "WindowModule.cs"
                if (((count) <= (0)))
                {
#line 529 "WindowModule.cs"
                    return false;
                }
#line 530 "WindowModule.cs"
#line 530 "WindowModule.cs"
                bool csharp2cuda_temp_8;
#line 530 "WindowModule.cs"
                if (!(((source) == (10))))
                {
#line 530 "WindowModule.cs"
                    csharp2cuda_temp_8 = ((source) == (18));
                }
                else
                {
#line 530 "WindowModule.cs"
                    csharp2cuda_temp_8 = true;
                }
                if (csharp2cuda_temp_8)
#line 531 "WindowModule.cs"
                {
#line 532 "WindowModule.cs"
                    float covariance = mathblocks_statistics_population_covariance(a, b, count);
#line 533 "WindowModule.cs"
#line 533 "WindowModule.cs"
                    float* csharp2cuda_temp_9 = value;
#line 533 "WindowModule.cs"
                    float csharp2cuda_temp_10;
#line 533 "WindowModule.cs"
                    if (((source) == (10)))
                    {
#line 533 "WindowModule.cs"
                        csharp2cuda_temp_10 = covariance;
                    }
                    else
                    {
#line 533 "WindowModule.cs"
                        csharp2cuda_temp_10 = __fdiv_rn(__fmul_rn(covariance, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
                    }
                    (*(csharp2cuda_temp_9) = csharp2cuda_temp_10);
                }
                else
                {
#line 537 "WindowModule.cs"
                    if (((source) == (7)))
#line 538 "WindowModule.cs"
                    {
#line 539 "WindowModule.cs"
#line 539 "WindowModule.cs"
                        float* csharp2cuda_temp_11 = value;
                        (*(csharp2cuda_temp_11) = mathblocks_statistics_linear_slope(a, b, count));
                    }
                    else
                    {
#line 541 "WindowModule.cs"
                        if (((source) == (5)))
#line 542 "WindowModule.cs"
                        {
#line 543 "WindowModule.cs"
#line 543 "WindowModule.cs"
                            float* csharp2cuda_temp_12 = value;
                            (*(csharp2cuda_temp_12) = mathblocks_statistics_linear_intercept(a, b, count));
                        }
                        else
#line 546 "WindowModule.cs"
                        {
#line 547 "WindowModule.cs"
                            float correlation = mathblocks_statistics_pearson(a, b, count);
#line 548 "WindowModule.cs"
#line 548 "WindowModule.cs"
                            float* csharp2cuda_temp_13 = value;
#line 548 "WindowModule.cs"
                            float csharp2cuda_temp_14;
#line 548 "WindowModule.cs"
                            if (((source) == (6)))
                            {
#line 548 "WindowModule.cs"
                                csharp2cuda_temp_14 = __fmul_rn(correlation, correlation);
                            }
                            else
                            {
#line 548 "WindowModule.cs"
                                csharp2cuda_temp_14 = correlation;
                            }
                            (*(csharp2cuda_temp_13) = csharp2cuda_temp_14);
                        }
                    }
                }
#line 550 "WindowModule.cs"
                break;
            }
#line 552 "WindowModule.cs"
        case 8:
#line 553 "WindowModule.cs"
            {
#line 554 "WindowModule.cs"
#line 554 "WindowModule.cs"
                bool csharp2cuda_temp_15;
#line 554 "WindowModule.cs"
                if (!(((count) <= (0))))
                {
#line 554 "WindowModule.cs"
                    csharp2cuda_temp_15 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 554 "WindowModule.cs"
                    csharp2cuda_temp_15 = true;
                }
                if (csharp2cuda_temp_15)
                {
#line 555 "WindowModule.cs"
                    return false;
                }
#line 556 "WindowModule.cs"
                float* sorted = scratch;
#line 557 "WindowModule.cs"
                float* deviations = csharp2cuda_pointer_add(scratch, count);
#line 558 "WindowModule.cs"
                mathblocks_statistics_sort_copy(a, count, sorted, false);
#line 559 "WindowModule.cs"
                float median = mathblocks_statistics_sorted_quantile(sorted, count, 0.5f);
#line 560 "WindowModule.cs"
                {
#line 560 "WindowModule.cs"
                    int index = 0;
                    while (true)
                    {
                        if (!(((index) < (count))))
                            break;
#line 561 "WindowModule.cs"
#line 561 "WindowModule.cs"
                        float* csharp2cuda_temp_17 = &((deviations)[index]);
#line 561 "WindowModule.cs"
                        float csharp2cuda_temp_18 = (a)[index];
                        (*(csharp2cuda_temp_17) = fabsf(__fsub_rn(csharp2cuda_temp_18, median)));
#line 560 "WindowModule.cs"
                        int* csharp2cuda_temp_16 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
                    }
                }
#line 562 "WindowModule.cs"
                mathblocks_statistics_sort_copy(deviations, count, sorted, false);
#line 563 "WindowModule.cs"
#line 563 "WindowModule.cs"
                float* csharp2cuda_temp_19 = value;
                (*(csharp2cuda_temp_19) = mathblocks_statistics_sorted_quantile(sorted, count, 0.5f));
#line 564 "WindowModule.cs"
                break;
            }
#line 566 "WindowModule.cs"
        case 11:
        case 12:
#line 568 "WindowModule.cs"
            return mathblocks_statistics_shape_moment_value(a, count, ((source) == (11)), value);
#line 569 "WindowModule.cs"
        case 13:
        case 14:
        case 19:
        case 20:
#line 573 "WindowModule.cs"
            {
#line 574 "WindowModule.cs"
                if (((count) <= (0)))
                {
#line 575 "WindowModule.cs"
                    return false;
                }
#line 576 "WindowModule.cs"
#line 576 "WindowModule.cs"
                bool csharp2cuda_temp_20;
#line 576 "WindowModule.cs"
                if (!(((source) == (13))))
                {
#line 576 "WindowModule.cs"
                    csharp2cuda_temp_20 = ((source) == (19));
                }
                else
                {
#line 576 "WindowModule.cs"
                    csharp2cuda_temp_20 = true;
                }
                if (csharp2cuda_temp_20)
#line 577 "WindowModule.cs"
                {
#line 578 "WindowModule.cs"
#line 578 "WindowModule.cs"
                    float* csharp2cuda_temp_21 = value;
                    (*(csharp2cuda_temp_21) = mathblocks_statistics_standard_deviation(a, count, ((source) == (19))));
#line 579 "WindowModule.cs"
                    break;
                }
#line 581 "WindowModule.cs"
#line 581 "WindowModule.cs"
                float* csharp2cuda_temp_22 = value;
                (*(csharp2cuda_temp_22) = mathblocks_statistics_variance(a, count, ((source) == (20))));
#line 582 "WindowModule.cs"
                break;
            }
#line 584 "WindowModule.cs"
        case 15:
#line 585 "WindowModule.cs"
            {
#line 586 "WindowModule.cs"
#line 586 "WindowModule.cs"
                bool csharp2cuda_temp_23;
#line 586 "WindowModule.cs"
                if (!(((count) <= (0))))
                {
#line 586 "WindowModule.cs"
                    csharp2cuda_temp_23 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 586 "WindowModule.cs"
                    csharp2cuda_temp_23 = true;
                }
                if (csharp2cuda_temp_23)
                {
#line 587 "WindowModule.cs"
                    return false;
                }
#line 588 "WindowModule.cs"
                int average_count = mathblocks_statistics_pair_averages(a, count, scratch);
#line 589 "WindowModule.cs"
#line 589 "WindowModule.cs"
                float* csharp2cuda_temp_24 = value;
#line 589 "WindowModule.cs"
                float csharp2cuda_temp_25 = mathblocks_window_scratch_median(scratch, average_count);
                (*(csharp2cuda_temp_24) = csharp2cuda_temp_25);
#line 590 "WindowModule.cs"
                break;
            }
#line 592 "WindowModule.cs"
        case 17:
#line 593 "WindowModule.cs"
#line 593 "WindowModule.cs"
            float* csharp2cuda_temp_26 = value;
            (*(csharp2cuda_temp_26) = mathblocks_root_mean_square(a, count));
#line 594 "WindowModule.cs"
            break;
#line 595 "WindowModule.cs"
        case 21:
#line 596 "WindowModule.cs"
            {
#line 597 "WindowModule.cs"
#line 597 "WindowModule.cs"
                bool csharp2cuda_temp_27;
#line 597 "WindowModule.cs"
                if (!(((count) <= (0))))
                {
#line 597 "WindowModule.cs"
                    csharp2cuda_temp_27 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 597 "WindowModule.cs"
                    csharp2cuda_temp_27 = true;
                }
                if (csharp2cuda_temp_27)
                {
#line 598 "WindowModule.cs"
                    return false;
                }
#line 599 "WindowModule.cs"
                float* left_ranks = scratch;
#line 600 "WindowModule.cs"
                float* right_ranks = csharp2cuda_pointer_add(scratch, count);
#line 601 "WindowModule.cs"
                mathblocks_window_ranks(a, b, count, scratch);
#line 602 "WindowModule.cs"
#line 602 "WindowModule.cs"
                float* csharp2cuda_temp_28 = value;
                (*(csharp2cuda_temp_28) = mathblocks_statistics_pearson(left_ranks, right_ranks, count));
#line 603 "WindowModule.cs"
                break;
            }
#line 605 "WindowModule.cs"
        case 22:
#line 606 "WindowModule.cs"
            {
#line 607 "WindowModule.cs"
                int slope_count = mathblocks_statistics_pair_slopes(a, b, count, scratch);
#line 608 "WindowModule.cs"
                if (((slope_count) <= (0)))
                {
#line 609 "WindowModule.cs"
                    return false;
                }
#line 610 "WindowModule.cs"
#line 610 "WindowModule.cs"
                float* csharp2cuda_temp_29 = value;
#line 610 "WindowModule.cs"
                float csharp2cuda_temp_30 = mathblocks_window_scratch_median(scratch, slope_count);
                (*(csharp2cuda_temp_29) = csharp2cuda_temp_30);
#line 611 "WindowModule.cs"
                break;
            }
#line 613 "WindowModule.cs"
        case 23:
        case 24:
#line 615 "WindowModule.cs"
            return mathblocks_statistics_weighted_value(a, b, count, count, ((source) == (24)), value);
#line 616 "WindowModule.cs"
        case 25:
#line 617 "WindowModule.cs"
#line 617 "WindowModule.cs"
            float* csharp2cuda_temp_31 = value;
            (*(csharp2cuda_temp_31) = mathblocks_sequence_longest_run_value(flags, count));
#line 618 "WindowModule.cs"
            return true;
#line 619 "WindowModule.cs"
        case 26:
        case 27:
#line 621 "WindowModule.cs"
            return mathblocks_sequence_decline_value(a, count, ((source) == (27)), value);
#line 622 "WindowModule.cs"
        case 28:
#line 623 "WindowModule.cs"
#line 623 "WindowModule.cs"
            float csharp2cuda_temp_32 = (first_parameter)->scalar_value;
            return mathblocks_sequence_variation_value(a, count, csharp2cuda_temp_32, false, value);
#line 624 "WindowModule.cs"
        case 29:
#line 625 "WindowModule.cs"
            return mathblocks_sequence_variation_value(a, count, 2.0f, false, value);
#line 626 "WindowModule.cs"
        case 30:
#line 627 "WindowModule.cs"
#line 627 "WindowModule.cs"
            float csharp2cuda_temp_33 = (first_parameter)->scalar_value;
            return mathblocks_sequence_recurrence_value(a, count, csharp2cuda_temp_33, value);
#line 628 "WindowModule.cs"
        case 31:
#line 629 "WindowModule.cs"
            return mathblocks_sequence_variation_value(a, count, 1.0f, true, value);
#line 630 "WindowModule.cs"
        case 32:
        case 33:
#line 632 "WindowModule.cs"
#line 632 "WindowModule.cs"
            float* csharp2cuda_temp_34 = value;
            (*(csharp2cuda_temp_34) = mathblocks_sequence_sign_change_value(a, count, ((source) == (32))));
#line 633 "WindowModule.cs"
            return true;
#line 634 "WindowModule.cs"
        case 34:
#line 635 "WindowModule.cs"
#line 635 "WindowModule.cs"
            float* csharp2cuda_temp_35 = value;
#line 638 "WindowModule.cs"
            float csharp2cuda_temp_36 = (first_parameter)->scalar_value;
#line 639 "WindowModule.cs"
            int csharp2cuda_temp_37 = (second_parameter)->boolean_value;
            (*(csharp2cuda_temp_35) = mathblocks_sequence_first_passage_value(a, count, csharp2cuda_temp_36, ((csharp2cuda_temp_37) != (0))));
#line 640 "WindowModule.cs"
            return true;
#line 641 "WindowModule.cs"
        case 35:
        case 36:
        case 37:
        case 38:
        case 39:
#line 646 "WindowModule.cs"
            if ((!(mathblocks_probability_distribution(a, count))))
            {
#line 647 "WindowModule.cs"
                return false;
            }
#line 648 "WindowModule.cs"
            if (((source) == (35)))
#line 649 "WindowModule.cs"
            {
#line 650 "WindowModule.cs"
#line 650 "WindowModule.cs"
                float* csharp2cuda_temp_38 = value;
                (*(csharp2cuda_temp_38) = mathblocks_probability_entropy(a, count));
            }
            else
            {
#line 652 "WindowModule.cs"
                if (((source) == (39)))
#line 653 "WindowModule.cs"
                {
#line 655 "WindowModule.cs"
#line 655 "WindowModule.cs"
                    float* csharp2cuda_temp_39 = value;
#line 655 "WindowModule.cs"
                    float csharp2cuda_temp_40 = __fdiv_rn(mathblocks_probability_entropy(a, count), 0.6931472f);
                    (*(csharp2cuda_temp_39) = csharp2cuda_temp_40);
                }
                else
                {
#line 657 "WindowModule.cs"
                    if (((source) == (38)))
#line 658 "WindowModule.cs"
                    {
#line 659 "WindowModule.cs"
#line 659 "WindowModule.cs"
                        float* csharp2cuda_temp_41 = value;
                        (*(csharp2cuda_temp_41) = __fsub_rn(1.0f, mathblocks_compensated_product_sum(a, a, count)));
                    }
                    else
                    {
#line 661 "WindowModule.cs"
#line 664 "WindowModule.cs"
                        float csharp2cuda_temp_42 = (first_parameter)->scalar_value;
#line 661 "WindowModule.cs"
                        bool csharp2cuda_temp_43 = mathblocks_probability_ordered_entropy_value(a, count, csharp2cuda_temp_42, ((source) == (36)), value);
                        if ((!(csharp2cuda_temp_43)))
#line 667 "WindowModule.cs"
                        {
#line 668 "WindowModule.cs"
                            return false;
                        }
                    }
                }
            }
#line 670 "WindowModule.cs"
            break;
#line 671 "WindowModule.cs"
        case 40:
        case 41:
#line 673 "WindowModule.cs"
            {
#line 674 "WindowModule.cs"
                float sum = mathblocks_compensated_sum(a, count);
#line 675 "WindowModule.cs"
#line 675 "WindowModule.cs"
                float* csharp2cuda_temp_44 = value;
#line 675 "WindowModule.cs"
                float csharp2cuda_temp_45;
#line 675 "WindowModule.cs"
                if (((source) == (41)))
                {
#line 675 "WindowModule.cs"
                    csharp2cuda_temp_45 = __fdiv_rn(sum, ((float)(count)));
                }
                else
                {
#line 675 "WindowModule.cs"
                    csharp2cuda_temp_45 = sum;
                }
                (*(csharp2cuda_temp_44) = csharp2cuda_temp_45);
#line 676 "WindowModule.cs"
                break;
            }
#line 678 "WindowModule.cs"
        case 42:
        case 43:
#line 680 "WindowModule.cs"
            {
#line 681 "WindowModule.cs"
                if (((count) <= (0)))
                {
#line 682 "WindowModule.cs"
                    return false;
                }
#line 683 "WindowModule.cs"
                float selected = (a)[0];
#line 684 "WindowModule.cs"
                {
#line 684 "WindowModule.cs"
                    int index = 1;
                    while (true)
                    {
                        if (!(((index) < (count))))
                            break;
#line 685 "WindowModule.cs"
#line 685 "WindowModule.cs"
                        float* csharp2cuda_temp_47 = &(selected);
#line 685 "WindowModule.cs"
                        float csharp2cuda_temp_48;
#line 685 "WindowModule.cs"
                        if (((source) == (43)))
                        {
#line 686 "WindowModule.cs"
                            float csharp2cuda_temp_49 = (a)[index];
#line 685 "WindowModule.cs"
                            csharp2cuda_temp_48 = mathblocks_maximum(selected, csharp2cuda_temp_49);
                        }
                        else
                        {
#line 687 "WindowModule.cs"
                            float csharp2cuda_temp_50 = (a)[index];
#line 685 "WindowModule.cs"
                            csharp2cuda_temp_48 = mathblocks_minimum(selected, csharp2cuda_temp_50);
                        }
                        (*(csharp2cuda_temp_47) = csharp2cuda_temp_48);
#line 684 "WindowModule.cs"
                        int* csharp2cuda_temp_46 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_46));
                    }
                }
#line 688 "WindowModule.cs"
#line 688 "WindowModule.cs"
                float* csharp2cuda_temp_51 = value;
                (*(csharp2cuda_temp_51) = selected);
#line 689 "WindowModule.cs"
                return true;
            }
#line 691 "WindowModule.cs"
        case 44:
#line 692 "WindowModule.cs"
            return mathblocks_vector_geometric_mean_value(a, count, scratch, value);
#line 693 "WindowModule.cs"
        case 45:
#line 694 "WindowModule.cs"
#line 694 "WindowModule.cs"
            float* csharp2cuda_temp_52 = value;
            (*(csharp2cuda_temp_52) = mathblocks_compensated_absolute_sum(a, count));
#line 695 "WindowModule.cs"
            break;
#line 696 "WindowModule.cs"
        case 46:
#line 697 "WindowModule.cs"
#line 697 "WindowModule.cs"
            float* csharp2cuda_temp_53 = value;
            (*(csharp2cuda_temp_53) = mathblocks_l2_norm(a, count));
#line 698 "WindowModule.cs"
            break;
#line 699 "WindowModule.cs"
        case 47:
        case 48:
#line 701 "WindowModule.cs"
            {
#line 702 "WindowModule.cs"
                float csharp2cuda_temp_54;
#line 702 "WindowModule.cs"
                if (((source) == (47)))
                {
#line 702 "WindowModule.cs"
                    csharp2cuda_temp_54 = 0.5f;
                }
                else
                {
#line 702 "WindowModule.cs"
                    csharp2cuda_temp_54 = (first_parameter)->scalar_value;
                }
#line 702 "WindowModule.cs"
                float probability = csharp2cuda_temp_54;
#line 703 "WindowModule.cs"
#line 703 "WindowModule.cs"
                bool csharp2cuda_temp_55;
#line 703 "WindowModule.cs"
                if (!(((count) <= (0))))
                {
#line 703 "WindowModule.cs"
                    csharp2cuda_temp_55 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 703 "WindowModule.cs"
                    csharp2cuda_temp_55 = true;
                }
#line 703 "WindowModule.cs"
                bool csharp2cuda_temp_56;
#line 703 "WindowModule.cs"
                if (!(csharp2cuda_temp_55))
                {
#line 703 "WindowModule.cs"
                    csharp2cuda_temp_56 = ((probability) < (0.0f));
                }
                else
                {
#line 703 "WindowModule.cs"
                    csharp2cuda_temp_56 = true;
                }
#line 703 "WindowModule.cs"
                bool csharp2cuda_temp_57;
#line 703 "WindowModule.cs"
                if (!(csharp2cuda_temp_56))
                {
#line 703 "WindowModule.cs"
                    csharp2cuda_temp_57 = ((probability) > (1.0f));
                }
                else
                {
#line 703 "WindowModule.cs"
                    csharp2cuda_temp_57 = true;
                }
                if (csharp2cuda_temp_57)
                {
#line 704 "WindowModule.cs"
                    return false;
                }
#line 705 "WindowModule.cs"
#line 705 "WindowModule.cs"
                float* csharp2cuda_temp_58 = value;
#line 705 "WindowModule.cs"
                float csharp2cuda_temp_59 = mathblocks_quantile_values(a, count, scratch, probability);
                (*(csharp2cuda_temp_58) = csharp2cuda_temp_59);
#line 706 "WindowModule.cs"
                break;
            }
#line 708 "WindowModule.cs"
        case 49:
        case 50:
#line 710 "WindowModule.cs"
            return mathblocks_vector_arg_extreme_value(a, count, ((source) == (49)), value);
#line 711 "WindowModule.cs"
        case 51:
#line 712 "WindowModule.cs"
#line 712 "WindowModule.cs"
            float* csharp2cuda_temp_60 = value;
            (*(csharp2cuda_temp_60) = mathblocks_vector_rank_at(a, count, csharp2cuda_i32_sub(count, 1)));
#line 713 "WindowModule.cs"
            return true;
#line 714 "WindowModule.cs"
        case 52:
#line 715 "WindowModule.cs"
            return mathblocks_window_standardize_last(a, count, value);
#line 716 "WindowModule.cs"
        default:
#line 717 "WindowModule.cs"
            return false;
    }
#line 719 "WindowModule.cs"
#line 719 "WindowModule.cs"
    float csharp2cuda_temp_61 = *(value);
    return isfinite(csharp2cuda_temp_61);
}