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

#line 1088 "WindowModule.cs"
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

#line 1398 "WindowModule.cs"
__device__ void mathblocks_window_clear_owned(
    const float* a,
    int first_row,
    int last_row,
    MathBlockSlot* output);

#line 1638 "WindowModule.cs"
__device__ void mathblocks_window_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 263 "WindowModule.cs"
__device__ bool mathblocks_window_distance_correlation(
    const float* left_values,
    const float* right_values,
    int count,
    float* row_means,
    float* value);

#line 238 "WindowModule.cs"
__device__ float mathblocks_window_distance_row_means(
    const float* values,
    int count,
    float* row_means);

#line 1044 "WindowModule.cs"
__device__ void mathblocks_window_divide_by_integer(float h, float l, int width, float* qh, float* ql);

#line 791 "WindowModule.cs"
__device__ void mathblocks_window_exact_add(long long* accumulator, float value, int shift, bool subtract);

#line 834 "WindowModule.cs"
__device__ void mathblocks_window_exact_add_square(long long* accumulator, float value, bool subtract);

#line 732 "WindowModule.cs"
__device__ int mathblocks_window_exact_add_to(long long* target, float value, int shift, bool subtract);

#line 895 "WindowModule.cs"
__device__ bool mathblocks_window_exact_any_below(const long long* value, int lowest, int position);

#line 881 "WindowModule.cs"
__device__ long long mathblocks_window_exact_bits(const long long* value, int position, int count);

#line 770 "WindowModule.cs"
__device__ long long mathblocks_window_exact_carry(long long* target, int first, int last);

#line 721 "WindowModule.cs"
__device__ void mathblocks_window_exact_clear(long long* accumulator);

#line 861 "WindowModule.cs"
__device__ int mathblocks_window_exact_load(long long* accumulator, bool* negative);

#line 784 "WindowModule.cs"
__device__ void mathblocks_window_exact_negate(long long* target, int first, int last);

#line 947 "WindowModule.cs"
__device__ void mathblocks_window_exact_read_pair(long long* accumulator, float* high, float* low, bool* zero);

#line 988 "WindowModule.cs"
__device__ float mathblocks_window_exact_read_quotient(long long* accumulator, int divisor);

#line 911 "WindowModule.cs"
__device__ float mathblocks_window_exact_round(const long long* value, int lowest, int top, bool sticky);

#line 1025 "WindowModule.cs"
__device__ void mathblocks_window_fast_two_sum(float a, float b, float* s, float* e);

#line 302 "WindowModule.cs"
__device__ void mathblocks_window_heap_sift(float* values, int root, int end);

#line 322 "WindowModule.cs"
__device__ void mathblocks_window_heap_sort(float* values, int count);

#line 1078 "WindowModule.cs"
__device__ bool mathblocks_window_in_range(float value, float largest);

#line 1379 "WindowModule.cs"
__device__ long long mathblocks_window_masked_scratch_count(int index, int width);

#line 1274 "WindowModule.cs"
__device__ int mathblocks_window_masked_source(int index);

#line 715 "WindowModule.cs"
__device__ float mathblocks_window_power_of_two(int exponent);

#line 1258 "WindowModule.cs"
__device__ void mathblocks_window_publish(MathBlockSlot* output, bool valid, int count, int thread);

#line 370 "WindowModule.cs"
__device__ void mathblocks_window_ranks(
    const float* a,
    const float* b,
    int count,
    float* scratch);

#line 1422 "WindowModule.cs"
__device__ void mathblocks_window_run(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int thread,
    int threads,
    int scratch_capacity,
    int phase);

#line 203 "WindowModule.cs"
__device__ long long mathblocks_window_scratch_count(int source, int width);

#line 419 "WindowModule.cs"
__device__ float mathblocks_window_scratch_median(float* scratch, int count);

#line 178 "WindowModule.cs"
__device__ int mathblocks_window_series_count(int source);

#line 338 "WindowModule.cs"
__device__ float mathblocks_window_sorted_rank(const float* sorted, int count, float value);

#line 1197 "WindowModule.cs"
__device__ void mathblocks_window_sorted_rows(
    const float* x,
    int width,
    float probability,
    int first_row,
    int last_row,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    float* sorted);

#line 145 "WindowModule.cs"
__device__ int mathblocks_window_source_arity(int source);

#line 810 "WindowModule.cs"
__device__ void mathblocks_window_split(float a, float* high, float* low);

#line 1033 "WindowModule.cs"
__device__ void mathblocks_window_square(float h, float l, float* sh, float* sl);

#line 428 "WindowModule.cs"
__device__ bool mathblocks_window_standardize_last(
    const float* values,
    int count,
    float* value);

#line 1057 "WindowModule.cs"
__device__ float mathblocks_window_subtract_rounded(float ah, float al, float bh, float bl);

#line 819 "WindowModule.cs"
__device__ void mathblocks_window_two_product(float a, float b, float* p, float* e);

#line 1016 "WindowModule.cs"
__device__ void mathblocks_window_two_sum(float a, float b, float* s, float* e);

#line 461 "WindowModule.cs"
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

#line 1088 "WindowModule.cs"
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
#line 1100 "WindowModule.cs"
{
#line 1101 "WindowModule.cs"
    bool variance = ((source) >= (55));
#line 1102 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 1102 "WindowModule.cs"
    if (!(((source) == (56))))
    {
#line 1102 "WindowModule.cs"
        csharp2cuda_temp_0 = ((source) == (58));
    }
    else
    {
#line 1102 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 1102 "WindowModule.cs"
    bool sample = csharp2cuda_temp_0;
#line 1103 "WindowModule.cs"
    bool deviation = ((source) >= (57));
#line 1104 "WindowModule.cs"
    long long* first = scratch;
#line 1105 "WindowModule.cs"
    long long* second = csharp2cuda_pointer_add(scratch, 59);
#line 1106 "WindowModule.cs"
    mathblocks_window_exact_clear(first);
#line 1107 "WindowModule.cs"
    if (variance)
    {
#line 1108 "WindowModule.cs"
        mathblocks_window_exact_clear(second);
    }
#line 1109 "WindowModule.cs"
    float csharp2cuda_temp_1;
#line 1109 "WindowModule.cs"
    if (sample)
    {
#line 1109 "WindowModule.cs"
        csharp2cuda_temp_1 = __fsub_rn(((float)(width)), 1.0f);
    }
    else
    {
#line 1109 "WindowModule.cs"
        csharp2cuda_temp_1 = ((float)(width));
    }
#line 1109 "WindowModule.cs"
    float divisor = csharp2cuda_temp_1;
#line 1110 "WindowModule.cs"
    int csharp2cuda_temp_2;
#line 1110 "WindowModule.cs"
    if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1)) < (0)))
    {
#line 1110 "WindowModule.cs"
        csharp2cuda_temp_2 = 0;
    }
    else
    {
#line 1110 "WindowModule.cs"
        csharp2cuda_temp_2 = csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1);
    }
#line 1110 "WindowModule.cs"
    int begin = csharp2cuda_temp_2;
#line 1111 "WindowModule.cs"
    int changes = 0;
#line 1112 "WindowModule.cs"
    {
#line 1112 "WindowModule.cs"
        int row = begin;
        while (true)
        {
            if (!(((row) < (last_row))))
                break;
#line 1113 "WindowModule.cs"
            {
#line 1114 "WindowModule.cs"
#line 1114 "WindowModule.cs"
                float csharp2cuda_temp_4 = (x)[row];
                mathblocks_window_exact_add(first, csharp2cuda_temp_4, 0, false);
#line 1115 "WindowModule.cs"
                if (variance)
#line 1116 "WindowModule.cs"
                {
#line 1117 "WindowModule.cs"
#line 1117 "WindowModule.cs"
                    float csharp2cuda_temp_5 = (x)[row];
                    mathblocks_window_exact_add_square(second, csharp2cuda_temp_5, false);
#line 1118 "WindowModule.cs"
#line 1118 "WindowModule.cs"
                    bool csharp2cuda_temp_6;
#line 1118 "WindowModule.cs"
                    if (((row) > (begin)))
                    {
#line 1118 "WindowModule.cs"
                        float csharp2cuda_temp_7 = (x)[row];
#line 1118 "WindowModule.cs"
                        float csharp2cuda_temp_8 = (x)[csharp2cuda_i32_sub(row, 1)];
#line 1118 "WindowModule.cs"
                        csharp2cuda_temp_6 = ((csharp2cuda_temp_7) != (csharp2cuda_temp_8));
                    }
                    else
                    {
#line 1118 "WindowModule.cs"
                        csharp2cuda_temp_6 = false;
                    }
                    if (csharp2cuda_temp_6)
                    {
#line 1119 "WindowModule.cs"
#line 1119 "WindowModule.cs"
                        int* csharp2cuda_temp_9 = &(changes);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
                    }
                }
#line 1121 "WindowModule.cs"
                if (((csharp2cuda_i32_sub(row, width)) >= (begin)))
#line 1122 "WindowModule.cs"
                {
#line 1123 "WindowModule.cs"
#line 1123 "WindowModule.cs"
                    float csharp2cuda_temp_10 = (x)[csharp2cuda_i32_sub(row, width)];
                    mathblocks_window_exact_add(first, csharp2cuda_temp_10, 0, true);
#line 1124 "WindowModule.cs"
                    if (variance)
#line 1125 "WindowModule.cs"
                    {
#line 1126 "WindowModule.cs"
#line 1126 "WindowModule.cs"
                        float csharp2cuda_temp_11 = (x)[csharp2cuda_i32_sub(row, width)];
                        mathblocks_window_exact_add_square(second, csharp2cuda_temp_11, true);
#line 1127 "WindowModule.cs"
#line 1127 "WindowModule.cs"
                        float csharp2cuda_temp_12 = (x)[csharp2cuda_i32_add(csharp2cuda_i32_sub(row, width), 1)];
#line 1127 "WindowModule.cs"
                        float csharp2cuda_temp_13 = (x)[csharp2cuda_i32_sub(row, width)];
                        if (((csharp2cuda_temp_12) != (csharp2cuda_temp_13)))
                        {
#line 1128 "WindowModule.cs"
#line 1128 "WindowModule.cs"
                            int* csharp2cuda_temp_14 = &(changes);
                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_14));
                        }
                    }
                }
#line 1131 "WindowModule.cs"
                if (((row) < (first_row)))
                {
#line 1132 "WindowModule.cs"
                    goto csharp2cuda_for_continue_0;
                }
#line 1133 "WindowModule.cs"
                bool computed = false;
#line 1134 "WindowModule.cs"
                float value = 0.0f;
#line 1135 "WindowModule.cs"
                if (((row) >= (csharp2cuda_i32_sub(width, 1))))
#line 1136 "WindowModule.cs"
                {
#line 1137 "WindowModule.cs"
                    if ((!(variance)))
#line 1138 "WindowModule.cs"
                    {
#line 1139 "WindowModule.cs"
                        float low = 0.0f;
#line 1140 "WindowModule.cs"
                        bool zero = true;
#line 1141 "WindowModule.cs"
                        if (((source) == (54)))
                        {
#line 1142 "WindowModule.cs"
#line 1142 "WindowModule.cs"
                            float* csharp2cuda_temp_15 = &(value);
#line 1142 "WindowModule.cs"
                            float csharp2cuda_temp_16 = mathblocks_window_exact_read_quotient(first, width);
                            (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
                        }
                        else
                        {
#line 1144 "WindowModule.cs"
#line 1144 "WindowModule.cs"
                            float* csharp2cuda_temp_17 = &(value);
#line 1144 "WindowModule.cs"
                            float* csharp2cuda_temp_18 = &(low);
#line 1144 "WindowModule.cs"
                            bool* csharp2cuda_temp_19 = &(zero);
                            mathblocks_window_exact_read_pair(first, csharp2cuda_temp_17, csharp2cuda_temp_18, csharp2cuda_temp_19);
                        }
#line 1145 "WindowModule.cs"
#line 1145 "WindowModule.cs"
                        bool* csharp2cuda_temp_20 = &(computed);
                        (*(csharp2cuda_temp_20) = isfinite(value));
                    }
                    else
#line 1148 "WindowModule.cs"
                    {
#line 1149 "WindowModule.cs"
                        float moment = 0.0f;
#line 1150 "WindowModule.cs"
                        bool in_range = true;
#line 1151 "WindowModule.cs"
                        if (((changes) != (0)))
#line 1152 "WindowModule.cs"
                        {
#line 1153 "WindowModule.cs"
                            float s1h = 0.0f;
#line 1154 "WindowModule.cs"
                            float s1l = 0.0f;
#line 1155 "WindowModule.cs"
                            float s2h = 0.0f;
#line 1156 "WindowModule.cs"
                            float s2l = 0.0f;
#line 1157 "WindowModule.cs"
                            float qh = 0.0f;
#line 1158 "WindowModule.cs"
                            float ql = 0.0f;
#line 1159 "WindowModule.cs"
                            float rh = 0.0f;
#line 1160 "WindowModule.cs"
                            float rl = 0.0f;
#line 1161 "WindowModule.cs"
                            bool s1_zero = true;
#line 1162 "WindowModule.cs"
                            bool s2_zero = true;
#line 1163 "WindowModule.cs"
#line 1163 "WindowModule.cs"
                            float* csharp2cuda_temp_21 = &(s1h);
#line 1163 "WindowModule.cs"
                            float* csharp2cuda_temp_22 = &(s1l);
#line 1163 "WindowModule.cs"
                            bool* csharp2cuda_temp_23 = &(s1_zero);
                            mathblocks_window_exact_read_pair(first, csharp2cuda_temp_21, csharp2cuda_temp_22, csharp2cuda_temp_23);
#line 1164 "WindowModule.cs"
#line 1164 "WindowModule.cs"
                            float* csharp2cuda_temp_24 = &(s2h);
#line 1164 "WindowModule.cs"
                            float* csharp2cuda_temp_25 = &(s2l);
#line 1164 "WindowModule.cs"
                            bool* csharp2cuda_temp_26 = &(s2_zero);
                            mathblocks_window_exact_read_pair(second, csharp2cuda_temp_24, csharp2cuda_temp_25, csharp2cuda_temp_26);
#line 1165 "WindowModule.cs"
#line 1165 "WindowModule.cs"
                            float* csharp2cuda_temp_27 = &(qh);
#line 1165 "WindowModule.cs"
                            float* csharp2cuda_temp_28 = &(ql);
                            mathblocks_window_square(s1h, s1l, csharp2cuda_temp_27, csharp2cuda_temp_28);
#line 1166 "WindowModule.cs"
#line 1166 "WindowModule.cs"
                            float* csharp2cuda_temp_29 = &(rh);
#line 1166 "WindowModule.cs"
                            float* csharp2cuda_temp_30 = &(rl);
                            mathblocks_window_divide_by_integer(qh, ql, width, csharp2cuda_temp_29, csharp2cuda_temp_30);
#line 1167 "WindowModule.cs"
#line 1167 "WindowModule.cs"
                            float* csharp2cuda_temp_31 = &(moment);
#line 1167 "WindowModule.cs"
                            float csharp2cuda_temp_32 = mathblocks_window_subtract_rounded(s2h, s2l, rh, rl);
                            (*(csharp2cuda_temp_31) = csharp2cuda_temp_32);
#line 1168 "WindowModule.cs"
                            float largest = __int_as_float(2139095039);
#line 1169 "WindowModule.cs"
#line 1169 "WindowModule.cs"
                            bool csharp2cuda_temp_33;
#line 1169 "WindowModule.cs"
                            if (!((!(mathblocks_window_in_range(s2h, largest)))))
                            {
#line 1169 "WindowModule.cs"
                                csharp2cuda_temp_33 = (!(mathblocks_window_in_range(qh, largest)));
                            }
                            else
                            {
#line 1169 "WindowModule.cs"
                                csharp2cuda_temp_33 = true;
                            }
#line 1169 "WindowModule.cs"
                            bool csharp2cuda_temp_34;
#line 1169 "WindowModule.cs"
                            if (!(csharp2cuda_temp_33))
                            {
#line 1169 "WindowModule.cs"
                                csharp2cuda_temp_34 = (!(mathblocks_window_in_range(rh, mathblocks_window_power_of_two(115))));
                            }
                            else
                            {
#line 1169 "WindowModule.cs"
                                csharp2cuda_temp_34 = true;
                            }
#line 1169 "WindowModule.cs"
                            bool csharp2cuda_temp_35;
#line 1169 "WindowModule.cs"
                            if (!(csharp2cuda_temp_34))
                            {
#line 1172 "WindowModule.cs"
                                bool csharp2cuda_temp_36;
#line 1172 "WindowModule.cs"
                                if (((s2h) == (0.0f)))
                                {
#line 1172 "WindowModule.cs"
                                    csharp2cuda_temp_36 = (!(s2_zero));
                                }
                                else
                                {
#line 1172 "WindowModule.cs"
                                    csharp2cuda_temp_36 = false;
                                }
#line 1169 "WindowModule.cs"
                                csharp2cuda_temp_35 = csharp2cuda_temp_36;
                            }
                            else
                            {
#line 1169 "WindowModule.cs"
                                csharp2cuda_temp_35 = true;
                            }
#line 1169 "WindowModule.cs"
                            bool csharp2cuda_temp_37;
#line 1169 "WindowModule.cs"
                            if (!(csharp2cuda_temp_35))
                            {
#line 1172 "WindowModule.cs"
                                bool csharp2cuda_temp_38;
#line 1172 "WindowModule.cs"
                                if (((qh) == (0.0f)))
                                {
#line 1172 "WindowModule.cs"
                                    csharp2cuda_temp_38 = ((s1h) != (0.0f));
                                }
                                else
                                {
#line 1172 "WindowModule.cs"
                                    csharp2cuda_temp_38 = false;
                                }
#line 1169 "WindowModule.cs"
                                csharp2cuda_temp_37 = csharp2cuda_temp_38;
                            }
                            else
                            {
#line 1169 "WindowModule.cs"
                                csharp2cuda_temp_37 = true;
                            }
#line 1169 "WindowModule.cs"
                            bool csharp2cuda_temp_39;
#line 1169 "WindowModule.cs"
                            if (!(csharp2cuda_temp_37))
                            {
#line 1173 "WindowModule.cs"
                                bool csharp2cuda_temp_40;
#line 1173 "WindowModule.cs"
                                if (((moment) > (0.0f)))
                                {
#line 1173 "WindowModule.cs"
                                    csharp2cuda_temp_40 = ((moment) < (mathblocks_window_power_of_two(csharp2cuda_i32_neg(101))));
                                }
                                else
                                {
#line 1173 "WindowModule.cs"
                                    csharp2cuda_temp_40 = false;
                                }
#line 1169 "WindowModule.cs"
                                csharp2cuda_temp_39 = csharp2cuda_temp_40;
                            }
                            else
                            {
#line 1169 "WindowModule.cs"
                                csharp2cuda_temp_39 = true;
                            }
                            if (csharp2cuda_temp_39)
                            {
#line 1174 "WindowModule.cs"
#line 1174 "WindowModule.cs"
                                bool* csharp2cuda_temp_41 = &(in_range);
                                (*(csharp2cuda_temp_41) = false);
                            }
                            else
                            {
#line 1175 "WindowModule.cs"
                                if (((moment) <= (0.0f)))
                                {
#line 1176 "WindowModule.cs"
#line 1176 "WindowModule.cs"
                                    float* csharp2cuda_temp_42 = &(moment);
                                    (*(csharp2cuda_temp_42) = 0.0f);
                                }
                            }
                        }
#line 1178 "WindowModule.cs"
#line 1178 "WindowModule.cs"
                        float* csharp2cuda_temp_43 = &(value);
#line 1178 "WindowModule.cs"
                        float csharp2cuda_temp_44 = __fdiv_rn(moment, divisor);
                        (*(csharp2cuda_temp_43) = csharp2cuda_temp_44);
#line 1179 "WindowModule.cs"
                        if (deviation)
                        {
#line 1180 "WindowModule.cs"
#line 1180 "WindowModule.cs"
                            float* csharp2cuda_temp_45 = &(value);
                            (*(csharp2cuda_temp_45) = mathblocks_square_root(value));
                        }
#line 1181 "WindowModule.cs"
#line 1181 "WindowModule.cs"
                        bool* csharp2cuda_temp_46 = &(computed);
#line 1181 "WindowModule.cs"
                        bool csharp2cuda_temp_47;
#line 1181 "WindowModule.cs"
                        if (in_range)
                        {
#line 1181 "WindowModule.cs"
                            csharp2cuda_temp_47 = isfinite(value);
                        }
                        else
                        {
#line 1181 "WindowModule.cs"
                            csharp2cuda_temp_47 = false;
                        }
                        (*(csharp2cuda_temp_46) = csharp2cuda_temp_47);
                    }
                }
#line 1184 "WindowModule.cs"
                if (sibling)
                {
#line 1185 "WindowModule.cs"
#line 1185 "WindowModule.cs"
                    int* csharp2cuda_temp_48 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_48) = computed);
                }
                else
                {
#line 1187 "WindowModule.cs"
#line 1187 "WindowModule.cs"
                    float* csharp2cuda_temp_49 = &((result)[row]);
#line 1187 "WindowModule.cs"
                    float csharp2cuda_temp_50;
#line 1187 "WindowModule.cs"
                    if (computed)
                    {
#line 1187 "WindowModule.cs"
                        csharp2cuda_temp_50 = value;
                    }
                    else
                    {
#line 1187 "WindowModule.cs"
                        csharp2cuda_temp_50 = fill;
                    }
                    (*(csharp2cuda_temp_49) = csharp2cuda_temp_50);
                }
            }
            csharp2cuda_for_continue_0:
#line 1112 "WindowModule.cs"
            int* csharp2cuda_temp_3 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
        }
    }
}

#line 1398 "WindowModule.cs"
__device__ void mathblocks_window_clear_owned(
    const float* a,
    int first_row,
    int last_row,
    MathBlockSlot* output)
#line 1404 "WindowModule.cs"
{
#line 1405 "WindowModule.cs"
    bool finite = true;
#line 1406 "WindowModule.cs"
    {
#line 1406 "WindowModule.cs"
        int row = first_row;
        while (true)
        {
            if (!(((row) < (last_row))))
                break;
#line 1407 "WindowModule.cs"
#line 1407 "WindowModule.cs"
            bool* csharp2cuda_temp_1 = &(finite);
#line 1407 "WindowModule.cs"
            bool csharp2cuda_temp_2;
#line 1407 "WindowModule.cs"
            if (finite)
            {
#line 1407 "WindowModule.cs"
                float csharp2cuda_temp_3 = (a)[row];
#line 1407 "WindowModule.cs"
                csharp2cuda_temp_2 = isfinite(csharp2cuda_temp_3);
            }
            else
            {
#line 1407 "WindowModule.cs"
                csharp2cuda_temp_2 = false;
            }
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 1406 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 1408 "WindowModule.cs"
    if ((!(finite)))
    {
#line 1409 "WindowModule.cs"
        atomicExch(&((output)->valid), 0);
    }
}

#line 1638 "WindowModule.cs"
__device__ void mathblocks_window_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 1644 "WindowModule.cs"
{
#line 1645 "WindowModule.cs"
    mathblocks_window_run(opcode, inputs, input_count, output, threadIdx.x, blockDim.x, csharp2cuda_i32_neg(1), 0);
}

#line 263 "WindowModule.cs"
__device__ bool mathblocks_window_distance_correlation(
    const float* left_values,
    const float* right_values,
    int count,
    float* row_means,
    float* value)
#line 270 "WindowModule.cs"
{
#line 271 "WindowModule.cs"
    if (((count) <= (0)))
    {
#line 272 "WindowModule.cs"
        return false;
    }
#line 273 "WindowModule.cs"
    float* left_means = row_means;
#line 274 "WindowModule.cs"
    float* right_means = csharp2cuda_pointer_add(row_means, count);
#line 275 "WindowModule.cs"
    float left_total = mathblocks_window_distance_row_means(left_values, count, left_means);
#line 276 "WindowModule.cs"
    float right_total = mathblocks_window_distance_row_means(right_values, count, right_means);
#line 277 "WindowModule.cs"
    float covariance_square = 0.0f;
#line 278 "WindowModule.cs"
    float left_variance_square = 0.0f;
#line 279 "WindowModule.cs"
    float right_variance_square = 0.0f;
#line 280 "WindowModule.cs"
    {
#line 280 "WindowModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 281 "WindowModule.cs"
            {
#line 282 "WindowModule.cs"
                {
#line 282 "WindowModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (count))))
                            break;
#line 283 "WindowModule.cs"
                        {
#line 284 "WindowModule.cs"
                            float csharp2cuda_temp_2 = (left_values)[row];
#line 284 "WindowModule.cs"
                            float csharp2cuda_temp_3 = (left_values)[column];
#line 285 "WindowModule.cs"
                            float csharp2cuda_temp_4 = (left_means)[row];
#line 285 "WindowModule.cs"
                            float csharp2cuda_temp_5 = (left_means)[column];
#line 284 "WindowModule.cs"
                            float left = __fsub_rn(fabsf(__fsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3)), __fsub_rn(__fadd_rn(csharp2cuda_temp_4, csharp2cuda_temp_5), left_total));
#line 286 "WindowModule.cs"
                            float csharp2cuda_temp_6 = (right_values)[row];
#line 286 "WindowModule.cs"
                            float csharp2cuda_temp_7 = (right_values)[column];
#line 287 "WindowModule.cs"
                            float csharp2cuda_temp_8 = (right_means)[row];
#line 287 "WindowModule.cs"
                            float csharp2cuda_temp_9 = (right_means)[column];
#line 286 "WindowModule.cs"
                            float right = __fsub_rn(fabsf(__fsub_rn(csharp2cuda_temp_6, csharp2cuda_temp_7)), __fsub_rn(__fadd_rn(csharp2cuda_temp_8, csharp2cuda_temp_9), right_total));
#line 288 "WindowModule.cs"
#line 288 "WindowModule.cs"
                            float* csharp2cuda_temp_10 = &(covariance_square);
#line 288 "WindowModule.cs"
                            float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                            (*(csharp2cuda_temp_10) = __fadd_rn(csharp2cuda_temp_11, __fmul_rn(left, right)));
#line 289 "WindowModule.cs"
#line 289 "WindowModule.cs"
                            float* csharp2cuda_temp_12 = &(left_variance_square);
#line 289 "WindowModule.cs"
                            float csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
                            (*(csharp2cuda_temp_12) = __fadd_rn(csharp2cuda_temp_13, __fmul_rn(left, left)));
#line 290 "WindowModule.cs"
#line 290 "WindowModule.cs"
                            float* csharp2cuda_temp_14 = &(right_variance_square);
#line 290 "WindowModule.cs"
                            float csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
                            (*(csharp2cuda_temp_14) = __fadd_rn(csharp2cuda_temp_15, __fmul_rn(right, right)));
                        }
#line 282 "WindowModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
            }
#line 280 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 293 "WindowModule.cs"
#line 293 "WindowModule.cs"
    float* csharp2cuda_temp_16 = &(covariance_square);
#line 293 "WindowModule.cs"
    float csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
    (*(csharp2cuda_temp_16) = __fdiv_rn(csharp2cuda_temp_17, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 294 "WindowModule.cs"
#line 294 "WindowModule.cs"
    float* csharp2cuda_temp_18 = &(left_variance_square);
#line 294 "WindowModule.cs"
    float csharp2cuda_temp_19 = *(csharp2cuda_temp_18);
    (*(csharp2cuda_temp_18) = __fdiv_rn(csharp2cuda_temp_19, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 295 "WindowModule.cs"
#line 295 "WindowModule.cs"
    float* csharp2cuda_temp_20 = &(right_variance_square);
#line 295 "WindowModule.cs"
    float csharp2cuda_temp_21 = *(csharp2cuda_temp_20);
    (*(csharp2cuda_temp_20) = __fdiv_rn(csharp2cuda_temp_21, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 296 "WindowModule.cs"
#line 296 "WindowModule.cs"
    float* csharp2cuda_temp_22 = value;
    (*(csharp2cuda_temp_22) = mathblocks_statistics_distance_correlation_value(covariance_square, left_variance_square, right_variance_square));
#line 298 "WindowModule.cs"
#line 298 "WindowModule.cs"
    float csharp2cuda_temp_23 = *(value);
    return isfinite(csharp2cuda_temp_23);
}

#line 238 "WindowModule.cs"
__device__ float mathblocks_window_distance_row_means(
    const float* values,
    int count,
    float* row_means)
#line 243 "WindowModule.cs"
{
#line 244 "WindowModule.cs"
    float total_mean = 0.0f;
#line 245 "WindowModule.cs"
    {
#line 245 "WindowModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 246 "WindowModule.cs"
            {
#line 247 "WindowModule.cs"
#line 247 "WindowModule.cs"
                float* csharp2cuda_temp_1 = &((row_means)[row]);
                (*(csharp2cuda_temp_1) = 0.0f);
#line 248 "WindowModule.cs"
                {
#line 248 "WindowModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (count))))
                            break;
#line 249 "WindowModule.cs"
                        {
#line 250 "WindowModule.cs"
                            float csharp2cuda_temp_3 = (values)[row];
#line 250 "WindowModule.cs"
                            float csharp2cuda_temp_4 = (values)[column];
#line 250 "WindowModule.cs"
                            float distance = fabsf(__fsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 251 "WindowModule.cs"
#line 251 "WindowModule.cs"
                            float* csharp2cuda_temp_5 = &((row_means)[row]);
#line 251 "WindowModule.cs"
                            float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
                            (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, distance));
#line 252 "WindowModule.cs"
#line 252 "WindowModule.cs"
                            float* csharp2cuda_temp_7 = &(total_mean);
#line 252 "WindowModule.cs"
                            float csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
                            (*(csharp2cuda_temp_7) = __fadd_rn(csharp2cuda_temp_8, distance));
                        }
#line 248 "WindowModule.cs"
                        int* csharp2cuda_temp_2 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                    }
                }
#line 254 "WindowModule.cs"
#line 254 "WindowModule.cs"
                float* csharp2cuda_temp_9 = &((row_means)[row]);
#line 254 "WindowModule.cs"
                float csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
                (*(csharp2cuda_temp_9) = __fdiv_rn(csharp2cuda_temp_10, ((float)(count))));
            }
#line 245 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 256 "WindowModule.cs"
#line 256 "WindowModule.cs"
    float* csharp2cuda_temp_11 = &(total_mean);
#line 256 "WindowModule.cs"
    float csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
    (*(csharp2cuda_temp_11) = __fdiv_rn(csharp2cuda_temp_12, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 257 "WindowModule.cs"
    return total_mean;
}

#line 1044 "WindowModule.cs"
__device__ void mathblocks_window_divide_by_integer(float h, float l, int width, float* qh, float* ql)
#line 1046 "WindowModule.cs"
{
#line 1047 "WindowModule.cs"
    float divisor = ((float)(width));
#line 1048 "WindowModule.cs"
    float high = __fdiv_rn(h, divisor);
#line 1049 "WindowModule.cs"
    float p = 0.0f;
#line 1050 "WindowModule.cs"
    float e = 0.0f;
#line 1051 "WindowModule.cs"
#line 1051 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &(p);
#line 1051 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(e);
    mathblocks_window_two_product(high, divisor, csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 1052 "WindowModule.cs"
    float low = __fdiv_rn(__fadd_rn(__fsub_rn(__fsub_rn(h, p), e), l), divisor);
#line 1053 "WindowModule.cs"
    mathblocks_window_fast_two_sum(high, low, qh, ql);
}

#line 791 "WindowModule.cs"
__device__ void mathblocks_window_exact_add(long long* accumulator, float value, int shift, bool subtract)
#line 793 "WindowModule.cs"
{
#line 794 "WindowModule.cs"
    if (((value) == (0.0f)))
    {
#line 795 "WindowModule.cs"
        return;
    }
#line 796 "WindowModule.cs"
    int index = mathblocks_window_exact_add_to(accumulator, value, shift, subtract);
#line 797 "WindowModule.cs"
#line 797 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (accumulator)[56];
    if (((((long long)(index))) < (csharp2cuda_temp_0)))
    {
#line 798 "WindowModule.cs"
#line 798 "WindowModule.cs"
        long long* csharp2cuda_temp_1 = &((accumulator)[56]);
        (*(csharp2cuda_temp_1) = ((long long)(index)));
    }
#line 799 "WindowModule.cs"
#line 799 "WindowModule.cs"
    long long csharp2cuda_temp_2 = (accumulator)[57];
    if (((((long long)(csharp2cuda_i32_add(index, 1)))) > (csharp2cuda_temp_2)))
    {
#line 800 "WindowModule.cs"
#line 800 "WindowModule.cs"
        long long* csharp2cuda_temp_3 = &((accumulator)[57]);
        (*(csharp2cuda_temp_3) = ((long long)(csharp2cuda_i32_add(index, 1))));
    }
#line 801 "WindowModule.cs"
#line 801 "WindowModule.cs"
    long long* csharp2cuda_temp_4 = &((accumulator)[58]);
#line 801 "WindowModule.cs"
    long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
    (*(csharp2cuda_temp_4) = csharp2cuda_i64_add(csharp2cuda_temp_5, 1LL));
#line 802 "WindowModule.cs"
#line 802 "WindowModule.cs"
    long long csharp2cuda_temp_6 = (accumulator)[58];
    if (((csharp2cuda_temp_6) == (134217728LL)))
#line 803 "WindowModule.cs"
    {
#line 804 "WindowModule.cs"
#line 804 "WindowModule.cs"
        long long csharp2cuda_temp_7 = (accumulator)[56];
#line 804 "WindowModule.cs"
        long long csharp2cuda_temp_8 = (accumulator)[57];
        mathblocks_window_exact_carry(accumulator, csharp2cuda_i32_from_bits(csharp2cuda_temp_7), csharp2cuda_i32_from_bits(csharp2cuda_temp_8));
#line 805 "WindowModule.cs"
#line 805 "WindowModule.cs"
        long long* csharp2cuda_temp_9 = &((accumulator)[57]);
#line 805 "WindowModule.cs"
        long long csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
        (*(csharp2cuda_temp_9) = csharp2cuda_i64_add(csharp2cuda_temp_10, 1LL));
#line 806 "WindowModule.cs"
#line 806 "WindowModule.cs"
        long long* csharp2cuda_temp_11 = &((accumulator)[58]);
        (*(csharp2cuda_temp_11) = 0LL);
    }
}

#line 834 "WindowModule.cs"
__device__ void mathblocks_window_exact_add_square(long long* accumulator, float value, bool subtract)
#line 836 "WindowModule.cs"
{
#line 837 "WindowModule.cs"
    if (((value) == (0.0f)))
    {
#line 838 "WindowModule.cs"
        return;
    }
#line 839 "WindowModule.cs"
    float magnitude = fabsf(value);
#line 840 "WindowModule.cs"
    float scaled = value;
#line 841 "WindowModule.cs"
    int shift = 0;
#line 842 "WindowModule.cs"
    if (((magnitude) < (mathblocks_window_power_of_two(csharp2cuda_i32_neg(40)))))
#line 843 "WindowModule.cs"
    {
#line 844 "WindowModule.cs"
#line 844 "WindowModule.cs"
        float* csharp2cuda_temp_0 = &(scaled);
        (*(csharp2cuda_temp_0) = __fmul_rn(value, mathblocks_window_power_of_two(90)));
#line 845 "WindowModule.cs"
#line 845 "WindowModule.cs"
        int* csharp2cuda_temp_1 = &(shift);
        (*(csharp2cuda_temp_1) = csharp2cuda_i32_neg(180));
    }
    else
    {
#line 847 "WindowModule.cs"
        if (((magnitude) > (mathblocks_window_power_of_two(40))))
#line 848 "WindowModule.cs"
        {
#line 849 "WindowModule.cs"
#line 849 "WindowModule.cs"
            float* csharp2cuda_temp_2 = &(scaled);
            (*(csharp2cuda_temp_2) = __fmul_rn(value, mathblocks_window_power_of_two(csharp2cuda_i32_neg(70))));
#line 850 "WindowModule.cs"
#line 850 "WindowModule.cs"
            int* csharp2cuda_temp_3 = &(shift);
            (*(csharp2cuda_temp_3) = 140);
        }
    }
#line 852 "WindowModule.cs"
    float product = 0.0f;
#line 853 "WindowModule.cs"
    float error = 0.0f;
#line 854 "WindowModule.cs"
#line 854 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(product);
#line 854 "WindowModule.cs"
    float* csharp2cuda_temp_5 = &(error);
    mathblocks_window_two_product(scaled, scaled, csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 855 "WindowModule.cs"
    mathblocks_window_exact_add(accumulator, product, shift, subtract);
#line 856 "WindowModule.cs"
    mathblocks_window_exact_add(accumulator, error, shift, subtract);
}

#line 732 "WindowModule.cs"
__device__ int mathblocks_window_exact_add_to(long long* target, float value, int shift, bool subtract)
#line 734 "WindowModule.cs"
{
#line 735 "WindowModule.cs"
    int bits = __float_as_int(value);
#line 736 "WindowModule.cs"
    bool negative = ((((bits) < (0))) != (subtract));
#line 737 "WindowModule.cs"
    int biased = csharp2cuda_i32_and(csharp2cuda_i32_shr(bits, 23), 255);
#line 738 "WindowModule.cs"
    long long significand = ((long long)(csharp2cuda_i32_and(bits, 8388607)));
#line 739 "WindowModule.cs"
    int exponent;
#line 740 "WindowModule.cs"
    if (((biased) == (0)))
#line 741 "WindowModule.cs"
    {
#line 742 "WindowModule.cs"
#line 742 "WindowModule.cs"
        int* csharp2cuda_temp_0 = &(exponent);
        (*(csharp2cuda_temp_0) = csharp2cuda_i32_neg(149));
    }
    else
#line 745 "WindowModule.cs"
    {
#line 746 "WindowModule.cs"
#line 746 "WindowModule.cs"
        long long* csharp2cuda_temp_1 = &(significand);
#line 746 "WindowModule.cs"
        long long csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
        (*(csharp2cuda_temp_1) = csharp2cuda_i64_or(csharp2cuda_temp_2, csharp2cuda_i64_shl(1LL, 23)));
#line 747 "WindowModule.cs"
#line 747 "WindowModule.cs"
        int* csharp2cuda_temp_3 = &(exponent);
        (*(csharp2cuda_temp_3) = csharp2cuda_i32_sub(biased, 150));
    }
#line 749 "WindowModule.cs"
    int position = csharp2cuda_i32_add(csharp2cuda_i32_add(exponent, shift), 352);
#line 750 "WindowModule.cs"
    int index = csharp2cuda_i32_shr(position, 5);
#line 751 "WindowModule.cs"
    int offset = csharp2cuda_i32_and(position, 31);
#line 752 "WindowModule.cs"
    long long shifted = csharp2cuda_i64_shl(significand, offset);
#line 753 "WindowModule.cs"
    long long first = csharp2cuda_i64_and(shifted, 4294967295LL);
#line 754 "WindowModule.cs"
    long long second = csharp2cuda_i64_shr(shifted, 32);
#line 755 "WindowModule.cs"
    if (negative)
#line 756 "WindowModule.cs"
    {
#line 757 "WindowModule.cs"
#line 757 "WindowModule.cs"
        long long* csharp2cuda_temp_4 = &((target)[index]);
#line 757 "WindowModule.cs"
        long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
        (*(csharp2cuda_temp_4) = csharp2cuda_i64_sub(csharp2cuda_temp_5, first));
#line 758 "WindowModule.cs"
#line 758 "WindowModule.cs"
        long long* csharp2cuda_temp_6 = &((target)[csharp2cuda_i32_add(index, 1)]);
#line 758 "WindowModule.cs"
        long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
        (*(csharp2cuda_temp_6) = csharp2cuda_i64_sub(csharp2cuda_temp_7, second));
    }
    else
#line 761 "WindowModule.cs"
    {
#line 762 "WindowModule.cs"
#line 762 "WindowModule.cs"
        long long* csharp2cuda_temp_8 = &((target)[index]);
#line 762 "WindowModule.cs"
        long long csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
        (*(csharp2cuda_temp_8) = csharp2cuda_i64_add(csharp2cuda_temp_9, first));
#line 763 "WindowModule.cs"
#line 763 "WindowModule.cs"
        long long* csharp2cuda_temp_10 = &((target)[csharp2cuda_i32_add(index, 1)]);
#line 763 "WindowModule.cs"
        long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
        (*(csharp2cuda_temp_10) = csharp2cuda_i64_add(csharp2cuda_temp_11, second));
    }
#line 765 "WindowModule.cs"
    return index;
}

#line 895 "WindowModule.cs"
__device__ bool mathblocks_window_exact_any_below(const long long* value, int lowest, int position)
#line 897 "WindowModule.cs"
{
#line 898 "WindowModule.cs"
    int relative = csharp2cuda_i32_add(position, 352);
#line 899 "WindowModule.cs"
    int index = csharp2cuda_i32_shr(relative, 5);
#line 900 "WindowModule.cs"
    int offset = csharp2cuda_i32_and(relative, 31);
#line 901 "WindowModule.cs"
#line 901 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (value)[index];
    if (((csharp2cuda_i64_and(csharp2cuda_temp_0, csharp2cuda_i64_sub(csharp2cuda_i64_shl(1LL, offset), 1LL))) != (0LL)))
    {
#line 902 "WindowModule.cs"
        return true;
    }
#line 903 "WindowModule.cs"
    {
#line 903 "WindowModule.cs"
        int chunk = lowest;
        while (true)
        {
            if (!(((chunk) < (index))))
                break;
#line 904 "WindowModule.cs"
#line 904 "WindowModule.cs"
            long long csharp2cuda_temp_2 = (value)[chunk];
            if (((csharp2cuda_temp_2) != (0LL)))
            {
#line 905 "WindowModule.cs"
                return true;
            }
#line 903 "WindowModule.cs"
            int* csharp2cuda_temp_1 = &(chunk);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 906 "WindowModule.cs"
    return false;
}

#line 881 "WindowModule.cs"
__device__ long long mathblocks_window_exact_bits(const long long* value, int position, int count)
#line 883 "WindowModule.cs"
{
#line 884 "WindowModule.cs"
    int relative = csharp2cuda_i32_add(position, 352);
#line 885 "WindowModule.cs"
    int index = csharp2cuda_i32_shr(relative, 5);
#line 886 "WindowModule.cs"
    int offset = csharp2cuda_i32_and(relative, 31);
#line 887 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (value)[index];
#line 887 "WindowModule.cs"
    long long csharp2cuda_temp_1 = (value)[csharp2cuda_i32_add(index, 1)];
#line 887 "WindowModule.cs"
    unsigned long long word = ((((unsigned long long)(csharp2cuda_temp_0))) | (csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_temp_1)), 32)));
#line 888 "WindowModule.cs"
    unsigned long long result = csharp2cuda_u64_shr(word, offset);
#line 889 "WindowModule.cs"
    if (((offset) != (0)))
    {
#line 890 "WindowModule.cs"
#line 890 "WindowModule.cs"
        unsigned long long* csharp2cuda_temp_2 = &(result);
#line 890 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 890 "WindowModule.cs"
        long long csharp2cuda_temp_4 = (value)[csharp2cuda_i32_add(index, 2)];
        (*(csharp2cuda_temp_2) = ((csharp2cuda_temp_3) | (csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_temp_4)), csharp2cuda_i32_sub(64, offset)))));
    }
#line 891 "WindowModule.cs"
    return csharp2cuda_i64_from_bits(((result) & (((csharp2cuda_u64_shl(1ull, count)) - (1ull)))));
}

#line 770 "WindowModule.cs"
__device__ long long mathblocks_window_exact_carry(long long* target, int first, int last)
#line 772 "WindowModule.cs"
{
#line 773 "WindowModule.cs"
    long long carry = 0LL;
#line 774 "WindowModule.cs"
    {
#line 774 "WindowModule.cs"
        int index = first;
        while (true)
        {
            if (!(((index) <= (last))))
                break;
#line 775 "WindowModule.cs"
            {
#line 776 "WindowModule.cs"
                long long csharp2cuda_temp_1 = (target)[index];
#line 776 "WindowModule.cs"
                long long current = csharp2cuda_i64_add(csharp2cuda_temp_1, carry);
#line 777 "WindowModule.cs"
#line 777 "WindowModule.cs"
                long long* csharp2cuda_temp_2 = &(carry);
                (*(csharp2cuda_temp_2) = csharp2cuda_i64_shr(current, 32));
#line 778 "WindowModule.cs"
#line 778 "WindowModule.cs"
                long long* csharp2cuda_temp_3 = &((target)[index]);
                (*(csharp2cuda_temp_3) = csharp2cuda_i64_and(current, 4294967295LL));
            }
#line 774 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 780 "WindowModule.cs"
#line 780 "WindowModule.cs"
    long long* csharp2cuda_temp_4 = &((target)[csharp2cuda_i32_add(last, 1)]);
#line 780 "WindowModule.cs"
    long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
    (*(csharp2cuda_temp_4) = csharp2cuda_i64_add(csharp2cuda_temp_5, carry));
#line 781 "WindowModule.cs"
    return (target)[csharp2cuda_i32_add(last, 1)];
}

#line 721 "WindowModule.cs"
__device__ void mathblocks_window_exact_clear(long long* accumulator)
#line 723 "WindowModule.cs"
{
#line 724 "WindowModule.cs"
    {
#line 724 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (56))))
                break;
#line 725 "WindowModule.cs"
#line 725 "WindowModule.cs"
            long long* csharp2cuda_temp_1 = &((accumulator)[index]);
            (*(csharp2cuda_temp_1) = 0LL);
#line 724 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 726 "WindowModule.cs"
#line 726 "WindowModule.cs"
    long long* csharp2cuda_temp_2 = &((accumulator)[56]);
    (*(csharp2cuda_temp_2) = 28LL);
#line 727 "WindowModule.cs"
#line 727 "WindowModule.cs"
    long long* csharp2cuda_temp_3 = &((accumulator)[57]);
    (*(csharp2cuda_temp_3) = csharp2cuda_i64_neg(1LL));
#line 728 "WindowModule.cs"
#line 728 "WindowModule.cs"
    long long* csharp2cuda_temp_4 = &((accumulator)[58]);
    (*(csharp2cuda_temp_4) = 0LL);
}

#line 861 "WindowModule.cs"
__device__ int mathblocks_window_exact_load(long long* accumulator, bool* negative)
#line 863 "WindowModule.cs"
{
#line 864 "WindowModule.cs"
    long long* scratch = csharp2cuda_pointer_add(accumulator, 28);
#line 865 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (accumulator)[56];
#line 865 "WindowModule.cs"
    int lowest = csharp2cuda_i32_from_bits(csharp2cuda_temp_0);
#line 866 "WindowModule.cs"
    long long csharp2cuda_temp_1 = (accumulator)[57];
#line 866 "WindowModule.cs"
    int highest = csharp2cuda_i32_from_bits(csharp2cuda_temp_1);
#line 867 "WindowModule.cs"
    {
#line 867 "WindowModule.cs"
        int index = lowest;
        while (true)
        {
            if (!(((index) <= (highest))))
                break;
#line 868 "WindowModule.cs"
#line 868 "WindowModule.cs"
            long long* csharp2cuda_temp_3 = &((scratch)[index]);
#line 868 "WindowModule.cs"
            long long csharp2cuda_temp_4 = (accumulator)[index];
            (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 867 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
#line 869 "WindowModule.cs"
    {
#line 869 "WindowModule.cs"
        int index = csharp2cuda_i32_add(highest, 1);
        while (true)
        {
            if (!(((index) <= (csharp2cuda_i32_add(highest, 4)))))
                break;
#line 870 "WindowModule.cs"
#line 870 "WindowModule.cs"
            long long* csharp2cuda_temp_6 = &((scratch)[index]);
            (*(csharp2cuda_temp_6) = 0LL);
#line 869 "WindowModule.cs"
            int* csharp2cuda_temp_5 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
        }
    }
#line 871 "WindowModule.cs"
#line 871 "WindowModule.cs"
    bool* csharp2cuda_temp_7 = negative;
#line 871 "WindowModule.cs"
    long long csharp2cuda_temp_8 = mathblocks_window_exact_carry(scratch, lowest, highest);
    (*(csharp2cuda_temp_7) = ((csharp2cuda_temp_8) < (0LL)));
#line 872 "WindowModule.cs"
    if (*(negative))
#line 873 "WindowModule.cs"
    {
#line 874 "WindowModule.cs"
        mathblocks_window_exact_negate(scratch, lowest, csharp2cuda_i32_add(highest, 1));
#line 875 "WindowModule.cs"
        mathblocks_window_exact_carry(scratch, lowest, csharp2cuda_i32_add(highest, 1));
    }
#line 877 "WindowModule.cs"
    return csharp2cuda_i32_add(highest, 1);
}

#line 784 "WindowModule.cs"
__device__ void mathblocks_window_exact_negate(long long* target, int first, int last)
#line 786 "WindowModule.cs"
{
#line 787 "WindowModule.cs"
    {
#line 787 "WindowModule.cs"
        int index = first;
        while (true)
        {
            if (!(((index) <= (last))))
                break;
#line 788 "WindowModule.cs"
#line 788 "WindowModule.cs"
            long long* csharp2cuda_temp_1 = &((target)[index]);
#line 788 "WindowModule.cs"
            long long csharp2cuda_temp_2 = (target)[index];
            (*(csharp2cuda_temp_1) = csharp2cuda_i64_neg(csharp2cuda_temp_2));
#line 787 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 947 "WindowModule.cs"
__device__ void mathblocks_window_exact_read_pair(long long* accumulator, float* high, float* low, bool* zero)
#line 949 "WindowModule.cs"
{
#line 950 "WindowModule.cs"
#line 950 "WindowModule.cs"
    float* csharp2cuda_temp_0 = high;
    (*(csharp2cuda_temp_0) = 0.0f);
#line 951 "WindowModule.cs"
#line 951 "WindowModule.cs"
    float* csharp2cuda_temp_1 = low;
    (*(csharp2cuda_temp_1) = 0.0f);
#line 952 "WindowModule.cs"
#line 952 "WindowModule.cs"
    bool* csharp2cuda_temp_2 = zero;
    (*(csharp2cuda_temp_2) = true);
#line 953 "WindowModule.cs"
#line 953 "WindowModule.cs"
    long long csharp2cuda_temp_3 = (accumulator)[57];
    if (((csharp2cuda_temp_3) < (0LL)))
    {
#line 954 "WindowModule.cs"
        return;
    }
#line 955 "WindowModule.cs"
    long long* scratch = csharp2cuda_pointer_add(accumulator, 28);
#line 956 "WindowModule.cs"
    long long csharp2cuda_temp_4 = (accumulator)[56];
#line 956 "WindowModule.cs"
    int lowest = csharp2cuda_i32_from_bits(csharp2cuda_temp_4);
#line 957 "WindowModule.cs"
    bool negative = false;
#line 958 "WindowModule.cs"
    bool* csharp2cuda_temp_5 = &(negative);
#line 958 "WindowModule.cs"
    int top = mathblocks_window_exact_load(accumulator, csharp2cuda_temp_5);
#line 959 "WindowModule.cs"
    {
#line 959 "WindowModule.cs"
        int index = lowest;
        while (true)
        {
            if (!(((index) <= (top))))
                break;
#line 960 "WindowModule.cs"
#line 960 "WindowModule.cs"
            long long csharp2cuda_temp_7 = (scratch)[index];
            if (((csharp2cuda_temp_7) != (0LL)))
            {
#line 961 "WindowModule.cs"
#line 961 "WindowModule.cs"
                bool* csharp2cuda_temp_8 = zero;
                (*(csharp2cuda_temp_8) = false);
            }
#line 959 "WindowModule.cs"
            int* csharp2cuda_temp_6 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 962 "WindowModule.cs"
#line 962 "WindowModule.cs"
    float* csharp2cuda_temp_9 = high;
#line 962 "WindowModule.cs"
    float csharp2cuda_temp_10 = mathblocks_window_exact_round(scratch, lowest, top, false);
    (*(csharp2cuda_temp_9) = csharp2cuda_temp_10);
#line 963 "WindowModule.cs"
#line 963 "WindowModule.cs"
    float csharp2cuda_temp_11 = *(high);
    if ((!(isfinite(csharp2cuda_temp_11))))
#line 964 "WindowModule.cs"
    {
#line 965 "WindowModule.cs"
#line 965 "WindowModule.cs"
        float* csharp2cuda_temp_12 = high;
#line 965 "WindowModule.cs"
        float csharp2cuda_temp_13;
#line 965 "WindowModule.cs"
        if (negative)
        {
#line 965 "WindowModule.cs"
            float csharp2cuda_temp_14 = *(high);
#line 965 "WindowModule.cs"
            csharp2cuda_temp_13 = (-(csharp2cuda_temp_14));
        }
        else
        {
#line 965 "WindowModule.cs"
            csharp2cuda_temp_13 = *(high);
        }
        (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
#line 966 "WindowModule.cs"
        return;
    }
#line 968 "WindowModule.cs"
#line 968 "WindowModule.cs"
    float csharp2cuda_temp_15 = *(high);
    mathblocks_window_exact_add_to(scratch, csharp2cuda_temp_15, 0, true);
#line 969 "WindowModule.cs"
    long long csharp2cuda_temp_16 = mathblocks_window_exact_carry(scratch, lowest, top);
#line 969 "WindowModule.cs"
    bool rest_negative = ((csharp2cuda_temp_16) < (0LL));
#line 970 "WindowModule.cs"
    if (rest_negative)
#line 971 "WindowModule.cs"
    {
#line 972 "WindowModule.cs"
        mathblocks_window_exact_negate(scratch, lowest, csharp2cuda_i32_add(top, 1));
#line 973 "WindowModule.cs"
        mathblocks_window_exact_carry(scratch, lowest, csharp2cuda_i32_add(top, 1));
    }
#line 975 "WindowModule.cs"
#line 975 "WindowModule.cs"
    float* csharp2cuda_temp_17 = low;
#line 975 "WindowModule.cs"
    float csharp2cuda_temp_18 = mathblocks_window_exact_round(scratch, lowest, csharp2cuda_i32_add(top, 1), false);
    (*(csharp2cuda_temp_17) = csharp2cuda_temp_18);
#line 976 "WindowModule.cs"
    if (rest_negative)
    {
#line 977 "WindowModule.cs"
#line 977 "WindowModule.cs"
        float* csharp2cuda_temp_19 = low;
#line 977 "WindowModule.cs"
        float csharp2cuda_temp_20 = *(low);
        (*(csharp2cuda_temp_19) = (-(csharp2cuda_temp_20)));
    }
#line 978 "WindowModule.cs"
    if (negative)
#line 979 "WindowModule.cs"
    {
#line 980 "WindowModule.cs"
#line 980 "WindowModule.cs"
        float* csharp2cuda_temp_21 = high;
#line 980 "WindowModule.cs"
        float csharp2cuda_temp_22 = *(high);
        (*(csharp2cuda_temp_21) = (-(csharp2cuda_temp_22)));
#line 981 "WindowModule.cs"
#line 981 "WindowModule.cs"
        float* csharp2cuda_temp_23 = low;
#line 981 "WindowModule.cs"
        float csharp2cuda_temp_24 = *(low);
        (*(csharp2cuda_temp_23) = (-(csharp2cuda_temp_24)));
    }
}

#line 988 "WindowModule.cs"
__device__ float mathblocks_window_exact_read_quotient(long long* accumulator, int divisor)
#line 990 "WindowModule.cs"
{
#line 991 "WindowModule.cs"
#line 991 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (accumulator)[57];
    if (((csharp2cuda_temp_0) < (0LL)))
    {
#line 992 "WindowModule.cs"
        return 0.0f;
    }
#line 993 "WindowModule.cs"
    long long* scratch = csharp2cuda_pointer_add(accumulator, 28);
#line 994 "WindowModule.cs"
    long long csharp2cuda_temp_1 = (accumulator)[56];
#line 994 "WindowModule.cs"
    int lowest = csharp2cuda_i32_from_bits(csharp2cuda_temp_1);
#line 995 "WindowModule.cs"
    bool negative = false;
#line 996 "WindowModule.cs"
    bool* csharp2cuda_temp_2 = &(negative);
#line 996 "WindowModule.cs"
    int top = mathblocks_window_exact_load(accumulator, csharp2cuda_temp_2);
#line 997 "WindowModule.cs"
    int leading = top;
#line 998 "WindowModule.cs"
    while (true)
    {
#line 998 "WindowModule.cs"
        bool csharp2cuda_temp_3;
#line 998 "WindowModule.cs"
        if (((leading) > (lowest)))
        {
#line 998 "WindowModule.cs"
            long long csharp2cuda_temp_4 = (scratch)[leading];
#line 998 "WindowModule.cs"
            csharp2cuda_temp_3 = ((csharp2cuda_temp_4) == (0LL));
        }
        else
        {
#line 998 "WindowModule.cs"
            csharp2cuda_temp_3 = false;
        }
        if (!(csharp2cuda_temp_3))
            break;
#line 999 "WindowModule.cs"
#line 999 "WindowModule.cs"
        int* csharp2cuda_temp_5 = &(leading);
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
    }
#line 1000 "WindowModule.cs"
    int csharp2cuda_temp_6;
#line 1000 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(leading, 4)) < (lowest)))
    {
#line 1000 "WindowModule.cs"
        csharp2cuda_temp_6 = csharp2cuda_i32_sub(leading, 4);
    }
    else
    {
#line 1000 "WindowModule.cs"
        csharp2cuda_temp_6 = lowest;
    }
#line 1000 "WindowModule.cs"
    int start = csharp2cuda_temp_6;
#line 1001 "WindowModule.cs"
    if (((start) < (0)))
    {
#line 1002 "WindowModule.cs"
#line 1002 "WindowModule.cs"
        int* csharp2cuda_temp_7 = &(start);
        (*(csharp2cuda_temp_7) = 0);
    }
#line 1003 "WindowModule.cs"
    long long remainder = 0LL;
#line 1004 "WindowModule.cs"
    {
#line 1004 "WindowModule.cs"
        int index = csharp2cuda_i32_add(top, 1);
        while (true)
        {
            if (!(((index) >= (start))))
                break;
#line 1005 "WindowModule.cs"
            {
#line 1006 "WindowModule.cs"
                long long csharp2cuda_temp_9 = (scratch)[index];
#line 1006 "WindowModule.cs"
                long long current = csharp2cuda_i64_or(csharp2cuda_i64_shl(remainder, 32), csharp2cuda_temp_9);
#line 1007 "WindowModule.cs"
#line 1007 "WindowModule.cs"
                long long* csharp2cuda_temp_10 = &((scratch)[index]);
#line 1007 "WindowModule.cs"
                long long csharp2cuda_temp_11 = csharp2cuda_i64_div(current, ((long long)(divisor)));
                (*(csharp2cuda_temp_10) = csharp2cuda_temp_11);
#line 1008 "WindowModule.cs"
#line 1008 "WindowModule.cs"
                long long* csharp2cuda_temp_12 = &(remainder);
#line 1008 "WindowModule.cs"
                long long csharp2cuda_temp_13 = csharp2cuda_i64_rem(current, ((long long)(divisor)));
                (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
            }
#line 1004 "WindowModule.cs"
            int* csharp2cuda_temp_8 = &(index);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_8));
        }
    }
#line 1010 "WindowModule.cs"
    float result = mathblocks_window_exact_round(scratch, start, csharp2cuda_i32_add(top, 1), ((remainder) != (0LL)));
#line 1011 "WindowModule.cs"
    {
#line 1011 "WindowModule.cs"
        int index = start;
        while (true)
        {
            if (!(((index) < (lowest))))
                break;
#line 1012 "WindowModule.cs"
#line 1012 "WindowModule.cs"
            long long* csharp2cuda_temp_15 = &((scratch)[index]);
            (*(csharp2cuda_temp_15) = 0LL);
#line 1011 "WindowModule.cs"
            int* csharp2cuda_temp_14 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
        }
    }
#line 1013 "WindowModule.cs"
#line 1013 "WindowModule.cs"
    float csharp2cuda_temp_16;
#line 1013 "WindowModule.cs"
    if (negative)
    {
#line 1013 "WindowModule.cs"
        csharp2cuda_temp_16 = (-(result));
    }
    else
    {
#line 1013 "WindowModule.cs"
        csharp2cuda_temp_16 = result;
    }
    return csharp2cuda_temp_16;
}

#line 911 "WindowModule.cs"
__device__ float mathblocks_window_exact_round(const long long* value, int lowest, int top, bool sticky)
#line 913 "WindowModule.cs"
{
#line 914 "WindowModule.cs"
    int chunk = top;
#line 915 "WindowModule.cs"
    while (true)
    {
#line 915 "WindowModule.cs"
        bool csharp2cuda_temp_0;
#line 915 "WindowModule.cs"
        if (((chunk) >= (lowest)))
        {
#line 915 "WindowModule.cs"
            long long csharp2cuda_temp_1 = (value)[chunk];
#line 915 "WindowModule.cs"
            csharp2cuda_temp_0 = ((csharp2cuda_temp_1) == (0LL));
        }
        else
        {
#line 915 "WindowModule.cs"
            csharp2cuda_temp_0 = false;
        }
        if (!(csharp2cuda_temp_0))
            break;
#line 916 "WindowModule.cs"
#line 916 "WindowModule.cs"
        int* csharp2cuda_temp_2 = &(chunk);
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_2));
    }
#line 917 "WindowModule.cs"
    if (((chunk) < (lowest)))
    {
#line 918 "WindowModule.cs"
        return 0.0f;
    }
#line 919 "WindowModule.cs"
    int bit = 31;
#line 920 "WindowModule.cs"
    while (true)
    {
#line 920 "WindowModule.cs"
        long long csharp2cuda_temp_3 = (value)[chunk];
        if (!(((csharp2cuda_i64_and(csharp2cuda_i64_shr(csharp2cuda_temp_3, bit), 1LL)) == (0LL))))
            break;
#line 921 "WindowModule.cs"
#line 921 "WindowModule.cs"
        int* csharp2cuda_temp_4 = &(bit);
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_4));
    }
#line 922 "WindowModule.cs"
    int most = csharp2cuda_i32_add(csharp2cuda_i32_add(csharp2cuda_i32_neg(352), csharp2cuda_i32_mul(32, chunk)), bit);
#line 923 "WindowModule.cs"
    int csharp2cuda_temp_5;
#line 923 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(most, 23)) < (csharp2cuda_i32_neg(149))))
    {
#line 923 "WindowModule.cs"
        csharp2cuda_temp_5 = csharp2cuda_i32_neg(149);
    }
    else
    {
#line 923 "WindowModule.cs"
        csharp2cuda_temp_5 = csharp2cuda_i32_sub(most, 23);
    }
#line 923 "WindowModule.cs"
    int least = csharp2cuda_temp_5;
#line 924 "WindowModule.cs"
    int count = csharp2cuda_i32_add(csharp2cuda_i32_sub(most, least), 1);
#line 925 "WindowModule.cs"
    long long csharp2cuda_temp_6;
#line 925 "WindowModule.cs"
    if (((count) > (0)))
    {
#line 925 "WindowModule.cs"
        csharp2cuda_temp_6 = mathblocks_window_exact_bits(value, least, count);
    }
    else
    {
#line 925 "WindowModule.cs"
        csharp2cuda_temp_6 = 0LL;
    }
#line 925 "WindowModule.cs"
    long long significand = csharp2cuda_temp_6;
#line 926 "WindowModule.cs"
    long long csharp2cuda_temp_7 = mathblocks_window_exact_bits(value, csharp2cuda_i32_sub(least, 1), 1);
#line 926 "WindowModule.cs"
    bool round = ((csharp2cuda_temp_7) != (0LL));
#line 927 "WindowModule.cs"
    bool csharp2cuda_temp_8;
#line 927 "WindowModule.cs"
    if (!(sticky))
    {
#line 927 "WindowModule.cs"
        csharp2cuda_temp_8 = mathblocks_window_exact_any_below(value, lowest, csharp2cuda_i32_sub(least, 1));
    }
    else
    {
#line 927 "WindowModule.cs"
        csharp2cuda_temp_8 = true;
    }
#line 927 "WindowModule.cs"
    bool below = csharp2cuda_temp_8;
#line 928 "WindowModule.cs"
#line 928 "WindowModule.cs"
    bool csharp2cuda_temp_9;
#line 928 "WindowModule.cs"
    if (round)
    {
#line 928 "WindowModule.cs"
        bool csharp2cuda_temp_10;
#line 928 "WindowModule.cs"
        if (!(below))
        {
#line 928 "WindowModule.cs"
            csharp2cuda_temp_10 = ((csharp2cuda_i64_and(significand, 1LL)) != (0LL));
        }
        else
        {
#line 928 "WindowModule.cs"
            csharp2cuda_temp_10 = true;
        }
#line 928 "WindowModule.cs"
        csharp2cuda_temp_9 = csharp2cuda_temp_10;
    }
    else
    {
#line 928 "WindowModule.cs"
        csharp2cuda_temp_9 = false;
    }
    if (csharp2cuda_temp_9)
    {
#line 929 "WindowModule.cs"
#line 929 "WindowModule.cs"
        long long* csharp2cuda_temp_11 = &(significand);
        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_11));
    }
#line 930 "WindowModule.cs"
    if (((significand) == (csharp2cuda_i64_shl(1LL, 24))))
#line 931 "WindowModule.cs"
    {
#line 932 "WindowModule.cs"
#line 932 "WindowModule.cs"
        long long* csharp2cuda_temp_12 = &(significand);
        (*(csharp2cuda_temp_12) = csharp2cuda_i64_shl(1LL, 23));
#line 933 "WindowModule.cs"
#line 933 "WindowModule.cs"
        int* csharp2cuda_temp_13 = &(least);
        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
    }
#line 935 "WindowModule.cs"
    if (((significand) >= (csharp2cuda_i64_shl(1LL, 23))))
#line 936 "WindowModule.cs"
    {
#line 937 "WindowModule.cs"
        int biased = csharp2cuda_i32_add(least, 150);
#line 938 "WindowModule.cs"
        if (((biased) >= (255)))
        {
#line 939 "WindowModule.cs"
            return __int_as_float(2139095040);
        }
#line 940 "WindowModule.cs"
        return __int_as_float(csharp2cuda_i32_or(csharp2cuda_i32_shl(biased, 23), csharp2cuda_i32_from_bits(csharp2cuda_i64_sub(significand, csharp2cuda_i64_shl(1LL, 23)))));
    }
#line 942 "WindowModule.cs"
    return __int_as_float(csharp2cuda_i32_from_bits(significand));
}

#line 1025 "WindowModule.cs"
__device__ void mathblocks_window_fast_two_sum(float a, float b, float* s, float* e)
#line 1027 "WindowModule.cs"
{
#line 1028 "WindowModule.cs"
#line 1028 "WindowModule.cs"
    float* csharp2cuda_temp_0 = s;
    (*(csharp2cuda_temp_0) = __fadd_rn(a, b));
#line 1029 "WindowModule.cs"
#line 1029 "WindowModule.cs"
    float* csharp2cuda_temp_1 = e;
#line 1029 "WindowModule.cs"
    float csharp2cuda_temp_2 = *(s);
    (*(csharp2cuda_temp_1) = __fsub_rn(b, __fsub_rn(csharp2cuda_temp_2, a)));
}

#line 302 "WindowModule.cs"
__device__ void mathblocks_window_heap_sift(float* values, int root, int end)
#line 304 "WindowModule.cs"
{
#line 305 "WindowModule.cs"
    int child = csharp2cuda_i32_add(csharp2cuda_i32_mul(2, root), 1);
#line 306 "WindowModule.cs"
    while (true)
    {
        if (!(((child) < (end))))
            break;
#line 307 "WindowModule.cs"
        {
#line 308 "WindowModule.cs"
#line 308 "WindowModule.cs"
            bool csharp2cuda_temp_0;
#line 308 "WindowModule.cs"
            if (((csharp2cuda_i32_add(child, 1)) < (end)))
            {
#line 308 "WindowModule.cs"
                float csharp2cuda_temp_1 = (values)[csharp2cuda_i32_add(child, 1)];
#line 308 "WindowModule.cs"
                float csharp2cuda_temp_2 = (values)[child];
#line 308 "WindowModule.cs"
                csharp2cuda_temp_0 = ((csharp2cuda_temp_1) > (csharp2cuda_temp_2));
            }
            else
            {
#line 308 "WindowModule.cs"
                csharp2cuda_temp_0 = false;
            }
            if (csharp2cuda_temp_0)
            {
#line 309 "WindowModule.cs"
#line 309 "WindowModule.cs"
                int* csharp2cuda_temp_3 = &(child);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
            }
#line 310 "WindowModule.cs"
#line 310 "WindowModule.cs"
            float csharp2cuda_temp_4 = (values)[child];
#line 310 "WindowModule.cs"
            float csharp2cuda_temp_5 = (values)[root];
            if ((!(((csharp2cuda_temp_4) > (csharp2cuda_temp_5)))))
            {
#line 311 "WindowModule.cs"
                break;
            }
#line 312 "WindowModule.cs"
            float moved = (values)[root];
#line 313 "WindowModule.cs"
#line 313 "WindowModule.cs"
            float* csharp2cuda_temp_6 = &((values)[root]);
#line 313 "WindowModule.cs"
            float csharp2cuda_temp_7 = (values)[child];
            (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 314 "WindowModule.cs"
#line 314 "WindowModule.cs"
            float* csharp2cuda_temp_8 = &((values)[child]);
            (*(csharp2cuda_temp_8) = moved);
#line 315 "WindowModule.cs"
#line 315 "WindowModule.cs"
            int* csharp2cuda_temp_9 = &(root);
            (*(csharp2cuda_temp_9) = child);
#line 316 "WindowModule.cs"
#line 316 "WindowModule.cs"
            int* csharp2cuda_temp_10 = &(child);
            (*(csharp2cuda_temp_10) = csharp2cuda_i32_add(csharp2cuda_i32_mul(2, root), 1));
        }
    }
}

#line 322 "WindowModule.cs"
__device__ void mathblocks_window_heap_sort(float* values, int count)
#line 324 "WindowModule.cs"
{
#line 325 "WindowModule.cs"
    {
#line 325 "WindowModule.cs"
        int csharp2cuda_temp_0 = csharp2cuda_i32_div(count, 2);
#line 325 "WindowModule.cs"
        int start = csharp2cuda_i32_sub(csharp2cuda_temp_0, 1);
        while (true)
        {
            if (!(((start) >= (0))))
                break;
#line 326 "WindowModule.cs"
            mathblocks_window_heap_sift(values, start, count);
#line 325 "WindowModule.cs"
            int* csharp2cuda_temp_1 = &(start);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_1));
        }
    }
#line 327 "WindowModule.cs"
    {
#line 327 "WindowModule.cs"
        int end = csharp2cuda_i32_sub(count, 1);
        while (true)
        {
            if (!(((end) > (0))))
                break;
#line 328 "WindowModule.cs"
            {
#line 329 "WindowModule.cs"
                float top = (values)[0];
#line 330 "WindowModule.cs"
#line 330 "WindowModule.cs"
                float* csharp2cuda_temp_3 = &((values)[0]);
#line 330 "WindowModule.cs"
                float csharp2cuda_temp_4 = (values)[end];
                (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 331 "WindowModule.cs"
#line 331 "WindowModule.cs"
                float* csharp2cuda_temp_5 = &((values)[end]);
                (*(csharp2cuda_temp_5) = top);
#line 332 "WindowModule.cs"
                mathblocks_window_heap_sift(values, 0, end);
            }
#line 327 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(end);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_2));
        }
    }
}

#line 1078 "WindowModule.cs"
__device__ bool mathblocks_window_in_range(float value, float largest)
#line 1080 "WindowModule.cs"
{
#line 1081 "WindowModule.cs"
#line 1081 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 1081 "WindowModule.cs"
    if (!(((value) == (0.0f))))
    {
#line 1082 "WindowModule.cs"
        bool csharp2cuda_temp_1;
#line 1082 "WindowModule.cs"
        if (((fabsf(value)) >= (mathblocks_window_power_of_two(csharp2cuda_i32_neg(101)))))
        {
#line 1082 "WindowModule.cs"
            csharp2cuda_temp_1 = ((fabsf(value)) <= (largest));
        }
        else
        {
#line 1082 "WindowModule.cs"
            csharp2cuda_temp_1 = false;
        }
#line 1081 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
    }
    else
    {
#line 1081 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
    return csharp2cuda_temp_0;
}

#line 1379 "WindowModule.cs"
__device__ long long mathblocks_window_masked_scratch_count(int index, int width)
#line 1381 "WindowModule.cs"
{
#line 1382 "WindowModule.cs"
    int source = mathblocks_window_masked_source(index);
#line 1383 "WindowModule.cs"
    int csharp2cuda_temp_0;
#line 1383 "WindowModule.cs"
    if (((source) == (25)))
    {
#line 1383 "WindowModule.cs"
        csharp2cuda_temp_0 = 0;
    }
    else
    {
#line 1383 "WindowModule.cs"
        csharp2cuda_temp_0 = mathblocks_window_series_count(source);
    }
#line 1383 "WindowModule.cs"
    long long float_series = ((long long)(csharp2cuda_temp_0));
#line 1384 "WindowModule.cs"
    int csharp2cuda_temp_1;
#line 1384 "WindowModule.cs"
    if (((source) == (25)))
    {
#line 1384 "WindowModule.cs"
        csharp2cuda_temp_1 = 2;
    }
    else
    {
#line 1384 "WindowModule.cs"
        csharp2cuda_temp_1 = 1;
    }
#line 1384 "WindowModule.cs"
    long long int_slots = ((long long)(csharp2cuda_temp_1));
#line 1385 "WindowModule.cs"
    return csharp2cuda_i64_add(mathblocks_window_scratch_count(source, width), csharp2cuda_i64_mul(csharp2cuda_i64_add(float_series, int_slots), ((long long)(width))));
}

#line 1274 "WindowModule.cs"
__device__ int mathblocks_window_masked_source(int index)
#line 1276 "WindowModule.cs"
{
#line 1277 "WindowModule.cs"
    switch (index)
    {
#line 1279 "WindowModule.cs"
        case 0:
#line 1280 "WindowModule.cs"
            return 42;
#line 1281 "WindowModule.cs"
        case 1:
#line 1282 "WindowModule.cs"
            return 41;
#line 1283 "WindowModule.cs"
        case 2:
#line 1284 "WindowModule.cs"
            return 17;
#line 1285 "WindowModule.cs"
        case 3:
#line 1286 "WindowModule.cs"
            return 50;
#line 1287 "WindowModule.cs"
        case 4:
#line 1288 "WindowModule.cs"
            return 52;
#line 1289 "WindowModule.cs"
        case 5:
#line 1290 "WindowModule.cs"
            return 19;
#line 1291 "WindowModule.cs"
        case 6:
#line 1292 "WindowModule.cs"
            return 13;
#line 1293 "WindowModule.cs"
        case 7:
#line 1294 "WindowModule.cs"
            return 31;
#line 1295 "WindowModule.cs"
        case 8:
#line 1296 "WindowModule.cs"
            return 26;
#line 1297 "WindowModule.cs"
        case 9:
#line 1298 "WindowModule.cs"
            return 43;
#line 1299 "WindowModule.cs"
        case 10:
#line 1300 "WindowModule.cs"
            return 40;
#line 1301 "WindowModule.cs"
        case 11:
#line 1302 "WindowModule.cs"
            return 27;
#line 1303 "WindowModule.cs"
        case 12:
#line 1304 "WindowModule.cs"
            return 45;
#line 1305 "WindowModule.cs"
        case 13:
#line 1306 "WindowModule.cs"
            return 11;
#line 1307 "WindowModule.cs"
        case 14:
#line 1308 "WindowModule.cs"
            return 38;
#line 1309 "WindowModule.cs"
        case 15:
#line 1310 "WindowModule.cs"
            return 32;
#line 1311 "WindowModule.cs"
        case 16:
#line 1312 "WindowModule.cs"
            return 35;
#line 1313 "WindowModule.cs"
        case 17:
#line 1314 "WindowModule.cs"
            return 39;
#line 1315 "WindowModule.cs"
        case 18:
#line 1316 "WindowModule.cs"
            return 12;
#line 1317 "WindowModule.cs"
        case 19:
#line 1318 "WindowModule.cs"
            return 46;
#line 1319 "WindowModule.cs"
        case 20:
#line 1320 "WindowModule.cs"
            return 49;
#line 1321 "WindowModule.cs"
        case 21:
#line 1322 "WindowModule.cs"
            return 33;
#line 1323 "WindowModule.cs"
        case 22:
#line 1324 "WindowModule.cs"
            return 47;
#line 1325 "WindowModule.cs"
        case 23:
#line 1326 "WindowModule.cs"
            return 48;
#line 1327 "WindowModule.cs"
        case 24:
#line 1328 "WindowModule.cs"
            return 44;
#line 1329 "WindowModule.cs"
        case 25:
#line 1330 "WindowModule.cs"
            return 0;
#line 1331 "WindowModule.cs"
        case 26:
#line 1332 "WindowModule.cs"
            return 1;
#line 1333 "WindowModule.cs"
        case 27:
#line 1334 "WindowModule.cs"
            return 16;
#line 1335 "WindowModule.cs"
        case 28:
#line 1336 "WindowModule.cs"
            return 3;
#line 1337 "WindowModule.cs"
        case 29:
#line 1338 "WindowModule.cs"
            return 8;
#line 1339 "WindowModule.cs"
        case 30:
#line 1340 "WindowModule.cs"
            return 7;
#line 1341 "WindowModule.cs"
        case 31:
#line 1342 "WindowModule.cs"
            return 5;
#line 1343 "WindowModule.cs"
        case 32:
#line 1344 "WindowModule.cs"
            return 6;
#line 1345 "WindowModule.cs"
        case 33:
#line 1346 "WindowModule.cs"
            return 9;
#line 1347 "WindowModule.cs"
        case 34:
#line 1348 "WindowModule.cs"
            return 10;
#line 1349 "WindowModule.cs"
        case 35:
#line 1350 "WindowModule.cs"
            return 18;
#line 1351 "WindowModule.cs"
        case 36:
#line 1352 "WindowModule.cs"
            return 14;
#line 1353 "WindowModule.cs"
        case 37:
#line 1354 "WindowModule.cs"
            return 20;
#line 1355 "WindowModule.cs"
        case 38:
#line 1356 "WindowModule.cs"
            return 23;
#line 1357 "WindowModule.cs"
        case 39:
#line 1358 "WindowModule.cs"
            return 24;
#line 1359 "WindowModule.cs"
        case 40:
#line 1360 "WindowModule.cs"
            return 29;
#line 1361 "WindowModule.cs"
        case 41:
#line 1362 "WindowModule.cs"
            return 28;
#line 1363 "WindowModule.cs"
        case 42:
#line 1364 "WindowModule.cs"
            return 25;
#line 1365 "WindowModule.cs"
        case 43:
#line 1366 "WindowModule.cs"
            return 36;
#line 1367 "WindowModule.cs"
        case 44:
#line 1368 "WindowModule.cs"
            return 37;
#line 1369 "WindowModule.cs"
        case 45:
#line 1370 "WindowModule.cs"
            return 51;
#line 1371 "WindowModule.cs"
        default:
#line 1372 "WindowModule.cs"
            return csharp2cuda_i32_neg(1);
    }
}

#line 715 "WindowModule.cs"
__device__ float mathblocks_window_power_of_two(int exponent)
#line 717 "WindowModule.cs"
{
#line 718 "WindowModule.cs"
    return __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_add(exponent, 127), 23));
}

#line 1258 "WindowModule.cs"
__device__ void mathblocks_window_publish(MathBlockSlot* output, bool valid, int count, int thread)
#line 1260 "WindowModule.cs"
{
#line 1261 "WindowModule.cs"
    if (((thread) != (0)))
    {
#line 1262 "WindowModule.cs"
        return;
    }
#line 1263 "WindowModule.cs"
#line 1263 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &((output)->scalar_value);
    (*(csharp2cuda_temp_0) = 0.0f);
#line 1264 "WindowModule.cs"
#line 1264 "WindowModule.cs"
    int* csharp2cuda_temp_1 = &((output)->boolean_value);
    (*(csharp2cuda_temp_1) = 0);
#line 1265 "WindowModule.cs"
#line 1265 "WindowModule.cs"
    int* csharp2cuda_temp_2 = &((output)->columns);
    (*(csharp2cuda_temp_2) = 0);
#line 1266 "WindowModule.cs"
#line 1266 "WindowModule.cs"
    int* csharp2cuda_temp_3 = &((output)->rows);
#line 1266 "WindowModule.cs"
    int csharp2cuda_temp_4;
#line 1266 "WindowModule.cs"
    if (valid)
    {
#line 1266 "WindowModule.cs"
        csharp2cuda_temp_4 = count;
    }
    else
    {
#line 1266 "WindowModule.cs"
        csharp2cuda_temp_4 = 0;
    }
    (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 1267 "WindowModule.cs"
#line 1267 "WindowModule.cs"
    int* csharp2cuda_temp_5 = &((output)->count);
#line 1267 "WindowModule.cs"
    int csharp2cuda_temp_6;
#line 1267 "WindowModule.cs"
    if (valid)
    {
#line 1267 "WindowModule.cs"
        csharp2cuda_temp_6 = count;
    }
    else
    {
#line 1267 "WindowModule.cs"
        csharp2cuda_temp_6 = 0;
    }
    (*(csharp2cuda_temp_5) = csharp2cuda_temp_6);
#line 1268 "WindowModule.cs"
#line 1268 "WindowModule.cs"
    int* csharp2cuda_temp_7 = &((output)->valid);
    (*(csharp2cuda_temp_7) = valid);
}

#line 370 "WindowModule.cs"
__device__ void mathblocks_window_ranks(
    const float* a,
    const float* b,
    int count,
    float* scratch)
#line 376 "WindowModule.cs"
{
#line 377 "WindowModule.cs"
    float* left = scratch;
#line 378 "WindowModule.cs"
    float* right = csharp2cuda_pointer_add(scratch, count);
#line 379 "WindowModule.cs"
    bool fast = ((count) <= (4095));
#line 380 "WindowModule.cs"
    {
#line 380 "WindowModule.cs"
        int index = 0;
        while (true)
        {
#line 380 "WindowModule.cs"
            bool csharp2cuda_temp_1;
#line 380 "WindowModule.cs"
            if (fast)
            {
#line 380 "WindowModule.cs"
                csharp2cuda_temp_1 = ((index) < (count));
            }
            else
            {
#line 380 "WindowModule.cs"
                csharp2cuda_temp_1 = false;
            }
            if (!(csharp2cuda_temp_1))
                break;
#line 381 "WindowModule.cs"
#line 381 "WindowModule.cs"
            float csharp2cuda_temp_2 = (a)[index];
#line 381 "WindowModule.cs"
            bool csharp2cuda_temp_3;
#line 381 "WindowModule.cs"
            if (!(isnan(csharp2cuda_temp_2)))
            {
#line 381 "WindowModule.cs"
                float csharp2cuda_temp_4 = (b)[index];
#line 381 "WindowModule.cs"
                csharp2cuda_temp_3 = isnan(csharp2cuda_temp_4);
            }
            else
            {
#line 381 "WindowModule.cs"
                csharp2cuda_temp_3 = true;
            }
            if (csharp2cuda_temp_3)
            {
#line 382 "WindowModule.cs"
#line 382 "WindowModule.cs"
                bool* csharp2cuda_temp_5 = &(fast);
                (*(csharp2cuda_temp_5) = false);
            }
#line 380 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 383 "WindowModule.cs"
    if ((!(fast)))
#line 384 "WindowModule.cs"
    {
#line 385 "WindowModule.cs"
        mathblocks_statistics_rank(a, count, left);
#line 386 "WindowModule.cs"
        mathblocks_statistics_rank(b, count, right);
#line 387 "WindowModule.cs"
        return;
    }
#line 389 "WindowModule.cs"
    {
#line 389 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 390 "WindowModule.cs"
#line 390 "WindowModule.cs"
            float* csharp2cuda_temp_7 = &((right)[index]);
#line 390 "WindowModule.cs"
            float csharp2cuda_temp_8 = (a)[index];
            (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 389 "WindowModule.cs"
            int* csharp2cuda_temp_6 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 391 "WindowModule.cs"
    mathblocks_window_heap_sort(right, count);
#line 397 "WindowModule.cs"
    {
#line 397 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 398 "WindowModule.cs"
            {
#line 399 "WindowModule.cs"
                float csharp2cuda_temp_10 = (a)[index];
#line 399 "WindowModule.cs"
                float csharp2cuda_temp_11 = mathblocks_window_sorted_rank(right, count, csharp2cuda_temp_10);
#line 399 "WindowModule.cs"
                int twice = csharp2cuda_f64_to_i32(__fmul_rn(csharp2cuda_temp_11, 2.0f));
#line 400 "WindowModule.cs"
#line 400 "WindowModule.cs"
                float* csharp2cuda_temp_12 = &((left)[index]);
                (*(csharp2cuda_temp_12) = __int_as_float(csharp2cuda_i32_shl(twice, 16)));
            }
#line 397 "WindowModule.cs"
            int* csharp2cuda_temp_9 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
        }
    }
#line 402 "WindowModule.cs"
    {
#line 402 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 403 "WindowModule.cs"
#line 403 "WindowModule.cs"
            float* csharp2cuda_temp_14 = &((right)[index]);
#line 403 "WindowModule.cs"
            float csharp2cuda_temp_15 = (b)[index];
            (*(csharp2cuda_temp_14) = csharp2cuda_temp_15);
#line 402 "WindowModule.cs"
            int* csharp2cuda_temp_13 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
        }
    }
#line 404 "WindowModule.cs"
    mathblocks_window_heap_sort(right, count);
#line 405 "WindowModule.cs"
    {
#line 405 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 406 "WindowModule.cs"
            {
#line 407 "WindowModule.cs"
                float csharp2cuda_temp_17 = (b)[index];
#line 407 "WindowModule.cs"
                float csharp2cuda_temp_18 = mathblocks_window_sorted_rank(right, count, csharp2cuda_temp_17);
#line 407 "WindowModule.cs"
                int twice = csharp2cuda_f64_to_i32(__fmul_rn(csharp2cuda_temp_18, 2.0f));
#line 408 "WindowModule.cs"
#line 408 "WindowModule.cs"
                float* csharp2cuda_temp_19 = &((left)[index]);
#line 408 "WindowModule.cs"
                float csharp2cuda_temp_20 = (left)[index];
                (*(csharp2cuda_temp_19) = __int_as_float(csharp2cuda_i32_or(__float_as_int(csharp2cuda_temp_20), twice)));
            }
#line 405 "WindowModule.cs"
            int* csharp2cuda_temp_16 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
        }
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
            {
#line 412 "WindowModule.cs"
                float csharp2cuda_temp_22 = (left)[index];
#line 412 "WindowModule.cs"
                int packed = __float_as_int(csharp2cuda_temp_22);
#line 413 "WindowModule.cs"
#line 413 "WindowModule.cs"
                float* csharp2cuda_temp_23 = &((right)[index]);
                (*(csharp2cuda_temp_23) = __fmul_rn(((float)(csharp2cuda_i32_and(packed, 65535))), 0.5f));
#line 414 "WindowModule.cs"
#line 414 "WindowModule.cs"
                float* csharp2cuda_temp_24 = &((left)[index]);
                (*(csharp2cuda_temp_24) = __fmul_rn(((float)(csharp2cuda_i32_and(csharp2cuda_i32_shr(packed, 16), 65535))), 0.5f));
            }
#line 410 "WindowModule.cs"
            int* csharp2cuda_temp_21 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
        }
    }
}

#line 1422 "WindowModule.cs"
__device__ void mathblocks_window_run(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int thread,
    int threads,
    int scratch_capacity,
    int phase)
#line 1432 "WindowModule.cs"
{
#line 1433 "WindowModule.cs"
    bool masked = ((opcode) >= (118));
#line 1434 "WindowModule.cs"
    int masked_index = csharp2cuda_i32_div(csharp2cuda_i32_sub(opcode, 118), 2);
#line 1435 "WindowModule.cs"
    int csharp2cuda_temp_0 = csharp2cuda_i32_rem(opcode, 2);
#line 1435 "WindowModule.cs"
    bool sibling = ((csharp2cuda_temp_0) != (0));
#line 1436 "WindowModule.cs"
    int csharp2cuda_temp_1;
#line 1436 "WindowModule.cs"
    if (masked)
    {
#line 1436 "WindowModule.cs"
        csharp2cuda_temp_1 = mathblocks_window_masked_source(masked_index);
    }
    else
    {
#line 1436 "WindowModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_div(opcode, 2);
    }
#line 1436 "WindowModule.cs"
    int source = csharp2cuda_temp_1;
#line 1437 "WindowModule.cs"
    int csharp2cuda_temp_2;
#line 1437 "WindowModule.cs"
    if (((source) >= (0)))
    {
#line 1437 "WindowModule.cs"
        csharp2cuda_temp_2 = mathblocks_window_source_arity(source);
    }
    else
    {
#line 1437 "WindowModule.cs"
        csharp2cuda_temp_2 = 0;
    }
#line 1437 "WindowModule.cs"
    int arity = csharp2cuda_temp_2;
#line 1438 "WindowModule.cs"
    int csharp2cuda_temp_3;
#line 1438 "WindowModule.cs"
    if (((source) >= (0)))
    {
#line 1438 "WindowModule.cs"
        csharp2cuda_temp_3 = mathblocks_window_series_count(source);
    }
    else
    {
#line 1438 "WindowModule.cs"
        csharp2cuda_temp_3 = 0;
    }
#line 1438 "WindowModule.cs"
    int series = csharp2cuda_temp_3;
#line 1439 "WindowModule.cs"
    bool csharp2cuda_temp_4;
#line 1439 "WindowModule.cs"
    if (masked)
    {
#line 1440 "WindowModule.cs"
        bool csharp2cuda_temp_5;
#line 1440 "WindowModule.cs"
        if (((source) >= (0)))
        {
#line 1440 "WindowModule.cs"
            int csharp2cuda_temp_6;
#line 1440 "WindowModule.cs"
            if (sibling)
            {
#line 1440 "WindowModule.cs"
                csharp2cuda_temp_6 = 3;
            }
            else
            {
#line 1440 "WindowModule.cs"
                csharp2cuda_temp_6 = 4;
            }
#line 1440 "WindowModule.cs"
            csharp2cuda_temp_5 = ((input_count) == (csharp2cuda_i32_add(arity, csharp2cuda_temp_6)));
        }
        else
        {
#line 1440 "WindowModule.cs"
            csharp2cuda_temp_5 = false;
        }
#line 1439 "WindowModule.cs"
        csharp2cuda_temp_4 = csharp2cuda_temp_5;
    }
    else
    {
#line 1441 "WindowModule.cs"
        bool csharp2cuda_temp_7;
#line 1441 "WindowModule.cs"
        if (((opcode) >= (0)))
        {
#line 1441 "WindowModule.cs"
            csharp2cuda_temp_7 = ((source) < (59));
        }
        else
        {
#line 1441 "WindowModule.cs"
            csharp2cuda_temp_7 = false;
        }
#line 1441 "WindowModule.cs"
        bool csharp2cuda_temp_8;
#line 1441 "WindowModule.cs"
        if (csharp2cuda_temp_7)
        {
#line 1441 "WindowModule.cs"
            int csharp2cuda_temp_9;
#line 1441 "WindowModule.cs"
            if (sibling)
            {
#line 1441 "WindowModule.cs"
                csharp2cuda_temp_9 = 1;
            }
            else
            {
#line 1441 "WindowModule.cs"
                csharp2cuda_temp_9 = 2;
            }
#line 1441 "WindowModule.cs"
            csharp2cuda_temp_8 = ((input_count) == (csharp2cuda_i32_add(arity, csharp2cuda_temp_9)));
        }
        else
        {
#line 1441 "WindowModule.cs"
            csharp2cuda_temp_8 = false;
        }
#line 1439 "WindowModule.cs"
        csharp2cuda_temp_4 = csharp2cuda_temp_8;
    }
#line 1439 "WindowModule.cs"
    bool valid = csharp2cuda_temp_4;
#line 1442 "WindowModule.cs"
    {
#line 1442 "WindowModule.cs"
        int index = 0;
        while (true)
        {
#line 1442 "WindowModule.cs"
            bool csharp2cuda_temp_11;
#line 1442 "WindowModule.cs"
            if (valid)
            {
#line 1442 "WindowModule.cs"
                csharp2cuda_temp_11 = ((index) < (input_count));
            }
            else
            {
#line 1442 "WindowModule.cs"
                csharp2cuda_temp_11 = false;
            }
            if (!(csharp2cuda_temp_11))
                break;
#line 1443 "WindowModule.cs"
#line 1443 "WindowModule.cs"
            MathBlockSlot* csharp2cuda_temp_12 = (inputs)[index];
#line 1443 "WindowModule.cs"
            bool csharp2cuda_temp_13;
#line 1443 "WindowModule.cs"
            if (!(((((void*)(csharp2cuda_temp_12))) == (((void*)(nullptr))))))
            {
#line 1443 "WindowModule.cs"
                MathBlockSlot* csharp2cuda_temp_14 = (inputs)[index];
#line 1443 "WindowModule.cs"
                bool csharp2cuda_temp_15 = (csharp2cuda_temp_14)->valid;
#line 1443 "WindowModule.cs"
                csharp2cuda_temp_13 = (!(csharp2cuda_temp_15));
            }
            else
            {
#line 1443 "WindowModule.cs"
                csharp2cuda_temp_13 = true;
            }
            if (csharp2cuda_temp_13)
            {
#line 1444 "WindowModule.cs"
#line 1444 "WindowModule.cs"
                bool* csharp2cuda_temp_16 = &(valid);
                (*(csharp2cuda_temp_16) = false);
            }
#line 1442 "WindowModule.cs"
            int* csharp2cuda_temp_10 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_10));
        }
    }
#line 1448 "WindowModule.cs"
#line 1448 "WindowModule.cs"
    bool csharp2cuda_temp_17;
#line 1448 "WindowModule.cs"
    if (valid)
    {
#line 1448 "WindowModule.cs"
        csharp2cuda_temp_17 = ((arity) > (series));
    }
    else
    {
#line 1448 "WindowModule.cs"
        csharp2cuda_temp_17 = false;
    }
#line 1448 "WindowModule.cs"
    bool csharp2cuda_temp_18;
#line 1448 "WindowModule.cs"
    if (csharp2cuda_temp_17)
    {
#line 1448 "WindowModule.cs"
        int csharp2cuda_temp_19;
#line 1448 "WindowModule.cs"
        if (masked)
        {
#line 1448 "WindowModule.cs"
            csharp2cuda_temp_19 = csharp2cuda_i32_add(series, 1);
        }
        else
        {
#line 1448 "WindowModule.cs"
            csharp2cuda_temp_19 = series;
        }
#line 1448 "WindowModule.cs"
        MathBlockSlot* csharp2cuda_temp_20 = (inputs)[csharp2cuda_temp_19];
#line 1448 "WindowModule.cs"
        float csharp2cuda_temp_21 = (csharp2cuda_temp_20)->scalar_value;
#line 1448 "WindowModule.cs"
        csharp2cuda_temp_18 = (!(isfinite(csharp2cuda_temp_21)));
    }
    else
    {
#line 1448 "WindowModule.cs"
        csharp2cuda_temp_18 = false;
    }
    if (csharp2cuda_temp_18)
    {
#line 1449 "WindowModule.cs"
#line 1449 "WindowModule.cs"
        bool* csharp2cuda_temp_22 = &(valid);
        (*(csharp2cuda_temp_22) = false);
    }
#line 1450 "WindowModule.cs"
#line 1450 "WindowModule.cs"
    bool csharp2cuda_temp_23;
#line 1450 "WindowModule.cs"
    if (valid)
    {
#line 1450 "WindowModule.cs"
        csharp2cuda_temp_23 = (!(sibling));
    }
    else
    {
#line 1450 "WindowModule.cs"
        csharp2cuda_temp_23 = false;
    }
#line 1450 "WindowModule.cs"
    bool csharp2cuda_temp_24;
#line 1450 "WindowModule.cs"
    if (csharp2cuda_temp_23)
    {
#line 1450 "WindowModule.cs"
        MathBlockSlot* csharp2cuda_temp_25 = (inputs)[csharp2cuda_i32_sub(input_count, 1)];
#line 1450 "WindowModule.cs"
        float csharp2cuda_temp_26 = (csharp2cuda_temp_25)->scalar_value;
#line 1450 "WindowModule.cs"
        csharp2cuda_temp_24 = (!(isfinite(csharp2cuda_temp_26)));
    }
    else
    {
#line 1450 "WindowModule.cs"
        csharp2cuda_temp_24 = false;
    }
    if (csharp2cuda_temp_24)
    {
#line 1451 "WindowModule.cs"
#line 1451 "WindowModule.cs"
        bool* csharp2cuda_temp_27 = &(valid);
        (*(csharp2cuda_temp_27) = false);
    }
#line 1452 "WindowModule.cs"
    if ((!(valid)))
#line 1453 "WindowModule.cs"
    {
#line 1454 "WindowModule.cs"
        if (((phase) != (2)))
        {
#line 1455 "WindowModule.cs"
            mathblocks_window_publish(output, false, 0, thread);
        }
#line 1456 "WindowModule.cs"
        return;
    }
#line 1459 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_28;
#line 1459 "WindowModule.cs"
    if (((input_count) > (0)))
    {
#line 1459 "WindowModule.cs"
        csharp2cuda_temp_28 = (inputs)[0];
    }
    else
    {
#line 1459 "WindowModule.cs"
        csharp2cuda_temp_28 = ((MathBlockSlot*)(nullptr));
    }
#line 1459 "WindowModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_28;
#line 1460 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_29;
#line 1460 "WindowModule.cs"
    if (((series) > (1)))
    {
#line 1460 "WindowModule.cs"
        csharp2cuda_temp_29 = (inputs)[1];
    }
    else
    {
#line 1460 "WindowModule.cs"
        csharp2cuda_temp_29 = ((MathBlockSlot*)(nullptr));
    }
#line 1460 "WindowModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_29;
#line 1461 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_30;
#line 1461 "WindowModule.cs"
    if (masked)
    {
#line 1461 "WindowModule.cs"
        csharp2cuda_temp_30 = (inputs)[series];
    }
    else
    {
#line 1461 "WindowModule.cs"
        csharp2cuda_temp_30 = ((MathBlockSlot*)(nullptr));
    }
#line 1461 "WindowModule.cs"
    const MathBlockSlot* presence = csharp2cuda_temp_30;
#line 1462 "WindowModule.cs"
    int csharp2cuda_temp_31;
#line 1462 "WindowModule.cs"
    if (masked)
    {
#line 1462 "WindowModule.cs"
        csharp2cuda_temp_31 = csharp2cuda_i32_add(series, 1);
    }
    else
    {
#line 1462 "WindowModule.cs"
        csharp2cuda_temp_31 = series;
    }
#line 1462 "WindowModule.cs"
    int parameter_base = csharp2cuda_temp_31;
#line 1463 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_32;
#line 1463 "WindowModule.cs"
    if (((arity) > (series)))
    {
#line 1463 "WindowModule.cs"
        csharp2cuda_temp_32 = (inputs)[parameter_base];
    }
    else
    {
#line 1463 "WindowModule.cs"
        csharp2cuda_temp_32 = ((MathBlockSlot*)(nullptr));
    }
#line 1463 "WindowModule.cs"
    const MathBlockSlot* first_parameter = csharp2cuda_temp_32;
#line 1464 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_33;
#line 1464 "WindowModule.cs"
    if (((arity) > (csharp2cuda_i32_add(series, 1))))
    {
#line 1464 "WindowModule.cs"
        csharp2cuda_temp_33 = (inputs)[csharp2cuda_i32_add(parameter_base, 1)];
    }
    else
    {
#line 1464 "WindowModule.cs"
        csharp2cuda_temp_33 = ((MathBlockSlot*)(nullptr));
    }
#line 1464 "WindowModule.cs"
    const MathBlockSlot* second_parameter = csharp2cuda_temp_33;
#line 1465 "WindowModule.cs"
    int csharp2cuda_temp_34;
#line 1465 "WindowModule.cs"
    if (masked)
    {
#line 1465 "WindowModule.cs"
        csharp2cuda_temp_34 = csharp2cuda_i32_add(arity, 1);
    }
    else
    {
#line 1465 "WindowModule.cs"
        csharp2cuda_temp_34 = arity;
    }
#line 1465 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_35 = (inputs)[csharp2cuda_temp_34];
#line 1465 "WindowModule.cs"
    const MathBlockSlot* width_input = csharp2cuda_temp_35;
#line 1466 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_36;
#line 1466 "WindowModule.cs"
    if (masked)
    {
#line 1466 "WindowModule.cs"
        csharp2cuda_temp_36 = (inputs)[csharp2cuda_i32_add(arity, 2)];
    }
    else
    {
#line 1466 "WindowModule.cs"
        csharp2cuda_temp_36 = ((MathBlockSlot*)(nullptr));
    }
#line 1466 "WindowModule.cs"
    const MathBlockSlot* missing_input = csharp2cuda_temp_36;
#line 1467 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_37;
#line 1467 "WindowModule.cs"
    if (sibling)
    {
#line 1467 "WindowModule.cs"
        csharp2cuda_temp_37 = ((MathBlockSlot*)(nullptr));
    }
    else
    {
#line 1467 "WindowModule.cs"
        int csharp2cuda_temp_38;
#line 1467 "WindowModule.cs"
        if (masked)
        {
#line 1467 "WindowModule.cs"
            csharp2cuda_temp_38 = csharp2cuda_i32_add(arity, 3);
        }
        else
        {
#line 1467 "WindowModule.cs"
            csharp2cuda_temp_38 = csharp2cuda_i32_add(arity, 1);
        }
#line 1467 "WindowModule.cs"
        csharp2cuda_temp_37 = (inputs)[csharp2cuda_temp_38];
    }
#line 1467 "WindowModule.cs"
    const MathBlockSlot* fill_input = csharp2cuda_temp_37;
#line 1468 "WindowModule.cs"
    int count = (first)->count;
#line 1469 "WindowModule.cs"
    int width = 0;
#line 1470 "WindowModule.cs"
#line 1470 "WindowModule.cs"
    bool csharp2cuda_temp_39;
#line 1470 "WindowModule.cs"
    if (((((void*)(second))) != (((void*)(nullptr)))))
    {
#line 1470 "WindowModule.cs"
        int csharp2cuda_temp_40 = (second)->count;
#line 1470 "WindowModule.cs"
        csharp2cuda_temp_39 = ((csharp2cuda_temp_40) != (count));
    }
    else
    {
#line 1470 "WindowModule.cs"
        csharp2cuda_temp_39 = false;
    }
#line 1470 "WindowModule.cs"
    bool csharp2cuda_temp_41;
#line 1470 "WindowModule.cs"
    if (!(csharp2cuda_temp_39))
    {
#line 1470 "WindowModule.cs"
        bool csharp2cuda_temp_42;
#line 1470 "WindowModule.cs"
        if (((((void*)(presence))) != (((void*)(nullptr)))))
        {
#line 1470 "WindowModule.cs"
            int csharp2cuda_temp_43 = (presence)->count;
#line 1470 "WindowModule.cs"
            csharp2cuda_temp_42 = ((csharp2cuda_temp_43) != (count));
        }
        else
        {
#line 1470 "WindowModule.cs"
            csharp2cuda_temp_42 = false;
        }
#line 1470 "WindowModule.cs"
        csharp2cuda_temp_41 = csharp2cuda_temp_42;
    }
    else
    {
#line 1470 "WindowModule.cs"
        csharp2cuda_temp_41 = true;
    }
    if (csharp2cuda_temp_41)
    {
#line 1471 "WindowModule.cs"
#line 1471 "WindowModule.cs"
        bool* csharp2cuda_temp_44 = &(valid);
        (*(csharp2cuda_temp_44) = false);
    }
#line 1472 "WindowModule.cs"
#line 1472 "WindowModule.cs"
    float csharp2cuda_temp_45 = (width_input)->scalar_value;
#line 1472 "WindowModule.cs"
    int* csharp2cuda_temp_46 = &(width);
#line 1472 "WindowModule.cs"
    bool csharp2cuda_temp_47 = mathblocks_sequence_positive_integer(csharp2cuda_temp_45, csharp2cuda_temp_46);
#line 1472 "WindowModule.cs"
    bool csharp2cuda_temp_48;
#line 1472 "WindowModule.cs"
    if (!((!(csharp2cuda_temp_47))))
    {
#line 1472 "WindowModule.cs"
        csharp2cuda_temp_48 = ((width) > (count));
    }
    else
    {
#line 1472 "WindowModule.cs"
        csharp2cuda_temp_48 = true;
    }
    if (csharp2cuda_temp_48)
    {
#line 1473 "WindowModule.cs"
#line 1473 "WindowModule.cs"
        bool* csharp2cuda_temp_49 = &(valid);
        (*(csharp2cuda_temp_49) = false);
    }
#line 1474 "WindowModule.cs"
    float csharp2cuda_temp_50;
#line 1474 "WindowModule.cs"
    if (masked)
    {
#line 1474 "WindowModule.cs"
        csharp2cuda_temp_50 = (missing_input)->scalar_value;
    }
    else
    {
#line 1474 "WindowModule.cs"
        csharp2cuda_temp_50 = 0.0f;
    }
#line 1474 "WindowModule.cs"
    float missing_value = csharp2cuda_temp_50;
#line 1475 "WindowModule.cs"
#line 1475 "WindowModule.cs"
    bool csharp2cuda_temp_51;
#line 1475 "WindowModule.cs"
    if (masked)
    {
#line 1475 "WindowModule.cs"
        bool csharp2cuda_temp_52;
#line 1475 "WindowModule.cs"
        if (!((!(((missing_value) >= (0.0f))))))
        {
#line 1475 "WindowModule.cs"
            csharp2cuda_temp_52 = (!(((missing_value) < (((float)(width))))));
        }
        else
        {
#line 1475 "WindowModule.cs"
            csharp2cuda_temp_52 = true;
        }
#line 1475 "WindowModule.cs"
        bool csharp2cuda_temp_53;
#line 1475 "WindowModule.cs"
        if (!(csharp2cuda_temp_52))
        {
#line 1475 "WindowModule.cs"
            csharp2cuda_temp_53 = ((missing_value) != (truncf(missing_value)));
        }
        else
        {
#line 1475 "WindowModule.cs"
            csharp2cuda_temp_53 = true;
        }
#line 1475 "WindowModule.cs"
        csharp2cuda_temp_51 = csharp2cuda_temp_53;
    }
    else
    {
#line 1475 "WindowModule.cs"
        csharp2cuda_temp_51 = false;
    }
    if (csharp2cuda_temp_51)
    {
#line 1476 "WindowModule.cs"
#line 1476 "WindowModule.cs"
        bool* csharp2cuda_temp_54 = &(valid);
        (*(csharp2cuda_temp_54) = false);
    }
#line 1477 "WindowModule.cs"
#line 1477 "WindowModule.cs"
    int csharp2cuda_temp_55 = (output)->capacity;
    if (((count) > (csharp2cuda_temp_55)))
    {
#line 1478 "WindowModule.cs"
#line 1478 "WindowModule.cs"
        bool* csharp2cuda_temp_56 = &(valid);
        (*(csharp2cuda_temp_56) = false);
    }
#line 1479 "WindowModule.cs"
    long long csharp2cuda_temp_57;
#line 1479 "WindowModule.cs"
    if (valid)
    {
#line 1480 "WindowModule.cs"
        long long csharp2cuda_temp_58;
#line 1480 "WindowModule.cs"
        if (masked)
        {
#line 1480 "WindowModule.cs"
            csharp2cuda_temp_58 = mathblocks_window_masked_scratch_count(masked_index, width);
        }
        else
        {
#line 1480 "WindowModule.cs"
            csharp2cuda_temp_58 = mathblocks_window_scratch_count(source, width);
        }
#line 1479 "WindowModule.cs"
        csharp2cuda_temp_57 = csharp2cuda_temp_58;
    }
    else
    {
#line 1479 "WindowModule.cs"
        csharp2cuda_temp_57 = ((long long)(0));
    }
#line 1479 "WindowModule.cs"
    long long required = csharp2cuda_temp_57;
#line 1482 "WindowModule.cs"
    long long csharp2cuda_temp_59;
#line 1482 "WindowModule.cs"
    if (((scratch_capacity) < (0)))
    {
#line 1482 "WindowModule.cs"
        csharp2cuda_temp_59 = required;
    }
    else
    {
#line 1482 "WindowModule.cs"
        csharp2cuda_temp_59 = ((long long)(scratch_capacity));
    }
#line 1482 "WindowModule.cs"
    long long capacity = csharp2cuda_temp_59;
#line 1483 "WindowModule.cs"
#line 1483 "WindowModule.cs"
    bool csharp2cuda_temp_60;
#line 1483 "WindowModule.cs"
    if (!(((required) > (capacity))))
    {
#line 1483 "WindowModule.cs"
        bool csharp2cuda_temp_61;
#line 1483 "WindowModule.cs"
        if (((required) > (((long long)(0)))))
        {
#line 1483 "WindowModule.cs"
            unsigned long long csharp2cuda_temp_62 = (output)->scratch_pointer;
#line 1483 "WindowModule.cs"
            csharp2cuda_temp_61 = ((csharp2cuda_temp_62) == (((unsigned long long)(0))));
        }
        else
        {
#line 1483 "WindowModule.cs"
            csharp2cuda_temp_61 = false;
        }
#line 1483 "WindowModule.cs"
        csharp2cuda_temp_60 = csharp2cuda_temp_61;
    }
    else
    {
#line 1483 "WindowModule.cs"
        csharp2cuda_temp_60 = true;
    }
    if (csharp2cuda_temp_60)
    {
#line 1484 "WindowModule.cs"
#line 1484 "WindowModule.cs"
        bool* csharp2cuda_temp_63 = &(valid);
        (*(csharp2cuda_temp_63) = false);
    }
#line 1485 "WindowModule.cs"
    if (((phase) != (2)))
    {
#line 1486 "WindowModule.cs"
        mathblocks_window_publish(output, valid, count, thread);
    }
#line 1487 "WindowModule.cs"
#line 1487 "WindowModule.cs"
    bool csharp2cuda_temp_64;
#line 1487 "WindowModule.cs"
    if (!((!(valid))))
    {
#line 1487 "WindowModule.cs"
        csharp2cuda_temp_64 = ((phase) == (1));
    }
    else
    {
#line 1487 "WindowModule.cs"
        csharp2cuda_temp_64 = true;
    }
    if (csharp2cuda_temp_64)
    {
#line 1488 "WindowModule.cs"
        return;
    }
#line 1491 "WindowModule.cs"
    if (((phase) == (0)))
    {
#line 1492 "WindowModule.cs"
        __syncthreads();
    }
#line 1494 "WindowModule.cs"
    int missing = csharp2cuda_f64_to_i32(missing_value);
#line 1495 "WindowModule.cs"
    float csharp2cuda_temp_65;
#line 1495 "WindowModule.cs"
    if (sibling)
    {
#line 1495 "WindowModule.cs"
        csharp2cuda_temp_65 = 0.0f;
    }
    else
    {
#line 1495 "WindowModule.cs"
        csharp2cuda_temp_65 = (fill_input)->scalar_value;
    }
#line 1495 "WindowModule.cs"
    float fill = csharp2cuda_temp_65;
#line 1496 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_66 = (first)->data_pointer;
#line 1496 "WindowModule.cs"
    float* a = ((float*)(csharp2cuda_temp_66));
#line 1497 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_67 = (first)->data_pointer;
#line 1497 "WindowModule.cs"
    int* flags = ((int*)(csharp2cuda_temp_67));
#line 1498 "WindowModule.cs"
    float* csharp2cuda_temp_68;
#line 1498 "WindowModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 1498 "WindowModule.cs"
        csharp2cuda_temp_68 = ((float*)(nullptr));
    }
    else
    {
#line 1498 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_69 = (second)->data_pointer;
#line 1498 "WindowModule.cs"
        csharp2cuda_temp_68 = ((float*)(csharp2cuda_temp_69));
    }
#line 1498 "WindowModule.cs"
    float* b = csharp2cuda_temp_68;
#line 1499 "WindowModule.cs"
    int* csharp2cuda_temp_70;
#line 1499 "WindowModule.cs"
    if (((((void*)(presence))) == (((void*)(nullptr)))))
    {
#line 1499 "WindowModule.cs"
        csharp2cuda_temp_70 = ((int*)(nullptr));
    }
    else
    {
#line 1499 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_71 = (presence)->data_pointer;
#line 1499 "WindowModule.cs"
        csharp2cuda_temp_70 = ((int*)(csharp2cuda_temp_71));
    }
#line 1499 "WindowModule.cs"
    int* present = csharp2cuda_temp_70;
#line 1500 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_72 = (output)->data_pointer;
#line 1500 "WindowModule.cs"
    float* result = ((float*)(csharp2cuda_temp_72));
#line 1501 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_73 = (output)->data_pointer;
#line 1501 "WindowModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_73));
#line 1502 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_74 = (output)->scratch_pointer;
#line 1502 "WindowModule.cs"
    float* scratch = csharp2cuda_pointer_add(((float*)(csharp2cuda_temp_74)), csharp2cuda_i32_mul(thread, csharp2cuda_i32_from_bits(capacity)));
#line 1503 "WindowModule.cs"
    float* csharp2cuda_temp_75;
#line 1503 "WindowModule.cs"
    if (masked)
    {
#line 1503 "WindowModule.cs"
        csharp2cuda_temp_75 = scratch;
    }
    else
    {
#line 1503 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_76 = (output)->scratch_pointer;
#line 1503 "WindowModule.cs"
        csharp2cuda_temp_75 = csharp2cuda_pointer_add(((float*)(csharp2cuda_temp_76)), thread);
    }
#line 1503 "WindowModule.cs"
    float* strided_scratch = csharp2cuda_temp_75;
#line 1504 "WindowModule.cs"
    int csharp2cuda_temp_77;
#line 1504 "WindowModule.cs"
    if (masked)
    {
#line 1504 "WindowModule.cs"
        csharp2cuda_temp_77 = 1;
    }
    else
    {
#line 1504 "WindowModule.cs"
        csharp2cuda_temp_77 = threads;
    }
#line 1504 "WindowModule.cs"
    int scratch_stride = csharp2cuda_temp_77;
#line 1505 "WindowModule.cs"
    int csharp2cuda_temp_78;
#line 1505 "WindowModule.cs"
    if (masked)
    {
#line 1505 "WindowModule.cs"
        csharp2cuda_temp_78 = csharp2cuda_i32_from_bits(mathblocks_window_scratch_count(source, width));
    }
    else
    {
#line 1505 "WindowModule.cs"
        csharp2cuda_temp_78 = 0;
    }
#line 1505 "WindowModule.cs"
    int base_count = csharp2cuda_temp_78;
#line 1506 "WindowModule.cs"
    int csharp2cuda_temp_79;
#line 1506 "WindowModule.cs"
    if (((source) == (25)))
    {
#line 1506 "WindowModule.cs"
        csharp2cuda_temp_79 = 0;
    }
    else
    {
#line 1506 "WindowModule.cs"
        csharp2cuda_temp_79 = series;
    }
#line 1506 "WindowModule.cs"
    int float_series = csharp2cuda_temp_79;
#line 1507 "WindowModule.cs"
    float* gathered_first = csharp2cuda_pointer_add(scratch, base_count);
#line 1508 "WindowModule.cs"
    float* gathered_second = csharp2cuda_pointer_add(gathered_first, width);
#line 1509 "WindowModule.cs"
    int* offsets = ((int*)(csharp2cuda_pointer_add(gathered_first, csharp2cuda_i32_mul(float_series, width))));
#line 1510 "WindowModule.cs"
    int* gathered_flags = csharp2cuda_pointer_add(offsets, width);
#line 1511 "WindowModule.cs"
    bool csharp2cuda_temp_80;
#line 1511 "WindowModule.cs"
    if (!(((source) == (49))))
    {
#line 1511 "WindowModule.cs"
        csharp2cuda_temp_80 = ((source) == (50));
    }
    else
    {
#line 1511 "WindowModule.cs"
        csharp2cuda_temp_80 = true;
    }
#line 1511 "WindowModule.cs"
    int csharp2cuda_temp_81;
#line 1511 "WindowModule.cs"
    if (csharp2cuda_temp_80)
    {
#line 1511 "WindowModule.cs"
        csharp2cuda_temp_81 = 1;
    }
    else
    {
#line 1511 "WindowModule.cs"
        csharp2cuda_temp_81 = 0;
    }
#line 1511 "WindowModule.cs"
    int maps_index = csharp2cuda_temp_81;
#line 1512 "WindowModule.cs"
#line 1512 "WindowModule.cs"
    bool csharp2cuda_temp_82;
#line 1512 "WindowModule.cs"
    if (masked)
    {
#line 1512 "WindowModule.cs"
        bool csharp2cuda_temp_83;
#line 1512 "WindowModule.cs"
        if (!(((source) == (42))))
        {
#line 1512 "WindowModule.cs"
            csharp2cuda_temp_83 = ((source) == (43));
        }
        else
        {
#line 1512 "WindowModule.cs"
            csharp2cuda_temp_83 = true;
        }
#line 1512 "WindowModule.cs"
        bool csharp2cuda_temp_84;
#line 1512 "WindowModule.cs"
        if (!(csharp2cuda_temp_83))
        {
#line 1512 "WindowModule.cs"
            csharp2cuda_temp_84 = ((source) == (49));
        }
        else
        {
#line 1512 "WindowModule.cs"
            csharp2cuda_temp_84 = true;
        }
#line 1512 "WindowModule.cs"
        bool csharp2cuda_temp_85;
#line 1512 "WindowModule.cs"
        if (!(csharp2cuda_temp_84))
        {
#line 1512 "WindowModule.cs"
            csharp2cuda_temp_85 = ((source) == (50));
        }
        else
        {
#line 1512 "WindowModule.cs"
            csharp2cuda_temp_85 = true;
        }
#line 1512 "WindowModule.cs"
        csharp2cuda_temp_82 = csharp2cuda_temp_85;
    }
    else
    {
#line 1512 "WindowModule.cs"
        csharp2cuda_temp_82 = false;
    }
    if (csharp2cuda_temp_82)
#line 1513 "WindowModule.cs"
    {
#line 1514 "WindowModule.cs"
        int chunk = csharp2cuda_i32_div(csharp2cuda_i32_sub(csharp2cuda_i32_add(count, threads), 1), threads);
#line 1515 "WindowModule.cs"
        int begin = csharp2cuda_i32_mul(thread, chunk);
#line 1516 "WindowModule.cs"
        int stop = csharp2cuda_i32_add(begin, chunk);
#line 1517 "WindowModule.cs"
        if (((stop) > (count)))
        {
#line 1518 "WindowModule.cs"
#line 1518 "WindowModule.cs"
            int* csharp2cuda_temp_86 = &(stop);
            (*(csharp2cuda_temp_86) = count);
        }
#line 1519 "WindowModule.cs"
        if (((begin) < (stop)))
        {
#line 1520 "WindowModule.cs"
#line 1525 "WindowModule.cs"
            bool csharp2cuda_temp_87;
#line 1525 "WindowModule.cs"
            if (!(((source) == (43))))
            {
#line 1525 "WindowModule.cs"
                csharp2cuda_temp_87 = ((source) == (49));
            }
            else
            {
#line 1525 "WindowModule.cs"
                csharp2cuda_temp_87 = true;
            }
#line 1526 "WindowModule.cs"
            bool csharp2cuda_temp_88;
#line 1526 "WindowModule.cs"
            if (!(((source) == (49))))
            {
#line 1526 "WindowModule.cs"
                csharp2cuda_temp_88 = ((source) == (50));
            }
            else
            {
#line 1526 "WindowModule.cs"
                csharp2cuda_temp_88 = true;
            }
#line 1533 "WindowModule.cs"
            unsigned long long csharp2cuda_temp_89 = (output)->data_pointer;
            cs2cuda_Supprocom_MathBlocks_MathBlockMaskedExtreme_Rows_cace072bef961918(a, present, width, missing, csharp2cuda_temp_87, csharp2cuda_temp_88, begin, stop, offsets, fill, sibling, result, ((int*)(csharp2cuda_temp_89)));
        }
#line 1534 "WindowModule.cs"
        if (((begin) < (stop)))
        {
#line 1535 "WindowModule.cs"
            mathblocks_window_clear_owned(a, begin, stop, output);
        }
#line 1536 "WindowModule.cs"
        return;
    }
#line 1538 "WindowModule.cs"
#line 1538 "WindowModule.cs"
    bool csharp2cuda_temp_90;
#line 1538 "WindowModule.cs"
    if ((!(masked)))
    {
#line 1538 "WindowModule.cs"
        bool csharp2cuda_temp_91;
#line 1538 "WindowModule.cs"
        if (!(((source) == (47))))
        {
#line 1538 "WindowModule.cs"
            csharp2cuda_temp_91 = ((source) == (48));
        }
        else
        {
#line 1538 "WindowModule.cs"
            csharp2cuda_temp_91 = true;
        }
#line 1538 "WindowModule.cs"
        bool csharp2cuda_temp_92;
#line 1538 "WindowModule.cs"
        if (!(csharp2cuda_temp_91))
        {
#line 1538 "WindowModule.cs"
            csharp2cuda_temp_92 = ((source) >= (53));
        }
        else
        {
#line 1538 "WindowModule.cs"
            csharp2cuda_temp_92 = true;
        }
#line 1538 "WindowModule.cs"
        csharp2cuda_temp_90 = csharp2cuda_temp_92;
    }
    else
    {
#line 1538 "WindowModule.cs"
        csharp2cuda_temp_90 = false;
    }
    if (csharp2cuda_temp_90)
#line 1539 "WindowModule.cs"
    {
#line 1541 "WindowModule.cs"
        long long rows_per_thread = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(count)), ((long long)(threads))), ((long long)(1))), ((long long)(threads)));
#line 1542 "WindowModule.cs"
        long long first_row = csharp2cuda_i64_mul(((long long)(thread)), rows_per_thread);
#line 1543 "WindowModule.cs"
        if (((first_row) >= (((long long)(count)))))
        {
#line 1544 "WindowModule.cs"
            return;
        }
#line 1545 "WindowModule.cs"
        long long csharp2cuda_temp_93;
#line 1545 "WindowModule.cs"
        if (((csharp2cuda_i64_sub(((long long)(count)), first_row)) < (rows_per_thread)))
        {
#line 1545 "WindowModule.cs"
            csharp2cuda_temp_93 = ((long long)(count));
        }
        else
        {
#line 1545 "WindowModule.cs"
            csharp2cuda_temp_93 = csharp2cuda_i64_add(first_row, rows_per_thread);
        }
#line 1545 "WindowModule.cs"
        long long last_row = csharp2cuda_temp_93;
#line 1546 "WindowModule.cs"
        if (((source) >= (53)))
#line 1547 "WindowModule.cs"
        {
#line 1548 "WindowModule.cs"
            mathblocks_window_accurate_rows(source, a, width, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), fill, sibling, result, boolean_result, ((long long*)(scratch)));
        }
        else
#line 1561 "WindowModule.cs"
        {
#line 1562 "WindowModule.cs"
#line 1565 "WindowModule.cs"
            float csharp2cuda_temp_94;
#line 1565 "WindowModule.cs"
            if (((source) == (47)))
            {
#line 1565 "WindowModule.cs"
                csharp2cuda_temp_94 = 0.5f;
            }
            else
            {
#line 1565 "WindowModule.cs"
                csharp2cuda_temp_94 = (first_parameter)->scalar_value;
            }
            mathblocks_window_sorted_rows(a, width, csharp2cuda_temp_94, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), fill, sibling, result, boolean_result, scratch);
        }
#line 1574 "WindowModule.cs"
        mathblocks_window_clear_owned(a, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), output);
#line 1575 "WindowModule.cs"
        return;
    }
#line 1577 "WindowModule.cs"
    bool finite = true;
#line 1578 "WindowModule.cs"
    {
#line 1578 "WindowModule.cs"
        int end = thread;
        while (true)
        {
            if (!(((end) < (count))))
                break;
#line 1579 "WindowModule.cs"
            {
#line 1580 "WindowModule.cs"
                bool row_valid = false;
#line 1581 "WindowModule.cs"
                float value = 0.0f;
#line 1582 "WindowModule.cs"
                if (((end) >= (csharp2cuda_i32_sub(width, 1))))
#line 1583 "WindowModule.cs"
                {
#line 1584 "WindowModule.cs"
                    int start = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
#line 1585 "WindowModule.cs"
                    int csharp2cuda_temp_97;
#line 1585 "WindowModule.cs"
                    if (masked)
                    {
#line 1585 "WindowModule.cs"
                        csharp2cuda_temp_97 = cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_Row_a013e119fec906fb(present, end, width, missing, offsets);
                    }
                    else
                    {
#line 1585 "WindowModule.cs"
                        csharp2cuda_temp_97 = width;
                    }
#line 1585 "WindowModule.cs"
                    int window_count = csharp2cuda_temp_97;
#line 1588 "WindowModule.cs"
                    if (((window_count) >= (0)))
#line 1589 "WindowModule.cs"
                    {
#line 1590 "WindowModule.cs"
                        float* window_a = csharp2cuda_pointer_add(a, start);
#line 1591 "WindowModule.cs"
                        float* csharp2cuda_temp_98;
#line 1591 "WindowModule.cs"
                        if (((((void*)(b))) == (((void*)(nullptr)))))
                        {
#line 1591 "WindowModule.cs"
                            csharp2cuda_temp_98 = a;
                        }
                        else
                        {
#line 1591 "WindowModule.cs"
                            csharp2cuda_temp_98 = csharp2cuda_pointer_add(b, start);
                        }
#line 1591 "WindowModule.cs"
                        float* window_b = csharp2cuda_temp_98;
#line 1592 "WindowModule.cs"
                        int* window_flags = csharp2cuda_pointer_add(flags, start);
#line 1593 "WindowModule.cs"
                        if (masked)
#line 1594 "WindowModule.cs"
                        {
#line 1595 "WindowModule.cs"
                            if (((source) == (25)))
#line 1596 "WindowModule.cs"
                            {
#line 1597 "WindowModule.cs"
#line 1597 "WindowModule.cs"
                                unsigned long long csharp2cuda_temp_99 = (first)->data_pointer;
                                cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_GatherFlags_65ed1edc65eb1945(((int*)(csharp2cuda_temp_99)), start, offsets, window_count, gathered_flags);
#line 1598 "WindowModule.cs"
#line 1598 "WindowModule.cs"
                                int** csharp2cuda_temp_100 = &(window_flags);
                                (*(csharp2cuda_temp_100) = ((int*)(gathered_flags)));
                            }
                            else
#line 1601 "WindowModule.cs"
                            {
#line 1602 "WindowModule.cs"
                                cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_GatherValues_2a8392fabd147ae0(a, start, offsets, window_count, gathered_first);
#line 1603 "WindowModule.cs"
#line 1603 "WindowModule.cs"
                                float** csharp2cuda_temp_101 = &(window_a);
                                (*(csharp2cuda_temp_101) = gathered_first);
#line 1604 "WindowModule.cs"
                                if (((series) > (1)))
#line 1605 "WindowModule.cs"
                                {
#line 1606 "WindowModule.cs"
                                    cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_GatherValues_2a8392fabd147ae0(b, start, offsets, window_count, gathered_second);
#line 1607 "WindowModule.cs"
#line 1607 "WindowModule.cs"
                                    float** csharp2cuda_temp_102 = &(window_b);
                                    (*(csharp2cuda_temp_102) = gathered_second);
                                }
                            }
                        }
#line 1611 "WindowModule.cs"
#line 1611 "WindowModule.cs"
                        bool* csharp2cuda_temp_103 = &(row_valid);
#line 1622 "WindowModule.cs"
                        float* csharp2cuda_temp_104 = &(value);
#line 1611 "WindowModule.cs"
                        bool csharp2cuda_temp_105 = mathblocks_window_value(source, window_a, window_b, window_flags, window_count, first_parameter, second_parameter, scratch, strided_scratch, scratch_stride, csharp2cuda_temp_104);
                        (*(csharp2cuda_temp_103) = csharp2cuda_temp_105);
#line 1623 "WindowModule.cs"
#line 1623 "WindowModule.cs"
                        bool csharp2cuda_temp_106;
#line 1623 "WindowModule.cs"
                        if (masked)
                        {
#line 1623 "WindowModule.cs"
                            csharp2cuda_temp_106 = row_valid;
                        }
                        else
                        {
#line 1623 "WindowModule.cs"
                            csharp2cuda_temp_106 = false;
                        }
                        if (csharp2cuda_temp_106)
                        {
#line 1624 "WindowModule.cs"
#line 1624 "WindowModule.cs"
                            float* csharp2cuda_temp_107 = &(value);
#line 1624 "WindowModule.cs"
                            float csharp2cuda_temp_108 = cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_Result_890e983a7be64da4(maps_index, value, offsets, window_count);
                            (*(csharp2cuda_temp_107) = csharp2cuda_temp_108);
                        }
                    }
                }
#line 1628 "WindowModule.cs"
#line 1628 "WindowModule.cs"
                bool* csharp2cuda_temp_109 = &(finite);
#line 1628 "WindowModule.cs"
                bool csharp2cuda_temp_110;
#line 1628 "WindowModule.cs"
                if (finite)
                {
#line 1628 "WindowModule.cs"
                    bool csharp2cuda_temp_111;
#line 1628 "WindowModule.cs"
                    if (!(((source) == (25))))
                    {
#line 1628 "WindowModule.cs"
                        float csharp2cuda_temp_112 = (a)[end];
#line 1628 "WindowModule.cs"
                        csharp2cuda_temp_111 = isfinite(csharp2cuda_temp_112);
                    }
                    else
                    {
#line 1628 "WindowModule.cs"
                        csharp2cuda_temp_111 = true;
                    }
#line 1628 "WindowModule.cs"
                    csharp2cuda_temp_110 = csharp2cuda_temp_111;
                }
                else
                {
#line 1628 "WindowModule.cs"
                    csharp2cuda_temp_110 = false;
                }
#line 1628 "WindowModule.cs"
                bool csharp2cuda_temp_113;
#line 1628 "WindowModule.cs"
                if (csharp2cuda_temp_110)
                {
#line 1628 "WindowModule.cs"
                    bool csharp2cuda_temp_114;
#line 1628 "WindowModule.cs"
                    if (!(((((void*)(b))) == (((void*)(nullptr))))))
                    {
#line 1628 "WindowModule.cs"
                        float csharp2cuda_temp_115 = (b)[end];
#line 1628 "WindowModule.cs"
                        csharp2cuda_temp_114 = isfinite(csharp2cuda_temp_115);
                    }
                    else
                    {
#line 1628 "WindowModule.cs"
                        csharp2cuda_temp_114 = true;
                    }
#line 1628 "WindowModule.cs"
                    csharp2cuda_temp_113 = csharp2cuda_temp_114;
                }
                else
                {
#line 1628 "WindowModule.cs"
                    csharp2cuda_temp_113 = false;
                }
                (*(csharp2cuda_temp_109) = csharp2cuda_temp_113);
#line 1629 "WindowModule.cs"
                if (sibling)
                {
#line 1630 "WindowModule.cs"
#line 1630 "WindowModule.cs"
                    int* csharp2cuda_temp_116 = &((boolean_result)[end]);
                    (*(csharp2cuda_temp_116) = row_valid);
                }
                else
                {
#line 1632 "WindowModule.cs"
#line 1632 "WindowModule.cs"
                    float* csharp2cuda_temp_117 = &((result)[end]);
#line 1632 "WindowModule.cs"
                    float csharp2cuda_temp_118;
#line 1632 "WindowModule.cs"
                    if (row_valid)
                    {
#line 1632 "WindowModule.cs"
                        csharp2cuda_temp_118 = value;
                    }
                    else
                    {
#line 1632 "WindowModule.cs"
                        csharp2cuda_temp_118 = fill;
                    }
                    (*(csharp2cuda_temp_117) = csharp2cuda_temp_118);
                }
            }
#line 1578 "WindowModule.cs"
            int* csharp2cuda_temp_95 = &(end);
#line 1578 "WindowModule.cs"
            int csharp2cuda_temp_96 = *(csharp2cuda_temp_95);
            (*(csharp2cuda_temp_95) = csharp2cuda_i32_add(csharp2cuda_temp_96, threads));
        }
    }
#line 1634 "WindowModule.cs"
    if ((!(finite)))
    {
#line 1635 "WindowModule.cs"
        atomicExch(&((output)->valid), 0);
    }
}

#line 203 "WindowModule.cs"
__device__ long long mathblocks_window_scratch_count(int source, int width)
#line 205 "WindowModule.cs"
{
#line 206 "WindowModule.cs"
    long long count = ((long long)(width));
#line 207 "WindowModule.cs"
    switch (source)
    {
#line 209 "WindowModule.cs"
        case 44:
        case 47:
        case 48:
#line 212 "WindowModule.cs"
            return count;
#line 213 "WindowModule.cs"
        case 2:
        case 3:
        case 4:
        case 8:
        case 21:
#line 218 "WindowModule.cs"
            return csharp2cuda_i64_mul(count, ((long long)(2)));
#line 219 "WindowModule.cs"
        case 22:
#line 220 "WindowModule.cs"
            return csharp2cuda_i64_mul(count, csharp2cuda_i64_sub(count, ((long long)(1))));
#line 221 "WindowModule.cs"
        case 15:
#line 222 "WindowModule.cs"
            return csharp2cuda_i64_mul(count, csharp2cuda_i64_add(count, ((long long)(1))));
#line 223 "WindowModule.cs"
        case 53:
        case 54:
#line 225 "WindowModule.cs"
            return ((long long)(118));
#line 226 "WindowModule.cs"
        case 55:
        case 56:
        case 57:
        case 58:
#line 230 "WindowModule.cs"
            return ((long long)(236));
#line 231 "WindowModule.cs"
        default:
#line 232 "WindowModule.cs"
            return ((long long)(0));
    }
}

#line 419 "WindowModule.cs"
__device__ float mathblocks_window_scratch_median(float* scratch, int count)
#line 421 "WindowModule.cs"
{
#line 422 "WindowModule.cs"
    float* sorted = mathblocks_stable_merge_sort(scratch, csharp2cuda_pointer_add(scratch, count), count, false);
#line 423 "WindowModule.cs"
    return mathblocks_statistics_sorted_quantile(sorted, count, 0.5f);
}

#line 178 "WindowModule.cs"
__device__ int mathblocks_window_series_count(int source)
#line 180 "WindowModule.cs"
{
#line 181 "WindowModule.cs"
    switch (source)
    {
#line 183 "WindowModule.cs"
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
#line 195 "WindowModule.cs"
            return 2;
#line 196 "WindowModule.cs"
        default:
#line 197 "WindowModule.cs"
            return 1;
    }
}

#line 338 "WindowModule.cs"
__device__ float mathblocks_window_sorted_rank(const float* sorted, int count, float value)
#line 340 "WindowModule.cs"
{
#line 341 "WindowModule.cs"
    int low = 0;
#line 342 "WindowModule.cs"
    int high = count;
#line 343 "WindowModule.cs"
    while (true)
    {
        if (!(((low) < (high))))
            break;
#line 344 "WindowModule.cs"
        {
#line 345 "WindowModule.cs"
            int csharp2cuda_temp_0 = csharp2cuda_i32_div(csharp2cuda_i32_sub(high, low), 2);
#line 345 "WindowModule.cs"
            int middle = csharp2cuda_i32_add(low, csharp2cuda_temp_0);
#line 346 "WindowModule.cs"
#line 346 "WindowModule.cs"
            float csharp2cuda_temp_1 = (sorted)[middle];
            if (((csharp2cuda_temp_1) < (value)))
            {
#line 347 "WindowModule.cs"
#line 347 "WindowModule.cs"
                int* csharp2cuda_temp_2 = &(low);
                (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(middle, 1));
            }
            else
            {
#line 349 "WindowModule.cs"
#line 349 "WindowModule.cs"
                int* csharp2cuda_temp_3 = &(high);
                (*(csharp2cuda_temp_3) = middle);
            }
        }
    }
#line 351 "WindowModule.cs"
    int lower = low;
#line 352 "WindowModule.cs"
#line 352 "WindowModule.cs"
    int* csharp2cuda_temp_4 = &(high);
    (*(csharp2cuda_temp_4) = count);
#line 353 "WindowModule.cs"
    while (true)
    {
        if (!(((low) < (high))))
            break;
#line 354 "WindowModule.cs"
        {
#line 355 "WindowModule.cs"
            int csharp2cuda_temp_5 = csharp2cuda_i32_div(csharp2cuda_i32_sub(high, low), 2);
#line 355 "WindowModule.cs"
            int middle = csharp2cuda_i32_add(low, csharp2cuda_temp_5);
#line 356 "WindowModule.cs"
#line 356 "WindowModule.cs"
            float csharp2cuda_temp_6 = (sorted)[middle];
            if (((csharp2cuda_temp_6) > (value)))
            {
#line 357 "WindowModule.cs"
#line 357 "WindowModule.cs"
                int* csharp2cuda_temp_7 = &(high);
                (*(csharp2cuda_temp_7) = middle);
            }
            else
            {
#line 359 "WindowModule.cs"
#line 359 "WindowModule.cs"
                int* csharp2cuda_temp_8 = &(low);
                (*(csharp2cuda_temp_8) = csharp2cuda_i32_add(middle, 1));
            }
        }
    }
#line 361 "WindowModule.cs"
    int equal = csharp2cuda_i32_sub(low, lower);
#line 362 "WindowModule.cs"
#line 362 "WindowModule.cs"
    float csharp2cuda_temp_9 = __fdiv_rn(__fadd_rn(((float)(equal)), 1.0f), 2.0f);
    return __fadd_rn(((float)(lower)), csharp2cuda_temp_9);
}

#line 1197 "WindowModule.cs"
__device__ void mathblocks_window_sorted_rows(
    const float* x,
    int width,
    float probability,
    int first_row,
    int last_row,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    float* sorted)
#line 1209 "WindowModule.cs"
{
#line 1210 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 1210 "WindowModule.cs"
    if (!(((probability) < (0.0f))))
    {
#line 1210 "WindowModule.cs"
        csharp2cuda_temp_0 = ((probability) > (1.0f));
    }
    else
    {
#line 1210 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 1210 "WindowModule.cs"
    bool probability_valid = (!(csharp2cuda_temp_0));
#line 1211 "WindowModule.cs"
    int csharp2cuda_temp_1;
#line 1211 "WindowModule.cs"
    if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1)) < (0)))
    {
#line 1211 "WindowModule.cs"
        csharp2cuda_temp_1 = 0;
    }
    else
    {
#line 1211 "WindowModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1);
    }
#line 1211 "WindowModule.cs"
    int begin = csharp2cuda_temp_1;
#line 1212 "WindowModule.cs"
    int size = 0;
#line 1213 "WindowModule.cs"
    {
#line 1213 "WindowModule.cs"
        int row = begin;
        while (true)
        {
            if (!(((row) < (last_row))))
                break;
#line 1214 "WindowModule.cs"
            {
#line 1215 "WindowModule.cs"
                if (((csharp2cuda_i32_sub(row, width)) >= (begin)))
#line 1216 "WindowModule.cs"
                {
#line 1217 "WindowModule.cs"
                    float leaving = (x)[csharp2cuda_i32_sub(row, width)];
#line 1218 "WindowModule.cs"
                    int low = 0;
#line 1219 "WindowModule.cs"
                    int high = size;
#line 1220 "WindowModule.cs"
                    while (true)
                    {
                        if (!(((low) < (high))))
                            break;
#line 1221 "WindowModule.cs"
                        {
#line 1222 "WindowModule.cs"
                            int middle = csharp2cuda_i32_div(csharp2cuda_i32_add(low, high), 2);
#line 1223 "WindowModule.cs"
#line 1223 "WindowModule.cs"
                            float csharp2cuda_temp_3 = (sorted)[middle];
                            if (((csharp2cuda_temp_3) < (leaving)))
                            {
#line 1224 "WindowModule.cs"
#line 1224 "WindowModule.cs"
                                int* csharp2cuda_temp_4 = &(low);
                                (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(middle, 1));
                            }
                            else
                            {
#line 1226 "WindowModule.cs"
#line 1226 "WindowModule.cs"
                                int* csharp2cuda_temp_5 = &(high);
                                (*(csharp2cuda_temp_5) = middle);
                            }
                        }
                    }
#line 1228 "WindowModule.cs"
                    {
#line 1228 "WindowModule.cs"
                        int index = low;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_sub(size, 1)))))
                                break;
#line 1229 "WindowModule.cs"
#line 1229 "WindowModule.cs"
                            float* csharp2cuda_temp_7 = &((sorted)[index]);
#line 1229 "WindowModule.cs"
                            float csharp2cuda_temp_8 = (sorted)[csharp2cuda_i32_add(index, 1)];
                            (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 1228 "WindowModule.cs"
                            int* csharp2cuda_temp_6 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                        }
                    }
#line 1230 "WindowModule.cs"
#line 1230 "WindowModule.cs"
                    int* csharp2cuda_temp_9 = &(size);
                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_9));
                }
#line 1232 "WindowModule.cs"
                float entering = (x)[row];
#line 1233 "WindowModule.cs"
                int position = size;
#line 1234 "WindowModule.cs"
                while (true)
                {
#line 1234 "WindowModule.cs"
                    bool csharp2cuda_temp_10;
#line 1234 "WindowModule.cs"
                    if (((position) > (0)))
                    {
#line 1234 "WindowModule.cs"
                        float csharp2cuda_temp_11 = (sorted)[csharp2cuda_i32_sub(position, 1)];
#line 1234 "WindowModule.cs"
                        csharp2cuda_temp_10 = ((csharp2cuda_temp_11) > (entering));
                    }
                    else
                    {
#line 1234 "WindowModule.cs"
                        csharp2cuda_temp_10 = false;
                    }
                    if (!(csharp2cuda_temp_10))
                        break;
#line 1235 "WindowModule.cs"
                    {
#line 1236 "WindowModule.cs"
#line 1236 "WindowModule.cs"
                        float* csharp2cuda_temp_12 = &((sorted)[position]);
#line 1236 "WindowModule.cs"
                        float csharp2cuda_temp_13 = (sorted)[csharp2cuda_i32_sub(position, 1)];
                        (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
#line 1237 "WindowModule.cs"
#line 1237 "WindowModule.cs"
                        int* csharp2cuda_temp_14 = &(position);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_14));
                    }
                }
#line 1239 "WindowModule.cs"
#line 1239 "WindowModule.cs"
                float* csharp2cuda_temp_15 = &((sorted)[position]);
                (*(csharp2cuda_temp_15) = entering);
#line 1240 "WindowModule.cs"
#line 1240 "WindowModule.cs"
                int* csharp2cuda_temp_16 = &(size);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
#line 1241 "WindowModule.cs"
                if (((row) < (first_row)))
                {
#line 1242 "WindowModule.cs"
                    goto csharp2cuda_for_continue_1;
                }
#line 1243 "WindowModule.cs"
                bool computed = false;
#line 1244 "WindowModule.cs"
                float value = 0.0f;
#line 1245 "WindowModule.cs"
#line 1245 "WindowModule.cs"
                bool csharp2cuda_temp_17;
#line 1245 "WindowModule.cs"
                if (((row) >= (csharp2cuda_i32_sub(width, 1))))
                {
#line 1245 "WindowModule.cs"
                    csharp2cuda_temp_17 = probability_valid;
                }
                else
                {
#line 1245 "WindowModule.cs"
                    csharp2cuda_temp_17 = false;
                }
                if (csharp2cuda_temp_17)
#line 1246 "WindowModule.cs"
                {
#line 1247 "WindowModule.cs"
#line 1247 "WindowModule.cs"
                    float* csharp2cuda_temp_18 = &(value);
                    (*(csharp2cuda_temp_18) = mathblocks_statistics_sorted_quantile(sorted, width, probability));
#line 1248 "WindowModule.cs"
#line 1248 "WindowModule.cs"
                    bool* csharp2cuda_temp_19 = &(computed);
                    (*(csharp2cuda_temp_19) = isfinite(value));
                }
#line 1250 "WindowModule.cs"
                if (sibling)
                {
#line 1251 "WindowModule.cs"
#line 1251 "WindowModule.cs"
                    int* csharp2cuda_temp_20 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_20) = computed);
                }
                else
                {
#line 1253 "WindowModule.cs"
#line 1253 "WindowModule.cs"
                    float* csharp2cuda_temp_21 = &((result)[row]);
#line 1253 "WindowModule.cs"
                    float csharp2cuda_temp_22;
#line 1253 "WindowModule.cs"
                    if (computed)
                    {
#line 1253 "WindowModule.cs"
                        csharp2cuda_temp_22 = value;
                    }
                    else
                    {
#line 1253 "WindowModule.cs"
                        csharp2cuda_temp_22 = fill;
                    }
                    (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
                }
            }
            csharp2cuda_for_continue_1:
#line 1213 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
}

#line 145 "WindowModule.cs"
__device__ int mathblocks_window_source_arity(int source)
#line 147 "WindowModule.cs"
{
#line 148 "WindowModule.cs"
    switch (source)
    {
#line 150 "WindowModule.cs"
        case 34:
#line 151 "WindowModule.cs"
            return 3;
#line 152 "WindowModule.cs"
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
#line 172 "WindowModule.cs"
            return 2;
#line 173 "WindowModule.cs"
        default:
#line 174 "WindowModule.cs"
            return 1;
    }
}

#line 810 "WindowModule.cs"
__device__ void mathblocks_window_split(float a, float* high, float* low)
#line 812 "WindowModule.cs"
{
#line 813 "WindowModule.cs"
    float c = __fmul_rn(4097.0f, a);
#line 814 "WindowModule.cs"
#line 814 "WindowModule.cs"
    float* csharp2cuda_temp_0 = high;
    (*(csharp2cuda_temp_0) = __fsub_rn(c, __fsub_rn(c, a)));
#line 815 "WindowModule.cs"
#line 815 "WindowModule.cs"
    float* csharp2cuda_temp_1 = low;
#line 815 "WindowModule.cs"
    float csharp2cuda_temp_2 = *(high);
    (*(csharp2cuda_temp_1) = __fsub_rn(a, csharp2cuda_temp_2));
}

#line 1033 "WindowModule.cs"
__device__ void mathblocks_window_square(float h, float l, float* sh, float* sl)
#line 1035 "WindowModule.cs"
{
#line 1036 "WindowModule.cs"
    float p = 0.0f;
#line 1037 "WindowModule.cs"
    float e = 0.0f;
#line 1038 "WindowModule.cs"
#line 1038 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &(p);
#line 1038 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(e);
    mathblocks_window_two_product(h, h, csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 1039 "WindowModule.cs"
    float low = __fadd_rn(e, __fmul_rn(__fadd_rn(h, h), l));
#line 1040 "WindowModule.cs"
    mathblocks_window_fast_two_sum(p, low, sh, sl);
}

#line 428 "WindowModule.cs"
__device__ bool mathblocks_window_standardize_last(
    const float* values,
    int count,
    float* value)
#line 433 "WindowModule.cs"
{
#line 434 "WindowModule.cs"
    if (((count) <= (0)))
    {
#line 435 "WindowModule.cs"
        return false;
    }
#line 440 "WindowModule.cs"
    float mean = __fdiv_rn(mathblocks_compensated_sum(values, count), ((float)(count)));
#line 441 "WindowModule.cs"
    float variance = 0.0f;
#line 442 "WindowModule.cs"
    {
#line 442 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 443 "WindowModule.cs"
            {
#line 444 "WindowModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 444 "WindowModule.cs"
                float difference = __fsub_rn(csharp2cuda_temp_1, mean);
#line 445 "WindowModule.cs"
#line 445 "WindowModule.cs"
                float* csharp2cuda_temp_2 = &(variance);
#line 445 "WindowModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, __fmul_rn(difference, difference)));
            }
#line 442 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 447 "WindowModule.cs"
#line 447 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(variance);
#line 447 "WindowModule.cs"
    float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
    (*(csharp2cuda_temp_4) = __fdiv_rn(csharp2cuda_temp_5, ((float)(count))));
#line 448 "WindowModule.cs"
    float deviation = sqrtf(variance);
#line 449 "WindowModule.cs"
    bool finite = isfinite(variance);
#line 450 "WindowModule.cs"
    {
#line 450 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 451 "WindowModule.cs"
#line 451 "WindowModule.cs"
            float csharp2cuda_temp_7 = (values)[index];
#line 451 "WindowModule.cs"
            float csharp2cuda_temp_8 = __fdiv_rn(__fsub_rn(csharp2cuda_temp_7, mean), deviation);
            if ((!(isfinite(csharp2cuda_temp_8))))
            {
#line 452 "WindowModule.cs"
#line 452 "WindowModule.cs"
                bool* csharp2cuda_temp_9 = &(finite);
                (*(csharp2cuda_temp_9) = false);
            }
#line 450 "WindowModule.cs"
            int* csharp2cuda_temp_6 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 453 "WindowModule.cs"
#line 453 "WindowModule.cs"
    float* csharp2cuda_temp_10 = value;
#line 453 "WindowModule.cs"
    float csharp2cuda_temp_11 = (values)[csharp2cuda_i32_sub(count, 1)];
#line 453 "WindowModule.cs"
    float csharp2cuda_temp_12 = __fdiv_rn(__fsub_rn(csharp2cuda_temp_11, mean), deviation);
    (*(csharp2cuda_temp_10) = csharp2cuda_temp_12);
#line 454 "WindowModule.cs"
    return finite;
}

#line 1057 "WindowModule.cs"
__device__ float mathblocks_window_subtract_rounded(float ah, float al, float bh, float bl)
#line 1059 "WindowModule.cs"
{
#line 1060 "WindowModule.cs"
    float sh = 0.0f;
#line 1061 "WindowModule.cs"
    float sl = 0.0f;
#line 1062 "WindowModule.cs"
    float th = 0.0f;
#line 1063 "WindowModule.cs"
    float tl = 0.0f;
#line 1064 "WindowModule.cs"
#line 1064 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &(sh);
#line 1064 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(sl);
    mathblocks_window_two_sum(ah, (-(bh)), csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 1065 "WindowModule.cs"
#line 1065 "WindowModule.cs"
    float* csharp2cuda_temp_2 = &(th);
#line 1065 "WindowModule.cs"
    float* csharp2cuda_temp_3 = &(tl);
    mathblocks_window_two_sum(al, (-(bl)), csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 1066 "WindowModule.cs"
    float c = __fadd_rn(sl, th);
#line 1067 "WindowModule.cs"
    float vh = 0.0f;
#line 1068 "WindowModule.cs"
    float vl = 0.0f;
#line 1069 "WindowModule.cs"
#line 1069 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(vh);
#line 1069 "WindowModule.cs"
    float* csharp2cuda_temp_5 = &(vl);
    mathblocks_window_fast_two_sum(sh, c, csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 1070 "WindowModule.cs"
    float w = __fadd_rn(tl, vl);
#line 1071 "WindowModule.cs"
    float zh = 0.0f;
#line 1072 "WindowModule.cs"
    float zl = 0.0f;
#line 1073 "WindowModule.cs"
#line 1073 "WindowModule.cs"
    float* csharp2cuda_temp_6 = &(zh);
#line 1073 "WindowModule.cs"
    float* csharp2cuda_temp_7 = &(zl);
    mathblocks_window_fast_two_sum(vh, w, csharp2cuda_temp_6, csharp2cuda_temp_7);
#line 1074 "WindowModule.cs"
    return zh;
}

#line 819 "WindowModule.cs"
__device__ void mathblocks_window_two_product(float a, float b, float* p, float* e)
#line 821 "WindowModule.cs"
{
#line 822 "WindowModule.cs"
#line 822 "WindowModule.cs"
    float* csharp2cuda_temp_0 = p;
    (*(csharp2cuda_temp_0) = __fmul_rn(a, b));
#line 823 "WindowModule.cs"
    float ah = 0.0f;
#line 824 "WindowModule.cs"
    float al = 0.0f;
#line 825 "WindowModule.cs"
    float bh = 0.0f;
#line 826 "WindowModule.cs"
    float bl = 0.0f;
#line 827 "WindowModule.cs"
#line 827 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(ah);
#line 827 "WindowModule.cs"
    float* csharp2cuda_temp_2 = &(al);
    mathblocks_window_split(a, csharp2cuda_temp_1, csharp2cuda_temp_2);
#line 828 "WindowModule.cs"
#line 828 "WindowModule.cs"
    float* csharp2cuda_temp_3 = &(bh);
#line 828 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(bl);
    mathblocks_window_split(b, csharp2cuda_temp_3, csharp2cuda_temp_4);
#line 829 "WindowModule.cs"
#line 829 "WindowModule.cs"
    float* csharp2cuda_temp_5 = e;
#line 829 "WindowModule.cs"
    float csharp2cuda_temp_6 = *(p);
    (*(csharp2cuda_temp_5) = __fadd_rn(__fadd_rn(__fadd_rn(__fsub_rn(__fmul_rn(ah, bh), csharp2cuda_temp_6), __fmul_rn(ah, bl)), __fmul_rn(al, bh)), __fmul_rn(al, bl)));
}

#line 1016 "WindowModule.cs"
__device__ void mathblocks_window_two_sum(float a, float b, float* s, float* e)
#line 1018 "WindowModule.cs"
{
#line 1019 "WindowModule.cs"
#line 1019 "WindowModule.cs"
    float* csharp2cuda_temp_0 = s;
    (*(csharp2cuda_temp_0) = __fadd_rn(a, b));
#line 1020 "WindowModule.cs"
    float csharp2cuda_temp_1 = *(s);
#line 1020 "WindowModule.cs"
    float b_virtual = __fsub_rn(csharp2cuda_temp_1, a);
#line 1021 "WindowModule.cs"
    float csharp2cuda_temp_2 = *(s);
#line 1021 "WindowModule.cs"
    float a_virtual = __fsub_rn(csharp2cuda_temp_2, b_virtual);
#line 1022 "WindowModule.cs"
#line 1022 "WindowModule.cs"
    float* csharp2cuda_temp_3 = e;
    (*(csharp2cuda_temp_3) = __fadd_rn(__fsub_rn(a, a_virtual), __fsub_rn(b, b_virtual)));
}

#line 461 "WindowModule.cs"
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
#line 474 "WindowModule.cs"
{
#line 475 "WindowModule.cs"
    switch (source)
    {
#line 477 "WindowModule.cs"
        case 0:
#line 478 "WindowModule.cs"
            {
#line 479 "WindowModule.cs"
                int lag = 0;
#line 480 "WindowModule.cs"
#line 480 "WindowModule.cs"
                float csharp2cuda_temp_0 = (first_parameter)->scalar_value;
#line 480 "WindowModule.cs"
                int* csharp2cuda_temp_1 = &(lag);
#line 480 "WindowModule.cs"
                bool csharp2cuda_temp_2 = mathblocks_sequence_positive_integer(csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 480 "WindowModule.cs"
                bool csharp2cuda_temp_3;
#line 480 "WindowModule.cs"
                if (!((!(csharp2cuda_temp_2))))
                {
#line 480 "WindowModule.cs"
                    csharp2cuda_temp_3 = ((lag) >= (count));
                }
                else
                {
#line 480 "WindowModule.cs"
                    csharp2cuda_temp_3 = true;
                }
                if (csharp2cuda_temp_3)
                {
#line 481 "WindowModule.cs"
                    return false;
                }
#line 482 "WindowModule.cs"
#line 482 "WindowModule.cs"
                float* csharp2cuda_temp_4 = value;
                (*(csharp2cuda_temp_4) = mathblocks_statistics_pearson(a, csharp2cuda_pointer_add(a, lag), csharp2cuda_i32_sub(count, lag)));
#line 483 "WindowModule.cs"
                break;
            }
#line 485 "WindowModule.cs"
        case 1:
        case 16:
#line 487 "WindowModule.cs"
#line 487 "WindowModule.cs"
            float csharp2cuda_temp_5 = (first_parameter)->scalar_value;
            return mathblocks_statistics_moment_value(a, count, csharp2cuda_temp_5, ((source) == (1)), value);
#line 488 "WindowModule.cs"
        case 2:
#line 489 "WindowModule.cs"
            return mathblocks_window_distance_correlation(a, b, count, scratch, value);
#line 490 "WindowModule.cs"
        case 3:
#line 491 "WindowModule.cs"
#line 491 "WindowModule.cs"
            bool csharp2cuda_temp_6;
#line 491 "WindowModule.cs"
            if (!(((count) <= (0))))
            {
#line 491 "WindowModule.cs"
                csharp2cuda_temp_6 = ((((void*)(scratch))) == (((void*)(nullptr))));
            }
            else
            {
#line 491 "WindowModule.cs"
                csharp2cuda_temp_6 = true;
            }
            if (csharp2cuda_temp_6)
            {
#line 492 "WindowModule.cs"
                return false;
            }
#line 493 "WindowModule.cs"
            mathblocks_statistics_sort_copy(a, count, scratch, false);
#line 494 "WindowModule.cs"
#line 494 "WindowModule.cs"
            float* csharp2cuda_temp_7 = value;
            (*(csharp2cuda_temp_7) = __fsub_rn(mathblocks_statistics_sorted_quantile(scratch, count, 0.75f), mathblocks_statistics_sorted_quantile(scratch, count, 0.25f)));
#line 497 "WindowModule.cs"
            break;
#line 498 "WindowModule.cs"
        case 4:
#line 499 "WindowModule.cs"
            return mathblocks_statistics_kendall_value(a, b, count, strided_scratch, scratch_stride, value);
#line 500 "WindowModule.cs"
        case 5:
        case 6:
        case 7:
        case 9:
        case 10:
        case 18:
#line 506 "WindowModule.cs"
            {
#line 507 "WindowModule.cs"
                if (((count) <= (0)))
                {
#line 508 "WindowModule.cs"
                    return false;
                }
#line 509 "WindowModule.cs"
                float covariance = mathblocks_statistics_population_covariance(a, b, count);
#line 510 "WindowModule.cs"
#line 510 "WindowModule.cs"
                bool csharp2cuda_temp_8;
#line 510 "WindowModule.cs"
                if (!(((source) == (10))))
                {
#line 510 "WindowModule.cs"
                    csharp2cuda_temp_8 = ((source) == (18));
                }
                else
                {
#line 510 "WindowModule.cs"
                    csharp2cuda_temp_8 = true;
                }
                if (csharp2cuda_temp_8)
#line 511 "WindowModule.cs"
                {
#line 512 "WindowModule.cs"
#line 512 "WindowModule.cs"
                    float* csharp2cuda_temp_9 = value;
#line 512 "WindowModule.cs"
                    float csharp2cuda_temp_10;
#line 512 "WindowModule.cs"
                    if (((source) == (10)))
                    {
#line 512 "WindowModule.cs"
                        csharp2cuda_temp_10 = covariance;
                    }
                    else
                    {
#line 512 "WindowModule.cs"
                        csharp2cuda_temp_10 = __fdiv_rn(__fmul_rn(covariance, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
                    }
                    (*(csharp2cuda_temp_9) = csharp2cuda_temp_10);
                }
                else
                {
#line 516 "WindowModule.cs"
                    if (((source) == (7)))
#line 517 "WindowModule.cs"
                    {
#line 518 "WindowModule.cs"
#line 518 "WindowModule.cs"
                        float* csharp2cuda_temp_11 = value;
                        (*(csharp2cuda_temp_11) = mathblocks_statistics_quotient_by_variance(covariance, mathblocks_statistics_population_variance(a, count)));
                    }
                    else
                    {
#line 521 "WindowModule.cs"
                        if (((source) == (5)))
#line 522 "WindowModule.cs"
                        {
#line 523 "WindowModule.cs"
                            float slope = mathblocks_statistics_quotient_by_variance(covariance, mathblocks_statistics_population_variance(a, count));
#line 525 "WindowModule.cs"
#line 525 "WindowModule.cs"
                            float* csharp2cuda_temp_12 = value;
                            (*(csharp2cuda_temp_12) = __fsub_rn(mathblocks_statistics_mean(b, count), __fmul_rn(slope, mathblocks_statistics_mean(a, count))));
                        }
                        else
#line 529 "WindowModule.cs"
                        {
#line 530 "WindowModule.cs"
                            float correlation = mathblocks_statistics_correlation_value(covariance, mathblocks_statistics_population_variance(a, count), mathblocks_statistics_population_variance(b, count));
#line 534 "WindowModule.cs"
#line 534 "WindowModule.cs"
                            float* csharp2cuda_temp_13 = value;
#line 534 "WindowModule.cs"
                            float csharp2cuda_temp_14;
#line 534 "WindowModule.cs"
                            if (((source) == (6)))
                            {
#line 534 "WindowModule.cs"
                                csharp2cuda_temp_14 = __fmul_rn(correlation, correlation);
                            }
                            else
                            {
#line 534 "WindowModule.cs"
                                csharp2cuda_temp_14 = correlation;
                            }
                            (*(csharp2cuda_temp_13) = csharp2cuda_temp_14);
                        }
                    }
                }
#line 536 "WindowModule.cs"
                break;
            }
#line 538 "WindowModule.cs"
        case 8:
#line 539 "WindowModule.cs"
            {
#line 540 "WindowModule.cs"
#line 540 "WindowModule.cs"
                bool csharp2cuda_temp_15;
#line 540 "WindowModule.cs"
                if (!(((count) <= (0))))
                {
#line 540 "WindowModule.cs"
                    csharp2cuda_temp_15 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 540 "WindowModule.cs"
                    csharp2cuda_temp_15 = true;
                }
                if (csharp2cuda_temp_15)
                {
#line 541 "WindowModule.cs"
                    return false;
                }
#line 542 "WindowModule.cs"
                float* sorted = scratch;
#line 543 "WindowModule.cs"
                float* deviations = csharp2cuda_pointer_add(scratch, count);
#line 544 "WindowModule.cs"
                mathblocks_statistics_sort_copy(a, count, sorted, false);
#line 545 "WindowModule.cs"
                float median = mathblocks_statistics_sorted_quantile(sorted, count, 0.5f);
#line 546 "WindowModule.cs"
                {
#line 546 "WindowModule.cs"
                    int index = 0;
                    while (true)
                    {
                        if (!(((index) < (count))))
                            break;
#line 547 "WindowModule.cs"
#line 547 "WindowModule.cs"
                        float* csharp2cuda_temp_17 = &((deviations)[index]);
#line 547 "WindowModule.cs"
                        float csharp2cuda_temp_18 = (a)[index];
                        (*(csharp2cuda_temp_17) = fabsf(__fsub_rn(csharp2cuda_temp_18, median)));
#line 546 "WindowModule.cs"
                        int* csharp2cuda_temp_16 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
                    }
                }
#line 548 "WindowModule.cs"
                mathblocks_statistics_sort_copy(deviations, count, sorted, false);
#line 549 "WindowModule.cs"
#line 549 "WindowModule.cs"
                float* csharp2cuda_temp_19 = value;
                (*(csharp2cuda_temp_19) = mathblocks_statistics_sorted_quantile(sorted, count, 0.5f));
#line 550 "WindowModule.cs"
                break;
            }
#line 552 "WindowModule.cs"
        case 11:
        case 12:
#line 554 "WindowModule.cs"
            return mathblocks_statistics_shape_moment_value(a, count, ((source) == (11)), value);
#line 555 "WindowModule.cs"
        case 13:
        case 14:
        case 19:
        case 20:
#line 559 "WindowModule.cs"
            {
#line 560 "WindowModule.cs"
                if (((count) <= (0)))
                {
#line 561 "WindowModule.cs"
                    return false;
                }
#line 562 "WindowModule.cs"
                float variance = mathblocks_statistics_population_variance(a, count);
#line 563 "WindowModule.cs"
#line 563 "WindowModule.cs"
                bool csharp2cuda_temp_20;
#line 563 "WindowModule.cs"
                if (!(((source) == (19))))
                {
#line 563 "WindowModule.cs"
                    csharp2cuda_temp_20 = ((source) == (20));
                }
                else
                {
#line 563 "WindowModule.cs"
                    csharp2cuda_temp_20 = true;
                }
                if (csharp2cuda_temp_20)
                {
#line 564 "WindowModule.cs"
#line 564 "WindowModule.cs"
                    float* csharp2cuda_temp_21 = &(variance);
#line 564 "WindowModule.cs"
                    float csharp2cuda_temp_22 = __fdiv_rn(__fmul_rn(variance, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
                    (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
                }
#line 565 "WindowModule.cs"
#line 565 "WindowModule.cs"
                float* csharp2cuda_temp_23 = value;
#line 565 "WindowModule.cs"
                bool csharp2cuda_temp_24;
#line 565 "WindowModule.cs"
                if (!(((source) == (13))))
                {
#line 565 "WindowModule.cs"
                    csharp2cuda_temp_24 = ((source) == (19));
                }
                else
                {
#line 565 "WindowModule.cs"
                    csharp2cuda_temp_24 = true;
                }
#line 565 "WindowModule.cs"
                float csharp2cuda_temp_25;
#line 565 "WindowModule.cs"
                if (csharp2cuda_temp_24)
                {
#line 565 "WindowModule.cs"
                    csharp2cuda_temp_25 = mathblocks_square_root(variance);
                }
                else
                {
#line 565 "WindowModule.cs"
                    csharp2cuda_temp_25 = variance;
                }
                (*(csharp2cuda_temp_23) = csharp2cuda_temp_25);
#line 568 "WindowModule.cs"
                break;
            }
#line 570 "WindowModule.cs"
        case 15:
#line 571 "WindowModule.cs"
            {
#line 572 "WindowModule.cs"
#line 572 "WindowModule.cs"
                bool csharp2cuda_temp_26;
#line 572 "WindowModule.cs"
                if (!(((count) <= (0))))
                {
#line 572 "WindowModule.cs"
                    csharp2cuda_temp_26 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 572 "WindowModule.cs"
                    csharp2cuda_temp_26 = true;
                }
                if (csharp2cuda_temp_26)
                {
#line 573 "WindowModule.cs"
                    return false;
                }
#line 574 "WindowModule.cs"
                int average_count = mathblocks_statistics_pair_averages(a, count, scratch);
#line 575 "WindowModule.cs"
#line 575 "WindowModule.cs"
                float* csharp2cuda_temp_27 = value;
#line 575 "WindowModule.cs"
                float csharp2cuda_temp_28 = mathblocks_window_scratch_median(scratch, average_count);
                (*(csharp2cuda_temp_27) = csharp2cuda_temp_28);
#line 576 "WindowModule.cs"
                break;
            }
#line 578 "WindowModule.cs"
        case 17:
#line 579 "WindowModule.cs"
#line 579 "WindowModule.cs"
            float* csharp2cuda_temp_29 = value;
#line 580 "WindowModule.cs"
            float csharp2cuda_temp_30 = __fdiv_rn(mathblocks_compensated_product_sum(a, a, count), ((float)(count)));
            (*(csharp2cuda_temp_29) = mathblocks_square_root(csharp2cuda_temp_30));
#line 581 "WindowModule.cs"
            break;
#line 582 "WindowModule.cs"
        case 21:
#line 583 "WindowModule.cs"
            {
#line 584 "WindowModule.cs"
#line 584 "WindowModule.cs"
                bool csharp2cuda_temp_31;
#line 584 "WindowModule.cs"
                if (!(((count) <= (0))))
                {
#line 584 "WindowModule.cs"
                    csharp2cuda_temp_31 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 584 "WindowModule.cs"
                    csharp2cuda_temp_31 = true;
                }
                if (csharp2cuda_temp_31)
                {
#line 585 "WindowModule.cs"
                    return false;
                }
#line 586 "WindowModule.cs"
                float* left_ranks = scratch;
#line 587 "WindowModule.cs"
                float* right_ranks = csharp2cuda_pointer_add(scratch, count);
#line 588 "WindowModule.cs"
                mathblocks_window_ranks(a, b, count, scratch);
#line 589 "WindowModule.cs"
#line 589 "WindowModule.cs"
                float* csharp2cuda_temp_32 = value;
                (*(csharp2cuda_temp_32) = mathblocks_statistics_pearson(left_ranks, right_ranks, count));
#line 590 "WindowModule.cs"
                break;
            }
#line 592 "WindowModule.cs"
        case 22:
#line 593 "WindowModule.cs"
            {
#line 594 "WindowModule.cs"
                int slope_count = mathblocks_statistics_pair_slopes(a, b, count, scratch);
#line 595 "WindowModule.cs"
                if (((slope_count) <= (0)))
                {
#line 596 "WindowModule.cs"
                    return false;
                }
#line 597 "WindowModule.cs"
#line 597 "WindowModule.cs"
                float* csharp2cuda_temp_33 = value;
#line 597 "WindowModule.cs"
                float csharp2cuda_temp_34 = mathblocks_window_scratch_median(scratch, slope_count);
                (*(csharp2cuda_temp_33) = csharp2cuda_temp_34);
#line 598 "WindowModule.cs"
                break;
            }
#line 600 "WindowModule.cs"
        case 23:
        case 24:
#line 602 "WindowModule.cs"
            return mathblocks_statistics_weighted_value(a, b, count, ((source) == (24)), value);
#line 603 "WindowModule.cs"
        case 25:
#line 604 "WindowModule.cs"
#line 604 "WindowModule.cs"
            float* csharp2cuda_temp_35 = value;
            (*(csharp2cuda_temp_35) = mathblocks_sequence_longest_run_value(flags, count));
#line 605 "WindowModule.cs"
            return true;
#line 606 "WindowModule.cs"
        case 26:
        case 27:
#line 608 "WindowModule.cs"
            return mathblocks_sequence_decline_value(a, count, ((source) == (27)), value);
#line 609 "WindowModule.cs"
        case 28:
#line 610 "WindowModule.cs"
#line 610 "WindowModule.cs"
            float csharp2cuda_temp_36 = (first_parameter)->scalar_value;
            return mathblocks_sequence_variation_value(a, count, csharp2cuda_temp_36, false, value);
#line 611 "WindowModule.cs"
        case 29:
#line 612 "WindowModule.cs"
            return mathblocks_sequence_variation_value(a, count, 2.0f, false, value);
#line 613 "WindowModule.cs"
        case 30:
#line 614 "WindowModule.cs"
#line 614 "WindowModule.cs"
            float csharp2cuda_temp_37 = (first_parameter)->scalar_value;
            return mathblocks_sequence_recurrence_value(a, count, csharp2cuda_temp_37, value);
#line 615 "WindowModule.cs"
        case 31:
#line 616 "WindowModule.cs"
            return mathblocks_sequence_variation_value(a, count, 1.0f, true, value);
#line 617 "WindowModule.cs"
        case 32:
        case 33:
#line 619 "WindowModule.cs"
#line 619 "WindowModule.cs"
            float* csharp2cuda_temp_38 = value;
            (*(csharp2cuda_temp_38) = mathblocks_sequence_sign_change_value(a, count, ((source) == (32))));
#line 620 "WindowModule.cs"
            return true;
#line 621 "WindowModule.cs"
        case 34:
#line 622 "WindowModule.cs"
#line 622 "WindowModule.cs"
            float* csharp2cuda_temp_39 = value;
#line 625 "WindowModule.cs"
            float csharp2cuda_temp_40 = (first_parameter)->scalar_value;
#line 626 "WindowModule.cs"
            int csharp2cuda_temp_41 = (second_parameter)->boolean_value;
            (*(csharp2cuda_temp_39) = mathblocks_sequence_first_passage_value(a, count, csharp2cuda_temp_40, ((csharp2cuda_temp_41) != (0))));
#line 627 "WindowModule.cs"
            return true;
#line 628 "WindowModule.cs"
        case 35:
        case 36:
        case 37:
        case 38:
        case 39:
#line 633 "WindowModule.cs"
            if ((!(mathblocks_probability_distribution(a, count))))
            {
#line 634 "WindowModule.cs"
                return false;
            }
#line 635 "WindowModule.cs"
            if (((source) == (35)))
#line 636 "WindowModule.cs"
            {
#line 637 "WindowModule.cs"
#line 637 "WindowModule.cs"
                float* csharp2cuda_temp_42 = value;
                (*(csharp2cuda_temp_42) = mathblocks_probability_entropy(a, count));
            }
            else
            {
#line 639 "WindowModule.cs"
                if (((source) == (39)))
#line 640 "WindowModule.cs"
                {
#line 642 "WindowModule.cs"
#line 642 "WindowModule.cs"
                    float* csharp2cuda_temp_43 = value;
#line 642 "WindowModule.cs"
                    float csharp2cuda_temp_44 = __fdiv_rn(mathblocks_probability_entropy(a, count), 0.6931472f);
                    (*(csharp2cuda_temp_43) = csharp2cuda_temp_44);
                }
                else
                {
#line 644 "WindowModule.cs"
                    if (((source) == (38)))
#line 645 "WindowModule.cs"
                    {
#line 646 "WindowModule.cs"
#line 646 "WindowModule.cs"
                        float* csharp2cuda_temp_45 = value;
                        (*(csharp2cuda_temp_45) = __fsub_rn(1.0f, mathblocks_compensated_product_sum(a, a, count)));
                    }
                    else
                    {
#line 648 "WindowModule.cs"
#line 651 "WindowModule.cs"
                        float csharp2cuda_temp_46 = (first_parameter)->scalar_value;
#line 648 "WindowModule.cs"
                        bool csharp2cuda_temp_47 = mathblocks_probability_ordered_entropy_value(a, count, csharp2cuda_temp_46, ((source) == (36)), value);
                        if ((!(csharp2cuda_temp_47)))
#line 654 "WindowModule.cs"
                        {
#line 655 "WindowModule.cs"
                            return false;
                        }
                    }
                }
            }
#line 657 "WindowModule.cs"
            break;
#line 658 "WindowModule.cs"
        case 40:
        case 41:
#line 660 "WindowModule.cs"
            {
#line 661 "WindowModule.cs"
                float sum = mathblocks_compensated_sum(a, count);
#line 662 "WindowModule.cs"
#line 662 "WindowModule.cs"
                float* csharp2cuda_temp_48 = value;
#line 662 "WindowModule.cs"
                float csharp2cuda_temp_49;
#line 662 "WindowModule.cs"
                if (((source) == (41)))
                {
#line 662 "WindowModule.cs"
                    csharp2cuda_temp_49 = __fdiv_rn(sum, ((float)(count)));
                }
                else
                {
#line 662 "WindowModule.cs"
                    csharp2cuda_temp_49 = sum;
                }
                (*(csharp2cuda_temp_48) = csharp2cuda_temp_49);
#line 663 "WindowModule.cs"
                break;
            }
#line 665 "WindowModule.cs"
        case 42:
        case 43:
#line 667 "WindowModule.cs"
            {
#line 668 "WindowModule.cs"
                if (((count) <= (0)))
                {
#line 669 "WindowModule.cs"
                    return false;
                }
#line 670 "WindowModule.cs"
                float selected = (a)[0];
#line 671 "WindowModule.cs"
                {
#line 671 "WindowModule.cs"
                    int index = 1;
                    while (true)
                    {
                        if (!(((index) < (count))))
                            break;
#line 672 "WindowModule.cs"
#line 672 "WindowModule.cs"
                        float* csharp2cuda_temp_51 = &(selected);
#line 672 "WindowModule.cs"
                        float csharp2cuda_temp_52;
#line 672 "WindowModule.cs"
                        if (((source) == (43)))
                        {
#line 673 "WindowModule.cs"
                            float csharp2cuda_temp_53 = (a)[index];
#line 672 "WindowModule.cs"
                            csharp2cuda_temp_52 = mathblocks_maximum(selected, csharp2cuda_temp_53);
                        }
                        else
                        {
#line 674 "WindowModule.cs"
                            float csharp2cuda_temp_54 = (a)[index];
#line 672 "WindowModule.cs"
                            csharp2cuda_temp_52 = mathblocks_minimum(selected, csharp2cuda_temp_54);
                        }
                        (*(csharp2cuda_temp_51) = csharp2cuda_temp_52);
#line 671 "WindowModule.cs"
                        int* csharp2cuda_temp_50 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_50));
                    }
                }
#line 675 "WindowModule.cs"
#line 675 "WindowModule.cs"
                float* csharp2cuda_temp_55 = value;
                (*(csharp2cuda_temp_55) = selected);
#line 676 "WindowModule.cs"
                return true;
            }
#line 678 "WindowModule.cs"
        case 44:
#line 679 "WindowModule.cs"
            return mathblocks_vector_geometric_mean_value(a, count, scratch, value);
#line 680 "WindowModule.cs"
        case 45:
#line 681 "WindowModule.cs"
#line 681 "WindowModule.cs"
            float* csharp2cuda_temp_56 = value;
            (*(csharp2cuda_temp_56) = mathblocks_compensated_absolute_sum(a, count));
#line 682 "WindowModule.cs"
            break;
#line 683 "WindowModule.cs"
        case 46:
#line 684 "WindowModule.cs"
#line 684 "WindowModule.cs"
            float* csharp2cuda_temp_57 = value;
            (*(csharp2cuda_temp_57) = mathblocks_square_root(mathblocks_compensated_product_sum(a, a, count)));
#line 685 "WindowModule.cs"
            break;
#line 686 "WindowModule.cs"
        case 47:
        case 48:
#line 688 "WindowModule.cs"
            {
#line 689 "WindowModule.cs"
                float csharp2cuda_temp_58;
#line 689 "WindowModule.cs"
                if (((source) == (47)))
                {
#line 689 "WindowModule.cs"
                    csharp2cuda_temp_58 = 0.5f;
                }
                else
                {
#line 689 "WindowModule.cs"
                    csharp2cuda_temp_58 = (first_parameter)->scalar_value;
                }
#line 689 "WindowModule.cs"
                float probability = csharp2cuda_temp_58;
#line 690 "WindowModule.cs"
#line 690 "WindowModule.cs"
                bool csharp2cuda_temp_59;
#line 690 "WindowModule.cs"
                if (!(((count) <= (0))))
                {
#line 690 "WindowModule.cs"
                    csharp2cuda_temp_59 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 690 "WindowModule.cs"
                    csharp2cuda_temp_59 = true;
                }
#line 690 "WindowModule.cs"
                bool csharp2cuda_temp_60;
#line 690 "WindowModule.cs"
                if (!(csharp2cuda_temp_59))
                {
#line 690 "WindowModule.cs"
                    csharp2cuda_temp_60 = ((probability) < (0.0f));
                }
                else
                {
#line 690 "WindowModule.cs"
                    csharp2cuda_temp_60 = true;
                }
#line 690 "WindowModule.cs"
                bool csharp2cuda_temp_61;
#line 690 "WindowModule.cs"
                if (!(csharp2cuda_temp_60))
                {
#line 690 "WindowModule.cs"
                    csharp2cuda_temp_61 = ((probability) > (1.0f));
                }
                else
                {
#line 690 "WindowModule.cs"
                    csharp2cuda_temp_61 = true;
                }
                if (csharp2cuda_temp_61)
                {
#line 691 "WindowModule.cs"
                    return false;
                }
#line 692 "WindowModule.cs"
#line 692 "WindowModule.cs"
                float* csharp2cuda_temp_62 = value;
#line 692 "WindowModule.cs"
                float csharp2cuda_temp_63 = mathblocks_quantile_values(a, count, scratch, probability);
                (*(csharp2cuda_temp_62) = csharp2cuda_temp_63);
#line 693 "WindowModule.cs"
                break;
            }
#line 695 "WindowModule.cs"
        case 49:
        case 50:
#line 697 "WindowModule.cs"
            return mathblocks_vector_arg_extreme_value(a, count, ((source) == (49)), value);
#line 698 "WindowModule.cs"
        case 51:
#line 699 "WindowModule.cs"
#line 699 "WindowModule.cs"
            float* csharp2cuda_temp_64 = value;
            (*(csharp2cuda_temp_64) = mathblocks_vector_rank_at(a, count, csharp2cuda_i32_sub(count, 1)));
#line 700 "WindowModule.cs"
            return true;
#line 701 "WindowModule.cs"
        case 52:
#line 702 "WindowModule.cs"
            return mathblocks_window_standardize_last(a, count, value);
#line 703 "WindowModule.cs"
        default:
#line 704 "WindowModule.cs"
            return false;
    }
#line 706 "WindowModule.cs"
#line 706 "WindowModule.cs"
    float csharp2cuda_temp_65 = *(value);
    return isfinite(csharp2cuda_temp_65);
}