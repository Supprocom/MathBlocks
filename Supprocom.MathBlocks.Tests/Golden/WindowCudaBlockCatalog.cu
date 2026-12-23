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

#line 9 "Shared/MathBlockBitCount.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(unsigned long long value);

#line 7 "Shared/MathBlockBitCount.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(unsigned int value);

#line 61 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Add_f9aee319a006c9b4(unsigned long long* low, unsigned long long* high, long long product);

#line 25 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Bits_096528a7d237b0f9(int width);

#line 162 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Correlation_f417a74ee02ec46f(long long* totals, int width);

#line 99 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Distance_30d8afddc9716922(long long left, long long right);

#line 38 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Exponent_9b7c86ca8f588c46(unsigned long long pattern);

#line 178 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ unsigned long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Moment_3d21e2828d9cbcdd(unsigned long long square, unsigned long long twice, long long pairs, long long low, long long high, unsigned long long first, unsigned long long second);

#line 72 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(float value, int exponent);

#line 108 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Row_a013e119fec906fb(float* x, float* y, int end, int width, int bits, long long* totals, unsigned int* sums);

#line 248 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Slide_eaf5b9cd31c0b966(float* x, float* y, int end, int width, int exponentX, int exponentY, long long* totals, unsigned int* sums);

#line 197 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Start_ae1c7f13b7c0c47f(
    float* x,
    float* y,
    int end,
    int width,
    int exponentX,
    int exponentY,
    long long* totals,
    unsigned int* sums);

#line 45 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Unit_8f26e0f086cc2787(float low, float high, int bits);

#line 187 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ unsigned long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Wide_cd5bf30253fea7aa(unsigned long long low, long long high);

#line 55 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ unsigned long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Widen_f1e5b0f4b9b7120c(float value);

#line 7 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_IsAdmissible_1989fd809817ef90(bool lastPresent, int width, int count, int maxMissing);

#line 182 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Deviation_44f02818f1246434(unsigned long long* words, int* counts, int capacity, float* sorted, int width, float median);

#line 172 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(unsigned long long* words, int* counts, int capacity, float* sorted, int k, float median);

#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_FirstMaximum_eff31c8c83c05e95(unsigned long long* words, int* counts, int capacity, float* sorted, int width);

#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_GroupRows_046a0de07462e6e1(long long width, long long lanes);

#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Interpolate_988dee368cd25490(unsigned long long* words, float* sorted, int rank, int width, float probability);

#line 55 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ unsigned long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Key_506b6a19d12f414c(float value, int position);

#line 104 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Place_13b3f5afa0862d1c(int kind, int side, int width, float probability);

#line 37 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_PoolBytes_75503171c0bfa4b6(long long rows, long long width, int lanes);

#line 47 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_ScratchValues_c0017f4fb8193d2b(long long rows, long long width, int lanes);

#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Seek_5788d924d55d3ff1(unsigned long long* words, int* cursor, int side, int place, int width);

#line 28 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_SetBytes_e58becfa0b562696(long long capacity);

#line 86 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Start_ae1c7f13b7c0c47f(int kind, unsigned long long* words, int* counts, int capacity, int width, float probability, int* cursor);

#line 96 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Track_9e85800d3700e31c(int* cursor, int changed, int change);

#line 64 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Value_41f7dca46d3f1b4a(
    int kind,
    unsigned long long* words,
    int* counts,
    int capacity,
    float* sorted,
    int width,
    float probability,
    int* cursor);

#line 144 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Average_467b030b9a34b3c8(float left, float right);

#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Insert_5ada999b33ccc808(float* sorted, int size, float value);

#line 130 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Middle_4101ada154a1b958(float lower, float upper);

#line 146 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Quantile_0d7747b195b8e3e4(float* sorted, int width, float probability);

#line 32 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Slide_eaf5b9cd31c0b966(float* sorted, int width, float leaving, float entering);

#line 136 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Under_697400b541fbc3cd(float value);

#line 50 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Value_41f7dca46d3f1b4a(float* sorted, int width);

#line 29 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Add_f9aee319a006c9b4(unsigned long long* words, int* counts, int capacity, int rank);

#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Clear_b4f1dffbb6be6302(unsigned long long* words, int* counts, int capacity);

#line 15 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CoarseLength_57503cc394678e48(int capacity);

#line 123 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountBelow_6925fd6819eed9a1(unsigned long long* words, int* counts, int capacity, int rank);

#line 17 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountLength_5aa741d781c2c2d8(int capacity);

#line 44 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(unsigned long long* words, int* counts, int capacity, int k);

#line 91 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(unsigned long long* words, int rank);

#line 104 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Previous_f3ff78cc329d3528(unsigned long long* words, int rank);

#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Remove_ea4f08110bb8f15d(unsigned long long* words, int* counts, int capacity, int rank);

#line 13 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_WordCount_a65a66bb09eb825c(int capacity);

#line 339 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_Add_f9aee319a006c9b4(unsigned long long a, unsigned long long b);

#line 57 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ int cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(unsigned long long x);

#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_Div_e0b15a19922764e8(unsigned long long a, unsigned long long b);

#line 230 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(long long v);

#line 202 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_FromSingle_b6df1c6fa35ace59(unsigned int f);

#line 123 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ bool cs2cuda_global_namespace_MathBlockSoftDouble_IsNaN_a6736261f8d8936a(unsigned long long x);

#line 177 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ bool cs2cuda_global_namespace_MathBlockSoftDouble_Less_a5ef80b4bb9b39f8(unsigned long long a, unsigned long long b);

#line 97 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_MulHiOnly_bf04bc65973caa70(unsigned long long a, unsigned long long b);

#line 114 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_MulHiWords_6ff3435abdfde073(unsigned long long a, unsigned long long b, unsigned long long* lo);

#line 375 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(unsigned long long a, unsigned long long b);

#line 426 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_QuotientNewton_803b3f729f6878e7(unsigned long long qa, unsigned long long b);

#line 480 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_RootNewton_f1c525ed628ec4da(unsigned long long mp);

#line 139 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned int cs2cuda_global_namespace_MathBlockSoftDouble_RoundPackSingle_15aba7f2111485ce(unsigned int sign, int ex, unsigned long long sig);

#line 126 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_RoundPack_3a442927819d4ba6(unsigned long long sign, int ex, unsigned long long sig);

#line 70 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_ShiftRightJam_89da0b2437ea95e9(unsigned long long x, int d);

#line 460 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_Sqrt_bd3bd0250e546faf(unsigned long long a);

#line 372 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_Sub_987abd19fac8cf55(unsigned long long a, unsigned long long b);

#line 218 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned int cs2cuda_global_namespace_MathBlockSoftDouble_ToSingle_beb6890c164566a0(unsigned long long a);

#line 193 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ long long cs2cuda_global_namespace_MathBlockSoftDouble_TotalOrderKey_4c3a3c576a0c3176(unsigned long long a);

#line 1457 "WindowModule.cs"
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

#line 799 "WindowModule.cs"
__device__ bool mathblocks_window_central_moment(
    const float* values,
    const int* present,
    int count,
    int rows,
    float order_value,
    float* value);

#line 2488 "WindowModule.cs"
__device__ void mathblocks_window_clear_owned(
    const float* a,
    int first_row,
    int last_row,
    MathBlockSlot* output);

#line 2783 "WindowModule.cs"
__device__ void mathblocks_window_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 235 "WindowModule.cs"
__device__ void mathblocks_window_distance_rows(
    float* x,
    float* y,
    int width,
    int first_row,
    int last_row,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    unsigned int* sums);

#line 1413 "WindowModule.cs"
__device__ void mathblocks_window_divide_by_integer(float h, float l, int width, float* qh, float* ql);

#line 1162 "WindowModule.cs"
__device__ void mathblocks_window_exact_add(long long* accumulator, float value, int shift, bool subtract);

#line 1205 "WindowModule.cs"
__device__ void mathblocks_window_exact_add_square(long long* accumulator, float value, bool subtract);

#line 1103 "WindowModule.cs"
__device__ int mathblocks_window_exact_add_to(long long* target, float value, int shift, bool subtract);

#line 1266 "WindowModule.cs"
__device__ bool mathblocks_window_exact_any_below(const long long* value, int lowest, int position);

#line 1252 "WindowModule.cs"
__device__ long long mathblocks_window_exact_bits(const long long* value, int position, int count);

#line 1141 "WindowModule.cs"
__device__ long long mathblocks_window_exact_carry(long long* target, int first, int last);

#line 1092 "WindowModule.cs"
__device__ void mathblocks_window_exact_clear(long long* accumulator);

#line 1232 "WindowModule.cs"
__device__ int mathblocks_window_exact_load(long long* accumulator, bool* negative);

#line 1155 "WindowModule.cs"
__device__ void mathblocks_window_exact_negate(long long* target, int first, int last);

#line 1316 "WindowModule.cs"
__device__ void mathblocks_window_exact_read_pair(long long* accumulator, float* high, float* low, bool* zero);

#line 1357 "WindowModule.cs"
__device__ float mathblocks_window_exact_read_quotient(long long* accumulator, int divisor);

#line 1282 "WindowModule.cs"
__device__ float mathblocks_window_exact_round(const long long* value, int lowest, int top, bool sticky);

#line 1394 "WindowModule.cs"
__device__ void mathblocks_window_fast_two_sum(float a, float b, float* s, float* e);

#line 1610 "WindowModule.cs"
__device__ void mathblocks_window_group_ranks(
    const float* group,
    int size,
    unsigned char* pool,
    int* rank,
    float* sorted,
    int lane,
    int lanes);

#line 1885 "WindowModule.cs"
__device__ bool mathblocks_window_has_terms(int source);

#line 1447 "WindowModule.cs"
__device__ bool mathblocks_window_in_range(float value, float largest);

#line 307 "WindowModule.cs"
__device__ bool mathblocks_window_includes(const int* present, int row);

#line 1565 "WindowModule.cs"
__device__ bool mathblocks_window_is_order(int source);

#line 334 "WindowModule.cs"
__device__ bool mathblocks_window_is_reduction(int source);

#line 1572 "WindowModule.cs"
__device__ void mathblocks_window_key_sort(unsigned long long* keys, int count);

#line 2386 "WindowModule.cs"
__device__ int mathblocks_window_masked_source(int index);

#line 489 "WindowModule.cs"
__device__ int mathblocks_window_next_present(const int* present, int index);

#line 1687 "WindowModule.cs"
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
    int* present,
    int missing,
    MathBlockSlot* output);

#line 2059 "WindowModule.cs"
__device__ void mathblocks_window_pair_change(
    int source,
    const float* a,
    const float* b,
    int width,
    float radius,
    int first,
    int row,
    int* change,
    int* left_ties,
    int* right_ties);

#line 2125 "WindowModule.cs"
__device__ void mathblocks_window_pair_count_rows(
    int source,
    const float* a,
    const float* b,
    int count,
    int width,
    float radius,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    float* shared_scratch,
    int thread,
    int threads,
    MathBlockSlot* output);

#line 1086 "WindowModule.cs"
__device__ float mathblocks_window_power_of_two(int exponent);

#line 520 "WindowModule.cs"
__device__ float mathblocks_window_present_absolute_sum(
    const float* values,
    const int* present,
    int count);

#line 600 "WindowModule.cs"
__device__ float mathblocks_window_present_autocorrelation(
    const float* values,
    const int* present,
    int count,
    int rows,
    int lag);

#line 379 "WindowModule.cs"
__device__ float mathblocks_window_present_covariance(
    const float* left,
    const float* right,
    const int* present,
    int count,
    int rows,
    float left_scale,
    float right_scale,
    float left_mean,
    float right_mean);

#line 419 "WindowModule.cs"
__device__ bool mathblocks_window_present_reduction(
    int source,
    const float* a,
    const float* b,
    const int* present,
    int count,
    int rows,
    float* value);

#line 498 "WindowModule.cs"
__device__ float mathblocks_window_present_root_of_squares(
    const float* values,
    const int* present,
    int count,
    int divisor);

#line 342 "WindowModule.cs"
__device__ float mathblocks_window_present_scale(
    const float* values,
    const int* present,
    int count,
    int high_exponent);

#line 359 "WindowModule.cs"
__device__ float mathblocks_window_present_scaled_sum(
    const float* values,
    const int* present,
    int count,
    float scale);

#line 539 "WindowModule.cs"
__device__ float mathblocks_window_present_shape_moment(
    const float* values,
    const int* present,
    int count,
    int rows,
    bool kurtosis);

#line 314 "WindowModule.cs"
__device__ float mathblocks_window_present_sum(
    const float* values,
    const int* present,
    int count);

#line 638 "WindowModule.cs"
__device__ bool mathblocks_window_present_value(
    int source,
    const float* a,
    const float* b,
    const int* flags,
    const int* present,
    int count,
    int rows,
    const MathBlockSlot* first_parameter,
    float* value);

#line 400 "WindowModule.cs"
__device__ float mathblocks_window_present_variance(
    const float* values,
    const int* present,
    int count,
    int rows,
    float scale,
    float mean);

#line 566 "WindowModule.cs"
__device__ float mathblocks_window_present_weighted(
    const float* values,
    const float* weights,
    const int* present,
    int count,
    bool variance);

#line 2330 "WindowModule.cs"
__device__ void mathblocks_window_pseudomedian_rows(
    const float* x,
    int width,
    int first_row,
    int last_row,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    float* sorted);

#line 2371 "WindowModule.cs"
__device__ void mathblocks_window_publish(MathBlockSlot* output, bool valid, int count, int thread);

#line 873 "WindowModule.cs"
__device__ bool mathblocks_window_relative_decline(
    const float* values,
    const int* present,
    int count,
    float* value);

#line 1812 "WindowModule.cs"
__device__ void mathblocks_window_rolling_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 2512 "WindowModule.cs"
__device__ void mathblocks_window_run(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int thread,
    int threads,
    int scratch_capacity,
    int phase);

#line 205 "WindowModule.cs"
__device__ long long mathblocks_window_scratch_count(int source, int width);

#line 268 "WindowModule.cs"
__device__ float mathblocks_window_scratch_median(float* scratch, int count);

#line 180 "WindowModule.cs"
__device__ int mathblocks_window_series_count(int source);

#line 147 "WindowModule.cs"
__device__ int mathblocks_window_source_arity(int source);

#line 2236 "WindowModule.cs"
__device__ void mathblocks_window_spearman_rows(
    const float* a,
    const float* b,
    int width,
    int first_row,
    int last_row,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    float* ranks,
    int stride);

#line 1181 "WindowModule.cs"
__device__ void mathblocks_window_split(float a, float* high, float* low);

#line 1402 "WindowModule.cs"
__device__ void mathblocks_window_square(float h, float l, float* sh, float* sl);

#line 277 "WindowModule.cs"
__device__ bool mathblocks_window_standardize_last(
    const float* values,
    int count,
    float* value);

#line 1426 "WindowModule.cs"
__device__ float mathblocks_window_subtract_rounded(float ah, float al, float bh, float bl);

#line 1893 "WindowModule.cs"
__device__ float mathblocks_window_term(
    int source,
    const float* a,
    const int* present,
    int width,
    int row,
    float order);

#line 1932 "WindowModule.cs"
__device__ void mathblocks_window_term_rows(
    int source,
    const float* a,
    int* present,
    int count,
    int width,
    int missing,
    float order,
    int thread,
    int threads,
    float* block_scratch,
    int capacity,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    MathBlockSlot* output);

#line 1190 "WindowModule.cs"
__device__ void mathblocks_window_two_product(float a, float b, float* p, float* e);

#line 1385 "WindowModule.cs"
__device__ void mathblocks_window_two_sum(float a, float b, float* s, float* e);

#line 926 "WindowModule.cs"
__device__ bool mathblocks_window_value(
    int source,
    const float* a,
    const float* b,
    const int* flags,
    int count,
    const int* present,
    int rows,
    const MathBlockSlot* first_parameter,
    const MathBlockSlot* second_parameter,
    float* scratch,
    float* value);

#line 9 "Shared/MathBlockBitCount.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(unsigned long long value)
#line 9 "Shared/MathBlockBitCount.cs"
{
#line 9 "Shared/MathBlockBitCount.cs"
    return __popcll(value);
}

#line 7 "Shared/MathBlockBitCount.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(unsigned int value)
#line 7 "Shared/MathBlockBitCount.cs"
{
#line 7 "Shared/MathBlockBitCount.cs"
    return __popc(value);
}

#line 61 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Add_f9aee319a006c9b4(unsigned long long* low, unsigned long long* high, long long product)
#line 62 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 63 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_0 = *(low);
#line 63 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long sum = ((csharp2cuda_temp_0) + (((unsigned long long)(product))));
#line 64 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 64 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long* csharp2cuda_temp_1 = high;
#line 64 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 64 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_3 = *(low);
#line 64 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_4;
#line 64 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (((sum) < (csharp2cuda_temp_3)))
    {
#line 64 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_4 = 1ull;
    }
    else
    {
#line 64 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_4 = 0ull;
    }
    (*(csharp2cuda_temp_1) = ((csharp2cuda_temp_2) + (csharp2cuda_temp_4)));
#line 65 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 65 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long* csharp2cuda_temp_5 = low;
    (*(csharp2cuda_temp_5) = sum);
}

#line 25 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Bits_096528a7d237b0f9(int width)
#line 26 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 27 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long pairs = csharp2cuda_i64_mul(((long long)(width)), ((long long)(csharp2cuda_i32_sub(width, 1))));
#line 28 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int length = 0;
#line 29 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    while (true)
    {
        if (!(((pairs) > (0LL))))
            break;
#line 30 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        {
#line 31 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 31 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            int* csharp2cuda_temp_0 = &(length);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 32 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 32 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            long long* csharp2cuda_temp_1 = &(pairs);
#line 32 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            long long csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
            (*(csharp2cuda_temp_1) = csharp2cuda_i64_shr(csharp2cuda_temp_2, 1));
        }
    }
#line 34 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    return csharp2cuda_i32_div(csharp2cuda_i32_sub(63, length), 2);
}

#line 162 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Correlation_f417a74ee02ec46f(long long* totals, int width)
#line 163 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 164 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long square = cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(csharp2cuda_i64_mul(((long long)(width)), ((long long)(width))));
#line 165 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long twice = cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(csharp2cuda_i64_mul(2LL, ((long long)(width))));
#line 166 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_0 = (totals)[6];
#line 166 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long sa = cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(csharp2cuda_temp_0);
#line 167 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_1 = (totals)[7];
#line 167 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long sb = cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(csharp2cuda_temp_1);
#line 168 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_2 = (totals)[3];
#line 168 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_3 = (totals)[8];
#line 168 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_4 = (totals)[9];
#line 168 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long covariance = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Moment_3d21e2828d9cbcdd(square, twice, csharp2cuda_temp_2, csharp2cuda_temp_3, csharp2cuda_temp_4, sa, sb);
#line 169 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_5 = (totals)[4];
#line 169 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_6 = (totals)[10];
#line 169 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_7 = (totals)[11];
#line 169 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long varianceX = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Moment_3d21e2828d9cbcdd(square, twice, csharp2cuda_temp_5, csharp2cuda_temp_6, csharp2cuda_temp_7, sa, sa);
#line 170 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_8 = (totals)[5];
#line 170 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_9 = (totals)[12];
#line 170 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_10 = (totals)[13];
#line 170 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long varianceY = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Moment_3d21e2828d9cbcdd(square, twice, csharp2cuda_temp_8, csharp2cuda_temp_9, csharp2cuda_temp_10, sb, sb);
#line 171 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 171 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long* csharp2cuda_temp_11 = &(covariance);
#line 171 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    bool csharp2cuda_temp_12 = cs2cuda_global_namespace_MathBlockSoftDouble_Less_a5ef80b4bb9b39f8(0ull, covariance);
#line 171 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_13;
#line 171 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (csharp2cuda_temp_12)
    {
#line 171 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_13 = covariance;
    }
    else
    {
#line 171 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_13 = 0ull;
    }
    (*(csharp2cuda_temp_11) = csharp2cuda_temp_13);
#line 173 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_14 = cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(varianceX, varianceY);
#line 173 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_15 = cs2cuda_global_namespace_MathBlockSoftDouble_Div_e0b15a19922764e8(covariance, cs2cuda_global_namespace_MathBlockSoftDouble_Sqrt_bd3bd0250e546faf(csharp2cuda_temp_14));
#line 172 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long ratio = cs2cuda_global_namespace_MathBlockSoftDouble_Sqrt_bd3bd0250e546faf(csharp2cuda_temp_15);
#line 174 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    return __int_as_float(csharp2cuda_i32_from_bits(cs2cuda_global_namespace_MathBlockSoftDouble_ToSingle_beb6890c164566a0(ratio)));
}

#line 99 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Distance_30d8afddc9716922(long long left, long long right)
#line 100 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 101 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 101 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_0;
#line 101 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (((left) > (right)))
    {
#line 101 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_0 = csharp2cuda_i64_sub(left, right);
    }
    else
    {
#line 101 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_0 = csharp2cuda_i64_sub(right, left);
    }
    return csharp2cuda_temp_0;
}

#line 38 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Exponent_9b7c86ca8f588c46(unsigned long long pattern)
#line 39 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 40 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    return csharp2cuda_i32_sub(csharp2cuda_i32_from_bits(((csharp2cuda_u64_shr(pattern, 52)) & (2047ull))), 1023);
}

#line 178 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ unsigned long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Moment_3d21e2828d9cbcdd(unsigned long long square, unsigned long long twice, long long pairs, long long low, long long high, unsigned long long first, unsigned long long second)
#line 179 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 180 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long doubled = cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(2LL), cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(pairs));
#line 182 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_0 = cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(square, doubled);
#line 182 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Wide_cd5bf30253fea7aa(((unsigned long long)(low)), high);
#line 182 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_2 = cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(twice, csharp2cuda_temp_1);
#line 181 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long difference = cs2cuda_global_namespace_MathBlockSoftDouble_Sub_987abd19fac8cf55(csharp2cuda_temp_0, csharp2cuda_temp_2);
#line 183 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 183 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_3 = cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(first, second);
    return cs2cuda_global_namespace_MathBlockSoftDouble_Add_f9aee319a006c9b4(difference, csharp2cuda_temp_3);
}

#line 72 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(float value, int exponent)
#line 73 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int pattern = __float_as_int(value);
#line 75 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int field = csharp2cuda_i32_and(csharp2cuda_i32_shr(pattern, 23), 255);
#line 76 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int mantissa = ((unsigned int)(csharp2cuda_i32_and(pattern, 8388607)));
#line 77 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (((field) == (0)))
    {
#line 78 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 78 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        int* csharp2cuda_temp_0 = &(field);
        (*(csharp2cuda_temp_0) = 1);
    }
    else
    {
#line 80 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 80 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        unsigned int* csharp2cuda_temp_1 = &(mantissa);
#line 80 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        unsigned int csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
        (*(csharp2cuda_temp_1) = ((csharp2cuda_temp_2) | (8388608u)));
    }
#line 81 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int shift = csharp2cuda_i32_sub(csharp2cuda_i32_sub(field, 150), exponent);
#line 82 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long units = 0LL;
#line 83 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (((shift) >= (0)))
#line 84 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 85 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 85 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        long long* csharp2cuda_temp_3 = &(units);
        (*(csharp2cuda_temp_3) = csharp2cuda_i64_shl(((long long)(mantissa)), csharp2cuda_i32_and(shift, 63)));
    }
    else
    {
#line 87 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        if (((shift) > (csharp2cuda_i32_neg(25))))
#line 88 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        {
#line 89 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            unsigned int whole = csharp2cuda_u32_shr(mantissa, csharp2cuda_i32_neg(shift));
#line 90 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            unsigned int rest = ((mantissa) & (((csharp2cuda_u32_shl(1u, csharp2cuda_i32_neg(shift))) - (1u))));
#line 91 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            unsigned int half = csharp2cuda_u32_shl(1u, csharp2cuda_i32_sub(csharp2cuda_i32_neg(shift), 1));
#line 92 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 92 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            bool csharp2cuda_temp_4;
#line 92 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            if (!(((rest) > (half))))
            {
#line 92 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                bool csharp2cuda_temp_5;
#line 92 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                if (((rest) == (half)))
                {
#line 92 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_5 = ((((whole) & (1u))) != (0u));
                }
                else
                {
#line 92 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_5 = false;
                }
#line 92 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                csharp2cuda_temp_4 = csharp2cuda_temp_5;
            }
            else
            {
#line 92 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                csharp2cuda_temp_4 = true;
            }
            if (csharp2cuda_temp_4)
            {
#line 93 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 93 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int* csharp2cuda_temp_6 = &(whole);
                (*(csharp2cuda_temp_6))++;
            }
#line 94 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 94 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            long long* csharp2cuda_temp_7 = &(units);
            (*(csharp2cuda_temp_7) = ((long long)(whole)));
        }
    }
#line 96 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 96 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_8;
#line 96 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (((pattern) < (0)))
    {
#line 96 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_8 = csharp2cuda_i64_neg(units);
    }
    else
    {
#line 96 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_8 = units;
    }
    return csharp2cuda_temp_8;
}

#line 108 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Row_a013e119fec906fb(float* x, float* y, int end, int width, int bits, long long* totals, unsigned int* sums)
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 110 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int first = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
#line 111 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float lowX = (x)[first];
#line 112 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float highX = lowX;
#line 113 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float lowY = (y)[first];
#line 114 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float highY = lowY;
#line 115 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 115 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        int row = csharp2cuda_i32_add(first, 1);
        while (true)
        {
            if (!(((row) <= (end))))
                break;
#line 116 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            {
#line 117 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float valueX = (x)[row];
#line 118 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float valueY = (y)[row];
#line 119 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 119 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float* csharp2cuda_temp_1 = &(lowX);
#line 119 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float csharp2cuda_temp_2;
#line 119 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                if (((valueX) < (lowX)))
                {
#line 119 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_2 = valueX;
                }
                else
                {
#line 119 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_2 = lowX;
                }
                (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 120 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 120 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float* csharp2cuda_temp_3 = &(highX);
#line 120 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float csharp2cuda_temp_4;
#line 120 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                if (((valueX) > (highX)))
                {
#line 120 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_4 = valueX;
                }
                else
                {
#line 120 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_4 = highX;
                }
                (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 121 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 121 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float* csharp2cuda_temp_5 = &(lowY);
#line 121 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float csharp2cuda_temp_6;
#line 121 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                if (((valueY) < (lowY)))
                {
#line 121 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_6 = valueY;
                }
                else
                {
#line 121 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_6 = lowY;
                }
                (*(csharp2cuda_temp_5) = csharp2cuda_temp_6);
#line 122 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 122 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float* csharp2cuda_temp_7 = &(highY);
#line 122 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float csharp2cuda_temp_8;
#line 122 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                if (((valueY) > (highY)))
                {
#line 122 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_8 = valueY;
                }
                else
                {
#line 122 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_8 = highY;
                }
                (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
            }
#line 115 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 124 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 124 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    bool csharp2cuda_temp_9;
#line 124 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (!((!(((highX) > (lowX))))))
    {
#line 124 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_9 = (!(((highY) > (lowY))));
    }
    else
    {
#line 124 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_9 = true;
    }
    if (csharp2cuda_temp_9)
#line 125 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 126 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 126 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        long long* csharp2cuda_temp_10 = &((totals)[0]);
        (*(csharp2cuda_temp_10) = 0LL);
#line 127 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        return false;
    }
#line 129 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int exponentX = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Unit_8f26e0f086cc2787(lowX, highX, bits);
#line 130 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int exponentY = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Unit_8f26e0f086cc2787(lowY, highY, bits);
#line 131 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int* a = sums;
#line 132 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int* b = csharp2cuda_pointer_add(sums, width);
#line 133 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 133 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_11 = (totals)[0];
#line 133 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    bool csharp2cuda_temp_12;
#line 133 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (((csharp2cuda_temp_11) == (1LL)))
    {
#line 133 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        long long csharp2cuda_temp_13 = (totals)[1];
#line 133 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_12 = ((csharp2cuda_temp_13) == (((long long)(exponentX))));
    }
    else
    {
#line 133 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_12 = false;
    }
#line 133 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    bool csharp2cuda_temp_14;
#line 133 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (csharp2cuda_temp_12)
    {
#line 133 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        long long csharp2cuda_temp_15 = (totals)[2];
#line 133 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_14 = ((csharp2cuda_temp_15) == (((long long)(exponentY))));
    }
    else
    {
#line 133 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_14 = false;
    }
    if (csharp2cuda_temp_14)
    {
#line 134 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Slide_eaf5b9cd31c0b966(x, y, end, width, exponentX, exponentY, totals, sums);
    }
    else
    {
#line 136 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Start_ae1c7f13b7c0c47f(x, y, end, width, exponentX, exponentY, totals, sums);
    }
#line 138 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long productsLow = 0ull;
#line 139 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long productsHigh = 0ull;
#line 140 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long squaresALow = 0ull;
#line 141 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long squaresAHigh = 0ull;
#line 142 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long squaresBLow = 0ull;
#line 143 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long squaresBHigh = 0ull;
#line 144 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 144 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        int place = 0;
        while (true)
        {
            if (!(((place) < (width))))
                break;
#line 145 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            {
#line 146 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 146 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned long long* csharp2cuda_temp_17 = &(productsLow);
#line 146 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned long long* csharp2cuda_temp_18 = &(productsHigh);
#line 146 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_19 = (a)[place];
#line 146 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_20 = (b)[place];
                cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Add_f9aee319a006c9b4(csharp2cuda_temp_17, csharp2cuda_temp_18, csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_19)), ((long long)(csharp2cuda_temp_20))));
#line 147 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 147 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned long long* csharp2cuda_temp_21 = &(squaresALow);
#line 147 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned long long* csharp2cuda_temp_22 = &(squaresAHigh);
#line 147 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_23 = (a)[place];
#line 147 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_24 = (a)[place];
                cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Add_f9aee319a006c9b4(csharp2cuda_temp_21, csharp2cuda_temp_22, csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_23)), ((long long)(csharp2cuda_temp_24))));
#line 148 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 148 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned long long* csharp2cuda_temp_25 = &(squaresBLow);
#line 148 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned long long* csharp2cuda_temp_26 = &(squaresBHigh);
#line 148 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_27 = (b)[place];
#line 148 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_28 = (b)[place];
                cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Add_f9aee319a006c9b4(csharp2cuda_temp_25, csharp2cuda_temp_26, csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_27)), ((long long)(csharp2cuda_temp_28))));
            }
#line 144 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            int* csharp2cuda_temp_16 = &(place);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
        }
    }
#line 150 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 150 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_29 = &((totals)[8]);
    (*(csharp2cuda_temp_29) = csharp2cuda_i64_from_bits(productsLow));
#line 151 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 151 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_30 = &((totals)[9]);
    (*(csharp2cuda_temp_30) = csharp2cuda_i64_from_bits(productsHigh));
#line 152 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 152 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_31 = &((totals)[10]);
    (*(csharp2cuda_temp_31) = csharp2cuda_i64_from_bits(squaresALow));
#line 153 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 153 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_32 = &((totals)[11]);
    (*(csharp2cuda_temp_32) = csharp2cuda_i64_from_bits(squaresAHigh));
#line 154 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 154 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_33 = &((totals)[12]);
    (*(csharp2cuda_temp_33) = csharp2cuda_i64_from_bits(squaresBLow));
#line 155 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 155 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_34 = &((totals)[13]);
    (*(csharp2cuda_temp_34) = csharp2cuda_i64_from_bits(squaresBHigh));
#line 156 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    return true;
}

#line 248 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Slide_eaf5b9cd31c0b966(float* x, float* y, int end, int width, int exponentX, int exponentY, long long* totals, unsigned int* sums)
#line 249 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 250 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int* a = sums;
#line 251 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int* b = csharp2cuda_pointer_add(sums, width);
#line 252 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int first = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
#line 253 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int newest = csharp2cuda_i32_rem(end, width);
#line 254 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float csharp2cuda_temp_0 = (x)[csharp2cuda_i32_sub(first, 1)];
#line 254 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long oldX = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_0, exponentX);
#line 255 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float csharp2cuda_temp_1 = (y)[csharp2cuda_i32_sub(first, 1)];
#line 255 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long oldY = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_1, exponentY);
#line 256 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float csharp2cuda_temp_2 = (x)[end];
#line 256 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long newX = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_2, exponentX);
#line 257 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float csharp2cuda_temp_3 = (y)[end];
#line 257 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long newY = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_3, exponentY);
#line 258 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long sumX = 0LL;
#line 259 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long sumY = 0LL;
#line 260 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long goneX = 0LL;
#line 261 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long goneY = 0LL;
#line 262 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long p = 0LL;
#line 263 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long tx = 0LL;
#line 264 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long ty = 0LL;
#line 265 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int place = csharp2cuda_i32_rem(first, width);
#line 266 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 266 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        int row = first;
        while (true)
        {
            if (!(((row) < (end))))
                break;
#line 267 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            {
#line 268 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float csharp2cuda_temp_5 = (x)[row];
#line 268 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long q = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_5, exponentX);
#line 269 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float csharp2cuda_temp_6 = (y)[row];
#line 269 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long r = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_6, exponentY);
#line 270 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long dxOld = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Distance_30d8afddc9716922(q, oldX);
#line 271 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long dyOld = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Distance_30d8afddc9716922(r, oldY);
#line 272 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long dx = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Distance_30d8afddc9716922(q, newX);
#line 273 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long dy = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Distance_30d8afddc9716922(r, newY);
#line 274 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 274 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int* csharp2cuda_temp_7 = &((a)[place]);
#line 274 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_8 = (a)[place];
                (*(csharp2cuda_temp_7) = ((unsigned int)(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(csharp2cuda_temp_8)), dx), dxOld))));
#line 275 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 275 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int* csharp2cuda_temp_9 = &((b)[place]);
#line 275 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_10 = (b)[place];
                (*(csharp2cuda_temp_9) = ((unsigned int)(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(csharp2cuda_temp_10)), dy), dyOld))));
#line 276 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 276 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long* csharp2cuda_temp_11 = &(sumX);
#line 276 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
                (*(csharp2cuda_temp_11) = csharp2cuda_i64_add(csharp2cuda_temp_12, dx));
#line 277 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 277 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long* csharp2cuda_temp_13 = &(sumY);
#line 277 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
                (*(csharp2cuda_temp_13) = csharp2cuda_i64_add(csharp2cuda_temp_14, dy));
#line 278 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 278 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long* csharp2cuda_temp_15 = &(goneX);
#line 278 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long csharp2cuda_temp_16 = *(csharp2cuda_temp_15);
                (*(csharp2cuda_temp_15) = csharp2cuda_i64_add(csharp2cuda_temp_16, dxOld));
#line 279 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 279 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long* csharp2cuda_temp_17 = &(goneY);
#line 279 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
                (*(csharp2cuda_temp_17) = csharp2cuda_i64_add(csharp2cuda_temp_18, dyOld));
#line 280 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 280 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long* csharp2cuda_temp_19 = &(p);
#line 280 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
                (*(csharp2cuda_temp_19) = csharp2cuda_i64_add(csharp2cuda_temp_20, csharp2cuda_i64_sub(csharp2cuda_i64_mul(dx, dy), csharp2cuda_i64_mul(dxOld, dyOld))));
#line 281 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 281 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long* csharp2cuda_temp_21 = &(tx);
#line 281 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long csharp2cuda_temp_22 = *(csharp2cuda_temp_21);
                (*(csharp2cuda_temp_21) = csharp2cuda_i64_add(csharp2cuda_temp_22, csharp2cuda_i64_sub(csharp2cuda_i64_mul(dx, dx), csharp2cuda_i64_mul(dxOld, dxOld))));
#line 282 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 282 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long* csharp2cuda_temp_23 = &(ty);
#line 282 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long csharp2cuda_temp_24 = *(csharp2cuda_temp_23);
                (*(csharp2cuda_temp_23) = csharp2cuda_i64_add(csharp2cuda_temp_24, csharp2cuda_i64_sub(csharp2cuda_i64_mul(dy, dy), csharp2cuda_i64_mul(dyOld, dyOld))));
#line 283 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 283 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                int* csharp2cuda_temp_25 = &(place);
#line 283 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                int csharp2cuda_temp_26;
#line 283 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                if (((csharp2cuda_i32_add(place, 1)) == (width)))
                {
#line 283 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_26 = 0;
                }
                else
                {
#line 283 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_26 = csharp2cuda_i32_add(place, 1);
                }
                (*(csharp2cuda_temp_25) = csharp2cuda_temp_26);
            }
#line 266 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            int* csharp2cuda_temp_4 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
        }
    }
#line 285 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 285 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int* csharp2cuda_temp_27 = &((a)[newest]);
    (*(csharp2cuda_temp_27) = ((unsigned int)(sumX)));
#line 286 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 286 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int* csharp2cuda_temp_28 = &((b)[newest]);
    (*(csharp2cuda_temp_28) = ((unsigned int)(sumY)));
#line 287 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 287 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_29 = &((totals)[3]);
#line 287 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_30 = *(csharp2cuda_temp_29);
    (*(csharp2cuda_temp_29) = csharp2cuda_i64_add(csharp2cuda_temp_30, p));
#line 288 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 288 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_31 = &((totals)[4]);
#line 288 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_32 = *(csharp2cuda_temp_31);
    (*(csharp2cuda_temp_31) = csharp2cuda_i64_add(csharp2cuda_temp_32, tx));
#line 289 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 289 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_33 = &((totals)[5]);
#line 289 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_34 = *(csharp2cuda_temp_33);
    (*(csharp2cuda_temp_33) = csharp2cuda_i64_add(csharp2cuda_temp_34, ty));
#line 290 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 290 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_35 = &((totals)[6]);
#line 290 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_36 = *(csharp2cuda_temp_35);
    (*(csharp2cuda_temp_35) = csharp2cuda_i64_add(csharp2cuda_temp_36, csharp2cuda_i64_mul(2LL, csharp2cuda_i64_sub(sumX, goneX))));
#line 291 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 291 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_37 = &((totals)[7]);
#line 291 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_38 = *(csharp2cuda_temp_37);
    (*(csharp2cuda_temp_37) = csharp2cuda_i64_add(csharp2cuda_temp_38, csharp2cuda_i64_mul(2LL, csharp2cuda_i64_sub(sumY, goneY))));
}

#line 197 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Start_ae1c7f13b7c0c47f(
    float* x,
    float* y,
    int end,
    int width,
    int exponentX,
    int exponentY,
    long long* totals,
    unsigned int* sums)
#line 199 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 200 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int* a = sums;
#line 201 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int* b = csharp2cuda_pointer_add(sums, width);
#line 202 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int first = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
#line 203 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 203 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        int place = 0;
        while (true)
        {
            if (!(((place) < (width))))
                break;
#line 204 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            {
#line 205 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 205 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int* csharp2cuda_temp_1 = &((a)[place]);
                (*(csharp2cuda_temp_1) = 0u);
#line 206 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 206 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int* csharp2cuda_temp_2 = &((b)[place]);
                (*(csharp2cuda_temp_2) = 0u);
            }
#line 203 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            int* csharp2cuda_temp_0 = &(place);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 208 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long p = 0LL;
#line 209 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long tx = 0LL;
#line 210 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long ty = 0LL;
#line 211 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long sumA = 0LL;
#line 212 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long sumB = 0LL;
#line 213 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 213 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        int row = csharp2cuda_i32_add(first, 1);
        while (true)
        {
            if (!(((row) <= (end))))
                break;
#line 214 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            {
#line 215 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float csharp2cuda_temp_4 = (x)[row];
#line 215 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long rowX = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_4, exponentX);
#line 216 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float csharp2cuda_temp_5 = (y)[row];
#line 216 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long rowY = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_5, exponentY);
#line 217 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                int place = csharp2cuda_i32_rem(row, width);
#line 218 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                {
#line 218 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    int other = first;
                    while (true)
                    {
                        if (!(((other) < (row))))
                            break;
#line 219 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                        {
#line 220 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            float csharp2cuda_temp_7 = (x)[other];
#line 220 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            long long dx = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Distance_30d8afddc9716922(rowX, cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_7, exponentX));
#line 221 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            float csharp2cuda_temp_8 = (y)[other];
#line 221 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            long long dy = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Distance_30d8afddc9716922(rowY, cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_8, exponentY));
#line 222 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            int slot = csharp2cuda_i32_rem(other, width);
#line 223 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 223 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            unsigned int* csharp2cuda_temp_9 = &((a)[place]);
#line 223 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            unsigned int csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
                            (*(csharp2cuda_temp_9) = ((csharp2cuda_temp_10) + (((unsigned int)(dx)))));
#line 224 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 224 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            unsigned int* csharp2cuda_temp_11 = &((a)[slot]);
#line 224 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            unsigned int csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
                            (*(csharp2cuda_temp_11) = ((csharp2cuda_temp_12) + (((unsigned int)(dx)))));
#line 225 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 225 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            unsigned int* csharp2cuda_temp_13 = &((b)[place]);
#line 225 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            unsigned int csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
                            (*(csharp2cuda_temp_13) = ((csharp2cuda_temp_14) + (((unsigned int)(dy)))));
#line 226 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 226 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            unsigned int* csharp2cuda_temp_15 = &((b)[slot]);
#line 226 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            unsigned int csharp2cuda_temp_16 = *(csharp2cuda_temp_15);
                            (*(csharp2cuda_temp_15) = ((csharp2cuda_temp_16) + (((unsigned int)(dy)))));
#line 227 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 227 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            long long* csharp2cuda_temp_17 = &(p);
#line 227 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            long long csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
                            (*(csharp2cuda_temp_17) = csharp2cuda_i64_add(csharp2cuda_temp_18, csharp2cuda_i64_mul(dx, dy)));
#line 228 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 228 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            long long* csharp2cuda_temp_19 = &(tx);
#line 228 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            long long csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
                            (*(csharp2cuda_temp_19) = csharp2cuda_i64_add(csharp2cuda_temp_20, csharp2cuda_i64_mul(dx, dx)));
#line 229 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 229 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            long long* csharp2cuda_temp_21 = &(ty);
#line 229 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            long long csharp2cuda_temp_22 = *(csharp2cuda_temp_21);
                            (*(csharp2cuda_temp_21) = csharp2cuda_i64_add(csharp2cuda_temp_22, csharp2cuda_i64_mul(dy, dy)));
                        }
#line 218 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                        int* csharp2cuda_temp_6 = &(other);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                    }
                }
            }
#line 213 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            int* csharp2cuda_temp_3 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
        }
    }
#line 232 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 232 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        int place = 0;
        while (true)
        {
            if (!(((place) < (width))))
                break;
#line 233 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            {
#line 234 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 234 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long* csharp2cuda_temp_24 = &(sumA);
#line 234 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
#line 234 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_26 = (a)[place];
                (*(csharp2cuda_temp_24) = csharp2cuda_i64_add(csharp2cuda_temp_25, ((long long)(csharp2cuda_temp_26))));
#line 235 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 235 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long* csharp2cuda_temp_27 = &(sumB);
#line 235 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long csharp2cuda_temp_28 = *(csharp2cuda_temp_27);
#line 235 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_29 = (b)[place];
                (*(csharp2cuda_temp_27) = csharp2cuda_i64_add(csharp2cuda_temp_28, ((long long)(csharp2cuda_temp_29))));
            }
#line 232 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            int* csharp2cuda_temp_23 = &(place);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_23));
        }
    }
#line 237 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 237 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_30 = &((totals)[0]);
    (*(csharp2cuda_temp_30) = 1LL);
#line 238 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 238 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_31 = &((totals)[1]);
    (*(csharp2cuda_temp_31) = ((long long)(exponentX)));
#line 239 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 239 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_32 = &((totals)[2]);
    (*(csharp2cuda_temp_32) = ((long long)(exponentY)));
#line 240 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 240 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_33 = &((totals)[3]);
    (*(csharp2cuda_temp_33) = p);
#line 241 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 241 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_34 = &((totals)[4]);
    (*(csharp2cuda_temp_34) = tx);
#line 242 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 242 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_35 = &((totals)[5]);
    (*(csharp2cuda_temp_35) = ty);
#line 243 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 243 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_36 = &((totals)[6]);
    (*(csharp2cuda_temp_36) = sumA);
#line 244 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 244 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_37 = &((totals)[7]);
    (*(csharp2cuda_temp_37) = sumB);
}

#line 45 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Unit_8f26e0f086cc2787(float low, float high, int bits)
#line 46 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 47 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long range = cs2cuda_global_namespace_MathBlockSoftDouble_Sub_987abd19fac8cf55(cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Widen_f1e5b0f4b9b7120c(high), cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Widen_f1e5b0f4b9b7120c(low));
#line 48 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int exponent = csharp2cuda_i32_sub(csharp2cuda_i32_add(cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Exponent_9b7c86ca8f588c46(range), 1), bits);
#line 49 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float csharp2cuda_temp_0;
#line 49 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (((high) > ((-(low)))))
    {
#line 49 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_0 = high;
    }
    else
    {
#line 49 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_0 = (-(low));
    }
#line 49 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float largest = csharp2cuda_temp_0;
#line 50 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int lowest = csharp2cuda_i32_sub(cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Exponent_9b7c86ca8f588c46(cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Widen_f1e5b0f4b9b7120c(largest)), 60);
#line 51 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 51 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int* csharp2cuda_temp_1 = &(exponent);
#line 51 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int csharp2cuda_temp_2;
#line 51 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (((exponent) > (lowest)))
    {
#line 51 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_2 = exponent;
    }
    else
    {
#line 51 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_2 = lowest;
    }
    (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 52 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    return csharp2cuda_i32_shl(csharp2cuda_i32_shr(csharp2cuda_i32_add(exponent, 3), 2), 2);
}

#line 187 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ unsigned long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Wide_cd5bf30253fea7aa(unsigned long long low, long long high)
#line 188 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 190 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_0 = cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(csharp2cuda_i64_from_bits(csharp2cuda_u64_shr(low, 32))), cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(csharp2cuda_i64_shl(1LL, 32)));
#line 189 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long rounded = cs2cuda_global_namespace_MathBlockSoftDouble_Add_f9aee319a006c9b4(csharp2cuda_temp_0, cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(csharp2cuda_i64_from_bits(((low) & (4294967295ull)))));
#line 192 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long shift = cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(csharp2cuda_i64_shl(1LL, 32)), cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(csharp2cuda_i64_shl(1LL, 32)));
#line 193 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 193 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_1 = cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(high), shift);
    return cs2cuda_global_namespace_MathBlockSoftDouble_Add_f9aee319a006c9b4(csharp2cuda_temp_1, rounded);
}

#line 55 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ unsigned long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Widen_f1e5b0f4b9b7120c(float value)
#line 56 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 57 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    return cs2cuda_global_namespace_MathBlockSoftDouble_FromSingle_b6df1c6fa35ace59(((unsigned int)(__float_as_int(value))));
}

#line 7 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_IsAdmissible_1989fd809817ef90(bool lastPresent, int width, int count, int maxMissing)
#line 8 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
{
#line 9 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
#line 9 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    bool csharp2cuda_temp_0;
#line 9 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
    if (lastPresent)
    {
#line 9 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_i32_sub(width, count)) <= (maxMissing));
    }
    else
    {
#line 9 "../../Supprocom.MathBlocks/Core/Masked/MathBlockMaskedGather.cs"
        csharp2cuda_temp_0 = false;
    }
    return csharp2cuda_temp_0;
}

#line 182 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Deviation_44f02818f1246434(unsigned long long* words, int* counts, int capacity, float* sorted, int width, float median)
#line 183 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 184 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float position = __fmul_rn(0.5f, ((float)(csharp2cuda_i32_sub(width, 1))));
#line 185 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int lower = csharp2cuda_f64_to_i32(floorf(position));
#line 186 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
#line 187 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float weight = __fsub_rn(position, ((float)(lower)));
#line 188 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((width) == (1)))
    {
#line 189 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        return cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(words, counts, capacity, sorted, 0, median);
    }
#line 190 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int split = csharp2cuda_i32_add(lower, 1);
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, lower);
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float csharp2cuda_temp_1 = (sorted)[csharp2cuda_temp_0];
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    bool csharp2cuda_temp_2;
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((csharp2cuda_temp_1) <= (median)))
    {
#line 193 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, split);
#line 193 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_4 = (sorted)[csharp2cuda_temp_3];
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_2 = ((csharp2cuda_temp_4) >= (median));
    }
    else
    {
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_2 = false;
    }
    if ((!(csharp2cuda_temp_2)))
#line 194 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 195 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int low = 0;
#line 196 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int high = capacity;
#line 197 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        while (true)
        {
            if (!(((low) < (high))))
                break;
#line 198 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            {
#line 199 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int middle = csharp2cuda_i32_add(low, csharp2cuda_i32_shr(csharp2cuda_i32_sub(high, low), 1));
#line 201 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 201 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                float csharp2cuda_temp_5 = (sorted)[middle];
                if ((!(((csharp2cuda_temp_5) >= (median)))))
                {
#line 202 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 202 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    int* csharp2cuda_temp_6 = &(low);
                    (*(csharp2cuda_temp_6) = csharp2cuda_i32_add(middle, 1));
                }
                else
                {
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 204 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    int* csharp2cuda_temp_7 = &(high);
                    (*(csharp2cuda_temp_7) = middle);
                }
            }
        }
#line 206 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 206 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int* csharp2cuda_temp_8 = &(split);
#line 206 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_9 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountBelow_6925fd6819eed9a1(words, counts, capacity, low);
        (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
    }
#line 208 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int take = csharp2cuda_i32_add(lower, 1);
#line 209 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int right = csharp2cuda_i32_sub(width, split);
#line 210 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_10;
#line 210 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((take) > (right)))
    {
#line 210 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_10 = csharp2cuda_i32_sub(take, right);
    }
    else
    {
#line 210 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_10 = 0;
    }
#line 210 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int from = csharp2cuda_temp_10;
#line 211 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_11;
#line 211 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((take) < (split)))
    {
#line 211 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_11 = take;
    }
    else
    {
#line 211 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_11 = split;
    }
#line 211 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int to = csharp2cuda_temp_11;
#line 212 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    while (true)
    {
        if (!(((from) < (to))))
            break;
#line 213 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 214 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int middle = csharp2cuda_i32_add(from, csharp2cuda_i32_shr(csharp2cuda_i32_sub(to, from), 1));
#line 215 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 215 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float csharp2cuda_temp_12 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(words, counts, capacity, sorted, csharp2cuda_i32_sub(csharp2cuda_i32_sub(split, 1), middle), median);
#line 216 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float csharp2cuda_temp_13 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(words, counts, capacity, sorted, csharp2cuda_i32_sub(csharp2cuda_i32_add(split, lower), middle), median);
            if (((csharp2cuda_temp_12) < (csharp2cuda_temp_13)))
            {
#line 217 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 217 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_14 = &(from);
                (*(csharp2cuda_temp_14) = csharp2cuda_i32_add(middle, 1));
            }
            else
            {
#line 219 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 219 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_15 = &(to);
                (*(csharp2cuda_temp_15) = middle);
            }
        }
    }
#line 221 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int taken = from;
#line 222 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int fromRight = csharp2cuda_i32_sub(take, taken);
#line 223 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float lowerValue = 0.0f;
#line 224 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((taken) > (0)))
    {
#line 225 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 225 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float* csharp2cuda_temp_16 = &(lowerValue);
#line 225 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_17 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(words, counts, capacity, sorted, csharp2cuda_i32_sub(split, taken), median);
        (*(csharp2cuda_temp_16) = csharp2cuda_temp_17);
    }
#line 226 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((fromRight) > (0)))
    {
#line 227 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 227 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float* csharp2cuda_temp_18 = &(lowerValue);
#line 227 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_19 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(words, counts, capacity, sorted, csharp2cuda_i32_sub(csharp2cuda_i32_add(split, fromRight), 1), median);
        (*(csharp2cuda_temp_18) = csharp2cuda_f32_maximum(lowerValue, csharp2cuda_temp_19));
    }
#line 228 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float upperValue = lowerValue;
#line 229 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((upper) != (lower)))
#line 230 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 231 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 231 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float* csharp2cuda_temp_20 = &(upperValue);
        (*(csharp2cuda_temp_20) = __int_as_float(csharp2cuda_i32_from_bits(0x7f800000u)));
#line 232 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (((taken) < (split)))
        {
#line 233 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 233 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float* csharp2cuda_temp_21 = &(upperValue);
#line 233 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float csharp2cuda_temp_22 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(words, counts, capacity, sorted, csharp2cuda_i32_sub(csharp2cuda_i32_sub(split, 1), taken), median);
            (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
        }
#line 234 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (((fromRight) < (right)))
        {
#line 235 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 235 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float* csharp2cuda_temp_23 = &(upperValue);
#line 235 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float csharp2cuda_temp_24 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(words, counts, capacity, sorted, csharp2cuda_i32_add(split, fromRight), median);
            (*(csharp2cuda_temp_23) = csharp2cuda_f32_minimum(upperValue, csharp2cuda_temp_24));
        }
    }
#line 237 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return __fadd_rn(__fmul_rn(lowerValue, __fsub_rn(1.0f, weight)), __fmul_rn(upperValue, weight));
}

#line 172 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(unsigned long long* words, int* counts, int capacity, float* sorted, int k, float median)
#line 173 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 174 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, k);
#line 174 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float csharp2cuda_temp_1 = (sorted)[csharp2cuda_temp_0];
#line 174 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float difference = __fsub_rn(csharp2cuda_temp_1, median);
#line 176 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return __int_as_float(csharp2cuda_i32_and(__float_as_int(difference), 2147483647));
}

#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_FirstMaximum_eff31c8c83c05e95(unsigned long long* words, int* counts, int capacity, float* sorted, int width)
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 153 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int rank = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, csharp2cuda_i32_sub(width, 1));
#line 154 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float value = (sorted)[rank];
#line 155 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((value) != (0.0f)))
    {
#line 156 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        return value;
    }
#line 157 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int low = 0;
#line 158 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int high = rank;
#line 159 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    while (true)
    {
        if (!(((low) < (high))))
            break;
#line 160 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 161 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int middle = csharp2cuda_i32_add(low, csharp2cuda_i32_shr(csharp2cuda_i32_sub(high, low), 1));
#line 162 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 162 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float csharp2cuda_temp_0 = (sorted)[middle];
            if (((csharp2cuda_temp_0) < (0.0f)))
            {
#line 163 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 163 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_1 = &(low);
                (*(csharp2cuda_temp_1) = csharp2cuda_i32_add(middle, 1));
            }
            else
            {
#line 165 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 165 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_2 = &(high);
                (*(csharp2cuda_temp_2) = middle);
            }
        }
    }
#line 167 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int earliest = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountBelow_6925fd6819eed9a1(words, counts, capacity, low);
#line 168 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 168 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, earliest);
    return (sorted)[csharp2cuda_temp_3];
}

#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_GroupRows_046a0de07462e6e1(long long width, long long lanes)
#line 20 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 21 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    long long byLanes = csharp2cuda_i64_mul(64LL, lanes);
#line 22 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    long long byWidth = csharp2cuda_i64_mul(4LL, width);
#line 23 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 23 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    long long csharp2cuda_temp_0;
#line 23 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((byLanes) > (byWidth)))
    {
#line 23 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = byLanes;
    }
    else
    {
#line 23 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = byWidth;
    }
    return csharp2cuda_temp_0;
}

#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Interpolate_988dee368cd25490(unsigned long long* words, float* sorted, int rank, int width, float probability)
#line 138 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 139 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(width, 1))));
#line 140 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int lower = csharp2cuda_f64_to_i32(floorf(position));
#line 141 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
#line 142 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float weight = __fsub_rn(position, ((float)(lower)));
#line 143 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float lowerValue = (sorted)[rank];
#line 144 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((width) == (1)))
    {
#line 145 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        return lowerValue;
    }
#line 146 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float csharp2cuda_temp_0;
#line 146 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((upper) == (lower)))
    {
#line 146 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = lowerValue;
    }
    else
    {
#line 146 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(words, rank);
#line 146 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = (sorted)[csharp2cuda_temp_1];
    }
#line 146 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float upperValue = csharp2cuda_temp_0;
#line 147 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return __fadd_rn(__fmul_rn(lowerValue, __fsub_rn(1.0f, weight)), __fmul_rn(upperValue, weight));
}

#line 55 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ unsigned long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Key_506b6a19d12f414c(float value, int position)
#line 56 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 57 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_0;
#line 57 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((value) == (0.0f)))
    {
#line 57 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = 0;
    }
    else
    {
#line 57 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = __float_as_int(value);
    }
#line 57 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int bits = csharp2cuda_temp_0;
#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    unsigned int csharp2cuda_temp_1;
#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((bits) < (0)))
    {
#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_1 = (~(((unsigned int)(bits))));
    }
    else
    {
#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_1 = ((((unsigned int)(bits))) | (2147483648u));
    }
#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    unsigned int order = csharp2cuda_temp_1;
#line 59 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (isnan(value))
    {
#line 60 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 60 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        unsigned int* csharp2cuda_temp_2 = &(order);
        (*(csharp2cuda_temp_2) = 0u);
    }
#line 61 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return ((csharp2cuda_u64_shl(((unsigned long long)(order)), 32)) | (((unsigned long long)(((unsigned int)(position))))));
}

#line 104 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Place_13b3f5afa0862d1c(int kind, int side, int width, float probability)
#line 105 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 106 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float csharp2cuda_temp_0;
#line 106 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((kind) == (0)))
    {
#line 106 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = probability;
    }
    else
    {
#line 106 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_1;
#line 106 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (((kind) == (1)))
        {
#line 106 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float csharp2cuda_temp_2;
#line 106 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            if (((side) == (0)))
            {
#line 106 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                csharp2cuda_temp_2 = 0.25f;
            }
            else
            {
#line 106 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                csharp2cuda_temp_2 = 0.75f;
            }
#line 106 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_temp_1 = csharp2cuda_temp_2;
        }
        else
        {
#line 106 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_temp_1 = 0.5f;
        }
#line 106 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
    }
#line 106 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float at = csharp2cuda_temp_0;
#line 107 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return csharp2cuda_f64_to_i32(floorf(__fmul_rn(at, ((float)(csharp2cuda_i32_sub(width, 1))))));
}

#line 37 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_PoolBytes_75503171c0bfa4b6(long long rows, long long width, int lanes)
#line 38 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 39 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    long long capacity = csharp2cuda_i64_sub(csharp2cuda_i64_add(cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_GroupRows_046a0de07462e6e1(width, ((long long)(lanes))), width), 1LL);
#line 40 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 40 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    long long* csharp2cuda_temp_0 = &(capacity);
#line 40 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    long long csharp2cuda_temp_1;
#line 40 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((rows) < (capacity)))
    {
#line 40 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_1 = rows;
    }
    else
    {
#line 40 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_1 = capacity;
    }
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
#line 41 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    long long keys = csharp2cuda_i64_mul(16LL, capacity);
#line 42 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    long long sets = csharp2cuda_i64_add(csharp2cuda_i64_mul(8LL, capacity), csharp2cuda_i64_mul(((long long)(lanes)), cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_SetBytes_e58becfa0b562696(capacity)));
#line 43 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 43 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    long long csharp2cuda_temp_2;
#line 43 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((sets) > (keys)))
    {
#line 43 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_2 = sets;
    }
    else
    {
#line 43 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_2 = keys;
    }
    return csharp2cuda_temp_2;
}

#line 47 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_ScratchValues_c0017f4fb8193d2b(long long rows, long long width, int lanes)
#line 48 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 49 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    long long values = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_PoolBytes_75503171c0bfa4b6(rows, width, lanes), csharp2cuda_i64_mul(4LL, ((long long)(lanes)))), 1LL), csharp2cuda_i64_mul(4LL, ((long long)(lanes))));
#line 50 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 50 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    long long csharp2cuda_temp_0 = csharp2cuda_i64_div(csharp2cuda_i64_add(values, 1LL), 2LL);
    return csharp2cuda_i64_mul(csharp2cuda_temp_0, 2LL);
}

#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Seek_5788d924d55d3ff1(unsigned long long* words, int* cursor, int side, int place, int width)
#line 112 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 113 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int rank = (cursor)[side];
#line 114 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int below = (cursor)[csharp2cuda_i32_add(2, side)];
#line 115 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 115 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    unsigned long long csharp2cuda_temp_0 = (words)[csharp2cuda_i32_shr(rank, 6)];
    if (((((csharp2cuda_temp_0) & (csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(rank, 63))))) == (0ull)))
#line 116 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 117 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (((below) < (width)))
#line 118 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_1 = &(rank);
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int csharp2cuda_temp_2 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(words, rank);
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
        }
        else
#line 122 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 123 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 123 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_3 = &(rank);
#line 123 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Previous_f3ff78cc329d3528(words, rank);
            (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_5 = &(below);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
        }
    }
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
        while (true)
        {
            if (!(((below) < (place))))
                break;
#line 128 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 128 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_7 = &(rank);
#line 128 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int csharp2cuda_temp_8 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(words, rank);
            (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_6 = &(below);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
        while (true)
        {
            if (!(((below) > (place))))
                break;
#line 130 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 130 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_10 = &(rank);
#line 130 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int csharp2cuda_temp_11 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Previous_f3ff78cc329d3528(words, rank);
            (*(csharp2cuda_temp_10) = csharp2cuda_temp_11);
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_9 = &(below);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_9));
        }
    }
#line 131 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 131 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int* csharp2cuda_temp_12 = &((cursor)[side]);
    (*(csharp2cuda_temp_12) = rank);
#line 132 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 132 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int* csharp2cuda_temp_13 = &((cursor)[csharp2cuda_i32_add(2, side)]);
    (*(csharp2cuda_temp_13) = below);
#line 133 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return rank;
}

#line 28 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_SetBytes_e58becfa0b562696(long long capacity)
#line 29 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 30 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    long long words = csharp2cuda_i64_div(csharp2cuda_i64_add(capacity, 63LL), 64LL);
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    long long csharp2cuda_temp_0 = csharp2cuda_i64_div(csharp2cuda_i64_add(capacity, 16383LL), 16384LL);
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    long long csharp2cuda_temp_1 = csharp2cuda_i64_div(csharp2cuda_i64_add(capacity, 511LL), 512LL);
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    long long counts = csharp2cuda_i64_add(csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 32 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 32 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    long long csharp2cuda_temp_2 = csharp2cuda_i64_div(csharp2cuda_i64_add(csharp2cuda_i64_add(csharp2cuda_i64_mul(8LL, words), csharp2cuda_i64_mul(4LL, csharp2cuda_i64_add(counts, ((long long)(4))))), 7LL), 8LL);
    return csharp2cuda_i64_mul(csharp2cuda_temp_2, 8LL);
}

#line 86 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Start_ae1c7f13b7c0c47f(int kind, unsigned long long* words, int* counts, int capacity, int width, float probability, int* cursor)
#line 87 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int side = 0;
        while (true)
        {
            if (!(((side) < (2))))
                break;
#line 89 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            {
#line 90 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int place = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Place_13b3f5afa0862d1c(kind, side, width, probability);
#line 91 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 91 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_1 = &((cursor)[side]);
#line 91 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int csharp2cuda_temp_2 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, place);
                (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 92 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 92 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_3 = &((cursor)[csharp2cuda_i32_add(2, side)]);
                (*(csharp2cuda_temp_3) = place);
            }
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_0 = &(side);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 96 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Track_9e85800d3700e31c(int* cursor, int changed, int change)
#line 97 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 98 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 98 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_0 = (cursor)[0];
    if (((changed) < (csharp2cuda_temp_0)))
    {
#line 99 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 99 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int* csharp2cuda_temp_1 = &((cursor)[2]);
#line 99 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
        (*(csharp2cuda_temp_1) = csharp2cuda_i32_add(csharp2cuda_temp_2, change));
    }
#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_3 = (cursor)[1];
    if (((changed) < (csharp2cuda_temp_3)))
    {
#line 101 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 101 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int* csharp2cuda_temp_4 = &((cursor)[3]);
#line 101 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
        (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(csharp2cuda_temp_5, change));
    }
}

#line 64 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Value_41f7dca46d3f1b4a(
    int kind,
    unsigned long long* words,
    int* counts,
    int capacity,
    float* sorted,
    int width,
    float probability,
    int* cursor)
#line 66 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 67 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float csharp2cuda_temp_0;
#line 67 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((kind) == (0)))
    {
#line 67 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = probability;
    }
    else
    {
#line 67 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_1;
#line 67 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (((kind) == (1)))
        {
#line 67 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_temp_1 = 0.25f;
        }
        else
        {
#line 67 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_temp_1 = 0.5f;
        }
#line 67 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
    }
#line 67 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float at = csharp2cuda_temp_0;
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int rank = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Seek_5788d924d55d3ff1(words, cursor, 0, cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Place_13b3f5afa0862d1c(kind, 0, width, probability), width);
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float first = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Interpolate_988dee368cd25490(words, sorted, rank, width, at);
#line 70 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((kind) == (0)))
    {
#line 71 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        return first;
    }
#line 72 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((kind) == (1)))
#line 73 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 74 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 74 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int* csharp2cuda_temp_2 = &(rank);
#line 74 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Seek_5788d924d55d3ff1(words, cursor, 1, cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Place_13b3f5afa0862d1c(kind, 1, width, probability), width);
        (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 75 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 75 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Interpolate_988dee368cd25490(words, sorted, rank, width, 0.75f);
        return __fsub_rn(csharp2cuda_temp_4, first);
    }
#line 77 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Deviation_44f02818f1246434(words, counts, capacity, sorted, width, first);
}

#line 144 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Average_467b030b9a34b3c8(float left, float right)
#line 144 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
{
#line 144 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    return __fdiv_rn(__fadd_rn(left, right), 2.0f);
}

#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Insert_5ada999b33ccc808(float* sorted, int size, float value)
#line 20 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
{
#line 21 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float entering = __fadd_rn(value, 0.0f);
#line 22 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int position = size;
#line 23 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    while (true)
    {
#line 23 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        bool csharp2cuda_temp_0;
#line 23 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        if (((position) > (0)))
        {
#line 23 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            float csharp2cuda_temp_1 = (sorted)[csharp2cuda_i32_sub(position, 1)];
#line 23 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            csharp2cuda_temp_0 = ((csharp2cuda_temp_1) > (entering));
        }
        else
        {
#line 23 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            csharp2cuda_temp_0 = false;
        }
        if (!(csharp2cuda_temp_0))
            break;
#line 24 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        {
#line 25 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 25 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            float* csharp2cuda_temp_2 = &((sorted)[position]);
#line 25 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            float csharp2cuda_temp_3 = (sorted)[csharp2cuda_i32_sub(position, 1)];
            (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            int* csharp2cuda_temp_4 = &(position);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_4));
        }
    }
#line 28 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 28 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float* csharp2cuda_temp_5 = &((sorted)[position]);
    (*(csharp2cuda_temp_5) = entering);
}

#line 130 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Middle_4101ada154a1b958(float lower, float upper)
#line 131 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
{
#line 132 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float sum = __fadd_rn(lower, upper);
#line 133 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 133 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_0;
#line 133 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (isfinite(sum))
    {
#line 133 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_0 = __fmul_rn(sum, 0.5f);
    }
    else
    {
#line 133 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_0 = __fadd_rn(__fmul_rn(lower, 0.5f), __fmul_rn(upper, 0.5f));
    }
    return csharp2cuda_temp_0;
}

#line 146 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Quantile_0d7747b195b8e3e4(float* sorted, int width, float probability)
#line 147 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
{
#line 148 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(width, 1))));
#line 149 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int lower = csharp2cuda_f64_to_i32(position);
#line 150 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int csharp2cuda_temp_0;
#line 150 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (((csharp2cuda_i32_add(lower, 1)) < (width)))
    {
#line 150 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_add(lower, 1);
    }
    else
    {
#line 150 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_sub(width, 1);
    }
#line 150 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int upper = csharp2cuda_temp_0;
#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_1 = (sorted)[lower];
#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_2 = (sorted)[upper];
#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_3 = (sorted)[lower];
    return __fadd_rn(csharp2cuda_temp_1, __fmul_rn(__fsub_rn(position, ((float)(lower))), __fsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3)));
}

#line 32 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Slide_eaf5b9cd31c0b966(float* sorted, int width, float leaving, float entering)
#line 33 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
{
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int low = 0;
#line 35 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int high = csharp2cuda_i32_sub(width, 1);
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    while (true)
    {
        if (!(((low) < (high))))
            break;
#line 37 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        {
#line 38 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            int middle = csharp2cuda_i32_add(low, csharp2cuda_i32_shr(csharp2cuda_i32_sub(high, low), 1));
#line 39 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 39 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            float csharp2cuda_temp_0 = (sorted)[middle];
            if (((csharp2cuda_temp_0) < (leaving)))
            {
#line 40 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 40 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                int* csharp2cuda_temp_1 = &(low);
                (*(csharp2cuda_temp_1) = csharp2cuda_i32_add(middle, 1));
            }
            else
            {
#line 42 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 42 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                int* csharp2cuda_temp_2 = &(high);
                (*(csharp2cuda_temp_2) = middle);
            }
        }
    }
#line 44 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 44 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        int index = low;
        while (true)
        {
            if (!(((index) < (csharp2cuda_i32_sub(width, 1)))))
                break;
#line 45 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 45 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            float* csharp2cuda_temp_4 = &((sorted)[index]);
#line 45 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            float csharp2cuda_temp_5 = (sorted)[csharp2cuda_i32_add(index, 1)];
            (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 44 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            int* csharp2cuda_temp_3 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
        }
    }
#line 46 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Insert_5ada999b33ccc808(sorted, csharp2cuda_i32_sub(width, 1), entering);
}

#line 136 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Under_697400b541fbc3cd(float value)
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
{
#line 138 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (((value) == (0.0f)))
    {
#line 139 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        return (-(1E-45f));
    }
#line 140 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int bits = __float_as_int(value);
#line 141 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 141 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int csharp2cuda_temp_0;
#line 141 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (((value) > (0.0f)))
    {
#line 141 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_sub(bits, 1);
    }
    else
    {
#line 141 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_add(bits, 1);
    }
    return __int_as_float(csharp2cuda_temp_0);
}

#line 50 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Value_41f7dca46d3f1b4a(float* sorted, int width)
#line 51 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
{
#line 52 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    long long total = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(width)), ((long long)(csharp2cuda_i32_add(width, 1)))), ((long long)(2)));
#line 53 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    long long lower = csharp2cuda_i64_div(csharp2cuda_i64_sub(total, ((long long)(1))), ((long long)(2)));
#line 54 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    long long upper = csharp2cuda_i64_div(total, ((long long)(2)));
#line 56 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_0 = (sorted)[0];
#line 56 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_1 = (sorted)[0];
#line 56 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float below = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Average_467b030b9a34b3c8(csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 57 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_2 = (sorted)[csharp2cuda_i32_sub(width, 1)];
#line 57 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_3 = (sorted)[csharp2cuda_i32_sub(width, 1)];
#line 57 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float above = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Average_467b030b9a34b3c8(csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float median = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Quantile_0d7747b195b8e3e4(sorted, width, 0.5f);
#line 59 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float first = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Quantile_0d7747b195b8e3e4(sorted, width, 0.25f);
#line 60 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float third = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Quantile_0d7747b195b8e3e4(sorted, width, 0.75f);
#line 61 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_4 = __fdiv_rn(median, 3.0f);
#line 61 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_5 = __fdiv_rn(first, 3.0f);
#line 61 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_6 = __fdiv_rn(third, 3.0f);
#line 61 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float trial = __fadd_rn(__fadd_rn(csharp2cuda_temp_4, csharp2cuda_temp_5), csharp2cuda_temp_6);
#line 62 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float density = __fdiv_rn(__fmul_rn(0.75f, ((float)(total))), __fsub_rn(third, first));
#line 63 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float target = __fadd_rn(__fmul_rn(0.5f, ((float)(csharp2cuda_i64_add(lower, upper)))), 0.5f);
#line 64 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float previous = 0.0f;
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    long long previousCount = 0LL;
#line 66 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    long long walks = csharp2cuda_i64_div(((long long)(12288)), csharp2cuda_i64_mul(((long long)(width)), ((long long)(width))));
#line 67 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (((walks) < (((long long)(3)))))
    {
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        long long* csharp2cuda_temp_7 = &(walks);
        (*(csharp2cuda_temp_7) = ((long long)(3)));
    }
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    {
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        long long walk = 0LL;
        while (true)
        {
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            bool csharp2cuda_temp_9;
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            if (((walk) < (walks)))
            {
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                csharp2cuda_temp_9 = ((below) != (above));
            }
            else
            {
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                csharp2cuda_temp_9 = false;
            }
            if (!(csharp2cuda_temp_9))
                break;
#line 70 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            {
#line 71 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                long long count = 0LL;
#line 72 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                float largest = __int_as_float(csharp2cuda_i32_from_bits(0xff800000u));
#line 73 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                float smallest = __int_as_float(csharp2cuda_i32_from_bits(0x7f800000u));
#line 74 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                int last = csharp2cuda_i32_sub(width, 1);
#line 75 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                {
#line 75 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    int index = 0;
                    while (true)
                    {
                        if (!(((index) < (width))))
                            break;
#line 76 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        {
#line 77 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            float value = (sorted)[index];
#line 78 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            while (true)
                            {
#line 78 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                bool csharp2cuda_temp_11;
#line 78 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                if (((last) >= (index)))
                                {
#line 78 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                    float csharp2cuda_temp_12 = (sorted)[last];
#line 78 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                    float csharp2cuda_temp_13 = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Average_467b030b9a34b3c8(value, csharp2cuda_temp_12);
#line 78 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                    csharp2cuda_temp_11 = ((csharp2cuda_temp_13) > (trial));
                                }
                                else
                                {
#line 78 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                    csharp2cuda_temp_11 = false;
                                }
                                if (!(csharp2cuda_temp_11))
                                    break;
#line 79 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 79 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                int* csharp2cuda_temp_14 = &(last);
                                csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_14));
                            }
#line 80 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            if (((last) >= (index)))
#line 81 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            {
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                long long* csharp2cuda_temp_15 = &(count);
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                long long csharp2cuda_temp_16 = *(csharp2cuda_temp_15);
                                (*(csharp2cuda_temp_15) = csharp2cuda_i64_add(csharp2cuda_temp_16, ((long long)(csharp2cuda_i32_add(csharp2cuda_i32_sub(last, index), 1)))));
#line 83 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                float csharp2cuda_temp_17 = (sorted)[last];
#line 83 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                float pair = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Average_467b030b9a34b3c8(value, csharp2cuda_temp_17);
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                if (((pair) > (largest)))
                                {
#line 85 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 85 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                    float* csharp2cuda_temp_18 = &(largest);
                                    (*(csharp2cuda_temp_18) = pair);
                                }
                            }
#line 87 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            int csharp2cuda_temp_19;
#line 87 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            if (((csharp2cuda_i32_add(last, 1)) > (index)))
                            {
#line 87 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                csharp2cuda_temp_19 = csharp2cuda_i32_add(last, 1);
                            }
                            else
                            {
#line 87 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                csharp2cuda_temp_19 = index;
                            }
#line 87 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            int next = csharp2cuda_temp_19;
#line 88 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            if (((next) < (width)))
#line 89 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                            {
#line 90 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                float csharp2cuda_temp_20 = (sorted)[next];
#line 90 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                float pair = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Average_467b030b9a34b3c8(value, csharp2cuda_temp_20);
#line 91 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                if (((pair) < (smallest)))
                                {
#line 92 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 92 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                                    float* csharp2cuda_temp_21 = &(smallest);
                                    (*(csharp2cuda_temp_21) = pair);
                                }
                            }
                        }
#line 75 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        int* csharp2cuda_temp_10 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_10));
                    }
                }
#line 96 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                if (((csharp2cuda_i64_and(total, 1LL)) != (0LL)))
#line 97 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                {
#line 98 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    if (((csharp2cuda_i64_sub(count, ((long long)(1)))) == (lower)))
                    {
#line 99 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        return largest;
                    }
#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    if (((count) == (lower)))
                    {
#line 101 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        return smallest;
                    }
                }
                else
                {
#line 103 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    if (((count) == (upper)))
#line 104 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    {
#line 105 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        return cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Middle_4101ada154a1b958(largest, smallest);
                    }
                }
#line 107 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                if (((count) <= (lower)))
                {
#line 108 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 108 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    float* csharp2cuda_temp_22 = &(below);
                    (*(csharp2cuda_temp_22) = smallest);
                }
                else
                {
#line 110 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 110 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    float* csharp2cuda_temp_23 = &(above);
                    (*(csharp2cuda_temp_23) = largest);
                }
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                float missing = __fsub_rn(target, ((float)(count)));
#line 112 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                float csharp2cuda_temp_24;
#line 112 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                if (((walk) == (((long long)(0)))))
                {
#line 112 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    float csharp2cuda_temp_25 = __fdiv_rn(missing, density);
#line 112 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    csharp2cuda_temp_24 = __fadd_rn(trial, csharp2cuda_temp_25);
                }
                else
                {
#line 112 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    float csharp2cuda_temp_26 = __fdiv_rn(__fmul_rn(missing, __fsub_rn(trial, previous)), ((float)(csharp2cuda_i64_sub(count, previousCount))));
#line 112 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    csharp2cuda_temp_24 = __fadd_rn(trial, csharp2cuda_temp_26);
                }
#line 112 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                float step = csharp2cuda_temp_24;
#line 113 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 113 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                float* csharp2cuda_temp_27 = &(previous);
                (*(csharp2cuda_temp_27) = trial);
#line 114 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 114 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                long long* csharp2cuda_temp_28 = &(previousCount);
                (*(csharp2cuda_temp_28) = count);
#line 115 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 115 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                bool csharp2cuda_temp_29;
#line 115 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                if (((step) >= (below)))
                {
#line 115 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    csharp2cuda_temp_29 = ((step) <= (above));
                }
                else
                {
#line 115 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    csharp2cuda_temp_29 = false;
                }
                if ((!(csharp2cuda_temp_29)))
                {
#line 116 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 116 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    float* csharp2cuda_temp_30 = &(step);
#line 116 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    float csharp2cuda_temp_31 = __fdiv_rn(missing, density);
                    (*(csharp2cuda_temp_30) = __fadd_rn(trial, csharp2cuda_temp_31));
                }
#line 117 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 117 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                float* csharp2cuda_temp_32 = &(step);
#line 117 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                float csharp2cuda_temp_33;
#line 117 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                if (((step) < (below)))
                {
#line 117 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    csharp2cuda_temp_33 = below;
                }
                else
                {
#line 117 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    float csharp2cuda_temp_34;
#line 117 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    if (((step) > (above)))
                    {
#line 117 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        csharp2cuda_temp_34 = above;
                    }
                    else
                    {
#line 117 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                        csharp2cuda_temp_34 = step;
                    }
#line 117 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    csharp2cuda_temp_33 = csharp2cuda_temp_34;
                }
                (*(csharp2cuda_temp_32) = csharp2cuda_temp_33);
#line 118 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 118 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                float* csharp2cuda_temp_35 = &(trial);
#line 118 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                float csharp2cuda_temp_36;
#line 118 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                if (isfinite(step))
                {
#line 118 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    csharp2cuda_temp_36 = step;
                }
                else
                {
#line 118 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    csharp2cuda_temp_36 = __fadd_rn(__fmul_rn(below, 0.5f), __fmul_rn(above, 0.5f));
                }
                (*(csharp2cuda_temp_35) = csharp2cuda_temp_36);
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                bool csharp2cuda_temp_37;
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                if (((trial) >= (above)))
                {
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    csharp2cuda_temp_37 = ((above) > (below));
                }
                else
                {
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    csharp2cuda_temp_37 = false;
                }
                if (csharp2cuda_temp_37)
                {
#line 121 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 121 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
                    float* csharp2cuda_temp_38 = &(trial);
                    (*(csharp2cuda_temp_38) = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Under_697400b541fbc3cd(above));
                }
            }
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            long long* csharp2cuda_temp_8 = &(walk);
            csharp2cuda_i64_post_increment(*(csharp2cuda_temp_8));
        }
    }
#line 123 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (((below) == (above)))
    {
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        return below;
    }
#line 125 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 125 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_39;
#line 125 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (((trial) < (below)))
    {
#line 125 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_39 = below;
    }
    else
    {
#line 125 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        float csharp2cuda_temp_40;
#line 125 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        if (((trial) > (above)))
        {
#line 125 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            csharp2cuda_temp_40 = above;
        }
        else
        {
#line 125 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
            csharp2cuda_temp_40 = trial;
        }
#line 125 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_39 = csharp2cuda_temp_40;
    }
    return csharp2cuda_temp_39;
}

#line 29 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Add_f9aee319a006c9b4(unsigned long long* words, int* counts, int capacity, int rank)
#line 30 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long* csharp2cuda_temp_0 = &((words)[csharp2cuda_i32_shr(rank, 6)]);
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
    (*(csharp2cuda_temp_0) = ((csharp2cuda_temp_1) | (csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(rank, 63)))));
#line 32 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 32 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int* csharp2cuda_temp_2 = &((counts)[csharp2cuda_i32_shr(rank, 14)]);
    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 33 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 33 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CoarseLength_57503cc394678e48(capacity);
#line 33 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int* csharp2cuda_temp_4 = &((counts)[csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_shr(rank, 9))]);
    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
}

#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Clear_b4f1dffbb6be6302(unsigned long long* words, int* counts, int capacity)
#line 20 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 21 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int wordCount = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_WordCount_a65a66bb09eb825c(capacity);
#line 22 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
#line 22 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (wordCount))))
                break;
#line 23 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 23 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            unsigned long long* csharp2cuda_temp_1 = &((words)[index]);
            (*(csharp2cuda_temp_1) = 0ull);
#line 22 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 24 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int countLength = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountLength_5aa741d781c2c2d8(capacity);
#line 25 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
#line 25 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (countLength))))
                break;
#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_3 = &((counts)[index]);
            (*(csharp2cuda_temp_3) = 0);
#line 25 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_2 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
}

#line 15 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CoarseLength_57503cc394678e48(int capacity)
#line 15 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 15 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return csharp2cuda_i32_shr(csharp2cuda_i32_add(capacity, 16383), 14);
}

#line 123 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountBelow_6925fd6819eed9a1(unsigned long long* words, int* counts, int capacity, int rank)
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 125 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int total = 0;
#line 126 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int coarse = csharp2cuda_i32_shr(rank, 14);
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (coarse))))
                break;
#line 128 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 128 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_1 = &(total);
#line 128 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 128 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_3 = (counts)[index];
            (*(csharp2cuda_temp_1) = csharp2cuda_i32_add(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CoarseLength_57503cc394678e48(capacity);
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int* blocks = csharp2cuda_pointer_add(counts, csharp2cuda_temp_4);
#line 130 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int block = csharp2cuda_i32_shr(rank, 9);
#line 131 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
#line 131 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int index = csharp2cuda_i32_shl(coarse, 5);
        while (true)
        {
            if (!(((index) < (block))))
                break;
#line 132 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 132 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_6 = &(total);
#line 132 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 132 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_8 = (blocks)[index];
            (*(csharp2cuda_temp_6) = csharp2cuda_i32_add(csharp2cuda_temp_7, csharp2cuda_temp_8));
#line 131 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_5 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
        }
    }
#line 133 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int word = csharp2cuda_i32_shr(rank, 6);
#line 134 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
#line 134 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int index = csharp2cuda_i32_shl(block, 3);
        while (true)
        {
            if (!(((index) < (word))))
                break;
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_10 = &(total);
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            unsigned long long csharp2cuda_temp_12 = (words)[index];
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_13 = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(csharp2cuda_temp_12);
            (*(csharp2cuda_temp_10) = csharp2cuda_i32_add(csharp2cuda_temp_11, csharp2cuda_temp_13));
#line 134 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_9 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
        }
    }
#line 136 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    if (((csharp2cuda_i32_and(rank, 63)) != (0)))
    {
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int* csharp2cuda_temp_14 = &(total);
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        unsigned long long csharp2cuda_temp_16 = (words)[word];
#line 137 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int csharp2cuda_temp_17 = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(((csharp2cuda_temp_16) & (((csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(rank, 63))) - (1ull)))));
        (*(csharp2cuda_temp_14) = csharp2cuda_i32_add(csharp2cuda_temp_15, csharp2cuda_temp_17));
    }
#line 138 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return total;
}

#line 17 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountLength_5aa741d781c2c2d8(int capacity)
#line 17 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 17 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 17 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CoarseLength_57503cc394678e48(capacity);
    return csharp2cuda_i32_add(csharp2cuda_temp_0, csharp2cuda_i32_shr(csharp2cuda_i32_add(capacity, 511), 9));
}

#line 44 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(unsigned long long* words, int* counts, int capacity, int k)
#line 45 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 46 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int coarse = 0;
#line 47 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    while (true)
    {
#line 47 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int csharp2cuda_temp_0 = (counts)[coarse];
        if (!(((k) >= (csharp2cuda_temp_0))))
            break;
#line 48 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        {
#line 49 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 49 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_1 = &(k);
#line 49 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 49 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_3 = (counts)[coarse];
            (*(csharp2cuda_temp_1) = csharp2cuda_i32_sub(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 50 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 50 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_4 = &(coarse);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
        }
    }
#line 52 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int csharp2cuda_temp_5 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CoarseLength_57503cc394678e48(capacity);
#line 52 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int* blocks = csharp2cuda_pointer_add(counts, csharp2cuda_temp_5);
#line 53 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int block = csharp2cuda_i32_shl(coarse, 5);
#line 54 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    while (true)
    {
#line 54 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int csharp2cuda_temp_6 = (blocks)[block];
        if (!(((k) >= (csharp2cuda_temp_6))))
            break;
#line 55 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        {
#line 56 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 56 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_7 = &(k);
#line 56 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
#line 56 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_9 = (blocks)[block];
            (*(csharp2cuda_temp_7) = csharp2cuda_i32_sub(csharp2cuda_temp_8, csharp2cuda_temp_9));
#line 57 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 57 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_10 = &(block);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_10));
        }
    }
#line 59 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int word = csharp2cuda_i32_shl(block, 3);
#line 60 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_11 = (words)[word];
#line 60 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int members = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(csharp2cuda_temp_11);
#line 61 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    while (true)
    {
        if (!(((k) >= (members))))
            break;
#line 62 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        {
#line 63 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 63 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_12 = &(k);
#line 63 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
            (*(csharp2cuda_temp_12) = csharp2cuda_i32_sub(csharp2cuda_temp_13, members));
#line 64 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 64 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_14 = &(word);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_15 = &(members);
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            unsigned long long csharp2cuda_temp_16 = (words)[word];
#line 65 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_17 = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(csharp2cuda_temp_16);
            (*(csharp2cuda_temp_15) = csharp2cuda_temp_17);
        }
    }
#line 67 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long bits = (words)[word];
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int position = 0;
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned int part = ((unsigned int)(bits));
#line 70 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int below = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(part);
#line 71 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    if (((k) >= (below)))
#line 72 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
#line 73 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 73 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int* csharp2cuda_temp_18 = &(k);
#line 73 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int csharp2cuda_temp_19 = *(csharp2cuda_temp_18);
        (*(csharp2cuda_temp_18) = csharp2cuda_i32_sub(csharp2cuda_temp_19, below));
#line 74 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 74 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int* csharp2cuda_temp_20 = &(position);
        (*(csharp2cuda_temp_20) = 32);
#line 75 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 75 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        unsigned int* csharp2cuda_temp_21 = &(part);
        (*(csharp2cuda_temp_21) = ((unsigned int)(csharp2cuda_u64_shr(bits, 32))));
    }
#line 77 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    {
#line 77 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        int size = 16;
        while (true)
        {
            if (!(((size) > (0))))
                break;
#line 78 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            {
#line 79 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 79 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                int* csharp2cuda_temp_24 = &(below);
#line 79 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                int csharp2cuda_temp_25 = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(((part) & (((csharp2cuda_u32_shl(1u, size)) - (1u)))));
                (*(csharp2cuda_temp_24) = csharp2cuda_temp_25);
#line 80 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                if (((k) >= (below)))
#line 81 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                {
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                    int* csharp2cuda_temp_26 = &(k);
#line 82 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                    int csharp2cuda_temp_27 = *(csharp2cuda_temp_26);
                    (*(csharp2cuda_temp_26) = csharp2cuda_i32_sub(csharp2cuda_temp_27, below));
#line 83 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 83 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                    int* csharp2cuda_temp_28 = &(position);
#line 83 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                    int csharp2cuda_temp_29 = *(csharp2cuda_temp_28);
                    (*(csharp2cuda_temp_28) = csharp2cuda_i32_add(csharp2cuda_temp_29, size));
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                    unsigned int* csharp2cuda_temp_30 = &(part);
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
                    unsigned int csharp2cuda_temp_31 = *(csharp2cuda_temp_30);
                    (*(csharp2cuda_temp_30) = csharp2cuda_u32_shr(csharp2cuda_temp_31, size));
                }
            }
#line 77 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_22 = &(size);
#line 77 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int csharp2cuda_temp_23 = *(csharp2cuda_temp_22);
            (*(csharp2cuda_temp_22) = csharp2cuda_i32_shr(csharp2cuda_temp_23, 1));
        }
    }
#line 87 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return csharp2cuda_i32_add(csharp2cuda_i32_shl(word, 6), position);
}

#line 91 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(unsigned long long* words, int rank)
#line 92 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 93 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int word = csharp2cuda_i32_shr(rank, 6);
#line 94 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_0 = (words)[word];
#line 94 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long bits = ((csharp2cuda_temp_0) & (csharp2cuda_u64_shl((~(1ull)), csharp2cuda_i32_and(rank, 63))));
#line 95 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    while (true)
    {
        if (!(((bits) == (0ull))))
            break;
#line 96 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        {
#line 97 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 97 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_1 = &(word);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 98 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 98 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            unsigned long long* csharp2cuda_temp_2 = &(bits);
#line 98 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            unsigned long long csharp2cuda_temp_3 = (words)[word];
            (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
        }
    }
#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8((((~(bits))) & (((bits) - (1ull)))));
    return csharp2cuda_i32_add(csharp2cuda_i32_shl(word, 6), csharp2cuda_temp_4);
}

#line 104 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Previous_f3ff78cc329d3528(unsigned long long* words, int rank)
#line 105 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 106 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int word = csharp2cuda_i32_shr(rank, 6);
#line 107 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_0 = (words)[word];
#line 107 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long bits = ((csharp2cuda_temp_0) & (((csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(rank, 63))) - (1ull))));
#line 108 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    while (true)
    {
        if (!(((bits) == (0ull))))
            break;
#line 109 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
        {
#line 110 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 110 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            int* csharp2cuda_temp_1 = &(word);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_1));
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            unsigned long long* csharp2cuda_temp_2 = &(bits);
#line 111 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
            unsigned long long csharp2cuda_temp_3 = (words)[word];
            (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
        }
    }
#line 113 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 113 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long* csharp2cuda_temp_4 = &(bits);
#line 113 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
    (*(csharp2cuda_temp_4) = ((csharp2cuda_temp_5) | (csharp2cuda_u64_shr(bits, 1))));
#line 114 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 114 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long* csharp2cuda_temp_6 = &(bits);
#line 114 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
    (*(csharp2cuda_temp_6) = ((csharp2cuda_temp_7) | (csharp2cuda_u64_shr(bits, 2))));
#line 115 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 115 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long* csharp2cuda_temp_8 = &(bits);
#line 115 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
    (*(csharp2cuda_temp_8) = ((csharp2cuda_temp_9) | (csharp2cuda_u64_shr(bits, 4))));
#line 116 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 116 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long* csharp2cuda_temp_10 = &(bits);
#line 116 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
    (*(csharp2cuda_temp_10) = ((csharp2cuda_temp_11) | (csharp2cuda_u64_shr(bits, 8))));
#line 117 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 117 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long* csharp2cuda_temp_12 = &(bits);
#line 117 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
    (*(csharp2cuda_temp_12) = ((csharp2cuda_temp_13) | (csharp2cuda_u64_shr(bits, 16))));
#line 118 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 118 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long* csharp2cuda_temp_14 = &(bits);
#line 118 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
    (*(csharp2cuda_temp_14) = ((csharp2cuda_temp_15) | (csharp2cuda_u64_shr(bits, 32))));
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int csharp2cuda_temp_16 = cs2cuda_Supprocom_MathBlocks_MathBlockBitCount_Of_091d6007b5b342e8(bits);
    return csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_shl(word, 6), csharp2cuda_temp_16), 1);
}

#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Remove_ea4f08110bb8f15d(unsigned long long* words, int* counts, int capacity, int rank)
#line 37 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 38 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 38 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long* csharp2cuda_temp_0 = &((words)[csharp2cuda_i32_shr(rank, 6)]);
#line 38 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    unsigned long long csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
    (*(csharp2cuda_temp_0) = ((csharp2cuda_temp_1) & ((~(csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(rank, 63)))))));
#line 39 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 39 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int* csharp2cuda_temp_2 = &((counts)[csharp2cuda_i32_shr(rank, 14)]);
    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_2));
#line 40 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
#line 40 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CoarseLength_57503cc394678e48(capacity);
#line 40 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    int* csharp2cuda_temp_4 = &((counts)[csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_shr(rank, 9))]);
    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_4));
}

#line 13 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_WordCount_a65a66bb09eb825c(int capacity)
#line 13 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
{
#line 13 "../../Supprocom.MathBlocks/Core/Order/MathBlockRankSet.cs"
    return csharp2cuda_i32_shr(csharp2cuda_i32_add(capacity, 63), 6);
}

#line 339 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_Add_f9aee319a006c9b4(unsigned long long a, unsigned long long b)
#line 340 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
#line 341 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long sa = ((a) & (9223372036854775808ull));
#line 341 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long sb = ((b) & (9223372036854775808ull));
#line 342 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    int ea = csharp2cuda_i32_from_bits(((csharp2cuda_u64_shr(a, 52)) & (((unsigned long long)(2047)))));
#line 342 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    int eb = csharp2cuda_i32_from_bits(((csharp2cuda_u64_shr(b, 52)) & (((unsigned long long)(2047)))));
#line 343 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long fa = ((a) & (4503599627370495ull));
#line 343 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long fb = ((b) & (4503599627370495ull));
#line 344 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 344 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_0;
#line 344 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (!(((ea) == (2047))))
    {
#line 344 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_0 = ((eb) == (2047));
    }
    else
    {
#line 344 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
#line 345 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 346 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 346 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool csharp2cuda_temp_1 = cs2cuda_global_namespace_MathBlockSoftDouble_IsNaN_a6736261f8d8936a(a);
#line 346 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool csharp2cuda_temp_2;
#line 346 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (!(csharp2cuda_temp_1))
        {
#line 346 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_2 = cs2cuda_global_namespace_MathBlockSoftDouble_IsNaN_a6736261f8d8936a(b);
        }
        else
        {
#line 346 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_2 = true;
        }
        if (csharp2cuda_temp_2)
        {
#line 346 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            return 9221120237041090560ull;
        }
#line 347 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 347 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool csharp2cuda_temp_3;
#line 347 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((ea) == (2047)))
        {
#line 347 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_3 = ((eb) == (2047));
        }
        else
        {
#line 347 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_3 = false;
        }
        if (csharp2cuda_temp_3)
        {
#line 347 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 347 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            unsigned long long csharp2cuda_temp_4;
#line 347 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            if (((sa) == (sb)))
            {
#line 347 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                csharp2cuda_temp_4 = a;
            }
            else
            {
#line 347 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                csharp2cuda_temp_4 = 9221120237041090560ull;
            }
            return csharp2cuda_temp_4;
        }
#line 348 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 348 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_5;
#line 348 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((ea) == (2047)))
        {
#line 348 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_5 = a;
        }
        else
        {
#line 348 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_5 = b;
        }
        return csharp2cuda_temp_5;
    }
#line 350 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 350 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_6;
#line 350 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ea) == (0)))
    {
#line 350 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_6 = ((fa) == (0ull));
    }
    else
    {
#line 350 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_6 = false;
    }
#line 350 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_7;
#line 350 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (csharp2cuda_temp_6)
    {
#line 350 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_7 = ((eb) == (0));
    }
    else
    {
#line 350 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_7 = false;
    }
#line 350 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_8;
#line 350 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (csharp2cuda_temp_7)
    {
#line 350 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_8 = ((fb) == (0ull));
    }
    else
    {
#line 350 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_8 = false;
    }
    if (csharp2cuda_temp_8)
    {
#line 350 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 350 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_9;
#line 350 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((sa) == (sb)))
        {
#line 350 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_9 = sa;
        }
        else
        {
#line 350 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_9 = 0ull;
        }
        return csharp2cuda_temp_9;
    }
#line 351 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ea) == (0)))
    {
#line 351 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 351 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_10 = &(ea);
        (*(csharp2cuda_temp_10) = 1);
    }
    else
    {
#line 351 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 351 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_11 = &(fa);
#line 351 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
        (*(csharp2cuda_temp_11) = ((csharp2cuda_temp_12) | (4503599627370496ull)));
    }
#line 352 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((eb) == (0)))
    {
#line 352 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 352 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_13 = &(eb);
        (*(csharp2cuda_temp_13) = 1);
    }
    else
    {
#line 352 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 352 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_14 = &(fb);
#line 352 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
        (*(csharp2cuda_temp_14) = ((csharp2cuda_temp_15) | (4503599627370496ull)));
    }
#line 353 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long ma = csharp2cuda_u64_shl(fa, 10);
#line 353 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long mb = csharp2cuda_u64_shl(fb, 10);
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_16;
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (!(((ea) < (eb))))
    {
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool csharp2cuda_temp_17;
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((ea) == (eb)))
        {
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_17 = ((ma) < (mb));
        }
        else
        {
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_17 = false;
        }
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_16 = csharp2cuda_temp_17;
    }
    else
    {
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_16 = true;
    }
    if (csharp2cuda_temp_16)
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long t = ma;
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_18 = &(ma);
        (*(csharp2cuda_temp_18) = mb);
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_19 = &(mb);
        (*(csharp2cuda_temp_19) = t);
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int te = ea;
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_20 = &(ea);
        (*(csharp2cuda_temp_20) = eb);
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_21 = &(eb);
        (*(csharp2cuda_temp_21) = te);
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long ts = sa;
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_22 = &(sa);
        (*(csharp2cuda_temp_22) = sb);
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 354 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_23 = &(sb);
        (*(csharp2cuda_temp_23) = ts);
    }
#line 355 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 355 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long* csharp2cuda_temp_24 = &(mb);
    (*(csharp2cuda_temp_24) = cs2cuda_global_namespace_MathBlockSoftDouble_ShiftRightJam_89da0b2437ea95e9(mb, csharp2cuda_i32_sub(ea, eb)));
#line 356 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    int xe = ea;
#line 357 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long m;
#line 358 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((sa) == (sb)))
#line 359 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 360 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 360 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_25 = &(m);
        (*(csharp2cuda_temp_25) = ((ma) + (mb)));
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((csharp2cuda_u64_shr(m, 63)) != (0ull)))
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        {
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            unsigned long long* csharp2cuda_temp_26 = &(m);
            (*(csharp2cuda_temp_26) = cs2cuda_global_namespace_MathBlockSoftDouble_ShiftRightJam_89da0b2437ea95e9(m, 1));
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            int* csharp2cuda_temp_27 = &(xe);
#line 361 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            int csharp2cuda_temp_28 = *(csharp2cuda_temp_27);
            (*(csharp2cuda_temp_27) = csharp2cuda_i32_add(csharp2cuda_temp_28, 1));
        }
    }
    else
#line 364 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 365 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 365 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_29 = &(m);
        (*(csharp2cuda_temp_29) = ((ma) - (mb)));
#line 366 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((m) == (0ull)))
        {
#line 366 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            return 0ull;
        }
    }
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((m) < (4611686018427387904ull)))
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int lz = csharp2cuda_i32_sub(cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(m), 1);
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_30 = &(m);
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_31 = *(csharp2cuda_temp_30);
        (*(csharp2cuda_temp_30) = csharp2cuda_u64_shl(csharp2cuda_temp_31, lz));
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_32 = &(xe);
#line 368 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int csharp2cuda_temp_33 = *(csharp2cuda_temp_32);
        (*(csharp2cuda_temp_32) = csharp2cuda_i32_sub(csharp2cuda_temp_33, lz));
    }
#line 369 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return cs2cuda_global_namespace_MathBlockSoftDouble_RoundPack_3a442927819d4ba6(sa, xe, m);
}

#line 57 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ int cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(unsigned long long x)
#line 58 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
#line 59 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    int n = 0;
#line 60 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((csharp2cuda_u64_shr(x, 32)) == (0ull)))
#line 60 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 60 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 60 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_0 = &(n);
#line 60 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
        (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, 32));
#line 60 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 60 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_2 = &(x);
#line 60 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
        (*(csharp2cuda_temp_2) = csharp2cuda_u64_shl(csharp2cuda_temp_3, 32));
    }
#line 61 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((csharp2cuda_u64_shr(x, 48)) == (0ull)))
#line 61 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 61 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 61 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_4 = &(n);
#line 61 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
        (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(csharp2cuda_temp_5, 16));
#line 61 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 61 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_6 = &(x);
#line 61 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
        (*(csharp2cuda_temp_6) = csharp2cuda_u64_shl(csharp2cuda_temp_7, 16));
    }
#line 62 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((csharp2cuda_u64_shr(x, 56)) == (0ull)))
#line 62 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 62 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 62 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_8 = &(n);
#line 62 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
        (*(csharp2cuda_temp_8) = csharp2cuda_i32_add(csharp2cuda_temp_9, 8));
#line 62 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 62 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_10 = &(x);
#line 62 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
        (*(csharp2cuda_temp_10) = csharp2cuda_u64_shl(csharp2cuda_temp_11, 8));
    }
#line 63 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((csharp2cuda_u64_shr(x, 60)) == (0ull)))
#line 63 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 63 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 63 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_12 = &(n);
#line 63 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
        (*(csharp2cuda_temp_12) = csharp2cuda_i32_add(csharp2cuda_temp_13, 4));
#line 63 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 63 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_14 = &(x);
#line 63 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
        (*(csharp2cuda_temp_14) = csharp2cuda_u64_shl(csharp2cuda_temp_15, 4));
    }
#line 64 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((csharp2cuda_u64_shr(x, 62)) == (0ull)))
#line 64 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 64 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 64 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_16 = &(n);
#line 64 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
        (*(csharp2cuda_temp_16) = csharp2cuda_i32_add(csharp2cuda_temp_17, 2));
#line 64 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 64 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_18 = &(x);
#line 64 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_19 = *(csharp2cuda_temp_18);
        (*(csharp2cuda_temp_18) = csharp2cuda_u64_shl(csharp2cuda_temp_19, 2));
    }
#line 65 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((csharp2cuda_u64_shr(x, 63)) == (0ull)))
#line 65 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 65 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 65 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_20 = &(n);
#line 65 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int csharp2cuda_temp_21 = *(csharp2cuda_temp_20);
        (*(csharp2cuda_temp_20) = csharp2cuda_i32_add(csharp2cuda_temp_21, 1));
    }
#line 66 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return n;
}

#line 401 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_Div_e0b15a19922764e8(unsigned long long a, unsigned long long b)
#line 402 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
#line 403 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long s = ((((a) ^ (b))) & (9223372036854775808ull));
#line 404 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    int ea = csharp2cuda_i32_from_bits(((csharp2cuda_u64_shr(a, 52)) & (((unsigned long long)(2047)))));
#line 404 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    int eb = csharp2cuda_i32_from_bits(((csharp2cuda_u64_shr(b, 52)) & (((unsigned long long)(2047)))));
#line 405 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long fa = ((a) & (4503599627370495ull));
#line 405 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long fb = ((b) & (4503599627370495ull));
#line 406 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_0;
#line 406 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ea) == (0)))
    {
#line 406 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_0 = ((fa) == (0ull));
    }
    else
    {
#line 406 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_0 = false;
    }
#line 406 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool za = csharp2cuda_temp_0;
#line 406 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_1;
#line 406 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((eb) == (0)))
    {
#line 406 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = ((fb) == (0ull));
    }
    else
    {
#line 406 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = false;
    }
#line 406 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool zb = csharp2cuda_temp_1;
#line 407 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 407 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_2;
#line 407 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (!(((ea) == (2047))))
    {
#line 407 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_2 = ((eb) == (2047));
    }
    else
    {
#line 407 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_2 = true;
    }
    if (csharp2cuda_temp_2)
#line 408 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 409 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 409 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool csharp2cuda_temp_3 = cs2cuda_global_namespace_MathBlockSoftDouble_IsNaN_a6736261f8d8936a(a);
#line 409 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool csharp2cuda_temp_4;
#line 409 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (!(csharp2cuda_temp_3))
        {
#line 409 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_4 = cs2cuda_global_namespace_MathBlockSoftDouble_IsNaN_a6736261f8d8936a(b);
        }
        else
        {
#line 409 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_4 = true;
        }
        if (csharp2cuda_temp_4)
        {
#line 409 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            return 9221120237041090560ull;
        }
#line 410 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 410 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool csharp2cuda_temp_5;
#line 410 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((ea) == (2047)))
        {
#line 410 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_5 = ((eb) == (2047));
        }
        else
        {
#line 410 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_5 = false;
        }
        if (csharp2cuda_temp_5)
        {
#line 410 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            return 9221120237041090560ull;
        }
#line 411 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((ea) == (2047)))
        {
#line 411 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            return ((s) | (9218868437227405312ull));
        }
#line 412 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return s;
    }
#line 414 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (zb)
#line 414 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 414 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (za)
        {
#line 414 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            return 9221120237041090560ull;
        }
#line 414 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return ((s) | (9218868437227405312ull));
    }
#line 415 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (za)
    {
#line 415 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return s;
    }
#line 416 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ea) == (0)))
#line 416 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 416 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int lz = csharp2cuda_i32_sub(cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(fa), 11);
#line 416 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 416 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_6 = &(fa);
#line 416 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
        (*(csharp2cuda_temp_6) = csharp2cuda_u64_shl(csharp2cuda_temp_7, lz));
#line 416 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 416 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_8 = &(ea);
        (*(csharp2cuda_temp_8) = csharp2cuda_i32_sub(1, lz));
    }
    else
    {
#line 416 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 416 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_9 = &(fa);
#line 416 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
        (*(csharp2cuda_temp_9) = ((csharp2cuda_temp_10) | (4503599627370496ull)));
    }
#line 417 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((eb) == (0)))
#line 417 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 417 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int lz = csharp2cuda_i32_sub(cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(fb), 11);
#line 417 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 417 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_11 = &(fb);
#line 417 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
        (*(csharp2cuda_temp_11) = csharp2cuda_u64_shl(csharp2cuda_temp_12, lz));
#line 417 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 417 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_13 = &(eb);
        (*(csharp2cuda_temp_13) = csharp2cuda_i32_sub(1, lz));
    }
    else
    {
#line 417 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 417 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_14 = &(fb);
#line 417 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
        (*(csharp2cuda_temp_14) = ((csharp2cuda_temp_15) | (4503599627370496ull)));
    }
#line 418 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    int xe = csharp2cuda_i32_add(csharp2cuda_i32_sub(ea, eb), 1023);
#line 419 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long qa = fa;
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((qa) < (fb)))
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_16 = &(qa);
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
        (*(csharp2cuda_temp_16) = csharp2cuda_u64_shl(csharp2cuda_temp_17, 1));
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_18 = &(xe);
#line 420 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int csharp2cuda_temp_19 = *(csharp2cuda_temp_18);
        (*(csharp2cuda_temp_18) = csharp2cuda_i32_sub(csharp2cuda_temp_19, 1));
    }
#line 421 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long sig = cs2cuda_global_namespace_MathBlockSoftDouble_QuotientNewton_803b3f729f6878e7(qa, fb);
#line 422 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return cs2cuda_global_namespace_MathBlockSoftDouble_RoundPack_3a442927819d4ba6(s, xe, sig);
}

#line 230 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_FromInt64_6c9a7bee6ca7eed4(long long v)
#line 231 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
#line 232 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((v) == (0LL)))
    {
#line 232 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return 0ull;
    }
#line 233 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long csharp2cuda_temp_0;
#line 233 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((v) < (0LL)))
    {
#line 233 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_0 = 9223372036854775808ull;
    }
    else
    {
#line 233 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_0 = 0ull;
    }
#line 233 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long sign = csharp2cuda_temp_0;
#line 234 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long csharp2cuda_temp_1;
#line 234 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((v) < (0LL)))
    {
#line 234 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = ((0ull) - (((unsigned long long)(v))));
    }
    else
    {
#line 234 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = ((unsigned long long)(v));
    }
#line 234 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long m = csharp2cuda_temp_1;
#line 235 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    int lz = cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(m);
#line 236 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long csharp2cuda_temp_2;
#line 236 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((lz) >= (1)))
    {
#line 236 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_2 = csharp2cuda_u64_shl(m, csharp2cuda_i32_sub(lz, 1));
    }
    else
    {
#line 236 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_2 = ((csharp2cuda_u64_shr(m, 1)) | (((m) & (1ull))));
    }
#line 236 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long sig = csharp2cuda_temp_2;
#line 237 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return cs2cuda_global_namespace_MathBlockSoftDouble_RoundPack_3a442927819d4ba6(sign, csharp2cuda_i32_sub(csharp2cuda_i32_add(1023, 63), lz), sig);
}

#line 202 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_FromSingle_b6df1c6fa35ace59(unsigned int f)
#line 203 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
#line 204 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long sign = csharp2cuda_u64_shl(((unsigned long long)(((f) & (2147483648u)))), 32);
#line 205 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    int e = csharp2cuda_i32_from_bits(((csharp2cuda_u32_shr(f, 23)) & (255u)));
#line 206 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long m = ((((unsigned long long)(f))) & (8388607ull));
#line 207 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((e) == (255)))
    {
#line 207 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 207 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_0;
#line 207 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((m) == (0ull)))
        {
#line 207 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_0 = ((sign) | (9218868437227405312ull));
        }
        else
        {
#line 207 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_0 = 9221120237041090560ull;
        }
        return csharp2cuda_temp_0;
    }
#line 208 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((e) == (0)))
#line 209 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 210 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((m) == (0ull)))
        {
#line 210 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            return sign;
        }
#line 211 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int lz = cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(m);
#line 212 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return ((((sign) | (csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_i32_sub(937, lz))), 52)))) | (((csharp2cuda_u64_shl(m, csharp2cuda_i32_sub(lz, 11))) & (4503599627370495ull))));
    }
#line 214 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return ((((sign) | (csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_i32_add(e, 896))), 52)))) | (csharp2cuda_u64_shl(m, 29)));
}

#line 123 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ bool cs2cuda_global_namespace_MathBlockSoftDouble_IsNaN_a6736261f8d8936a(unsigned long long x)
#line 123 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
#line 123 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return ((((x) & (9223372036854775807ull))) > (9218868437227405312ull));
}

#line 177 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ bool cs2cuda_global_namespace_MathBlockSoftDouble_Less_a5ef80b4bb9b39f8(unsigned long long a, unsigned long long b)
#line 178 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
#line 179 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 179 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_0 = cs2cuda_global_namespace_MathBlockSoftDouble_IsNaN_a6736261f8d8936a(a);
#line 179 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_1;
#line 179 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (!(csharp2cuda_temp_0))
    {
#line 179 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = cs2cuda_global_namespace_MathBlockSoftDouble_IsNaN_a6736261f8d8936a(b);
    }
    else
    {
#line 179 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = true;
    }
    if (csharp2cuda_temp_1)
    {
#line 179 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return false;
    }
#line 180 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((((((a) | (b))) & (9223372036854775807ull))) == (0ull)))
    {
#line 180 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return false;
    }
#line 181 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return ((cs2cuda_global_namespace_MathBlockSoftDouble_TotalOrderKey_4c3a3c576a0c3176(a)) < (cs2cuda_global_namespace_MathBlockSoftDouble_TotalOrderKey_4c3a3c576a0c3176(b)));
}

#line 97 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_MulHiOnly_bf04bc65973caa70(unsigned long long a, unsigned long long b)
#line 98 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
#line 99 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long a0 = ((a) & (4294967295ull));
#line 99 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long a1 = csharp2cuda_u64_shr(a, 32);
#line 99 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long b0 = ((b) & (4294967295ull));
#line 99 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long b1 = csharp2cuda_u64_shr(b, 32);
#line 100 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long p00 = ((a0) * (b0));
#line 100 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long p01 = ((a0) * (b1));
#line 100 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long p10 = ((a1) * (b0));
#line 100 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long p11 = ((a1) * (b1));
#line 101 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long mid = ((((csharp2cuda_u64_shr(p00, 32)) + (((p01) & (4294967295ull))))) + (((p10) & (4294967295ull))));
#line 102 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return ((((((p11) + (csharp2cuda_u64_shr(p01, 32)))) + (csharp2cuda_u64_shr(p10, 32)))) + (csharp2cuda_u64_shr(mid, 32)));
}

#line 114 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_MulHiWords_6ff3435abdfde073(unsigned long long a, unsigned long long b, unsigned long long* lo)
#line 115 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
#line 116 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned int a0 = ((unsigned int)(a));
#line 116 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned int a1 = ((unsigned int)(csharp2cuda_u64_shr(a, 32)));
#line 116 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned int b0 = ((unsigned int)(b));
#line 116 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned int b1 = ((unsigned int)(csharp2cuda_u64_shr(b, 32)));
#line 117 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long p00 = ((((unsigned long long)(a0))) * (((unsigned long long)(b0))));
#line 117 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long p01 = ((((unsigned long long)(a0))) * (((unsigned long long)(b1))));
#line 117 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long p10 = ((((unsigned long long)(a1))) * (((unsigned long long)(b0))));
#line 117 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long p11 = ((((unsigned long long)(a1))) * (((unsigned long long)(b1))));
#line 118 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long mid = ((((csharp2cuda_u64_shr(p00, 32)) + (((unsigned long long)(((unsigned int)(p01))))))) + (((unsigned long long)(((unsigned int)(p10))))));
#line 119 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 119 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long* csharp2cuda_temp_0 = lo;
    (*(csharp2cuda_temp_0) = ((csharp2cuda_u64_shl(mid, 32)) | (((unsigned long long)(((unsigned int)(p00)))))));
#line 120 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return ((((((p11) + (csharp2cuda_u64_shr(p01, 32)))) + (csharp2cuda_u64_shr(p10, 32)))) + (csharp2cuda_u64_shr(mid, 32)));
}

#line 375 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(unsigned long long a, unsigned long long b)
#line 376 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
#line 377 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long s = ((((a) ^ (b))) & (9223372036854775808ull));
#line 378 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    int ea = csharp2cuda_i32_from_bits(((csharp2cuda_u64_shr(a, 52)) & (((unsigned long long)(2047)))));
#line 378 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    int eb = csharp2cuda_i32_from_bits(((csharp2cuda_u64_shr(b, 52)) & (((unsigned long long)(2047)))));
#line 379 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long fa = ((a) & (4503599627370495ull));
#line 379 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long fb = ((b) & (4503599627370495ull));
#line 380 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 380 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_0;
#line 380 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (!(((ea) == (2047))))
    {
#line 380 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_0 = ((eb) == (2047));
    }
    else
    {
#line 380 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
#line 381 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 382 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 382 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool csharp2cuda_temp_1 = cs2cuda_global_namespace_MathBlockSoftDouble_IsNaN_a6736261f8d8936a(a);
#line 382 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool csharp2cuda_temp_2;
#line 382 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (!(csharp2cuda_temp_1))
        {
#line 382 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_2 = cs2cuda_global_namespace_MathBlockSoftDouble_IsNaN_a6736261f8d8936a(b);
        }
        else
        {
#line 382 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_2 = true;
        }
        if (csharp2cuda_temp_2)
        {
#line 382 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            return 9221120237041090560ull;
        }
#line 383 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool csharp2cuda_temp_3;
#line 383 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((ea) == (0)))
        {
#line 383 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_3 = ((fa) == (0ull));
        }
        else
        {
#line 383 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_3 = false;
        }
#line 383 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool za = csharp2cuda_temp_3;
#line 383 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool csharp2cuda_temp_4;
#line 383 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((eb) == (0)))
        {
#line 383 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_4 = ((fb) == (0ull));
        }
        else
        {
#line 383 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_4 = false;
        }
#line 383 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool zb = csharp2cuda_temp_4;
#line 384 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 384 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool csharp2cuda_temp_5;
#line 384 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (!(za))
        {
#line 384 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_5 = zb;
        }
        else
        {
#line 384 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_5 = true;
        }
        if (csharp2cuda_temp_5)
        {
#line 384 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            return 9221120237041090560ull;
        }
#line 385 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return ((s) | (9218868437227405312ull));
    }
#line 387 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 387 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_6;
#line 387 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ea) == (0)))
    {
#line 387 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_6 = ((fa) == (0ull));
    }
    else
    {
#line 387 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_6 = false;
    }
#line 387 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_7;
#line 387 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (!(csharp2cuda_temp_6))
    {
#line 387 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        bool csharp2cuda_temp_8;
#line 387 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((eb) == (0)))
        {
#line 387 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_8 = ((fb) == (0ull));
        }
        else
        {
#line 387 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_8 = false;
        }
#line 387 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_7 = csharp2cuda_temp_8;
    }
    else
    {
#line 387 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_7 = true;
    }
    if (csharp2cuda_temp_7)
    {
#line 387 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return s;
    }
#line 388 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ea) == (0)))
#line 388 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 388 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int lz = csharp2cuda_i32_sub(cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(fa), 11);
#line 388 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 388 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_9 = &(fa);
#line 388 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
        (*(csharp2cuda_temp_9) = csharp2cuda_u64_shl(csharp2cuda_temp_10, lz));
#line 388 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 388 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_11 = &(ea);
        (*(csharp2cuda_temp_11) = csharp2cuda_i32_sub(1, lz));
    }
    else
    {
#line 388 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 388 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_12 = &(fa);
#line 388 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
        (*(csharp2cuda_temp_12) = ((csharp2cuda_temp_13) | (4503599627370496ull)));
    }
#line 389 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((eb) == (0)))
#line 389 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 389 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int lz = csharp2cuda_i32_sub(cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(fb), 11);
#line 389 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 389 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_14 = &(fb);
#line 389 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
        (*(csharp2cuda_temp_14) = csharp2cuda_u64_shl(csharp2cuda_temp_15, lz));
#line 389 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 389 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_16 = &(eb);
        (*(csharp2cuda_temp_16) = csharp2cuda_i32_sub(1, lz));
    }
    else
    {
#line 389 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 389 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_17 = &(fb);
#line 389 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
        (*(csharp2cuda_temp_17) = ((csharp2cuda_temp_18) | (4503599627370496ull)));
    }
#line 390 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long lo;
#line 391 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long* csharp2cuda_temp_19 = &(lo);
#line 391 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long hi = cs2cuda_global_namespace_MathBlockSoftDouble_MulHiWords_6ff3435abdfde073(csharp2cuda_u64_shl(fa, 10), csharp2cuda_u64_shl(fb, 11), csharp2cuda_temp_19);
#line 392 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    int xe;
#line 392 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long sig;
#line 393 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((csharp2cuda_u64_shr(hi, 62)) != (0ull)))
#line 393 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 393 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 393 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_20 = &(sig);
#line 393 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_21;
#line 393 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((lo) != (0ull)))
        {
#line 393 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_21 = 1ull;
        }
        else
        {
#line 393 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_21 = 0ull;
        }
        (*(csharp2cuda_temp_20) = ((hi) | (csharp2cuda_temp_21)));
#line 393 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 393 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_22 = &(xe);
        (*(csharp2cuda_temp_22) = csharp2cuda_i32_sub(csharp2cuda_i32_add(ea, eb), 1022));
    }
    else
#line 394 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 394 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 394 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_23 = &(sig);
#line 394 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_24;
#line 394 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((csharp2cuda_u64_shl(lo, 1)) != (0ull)))
        {
#line 394 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_24 = 1ull;
        }
        else
        {
#line 394 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_24 = 0ull;
        }
        (*(csharp2cuda_temp_23) = ((((csharp2cuda_u64_shl(hi, 1)) | (csharp2cuda_u64_shr(lo, 63)))) | (csharp2cuda_temp_24)));
#line 394 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 394 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_25 = &(xe);
        (*(csharp2cuda_temp_25) = csharp2cuda_i32_sub(csharp2cuda_i32_add(ea, eb), 1023));
    }
#line 395 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return cs2cuda_global_namespace_MathBlockSoftDouble_RoundPack_3a442927819d4ba6(s, xe, sig);
}

#line 426 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_QuotientNewton_803b3f729f6878e7(unsigned long long qa, unsigned long long b)
#line 427 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
#line 428 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned int d = ((unsigned int)(csharp2cuda_u64_shr(b, 21)));
#line 429 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long x = ((6063483241ull) - (csharp2cuda_u64_shr(((4042322161ull) * (((unsigned long long)(d)))), 32)));
#line 430 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 430 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int i = 0;
        while (true)
        {
            if (!(((i) < (3))))
                break;
#line 431 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            {
#line 432 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                long long e = csharp2cuda_i64_sub(csharp2cuda_i64_shl(1LL, 31), csharp2cuda_i64_from_bits(csharp2cuda_u64_shr(((((unsigned long long)(d))) * (x)), 32)));
#line 433 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 433 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long* csharp2cuda_temp_1 = &(x);
                (*(csharp2cuda_temp_1) = ((unsigned long long)(csharp2cuda_i64_add(csharp2cuda_i64_from_bits(x), csharp2cuda_i64_shr(csharp2cuda_i64_mul(csharp2cuda_i64_from_bits(x), e), 31)))));
            }
#line 430 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            int* csharp2cuda_temp_0 = &(i);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 435 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long xw = csharp2cuda_u64_shl(x, 31);
#line 436 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long y = csharp2cuda_u64_shl(b, 11);
#line 437 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    long long ew = csharp2cuda_i64_sub(csharp2cuda_i64_shl(1LL, 62), csharp2cuda_i64_from_bits(cs2cuda_global_namespace_MathBlockSoftDouble_MulHiOnly_bf04bc65973caa70(y, xw)));
#line 438 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    long long ew4 = csharp2cuda_i64_shl(ew, 2);
#line 439 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 439 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long* csharp2cuda_temp_2 = &(xw);
#line 439 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 439 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long csharp2cuda_temp_4;
#line 439 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ew4) < (0LL)))
    {
#line 439 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_4 = xw;
    }
    else
    {
#line 439 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_4 = 0ull;
    }
    (*(csharp2cuda_temp_2) = ((csharp2cuda_temp_3) + (((cs2cuda_global_namespace_MathBlockSoftDouble_MulHiOnly_bf04bc65973caa70(xw, ((unsigned long long)(ew4)))) - (csharp2cuda_temp_4)))));
#line 440 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long q = csharp2cuda_u64_shr(cs2cuda_global_namespace_MathBlockSoftDouble_MulHiOnly_bf04bc65973caa70(csharp2cuda_u64_shl(qa, 10), xw), 6);
#line 441 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    long long rem = csharp2cuda_i64_from_bits(((csharp2cuda_u64_shl(qa, 55)) - (((q) * (b)))));
#line 442 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    long long bs = csharp2cuda_i64_from_bits(b);
#line 443 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 443 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int i = 0;
        while (true)
        {
            if (!(((i) < (3))))
                break;
#line 444 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            {
#line 445 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                bool low = ((rem) < (0LL));
#line 446 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 446 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long* csharp2cuda_temp_6 = &(q);
#line 446 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 446 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long csharp2cuda_temp_8;
#line 446 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                if (low)
                {
#line 446 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_8 = 1ull;
                }
                else
                {
#line 446 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_8 = 0ull;
                }
                (*(csharp2cuda_temp_6) = ((csharp2cuda_temp_7) - (csharp2cuda_temp_8)));
#line 447 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 447 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                long long* csharp2cuda_temp_9 = &(rem);
#line 447 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                long long csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
#line 447 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                long long csharp2cuda_temp_11;
#line 447 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                if (low)
                {
#line 447 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_11 = bs;
                }
                else
                {
#line 447 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_11 = 0LL;
                }
                (*(csharp2cuda_temp_9) = csharp2cuda_i64_add(csharp2cuda_temp_10, csharp2cuda_temp_11));
            }
#line 443 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            int* csharp2cuda_temp_5 = &(i);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
        }
    }
#line 449 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 449 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int i = 0;
        while (true)
        {
            if (!(((i) < (3))))
                break;
#line 450 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            {
#line 451 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                bool high = ((rem) >= (bs));
#line 452 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 452 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long* csharp2cuda_temp_13 = &(q);
#line 452 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
#line 452 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long csharp2cuda_temp_15;
#line 452 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                if (high)
                {
#line 452 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_15 = 1ull;
                }
                else
                {
#line 452 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_15 = 0ull;
                }
                (*(csharp2cuda_temp_13) = ((csharp2cuda_temp_14) + (csharp2cuda_temp_15)));
#line 453 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 453 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                long long* csharp2cuda_temp_16 = &(rem);
#line 453 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                long long csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 453 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                long long csharp2cuda_temp_18;
#line 453 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                if (high)
                {
#line 453 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_18 = bs;
                }
                else
                {
#line 453 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_18 = 0LL;
                }
                (*(csharp2cuda_temp_16) = csharp2cuda_i64_sub(csharp2cuda_temp_17, csharp2cuda_temp_18));
            }
#line 449 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            int* csharp2cuda_temp_12 = &(i);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
        }
    }
#line 455 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 455 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long csharp2cuda_temp_19;
#line 455 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((rem) != (0LL)))
    {
#line 455 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_19 = 1ull;
    }
    else
    {
#line 455 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_19 = 0ull;
    }
    return ((csharp2cuda_u64_shl(q, 7)) | (csharp2cuda_temp_19));
}

#line 480 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_RootNewton_f1c525ed628ec4da(unsigned long long mp)
#line 481 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
#line 482 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned int m = ((unsigned int)(csharp2cuda_u64_shr(mp, 22)));
#line 483 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long y = ((2276332667ull) - (csharp2cuda_u64_shr(((323196289ull) * (((unsigned long long)(m)))), 30)));
#line 484 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 484 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int i = 0;
        while (true)
        {
            if (!(((i) < (4))))
                break;
#line 485 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            {
#line 486 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long sq = csharp2cuda_u64_shr(((y) * (y)), 31);
#line 487 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long t = csharp2cuda_u64_shr(((((unsigned long long)(m))) * (sq)), 30);
#line 488 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 488 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long* csharp2cuda_temp_1 = &(y);
                (*(csharp2cuda_temp_1) = csharp2cuda_u64_shr(((y) * (((csharp2cuda_u64_shl(3ull, 31)) - (t)))), 32));
            }
#line 484 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            int* csharp2cuda_temp_0 = &(i);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 490 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long yw = csharp2cuda_u64_shl(y, 32);
#line 491 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long mw = csharp2cuda_u64_shl(mp, 10);
#line 492 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    long long ew = csharp2cuda_i64_sub(csharp2cuda_i64_shl(1LL, 60), csharp2cuda_i64_from_bits(cs2cuda_global_namespace_MathBlockSoftDouble_MulHiOnly_bf04bc65973caa70(mw, cs2cuda_global_namespace_MathBlockSoftDouble_MulHiOnly_bf04bc65973caa70(yw, yw))));
#line 493 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    long long ew3 = csharp2cuda_i64_shl(ew, 3);
#line 494 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 494 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long* csharp2cuda_temp_2 = &(yw);
#line 494 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 494 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long csharp2cuda_temp_4;
#line 494 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ew3) < (0LL)))
    {
#line 494 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_4 = yw;
    }
    else
    {
#line 494 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_4 = 0ull;
    }
    (*(csharp2cuda_temp_2) = ((csharp2cuda_temp_3) + (((cs2cuda_global_namespace_MathBlockSoftDouble_MulHiOnly_bf04bc65973caa70(yw, ((unsigned long long)(ew3)))) - (csharp2cuda_temp_4)))));
#line 495 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long root = csharp2cuda_u64_shr(cs2cuda_global_namespace_MathBlockSoftDouble_MulHiOnly_bf04bc65973caa70(mw, yw), 7);
#line 496 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    long long rem = csharp2cuda_i64_from_bits(((csharp2cuda_u64_shl(mp, 56)) - (((root) * (root)))));
#line 497 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 497 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int i = 0;
        while (true)
        {
            if (!(((i) < (3))))
                break;
#line 498 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            {
#line 499 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                bool low = ((rem) < (0LL));
#line 500 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 500 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                long long* csharp2cuda_temp_6 = &(rem);
#line 500 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 500 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                long long csharp2cuda_temp_8;
#line 500 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                if (low)
                {
#line 500 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_8 = csharp2cuda_i64_from_bits(((csharp2cuda_u64_shl(root, 1)) - (1ull)));
                }
                else
                {
#line 500 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_8 = 0LL;
                }
                (*(csharp2cuda_temp_6) = csharp2cuda_i64_add(csharp2cuda_temp_7, csharp2cuda_temp_8));
#line 501 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 501 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long* csharp2cuda_temp_9 = &(root);
#line 501 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
#line 501 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long csharp2cuda_temp_11;
#line 501 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                if (low)
                {
#line 501 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_11 = 1ull;
                }
                else
                {
#line 501 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_11 = 0ull;
                }
                (*(csharp2cuda_temp_9) = ((csharp2cuda_temp_10) - (csharp2cuda_temp_11)));
            }
#line 497 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            int* csharp2cuda_temp_5 = &(i);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
        }
    }
#line 503 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 503 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int i = 0;
        while (true)
        {
            if (!(((i) < (3))))
                break;
#line 504 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            {
#line 505 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                bool high = ((rem) > (csharp2cuda_i64_from_bits(csharp2cuda_u64_shl(root, 1))));
#line 506 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 506 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                long long* csharp2cuda_temp_13 = &(rem);
#line 506 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                long long csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
#line 506 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                long long csharp2cuda_temp_15;
#line 506 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                if (high)
                {
#line 506 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_15 = csharp2cuda_i64_from_bits(((csharp2cuda_u64_shl(root, 1)) + (1ull)));
                }
                else
                {
#line 506 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_15 = 0LL;
                }
                (*(csharp2cuda_temp_13) = csharp2cuda_i64_sub(csharp2cuda_temp_14, csharp2cuda_temp_15));
#line 507 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 507 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long* csharp2cuda_temp_16 = &(root);
#line 507 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 507 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                unsigned long long csharp2cuda_temp_18;
#line 507 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                if (high)
                {
#line 507 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_18 = 1ull;
                }
                else
                {
#line 507 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
                    csharp2cuda_temp_18 = 0ull;
                }
                (*(csharp2cuda_temp_16) = ((csharp2cuda_temp_17) + (csharp2cuda_temp_18)));
            }
#line 503 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            int* csharp2cuda_temp_12 = &(i);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
        }
    }
#line 509 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 509 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long csharp2cuda_temp_19;
#line 509 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((rem) != (0LL)))
    {
#line 509 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_19 = 1ull;
    }
    else
    {
#line 509 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_19 = 0ull;
    }
    return ((csharp2cuda_u64_shl(root, 8)) | (csharp2cuda_temp_19));
}

#line 139 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned int cs2cuda_global_namespace_MathBlockSoftDouble_RoundPackSingle_15aba7f2111485ce(unsigned int sign, int ex, unsigned long long sig)
#line 140 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
#line 141 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ex) >= (255)))
    {
#line 141 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return ((sign) | (2139095040u));
    }
#line 142 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool sub = ((ex) <= (0));
#line 143 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (sub)
#line 143 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 143 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 143 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_0 = &(sig);
        (*(csharp2cuda_temp_0) = cs2cuda_global_namespace_MathBlockSoftDouble_ShiftRightJam_89da0b2437ea95e9(sig, csharp2cuda_i32_sub(1, ex)));
    }
#line 144 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long rb = ((sig) & (549755813887ull));
#line 145 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 145 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long* csharp2cuda_temp_1 = &(sig);
    (*(csharp2cuda_temp_1) = csharp2cuda_u64_shr(((sig) + (274877906944ull)), 39));
#line 146 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((rb) == (274877906944ull)))
    {
#line 146 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 146 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_2 = &(sig);
#line 146 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
        (*(csharp2cuda_temp_2) = ((csharp2cuda_temp_3) & ((~(1ull)))));
    }
#line 147 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (sub)
    {
#line 147 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return ((sign) | (((unsigned int)(sig))));
    }
#line 148 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return ((sign) | (((csharp2cuda_u32_shl(((unsigned int)(csharp2cuda_i32_sub(ex, 1))), 23)) + (((unsigned int)(sig))))));
}

#line 126 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_RoundPack_3a442927819d4ba6(unsigned long long sign, int ex, unsigned long long sig)
#line 127 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
#line 128 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ex) >= (2047)))
    {
#line 128 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return ((sign) | (9218868437227405312ull));
    }
#line 129 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool sub = ((ex) <= (0));
#line 130 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (sub)
#line 130 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 130 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 130 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_0 = &(sig);
        (*(csharp2cuda_temp_0) = cs2cuda_global_namespace_MathBlockSoftDouble_ShiftRightJam_89da0b2437ea95e9(sig, csharp2cuda_i32_sub(1, ex)));
    }
#line 131 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long rb = ((sig) & (1023ull));
#line 132 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 132 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long* csharp2cuda_temp_1 = &(sig);
    (*(csharp2cuda_temp_1) = csharp2cuda_u64_shr(((sig) + (512ull)), 10));
#line 133 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((rb) == (512ull)))
    {
#line 133 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 133 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_2 = &(sig);
#line 133 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
        (*(csharp2cuda_temp_2) = ((csharp2cuda_temp_3) & ((~(1ull)))));
    }
#line 134 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (sub)
    {
#line 134 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return ((sign) | (sig));
    }
#line 135 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return ((sign) | (((csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_i32_sub(ex, 1))), 52)) + (sig))));
}

#line 70 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_ShiftRightJam_89da0b2437ea95e9(unsigned long long x, int d)
#line 71 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
#line 72 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((d) <= (0)))
    {
#line 72 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return x;
    }
#line 73 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((d) >= (63)))
    {
#line 73 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 73 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_0;
#line 73 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((x) != (0ull)))
        {
#line 73 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_0 = 1ull;
        }
        else
        {
#line 73 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_0 = 0ull;
        }
        return csharp2cuda_temp_0;
    }
#line 74 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long lost = ((x) & (((csharp2cuda_u64_shl(1ull, d)) - (1ull))));
#line 75 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 75 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long csharp2cuda_temp_1;
#line 75 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((lost) != (0ull)))
    {
#line 75 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = 1ull;
    }
    else
    {
#line 75 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = 0ull;
    }
    return ((csharp2cuda_u64_shr(x, d)) | (csharp2cuda_temp_1));
}

#line 460 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_Sqrt_bd3bd0250e546faf(unsigned long long a)
#line 461 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
#line 462 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long s = ((a) & (9223372036854775808ull));
#line 463 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    int ea = csharp2cuda_i32_from_bits(((csharp2cuda_u64_shr(a, 52)) & (((unsigned long long)(2047)))));
#line 464 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long fa = ((a) & (4503599627370495ull));
#line 465 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ea) == (2047)))
#line 466 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 467 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((fa) != (0ull)))
        {
#line 467 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            return 9221120237041090560ull;
        }
#line 468 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 468 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_0;
#line 468 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((s) != (0ull)))
        {
#line 468 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_0 = 9221120237041090560ull;
        }
        else
        {
#line 468 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_0 = a;
        }
        return csharp2cuda_temp_0;
    }
#line 470 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 470 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_1;
#line 470 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ea) == (0)))
    {
#line 470 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = ((fa) == (0ull));
    }
    else
    {
#line 470 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = false;
    }
    if (csharp2cuda_temp_1)
    {
#line 470 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return a;
    }
#line 471 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((s) != (0ull)))
    {
#line 471 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return 9221120237041090560ull;
    }
#line 472 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ea) == (0)))
#line 472 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 472 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int lz = csharp2cuda_i32_sub(cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(fa), 11);
#line 472 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 472 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_2 = &(fa);
#line 472 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
        (*(csharp2cuda_temp_2) = csharp2cuda_u64_shl(csharp2cuda_temp_3, lz));
#line 472 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 472 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_4 = &(ea);
        (*(csharp2cuda_temp_4) = csharp2cuda_i32_sub(1, lz));
    }
    else
    {
#line 472 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 472 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_5 = &(fa);
#line 472 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
        (*(csharp2cuda_temp_5) = ((csharp2cuda_temp_6) | (4503599627370496ull)));
    }
#line 473 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    int e = csharp2cuda_i32_sub(ea, 1023);
#line 474 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((csharp2cuda_i32_and(e, 1)) != (0)))
#line 474 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 474 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 474 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_7 = &(fa);
#line 474 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
        (*(csharp2cuda_temp_7) = csharp2cuda_u64_shl(csharp2cuda_temp_8, 1));
#line 474 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 474 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_9 = &(e);
#line 474 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
        (*(csharp2cuda_temp_9) = csharp2cuda_i32_sub(csharp2cuda_temp_10, 1));
    }
#line 475 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long sig = cs2cuda_global_namespace_MathBlockSoftDouble_RootNewton_f1c525ed628ec4da(fa);
#line 476 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return cs2cuda_global_namespace_MathBlockSoftDouble_RoundPack_3a442927819d4ba6(0ull, csharp2cuda_i32_add(csharp2cuda_i32_shr(e, 1), 1023), sig);
}

#line 372 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned long long cs2cuda_global_namespace_MathBlockSoftDouble_Sub_987abd19fac8cf55(unsigned long long a, unsigned long long b)
#line 372 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
#line 372 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return cs2cuda_global_namespace_MathBlockSoftDouble_Add_f9aee319a006c9b4(a, ((b) ^ (9223372036854775808ull)));
}

#line 218 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ unsigned int cs2cuda_global_namespace_MathBlockSoftDouble_ToSingle_beb6890c164566a0(unsigned long long a)
#line 219 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
#line 220 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned int sign = ((((unsigned int)(csharp2cuda_u64_shr(a, 32)))) & (2147483648u));
#line 221 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    int ea = csharp2cuda_i32_from_bits(((csharp2cuda_u64_shr(a, 52)) & (((unsigned long long)(2047)))));
#line 222 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    unsigned long long fa = ((a) & (4503599627370495ull));
#line 223 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ea) == (2047)))
    {
#line 223 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 223 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned int csharp2cuda_temp_0;
#line 223 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        if (((fa) != (0ull)))
        {
#line 223 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_0 = 2143289344u;
        }
        else
        {
#line 223 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
            csharp2cuda_temp_0 = ((sign) | (2139095040u));
        }
        return csharp2cuda_temp_0;
    }
#line 224 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 224 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    bool csharp2cuda_temp_1;
#line 224 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ea) == (0)))
    {
#line 224 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = ((fa) == (0ull));
    }
    else
    {
#line 224 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_1 = false;
    }
    if (csharp2cuda_temp_1)
    {
#line 224 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        return sign;
    }
#line 225 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((ea) == (0)))
#line 225 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    {
#line 225 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int lz = csharp2cuda_i32_sub(cs2cuda_global_namespace_MathBlockSoftDouble_Clz64_a706a6fb1d768a62(fa), 11);
#line 225 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 225 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_2 = &(fa);
#line 225 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
        (*(csharp2cuda_temp_2) = csharp2cuda_u64_shl(csharp2cuda_temp_3, lz));
#line 225 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 225 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        int* csharp2cuda_temp_4 = &(ea);
        (*(csharp2cuda_temp_4) = csharp2cuda_i32_sub(1, lz));
    }
    else
    {
#line 225 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 225 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long* csharp2cuda_temp_5 = &(fa);
#line 225 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        unsigned long long csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
        (*(csharp2cuda_temp_5) = ((csharp2cuda_temp_6) | (4503599627370496ull)));
    }
#line 226 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    return cs2cuda_global_namespace_MathBlockSoftDouble_RoundPackSingle_15aba7f2111485ce(sign, csharp2cuda_i32_sub(ea, 896), csharp2cuda_u64_shl(fa, 10));
}

#line 193 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
__device__ long long cs2cuda_global_namespace_MathBlockSoftDouble_TotalOrderKey_4c3a3c576a0c3176(unsigned long long a)
#line 194 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
{
#line 195 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    long long bits = csharp2cuda_i64_from_bits(a);
#line 196 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
#line 196 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    long long csharp2cuda_temp_0;
#line 196 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
    if (((bits) >= (0LL)))
    {
#line 196 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_0 = bits;
    }
    else
    {
#line 196 "../../Supprocom.MathBlocks/Core/SoftDouble/MathBlockSoftDouble.cs"
        csharp2cuda_temp_0 = csharp2cuda_i64_xor(bits, 9223372036854775807LL);
    }
    return csharp2cuda_temp_0;
}

#line 1457 "WindowModule.cs"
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
#line 1469 "WindowModule.cs"
{
#line 1470 "WindowModule.cs"
    bool variance = ((source) >= (55));
#line 1471 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 1471 "WindowModule.cs"
    if (!(((source) == (56))))
    {
#line 1471 "WindowModule.cs"
        csharp2cuda_temp_0 = ((source) == (58));
    }
    else
    {
#line 1471 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 1471 "WindowModule.cs"
    bool sample = csharp2cuda_temp_0;
#line 1472 "WindowModule.cs"
    bool deviation = ((source) >= (57));
#line 1473 "WindowModule.cs"
    long long* first = scratch;
#line 1474 "WindowModule.cs"
    long long* second = csharp2cuda_pointer_add(scratch, 59);
#line 1475 "WindowModule.cs"
    mathblocks_window_exact_clear(first);
#line 1476 "WindowModule.cs"
    if (variance)
    {
#line 1477 "WindowModule.cs"
        mathblocks_window_exact_clear(second);
    }
#line 1478 "WindowModule.cs"
    float csharp2cuda_temp_1;
#line 1478 "WindowModule.cs"
    if (sample)
    {
#line 1478 "WindowModule.cs"
        csharp2cuda_temp_1 = __fsub_rn(((float)(width)), 1.0f);
    }
    else
    {
#line 1478 "WindowModule.cs"
        csharp2cuda_temp_1 = ((float)(width));
    }
#line 1478 "WindowModule.cs"
    float divisor = csharp2cuda_temp_1;
#line 1479 "WindowModule.cs"
    int csharp2cuda_temp_2;
#line 1479 "WindowModule.cs"
    if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1)) < (0)))
    {
#line 1479 "WindowModule.cs"
        csharp2cuda_temp_2 = 0;
    }
    else
    {
#line 1479 "WindowModule.cs"
        csharp2cuda_temp_2 = csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1);
    }
#line 1479 "WindowModule.cs"
    int begin = csharp2cuda_temp_2;
#line 1480 "WindowModule.cs"
    int changes = 0;
#line 1481 "WindowModule.cs"
    {
#line 1481 "WindowModule.cs"
        int row = begin;
        while (true)
        {
            if (!(((row) < (last_row))))
                break;
#line 1482 "WindowModule.cs"
            {
#line 1483 "WindowModule.cs"
#line 1483 "WindowModule.cs"
                float csharp2cuda_temp_4 = (x)[row];
                mathblocks_window_exact_add(first, csharp2cuda_temp_4, 0, false);
#line 1484 "WindowModule.cs"
                if (variance)
#line 1485 "WindowModule.cs"
                {
#line 1486 "WindowModule.cs"
#line 1486 "WindowModule.cs"
                    float csharp2cuda_temp_5 = (x)[row];
                    mathblocks_window_exact_add_square(second, csharp2cuda_temp_5, false);
#line 1487 "WindowModule.cs"
#line 1487 "WindowModule.cs"
                    bool csharp2cuda_temp_6;
#line 1487 "WindowModule.cs"
                    if (((row) > (begin)))
                    {
#line 1487 "WindowModule.cs"
                        float csharp2cuda_temp_7 = (x)[row];
#line 1487 "WindowModule.cs"
                        float csharp2cuda_temp_8 = (x)[csharp2cuda_i32_sub(row, 1)];
#line 1487 "WindowModule.cs"
                        csharp2cuda_temp_6 = ((csharp2cuda_temp_7) != (csharp2cuda_temp_8));
                    }
                    else
                    {
#line 1487 "WindowModule.cs"
                        csharp2cuda_temp_6 = false;
                    }
                    if (csharp2cuda_temp_6)
                    {
#line 1488 "WindowModule.cs"
#line 1488 "WindowModule.cs"
                        int* csharp2cuda_temp_9 = &(changes);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
                    }
                }
#line 1490 "WindowModule.cs"
                if (((csharp2cuda_i32_sub(row, width)) >= (begin)))
#line 1491 "WindowModule.cs"
                {
#line 1492 "WindowModule.cs"
#line 1492 "WindowModule.cs"
                    float csharp2cuda_temp_10 = (x)[csharp2cuda_i32_sub(row, width)];
                    mathblocks_window_exact_add(first, csharp2cuda_temp_10, 0, true);
#line 1493 "WindowModule.cs"
                    if (variance)
#line 1494 "WindowModule.cs"
                    {
#line 1495 "WindowModule.cs"
#line 1495 "WindowModule.cs"
                        float csharp2cuda_temp_11 = (x)[csharp2cuda_i32_sub(row, width)];
                        mathblocks_window_exact_add_square(second, csharp2cuda_temp_11, true);
#line 1496 "WindowModule.cs"
#line 1496 "WindowModule.cs"
                        float csharp2cuda_temp_12 = (x)[csharp2cuda_i32_add(csharp2cuda_i32_sub(row, width), 1)];
#line 1496 "WindowModule.cs"
                        float csharp2cuda_temp_13 = (x)[csharp2cuda_i32_sub(row, width)];
                        if (((csharp2cuda_temp_12) != (csharp2cuda_temp_13)))
                        {
#line 1497 "WindowModule.cs"
#line 1497 "WindowModule.cs"
                            int* csharp2cuda_temp_14 = &(changes);
                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_14));
                        }
                    }
                }
#line 1500 "WindowModule.cs"
                if (((row) < (first_row)))
                {
#line 1501 "WindowModule.cs"
                    goto csharp2cuda_for_continue_0;
                }
#line 1502 "WindowModule.cs"
                bool computed = false;
#line 1503 "WindowModule.cs"
                float value = 0.0f;
#line 1504 "WindowModule.cs"
                if (((row) >= (csharp2cuda_i32_sub(width, 1))))
#line 1505 "WindowModule.cs"
                {
#line 1506 "WindowModule.cs"
                    if ((!(variance)))
#line 1507 "WindowModule.cs"
                    {
#line 1508 "WindowModule.cs"
                        float low = 0.0f;
#line 1509 "WindowModule.cs"
                        bool zero = true;
#line 1510 "WindowModule.cs"
                        if (((source) == (54)))
                        {
#line 1511 "WindowModule.cs"
#line 1511 "WindowModule.cs"
                            float* csharp2cuda_temp_15 = &(value);
#line 1511 "WindowModule.cs"
                            float csharp2cuda_temp_16 = mathblocks_window_exact_read_quotient(first, width);
                            (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
                        }
                        else
                        {
#line 1513 "WindowModule.cs"
#line 1513 "WindowModule.cs"
                            float* csharp2cuda_temp_17 = &(value);
#line 1513 "WindowModule.cs"
                            float* csharp2cuda_temp_18 = &(low);
#line 1513 "WindowModule.cs"
                            bool* csharp2cuda_temp_19 = &(zero);
                            mathblocks_window_exact_read_pair(first, csharp2cuda_temp_17, csharp2cuda_temp_18, csharp2cuda_temp_19);
                        }
#line 1514 "WindowModule.cs"
#line 1514 "WindowModule.cs"
                        bool* csharp2cuda_temp_20 = &(computed);
                        (*(csharp2cuda_temp_20) = isfinite(value));
                    }
                    else
#line 1517 "WindowModule.cs"
                    {
#line 1518 "WindowModule.cs"
                        float moment = 0.0f;
#line 1519 "WindowModule.cs"
                        bool in_range = true;
#line 1520 "WindowModule.cs"
                        if (((changes) != (0)))
#line 1521 "WindowModule.cs"
                        {
#line 1522 "WindowModule.cs"
                            float s1h = 0.0f;
#line 1523 "WindowModule.cs"
                            float s1l = 0.0f;
#line 1524 "WindowModule.cs"
                            float s2h = 0.0f;
#line 1525 "WindowModule.cs"
                            float s2l = 0.0f;
#line 1526 "WindowModule.cs"
                            float qh = 0.0f;
#line 1527 "WindowModule.cs"
                            float ql = 0.0f;
#line 1528 "WindowModule.cs"
                            float rh = 0.0f;
#line 1529 "WindowModule.cs"
                            float rl = 0.0f;
#line 1530 "WindowModule.cs"
                            bool s1_zero = true;
#line 1531 "WindowModule.cs"
                            bool s2_zero = true;
#line 1532 "WindowModule.cs"
#line 1532 "WindowModule.cs"
                            float* csharp2cuda_temp_21 = &(s1h);
#line 1532 "WindowModule.cs"
                            float* csharp2cuda_temp_22 = &(s1l);
#line 1532 "WindowModule.cs"
                            bool* csharp2cuda_temp_23 = &(s1_zero);
                            mathblocks_window_exact_read_pair(first, csharp2cuda_temp_21, csharp2cuda_temp_22, csharp2cuda_temp_23);
#line 1533 "WindowModule.cs"
#line 1533 "WindowModule.cs"
                            float* csharp2cuda_temp_24 = &(s2h);
#line 1533 "WindowModule.cs"
                            float* csharp2cuda_temp_25 = &(s2l);
#line 1533 "WindowModule.cs"
                            bool* csharp2cuda_temp_26 = &(s2_zero);
                            mathblocks_window_exact_read_pair(second, csharp2cuda_temp_24, csharp2cuda_temp_25, csharp2cuda_temp_26);
#line 1534 "WindowModule.cs"
#line 1534 "WindowModule.cs"
                            float* csharp2cuda_temp_27 = &(qh);
#line 1534 "WindowModule.cs"
                            float* csharp2cuda_temp_28 = &(ql);
                            mathblocks_window_square(s1h, s1l, csharp2cuda_temp_27, csharp2cuda_temp_28);
#line 1535 "WindowModule.cs"
#line 1535 "WindowModule.cs"
                            float* csharp2cuda_temp_29 = &(rh);
#line 1535 "WindowModule.cs"
                            float* csharp2cuda_temp_30 = &(rl);
                            mathblocks_window_divide_by_integer(qh, ql, width, csharp2cuda_temp_29, csharp2cuda_temp_30);
#line 1536 "WindowModule.cs"
#line 1536 "WindowModule.cs"
                            float* csharp2cuda_temp_31 = &(moment);
#line 1536 "WindowModule.cs"
                            float csharp2cuda_temp_32 = mathblocks_window_subtract_rounded(s2h, s2l, rh, rl);
                            (*(csharp2cuda_temp_31) = csharp2cuda_temp_32);
#line 1537 "WindowModule.cs"
                            float largest = __int_as_float(2139095039);
#line 1538 "WindowModule.cs"
#line 1538 "WindowModule.cs"
                            bool csharp2cuda_temp_33;
#line 1538 "WindowModule.cs"
                            if (!((!(mathblocks_window_in_range(s2h, largest)))))
                            {
#line 1538 "WindowModule.cs"
                                csharp2cuda_temp_33 = (!(mathblocks_window_in_range(qh, largest)));
                            }
                            else
                            {
#line 1538 "WindowModule.cs"
                                csharp2cuda_temp_33 = true;
                            }
#line 1538 "WindowModule.cs"
                            bool csharp2cuda_temp_34;
#line 1538 "WindowModule.cs"
                            if (!(csharp2cuda_temp_33))
                            {
#line 1538 "WindowModule.cs"
                                csharp2cuda_temp_34 = (!(mathblocks_window_in_range(rh, mathblocks_window_power_of_two(115))));
                            }
                            else
                            {
#line 1538 "WindowModule.cs"
                                csharp2cuda_temp_34 = true;
                            }
#line 1538 "WindowModule.cs"
                            bool csharp2cuda_temp_35;
#line 1538 "WindowModule.cs"
                            if (!(csharp2cuda_temp_34))
                            {
#line 1541 "WindowModule.cs"
                                bool csharp2cuda_temp_36;
#line 1541 "WindowModule.cs"
                                if (((s2h) == (0.0f)))
                                {
#line 1541 "WindowModule.cs"
                                    csharp2cuda_temp_36 = (!(s2_zero));
                                }
                                else
                                {
#line 1541 "WindowModule.cs"
                                    csharp2cuda_temp_36 = false;
                                }
#line 1538 "WindowModule.cs"
                                csharp2cuda_temp_35 = csharp2cuda_temp_36;
                            }
                            else
                            {
#line 1538 "WindowModule.cs"
                                csharp2cuda_temp_35 = true;
                            }
#line 1538 "WindowModule.cs"
                            bool csharp2cuda_temp_37;
#line 1538 "WindowModule.cs"
                            if (!(csharp2cuda_temp_35))
                            {
#line 1541 "WindowModule.cs"
                                bool csharp2cuda_temp_38;
#line 1541 "WindowModule.cs"
                                if (((qh) == (0.0f)))
                                {
#line 1541 "WindowModule.cs"
                                    csharp2cuda_temp_38 = ((s1h) != (0.0f));
                                }
                                else
                                {
#line 1541 "WindowModule.cs"
                                    csharp2cuda_temp_38 = false;
                                }
#line 1538 "WindowModule.cs"
                                csharp2cuda_temp_37 = csharp2cuda_temp_38;
                            }
                            else
                            {
#line 1538 "WindowModule.cs"
                                csharp2cuda_temp_37 = true;
                            }
#line 1538 "WindowModule.cs"
                            bool csharp2cuda_temp_39;
#line 1538 "WindowModule.cs"
                            if (!(csharp2cuda_temp_37))
                            {
#line 1542 "WindowModule.cs"
                                bool csharp2cuda_temp_40;
#line 1542 "WindowModule.cs"
                                if (((moment) > (0.0f)))
                                {
#line 1542 "WindowModule.cs"
                                    csharp2cuda_temp_40 = ((moment) < (mathblocks_window_power_of_two(csharp2cuda_i32_neg(101))));
                                }
                                else
                                {
#line 1542 "WindowModule.cs"
                                    csharp2cuda_temp_40 = false;
                                }
#line 1538 "WindowModule.cs"
                                csharp2cuda_temp_39 = csharp2cuda_temp_40;
                            }
                            else
                            {
#line 1538 "WindowModule.cs"
                                csharp2cuda_temp_39 = true;
                            }
                            if (csharp2cuda_temp_39)
                            {
#line 1543 "WindowModule.cs"
#line 1543 "WindowModule.cs"
                                bool* csharp2cuda_temp_41 = &(in_range);
                                (*(csharp2cuda_temp_41) = false);
                            }
                            else
                            {
#line 1544 "WindowModule.cs"
                                if (((moment) <= (0.0f)))
                                {
#line 1545 "WindowModule.cs"
#line 1545 "WindowModule.cs"
                                    float* csharp2cuda_temp_42 = &(moment);
                                    (*(csharp2cuda_temp_42) = 0.0f);
                                }
                            }
                        }
#line 1547 "WindowModule.cs"
#line 1547 "WindowModule.cs"
                        float* csharp2cuda_temp_43 = &(value);
#line 1547 "WindowModule.cs"
                        float csharp2cuda_temp_44 = __fdiv_rn(moment, divisor);
                        (*(csharp2cuda_temp_43) = csharp2cuda_temp_44);
#line 1548 "WindowModule.cs"
                        if (deviation)
                        {
#line 1549 "WindowModule.cs"
#line 1549 "WindowModule.cs"
                            float* csharp2cuda_temp_45 = &(value);
                            (*(csharp2cuda_temp_45) = mathblocks_square_root(value));
                        }
#line 1550 "WindowModule.cs"
#line 1550 "WindowModule.cs"
                        bool* csharp2cuda_temp_46 = &(computed);
#line 1550 "WindowModule.cs"
                        bool csharp2cuda_temp_47;
#line 1550 "WindowModule.cs"
                        if (in_range)
                        {
#line 1550 "WindowModule.cs"
                            csharp2cuda_temp_47 = isfinite(value);
                        }
                        else
                        {
#line 1550 "WindowModule.cs"
                            csharp2cuda_temp_47 = false;
                        }
                        (*(csharp2cuda_temp_46) = csharp2cuda_temp_47);
                    }
                }
#line 1553 "WindowModule.cs"
                if (sibling)
                {
#line 1554 "WindowModule.cs"
#line 1554 "WindowModule.cs"
                    int* csharp2cuda_temp_48 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_48) = computed);
                }
                else
                {
#line 1556 "WindowModule.cs"
#line 1556 "WindowModule.cs"
                    float* csharp2cuda_temp_49 = &((result)[row]);
#line 1556 "WindowModule.cs"
                    float csharp2cuda_temp_50;
#line 1556 "WindowModule.cs"
                    if (computed)
                    {
#line 1556 "WindowModule.cs"
                        csharp2cuda_temp_50 = value;
                    }
                    else
                    {
#line 1556 "WindowModule.cs"
                        csharp2cuda_temp_50 = fill;
                    }
                    (*(csharp2cuda_temp_49) = csharp2cuda_temp_50);
                }
            }
            csharp2cuda_for_continue_0:
#line 1481 "WindowModule.cs"
            int* csharp2cuda_temp_3 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
        }
    }
}

#line 799 "WindowModule.cs"
__device__ bool mathblocks_window_central_moment(
    const float* values,
    const int* present,
    int count,
    int rows,
    float order_value,
    float* value)
#line 807 "WindowModule.cs"
{
#line 808 "WindowModule.cs"
    int order = 0;
#line 809 "WindowModule.cs"
#line 809 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 809 "WindowModule.cs"
    if (!(((rows) <= (0))))
    {
#line 809 "WindowModule.cs"
        int* csharp2cuda_temp_1 = &(order);
#line 809 "WindowModule.cs"
        bool csharp2cuda_temp_2 = mathblocks_nonnegative_integer(order_value, csharp2cuda_temp_1);
#line 809 "WindowModule.cs"
        csharp2cuda_temp_0 = (!(csharp2cuda_temp_2));
    }
    else
    {
#line 809 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 810 "WindowModule.cs"
        return false;
    }
#line 811 "WindowModule.cs"
    float csharp2cuda_temp_3 = mathblocks_window_present_sum(values, present, count);
#line 811 "WindowModule.cs"
    float mean = __fdiv_rn(csharp2cuda_temp_3, ((float)(rows)));
#line 812 "WindowModule.cs"
    float sum = 0.0f;
#line 813 "WindowModule.cs"
    if (((order) == (0)))
#line 814 "WindowModule.cs"
    {
#line 815 "WindowModule.cs"
        {
#line 815 "WindowModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 816 "WindowModule.cs"
#line 816 "WindowModule.cs"
                float* csharp2cuda_temp_5 = &(sum);
#line 816 "WindowModule.cs"
                float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 816 "WindowModule.cs"
                bool csharp2cuda_temp_7 = mathblocks_window_includes(present, index);
#line 816 "WindowModule.cs"
                float csharp2cuda_temp_8;
#line 816 "WindowModule.cs"
                if (csharp2cuda_temp_7)
                {
#line 816 "WindowModule.cs"
                    csharp2cuda_temp_8 = 1.0f;
                }
                else
                {
#line 816 "WindowModule.cs"
                    csharp2cuda_temp_8 = 0.0f;
                }
                (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, csharp2cuda_temp_8));
#line 815 "WindowModule.cs"
                int* csharp2cuda_temp_4 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
            }
        }
    }
    else
    {
#line 818 "WindowModule.cs"
        if (((order) == (1)))
#line 819 "WindowModule.cs"
        {
#line 820 "WindowModule.cs"
            {
#line 820 "WindowModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (count))))
                        break;
#line 821 "WindowModule.cs"
#line 821 "WindowModule.cs"
                    float* csharp2cuda_temp_10 = &(sum);
#line 821 "WindowModule.cs"
                    float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 821 "WindowModule.cs"
                    bool csharp2cuda_temp_12 = mathblocks_window_includes(present, index);
#line 821 "WindowModule.cs"
                    float csharp2cuda_temp_13;
#line 821 "WindowModule.cs"
                    if (csharp2cuda_temp_12)
                    {
#line 821 "WindowModule.cs"
                        float csharp2cuda_temp_14 = (values)[index];
#line 821 "WindowModule.cs"
                        csharp2cuda_temp_13 = __fsub_rn(csharp2cuda_temp_14, mean);
                    }
                    else
                    {
#line 821 "WindowModule.cs"
                        csharp2cuda_temp_13 = 0.0f;
                    }
                    (*(csharp2cuda_temp_10) = __fadd_rn(csharp2cuda_temp_11, csharp2cuda_temp_13));
#line 820 "WindowModule.cs"
                    int* csharp2cuda_temp_9 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
                }
            }
        }
        else
        {
#line 823 "WindowModule.cs"
            if (((order) == (2)))
#line 824 "WindowModule.cs"
            {
#line 825 "WindowModule.cs"
                {
#line 825 "WindowModule.cs"
                    int index = 0;
                    while (true)
                    {
                        if (!(((index) < (count))))
                            break;
#line 826 "WindowModule.cs"
                        {
#line 827 "WindowModule.cs"
                            float csharp2cuda_temp_16 = (values)[index];
#line 827 "WindowModule.cs"
                            float change = __fsub_rn(csharp2cuda_temp_16, mean);
#line 828 "WindowModule.cs"
#line 828 "WindowModule.cs"
                            float* csharp2cuda_temp_17 = &(sum);
#line 828 "WindowModule.cs"
                            float csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
#line 828 "WindowModule.cs"
                            bool csharp2cuda_temp_19 = mathblocks_window_includes(present, index);
#line 828 "WindowModule.cs"
                            float csharp2cuda_temp_20;
#line 828 "WindowModule.cs"
                            if (csharp2cuda_temp_19)
                            {
#line 828 "WindowModule.cs"
                                csharp2cuda_temp_20 = __fmul_rn(change, change);
                            }
                            else
                            {
#line 828 "WindowModule.cs"
                                csharp2cuda_temp_20 = 0.0f;
                            }
                            (*(csharp2cuda_temp_17) = __fadd_rn(csharp2cuda_temp_18, csharp2cuda_temp_20));
                        }
#line 825 "WindowModule.cs"
                        int* csharp2cuda_temp_15 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
                    }
                }
            }
            else
            {
#line 831 "WindowModule.cs"
                if (((order) == (3)))
#line 832 "WindowModule.cs"
                {
#line 833 "WindowModule.cs"
                    {
#line 833 "WindowModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (count))))
                                break;
#line 834 "WindowModule.cs"
                            {
#line 835 "WindowModule.cs"
                                float csharp2cuda_temp_22 = (values)[index];
#line 835 "WindowModule.cs"
                                float change = __fsub_rn(csharp2cuda_temp_22, mean);
#line 836 "WindowModule.cs"
#line 836 "WindowModule.cs"
                                float* csharp2cuda_temp_23 = &(sum);
#line 836 "WindowModule.cs"
                                float csharp2cuda_temp_24 = *(csharp2cuda_temp_23);
#line 836 "WindowModule.cs"
                                bool csharp2cuda_temp_25 = mathblocks_window_includes(present, index);
#line 836 "WindowModule.cs"
                                float csharp2cuda_temp_26;
#line 836 "WindowModule.cs"
                                if (csharp2cuda_temp_25)
                                {
#line 836 "WindowModule.cs"
                                    csharp2cuda_temp_26 = __fmul_rn(change, __fmul_rn(change, change));
                                }
                                else
                                {
#line 836 "WindowModule.cs"
                                    csharp2cuda_temp_26 = 0.0f;
                                }
                                (*(csharp2cuda_temp_23) = __fadd_rn(csharp2cuda_temp_24, csharp2cuda_temp_26));
                            }
#line 833 "WindowModule.cs"
                            int* csharp2cuda_temp_21 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
                        }
                    }
                }
                else
                {
#line 839 "WindowModule.cs"
                    if (((order) == (4)))
#line 840 "WindowModule.cs"
                    {
#line 841 "WindowModule.cs"
                        {
#line 841 "WindowModule.cs"
                            int index = 0;
                            while (true)
                            {
                                if (!(((index) < (count))))
                                    break;
#line 842 "WindowModule.cs"
                                {
#line 843 "WindowModule.cs"
                                    float csharp2cuda_temp_28 = (values)[index];
#line 843 "WindowModule.cs"
                                    float change = __fsub_rn(csharp2cuda_temp_28, mean);
#line 844 "WindowModule.cs"
                                    float square = __fmul_rn(change, change);
#line 845 "WindowModule.cs"
#line 845 "WindowModule.cs"
                                    float* csharp2cuda_temp_29 = &(sum);
#line 845 "WindowModule.cs"
                                    float csharp2cuda_temp_30 = *(csharp2cuda_temp_29);
#line 845 "WindowModule.cs"
                                    bool csharp2cuda_temp_31 = mathblocks_window_includes(present, index);
#line 845 "WindowModule.cs"
                                    float csharp2cuda_temp_32;
#line 845 "WindowModule.cs"
                                    if (csharp2cuda_temp_31)
                                    {
#line 845 "WindowModule.cs"
                                        csharp2cuda_temp_32 = __fmul_rn(square, square);
                                    }
                                    else
                                    {
#line 845 "WindowModule.cs"
                                        csharp2cuda_temp_32 = 0.0f;
                                    }
                                    (*(csharp2cuda_temp_29) = __fadd_rn(csharp2cuda_temp_30, csharp2cuda_temp_32));
                                }
#line 841 "WindowModule.cs"
                                int* csharp2cuda_temp_27 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
                            }
                        }
                    }
                    else
#line 849 "WindowModule.cs"
                    {
#line 850 "WindowModule.cs"
                        {
#line 850 "WindowModule.cs"
                            int index = 0;
                            while (true)
                            {
                                if (!(((index) < (count))))
                                    break;
#line 851 "WindowModule.cs"
                                {
#line 852 "WindowModule.cs"
#line 852 "WindowModule.cs"
                                    bool csharp2cuda_temp_34 = mathblocks_window_includes(present, index);
                                    if ((!(csharp2cuda_temp_34)))
                                    {
#line 853 "WindowModule.cs"
                                        goto csharp2cuda_for_continue_6;
                                    }
#line 854 "WindowModule.cs"
                                    float csharp2cuda_temp_35 = (values)[index];
#line 854 "WindowModule.cs"
                                    float power_base = __fsub_rn(csharp2cuda_temp_35, mean);
#line 855 "WindowModule.cs"
                                    float result = 1.0f;
#line 856 "WindowModule.cs"
                                    {
#line 856 "WindowModule.cs"
                                        int remaining = order;
                                        while (true)
                                        {
                                            if (!(((remaining) != (0))))
                                                break;
#line 857 "WindowModule.cs"
                                            {
#line 858 "WindowModule.cs"
                                                if (((csharp2cuda_i32_and(remaining, 1)) != (0)))
                                                {
#line 859 "WindowModule.cs"
#line 859 "WindowModule.cs"
                                                    float* csharp2cuda_temp_38 = &(result);
#line 859 "WindowModule.cs"
                                                    float csharp2cuda_temp_39 = *(csharp2cuda_temp_38);
                                                    (*(csharp2cuda_temp_38) = __fmul_rn(csharp2cuda_temp_39, power_base));
                                                }
#line 860 "WindowModule.cs"
                                                if (((remaining) > (1)))
                                                {
#line 861 "WindowModule.cs"
#line 861 "WindowModule.cs"
                                                    float* csharp2cuda_temp_40 = &(power_base);
#line 861 "WindowModule.cs"
                                                    float csharp2cuda_temp_41 = *(csharp2cuda_temp_40);
                                                    (*(csharp2cuda_temp_40) = __fmul_rn(csharp2cuda_temp_41, power_base));
                                                }
                                            }
#line 856 "WindowModule.cs"
                                            int* csharp2cuda_temp_36 = &(remaining);
#line 856 "WindowModule.cs"
                                            int csharp2cuda_temp_37 = *(csharp2cuda_temp_36);
                                            (*(csharp2cuda_temp_36) = csharp2cuda_i32_shr(csharp2cuda_temp_37, 1));
                                        }
                                    }
#line 863 "WindowModule.cs"
#line 863 "WindowModule.cs"
                                    float* csharp2cuda_temp_42 = &(sum);
#line 863 "WindowModule.cs"
                                    float csharp2cuda_temp_43 = *(csharp2cuda_temp_42);
                                    (*(csharp2cuda_temp_42) = __fadd_rn(csharp2cuda_temp_43, result));
                                }
                                csharp2cuda_for_continue_6:
#line 850 "WindowModule.cs"
                                int* csharp2cuda_temp_33 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_33));
                            }
                        }
                    }
                }
            }
        }
    }
#line 866 "WindowModule.cs"
#line 866 "WindowModule.cs"
    float* csharp2cuda_temp_44 = value;
#line 866 "WindowModule.cs"
    float csharp2cuda_temp_45 = __fdiv_rn(sum, ((float)(rows)));
    (*(csharp2cuda_temp_44) = csharp2cuda_temp_45);
#line 867 "WindowModule.cs"
#line 867 "WindowModule.cs"
    float csharp2cuda_temp_46 = *(value);
    return isfinite(csharp2cuda_temp_46);
}

#line 2488 "WindowModule.cs"
__device__ void mathblocks_window_clear_owned(
    const float* a,
    int first_row,
    int last_row,
    MathBlockSlot* output)
#line 2494 "WindowModule.cs"
{
#line 2495 "WindowModule.cs"
    bool finite = true;
#line 2496 "WindowModule.cs"
    {
#line 2496 "WindowModule.cs"
        int row = first_row;
        while (true)
        {
            if (!(((row) < (last_row))))
                break;
#line 2497 "WindowModule.cs"
#line 2497 "WindowModule.cs"
            bool* csharp2cuda_temp_1 = &(finite);
#line 2497 "WindowModule.cs"
            bool csharp2cuda_temp_2;
#line 2497 "WindowModule.cs"
            if (finite)
            {
#line 2497 "WindowModule.cs"
                float csharp2cuda_temp_3 = (a)[row];
#line 2497 "WindowModule.cs"
                csharp2cuda_temp_2 = isfinite(csharp2cuda_temp_3);
            }
            else
            {
#line 2497 "WindowModule.cs"
                csharp2cuda_temp_2 = false;
            }
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 2496 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 2498 "WindowModule.cs"
    if ((!(finite)))
    {
#line 2499 "WindowModule.cs"
        atomicExch(&((output)->valid), 0);
    }
}

#line 2783 "WindowModule.cs"
__device__ void mathblocks_window_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 2789 "WindowModule.cs"
{
#line 2790 "WindowModule.cs"
    mathblocks_window_run(opcode, inputs, input_count, output, threadIdx.x, blockDim.x, csharp2cuda_i32_neg(1), 0);
}

#line 235 "WindowModule.cs"
__device__ void mathblocks_window_distance_rows(
    float* x,
    float* y,
    int width,
    int first_row,
    int last_row,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    unsigned int* sums)
#line 247 "WindowModule.cs"
{
#line 248 "WindowModule.cs"
    int bits = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Bits_096528a7d237b0f9(width);
#line 249 "WindowModule.cs"
    long long csharp2cuda_temp_0_storage[14];
    long long* totals = csharp2cuda_temp_0_storage;
#line 250 "WindowModule.cs"
#line 250 "WindowModule.cs"
    long long* csharp2cuda_temp_1 = &((totals)[0]);
    (*(csharp2cuda_temp_1) = 0LL);
#line 251 "WindowModule.cs"
    {
#line 251 "WindowModule.cs"
        int end = first_row;
        while (true)
        {
            if (!(((end) < (last_row))))
                break;
#line 252 "WindowModule.cs"
            {
#line 253 "WindowModule.cs"
                bool row_valid = false;
#line 254 "WindowModule.cs"
                float value = 0.0f;
#line 255 "WindowModule.cs"
#line 255 "WindowModule.cs"
                bool csharp2cuda_temp_3;
#line 255 "WindowModule.cs"
                if (((end) >= (csharp2cuda_i32_sub(width, 1))))
                {
#line 255 "WindowModule.cs"
                    csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Row_a013e119fec906fb(x, y, end, width, bits, totals, sums);
                }
                else
                {
#line 255 "WindowModule.cs"
                    csharp2cuda_temp_3 = false;
                }
                if (csharp2cuda_temp_3)
#line 256 "WindowModule.cs"
                {
#line 257 "WindowModule.cs"
#line 257 "WindowModule.cs"
                    float* csharp2cuda_temp_4 = &(value);
#line 257 "WindowModule.cs"
                    float csharp2cuda_temp_5 = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Correlation_f417a74ee02ec46f(totals, width);
                    (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 258 "WindowModule.cs"
#line 258 "WindowModule.cs"
                    bool* csharp2cuda_temp_6 = &(row_valid);
                    (*(csharp2cuda_temp_6) = isfinite(value));
                }
#line 260 "WindowModule.cs"
                if (sibling)
                {
#line 261 "WindowModule.cs"
#line 261 "WindowModule.cs"
                    int* csharp2cuda_temp_7 = &((boolean_result)[end]);
                    (*(csharp2cuda_temp_7) = row_valid);
                }
                else
                {
#line 263 "WindowModule.cs"
#line 263 "WindowModule.cs"
                    float* csharp2cuda_temp_8 = &((result)[end]);
#line 263 "WindowModule.cs"
                    float csharp2cuda_temp_9;
#line 263 "WindowModule.cs"
                    if (row_valid)
                    {
#line 263 "WindowModule.cs"
                        csharp2cuda_temp_9 = value;
                    }
                    else
                    {
#line 263 "WindowModule.cs"
                        csharp2cuda_temp_9 = fill;
                    }
                    (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
                }
            }
#line 251 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(end);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
}

#line 1413 "WindowModule.cs"
__device__ void mathblocks_window_divide_by_integer(float h, float l, int width, float* qh, float* ql)
#line 1415 "WindowModule.cs"
{
#line 1416 "WindowModule.cs"
    float divisor = ((float)(width));
#line 1417 "WindowModule.cs"
    float high = __fdiv_rn(h, divisor);
#line 1418 "WindowModule.cs"
    float p = 0.0f;
#line 1419 "WindowModule.cs"
    float e = 0.0f;
#line 1420 "WindowModule.cs"
#line 1420 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &(p);
#line 1420 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(e);
    mathblocks_window_two_product(high, divisor, csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 1421 "WindowModule.cs"
    float low = __fdiv_rn(__fadd_rn(__fsub_rn(__fsub_rn(h, p), e), l), divisor);
#line 1422 "WindowModule.cs"
    mathblocks_window_fast_two_sum(high, low, qh, ql);
}

#line 1162 "WindowModule.cs"
__device__ void mathblocks_window_exact_add(long long* accumulator, float value, int shift, bool subtract)
#line 1164 "WindowModule.cs"
{
#line 1165 "WindowModule.cs"
    if (((value) == (0.0f)))
    {
#line 1166 "WindowModule.cs"
        return;
    }
#line 1167 "WindowModule.cs"
    int index = mathblocks_window_exact_add_to(accumulator, value, shift, subtract);
#line 1168 "WindowModule.cs"
#line 1168 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (accumulator)[56];
    if (((((long long)(index))) < (csharp2cuda_temp_0)))
    {
#line 1169 "WindowModule.cs"
#line 1169 "WindowModule.cs"
        long long* csharp2cuda_temp_1 = &((accumulator)[56]);
        (*(csharp2cuda_temp_1) = ((long long)(index)));
    }
#line 1170 "WindowModule.cs"
#line 1170 "WindowModule.cs"
    long long csharp2cuda_temp_2 = (accumulator)[57];
    if (((((long long)(csharp2cuda_i32_add(index, 1)))) > (csharp2cuda_temp_2)))
    {
#line 1171 "WindowModule.cs"
#line 1171 "WindowModule.cs"
        long long* csharp2cuda_temp_3 = &((accumulator)[57]);
        (*(csharp2cuda_temp_3) = ((long long)(csharp2cuda_i32_add(index, 1))));
    }
#line 1172 "WindowModule.cs"
#line 1172 "WindowModule.cs"
    long long* csharp2cuda_temp_4 = &((accumulator)[58]);
#line 1172 "WindowModule.cs"
    long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
    (*(csharp2cuda_temp_4) = csharp2cuda_i64_add(csharp2cuda_temp_5, 1LL));
#line 1173 "WindowModule.cs"
#line 1173 "WindowModule.cs"
    long long csharp2cuda_temp_6 = (accumulator)[58];
    if (((csharp2cuda_temp_6) == (134217728LL)))
#line 1174 "WindowModule.cs"
    {
#line 1175 "WindowModule.cs"
#line 1175 "WindowModule.cs"
        long long csharp2cuda_temp_7 = (accumulator)[56];
#line 1175 "WindowModule.cs"
        long long csharp2cuda_temp_8 = (accumulator)[57];
        mathblocks_window_exact_carry(accumulator, csharp2cuda_i32_from_bits(csharp2cuda_temp_7), csharp2cuda_i32_from_bits(csharp2cuda_temp_8));
#line 1176 "WindowModule.cs"
#line 1176 "WindowModule.cs"
        long long* csharp2cuda_temp_9 = &((accumulator)[57]);
#line 1176 "WindowModule.cs"
        long long csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
        (*(csharp2cuda_temp_9) = csharp2cuda_i64_add(csharp2cuda_temp_10, 1LL));
#line 1177 "WindowModule.cs"
#line 1177 "WindowModule.cs"
        long long* csharp2cuda_temp_11 = &((accumulator)[58]);
        (*(csharp2cuda_temp_11) = 0LL);
    }
}

#line 1205 "WindowModule.cs"
__device__ void mathblocks_window_exact_add_square(long long* accumulator, float value, bool subtract)
#line 1207 "WindowModule.cs"
{
#line 1208 "WindowModule.cs"
    if (((value) == (0.0f)))
    {
#line 1209 "WindowModule.cs"
        return;
    }
#line 1210 "WindowModule.cs"
    float magnitude = fabsf(value);
#line 1211 "WindowModule.cs"
    float scaled = value;
#line 1212 "WindowModule.cs"
    int shift = 0;
#line 1213 "WindowModule.cs"
    if (((magnitude) < (mathblocks_window_power_of_two(csharp2cuda_i32_neg(40)))))
#line 1214 "WindowModule.cs"
    {
#line 1215 "WindowModule.cs"
#line 1215 "WindowModule.cs"
        float* csharp2cuda_temp_0 = &(scaled);
        (*(csharp2cuda_temp_0) = __fmul_rn(value, mathblocks_window_power_of_two(90)));
#line 1216 "WindowModule.cs"
#line 1216 "WindowModule.cs"
        int* csharp2cuda_temp_1 = &(shift);
        (*(csharp2cuda_temp_1) = csharp2cuda_i32_neg(180));
    }
    else
    {
#line 1218 "WindowModule.cs"
        if (((magnitude) > (mathblocks_window_power_of_two(40))))
#line 1219 "WindowModule.cs"
        {
#line 1220 "WindowModule.cs"
#line 1220 "WindowModule.cs"
            float* csharp2cuda_temp_2 = &(scaled);
            (*(csharp2cuda_temp_2) = __fmul_rn(value, mathblocks_window_power_of_two(csharp2cuda_i32_neg(70))));
#line 1221 "WindowModule.cs"
#line 1221 "WindowModule.cs"
            int* csharp2cuda_temp_3 = &(shift);
            (*(csharp2cuda_temp_3) = 140);
        }
    }
#line 1223 "WindowModule.cs"
    float product = 0.0f;
#line 1224 "WindowModule.cs"
    float error = 0.0f;
#line 1225 "WindowModule.cs"
#line 1225 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(product);
#line 1225 "WindowModule.cs"
    float* csharp2cuda_temp_5 = &(error);
    mathblocks_window_two_product(scaled, scaled, csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 1226 "WindowModule.cs"
    mathblocks_window_exact_add(accumulator, product, shift, subtract);
#line 1227 "WindowModule.cs"
    mathblocks_window_exact_add(accumulator, error, shift, subtract);
}

#line 1103 "WindowModule.cs"
__device__ int mathblocks_window_exact_add_to(long long* target, float value, int shift, bool subtract)
#line 1105 "WindowModule.cs"
{
#line 1106 "WindowModule.cs"
    int bits = __float_as_int(value);
#line 1107 "WindowModule.cs"
    bool negative = ((((bits) < (0))) != (subtract));
#line 1108 "WindowModule.cs"
    int biased = csharp2cuda_i32_and(csharp2cuda_i32_shr(bits, 23), 255);
#line 1109 "WindowModule.cs"
    long long significand = ((long long)(csharp2cuda_i32_and(bits, 8388607)));
#line 1110 "WindowModule.cs"
    int exponent;
#line 1111 "WindowModule.cs"
    if (((biased) == (0)))
#line 1112 "WindowModule.cs"
    {
#line 1113 "WindowModule.cs"
#line 1113 "WindowModule.cs"
        int* csharp2cuda_temp_0 = &(exponent);
        (*(csharp2cuda_temp_0) = csharp2cuda_i32_neg(149));
    }
    else
#line 1116 "WindowModule.cs"
    {
#line 1117 "WindowModule.cs"
#line 1117 "WindowModule.cs"
        long long* csharp2cuda_temp_1 = &(significand);
#line 1117 "WindowModule.cs"
        long long csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
        (*(csharp2cuda_temp_1) = csharp2cuda_i64_or(csharp2cuda_temp_2, csharp2cuda_i64_shl(1LL, 23)));
#line 1118 "WindowModule.cs"
#line 1118 "WindowModule.cs"
        int* csharp2cuda_temp_3 = &(exponent);
        (*(csharp2cuda_temp_3) = csharp2cuda_i32_sub(biased, 150));
    }
#line 1120 "WindowModule.cs"
    int position = csharp2cuda_i32_add(csharp2cuda_i32_add(exponent, shift), 352);
#line 1121 "WindowModule.cs"
    int index = csharp2cuda_i32_shr(position, 5);
#line 1122 "WindowModule.cs"
    int offset = csharp2cuda_i32_and(position, 31);
#line 1123 "WindowModule.cs"
    long long shifted = csharp2cuda_i64_shl(significand, offset);
#line 1124 "WindowModule.cs"
    long long first = csharp2cuda_i64_and(shifted, 4294967295LL);
#line 1125 "WindowModule.cs"
    long long second = csharp2cuda_i64_shr(shifted, 32);
#line 1126 "WindowModule.cs"
    if (negative)
#line 1127 "WindowModule.cs"
    {
#line 1128 "WindowModule.cs"
#line 1128 "WindowModule.cs"
        long long* csharp2cuda_temp_4 = &((target)[index]);
#line 1128 "WindowModule.cs"
        long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
        (*(csharp2cuda_temp_4) = csharp2cuda_i64_sub(csharp2cuda_temp_5, first));
#line 1129 "WindowModule.cs"
#line 1129 "WindowModule.cs"
        long long* csharp2cuda_temp_6 = &((target)[csharp2cuda_i32_add(index, 1)]);
#line 1129 "WindowModule.cs"
        long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
        (*(csharp2cuda_temp_6) = csharp2cuda_i64_sub(csharp2cuda_temp_7, second));
    }
    else
#line 1132 "WindowModule.cs"
    {
#line 1133 "WindowModule.cs"
#line 1133 "WindowModule.cs"
        long long* csharp2cuda_temp_8 = &((target)[index]);
#line 1133 "WindowModule.cs"
        long long csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
        (*(csharp2cuda_temp_8) = csharp2cuda_i64_add(csharp2cuda_temp_9, first));
#line 1134 "WindowModule.cs"
#line 1134 "WindowModule.cs"
        long long* csharp2cuda_temp_10 = &((target)[csharp2cuda_i32_add(index, 1)]);
#line 1134 "WindowModule.cs"
        long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
        (*(csharp2cuda_temp_10) = csharp2cuda_i64_add(csharp2cuda_temp_11, second));
    }
#line 1136 "WindowModule.cs"
    return index;
}

#line 1266 "WindowModule.cs"
__device__ bool mathblocks_window_exact_any_below(const long long* value, int lowest, int position)
#line 1268 "WindowModule.cs"
{
#line 1269 "WindowModule.cs"
    int relative = csharp2cuda_i32_add(position, 352);
#line 1270 "WindowModule.cs"
    int index = csharp2cuda_i32_shr(relative, 5);
#line 1271 "WindowModule.cs"
    int offset = csharp2cuda_i32_and(relative, 31);
#line 1272 "WindowModule.cs"
#line 1272 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (value)[index];
    if (((csharp2cuda_i64_and(csharp2cuda_temp_0, csharp2cuda_i64_sub(csharp2cuda_i64_shl(1LL, offset), 1LL))) != (0LL)))
    {
#line 1273 "WindowModule.cs"
        return true;
    }
#line 1274 "WindowModule.cs"
    {
#line 1274 "WindowModule.cs"
        int chunk = lowest;
        while (true)
        {
            if (!(((chunk) < (index))))
                break;
#line 1275 "WindowModule.cs"
#line 1275 "WindowModule.cs"
            long long csharp2cuda_temp_2 = (value)[chunk];
            if (((csharp2cuda_temp_2) != (0LL)))
            {
#line 1276 "WindowModule.cs"
                return true;
            }
#line 1274 "WindowModule.cs"
            int* csharp2cuda_temp_1 = &(chunk);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 1277 "WindowModule.cs"
    return false;
}

#line 1252 "WindowModule.cs"
__device__ long long mathblocks_window_exact_bits(const long long* value, int position, int count)
#line 1254 "WindowModule.cs"
{
#line 1255 "WindowModule.cs"
    int relative = csharp2cuda_i32_add(position, 352);
#line 1256 "WindowModule.cs"
    int index = csharp2cuda_i32_shr(relative, 5);
#line 1257 "WindowModule.cs"
    int offset = csharp2cuda_i32_and(relative, 31);
#line 1258 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (value)[index];
#line 1258 "WindowModule.cs"
    long long csharp2cuda_temp_1 = (value)[csharp2cuda_i32_add(index, 1)];
#line 1258 "WindowModule.cs"
    unsigned long long word = ((((unsigned long long)(csharp2cuda_temp_0))) | (csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_temp_1)), 32)));
#line 1259 "WindowModule.cs"
    unsigned long long result = csharp2cuda_u64_shr(word, offset);
#line 1260 "WindowModule.cs"
    if (((offset) != (0)))
    {
#line 1261 "WindowModule.cs"
#line 1261 "WindowModule.cs"
        unsigned long long* csharp2cuda_temp_2 = &(result);
#line 1261 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 1261 "WindowModule.cs"
        long long csharp2cuda_temp_4 = (value)[csharp2cuda_i32_add(index, 2)];
        (*(csharp2cuda_temp_2) = ((csharp2cuda_temp_3) | (csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_temp_4)), csharp2cuda_i32_sub(64, offset)))));
    }
#line 1262 "WindowModule.cs"
    return csharp2cuda_i64_from_bits(((result) & (((csharp2cuda_u64_shl(1ull, count)) - (1ull)))));
}

#line 1141 "WindowModule.cs"
__device__ long long mathblocks_window_exact_carry(long long* target, int first, int last)
#line 1143 "WindowModule.cs"
{
#line 1144 "WindowModule.cs"
    long long carry = 0LL;
#line 1145 "WindowModule.cs"
    {
#line 1145 "WindowModule.cs"
        int index = first;
        while (true)
        {
            if (!(((index) <= (last))))
                break;
#line 1146 "WindowModule.cs"
            {
#line 1147 "WindowModule.cs"
                long long csharp2cuda_temp_1 = (target)[index];
#line 1147 "WindowModule.cs"
                long long current = csharp2cuda_i64_add(csharp2cuda_temp_1, carry);
#line 1148 "WindowModule.cs"
#line 1148 "WindowModule.cs"
                long long* csharp2cuda_temp_2 = &(carry);
                (*(csharp2cuda_temp_2) = csharp2cuda_i64_shr(current, 32));
#line 1149 "WindowModule.cs"
#line 1149 "WindowModule.cs"
                long long* csharp2cuda_temp_3 = &((target)[index]);
                (*(csharp2cuda_temp_3) = csharp2cuda_i64_and(current, 4294967295LL));
            }
#line 1145 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 1151 "WindowModule.cs"
#line 1151 "WindowModule.cs"
    long long* csharp2cuda_temp_4 = &((target)[csharp2cuda_i32_add(last, 1)]);
#line 1151 "WindowModule.cs"
    long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
    (*(csharp2cuda_temp_4) = csharp2cuda_i64_add(csharp2cuda_temp_5, carry));
#line 1152 "WindowModule.cs"
    return (target)[csharp2cuda_i32_add(last, 1)];
}

#line 1092 "WindowModule.cs"
__device__ void mathblocks_window_exact_clear(long long* accumulator)
#line 1094 "WindowModule.cs"
{
#line 1095 "WindowModule.cs"
    {
#line 1095 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (56))))
                break;
#line 1096 "WindowModule.cs"
#line 1096 "WindowModule.cs"
            long long* csharp2cuda_temp_1 = &((accumulator)[index]);
            (*(csharp2cuda_temp_1) = 0LL);
#line 1095 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 1097 "WindowModule.cs"
#line 1097 "WindowModule.cs"
    long long* csharp2cuda_temp_2 = &((accumulator)[56]);
    (*(csharp2cuda_temp_2) = 28LL);
#line 1098 "WindowModule.cs"
#line 1098 "WindowModule.cs"
    long long* csharp2cuda_temp_3 = &((accumulator)[57]);
    (*(csharp2cuda_temp_3) = csharp2cuda_i64_neg(1LL));
#line 1099 "WindowModule.cs"
#line 1099 "WindowModule.cs"
    long long* csharp2cuda_temp_4 = &((accumulator)[58]);
    (*(csharp2cuda_temp_4) = 0LL);
}

#line 1232 "WindowModule.cs"
__device__ int mathblocks_window_exact_load(long long* accumulator, bool* negative)
#line 1234 "WindowModule.cs"
{
#line 1235 "WindowModule.cs"
    long long* scratch = csharp2cuda_pointer_add(accumulator, 28);
#line 1236 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (accumulator)[56];
#line 1236 "WindowModule.cs"
    int lowest = csharp2cuda_i32_from_bits(csharp2cuda_temp_0);
#line 1237 "WindowModule.cs"
    long long csharp2cuda_temp_1 = (accumulator)[57];
#line 1237 "WindowModule.cs"
    int highest = csharp2cuda_i32_from_bits(csharp2cuda_temp_1);
#line 1238 "WindowModule.cs"
    {
#line 1238 "WindowModule.cs"
        int index = lowest;
        while (true)
        {
            if (!(((index) <= (highest))))
                break;
#line 1239 "WindowModule.cs"
#line 1239 "WindowModule.cs"
            long long* csharp2cuda_temp_3 = &((scratch)[index]);
#line 1239 "WindowModule.cs"
            long long csharp2cuda_temp_4 = (accumulator)[index];
            (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 1238 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
#line 1240 "WindowModule.cs"
    {
#line 1240 "WindowModule.cs"
        int index = csharp2cuda_i32_add(highest, 1);
        while (true)
        {
            if (!(((index) <= (csharp2cuda_i32_add(highest, 4)))))
                break;
#line 1241 "WindowModule.cs"
#line 1241 "WindowModule.cs"
            long long* csharp2cuda_temp_6 = &((scratch)[index]);
            (*(csharp2cuda_temp_6) = 0LL);
#line 1240 "WindowModule.cs"
            int* csharp2cuda_temp_5 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
        }
    }
#line 1242 "WindowModule.cs"
#line 1242 "WindowModule.cs"
    bool* csharp2cuda_temp_7 = negative;
#line 1242 "WindowModule.cs"
    long long csharp2cuda_temp_8 = mathblocks_window_exact_carry(scratch, lowest, highest);
    (*(csharp2cuda_temp_7) = ((csharp2cuda_temp_8) < (0LL)));
#line 1243 "WindowModule.cs"
    if (*(negative))
#line 1244 "WindowModule.cs"
    {
#line 1245 "WindowModule.cs"
        mathblocks_window_exact_negate(scratch, lowest, csharp2cuda_i32_add(highest, 1));
#line 1246 "WindowModule.cs"
        mathblocks_window_exact_carry(scratch, lowest, csharp2cuda_i32_add(highest, 1));
    }
#line 1248 "WindowModule.cs"
    return csharp2cuda_i32_add(highest, 1);
}

#line 1155 "WindowModule.cs"
__device__ void mathblocks_window_exact_negate(long long* target, int first, int last)
#line 1157 "WindowModule.cs"
{
#line 1158 "WindowModule.cs"
    {
#line 1158 "WindowModule.cs"
        int index = first;
        while (true)
        {
            if (!(((index) <= (last))))
                break;
#line 1159 "WindowModule.cs"
#line 1159 "WindowModule.cs"
            long long* csharp2cuda_temp_1 = &((target)[index]);
#line 1159 "WindowModule.cs"
            long long csharp2cuda_temp_2 = (target)[index];
            (*(csharp2cuda_temp_1) = csharp2cuda_i64_neg(csharp2cuda_temp_2));
#line 1158 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 1316 "WindowModule.cs"
__device__ void mathblocks_window_exact_read_pair(long long* accumulator, float* high, float* low, bool* zero)
#line 1318 "WindowModule.cs"
{
#line 1319 "WindowModule.cs"
#line 1319 "WindowModule.cs"
    float* csharp2cuda_temp_0 = high;
    (*(csharp2cuda_temp_0) = 0.0f);
#line 1320 "WindowModule.cs"
#line 1320 "WindowModule.cs"
    float* csharp2cuda_temp_1 = low;
    (*(csharp2cuda_temp_1) = 0.0f);
#line 1321 "WindowModule.cs"
#line 1321 "WindowModule.cs"
    bool* csharp2cuda_temp_2 = zero;
    (*(csharp2cuda_temp_2) = true);
#line 1322 "WindowModule.cs"
#line 1322 "WindowModule.cs"
    long long csharp2cuda_temp_3 = (accumulator)[57];
    if (((csharp2cuda_temp_3) < (0LL)))
    {
#line 1323 "WindowModule.cs"
        return;
    }
#line 1324 "WindowModule.cs"
    long long* scratch = csharp2cuda_pointer_add(accumulator, 28);
#line 1325 "WindowModule.cs"
    long long csharp2cuda_temp_4 = (accumulator)[56];
#line 1325 "WindowModule.cs"
    int lowest = csharp2cuda_i32_from_bits(csharp2cuda_temp_4);
#line 1326 "WindowModule.cs"
    bool negative = false;
#line 1327 "WindowModule.cs"
    bool* csharp2cuda_temp_5 = &(negative);
#line 1327 "WindowModule.cs"
    int top = mathblocks_window_exact_load(accumulator, csharp2cuda_temp_5);
#line 1328 "WindowModule.cs"
    {
#line 1328 "WindowModule.cs"
        int index = lowest;
        while (true)
        {
            if (!(((index) <= (top))))
                break;
#line 1329 "WindowModule.cs"
#line 1329 "WindowModule.cs"
            long long csharp2cuda_temp_7 = (scratch)[index];
            if (((csharp2cuda_temp_7) != (0LL)))
            {
#line 1330 "WindowModule.cs"
#line 1330 "WindowModule.cs"
                bool* csharp2cuda_temp_8 = zero;
                (*(csharp2cuda_temp_8) = false);
            }
#line 1328 "WindowModule.cs"
            int* csharp2cuda_temp_6 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 1331 "WindowModule.cs"
#line 1331 "WindowModule.cs"
    float* csharp2cuda_temp_9 = high;
#line 1331 "WindowModule.cs"
    float csharp2cuda_temp_10 = mathblocks_window_exact_round(scratch, lowest, top, false);
    (*(csharp2cuda_temp_9) = csharp2cuda_temp_10);
#line 1332 "WindowModule.cs"
#line 1332 "WindowModule.cs"
    float csharp2cuda_temp_11 = *(high);
    if ((!(isfinite(csharp2cuda_temp_11))))
#line 1333 "WindowModule.cs"
    {
#line 1334 "WindowModule.cs"
#line 1334 "WindowModule.cs"
        float* csharp2cuda_temp_12 = high;
#line 1334 "WindowModule.cs"
        float csharp2cuda_temp_13;
#line 1334 "WindowModule.cs"
        if (negative)
        {
#line 1334 "WindowModule.cs"
            float csharp2cuda_temp_14 = *(high);
#line 1334 "WindowModule.cs"
            csharp2cuda_temp_13 = (-(csharp2cuda_temp_14));
        }
        else
        {
#line 1334 "WindowModule.cs"
            csharp2cuda_temp_13 = *(high);
        }
        (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
#line 1335 "WindowModule.cs"
        return;
    }
#line 1337 "WindowModule.cs"
#line 1337 "WindowModule.cs"
    float csharp2cuda_temp_15 = *(high);
    mathblocks_window_exact_add_to(scratch, csharp2cuda_temp_15, 0, true);
#line 1338 "WindowModule.cs"
    long long csharp2cuda_temp_16 = mathblocks_window_exact_carry(scratch, lowest, top);
#line 1338 "WindowModule.cs"
    bool rest_negative = ((csharp2cuda_temp_16) < (0LL));
#line 1339 "WindowModule.cs"
    if (rest_negative)
#line 1340 "WindowModule.cs"
    {
#line 1341 "WindowModule.cs"
        mathblocks_window_exact_negate(scratch, lowest, csharp2cuda_i32_add(top, 1));
#line 1342 "WindowModule.cs"
        mathblocks_window_exact_carry(scratch, lowest, csharp2cuda_i32_add(top, 1));
    }
#line 1344 "WindowModule.cs"
#line 1344 "WindowModule.cs"
    float* csharp2cuda_temp_17 = low;
#line 1344 "WindowModule.cs"
    float csharp2cuda_temp_18 = mathblocks_window_exact_round(scratch, lowest, csharp2cuda_i32_add(top, 1), false);
    (*(csharp2cuda_temp_17) = csharp2cuda_temp_18);
#line 1345 "WindowModule.cs"
    if (rest_negative)
    {
#line 1346 "WindowModule.cs"
#line 1346 "WindowModule.cs"
        float* csharp2cuda_temp_19 = low;
#line 1346 "WindowModule.cs"
        float csharp2cuda_temp_20 = *(low);
        (*(csharp2cuda_temp_19) = (-(csharp2cuda_temp_20)));
    }
#line 1347 "WindowModule.cs"
    if (negative)
#line 1348 "WindowModule.cs"
    {
#line 1349 "WindowModule.cs"
#line 1349 "WindowModule.cs"
        float* csharp2cuda_temp_21 = high;
#line 1349 "WindowModule.cs"
        float csharp2cuda_temp_22 = *(high);
        (*(csharp2cuda_temp_21) = (-(csharp2cuda_temp_22)));
#line 1350 "WindowModule.cs"
#line 1350 "WindowModule.cs"
        float* csharp2cuda_temp_23 = low;
#line 1350 "WindowModule.cs"
        float csharp2cuda_temp_24 = *(low);
        (*(csharp2cuda_temp_23) = (-(csharp2cuda_temp_24)));
    }
}

#line 1357 "WindowModule.cs"
__device__ float mathblocks_window_exact_read_quotient(long long* accumulator, int divisor)
#line 1359 "WindowModule.cs"
{
#line 1360 "WindowModule.cs"
#line 1360 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (accumulator)[57];
    if (((csharp2cuda_temp_0) < (0LL)))
    {
#line 1361 "WindowModule.cs"
        return 0.0f;
    }
#line 1362 "WindowModule.cs"
    long long* scratch = csharp2cuda_pointer_add(accumulator, 28);
#line 1363 "WindowModule.cs"
    long long csharp2cuda_temp_1 = (accumulator)[56];
#line 1363 "WindowModule.cs"
    int lowest = csharp2cuda_i32_from_bits(csharp2cuda_temp_1);
#line 1364 "WindowModule.cs"
    bool negative = false;
#line 1365 "WindowModule.cs"
    bool* csharp2cuda_temp_2 = &(negative);
#line 1365 "WindowModule.cs"
    int top = mathblocks_window_exact_load(accumulator, csharp2cuda_temp_2);
#line 1366 "WindowModule.cs"
    int leading = top;
#line 1367 "WindowModule.cs"
    while (true)
    {
#line 1367 "WindowModule.cs"
        bool csharp2cuda_temp_3;
#line 1367 "WindowModule.cs"
        if (((leading) > (lowest)))
        {
#line 1367 "WindowModule.cs"
            long long csharp2cuda_temp_4 = (scratch)[leading];
#line 1367 "WindowModule.cs"
            csharp2cuda_temp_3 = ((csharp2cuda_temp_4) == (0LL));
        }
        else
        {
#line 1367 "WindowModule.cs"
            csharp2cuda_temp_3 = false;
        }
        if (!(csharp2cuda_temp_3))
            break;
#line 1368 "WindowModule.cs"
#line 1368 "WindowModule.cs"
        int* csharp2cuda_temp_5 = &(leading);
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
    }
#line 1369 "WindowModule.cs"
    int csharp2cuda_temp_6;
#line 1369 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(leading, 4)) < (lowest)))
    {
#line 1369 "WindowModule.cs"
        csharp2cuda_temp_6 = csharp2cuda_i32_sub(leading, 4);
    }
    else
    {
#line 1369 "WindowModule.cs"
        csharp2cuda_temp_6 = lowest;
    }
#line 1369 "WindowModule.cs"
    int start = csharp2cuda_temp_6;
#line 1370 "WindowModule.cs"
    if (((start) < (0)))
    {
#line 1371 "WindowModule.cs"
#line 1371 "WindowModule.cs"
        int* csharp2cuda_temp_7 = &(start);
        (*(csharp2cuda_temp_7) = 0);
    }
#line 1372 "WindowModule.cs"
    long long remainder = 0LL;
#line 1373 "WindowModule.cs"
    {
#line 1373 "WindowModule.cs"
        int index = csharp2cuda_i32_add(top, 1);
        while (true)
        {
            if (!(((index) >= (start))))
                break;
#line 1374 "WindowModule.cs"
            {
#line 1375 "WindowModule.cs"
                long long csharp2cuda_temp_9 = (scratch)[index];
#line 1375 "WindowModule.cs"
                long long current = csharp2cuda_i64_or(csharp2cuda_i64_shl(remainder, 32), csharp2cuda_temp_9);
#line 1376 "WindowModule.cs"
#line 1376 "WindowModule.cs"
                long long* csharp2cuda_temp_10 = &((scratch)[index]);
#line 1376 "WindowModule.cs"
                long long csharp2cuda_temp_11 = csharp2cuda_i64_div(current, ((long long)(divisor)));
                (*(csharp2cuda_temp_10) = csharp2cuda_temp_11);
#line 1377 "WindowModule.cs"
#line 1377 "WindowModule.cs"
                long long* csharp2cuda_temp_12 = &(remainder);
#line 1377 "WindowModule.cs"
                long long csharp2cuda_temp_13 = csharp2cuda_i64_rem(current, ((long long)(divisor)));
                (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
            }
#line 1373 "WindowModule.cs"
            int* csharp2cuda_temp_8 = &(index);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_8));
        }
    }
#line 1379 "WindowModule.cs"
    float result = mathblocks_window_exact_round(scratch, start, csharp2cuda_i32_add(top, 1), ((remainder) != (0LL)));
#line 1380 "WindowModule.cs"
    {
#line 1380 "WindowModule.cs"
        int index = start;
        while (true)
        {
            if (!(((index) < (lowest))))
                break;
#line 1381 "WindowModule.cs"
#line 1381 "WindowModule.cs"
            long long* csharp2cuda_temp_15 = &((scratch)[index]);
            (*(csharp2cuda_temp_15) = 0LL);
#line 1380 "WindowModule.cs"
            int* csharp2cuda_temp_14 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
        }
    }
#line 1382 "WindowModule.cs"
#line 1382 "WindowModule.cs"
    float csharp2cuda_temp_16;
#line 1382 "WindowModule.cs"
    if (negative)
    {
#line 1382 "WindowModule.cs"
        csharp2cuda_temp_16 = (-(result));
    }
    else
    {
#line 1382 "WindowModule.cs"
        csharp2cuda_temp_16 = result;
    }
    return csharp2cuda_temp_16;
}

#line 1282 "WindowModule.cs"
__device__ float mathblocks_window_exact_round(const long long* value, int lowest, int top, bool sticky)
#line 1284 "WindowModule.cs"
{
#line 1285 "WindowModule.cs"
    int chunk = top;
#line 1286 "WindowModule.cs"
    while (true)
    {
#line 1286 "WindowModule.cs"
        bool csharp2cuda_temp_0;
#line 1286 "WindowModule.cs"
        if (((chunk) >= (lowest)))
        {
#line 1286 "WindowModule.cs"
            long long csharp2cuda_temp_1 = (value)[chunk];
#line 1286 "WindowModule.cs"
            csharp2cuda_temp_0 = ((csharp2cuda_temp_1) == (0LL));
        }
        else
        {
#line 1286 "WindowModule.cs"
            csharp2cuda_temp_0 = false;
        }
        if (!(csharp2cuda_temp_0))
            break;
#line 1287 "WindowModule.cs"
#line 1287 "WindowModule.cs"
        int* csharp2cuda_temp_2 = &(chunk);
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_2));
    }
#line 1288 "WindowModule.cs"
    if (((chunk) < (lowest)))
    {
#line 1289 "WindowModule.cs"
        return 0.0f;
    }
#line 1290 "WindowModule.cs"
    long long csharp2cuda_temp_3 = (value)[chunk];
#line 1290 "WindowModule.cs"
    int bit = csharp2cuda_i32_sub(31, mathblocks_leading_zeros(((unsigned int)(csharp2cuda_temp_3))));
#line 1291 "WindowModule.cs"
    int most = csharp2cuda_i32_add(csharp2cuda_i32_add(csharp2cuda_i32_neg(352), csharp2cuda_i32_mul(32, chunk)), bit);
#line 1292 "WindowModule.cs"
    int csharp2cuda_temp_4;
#line 1292 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(most, 23)) < (csharp2cuda_i32_neg(149))))
    {
#line 1292 "WindowModule.cs"
        csharp2cuda_temp_4 = csharp2cuda_i32_neg(149);
    }
    else
    {
#line 1292 "WindowModule.cs"
        csharp2cuda_temp_4 = csharp2cuda_i32_sub(most, 23);
    }
#line 1292 "WindowModule.cs"
    int least = csharp2cuda_temp_4;
#line 1293 "WindowModule.cs"
    int count = csharp2cuda_i32_add(csharp2cuda_i32_sub(most, least), 1);
#line 1294 "WindowModule.cs"
    long long csharp2cuda_temp_5;
#line 1294 "WindowModule.cs"
    if (((count) > (0)))
    {
#line 1294 "WindowModule.cs"
        csharp2cuda_temp_5 = mathblocks_window_exact_bits(value, least, count);
    }
    else
    {
#line 1294 "WindowModule.cs"
        csharp2cuda_temp_5 = 0LL;
    }
#line 1294 "WindowModule.cs"
    long long significand = csharp2cuda_temp_5;
#line 1295 "WindowModule.cs"
    long long csharp2cuda_temp_6 = mathblocks_window_exact_bits(value, csharp2cuda_i32_sub(least, 1), 1);
#line 1295 "WindowModule.cs"
    bool round = ((csharp2cuda_temp_6) != (0LL));
#line 1296 "WindowModule.cs"
    bool csharp2cuda_temp_7;
#line 1296 "WindowModule.cs"
    if (!(sticky))
    {
#line 1296 "WindowModule.cs"
        csharp2cuda_temp_7 = mathblocks_window_exact_any_below(value, lowest, csharp2cuda_i32_sub(least, 1));
    }
    else
    {
#line 1296 "WindowModule.cs"
        csharp2cuda_temp_7 = true;
    }
#line 1296 "WindowModule.cs"
    bool below = csharp2cuda_temp_7;
#line 1297 "WindowModule.cs"
#line 1297 "WindowModule.cs"
    bool csharp2cuda_temp_8;
#line 1297 "WindowModule.cs"
    if (round)
    {
#line 1297 "WindowModule.cs"
        bool csharp2cuda_temp_9;
#line 1297 "WindowModule.cs"
        if (!(below))
        {
#line 1297 "WindowModule.cs"
            csharp2cuda_temp_9 = ((csharp2cuda_i64_and(significand, 1LL)) != (0LL));
        }
        else
        {
#line 1297 "WindowModule.cs"
            csharp2cuda_temp_9 = true;
        }
#line 1297 "WindowModule.cs"
        csharp2cuda_temp_8 = csharp2cuda_temp_9;
    }
    else
    {
#line 1297 "WindowModule.cs"
        csharp2cuda_temp_8 = false;
    }
    if (csharp2cuda_temp_8)
    {
#line 1298 "WindowModule.cs"
#line 1298 "WindowModule.cs"
        long long* csharp2cuda_temp_10 = &(significand);
        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_10));
    }
#line 1299 "WindowModule.cs"
    if (((significand) == (csharp2cuda_i64_shl(1LL, 24))))
#line 1300 "WindowModule.cs"
    {
#line 1301 "WindowModule.cs"
#line 1301 "WindowModule.cs"
        long long* csharp2cuda_temp_11 = &(significand);
        (*(csharp2cuda_temp_11) = csharp2cuda_i64_shl(1LL, 23));
#line 1302 "WindowModule.cs"
#line 1302 "WindowModule.cs"
        int* csharp2cuda_temp_12 = &(least);
        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
    }
#line 1304 "WindowModule.cs"
    if (((significand) >= (csharp2cuda_i64_shl(1LL, 23))))
#line 1305 "WindowModule.cs"
    {
#line 1306 "WindowModule.cs"
        int biased = csharp2cuda_i32_add(least, 150);
#line 1307 "WindowModule.cs"
        if (((biased) >= (255)))
        {
#line 1308 "WindowModule.cs"
            return __int_as_float(2139095040);
        }
#line 1309 "WindowModule.cs"
        return __int_as_float(csharp2cuda_i32_or(csharp2cuda_i32_shl(biased, 23), csharp2cuda_i32_from_bits(csharp2cuda_i64_sub(significand, csharp2cuda_i64_shl(1LL, 23)))));
    }
#line 1311 "WindowModule.cs"
    return __int_as_float(csharp2cuda_i32_from_bits(significand));
}

#line 1394 "WindowModule.cs"
__device__ void mathblocks_window_fast_two_sum(float a, float b, float* s, float* e)
#line 1396 "WindowModule.cs"
{
#line 1397 "WindowModule.cs"
#line 1397 "WindowModule.cs"
    float* csharp2cuda_temp_0 = s;
    (*(csharp2cuda_temp_0) = __fadd_rn(a, b));
#line 1398 "WindowModule.cs"
#line 1398 "WindowModule.cs"
    float* csharp2cuda_temp_1 = e;
#line 1398 "WindowModule.cs"
    float csharp2cuda_temp_2 = *(s);
    (*(csharp2cuda_temp_1) = __fsub_rn(b, __fsub_rn(csharp2cuda_temp_2, a)));
}

#line 1610 "WindowModule.cs"
__device__ void mathblocks_window_group_ranks(
    const float* group,
    int size,
    unsigned char* pool,
    int* rank,
    float* sorted,
    int lane,
    int lanes)
#line 1619 "WindowModule.cs"
{
#line 1620 "WindowModule.cs"
    int chunk = csharp2cuda_i32_div(csharp2cuda_i32_sub(csharp2cuda_i32_add(size, lanes), 1), lanes);
#line 1621 "WindowModule.cs"
    int rounds = 0;
#line 1622 "WindowModule.cs"
    {
#line 1622 "WindowModule.cs"
        long long run = ((long long)(chunk));
        while (true)
        {
            if (!(((run) < (((long long)(size))))))
                break;
#line 1623 "WindowModule.cs"
#line 1623 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(rounds);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 1622 "WindowModule.cs"
            long long* csharp2cuda_temp_0 = &(run);
#line 1622 "WindowModule.cs"
            long long csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i64_mul(csharp2cuda_temp_1, ((long long)(2))));
        }
    }
#line 1625 "WindowModule.cs"
    unsigned long long* first_array = ((unsigned long long*)(pool));
#line 1626 "WindowModule.cs"
    unsigned long long* second_array = csharp2cuda_pointer_add(first_array, size);
#line 1627 "WindowModule.cs"
    int csharp2cuda_temp_3 = csharp2cuda_i32_rem(rounds, 2);
#line 1627 "WindowModule.cs"
    unsigned long long* csharp2cuda_temp_4;
#line 1627 "WindowModule.cs"
    if (((csharp2cuda_temp_3) == (0)))
    {
#line 1627 "WindowModule.cs"
        csharp2cuda_temp_4 = second_array;
    }
    else
    {
#line 1627 "WindowModule.cs"
        csharp2cuda_temp_4 = first_array;
    }
#line 1627 "WindowModule.cs"
    unsigned long long* from = csharp2cuda_temp_4;
#line 1628 "WindowModule.cs"
    int csharp2cuda_temp_5 = csharp2cuda_i32_rem(rounds, 2);
#line 1628 "WindowModule.cs"
    unsigned long long* csharp2cuda_temp_6;
#line 1628 "WindowModule.cs"
    if (((csharp2cuda_temp_5) == (0)))
    {
#line 1628 "WindowModule.cs"
        csharp2cuda_temp_6 = first_array;
    }
    else
    {
#line 1628 "WindowModule.cs"
        csharp2cuda_temp_6 = second_array;
    }
#line 1628 "WindowModule.cs"
    unsigned long long* to = csharp2cuda_temp_6;
#line 1629 "WindowModule.cs"
    long long begin_long = csharp2cuda_i64_mul(((long long)(lane)), ((long long)(chunk)));
#line 1630 "WindowModule.cs"
    int csharp2cuda_temp_7;
#line 1630 "WindowModule.cs"
    if (((begin_long) < (((long long)(size)))))
    {
#line 1630 "WindowModule.cs"
        csharp2cuda_temp_7 = csharp2cuda_i32_from_bits(begin_long);
    }
    else
    {
#line 1630 "WindowModule.cs"
        csharp2cuda_temp_7 = size;
    }
#line 1630 "WindowModule.cs"
    int begin = csharp2cuda_temp_7;
#line 1631 "WindowModule.cs"
    int csharp2cuda_temp_8;
#line 1631 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(size, begin)) < (chunk)))
    {
#line 1631 "WindowModule.cs"
        csharp2cuda_temp_8 = size;
    }
    else
    {
#line 1631 "WindowModule.cs"
        csharp2cuda_temp_8 = csharp2cuda_i32_add(begin, chunk);
    }
#line 1631 "WindowModule.cs"
    int stop = csharp2cuda_temp_8;
#line 1632 "WindowModule.cs"
    {
#line 1632 "WindowModule.cs"
        int position = begin;
        while (true)
        {
            if (!(((position) < (stop))))
                break;
#line 1633 "WindowModule.cs"
#line 1633 "WindowModule.cs"
            unsigned long long* csharp2cuda_temp_10 = &((from)[position]);
#line 1633 "WindowModule.cs"
            float csharp2cuda_temp_11 = (group)[position];
            (*(csharp2cuda_temp_10) = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Key_506b6a19d12f414c(csharp2cuda_temp_11, position));
#line 1632 "WindowModule.cs"
            int* csharp2cuda_temp_9 = &(position);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
        }
    }
#line 1634 "WindowModule.cs"
    mathblocks_window_key_sort(csharp2cuda_pointer_add(from, begin), csharp2cuda_i32_sub(stop, begin));
#line 1635 "WindowModule.cs"
    __syncthreads();
#line 1636 "WindowModule.cs"
    {
#line 1636 "WindowModule.cs"
        long long run = ((long long)(chunk));
        while (true)
        {
            if (!(((run) < (((long long)(size))))))
                break;
#line 1637 "WindowModule.cs"
            {
#line 1638 "WindowModule.cs"
                if (((begin) < (stop)))
#line 1639 "WindowModule.cs"
                {
#line 1640 "WindowModule.cs"
                    long long csharp2cuda_temp_14 = csharp2cuda_i64_div(((long long)(begin)), csharp2cuda_i64_mul(((long long)(2)), run));
#line 1640 "WindowModule.cs"
                    long long pair = csharp2cuda_i64_mul(csharp2cuda_temp_14, csharp2cuda_i64_mul(((long long)(2)), run));
#line 1641 "WindowModule.cs"
                    long long csharp2cuda_temp_15;
#line 1641 "WindowModule.cs"
                    if (((csharp2cuda_i64_add(pair, run)) < (((long long)(size)))))
                    {
#line 1641 "WindowModule.cs"
                        csharp2cuda_temp_15 = csharp2cuda_i64_add(pair, run);
                    }
                    else
                    {
#line 1641 "WindowModule.cs"
                        csharp2cuda_temp_15 = ((long long)(size));
                    }
#line 1641 "WindowModule.cs"
                    long long middle = csharp2cuda_temp_15;
#line 1642 "WindowModule.cs"
                    long long csharp2cuda_temp_16;
#line 1642 "WindowModule.cs"
                    if (((csharp2cuda_i64_add(pair, csharp2cuda_i64_mul(((long long)(2)), run))) < (((long long)(size)))))
                    {
#line 1642 "WindowModule.cs"
                        csharp2cuda_temp_16 = csharp2cuda_i64_add(pair, csharp2cuda_i64_mul(((long long)(2)), run));
                    }
                    else
                    {
#line 1642 "WindowModule.cs"
                        csharp2cuda_temp_16 = ((long long)(size));
                    }
#line 1642 "WindowModule.cs"
                    long long pair_end = csharp2cuda_temp_16;
#line 1643 "WindowModule.cs"
                    unsigned long long* a = csharp2cuda_pointer_add(from, csharp2cuda_i32_from_bits(pair));
#line 1644 "WindowModule.cs"
                    unsigned long long* b = csharp2cuda_pointer_add(from, csharp2cuda_i32_from_bits(middle));
#line 1645 "WindowModule.cs"
                    int a_count = csharp2cuda_i32_from_bits(csharp2cuda_i64_sub(middle, pair));
#line 1646 "WindowModule.cs"
                    int b_count = csharp2cuda_i32_from_bits(csharp2cuda_i64_sub(pair_end, middle));
#line 1647 "WindowModule.cs"
                    int diagonal = csharp2cuda_i32_from_bits(csharp2cuda_i64_sub(((long long)(begin)), pair));
#line 1648 "WindowModule.cs"
                    int csharp2cuda_temp_17;
#line 1648 "WindowModule.cs"
                    if (((diagonal) > (b_count)))
                    {
#line 1648 "WindowModule.cs"
                        csharp2cuda_temp_17 = csharp2cuda_i32_sub(diagonal, b_count);
                    }
                    else
                    {
#line 1648 "WindowModule.cs"
                        csharp2cuda_temp_17 = 0;
                    }
#line 1648 "WindowModule.cs"
                    int low = csharp2cuda_temp_17;
#line 1649 "WindowModule.cs"
                    int csharp2cuda_temp_18;
#line 1649 "WindowModule.cs"
                    if (((diagonal) < (a_count)))
                    {
#line 1649 "WindowModule.cs"
                        csharp2cuda_temp_18 = diagonal;
                    }
                    else
                    {
#line 1649 "WindowModule.cs"
                        csharp2cuda_temp_18 = a_count;
                    }
#line 1649 "WindowModule.cs"
                    int high = csharp2cuda_temp_18;
#line 1650 "WindowModule.cs"
                    while (true)
                    {
                        if (!(((low) < (high))))
                            break;
#line 1651 "WindowModule.cs"
                        {
#line 1652 "WindowModule.cs"
                            int csharp2cuda_temp_19 = csharp2cuda_i32_div(csharp2cuda_i32_sub(high, low), 2);
#line 1652 "WindowModule.cs"
                            int probe = csharp2cuda_i32_add(low, csharp2cuda_temp_19);
#line 1653 "WindowModule.cs"
#line 1653 "WindowModule.cs"
                            unsigned long long csharp2cuda_temp_20 = (a)[probe];
#line 1653 "WindowModule.cs"
                            unsigned long long csharp2cuda_temp_21 = (b)[csharp2cuda_i32_sub(csharp2cuda_i32_sub(diagonal, 1), probe)];
                            if (((csharp2cuda_temp_20) < (csharp2cuda_temp_21)))
                            {
#line 1654 "WindowModule.cs"
#line 1654 "WindowModule.cs"
                                int* csharp2cuda_temp_22 = &(low);
                                (*(csharp2cuda_temp_22) = csharp2cuda_i32_add(probe, 1));
                            }
                            else
                            {
#line 1656 "WindowModule.cs"
#line 1656 "WindowModule.cs"
                                int* csharp2cuda_temp_23 = &(high);
                                (*(csharp2cuda_temp_23) = probe);
                            }
                        }
                    }
#line 1658 "WindowModule.cs"
                    int i = low;
#line 1659 "WindowModule.cs"
                    int j = csharp2cuda_i32_sub(diagonal, low);
#line 1660 "WindowModule.cs"
                    {
#line 1660 "WindowModule.cs"
                        int index = begin;
                        while (true)
                        {
                            if (!(((index) < (stop))))
                                break;
#line 1661 "WindowModule.cs"
                            {
#line 1662 "WindowModule.cs"
#line 1662 "WindowModule.cs"
                                bool csharp2cuda_temp_25;
#line 1662 "WindowModule.cs"
                                if (!(((j) >= (b_count))))
                                {
#line 1662 "WindowModule.cs"
                                    bool csharp2cuda_temp_26;
#line 1662 "WindowModule.cs"
                                    if (((i) < (a_count)))
                                    {
#line 1662 "WindowModule.cs"
                                        unsigned long long csharp2cuda_temp_27 = (a)[i];
#line 1662 "WindowModule.cs"
                                        unsigned long long csharp2cuda_temp_28 = (b)[j];
#line 1662 "WindowModule.cs"
                                        csharp2cuda_temp_26 = ((csharp2cuda_temp_27) < (csharp2cuda_temp_28));
                                    }
                                    else
                                    {
#line 1662 "WindowModule.cs"
                                        csharp2cuda_temp_26 = false;
                                    }
#line 1662 "WindowModule.cs"
                                    csharp2cuda_temp_25 = csharp2cuda_temp_26;
                                }
                                else
                                {
#line 1662 "WindowModule.cs"
                                    csharp2cuda_temp_25 = true;
                                }
                                if (csharp2cuda_temp_25)
                                {
#line 1663 "WindowModule.cs"
#line 1663 "WindowModule.cs"
                                    unsigned long long* csharp2cuda_temp_29 = &((to)[index]);
#line 1663 "WindowModule.cs"
                                    int* csharp2cuda_temp_30 = &(i);
#line 1663 "WindowModule.cs"
                                    int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 1663 "WindowModule.cs"
                                    unsigned long long csharp2cuda_temp_32 = (a)[csharp2cuda_temp_31];
                                    (*(csharp2cuda_temp_29) = csharp2cuda_temp_32);
                                }
                                else
                                {
#line 1665 "WindowModule.cs"
#line 1665 "WindowModule.cs"
                                    unsigned long long* csharp2cuda_temp_33 = &((to)[index]);
#line 1665 "WindowModule.cs"
                                    int* csharp2cuda_temp_34 = &(j);
#line 1665 "WindowModule.cs"
                                    int csharp2cuda_temp_35 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_34));
#line 1665 "WindowModule.cs"
                                    unsigned long long csharp2cuda_temp_36 = (b)[csharp2cuda_temp_35];
                                    (*(csharp2cuda_temp_33) = csharp2cuda_temp_36);
                                }
                            }
#line 1660 "WindowModule.cs"
                            int* csharp2cuda_temp_24 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
                        }
                    }
                }
#line 1668 "WindowModule.cs"
                __syncthreads();
#line 1669 "WindowModule.cs"
                unsigned long long* swap = from;
#line 1670 "WindowModule.cs"
#line 1670 "WindowModule.cs"
                unsigned long long** csharp2cuda_temp_37 = &(from);
                (*(csharp2cuda_temp_37) = to);
#line 1671 "WindowModule.cs"
#line 1671 "WindowModule.cs"
                unsigned long long** csharp2cuda_temp_38 = &(to);
                (*(csharp2cuda_temp_38) = swap);
            }
#line 1636 "WindowModule.cs"
            long long* csharp2cuda_temp_12 = &(run);
#line 1636 "WindowModule.cs"
            long long csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
            (*(csharp2cuda_temp_12) = csharp2cuda_i64_mul(csharp2cuda_temp_13, ((long long)(2))));
        }
    }
#line 1673 "WindowModule.cs"
    {
#line 1673 "WindowModule.cs"
        int index = begin;
        while (true)
        {
            if (!(((index) < (stop))))
                break;
#line 1674 "WindowModule.cs"
            {
#line 1675 "WindowModule.cs"
                unsigned long long csharp2cuda_temp_40 = (from)[index];
#line 1675 "WindowModule.cs"
                int position = csharp2cuda_i32_from_bits(((unsigned int)(csharp2cuda_temp_40)));
#line 1676 "WindowModule.cs"
#line 1676 "WindowModule.cs"
                int* csharp2cuda_temp_41 = &((rank)[position]);
                (*(csharp2cuda_temp_41) = index);
#line 1677 "WindowModule.cs"
#line 1677 "WindowModule.cs"
                float* csharp2cuda_temp_42 = &((sorted)[index]);
#line 1677 "WindowModule.cs"
                float csharp2cuda_temp_43 = (group)[position];
                (*(csharp2cuda_temp_42) = csharp2cuda_temp_43);
            }
#line 1673 "WindowModule.cs"
            int* csharp2cuda_temp_39 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_39));
        }
    }
#line 1679 "WindowModule.cs"
    __syncthreads();
}

#line 1885 "WindowModule.cs"
__device__ bool mathblocks_window_has_terms(int source)
#line 1887 "WindowModule.cs"
{
#line 1888 "WindowModule.cs"
#line 1888 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 1888 "WindowModule.cs"
    if (!(((source) == (16))))
    {
#line 1888 "WindowModule.cs"
        csharp2cuda_temp_0 = ((source) == (28));
    }
    else
    {
#line 1888 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 1888 "WindowModule.cs"
    bool csharp2cuda_temp_1;
#line 1888 "WindowModule.cs"
    if (!(csharp2cuda_temp_0))
    {
#line 1888 "WindowModule.cs"
        bool csharp2cuda_temp_2;
#line 1888 "WindowModule.cs"
        if (((source) >= (35)))
        {
#line 1888 "WindowModule.cs"
            csharp2cuda_temp_2 = ((source) <= (39));
        }
        else
        {
#line 1888 "WindowModule.cs"
            csharp2cuda_temp_2 = false;
        }
#line 1888 "WindowModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_temp_2;
    }
    else
    {
#line 1888 "WindowModule.cs"
        csharp2cuda_temp_1 = true;
    }
#line 1888 "WindowModule.cs"
    bool csharp2cuda_temp_3;
#line 1888 "WindowModule.cs"
    if (!(csharp2cuda_temp_1))
    {
#line 1888 "WindowModule.cs"
        csharp2cuda_temp_3 = ((source) == (44));
    }
    else
    {
#line 1888 "WindowModule.cs"
        csharp2cuda_temp_3 = true;
    }
    return csharp2cuda_temp_3;
}

#line 1447 "WindowModule.cs"
__device__ bool mathblocks_window_in_range(float value, float largest)
#line 1449 "WindowModule.cs"
{
#line 1450 "WindowModule.cs"
#line 1450 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 1450 "WindowModule.cs"
    if (!(((value) == (0.0f))))
    {
#line 1451 "WindowModule.cs"
        bool csharp2cuda_temp_1;
#line 1451 "WindowModule.cs"
        if (((fabsf(value)) >= (mathblocks_window_power_of_two(csharp2cuda_i32_neg(101)))))
        {
#line 1451 "WindowModule.cs"
            csharp2cuda_temp_1 = ((fabsf(value)) <= (largest));
        }
        else
        {
#line 1451 "WindowModule.cs"
            csharp2cuda_temp_1 = false;
        }
#line 1450 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
    }
    else
    {
#line 1450 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
    return csharp2cuda_temp_0;
}

#line 307 "WindowModule.cs"
__device__ bool mathblocks_window_includes(const int* present, int row)
#line 309 "WindowModule.cs"
{
#line 310 "WindowModule.cs"
#line 310 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 310 "WindowModule.cs"
    if (!(((((void*)(present))) == (((void*)(nullptr))))))
    {
#line 310 "WindowModule.cs"
        int csharp2cuda_temp_1 = (present)[row];
#line 310 "WindowModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_temp_1) != (0));
    }
    else
    {
#line 310 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
    return csharp2cuda_temp_0;
}

#line 1565 "WindowModule.cs"
__device__ bool mathblocks_window_is_order(int source)
#line 1567 "WindowModule.cs"
{
#line 1568 "WindowModule.cs"
#line 1568 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 1568 "WindowModule.cs"
    if (!(((source) == (3))))
    {
#line 1568 "WindowModule.cs"
        csharp2cuda_temp_0 = ((source) == (8));
    }
    else
    {
#line 1568 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 1568 "WindowModule.cs"
    bool csharp2cuda_temp_1;
#line 1568 "WindowModule.cs"
    if (!(csharp2cuda_temp_0))
    {
#line 1568 "WindowModule.cs"
        csharp2cuda_temp_1 = ((source) == (47));
    }
    else
    {
#line 1568 "WindowModule.cs"
        csharp2cuda_temp_1 = true;
    }
#line 1568 "WindowModule.cs"
    bool csharp2cuda_temp_2;
#line 1568 "WindowModule.cs"
    if (!(csharp2cuda_temp_1))
    {
#line 1568 "WindowModule.cs"
        csharp2cuda_temp_2 = ((source) == (48));
    }
    else
    {
#line 1568 "WindowModule.cs"
        csharp2cuda_temp_2 = true;
    }
    return csharp2cuda_temp_2;
}

#line 334 "WindowModule.cs"
__device__ bool mathblocks_window_is_reduction(int source)
#line 336 "WindowModule.cs"
{
#line 337 "WindowModule.cs"
#line 337 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 337 "WindowModule.cs"
    if (!(((source) == (5))))
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_0 = ((source) == (6));
    }
    else
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 337 "WindowModule.cs"
    bool csharp2cuda_temp_1;
#line 337 "WindowModule.cs"
    if (!(csharp2cuda_temp_0))
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_1 = ((source) == (7));
    }
    else
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_1 = true;
    }
#line 337 "WindowModule.cs"
    bool csharp2cuda_temp_2;
#line 337 "WindowModule.cs"
    if (!(csharp2cuda_temp_1))
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_2 = ((source) == (9));
    }
    else
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_2 = true;
    }
#line 337 "WindowModule.cs"
    bool csharp2cuda_temp_3;
#line 337 "WindowModule.cs"
    if (!(csharp2cuda_temp_2))
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_3 = ((source) == (10));
    }
    else
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_3 = true;
    }
#line 337 "WindowModule.cs"
    bool csharp2cuda_temp_4;
#line 337 "WindowModule.cs"
    if (!(csharp2cuda_temp_3))
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_4 = ((source) == (13));
    }
    else
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_4 = true;
    }
#line 337 "WindowModule.cs"
    bool csharp2cuda_temp_5;
#line 337 "WindowModule.cs"
    if (!(csharp2cuda_temp_4))
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_5 = ((source) == (14));
    }
    else
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_5 = true;
    }
#line 337 "WindowModule.cs"
    bool csharp2cuda_temp_6;
#line 337 "WindowModule.cs"
    if (!(csharp2cuda_temp_5))
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_6 = ((source) == (18));
    }
    else
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_6 = true;
    }
#line 337 "WindowModule.cs"
    bool csharp2cuda_temp_7;
#line 337 "WindowModule.cs"
    if (!(csharp2cuda_temp_6))
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_7 = ((source) == (19));
    }
    else
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_7 = true;
    }
#line 337 "WindowModule.cs"
    bool csharp2cuda_temp_8;
#line 337 "WindowModule.cs"
    if (!(csharp2cuda_temp_7))
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_8 = ((source) == (20));
    }
    else
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_8 = true;
    }
#line 337 "WindowModule.cs"
    bool csharp2cuda_temp_9;
#line 337 "WindowModule.cs"
    if (!(csharp2cuda_temp_8))
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_9 = ((source) == (40));
    }
    else
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_9 = true;
    }
#line 337 "WindowModule.cs"
    bool csharp2cuda_temp_10;
#line 337 "WindowModule.cs"
    if (!(csharp2cuda_temp_9))
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_10 = ((source) == (41));
    }
    else
    {
#line 337 "WindowModule.cs"
        csharp2cuda_temp_10 = true;
    }
    return csharp2cuda_temp_10;
}

#line 1572 "WindowModule.cs"
__device__ void mathblocks_window_key_sort(unsigned long long* keys, int count)
#line 1574 "WindowModule.cs"
{
#line 1575 "WindowModule.cs"
    int start = csharp2cuda_i32_div(count, 2);
#line 1576 "WindowModule.cs"
    int end = count;
#line 1577 "WindowModule.cs"
    while (true)
    {
        if (!(((end) > (1))))
            break;
#line 1578 "WindowModule.cs"
        {
#line 1579 "WindowModule.cs"
            unsigned long long moved = 0ull;
#line 1580 "WindowModule.cs"
            if (((start) > (0)))
#line 1581 "WindowModule.cs"
            {
#line 1582 "WindowModule.cs"
#line 1582 "WindowModule.cs"
                int* csharp2cuda_temp_0 = &(start);
                csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_0));
#line 1583 "WindowModule.cs"
#line 1583 "WindowModule.cs"
                unsigned long long* csharp2cuda_temp_1 = &(moved);
#line 1583 "WindowModule.cs"
                unsigned long long csharp2cuda_temp_2 = (keys)[start];
                (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
            }
            else
#line 1586 "WindowModule.cs"
            {
#line 1587 "WindowModule.cs"
#line 1587 "WindowModule.cs"
                int* csharp2cuda_temp_3 = &(end);
                csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_3));
#line 1588 "WindowModule.cs"
#line 1588 "WindowModule.cs"
                unsigned long long* csharp2cuda_temp_4 = &(moved);
#line 1588 "WindowModule.cs"
                unsigned long long csharp2cuda_temp_5 = (keys)[end];
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 1589 "WindowModule.cs"
#line 1589 "WindowModule.cs"
                unsigned long long* csharp2cuda_temp_6 = &((keys)[end]);
#line 1589 "WindowModule.cs"
                unsigned long long csharp2cuda_temp_7 = (keys)[0];
                (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
            }
#line 1591 "WindowModule.cs"
            int root = start;
#line 1592 "WindowModule.cs"
            int child = csharp2cuda_i32_add(csharp2cuda_i32_mul(2, root), 1);
#line 1593 "WindowModule.cs"
            while (true)
            {
                if (!(((child) < (end))))
                    break;
#line 1594 "WindowModule.cs"
                {
#line 1595 "WindowModule.cs"
#line 1595 "WindowModule.cs"
                    bool csharp2cuda_temp_8;
#line 1595 "WindowModule.cs"
                    if (((csharp2cuda_i32_add(child, 1)) < (end)))
                    {
#line 1595 "WindowModule.cs"
                        unsigned long long csharp2cuda_temp_9 = (keys)[csharp2cuda_i32_add(child, 1)];
#line 1595 "WindowModule.cs"
                        unsigned long long csharp2cuda_temp_10 = (keys)[child];
#line 1595 "WindowModule.cs"
                        csharp2cuda_temp_8 = ((csharp2cuda_temp_9) > (csharp2cuda_temp_10));
                    }
                    else
                    {
#line 1595 "WindowModule.cs"
                        csharp2cuda_temp_8 = false;
                    }
                    if (csharp2cuda_temp_8)
                    {
#line 1596 "WindowModule.cs"
#line 1596 "WindowModule.cs"
                        int* csharp2cuda_temp_11 = &(child);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
                    }
#line 1597 "WindowModule.cs"
#line 1597 "WindowModule.cs"
                    unsigned long long csharp2cuda_temp_12 = (keys)[child];
                    if (((csharp2cuda_temp_12) <= (moved)))
                    {
#line 1598 "WindowModule.cs"
                        break;
                    }
#line 1599 "WindowModule.cs"
#line 1599 "WindowModule.cs"
                    unsigned long long* csharp2cuda_temp_13 = &((keys)[root]);
#line 1599 "WindowModule.cs"
                    unsigned long long csharp2cuda_temp_14 = (keys)[child];
                    (*(csharp2cuda_temp_13) = csharp2cuda_temp_14);
#line 1600 "WindowModule.cs"
#line 1600 "WindowModule.cs"
                    int* csharp2cuda_temp_15 = &(root);
                    (*(csharp2cuda_temp_15) = child);
#line 1601 "WindowModule.cs"
#line 1601 "WindowModule.cs"
                    int* csharp2cuda_temp_16 = &(child);
                    (*(csharp2cuda_temp_16) = csharp2cuda_i32_add(csharp2cuda_i32_mul(2, root), 1));
                }
            }
#line 1603 "WindowModule.cs"
#line 1603 "WindowModule.cs"
            unsigned long long* csharp2cuda_temp_17 = &((keys)[root]);
            (*(csharp2cuda_temp_17) = moved);
        }
    }
}

#line 2386 "WindowModule.cs"
__device__ int mathblocks_window_masked_source(int index)
#line 2388 "WindowModule.cs"
{
#line 2389 "WindowModule.cs"
    switch (index)
    {
#line 2391 "WindowModule.cs"
        case 0:
#line 2392 "WindowModule.cs"
            return 42;
#line 2393 "WindowModule.cs"
        case 1:
#line 2394 "WindowModule.cs"
            return 41;
#line 2395 "WindowModule.cs"
        case 2:
#line 2396 "WindowModule.cs"
            return 17;
#line 2397 "WindowModule.cs"
        case 3:
#line 2398 "WindowModule.cs"
            return 50;
#line 2399 "WindowModule.cs"
        case 4:
#line 2400 "WindowModule.cs"
            return 52;
#line 2401 "WindowModule.cs"
        case 5:
#line 2402 "WindowModule.cs"
            return 19;
#line 2403 "WindowModule.cs"
        case 6:
#line 2404 "WindowModule.cs"
            return 13;
#line 2405 "WindowModule.cs"
        case 7:
#line 2406 "WindowModule.cs"
            return 31;
#line 2407 "WindowModule.cs"
        case 8:
#line 2408 "WindowModule.cs"
            return 26;
#line 2409 "WindowModule.cs"
        case 9:
#line 2410 "WindowModule.cs"
            return 43;
#line 2411 "WindowModule.cs"
        case 10:
#line 2412 "WindowModule.cs"
            return 40;
#line 2413 "WindowModule.cs"
        case 11:
#line 2414 "WindowModule.cs"
            return 27;
#line 2415 "WindowModule.cs"
        case 12:
#line 2416 "WindowModule.cs"
            return 45;
#line 2417 "WindowModule.cs"
        case 13:
#line 2418 "WindowModule.cs"
            return 11;
#line 2419 "WindowModule.cs"
        case 14:
#line 2420 "WindowModule.cs"
            return 38;
#line 2421 "WindowModule.cs"
        case 15:
#line 2422 "WindowModule.cs"
            return 32;
#line 2423 "WindowModule.cs"
        case 16:
#line 2424 "WindowModule.cs"
            return 35;
#line 2425 "WindowModule.cs"
        case 17:
#line 2426 "WindowModule.cs"
            return 39;
#line 2427 "WindowModule.cs"
        case 18:
#line 2428 "WindowModule.cs"
            return 12;
#line 2429 "WindowModule.cs"
        case 19:
#line 2430 "WindowModule.cs"
            return 46;
#line 2431 "WindowModule.cs"
        case 20:
#line 2432 "WindowModule.cs"
            return 49;
#line 2433 "WindowModule.cs"
        case 21:
#line 2434 "WindowModule.cs"
            return 33;
#line 2435 "WindowModule.cs"
        case 22:
#line 2436 "WindowModule.cs"
            return 47;
#line 2437 "WindowModule.cs"
        case 23:
#line 2438 "WindowModule.cs"
            return 48;
#line 2439 "WindowModule.cs"
        case 24:
#line 2440 "WindowModule.cs"
            return 44;
#line 2441 "WindowModule.cs"
        case 25:
#line 2442 "WindowModule.cs"
            return 0;
#line 2443 "WindowModule.cs"
        case 26:
#line 2444 "WindowModule.cs"
            return 1;
#line 2445 "WindowModule.cs"
        case 27:
#line 2446 "WindowModule.cs"
            return 16;
#line 2447 "WindowModule.cs"
        case 28:
#line 2448 "WindowModule.cs"
            return 3;
#line 2449 "WindowModule.cs"
        case 29:
#line 2450 "WindowModule.cs"
            return 8;
#line 2451 "WindowModule.cs"
        case 30:
#line 2452 "WindowModule.cs"
            return 7;
#line 2453 "WindowModule.cs"
        case 31:
#line 2454 "WindowModule.cs"
            return 5;
#line 2455 "WindowModule.cs"
        case 32:
#line 2456 "WindowModule.cs"
            return 6;
#line 2457 "WindowModule.cs"
        case 33:
#line 2458 "WindowModule.cs"
            return 9;
#line 2459 "WindowModule.cs"
        case 34:
#line 2460 "WindowModule.cs"
            return 10;
#line 2461 "WindowModule.cs"
        case 35:
#line 2462 "WindowModule.cs"
            return 18;
#line 2463 "WindowModule.cs"
        case 36:
#line 2464 "WindowModule.cs"
            return 14;
#line 2465 "WindowModule.cs"
        case 37:
#line 2466 "WindowModule.cs"
            return 20;
#line 2467 "WindowModule.cs"
        case 38:
#line 2468 "WindowModule.cs"
            return 23;
#line 2469 "WindowModule.cs"
        case 39:
#line 2470 "WindowModule.cs"
            return 24;
#line 2471 "WindowModule.cs"
        case 40:
#line 2472 "WindowModule.cs"
            return 29;
#line 2473 "WindowModule.cs"
        case 41:
#line 2474 "WindowModule.cs"
            return 28;
#line 2475 "WindowModule.cs"
        case 42:
#line 2476 "WindowModule.cs"
            return 25;
#line 2477 "WindowModule.cs"
        case 43:
#line 2478 "WindowModule.cs"
            return 36;
#line 2479 "WindowModule.cs"
        case 44:
#line 2480 "WindowModule.cs"
            return 37;
#line 2481 "WindowModule.cs"
        case 45:
#line 2482 "WindowModule.cs"
            return 51;
#line 2483 "WindowModule.cs"
        default:
#line 2484 "WindowModule.cs"
            return csharp2cuda_i32_neg(1);
    }
}

#line 489 "WindowModule.cs"
__device__ int mathblocks_window_next_present(const int* present, int index)
#line 491 "WindowModule.cs"
{
#line 492 "WindowModule.cs"
    while (true)
    {
#line 492 "WindowModule.cs"
        int csharp2cuda_temp_0 = (present)[index];
        if (!(((csharp2cuda_temp_0) == (0))))
            break;
#line 493 "WindowModule.cs"
#line 493 "WindowModule.cs"
        int* csharp2cuda_temp_1 = &(index);
        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
    }
#line 494 "WindowModule.cs"
    return index;
}

#line 1687 "WindowModule.cs"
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
    int* present,
    int missing,
    MathBlockSlot* output)
#line 1707 "WindowModule.cs"
{
#line 1708 "WindowModule.cs"
    int csharp2cuda_temp_0;
#line 1708 "WindowModule.cs"
    if (((source) == (3)))
    {
#line 1708 "WindowModule.cs"
        csharp2cuda_temp_0 = 1;
    }
    else
    {
#line 1708 "WindowModule.cs"
        int csharp2cuda_temp_1;
#line 1708 "WindowModule.cs"
        if (((source) == (8)))
        {
#line 1708 "WindowModule.cs"
            csharp2cuda_temp_1 = 2;
        }
        else
        {
#line 1708 "WindowModule.cs"
            csharp2cuda_temp_1 = 0;
        }
#line 1708 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
    }
#line 1708 "WindowModule.cs"
    int kind = csharp2cuda_temp_0;
#line 1709 "WindowModule.cs"
    bool csharp2cuda_temp_2;
#line 1709 "WindowModule.cs"
    if (!(((source) == (3))))
    {
#line 1709 "WindowModule.cs"
        csharp2cuda_temp_2 = ((source) == (8));
    }
    else
    {
#line 1709 "WindowModule.cs"
        csharp2cuda_temp_2 = true;
    }
#line 1709 "WindowModule.cs"
    bool csharp2cuda_temp_3;
#line 1709 "WindowModule.cs"
    if (!(csharp2cuda_temp_2))
    {
#line 1709 "WindowModule.cs"
        bool csharp2cuda_temp_4;
#line 1709 "WindowModule.cs"
        if (!(((probability) < (0.0f))))
        {
#line 1709 "WindowModule.cs"
            csharp2cuda_temp_4 = ((probability) > (1.0f));
        }
        else
        {
#line 1709 "WindowModule.cs"
            csharp2cuda_temp_4 = true;
        }
#line 1709 "WindowModule.cs"
        csharp2cuda_temp_3 = (!(csharp2cuda_temp_4));
    }
    else
    {
#line 1709 "WindowModule.cs"
        csharp2cuda_temp_3 = true;
    }
#line 1709 "WindowModule.cs"
    bool computable = csharp2cuda_temp_3;
#line 1710 "WindowModule.cs"
    bool csharp2cuda_temp_5;
#line 1710 "WindowModule.cs"
    if (rolling)
    {
#line 1710 "WindowModule.cs"
        csharp2cuda_temp_5 = ((probability) == (1.0f));
    }
    else
    {
#line 1710 "WindowModule.cs"
        csharp2cuda_temp_5 = false;
    }
#line 1710 "WindowModule.cs"
    bool first_maximum = csharp2cuda_temp_5;
#line 1711 "WindowModule.cs"
    int csharp2cuda_temp_6;
#line 1711 "WindowModule.cs"
    if (rolling)
    {
#line 1711 "WindowModule.cs"
        csharp2cuda_temp_6 = 0;
    }
    else
    {
#line 1711 "WindowModule.cs"
        csharp2cuda_temp_6 = csharp2cuda_i32_sub(width, 1);
    }
#line 1711 "WindowModule.cs"
    int offset = csharp2cuda_temp_6;
#line 1712 "WindowModule.cs"
    if ((!(rolling)))
#line 1713 "WindowModule.cs"
    {
#line 1714 "WindowModule.cs"
        {
#line 1714 "WindowModule.cs"
            int row = csharp2cuda_i32_add(csharp2cuda_i32_mul(block, lanes), lane);
            while (true)
            {
                if (!(((row) < (csharp2cuda_i32_sub(width, 1)))))
                    break;
#line 1715 "WindowModule.cs"
                {
#line 1716 "WindowModule.cs"
                    if (sibling)
                    {
#line 1717 "WindowModule.cs"
#line 1717 "WindowModule.cs"
                        int* csharp2cuda_temp_9 = &((boolean_result)[row]);
                        (*(csharp2cuda_temp_9) = false);
                    }
                    else
                    {
#line 1719 "WindowModule.cs"
#line 1719 "WindowModule.cs"
                        float* csharp2cuda_temp_10 = &((result)[row]);
                        (*(csharp2cuda_temp_10) = fill);
                    }
                }
#line 1714 "WindowModule.cs"
                int* csharp2cuda_temp_7 = &(row);
#line 1714 "WindowModule.cs"
                int csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
                (*(csharp2cuda_temp_7) = csharp2cuda_i32_add(csharp2cuda_temp_8, csharp2cuda_i32_mul(blocks, lanes)));
            }
        }
#line 1722 "WindowModule.cs"
#line 1722 "WindowModule.cs"
        bool csharp2cuda_temp_11;
#line 1722 "WindowModule.cs"
        if (((block) == (0)))
        {
#line 1722 "WindowModule.cs"
            csharp2cuda_temp_11 = ((lane) == (0));
        }
        else
        {
#line 1722 "WindowModule.cs"
            csharp2cuda_temp_11 = false;
        }
        if (csharp2cuda_temp_11)
        {
#line 1723 "WindowModule.cs"
            mathblocks_window_clear_owned(x, 0, csharp2cuda_i32_sub(width, 1), output);
        }
    }
#line 1725 "WindowModule.cs"
    long long group_rows = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_GroupRows_046a0de07462e6e1(((long long)(width)), ((long long)(lanes)));
#line 1726 "WindowModule.cs"
    long long ends = csharp2cuda_i64_add(csharp2cuda_i64_sub(((long long)(count)), ((long long)(width))), ((long long)(1)));
#line 1727 "WindowModule.cs"
    {
#line 1727 "WindowModule.cs"
        long long first = csharp2cuda_i64_mul(((long long)(block)), group_rows);
        while (true)
        {
            if (!(((first) < (ends))))
                break;
#line 1728 "WindowModule.cs"
            {
#line 1729 "WindowModule.cs"
                long long csharp2cuda_temp_14;
#line 1729 "WindowModule.cs"
                if (((csharp2cuda_i64_sub(ends, first)) < (group_rows)))
                {
#line 1729 "WindowModule.cs"
                    csharp2cuda_temp_14 = csharp2cuda_i64_sub(ends, first);
                }
                else
                {
#line 1729 "WindowModule.cs"
                    csharp2cuda_temp_14 = group_rows;
                }
#line 1729 "WindowModule.cs"
                int rows = csharp2cuda_i32_from_bits(csharp2cuda_temp_14);
#line 1730 "WindowModule.cs"
                int size = csharp2cuda_i32_sub(csharp2cuda_i32_add(rows, width), 1);
#line 1731 "WindowModule.cs"
                int* rank = ((int*)(pool));
#line 1732 "WindowModule.cs"
                float* sorted = ((float*)(csharp2cuda_pointer_add(pool, csharp2cuda_i32_mul(4, size))));
#line 1734 "WindowModule.cs"
                __syncthreads();
#line 1735 "WindowModule.cs"
                mathblocks_window_group_ranks(csharp2cuda_pointer_add(x, csharp2cuda_i32_from_bits(first)), size, pool, rank, sorted, lane, lanes);
#line 1736 "WindowModule.cs"
                int share = csharp2cuda_i32_div(csharp2cuda_i32_sub(csharp2cuda_i32_add(rows, lanes), 1), lanes);
#line 1737 "WindowModule.cs"
                long long begin_long = csharp2cuda_i64_mul(((long long)(lane)), ((long long)(share)));
#line 1738 "WindowModule.cs"
                if (((begin_long) >= (((long long)(rows)))))
                {
#line 1739 "WindowModule.cs"
                    goto csharp2cuda_for_continue_3;
                }
#line 1740 "WindowModule.cs"
                int begin = csharp2cuda_i32_from_bits(begin_long);
#line 1741 "WindowModule.cs"
                int csharp2cuda_temp_15;
#line 1741 "WindowModule.cs"
                if (((csharp2cuda_i32_sub(rows, begin)) < (share)))
                {
#line 1741 "WindowModule.cs"
                    csharp2cuda_temp_15 = rows;
                }
                else
                {
#line 1741 "WindowModule.cs"
                    csharp2cuda_temp_15 = csharp2cuda_i32_add(begin, share);
                }
#line 1741 "WindowModule.cs"
                int stop = csharp2cuda_temp_15;
#line 1742 "WindowModule.cs"
                unsigned char* set = csharp2cuda_pointer_add(pool, csharp2cuda_i32_from_bits(csharp2cuda_i64_add(csharp2cuda_i64_mul(8LL, ((long long)(size))), csharp2cuda_i64_mul(((long long)(lane)), cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_SetBytes_e58becfa0b562696(((long long)(size)))))));
#line 1743 "WindowModule.cs"
                unsigned long long* words = ((unsigned long long*)(set));
#line 1744 "WindowModule.cs"
                int csharp2cuda_temp_16 = csharp2cuda_i32_div(csharp2cuda_i32_add(size, 63), 64);
#line 1744 "WindowModule.cs"
                int* counts = ((int*)(csharp2cuda_pointer_add(words, csharp2cuda_temp_16)));
#line 1745 "WindowModule.cs"
                int csharp2cuda_temp_17 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountLength_5aa741d781c2c2d8(size);
#line 1745 "WindowModule.cs"
                int* cursor = csharp2cuda_pointer_add(counts, csharp2cuda_temp_17);
#line 1746 "WindowModule.cs"
                cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Clear_b4f1dffbb6be6302(words, counts, size);
#line 1749 "WindowModule.cs"
                int start = csharp2cuda_i32_from_bits(first);
#line 1750 "WindowModule.cs"
                int members = 0;
#line 1751 "WindowModule.cs"
                {
#line 1751 "WindowModule.cs"
                    int position = begin;
                    while (true)
                    {
                        if (!(((position) < (csharp2cuda_i32_sub(csharp2cuda_i32_add(begin, width), 1)))))
                            break;
#line 1752 "WindowModule.cs"
                        {
#line 1753 "WindowModule.cs"
#line 1753 "WindowModule.cs"
                            bool csharp2cuda_temp_19;
#line 1753 "WindowModule.cs"
                            if (!(((((void*)(present))) == (((void*)(nullptr))))))
                            {
#line 1753 "WindowModule.cs"
                                int csharp2cuda_temp_20 = (present)[csharp2cuda_i32_add(start, position)];
#line 1753 "WindowModule.cs"
                                csharp2cuda_temp_19 = ((csharp2cuda_temp_20) != (0));
                            }
                            else
                            {
#line 1753 "WindowModule.cs"
                                csharp2cuda_temp_19 = true;
                            }
                            if (csharp2cuda_temp_19)
#line 1754 "WindowModule.cs"
                            {
#line 1755 "WindowModule.cs"
#line 1755 "WindowModule.cs"
                                int csharp2cuda_temp_21 = (rank)[position];
                                cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Add_f9aee319a006c9b4(words, counts, size, csharp2cuda_temp_21);
#line 1756 "WindowModule.cs"
#line 1756 "WindowModule.cs"
                                int* csharp2cuda_temp_22 = &(members);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_22));
                            }
                        }
#line 1751 "WindowModule.cs"
                        int* csharp2cuda_temp_18 = &(position);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
                    }
                }
#line 1760 "WindowModule.cs"
                bool started = false;
#line 1761 "WindowModule.cs"
                {
#line 1761 "WindowModule.cs"
                    int index = begin;
                    while (true)
                    {
                        if (!(((index) < (stop))))
                            break;
#line 1762 "WindowModule.cs"
                        {
#line 1763 "WindowModule.cs"
                            bool csharp2cuda_temp_24;
#line 1763 "WindowModule.cs"
                            if (!(((((void*)(present))) == (((void*)(nullptr))))))
                            {
#line 1763 "WindowModule.cs"
                                int csharp2cuda_temp_25 = (present)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_add(start, index), width), 1)];
#line 1763 "WindowModule.cs"
                                csharp2cuda_temp_24 = ((csharp2cuda_temp_25) != (0));
                            }
                            else
                            {
#line 1763 "WindowModule.cs"
                                csharp2cuda_temp_24 = true;
                            }
#line 1763 "WindowModule.cs"
                            bool here = csharp2cuda_temp_24;
#line 1764 "WindowModule.cs"
                            if (here)
#line 1765 "WindowModule.cs"
                            {
#line 1766 "WindowModule.cs"
#line 1766 "WindowModule.cs"
                                int csharp2cuda_temp_26 = (rank)[csharp2cuda_i32_sub(csharp2cuda_i32_add(index, width), 1)];
                                cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Add_f9aee319a006c9b4(words, counts, size, csharp2cuda_temp_26);
#line 1767 "WindowModule.cs"
#line 1767 "WindowModule.cs"
                                int* csharp2cuda_temp_27 = &(members);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 1768 "WindowModule.cs"
                                if (started)
                                {
#line 1769 "WindowModule.cs"
#line 1769 "WindowModule.cs"
                                    int csharp2cuda_temp_28 = (rank)[csharp2cuda_i32_sub(csharp2cuda_i32_add(index, width), 1)];
                                    cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Track_9e85800d3700e31c(cursor, csharp2cuda_temp_28, 1);
                                }
                            }
#line 1771 "WindowModule.cs"
                            long long row = csharp2cuda_i64_add(csharp2cuda_i64_add(first, ((long long)(offset))), ((long long)(index)));
#line 1772 "WindowModule.cs"
                            bool computed = false;
#line 1773 "WindowModule.cs"
                            float value = 0.0f;
#line 1775 "WindowModule.cs"
#line 1775 "WindowModule.cs"
                            bool csharp2cuda_temp_29;
#line 1775 "WindowModule.cs"
                            if (computable)
                            {
#line 1775 "WindowModule.cs"
                                csharp2cuda_temp_29 = cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_IsAdmissible_1989fd809817ef90(here, width, members, missing);
                            }
                            else
                            {
#line 1775 "WindowModule.cs"
                                csharp2cuda_temp_29 = false;
                            }
                            if (csharp2cuda_temp_29)
#line 1776 "WindowModule.cs"
                            {
#line 1777 "WindowModule.cs"
                                if ((!(started)))
                                {
#line 1778 "WindowModule.cs"
                                    cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Start_ae1c7f13b7c0c47f(kind, words, counts, size, members, probability, cursor);
                                }
#line 1780 "WindowModule.cs"
#line 1780 "WindowModule.cs"
                                bool* csharp2cuda_temp_30 = &(started);
                                (*(csharp2cuda_temp_30) = true);
#line 1781 "WindowModule.cs"
#line 1781 "WindowModule.cs"
                                float* csharp2cuda_temp_31 = &(value);
#line 1781 "WindowModule.cs"
                                float csharp2cuda_temp_32;
#line 1781 "WindowModule.cs"
                                if (first_maximum)
                                {
#line 1781 "WindowModule.cs"
                                    csharp2cuda_temp_32 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_FirstMaximum_eff31c8c83c05e95(words, counts, size, sorted, members);
                                }
                                else
                                {
#line 1781 "WindowModule.cs"
                                    csharp2cuda_temp_32 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Value_41f7dca46d3f1b4a(kind, words, counts, size, sorted, members, probability, cursor);
                                }
                                (*(csharp2cuda_temp_31) = csharp2cuda_temp_32);
#line 1785 "WindowModule.cs"
#line 1785 "WindowModule.cs"
                                bool* csharp2cuda_temp_33 = &(computed);
                                (*(csharp2cuda_temp_33) = isfinite(value));
                            }
#line 1787 "WindowModule.cs"
                            if (rolling)
#line 1788 "WindowModule.cs"
                            {
#line 1789 "WindowModule.cs"
#line 1789 "WindowModule.cs"
                                float* csharp2cuda_temp_34 = &((result)[row]);
                                (*(csharp2cuda_temp_34) = value);
#line 1790 "WindowModule.cs"
                                if ((!(computed)))
                                {
#line 1791 "WindowModule.cs"
                                    atomicExch(&((output)->valid), 0);
                                }
                            }
                            else
                            {
#line 1793 "WindowModule.cs"
                                if (sibling)
                                {
#line 1794 "WindowModule.cs"
#line 1794 "WindowModule.cs"
                                    int* csharp2cuda_temp_35 = &((boolean_result)[row]);
                                    (*(csharp2cuda_temp_35) = computed);
                                }
                                else
                                {
#line 1796 "WindowModule.cs"
#line 1796 "WindowModule.cs"
                                    float* csharp2cuda_temp_36 = &((result)[row]);
#line 1796 "WindowModule.cs"
                                    float csharp2cuda_temp_37;
#line 1796 "WindowModule.cs"
                                    if (computed)
                                    {
#line 1796 "WindowModule.cs"
                                        csharp2cuda_temp_37 = value;
                                    }
                                    else
                                    {
#line 1796 "WindowModule.cs"
                                        csharp2cuda_temp_37 = fill;
                                    }
                                    (*(csharp2cuda_temp_36) = csharp2cuda_temp_37);
                                }
                            }
#line 1797 "WindowModule.cs"
#line 1797 "WindowModule.cs"
                            bool csharp2cuda_temp_38;
#line 1797 "WindowModule.cs"
                            if (!(((((void*)(present))) == (((void*)(nullptr))))))
                            {
#line 1797 "WindowModule.cs"
                                int csharp2cuda_temp_39 = (present)[csharp2cuda_i32_add(start, index)];
#line 1797 "WindowModule.cs"
                                csharp2cuda_temp_38 = ((csharp2cuda_temp_39) != (0));
                            }
                            else
                            {
#line 1797 "WindowModule.cs"
                                csharp2cuda_temp_38 = true;
                            }
                            if (csharp2cuda_temp_38)
#line 1798 "WindowModule.cs"
                            {
#line 1799 "WindowModule.cs"
#line 1799 "WindowModule.cs"
                                int csharp2cuda_temp_40 = (rank)[index];
                                cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Remove_ea4f08110bb8f15d(words, counts, size, csharp2cuda_temp_40);
#line 1800 "WindowModule.cs"
#line 1800 "WindowModule.cs"
                                int* csharp2cuda_temp_41 = &(members);
                                csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_41));
#line 1801 "WindowModule.cs"
                                if (started)
                                {
#line 1802 "WindowModule.cs"
#line 1802 "WindowModule.cs"
                                    int csharp2cuda_temp_42 = (rank)[index];
                                    cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Track_9e85800d3700e31c(cursor, csharp2cuda_temp_42, csharp2cuda_i32_neg(1));
                                }
                            }
                        }
#line 1761 "WindowModule.cs"
                        int* csharp2cuda_temp_23 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_23));
                    }
                }
#line 1805 "WindowModule.cs"
                if ((!(rolling)))
                {
#line 1806 "WindowModule.cs"
                    mathblocks_window_clear_owned(x, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_from_bits(first), width), 1), begin), csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_from_bits(first), width), 1), stop), output);
                }
            }
            csharp2cuda_for_continue_3:
#line 1727 "WindowModule.cs"
            long long* csharp2cuda_temp_12 = &(first);
#line 1727 "WindowModule.cs"
            long long csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
            (*(csharp2cuda_temp_12) = csharp2cuda_i64_add(csharp2cuda_temp_13, csharp2cuda_i64_mul(((long long)(blocks)), group_rows)));
        }
    }
}

#line 2059 "WindowModule.cs"
__device__ void mathblocks_window_pair_change(
    int source,
    const float* a,
    const float* b,
    int width,
    float radius,
    int first,
    int row,
    int* change,
    int* left_ties,
    int* right_ties)
#line 2071 "WindowModule.cs"
{
#line 2072 "WindowModule.cs"
    int sum = 0;
#line 2073 "WindowModule.cs"
    int ties_a = 0;
#line 2074 "WindowModule.cs"
    int ties_b = 0;
#line 2075 "WindowModule.cs"
    int csharp2cuda_temp_0;
#line 2075 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(row, first)) < (csharp2cuda_i32_sub(width, 1))))
    {
#line 2075 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_sub(row, first);
    }
    else
    {
#line 2075 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_sub(width, 1);
    }
#line 2075 "WindowModule.cs"
    int added = csharp2cuda_temp_0;
#line 2076 "WindowModule.cs"
    int leaving = csharp2cuda_i32_sub(row, width);
#line 2077 "WindowModule.cs"
    int csharp2cuda_temp_1;
#line 2077 "WindowModule.cs"
    if (((leaving) >= (first)))
    {
#line 2077 "WindowModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_sub(width, 1);
    }
    else
    {
#line 2077 "WindowModule.cs"
        csharp2cuda_temp_1 = 0;
    }
#line 2077 "WindowModule.cs"
    int removed = csharp2cuda_temp_1;
#line 2078 "WindowModule.cs"
    if (((source) == (30)))
#line 2079 "WindowModule.cs"
    {
#line 2080 "WindowModule.cs"
        float x = (a)[row];
#line 2081 "WindowModule.cs"
        {
#line 2081 "WindowModule.cs"
            int distance = 1;
            while (true)
            {
                if (!(((distance) <= (added))))
                    break;
#line 2082 "WindowModule.cs"
#line 2082 "WindowModule.cs"
                int* csharp2cuda_temp_3 = &(sum);
#line 2082 "WindowModule.cs"
                int csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 2082 "WindowModule.cs"
                float csharp2cuda_temp_5 = (a)[csharp2cuda_i32_sub(row, distance)];
#line 2082 "WindowModule.cs"
                int csharp2cuda_temp_6;
#line 2082 "WindowModule.cs"
                if (((fabsf(__fsub_rn(x, csharp2cuda_temp_5))) <= (radius)))
                {
#line 2082 "WindowModule.cs"
                    csharp2cuda_temp_6 = 1;
                }
                else
                {
#line 2082 "WindowModule.cs"
                    csharp2cuda_temp_6 = 0;
                }
                (*(csharp2cuda_temp_3) = csharp2cuda_i32_add(csharp2cuda_temp_4, csharp2cuda_temp_6));
#line 2081 "WindowModule.cs"
                int* csharp2cuda_temp_2 = &(distance);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
            }
        }
#line 2083 "WindowModule.cs"
        if (((removed) > (0)))
#line 2084 "WindowModule.cs"
        {
#line 2085 "WindowModule.cs"
            float old = (a)[leaving];
#line 2086 "WindowModule.cs"
            {
#line 2086 "WindowModule.cs"
                int distance = 1;
                while (true)
                {
                    if (!(((distance) <= (removed))))
                        break;
#line 2087 "WindowModule.cs"
#line 2087 "WindowModule.cs"
                    int* csharp2cuda_temp_8 = &(sum);
#line 2087 "WindowModule.cs"
                    int csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
#line 2087 "WindowModule.cs"
                    float csharp2cuda_temp_10 = (a)[csharp2cuda_i32_add(leaving, distance)];
#line 2087 "WindowModule.cs"
                    int csharp2cuda_temp_11;
#line 2087 "WindowModule.cs"
                    if (((fabsf(__fsub_rn(old, csharp2cuda_temp_10))) <= (radius)))
                    {
#line 2087 "WindowModule.cs"
                        csharp2cuda_temp_11 = 1;
                    }
                    else
                    {
#line 2087 "WindowModule.cs"
                        csharp2cuda_temp_11 = 0;
                    }
                    (*(csharp2cuda_temp_8) = csharp2cuda_i32_sub(csharp2cuda_temp_9, csharp2cuda_temp_11));
#line 2086 "WindowModule.cs"
                    int* csharp2cuda_temp_7 = &(distance);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
                }
            }
        }
    }
    else
#line 2091 "WindowModule.cs"
    {
#line 2092 "WindowModule.cs"
        float x = (a)[row];
#line 2093 "WindowModule.cs"
        float y = (b)[row];
#line 2094 "WindowModule.cs"
        {
#line 2094 "WindowModule.cs"
            int distance = 1;
            while (true)
            {
                if (!(((distance) <= (added))))
                    break;
#line 2095 "WindowModule.cs"
                {
#line 2096 "WindowModule.cs"
                    float other_x = (a)[csharp2cuda_i32_sub(row, distance)];
#line 2097 "WindowModule.cs"
                    float other_y = (b)[csharp2cuda_i32_sub(row, distance)];
#line 2098 "WindowModule.cs"
#line 2098 "WindowModule.cs"
                    int* csharp2cuda_temp_13 = &(sum);
#line 2098 "WindowModule.cs"
                    int csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
#line 2098 "WindowModule.cs"
                    int csharp2cuda_temp_15;
#line 2098 "WindowModule.cs"
                    if (((x) > (other_x)))
                    {
#line 2098 "WindowModule.cs"
                        csharp2cuda_temp_15 = 1;
                    }
                    else
                    {
#line 2098 "WindowModule.cs"
                        csharp2cuda_temp_15 = 0;
                    }
#line 2098 "WindowModule.cs"
                    int csharp2cuda_temp_16;
#line 2098 "WindowModule.cs"
                    if (((x) < (other_x)))
                    {
#line 2098 "WindowModule.cs"
                        csharp2cuda_temp_16 = 1;
                    }
                    else
                    {
#line 2098 "WindowModule.cs"
                        csharp2cuda_temp_16 = 0;
                    }
#line 2098 "WindowModule.cs"
                    int csharp2cuda_temp_17;
#line 2098 "WindowModule.cs"
                    if (((y) > (other_y)))
                    {
#line 2098 "WindowModule.cs"
                        csharp2cuda_temp_17 = 1;
                    }
                    else
                    {
#line 2098 "WindowModule.cs"
                        csharp2cuda_temp_17 = 0;
                    }
#line 2098 "WindowModule.cs"
                    int csharp2cuda_temp_18;
#line 2098 "WindowModule.cs"
                    if (((y) < (other_y)))
                    {
#line 2098 "WindowModule.cs"
                        csharp2cuda_temp_18 = 1;
                    }
                    else
                    {
#line 2098 "WindowModule.cs"
                        csharp2cuda_temp_18 = 0;
                    }
                    (*(csharp2cuda_temp_13) = csharp2cuda_i32_add(csharp2cuda_temp_14, csharp2cuda_i32_mul(csharp2cuda_i32_sub(csharp2cuda_temp_15, csharp2cuda_temp_16), csharp2cuda_i32_sub(csharp2cuda_temp_17, csharp2cuda_temp_18))));
#line 2099 "WindowModule.cs"
#line 2099 "WindowModule.cs"
                    int* csharp2cuda_temp_19 = &(ties_a);
#line 2099 "WindowModule.cs"
                    int csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
#line 2099 "WindowModule.cs"
                    int csharp2cuda_temp_21;
#line 2099 "WindowModule.cs"
                    if (((x) == (other_x)))
                    {
#line 2099 "WindowModule.cs"
                        csharp2cuda_temp_21 = 1;
                    }
                    else
                    {
#line 2099 "WindowModule.cs"
                        csharp2cuda_temp_21 = 0;
                    }
                    (*(csharp2cuda_temp_19) = csharp2cuda_i32_add(csharp2cuda_temp_20, csharp2cuda_temp_21));
#line 2100 "WindowModule.cs"
#line 2100 "WindowModule.cs"
                    int* csharp2cuda_temp_22 = &(ties_b);
#line 2100 "WindowModule.cs"
                    int csharp2cuda_temp_23 = *(csharp2cuda_temp_22);
#line 2100 "WindowModule.cs"
                    int csharp2cuda_temp_24;
#line 2100 "WindowModule.cs"
                    if (((y) == (other_y)))
                    {
#line 2100 "WindowModule.cs"
                        csharp2cuda_temp_24 = 1;
                    }
                    else
                    {
#line 2100 "WindowModule.cs"
                        csharp2cuda_temp_24 = 0;
                    }
                    (*(csharp2cuda_temp_22) = csharp2cuda_i32_add(csharp2cuda_temp_23, csharp2cuda_temp_24));
                }
#line 2094 "WindowModule.cs"
                int* csharp2cuda_temp_12 = &(distance);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
            }
        }
#line 2102 "WindowModule.cs"
        if (((removed) > (0)))
#line 2103 "WindowModule.cs"
        {
#line 2104 "WindowModule.cs"
            float old_x = (a)[leaving];
#line 2105 "WindowModule.cs"
            float old_y = (b)[leaving];
#line 2106 "WindowModule.cs"
            {
#line 2106 "WindowModule.cs"
                int distance = 1;
                while (true)
                {
                    if (!(((distance) <= (removed))))
                        break;
#line 2107 "WindowModule.cs"
                    {
#line 2108 "WindowModule.cs"
                        float other_x = (a)[csharp2cuda_i32_add(leaving, distance)];
#line 2109 "WindowModule.cs"
                        float other_y = (b)[csharp2cuda_i32_add(leaving, distance)];
#line 2110 "WindowModule.cs"
#line 2110 "WindowModule.cs"
                        int* csharp2cuda_temp_26 = &(sum);
#line 2110 "WindowModule.cs"
                        int csharp2cuda_temp_27 = *(csharp2cuda_temp_26);
#line 2110 "WindowModule.cs"
                        int csharp2cuda_temp_28;
#line 2110 "WindowModule.cs"
                        if (((old_x) > (other_x)))
                        {
#line 2110 "WindowModule.cs"
                            csharp2cuda_temp_28 = 1;
                        }
                        else
                        {
#line 2110 "WindowModule.cs"
                            csharp2cuda_temp_28 = 0;
                        }
#line 2110 "WindowModule.cs"
                        int csharp2cuda_temp_29;
#line 2110 "WindowModule.cs"
                        if (((old_x) < (other_x)))
                        {
#line 2110 "WindowModule.cs"
                            csharp2cuda_temp_29 = 1;
                        }
                        else
                        {
#line 2110 "WindowModule.cs"
                            csharp2cuda_temp_29 = 0;
                        }
#line 2110 "WindowModule.cs"
                        int csharp2cuda_temp_30;
#line 2110 "WindowModule.cs"
                        if (((old_y) > (other_y)))
                        {
#line 2110 "WindowModule.cs"
                            csharp2cuda_temp_30 = 1;
                        }
                        else
                        {
#line 2110 "WindowModule.cs"
                            csharp2cuda_temp_30 = 0;
                        }
#line 2110 "WindowModule.cs"
                        int csharp2cuda_temp_31;
#line 2110 "WindowModule.cs"
                        if (((old_y) < (other_y)))
                        {
#line 2110 "WindowModule.cs"
                            csharp2cuda_temp_31 = 1;
                        }
                        else
                        {
#line 2110 "WindowModule.cs"
                            csharp2cuda_temp_31 = 0;
                        }
                        (*(csharp2cuda_temp_26) = csharp2cuda_i32_sub(csharp2cuda_temp_27, csharp2cuda_i32_mul(csharp2cuda_i32_sub(csharp2cuda_temp_28, csharp2cuda_temp_29), csharp2cuda_i32_sub(csharp2cuda_temp_30, csharp2cuda_temp_31))));
#line 2111 "WindowModule.cs"
#line 2111 "WindowModule.cs"
                        int* csharp2cuda_temp_32 = &(ties_a);
#line 2111 "WindowModule.cs"
                        int csharp2cuda_temp_33 = *(csharp2cuda_temp_32);
#line 2111 "WindowModule.cs"
                        int csharp2cuda_temp_34;
#line 2111 "WindowModule.cs"
                        if (((old_x) == (other_x)))
                        {
#line 2111 "WindowModule.cs"
                            csharp2cuda_temp_34 = 1;
                        }
                        else
                        {
#line 2111 "WindowModule.cs"
                            csharp2cuda_temp_34 = 0;
                        }
                        (*(csharp2cuda_temp_32) = csharp2cuda_i32_sub(csharp2cuda_temp_33, csharp2cuda_temp_34));
#line 2112 "WindowModule.cs"
#line 2112 "WindowModule.cs"
                        int* csharp2cuda_temp_35 = &(ties_b);
#line 2112 "WindowModule.cs"
                        int csharp2cuda_temp_36 = *(csharp2cuda_temp_35);
#line 2112 "WindowModule.cs"
                        int csharp2cuda_temp_37;
#line 2112 "WindowModule.cs"
                        if (((old_y) == (other_y)))
                        {
#line 2112 "WindowModule.cs"
                            csharp2cuda_temp_37 = 1;
                        }
                        else
                        {
#line 2112 "WindowModule.cs"
                            csharp2cuda_temp_37 = 0;
                        }
                        (*(csharp2cuda_temp_35) = csharp2cuda_i32_sub(csharp2cuda_temp_36, csharp2cuda_temp_37));
                    }
#line 2106 "WindowModule.cs"
                    int* csharp2cuda_temp_25 = &(distance);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_25));
                }
            }
        }
    }
#line 2116 "WindowModule.cs"
#line 2116 "WindowModule.cs"
    int* csharp2cuda_temp_38 = change;
    (*(csharp2cuda_temp_38) = sum);
#line 2117 "WindowModule.cs"
#line 2117 "WindowModule.cs"
    int* csharp2cuda_temp_39 = left_ties;
    (*(csharp2cuda_temp_39) = ties_a);
#line 2118 "WindowModule.cs"
#line 2118 "WindowModule.cs"
    int* csharp2cuda_temp_40 = right_ties;
    (*(csharp2cuda_temp_40) = ties_b);
}

#line 2125 "WindowModule.cs"
__device__ void mathblocks_window_pair_count_rows(
    int source,
    const float* a,
    const float* b,
    int count,
    int width,
    float radius,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    float* shared_scratch,
    int thread,
    int threads,
    MathBlockSlot* output)
#line 2141 "WindowModule.cs"
{
#line 2142 "WindowModule.cs"
    int lanes = blockDim.x;
#line 2143 "WindowModule.cs"
    int lane = csharp2cuda_i32_rem(thread, lanes);
#line 2144 "WindowModule.cs"
    int block = csharp2cuda_i32_div(thread, lanes);
#line 2145 "WindowModule.cs"
    int blocks = csharp2cuda_i32_div(threads, lanes);
#line 2146 "WindowModule.cs"
    long long rows_per_block = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(count)), ((long long)(blocks))), ((long long)(1))), ((long long)(blocks)));
#line 2147 "WindowModule.cs"
    long long first_row = csharp2cuda_i64_mul(((long long)(block)), rows_per_block);
#line 2148 "WindowModule.cs"
    if (((first_row) >= (((long long)(count)))))
    {
#line 2149 "WindowModule.cs"
        return;
    }
#line 2150 "WindowModule.cs"
    long long csharp2cuda_temp_0;
#line 2150 "WindowModule.cs"
    if (((csharp2cuda_i64_sub(((long long)(count)), first_row)) < (rows_per_block)))
    {
#line 2150 "WindowModule.cs"
        csharp2cuda_temp_0 = ((long long)(count));
    }
    else
    {
#line 2150 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_i64_add(first_row, rows_per_block);
    }
#line 2150 "WindowModule.cs"
    long long last_row = csharp2cuda_temp_0;
#line 2151 "WindowModule.cs"
    int begin = csharp2cuda_i32_sub(csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_sub(width, 1));
#line 2152 "WindowModule.cs"
    if (((begin) < (0)))
    {
#line 2153 "WindowModule.cs"
#line 2153 "WindowModule.cs"
        int* csharp2cuda_temp_1 = &(begin);
        (*(csharp2cuda_temp_1) = 0);
    }
#line 2154 "WindowModule.cs"
    int csharp2cuda_temp_2;
#line 2154 "WindowModule.cs"
    if (((source) == (30)))
    {
#line 2154 "WindowModule.cs"
        csharp2cuda_temp_2 = 1;
    }
    else
    {
#line 2154 "WindowModule.cs"
        csharp2cuda_temp_2 = 3;
    }
#line 2154 "WindowModule.cs"
    int counters = csharp2cuda_temp_2;
#line 2155 "WindowModule.cs"
    long long* shared = ((long long*)(shared_scratch));
#line 2156 "WindowModule.cs"
    long long total = ((long long)(0));
#line 2157 "WindowModule.cs"
    long long total_a = ((long long)(0));
#line 2158 "WindowModule.cs"
    long long total_b = ((long long)(0));
#line 2159 "WindowModule.cs"
    long long pairs = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(width)), ((long long)(csharp2cuda_i32_sub(width, 1)))), ((long long)(2)));
#line 2160 "WindowModule.cs"
    bool finite = true;
#line 2161 "WindowModule.cs"
    {
#line 2161 "WindowModule.cs"
        int tile = begin;
        while (true)
        {
            if (!(((tile) < (csharp2cuda_i32_from_bits(last_row)))))
                break;
#line 2162 "WindowModule.cs"
            {
#line 2163 "WindowModule.cs"
                int row = csharp2cuda_i32_add(tile, lane);
#line 2164 "WindowModule.cs"
                int change = 0;
#line 2165 "WindowModule.cs"
                int change_a = 0;
#line 2166 "WindowModule.cs"
                int change_b = 0;
#line 2167 "WindowModule.cs"
                if (((row) < (csharp2cuda_i32_from_bits(last_row))))
                {
#line 2168 "WindowModule.cs"
#line 2168 "WindowModule.cs"
                    int* csharp2cuda_temp_5 = &(change);
#line 2168 "WindowModule.cs"
                    int* csharp2cuda_temp_6 = &(change_a);
#line 2168 "WindowModule.cs"
                    int* csharp2cuda_temp_7 = &(change_b);
                    mathblocks_window_pair_change(source, a, b, width, radius, begin, row, csharp2cuda_temp_5, csharp2cuda_temp_6, csharp2cuda_temp_7);
                }
#line 2169 "WindowModule.cs"
                long long* from = shared;
#line 2170 "WindowModule.cs"
                long long* to = csharp2cuda_pointer_add(shared, csharp2cuda_i32_mul(counters, lanes));
#line 2171 "WindowModule.cs"
#line 2171 "WindowModule.cs"
                long long* csharp2cuda_temp_8 = &((from)[lane]);
                (*(csharp2cuda_temp_8) = ((long long)(change)));
#line 2172 "WindowModule.cs"
                if (((counters) == (3)))
#line 2173 "WindowModule.cs"
                {
#line 2174 "WindowModule.cs"
#line 2174 "WindowModule.cs"
                    long long* csharp2cuda_temp_9 = &((from)[csharp2cuda_i32_add(lanes, lane)]);
                    (*(csharp2cuda_temp_9) = ((long long)(change_a)));
#line 2175 "WindowModule.cs"
#line 2175 "WindowModule.cs"
                    long long* csharp2cuda_temp_10 = &((from)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, lanes), lane)]);
                    (*(csharp2cuda_temp_10) = ((long long)(change_b)));
                }
#line 2177 "WindowModule.cs"
                __syncthreads();
#line 2178 "WindowModule.cs"
                {
#line 2178 "WindowModule.cs"
                    int offset = 1;
                    while (true)
                    {
                        if (!(((offset) < (lanes))))
                            break;
#line 2179 "WindowModule.cs"
                        {
#line 2180 "WindowModule.cs"
                            {
#line 2180 "WindowModule.cs"
                                int counter = 0;
                                while (true)
                                {
                                    if (!(((counter) < (counters))))
                                        break;
#line 2181 "WindowModule.cs"
                                    {
#line 2182 "WindowModule.cs"
                                        long long sum = (from)[csharp2cuda_i32_add(csharp2cuda_i32_mul(counter, lanes), lane)];
#line 2183 "WindowModule.cs"
                                        if (((lane) >= (offset)))
                                        {
#line 2184 "WindowModule.cs"
#line 2184 "WindowModule.cs"
                                            long long* csharp2cuda_temp_14 = &(sum);
#line 2184 "WindowModule.cs"
                                            long long csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
#line 2184 "WindowModule.cs"
                                            long long csharp2cuda_temp_16 = (from)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(counter, lanes), lane), offset)];
                                            (*(csharp2cuda_temp_14) = csharp2cuda_i64_add(csharp2cuda_temp_15, csharp2cuda_temp_16));
                                        }
#line 2185 "WindowModule.cs"
#line 2185 "WindowModule.cs"
                                        long long* csharp2cuda_temp_17 = &((to)[csharp2cuda_i32_add(csharp2cuda_i32_mul(counter, lanes), lane)]);
                                        (*(csharp2cuda_temp_17) = sum);
                                    }
#line 2180 "WindowModule.cs"
                                    int* csharp2cuda_temp_13 = &(counter);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
                                }
                            }
#line 2187 "WindowModule.cs"
                            __syncthreads();
#line 2188 "WindowModule.cs"
                            long long* swap = from;
#line 2189 "WindowModule.cs"
#line 2189 "WindowModule.cs"
                            long long** csharp2cuda_temp_18 = &(from);
                            (*(csharp2cuda_temp_18) = to);
#line 2190 "WindowModule.cs"
#line 2190 "WindowModule.cs"
                            long long** csharp2cuda_temp_19 = &(to);
                            (*(csharp2cuda_temp_19) = swap);
                        }
#line 2178 "WindowModule.cs"
                        int* csharp2cuda_temp_11 = &(offset);
#line 2178 "WindowModule.cs"
                        int csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
                        (*(csharp2cuda_temp_11) = csharp2cuda_i32_mul(csharp2cuda_temp_12, 2));
                    }
                }
#line 2192 "WindowModule.cs"
                long long csharp2cuda_temp_20 = (from)[lane];
#line 2192 "WindowModule.cs"
                long long here = csharp2cuda_i64_add(total, csharp2cuda_temp_20);
#line 2193 "WindowModule.cs"
                long long here_a = ((long long)(0));
#line 2194 "WindowModule.cs"
                long long here_b = ((long long)(0));
#line 2195 "WindowModule.cs"
#line 2195 "WindowModule.cs"
                long long* csharp2cuda_temp_21 = &(total);
#line 2195 "WindowModule.cs"
                long long csharp2cuda_temp_22 = *(csharp2cuda_temp_21);
#line 2195 "WindowModule.cs"
                long long csharp2cuda_temp_23 = (from)[csharp2cuda_i32_sub(lanes, 1)];
                (*(csharp2cuda_temp_21) = csharp2cuda_i64_add(csharp2cuda_temp_22, csharp2cuda_temp_23));
#line 2196 "WindowModule.cs"
                if (((counters) == (3)))
#line 2197 "WindowModule.cs"
                {
#line 2198 "WindowModule.cs"
#line 2198 "WindowModule.cs"
                    long long* csharp2cuda_temp_24 = &(here_a);
#line 2198 "WindowModule.cs"
                    long long csharp2cuda_temp_25 = (from)[csharp2cuda_i32_add(lanes, lane)];
                    (*(csharp2cuda_temp_24) = csharp2cuda_i64_add(total_a, csharp2cuda_temp_25));
#line 2199 "WindowModule.cs"
#line 2199 "WindowModule.cs"
                    long long* csharp2cuda_temp_26 = &(here_b);
#line 2199 "WindowModule.cs"
                    long long csharp2cuda_temp_27 = (from)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, lanes), lane)];
                    (*(csharp2cuda_temp_26) = csharp2cuda_i64_add(total_b, csharp2cuda_temp_27));
#line 2200 "WindowModule.cs"
#line 2200 "WindowModule.cs"
                    long long* csharp2cuda_temp_28 = &(total_a);
#line 2200 "WindowModule.cs"
                    long long csharp2cuda_temp_29 = *(csharp2cuda_temp_28);
#line 2200 "WindowModule.cs"
                    long long csharp2cuda_temp_30 = (from)[csharp2cuda_i32_sub(csharp2cuda_i32_mul(2, lanes), 1)];
                    (*(csharp2cuda_temp_28) = csharp2cuda_i64_add(csharp2cuda_temp_29, csharp2cuda_temp_30));
#line 2201 "WindowModule.cs"
#line 2201 "WindowModule.cs"
                    long long* csharp2cuda_temp_31 = &(total_b);
#line 2201 "WindowModule.cs"
                    long long csharp2cuda_temp_32 = *(csharp2cuda_temp_31);
#line 2201 "WindowModule.cs"
                    long long csharp2cuda_temp_33 = (from)[csharp2cuda_i32_sub(csharp2cuda_i32_mul(3, lanes), 1)];
                    (*(csharp2cuda_temp_31) = csharp2cuda_i64_add(csharp2cuda_temp_32, csharp2cuda_temp_33));
                }
#line 2204 "WindowModule.cs"
                __syncthreads();
#line 2205 "WindowModule.cs"
#line 2205 "WindowModule.cs"
                bool csharp2cuda_temp_34;
#line 2205 "WindowModule.cs"
                if (!(((row) < (csharp2cuda_i32_from_bits(first_row)))))
                {
#line 2205 "WindowModule.cs"
                    csharp2cuda_temp_34 = ((row) >= (csharp2cuda_i32_from_bits(last_row)));
                }
                else
                {
#line 2205 "WindowModule.cs"
                    csharp2cuda_temp_34 = true;
                }
                if (csharp2cuda_temp_34)
                {
#line 2206 "WindowModule.cs"
                    goto csharp2cuda_for_continue_2;
                }
#line 2207 "WindowModule.cs"
#line 2207 "WindowModule.cs"
                bool* csharp2cuda_temp_35 = &(finite);
#line 2207 "WindowModule.cs"
                bool csharp2cuda_temp_36;
#line 2207 "WindowModule.cs"
                if (finite)
                {
#line 2207 "WindowModule.cs"
                    float csharp2cuda_temp_37 = (a)[row];
#line 2207 "WindowModule.cs"
                    csharp2cuda_temp_36 = isfinite(csharp2cuda_temp_37);
                }
                else
                {
#line 2207 "WindowModule.cs"
                    csharp2cuda_temp_36 = false;
                }
#line 2207 "WindowModule.cs"
                bool csharp2cuda_temp_38;
#line 2207 "WindowModule.cs"
                if (csharp2cuda_temp_36)
                {
#line 2207 "WindowModule.cs"
                    bool csharp2cuda_temp_39;
#line 2207 "WindowModule.cs"
                    if (!(((((void*)(b))) == (((void*)(nullptr))))))
                    {
#line 2207 "WindowModule.cs"
                        float csharp2cuda_temp_40 = (b)[row];
#line 2207 "WindowModule.cs"
                        csharp2cuda_temp_39 = isfinite(csharp2cuda_temp_40);
                    }
                    else
                    {
#line 2207 "WindowModule.cs"
                        csharp2cuda_temp_39 = true;
                    }
#line 2207 "WindowModule.cs"
                    csharp2cuda_temp_38 = csharp2cuda_temp_39;
                }
                else
                {
#line 2207 "WindowModule.cs"
                    csharp2cuda_temp_38 = false;
                }
                (*(csharp2cuda_temp_35) = csharp2cuda_temp_38);
#line 2208 "WindowModule.cs"
                bool computed = false;
#line 2209 "WindowModule.cs"
                float value = 0.0f;
#line 2210 "WindowModule.cs"
                if (((row) >= (csharp2cuda_i32_sub(width, 1))))
#line 2211 "WindowModule.cs"
                {
#line 2212 "WindowModule.cs"
                    if (((source) == (30)))
#line 2213 "WindowModule.cs"
                    {
#line 2214 "WindowModule.cs"
#line 2214 "WindowModule.cs"
                        bool* csharp2cuda_temp_41 = &(computed);
                        (*(csharp2cuda_temp_41) = ((radius) >= (0.0f)));
#line 2215 "WindowModule.cs"
#line 2215 "WindowModule.cs"
                        float* csharp2cuda_temp_42 = &(value);
#line 2215 "WindowModule.cs"
                        float csharp2cuda_temp_43 = __fdiv_rn(((float)(csharp2cuda_i64_add(((long long)(width)), csharp2cuda_i64_mul(((long long)(2)), here)))), ((float)(csharp2cuda_i64_mul(((long long)(width)), ((long long)(width))))));
                        (*(csharp2cuda_temp_42) = csharp2cuda_temp_43);
                    }
                    else
#line 2218 "WindowModule.cs"
                    {
#line 2219 "WindowModule.cs"
#line 2219 "WindowModule.cs"
                        float* csharp2cuda_temp_44 = &(value);
#line 2219 "WindowModule.cs"
                        float csharp2cuda_temp_45 = __fdiv_rn(((float)(here)), mathblocks_square_root(__fmul_rn(((float)(csharp2cuda_i64_sub(pairs, here_b))), ((float)(csharp2cuda_i64_sub(pairs, here_a))))));
                        (*(csharp2cuda_temp_44) = csharp2cuda_temp_45);
#line 2220 "WindowModule.cs"
#line 2220 "WindowModule.cs"
                        bool* csharp2cuda_temp_46 = &(computed);
                        (*(csharp2cuda_temp_46) = isfinite(value));
                    }
                }
#line 2223 "WindowModule.cs"
                if (sibling)
                {
#line 2224 "WindowModule.cs"
#line 2224 "WindowModule.cs"
                    int* csharp2cuda_temp_47 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_47) = computed);
                }
                else
                {
#line 2226 "WindowModule.cs"
#line 2226 "WindowModule.cs"
                    float* csharp2cuda_temp_48 = &((result)[row]);
#line 2226 "WindowModule.cs"
                    float csharp2cuda_temp_49;
#line 2226 "WindowModule.cs"
                    if (computed)
                    {
#line 2226 "WindowModule.cs"
                        csharp2cuda_temp_49 = value;
                    }
                    else
                    {
#line 2226 "WindowModule.cs"
                        csharp2cuda_temp_49 = fill;
                    }
                    (*(csharp2cuda_temp_48) = csharp2cuda_temp_49);
                }
            }
            csharp2cuda_for_continue_2:
#line 2161 "WindowModule.cs"
            int* csharp2cuda_temp_3 = &(tile);
#line 2161 "WindowModule.cs"
            int csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
            (*(csharp2cuda_temp_3) = csharp2cuda_i32_add(csharp2cuda_temp_4, lanes));
        }
    }
#line 2228 "WindowModule.cs"
    if ((!(finite)))
    {
#line 2229 "WindowModule.cs"
        atomicExch(&((output)->valid), 0);
    }
}

#line 1086 "WindowModule.cs"
__device__ float mathblocks_window_power_of_two(int exponent)
#line 1088 "WindowModule.cs"
{
#line 1089 "WindowModule.cs"
    return __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_add(exponent, 127), 23));
}

#line 520 "WindowModule.cs"
__device__ float mathblocks_window_present_absolute_sum(
    const float* values,
    const int* present,
    int count)
#line 525 "WindowModule.cs"
{
#line 526 "WindowModule.cs"
    float sum = 0.0f;
#line 527 "WindowModule.cs"
    float correction = 0.0f;
#line 528 "WindowModule.cs"
    {
#line 528 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 529 "WindowModule.cs"
            {
#line 530 "WindowModule.cs"
                bool csharp2cuda_temp_1 = mathblocks_window_includes(present, index);
#line 530 "WindowModule.cs"
                float csharp2cuda_temp_2;
#line 530 "WindowModule.cs"
                if (csharp2cuda_temp_1)
                {
#line 530 "WindowModule.cs"
                    float csharp2cuda_temp_3 = (values)[index];
#line 530 "WindowModule.cs"
                    csharp2cuda_temp_2 = fabsf(csharp2cuda_temp_3);
                }
                else
                {
#line 530 "WindowModule.cs"
                    csharp2cuda_temp_2 = 0.0f;
                }
#line 530 "WindowModule.cs"
                float value = csharp2cuda_temp_2;
#line 531 "WindowModule.cs"
                float next = __fadd_rn(sum, value);
#line 532 "WindowModule.cs"
#line 532 "WindowModule.cs"
                float* csharp2cuda_temp_4 = &(correction);
#line 532 "WindowModule.cs"
                float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 532 "WindowModule.cs"
                float csharp2cuda_temp_6;
#line 532 "WindowModule.cs"
                if (((sum) >= (value)))
                {
#line 532 "WindowModule.cs"
                    csharp2cuda_temp_6 = __fadd_rn(__fsub_rn(sum, next), value);
                }
                else
                {
#line 532 "WindowModule.cs"
                    csharp2cuda_temp_6 = __fadd_rn(__fsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_4) = __fadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_6));
#line 533 "WindowModule.cs"
#line 533 "WindowModule.cs"
                float* csharp2cuda_temp_7 = &(sum);
                (*(csharp2cuda_temp_7) = next);
            }
#line 528 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 535 "WindowModule.cs"
    return __fadd_rn(sum, correction);
}

#line 600 "WindowModule.cs"
__device__ float mathblocks_window_present_autocorrelation(
    const float* values,
    const int* present,
    int count,
    int rows,
    int lag)
#line 607 "WindowModule.cs"
{
#line 608 "WindowModule.cs"
    int pairs = csharp2cuda_i32_sub(rows, lag);
#line 609 "WindowModule.cs"
    int right_start = mathblocks_window_next_present(present, 0);
#line 610 "WindowModule.cs"
    {
#line 610 "WindowModule.cs"
        int skipped = 0;
        while (true)
        {
            if (!(((skipped) < (lag))))
                break;
#line 611 "WindowModule.cs"
#line 611 "WindowModule.cs"
            int* csharp2cuda_temp_1 = &(right_start);
#line 611 "WindowModule.cs"
            int csharp2cuda_temp_2 = mathblocks_window_next_present(present, csharp2cuda_i32_add(right_start, 1));
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 610 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(skipped);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 612 "WindowModule.cs"
    int left_end = count;
#line 613 "WindowModule.cs"
    {
#line 613 "WindowModule.cs"
        int dropped = 0;
        while (true)
        {
            if (!(((dropped) < (lag))))
                break;
#line 614 "WindowModule.cs"
#line 614 "WindowModule.cs"
            int* csharp2cuda_temp_4 = &(dropped);
#line 614 "WindowModule.cs"
            int csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 614 "WindowModule.cs"
            int csharp2cuda_temp_6 = (present)[csharp2cuda_i32_sub(left_end, 1)];
#line 614 "WindowModule.cs"
            int csharp2cuda_temp_7;
#line 614 "WindowModule.cs"
            if (((csharp2cuda_temp_6) != (0)))
            {
#line 614 "WindowModule.cs"
                csharp2cuda_temp_7 = 1;
            }
            else
            {
#line 614 "WindowModule.cs"
                csharp2cuda_temp_7 = 0;
            }
            (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(csharp2cuda_temp_5, csharp2cuda_temp_7));
#line 613 "WindowModule.cs"
            int* csharp2cuda_temp_3 = &(left_end);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_3));
        }
    }
#line 615 "WindowModule.cs"
    float left_scale = mathblocks_window_present_scale(values, present, left_end, 16);
#line 616 "WindowModule.cs"
    float right_scale = mathblocks_window_present_scale(csharp2cuda_pointer_add(values, right_start), csharp2cuda_pointer_add(present, right_start), csharp2cuda_i32_sub(count, right_start), 16);
#line 617 "WindowModule.cs"
    float csharp2cuda_temp_8 = mathblocks_window_present_scaled_sum(values, present, left_end, left_scale);
#line 617 "WindowModule.cs"
    float left_mean = __fdiv_rn(csharp2cuda_temp_8, ((float)(pairs)));
#line 618 "WindowModule.cs"
    float csharp2cuda_temp_9 = mathblocks_window_present_scaled_sum(csharp2cuda_pointer_add(values, right_start), csharp2cuda_pointer_add(present, right_start), csharp2cuda_i32_sub(count, right_start), right_scale);
#line 618 "WindowModule.cs"
    float right_mean = __fdiv_rn(csharp2cuda_temp_9, ((float)(pairs)));
#line 619 "WindowModule.cs"
    float covariance = 0.0f;
#line 620 "WindowModule.cs"
    int later = right_start;
#line 621 "WindowModule.cs"
    {
#line 621 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (left_end))))
                break;
#line 622 "WindowModule.cs"
            {
#line 623 "WindowModule.cs"
#line 623 "WindowModule.cs"
                int csharp2cuda_temp_11 = (present)[index];
                if (((csharp2cuda_temp_11) != (0)))
#line 624 "WindowModule.cs"
                {
#line 625 "WindowModule.cs"
#line 625 "WindowModule.cs"
                    int* csharp2cuda_temp_12 = &(later);
#line 625 "WindowModule.cs"
                    int csharp2cuda_temp_13 = mathblocks_window_next_present(present, later);
                    (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
#line 626 "WindowModule.cs"
#line 626 "WindowModule.cs"
                    float* csharp2cuda_temp_14 = &(covariance);
#line 626 "WindowModule.cs"
                    float csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
#line 626 "WindowModule.cs"
                    float csharp2cuda_temp_16 = (values)[index];
#line 626 "WindowModule.cs"
                    float csharp2cuda_temp_17 = (values)[later];
                    (*(csharp2cuda_temp_14) = __fadd_rn(csharp2cuda_temp_15, __fmul_rn(__fsub_rn(__fmul_rn(csharp2cuda_temp_16, left_scale), left_mean), __fsub_rn(__fmul_rn(csharp2cuda_temp_17, right_scale), right_mean))));
#line 627 "WindowModule.cs"
#line 627 "WindowModule.cs"
                    int* csharp2cuda_temp_18 = &(later);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
                }
            }
#line 621 "WindowModule.cs"
            int* csharp2cuda_temp_10 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_10));
        }
    }
#line 630 "WindowModule.cs"
#line 631 "WindowModule.cs"
    float csharp2cuda_temp_19 = __fdiv_rn(covariance, ((float)(pairs)));
#line 632 "WindowModule.cs"
    float csharp2cuda_temp_20 = mathblocks_window_present_variance(values, present, left_end, pairs, left_scale, left_mean);
#line 633 "WindowModule.cs"
    float csharp2cuda_temp_21 = mathblocks_window_present_variance(csharp2cuda_pointer_add(values, right_start), csharp2cuda_pointer_add(present, right_start), csharp2cuda_i32_sub(count, right_start), pairs, right_scale, right_mean);
    return mathblocks_statistics_correlation_value(csharp2cuda_temp_19, csharp2cuda_temp_20, csharp2cuda_temp_21);
}

#line 379 "WindowModule.cs"
__device__ float mathblocks_window_present_covariance(
    const float* left,
    const float* right,
    const int* present,
    int count,
    int rows,
    float left_scale,
    float right_scale,
    float left_mean,
    float right_mean)
#line 390 "WindowModule.cs"
{
#line 391 "WindowModule.cs"
    float sum = 0.0f;
#line 392 "WindowModule.cs"
    {
#line 392 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 393 "WindowModule.cs"
#line 393 "WindowModule.cs"
            float* csharp2cuda_temp_1 = &(sum);
#line 393 "WindowModule.cs"
            float csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 393 "WindowModule.cs"
            bool csharp2cuda_temp_3 = mathblocks_window_includes(present, index);
#line 393 "WindowModule.cs"
            float csharp2cuda_temp_4;
#line 393 "WindowModule.cs"
            if (csharp2cuda_temp_3)
            {
#line 394 "WindowModule.cs"
                float csharp2cuda_temp_5 = (left)[index];
#line 394 "WindowModule.cs"
                float csharp2cuda_temp_6 = (right)[index];
#line 393 "WindowModule.cs"
                csharp2cuda_temp_4 = __fmul_rn(__fsub_rn(__fmul_rn(csharp2cuda_temp_5, left_scale), left_mean), __fsub_rn(__fmul_rn(csharp2cuda_temp_6, right_scale), right_mean));
            }
            else
            {
#line 393 "WindowModule.cs"
                csharp2cuda_temp_4 = 0.0f;
            }
            (*(csharp2cuda_temp_1) = __fadd_rn(csharp2cuda_temp_2, csharp2cuda_temp_4));
#line 392 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 396 "WindowModule.cs"
    return __fdiv_rn(sum, ((float)(rows)));
}

#line 419 "WindowModule.cs"
__device__ bool mathblocks_window_present_reduction(
    int source,
    const float* a,
    const float* b,
    const int* present,
    int count,
    int rows,
    float* value)
#line 428 "WindowModule.cs"
{
#line 429 "WindowModule.cs"
#line 429 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 429 "WindowModule.cs"
    if (!(((source) == (40))))
    {
#line 429 "WindowModule.cs"
        csharp2cuda_temp_0 = ((source) == (41));
    }
    else
    {
#line 429 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
#line 430 "WindowModule.cs"
    {
#line 431 "WindowModule.cs"
        float sum = mathblocks_window_present_sum(a, present, count);
#line 432 "WindowModule.cs"
#line 432 "WindowModule.cs"
        float* csharp2cuda_temp_1 = value;
#line 432 "WindowModule.cs"
        float csharp2cuda_temp_2;
#line 432 "WindowModule.cs"
        if (((source) == (41)))
        {
#line 432 "WindowModule.cs"
            csharp2cuda_temp_2 = __fdiv_rn(sum, ((float)(rows)));
        }
        else
        {
#line 432 "WindowModule.cs"
            csharp2cuda_temp_2 = sum;
        }
        (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
    }
    else
    {
#line 434 "WindowModule.cs"
#line 434 "WindowModule.cs"
        bool csharp2cuda_temp_3;
#line 434 "WindowModule.cs"
        if (!(((source) == (13))))
        {
#line 434 "WindowModule.cs"
            csharp2cuda_temp_3 = ((source) == (14));
        }
        else
        {
#line 434 "WindowModule.cs"
            csharp2cuda_temp_3 = true;
        }
#line 434 "WindowModule.cs"
        bool csharp2cuda_temp_4;
#line 434 "WindowModule.cs"
        if (!(csharp2cuda_temp_3))
        {
#line 434 "WindowModule.cs"
            csharp2cuda_temp_4 = ((source) == (19));
        }
        else
        {
#line 434 "WindowModule.cs"
            csharp2cuda_temp_4 = true;
        }
#line 434 "WindowModule.cs"
        bool csharp2cuda_temp_5;
#line 434 "WindowModule.cs"
        if (!(csharp2cuda_temp_4))
        {
#line 434 "WindowModule.cs"
            csharp2cuda_temp_5 = ((source) == (20));
        }
        else
        {
#line 434 "WindowModule.cs"
            csharp2cuda_temp_5 = true;
        }
        if (csharp2cuda_temp_5)
#line 435 "WindowModule.cs"
        {
#line 436 "WindowModule.cs"
            float scale = mathblocks_window_present_scale(a, present, count, 16);
#line 437 "WindowModule.cs"
            float csharp2cuda_temp_6 = mathblocks_window_present_scaled_sum(a, present, count, scale);
#line 437 "WindowModule.cs"
            float mean = __fdiv_rn(csharp2cuda_temp_6, ((float)(rows)));
#line 438 "WindowModule.cs"
            float variance = mathblocks_window_present_variance(a, present, count, rows, scale, mean);
#line 439 "WindowModule.cs"
#line 439 "WindowModule.cs"
            bool csharp2cuda_temp_7;
#line 439 "WindowModule.cs"
            if (!(((source) == (19))))
            {
#line 439 "WindowModule.cs"
                csharp2cuda_temp_7 = ((source) == (20));
            }
            else
            {
#line 439 "WindowModule.cs"
                csharp2cuda_temp_7 = true;
            }
            if (csharp2cuda_temp_7)
            {
#line 440 "WindowModule.cs"
#line 440 "WindowModule.cs"
                float* csharp2cuda_temp_8 = &(variance);
#line 440 "WindowModule.cs"
                float csharp2cuda_temp_9 = __fdiv_rn(__fmul_rn(variance, ((float)(rows))), __fsub_rn(((float)(rows)), 1.0f));
                (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
            }
#line 441 "WindowModule.cs"
#line 441 "WindowModule.cs"
            float* csharp2cuda_temp_10 = value;
#line 441 "WindowModule.cs"
            bool csharp2cuda_temp_11;
#line 441 "WindowModule.cs"
            if (!(((source) == (13))))
            {
#line 441 "WindowModule.cs"
                csharp2cuda_temp_11 = ((source) == (19));
            }
            else
            {
#line 441 "WindowModule.cs"
                csharp2cuda_temp_11 = true;
            }
#line 441 "WindowModule.cs"
            float csharp2cuda_temp_12;
#line 441 "WindowModule.cs"
            if (csharp2cuda_temp_11)
            {
#line 441 "WindowModule.cs"
                csharp2cuda_temp_12 = __fdiv_rn(mathblocks_square_root(variance), scale);
            }
            else
            {
#line 443 "WindowModule.cs"
                float csharp2cuda_temp_13 = __fdiv_rn(variance, scale);
#line 441 "WindowModule.cs"
                csharp2cuda_temp_12 = __fdiv_rn(csharp2cuda_temp_13, scale);
            }
            (*(csharp2cuda_temp_10) = csharp2cuda_temp_12);
        }
        else
#line 446 "WindowModule.cs"
        {
#line 447 "WindowModule.cs"
            bool csharp2cuda_temp_14;
#line 447 "WindowModule.cs"
            if (!(((source) == (6))))
            {
#line 447 "WindowModule.cs"
                csharp2cuda_temp_14 = ((source) == (9));
            }
            else
            {
#line 447 "WindowModule.cs"
                csharp2cuda_temp_14 = true;
            }
#line 447 "WindowModule.cs"
            bool correlation = csharp2cuda_temp_14;
#line 448 "WindowModule.cs"
            int csharp2cuda_temp_15;
#line 448 "WindowModule.cs"
            if (correlation)
            {
#line 448 "WindowModule.cs"
                csharp2cuda_temp_15 = 16;
            }
            else
            {
#line 448 "WindowModule.cs"
                csharp2cuda_temp_15 = 47;
            }
#line 448 "WindowModule.cs"
            int high_exponent = csharp2cuda_temp_15;
#line 449 "WindowModule.cs"
            float left_scale = mathblocks_window_present_scale(a, present, count, high_exponent);
#line 450 "WindowModule.cs"
            float right_scale = mathblocks_window_present_scale(b, present, count, high_exponent);
#line 451 "WindowModule.cs"
            float csharp2cuda_temp_16 = mathblocks_window_present_scaled_sum(a, present, count, left_scale);
#line 451 "WindowModule.cs"
            float left_mean = __fdiv_rn(csharp2cuda_temp_16, ((float)(rows)));
#line 452 "WindowModule.cs"
            float csharp2cuda_temp_17 = mathblocks_window_present_scaled_sum(b, present, count, right_scale);
#line 452 "WindowModule.cs"
            float right_mean = __fdiv_rn(csharp2cuda_temp_17, ((float)(rows)));
#line 453 "WindowModule.cs"
            float covariance = mathblocks_window_present_covariance(a, b, present, count, rows, left_scale, right_scale, left_mean, right_mean);
#line 455 "WindowModule.cs"
#line 455 "WindowModule.cs"
            bool csharp2cuda_temp_18;
#line 455 "WindowModule.cs"
            if (!(((source) == (10))))
            {
#line 455 "WindowModule.cs"
                csharp2cuda_temp_18 = ((source) == (18));
            }
            else
            {
#line 455 "WindowModule.cs"
                csharp2cuda_temp_18 = true;
            }
            if (csharp2cuda_temp_18)
#line 456 "WindowModule.cs"
            {
#line 457 "WindowModule.cs"
                float population = mathblocks_statistics_shift(covariance, csharp2cuda_i32_sub(csharp2cuda_i32_neg(mathblocks_statistics_scale_exponent(left_scale)), mathblocks_statistics_scale_exponent(right_scale)));
#line 460 "WindowModule.cs"
#line 460 "WindowModule.cs"
                float* csharp2cuda_temp_19 = value;
#line 460 "WindowModule.cs"
                float csharp2cuda_temp_20;
#line 460 "WindowModule.cs"
                if (((source) == (10)))
                {
#line 460 "WindowModule.cs"
                    csharp2cuda_temp_20 = population;
                }
                else
                {
#line 460 "WindowModule.cs"
                    csharp2cuda_temp_20 = __fdiv_rn(__fmul_rn(population, ((float)(rows))), __fsub_rn(((float)(rows)), 1.0f));
                }
                (*(csharp2cuda_temp_19) = csharp2cuda_temp_20);
            }
            else
#line 463 "WindowModule.cs"
            {
#line 464 "WindowModule.cs"
                float left_variance = mathblocks_window_present_variance(a, present, count, rows, left_scale, left_mean);
#line 465 "WindowModule.cs"
                if (correlation)
#line 466 "WindowModule.cs"
                {
#line 467 "WindowModule.cs"
                    float right_variance = mathblocks_window_present_variance(b, present, count, rows, right_scale, right_mean);
#line 468 "WindowModule.cs"
                    float pearson = mathblocks_statistics_correlation_value(covariance, left_variance, right_variance);
#line 469 "WindowModule.cs"
#line 469 "WindowModule.cs"
                    float* csharp2cuda_temp_21 = value;
#line 469 "WindowModule.cs"
                    float csharp2cuda_temp_22;
#line 469 "WindowModule.cs"
                    if (((source) == (6)))
                    {
#line 469 "WindowModule.cs"
                        csharp2cuda_temp_22 = __fmul_rn(pearson, pearson);
                    }
                    else
                    {
#line 469 "WindowModule.cs"
                        csharp2cuda_temp_22 = pearson;
                    }
                    (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
                }
                else
                {
#line 471 "WindowModule.cs"
                    if (((source) == (7)))
#line 472 "WindowModule.cs"
                    {
#line 473 "WindowModule.cs"
#line 473 "WindowModule.cs"
                        float* csharp2cuda_temp_23 = value;
#line 474 "WindowModule.cs"
                        float csharp2cuda_temp_24 = __fdiv_rn(covariance, left_variance);
                        (*(csharp2cuda_temp_23) = mathblocks_statistics_shift(csharp2cuda_temp_24, csharp2cuda_i32_sub(mathblocks_statistics_scale_exponent(left_scale), mathblocks_statistics_scale_exponent(right_scale))));
                    }
                    else
#line 478 "WindowModule.cs"
                    {
#line 479 "WindowModule.cs"
                        float slope = __fdiv_rn(covariance, left_variance);
#line 480 "WindowModule.cs"
#line 480 "WindowModule.cs"
                        float* csharp2cuda_temp_25 = value;
                        (*(csharp2cuda_temp_25) = mathblocks_statistics_shift(__fsub_rn(right_mean, __fmul_rn(slope, left_mean)), csharp2cuda_i32_neg(mathblocks_statistics_scale_exponent(right_scale))));
                    }
                }
            }
        }
    }
#line 485 "WindowModule.cs"
#line 485 "WindowModule.cs"
    float csharp2cuda_temp_26 = *(value);
    return isfinite(csharp2cuda_temp_26);
}

#line 498 "WindowModule.cs"
__device__ float mathblocks_window_present_root_of_squares(
    const float* values,
    const int* present,
    int count,
    int divisor)
#line 504 "WindowModule.cs"
{
#line 505 "WindowModule.cs"
    float scale = mathblocks_window_present_scale(values, present, count, 16);
#line 506 "WindowModule.cs"
    float sum = 0.0f;
#line 507 "WindowModule.cs"
    float correction = 0.0f;
#line 508 "WindowModule.cs"
    {
#line 508 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 509 "WindowModule.cs"
            {
#line 510 "WindowModule.cs"
                bool csharp2cuda_temp_1 = mathblocks_window_includes(present, index);
#line 510 "WindowModule.cs"
                float csharp2cuda_temp_2;
#line 510 "WindowModule.cs"
                if (csharp2cuda_temp_1)
                {
#line 510 "WindowModule.cs"
                    float csharp2cuda_temp_3 = (values)[index];
#line 510 "WindowModule.cs"
                    csharp2cuda_temp_2 = __fmul_rn(csharp2cuda_temp_3, scale);
                }
                else
                {
#line 510 "WindowModule.cs"
                    csharp2cuda_temp_2 = 0.0f;
                }
#line 510 "WindowModule.cs"
                float scaled = csharp2cuda_temp_2;
#line 511 "WindowModule.cs"
                float value = __fmul_rn(scaled, scaled);
#line 512 "WindowModule.cs"
                float next = __fadd_rn(sum, value);
#line 513 "WindowModule.cs"
#line 513 "WindowModule.cs"
                float* csharp2cuda_temp_4 = &(correction);
#line 513 "WindowModule.cs"
                float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 513 "WindowModule.cs"
                float csharp2cuda_temp_6;
#line 513 "WindowModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
                {
#line 513 "WindowModule.cs"
                    csharp2cuda_temp_6 = __fadd_rn(__fsub_rn(sum, next), value);
                }
                else
                {
#line 513 "WindowModule.cs"
                    csharp2cuda_temp_6 = __fadd_rn(__fsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_4) = __fadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_6));
#line 514 "WindowModule.cs"
#line 514 "WindowModule.cs"
                float* csharp2cuda_temp_7 = &(sum);
                (*(csharp2cuda_temp_7) = next);
            }
#line 508 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 516 "WindowModule.cs"
#line 516 "WindowModule.cs"
    float csharp2cuda_temp_8 = __fdiv_rn(__fadd_rn(sum, correction), ((float)(divisor)));
    return __fdiv_rn(mathblocks_square_root(csharp2cuda_temp_8), scale);
}

#line 342 "WindowModule.cs"
__device__ float mathblocks_window_present_scale(
    const float* values,
    const int* present,
    int count,
    int high_exponent)
#line 348 "WindowModule.cs"
{
#line 349 "WindowModule.cs"
    float largest = 0.0f;
#line 350 "WindowModule.cs"
    {
#line 350 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 351 "WindowModule.cs"
            {
#line 352 "WindowModule.cs"
                bool csharp2cuda_temp_1 = mathblocks_window_includes(present, index);
#line 352 "WindowModule.cs"
                float csharp2cuda_temp_2;
#line 352 "WindowModule.cs"
                if (csharp2cuda_temp_1)
                {
#line 352 "WindowModule.cs"
                    float csharp2cuda_temp_3 = (values)[index];
#line 352 "WindowModule.cs"
                    csharp2cuda_temp_2 = fabsf(csharp2cuda_temp_3);
                }
                else
                {
#line 352 "WindowModule.cs"
                    csharp2cuda_temp_2 = 0.0f;
                }
#line 352 "WindowModule.cs"
                float magnitude = csharp2cuda_temp_2;
#line 353 "WindowModule.cs"
#line 353 "WindowModule.cs"
                float* csharp2cuda_temp_4 = &(largest);
#line 353 "WindowModule.cs"
                float csharp2cuda_temp_5;
#line 353 "WindowModule.cs"
                if (((magnitude) > (largest)))
                {
#line 353 "WindowModule.cs"
                    csharp2cuda_temp_5 = magnitude;
                }
                else
                {
#line 353 "WindowModule.cs"
                    csharp2cuda_temp_5 = largest;
                }
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
            }
#line 350 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 355 "WindowModule.cs"
    return mathblocks_square_scale(largest, high_exponent);
}

#line 359 "WindowModule.cs"
__device__ float mathblocks_window_present_scaled_sum(
    const float* values,
    const int* present,
    int count,
    float scale)
#line 365 "WindowModule.cs"
{
#line 366 "WindowModule.cs"
    float sum = 0.0f;
#line 367 "WindowModule.cs"
    float correction = 0.0f;
#line 368 "WindowModule.cs"
    {
#line 368 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 369 "WindowModule.cs"
            {
#line 370 "WindowModule.cs"
                bool csharp2cuda_temp_1 = mathblocks_window_includes(present, index);
#line 370 "WindowModule.cs"
                float csharp2cuda_temp_2;
#line 370 "WindowModule.cs"
                if (csharp2cuda_temp_1)
                {
#line 370 "WindowModule.cs"
                    float csharp2cuda_temp_3 = (values)[index];
#line 370 "WindowModule.cs"
                    csharp2cuda_temp_2 = __fmul_rn(csharp2cuda_temp_3, scale);
                }
                else
                {
#line 370 "WindowModule.cs"
                    csharp2cuda_temp_2 = 0.0f;
                }
#line 370 "WindowModule.cs"
                float value = csharp2cuda_temp_2;
#line 371 "WindowModule.cs"
                float next = __fadd_rn(sum, value);
#line 372 "WindowModule.cs"
#line 372 "WindowModule.cs"
                float* csharp2cuda_temp_4 = &(correction);
#line 372 "WindowModule.cs"
                float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 372 "WindowModule.cs"
                float csharp2cuda_temp_6;
#line 372 "WindowModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
                {
#line 372 "WindowModule.cs"
                    csharp2cuda_temp_6 = __fadd_rn(__fsub_rn(sum, next), value);
                }
                else
                {
#line 372 "WindowModule.cs"
                    csharp2cuda_temp_6 = __fadd_rn(__fsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_4) = __fadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_6));
#line 373 "WindowModule.cs"
#line 373 "WindowModule.cs"
                float* csharp2cuda_temp_7 = &(sum);
                (*(csharp2cuda_temp_7) = next);
            }
#line 368 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 375 "WindowModule.cs"
    return __fadd_rn(sum, correction);
}

#line 539 "WindowModule.cs"
__device__ float mathblocks_window_present_shape_moment(
    const float* values,
    const int* present,
    int count,
    int rows,
    bool kurtosis)
#line 546 "WindowModule.cs"
{
#line 547 "WindowModule.cs"
    float scale = mathblocks_window_present_scale(values, present, count, 16);
#line 548 "WindowModule.cs"
    float csharp2cuda_temp_0 = mathblocks_window_present_scaled_sum(values, present, count, scale);
#line 548 "WindowModule.cs"
    float mean = __fdiv_rn(csharp2cuda_temp_0, ((float)(rows)));
#line 549 "WindowModule.cs"
    float second_moment = 0.0f;
#line 550 "WindowModule.cs"
    float higher_moment = 0.0f;
#line 551 "WindowModule.cs"
    {
#line 551 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 552 "WindowModule.cs"
            {
#line 553 "WindowModule.cs"
                bool csharp2cuda_temp_2 = mathblocks_window_includes(present, index);
#line 553 "WindowModule.cs"
                float csharp2cuda_temp_3;
#line 553 "WindowModule.cs"
                if (csharp2cuda_temp_2)
                {
#line 553 "WindowModule.cs"
                    float csharp2cuda_temp_4 = (values)[index];
#line 553 "WindowModule.cs"
                    csharp2cuda_temp_3 = __fsub_rn(__fmul_rn(csharp2cuda_temp_4, scale), mean);
                }
                else
                {
#line 553 "WindowModule.cs"
                    csharp2cuda_temp_3 = 0.0f;
                }
#line 553 "WindowModule.cs"
                float difference = csharp2cuda_temp_3;
#line 554 "WindowModule.cs"
                float square = __fmul_rn(difference, difference);
#line 555 "WindowModule.cs"
#line 555 "WindowModule.cs"
                float* csharp2cuda_temp_5 = &(second_moment);
#line 555 "WindowModule.cs"
                float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
                (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, square));
#line 556 "WindowModule.cs"
#line 556 "WindowModule.cs"
                float* csharp2cuda_temp_7 = &(higher_moment);
#line 556 "WindowModule.cs"
                float csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
#line 556 "WindowModule.cs"
                float csharp2cuda_temp_9;
#line 556 "WindowModule.cs"
                if (kurtosis)
                {
#line 556 "WindowModule.cs"
                    csharp2cuda_temp_9 = __fmul_rn(square, square);
                }
                else
                {
#line 556 "WindowModule.cs"
                    csharp2cuda_temp_9 = __fmul_rn(square, difference);
                }
                (*(csharp2cuda_temp_7) = __fadd_rn(csharp2cuda_temp_8, csharp2cuda_temp_9));
            }
#line 551 "WindowModule.cs"
            int* csharp2cuda_temp_1 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 558 "WindowModule.cs"
#line 558 "WindowModule.cs"
    float* csharp2cuda_temp_10 = &(second_moment);
#line 558 "WindowModule.cs"
    float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
    (*(csharp2cuda_temp_10) = __fdiv_rn(csharp2cuda_temp_11, ((float)(rows))));
#line 559 "WindowModule.cs"
#line 559 "WindowModule.cs"
    float* csharp2cuda_temp_12 = &(higher_moment);
#line 559 "WindowModule.cs"
    float csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
    (*(csharp2cuda_temp_12) = __fdiv_rn(csharp2cuda_temp_13, ((float)(rows))));
#line 560 "WindowModule.cs"
#line 560 "WindowModule.cs"
    float csharp2cuda_temp_14;
#line 560 "WindowModule.cs"
    if (kurtosis)
    {
#line 561 "WindowModule.cs"
        float csharp2cuda_temp_15 = __fdiv_rn(higher_moment, __fmul_rn(second_moment, second_moment));
#line 560 "WindowModule.cs"
        csharp2cuda_temp_14 = __fsub_rn(csharp2cuda_temp_15, 3.0f);
    }
    else
    {
#line 560 "WindowModule.cs"
        csharp2cuda_temp_14 = __fdiv_rn(higher_moment, mathblocks_power(second_moment, 1.5f));
    }
    return csharp2cuda_temp_14;
}

#line 314 "WindowModule.cs"
__device__ float mathblocks_window_present_sum(
    const float* values,
    const int* present,
    int count)
#line 319 "WindowModule.cs"
{
#line 320 "WindowModule.cs"
    float sum = 0.0f;
#line 321 "WindowModule.cs"
    float correction = 0.0f;
#line 322 "WindowModule.cs"
    {
#line 322 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 323 "WindowModule.cs"
            {
#line 324 "WindowModule.cs"
                bool csharp2cuda_temp_1 = mathblocks_window_includes(present, index);
#line 324 "WindowModule.cs"
                float csharp2cuda_temp_2;
#line 324 "WindowModule.cs"
                if (csharp2cuda_temp_1)
                {
#line 324 "WindowModule.cs"
                    csharp2cuda_temp_2 = (values)[index];
                }
                else
                {
#line 324 "WindowModule.cs"
                    csharp2cuda_temp_2 = 0.0f;
                }
#line 324 "WindowModule.cs"
                float value = csharp2cuda_temp_2;
#line 325 "WindowModule.cs"
                float next = __fadd_rn(sum, value);
#line 326 "WindowModule.cs"
#line 326 "WindowModule.cs"
                float* csharp2cuda_temp_3 = &(correction);
#line 326 "WindowModule.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 326 "WindowModule.cs"
                float csharp2cuda_temp_5;
#line 326 "WindowModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
                {
#line 326 "WindowModule.cs"
                    csharp2cuda_temp_5 = __fadd_rn(__fsub_rn(sum, next), value);
                }
                else
                {
#line 326 "WindowModule.cs"
                    csharp2cuda_temp_5 = __fadd_rn(__fsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, csharp2cuda_temp_5));
#line 327 "WindowModule.cs"
#line 327 "WindowModule.cs"
                float* csharp2cuda_temp_6 = &(sum);
                (*(csharp2cuda_temp_6) = next);
            }
#line 322 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 329 "WindowModule.cs"
    return __fadd_rn(sum, correction);
}

#line 638 "WindowModule.cs"
__device__ bool mathblocks_window_present_value(
    int source,
    const float* a,
    const float* b,
    const int* flags,
    const int* present,
    int count,
    int rows,
    const MathBlockSlot* first_parameter,
    float* value)
#line 649 "WindowModule.cs"
{
#line 650 "WindowModule.cs"
    if (mathblocks_window_is_reduction(source))
    {
#line 651 "WindowModule.cs"
        return mathblocks_window_present_reduction(source, a, b, present, count, rows, value);
    }
#line 652 "WindowModule.cs"
    if (((source) == (0)))
#line 653 "WindowModule.cs"
    {
#line 654 "WindowModule.cs"
        int lag = 0;
#line 655 "WindowModule.cs"
#line 655 "WindowModule.cs"
        float csharp2cuda_temp_0 = (first_parameter)->scalar_value;
#line 655 "WindowModule.cs"
        int* csharp2cuda_temp_1 = &(lag);
#line 655 "WindowModule.cs"
        bool csharp2cuda_temp_2 = mathblocks_sequence_positive_integer(csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 655 "WindowModule.cs"
        bool csharp2cuda_temp_3;
#line 655 "WindowModule.cs"
        if (!((!(csharp2cuda_temp_2))))
        {
#line 655 "WindowModule.cs"
            csharp2cuda_temp_3 = ((lag) >= (rows));
        }
        else
        {
#line 655 "WindowModule.cs"
            csharp2cuda_temp_3 = true;
        }
        if (csharp2cuda_temp_3)
        {
#line 656 "WindowModule.cs"
            return false;
        }
#line 657 "WindowModule.cs"
#line 657 "WindowModule.cs"
        float* csharp2cuda_temp_4 = value;
#line 657 "WindowModule.cs"
        float csharp2cuda_temp_5 = mathblocks_window_present_autocorrelation(a, present, count, rows, lag);
        (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
    }
    else
    {
#line 659 "WindowModule.cs"
#line 659 "WindowModule.cs"
        bool csharp2cuda_temp_6;
#line 659 "WindowModule.cs"
        if (!(((source) == (11))))
        {
#line 659 "WindowModule.cs"
            csharp2cuda_temp_6 = ((source) == (12));
        }
        else
        {
#line 659 "WindowModule.cs"
            csharp2cuda_temp_6 = true;
        }
        if (csharp2cuda_temp_6)
#line 660 "WindowModule.cs"
        {
#line 661 "WindowModule.cs"
#line 661 "WindowModule.cs"
            float* csharp2cuda_temp_7 = value;
#line 661 "WindowModule.cs"
            float csharp2cuda_temp_8 = mathblocks_window_present_shape_moment(a, present, count, rows, ((source) == (11)));
            (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
        }
        else
        {
#line 663 "WindowModule.cs"
#line 663 "WindowModule.cs"
            bool csharp2cuda_temp_9;
#line 663 "WindowModule.cs"
            if (!(((source) == (17))))
            {
#line 663 "WindowModule.cs"
                csharp2cuda_temp_9 = ((source) == (46));
            }
            else
            {
#line 663 "WindowModule.cs"
                csharp2cuda_temp_9 = true;
            }
            if (csharp2cuda_temp_9)
#line 664 "WindowModule.cs"
            {
#line 665 "WindowModule.cs"
#line 665 "WindowModule.cs"
                float* csharp2cuda_temp_10 = value;
#line 665 "WindowModule.cs"
                int csharp2cuda_temp_11;
#line 665 "WindowModule.cs"
                if (((source) == (17)))
                {
#line 665 "WindowModule.cs"
                    csharp2cuda_temp_11 = rows;
                }
                else
                {
#line 665 "WindowModule.cs"
                    csharp2cuda_temp_11 = 1;
                }
#line 665 "WindowModule.cs"
                float csharp2cuda_temp_12 = mathblocks_window_present_root_of_squares(a, present, count, csharp2cuda_temp_11);
                (*(csharp2cuda_temp_10) = csharp2cuda_temp_12);
            }
            else
            {
#line 667 "WindowModule.cs"
#line 667 "WindowModule.cs"
                bool csharp2cuda_temp_13;
#line 667 "WindowModule.cs"
                if (!(((source) == (23))))
                {
#line 667 "WindowModule.cs"
                    csharp2cuda_temp_13 = ((source) == (24));
                }
                else
                {
#line 667 "WindowModule.cs"
                    csharp2cuda_temp_13 = true;
                }
                if (csharp2cuda_temp_13)
#line 668 "WindowModule.cs"
                {
#line 669 "WindowModule.cs"
#line 669 "WindowModule.cs"
                    float* csharp2cuda_temp_14 = value;
#line 669 "WindowModule.cs"
                    float csharp2cuda_temp_15 = mathblocks_window_present_weighted(a, b, present, count, ((source) == (24)));
                    (*(csharp2cuda_temp_14) = csharp2cuda_temp_15);
                }
                else
                {
#line 671 "WindowModule.cs"
                    if (((source) == (25)))
#line 672 "WindowModule.cs"
                    {
#line 673 "WindowModule.cs"
                        int maximum = 0;
#line 674 "WindowModule.cs"
                        int current = 0;
#line 675 "WindowModule.cs"
                        {
#line 675 "WindowModule.cs"
                            int index = 0;
                            while (true)
                            {
                                if (!(((index) < (count))))
                                    break;
#line 676 "WindowModule.cs"
                                {
#line 677 "WindowModule.cs"
#line 677 "WindowModule.cs"
                                    int csharp2cuda_temp_17 = (present)[index];
                                    if (((csharp2cuda_temp_17) != (0)))
#line 678 "WindowModule.cs"
                                    {
#line 679 "WindowModule.cs"
#line 679 "WindowModule.cs"
                                        int* csharp2cuda_temp_18 = &(current);
#line 679 "WindowModule.cs"
                                        bool csharp2cuda_temp_19 = (flags)[index];
#line 679 "WindowModule.cs"
                                        int csharp2cuda_temp_20;
#line 679 "WindowModule.cs"
                                        if (csharp2cuda_temp_19)
                                        {
#line 679 "WindowModule.cs"
                                            csharp2cuda_temp_20 = csharp2cuda_i32_add(current, 1);
                                        }
                                        else
                                        {
#line 679 "WindowModule.cs"
                                            csharp2cuda_temp_20 = 0;
                                        }
                                        (*(csharp2cuda_temp_18) = csharp2cuda_temp_20);
#line 680 "WindowModule.cs"
#line 680 "WindowModule.cs"
                                        int* csharp2cuda_temp_21 = &(maximum);
#line 680 "WindowModule.cs"
                                        int csharp2cuda_temp_22;
#line 680 "WindowModule.cs"
                                        if (((maximum) > (current)))
                                        {
#line 680 "WindowModule.cs"
                                            csharp2cuda_temp_22 = maximum;
                                        }
                                        else
                                        {
#line 680 "WindowModule.cs"
                                            csharp2cuda_temp_22 = current;
                                        }
                                        (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
                                    }
                                }
#line 675 "WindowModule.cs"
                                int* csharp2cuda_temp_16 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
                            }
                        }
#line 683 "WindowModule.cs"
#line 683 "WindowModule.cs"
                        float* csharp2cuda_temp_23 = value;
                        (*(csharp2cuda_temp_23) = ((float)(maximum)));
#line 684 "WindowModule.cs"
                        return true;
                    }
                    else
                    {
#line 686 "WindowModule.cs"
#line 686 "WindowModule.cs"
                        bool csharp2cuda_temp_24;
#line 686 "WindowModule.cs"
                        if (!(((source) == (26))))
                        {
#line 686 "WindowModule.cs"
                            csharp2cuda_temp_24 = ((source) == (29));
                        }
                        else
                        {
#line 686 "WindowModule.cs"
                            csharp2cuda_temp_24 = true;
                        }
#line 686 "WindowModule.cs"
                        bool csharp2cuda_temp_25;
#line 686 "WindowModule.cs"
                        if (!(csharp2cuda_temp_24))
                        {
#line 686 "WindowModule.cs"
                            csharp2cuda_temp_25 = ((source) == (31));
                        }
                        else
                        {
#line 686 "WindowModule.cs"
                            csharp2cuda_temp_25 = true;
                        }
                        if (csharp2cuda_temp_25)
#line 687 "WindowModule.cs"
                        {
#line 688 "WindowModule.cs"
                            int first = mathblocks_window_next_present(present, 0);
#line 689 "WindowModule.cs"
                            float previous = (a)[first];
#line 690 "WindowModule.cs"
                            float peak = previous;
#line 691 "WindowModule.cs"
                            float total = 0.0f;
#line 692 "WindowModule.cs"
                            {
#line 692 "WindowModule.cs"
                                int index = csharp2cuda_i32_add(first, 1);
                                while (true)
                                {
                                    if (!(((index) < (count))))
                                        break;
#line 693 "WindowModule.cs"
                                    {
#line 694 "WindowModule.cs"
#line 694 "WindowModule.cs"
                                        int csharp2cuda_temp_27 = (present)[index];
                                        if (((csharp2cuda_temp_27) != (0)))
#line 695 "WindowModule.cs"
                                        {
#line 696 "WindowModule.cs"
                                            if (((source) == (26)))
#line 697 "WindowModule.cs"
                                            {
#line 698 "WindowModule.cs"
#line 698 "WindowModule.cs"
                                                float* csharp2cuda_temp_28 = &(peak);
#line 698 "WindowModule.cs"
                                                float csharp2cuda_temp_29 = (a)[index];
                                                (*(csharp2cuda_temp_28) = mathblocks_maximum(peak, csharp2cuda_temp_29));
#line 699 "WindowModule.cs"
#line 699 "WindowModule.cs"
                                                float* csharp2cuda_temp_30 = &(total);
#line 699 "WindowModule.cs"
                                                float csharp2cuda_temp_31 = (a)[index];
                                                (*(csharp2cuda_temp_30) = mathblocks_maximum(total, __fsub_rn(peak, csharp2cuda_temp_31)));
                                            }
                                            else
#line 702 "WindowModule.cs"
                                            {
#line 703 "WindowModule.cs"
                                                float csharp2cuda_temp_32 = (a)[index];
#line 703 "WindowModule.cs"
                                                float change = fabsf(__fsub_rn(csharp2cuda_temp_32, previous));
#line 704 "WindowModule.cs"
#line 704 "WindowModule.cs"
                                                float* csharp2cuda_temp_33 = &(total);
#line 704 "WindowModule.cs"
                                                float csharp2cuda_temp_34 = *(csharp2cuda_temp_33);
#line 704 "WindowModule.cs"
                                                float csharp2cuda_temp_35;
#line 704 "WindowModule.cs"
                                                if (((source) == (31)))
                                                {
#line 704 "WindowModule.cs"
                                                    csharp2cuda_temp_35 = change;
                                                }
                                                else
                                                {
#line 704 "WindowModule.cs"
                                                    csharp2cuda_temp_35 = mathblocks_power(change, 2.0f);
                                                }
                                                (*(csharp2cuda_temp_33) = __fadd_rn(csharp2cuda_temp_34, csharp2cuda_temp_35));
#line 705 "WindowModule.cs"
#line 705 "WindowModule.cs"
                                                float* csharp2cuda_temp_36 = &(previous);
#line 705 "WindowModule.cs"
                                                float csharp2cuda_temp_37 = (a)[index];
                                                (*(csharp2cuda_temp_36) = csharp2cuda_temp_37);
                                            }
                                        }
                                    }
#line 692 "WindowModule.cs"
                                    int* csharp2cuda_temp_26 = &(index);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_26));
                                }
                            }
#line 709 "WindowModule.cs"
#line 709 "WindowModule.cs"
                            float* csharp2cuda_temp_38 = value;
                            (*(csharp2cuda_temp_38) = total);
                        }
                        else
                        {
#line 711 "WindowModule.cs"
#line 711 "WindowModule.cs"
                            bool csharp2cuda_temp_39;
#line 711 "WindowModule.cs"
                            if (!(((source) == (32))))
                            {
#line 711 "WindowModule.cs"
                                csharp2cuda_temp_39 = ((source) == (33));
                            }
                            else
                            {
#line 711 "WindowModule.cs"
                                csharp2cuda_temp_39 = true;
                            }
                            if (csharp2cuda_temp_39)
#line 712 "WindowModule.cs"
                            {
#line 713 "WindowModule.cs"
                                int changes = 0;
#line 714 "WindowModule.cs"
                                int sign = 0;
#line 715 "WindowModule.cs"
                                float previous = 0.0f;
#line 716 "WindowModule.cs"
                                bool differenced = ((source) == (32));
#line 717 "WindowModule.cs"
                                bool started = false;
#line 718 "WindowModule.cs"
                                {
#line 718 "WindowModule.cs"
                                    int index = 0;
                                    while (true)
                                    {
                                        if (!(((index) < (count))))
                                            break;
#line 719 "WindowModule.cs"
                                        {
#line 720 "WindowModule.cs"
#line 720 "WindowModule.cs"
                                            int csharp2cuda_temp_41 = (present)[index];
                                            if (((csharp2cuda_temp_41) != (0)))
#line 721 "WindowModule.cs"
                                            {
#line 722 "WindowModule.cs"
                                                float csharp2cuda_temp_42;
#line 722 "WindowModule.cs"
                                                if (differenced)
                                                {
#line 722 "WindowModule.cs"
                                                    float csharp2cuda_temp_43 = (a)[index];
#line 722 "WindowModule.cs"
                                                    csharp2cuda_temp_42 = __fsub_rn(csharp2cuda_temp_43, previous);
                                                }
                                                else
                                                {
#line 722 "WindowModule.cs"
                                                    csharp2cuda_temp_42 = (a)[index];
                                                }
#line 722 "WindowModule.cs"
                                                float difference = csharp2cuda_temp_42;
#line 723 "WindowModule.cs"
                                                int csharp2cuda_temp_44;
#line 723 "WindowModule.cs"
                                                if (((difference) > (0.0f)))
                                                {
#line 723 "WindowModule.cs"
                                                    csharp2cuda_temp_44 = 1;
                                                }
                                                else
                                                {
#line 723 "WindowModule.cs"
                                                    int csharp2cuda_temp_45;
#line 723 "WindowModule.cs"
                                                    if (((difference) < (0.0f)))
                                                    {
#line 723 "WindowModule.cs"
                                                        csharp2cuda_temp_45 = csharp2cuda_i32_neg(1);
                                                    }
                                                    else
                                                    {
#line 723 "WindowModule.cs"
                                                        csharp2cuda_temp_45 = 0;
                                                    }
#line 723 "WindowModule.cs"
                                                    csharp2cuda_temp_44 = csharp2cuda_temp_45;
                                                }
#line 723 "WindowModule.cs"
                                                int next = csharp2cuda_temp_44;
#line 724 "WindowModule.cs"
#line 724 "WindowModule.cs"
                                                bool csharp2cuda_temp_46;
#line 724 "WindowModule.cs"
                                                if (!(started))
                                                {
#line 724 "WindowModule.cs"
                                                    csharp2cuda_temp_46 = (!(differenced));
                                                }
                                                else
                                                {
#line 724 "WindowModule.cs"
                                                    csharp2cuda_temp_46 = true;
                                                }
#line 724 "WindowModule.cs"
                                                bool csharp2cuda_temp_47;
#line 724 "WindowModule.cs"
                                                if (csharp2cuda_temp_46)
                                                {
#line 724 "WindowModule.cs"
                                                    csharp2cuda_temp_47 = ((next) != (0));
                                                }
                                                else
                                                {
#line 724 "WindowModule.cs"
                                                    csharp2cuda_temp_47 = false;
                                                }
                                                if (csharp2cuda_temp_47)
#line 725 "WindowModule.cs"
                                                {
#line 726 "WindowModule.cs"
#line 726 "WindowModule.cs"
                                                    bool csharp2cuda_temp_48;
#line 726 "WindowModule.cs"
                                                    if (((sign) != (0)))
                                                    {
#line 726 "WindowModule.cs"
                                                        csharp2cuda_temp_48 = ((next) != (sign));
                                                    }
                                                    else
                                                    {
#line 726 "WindowModule.cs"
                                                        csharp2cuda_temp_48 = false;
                                                    }
                                                    if (csharp2cuda_temp_48)
                                                    {
#line 727 "WindowModule.cs"
#line 727 "WindowModule.cs"
                                                        int* csharp2cuda_temp_49 = &(changes);
                                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_49));
                                                    }
#line 728 "WindowModule.cs"
#line 728 "WindowModule.cs"
                                                    int* csharp2cuda_temp_50 = &(sign);
                                                    (*(csharp2cuda_temp_50) = next);
                                                }
#line 730 "WindowModule.cs"
#line 730 "WindowModule.cs"
                                                float* csharp2cuda_temp_51 = &(previous);
#line 730 "WindowModule.cs"
                                                float csharp2cuda_temp_52 = (a)[index];
                                                (*(csharp2cuda_temp_51) = csharp2cuda_temp_52);
#line 731 "WindowModule.cs"
#line 731 "WindowModule.cs"
                                                bool* csharp2cuda_temp_53 = &(started);
                                                (*(csharp2cuda_temp_53) = true);
                                            }
                                        }
#line 718 "WindowModule.cs"
                                        int* csharp2cuda_temp_40 = &(index);
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_40));
                                    }
                                }
#line 734 "WindowModule.cs"
#line 734 "WindowModule.cs"
                                float* csharp2cuda_temp_54 = value;
                                (*(csharp2cuda_temp_54) = ((float)(changes)));
#line 735 "WindowModule.cs"
                                return true;
                            }
                            else
                            {
#line 737 "WindowModule.cs"
#line 737 "WindowModule.cs"
                                bool csharp2cuda_temp_55;
#line 737 "WindowModule.cs"
                                if (!(((source) == (42))))
                                {
#line 737 "WindowModule.cs"
                                    csharp2cuda_temp_55 = ((source) == (43));
                                }
                                else
                                {
#line 737 "WindowModule.cs"
                                    csharp2cuda_temp_55 = true;
                                }
#line 737 "WindowModule.cs"
                                bool csharp2cuda_temp_56;
#line 737 "WindowModule.cs"
                                if (!(csharp2cuda_temp_55))
                                {
#line 737 "WindowModule.cs"
                                    csharp2cuda_temp_56 = ((source) == (49));
                                }
                                else
                                {
#line 737 "WindowModule.cs"
                                    csharp2cuda_temp_56 = true;
                                }
#line 737 "WindowModule.cs"
                                bool csharp2cuda_temp_57;
#line 737 "WindowModule.cs"
                                if (!(csharp2cuda_temp_56))
                                {
#line 737 "WindowModule.cs"
                                    csharp2cuda_temp_57 = ((source) == (50));
                                }
                                else
                                {
#line 737 "WindowModule.cs"
                                    csharp2cuda_temp_57 = true;
                                }
                                if (csharp2cuda_temp_57)
#line 738 "WindowModule.cs"
                                {
#line 740 "WindowModule.cs"
                                    int selected = mathblocks_window_next_present(present, 0);
#line 741 "WindowModule.cs"
                                    float extreme = (a)[selected];
#line 742 "WindowModule.cs"
                                    {
#line 742 "WindowModule.cs"
                                        int index = csharp2cuda_i32_add(selected, 1);
                                        while (true)
                                        {
                                            if (!(((index) < (count))))
                                                break;
#line 743 "WindowModule.cs"
                                            {
#line 744 "WindowModule.cs"
#line 744 "WindowModule.cs"
                                                int csharp2cuda_temp_59 = (present)[index];
                                                if (((csharp2cuda_temp_59) != (0)))
#line 745 "WindowModule.cs"
                                                {
#line 746 "WindowModule.cs"
                                                    if (((source) == (42)))
                                                    {
#line 747 "WindowModule.cs"
#line 747 "WindowModule.cs"
                                                        float* csharp2cuda_temp_60 = &(extreme);
#line 747 "WindowModule.cs"
                                                        float csharp2cuda_temp_61 = (a)[index];
                                                        (*(csharp2cuda_temp_60) = mathblocks_minimum(extreme, csharp2cuda_temp_61));
                                                    }
                                                    else
                                                    {
#line 748 "WindowModule.cs"
                                                        if (((source) == (43)))
                                                        {
#line 749 "WindowModule.cs"
#line 749 "WindowModule.cs"
                                                            float* csharp2cuda_temp_62 = &(extreme);
#line 749 "WindowModule.cs"
                                                            float csharp2cuda_temp_63 = (a)[index];
                                                            (*(csharp2cuda_temp_62) = mathblocks_maximum(extreme, csharp2cuda_temp_63));
                                                        }
                                                        else
                                                        {
#line 750 "WindowModule.cs"
#line 750 "WindowModule.cs"
                                                            bool csharp2cuda_temp_64;
#line 750 "WindowModule.cs"
                                                            if (((source) == (49)))
                                                            {
#line 750 "WindowModule.cs"
                                                                float csharp2cuda_temp_65 = (a)[index];
#line 750 "WindowModule.cs"
                                                                float csharp2cuda_temp_66 = (a)[selected];
#line 750 "WindowModule.cs"
                                                                csharp2cuda_temp_64 = ((csharp2cuda_temp_65) > (csharp2cuda_temp_66));
                                                            }
                                                            else
                                                            {
#line 750 "WindowModule.cs"
                                                                float csharp2cuda_temp_67 = (a)[index];
#line 750 "WindowModule.cs"
                                                                float csharp2cuda_temp_68 = (a)[selected];
#line 750 "WindowModule.cs"
                                                                csharp2cuda_temp_64 = ((csharp2cuda_temp_67) < (csharp2cuda_temp_68));
                                                            }
                                                            if (csharp2cuda_temp_64)
                                                            {
#line 751 "WindowModule.cs"
#line 751 "WindowModule.cs"
                                                                int* csharp2cuda_temp_69 = &(selected);
                                                                (*(csharp2cuda_temp_69) = index);
                                                            }
                                                        }
                                                    }
                                                }
                                            }
#line 742 "WindowModule.cs"
                                            int* csharp2cuda_temp_58 = &(index);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_58));
                                        }
                                    }
#line 754 "WindowModule.cs"
#line 754 "WindowModule.cs"
                                    float* csharp2cuda_temp_70 = value;
#line 754 "WindowModule.cs"
                                    bool csharp2cuda_temp_71;
#line 754 "WindowModule.cs"
                                    if (!(((source) == (49))))
                                    {
#line 754 "WindowModule.cs"
                                        csharp2cuda_temp_71 = ((source) == (50));
                                    }
                                    else
                                    {
#line 754 "WindowModule.cs"
                                        csharp2cuda_temp_71 = true;
                                    }
#line 754 "WindowModule.cs"
                                    float csharp2cuda_temp_72;
#line 754 "WindowModule.cs"
                                    if (csharp2cuda_temp_71)
                                    {
#line 754 "WindowModule.cs"
                                        csharp2cuda_temp_72 = ((float)(selected));
                                    }
                                    else
                                    {
#line 754 "WindowModule.cs"
                                        csharp2cuda_temp_72 = extreme;
                                    }
                                    (*(csharp2cuda_temp_70) = csharp2cuda_temp_72);
#line 755 "WindowModule.cs"
                                    return true;
                                }
                                else
                                {
#line 757 "WindowModule.cs"
                                    if (((source) == (45)))
#line 758 "WindowModule.cs"
                                    {
#line 759 "WindowModule.cs"
#line 759 "WindowModule.cs"
                                        float* csharp2cuda_temp_73 = value;
#line 759 "WindowModule.cs"
                                        float csharp2cuda_temp_74 = mathblocks_window_present_absolute_sum(a, present, count);
                                        (*(csharp2cuda_temp_73) = csharp2cuda_temp_74);
                                    }
                                    else
                                    {
#line 761 "WindowModule.cs"
                                        if (((source) == (51)))
#line 762 "WindowModule.cs"
                                        {
#line 764 "WindowModule.cs"
                                            float last = (a)[csharp2cuda_i32_sub(count, 1)];
#line 765 "WindowModule.cs"
                                            int less = 0;
#line 766 "WindowModule.cs"
                                            int equal = 0;
#line 767 "WindowModule.cs"
                                            {
#line 767 "WindowModule.cs"
                                                int index = 0;
                                                while (true)
                                                {
                                                    if (!(((index) < (count))))
                                                        break;
#line 768 "WindowModule.cs"
                                                    {
#line 769 "WindowModule.cs"
#line 769 "WindowModule.cs"
                                                        int csharp2cuda_temp_76 = (present)[index];
                                                        if (((csharp2cuda_temp_76) != (0)))
#line 770 "WindowModule.cs"
                                                        {
#line 771 "WindowModule.cs"
#line 771 "WindowModule.cs"
                                                            int* csharp2cuda_temp_77 = &(less);
#line 771 "WindowModule.cs"
                                                            int csharp2cuda_temp_78 = *(csharp2cuda_temp_77);
#line 771 "WindowModule.cs"
                                                            float csharp2cuda_temp_79 = (a)[index];
#line 771 "WindowModule.cs"
                                                            int csharp2cuda_temp_80;
#line 771 "WindowModule.cs"
                                                            if (((csharp2cuda_temp_79) < (last)))
                                                            {
#line 771 "WindowModule.cs"
                                                                csharp2cuda_temp_80 = 1;
                                                            }
                                                            else
                                                            {
#line 771 "WindowModule.cs"
                                                                csharp2cuda_temp_80 = 0;
                                                            }
                                                            (*(csharp2cuda_temp_77) = csharp2cuda_i32_add(csharp2cuda_temp_78, csharp2cuda_temp_80));
#line 772 "WindowModule.cs"
#line 772 "WindowModule.cs"
                                                            int* csharp2cuda_temp_81 = &(equal);
#line 772 "WindowModule.cs"
                                                            int csharp2cuda_temp_82 = *(csharp2cuda_temp_81);
#line 772 "WindowModule.cs"
                                                            float csharp2cuda_temp_83 = (a)[index];
#line 772 "WindowModule.cs"
                                                            int csharp2cuda_temp_84;
#line 772 "WindowModule.cs"
                                                            if (((csharp2cuda_temp_83) == (last)))
                                                            {
#line 772 "WindowModule.cs"
                                                                csharp2cuda_temp_84 = 1;
                                                            }
                                                            else
                                                            {
#line 772 "WindowModule.cs"
                                                                csharp2cuda_temp_84 = 0;
                                                            }
                                                            (*(csharp2cuda_temp_81) = csharp2cuda_i32_add(csharp2cuda_temp_82, csharp2cuda_temp_84));
                                                        }
                                                    }
#line 767 "WindowModule.cs"
                                                    int* csharp2cuda_temp_75 = &(index);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_75));
                                                }
                                            }
#line 775 "WindowModule.cs"
#line 775 "WindowModule.cs"
                                            float* csharp2cuda_temp_85 = value;
#line 775 "WindowModule.cs"
                                            float csharp2cuda_temp_86 = __fdiv_rn(__fadd_rn(((float)(equal)), 1.0f), 2.0f);
                                            (*(csharp2cuda_temp_85) = __fadd_rn(((float)(less)), csharp2cuda_temp_86));
                                        }
                                        else
#line 778 "WindowModule.cs"
                                        {
#line 780 "WindowModule.cs"
                                            float scale = mathblocks_window_present_scale(a, present, count, 16);
#line 781 "WindowModule.cs"
                                            float csharp2cuda_temp_87 = mathblocks_window_present_scaled_sum(a, present, count, scale);
#line 781 "WindowModule.cs"
                                            float mean = __fdiv_rn(csharp2cuda_temp_87, ((float)(rows)));
#line 782 "WindowModule.cs"
                                            float csharp2cuda_temp_88 = mathblocks_window_present_variance(a, present, count, rows, scale, mean);
#line 782 "WindowModule.cs"
                                            float deviation = mathblocks_square_root(csharp2cuda_temp_88);
#line 783 "WindowModule.cs"
                                            bool finite = true;
#line 784 "WindowModule.cs"
                                            {
#line 784 "WindowModule.cs"
                                                int index = 0;
                                                while (true)
                                                {
                                                    if (!(((index) < (count))))
                                                        break;
#line 785 "WindowModule.cs"
#line 785 "WindowModule.cs"
                                                    int csharp2cuda_temp_90 = (present)[index];
#line 785 "WindowModule.cs"
                                                    bool csharp2cuda_temp_91;
#line 785 "WindowModule.cs"
                                                    if (((csharp2cuda_temp_90) != (0)))
                                                    {
#line 785 "WindowModule.cs"
                                                        float csharp2cuda_temp_92 = (a)[index];
#line 785 "WindowModule.cs"
                                                        float csharp2cuda_temp_93 = __fdiv_rn(__fsub_rn(__fmul_rn(csharp2cuda_temp_92, scale), mean), deviation);
#line 785 "WindowModule.cs"
                                                        csharp2cuda_temp_91 = (!(isfinite(csharp2cuda_temp_93)));
                                                    }
                                                    else
                                                    {
#line 785 "WindowModule.cs"
                                                        csharp2cuda_temp_91 = false;
                                                    }
                                                    if (csharp2cuda_temp_91)
                                                    {
#line 786 "WindowModule.cs"
#line 786 "WindowModule.cs"
                                                        bool* csharp2cuda_temp_94 = &(finite);
                                                        (*(csharp2cuda_temp_94) = false);
                                                    }
#line 784 "WindowModule.cs"
                                                    int* csharp2cuda_temp_89 = &(index);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_89));
                                                }
                                            }
#line 787 "WindowModule.cs"
#line 787 "WindowModule.cs"
                                            float* csharp2cuda_temp_95 = value;
#line 787 "WindowModule.cs"
                                            float csharp2cuda_temp_96 = (a)[csharp2cuda_i32_sub(count, 1)];
#line 787 "WindowModule.cs"
                                            float csharp2cuda_temp_97 = __fdiv_rn(__fsub_rn(__fmul_rn(csharp2cuda_temp_96, scale), mean), deviation);
                                            (*(csharp2cuda_temp_95) = csharp2cuda_temp_97);
#line 788 "WindowModule.cs"
                                            return finite;
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
#line 790 "WindowModule.cs"
#line 790 "WindowModule.cs"
    float csharp2cuda_temp_98 = *(value);
    return isfinite(csharp2cuda_temp_98);
}

#line 400 "WindowModule.cs"
__device__ float mathblocks_window_present_variance(
    const float* values,
    const int* present,
    int count,
    int rows,
    float scale,
    float mean)
#line 408 "WindowModule.cs"
{
#line 409 "WindowModule.cs"
    float sum = 0.0f;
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
                bool csharp2cuda_temp_1 = mathblocks_window_includes(present, index);
#line 412 "WindowModule.cs"
                float csharp2cuda_temp_2;
#line 412 "WindowModule.cs"
                if (csharp2cuda_temp_1)
                {
#line 412 "WindowModule.cs"
                    float csharp2cuda_temp_3 = (values)[index];
#line 412 "WindowModule.cs"
                    csharp2cuda_temp_2 = __fsub_rn(__fmul_rn(csharp2cuda_temp_3, scale), mean);
                }
                else
                {
#line 412 "WindowModule.cs"
                    csharp2cuda_temp_2 = 0.0f;
                }
#line 412 "WindowModule.cs"
                float difference = csharp2cuda_temp_2;
#line 413 "WindowModule.cs"
#line 413 "WindowModule.cs"
                float* csharp2cuda_temp_4 = &(sum);
#line 413 "WindowModule.cs"
                float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
                (*(csharp2cuda_temp_4) = __fadd_rn(csharp2cuda_temp_5, __fmul_rn(difference, difference)));
            }
#line 410 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 415 "WindowModule.cs"
    return __fdiv_rn(sum, ((float)(rows)));
}

#line 566 "WindowModule.cs"
__device__ float mathblocks_window_present_weighted(
    const float* values,
    const float* weights,
    const int* present,
    int count,
    bool variance)
#line 573 "WindowModule.cs"
{
#line 574 "WindowModule.cs"
    float weight_sum = mathblocks_window_present_sum(weights, present, count);
#line 575 "WindowModule.cs"
    float sum = 0.0f;
#line 576 "WindowModule.cs"
    float correction = 0.0f;
#line 577 "WindowModule.cs"
    {
#line 577 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 578 "WindowModule.cs"
            {
#line 579 "WindowModule.cs"
                bool csharp2cuda_temp_1 = mathblocks_window_includes(present, index);
#line 579 "WindowModule.cs"
                float csharp2cuda_temp_2;
#line 579 "WindowModule.cs"
                if (csharp2cuda_temp_1)
                {
#line 579 "WindowModule.cs"
                    float csharp2cuda_temp_3 = (values)[index];
#line 579 "WindowModule.cs"
                    float csharp2cuda_temp_4 = (weights)[index];
#line 579 "WindowModule.cs"
                    csharp2cuda_temp_2 = __fmul_rn(csharp2cuda_temp_3, csharp2cuda_temp_4);
                }
                else
                {
#line 579 "WindowModule.cs"
                    csharp2cuda_temp_2 = 0.0f;
                }
#line 579 "WindowModule.cs"
                float value = csharp2cuda_temp_2;
#line 580 "WindowModule.cs"
                float next = __fadd_rn(sum, value);
#line 581 "WindowModule.cs"
#line 581 "WindowModule.cs"
                float* csharp2cuda_temp_5 = &(correction);
#line 581 "WindowModule.cs"
                float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 581 "WindowModule.cs"
                float csharp2cuda_temp_7;
#line 581 "WindowModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
                {
#line 581 "WindowModule.cs"
                    csharp2cuda_temp_7 = __fadd_rn(__fsub_rn(sum, next), value);
                }
                else
                {
#line 581 "WindowModule.cs"
                    csharp2cuda_temp_7 = __fadd_rn(__fsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, csharp2cuda_temp_7));
#line 582 "WindowModule.cs"
#line 582 "WindowModule.cs"
                float* csharp2cuda_temp_8 = &(sum);
                (*(csharp2cuda_temp_8) = next);
            }
#line 577 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 584 "WindowModule.cs"
    float mean = __fdiv_rn(__fadd_rn(sum, correction), weight_sum);
#line 585 "WindowModule.cs"
    if ((!(variance)))
    {
#line 586 "WindowModule.cs"
        return mean;
    }
#line 587 "WindowModule.cs"
    float numerator = 0.0f;
#line 588 "WindowModule.cs"
    {
#line 588 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 589 "WindowModule.cs"
            {
#line 590 "WindowModule.cs"
                if (mathblocks_window_includes(present, index))
#line 591 "WindowModule.cs"
                {
#line 592 "WindowModule.cs"
                    float csharp2cuda_temp_10 = (values)[index];
#line 592 "WindowModule.cs"
                    float difference = __fsub_rn(csharp2cuda_temp_10, mean);
#line 593 "WindowModule.cs"
#line 593 "WindowModule.cs"
                    float* csharp2cuda_temp_11 = &(numerator);
#line 593 "WindowModule.cs"
                    float csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
#line 593 "WindowModule.cs"
                    float csharp2cuda_temp_13 = (weights)[index];
                    (*(csharp2cuda_temp_11) = __fadd_rn(csharp2cuda_temp_12, __fmul_rn(__fmul_rn(csharp2cuda_temp_13, difference), difference)));
                }
            }
#line 588 "WindowModule.cs"
            int* csharp2cuda_temp_9 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
        }
    }
#line 596 "WindowModule.cs"
    return __fdiv_rn(numerator, weight_sum);
}

#line 2330 "WindowModule.cs"
__device__ void mathblocks_window_pseudomedian_rows(
    const float* x,
    int width,
    int first_row,
    int last_row,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    float* sorted)
#line 2341 "WindowModule.cs"
{
#line 2342 "WindowModule.cs"
    int row = first_row;
#line 2343 "WindowModule.cs"
    {
        while (true)
        {
#line 2343 "WindowModule.cs"
            bool csharp2cuda_temp_1;
#line 2343 "WindowModule.cs"
            if (((row) < (last_row)))
            {
#line 2343 "WindowModule.cs"
                csharp2cuda_temp_1 = ((row) < (csharp2cuda_i32_sub(width, 1)));
            }
            else
            {
#line 2343 "WindowModule.cs"
                csharp2cuda_temp_1 = false;
            }
            if (!(csharp2cuda_temp_1))
                break;
#line 2344 "WindowModule.cs"
            {
#line 2345 "WindowModule.cs"
                if (sibling)
                {
#line 2346 "WindowModule.cs"
#line 2346 "WindowModule.cs"
                    int* csharp2cuda_temp_2 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_2) = false);
                }
                else
                {
#line 2348 "WindowModule.cs"
#line 2348 "WindowModule.cs"
                    float* csharp2cuda_temp_3 = &((result)[row]);
                    (*(csharp2cuda_temp_3) = fill);
                }
            }
#line 2343 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 2350 "WindowModule.cs"
    if (((row) >= (last_row)))
    {
#line 2351 "WindowModule.cs"
        return;
    }
#line 2352 "WindowModule.cs"
    int start = csharp2cuda_i32_add(csharp2cuda_i32_sub(row, width), 1);
#line 2354 "WindowModule.cs"
    {
#line 2354 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (width))))
                break;
#line 2355 "WindowModule.cs"
#line 2355 "WindowModule.cs"
            float* csharp2cuda_temp_5 = &((sorted)[index]);
#line 2355 "WindowModule.cs"
            float csharp2cuda_temp_6 = (x)[csharp2cuda_i32_add(start, index)];
            (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, 0.0f));
#line 2354 "WindowModule.cs"
            int* csharp2cuda_temp_4 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
        }
    }
#line 2356 "WindowModule.cs"
    float* window = mathblocks_stable_merge_sort(sorted, csharp2cuda_pointer_add(sorted, width), width, false);
#line 2357 "WindowModule.cs"
    {
        while (true)
        {
            if (!(((row) < (last_row))))
                break;
#line 2358 "WindowModule.cs"
            {
#line 2359 "WindowModule.cs"
                float value = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Value_41f7dca46d3f1b4a(window, width);
#line 2360 "WindowModule.cs"
                bool computed = isfinite(value);
#line 2361 "WindowModule.cs"
                if (sibling)
                {
#line 2362 "WindowModule.cs"
#line 2362 "WindowModule.cs"
                    int* csharp2cuda_temp_8 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_8) = computed);
                }
                else
                {
#line 2364 "WindowModule.cs"
#line 2364 "WindowModule.cs"
                    float* csharp2cuda_temp_9 = &((result)[row]);
#line 2364 "WindowModule.cs"
                    float csharp2cuda_temp_10;
#line 2364 "WindowModule.cs"
                    if (computed)
                    {
#line 2364 "WindowModule.cs"
                        csharp2cuda_temp_10 = value;
                    }
                    else
                    {
#line 2364 "WindowModule.cs"
                        csharp2cuda_temp_10 = fill;
                    }
                    (*(csharp2cuda_temp_9) = csharp2cuda_temp_10);
                }
#line 2365 "WindowModule.cs"
                if (((csharp2cuda_i32_add(row, 1)) < (last_row)))
                {
#line 2366 "WindowModule.cs"
#line 2366 "WindowModule.cs"
                    float csharp2cuda_temp_11 = (x)[csharp2cuda_i32_sub(csharp2cuda_i32_add(row, 1), width)];
#line 2366 "WindowModule.cs"
                    float csharp2cuda_temp_12 = (x)[csharp2cuda_i32_add(row, 1)];
                    cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Slide_eaf5b9cd31c0b966(window, width, csharp2cuda_temp_11, csharp2cuda_temp_12);
                }
            }
#line 2357 "WindowModule.cs"
            int* csharp2cuda_temp_7 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
        }
    }
}

#line 2371 "WindowModule.cs"
__device__ void mathblocks_window_publish(MathBlockSlot* output, bool valid, int count, int thread)
#line 2373 "WindowModule.cs"
{
#line 2374 "WindowModule.cs"
    if (((thread) != (0)))
    {
#line 2375 "WindowModule.cs"
        return;
    }
#line 2376 "WindowModule.cs"
#line 2376 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &((output)->scalar_value);
    (*(csharp2cuda_temp_0) = 0.0f);
#line 2377 "WindowModule.cs"
#line 2377 "WindowModule.cs"
    int* csharp2cuda_temp_1 = &((output)->boolean_value);
    (*(csharp2cuda_temp_1) = 0);
#line 2378 "WindowModule.cs"
#line 2378 "WindowModule.cs"
    int* csharp2cuda_temp_2 = &((output)->rows);
#line 2378 "WindowModule.cs"
    int csharp2cuda_temp_3;
#line 2378 "WindowModule.cs"
    if (valid)
    {
#line 2378 "WindowModule.cs"
        csharp2cuda_temp_3 = count;
    }
    else
    {
#line 2378 "WindowModule.cs"
        csharp2cuda_temp_3 = 0;
    }
    (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 2379 "WindowModule.cs"
#line 2379 "WindowModule.cs"
    int* csharp2cuda_temp_4 = &((output)->count);
#line 2379 "WindowModule.cs"
    int csharp2cuda_temp_5;
#line 2379 "WindowModule.cs"
    if (valid)
    {
#line 2379 "WindowModule.cs"
        csharp2cuda_temp_5 = count;
    }
    else
    {
#line 2379 "WindowModule.cs"
        csharp2cuda_temp_5 = 0;
    }
    (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 2380 "WindowModule.cs"
#line 2380 "WindowModule.cs"
    int* csharp2cuda_temp_6 = &((output)->valid);
    (*(csharp2cuda_temp_6) = valid);
}

#line 873 "WindowModule.cs"
__device__ bool mathblocks_window_relative_decline(
    const float* values,
    const int* present,
    int count,
    float* value)
#line 879 "WindowModule.cs"
{
#line 880 "WindowModule.cs"
    if (((count) <= (0)))
    {
#line 881 "WindowModule.cs"
        return false;
    }
#line 882 "WindowModule.cs"
    int head = 0;
#line 883 "WindowModule.cs"
    while (true)
    {
#line 883 "WindowModule.cs"
        bool csharp2cuda_temp_0;
#line 883 "WindowModule.cs"
        if (((head) < (count)))
        {
#line 883 "WindowModule.cs"
            bool csharp2cuda_temp_1 = mathblocks_window_includes(present, head);
#line 883 "WindowModule.cs"
            csharp2cuda_temp_0 = (!(csharp2cuda_temp_1));
        }
        else
        {
#line 883 "WindowModule.cs"
            csharp2cuda_temp_0 = false;
        }
        if (!(csharp2cuda_temp_0))
            break;
#line 884 "WindowModule.cs"
#line 884 "WindowModule.cs"
        int* csharp2cuda_temp_2 = &(head);
        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
    }
#line 885 "WindowModule.cs"
    if (((head) >= (count)))
    {
#line 886 "WindowModule.cs"
        return false;
    }
#line 887 "WindowModule.cs"
    float maximum = (values)[head];
#line 888 "WindowModule.cs"
    float lowest = maximum;
#line 889 "WindowModule.cs"
    float decline = 0.0f;
#line 890 "WindowModule.cs"
    {
#line 890 "WindowModule.cs"
        int index = csharp2cuda_i32_add(head, 1);
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 891 "WindowModule.cs"
            {
#line 892 "WindowModule.cs"
#line 892 "WindowModule.cs"
                bool csharp2cuda_temp_4 = mathblocks_window_includes(present, index);
                if ((!(csharp2cuda_temp_4)))
                {
#line 893 "WindowModule.cs"
                    goto csharp2cuda_for_continue_0;
                }
#line 894 "WindowModule.cs"
                float current = (values)[index];
#line 895 "WindowModule.cs"
                if (((current) > (maximum)))
#line 896 "WindowModule.cs"
                {
#line 897 "WindowModule.cs"
#line 897 "WindowModule.cs"
                    bool csharp2cuda_temp_5;
#line 897 "WindowModule.cs"
                    if (((lowest) < (maximum)))
                    {
#line 897 "WindowModule.cs"
                        csharp2cuda_temp_5 = ((maximum) > (0.0f));
                    }
                    else
                    {
#line 897 "WindowModule.cs"
                        csharp2cuda_temp_5 = false;
                    }
                    if (csharp2cuda_temp_5)
#line 898 "WindowModule.cs"
                    {
#line 899 "WindowModule.cs"
                        float candidate = __fdiv_rn(__fsub_rn(maximum, lowest), maximum);
#line 900 "WindowModule.cs"
                        if (((candidate) > (decline)))
                        {
#line 901 "WindowModule.cs"
#line 901 "WindowModule.cs"
                            float* csharp2cuda_temp_6 = &(decline);
                            (*(csharp2cuda_temp_6) = candidate);
                        }
                    }
#line 903 "WindowModule.cs"
#line 903 "WindowModule.cs"
                    float* csharp2cuda_temp_7 = &(maximum);
                    (*(csharp2cuda_temp_7) = current);
#line 904 "WindowModule.cs"
#line 904 "WindowModule.cs"
                    float* csharp2cuda_temp_8 = &(lowest);
                    (*(csharp2cuda_temp_8) = current);
#line 905 "WindowModule.cs"
                    if (((current) == (0.0f)))
                    {
#line 906 "WindowModule.cs"
                        return false;
                    }
                }
                else
#line 909 "WindowModule.cs"
                {
#line 910 "WindowModule.cs"
                    if (((current) < (lowest)))
                    {
#line 911 "WindowModule.cs"
#line 911 "WindowModule.cs"
                        float* csharp2cuda_temp_9 = &(lowest);
                        (*(csharp2cuda_temp_9) = current);
                    }
#line 912 "WindowModule.cs"
#line 912 "WindowModule.cs"
                    bool csharp2cuda_temp_10;
#line 912 "WindowModule.cs"
                    if (((maximum) == (0.0f)))
                    {
#line 912 "WindowModule.cs"
                        bool csharp2cuda_temp_11;
#line 912 "WindowModule.cs"
                        if (!(((current) == (0.0f))))
                        {
#line 912 "WindowModule.cs"
                            csharp2cuda_temp_11 = ((__float_as_int(maximum)) >= (0));
                        }
                        else
                        {
#line 912 "WindowModule.cs"
                            csharp2cuda_temp_11 = true;
                        }
#line 912 "WindowModule.cs"
                        csharp2cuda_temp_10 = csharp2cuda_temp_11;
                    }
                    else
                    {
#line 912 "WindowModule.cs"
                        csharp2cuda_temp_10 = false;
                    }
                    if (csharp2cuda_temp_10)
                    {
#line 913 "WindowModule.cs"
                        return false;
                    }
                }
            }
            csharp2cuda_for_continue_0:
#line 890 "WindowModule.cs"
            int* csharp2cuda_temp_3 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
        }
    }
#line 916 "WindowModule.cs"
#line 916 "WindowModule.cs"
    bool csharp2cuda_temp_12;
#line 916 "WindowModule.cs"
    if (((lowest) < (maximum)))
    {
#line 916 "WindowModule.cs"
        csharp2cuda_temp_12 = ((maximum) > (0.0f));
    }
    else
    {
#line 916 "WindowModule.cs"
        csharp2cuda_temp_12 = false;
    }
    if (csharp2cuda_temp_12)
#line 917 "WindowModule.cs"
    {
#line 918 "WindowModule.cs"
        float candidate = __fdiv_rn(__fsub_rn(maximum, lowest), maximum);
#line 919 "WindowModule.cs"
        if (((candidate) > (decline)))
        {
#line 920 "WindowModule.cs"
#line 920 "WindowModule.cs"
            float* csharp2cuda_temp_13 = &(decline);
            (*(csharp2cuda_temp_13) = candidate);
        }
    }
#line 922 "WindowModule.cs"
#line 922 "WindowModule.cs"
    float* csharp2cuda_temp_14 = value;
    (*(csharp2cuda_temp_14) = decline);
#line 923 "WindowModule.cs"
    return isfinite(decline);
}

#line 1812 "WindowModule.cs"
__device__ void mathblocks_window_rolling_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 1818 "WindowModule.cs"
{
#line 1819 "WindowModule.cs"
    int thread = threadIdx.x;
#line 1820 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 1820 "WindowModule.cs"
    if (((input_count) > (0)))
    {
#line 1820 "WindowModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 1820 "WindowModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 1820 "WindowModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 1821 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 1821 "WindowModule.cs"
    if (((input_count) > (1)))
    {
#line 1821 "WindowModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 1821 "WindowModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 1821 "WindowModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 1822 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 1822 "WindowModule.cs"
    if (((input_count) > (2)))
    {
#line 1822 "WindowModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 1822 "WindowModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 1822 "WindowModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 1823 "WindowModule.cs"
    if (((thread) == (0)))
#line 1824 "WindowModule.cs"
    {
#line 1825 "WindowModule.cs"
#line 1825 "WindowModule.cs"
        float* csharp2cuda_temp_3 = &((output)->scalar_value);
        (*(csharp2cuda_temp_3) = 0.0f);
#line 1826 "WindowModule.cs"
#line 1826 "WindowModule.cs"
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
        (*(csharp2cuda_temp_4) = 0);
#line 1827 "WindowModule.cs"
#line 1827 "WindowModule.cs"
        int* csharp2cuda_temp_5 = &((output)->rows);
        (*(csharp2cuda_temp_5) = 0);
#line 1828 "WindowModule.cs"
#line 1828 "WindowModule.cs"
        int* csharp2cuda_temp_6 = &((output)->count);
        (*(csharp2cuda_temp_6) = 0);
#line 1829 "WindowModule.cs"
#line 1829 "WindowModule.cs"
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 1829 "WindowModule.cs"
        bool csharp2cuda_temp_8;
#line 1829 "WindowModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 1829 "WindowModule.cs"
            csharp2cuda_temp_8 = (first)->valid;
        }
        else
        {
#line 1829 "WindowModule.cs"
            csharp2cuda_temp_8 = true;
        }
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 1830 "WindowModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 1831 "WindowModule.cs"
#line 1831 "WindowModule.cs"
            int* csharp2cuda_temp_9 = &((output)->valid);
#line 1831 "WindowModule.cs"
            bool csharp2cuda_temp_10 = (output)->valid;
#line 1831 "WindowModule.cs"
            bool csharp2cuda_temp_11;
#line 1831 "WindowModule.cs"
            if (csharp2cuda_temp_10)
            {
#line 1831 "WindowModule.cs"
                csharp2cuda_temp_11 = (second)->valid;
            }
            else
            {
#line 1831 "WindowModule.cs"
                csharp2cuda_temp_11 = false;
            }
            (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
        }
#line 1832 "WindowModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 1833 "WindowModule.cs"
#line 1833 "WindowModule.cs"
            int* csharp2cuda_temp_12 = &((output)->valid);
#line 1833 "WindowModule.cs"
            bool csharp2cuda_temp_13 = (output)->valid;
#line 1833 "WindowModule.cs"
            bool csharp2cuda_temp_14;
#line 1833 "WindowModule.cs"
            if (csharp2cuda_temp_13)
            {
#line 1833 "WindowModule.cs"
                csharp2cuda_temp_14 = (third)->valid;
            }
            else
            {
#line 1833 "WindowModule.cs"
                csharp2cuda_temp_14 = false;
            }
            (*(csharp2cuda_temp_12) = csharp2cuda_temp_14);
        }
    }
#line 1835 "WindowModule.cs"
    __syncthreads();
#line 1836 "WindowModule.cs"
#line 1836 "WindowModule.cs"
    bool csharp2cuda_temp_15 = (output)->valid;
    if ((!(csharp2cuda_temp_15)))
    {
#line 1837 "WindowModule.cs"
        return;
    }
#line 1838 "WindowModule.cs"
    int width = 0;
#line 1839 "WindowModule.cs"
    float csharp2cuda_temp_16;
#line 1839 "WindowModule.cs"
    if (((opcode) == (5)))
    {
#line 1839 "WindowModule.cs"
        csharp2cuda_temp_16 = 0.5f;
    }
    else
    {
#line 1839 "WindowModule.cs"
        csharp2cuda_temp_16 = (third)->scalar_value;
    }
#line 1839 "WindowModule.cs"
    float probability = csharp2cuda_temp_16;
#line 1840 "WindowModule.cs"
#line 1840 "WindowModule.cs"
    float csharp2cuda_temp_17 = (second)->scalar_value;
#line 1840 "WindowModule.cs"
    int* csharp2cuda_temp_18 = &(width);
#line 1840 "WindowModule.cs"
    bool csharp2cuda_temp_19 = mathblocks_sequence_positive_integer(csharp2cuda_temp_17, csharp2cuda_temp_18);
#line 1840 "WindowModule.cs"
    bool csharp2cuda_temp_20;
#line 1840 "WindowModule.cs"
    if (!((!(csharp2cuda_temp_19))))
    {
#line 1840 "WindowModule.cs"
        int csharp2cuda_temp_21 = (first)->count;
#line 1840 "WindowModule.cs"
        csharp2cuda_temp_20 = ((width) > (csharp2cuda_temp_21));
    }
    else
    {
#line 1840 "WindowModule.cs"
        csharp2cuda_temp_20 = true;
    }
#line 1840 "WindowModule.cs"
    bool csharp2cuda_temp_22;
#line 1840 "WindowModule.cs"
    if (!(csharp2cuda_temp_20))
    {
#line 1841 "WindowModule.cs"
        bool csharp2cuda_temp_23;
#line 1841 "WindowModule.cs"
        if (((probability) >= (0.0f)))
        {
#line 1841 "WindowModule.cs"
            csharp2cuda_temp_23 = ((probability) <= (1.0f));
        }
        else
        {
#line 1841 "WindowModule.cs"
            csharp2cuda_temp_23 = false;
        }
#line 1840 "WindowModule.cs"
        csharp2cuda_temp_22 = (!(csharp2cuda_temp_23));
    }
    else
    {
#line 1840 "WindowModule.cs"
        csharp2cuda_temp_22 = true;
    }
#line 1840 "WindowModule.cs"
    bool csharp2cuda_temp_24;
#line 1840 "WindowModule.cs"
    if (!(csharp2cuda_temp_22))
    {
#line 1841 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_25 = (output)->scratch_pointer;
#line 1840 "WindowModule.cs"
        csharp2cuda_temp_24 = ((csharp2cuda_temp_25) == (((unsigned long long)(0))));
    }
    else
    {
#line 1840 "WindowModule.cs"
        csharp2cuda_temp_24 = true;
    }
    if (csharp2cuda_temp_24)
#line 1842 "WindowModule.cs"
    {
#line 1843 "WindowModule.cs"
        if (((thread) == (0)))
        {
#line 1844 "WindowModule.cs"
#line 1844 "WindowModule.cs"
            int* csharp2cuda_temp_26 = &((output)->valid);
            (*(csharp2cuda_temp_26) = 0);
        }
#line 1845 "WindowModule.cs"
        return;
    }
#line 1847 "WindowModule.cs"
    int csharp2cuda_temp_27 = (first)->count;
#line 1847 "WindowModule.cs"
    int rows = csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_27, width), 1);
#line 1848 "WindowModule.cs"
    bool fits = mathblocks_result_fits(output, ((long long)(rows)));
#line 1849 "WindowModule.cs"
    if (((thread) == (0)))
#line 1850 "WindowModule.cs"
    {
#line 1851 "WindowModule.cs"
#line 1851 "WindowModule.cs"
        int* csharp2cuda_temp_28 = &((output)->rows);
        (*(csharp2cuda_temp_28) = rows);
#line 1852 "WindowModule.cs"
#line 1852 "WindowModule.cs"
        int* csharp2cuda_temp_29 = &((output)->count);
        (*(csharp2cuda_temp_29) = rows);
#line 1853 "WindowModule.cs"
        if ((!(fits)))
        {
#line 1854 "WindowModule.cs"
#line 1854 "WindowModule.cs"
            int* csharp2cuda_temp_30 = &((output)->valid);
            (*(csharp2cuda_temp_30) = 0);
        }
    }
#line 1856 "WindowModule.cs"
    if ((!(fits)))
    {
#line 1857 "WindowModule.cs"
        return;
    }
#line 1858 "WindowModule.cs"
    __syncthreads();
#line 1859 "WindowModule.cs"
    int csharp2cuda_temp_31;
#line 1859 "WindowModule.cs"
    if (((blockDim.x) < (128)))
    {
#line 1859 "WindowModule.cs"
        csharp2cuda_temp_31 = blockDim.x;
    }
    else
    {
#line 1859 "WindowModule.cs"
        csharp2cuda_temp_31 = 128;
    }
#line 1859 "WindowModule.cs"
    int lanes = csharp2cuda_temp_31;
#line 1860 "WindowModule.cs"
#line 1862 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_32 = (first)->data_pointer;
#line 1863 "WindowModule.cs"
    int csharp2cuda_temp_33 = (first)->count;
#line 1868 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_34 = (output)->data_pointer;
#line 1870 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_35 = (output)->scratch_pointer;
    mathblocks_window_order_rows(48, ((float*)(csharp2cuda_temp_32)), csharp2cuda_temp_33, width, probability, 0.0f, false, ((float*)(csharp2cuda_temp_34)), ((int*)(nullptr)), ((unsigned char*)(csharp2cuda_temp_35)), thread, lanes, 0, 1, true, ((int*)(nullptr)), 0, output);
}

#line 2512 "WindowModule.cs"
__device__ void mathblocks_window_run(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int thread,
    int threads,
    int scratch_capacity,
    int phase)
#line 2522 "WindowModule.cs"
{
#line 2523 "WindowModule.cs"
    bool masked = ((opcode) >= (118));
#line 2524 "WindowModule.cs"
    int masked_index = csharp2cuda_i32_div(csharp2cuda_i32_sub(opcode, 118), 2);
#line 2525 "WindowModule.cs"
    int csharp2cuda_temp_0 = csharp2cuda_i32_rem(opcode, 2);
#line 2525 "WindowModule.cs"
    bool sibling = ((csharp2cuda_temp_0) != (0));
#line 2526 "WindowModule.cs"
    int csharp2cuda_temp_1;
#line 2526 "WindowModule.cs"
    if (masked)
    {
#line 2526 "WindowModule.cs"
        csharp2cuda_temp_1 = mathblocks_window_masked_source(masked_index);
    }
    else
    {
#line 2526 "WindowModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_div(opcode, 2);
    }
#line 2526 "WindowModule.cs"
    int source = csharp2cuda_temp_1;
#line 2527 "WindowModule.cs"
    int csharp2cuda_temp_2;
#line 2527 "WindowModule.cs"
    if (((source) >= (0)))
    {
#line 2527 "WindowModule.cs"
        csharp2cuda_temp_2 = mathblocks_window_source_arity(source);
    }
    else
    {
#line 2527 "WindowModule.cs"
        csharp2cuda_temp_2 = 0;
    }
#line 2527 "WindowModule.cs"
    int arity = csharp2cuda_temp_2;
#line 2528 "WindowModule.cs"
    int csharp2cuda_temp_3;
#line 2528 "WindowModule.cs"
    if (((source) >= (0)))
    {
#line 2528 "WindowModule.cs"
        csharp2cuda_temp_3 = mathblocks_window_series_count(source);
    }
    else
    {
#line 2528 "WindowModule.cs"
        csharp2cuda_temp_3 = 0;
    }
#line 2528 "WindowModule.cs"
    int series = csharp2cuda_temp_3;
#line 2529 "WindowModule.cs"
    bool csharp2cuda_temp_4;
#line 2529 "WindowModule.cs"
    if (masked)
    {
#line 2530 "WindowModule.cs"
        bool csharp2cuda_temp_5;
#line 2530 "WindowModule.cs"
        if (((source) >= (0)))
        {
#line 2530 "WindowModule.cs"
            int csharp2cuda_temp_6;
#line 2530 "WindowModule.cs"
            if (sibling)
            {
#line 2530 "WindowModule.cs"
                csharp2cuda_temp_6 = 3;
            }
            else
            {
#line 2530 "WindowModule.cs"
                csharp2cuda_temp_6 = 4;
            }
#line 2530 "WindowModule.cs"
            csharp2cuda_temp_5 = ((input_count) == (csharp2cuda_i32_add(arity, csharp2cuda_temp_6)));
        }
        else
        {
#line 2530 "WindowModule.cs"
            csharp2cuda_temp_5 = false;
        }
#line 2529 "WindowModule.cs"
        csharp2cuda_temp_4 = csharp2cuda_temp_5;
    }
    else
    {
#line 2531 "WindowModule.cs"
        bool csharp2cuda_temp_7;
#line 2531 "WindowModule.cs"
        if (((opcode) >= (0)))
        {
#line 2531 "WindowModule.cs"
            csharp2cuda_temp_7 = ((source) < (59));
        }
        else
        {
#line 2531 "WindowModule.cs"
            csharp2cuda_temp_7 = false;
        }
#line 2531 "WindowModule.cs"
        bool csharp2cuda_temp_8;
#line 2531 "WindowModule.cs"
        if (csharp2cuda_temp_7)
        {
#line 2531 "WindowModule.cs"
            int csharp2cuda_temp_9;
#line 2531 "WindowModule.cs"
            if (sibling)
            {
#line 2531 "WindowModule.cs"
                csharp2cuda_temp_9 = 1;
            }
            else
            {
#line 2531 "WindowModule.cs"
                csharp2cuda_temp_9 = 2;
            }
#line 2531 "WindowModule.cs"
            csharp2cuda_temp_8 = ((input_count) == (csharp2cuda_i32_add(arity, csharp2cuda_temp_9)));
        }
        else
        {
#line 2531 "WindowModule.cs"
            csharp2cuda_temp_8 = false;
        }
#line 2529 "WindowModule.cs"
        csharp2cuda_temp_4 = csharp2cuda_temp_8;
    }
#line 2529 "WindowModule.cs"
    bool valid = csharp2cuda_temp_4;
#line 2532 "WindowModule.cs"
    {
#line 2532 "WindowModule.cs"
        int index = 0;
        while (true)
        {
#line 2532 "WindowModule.cs"
            bool csharp2cuda_temp_11;
#line 2532 "WindowModule.cs"
            if (valid)
            {
#line 2532 "WindowModule.cs"
                csharp2cuda_temp_11 = ((index) < (input_count));
            }
            else
            {
#line 2532 "WindowModule.cs"
                csharp2cuda_temp_11 = false;
            }
            if (!(csharp2cuda_temp_11))
                break;
#line 2533 "WindowModule.cs"
#line 2533 "WindowModule.cs"
            MathBlockSlot* csharp2cuda_temp_12 = (inputs)[index];
#line 2533 "WindowModule.cs"
            bool csharp2cuda_temp_13;
#line 2533 "WindowModule.cs"
            if (!(((((void*)(csharp2cuda_temp_12))) == (((void*)(nullptr))))))
            {
#line 2533 "WindowModule.cs"
                MathBlockSlot* csharp2cuda_temp_14 = (inputs)[index];
#line 2533 "WindowModule.cs"
                bool csharp2cuda_temp_15 = (csharp2cuda_temp_14)->valid;
#line 2533 "WindowModule.cs"
                csharp2cuda_temp_13 = (!(csharp2cuda_temp_15));
            }
            else
            {
#line 2533 "WindowModule.cs"
                csharp2cuda_temp_13 = true;
            }
            if (csharp2cuda_temp_13)
            {
#line 2534 "WindowModule.cs"
#line 2534 "WindowModule.cs"
                bool* csharp2cuda_temp_16 = &(valid);
                (*(csharp2cuda_temp_16) = false);
            }
#line 2532 "WindowModule.cs"
            int* csharp2cuda_temp_10 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_10));
        }
    }
#line 2538 "WindowModule.cs"
#line 2538 "WindowModule.cs"
    bool csharp2cuda_temp_17;
#line 2538 "WindowModule.cs"
    if (valid)
    {
#line 2538 "WindowModule.cs"
        csharp2cuda_temp_17 = ((arity) > (series));
    }
    else
    {
#line 2538 "WindowModule.cs"
        csharp2cuda_temp_17 = false;
    }
#line 2538 "WindowModule.cs"
    bool csharp2cuda_temp_18;
#line 2538 "WindowModule.cs"
    if (csharp2cuda_temp_17)
    {
#line 2538 "WindowModule.cs"
        int csharp2cuda_temp_19;
#line 2538 "WindowModule.cs"
        if (masked)
        {
#line 2538 "WindowModule.cs"
            csharp2cuda_temp_19 = csharp2cuda_i32_add(series, 1);
        }
        else
        {
#line 2538 "WindowModule.cs"
            csharp2cuda_temp_19 = series;
        }
#line 2538 "WindowModule.cs"
        MathBlockSlot* csharp2cuda_temp_20 = (inputs)[csharp2cuda_temp_19];
#line 2538 "WindowModule.cs"
        float csharp2cuda_temp_21 = (csharp2cuda_temp_20)->scalar_value;
#line 2538 "WindowModule.cs"
        csharp2cuda_temp_18 = (!(isfinite(csharp2cuda_temp_21)));
    }
    else
    {
#line 2538 "WindowModule.cs"
        csharp2cuda_temp_18 = false;
    }
    if (csharp2cuda_temp_18)
    {
#line 2539 "WindowModule.cs"
#line 2539 "WindowModule.cs"
        bool* csharp2cuda_temp_22 = &(valid);
        (*(csharp2cuda_temp_22) = false);
    }
#line 2540 "WindowModule.cs"
#line 2540 "WindowModule.cs"
    bool csharp2cuda_temp_23;
#line 2540 "WindowModule.cs"
    if (valid)
    {
#line 2540 "WindowModule.cs"
        csharp2cuda_temp_23 = (!(sibling));
    }
    else
    {
#line 2540 "WindowModule.cs"
        csharp2cuda_temp_23 = false;
    }
#line 2540 "WindowModule.cs"
    bool csharp2cuda_temp_24;
#line 2540 "WindowModule.cs"
    if (csharp2cuda_temp_23)
    {
#line 2540 "WindowModule.cs"
        MathBlockSlot* csharp2cuda_temp_25 = (inputs)[csharp2cuda_i32_sub(input_count, 1)];
#line 2540 "WindowModule.cs"
        float csharp2cuda_temp_26 = (csharp2cuda_temp_25)->scalar_value;
#line 2540 "WindowModule.cs"
        csharp2cuda_temp_24 = (!(isfinite(csharp2cuda_temp_26)));
    }
    else
    {
#line 2540 "WindowModule.cs"
        csharp2cuda_temp_24 = false;
    }
    if (csharp2cuda_temp_24)
    {
#line 2541 "WindowModule.cs"
#line 2541 "WindowModule.cs"
        bool* csharp2cuda_temp_27 = &(valid);
        (*(csharp2cuda_temp_27) = false);
    }
#line 2542 "WindowModule.cs"
    if ((!(valid)))
#line 2543 "WindowModule.cs"
    {
#line 2544 "WindowModule.cs"
        if (((phase) != (2)))
        {
#line 2545 "WindowModule.cs"
            mathblocks_window_publish(output, false, 0, thread);
        }
#line 2546 "WindowModule.cs"
        return;
    }
#line 2549 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_28;
#line 2549 "WindowModule.cs"
    if (((input_count) > (0)))
    {
#line 2549 "WindowModule.cs"
        csharp2cuda_temp_28 = (inputs)[0];
    }
    else
    {
#line 2549 "WindowModule.cs"
        csharp2cuda_temp_28 = ((MathBlockSlot*)(nullptr));
    }
#line 2549 "WindowModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_28;
#line 2550 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_29;
#line 2550 "WindowModule.cs"
    if (((series) > (1)))
    {
#line 2550 "WindowModule.cs"
        csharp2cuda_temp_29 = (inputs)[1];
    }
    else
    {
#line 2550 "WindowModule.cs"
        csharp2cuda_temp_29 = ((MathBlockSlot*)(nullptr));
    }
#line 2550 "WindowModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_29;
#line 2551 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_30;
#line 2551 "WindowModule.cs"
    if (masked)
    {
#line 2551 "WindowModule.cs"
        csharp2cuda_temp_30 = (inputs)[series];
    }
    else
    {
#line 2551 "WindowModule.cs"
        csharp2cuda_temp_30 = ((MathBlockSlot*)(nullptr));
    }
#line 2551 "WindowModule.cs"
    const MathBlockSlot* presence = csharp2cuda_temp_30;
#line 2552 "WindowModule.cs"
    int csharp2cuda_temp_31;
#line 2552 "WindowModule.cs"
    if (masked)
    {
#line 2552 "WindowModule.cs"
        csharp2cuda_temp_31 = csharp2cuda_i32_add(series, 1);
    }
    else
    {
#line 2552 "WindowModule.cs"
        csharp2cuda_temp_31 = series;
    }
#line 2552 "WindowModule.cs"
    int parameter_base = csharp2cuda_temp_31;
#line 2553 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_32;
#line 2553 "WindowModule.cs"
    if (((arity) > (series)))
    {
#line 2553 "WindowModule.cs"
        csharp2cuda_temp_32 = (inputs)[parameter_base];
    }
    else
    {
#line 2553 "WindowModule.cs"
        csharp2cuda_temp_32 = ((MathBlockSlot*)(nullptr));
    }
#line 2553 "WindowModule.cs"
    const MathBlockSlot* first_parameter = csharp2cuda_temp_32;
#line 2554 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_33;
#line 2554 "WindowModule.cs"
    if (((arity) > (csharp2cuda_i32_add(series, 1))))
    {
#line 2554 "WindowModule.cs"
        csharp2cuda_temp_33 = (inputs)[csharp2cuda_i32_add(parameter_base, 1)];
    }
    else
    {
#line 2554 "WindowModule.cs"
        csharp2cuda_temp_33 = ((MathBlockSlot*)(nullptr));
    }
#line 2554 "WindowModule.cs"
    const MathBlockSlot* second_parameter = csharp2cuda_temp_33;
#line 2555 "WindowModule.cs"
    int csharp2cuda_temp_34;
#line 2555 "WindowModule.cs"
    if (masked)
    {
#line 2555 "WindowModule.cs"
        csharp2cuda_temp_34 = csharp2cuda_i32_add(arity, 1);
    }
    else
    {
#line 2555 "WindowModule.cs"
        csharp2cuda_temp_34 = arity;
    }
#line 2555 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_35 = (inputs)[csharp2cuda_temp_34];
#line 2555 "WindowModule.cs"
    const MathBlockSlot* width_input = csharp2cuda_temp_35;
#line 2556 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_36;
#line 2556 "WindowModule.cs"
    if (masked)
    {
#line 2556 "WindowModule.cs"
        csharp2cuda_temp_36 = (inputs)[csharp2cuda_i32_add(arity, 2)];
    }
    else
    {
#line 2556 "WindowModule.cs"
        csharp2cuda_temp_36 = ((MathBlockSlot*)(nullptr));
    }
#line 2556 "WindowModule.cs"
    const MathBlockSlot* missing_input = csharp2cuda_temp_36;
#line 2557 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_37;
#line 2557 "WindowModule.cs"
    if (sibling)
    {
#line 2557 "WindowModule.cs"
        csharp2cuda_temp_37 = ((MathBlockSlot*)(nullptr));
    }
    else
    {
#line 2557 "WindowModule.cs"
        int csharp2cuda_temp_38;
#line 2557 "WindowModule.cs"
        if (masked)
        {
#line 2557 "WindowModule.cs"
            csharp2cuda_temp_38 = csharp2cuda_i32_add(arity, 3);
        }
        else
        {
#line 2557 "WindowModule.cs"
            csharp2cuda_temp_38 = csharp2cuda_i32_add(arity, 1);
        }
#line 2557 "WindowModule.cs"
        csharp2cuda_temp_37 = (inputs)[csharp2cuda_temp_38];
    }
#line 2557 "WindowModule.cs"
    const MathBlockSlot* fill_input = csharp2cuda_temp_37;
#line 2558 "WindowModule.cs"
    int count = (first)->count;
#line 2559 "WindowModule.cs"
    int width = 0;
#line 2560 "WindowModule.cs"
#line 2560 "WindowModule.cs"
    bool csharp2cuda_temp_39;
#line 2560 "WindowModule.cs"
    if (((((void*)(second))) != (((void*)(nullptr)))))
    {
#line 2560 "WindowModule.cs"
        int csharp2cuda_temp_40 = (second)->count;
#line 2560 "WindowModule.cs"
        csharp2cuda_temp_39 = ((csharp2cuda_temp_40) != (count));
    }
    else
    {
#line 2560 "WindowModule.cs"
        csharp2cuda_temp_39 = false;
    }
#line 2560 "WindowModule.cs"
    bool csharp2cuda_temp_41;
#line 2560 "WindowModule.cs"
    if (!(csharp2cuda_temp_39))
    {
#line 2560 "WindowModule.cs"
        bool csharp2cuda_temp_42;
#line 2560 "WindowModule.cs"
        if (((((void*)(presence))) != (((void*)(nullptr)))))
        {
#line 2560 "WindowModule.cs"
            int csharp2cuda_temp_43 = (presence)->count;
#line 2560 "WindowModule.cs"
            csharp2cuda_temp_42 = ((csharp2cuda_temp_43) != (count));
        }
        else
        {
#line 2560 "WindowModule.cs"
            csharp2cuda_temp_42 = false;
        }
#line 2560 "WindowModule.cs"
        csharp2cuda_temp_41 = csharp2cuda_temp_42;
    }
    else
    {
#line 2560 "WindowModule.cs"
        csharp2cuda_temp_41 = true;
    }
    if (csharp2cuda_temp_41)
    {
#line 2561 "WindowModule.cs"
#line 2561 "WindowModule.cs"
        bool* csharp2cuda_temp_44 = &(valid);
        (*(csharp2cuda_temp_44) = false);
    }
#line 2562 "WindowModule.cs"
#line 2562 "WindowModule.cs"
    float csharp2cuda_temp_45 = (width_input)->scalar_value;
#line 2562 "WindowModule.cs"
    int* csharp2cuda_temp_46 = &(width);
#line 2562 "WindowModule.cs"
    bool csharp2cuda_temp_47 = mathblocks_sequence_positive_integer(csharp2cuda_temp_45, csharp2cuda_temp_46);
#line 2562 "WindowModule.cs"
    bool csharp2cuda_temp_48;
#line 2562 "WindowModule.cs"
    if (!((!(csharp2cuda_temp_47))))
    {
#line 2562 "WindowModule.cs"
        csharp2cuda_temp_48 = ((width) > (count));
    }
    else
    {
#line 2562 "WindowModule.cs"
        csharp2cuda_temp_48 = true;
    }
    if (csharp2cuda_temp_48)
    {
#line 2563 "WindowModule.cs"
#line 2563 "WindowModule.cs"
        bool* csharp2cuda_temp_49 = &(valid);
        (*(csharp2cuda_temp_49) = false);
    }
#line 2564 "WindowModule.cs"
    float csharp2cuda_temp_50;
#line 2564 "WindowModule.cs"
    if (masked)
    {
#line 2564 "WindowModule.cs"
        csharp2cuda_temp_50 = (missing_input)->scalar_value;
    }
    else
    {
#line 2564 "WindowModule.cs"
        csharp2cuda_temp_50 = 0.0f;
    }
#line 2564 "WindowModule.cs"
    float missing_value = csharp2cuda_temp_50;
#line 2565 "WindowModule.cs"
#line 2565 "WindowModule.cs"
    bool csharp2cuda_temp_51;
#line 2565 "WindowModule.cs"
    if (masked)
    {
#line 2565 "WindowModule.cs"
        bool csharp2cuda_temp_52;
#line 2565 "WindowModule.cs"
        if (!((!(((missing_value) >= (0.0f))))))
        {
#line 2565 "WindowModule.cs"
            csharp2cuda_temp_52 = (!(((missing_value) < (((float)(width))))));
        }
        else
        {
#line 2565 "WindowModule.cs"
            csharp2cuda_temp_52 = true;
        }
#line 2565 "WindowModule.cs"
        bool csharp2cuda_temp_53;
#line 2565 "WindowModule.cs"
        if (!(csharp2cuda_temp_52))
        {
#line 2565 "WindowModule.cs"
            csharp2cuda_temp_53 = ((missing_value) != (truncf(missing_value)));
        }
        else
        {
#line 2565 "WindowModule.cs"
            csharp2cuda_temp_53 = true;
        }
#line 2565 "WindowModule.cs"
        csharp2cuda_temp_51 = csharp2cuda_temp_53;
    }
    else
    {
#line 2565 "WindowModule.cs"
        csharp2cuda_temp_51 = false;
    }
    if (csharp2cuda_temp_51)
    {
#line 2566 "WindowModule.cs"
#line 2566 "WindowModule.cs"
        bool* csharp2cuda_temp_54 = &(valid);
        (*(csharp2cuda_temp_54) = false);
    }
#line 2567 "WindowModule.cs"
#line 2567 "WindowModule.cs"
    bool csharp2cuda_temp_55 = mathblocks_result_fits(output, ((long long)(count)));
    if ((!(csharp2cuda_temp_55)))
    {
#line 2568 "WindowModule.cs"
#line 2568 "WindowModule.cs"
        bool* csharp2cuda_temp_56 = &(valid);
        (*(csharp2cuda_temp_56) = false);
    }
#line 2569 "WindowModule.cs"
    bool order = mathblocks_window_is_order(source);
#line 2570 "WindowModule.cs"
    bool terms = mathblocks_window_has_terms(source);
#line 2571 "WindowModule.cs"
    long long required = ((long long)(0));
#line 2572 "WindowModule.cs"
    if (valid)
    {
#line 2573 "WindowModule.cs"
#line 2573 "WindowModule.cs"
        long long* csharp2cuda_temp_57 = &(required);
#line 2573 "WindowModule.cs"
        long long csharp2cuda_temp_58;
#line 2573 "WindowModule.cs"
        if (order)
        {
#line 2573 "WindowModule.cs"
            csharp2cuda_temp_58 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_ScratchValues_c0017f4fb8193d2b(((long long)(count)), ((long long)(width)), blockDim.x);
        }
        else
        {
#line 2575 "WindowModule.cs"
            long long csharp2cuda_temp_59;
#line 2575 "WindowModule.cs"
            if (terms)
            {
#line 2575 "WindowModule.cs"
                csharp2cuda_temp_59 = ((long long)(width));
            }
            else
            {
#line 2577 "WindowModule.cs"
                long long csharp2cuda_temp_60;
#line 2577 "WindowModule.cs"
                if (masked)
                {
#line 2577 "WindowModule.cs"
                    csharp2cuda_temp_60 = 0LL;
                }
                else
                {
#line 2577 "WindowModule.cs"
                    csharp2cuda_temp_60 = mathblocks_window_scratch_count(source, width);
                }
#line 2575 "WindowModule.cs"
                csharp2cuda_temp_59 = csharp2cuda_temp_60;
            }
#line 2573 "WindowModule.cs"
            csharp2cuda_temp_58 = csharp2cuda_temp_59;
        }
        (*(csharp2cuda_temp_57) = csharp2cuda_temp_58);
    }
#line 2578 "WindowModule.cs"
    long long csharp2cuda_temp_61;
#line 2578 "WindowModule.cs"
    if (((scratch_capacity) < (0)))
    {
#line 2578 "WindowModule.cs"
        csharp2cuda_temp_61 = required;
    }
    else
    {
#line 2578 "WindowModule.cs"
        csharp2cuda_temp_61 = ((long long)(scratch_capacity));
    }
#line 2578 "WindowModule.cs"
    long long capacity = csharp2cuda_temp_61;
#line 2579 "WindowModule.cs"
#line 2579 "WindowModule.cs"
    bool csharp2cuda_temp_62;
#line 2579 "WindowModule.cs"
    if (!(((required) > (capacity))))
    {
#line 2579 "WindowModule.cs"
        bool csharp2cuda_temp_63;
#line 2579 "WindowModule.cs"
        if (((required) > (((long long)(0)))))
        {
#line 2579 "WindowModule.cs"
            unsigned long long csharp2cuda_temp_64 = (output)->scratch_pointer;
#line 2579 "WindowModule.cs"
            csharp2cuda_temp_63 = ((csharp2cuda_temp_64) == (((unsigned long long)(0))));
        }
        else
        {
#line 2579 "WindowModule.cs"
            csharp2cuda_temp_63 = false;
        }
#line 2579 "WindowModule.cs"
        csharp2cuda_temp_62 = csharp2cuda_temp_63;
    }
    else
    {
#line 2579 "WindowModule.cs"
        csharp2cuda_temp_62 = true;
    }
    if (csharp2cuda_temp_62)
    {
#line 2580 "WindowModule.cs"
#line 2580 "WindowModule.cs"
        bool* csharp2cuda_temp_65 = &(valid);
        (*(csharp2cuda_temp_65) = false);
    }
#line 2581 "WindowModule.cs"
    if (((phase) != (2)))
    {
#line 2582 "WindowModule.cs"
        mathblocks_window_publish(output, valid, count, thread);
    }
#line 2583 "WindowModule.cs"
#line 2583 "WindowModule.cs"
    bool csharp2cuda_temp_66;
#line 2583 "WindowModule.cs"
    if (!((!(valid))))
    {
#line 2583 "WindowModule.cs"
        csharp2cuda_temp_66 = ((phase) == (1));
    }
    else
    {
#line 2583 "WindowModule.cs"
        csharp2cuda_temp_66 = true;
    }
    if (csharp2cuda_temp_66)
    {
#line 2584 "WindowModule.cs"
        return;
    }
#line 2587 "WindowModule.cs"
    if (((phase) == (0)))
    {
#line 2588 "WindowModule.cs"
        __syncthreads();
    }
#line 2590 "WindowModule.cs"
    int missing = csharp2cuda_f64_to_i32(missing_value);
#line 2591 "WindowModule.cs"
    float csharp2cuda_temp_67;
#line 2591 "WindowModule.cs"
    if (sibling)
    {
#line 2591 "WindowModule.cs"
        csharp2cuda_temp_67 = 0.0f;
    }
    else
    {
#line 2591 "WindowModule.cs"
        csharp2cuda_temp_67 = (fill_input)->scalar_value;
    }
#line 2591 "WindowModule.cs"
    float fill = csharp2cuda_temp_67;
#line 2592 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_68 = (first)->data_pointer;
#line 2592 "WindowModule.cs"
    float* a = ((float*)(csharp2cuda_temp_68));
#line 2593 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_69 = (first)->data_pointer;
#line 2593 "WindowModule.cs"
    int* flags = ((int*)(csharp2cuda_temp_69));
#line 2594 "WindowModule.cs"
    float* csharp2cuda_temp_70;
#line 2594 "WindowModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 2594 "WindowModule.cs"
        csharp2cuda_temp_70 = ((float*)(nullptr));
    }
    else
    {
#line 2594 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_71 = (second)->data_pointer;
#line 2594 "WindowModule.cs"
        csharp2cuda_temp_70 = ((float*)(csharp2cuda_temp_71));
    }
#line 2594 "WindowModule.cs"
    float* b = csharp2cuda_temp_70;
#line 2595 "WindowModule.cs"
    int* csharp2cuda_temp_72;
#line 2595 "WindowModule.cs"
    if (((((void*)(presence))) == (((void*)(nullptr)))))
    {
#line 2595 "WindowModule.cs"
        csharp2cuda_temp_72 = ((int*)(nullptr));
    }
    else
    {
#line 2595 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_73 = (presence)->data_pointer;
#line 2595 "WindowModule.cs"
        csharp2cuda_temp_72 = ((int*)(csharp2cuda_temp_73));
    }
#line 2595 "WindowModule.cs"
    int* present = csharp2cuda_temp_72;
#line 2596 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_74 = (output)->data_pointer;
#line 2596 "WindowModule.cs"
    float* result = ((float*)(csharp2cuda_temp_74));
#line 2597 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_75 = (output)->data_pointer;
#line 2597 "WindowModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_75));
#line 2598 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_76 = (output)->scratch_pointer;
#line 2598 "WindowModule.cs"
    float* scratch = csharp2cuda_pointer_add(((float*)(csharp2cuda_temp_76)), csharp2cuda_i32_mul(thread, csharp2cuda_i32_from_bits(capacity)));
#line 2600 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_77 = (output)->scratch_pointer;
#line 2600 "WindowModule.cs"
    float* strided_scratch = csharp2cuda_pointer_add(((float*)(csharp2cuda_temp_77)), thread);
#line 2601 "WindowModule.cs"
    int scratch_stride = threads;
#line 2602 "WindowModule.cs"
    if (order)
#line 2603 "WindowModule.cs"
    {
#line 2604 "WindowModule.cs"
        int lanes = blockDim.x;
#line 2605 "WindowModule.cs"
        int block = csharp2cuda_i32_div(thread, lanes);
#line 2606 "WindowModule.cs"
#line 2611 "WindowModule.cs"
        float csharp2cuda_temp_78;
#line 2611 "WindowModule.cs"
        if (((source) == (48)))
        {
#line 2611 "WindowModule.cs"
            csharp2cuda_temp_78 = (first_parameter)->scalar_value;
        }
        else
        {
#line 2611 "WindowModule.cs"
            csharp2cuda_temp_78 = 0.5f;
        }
#line 2616 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_79 = (output)->scratch_pointer;
#line 2617 "WindowModule.cs"
        int csharp2cuda_temp_80 = csharp2cuda_i32_rem(thread, lanes);
#line 2620 "WindowModule.cs"
        int csharp2cuda_temp_81 = csharp2cuda_i32_div(threads, lanes);
        mathblocks_window_order_rows(source, a, count, width, csharp2cuda_temp_78, fill, sibling, result, boolean_result, csharp2cuda_pointer_add(((unsigned char*)(csharp2cuda_temp_79)), csharp2cuda_i32_from_bits(csharp2cuda_i64_mul(csharp2cuda_i64_mul(csharp2cuda_i64_mul(((long long)(block)), ((long long)(lanes))), capacity), ((long long)(4))))), csharp2cuda_temp_80, lanes, block, csharp2cuda_temp_81, false, present, missing, output);
#line 2625 "WindowModule.cs"
        return;
    }
#line 2627 "WindowModule.cs"
#line 2627 "WindowModule.cs"
    bool csharp2cuda_temp_82;
#line 2627 "WindowModule.cs"
    if ((!(masked)))
    {
#line 2627 "WindowModule.cs"
        bool csharp2cuda_temp_83;
#line 2627 "WindowModule.cs"
        if (!(((source) == (4))))
        {
#line 2627 "WindowModule.cs"
            csharp2cuda_temp_83 = ((source) == (30));
        }
        else
        {
#line 2627 "WindowModule.cs"
            csharp2cuda_temp_83 = true;
        }
#line 2627 "WindowModule.cs"
        csharp2cuda_temp_82 = csharp2cuda_temp_83;
    }
    else
    {
#line 2627 "WindowModule.cs"
        csharp2cuda_temp_82 = false;
    }
    if (csharp2cuda_temp_82)
#line 2628 "WindowModule.cs"
    {
#line 2629 "WindowModule.cs"
#line 2635 "WindowModule.cs"
        float csharp2cuda_temp_84;
#line 2635 "WindowModule.cs"
        if (((source) == (30)))
        {
#line 2635 "WindowModule.cs"
            csharp2cuda_temp_84 = (first_parameter)->scalar_value;
        }
        else
        {
#line 2635 "WindowModule.cs"
            csharp2cuda_temp_84 = 0.0f;
        }
#line 2640 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_85 = (output)->scratch_pointer;
#line 2640 "WindowModule.cs"
        int csharp2cuda_temp_86 = csharp2cuda_i32_rem(thread, blockDim.x);
        mathblocks_window_pair_count_rows(source, a, b, count, width, csharp2cuda_temp_84, fill, sibling, result, boolean_result, csharp2cuda_pointer_add(((float*)(csharp2cuda_temp_85)), csharp2cuda_i32_mul(csharp2cuda_i32_sub(thread, csharp2cuda_temp_86), csharp2cuda_i32_from_bits(capacity))), thread, threads, output);
#line 2644 "WindowModule.cs"
        return;
    }
#line 2646 "WindowModule.cs"
    if (terms)
#line 2647 "WindowModule.cs"
    {
#line 2648 "WindowModule.cs"
#line 2655 "WindowModule.cs"
        float csharp2cuda_temp_87;
#line 2655 "WindowModule.cs"
        if (((((void*)(first_parameter))) == (((void*)(nullptr)))))
        {
#line 2655 "WindowModule.cs"
            csharp2cuda_temp_87 = 0.0f;
        }
        else
        {
#line 2655 "WindowModule.cs"
            csharp2cuda_temp_87 = (first_parameter)->scalar_value;
        }
#line 2658 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_88 = (output)->scratch_pointer;
        mathblocks_window_term_rows(source, a, present, count, width, missing, csharp2cuda_temp_87, thread, threads, ((float*)(csharp2cuda_temp_88)), csharp2cuda_i32_from_bits(capacity), fill, sibling, result, boolean_result, output);
#line 2665 "WindowModule.cs"
        return;
    }
#line 2667 "WindowModule.cs"
#line 2667 "WindowModule.cs"
    bool csharp2cuda_temp_89;
#line 2667 "WindowModule.cs"
    if ((!(masked)))
    {
#line 2667 "WindowModule.cs"
        csharp2cuda_temp_89 = ((source) == (2));
    }
    else
    {
#line 2667 "WindowModule.cs"
        csharp2cuda_temp_89 = false;
    }
    if (csharp2cuda_temp_89)
#line 2668 "WindowModule.cs"
    {
#line 2670 "WindowModule.cs"
        long long share = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(count)), ((long long)(threads))), ((long long)(1))), ((long long)(threads)));
#line 2671 "WindowModule.cs"
        long long begin = csharp2cuda_i64_mul(((long long)(thread)), share);
#line 2672 "WindowModule.cs"
        if (((begin) >= (((long long)(count)))))
        {
#line 2673 "WindowModule.cs"
            return;
        }
#line 2674 "WindowModule.cs"
        long long csharp2cuda_temp_90;
#line 2674 "WindowModule.cs"
        if (((csharp2cuda_i64_sub(((long long)(count)), begin)) < (share)))
        {
#line 2674 "WindowModule.cs"
            csharp2cuda_temp_90 = ((long long)(count));
        }
        else
        {
#line 2674 "WindowModule.cs"
            csharp2cuda_temp_90 = csharp2cuda_i64_add(begin, share);
        }
#line 2674 "WindowModule.cs"
        long long stop = csharp2cuda_temp_90;
#line 2675 "WindowModule.cs"
        mathblocks_window_distance_rows(a, b, width, csharp2cuda_i32_from_bits(begin), csharp2cuda_i32_from_bits(stop), fill, sibling, result, boolean_result, ((unsigned int*)(scratch)));
#line 2677 "WindowModule.cs"
        mathblocks_window_clear_owned(a, csharp2cuda_i32_from_bits(begin), csharp2cuda_i32_from_bits(stop), output);
#line 2678 "WindowModule.cs"
        mathblocks_window_clear_owned(b, csharp2cuda_i32_from_bits(begin), csharp2cuda_i32_from_bits(stop), output);
#line 2679 "WindowModule.cs"
        return;
    }
#line 2681 "WindowModule.cs"
#line 2681 "WindowModule.cs"
    bool csharp2cuda_temp_91;
#line 2681 "WindowModule.cs"
    if ((!(masked)))
    {
#line 2681 "WindowModule.cs"
        bool csharp2cuda_temp_92;
#line 2681 "WindowModule.cs"
        if (!(((source) == (21))))
        {
#line 2681 "WindowModule.cs"
            csharp2cuda_temp_92 = ((source) == (15));
        }
        else
        {
#line 2681 "WindowModule.cs"
            csharp2cuda_temp_92 = true;
        }
#line 2681 "WindowModule.cs"
        bool csharp2cuda_temp_93;
#line 2681 "WindowModule.cs"
        if (!(csharp2cuda_temp_92))
        {
#line 2681 "WindowModule.cs"
            csharp2cuda_temp_93 = ((source) >= (53));
        }
        else
        {
#line 2681 "WindowModule.cs"
            csharp2cuda_temp_93 = true;
        }
#line 2681 "WindowModule.cs"
        csharp2cuda_temp_91 = csharp2cuda_temp_93;
    }
    else
    {
#line 2681 "WindowModule.cs"
        csharp2cuda_temp_91 = false;
    }
    if (csharp2cuda_temp_91)
#line 2682 "WindowModule.cs"
    {
#line 2684 "WindowModule.cs"
        long long rows_per_thread = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(count)), ((long long)(threads))), ((long long)(1))), ((long long)(threads)));
#line 2685 "WindowModule.cs"
        long long first_row = csharp2cuda_i64_mul(((long long)(thread)), rows_per_thread);
#line 2686 "WindowModule.cs"
        if (((first_row) >= (((long long)(count)))))
        {
#line 2687 "WindowModule.cs"
            return;
        }
#line 2688 "WindowModule.cs"
        long long csharp2cuda_temp_94;
#line 2688 "WindowModule.cs"
        if (((csharp2cuda_i64_sub(((long long)(count)), first_row)) < (rows_per_thread)))
        {
#line 2688 "WindowModule.cs"
            csharp2cuda_temp_94 = ((long long)(count));
        }
        else
        {
#line 2688 "WindowModule.cs"
            csharp2cuda_temp_94 = csharp2cuda_i64_add(first_row, rows_per_thread);
        }
#line 2688 "WindowModule.cs"
        long long last_row = csharp2cuda_temp_94;
#line 2689 "WindowModule.cs"
        if (((source) == (21)))
#line 2690 "WindowModule.cs"
        {
#line 2691 "WindowModule.cs"
            mathblocks_window_spearman_rows(a, b, width, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), fill, sibling, result, boolean_result, strided_scratch, scratch_stride);
#line 2703 "WindowModule.cs"
            mathblocks_window_clear_owned(b, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), output);
        }
        else
        {
#line 2705 "WindowModule.cs"
            if (((source) == (15)))
#line 2706 "WindowModule.cs"
            {
#line 2707 "WindowModule.cs"
                mathblocks_window_pseudomedian_rows(a, width, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), fill, sibling, result, boolean_result, scratch);
            }
            else
#line 2719 "WindowModule.cs"
            {
#line 2720 "WindowModule.cs"
                mathblocks_window_accurate_rows(source, a, width, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), fill, sibling, result, boolean_result, ((long long*)(scratch)));
            }
        }
#line 2732 "WindowModule.cs"
        mathblocks_window_clear_owned(a, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), output);
#line 2733 "WindowModule.cs"
        return;
    }
#line 2735 "WindowModule.cs"
    bool finite = true;
#line 2736 "WindowModule.cs"
    {
#line 2736 "WindowModule.cs"
        int end = thread;
        while (true)
        {
            if (!(((end) < (count))))
                break;
#line 2737 "WindowModule.cs"
            {
#line 2738 "WindowModule.cs"
                bool row_valid = false;
#line 2739 "WindowModule.cs"
                float value = 0.0f;
#line 2740 "WindowModule.cs"
                if (((end) >= (csharp2cuda_i32_sub(width, 1))))
#line 2741 "WindowModule.cs"
                {
#line 2742 "WindowModule.cs"
                    int start = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
#line 2743 "WindowModule.cs"
                    int window_count = width;
#line 2744 "WindowModule.cs"
                    int rows = width;
#line 2745 "WindowModule.cs"
                    if (masked)
#line 2746 "WindowModule.cs"
                    {
#line 2747 "WindowModule.cs"
#line 2747 "WindowModule.cs"
                        int* csharp2cuda_temp_97 = &(rows);
                        (*(csharp2cuda_temp_97) = 0);
#line 2748 "WindowModule.cs"
                        {
#line 2748 "WindowModule.cs"
                            int index = start;
                            while (true)
                            {
                                if (!(((index) <= (end))))
                                    break;
#line 2749 "WindowModule.cs"
#line 2749 "WindowModule.cs"
                                int* csharp2cuda_temp_99 = &(rows);
#line 2749 "WindowModule.cs"
                                int csharp2cuda_temp_100 = *(csharp2cuda_temp_99);
#line 2749 "WindowModule.cs"
                                int csharp2cuda_temp_101 = (present)[index];
#line 2749 "WindowModule.cs"
                                int csharp2cuda_temp_102;
#line 2749 "WindowModule.cs"
                                if (((csharp2cuda_temp_101) != (0)))
                                {
#line 2749 "WindowModule.cs"
                                    csharp2cuda_temp_102 = 1;
                                }
                                else
                                {
#line 2749 "WindowModule.cs"
                                    csharp2cuda_temp_102 = 0;
                                }
                                (*(csharp2cuda_temp_99) = csharp2cuda_i32_add(csharp2cuda_temp_100, csharp2cuda_temp_102));
#line 2748 "WindowModule.cs"
                                int* csharp2cuda_temp_98 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_98));
                            }
                        }
#line 2750 "WindowModule.cs"
#line 2750 "WindowModule.cs"
                        int csharp2cuda_temp_103 = (present)[end];
#line 2750 "WindowModule.cs"
                        bool csharp2cuda_temp_104;
#line 2750 "WindowModule.cs"
                        if (!(((csharp2cuda_temp_103) == (0))))
                        {
#line 2750 "WindowModule.cs"
                            csharp2cuda_temp_104 = ((csharp2cuda_i32_sub(width, rows)) > (missing));
                        }
                        else
                        {
#line 2750 "WindowModule.cs"
                            csharp2cuda_temp_104 = true;
                        }
                        if (csharp2cuda_temp_104)
                        {
#line 2751 "WindowModule.cs"
#line 2751 "WindowModule.cs"
                            int* csharp2cuda_temp_105 = &(window_count);
                            (*(csharp2cuda_temp_105) = csharp2cuda_i32_neg(1));
                        }
                    }
#line 2753 "WindowModule.cs"
                    if (((window_count) >= (0)))
#line 2754 "WindowModule.cs"
                    {
#line 2755 "WindowModule.cs"
                        float* window_a = csharp2cuda_pointer_add(a, start);
#line 2756 "WindowModule.cs"
                        float* csharp2cuda_temp_106;
#line 2756 "WindowModule.cs"
                        if (((((void*)(b))) == (((void*)(nullptr)))))
                        {
#line 2756 "WindowModule.cs"
                            csharp2cuda_temp_106 = a;
                        }
                        else
                        {
#line 2756 "WindowModule.cs"
                            csharp2cuda_temp_106 = csharp2cuda_pointer_add(b, start);
                        }
#line 2756 "WindowModule.cs"
                        float* window_b = csharp2cuda_temp_106;
#line 2757 "WindowModule.cs"
                        int* window_flags = csharp2cuda_pointer_add(flags, start);
#line 2758 "WindowModule.cs"
#line 2758 "WindowModule.cs"
                        bool* csharp2cuda_temp_107 = &(row_valid);
#line 2764 "WindowModule.cs"
                        int* csharp2cuda_temp_108;
#line 2764 "WindowModule.cs"
                        if (masked)
                        {
#line 2764 "WindowModule.cs"
                            csharp2cuda_temp_108 = csharp2cuda_pointer_add(present, start);
                        }
                        else
                        {
#line 2764 "WindowModule.cs"
                            csharp2cuda_temp_108 = ((int*)(nullptr));
                        }
#line 2769 "WindowModule.cs"
                        float* csharp2cuda_temp_109 = &(value);
#line 2758 "WindowModule.cs"
                        bool csharp2cuda_temp_110 = mathblocks_window_value(source, window_a, window_b, window_flags, window_count, csharp2cuda_temp_108, rows, first_parameter, second_parameter, scratch, csharp2cuda_temp_109);
                        (*(csharp2cuda_temp_107) = csharp2cuda_temp_110);
                    }
                }
#line 2773 "WindowModule.cs"
#line 2773 "WindowModule.cs"
                bool* csharp2cuda_temp_111 = &(finite);
#line 2773 "WindowModule.cs"
                bool csharp2cuda_temp_112;
#line 2773 "WindowModule.cs"
                if (finite)
                {
#line 2773 "WindowModule.cs"
                    bool csharp2cuda_temp_113;
#line 2773 "WindowModule.cs"
                    if (!(((source) == (25))))
                    {
#line 2773 "WindowModule.cs"
                        float csharp2cuda_temp_114 = (a)[end];
#line 2773 "WindowModule.cs"
                        csharp2cuda_temp_113 = isfinite(csharp2cuda_temp_114);
                    }
                    else
                    {
#line 2773 "WindowModule.cs"
                        csharp2cuda_temp_113 = true;
                    }
#line 2773 "WindowModule.cs"
                    csharp2cuda_temp_112 = csharp2cuda_temp_113;
                }
                else
                {
#line 2773 "WindowModule.cs"
                    csharp2cuda_temp_112 = false;
                }
#line 2773 "WindowModule.cs"
                bool csharp2cuda_temp_115;
#line 2773 "WindowModule.cs"
                if (csharp2cuda_temp_112)
                {
#line 2773 "WindowModule.cs"
                    bool csharp2cuda_temp_116;
#line 2773 "WindowModule.cs"
                    if (!(((((void*)(b))) == (((void*)(nullptr))))))
                    {
#line 2773 "WindowModule.cs"
                        float csharp2cuda_temp_117 = (b)[end];
#line 2773 "WindowModule.cs"
                        csharp2cuda_temp_116 = isfinite(csharp2cuda_temp_117);
                    }
                    else
                    {
#line 2773 "WindowModule.cs"
                        csharp2cuda_temp_116 = true;
                    }
#line 2773 "WindowModule.cs"
                    csharp2cuda_temp_115 = csharp2cuda_temp_116;
                }
                else
                {
#line 2773 "WindowModule.cs"
                    csharp2cuda_temp_115 = false;
                }
                (*(csharp2cuda_temp_111) = csharp2cuda_temp_115);
#line 2774 "WindowModule.cs"
                if (sibling)
                {
#line 2775 "WindowModule.cs"
#line 2775 "WindowModule.cs"
                    int* csharp2cuda_temp_118 = &((boolean_result)[end]);
                    (*(csharp2cuda_temp_118) = row_valid);
                }
                else
                {
#line 2777 "WindowModule.cs"
#line 2777 "WindowModule.cs"
                    float* csharp2cuda_temp_119 = &((result)[end]);
#line 2777 "WindowModule.cs"
                    float csharp2cuda_temp_120;
#line 2777 "WindowModule.cs"
                    if (row_valid)
                    {
#line 2777 "WindowModule.cs"
                        csharp2cuda_temp_120 = value;
                    }
                    else
                    {
#line 2777 "WindowModule.cs"
                        csharp2cuda_temp_120 = fill;
                    }
                    (*(csharp2cuda_temp_119) = csharp2cuda_temp_120);
                }
            }
#line 2736 "WindowModule.cs"
            int* csharp2cuda_temp_95 = &(end);
#line 2736 "WindowModule.cs"
            int csharp2cuda_temp_96 = *(csharp2cuda_temp_95);
            (*(csharp2cuda_temp_95) = csharp2cuda_i32_add(csharp2cuda_temp_96, threads));
        }
    }
#line 2779 "WindowModule.cs"
    if ((!(finite)))
    {
#line 2780 "WindowModule.cs"
        atomicExch(&((output)->valid), 0);
    }
}

#line 205 "WindowModule.cs"
__device__ long long mathblocks_window_scratch_count(int source, int width)
#line 207 "WindowModule.cs"
{
#line 208 "WindowModule.cs"
    long long count = ((long long)(width));
#line 209 "WindowModule.cs"
    switch (source)
    {
#line 211 "WindowModule.cs"
        case 2:
        case 15:
        case 21:
#line 214 "WindowModule.cs"
            return csharp2cuda_i64_mul(count, ((long long)(2)));
#line 215 "WindowModule.cs"
        case 4:
#line 216 "WindowModule.cs"
            return ((long long)(12));
#line 217 "WindowModule.cs"
        case 30:
#line 218 "WindowModule.cs"
            return ((long long)(4));
#line 219 "WindowModule.cs"
        case 22:
#line 220 "WindowModule.cs"
            return csharp2cuda_i64_mul(count, csharp2cuda_i64_sub(count, ((long long)(1))));
#line 221 "WindowModule.cs"
        case 53:
        case 54:
#line 223 "WindowModule.cs"
            return ((long long)(118));
#line 224 "WindowModule.cs"
        case 55:
        case 56:
        case 57:
        case 58:
#line 228 "WindowModule.cs"
            return ((long long)(236));
#line 229 "WindowModule.cs"
        default:
#line 230 "WindowModule.cs"
            return ((long long)(0));
    }
}

#line 268 "WindowModule.cs"
__device__ float mathblocks_window_scratch_median(float* scratch, int count)
#line 270 "WindowModule.cs"
{
#line 271 "WindowModule.cs"
    float* sorted = mathblocks_stable_merge_sort(scratch, csharp2cuda_pointer_add(scratch, count), count, false);
#line 272 "WindowModule.cs"
    return mathblocks_statistics_sorted_quantile(sorted, count, 0.5f);
}

#line 180 "WindowModule.cs"
__device__ int mathblocks_window_series_count(int source)
#line 182 "WindowModule.cs"
{
#line 183 "WindowModule.cs"
    switch (source)
    {
#line 185 "WindowModule.cs"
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
#line 197 "WindowModule.cs"
            return 2;
#line 198 "WindowModule.cs"
        default:
#line 199 "WindowModule.cs"
            return 1;
    }
}

#line 147 "WindowModule.cs"
__device__ int mathblocks_window_source_arity(int source)
#line 149 "WindowModule.cs"
{
#line 150 "WindowModule.cs"
    switch (source)
    {
#line 152 "WindowModule.cs"
        case 34:
#line 153 "WindowModule.cs"
            return 3;
#line 154 "WindowModule.cs"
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
#line 174 "WindowModule.cs"
            return 2;
#line 175 "WindowModule.cs"
        default:
#line 176 "WindowModule.cs"
            return 1;
    }
}

#line 2236 "WindowModule.cs"
__device__ void mathblocks_window_spearman_rows(
    const float* a,
    const float* b,
    int width,
    int first_row,
    int last_row,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    float* ranks,
    int stride)
#line 2249 "WindowModule.cs"
{
#line 2250 "WindowModule.cs"
    float* x_ranks = ranks;
#line 2251 "WindowModule.cs"
    float* y_ranks = csharp2cuda_pointer_add(ranks, csharp2cuda_i32_mul(width, stride));
#line 2252 "WindowModule.cs"
    int begin = csharp2cuda_i32_sub(first_row, csharp2cuda_i32_sub(width, 1));
#line 2253 "WindowModule.cs"
    if (((begin) < (0)))
    {
#line 2254 "WindowModule.cs"
#line 2254 "WindowModule.cs"
        int* csharp2cuda_temp_0 = &(begin);
        (*(csharp2cuda_temp_0) = 0);
    }
#line 2255 "WindowModule.cs"
    int slot = csharp2cuda_i32_rem(begin, width);
#line 2256 "WindowModule.cs"
    {
#line 2256 "WindowModule.cs"
        int row = begin;
        while (true)
        {
            if (!(((row) < (last_row))))
                break;
#line 2257 "WindowModule.cs"
            {
#line 2258 "WindowModule.cs"
                float x = (a)[row];
#line 2259 "WindowModule.cs"
                float y = (b)[row];
#line 2260 "WindowModule.cs"
                int leaving = csharp2cuda_i32_sub(row, width);
#line 2261 "WindowModule.cs"
                bool full = ((leaving) >= (begin));
#line 2262 "WindowModule.cs"
                float csharp2cuda_temp_2;
#line 2262 "WindowModule.cs"
                if (full)
                {
#line 2262 "WindowModule.cs"
                    csharp2cuda_temp_2 = (a)[leaving];
                }
                else
                {
#line 2262 "WindowModule.cs"
                    csharp2cuda_temp_2 = 0.0f;
                }
#line 2262 "WindowModule.cs"
                float old_x = csharp2cuda_temp_2;
#line 2263 "WindowModule.cs"
                float csharp2cuda_temp_3;
#line 2263 "WindowModule.cs"
                if (full)
                {
#line 2263 "WindowModule.cs"
                    csharp2cuda_temp_3 = (b)[leaving];
                }
                else
                {
#line 2263 "WindowModule.cs"
                    csharp2cuda_temp_3 = 0.0f;
                }
#line 2263 "WindowModule.cs"
                float old_y = csharp2cuda_temp_3;
#line 2264 "WindowModule.cs"
                int csharp2cuda_temp_4;
#line 2264 "WindowModule.cs"
                if (((csharp2cuda_i32_sub(row, begin)) < (csharp2cuda_i32_sub(width, 1))))
                {
#line 2264 "WindowModule.cs"
                    csharp2cuda_temp_4 = csharp2cuda_i32_sub(row, begin);
                }
                else
                {
#line 2264 "WindowModule.cs"
                    csharp2cuda_temp_4 = csharp2cuda_i32_sub(width, 1);
                }
#line 2264 "WindowModule.cs"
                int members = csharp2cuda_temp_4;
#line 2265 "WindowModule.cs"
                int x_less = 0;
#line 2266 "WindowModule.cs"
                int y_less = 0;
#line 2267 "WindowModule.cs"
                int x_equal = 0;
#line 2268 "WindowModule.cs"
                int y_equal = 0;
#line 2269 "WindowModule.cs"
                long long xy = ((long long)(0));
#line 2270 "WindowModule.cs"
                long long xx = ((long long)(0));
#line 2271 "WindowModule.cs"
                long long yy = ((long long)(0));
#line 2272 "WindowModule.cs"
                int other = csharp2cuda_i32_sub(slot, members);
#line 2273 "WindowModule.cs"
                if (((other) < (0)))
                {
#line 2274 "WindowModule.cs"
#line 2274 "WindowModule.cs"
                    int* csharp2cuda_temp_5 = &(other);
#line 2274 "WindowModule.cs"
                    int csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
                    (*(csharp2cuda_temp_5) = csharp2cuda_i32_add(csharp2cuda_temp_6, width));
                }
#line 2275 "WindowModule.cs"
                {
#line 2275 "WindowModule.cs"
                    int index = csharp2cuda_i32_sub(row, members);
                    while (true)
                    {
                        if (!(((index) < (row))))
                            break;
#line 2276 "WindowModule.cs"
                        {
#line 2277 "WindowModule.cs"
                            float member_x = (a)[index];
#line 2278 "WindowModule.cs"
                            float member_y = (b)[index];
#line 2279 "WindowModule.cs"
                            int csharp2cuda_temp_8;
#line 2279 "WindowModule.cs"
                            if (((x) < (member_x)))
                            {
#line 2279 "WindowModule.cs"
                                csharp2cuda_temp_8 = 2;
                            }
                            else
                            {
#line 2279 "WindowModule.cs"
                                csharp2cuda_temp_8 = 0;
                            }
#line 2279 "WindowModule.cs"
                            int csharp2cuda_temp_9;
#line 2279 "WindowModule.cs"
                            if (((x) == (member_x)))
                            {
#line 2279 "WindowModule.cs"
                                csharp2cuda_temp_9 = 1;
                            }
                            else
                            {
#line 2279 "WindowModule.cs"
                                csharp2cuda_temp_9 = 0;
                            }
#line 2279 "WindowModule.cs"
                            int x_change = csharp2cuda_i32_add(csharp2cuda_temp_8, csharp2cuda_temp_9);
#line 2280 "WindowModule.cs"
                            int csharp2cuda_temp_10;
#line 2280 "WindowModule.cs"
                            if (((y) < (member_y)))
                            {
#line 2280 "WindowModule.cs"
                                csharp2cuda_temp_10 = 2;
                            }
                            else
                            {
#line 2280 "WindowModule.cs"
                                csharp2cuda_temp_10 = 0;
                            }
#line 2280 "WindowModule.cs"
                            int csharp2cuda_temp_11;
#line 2280 "WindowModule.cs"
                            if (((y) == (member_y)))
                            {
#line 2280 "WindowModule.cs"
                                csharp2cuda_temp_11 = 1;
                            }
                            else
                            {
#line 2280 "WindowModule.cs"
                                csharp2cuda_temp_11 = 0;
                            }
#line 2280 "WindowModule.cs"
                            int y_change = csharp2cuda_i32_add(csharp2cuda_temp_10, csharp2cuda_temp_11);
#line 2281 "WindowModule.cs"
                            if (full)
#line 2282 "WindowModule.cs"
                            {
#line 2283 "WindowModule.cs"
#line 2283 "WindowModule.cs"
                                int* csharp2cuda_temp_12 = &(x_change);
#line 2283 "WindowModule.cs"
                                int csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
#line 2283 "WindowModule.cs"
                                int csharp2cuda_temp_14;
#line 2283 "WindowModule.cs"
                                if (((old_x) < (member_x)))
                                {
#line 2283 "WindowModule.cs"
                                    csharp2cuda_temp_14 = 2;
                                }
                                else
                                {
#line 2283 "WindowModule.cs"
                                    csharp2cuda_temp_14 = 0;
                                }
#line 2283 "WindowModule.cs"
                                int csharp2cuda_temp_15;
#line 2283 "WindowModule.cs"
                                if (((old_x) == (member_x)))
                                {
#line 2283 "WindowModule.cs"
                                    csharp2cuda_temp_15 = 1;
                                }
                                else
                                {
#line 2283 "WindowModule.cs"
                                    csharp2cuda_temp_15 = 0;
                                }
                                (*(csharp2cuda_temp_12) = csharp2cuda_i32_sub(csharp2cuda_temp_13, csharp2cuda_i32_add(csharp2cuda_temp_14, csharp2cuda_temp_15)));
#line 2284 "WindowModule.cs"
#line 2284 "WindowModule.cs"
                                int* csharp2cuda_temp_16 = &(y_change);
#line 2284 "WindowModule.cs"
                                int csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 2284 "WindowModule.cs"
                                int csharp2cuda_temp_18;
#line 2284 "WindowModule.cs"
                                if (((old_y) < (member_y)))
                                {
#line 2284 "WindowModule.cs"
                                    csharp2cuda_temp_18 = 2;
                                }
                                else
                                {
#line 2284 "WindowModule.cs"
                                    csharp2cuda_temp_18 = 0;
                                }
#line 2284 "WindowModule.cs"
                                int csharp2cuda_temp_19;
#line 2284 "WindowModule.cs"
                                if (((old_y) == (member_y)))
                                {
#line 2284 "WindowModule.cs"
                                    csharp2cuda_temp_19 = 1;
                                }
                                else
                                {
#line 2284 "WindowModule.cs"
                                    csharp2cuda_temp_19 = 0;
                                }
                                (*(csharp2cuda_temp_16) = csharp2cuda_i32_sub(csharp2cuda_temp_17, csharp2cuda_i32_add(csharp2cuda_temp_18, csharp2cuda_temp_19)));
                            }
#line 2286 "WindowModule.cs"
                            float csharp2cuda_temp_20 = (x_ranks)[csharp2cuda_i32_mul(other, stride)];
#line 2286 "WindowModule.cs"
                            int x_rank = csharp2cuda_i32_add(csharp2cuda_f64_to_i32(csharp2cuda_temp_20), x_change);
#line 2287 "WindowModule.cs"
                            float csharp2cuda_temp_21 = (y_ranks)[csharp2cuda_i32_mul(other, stride)];
#line 2287 "WindowModule.cs"
                            int y_rank = csharp2cuda_i32_add(csharp2cuda_f64_to_i32(csharp2cuda_temp_21), y_change);
#line 2288 "WindowModule.cs"
#line 2288 "WindowModule.cs"
                            float* csharp2cuda_temp_22 = &((x_ranks)[csharp2cuda_i32_mul(other, stride)]);
                            (*(csharp2cuda_temp_22) = ((float)(x_rank)));
#line 2289 "WindowModule.cs"
#line 2289 "WindowModule.cs"
                            float* csharp2cuda_temp_23 = &((y_ranks)[csharp2cuda_i32_mul(other, stride)]);
                            (*(csharp2cuda_temp_23) = ((float)(y_rank)));
#line 2290 "WindowModule.cs"
#line 2290 "WindowModule.cs"
                            int* csharp2cuda_temp_24 = &(x_less);
#line 2290 "WindowModule.cs"
                            int csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
#line 2290 "WindowModule.cs"
                            int csharp2cuda_temp_26;
#line 2290 "WindowModule.cs"
                            if (((member_x) < (x)))
                            {
#line 2290 "WindowModule.cs"
                                csharp2cuda_temp_26 = 1;
                            }
                            else
                            {
#line 2290 "WindowModule.cs"
                                csharp2cuda_temp_26 = 0;
                            }
                            (*(csharp2cuda_temp_24) = csharp2cuda_i32_add(csharp2cuda_temp_25, csharp2cuda_temp_26));
#line 2291 "WindowModule.cs"
#line 2291 "WindowModule.cs"
                            int* csharp2cuda_temp_27 = &(y_less);
#line 2291 "WindowModule.cs"
                            int csharp2cuda_temp_28 = *(csharp2cuda_temp_27);
#line 2291 "WindowModule.cs"
                            int csharp2cuda_temp_29;
#line 2291 "WindowModule.cs"
                            if (((member_y) < (y)))
                            {
#line 2291 "WindowModule.cs"
                                csharp2cuda_temp_29 = 1;
                            }
                            else
                            {
#line 2291 "WindowModule.cs"
                                csharp2cuda_temp_29 = 0;
                            }
                            (*(csharp2cuda_temp_27) = csharp2cuda_i32_add(csharp2cuda_temp_28, csharp2cuda_temp_29));
#line 2292 "WindowModule.cs"
#line 2292 "WindowModule.cs"
                            int* csharp2cuda_temp_30 = &(x_equal);
#line 2292 "WindowModule.cs"
                            int csharp2cuda_temp_31 = *(csharp2cuda_temp_30);
#line 2292 "WindowModule.cs"
                            int csharp2cuda_temp_32;
#line 2292 "WindowModule.cs"
                            if (((member_x) == (x)))
                            {
#line 2292 "WindowModule.cs"
                                csharp2cuda_temp_32 = 1;
                            }
                            else
                            {
#line 2292 "WindowModule.cs"
                                csharp2cuda_temp_32 = 0;
                            }
                            (*(csharp2cuda_temp_30) = csharp2cuda_i32_add(csharp2cuda_temp_31, csharp2cuda_temp_32));
#line 2293 "WindowModule.cs"
#line 2293 "WindowModule.cs"
                            int* csharp2cuda_temp_33 = &(y_equal);
#line 2293 "WindowModule.cs"
                            int csharp2cuda_temp_34 = *(csharp2cuda_temp_33);
#line 2293 "WindowModule.cs"
                            int csharp2cuda_temp_35;
#line 2293 "WindowModule.cs"
                            if (((member_y) == (y)))
                            {
#line 2293 "WindowModule.cs"
                                csharp2cuda_temp_35 = 1;
                            }
                            else
                            {
#line 2293 "WindowModule.cs"
                                csharp2cuda_temp_35 = 0;
                            }
                            (*(csharp2cuda_temp_33) = csharp2cuda_i32_add(csharp2cuda_temp_34, csharp2cuda_temp_35));
#line 2294 "WindowModule.cs"
                            long long x_centred = ((long long)(csharp2cuda_i32_sub(x_rank, csharp2cuda_i32_add(width, 1))));
#line 2295 "WindowModule.cs"
                            long long y_centred = ((long long)(csharp2cuda_i32_sub(y_rank, csharp2cuda_i32_add(width, 1))));
#line 2296 "WindowModule.cs"
#line 2296 "WindowModule.cs"
                            long long* csharp2cuda_temp_36 = &(xy);
#line 2296 "WindowModule.cs"
                            long long csharp2cuda_temp_37 = *(csharp2cuda_temp_36);
                            (*(csharp2cuda_temp_36) = csharp2cuda_i64_add(csharp2cuda_temp_37, csharp2cuda_i64_mul(x_centred, y_centred)));
#line 2297 "WindowModule.cs"
#line 2297 "WindowModule.cs"
                            long long* csharp2cuda_temp_38 = &(xx);
#line 2297 "WindowModule.cs"
                            long long csharp2cuda_temp_39 = *(csharp2cuda_temp_38);
                            (*(csharp2cuda_temp_38) = csharp2cuda_i64_add(csharp2cuda_temp_39, csharp2cuda_i64_mul(x_centred, x_centred)));
#line 2298 "WindowModule.cs"
#line 2298 "WindowModule.cs"
                            long long* csharp2cuda_temp_40 = &(yy);
#line 2298 "WindowModule.cs"
                            long long csharp2cuda_temp_41 = *(csharp2cuda_temp_40);
                            (*(csharp2cuda_temp_40) = csharp2cuda_i64_add(csharp2cuda_temp_41, csharp2cuda_i64_mul(y_centred, y_centred)));
#line 2299 "WindowModule.cs"
#line 2299 "WindowModule.cs"
                            int* csharp2cuda_temp_42 = &(other);
#line 2299 "WindowModule.cs"
                            int csharp2cuda_temp_43;
#line 2299 "WindowModule.cs"
                            if (((csharp2cuda_i32_add(other, 1)) == (width)))
                            {
#line 2299 "WindowModule.cs"
                                csharp2cuda_temp_43 = 0;
                            }
                            else
                            {
#line 2299 "WindowModule.cs"
                                csharp2cuda_temp_43 = csharp2cuda_i32_add(other, 1);
                            }
                            (*(csharp2cuda_temp_42) = csharp2cuda_temp_43);
                        }
#line 2275 "WindowModule.cs"
                        int* csharp2cuda_temp_7 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
                    }
                }
#line 2302 "WindowModule.cs"
                int x_own = csharp2cuda_i32_add(csharp2cuda_i32_add(csharp2cuda_i32_mul(2, x_less), x_equal), 2);
#line 2303 "WindowModule.cs"
                int y_own = csharp2cuda_i32_add(csharp2cuda_i32_add(csharp2cuda_i32_mul(2, y_less), y_equal), 2);
#line 2304 "WindowModule.cs"
#line 2304 "WindowModule.cs"
                float* csharp2cuda_temp_44 = &((x_ranks)[csharp2cuda_i32_mul(slot, stride)]);
                (*(csharp2cuda_temp_44) = ((float)(x_own)));
#line 2305 "WindowModule.cs"
#line 2305 "WindowModule.cs"
                float* csharp2cuda_temp_45 = &((y_ranks)[csharp2cuda_i32_mul(slot, stride)]);
                (*(csharp2cuda_temp_45) = ((float)(y_own)));
#line 2306 "WindowModule.cs"
#line 2306 "WindowModule.cs"
                int* csharp2cuda_temp_46 = &(slot);
#line 2306 "WindowModule.cs"
                int csharp2cuda_temp_47;
#line 2306 "WindowModule.cs"
                if (((csharp2cuda_i32_add(slot, 1)) == (width)))
                {
#line 2306 "WindowModule.cs"
                    csharp2cuda_temp_47 = 0;
                }
                else
                {
#line 2306 "WindowModule.cs"
                    csharp2cuda_temp_47 = csharp2cuda_i32_add(slot, 1);
                }
                (*(csharp2cuda_temp_46) = csharp2cuda_temp_47);
#line 2307 "WindowModule.cs"
                if (((row) < (first_row)))
                {
#line 2308 "WindowModule.cs"
                    goto csharp2cuda_for_continue_1;
                }
#line 2309 "WindowModule.cs"
                bool computed = false;
#line 2310 "WindowModule.cs"
                float value = 0.0f;
#line 2311 "WindowModule.cs"
                if (((row) >= (csharp2cuda_i32_sub(width, 1))))
#line 2312 "WindowModule.cs"
                {
#line 2313 "WindowModule.cs"
                    long long x_centred = ((long long)(csharp2cuda_i32_sub(x_own, csharp2cuda_i32_add(width, 1))));
#line 2314 "WindowModule.cs"
                    long long y_centred = ((long long)(csharp2cuda_i32_sub(y_own, csharp2cuda_i32_add(width, 1))));
#line 2315 "WindowModule.cs"
                    float covariance = __fdiv_rn(__fmul_rn(((float)(csharp2cuda_i64_add(xy, csharp2cuda_i64_mul(x_centred, y_centred)))), 0.25f), ((float)(width)));
#line 2316 "WindowModule.cs"
                    float left_variance = __fdiv_rn(__fmul_rn(((float)(csharp2cuda_i64_add(xx, csharp2cuda_i64_mul(x_centred, x_centred)))), 0.25f), ((float)(width)));
#line 2317 "WindowModule.cs"
                    float right_variance = __fdiv_rn(__fmul_rn(((float)(csharp2cuda_i64_add(yy, csharp2cuda_i64_mul(y_centred, y_centred)))), 0.25f), ((float)(width)));
#line 2318 "WindowModule.cs"
#line 2318 "WindowModule.cs"
                    float* csharp2cuda_temp_48 = &(value);
#line 2318 "WindowModule.cs"
                    float csharp2cuda_temp_49 = __fdiv_rn(covariance, __fmul_rn(mathblocks_square_root(left_variance), mathblocks_square_root(right_variance)));
                    (*(csharp2cuda_temp_48) = csharp2cuda_temp_49);
#line 2319 "WindowModule.cs"
#line 2319 "WindowModule.cs"
                    bool* csharp2cuda_temp_50 = &(computed);
                    (*(csharp2cuda_temp_50) = isfinite(value));
                }
#line 2321 "WindowModule.cs"
                if (sibling)
                {
#line 2322 "WindowModule.cs"
#line 2322 "WindowModule.cs"
                    int* csharp2cuda_temp_51 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_51) = computed);
                }
                else
                {
#line 2324 "WindowModule.cs"
#line 2324 "WindowModule.cs"
                    float* csharp2cuda_temp_52 = &((result)[row]);
#line 2324 "WindowModule.cs"
                    float csharp2cuda_temp_53;
#line 2324 "WindowModule.cs"
                    if (computed)
                    {
#line 2324 "WindowModule.cs"
                        csharp2cuda_temp_53 = value;
                    }
                    else
                    {
#line 2324 "WindowModule.cs"
                        csharp2cuda_temp_53 = fill;
                    }
                    (*(csharp2cuda_temp_52) = csharp2cuda_temp_53);
                }
            }
            csharp2cuda_for_continue_1:
#line 2256 "WindowModule.cs"
            int* csharp2cuda_temp_1 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
}

#line 1181 "WindowModule.cs"
__device__ void mathblocks_window_split(float a, float* high, float* low)
#line 1183 "WindowModule.cs"
{
#line 1184 "WindowModule.cs"
    float c = __fmul_rn(4097.0f, a);
#line 1185 "WindowModule.cs"
#line 1185 "WindowModule.cs"
    float* csharp2cuda_temp_0 = high;
    (*(csharp2cuda_temp_0) = __fsub_rn(c, __fsub_rn(c, a)));
#line 1186 "WindowModule.cs"
#line 1186 "WindowModule.cs"
    float* csharp2cuda_temp_1 = low;
#line 1186 "WindowModule.cs"
    float csharp2cuda_temp_2 = *(high);
    (*(csharp2cuda_temp_1) = __fsub_rn(a, csharp2cuda_temp_2));
}

#line 1402 "WindowModule.cs"
__device__ void mathblocks_window_square(float h, float l, float* sh, float* sl)
#line 1404 "WindowModule.cs"
{
#line 1405 "WindowModule.cs"
    float p = 0.0f;
#line 1406 "WindowModule.cs"
    float e = 0.0f;
#line 1407 "WindowModule.cs"
#line 1407 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &(p);
#line 1407 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(e);
    mathblocks_window_two_product(h, h, csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 1408 "WindowModule.cs"
    float low = __fadd_rn(e, __fmul_rn(__fadd_rn(h, h), l));
#line 1409 "WindowModule.cs"
    mathblocks_window_fast_two_sum(p, low, sh, sl);
}

#line 277 "WindowModule.cs"
__device__ bool mathblocks_window_standardize_last(
    const float* values,
    int count,
    float* value)
#line 282 "WindowModule.cs"
{
#line 283 "WindowModule.cs"
    if (((count) <= (0)))
    {
#line 284 "WindowModule.cs"
        return false;
    }
#line 288 "WindowModule.cs"
    float scale = mathblocks_square_values_scale(values, count, 16);
#line 289 "WindowModule.cs"
    float mean = __fdiv_rn(mathblocks_scaled_sum(values, count, scale), ((float)(count)));
#line 290 "WindowModule.cs"
    float variance = 0.0f;
#line 291 "WindowModule.cs"
    {
#line 291 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 292 "WindowModule.cs"
            {
#line 293 "WindowModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 293 "WindowModule.cs"
                float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_1, scale), mean);
#line 294 "WindowModule.cs"
#line 294 "WindowModule.cs"
                float* csharp2cuda_temp_2 = &(variance);
#line 294 "WindowModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, __fmul_rn(difference, difference)));
            }
#line 291 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 296 "WindowModule.cs"
#line 296 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(variance);
#line 296 "WindowModule.cs"
    float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
    (*(csharp2cuda_temp_4) = __fdiv_rn(csharp2cuda_temp_5, ((float)(count))));
#line 297 "WindowModule.cs"
    float deviation = mathblocks_square_root(variance);
#line 298 "WindowModule.cs"
    bool finite = true;
#line 299 "WindowModule.cs"
    {
#line 299 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 300 "WindowModule.cs"
#line 300 "WindowModule.cs"
            float csharp2cuda_temp_7 = (values)[index];
#line 300 "WindowModule.cs"
            float csharp2cuda_temp_8 = __fdiv_rn(__fsub_rn(__fmul_rn(csharp2cuda_temp_7, scale), mean), deviation);
            if ((!(isfinite(csharp2cuda_temp_8))))
            {
#line 301 "WindowModule.cs"
#line 301 "WindowModule.cs"
                bool* csharp2cuda_temp_9 = &(finite);
                (*(csharp2cuda_temp_9) = false);
            }
#line 299 "WindowModule.cs"
            int* csharp2cuda_temp_6 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 302 "WindowModule.cs"
#line 302 "WindowModule.cs"
    float* csharp2cuda_temp_10 = value;
#line 302 "WindowModule.cs"
    float csharp2cuda_temp_11 = (values)[csharp2cuda_i32_sub(count, 1)];
#line 302 "WindowModule.cs"
    float csharp2cuda_temp_12 = __fdiv_rn(__fsub_rn(__fmul_rn(csharp2cuda_temp_11, scale), mean), deviation);
    (*(csharp2cuda_temp_10) = csharp2cuda_temp_12);
#line 303 "WindowModule.cs"
    return finite;
}

#line 1426 "WindowModule.cs"
__device__ float mathblocks_window_subtract_rounded(float ah, float al, float bh, float bl)
#line 1428 "WindowModule.cs"
{
#line 1429 "WindowModule.cs"
    float sh = 0.0f;
#line 1430 "WindowModule.cs"
    float sl = 0.0f;
#line 1431 "WindowModule.cs"
    float th = 0.0f;
#line 1432 "WindowModule.cs"
    float tl = 0.0f;
#line 1433 "WindowModule.cs"
#line 1433 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &(sh);
#line 1433 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(sl);
    mathblocks_window_two_sum(ah, (-(bh)), csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 1434 "WindowModule.cs"
#line 1434 "WindowModule.cs"
    float* csharp2cuda_temp_2 = &(th);
#line 1434 "WindowModule.cs"
    float* csharp2cuda_temp_3 = &(tl);
    mathblocks_window_two_sum(al, (-(bl)), csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 1435 "WindowModule.cs"
    float c = __fadd_rn(sl, th);
#line 1436 "WindowModule.cs"
    float vh = 0.0f;
#line 1437 "WindowModule.cs"
    float vl = 0.0f;
#line 1438 "WindowModule.cs"
#line 1438 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(vh);
#line 1438 "WindowModule.cs"
    float* csharp2cuda_temp_5 = &(vl);
    mathblocks_window_fast_two_sum(sh, c, csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 1439 "WindowModule.cs"
    float w = __fadd_rn(tl, vl);
#line 1440 "WindowModule.cs"
    float zh = 0.0f;
#line 1441 "WindowModule.cs"
    float zl = 0.0f;
#line 1442 "WindowModule.cs"
#line 1442 "WindowModule.cs"
    float* csharp2cuda_temp_6 = &(zh);
#line 1442 "WindowModule.cs"
    float* csharp2cuda_temp_7 = &(zl);
    mathblocks_window_fast_two_sum(vh, w, csharp2cuda_temp_6, csharp2cuda_temp_7);
#line 1443 "WindowModule.cs"
    return zh;
}

#line 1893 "WindowModule.cs"
__device__ float mathblocks_window_term(
    int source,
    const float* a,
    const int* present,
    int width,
    int row,
    float order)
#line 1901 "WindowModule.cs"
{
#line 1902 "WindowModule.cs"
#line 1902 "WindowModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_window_includes(present, row);
    if ((!(csharp2cuda_temp_0)))
    {
#line 1903 "WindowModule.cs"
        return 0.0f;
    }
#line 1904 "WindowModule.cs"
    float current = (a)[row];
#line 1905 "WindowModule.cs"
    if (((source) == (16)))
    {
#line 1906 "WindowModule.cs"
        return mathblocks_power(current, order);
    }
#line 1907 "WindowModule.cs"
    if (((source) == (28)))
#line 1908 "WindowModule.cs"
    {
#line 1909 "WindowModule.cs"
        int previous = csharp2cuda_i32_sub(row, 1);
#line 1910 "WindowModule.cs"
        while (true)
        {
#line 1910 "WindowModule.cs"
            bool csharp2cuda_temp_1;
#line 1910 "WindowModule.cs"
            if (((previous) >= (0)))
            {
#line 1910 "WindowModule.cs"
                csharp2cuda_temp_1 = ((previous) > (csharp2cuda_i32_sub(row, width)));
            }
            else
            {
#line 1910 "WindowModule.cs"
                csharp2cuda_temp_1 = false;
            }
#line 1910 "WindowModule.cs"
            bool csharp2cuda_temp_2;
#line 1910 "WindowModule.cs"
            if (csharp2cuda_temp_1)
            {
#line 1910 "WindowModule.cs"
                bool csharp2cuda_temp_3 = mathblocks_window_includes(present, previous);
#line 1910 "WindowModule.cs"
                csharp2cuda_temp_2 = (!(csharp2cuda_temp_3));
            }
            else
            {
#line 1910 "WindowModule.cs"
                csharp2cuda_temp_2 = false;
            }
            if (!(csharp2cuda_temp_2))
                break;
#line 1911 "WindowModule.cs"
#line 1911 "WindowModule.cs"
            int* csharp2cuda_temp_4 = &(previous);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_4));
        }
#line 1912 "WindowModule.cs"
#line 1912 "WindowModule.cs"
        bool csharp2cuda_temp_5;
#line 1912 "WindowModule.cs"
        if (!(((previous) < (0))))
        {
#line 1912 "WindowModule.cs"
            bool csharp2cuda_temp_6 = mathblocks_window_includes(present, previous);
#line 1912 "WindowModule.cs"
            csharp2cuda_temp_5 = (!(csharp2cuda_temp_6));
        }
        else
        {
#line 1912 "WindowModule.cs"
            csharp2cuda_temp_5 = true;
        }
        if (csharp2cuda_temp_5)
        {
#line 1913 "WindowModule.cs"
            return 0.0f;
        }
#line 1914 "WindowModule.cs"
#line 1914 "WindowModule.cs"
        float csharp2cuda_temp_7 = (a)[previous];
        return mathblocks_power(fabsf(__fsub_rn(current, csharp2cuda_temp_7)), order);
    }
#line 1916 "WindowModule.cs"
    if (((source) == (44)))
#line 1917 "WindowModule.cs"
    {
#line 1918 "WindowModule.cs"
        float logarithm = mathblocks_natural_logarithm(current);
#line 1919 "WindowModule.cs"
#line 1919 "WindowModule.cs"
        float csharp2cuda_temp_8;
#line 1919 "WindowModule.cs"
        if (isfinite(logarithm))
        {
#line 1919 "WindowModule.cs"
            csharp2cuda_temp_8 = logarithm;
        }
        else
        {
#line 1919 "WindowModule.cs"
            csharp2cuda_temp_8 = __int_as_float(2143289344);
        }
        return csharp2cuda_temp_8;
    }
#line 1921 "WindowModule.cs"
    if (((current) < (0.0f)))
    {
#line 1922 "WindowModule.cs"
        return __int_as_float(2143289344);
    }
#line 1923 "WindowModule.cs"
    if (((source) == (38)))
    {
#line 1924 "WindowModule.cs"
        return __fmul_rn(current, current);
    }
#line 1925 "WindowModule.cs"
#line 1925 "WindowModule.cs"
    bool csharp2cuda_temp_9;
#line 1925 "WindowModule.cs"
    if (!(((source) == (35))))
    {
#line 1925 "WindowModule.cs"
        csharp2cuda_temp_9 = ((source) == (39));
    }
    else
    {
#line 1925 "WindowModule.cs"
        csharp2cuda_temp_9 = true;
    }
#line 1925 "WindowModule.cs"
    bool csharp2cuda_temp_10;
#line 1925 "WindowModule.cs"
    if (!(csharp2cuda_temp_9))
    {
#line 1925 "WindowModule.cs"
        csharp2cuda_temp_10 = ((order) == (1.0f));
    }
    else
    {
#line 1925 "WindowModule.cs"
        csharp2cuda_temp_10 = true;
    }
    if (csharp2cuda_temp_10)
    {
#line 1926 "WindowModule.cs"
#line 1926 "WindowModule.cs"
        float csharp2cuda_temp_11;
#line 1926 "WindowModule.cs"
        if (((current) > (0.0f)))
        {
#line 1926 "WindowModule.cs"
            csharp2cuda_temp_11 = __fmul_rn(current, mathblocks_natural_logarithm(current));
        }
        else
        {
#line 1926 "WindowModule.cs"
            csharp2cuda_temp_11 = 0.0f;
        }
        return csharp2cuda_temp_11;
    }
#line 1927 "WindowModule.cs"
    return mathblocks_power(current, order);
}

#line 1932 "WindowModule.cs"
__device__ void mathblocks_window_term_rows(
    int source,
    const float* a,
    int* present,
    int count,
    int width,
    int missing,
    float order,
    int thread,
    int threads,
    float* block_scratch,
    int capacity,
    float fill,
    bool sibling,
    float* result,
    int* boolean_result,
    MathBlockSlot* output)
#line 1950 "WindowModule.cs"
{
#line 1951 "WindowModule.cs"
    int lanes = blockDim.x;
#line 1952 "WindowModule.cs"
    int lane = csharp2cuda_i32_rem(thread, lanes);
#line 1953 "WindowModule.cs"
    int block = csharp2cuda_i32_div(thread, lanes);
#line 1954 "WindowModule.cs"
    int blocks = csharp2cuda_i32_div(threads, lanes);
#line 1955 "WindowModule.cs"
    long long chunk = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(count)), ((long long)(blocks))), ((long long)(1))), ((long long)(blocks)));
#line 1956 "WindowModule.cs"
    long long first_row = csharp2cuda_i64_mul(((long long)(block)), chunk);
#line 1957 "WindowModule.cs"
    if (((first_row) >= (((long long)(count)))))
    {
#line 1958 "WindowModule.cs"
        return;
    }
#line 1959 "WindowModule.cs"
    long long csharp2cuda_temp_0;
#line 1959 "WindowModule.cs"
    if (((csharp2cuda_i64_sub(((long long)(count)), first_row)) < (chunk)))
    {
#line 1959 "WindowModule.cs"
        csharp2cuda_temp_0 = ((long long)(count));
    }
    else
    {
#line 1959 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_i64_add(first_row, chunk);
    }
#line 1959 "WindowModule.cs"
    long long last_row = csharp2cuda_temp_0;
#line 1960 "WindowModule.cs"
    long long tile = csharp2cuda_i64_sub(csharp2cuda_i64_mul(((long long)(lanes)), ((long long)(capacity))), ((long long)(csharp2cuda_i32_sub(width, 1))));
#line 1961 "WindowModule.cs"
    float* terms = csharp2cuda_pointer_add(block_scratch, csharp2cuda_i32_mul(csharp2cuda_i32_mul(block, lanes), capacity));
#line 1962 "WindowModule.cs"
    bool order_valid = true;
#line 1963 "WindowModule.cs"
    if (((source) == (16)))
#line 1964 "WindowModule.cs"
    {
#line 1965 "WindowModule.cs"
        int whole = 0;
#line 1966 "WindowModule.cs"
#line 1966 "WindowModule.cs"
        bool* csharp2cuda_temp_1 = &(order_valid);
#line 1966 "WindowModule.cs"
        int* csharp2cuda_temp_2 = &(whole);
#line 1966 "WindowModule.cs"
        bool csharp2cuda_temp_3 = mathblocks_nonnegative_integer(order, csharp2cuda_temp_2);
        (*(csharp2cuda_temp_1) = csharp2cuda_temp_3);
#line 1967 "WindowModule.cs"
#line 1967 "WindowModule.cs"
        float* csharp2cuda_temp_4 = &(order);
        (*(csharp2cuda_temp_4) = ((float)(whole)));
    }
    else
    {
#line 1969 "WindowModule.cs"
#line 1969 "WindowModule.cs"
        bool csharp2cuda_temp_5;
#line 1969 "WindowModule.cs"
        if (!(((source) == (28))))
        {
#line 1969 "WindowModule.cs"
            csharp2cuda_temp_5 = ((source) == (36));
        }
        else
        {
#line 1969 "WindowModule.cs"
            csharp2cuda_temp_5 = true;
        }
#line 1969 "WindowModule.cs"
        bool csharp2cuda_temp_6;
#line 1969 "WindowModule.cs"
        if (!(csharp2cuda_temp_5))
        {
#line 1969 "WindowModule.cs"
            csharp2cuda_temp_6 = ((source) == (37));
        }
        else
        {
#line 1969 "WindowModule.cs"
            csharp2cuda_temp_6 = true;
        }
        if (csharp2cuda_temp_6)
#line 1970 "WindowModule.cs"
        {
#line 1971 "WindowModule.cs"
#line 1971 "WindowModule.cs"
            bool* csharp2cuda_temp_7 = &(order_valid);
            (*(csharp2cuda_temp_7) = ((order) > (0.0f)));
        }
    }
#line 1973 "WindowModule.cs"
    bool finite = true;
#line 1974 "WindowModule.cs"
    {
#line 1974 "WindowModule.cs"
        long long start_row = first_row;
        while (true)
        {
            if (!(((start_row) < (last_row))))
                break;
#line 1975 "WindowModule.cs"
            {
#line 1976 "WindowModule.cs"
                int tile_first = csharp2cuda_i32_from_bits(start_row);
#line 1977 "WindowModule.cs"
                long long csharp2cuda_temp_10;
#line 1977 "WindowModule.cs"
                if (((csharp2cuda_i64_sub(last_row, start_row)) < (tile)))
                {
#line 1977 "WindowModule.cs"
                    csharp2cuda_temp_10 = last_row;
                }
                else
                {
#line 1977 "WindowModule.cs"
                    csharp2cuda_temp_10 = csharp2cuda_i64_add(start_row, tile);
                }
#line 1977 "WindowModule.cs"
                int tile_end = csharp2cuda_i32_from_bits(csharp2cuda_temp_10);
#line 1978 "WindowModule.cs"
                int csharp2cuda_temp_11;
#line 1978 "WindowModule.cs"
                if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(tile_first, width), 1)) < (0)))
                {
#line 1978 "WindowModule.cs"
                    csharp2cuda_temp_11 = 0;
                }
                else
                {
#line 1978 "WindowModule.cs"
                    csharp2cuda_temp_11 = csharp2cuda_i32_add(csharp2cuda_i32_sub(tile_first, width), 1);
                }
#line 1978 "WindowModule.cs"
                int low = csharp2cuda_temp_11;
#line 1979 "WindowModule.cs"
                if (order_valid)
                {
#line 1980 "WindowModule.cs"
                    {
#line 1980 "WindowModule.cs"
                        int row = csharp2cuda_i32_add(low, lane);
                        while (true)
                        {
                            if (!(((row) < (tile_end))))
                                break;
#line 1981 "WindowModule.cs"
#line 1981 "WindowModule.cs"
                            float* csharp2cuda_temp_14 = &((terms)[csharp2cuda_i32_sub(row, low)]);
#line 1981 "WindowModule.cs"
                            float csharp2cuda_temp_15 = mathblocks_window_term(source, a, present, width, row, order);
                            (*(csharp2cuda_temp_14) = csharp2cuda_temp_15);
#line 1980 "WindowModule.cs"
                            int* csharp2cuda_temp_12 = &(row);
#line 1980 "WindowModule.cs"
                            int csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
                            (*(csharp2cuda_temp_12) = csharp2cuda_i32_add(csharp2cuda_temp_13, lanes));
                        }
                    }
                }
#line 1982 "WindowModule.cs"
                __syncthreads();
#line 1983 "WindowModule.cs"
                {
#line 1983 "WindowModule.cs"
                    int end = csharp2cuda_i32_add(tile_first, lane);
                    while (true)
                    {
                        if (!(((end) < (tile_end))))
                            break;
#line 1984 "WindowModule.cs"
                        {
#line 1985 "WindowModule.cs"
                            bool row_valid = false;
#line 1986 "WindowModule.cs"
                            float value = 0.0f;
#line 1987 "WindowModule.cs"
#line 1987 "WindowModule.cs"
                            bool csharp2cuda_temp_18;
#line 1987 "WindowModule.cs"
                            if (((end) >= (csharp2cuda_i32_sub(width, 1))))
                            {
#line 1987 "WindowModule.cs"
                                csharp2cuda_temp_18 = order_valid;
                            }
                            else
                            {
#line 1987 "WindowModule.cs"
                                csharp2cuda_temp_18 = false;
                            }
                            if (csharp2cuda_temp_18)
#line 1988 "WindowModule.cs"
                            {
#line 1989 "WindowModule.cs"
                                int start = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
#line 1990 "WindowModule.cs"
                                float* window = csharp2cuda_pointer_add(terms, csharp2cuda_i32_sub(start, low));
#line 1991 "WindowModule.cs"
                                int* csharp2cuda_temp_19;
#line 1991 "WindowModule.cs"
                                if (((((void*)(present))) == (((void*)(nullptr)))))
                                {
#line 1991 "WindowModule.cs"
                                    csharp2cuda_temp_19 = ((int*)(nullptr));
                                }
                                else
                                {
#line 1991 "WindowModule.cs"
                                    csharp2cuda_temp_19 = csharp2cuda_pointer_add(present, start);
                                }
#line 1991 "WindowModule.cs"
                                int* held = csharp2cuda_temp_19;
#line 1992 "WindowModule.cs"
                                int rows = width;
#line 1993 "WindowModule.cs"
                                if (((((void*)(held))) != (((void*)(nullptr)))))
#line 1994 "WindowModule.cs"
                                {
#line 1995 "WindowModule.cs"
#line 1995 "WindowModule.cs"
                                    int* csharp2cuda_temp_20 = &(rows);
                                    (*(csharp2cuda_temp_20) = 0);
#line 1996 "WindowModule.cs"
                                    {
#line 1996 "WindowModule.cs"
                                        int index = 0;
                                        while (true)
                                        {
                                            if (!(((index) < (width))))
                                                break;
#line 1997 "WindowModule.cs"
#line 1997 "WindowModule.cs"
                                            int* csharp2cuda_temp_22 = &(rows);
#line 1997 "WindowModule.cs"
                                            int csharp2cuda_temp_23 = *(csharp2cuda_temp_22);
#line 1997 "WindowModule.cs"
                                            int csharp2cuda_temp_24 = (held)[index];
#line 1997 "WindowModule.cs"
                                            int csharp2cuda_temp_25;
#line 1997 "WindowModule.cs"
                                            if (((csharp2cuda_temp_24) != (0)))
                                            {
#line 1997 "WindowModule.cs"
                                                csharp2cuda_temp_25 = 1;
                                            }
                                            else
                                            {
#line 1997 "WindowModule.cs"
                                                csharp2cuda_temp_25 = 0;
                                            }
                                            (*(csharp2cuda_temp_22) = csharp2cuda_i32_add(csharp2cuda_temp_23, csharp2cuda_temp_25));
#line 1996 "WindowModule.cs"
                                            int* csharp2cuda_temp_21 = &(index);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
                                        }
                                    }
                                }
#line 1999 "WindowModule.cs"
                                bool csharp2cuda_temp_26;
#line 1999 "WindowModule.cs"
                                if (((source) >= (35)))
                                {
#line 1999 "WindowModule.cs"
                                    csharp2cuda_temp_26 = ((source) <= (39));
                                }
                                else
                                {
#line 1999 "WindowModule.cs"
                                    csharp2cuda_temp_26 = false;
                                }
#line 1999 "WindowModule.cs"
                                bool distribution = csharp2cuda_temp_26;
#line 2000 "WindowModule.cs"
#line 2000 "WindowModule.cs"
                                bool csharp2cuda_temp_27 = mathblocks_window_includes(present, end);
#line 2000 "WindowModule.cs"
                                bool csharp2cuda_temp_28;
#line 2000 "WindowModule.cs"
                                if (csharp2cuda_temp_27)
                                {
#line 2000 "WindowModule.cs"
                                    csharp2cuda_temp_28 = ((csharp2cuda_i32_sub(width, rows)) <= (missing));
                                }
                                else
                                {
#line 2000 "WindowModule.cs"
                                    csharp2cuda_temp_28 = false;
                                }
#line 2000 "WindowModule.cs"
                                bool csharp2cuda_temp_29;
#line 2000 "WindowModule.cs"
                                if (csharp2cuda_temp_28)
                                {
#line 2001 "WindowModule.cs"
                                    bool csharp2cuda_temp_30;
#line 2001 "WindowModule.cs"
                                    if (!((!(distribution))))
                                    {
#line 2001 "WindowModule.cs"
                                        float csharp2cuda_temp_31 = mathblocks_window_present_sum(csharp2cuda_pointer_add(a, start), held, width);
#line 2001 "WindowModule.cs"
                                        csharp2cuda_temp_30 = ((fabsf(__fsub_rn(csharp2cuda_temp_31, 1.0f))) <= (1E-05f));
                                    }
                                    else
                                    {
#line 2001 "WindowModule.cs"
                                        csharp2cuda_temp_30 = true;
                                    }
#line 2000 "WindowModule.cs"
                                    csharp2cuda_temp_29 = csharp2cuda_temp_30;
                                }
                                else
                                {
#line 2000 "WindowModule.cs"
                                    csharp2cuda_temp_29 = false;
                                }
                                if (csharp2cuda_temp_29)
#line 2002 "WindowModule.cs"
                                {
#line 2003 "WindowModule.cs"
                                    if (((source) == (44)))
#line 2004 "WindowModule.cs"
                                    {
#line 2005 "WindowModule.cs"
#line 2005 "WindowModule.cs"
                                        float* csharp2cuda_temp_32 = &(value);
#line 2005 "WindowModule.cs"
                                        float csharp2cuda_temp_33 = __fdiv_rn(mathblocks_compensated_sum(window, width), ((float)(rows)));
                                        (*(csharp2cuda_temp_32) = mathblocks_exponential(csharp2cuda_temp_33));
                                    }
                                    else
                                    {
#line 2007 "WindowModule.cs"
                                        if (((source) == (38)))
#line 2008 "WindowModule.cs"
                                        {
#line 2009 "WindowModule.cs"
#line 2009 "WindowModule.cs"
                                            float* csharp2cuda_temp_34 = &(value);
                                            (*(csharp2cuda_temp_34) = __fsub_rn(1.0f, mathblocks_compensated_sum(window, width)));
                                        }
                                        else
                                        {
#line 2011 "WindowModule.cs"
#line 2011 "WindowModule.cs"
                                            bool csharp2cuda_temp_35;
#line 2011 "WindowModule.cs"
                                            if (!(((source) == (35))))
                                            {
#line 2011 "WindowModule.cs"
                                                csharp2cuda_temp_35 = ((source) == (39));
                                            }
                                            else
                                            {
#line 2011 "WindowModule.cs"
                                                csharp2cuda_temp_35 = true;
                                            }
#line 2011 "WindowModule.cs"
                                            bool csharp2cuda_temp_36;
#line 2011 "WindowModule.cs"
                                            if (!(csharp2cuda_temp_35))
                                            {
#line 2011 "WindowModule.cs"
                                                bool csharp2cuda_temp_37;
#line 2011 "WindowModule.cs"
                                                if (!(((source) == (36))))
                                                {
#line 2011 "WindowModule.cs"
                                                    csharp2cuda_temp_37 = ((source) == (37));
                                                }
                                                else
                                                {
#line 2011 "WindowModule.cs"
                                                    csharp2cuda_temp_37 = true;
                                                }
#line 2011 "WindowModule.cs"
                                                bool csharp2cuda_temp_38;
#line 2011 "WindowModule.cs"
                                                if (csharp2cuda_temp_37)
                                                {
#line 2011 "WindowModule.cs"
                                                    csharp2cuda_temp_38 = ((order) == (1.0f));
                                                }
                                                else
                                                {
#line 2011 "WindowModule.cs"
                                                    csharp2cuda_temp_38 = false;
                                                }
#line 2011 "WindowModule.cs"
                                                csharp2cuda_temp_36 = csharp2cuda_temp_38;
                                            }
                                            else
                                            {
#line 2011 "WindowModule.cs"
                                                csharp2cuda_temp_36 = true;
                                            }
                                            if (csharp2cuda_temp_36)
#line 2012 "WindowModule.cs"
                                            {
#line 2013 "WindowModule.cs"
                                                {
#line 2013 "WindowModule.cs"
                                                    int index = 0;
                                                    while (true)
                                                    {
                                                        if (!(((index) < (width))))
                                                            break;
#line 2014 "WindowModule.cs"
#line 2014 "WindowModule.cs"
                                                        float* csharp2cuda_temp_40 = &(value);
#line 2014 "WindowModule.cs"
                                                        float csharp2cuda_temp_41 = *(csharp2cuda_temp_40);
#line 2014 "WindowModule.cs"
                                                        float csharp2cuda_temp_42 = (window)[index];
                                                        (*(csharp2cuda_temp_40) = __fsub_rn(csharp2cuda_temp_41, csharp2cuda_temp_42));
#line 2013 "WindowModule.cs"
                                                        int* csharp2cuda_temp_39 = &(index);
                                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_39));
                                                    }
                                                }
#line 2015 "WindowModule.cs"
                                                if (((source) == (39)))
                                                {
#line 2016 "WindowModule.cs"
#line 2016 "WindowModule.cs"
                                                    float* csharp2cuda_temp_43 = &(value);
#line 2016 "WindowModule.cs"
                                                    float csharp2cuda_temp_44 = __fdiv_rn(value, 0.6931472f);
                                                    (*(csharp2cuda_temp_43) = csharp2cuda_temp_44);
                                                }
                                            }
                                            else
#line 2019 "WindowModule.cs"
                                            {
#line 2022 "WindowModule.cs"
                                                int first_term = 0;
#line 2023 "WindowModule.cs"
                                                if (((source) == (28)))
#line 2024 "WindowModule.cs"
                                                {
#line 2025 "WindowModule.cs"
                                                    while (true)
                                                    {
#line 2025 "WindowModule.cs"
                                                        bool csharp2cuda_temp_45 = mathblocks_window_includes(held, first_term);
                                                        if (!((!(csharp2cuda_temp_45))))
                                                            break;
#line 2026 "WindowModule.cs"
#line 2026 "WindowModule.cs"
                                                        int* csharp2cuda_temp_46 = &(first_term);
                                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_46));
                                                    }
#line 2027 "WindowModule.cs"
#line 2027 "WindowModule.cs"
                                                    int* csharp2cuda_temp_47 = &(first_term);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_47));
                                                }
#line 2029 "WindowModule.cs"
                                                float sum = 0.0f;
#line 2030 "WindowModule.cs"
                                                {
#line 2030 "WindowModule.cs"
                                                    int index = first_term;
                                                    while (true)
                                                    {
                                                        if (!(((index) < (width))))
                                                            break;
#line 2031 "WindowModule.cs"
#line 2031 "WindowModule.cs"
                                                        float* csharp2cuda_temp_49 = &(sum);
#line 2031 "WindowModule.cs"
                                                        float csharp2cuda_temp_50 = *(csharp2cuda_temp_49);
#line 2031 "WindowModule.cs"
                                                        float csharp2cuda_temp_51 = (window)[index];
                                                        (*(csharp2cuda_temp_49) = __fadd_rn(csharp2cuda_temp_50, csharp2cuda_temp_51));
#line 2030 "WindowModule.cs"
                                                        int* csharp2cuda_temp_48 = &(index);
                                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_48));
                                                    }
                                                }
#line 2032 "WindowModule.cs"
                                                if (((source) == (16)))
                                                {
#line 2033 "WindowModule.cs"
#line 2033 "WindowModule.cs"
                                                    float* csharp2cuda_temp_52 = &(value);
#line 2033 "WindowModule.cs"
                                                    float csharp2cuda_temp_53 = __fdiv_rn(sum, ((float)(rows)));
                                                    (*(csharp2cuda_temp_52) = csharp2cuda_temp_53);
                                                }
                                                else
                                                {
#line 2034 "WindowModule.cs"
                                                    if (((source) == (28)))
                                                    {
#line 2035 "WindowModule.cs"
#line 2035 "WindowModule.cs"
                                                        float* csharp2cuda_temp_54 = &(value);
                                                        (*(csharp2cuda_temp_54) = sum);
                                                    }
                                                    else
                                                    {
#line 2036 "WindowModule.cs"
                                                        if (((source) == (36)))
                                                        {
#line 2037 "WindowModule.cs"
#line 2037 "WindowModule.cs"
                                                            float* csharp2cuda_temp_55 = &(value);
#line 2037 "WindowModule.cs"
                                                            float csharp2cuda_temp_56 = __fdiv_rn(mathblocks_natural_logarithm(sum), __fsub_rn(1.0f, order));
                                                            (*(csharp2cuda_temp_55) = csharp2cuda_temp_56);
                                                        }
                                                        else
                                                        {
#line 2039 "WindowModule.cs"
#line 2039 "WindowModule.cs"
                                                            float* csharp2cuda_temp_57 = &(value);
#line 2039 "WindowModule.cs"
                                                            float csharp2cuda_temp_58 = __fdiv_rn(__fsub_rn(1.0f, sum), __fsub_rn(order, 1.0f));
                                                            (*(csharp2cuda_temp_57) = csharp2cuda_temp_58);
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
#line 2041 "WindowModule.cs"
#line 2041 "WindowModule.cs"
                                    bool* csharp2cuda_temp_59 = &(row_valid);
                                    (*(csharp2cuda_temp_59) = isfinite(value));
                                }
                            }
#line 2044 "WindowModule.cs"
#line 2044 "WindowModule.cs"
                            bool* csharp2cuda_temp_60 = &(finite);
#line 2044 "WindowModule.cs"
                            bool csharp2cuda_temp_61;
#line 2044 "WindowModule.cs"
                            if (finite)
                            {
#line 2044 "WindowModule.cs"
                                float csharp2cuda_temp_62 = (a)[end];
#line 2044 "WindowModule.cs"
                                csharp2cuda_temp_61 = isfinite(csharp2cuda_temp_62);
                            }
                            else
                            {
#line 2044 "WindowModule.cs"
                                csharp2cuda_temp_61 = false;
                            }
                            (*(csharp2cuda_temp_60) = csharp2cuda_temp_61);
#line 2045 "WindowModule.cs"
                            if (sibling)
                            {
#line 2046 "WindowModule.cs"
#line 2046 "WindowModule.cs"
                                int* csharp2cuda_temp_63 = &((boolean_result)[end]);
                                (*(csharp2cuda_temp_63) = row_valid);
                            }
                            else
                            {
#line 2048 "WindowModule.cs"
#line 2048 "WindowModule.cs"
                                float* csharp2cuda_temp_64 = &((result)[end]);
#line 2048 "WindowModule.cs"
                                float csharp2cuda_temp_65;
#line 2048 "WindowModule.cs"
                                if (row_valid)
                                {
#line 2048 "WindowModule.cs"
                                    csharp2cuda_temp_65 = value;
                                }
                                else
                                {
#line 2048 "WindowModule.cs"
                                    csharp2cuda_temp_65 = fill;
                                }
                                (*(csharp2cuda_temp_64) = csharp2cuda_temp_65);
                            }
                        }
#line 1983 "WindowModule.cs"
                        int* csharp2cuda_temp_16 = &(end);
#line 1983 "WindowModule.cs"
                        int csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
                        (*(csharp2cuda_temp_16) = csharp2cuda_i32_add(csharp2cuda_temp_17, lanes));
                    }
                }
#line 2050 "WindowModule.cs"
                __syncthreads();
            }
#line 1974 "WindowModule.cs"
            long long* csharp2cuda_temp_8 = &(start_row);
#line 1974 "WindowModule.cs"
            long long csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
            (*(csharp2cuda_temp_8) = csharp2cuda_i64_add(csharp2cuda_temp_9, tile));
        }
    }
#line 2052 "WindowModule.cs"
    if ((!(finite)))
    {
#line 2053 "WindowModule.cs"
        atomicExch(&((output)->valid), 0);
    }
}

#line 1190 "WindowModule.cs"
__device__ void mathblocks_window_two_product(float a, float b, float* p, float* e)
#line 1192 "WindowModule.cs"
{
#line 1193 "WindowModule.cs"
#line 1193 "WindowModule.cs"
    float* csharp2cuda_temp_0 = p;
    (*(csharp2cuda_temp_0) = __fmul_rn(a, b));
#line 1194 "WindowModule.cs"
    float ah = 0.0f;
#line 1195 "WindowModule.cs"
    float al = 0.0f;
#line 1196 "WindowModule.cs"
    float bh = 0.0f;
#line 1197 "WindowModule.cs"
    float bl = 0.0f;
#line 1198 "WindowModule.cs"
#line 1198 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(ah);
#line 1198 "WindowModule.cs"
    float* csharp2cuda_temp_2 = &(al);
    mathblocks_window_split(a, csharp2cuda_temp_1, csharp2cuda_temp_2);
#line 1199 "WindowModule.cs"
#line 1199 "WindowModule.cs"
    float* csharp2cuda_temp_3 = &(bh);
#line 1199 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(bl);
    mathblocks_window_split(b, csharp2cuda_temp_3, csharp2cuda_temp_4);
#line 1200 "WindowModule.cs"
#line 1200 "WindowModule.cs"
    float* csharp2cuda_temp_5 = e;
#line 1200 "WindowModule.cs"
    float csharp2cuda_temp_6 = *(p);
    (*(csharp2cuda_temp_5) = __fadd_rn(__fadd_rn(__fadd_rn(__fsub_rn(__fmul_rn(ah, bh), csharp2cuda_temp_6), __fmul_rn(ah, bl)), __fmul_rn(al, bh)), __fmul_rn(al, bl)));
}

#line 1385 "WindowModule.cs"
__device__ void mathblocks_window_two_sum(float a, float b, float* s, float* e)
#line 1387 "WindowModule.cs"
{
#line 1388 "WindowModule.cs"
#line 1388 "WindowModule.cs"
    float* csharp2cuda_temp_0 = s;
    (*(csharp2cuda_temp_0) = __fadd_rn(a, b));
#line 1389 "WindowModule.cs"
    float csharp2cuda_temp_1 = *(s);
#line 1389 "WindowModule.cs"
    float b_virtual = __fsub_rn(csharp2cuda_temp_1, a);
#line 1390 "WindowModule.cs"
    float csharp2cuda_temp_2 = *(s);
#line 1390 "WindowModule.cs"
    float a_virtual = __fsub_rn(csharp2cuda_temp_2, b_virtual);
#line 1391 "WindowModule.cs"
#line 1391 "WindowModule.cs"
    float* csharp2cuda_temp_3 = e;
    (*(csharp2cuda_temp_3) = __fadd_rn(__fsub_rn(a, a_virtual), __fsub_rn(b, b_virtual)));
}

#line 926 "WindowModule.cs"
__device__ bool mathblocks_window_value(
    int source,
    const float* a,
    const float* b,
    const int* flags,
    int count,
    const int* present,
    int rows,
    const MathBlockSlot* first_parameter,
    const MathBlockSlot* second_parameter,
    float* scratch,
    float* value)
#line 939 "WindowModule.cs"
{
#line 941 "WindowModule.cs"
#line 941 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 941 "WindowModule.cs"
    if (((((void*)(present))) != (((void*)(nullptr)))))
    {
#line 941 "WindowModule.cs"
        csharp2cuda_temp_0 = ((source) != (1));
    }
    else
    {
#line 941 "WindowModule.cs"
        csharp2cuda_temp_0 = false;
    }
#line 941 "WindowModule.cs"
    bool csharp2cuda_temp_1;
#line 941 "WindowModule.cs"
    if (csharp2cuda_temp_0)
    {
#line 941 "WindowModule.cs"
        csharp2cuda_temp_1 = ((source) != (27));
    }
    else
    {
#line 941 "WindowModule.cs"
        csharp2cuda_temp_1 = false;
    }
    if (csharp2cuda_temp_1)
    {
#line 942 "WindowModule.cs"
        return mathblocks_window_present_value(source, a, b, flags, present, count, rows, first_parameter, value);
    }
#line 943 "WindowModule.cs"
    switch (source)
    {
#line 945 "WindowModule.cs"
        case 0:
#line 946 "WindowModule.cs"
            {
#line 947 "WindowModule.cs"
                int lag = 0;
#line 948 "WindowModule.cs"
#line 948 "WindowModule.cs"
                float csharp2cuda_temp_2 = (first_parameter)->scalar_value;
#line 948 "WindowModule.cs"
                int* csharp2cuda_temp_3 = &(lag);
#line 948 "WindowModule.cs"
                bool csharp2cuda_temp_4 = mathblocks_sequence_positive_integer(csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 948 "WindowModule.cs"
                bool csharp2cuda_temp_5;
#line 948 "WindowModule.cs"
                if (!((!(csharp2cuda_temp_4))))
                {
#line 948 "WindowModule.cs"
                    csharp2cuda_temp_5 = ((lag) >= (count));
                }
                else
                {
#line 948 "WindowModule.cs"
                    csharp2cuda_temp_5 = true;
                }
                if (csharp2cuda_temp_5)
                {
#line 949 "WindowModule.cs"
                    return false;
                }
#line 950 "WindowModule.cs"
#line 950 "WindowModule.cs"
                float* csharp2cuda_temp_6 = value;
                (*(csharp2cuda_temp_6) = mathblocks_statistics_pearson(a, csharp2cuda_pointer_add(a, lag), csharp2cuda_i32_sub(count, lag)));
#line 951 "WindowModule.cs"
                break;
            }
#line 953 "WindowModule.cs"
        case 1:
#line 954 "WindowModule.cs"
#line 954 "WindowModule.cs"
            float csharp2cuda_temp_7 = (first_parameter)->scalar_value;
            return mathblocks_window_central_moment(a, present, count, rows, csharp2cuda_temp_7, value);
#line 955 "WindowModule.cs"
        case 5:
        case 6:
        case 7:
        case 9:
        case 10:
        case 18:
#line 961 "WindowModule.cs"
            {
#line 962 "WindowModule.cs"
                if (((count) <= (0)))
                {
#line 963 "WindowModule.cs"
                    return false;
                }
#line 964 "WindowModule.cs"
#line 964 "WindowModule.cs"
                bool csharp2cuda_temp_8;
#line 964 "WindowModule.cs"
                if (!(((source) == (10))))
                {
#line 964 "WindowModule.cs"
                    csharp2cuda_temp_8 = ((source) == (18));
                }
                else
                {
#line 964 "WindowModule.cs"
                    csharp2cuda_temp_8 = true;
                }
                if (csharp2cuda_temp_8)
#line 965 "WindowModule.cs"
                {
#line 966 "WindowModule.cs"
                    float covariance = mathblocks_statistics_population_covariance(a, b, count);
#line 967 "WindowModule.cs"
#line 967 "WindowModule.cs"
                    float* csharp2cuda_temp_9 = value;
#line 967 "WindowModule.cs"
                    float csharp2cuda_temp_10;
#line 967 "WindowModule.cs"
                    if (((source) == (10)))
                    {
#line 967 "WindowModule.cs"
                        csharp2cuda_temp_10 = covariance;
                    }
                    else
                    {
#line 967 "WindowModule.cs"
                        csharp2cuda_temp_10 = __fdiv_rn(__fmul_rn(covariance, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
                    }
                    (*(csharp2cuda_temp_9) = csharp2cuda_temp_10);
                }
                else
                {
#line 971 "WindowModule.cs"
                    if (((source) == (7)))
#line 972 "WindowModule.cs"
                    {
#line 973 "WindowModule.cs"
#line 973 "WindowModule.cs"
                        float* csharp2cuda_temp_11 = value;
                        (*(csharp2cuda_temp_11) = mathblocks_statistics_linear_slope(a, b, count));
                    }
                    else
                    {
#line 975 "WindowModule.cs"
                        if (((source) == (5)))
#line 976 "WindowModule.cs"
                        {
#line 977 "WindowModule.cs"
#line 977 "WindowModule.cs"
                            float* csharp2cuda_temp_12 = value;
                            (*(csharp2cuda_temp_12) = mathblocks_statistics_linear_intercept(a, b, count));
                        }
                        else
#line 980 "WindowModule.cs"
                        {
#line 981 "WindowModule.cs"
                            float correlation = mathblocks_statistics_pearson(a, b, count);
#line 982 "WindowModule.cs"
#line 982 "WindowModule.cs"
                            float* csharp2cuda_temp_13 = value;
#line 982 "WindowModule.cs"
                            float csharp2cuda_temp_14;
#line 982 "WindowModule.cs"
                            if (((source) == (6)))
                            {
#line 982 "WindowModule.cs"
                                csharp2cuda_temp_14 = __fmul_rn(correlation, correlation);
                            }
                            else
                            {
#line 982 "WindowModule.cs"
                                csharp2cuda_temp_14 = correlation;
                            }
                            (*(csharp2cuda_temp_13) = csharp2cuda_temp_14);
                        }
                    }
                }
#line 984 "WindowModule.cs"
                break;
            }
#line 986 "WindowModule.cs"
        case 11:
        case 12:
#line 988 "WindowModule.cs"
            return mathblocks_statistics_shape_moment_value(a, count, ((source) == (11)), value);
#line 989 "WindowModule.cs"
        case 13:
        case 14:
        case 19:
        case 20:
#line 993 "WindowModule.cs"
            {
#line 994 "WindowModule.cs"
                if (((count) <= (0)))
                {
#line 995 "WindowModule.cs"
                    return false;
                }
#line 996 "WindowModule.cs"
#line 996 "WindowModule.cs"
                bool csharp2cuda_temp_15;
#line 996 "WindowModule.cs"
                if (!(((source) == (13))))
                {
#line 996 "WindowModule.cs"
                    csharp2cuda_temp_15 = ((source) == (19));
                }
                else
                {
#line 996 "WindowModule.cs"
                    csharp2cuda_temp_15 = true;
                }
                if (csharp2cuda_temp_15)
#line 997 "WindowModule.cs"
                {
#line 998 "WindowModule.cs"
#line 998 "WindowModule.cs"
                    float* csharp2cuda_temp_16 = value;
                    (*(csharp2cuda_temp_16) = mathblocks_statistics_standard_deviation(a, count, ((source) == (19))));
#line 999 "WindowModule.cs"
                    break;
                }
#line 1001 "WindowModule.cs"
#line 1001 "WindowModule.cs"
                float* csharp2cuda_temp_17 = value;
                (*(csharp2cuda_temp_17) = mathblocks_statistics_variance(a, count, ((source) == (20))));
#line 1002 "WindowModule.cs"
                break;
            }
#line 1004 "WindowModule.cs"
        case 17:
#line 1005 "WindowModule.cs"
#line 1005 "WindowModule.cs"
            float* csharp2cuda_temp_18 = value;
            (*(csharp2cuda_temp_18) = mathblocks_root_mean_square(a, count));
#line 1006 "WindowModule.cs"
            break;
#line 1007 "WindowModule.cs"
        case 22:
#line 1008 "WindowModule.cs"
            {
#line 1009 "WindowModule.cs"
                int slope_count = mathblocks_statistics_pair_slopes(a, b, count, scratch);
#line 1010 "WindowModule.cs"
                if (((slope_count) <= (0)))
                {
#line 1011 "WindowModule.cs"
                    return false;
                }
#line 1012 "WindowModule.cs"
#line 1012 "WindowModule.cs"
                float* csharp2cuda_temp_19 = value;
#line 1012 "WindowModule.cs"
                float csharp2cuda_temp_20 = mathblocks_window_scratch_median(scratch, slope_count);
                (*(csharp2cuda_temp_19) = csharp2cuda_temp_20);
#line 1013 "WindowModule.cs"
                break;
            }
#line 1015 "WindowModule.cs"
        case 23:
        case 24:
#line 1017 "WindowModule.cs"
            return mathblocks_statistics_weighted_value(a, b, count, count, ((source) == (24)), value);
#line 1018 "WindowModule.cs"
        case 25:
#line 1019 "WindowModule.cs"
#line 1019 "WindowModule.cs"
            float* csharp2cuda_temp_21 = value;
            (*(csharp2cuda_temp_21) = mathblocks_sequence_longest_run_value(flags, count));
#line 1020 "WindowModule.cs"
            return true;
#line 1021 "WindowModule.cs"
        case 26:
#line 1022 "WindowModule.cs"
            return mathblocks_sequence_decline_value(a, count, false, value);
#line 1023 "WindowModule.cs"
        case 27:
#line 1024 "WindowModule.cs"
            return mathblocks_window_relative_decline(a, present, count, value);
#line 1025 "WindowModule.cs"
        case 29:
#line 1026 "WindowModule.cs"
            return mathblocks_sequence_variation_value(a, count, 2.0f, false, value);
#line 1027 "WindowModule.cs"
        case 31:
#line 1028 "WindowModule.cs"
            return mathblocks_sequence_variation_value(a, count, 1.0f, true, value);
#line 1029 "WindowModule.cs"
        case 32:
        case 33:
#line 1031 "WindowModule.cs"
#line 1031 "WindowModule.cs"
            float* csharp2cuda_temp_22 = value;
            (*(csharp2cuda_temp_22) = mathblocks_sequence_sign_change_value(a, count, ((source) == (32))));
#line 1032 "WindowModule.cs"
            return true;
#line 1033 "WindowModule.cs"
        case 34:
#line 1034 "WindowModule.cs"
#line 1034 "WindowModule.cs"
            float* csharp2cuda_temp_23 = value;
#line 1037 "WindowModule.cs"
            float csharp2cuda_temp_24 = (first_parameter)->scalar_value;
#line 1038 "WindowModule.cs"
            int csharp2cuda_temp_25 = (second_parameter)->boolean_value;
            (*(csharp2cuda_temp_23) = mathblocks_sequence_first_passage_value(a, count, csharp2cuda_temp_24, ((csharp2cuda_temp_25) != (0))));
#line 1039 "WindowModule.cs"
            return true;
#line 1040 "WindowModule.cs"
        case 40:
        case 41:
#line 1042 "WindowModule.cs"
            {
#line 1043 "WindowModule.cs"
                float sum = mathblocks_compensated_sum(a, count);
#line 1044 "WindowModule.cs"
#line 1044 "WindowModule.cs"
                float* csharp2cuda_temp_26 = value;
#line 1044 "WindowModule.cs"
                float csharp2cuda_temp_27;
#line 1044 "WindowModule.cs"
                if (((source) == (41)))
                {
#line 1044 "WindowModule.cs"
                    csharp2cuda_temp_27 = __fdiv_rn(sum, ((float)(count)));
                }
                else
                {
#line 1044 "WindowModule.cs"
                    csharp2cuda_temp_27 = sum;
                }
                (*(csharp2cuda_temp_26) = csharp2cuda_temp_27);
#line 1045 "WindowModule.cs"
                break;
            }
#line 1047 "WindowModule.cs"
        case 42:
        case 43:
#line 1049 "WindowModule.cs"
            {
#line 1050 "WindowModule.cs"
                if (((count) <= (0)))
                {
#line 1051 "WindowModule.cs"
                    return false;
                }
#line 1052 "WindowModule.cs"
                float selected = (a)[0];
#line 1053 "WindowModule.cs"
                {
#line 1053 "WindowModule.cs"
                    int index = 1;
                    while (true)
                    {
                        if (!(((index) < (count))))
                            break;
#line 1054 "WindowModule.cs"
#line 1054 "WindowModule.cs"
                        float* csharp2cuda_temp_29 = &(selected);
#line 1054 "WindowModule.cs"
                        float csharp2cuda_temp_30;
#line 1054 "WindowModule.cs"
                        if (((source) == (43)))
                        {
#line 1055 "WindowModule.cs"
                            float csharp2cuda_temp_31 = (a)[index];
#line 1054 "WindowModule.cs"
                            csharp2cuda_temp_30 = mathblocks_maximum(selected, csharp2cuda_temp_31);
                        }
                        else
                        {
#line 1056 "WindowModule.cs"
                            float csharp2cuda_temp_32 = (a)[index];
#line 1054 "WindowModule.cs"
                            csharp2cuda_temp_30 = mathblocks_minimum(selected, csharp2cuda_temp_32);
                        }
                        (*(csharp2cuda_temp_29) = csharp2cuda_temp_30);
#line 1053 "WindowModule.cs"
                        int* csharp2cuda_temp_28 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
                    }
                }
#line 1057 "WindowModule.cs"
#line 1057 "WindowModule.cs"
                float* csharp2cuda_temp_33 = value;
                (*(csharp2cuda_temp_33) = selected);
#line 1058 "WindowModule.cs"
                return true;
            }
#line 1060 "WindowModule.cs"
        case 45:
#line 1061 "WindowModule.cs"
#line 1061 "WindowModule.cs"
            float* csharp2cuda_temp_34 = value;
            (*(csharp2cuda_temp_34) = mathblocks_compensated_absolute_sum(a, count));
#line 1062 "WindowModule.cs"
            break;
#line 1063 "WindowModule.cs"
        case 46:
#line 1064 "WindowModule.cs"
#line 1064 "WindowModule.cs"
            float* csharp2cuda_temp_35 = value;
            (*(csharp2cuda_temp_35) = mathblocks_l2_norm(a, count));
#line 1065 "WindowModule.cs"
            break;
#line 1066 "WindowModule.cs"
        case 49:
        case 50:
#line 1068 "WindowModule.cs"
            return mathblocks_vector_arg_extreme_value(a, count, ((source) == (49)), value);
#line 1069 "WindowModule.cs"
        case 51:
#line 1070 "WindowModule.cs"
#line 1070 "WindowModule.cs"
            float* csharp2cuda_temp_36 = value;
            (*(csharp2cuda_temp_36) = mathblocks_vector_rank_at(a, count, csharp2cuda_i32_sub(count, 1)));
#line 1071 "WindowModule.cs"
            return true;
#line 1072 "WindowModule.cs"
        case 52:
#line 1073 "WindowModule.cs"
            return mathblocks_window_standardize_last(a, count, value);
#line 1074 "WindowModule.cs"
        default:
#line 1075 "WindowModule.cs"
            return false;
    }
#line 1077 "WindowModule.cs"
#line 1077 "WindowModule.cs"
    float csharp2cuda_temp_37 = *(value);
    return isfinite(csharp2cuda_temp_37);
}