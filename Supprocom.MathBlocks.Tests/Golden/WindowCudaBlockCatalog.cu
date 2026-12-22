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

#line 1084 "WindowModule.cs"
__device__ void mathblocks_window_accurate_rows(
    int source,
    const double* x,
    int width,
    int first_row,
    int last_row,
    double fill,
    bool sibling,
    double* result,
    int* boolean_result,
    long long* scratch);

#line 1387 "WindowModule.cs"
__device__ void mathblocks_window_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 268 "WindowModule.cs"
__device__ bool mathblocks_window_distance_correlation(
    const double* left_values,
    const double* right_values,
    int count,
    double* row_means,
    double* value);

#line 243 "WindowModule.cs"
__device__ double mathblocks_window_distance_row_means(
    const double* values,
    int count,
    double* row_means);

#line 1040 "WindowModule.cs"
__device__ void mathblocks_window_divide_by_integer(double h, double l, int width, double* qh, double* ql);

#line 787 "WindowModule.cs"
__device__ void mathblocks_window_exact_add(long long* accumulator, double value, int shift, bool subtract);

#line 830 "WindowModule.cs"
__device__ void mathblocks_window_exact_add_square(long long* accumulator, double value, bool subtract);

#line 724 "WindowModule.cs"
__device__ int mathblocks_window_exact_add_to(long long* target, double value, int shift, bool subtract);

#line 891 "WindowModule.cs"
__device__ bool mathblocks_window_exact_any_below(const long long* value, int lowest, int position);

#line 877 "WindowModule.cs"
__device__ long long mathblocks_window_exact_bits(const long long* value, int position, int count);

#line 766 "WindowModule.cs"
__device__ long long mathblocks_window_exact_carry(long long* target, int first, int last);

#line 713 "WindowModule.cs"
__device__ void mathblocks_window_exact_clear(long long* accumulator);

#line 857 "WindowModule.cs"
__device__ int mathblocks_window_exact_load(long long* accumulator, bool* negative);

#line 780 "WindowModule.cs"
__device__ void mathblocks_window_exact_negate(long long* target, int first, int last);

#line 943 "WindowModule.cs"
__device__ void mathblocks_window_exact_read_pair(long long* accumulator, double* high, double* low, bool* zero);

#line 984 "WindowModule.cs"
__device__ double mathblocks_window_exact_read_quotient(long long* accumulator, int divisor);

#line 907 "WindowModule.cs"
__device__ double mathblocks_window_exact_round(const long long* value, int lowest, int top, bool sticky);

#line 1021 "WindowModule.cs"
__device__ void mathblocks_window_fast_two_sum(double a, double b, double* s, double* e);

#line 307 "WindowModule.cs"
__device__ void mathblocks_window_heap_sift(double* values, int root, int end);

#line 327 "WindowModule.cs"
__device__ void mathblocks_window_heap_sort(double* values, int count);

#line 1074 "WindowModule.cs"
__device__ bool mathblocks_window_in_range(double value, double largest);

#line 707 "WindowModule.cs"
__device__ double mathblocks_window_power_of_two(int exponent);

#line 1254 "WindowModule.cs"
__device__ void mathblocks_window_publish(MathBlockSlot* output, bool valid, int count, int thread);

#line 375 "WindowModule.cs"
__device__ void mathblocks_window_ranks(
    const double* a,
    const double* b,
    int count,
    double* scratch);

#line 1270 "WindowModule.cs"
__device__ void mathblocks_window_run(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int thread,
    int threads,
    int scratch_capacity);

#line 209 "WindowModule.cs"
__device__ long long mathblocks_window_scratch_count(int source, int width);

#line 424 "WindowModule.cs"
__device__ double mathblocks_window_scratch_median(double* scratch, int count);

#line 184 "WindowModule.cs"
__device__ int mathblocks_window_series_count(int source);

#line 343 "WindowModule.cs"
__device__ double mathblocks_window_sorted_rank(const double* sorted, int count, double value);

#line 1193 "WindowModule.cs"
__device__ void mathblocks_window_sorted_rows(
    const double* x,
    int width,
    double probability,
    int first_row,
    int last_row,
    double fill,
    bool sibling,
    double* result,
    int* boolean_result,
    double* sorted);

#line 151 "WindowModule.cs"
__device__ int mathblocks_window_source_arity(int source);

#line 806 "WindowModule.cs"
__device__ void mathblocks_window_split(double a, double* high, double* low);

#line 1029 "WindowModule.cs"
__device__ void mathblocks_window_square(double h, double l, double* sh, double* sl);

#line 433 "WindowModule.cs"
__device__ bool mathblocks_window_standardize_last(
    const double* values,
    int count,
    double* value);

#line 1053 "WindowModule.cs"
__device__ double mathblocks_window_subtract_rounded(double ah, double al, double bh, double bl);

#line 815 "WindowModule.cs"
__device__ void mathblocks_window_two_product(double a, double b, double* p, double* e);

#line 1012 "WindowModule.cs"
__device__ void mathblocks_window_two_sum(double a, double b, double* s, double* e);

#line 455 "WindowModule.cs"
__device__ bool mathblocks_window_value(
    int source,
    const double* a,
    const double* b,
    const int* flags,
    int count,
    const MathBlockSlot* first_parameter,
    const MathBlockSlot* second_parameter,
    double* scratch,
    double* value);

#line 1084 "WindowModule.cs"
__device__ void mathblocks_window_accurate_rows(
    int source,
    const double* x,
    int width,
    int first_row,
    int last_row,
    double fill,
    bool sibling,
    double* result,
    int* boolean_result,
    long long* scratch)
#line 1096 "WindowModule.cs"
{
#line 1097 "WindowModule.cs"
    bool variance = ((source) >= (55));
#line 1098 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 1098 "WindowModule.cs"
    if (!(((source) == (56))))
    {
#line 1098 "WindowModule.cs"
        csharp2cuda_temp_0 = ((source) == (58));
    }
    else
    {
#line 1098 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 1098 "WindowModule.cs"
    bool sample = csharp2cuda_temp_0;
#line 1099 "WindowModule.cs"
    bool deviation = ((source) >= (57));
#line 1100 "WindowModule.cs"
    long long* first = scratch;
#line 1101 "WindowModule.cs"
    long long* second = csharp2cuda_pointer_add(scratch, 285);
#line 1102 "WindowModule.cs"
    mathblocks_window_exact_clear(first);
#line 1103 "WindowModule.cs"
    if (variance)
    {
#line 1104 "WindowModule.cs"
        mathblocks_window_exact_clear(second);
    }
#line 1105 "WindowModule.cs"
    double csharp2cuda_temp_1;
#line 1105 "WindowModule.cs"
    if (sample)
    {
#line 1105 "WindowModule.cs"
        csharp2cuda_temp_1 = __dsub_rn(((double)(width)), 1.0);
    }
    else
    {
#line 1105 "WindowModule.cs"
        csharp2cuda_temp_1 = ((double)(width));
    }
#line 1105 "WindowModule.cs"
    double divisor = csharp2cuda_temp_1;
#line 1106 "WindowModule.cs"
    int csharp2cuda_temp_2;
#line 1106 "WindowModule.cs"
    if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1)) < (0)))
    {
#line 1106 "WindowModule.cs"
        csharp2cuda_temp_2 = 0;
    }
    else
    {
#line 1106 "WindowModule.cs"
        csharp2cuda_temp_2 = csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1);
    }
#line 1106 "WindowModule.cs"
    int begin = csharp2cuda_temp_2;
#line 1107 "WindowModule.cs"
    int changes = 0;
#line 1108 "WindowModule.cs"
    {
#line 1108 "WindowModule.cs"
        int row = begin;
        while (true)
        {
            if (!(((row) < (last_row))))
                break;
#line 1109 "WindowModule.cs"
            {
#line 1110 "WindowModule.cs"
#line 1110 "WindowModule.cs"
                double csharp2cuda_temp_4 = (x)[row];
                mathblocks_window_exact_add(first, csharp2cuda_temp_4, 0, false);
#line 1111 "WindowModule.cs"
                if (variance)
#line 1112 "WindowModule.cs"
                {
#line 1113 "WindowModule.cs"
#line 1113 "WindowModule.cs"
                    double csharp2cuda_temp_5 = (x)[row];
                    mathblocks_window_exact_add_square(second, csharp2cuda_temp_5, false);
#line 1114 "WindowModule.cs"
#line 1114 "WindowModule.cs"
                    bool csharp2cuda_temp_6;
#line 1114 "WindowModule.cs"
                    if (((row) > (begin)))
                    {
#line 1114 "WindowModule.cs"
                        double csharp2cuda_temp_7 = (x)[row];
#line 1114 "WindowModule.cs"
                        double csharp2cuda_temp_8 = (x)[csharp2cuda_i32_sub(row, 1)];
#line 1114 "WindowModule.cs"
                        csharp2cuda_temp_6 = ((csharp2cuda_temp_7) != (csharp2cuda_temp_8));
                    }
                    else
                    {
#line 1114 "WindowModule.cs"
                        csharp2cuda_temp_6 = false;
                    }
                    if (csharp2cuda_temp_6)
                    {
#line 1115 "WindowModule.cs"
#line 1115 "WindowModule.cs"
                        int* csharp2cuda_temp_9 = &(changes);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
                    }
                }
#line 1117 "WindowModule.cs"
                if (((csharp2cuda_i32_sub(row, width)) >= (begin)))
#line 1118 "WindowModule.cs"
                {
#line 1119 "WindowModule.cs"
#line 1119 "WindowModule.cs"
                    double csharp2cuda_temp_10 = (x)[csharp2cuda_i32_sub(row, width)];
                    mathblocks_window_exact_add(first, csharp2cuda_temp_10, 0, true);
#line 1120 "WindowModule.cs"
                    if (variance)
#line 1121 "WindowModule.cs"
                    {
#line 1122 "WindowModule.cs"
#line 1122 "WindowModule.cs"
                        double csharp2cuda_temp_11 = (x)[csharp2cuda_i32_sub(row, width)];
                        mathblocks_window_exact_add_square(second, csharp2cuda_temp_11, true);
#line 1123 "WindowModule.cs"
#line 1123 "WindowModule.cs"
                        double csharp2cuda_temp_12 = (x)[csharp2cuda_i32_add(csharp2cuda_i32_sub(row, width), 1)];
#line 1123 "WindowModule.cs"
                        double csharp2cuda_temp_13 = (x)[csharp2cuda_i32_sub(row, width)];
                        if (((csharp2cuda_temp_12) != (csharp2cuda_temp_13)))
                        {
#line 1124 "WindowModule.cs"
#line 1124 "WindowModule.cs"
                            int* csharp2cuda_temp_14 = &(changes);
                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_14));
                        }
                    }
                }
#line 1127 "WindowModule.cs"
                if (((row) < (first_row)))
                {
#line 1128 "WindowModule.cs"
                    goto csharp2cuda_for_continue_0;
                }
#line 1129 "WindowModule.cs"
                bool computed = false;
#line 1130 "WindowModule.cs"
                double value = 0.0;
#line 1131 "WindowModule.cs"
                if (((row) >= (csharp2cuda_i32_sub(width, 1))))
#line 1132 "WindowModule.cs"
                {
#line 1133 "WindowModule.cs"
                    if ((!(variance)))
#line 1134 "WindowModule.cs"
                    {
#line 1135 "WindowModule.cs"
                        double low = 0.0;
#line 1136 "WindowModule.cs"
                        bool zero = true;
#line 1137 "WindowModule.cs"
                        if (((source) == (54)))
                        {
#line 1138 "WindowModule.cs"
#line 1138 "WindowModule.cs"
                            double* csharp2cuda_temp_15 = &(value);
#line 1138 "WindowModule.cs"
                            double csharp2cuda_temp_16 = mathblocks_window_exact_read_quotient(first, width);
                            (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
                        }
                        else
                        {
#line 1140 "WindowModule.cs"
#line 1140 "WindowModule.cs"
                            double* csharp2cuda_temp_17 = &(value);
#line 1140 "WindowModule.cs"
                            double* csharp2cuda_temp_18 = &(low);
#line 1140 "WindowModule.cs"
                            bool* csharp2cuda_temp_19 = &(zero);
                            mathblocks_window_exact_read_pair(first, csharp2cuda_temp_17, csharp2cuda_temp_18, csharp2cuda_temp_19);
                        }
#line 1141 "WindowModule.cs"
#line 1141 "WindowModule.cs"
                        bool* csharp2cuda_temp_20 = &(computed);
                        (*(csharp2cuda_temp_20) = isfinite(value));
                    }
                    else
#line 1144 "WindowModule.cs"
                    {
#line 1145 "WindowModule.cs"
                        double moment = 0.0;
#line 1146 "WindowModule.cs"
                        bool in_range = true;
#line 1147 "WindowModule.cs"
                        if (((changes) != (0)))
#line 1148 "WindowModule.cs"
                        {
#line 1149 "WindowModule.cs"
                            double s1h = 0.0;
#line 1150 "WindowModule.cs"
                            double s1l = 0.0;
#line 1151 "WindowModule.cs"
                            double s2h = 0.0;
#line 1152 "WindowModule.cs"
                            double s2l = 0.0;
#line 1153 "WindowModule.cs"
                            double qh = 0.0;
#line 1154 "WindowModule.cs"
                            double ql = 0.0;
#line 1155 "WindowModule.cs"
                            double rh = 0.0;
#line 1156 "WindowModule.cs"
                            double rl = 0.0;
#line 1157 "WindowModule.cs"
                            bool s1_zero = true;
#line 1158 "WindowModule.cs"
                            bool s2_zero = true;
#line 1159 "WindowModule.cs"
#line 1159 "WindowModule.cs"
                            double* csharp2cuda_temp_21 = &(s1h);
#line 1159 "WindowModule.cs"
                            double* csharp2cuda_temp_22 = &(s1l);
#line 1159 "WindowModule.cs"
                            bool* csharp2cuda_temp_23 = &(s1_zero);
                            mathblocks_window_exact_read_pair(first, csharp2cuda_temp_21, csharp2cuda_temp_22, csharp2cuda_temp_23);
#line 1160 "WindowModule.cs"
#line 1160 "WindowModule.cs"
                            double* csharp2cuda_temp_24 = &(s2h);
#line 1160 "WindowModule.cs"
                            double* csharp2cuda_temp_25 = &(s2l);
#line 1160 "WindowModule.cs"
                            bool* csharp2cuda_temp_26 = &(s2_zero);
                            mathblocks_window_exact_read_pair(second, csharp2cuda_temp_24, csharp2cuda_temp_25, csharp2cuda_temp_26);
#line 1161 "WindowModule.cs"
#line 1161 "WindowModule.cs"
                            double* csharp2cuda_temp_27 = &(qh);
#line 1161 "WindowModule.cs"
                            double* csharp2cuda_temp_28 = &(ql);
                            mathblocks_window_square(s1h, s1l, csharp2cuda_temp_27, csharp2cuda_temp_28);
#line 1162 "WindowModule.cs"
#line 1162 "WindowModule.cs"
                            double* csharp2cuda_temp_29 = &(rh);
#line 1162 "WindowModule.cs"
                            double* csharp2cuda_temp_30 = &(rl);
                            mathblocks_window_divide_by_integer(qh, ql, width, csharp2cuda_temp_29, csharp2cuda_temp_30);
#line 1163 "WindowModule.cs"
#line 1163 "WindowModule.cs"
                            double* csharp2cuda_temp_31 = &(moment);
#line 1163 "WindowModule.cs"
                            double csharp2cuda_temp_32 = mathblocks_window_subtract_rounded(s2h, s2l, rh, rl);
                            (*(csharp2cuda_temp_31) = csharp2cuda_temp_32);
#line 1164 "WindowModule.cs"
                            double largest = __longlong_as_double(9218868437227405311LL);
#line 1165 "WindowModule.cs"
#line 1165 "WindowModule.cs"
                            bool csharp2cuda_temp_33;
#line 1165 "WindowModule.cs"
                            if (!((!(mathblocks_window_in_range(s2h, largest)))))
                            {
#line 1165 "WindowModule.cs"
                                csharp2cuda_temp_33 = (!(mathblocks_window_in_range(qh, largest)));
                            }
                            else
                            {
#line 1165 "WindowModule.cs"
                                csharp2cuda_temp_33 = true;
                            }
#line 1165 "WindowModule.cs"
                            bool csharp2cuda_temp_34;
#line 1165 "WindowModule.cs"
                            if (!(csharp2cuda_temp_33))
                            {
#line 1165 "WindowModule.cs"
                                csharp2cuda_temp_34 = (!(mathblocks_window_in_range(rh, mathblocks_window_power_of_two(996))));
                            }
                            else
                            {
#line 1165 "WindowModule.cs"
                                csharp2cuda_temp_34 = true;
                            }
#line 1165 "WindowModule.cs"
                            bool csharp2cuda_temp_35;
#line 1165 "WindowModule.cs"
                            if (!(csharp2cuda_temp_34))
                            {
#line 1168 "WindowModule.cs"
                                bool csharp2cuda_temp_36;
#line 1168 "WindowModule.cs"
                                if (((s2h) == (0.0)))
                                {
#line 1168 "WindowModule.cs"
                                    csharp2cuda_temp_36 = (!(s2_zero));
                                }
                                else
                                {
#line 1168 "WindowModule.cs"
                                    csharp2cuda_temp_36 = false;
                                }
#line 1165 "WindowModule.cs"
                                csharp2cuda_temp_35 = csharp2cuda_temp_36;
                            }
                            else
                            {
#line 1165 "WindowModule.cs"
                                csharp2cuda_temp_35 = true;
                            }
#line 1165 "WindowModule.cs"
                            bool csharp2cuda_temp_37;
#line 1165 "WindowModule.cs"
                            if (!(csharp2cuda_temp_35))
                            {
#line 1168 "WindowModule.cs"
                                bool csharp2cuda_temp_38;
#line 1168 "WindowModule.cs"
                                if (((qh) == (0.0)))
                                {
#line 1168 "WindowModule.cs"
                                    csharp2cuda_temp_38 = ((s1h) != (0.0));
                                }
                                else
                                {
#line 1168 "WindowModule.cs"
                                    csharp2cuda_temp_38 = false;
                                }
#line 1165 "WindowModule.cs"
                                csharp2cuda_temp_37 = csharp2cuda_temp_38;
                            }
                            else
                            {
#line 1165 "WindowModule.cs"
                                csharp2cuda_temp_37 = true;
                            }
#line 1165 "WindowModule.cs"
                            bool csharp2cuda_temp_39;
#line 1165 "WindowModule.cs"
                            if (!(csharp2cuda_temp_37))
                            {
#line 1169 "WindowModule.cs"
                                bool csharp2cuda_temp_40;
#line 1169 "WindowModule.cs"
                                if (((moment) > (0.0)))
                                {
#line 1169 "WindowModule.cs"
                                    csharp2cuda_temp_40 = ((moment) < (mathblocks_window_power_of_two(csharp2cuda_i32_neg(968))));
                                }
                                else
                                {
#line 1169 "WindowModule.cs"
                                    csharp2cuda_temp_40 = false;
                                }
#line 1165 "WindowModule.cs"
                                csharp2cuda_temp_39 = csharp2cuda_temp_40;
                            }
                            else
                            {
#line 1165 "WindowModule.cs"
                                csharp2cuda_temp_39 = true;
                            }
                            if (csharp2cuda_temp_39)
                            {
#line 1170 "WindowModule.cs"
#line 1170 "WindowModule.cs"
                                bool* csharp2cuda_temp_41 = &(in_range);
                                (*(csharp2cuda_temp_41) = false);
                            }
                            else
                            {
#line 1171 "WindowModule.cs"
                                if (((moment) <= (0.0)))
                                {
#line 1172 "WindowModule.cs"
#line 1172 "WindowModule.cs"
                                    double* csharp2cuda_temp_42 = &(moment);
                                    (*(csharp2cuda_temp_42) = 0.0);
                                }
                            }
                        }
#line 1174 "WindowModule.cs"
#line 1174 "WindowModule.cs"
                        double* csharp2cuda_temp_43 = &(value);
#line 1174 "WindowModule.cs"
                        double csharp2cuda_temp_44 = __ddiv_rn(moment, divisor);
                        (*(csharp2cuda_temp_43) = csharp2cuda_temp_44);
#line 1175 "WindowModule.cs"
                        if (deviation)
                        {
#line 1176 "WindowModule.cs"
#line 1176 "WindowModule.cs"
                            double* csharp2cuda_temp_45 = &(value);
                            (*(csharp2cuda_temp_45) = mathblocks_square_root(value));
                        }
#line 1177 "WindowModule.cs"
#line 1177 "WindowModule.cs"
                        bool* csharp2cuda_temp_46 = &(computed);
#line 1177 "WindowModule.cs"
                        bool csharp2cuda_temp_47;
#line 1177 "WindowModule.cs"
                        if (in_range)
                        {
#line 1177 "WindowModule.cs"
                            csharp2cuda_temp_47 = isfinite(value);
                        }
                        else
                        {
#line 1177 "WindowModule.cs"
                            csharp2cuda_temp_47 = false;
                        }
                        (*(csharp2cuda_temp_46) = csharp2cuda_temp_47);
                    }
                }
#line 1180 "WindowModule.cs"
                if (sibling)
                {
#line 1181 "WindowModule.cs"
#line 1181 "WindowModule.cs"
                    int* csharp2cuda_temp_48 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_48) = computed);
                }
                else
                {
#line 1183 "WindowModule.cs"
#line 1183 "WindowModule.cs"
                    double* csharp2cuda_temp_49 = &((result)[row]);
#line 1183 "WindowModule.cs"
                    double csharp2cuda_temp_50;
#line 1183 "WindowModule.cs"
                    if (computed)
                    {
#line 1183 "WindowModule.cs"
                        csharp2cuda_temp_50 = value;
                    }
                    else
                    {
#line 1183 "WindowModule.cs"
                        csharp2cuda_temp_50 = fill;
                    }
                    (*(csharp2cuda_temp_49) = csharp2cuda_temp_50);
                }
            }
            csharp2cuda_for_continue_0:
#line 1108 "WindowModule.cs"
            int* csharp2cuda_temp_3 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
        }
    }
}

#line 1387 "WindowModule.cs"
__device__ void mathblocks_window_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 1393 "WindowModule.cs"
{
#line 1394 "WindowModule.cs"
    mathblocks_window_run(opcode, inputs, input_count, output, threadIdx.x, blockDim.x, csharp2cuda_i32_neg(1));
}

#line 268 "WindowModule.cs"
__device__ bool mathblocks_window_distance_correlation(
    const double* left_values,
    const double* right_values,
    int count,
    double* row_means,
    double* value)
#line 275 "WindowModule.cs"
{
#line 276 "WindowModule.cs"
    if (((count) <= (0)))
    {
#line 277 "WindowModule.cs"
        return false;
    }
#line 278 "WindowModule.cs"
    double* left_means = row_means;
#line 279 "WindowModule.cs"
    double* right_means = csharp2cuda_pointer_add(row_means, count);
#line 280 "WindowModule.cs"
    double left_total = mathblocks_window_distance_row_means(left_values, count, left_means);
#line 281 "WindowModule.cs"
    double right_total = mathblocks_window_distance_row_means(right_values, count, right_means);
#line 282 "WindowModule.cs"
    double covariance_square = 0.0;
#line 283 "WindowModule.cs"
    double left_variance_square = 0.0;
#line 284 "WindowModule.cs"
    double right_variance_square = 0.0;
#line 285 "WindowModule.cs"
    {
#line 285 "WindowModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 286 "WindowModule.cs"
            {
#line 287 "WindowModule.cs"
                {
#line 287 "WindowModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (count))))
                            break;
#line 288 "WindowModule.cs"
                        {
#line 289 "WindowModule.cs"
                            double csharp2cuda_temp_2 = (left_values)[row];
#line 289 "WindowModule.cs"
                            double csharp2cuda_temp_3 = (left_values)[column];
#line 290 "WindowModule.cs"
                            double csharp2cuda_temp_4 = (left_means)[row];
#line 290 "WindowModule.cs"
                            double csharp2cuda_temp_5 = (left_means)[column];
#line 289 "WindowModule.cs"
                            double left = __dsub_rn(fabs(__dsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3)), __dsub_rn(__dadd_rn(csharp2cuda_temp_4, csharp2cuda_temp_5), left_total));
#line 291 "WindowModule.cs"
                            double csharp2cuda_temp_6 = (right_values)[row];
#line 291 "WindowModule.cs"
                            double csharp2cuda_temp_7 = (right_values)[column];
#line 292 "WindowModule.cs"
                            double csharp2cuda_temp_8 = (right_means)[row];
#line 292 "WindowModule.cs"
                            double csharp2cuda_temp_9 = (right_means)[column];
#line 291 "WindowModule.cs"
                            double right = __dsub_rn(fabs(__dsub_rn(csharp2cuda_temp_6, csharp2cuda_temp_7)), __dsub_rn(__dadd_rn(csharp2cuda_temp_8, csharp2cuda_temp_9), right_total));
#line 293 "WindowModule.cs"
#line 293 "WindowModule.cs"
                            double* csharp2cuda_temp_10 = &(covariance_square);
#line 293 "WindowModule.cs"
                            double csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                            (*(csharp2cuda_temp_10) = __dadd_rn(csharp2cuda_temp_11, __dmul_rn(left, right)));
#line 294 "WindowModule.cs"
#line 294 "WindowModule.cs"
                            double* csharp2cuda_temp_12 = &(left_variance_square);
#line 294 "WindowModule.cs"
                            double csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
                            (*(csharp2cuda_temp_12) = __dadd_rn(csharp2cuda_temp_13, __dmul_rn(left, left)));
#line 295 "WindowModule.cs"
#line 295 "WindowModule.cs"
                            double* csharp2cuda_temp_14 = &(right_variance_square);
#line 295 "WindowModule.cs"
                            double csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
                            (*(csharp2cuda_temp_14) = __dadd_rn(csharp2cuda_temp_15, __dmul_rn(right, right)));
                        }
#line 287 "WindowModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
            }
#line 285 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 298 "WindowModule.cs"
#line 298 "WindowModule.cs"
    double* csharp2cuda_temp_16 = &(covariance_square);
#line 298 "WindowModule.cs"
    double csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
    (*(csharp2cuda_temp_16) = __ddiv_rn(csharp2cuda_temp_17, ((double)(csharp2cuda_i32_mul(count, count)))));
#line 299 "WindowModule.cs"
#line 299 "WindowModule.cs"
    double* csharp2cuda_temp_18 = &(left_variance_square);
#line 299 "WindowModule.cs"
    double csharp2cuda_temp_19 = *(csharp2cuda_temp_18);
    (*(csharp2cuda_temp_18) = __ddiv_rn(csharp2cuda_temp_19, ((double)(csharp2cuda_i32_mul(count, count)))));
#line 300 "WindowModule.cs"
#line 300 "WindowModule.cs"
    double* csharp2cuda_temp_20 = &(right_variance_square);
#line 300 "WindowModule.cs"
    double csharp2cuda_temp_21 = *(csharp2cuda_temp_20);
    (*(csharp2cuda_temp_20) = __ddiv_rn(csharp2cuda_temp_21, ((double)(csharp2cuda_i32_mul(count, count)))));
#line 301 "WindowModule.cs"
#line 301 "WindowModule.cs"
    double* csharp2cuda_temp_22 = value;
    (*(csharp2cuda_temp_22) = mathblocks_statistics_distance_correlation_value(covariance_square, left_variance_square, right_variance_square));
#line 303 "WindowModule.cs"
#line 303 "WindowModule.cs"
    double csharp2cuda_temp_23 = *(value);
    return isfinite(csharp2cuda_temp_23);
}

#line 243 "WindowModule.cs"
__device__ double mathblocks_window_distance_row_means(
    const double* values,
    int count,
    double* row_means)
#line 248 "WindowModule.cs"
{
#line 249 "WindowModule.cs"
    double total_mean = 0.0;
#line 250 "WindowModule.cs"
    {
#line 250 "WindowModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 251 "WindowModule.cs"
            {
#line 252 "WindowModule.cs"
#line 252 "WindowModule.cs"
                double* csharp2cuda_temp_1 = &((row_means)[row]);
                (*(csharp2cuda_temp_1) = 0.0);
#line 253 "WindowModule.cs"
                {
#line 253 "WindowModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (count))))
                            break;
#line 254 "WindowModule.cs"
                        {
#line 255 "WindowModule.cs"
                            double csharp2cuda_temp_3 = (values)[row];
#line 255 "WindowModule.cs"
                            double csharp2cuda_temp_4 = (values)[column];
#line 255 "WindowModule.cs"
                            double distance = fabs(__dsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 256 "WindowModule.cs"
#line 256 "WindowModule.cs"
                            double* csharp2cuda_temp_5 = &((row_means)[row]);
#line 256 "WindowModule.cs"
                            double csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
                            (*(csharp2cuda_temp_5) = __dadd_rn(csharp2cuda_temp_6, distance));
#line 257 "WindowModule.cs"
#line 257 "WindowModule.cs"
                            double* csharp2cuda_temp_7 = &(total_mean);
#line 257 "WindowModule.cs"
                            double csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
                            (*(csharp2cuda_temp_7) = __dadd_rn(csharp2cuda_temp_8, distance));
                        }
#line 253 "WindowModule.cs"
                        int* csharp2cuda_temp_2 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                    }
                }
#line 259 "WindowModule.cs"
#line 259 "WindowModule.cs"
                double* csharp2cuda_temp_9 = &((row_means)[row]);
#line 259 "WindowModule.cs"
                double csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
                (*(csharp2cuda_temp_9) = __ddiv_rn(csharp2cuda_temp_10, ((double)(count))));
            }
#line 250 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 261 "WindowModule.cs"
#line 261 "WindowModule.cs"
    double* csharp2cuda_temp_11 = &(total_mean);
#line 261 "WindowModule.cs"
    double csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
    (*(csharp2cuda_temp_11) = __ddiv_rn(csharp2cuda_temp_12, ((double)(csharp2cuda_i32_mul(count, count)))));
#line 262 "WindowModule.cs"
    return total_mean;
}

#line 1040 "WindowModule.cs"
__device__ void mathblocks_window_divide_by_integer(double h, double l, int width, double* qh, double* ql)
#line 1042 "WindowModule.cs"
{
#line 1043 "WindowModule.cs"
    double divisor = ((double)(width));
#line 1044 "WindowModule.cs"
    double high = __ddiv_rn(h, divisor);
#line 1045 "WindowModule.cs"
    double p = 0.0;
#line 1046 "WindowModule.cs"
    double e = 0.0;
#line 1047 "WindowModule.cs"
#line 1047 "WindowModule.cs"
    double* csharp2cuda_temp_0 = &(p);
#line 1047 "WindowModule.cs"
    double* csharp2cuda_temp_1 = &(e);
    mathblocks_window_two_product(high, divisor, csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 1048 "WindowModule.cs"
    double low = __ddiv_rn(__dadd_rn(__dsub_rn(__dsub_rn(h, p), e), l), divisor);
#line 1049 "WindowModule.cs"
    mathblocks_window_fast_two_sum(high, low, qh, ql);
}

#line 787 "WindowModule.cs"
__device__ void mathblocks_window_exact_add(long long* accumulator, double value, int shift, bool subtract)
#line 789 "WindowModule.cs"
{
#line 790 "WindowModule.cs"
    if (((value) == (0.0)))
    {
#line 791 "WindowModule.cs"
        return;
    }
#line 792 "WindowModule.cs"
    int index = mathblocks_window_exact_add_to(accumulator, value, shift, subtract);
#line 793 "WindowModule.cs"
#line 793 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (accumulator)[282];
    if (((((long long)(index))) < (csharp2cuda_temp_0)))
    {
#line 794 "WindowModule.cs"
#line 794 "WindowModule.cs"
        long long* csharp2cuda_temp_1 = &((accumulator)[282]);
        (*(csharp2cuda_temp_1) = ((long long)(index)));
    }
#line 795 "WindowModule.cs"
#line 795 "WindowModule.cs"
    long long csharp2cuda_temp_2 = (accumulator)[283];
    if (((((long long)(csharp2cuda_i32_add(index, 2)))) > (csharp2cuda_temp_2)))
    {
#line 796 "WindowModule.cs"
#line 796 "WindowModule.cs"
        long long* csharp2cuda_temp_3 = &((accumulator)[283]);
        (*(csharp2cuda_temp_3) = ((long long)(csharp2cuda_i32_add(index, 2))));
    }
#line 797 "WindowModule.cs"
#line 797 "WindowModule.cs"
    long long* csharp2cuda_temp_4 = &((accumulator)[284]);
#line 797 "WindowModule.cs"
    long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
    (*(csharp2cuda_temp_4) = csharp2cuda_i64_add(csharp2cuda_temp_5, 1LL));
#line 798 "WindowModule.cs"
#line 798 "WindowModule.cs"
    long long csharp2cuda_temp_6 = (accumulator)[284];
    if (((csharp2cuda_temp_6) == (134217728LL)))
#line 799 "WindowModule.cs"
    {
#line 800 "WindowModule.cs"
#line 800 "WindowModule.cs"
        long long csharp2cuda_temp_7 = (accumulator)[282];
#line 800 "WindowModule.cs"
        long long csharp2cuda_temp_8 = (accumulator)[283];
        mathblocks_window_exact_carry(accumulator, csharp2cuda_i32_from_bits(csharp2cuda_temp_7), csharp2cuda_i32_from_bits(csharp2cuda_temp_8));
#line 801 "WindowModule.cs"
#line 801 "WindowModule.cs"
        long long* csharp2cuda_temp_9 = &((accumulator)[283]);
#line 801 "WindowModule.cs"
        long long csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
        (*(csharp2cuda_temp_9) = csharp2cuda_i64_add(csharp2cuda_temp_10, 1LL));
#line 802 "WindowModule.cs"
#line 802 "WindowModule.cs"
        long long* csharp2cuda_temp_11 = &((accumulator)[284]);
        (*(csharp2cuda_temp_11) = 0LL);
    }
}

#line 830 "WindowModule.cs"
__device__ void mathblocks_window_exact_add_square(long long* accumulator, double value, bool subtract)
#line 832 "WindowModule.cs"
{
#line 833 "WindowModule.cs"
    if (((value) == (0.0)))
    {
#line 834 "WindowModule.cs"
        return;
    }
#line 835 "WindowModule.cs"
    double magnitude = fabs(value);
#line 836 "WindowModule.cs"
    double scaled = value;
#line 837 "WindowModule.cs"
    int shift = 0;
#line 838 "WindowModule.cs"
    if (((magnitude) < (mathblocks_window_power_of_two(csharp2cuda_i32_neg(400)))))
#line 839 "WindowModule.cs"
    {
#line 840 "WindowModule.cs"
#line 840 "WindowModule.cs"
        double* csharp2cuda_temp_0 = &(scaled);
        (*(csharp2cuda_temp_0) = __dmul_rn(value, mathblocks_window_power_of_two(600)));
#line 841 "WindowModule.cs"
#line 841 "WindowModule.cs"
        int* csharp2cuda_temp_1 = &(shift);
        (*(csharp2cuda_temp_1) = csharp2cuda_i32_neg(1200));
    }
    else
    {
#line 843 "WindowModule.cs"
        if (((magnitude) > (mathblocks_window_power_of_two(400))))
#line 844 "WindowModule.cs"
        {
#line 845 "WindowModule.cs"
#line 845 "WindowModule.cs"
            double* csharp2cuda_temp_2 = &(scaled);
            (*(csharp2cuda_temp_2) = __dmul_rn(value, mathblocks_window_power_of_two(csharp2cuda_i32_neg(600))));
#line 846 "WindowModule.cs"
#line 846 "WindowModule.cs"
            int* csharp2cuda_temp_3 = &(shift);
            (*(csharp2cuda_temp_3) = 1200);
        }
    }
#line 848 "WindowModule.cs"
    double product = 0.0;
#line 849 "WindowModule.cs"
    double error = 0.0;
#line 850 "WindowModule.cs"
#line 850 "WindowModule.cs"
    double* csharp2cuda_temp_4 = &(product);
#line 850 "WindowModule.cs"
    double* csharp2cuda_temp_5 = &(error);
    mathblocks_window_two_product(scaled, scaled, csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 851 "WindowModule.cs"
    mathblocks_window_exact_add(accumulator, product, shift, subtract);
#line 852 "WindowModule.cs"
    mathblocks_window_exact_add(accumulator, error, shift, subtract);
}

#line 724 "WindowModule.cs"
__device__ int mathblocks_window_exact_add_to(long long* target, double value, int shift, bool subtract)
#line 726 "WindowModule.cs"
{
#line 727 "WindowModule.cs"
    long long bits = __double_as_longlong(value);
#line 728 "WindowModule.cs"
    bool negative = ((((bits) < (0LL))) != (subtract));
#line 729 "WindowModule.cs"
    int biased = csharp2cuda_i32_from_bits(csharp2cuda_i64_and(csharp2cuda_i64_shr(bits, 52), 2047LL));
#line 730 "WindowModule.cs"
    long long significand = csharp2cuda_i64_and(bits, 4503599627370495LL);
#line 731 "WindowModule.cs"
    int exponent;
#line 732 "WindowModule.cs"
    if (((biased) == (0)))
#line 733 "WindowModule.cs"
    {
#line 734 "WindowModule.cs"
#line 734 "WindowModule.cs"
        int* csharp2cuda_temp_0 = &(exponent);
        (*(csharp2cuda_temp_0) = csharp2cuda_i32_neg(1074));
    }
    else
#line 737 "WindowModule.cs"
    {
#line 738 "WindowModule.cs"
#line 738 "WindowModule.cs"
        long long* csharp2cuda_temp_1 = &(significand);
#line 738 "WindowModule.cs"
        long long csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
        (*(csharp2cuda_temp_1) = csharp2cuda_i64_or(csharp2cuda_temp_2, csharp2cuda_i64_shl(1LL, 52)));
#line 739 "WindowModule.cs"
#line 739 "WindowModule.cs"
        int* csharp2cuda_temp_3 = &(exponent);
        (*(csharp2cuda_temp_3) = csharp2cuda_i32_sub(biased, 1075));
    }
#line 741 "WindowModule.cs"
    int position = csharp2cuda_i32_add(csharp2cuda_i32_add(exponent, shift), 2208);
#line 742 "WindowModule.cs"
    int index = csharp2cuda_i32_shr(position, 5);
#line 743 "WindowModule.cs"
    int offset = csharp2cuda_i32_and(position, 31);
#line 744 "WindowModule.cs"
    long long low_part = csharp2cuda_i64_shl(csharp2cuda_i64_and(significand, 4294967295LL), offset);
#line 745 "WindowModule.cs"
    long long high_part = csharp2cuda_i64_shl(csharp2cuda_i64_shr(significand, 32), offset);
#line 746 "WindowModule.cs"
    long long first = csharp2cuda_i64_and(low_part, 4294967295LL);
#line 747 "WindowModule.cs"
    long long second = csharp2cuda_i64_add(csharp2cuda_i64_shr(low_part, 32), csharp2cuda_i64_and(high_part, 4294967295LL));
#line 748 "WindowModule.cs"
    long long third = csharp2cuda_i64_shr(high_part, 32);
#line 749 "WindowModule.cs"
    if (negative)
#line 750 "WindowModule.cs"
    {
#line 751 "WindowModule.cs"
#line 751 "WindowModule.cs"
        long long* csharp2cuda_temp_4 = &((target)[index]);
#line 751 "WindowModule.cs"
        long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
        (*(csharp2cuda_temp_4) = csharp2cuda_i64_sub(csharp2cuda_temp_5, first));
#line 752 "WindowModule.cs"
#line 752 "WindowModule.cs"
        long long* csharp2cuda_temp_6 = &((target)[csharp2cuda_i32_add(index, 1)]);
#line 752 "WindowModule.cs"
        long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
        (*(csharp2cuda_temp_6) = csharp2cuda_i64_sub(csharp2cuda_temp_7, second));
#line 753 "WindowModule.cs"
#line 753 "WindowModule.cs"
        long long* csharp2cuda_temp_8 = &((target)[csharp2cuda_i32_add(index, 2)]);
#line 753 "WindowModule.cs"
        long long csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
        (*(csharp2cuda_temp_8) = csharp2cuda_i64_sub(csharp2cuda_temp_9, third));
    }
    else
#line 756 "WindowModule.cs"
    {
#line 757 "WindowModule.cs"
#line 757 "WindowModule.cs"
        long long* csharp2cuda_temp_10 = &((target)[index]);
#line 757 "WindowModule.cs"
        long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
        (*(csharp2cuda_temp_10) = csharp2cuda_i64_add(csharp2cuda_temp_11, first));
#line 758 "WindowModule.cs"
#line 758 "WindowModule.cs"
        long long* csharp2cuda_temp_12 = &((target)[csharp2cuda_i32_add(index, 1)]);
#line 758 "WindowModule.cs"
        long long csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
        (*(csharp2cuda_temp_12) = csharp2cuda_i64_add(csharp2cuda_temp_13, second));
#line 759 "WindowModule.cs"
#line 759 "WindowModule.cs"
        long long* csharp2cuda_temp_14 = &((target)[csharp2cuda_i32_add(index, 2)]);
#line 759 "WindowModule.cs"
        long long csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
        (*(csharp2cuda_temp_14) = csharp2cuda_i64_add(csharp2cuda_temp_15, third));
    }
#line 761 "WindowModule.cs"
    return index;
}

#line 891 "WindowModule.cs"
__device__ bool mathblocks_window_exact_any_below(const long long* value, int lowest, int position)
#line 893 "WindowModule.cs"
{
#line 894 "WindowModule.cs"
    int relative = csharp2cuda_i32_add(position, 2208);
#line 895 "WindowModule.cs"
    int index = csharp2cuda_i32_shr(relative, 5);
#line 896 "WindowModule.cs"
    int offset = csharp2cuda_i32_and(relative, 31);
#line 897 "WindowModule.cs"
#line 897 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (value)[index];
    if (((csharp2cuda_i64_and(csharp2cuda_temp_0, csharp2cuda_i64_sub(csharp2cuda_i64_shl(1LL, offset), 1LL))) != (0LL)))
    {
#line 898 "WindowModule.cs"
        return true;
    }
#line 899 "WindowModule.cs"
    {
#line 899 "WindowModule.cs"
        int chunk = lowest;
        while (true)
        {
            if (!(((chunk) < (index))))
                break;
#line 900 "WindowModule.cs"
#line 900 "WindowModule.cs"
            long long csharp2cuda_temp_2 = (value)[chunk];
            if (((csharp2cuda_temp_2) != (0LL)))
            {
#line 901 "WindowModule.cs"
                return true;
            }
#line 899 "WindowModule.cs"
            int* csharp2cuda_temp_1 = &(chunk);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 902 "WindowModule.cs"
    return false;
}

#line 877 "WindowModule.cs"
__device__ long long mathblocks_window_exact_bits(const long long* value, int position, int count)
#line 879 "WindowModule.cs"
{
#line 880 "WindowModule.cs"
    int relative = csharp2cuda_i32_add(position, 2208);
#line 881 "WindowModule.cs"
    int index = csharp2cuda_i32_shr(relative, 5);
#line 882 "WindowModule.cs"
    int offset = csharp2cuda_i32_and(relative, 31);
#line 883 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (value)[index];
#line 883 "WindowModule.cs"
    long long csharp2cuda_temp_1 = (value)[csharp2cuda_i32_add(index, 1)];
#line 883 "WindowModule.cs"
    unsigned long long word = ((((unsigned long long)(csharp2cuda_temp_0))) | (csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_temp_1)), 32)));
#line 884 "WindowModule.cs"
    unsigned long long result = csharp2cuda_u64_shr(word, offset);
#line 885 "WindowModule.cs"
    if (((offset) != (0)))
    {
#line 886 "WindowModule.cs"
#line 886 "WindowModule.cs"
        unsigned long long* csharp2cuda_temp_2 = &(result);
#line 886 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 886 "WindowModule.cs"
        long long csharp2cuda_temp_4 = (value)[csharp2cuda_i32_add(index, 2)];
        (*(csharp2cuda_temp_2) = ((csharp2cuda_temp_3) | (csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_temp_4)), csharp2cuda_i32_sub(64, offset)))));
    }
#line 887 "WindowModule.cs"
    return csharp2cuda_i64_from_bits(((result) & (((csharp2cuda_u64_shl(1ull, count)) - (1ull)))));
}

#line 766 "WindowModule.cs"
__device__ long long mathblocks_window_exact_carry(long long* target, int first, int last)
#line 768 "WindowModule.cs"
{
#line 769 "WindowModule.cs"
    long long carry = 0LL;
#line 770 "WindowModule.cs"
    {
#line 770 "WindowModule.cs"
        int index = first;
        while (true)
        {
            if (!(((index) <= (last))))
                break;
#line 771 "WindowModule.cs"
            {
#line 772 "WindowModule.cs"
                long long csharp2cuda_temp_1 = (target)[index];
#line 772 "WindowModule.cs"
                long long current = csharp2cuda_i64_add(csharp2cuda_temp_1, carry);
#line 773 "WindowModule.cs"
#line 773 "WindowModule.cs"
                long long* csharp2cuda_temp_2 = &(carry);
                (*(csharp2cuda_temp_2) = csharp2cuda_i64_shr(current, 32));
#line 774 "WindowModule.cs"
#line 774 "WindowModule.cs"
                long long* csharp2cuda_temp_3 = &((target)[index]);
                (*(csharp2cuda_temp_3) = csharp2cuda_i64_and(current, 4294967295LL));
            }
#line 770 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 776 "WindowModule.cs"
#line 776 "WindowModule.cs"
    long long* csharp2cuda_temp_4 = &((target)[csharp2cuda_i32_add(last, 1)]);
#line 776 "WindowModule.cs"
    long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
    (*(csharp2cuda_temp_4) = csharp2cuda_i64_add(csharp2cuda_temp_5, carry));
#line 777 "WindowModule.cs"
    return (target)[csharp2cuda_i32_add(last, 1)];
}

#line 713 "WindowModule.cs"
__device__ void mathblocks_window_exact_clear(long long* accumulator)
#line 715 "WindowModule.cs"
{
#line 716 "WindowModule.cs"
    {
#line 716 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (282))))
                break;
#line 717 "WindowModule.cs"
#line 717 "WindowModule.cs"
            long long* csharp2cuda_temp_1 = &((accumulator)[index]);
            (*(csharp2cuda_temp_1) = 0LL);
#line 716 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 718 "WindowModule.cs"
#line 718 "WindowModule.cs"
    long long* csharp2cuda_temp_2 = &((accumulator)[282]);
    (*(csharp2cuda_temp_2) = 141LL);
#line 719 "WindowModule.cs"
#line 719 "WindowModule.cs"
    long long* csharp2cuda_temp_3 = &((accumulator)[283]);
    (*(csharp2cuda_temp_3) = csharp2cuda_i64_neg(1LL));
#line 720 "WindowModule.cs"
#line 720 "WindowModule.cs"
    long long* csharp2cuda_temp_4 = &((accumulator)[284]);
    (*(csharp2cuda_temp_4) = 0LL);
}

#line 857 "WindowModule.cs"
__device__ int mathblocks_window_exact_load(long long* accumulator, bool* negative)
#line 859 "WindowModule.cs"
{
#line 860 "WindowModule.cs"
    long long* scratch = csharp2cuda_pointer_add(accumulator, 141);
#line 861 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (accumulator)[282];
#line 861 "WindowModule.cs"
    int lowest = csharp2cuda_i32_from_bits(csharp2cuda_temp_0);
#line 862 "WindowModule.cs"
    long long csharp2cuda_temp_1 = (accumulator)[283];
#line 862 "WindowModule.cs"
    int highest = csharp2cuda_i32_from_bits(csharp2cuda_temp_1);
#line 863 "WindowModule.cs"
    {
#line 863 "WindowModule.cs"
        int index = lowest;
        while (true)
        {
            if (!(((index) <= (highest))))
                break;
#line 864 "WindowModule.cs"
#line 864 "WindowModule.cs"
            long long* csharp2cuda_temp_3 = &((scratch)[index]);
#line 864 "WindowModule.cs"
            long long csharp2cuda_temp_4 = (accumulator)[index];
            (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 863 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
#line 865 "WindowModule.cs"
    {
#line 865 "WindowModule.cs"
        int index = csharp2cuda_i32_add(highest, 1);
        while (true)
        {
            if (!(((index) <= (csharp2cuda_i32_add(highest, 4)))))
                break;
#line 866 "WindowModule.cs"
#line 866 "WindowModule.cs"
            long long* csharp2cuda_temp_6 = &((scratch)[index]);
            (*(csharp2cuda_temp_6) = 0LL);
#line 865 "WindowModule.cs"
            int* csharp2cuda_temp_5 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
        }
    }
#line 867 "WindowModule.cs"
#line 867 "WindowModule.cs"
    bool* csharp2cuda_temp_7 = negative;
#line 867 "WindowModule.cs"
    long long csharp2cuda_temp_8 = mathblocks_window_exact_carry(scratch, lowest, highest);
    (*(csharp2cuda_temp_7) = ((csharp2cuda_temp_8) < (0LL)));
#line 868 "WindowModule.cs"
    if (*(negative))
#line 869 "WindowModule.cs"
    {
#line 870 "WindowModule.cs"
        mathblocks_window_exact_negate(scratch, lowest, csharp2cuda_i32_add(highest, 1));
#line 871 "WindowModule.cs"
        mathblocks_window_exact_carry(scratch, lowest, csharp2cuda_i32_add(highest, 1));
    }
#line 873 "WindowModule.cs"
    return csharp2cuda_i32_add(highest, 1);
}

#line 780 "WindowModule.cs"
__device__ void mathblocks_window_exact_negate(long long* target, int first, int last)
#line 782 "WindowModule.cs"
{
#line 783 "WindowModule.cs"
    {
#line 783 "WindowModule.cs"
        int index = first;
        while (true)
        {
            if (!(((index) <= (last))))
                break;
#line 784 "WindowModule.cs"
#line 784 "WindowModule.cs"
            long long* csharp2cuda_temp_1 = &((target)[index]);
#line 784 "WindowModule.cs"
            long long csharp2cuda_temp_2 = (target)[index];
            (*(csharp2cuda_temp_1) = csharp2cuda_i64_neg(csharp2cuda_temp_2));
#line 783 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 943 "WindowModule.cs"
__device__ void mathblocks_window_exact_read_pair(long long* accumulator, double* high, double* low, bool* zero)
#line 945 "WindowModule.cs"
{
#line 946 "WindowModule.cs"
#line 946 "WindowModule.cs"
    double* csharp2cuda_temp_0 = high;
    (*(csharp2cuda_temp_0) = 0.0);
#line 947 "WindowModule.cs"
#line 947 "WindowModule.cs"
    double* csharp2cuda_temp_1 = low;
    (*(csharp2cuda_temp_1) = 0.0);
#line 948 "WindowModule.cs"
#line 948 "WindowModule.cs"
    bool* csharp2cuda_temp_2 = zero;
    (*(csharp2cuda_temp_2) = true);
#line 949 "WindowModule.cs"
#line 949 "WindowModule.cs"
    long long csharp2cuda_temp_3 = (accumulator)[283];
    if (((csharp2cuda_temp_3) < (0LL)))
    {
#line 950 "WindowModule.cs"
        return;
    }
#line 951 "WindowModule.cs"
    long long* scratch = csharp2cuda_pointer_add(accumulator, 141);
#line 952 "WindowModule.cs"
    long long csharp2cuda_temp_4 = (accumulator)[282];
#line 952 "WindowModule.cs"
    int lowest = csharp2cuda_i32_from_bits(csharp2cuda_temp_4);
#line 953 "WindowModule.cs"
    bool negative = false;
#line 954 "WindowModule.cs"
    bool* csharp2cuda_temp_5 = &(negative);
#line 954 "WindowModule.cs"
    int top = mathblocks_window_exact_load(accumulator, csharp2cuda_temp_5);
#line 955 "WindowModule.cs"
    {
#line 955 "WindowModule.cs"
        int index = lowest;
        while (true)
        {
            if (!(((index) <= (top))))
                break;
#line 956 "WindowModule.cs"
#line 956 "WindowModule.cs"
            long long csharp2cuda_temp_7 = (scratch)[index];
            if (((csharp2cuda_temp_7) != (0LL)))
            {
#line 957 "WindowModule.cs"
#line 957 "WindowModule.cs"
                bool* csharp2cuda_temp_8 = zero;
                (*(csharp2cuda_temp_8) = false);
            }
#line 955 "WindowModule.cs"
            int* csharp2cuda_temp_6 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 958 "WindowModule.cs"
#line 958 "WindowModule.cs"
    double* csharp2cuda_temp_9 = high;
#line 958 "WindowModule.cs"
    double csharp2cuda_temp_10 = mathblocks_window_exact_round(scratch, lowest, top, false);
    (*(csharp2cuda_temp_9) = csharp2cuda_temp_10);
#line 959 "WindowModule.cs"
#line 959 "WindowModule.cs"
    double csharp2cuda_temp_11 = *(high);
    if ((!(isfinite(csharp2cuda_temp_11))))
#line 960 "WindowModule.cs"
    {
#line 961 "WindowModule.cs"
#line 961 "WindowModule.cs"
        double* csharp2cuda_temp_12 = high;
#line 961 "WindowModule.cs"
        double csharp2cuda_temp_13;
#line 961 "WindowModule.cs"
        if (negative)
        {
#line 961 "WindowModule.cs"
            double csharp2cuda_temp_14 = *(high);
#line 961 "WindowModule.cs"
            csharp2cuda_temp_13 = (-(csharp2cuda_temp_14));
        }
        else
        {
#line 961 "WindowModule.cs"
            csharp2cuda_temp_13 = *(high);
        }
        (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
#line 962 "WindowModule.cs"
        return;
    }
#line 964 "WindowModule.cs"
#line 964 "WindowModule.cs"
    double csharp2cuda_temp_15 = *(high);
    mathblocks_window_exact_add_to(scratch, csharp2cuda_temp_15, 0, true);
#line 965 "WindowModule.cs"
    long long csharp2cuda_temp_16 = mathblocks_window_exact_carry(scratch, lowest, top);
#line 965 "WindowModule.cs"
    bool rest_negative = ((csharp2cuda_temp_16) < (0LL));
#line 966 "WindowModule.cs"
    if (rest_negative)
#line 967 "WindowModule.cs"
    {
#line 968 "WindowModule.cs"
        mathblocks_window_exact_negate(scratch, lowest, csharp2cuda_i32_add(top, 1));
#line 969 "WindowModule.cs"
        mathblocks_window_exact_carry(scratch, lowest, csharp2cuda_i32_add(top, 1));
    }
#line 971 "WindowModule.cs"
#line 971 "WindowModule.cs"
    double* csharp2cuda_temp_17 = low;
#line 971 "WindowModule.cs"
    double csharp2cuda_temp_18 = mathblocks_window_exact_round(scratch, lowest, csharp2cuda_i32_add(top, 1), false);
    (*(csharp2cuda_temp_17) = csharp2cuda_temp_18);
#line 972 "WindowModule.cs"
    if (rest_negative)
    {
#line 973 "WindowModule.cs"
#line 973 "WindowModule.cs"
        double* csharp2cuda_temp_19 = low;
#line 973 "WindowModule.cs"
        double csharp2cuda_temp_20 = *(low);
        (*(csharp2cuda_temp_19) = (-(csharp2cuda_temp_20)));
    }
#line 974 "WindowModule.cs"
    if (negative)
#line 975 "WindowModule.cs"
    {
#line 976 "WindowModule.cs"
#line 976 "WindowModule.cs"
        double* csharp2cuda_temp_21 = high;
#line 976 "WindowModule.cs"
        double csharp2cuda_temp_22 = *(high);
        (*(csharp2cuda_temp_21) = (-(csharp2cuda_temp_22)));
#line 977 "WindowModule.cs"
#line 977 "WindowModule.cs"
        double* csharp2cuda_temp_23 = low;
#line 977 "WindowModule.cs"
        double csharp2cuda_temp_24 = *(low);
        (*(csharp2cuda_temp_23) = (-(csharp2cuda_temp_24)));
    }
}

#line 984 "WindowModule.cs"
__device__ double mathblocks_window_exact_read_quotient(long long* accumulator, int divisor)
#line 986 "WindowModule.cs"
{
#line 987 "WindowModule.cs"
#line 987 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (accumulator)[283];
    if (((csharp2cuda_temp_0) < (0LL)))
    {
#line 988 "WindowModule.cs"
        return 0.0;
    }
#line 989 "WindowModule.cs"
    long long* scratch = csharp2cuda_pointer_add(accumulator, 141);
#line 990 "WindowModule.cs"
    long long csharp2cuda_temp_1 = (accumulator)[282];
#line 990 "WindowModule.cs"
    int lowest = csharp2cuda_i32_from_bits(csharp2cuda_temp_1);
#line 991 "WindowModule.cs"
    bool negative = false;
#line 992 "WindowModule.cs"
    bool* csharp2cuda_temp_2 = &(negative);
#line 992 "WindowModule.cs"
    int top = mathblocks_window_exact_load(accumulator, csharp2cuda_temp_2);
#line 993 "WindowModule.cs"
    int leading = top;
#line 994 "WindowModule.cs"
    while (true)
    {
#line 994 "WindowModule.cs"
        bool csharp2cuda_temp_3;
#line 994 "WindowModule.cs"
        if (((leading) > (lowest)))
        {
#line 994 "WindowModule.cs"
            long long csharp2cuda_temp_4 = (scratch)[leading];
#line 994 "WindowModule.cs"
            csharp2cuda_temp_3 = ((csharp2cuda_temp_4) == (0LL));
        }
        else
        {
#line 994 "WindowModule.cs"
            csharp2cuda_temp_3 = false;
        }
        if (!(csharp2cuda_temp_3))
            break;
#line 995 "WindowModule.cs"
#line 995 "WindowModule.cs"
        int* csharp2cuda_temp_5 = &(leading);
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
    }
#line 996 "WindowModule.cs"
    int csharp2cuda_temp_6;
#line 996 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(leading, 4)) < (lowest)))
    {
#line 996 "WindowModule.cs"
        csharp2cuda_temp_6 = csharp2cuda_i32_sub(leading, 4);
    }
    else
    {
#line 996 "WindowModule.cs"
        csharp2cuda_temp_6 = lowest;
    }
#line 996 "WindowModule.cs"
    int start = csharp2cuda_temp_6;
#line 997 "WindowModule.cs"
    if (((start) < (0)))
    {
#line 998 "WindowModule.cs"
#line 998 "WindowModule.cs"
        int* csharp2cuda_temp_7 = &(start);
        (*(csharp2cuda_temp_7) = 0);
    }
#line 999 "WindowModule.cs"
    long long remainder = 0LL;
#line 1000 "WindowModule.cs"
    {
#line 1000 "WindowModule.cs"
        int index = csharp2cuda_i32_add(top, 1);
        while (true)
        {
            if (!(((index) >= (start))))
                break;
#line 1001 "WindowModule.cs"
            {
#line 1002 "WindowModule.cs"
                long long csharp2cuda_temp_9 = (scratch)[index];
#line 1002 "WindowModule.cs"
                long long current = csharp2cuda_i64_or(csharp2cuda_i64_shl(remainder, 32), csharp2cuda_temp_9);
#line 1003 "WindowModule.cs"
#line 1003 "WindowModule.cs"
                long long* csharp2cuda_temp_10 = &((scratch)[index]);
#line 1003 "WindowModule.cs"
                long long csharp2cuda_temp_11 = csharp2cuda_i64_div(current, ((long long)(divisor)));
                (*(csharp2cuda_temp_10) = csharp2cuda_temp_11);
#line 1004 "WindowModule.cs"
#line 1004 "WindowModule.cs"
                long long* csharp2cuda_temp_12 = &(remainder);
#line 1004 "WindowModule.cs"
                long long csharp2cuda_temp_13 = csharp2cuda_i64_rem(current, ((long long)(divisor)));
                (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
            }
#line 1000 "WindowModule.cs"
            int* csharp2cuda_temp_8 = &(index);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_8));
        }
    }
#line 1006 "WindowModule.cs"
    double result = mathblocks_window_exact_round(scratch, start, csharp2cuda_i32_add(top, 1), ((remainder) != (0LL)));
#line 1007 "WindowModule.cs"
    {
#line 1007 "WindowModule.cs"
        int index = start;
        while (true)
        {
            if (!(((index) < (lowest))))
                break;
#line 1008 "WindowModule.cs"
#line 1008 "WindowModule.cs"
            long long* csharp2cuda_temp_15 = &((scratch)[index]);
            (*(csharp2cuda_temp_15) = 0LL);
#line 1007 "WindowModule.cs"
            int* csharp2cuda_temp_14 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
        }
    }
#line 1009 "WindowModule.cs"
#line 1009 "WindowModule.cs"
    double csharp2cuda_temp_16;
#line 1009 "WindowModule.cs"
    if (negative)
    {
#line 1009 "WindowModule.cs"
        csharp2cuda_temp_16 = (-(result));
    }
    else
    {
#line 1009 "WindowModule.cs"
        csharp2cuda_temp_16 = result;
    }
    return csharp2cuda_temp_16;
}

#line 907 "WindowModule.cs"
__device__ double mathblocks_window_exact_round(const long long* value, int lowest, int top, bool sticky)
#line 909 "WindowModule.cs"
{
#line 910 "WindowModule.cs"
    int chunk = top;
#line 911 "WindowModule.cs"
    while (true)
    {
#line 911 "WindowModule.cs"
        bool csharp2cuda_temp_0;
#line 911 "WindowModule.cs"
        if (((chunk) >= (lowest)))
        {
#line 911 "WindowModule.cs"
            long long csharp2cuda_temp_1 = (value)[chunk];
#line 911 "WindowModule.cs"
            csharp2cuda_temp_0 = ((csharp2cuda_temp_1) == (0LL));
        }
        else
        {
#line 911 "WindowModule.cs"
            csharp2cuda_temp_0 = false;
        }
        if (!(csharp2cuda_temp_0))
            break;
#line 912 "WindowModule.cs"
#line 912 "WindowModule.cs"
        int* csharp2cuda_temp_2 = &(chunk);
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_2));
    }
#line 913 "WindowModule.cs"
    if (((chunk) < (lowest)))
    {
#line 914 "WindowModule.cs"
        return 0.0;
    }
#line 915 "WindowModule.cs"
    int bit = 31;
#line 916 "WindowModule.cs"
    while (true)
    {
#line 916 "WindowModule.cs"
        long long csharp2cuda_temp_3 = (value)[chunk];
        if (!(((csharp2cuda_i64_and(csharp2cuda_i64_shr(csharp2cuda_temp_3, bit), 1LL)) == (0LL))))
            break;
#line 917 "WindowModule.cs"
#line 917 "WindowModule.cs"
        int* csharp2cuda_temp_4 = &(bit);
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_4));
    }
#line 918 "WindowModule.cs"
    int most = csharp2cuda_i32_add(csharp2cuda_i32_add(csharp2cuda_i32_neg(2208), csharp2cuda_i32_mul(32, chunk)), bit);
#line 919 "WindowModule.cs"
    int csharp2cuda_temp_5;
#line 919 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(most, 52)) < (csharp2cuda_i32_neg(1074))))
    {
#line 919 "WindowModule.cs"
        csharp2cuda_temp_5 = csharp2cuda_i32_neg(1074);
    }
    else
    {
#line 919 "WindowModule.cs"
        csharp2cuda_temp_5 = csharp2cuda_i32_sub(most, 52);
    }
#line 919 "WindowModule.cs"
    int least = csharp2cuda_temp_5;
#line 920 "WindowModule.cs"
    int count = csharp2cuda_i32_add(csharp2cuda_i32_sub(most, least), 1);
#line 921 "WindowModule.cs"
    long long csharp2cuda_temp_6;
#line 921 "WindowModule.cs"
    if (((count) > (0)))
    {
#line 921 "WindowModule.cs"
        csharp2cuda_temp_6 = mathblocks_window_exact_bits(value, least, count);
    }
    else
    {
#line 921 "WindowModule.cs"
        csharp2cuda_temp_6 = 0LL;
    }
#line 921 "WindowModule.cs"
    long long significand = csharp2cuda_temp_6;
#line 922 "WindowModule.cs"
    long long csharp2cuda_temp_7 = mathblocks_window_exact_bits(value, csharp2cuda_i32_sub(least, 1), 1);
#line 922 "WindowModule.cs"
    bool round = ((csharp2cuda_temp_7) != (0LL));
#line 923 "WindowModule.cs"
    bool csharp2cuda_temp_8;
#line 923 "WindowModule.cs"
    if (!(sticky))
    {
#line 923 "WindowModule.cs"
        csharp2cuda_temp_8 = mathblocks_window_exact_any_below(value, lowest, csharp2cuda_i32_sub(least, 1));
    }
    else
    {
#line 923 "WindowModule.cs"
        csharp2cuda_temp_8 = true;
    }
#line 923 "WindowModule.cs"
    bool below = csharp2cuda_temp_8;
#line 924 "WindowModule.cs"
#line 924 "WindowModule.cs"
    bool csharp2cuda_temp_9;
#line 924 "WindowModule.cs"
    if (round)
    {
#line 924 "WindowModule.cs"
        bool csharp2cuda_temp_10;
#line 924 "WindowModule.cs"
        if (!(below))
        {
#line 924 "WindowModule.cs"
            csharp2cuda_temp_10 = ((csharp2cuda_i64_and(significand, 1LL)) != (0LL));
        }
        else
        {
#line 924 "WindowModule.cs"
            csharp2cuda_temp_10 = true;
        }
#line 924 "WindowModule.cs"
        csharp2cuda_temp_9 = csharp2cuda_temp_10;
    }
    else
    {
#line 924 "WindowModule.cs"
        csharp2cuda_temp_9 = false;
    }
    if (csharp2cuda_temp_9)
    {
#line 925 "WindowModule.cs"
#line 925 "WindowModule.cs"
        long long* csharp2cuda_temp_11 = &(significand);
        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_11));
    }
#line 926 "WindowModule.cs"
    if (((significand) == (csharp2cuda_i64_shl(1LL, 53))))
#line 927 "WindowModule.cs"
    {
#line 928 "WindowModule.cs"
#line 928 "WindowModule.cs"
        long long* csharp2cuda_temp_12 = &(significand);
        (*(csharp2cuda_temp_12) = csharp2cuda_i64_shl(1LL, 52));
#line 929 "WindowModule.cs"
#line 929 "WindowModule.cs"
        int* csharp2cuda_temp_13 = &(least);
        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
    }
#line 931 "WindowModule.cs"
    if (((significand) >= (csharp2cuda_i64_shl(1LL, 52))))
#line 932 "WindowModule.cs"
    {
#line 933 "WindowModule.cs"
        int biased = csharp2cuda_i32_add(least, 1075);
#line 934 "WindowModule.cs"
        if (((biased) >= (2047)))
        {
#line 935 "WindowModule.cs"
            return __longlong_as_double(9218868437227405312LL);
        }
#line 936 "WindowModule.cs"
        return __longlong_as_double(csharp2cuda_i64_or(csharp2cuda_i64_shl(((long long)(biased)), 52), csharp2cuda_i64_sub(significand, csharp2cuda_i64_shl(1LL, 52))));
    }
#line 938 "WindowModule.cs"
    return __longlong_as_double(significand);
}

#line 1021 "WindowModule.cs"
__device__ void mathblocks_window_fast_two_sum(double a, double b, double* s, double* e)
#line 1023 "WindowModule.cs"
{
#line 1024 "WindowModule.cs"
#line 1024 "WindowModule.cs"
    double* csharp2cuda_temp_0 = s;
    (*(csharp2cuda_temp_0) = __dadd_rn(a, b));
#line 1025 "WindowModule.cs"
#line 1025 "WindowModule.cs"
    double* csharp2cuda_temp_1 = e;
#line 1025 "WindowModule.cs"
    double csharp2cuda_temp_2 = *(s);
    (*(csharp2cuda_temp_1) = __dsub_rn(b, __dsub_rn(csharp2cuda_temp_2, a)));
}

#line 307 "WindowModule.cs"
__device__ void mathblocks_window_heap_sift(double* values, int root, int end)
#line 309 "WindowModule.cs"
{
#line 310 "WindowModule.cs"
    int child = csharp2cuda_i32_add(csharp2cuda_i32_mul(2, root), 1);
#line 311 "WindowModule.cs"
    while (true)
    {
        if (!(((child) < (end))))
            break;
#line 312 "WindowModule.cs"
        {
#line 313 "WindowModule.cs"
#line 313 "WindowModule.cs"
            bool csharp2cuda_temp_0;
#line 313 "WindowModule.cs"
            if (((csharp2cuda_i32_add(child, 1)) < (end)))
            {
#line 313 "WindowModule.cs"
                double csharp2cuda_temp_1 = (values)[csharp2cuda_i32_add(child, 1)];
#line 313 "WindowModule.cs"
                double csharp2cuda_temp_2 = (values)[child];
#line 313 "WindowModule.cs"
                csharp2cuda_temp_0 = ((csharp2cuda_temp_1) > (csharp2cuda_temp_2));
            }
            else
            {
#line 313 "WindowModule.cs"
                csharp2cuda_temp_0 = false;
            }
            if (csharp2cuda_temp_0)
            {
#line 314 "WindowModule.cs"
#line 314 "WindowModule.cs"
                int* csharp2cuda_temp_3 = &(child);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
            }
#line 315 "WindowModule.cs"
#line 315 "WindowModule.cs"
            double csharp2cuda_temp_4 = (values)[child];
#line 315 "WindowModule.cs"
            double csharp2cuda_temp_5 = (values)[root];
            if ((!(((csharp2cuda_temp_4) > (csharp2cuda_temp_5)))))
            {
#line 316 "WindowModule.cs"
                break;
            }
#line 317 "WindowModule.cs"
            double moved = (values)[root];
#line 318 "WindowModule.cs"
#line 318 "WindowModule.cs"
            double* csharp2cuda_temp_6 = &((values)[root]);
#line 318 "WindowModule.cs"
            double csharp2cuda_temp_7 = (values)[child];
            (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 319 "WindowModule.cs"
#line 319 "WindowModule.cs"
            double* csharp2cuda_temp_8 = &((values)[child]);
            (*(csharp2cuda_temp_8) = moved);
#line 320 "WindowModule.cs"
#line 320 "WindowModule.cs"
            int* csharp2cuda_temp_9 = &(root);
            (*(csharp2cuda_temp_9) = child);
#line 321 "WindowModule.cs"
#line 321 "WindowModule.cs"
            int* csharp2cuda_temp_10 = &(child);
            (*(csharp2cuda_temp_10) = csharp2cuda_i32_add(csharp2cuda_i32_mul(2, root), 1));
        }
    }
}

#line 327 "WindowModule.cs"
__device__ void mathblocks_window_heap_sort(double* values, int count)
#line 329 "WindowModule.cs"
{
#line 330 "WindowModule.cs"
    {
#line 330 "WindowModule.cs"
        int csharp2cuda_temp_0 = csharp2cuda_i32_div(count, 2);
#line 330 "WindowModule.cs"
        int start = csharp2cuda_i32_sub(csharp2cuda_temp_0, 1);
        while (true)
        {
            if (!(((start) >= (0))))
                break;
#line 331 "WindowModule.cs"
            mathblocks_window_heap_sift(values, start, count);
#line 330 "WindowModule.cs"
            int* csharp2cuda_temp_1 = &(start);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_1));
        }
    }
#line 332 "WindowModule.cs"
    {
#line 332 "WindowModule.cs"
        int end = csharp2cuda_i32_sub(count, 1);
        while (true)
        {
            if (!(((end) > (0))))
                break;
#line 333 "WindowModule.cs"
            {
#line 334 "WindowModule.cs"
                double top = (values)[0];
#line 335 "WindowModule.cs"
#line 335 "WindowModule.cs"
                double* csharp2cuda_temp_3 = &((values)[0]);
#line 335 "WindowModule.cs"
                double csharp2cuda_temp_4 = (values)[end];
                (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 336 "WindowModule.cs"
#line 336 "WindowModule.cs"
                double* csharp2cuda_temp_5 = &((values)[end]);
                (*(csharp2cuda_temp_5) = top);
#line 337 "WindowModule.cs"
                mathblocks_window_heap_sift(values, 0, end);
            }
#line 332 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(end);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_2));
        }
    }
}

#line 1074 "WindowModule.cs"
__device__ bool mathblocks_window_in_range(double value, double largest)
#line 1076 "WindowModule.cs"
{
#line 1077 "WindowModule.cs"
#line 1077 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 1077 "WindowModule.cs"
    if (!(((value) == (0.0))))
    {
#line 1078 "WindowModule.cs"
        bool csharp2cuda_temp_1;
#line 1078 "WindowModule.cs"
        if (((fabs(value)) >= (mathblocks_window_power_of_two(csharp2cuda_i32_neg(968)))))
        {
#line 1078 "WindowModule.cs"
            csharp2cuda_temp_1 = ((fabs(value)) <= (largest));
        }
        else
        {
#line 1078 "WindowModule.cs"
            csharp2cuda_temp_1 = false;
        }
#line 1077 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
    }
    else
    {
#line 1077 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
    return csharp2cuda_temp_0;
}

#line 707 "WindowModule.cs"
__device__ double mathblocks_window_power_of_two(int exponent)
#line 709 "WindowModule.cs"
{
#line 710 "WindowModule.cs"
    return __longlong_as_double(csharp2cuda_i64_shl(((long long)(csharp2cuda_i32_add(exponent, 1023))), 52));
}

#line 1254 "WindowModule.cs"
__device__ void mathblocks_window_publish(MathBlockSlot* output, bool valid, int count, int thread)
#line 1256 "WindowModule.cs"
{
#line 1257 "WindowModule.cs"
    if (((thread) != (0)))
    {
#line 1258 "WindowModule.cs"
        return;
    }
#line 1259 "WindowModule.cs"
#line 1259 "WindowModule.cs"
    double* csharp2cuda_temp_0 = &((output)->scalar_value);
    (*(csharp2cuda_temp_0) = 0.0);
#line 1260 "WindowModule.cs"
#line 1260 "WindowModule.cs"
    int* csharp2cuda_temp_1 = &((output)->boolean_value);
    (*(csharp2cuda_temp_1) = 0);
#line 1261 "WindowModule.cs"
#line 1261 "WindowModule.cs"
    int* csharp2cuda_temp_2 = &((output)->columns);
    (*(csharp2cuda_temp_2) = 0);
#line 1262 "WindowModule.cs"
#line 1262 "WindowModule.cs"
    int* csharp2cuda_temp_3 = &((output)->rows);
#line 1262 "WindowModule.cs"
    int csharp2cuda_temp_4;
#line 1262 "WindowModule.cs"
    if (valid)
    {
#line 1262 "WindowModule.cs"
        csharp2cuda_temp_4 = count;
    }
    else
    {
#line 1262 "WindowModule.cs"
        csharp2cuda_temp_4 = 0;
    }
    (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 1263 "WindowModule.cs"
#line 1263 "WindowModule.cs"
    int* csharp2cuda_temp_5 = &((output)->count);
#line 1263 "WindowModule.cs"
    int csharp2cuda_temp_6;
#line 1263 "WindowModule.cs"
    if (valid)
    {
#line 1263 "WindowModule.cs"
        csharp2cuda_temp_6 = count;
    }
    else
    {
#line 1263 "WindowModule.cs"
        csharp2cuda_temp_6 = 0;
    }
    (*(csharp2cuda_temp_5) = csharp2cuda_temp_6);
#line 1264 "WindowModule.cs"
#line 1264 "WindowModule.cs"
    int* csharp2cuda_temp_7 = &((output)->valid);
    (*(csharp2cuda_temp_7) = valid);
}

#line 375 "WindowModule.cs"
__device__ void mathblocks_window_ranks(
    const double* a,
    const double* b,
    int count,
    double* scratch)
#line 381 "WindowModule.cs"
{
#line 382 "WindowModule.cs"
    double* left = scratch;
#line 383 "WindowModule.cs"
    double* right = csharp2cuda_pointer_add(scratch, count);
#line 384 "WindowModule.cs"
    bool fast = ((count) <= (268435456));
#line 385 "WindowModule.cs"
    {
#line 385 "WindowModule.cs"
        int index = 0;
        while (true)
        {
#line 385 "WindowModule.cs"
            bool csharp2cuda_temp_1;
#line 385 "WindowModule.cs"
            if (fast)
            {
#line 385 "WindowModule.cs"
                csharp2cuda_temp_1 = ((index) < (count));
            }
            else
            {
#line 385 "WindowModule.cs"
                csharp2cuda_temp_1 = false;
            }
            if (!(csharp2cuda_temp_1))
                break;
#line 386 "WindowModule.cs"
#line 386 "WindowModule.cs"
            double csharp2cuda_temp_2 = (a)[index];
#line 386 "WindowModule.cs"
            bool csharp2cuda_temp_3;
#line 386 "WindowModule.cs"
            if (!(isnan(csharp2cuda_temp_2)))
            {
#line 386 "WindowModule.cs"
                double csharp2cuda_temp_4 = (b)[index];
#line 386 "WindowModule.cs"
                csharp2cuda_temp_3 = isnan(csharp2cuda_temp_4);
            }
            else
            {
#line 386 "WindowModule.cs"
                csharp2cuda_temp_3 = true;
            }
            if (csharp2cuda_temp_3)
            {
#line 387 "WindowModule.cs"
#line 387 "WindowModule.cs"
                bool* csharp2cuda_temp_5 = &(fast);
                (*(csharp2cuda_temp_5) = false);
            }
#line 385 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 388 "WindowModule.cs"
    if ((!(fast)))
#line 389 "WindowModule.cs"
    {
#line 390 "WindowModule.cs"
        mathblocks_statistics_rank(a, count, left);
#line 391 "WindowModule.cs"
        mathblocks_statistics_rank(b, count, right);
#line 392 "WindowModule.cs"
        return;
    }
#line 394 "WindowModule.cs"
    {
#line 394 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 395 "WindowModule.cs"
#line 395 "WindowModule.cs"
            double* csharp2cuda_temp_7 = &((right)[index]);
#line 395 "WindowModule.cs"
            double csharp2cuda_temp_8 = (a)[index];
            (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 394 "WindowModule.cs"
            int* csharp2cuda_temp_6 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 396 "WindowModule.cs"
    mathblocks_window_heap_sort(right, count);
#line 402 "WindowModule.cs"
    {
#line 402 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 403 "WindowModule.cs"
            {
#line 404 "WindowModule.cs"
                double csharp2cuda_temp_10 = (a)[index];
#line 404 "WindowModule.cs"
                double csharp2cuda_temp_11 = mathblocks_window_sorted_rank(right, count, csharp2cuda_temp_10);
#line 404 "WindowModule.cs"
                long long twice = csharp2cuda_f64_to_i64(__dmul_rn(csharp2cuda_temp_11, 2.0));
#line 405 "WindowModule.cs"
#line 405 "WindowModule.cs"
                double* csharp2cuda_temp_12 = &((left)[index]);
                (*(csharp2cuda_temp_12) = __longlong_as_double(csharp2cuda_i64_shl(twice, 32)));
            }
#line 402 "WindowModule.cs"
            int* csharp2cuda_temp_9 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
        }
    }
#line 407 "WindowModule.cs"
    {
#line 407 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 408 "WindowModule.cs"
#line 408 "WindowModule.cs"
            double* csharp2cuda_temp_14 = &((right)[index]);
#line 408 "WindowModule.cs"
            double csharp2cuda_temp_15 = (b)[index];
            (*(csharp2cuda_temp_14) = csharp2cuda_temp_15);
#line 407 "WindowModule.cs"
            int* csharp2cuda_temp_13 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
        }
    }
#line 409 "WindowModule.cs"
    mathblocks_window_heap_sort(right, count);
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
                double csharp2cuda_temp_17 = (b)[index];
#line 412 "WindowModule.cs"
                double csharp2cuda_temp_18 = mathblocks_window_sorted_rank(right, count, csharp2cuda_temp_17);
#line 412 "WindowModule.cs"
                long long twice = csharp2cuda_f64_to_i64(__dmul_rn(csharp2cuda_temp_18, 2.0));
#line 413 "WindowModule.cs"
#line 413 "WindowModule.cs"
                double* csharp2cuda_temp_19 = &((left)[index]);
#line 413 "WindowModule.cs"
                double csharp2cuda_temp_20 = (left)[index];
                (*(csharp2cuda_temp_19) = __longlong_as_double(csharp2cuda_i64_or(__double_as_longlong(csharp2cuda_temp_20), twice)));
            }
#line 410 "WindowModule.cs"
            int* csharp2cuda_temp_16 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
        }
    }
#line 415 "WindowModule.cs"
    {
#line 415 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 416 "WindowModule.cs"
            {
#line 417 "WindowModule.cs"
                double csharp2cuda_temp_22 = (left)[index];
#line 417 "WindowModule.cs"
                long long packed = __double_as_longlong(csharp2cuda_temp_22);
#line 418 "WindowModule.cs"
#line 418 "WindowModule.cs"
                double* csharp2cuda_temp_23 = &((right)[index]);
                (*(csharp2cuda_temp_23) = __dmul_rn(((double)(csharp2cuda_i64_and(packed, 4294967295LL))), 0.5));
#line 419 "WindowModule.cs"
#line 419 "WindowModule.cs"
                double* csharp2cuda_temp_24 = &((left)[index]);
                (*(csharp2cuda_temp_24) = __dmul_rn(((double)(csharp2cuda_i64_and(csharp2cuda_i64_shr(packed, 32), 4294967295LL))), 0.5));
            }
#line 415 "WindowModule.cs"
            int* csharp2cuda_temp_21 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
        }
    }
}

#line 1270 "WindowModule.cs"
__device__ void mathblocks_window_run(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int thread,
    int threads,
    int scratch_capacity)
#line 1279 "WindowModule.cs"
{
#line 1280 "WindowModule.cs"
    int source = csharp2cuda_i32_div(opcode, 2);
#line 1281 "WindowModule.cs"
    int csharp2cuda_temp_0 = csharp2cuda_i32_rem(opcode, 2);
#line 1281 "WindowModule.cs"
    bool sibling = ((csharp2cuda_temp_0) != (0));
#line 1282 "WindowModule.cs"
    int arity = mathblocks_window_source_arity(source);
#line 1283 "WindowModule.cs"
    int series = mathblocks_window_series_count(source);
#line 1284 "WindowModule.cs"
    bool csharp2cuda_temp_1;
#line 1284 "WindowModule.cs"
    if (((opcode) >= (0)))
    {
#line 1284 "WindowModule.cs"
        csharp2cuda_temp_1 = ((source) < (59));
    }
    else
    {
#line 1284 "WindowModule.cs"
        csharp2cuda_temp_1 = false;
    }
#line 1284 "WindowModule.cs"
    bool csharp2cuda_temp_2;
#line 1284 "WindowModule.cs"
    if (csharp2cuda_temp_1)
    {
#line 1284 "WindowModule.cs"
        int csharp2cuda_temp_3;
#line 1284 "WindowModule.cs"
        if (sibling)
        {
#line 1284 "WindowModule.cs"
            csharp2cuda_temp_3 = 1;
        }
        else
        {
#line 1284 "WindowModule.cs"
            csharp2cuda_temp_3 = 2;
        }
#line 1284 "WindowModule.cs"
        csharp2cuda_temp_2 = ((input_count) == (csharp2cuda_i32_add(arity, csharp2cuda_temp_3)));
    }
    else
    {
#line 1284 "WindowModule.cs"
        csharp2cuda_temp_2 = false;
    }
#line 1284 "WindowModule.cs"
    bool valid = csharp2cuda_temp_2;
#line 1285 "WindowModule.cs"
    {
#line 1285 "WindowModule.cs"
        int index = 0;
        while (true)
        {
#line 1285 "WindowModule.cs"
            bool csharp2cuda_temp_5;
#line 1285 "WindowModule.cs"
            if (valid)
            {
#line 1285 "WindowModule.cs"
                csharp2cuda_temp_5 = ((index) < (input_count));
            }
            else
            {
#line 1285 "WindowModule.cs"
                csharp2cuda_temp_5 = false;
            }
            if (!(csharp2cuda_temp_5))
                break;
#line 1286 "WindowModule.cs"
#line 1286 "WindowModule.cs"
            MathBlockSlot* csharp2cuda_temp_6 = (inputs)[index];
#line 1286 "WindowModule.cs"
            bool csharp2cuda_temp_7;
#line 1286 "WindowModule.cs"
            if (!(((((void*)(csharp2cuda_temp_6))) == (((void*)(nullptr))))))
            {
#line 1286 "WindowModule.cs"
                MathBlockSlot* csharp2cuda_temp_8 = (inputs)[index];
#line 1286 "WindowModule.cs"
                bool csharp2cuda_temp_9 = (csharp2cuda_temp_8)->valid;
#line 1286 "WindowModule.cs"
                csharp2cuda_temp_7 = (!(csharp2cuda_temp_9));
            }
            else
            {
#line 1286 "WindowModule.cs"
                csharp2cuda_temp_7 = true;
            }
            if (csharp2cuda_temp_7)
            {
#line 1287 "WindowModule.cs"
#line 1287 "WindowModule.cs"
                bool* csharp2cuda_temp_10 = &(valid);
                (*(csharp2cuda_temp_10) = false);
            }
#line 1285 "WindowModule.cs"
            int* csharp2cuda_temp_4 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
        }
    }
#line 1288 "WindowModule.cs"
    if ((!(valid)))
#line 1289 "WindowModule.cs"
    {
#line 1290 "WindowModule.cs"
        mathblocks_window_publish(output, false, 0, thread);
#line 1291 "WindowModule.cs"
        return;
    }
#line 1294 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_11;
#line 1294 "WindowModule.cs"
    if (((input_count) > (0)))
    {
#line 1294 "WindowModule.cs"
        csharp2cuda_temp_11 = (inputs)[0];
    }
    else
    {
#line 1294 "WindowModule.cs"
        csharp2cuda_temp_11 = ((MathBlockSlot*)(nullptr));
    }
#line 1294 "WindowModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_11;
#line 1295 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_12;
#line 1295 "WindowModule.cs"
    if (((series) > (1)))
    {
#line 1295 "WindowModule.cs"
        csharp2cuda_temp_12 = (inputs)[1];
    }
    else
    {
#line 1295 "WindowModule.cs"
        csharp2cuda_temp_12 = ((MathBlockSlot*)(nullptr));
    }
#line 1295 "WindowModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_12;
#line 1296 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_13;
#line 1296 "WindowModule.cs"
    if (((arity) > (series)))
    {
#line 1296 "WindowModule.cs"
        csharp2cuda_temp_13 = (inputs)[series];
    }
    else
    {
#line 1296 "WindowModule.cs"
        csharp2cuda_temp_13 = ((MathBlockSlot*)(nullptr));
    }
#line 1296 "WindowModule.cs"
    const MathBlockSlot* first_parameter = csharp2cuda_temp_13;
#line 1297 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_14;
#line 1297 "WindowModule.cs"
    if (((arity) > (csharp2cuda_i32_add(series, 1))))
    {
#line 1297 "WindowModule.cs"
        csharp2cuda_temp_14 = (inputs)[csharp2cuda_i32_add(series, 1)];
    }
    else
    {
#line 1297 "WindowModule.cs"
        csharp2cuda_temp_14 = ((MathBlockSlot*)(nullptr));
    }
#line 1297 "WindowModule.cs"
    const MathBlockSlot* second_parameter = csharp2cuda_temp_14;
#line 1298 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_15 = (inputs)[arity];
#line 1298 "WindowModule.cs"
    const MathBlockSlot* width_input = csharp2cuda_temp_15;
#line 1299 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_16;
#line 1299 "WindowModule.cs"
    if (sibling)
    {
#line 1299 "WindowModule.cs"
        csharp2cuda_temp_16 = ((MathBlockSlot*)(nullptr));
    }
    else
    {
#line 1299 "WindowModule.cs"
        csharp2cuda_temp_16 = (inputs)[csharp2cuda_i32_add(arity, 1)];
    }
#line 1299 "WindowModule.cs"
    const MathBlockSlot* fill_input = csharp2cuda_temp_16;
#line 1300 "WindowModule.cs"
    int count = (first)->count;
#line 1301 "WindowModule.cs"
    int width = 0;
#line 1302 "WindowModule.cs"
#line 1302 "WindowModule.cs"
    bool csharp2cuda_temp_17;
#line 1302 "WindowModule.cs"
    if (((((void*)(second))) != (((void*)(nullptr)))))
    {
#line 1302 "WindowModule.cs"
        int csharp2cuda_temp_18 = (second)->count;
#line 1302 "WindowModule.cs"
        csharp2cuda_temp_17 = ((csharp2cuda_temp_18) != (count));
    }
    else
    {
#line 1302 "WindowModule.cs"
        csharp2cuda_temp_17 = false;
    }
    if (csharp2cuda_temp_17)
    {
#line 1303 "WindowModule.cs"
#line 1303 "WindowModule.cs"
        bool* csharp2cuda_temp_19 = &(valid);
        (*(csharp2cuda_temp_19) = false);
    }
#line 1304 "WindowModule.cs"
#line 1304 "WindowModule.cs"
    double csharp2cuda_temp_20 = (width_input)->scalar_value;
#line 1304 "WindowModule.cs"
    int* csharp2cuda_temp_21 = &(width);
#line 1304 "WindowModule.cs"
    bool csharp2cuda_temp_22 = mathblocks_sequence_positive_integer(csharp2cuda_temp_20, csharp2cuda_temp_21);
#line 1304 "WindowModule.cs"
    bool csharp2cuda_temp_23;
#line 1304 "WindowModule.cs"
    if (!((!(csharp2cuda_temp_22))))
    {
#line 1304 "WindowModule.cs"
        csharp2cuda_temp_23 = ((width) > (count));
    }
    else
    {
#line 1304 "WindowModule.cs"
        csharp2cuda_temp_23 = true;
    }
    if (csharp2cuda_temp_23)
    {
#line 1305 "WindowModule.cs"
#line 1305 "WindowModule.cs"
        bool* csharp2cuda_temp_24 = &(valid);
        (*(csharp2cuda_temp_24) = false);
    }
#line 1306 "WindowModule.cs"
#line 1306 "WindowModule.cs"
    bool csharp2cuda_temp_25 = mathblocks_result_fits(output, ((long long)(count)));
    if ((!(csharp2cuda_temp_25)))
    {
#line 1307 "WindowModule.cs"
#line 1307 "WindowModule.cs"
        bool* csharp2cuda_temp_26 = &(valid);
        (*(csharp2cuda_temp_26) = false);
    }
#line 1308 "WindowModule.cs"
    long long csharp2cuda_temp_27;
#line 1308 "WindowModule.cs"
    if (valid)
    {
#line 1308 "WindowModule.cs"
        csharp2cuda_temp_27 = mathblocks_window_scratch_count(source, width);
    }
    else
    {
#line 1308 "WindowModule.cs"
        csharp2cuda_temp_27 = ((long long)(0));
    }
#line 1308 "WindowModule.cs"
    long long required = csharp2cuda_temp_27;
#line 1309 "WindowModule.cs"
    long long csharp2cuda_temp_28;
#line 1309 "WindowModule.cs"
    if (((scratch_capacity) < (0)))
    {
#line 1309 "WindowModule.cs"
        csharp2cuda_temp_28 = required;
    }
    else
    {
#line 1309 "WindowModule.cs"
        csharp2cuda_temp_28 = ((long long)(scratch_capacity));
    }
#line 1309 "WindowModule.cs"
    long long capacity = csharp2cuda_temp_28;
#line 1310 "WindowModule.cs"
#line 1310 "WindowModule.cs"
    bool csharp2cuda_temp_29;
#line 1310 "WindowModule.cs"
    if (!(((required) > (capacity))))
    {
#line 1310 "WindowModule.cs"
        bool csharp2cuda_temp_30;
#line 1310 "WindowModule.cs"
        if (((required) > (((long long)(0)))))
        {
#line 1310 "WindowModule.cs"
            unsigned long long csharp2cuda_temp_31 = (output)->scratch_pointer;
#line 1310 "WindowModule.cs"
            csharp2cuda_temp_30 = ((csharp2cuda_temp_31) == (((unsigned long long)(0))));
        }
        else
        {
#line 1310 "WindowModule.cs"
            csharp2cuda_temp_30 = false;
        }
#line 1310 "WindowModule.cs"
        csharp2cuda_temp_29 = csharp2cuda_temp_30;
    }
    else
    {
#line 1310 "WindowModule.cs"
        csharp2cuda_temp_29 = true;
    }
    if (csharp2cuda_temp_29)
    {
#line 1311 "WindowModule.cs"
#line 1311 "WindowModule.cs"
        bool* csharp2cuda_temp_32 = &(valid);
        (*(csharp2cuda_temp_32) = false);
    }
#line 1312 "WindowModule.cs"
    mathblocks_window_publish(output, valid, count, thread);
#line 1313 "WindowModule.cs"
    if ((!(valid)))
    {
#line 1314 "WindowModule.cs"
        return;
    }
#line 1316 "WindowModule.cs"
    double csharp2cuda_temp_33;
#line 1316 "WindowModule.cs"
    if (sibling)
    {
#line 1316 "WindowModule.cs"
        csharp2cuda_temp_33 = 0.0;
    }
    else
    {
#line 1316 "WindowModule.cs"
        csharp2cuda_temp_33 = (fill_input)->scalar_value;
    }
#line 1316 "WindowModule.cs"
    double fill = csharp2cuda_temp_33;
#line 1317 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_34 = (first)->data_pointer;
#line 1317 "WindowModule.cs"
    const double* a = ((double*)(csharp2cuda_temp_34));
#line 1318 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_35 = (first)->data_pointer;
#line 1318 "WindowModule.cs"
    const int* flags = ((int*)(csharp2cuda_temp_35));
#line 1319 "WindowModule.cs"
    double* csharp2cuda_temp_36;
#line 1319 "WindowModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 1319 "WindowModule.cs"
        csharp2cuda_temp_36 = ((double*)(nullptr));
    }
    else
    {
#line 1319 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_37 = (second)->data_pointer;
#line 1319 "WindowModule.cs"
        csharp2cuda_temp_36 = ((double*)(csharp2cuda_temp_37));
    }
#line 1319 "WindowModule.cs"
    const double* b = csharp2cuda_temp_36;
#line 1320 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_38 = (output)->data_pointer;
#line 1320 "WindowModule.cs"
    double* result = ((double*)(csharp2cuda_temp_38));
#line 1321 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_39 = (output)->data_pointer;
#line 1321 "WindowModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_39));
#line 1322 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_40 = (output)->scratch_pointer;
#line 1322 "WindowModule.cs"
    double* scratch = csharp2cuda_pointer_add(((double*)(csharp2cuda_temp_40)), csharp2cuda_i32_mul(thread, csharp2cuda_i32_from_bits(capacity)));
#line 1323 "WindowModule.cs"
#line 1323 "WindowModule.cs"
    bool csharp2cuda_temp_41;
#line 1323 "WindowModule.cs"
    if (!(((source) == (47))))
    {
#line 1323 "WindowModule.cs"
        csharp2cuda_temp_41 = ((source) == (48));
    }
    else
    {
#line 1323 "WindowModule.cs"
        csharp2cuda_temp_41 = true;
    }
#line 1323 "WindowModule.cs"
    bool csharp2cuda_temp_42;
#line 1323 "WindowModule.cs"
    if (!(csharp2cuda_temp_41))
    {
#line 1323 "WindowModule.cs"
        csharp2cuda_temp_42 = ((source) >= (53));
    }
    else
    {
#line 1323 "WindowModule.cs"
        csharp2cuda_temp_42 = true;
    }
    if (csharp2cuda_temp_42)
#line 1324 "WindowModule.cs"
    {
#line 1326 "WindowModule.cs"
        long long rows_per_thread = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(count)), ((long long)(threads))), ((long long)(1))), ((long long)(threads)));
#line 1327 "WindowModule.cs"
        long long first_row = csharp2cuda_i64_mul(((long long)(thread)), rows_per_thread);
#line 1328 "WindowModule.cs"
        if (((first_row) >= (((long long)(count)))))
        {
#line 1329 "WindowModule.cs"
            return;
        }
#line 1330 "WindowModule.cs"
        long long csharp2cuda_temp_43;
#line 1330 "WindowModule.cs"
        if (((csharp2cuda_i64_sub(((long long)(count)), first_row)) < (rows_per_thread)))
        {
#line 1330 "WindowModule.cs"
            csharp2cuda_temp_43 = ((long long)(count));
        }
        else
        {
#line 1330 "WindowModule.cs"
            csharp2cuda_temp_43 = csharp2cuda_i64_add(first_row, rows_per_thread);
        }
#line 1330 "WindowModule.cs"
        long long last_row = csharp2cuda_temp_43;
#line 1331 "WindowModule.cs"
        if (((source) >= (53)))
#line 1332 "WindowModule.cs"
        {
#line 1333 "WindowModule.cs"
            mathblocks_window_accurate_rows(source, a, width, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), fill, sibling, result, boolean_result, ((long long*)(scratch)));
        }
        else
#line 1346 "WindowModule.cs"
        {
#line 1347 "WindowModule.cs"
#line 1350 "WindowModule.cs"
            double csharp2cuda_temp_44;
#line 1350 "WindowModule.cs"
            if (((source) == (47)))
            {
#line 1350 "WindowModule.cs"
                csharp2cuda_temp_44 = 0.5;
            }
            else
            {
#line 1350 "WindowModule.cs"
                csharp2cuda_temp_44 = (first_parameter)->scalar_value;
            }
            mathblocks_window_sorted_rows(a, width, csharp2cuda_temp_44, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), fill, sibling, result, boolean_result, scratch);
        }
#line 1359 "WindowModule.cs"
        return;
    }
#line 1361 "WindowModule.cs"
    {
#line 1361 "WindowModule.cs"
        int end = thread;
        while (true)
        {
            if (!(((end) < (count))))
                break;
#line 1362 "WindowModule.cs"
            {
#line 1363 "WindowModule.cs"
                bool row_valid = false;
#line 1364 "WindowModule.cs"
                double value = 0.0;
#line 1365 "WindowModule.cs"
                if (((end) >= (csharp2cuda_i32_sub(width, 1))))
#line 1366 "WindowModule.cs"
                {
#line 1368 "WindowModule.cs"
                    int start = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
#line 1369 "WindowModule.cs"
#line 1369 "WindowModule.cs"
                    bool* csharp2cuda_temp_47 = &(row_valid);
#line 1378 "WindowModule.cs"
                    double* csharp2cuda_temp_48 = &(value);
#line 1369 "WindowModule.cs"
                    bool csharp2cuda_temp_49 = mathblocks_window_value(source, csharp2cuda_pointer_add(a, start), csharp2cuda_pointer_add(b, start), csharp2cuda_pointer_add(flags, start), width, first_parameter, second_parameter, scratch, csharp2cuda_temp_48);
                    (*(csharp2cuda_temp_47) = csharp2cuda_temp_49);
                }
#line 1380 "WindowModule.cs"
                if (sibling)
                {
#line 1381 "WindowModule.cs"
#line 1381 "WindowModule.cs"
                    int* csharp2cuda_temp_50 = &((boolean_result)[end]);
                    (*(csharp2cuda_temp_50) = row_valid);
                }
                else
                {
#line 1383 "WindowModule.cs"
#line 1383 "WindowModule.cs"
                    double* csharp2cuda_temp_51 = &((result)[end]);
#line 1383 "WindowModule.cs"
                    double csharp2cuda_temp_52;
#line 1383 "WindowModule.cs"
                    if (row_valid)
                    {
#line 1383 "WindowModule.cs"
                        csharp2cuda_temp_52 = value;
                    }
                    else
                    {
#line 1383 "WindowModule.cs"
                        csharp2cuda_temp_52 = fill;
                    }
                    (*(csharp2cuda_temp_51) = csharp2cuda_temp_52);
                }
            }
#line 1361 "WindowModule.cs"
            int* csharp2cuda_temp_45 = &(end);
#line 1361 "WindowModule.cs"
            int csharp2cuda_temp_46 = *(csharp2cuda_temp_45);
            (*(csharp2cuda_temp_45) = csharp2cuda_i32_add(csharp2cuda_temp_46, threads));
        }
    }
}

#line 209 "WindowModule.cs"
__device__ long long mathblocks_window_scratch_count(int source, int width)
#line 211 "WindowModule.cs"
{
#line 212 "WindowModule.cs"
    long long count = ((long long)(width));
#line 213 "WindowModule.cs"
    switch (source)
    {
#line 215 "WindowModule.cs"
        case 44:
        case 47:
        case 48:
#line 218 "WindowModule.cs"
            return count;
#line 219 "WindowModule.cs"
        case 2:
        case 3:
        case 8:
        case 21:
#line 223 "WindowModule.cs"
            return csharp2cuda_i64_mul(count, ((long long)(2)));
#line 224 "WindowModule.cs"
        case 22:
#line 225 "WindowModule.cs"
            return csharp2cuda_i64_mul(count, csharp2cuda_i64_sub(count, ((long long)(1))));
#line 226 "WindowModule.cs"
        case 15:
#line 227 "WindowModule.cs"
            return csharp2cuda_i64_mul(count, csharp2cuda_i64_add(count, ((long long)(1))));
#line 228 "WindowModule.cs"
        case 53:
        case 54:
#line 230 "WindowModule.cs"
            return ((long long)(285));
#line 231 "WindowModule.cs"
        case 55:
        case 56:
        case 57:
        case 58:
#line 235 "WindowModule.cs"
            return ((long long)(570));
#line 236 "WindowModule.cs"
        default:
#line 237 "WindowModule.cs"
            return ((long long)(0));
    }
}

#line 424 "WindowModule.cs"
__device__ double mathblocks_window_scratch_median(double* scratch, int count)
#line 426 "WindowModule.cs"
{
#line 427 "WindowModule.cs"
    double* sorted = mathblocks_stable_merge_sort(scratch, csharp2cuda_pointer_add(scratch, count), count, false);
#line 428 "WindowModule.cs"
    return mathblocks_statistics_sorted_quantile(sorted, count, 0.5);
}

#line 184 "WindowModule.cs"
__device__ int mathblocks_window_series_count(int source)
#line 186 "WindowModule.cs"
{
#line 187 "WindowModule.cs"
    switch (source)
    {
#line 189 "WindowModule.cs"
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
#line 201 "WindowModule.cs"
            return 2;
#line 202 "WindowModule.cs"
        default:
#line 203 "WindowModule.cs"
            return 1;
    }
}

#line 343 "WindowModule.cs"
__device__ double mathblocks_window_sorted_rank(const double* sorted, int count, double value)
#line 345 "WindowModule.cs"
{
#line 346 "WindowModule.cs"
    int low = 0;
#line 347 "WindowModule.cs"
    int high = count;
#line 348 "WindowModule.cs"
    while (true)
    {
        if (!(((low) < (high))))
            break;
#line 349 "WindowModule.cs"
        {
#line 350 "WindowModule.cs"
            int csharp2cuda_temp_0 = csharp2cuda_i32_div(csharp2cuda_i32_sub(high, low), 2);
#line 350 "WindowModule.cs"
            int middle = csharp2cuda_i32_add(low, csharp2cuda_temp_0);
#line 351 "WindowModule.cs"
#line 351 "WindowModule.cs"
            double csharp2cuda_temp_1 = (sorted)[middle];
            if (((csharp2cuda_temp_1) < (value)))
            {
#line 352 "WindowModule.cs"
#line 352 "WindowModule.cs"
                int* csharp2cuda_temp_2 = &(low);
                (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(middle, 1));
            }
            else
            {
#line 354 "WindowModule.cs"
#line 354 "WindowModule.cs"
                int* csharp2cuda_temp_3 = &(high);
                (*(csharp2cuda_temp_3) = middle);
            }
        }
    }
#line 356 "WindowModule.cs"
    int lower = low;
#line 357 "WindowModule.cs"
#line 357 "WindowModule.cs"
    int* csharp2cuda_temp_4 = &(high);
    (*(csharp2cuda_temp_4) = count);
#line 358 "WindowModule.cs"
    while (true)
    {
        if (!(((low) < (high))))
            break;
#line 359 "WindowModule.cs"
        {
#line 360 "WindowModule.cs"
            int csharp2cuda_temp_5 = csharp2cuda_i32_div(csharp2cuda_i32_sub(high, low), 2);
#line 360 "WindowModule.cs"
            int middle = csharp2cuda_i32_add(low, csharp2cuda_temp_5);
#line 361 "WindowModule.cs"
#line 361 "WindowModule.cs"
            double csharp2cuda_temp_6 = (sorted)[middle];
            if (((csharp2cuda_temp_6) > (value)))
            {
#line 362 "WindowModule.cs"
#line 362 "WindowModule.cs"
                int* csharp2cuda_temp_7 = &(high);
                (*(csharp2cuda_temp_7) = middle);
            }
            else
            {
#line 364 "WindowModule.cs"
#line 364 "WindowModule.cs"
                int* csharp2cuda_temp_8 = &(low);
                (*(csharp2cuda_temp_8) = csharp2cuda_i32_add(middle, 1));
            }
        }
    }
#line 366 "WindowModule.cs"
    int equal = csharp2cuda_i32_sub(low, lower);
#line 367 "WindowModule.cs"
#line 367 "WindowModule.cs"
    double csharp2cuda_temp_9 = __ddiv_rn(__dadd_rn(((double)(equal)), 1.0), 2.0);
    return __dadd_rn(((double)(lower)), csharp2cuda_temp_9);
}

#line 1193 "WindowModule.cs"
__device__ void mathblocks_window_sorted_rows(
    const double* x,
    int width,
    double probability,
    int first_row,
    int last_row,
    double fill,
    bool sibling,
    double* result,
    int* boolean_result,
    double* sorted)
#line 1205 "WindowModule.cs"
{
#line 1206 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 1206 "WindowModule.cs"
    if (!(((probability) < (0.0))))
    {
#line 1206 "WindowModule.cs"
        csharp2cuda_temp_0 = ((probability) > (1.0));
    }
    else
    {
#line 1206 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 1206 "WindowModule.cs"
    bool probability_valid = (!(csharp2cuda_temp_0));
#line 1207 "WindowModule.cs"
    int csharp2cuda_temp_1;
#line 1207 "WindowModule.cs"
    if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1)) < (0)))
    {
#line 1207 "WindowModule.cs"
        csharp2cuda_temp_1 = 0;
    }
    else
    {
#line 1207 "WindowModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1);
    }
#line 1207 "WindowModule.cs"
    int begin = csharp2cuda_temp_1;
#line 1208 "WindowModule.cs"
    int size = 0;
#line 1209 "WindowModule.cs"
    {
#line 1209 "WindowModule.cs"
        int row = begin;
        while (true)
        {
            if (!(((row) < (last_row))))
                break;
#line 1210 "WindowModule.cs"
            {
#line 1211 "WindowModule.cs"
                if (((csharp2cuda_i32_sub(row, width)) >= (begin)))
#line 1212 "WindowModule.cs"
                {
#line 1213 "WindowModule.cs"
                    double leaving = (x)[csharp2cuda_i32_sub(row, width)];
#line 1214 "WindowModule.cs"
                    int low = 0;
#line 1215 "WindowModule.cs"
                    int high = size;
#line 1216 "WindowModule.cs"
                    while (true)
                    {
                        if (!(((low) < (high))))
                            break;
#line 1217 "WindowModule.cs"
                        {
#line 1218 "WindowModule.cs"
                            int middle = csharp2cuda_i32_div(csharp2cuda_i32_add(low, high), 2);
#line 1219 "WindowModule.cs"
#line 1219 "WindowModule.cs"
                            double csharp2cuda_temp_3 = (sorted)[middle];
                            if (((csharp2cuda_temp_3) < (leaving)))
                            {
#line 1220 "WindowModule.cs"
#line 1220 "WindowModule.cs"
                                int* csharp2cuda_temp_4 = &(low);
                                (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(middle, 1));
                            }
                            else
                            {
#line 1222 "WindowModule.cs"
#line 1222 "WindowModule.cs"
                                int* csharp2cuda_temp_5 = &(high);
                                (*(csharp2cuda_temp_5) = middle);
                            }
                        }
                    }
#line 1224 "WindowModule.cs"
                    {
#line 1224 "WindowModule.cs"
                        int index = low;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_sub(size, 1)))))
                                break;
#line 1225 "WindowModule.cs"
#line 1225 "WindowModule.cs"
                            double* csharp2cuda_temp_7 = &((sorted)[index]);
#line 1225 "WindowModule.cs"
                            double csharp2cuda_temp_8 = (sorted)[csharp2cuda_i32_add(index, 1)];
                            (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 1224 "WindowModule.cs"
                            int* csharp2cuda_temp_6 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                        }
                    }
#line 1226 "WindowModule.cs"
#line 1226 "WindowModule.cs"
                    int* csharp2cuda_temp_9 = &(size);
                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_9));
                }
#line 1228 "WindowModule.cs"
                double entering = (x)[row];
#line 1229 "WindowModule.cs"
                int position = size;
#line 1230 "WindowModule.cs"
                while (true)
                {
#line 1230 "WindowModule.cs"
                    bool csharp2cuda_temp_10;
#line 1230 "WindowModule.cs"
                    if (((position) > (0)))
                    {
#line 1230 "WindowModule.cs"
                        double csharp2cuda_temp_11 = (sorted)[csharp2cuda_i32_sub(position, 1)];
#line 1230 "WindowModule.cs"
                        csharp2cuda_temp_10 = ((csharp2cuda_temp_11) > (entering));
                    }
                    else
                    {
#line 1230 "WindowModule.cs"
                        csharp2cuda_temp_10 = false;
                    }
                    if (!(csharp2cuda_temp_10))
                        break;
#line 1231 "WindowModule.cs"
                    {
#line 1232 "WindowModule.cs"
#line 1232 "WindowModule.cs"
                        double* csharp2cuda_temp_12 = &((sorted)[position]);
#line 1232 "WindowModule.cs"
                        double csharp2cuda_temp_13 = (sorted)[csharp2cuda_i32_sub(position, 1)];
                        (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
#line 1233 "WindowModule.cs"
#line 1233 "WindowModule.cs"
                        int* csharp2cuda_temp_14 = &(position);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_14));
                    }
                }
#line 1235 "WindowModule.cs"
#line 1235 "WindowModule.cs"
                double* csharp2cuda_temp_15 = &((sorted)[position]);
                (*(csharp2cuda_temp_15) = entering);
#line 1236 "WindowModule.cs"
#line 1236 "WindowModule.cs"
                int* csharp2cuda_temp_16 = &(size);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
#line 1237 "WindowModule.cs"
                if (((row) < (first_row)))
                {
#line 1238 "WindowModule.cs"
                    goto csharp2cuda_for_continue_1;
                }
#line 1239 "WindowModule.cs"
                bool computed = false;
#line 1240 "WindowModule.cs"
                double value = 0.0;
#line 1241 "WindowModule.cs"
#line 1241 "WindowModule.cs"
                bool csharp2cuda_temp_17;
#line 1241 "WindowModule.cs"
                if (((row) >= (csharp2cuda_i32_sub(width, 1))))
                {
#line 1241 "WindowModule.cs"
                    csharp2cuda_temp_17 = probability_valid;
                }
                else
                {
#line 1241 "WindowModule.cs"
                    csharp2cuda_temp_17 = false;
                }
                if (csharp2cuda_temp_17)
#line 1242 "WindowModule.cs"
                {
#line 1243 "WindowModule.cs"
#line 1243 "WindowModule.cs"
                    double* csharp2cuda_temp_18 = &(value);
                    (*(csharp2cuda_temp_18) = mathblocks_statistics_sorted_quantile(sorted, width, probability));
#line 1244 "WindowModule.cs"
#line 1244 "WindowModule.cs"
                    bool* csharp2cuda_temp_19 = &(computed);
                    (*(csharp2cuda_temp_19) = isfinite(value));
                }
#line 1246 "WindowModule.cs"
                if (sibling)
                {
#line 1247 "WindowModule.cs"
#line 1247 "WindowModule.cs"
                    int* csharp2cuda_temp_20 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_20) = computed);
                }
                else
                {
#line 1249 "WindowModule.cs"
#line 1249 "WindowModule.cs"
                    double* csharp2cuda_temp_21 = &((result)[row]);
#line 1249 "WindowModule.cs"
                    double csharp2cuda_temp_22;
#line 1249 "WindowModule.cs"
                    if (computed)
                    {
#line 1249 "WindowModule.cs"
                        csharp2cuda_temp_22 = value;
                    }
                    else
                    {
#line 1249 "WindowModule.cs"
                        csharp2cuda_temp_22 = fill;
                    }
                    (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
                }
            }
            csharp2cuda_for_continue_1:
#line 1209 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
}

#line 151 "WindowModule.cs"
__device__ int mathblocks_window_source_arity(int source)
#line 153 "WindowModule.cs"
{
#line 154 "WindowModule.cs"
    switch (source)
    {
#line 156 "WindowModule.cs"
        case 34:
#line 157 "WindowModule.cs"
            return 3;
#line 158 "WindowModule.cs"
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
#line 178 "WindowModule.cs"
            return 2;
#line 179 "WindowModule.cs"
        default:
#line 180 "WindowModule.cs"
            return 1;
    }
}

#line 806 "WindowModule.cs"
__device__ void mathblocks_window_split(double a, double* high, double* low)
#line 808 "WindowModule.cs"
{
#line 809 "WindowModule.cs"
    double c = __dmul_rn(134217729.0, a);
#line 810 "WindowModule.cs"
#line 810 "WindowModule.cs"
    double* csharp2cuda_temp_0 = high;
    (*(csharp2cuda_temp_0) = __dsub_rn(c, __dsub_rn(c, a)));
#line 811 "WindowModule.cs"
#line 811 "WindowModule.cs"
    double* csharp2cuda_temp_1 = low;
#line 811 "WindowModule.cs"
    double csharp2cuda_temp_2 = *(high);
    (*(csharp2cuda_temp_1) = __dsub_rn(a, csharp2cuda_temp_2));
}

#line 1029 "WindowModule.cs"
__device__ void mathblocks_window_square(double h, double l, double* sh, double* sl)
#line 1031 "WindowModule.cs"
{
#line 1032 "WindowModule.cs"
    double p = 0.0;
#line 1033 "WindowModule.cs"
    double e = 0.0;
#line 1034 "WindowModule.cs"
#line 1034 "WindowModule.cs"
    double* csharp2cuda_temp_0 = &(p);
#line 1034 "WindowModule.cs"
    double* csharp2cuda_temp_1 = &(e);
    mathblocks_window_two_product(h, h, csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 1035 "WindowModule.cs"
    double low = __dadd_rn(e, __dmul_rn(__dadd_rn(h, h), l));
#line 1036 "WindowModule.cs"
    mathblocks_window_fast_two_sum(p, low, sh, sl);
}

#line 433 "WindowModule.cs"
__device__ bool mathblocks_window_standardize_last(
    const double* values,
    int count,
    double* value)
#line 438 "WindowModule.cs"
{
#line 439 "WindowModule.cs"
    if (((count) <= (0)))
    {
#line 440 "WindowModule.cs"
        return false;
    }
#line 441 "WindowModule.cs"
    double mean = 0.0;
#line 442 "WindowModule.cs"
    double deviation = 0.0;
#line 443 "WindowModule.cs"
#line 443 "WindowModule.cs"
    double* csharp2cuda_temp_0 = &(mean);
#line 443 "WindowModule.cs"
    double* csharp2cuda_temp_1 = &(deviation);
    mathblocks_vector_standardize_moments(values, count, csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 444 "WindowModule.cs"
    {
#line 444 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 445 "WindowModule.cs"
#line 445 "WindowModule.cs"
            double csharp2cuda_temp_3 = (values)[index];
#line 445 "WindowModule.cs"
            double csharp2cuda_temp_4 = __ddiv_rn(__dsub_rn(csharp2cuda_temp_3, mean), deviation);
            if ((!(isfinite(csharp2cuda_temp_4))))
            {
#line 446 "WindowModule.cs"
                return false;
            }
#line 444 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
#line 447 "WindowModule.cs"
#line 447 "WindowModule.cs"
    double* csharp2cuda_temp_5 = value;
#line 447 "WindowModule.cs"
    double csharp2cuda_temp_6 = (values)[csharp2cuda_i32_sub(count, 1)];
#line 447 "WindowModule.cs"
    double csharp2cuda_temp_7 = __ddiv_rn(__dsub_rn(csharp2cuda_temp_6, mean), deviation);
    (*(csharp2cuda_temp_5) = csharp2cuda_temp_7);
#line 448 "WindowModule.cs"
    return true;
}

#line 1053 "WindowModule.cs"
__device__ double mathblocks_window_subtract_rounded(double ah, double al, double bh, double bl)
#line 1055 "WindowModule.cs"
{
#line 1056 "WindowModule.cs"
    double sh = 0.0;
#line 1057 "WindowModule.cs"
    double sl = 0.0;
#line 1058 "WindowModule.cs"
    double th = 0.0;
#line 1059 "WindowModule.cs"
    double tl = 0.0;
#line 1060 "WindowModule.cs"
#line 1060 "WindowModule.cs"
    double* csharp2cuda_temp_0 = &(sh);
#line 1060 "WindowModule.cs"
    double* csharp2cuda_temp_1 = &(sl);
    mathblocks_window_two_sum(ah, (-(bh)), csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 1061 "WindowModule.cs"
#line 1061 "WindowModule.cs"
    double* csharp2cuda_temp_2 = &(th);
#line 1061 "WindowModule.cs"
    double* csharp2cuda_temp_3 = &(tl);
    mathblocks_window_two_sum(al, (-(bl)), csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 1062 "WindowModule.cs"
    double c = __dadd_rn(sl, th);
#line 1063 "WindowModule.cs"
    double vh = 0.0;
#line 1064 "WindowModule.cs"
    double vl = 0.0;
#line 1065 "WindowModule.cs"
#line 1065 "WindowModule.cs"
    double* csharp2cuda_temp_4 = &(vh);
#line 1065 "WindowModule.cs"
    double* csharp2cuda_temp_5 = &(vl);
    mathblocks_window_fast_two_sum(sh, c, csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 1066 "WindowModule.cs"
    double w = __dadd_rn(tl, vl);
#line 1067 "WindowModule.cs"
    double zh = 0.0;
#line 1068 "WindowModule.cs"
    double zl = 0.0;
#line 1069 "WindowModule.cs"
#line 1069 "WindowModule.cs"
    double* csharp2cuda_temp_6 = &(zh);
#line 1069 "WindowModule.cs"
    double* csharp2cuda_temp_7 = &(zl);
    mathblocks_window_fast_two_sum(vh, w, csharp2cuda_temp_6, csharp2cuda_temp_7);
#line 1070 "WindowModule.cs"
    return zh;
}

#line 815 "WindowModule.cs"
__device__ void mathblocks_window_two_product(double a, double b, double* p, double* e)
#line 817 "WindowModule.cs"
{
#line 818 "WindowModule.cs"
#line 818 "WindowModule.cs"
    double* csharp2cuda_temp_0 = p;
    (*(csharp2cuda_temp_0) = __dmul_rn(a, b));
#line 819 "WindowModule.cs"
    double ah = 0.0;
#line 820 "WindowModule.cs"
    double al = 0.0;
#line 821 "WindowModule.cs"
    double bh = 0.0;
#line 822 "WindowModule.cs"
    double bl = 0.0;
#line 823 "WindowModule.cs"
#line 823 "WindowModule.cs"
    double* csharp2cuda_temp_1 = &(ah);
#line 823 "WindowModule.cs"
    double* csharp2cuda_temp_2 = &(al);
    mathblocks_window_split(a, csharp2cuda_temp_1, csharp2cuda_temp_2);
#line 824 "WindowModule.cs"
#line 824 "WindowModule.cs"
    double* csharp2cuda_temp_3 = &(bh);
#line 824 "WindowModule.cs"
    double* csharp2cuda_temp_4 = &(bl);
    mathblocks_window_split(b, csharp2cuda_temp_3, csharp2cuda_temp_4);
#line 825 "WindowModule.cs"
#line 825 "WindowModule.cs"
    double* csharp2cuda_temp_5 = e;
#line 825 "WindowModule.cs"
    double csharp2cuda_temp_6 = *(p);
    (*(csharp2cuda_temp_5) = __dadd_rn(__dadd_rn(__dadd_rn(__dsub_rn(__dmul_rn(ah, bh), csharp2cuda_temp_6), __dmul_rn(ah, bl)), __dmul_rn(al, bh)), __dmul_rn(al, bl)));
}

#line 1012 "WindowModule.cs"
__device__ void mathblocks_window_two_sum(double a, double b, double* s, double* e)
#line 1014 "WindowModule.cs"
{
#line 1015 "WindowModule.cs"
#line 1015 "WindowModule.cs"
    double* csharp2cuda_temp_0 = s;
    (*(csharp2cuda_temp_0) = __dadd_rn(a, b));
#line 1016 "WindowModule.cs"
    double csharp2cuda_temp_1 = *(s);
#line 1016 "WindowModule.cs"
    double b_virtual = __dsub_rn(csharp2cuda_temp_1, a);
#line 1017 "WindowModule.cs"
    double csharp2cuda_temp_2 = *(s);
#line 1017 "WindowModule.cs"
    double a_virtual = __dsub_rn(csharp2cuda_temp_2, b_virtual);
#line 1018 "WindowModule.cs"
#line 1018 "WindowModule.cs"
    double* csharp2cuda_temp_3 = e;
    (*(csharp2cuda_temp_3) = __dadd_rn(__dsub_rn(a, a_virtual), __dsub_rn(b, b_virtual)));
}

#line 455 "WindowModule.cs"
__device__ bool mathblocks_window_value(
    int source,
    const double* a,
    const double* b,
    const int* flags,
    int count,
    const MathBlockSlot* first_parameter,
    const MathBlockSlot* second_parameter,
    double* scratch,
    double* value)
#line 466 "WindowModule.cs"
{
#line 467 "WindowModule.cs"
    switch (source)
    {
#line 469 "WindowModule.cs"
        case 0:
#line 470 "WindowModule.cs"
            {
#line 471 "WindowModule.cs"
                int lag = 0;
#line 472 "WindowModule.cs"
#line 472 "WindowModule.cs"
                double csharp2cuda_temp_0 = (first_parameter)->scalar_value;
#line 472 "WindowModule.cs"
                int* csharp2cuda_temp_1 = &(lag);
#line 472 "WindowModule.cs"
                bool csharp2cuda_temp_2 = mathblocks_sequence_positive_integer(csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 472 "WindowModule.cs"
                bool csharp2cuda_temp_3;
#line 472 "WindowModule.cs"
                if (!((!(csharp2cuda_temp_2))))
                {
#line 472 "WindowModule.cs"
                    csharp2cuda_temp_3 = ((lag) >= (count));
                }
                else
                {
#line 472 "WindowModule.cs"
                    csharp2cuda_temp_3 = true;
                }
                if (csharp2cuda_temp_3)
                {
#line 473 "WindowModule.cs"
                    return false;
                }
#line 474 "WindowModule.cs"
#line 474 "WindowModule.cs"
                double* csharp2cuda_temp_4 = value;
                (*(csharp2cuda_temp_4) = mathblocks_statistics_pearson(a, csharp2cuda_pointer_add(a, lag), csharp2cuda_i32_sub(count, lag)));
#line 475 "WindowModule.cs"
                break;
            }
#line 477 "WindowModule.cs"
        case 1:
        case 16:
#line 479 "WindowModule.cs"
#line 479 "WindowModule.cs"
            double csharp2cuda_temp_5 = (first_parameter)->scalar_value;
            return mathblocks_statistics_moment_value(a, count, csharp2cuda_temp_5, ((source) == (1)), value);
#line 480 "WindowModule.cs"
        case 2:
#line 481 "WindowModule.cs"
            return mathblocks_window_distance_correlation(a, b, count, scratch, value);
#line 482 "WindowModule.cs"
        case 3:
#line 483 "WindowModule.cs"
#line 483 "WindowModule.cs"
            bool csharp2cuda_temp_6;
#line 483 "WindowModule.cs"
            if (!(((count) <= (0))))
            {
#line 483 "WindowModule.cs"
                csharp2cuda_temp_6 = ((((void*)(scratch))) == (((void*)(nullptr))));
            }
            else
            {
#line 483 "WindowModule.cs"
                csharp2cuda_temp_6 = true;
            }
            if (csharp2cuda_temp_6)
            {
#line 484 "WindowModule.cs"
                return false;
            }
#line 485 "WindowModule.cs"
            mathblocks_statistics_sort_copy(a, count, scratch, false);
#line 486 "WindowModule.cs"
#line 486 "WindowModule.cs"
            double* csharp2cuda_temp_7 = value;
            (*(csharp2cuda_temp_7) = __dsub_rn(mathblocks_statistics_sorted_quantile(scratch, count, 0.75), mathblocks_statistics_sorted_quantile(scratch, count, 0.25)));
#line 489 "WindowModule.cs"
            break;
#line 490 "WindowModule.cs"
        case 4:
#line 491 "WindowModule.cs"
            return mathblocks_statistics_kendall_value(a, b, count, value);
#line 492 "WindowModule.cs"
        case 5:
        case 6:
        case 7:
        case 9:
        case 10:
        case 18:
#line 498 "WindowModule.cs"
            {
#line 499 "WindowModule.cs"
                if (((count) <= (0)))
                {
#line 500 "WindowModule.cs"
                    return false;
                }
#line 501 "WindowModule.cs"
                double covariance = mathblocks_statistics_population_covariance(a, b, count);
#line 502 "WindowModule.cs"
#line 502 "WindowModule.cs"
                bool csharp2cuda_temp_8;
#line 502 "WindowModule.cs"
                if (!(((source) == (10))))
                {
#line 502 "WindowModule.cs"
                    csharp2cuda_temp_8 = ((source) == (18));
                }
                else
                {
#line 502 "WindowModule.cs"
                    csharp2cuda_temp_8 = true;
                }
                if (csharp2cuda_temp_8)
#line 503 "WindowModule.cs"
                {
#line 504 "WindowModule.cs"
#line 504 "WindowModule.cs"
                    double* csharp2cuda_temp_9 = value;
#line 504 "WindowModule.cs"
                    double csharp2cuda_temp_10;
#line 504 "WindowModule.cs"
                    if (((source) == (10)))
                    {
#line 504 "WindowModule.cs"
                        csharp2cuda_temp_10 = covariance;
                    }
                    else
                    {
#line 504 "WindowModule.cs"
                        csharp2cuda_temp_10 = __ddiv_rn(__dmul_rn(covariance, ((double)(count))), __dsub_rn(((double)(count)), 1.0));
                    }
                    (*(csharp2cuda_temp_9) = csharp2cuda_temp_10);
                }
                else
                {
#line 508 "WindowModule.cs"
                    if (((source) == (7)))
#line 509 "WindowModule.cs"
                    {
#line 510 "WindowModule.cs"
#line 510 "WindowModule.cs"
                        double* csharp2cuda_temp_11 = value;
                        (*(csharp2cuda_temp_11) = mathblocks_statistics_quotient_by_variance(covariance, mathblocks_statistics_population_variance(a, count)));
                    }
                    else
                    {
#line 513 "WindowModule.cs"
                        if (((source) == (5)))
#line 514 "WindowModule.cs"
                        {
#line 515 "WindowModule.cs"
                            double slope = mathblocks_statistics_quotient_by_variance(covariance, mathblocks_statistics_population_variance(a, count));
#line 517 "WindowModule.cs"
#line 517 "WindowModule.cs"
                            double* csharp2cuda_temp_12 = value;
                            (*(csharp2cuda_temp_12) = __dsub_rn(mathblocks_statistics_mean(b, count), __dmul_rn(slope, mathblocks_statistics_mean(a, count))));
                        }
                        else
#line 521 "WindowModule.cs"
                        {
#line 522 "WindowModule.cs"
                            double correlation = mathblocks_statistics_correlation_value(covariance, mathblocks_statistics_population_variance(a, count), mathblocks_statistics_population_variance(b, count));
#line 526 "WindowModule.cs"
#line 526 "WindowModule.cs"
                            double* csharp2cuda_temp_13 = value;
#line 526 "WindowModule.cs"
                            double csharp2cuda_temp_14;
#line 526 "WindowModule.cs"
                            if (((source) == (6)))
                            {
#line 526 "WindowModule.cs"
                                csharp2cuda_temp_14 = __dmul_rn(correlation, correlation);
                            }
                            else
                            {
#line 526 "WindowModule.cs"
                                csharp2cuda_temp_14 = correlation;
                            }
                            (*(csharp2cuda_temp_13) = csharp2cuda_temp_14);
                        }
                    }
                }
#line 528 "WindowModule.cs"
                break;
            }
#line 530 "WindowModule.cs"
        case 8:
#line 531 "WindowModule.cs"
            {
#line 532 "WindowModule.cs"
#line 532 "WindowModule.cs"
                bool csharp2cuda_temp_15;
#line 532 "WindowModule.cs"
                if (!(((count) <= (0))))
                {
#line 532 "WindowModule.cs"
                    csharp2cuda_temp_15 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 532 "WindowModule.cs"
                    csharp2cuda_temp_15 = true;
                }
                if (csharp2cuda_temp_15)
                {
#line 533 "WindowModule.cs"
                    return false;
                }
#line 534 "WindowModule.cs"
                double* sorted = scratch;
#line 535 "WindowModule.cs"
                double* deviations = csharp2cuda_pointer_add(scratch, count);
#line 536 "WindowModule.cs"
                mathblocks_statistics_sort_copy(a, count, sorted, false);
#line 537 "WindowModule.cs"
                double median = mathblocks_statistics_sorted_quantile(sorted, count, 0.5);
#line 538 "WindowModule.cs"
                {
#line 538 "WindowModule.cs"
                    int index = 0;
                    while (true)
                    {
                        if (!(((index) < (count))))
                            break;
#line 539 "WindowModule.cs"
#line 539 "WindowModule.cs"
                        double* csharp2cuda_temp_17 = &((deviations)[index]);
#line 539 "WindowModule.cs"
                        double csharp2cuda_temp_18 = (a)[index];
                        (*(csharp2cuda_temp_17) = fabs(__dsub_rn(csharp2cuda_temp_18, median)));
#line 538 "WindowModule.cs"
                        int* csharp2cuda_temp_16 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
                    }
                }
#line 540 "WindowModule.cs"
                mathblocks_statistics_sort_copy(deviations, count, sorted, false);
#line 541 "WindowModule.cs"
#line 541 "WindowModule.cs"
                double* csharp2cuda_temp_19 = value;
                (*(csharp2cuda_temp_19) = mathblocks_statistics_sorted_quantile(sorted, count, 0.5));
#line 542 "WindowModule.cs"
                break;
            }
#line 544 "WindowModule.cs"
        case 11:
        case 12:
#line 546 "WindowModule.cs"
            return mathblocks_statistics_shape_moment_value(a, count, ((source) == (11)), value);
#line 547 "WindowModule.cs"
        case 13:
        case 14:
        case 19:
        case 20:
#line 551 "WindowModule.cs"
            {
#line 552 "WindowModule.cs"
                if (((count) <= (0)))
                {
#line 553 "WindowModule.cs"
                    return false;
                }
#line 554 "WindowModule.cs"
                double variance = mathblocks_statistics_population_variance(a, count);
#line 555 "WindowModule.cs"
#line 555 "WindowModule.cs"
                bool csharp2cuda_temp_20;
#line 555 "WindowModule.cs"
                if (!(((source) == (19))))
                {
#line 555 "WindowModule.cs"
                    csharp2cuda_temp_20 = ((source) == (20));
                }
                else
                {
#line 555 "WindowModule.cs"
                    csharp2cuda_temp_20 = true;
                }
                if (csharp2cuda_temp_20)
                {
#line 556 "WindowModule.cs"
#line 556 "WindowModule.cs"
                    double* csharp2cuda_temp_21 = &(variance);
#line 556 "WindowModule.cs"
                    double csharp2cuda_temp_22 = __ddiv_rn(__dmul_rn(variance, ((double)(count))), __dsub_rn(((double)(count)), 1.0));
                    (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
                }
#line 557 "WindowModule.cs"
#line 557 "WindowModule.cs"
                double* csharp2cuda_temp_23 = value;
#line 557 "WindowModule.cs"
                bool csharp2cuda_temp_24;
#line 557 "WindowModule.cs"
                if (!(((source) == (13))))
                {
#line 557 "WindowModule.cs"
                    csharp2cuda_temp_24 = ((source) == (19));
                }
                else
                {
#line 557 "WindowModule.cs"
                    csharp2cuda_temp_24 = true;
                }
#line 557 "WindowModule.cs"
                double csharp2cuda_temp_25;
#line 557 "WindowModule.cs"
                if (csharp2cuda_temp_24)
                {
#line 557 "WindowModule.cs"
                    csharp2cuda_temp_25 = mathblocks_square_root(variance);
                }
                else
                {
#line 557 "WindowModule.cs"
                    csharp2cuda_temp_25 = variance;
                }
                (*(csharp2cuda_temp_23) = csharp2cuda_temp_25);
#line 560 "WindowModule.cs"
                break;
            }
#line 562 "WindowModule.cs"
        case 15:
#line 563 "WindowModule.cs"
            {
#line 564 "WindowModule.cs"
#line 564 "WindowModule.cs"
                bool csharp2cuda_temp_26;
#line 564 "WindowModule.cs"
                if (!(((count) <= (0))))
                {
#line 564 "WindowModule.cs"
                    csharp2cuda_temp_26 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 564 "WindowModule.cs"
                    csharp2cuda_temp_26 = true;
                }
                if (csharp2cuda_temp_26)
                {
#line 565 "WindowModule.cs"
                    return false;
                }
#line 566 "WindowModule.cs"
                int average_count = mathblocks_statistics_pair_averages(a, count, scratch);
#line 567 "WindowModule.cs"
#line 567 "WindowModule.cs"
                double* csharp2cuda_temp_27 = value;
#line 567 "WindowModule.cs"
                double csharp2cuda_temp_28 = mathblocks_window_scratch_median(scratch, average_count);
                (*(csharp2cuda_temp_27) = csharp2cuda_temp_28);
#line 568 "WindowModule.cs"
                break;
            }
#line 570 "WindowModule.cs"
        case 17:
#line 571 "WindowModule.cs"
#line 571 "WindowModule.cs"
            double* csharp2cuda_temp_29 = value;
#line 572 "WindowModule.cs"
            double csharp2cuda_temp_30 = __ddiv_rn(mathblocks_compensated_product_sum(a, a, count), ((double)(count)));
            (*(csharp2cuda_temp_29) = mathblocks_square_root(csharp2cuda_temp_30));
#line 573 "WindowModule.cs"
            break;
#line 574 "WindowModule.cs"
        case 21:
#line 575 "WindowModule.cs"
            {
#line 576 "WindowModule.cs"
#line 576 "WindowModule.cs"
                bool csharp2cuda_temp_31;
#line 576 "WindowModule.cs"
                if (!(((count) <= (0))))
                {
#line 576 "WindowModule.cs"
                    csharp2cuda_temp_31 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 576 "WindowModule.cs"
                    csharp2cuda_temp_31 = true;
                }
                if (csharp2cuda_temp_31)
                {
#line 577 "WindowModule.cs"
                    return false;
                }
#line 578 "WindowModule.cs"
                double* left_ranks = scratch;
#line 579 "WindowModule.cs"
                double* right_ranks = csharp2cuda_pointer_add(scratch, count);
#line 580 "WindowModule.cs"
                mathblocks_window_ranks(a, b, count, scratch);
#line 581 "WindowModule.cs"
#line 581 "WindowModule.cs"
                double* csharp2cuda_temp_32 = value;
                (*(csharp2cuda_temp_32) = mathblocks_statistics_pearson(left_ranks, right_ranks, count));
#line 582 "WindowModule.cs"
                break;
            }
#line 584 "WindowModule.cs"
        case 22:
#line 585 "WindowModule.cs"
            {
#line 586 "WindowModule.cs"
                int slope_count = mathblocks_statistics_pair_slopes(a, b, count, scratch);
#line 587 "WindowModule.cs"
                if (((slope_count) <= (0)))
                {
#line 588 "WindowModule.cs"
                    return false;
                }
#line 589 "WindowModule.cs"
#line 589 "WindowModule.cs"
                double* csharp2cuda_temp_33 = value;
#line 589 "WindowModule.cs"
                double csharp2cuda_temp_34 = mathblocks_window_scratch_median(scratch, slope_count);
                (*(csharp2cuda_temp_33) = csharp2cuda_temp_34);
#line 590 "WindowModule.cs"
                break;
            }
#line 592 "WindowModule.cs"
        case 23:
        case 24:
#line 594 "WindowModule.cs"
            return mathblocks_statistics_weighted_value(a, b, count, ((source) == (24)), value);
#line 595 "WindowModule.cs"
        case 25:
#line 596 "WindowModule.cs"
#line 596 "WindowModule.cs"
            double* csharp2cuda_temp_35 = value;
            (*(csharp2cuda_temp_35) = mathblocks_sequence_longest_run_value(flags, count));
#line 597 "WindowModule.cs"
            return true;
#line 598 "WindowModule.cs"
        case 26:
        case 27:
#line 600 "WindowModule.cs"
            return mathblocks_sequence_decline_value(a, count, ((source) == (27)), value);
#line 601 "WindowModule.cs"
        case 28:
#line 602 "WindowModule.cs"
#line 602 "WindowModule.cs"
            double csharp2cuda_temp_36 = (first_parameter)->scalar_value;
            return mathblocks_sequence_variation_value(a, count, csharp2cuda_temp_36, false, value);
#line 603 "WindowModule.cs"
        case 29:
#line 604 "WindowModule.cs"
            return mathblocks_sequence_variation_value(a, count, 2.0, false, value);
#line 605 "WindowModule.cs"
        case 30:
#line 606 "WindowModule.cs"
#line 606 "WindowModule.cs"
            double csharp2cuda_temp_37 = (first_parameter)->scalar_value;
            return mathblocks_sequence_recurrence_value(a, count, csharp2cuda_temp_37, value);
#line 607 "WindowModule.cs"
        case 31:
#line 608 "WindowModule.cs"
            return mathblocks_sequence_variation_value(a, count, 1.0, true, value);
#line 609 "WindowModule.cs"
        case 32:
        case 33:
#line 611 "WindowModule.cs"
#line 611 "WindowModule.cs"
            double* csharp2cuda_temp_38 = value;
            (*(csharp2cuda_temp_38) = mathblocks_sequence_sign_change_value(a, count, ((source) == (32))));
#line 612 "WindowModule.cs"
            return true;
#line 613 "WindowModule.cs"
        case 34:
#line 614 "WindowModule.cs"
#line 614 "WindowModule.cs"
            double* csharp2cuda_temp_39 = value;
#line 617 "WindowModule.cs"
            double csharp2cuda_temp_40 = (first_parameter)->scalar_value;
#line 618 "WindowModule.cs"
            int csharp2cuda_temp_41 = (second_parameter)->boolean_value;
            (*(csharp2cuda_temp_39) = mathblocks_sequence_first_passage_value(a, count, csharp2cuda_temp_40, ((csharp2cuda_temp_41) != (0))));
#line 619 "WindowModule.cs"
            return true;
#line 620 "WindowModule.cs"
        case 35:
        case 36:
        case 37:
        case 38:
        case 39:
#line 625 "WindowModule.cs"
            if ((!(mathblocks_probability_distribution(a, count))))
            {
#line 626 "WindowModule.cs"
                return false;
            }
#line 627 "WindowModule.cs"
            if (((source) == (35)))
#line 628 "WindowModule.cs"
            {
#line 629 "WindowModule.cs"
#line 629 "WindowModule.cs"
                double* csharp2cuda_temp_42 = value;
                (*(csharp2cuda_temp_42) = mathblocks_probability_entropy(a, count));
            }
            else
            {
#line 631 "WindowModule.cs"
                if (((source) == (39)))
#line 632 "WindowModule.cs"
                {
#line 633 "WindowModule.cs"
#line 633 "WindowModule.cs"
                    double* csharp2cuda_temp_43 = value;
#line 633 "WindowModule.cs"
                    double csharp2cuda_temp_44 = __ddiv_rn(mathblocks_probability_entropy(a, count), mathblocks_natural_logarithm(2.0));
                    (*(csharp2cuda_temp_43) = csharp2cuda_temp_44);
                }
                else
                {
#line 636 "WindowModule.cs"
                    if (((source) == (38)))
#line 637 "WindowModule.cs"
                    {
#line 638 "WindowModule.cs"
#line 638 "WindowModule.cs"
                        double* csharp2cuda_temp_45 = value;
                        (*(csharp2cuda_temp_45) = __dsub_rn(1.0, mathblocks_compensated_product_sum(a, a, count)));
                    }
                    else
                    {
#line 640 "WindowModule.cs"
#line 643 "WindowModule.cs"
                        double csharp2cuda_temp_46 = (first_parameter)->scalar_value;
#line 640 "WindowModule.cs"
                        bool csharp2cuda_temp_47 = mathblocks_probability_ordered_entropy_value(a, count, csharp2cuda_temp_46, ((source) == (36)), value);
                        if ((!(csharp2cuda_temp_47)))
#line 646 "WindowModule.cs"
                        {
#line 647 "WindowModule.cs"
                            return false;
                        }
                    }
                }
            }
#line 649 "WindowModule.cs"
            break;
#line 650 "WindowModule.cs"
        case 40:
        case 41:
#line 652 "WindowModule.cs"
            {
#line 653 "WindowModule.cs"
                double sum = mathblocks_compensated_sum(a, count);
#line 654 "WindowModule.cs"
#line 654 "WindowModule.cs"
                double* csharp2cuda_temp_48 = value;
#line 654 "WindowModule.cs"
                double csharp2cuda_temp_49;
#line 654 "WindowModule.cs"
                if (((source) == (41)))
                {
#line 654 "WindowModule.cs"
                    csharp2cuda_temp_49 = __ddiv_rn(sum, ((double)(count)));
                }
                else
                {
#line 654 "WindowModule.cs"
                    csharp2cuda_temp_49 = sum;
                }
                (*(csharp2cuda_temp_48) = csharp2cuda_temp_49);
#line 655 "WindowModule.cs"
                break;
            }
#line 657 "WindowModule.cs"
        case 42:
        case 43:
#line 659 "WindowModule.cs"
            {
#line 660 "WindowModule.cs"
                if (((count) <= (0)))
                {
#line 661 "WindowModule.cs"
                    return false;
                }
#line 662 "WindowModule.cs"
                double selected = (a)[0];
#line 663 "WindowModule.cs"
                {
#line 663 "WindowModule.cs"
                    int index = 1;
                    while (true)
                    {
                        if (!(((index) < (count))))
                            break;
#line 664 "WindowModule.cs"
#line 664 "WindowModule.cs"
                        double* csharp2cuda_temp_51 = &(selected);
#line 664 "WindowModule.cs"
                        double csharp2cuda_temp_52;
#line 664 "WindowModule.cs"
                        if (((source) == (43)))
                        {
#line 665 "WindowModule.cs"
                            double csharp2cuda_temp_53 = (a)[index];
#line 664 "WindowModule.cs"
                            csharp2cuda_temp_52 = mathblocks_maximum(selected, csharp2cuda_temp_53);
                        }
                        else
                        {
#line 666 "WindowModule.cs"
                            double csharp2cuda_temp_54 = (a)[index];
#line 664 "WindowModule.cs"
                            csharp2cuda_temp_52 = mathblocks_minimum(selected, csharp2cuda_temp_54);
                        }
                        (*(csharp2cuda_temp_51) = csharp2cuda_temp_52);
#line 663 "WindowModule.cs"
                        int* csharp2cuda_temp_50 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_50));
                    }
                }
#line 667 "WindowModule.cs"
#line 667 "WindowModule.cs"
                double* csharp2cuda_temp_55 = value;
                (*(csharp2cuda_temp_55) = selected);
#line 668 "WindowModule.cs"
                return true;
            }
#line 670 "WindowModule.cs"
        case 44:
#line 671 "WindowModule.cs"
            return mathblocks_vector_geometric_mean_value(a, count, scratch, value);
#line 672 "WindowModule.cs"
        case 45:
#line 673 "WindowModule.cs"
#line 673 "WindowModule.cs"
            double* csharp2cuda_temp_56 = value;
            (*(csharp2cuda_temp_56) = mathblocks_compensated_absolute_sum(a, count));
#line 674 "WindowModule.cs"
            break;
#line 675 "WindowModule.cs"
        case 46:
#line 676 "WindowModule.cs"
#line 676 "WindowModule.cs"
            double* csharp2cuda_temp_57 = value;
            (*(csharp2cuda_temp_57) = mathblocks_square_root(mathblocks_compensated_product_sum(a, a, count)));
#line 677 "WindowModule.cs"
            break;
#line 678 "WindowModule.cs"
        case 47:
        case 48:
#line 680 "WindowModule.cs"
            {
#line 681 "WindowModule.cs"
                double csharp2cuda_temp_58;
#line 681 "WindowModule.cs"
                if (((source) == (47)))
                {
#line 681 "WindowModule.cs"
                    csharp2cuda_temp_58 = 0.5;
                }
                else
                {
#line 681 "WindowModule.cs"
                    csharp2cuda_temp_58 = (first_parameter)->scalar_value;
                }
#line 681 "WindowModule.cs"
                double probability = csharp2cuda_temp_58;
#line 682 "WindowModule.cs"
#line 682 "WindowModule.cs"
                bool csharp2cuda_temp_59;
#line 682 "WindowModule.cs"
                if (!(((count) <= (0))))
                {
#line 682 "WindowModule.cs"
                    csharp2cuda_temp_59 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 682 "WindowModule.cs"
                    csharp2cuda_temp_59 = true;
                }
#line 682 "WindowModule.cs"
                bool csharp2cuda_temp_60;
#line 682 "WindowModule.cs"
                if (!(csharp2cuda_temp_59))
                {
#line 682 "WindowModule.cs"
                    csharp2cuda_temp_60 = ((probability) < (0.0));
                }
                else
                {
#line 682 "WindowModule.cs"
                    csharp2cuda_temp_60 = true;
                }
#line 682 "WindowModule.cs"
                bool csharp2cuda_temp_61;
#line 682 "WindowModule.cs"
                if (!(csharp2cuda_temp_60))
                {
#line 682 "WindowModule.cs"
                    csharp2cuda_temp_61 = ((probability) > (1.0));
                }
                else
                {
#line 682 "WindowModule.cs"
                    csharp2cuda_temp_61 = true;
                }
                if (csharp2cuda_temp_61)
                {
#line 683 "WindowModule.cs"
                    return false;
                }
#line 684 "WindowModule.cs"
#line 684 "WindowModule.cs"
                double* csharp2cuda_temp_62 = value;
#line 684 "WindowModule.cs"
                double csharp2cuda_temp_63 = mathblocks_quantile_values(a, count, scratch, probability);
                (*(csharp2cuda_temp_62) = csharp2cuda_temp_63);
#line 685 "WindowModule.cs"
                break;
            }
#line 687 "WindowModule.cs"
        case 49:
        case 50:
#line 689 "WindowModule.cs"
            return mathblocks_vector_arg_extreme_value(a, count, ((source) == (49)), value);
#line 690 "WindowModule.cs"
        case 51:
#line 691 "WindowModule.cs"
#line 691 "WindowModule.cs"
            double* csharp2cuda_temp_64 = value;
            (*(csharp2cuda_temp_64) = mathblocks_vector_rank_at(a, count, csharp2cuda_i32_sub(count, 1)));
#line 692 "WindowModule.cs"
            return true;
#line 693 "WindowModule.cs"
        case 52:
#line 694 "WindowModule.cs"
            return mathblocks_window_standardize_last(a, count, value);
#line 695 "WindowModule.cs"
        default:
#line 696 "WindowModule.cs"
            return false;
    }
#line 698 "WindowModule.cs"
#line 698 "WindowModule.cs"
    double csharp2cuda_temp_65 = *(value);
    return isfinite(csharp2cuda_temp_65);
}