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

#line 1081 "WindowModule.cs"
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

#line 1383 "WindowModule.cs"
__device__ void mathblocks_window_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 269 "WindowModule.cs"
__device__ bool mathblocks_window_distance_correlation(
    const float* left_values,
    const float* right_values,
    int count,
    float* row_means,
    float* value);

#line 244 "WindowModule.cs"
__device__ float mathblocks_window_distance_row_means(
    const float* values,
    int count,
    float* row_means);

#line 1037 "WindowModule.cs"
__device__ void mathblocks_window_divide_by_integer(float h, float l, int width, float* qh, float* ql);

#line 784 "WindowModule.cs"
__device__ void mathblocks_window_exact_add(long long* accumulator, float value, int shift, bool subtract);

#line 827 "WindowModule.cs"
__device__ void mathblocks_window_exact_add_square(long long* accumulator, float value, bool subtract);

#line 725 "WindowModule.cs"
__device__ int mathblocks_window_exact_add_to(long long* target, float value, int shift, bool subtract);

#line 888 "WindowModule.cs"
__device__ bool mathblocks_window_exact_any_below(const long long* value, int lowest, int position);

#line 874 "WindowModule.cs"
__device__ long long mathblocks_window_exact_bits(const long long* value, int position, int count);

#line 763 "WindowModule.cs"
__device__ long long mathblocks_window_exact_carry(long long* target, int first, int last);

#line 714 "WindowModule.cs"
__device__ void mathblocks_window_exact_clear(long long* accumulator);

#line 854 "WindowModule.cs"
__device__ int mathblocks_window_exact_load(long long* accumulator, bool* negative);

#line 777 "WindowModule.cs"
__device__ void mathblocks_window_exact_negate(long long* target, int first, int last);

#line 940 "WindowModule.cs"
__device__ void mathblocks_window_exact_read_pair(long long* accumulator, float* high, float* low, bool* zero);

#line 981 "WindowModule.cs"
__device__ float mathblocks_window_exact_read_quotient(long long* accumulator, int divisor);

#line 904 "WindowModule.cs"
__device__ float mathblocks_window_exact_round(const long long* value, int lowest, int top, bool sticky);

#line 1018 "WindowModule.cs"
__device__ void mathblocks_window_fast_two_sum(float a, float b, float* s, float* e);

#line 308 "WindowModule.cs"
__device__ void mathblocks_window_heap_sift(float* values, int root, int end);

#line 328 "WindowModule.cs"
__device__ void mathblocks_window_heap_sort(float* values, int count);

#line 1071 "WindowModule.cs"
__device__ bool mathblocks_window_in_range(float value, float largest);

#line 1411 "WindowModule.cs"
__device__ int mathblocks_window_pair_series(
    const float* values,
    int count,
    float* kept,
    int capacity);

#line 1444 "WindowModule.cs"
__device__ void mathblocks_window_pair_values(
    const float* a,
    const float* b,
    int count,
    const float* a_kept,
    const float* b_kept,
    int capacity,
    float* values);

#line 708 "WindowModule.cs"
__device__ float mathblocks_window_power_of_two(int exponent);

#line 1251 "WindowModule.cs"
__device__ void mathblocks_window_publish(MathBlockSlot* output, bool valid, int count, int thread);

#line 376 "WindowModule.cs"
__device__ void mathblocks_window_ranks(
    const float* a,
    const float* b,
    int count,
    float* scratch);

#line 1266 "WindowModule.cs"
__device__ void mathblocks_window_run(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int thread,
    int threads,
    int scratch_capacity);

#line 210 "WindowModule.cs"
__device__ long long mathblocks_window_scratch_count(int source, int width);

#line 425 "WindowModule.cs"
__device__ float mathblocks_window_scratch_median(float* scratch, int count);

#line 185 "WindowModule.cs"
__device__ int mathblocks_window_series_count(int source);

#line 344 "WindowModule.cs"
__device__ float mathblocks_window_sorted_rank(const float* sorted, int count, float value);

#line 1190 "WindowModule.cs"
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

#line 152 "WindowModule.cs"
__device__ int mathblocks_window_source_arity(int source);

#line 803 "WindowModule.cs"
__device__ void mathblocks_window_split(float a, float* high, float* low);

#line 1026 "WindowModule.cs"
__device__ void mathblocks_window_square(float h, float l, float* sh, float* sl);

#line 434 "WindowModule.cs"
__device__ bool mathblocks_window_standardize_last(
    const float* values,
    int count,
    float* value);

#line 1050 "WindowModule.cs"
__device__ float mathblocks_window_subtract_rounded(float ah, float al, float bh, float bl);

#line 812 "WindowModule.cs"
__device__ void mathblocks_window_two_product(float a, float b, float* p, float* e);

#line 1009 "WindowModule.cs"
__device__ void mathblocks_window_two_sum(float a, float b, float* s, float* e);

#line 456 "WindowModule.cs"
__device__ bool mathblocks_window_value(
    int source,
    const float* a,
    const float* b,
    const int* flags,
    int count,
    const MathBlockSlot* first_parameter,
    const MathBlockSlot* second_parameter,
    float* scratch,
    float* value);

#line 1081 "WindowModule.cs"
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
#line 1093 "WindowModule.cs"
{
#line 1094 "WindowModule.cs"
    bool variance = ((source) >= (55));
#line 1095 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 1095 "WindowModule.cs"
    if (!(((source) == (56))))
    {
#line 1095 "WindowModule.cs"
        csharp2cuda_temp_0 = ((source) == (58));
    }
    else
    {
#line 1095 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 1095 "WindowModule.cs"
    bool sample = csharp2cuda_temp_0;
#line 1096 "WindowModule.cs"
    bool deviation = ((source) >= (57));
#line 1097 "WindowModule.cs"
    long long* first = scratch;
#line 1098 "WindowModule.cs"
    long long* second = csharp2cuda_pointer_add(scratch, 59);
#line 1099 "WindowModule.cs"
    mathblocks_window_exact_clear(first);
#line 1100 "WindowModule.cs"
    if (variance)
    {
#line 1101 "WindowModule.cs"
        mathblocks_window_exact_clear(second);
    }
#line 1102 "WindowModule.cs"
    float csharp2cuda_temp_1;
#line 1102 "WindowModule.cs"
    if (sample)
    {
#line 1102 "WindowModule.cs"
        csharp2cuda_temp_1 = __fsub_rn(((float)(width)), 1.0f);
    }
    else
    {
#line 1102 "WindowModule.cs"
        csharp2cuda_temp_1 = ((float)(width));
    }
#line 1102 "WindowModule.cs"
    float divisor = csharp2cuda_temp_1;
#line 1103 "WindowModule.cs"
    int csharp2cuda_temp_2;
#line 1103 "WindowModule.cs"
    if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1)) < (0)))
    {
#line 1103 "WindowModule.cs"
        csharp2cuda_temp_2 = 0;
    }
    else
    {
#line 1103 "WindowModule.cs"
        csharp2cuda_temp_2 = csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1);
    }
#line 1103 "WindowModule.cs"
    int begin = csharp2cuda_temp_2;
#line 1104 "WindowModule.cs"
    int changes = 0;
#line 1105 "WindowModule.cs"
    {
#line 1105 "WindowModule.cs"
        int row = begin;
        while (true)
        {
            if (!(((row) < (last_row))))
                break;
#line 1106 "WindowModule.cs"
            {
#line 1107 "WindowModule.cs"
#line 1107 "WindowModule.cs"
                float csharp2cuda_temp_4 = (x)[row];
                mathblocks_window_exact_add(first, csharp2cuda_temp_4, 0, false);
#line 1108 "WindowModule.cs"
                if (variance)
#line 1109 "WindowModule.cs"
                {
#line 1110 "WindowModule.cs"
#line 1110 "WindowModule.cs"
                    float csharp2cuda_temp_5 = (x)[row];
                    mathblocks_window_exact_add_square(second, csharp2cuda_temp_5, false);
#line 1111 "WindowModule.cs"
#line 1111 "WindowModule.cs"
                    bool csharp2cuda_temp_6;
#line 1111 "WindowModule.cs"
                    if (((row) > (begin)))
                    {
#line 1111 "WindowModule.cs"
                        float csharp2cuda_temp_7 = (x)[row];
#line 1111 "WindowModule.cs"
                        float csharp2cuda_temp_8 = (x)[csharp2cuda_i32_sub(row, 1)];
#line 1111 "WindowModule.cs"
                        csharp2cuda_temp_6 = ((csharp2cuda_temp_7) != (csharp2cuda_temp_8));
                    }
                    else
                    {
#line 1111 "WindowModule.cs"
                        csharp2cuda_temp_6 = false;
                    }
                    if (csharp2cuda_temp_6)
                    {
#line 1112 "WindowModule.cs"
#line 1112 "WindowModule.cs"
                        int* csharp2cuda_temp_9 = &(changes);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
                    }
                }
#line 1114 "WindowModule.cs"
                if (((csharp2cuda_i32_sub(row, width)) >= (begin)))
#line 1115 "WindowModule.cs"
                {
#line 1116 "WindowModule.cs"
#line 1116 "WindowModule.cs"
                    float csharp2cuda_temp_10 = (x)[csharp2cuda_i32_sub(row, width)];
                    mathblocks_window_exact_add(first, csharp2cuda_temp_10, 0, true);
#line 1117 "WindowModule.cs"
                    if (variance)
#line 1118 "WindowModule.cs"
                    {
#line 1119 "WindowModule.cs"
#line 1119 "WindowModule.cs"
                        float csharp2cuda_temp_11 = (x)[csharp2cuda_i32_sub(row, width)];
                        mathblocks_window_exact_add_square(second, csharp2cuda_temp_11, true);
#line 1120 "WindowModule.cs"
#line 1120 "WindowModule.cs"
                        float csharp2cuda_temp_12 = (x)[csharp2cuda_i32_add(csharp2cuda_i32_sub(row, width), 1)];
#line 1120 "WindowModule.cs"
                        float csharp2cuda_temp_13 = (x)[csharp2cuda_i32_sub(row, width)];
                        if (((csharp2cuda_temp_12) != (csharp2cuda_temp_13)))
                        {
#line 1121 "WindowModule.cs"
#line 1121 "WindowModule.cs"
                            int* csharp2cuda_temp_14 = &(changes);
                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_14));
                        }
                    }
                }
#line 1124 "WindowModule.cs"
                if (((row) < (first_row)))
                {
#line 1125 "WindowModule.cs"
                    goto csharp2cuda_for_continue_0;
                }
#line 1126 "WindowModule.cs"
                bool computed = false;
#line 1127 "WindowModule.cs"
                float value = 0.0f;
#line 1128 "WindowModule.cs"
                if (((row) >= (csharp2cuda_i32_sub(width, 1))))
#line 1129 "WindowModule.cs"
                {
#line 1130 "WindowModule.cs"
                    if ((!(variance)))
#line 1131 "WindowModule.cs"
                    {
#line 1132 "WindowModule.cs"
                        float low = 0.0f;
#line 1133 "WindowModule.cs"
                        bool zero = true;
#line 1134 "WindowModule.cs"
                        if (((source) == (54)))
                        {
#line 1135 "WindowModule.cs"
#line 1135 "WindowModule.cs"
                            float* csharp2cuda_temp_15 = &(value);
#line 1135 "WindowModule.cs"
                            float csharp2cuda_temp_16 = mathblocks_window_exact_read_quotient(first, width);
                            (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
                        }
                        else
                        {
#line 1137 "WindowModule.cs"
#line 1137 "WindowModule.cs"
                            float* csharp2cuda_temp_17 = &(value);
#line 1137 "WindowModule.cs"
                            float* csharp2cuda_temp_18 = &(low);
#line 1137 "WindowModule.cs"
                            bool* csharp2cuda_temp_19 = &(zero);
                            mathblocks_window_exact_read_pair(first, csharp2cuda_temp_17, csharp2cuda_temp_18, csharp2cuda_temp_19);
                        }
#line 1138 "WindowModule.cs"
#line 1138 "WindowModule.cs"
                        bool* csharp2cuda_temp_20 = &(computed);
                        (*(csharp2cuda_temp_20) = isfinite(value));
                    }
                    else
#line 1141 "WindowModule.cs"
                    {
#line 1142 "WindowModule.cs"
                        float moment = 0.0f;
#line 1143 "WindowModule.cs"
                        bool in_range = true;
#line 1144 "WindowModule.cs"
                        if (((changes) != (0)))
#line 1145 "WindowModule.cs"
                        {
#line 1146 "WindowModule.cs"
                            float s1h = 0.0f;
#line 1147 "WindowModule.cs"
                            float s1l = 0.0f;
#line 1148 "WindowModule.cs"
                            float s2h = 0.0f;
#line 1149 "WindowModule.cs"
                            float s2l = 0.0f;
#line 1150 "WindowModule.cs"
                            float qh = 0.0f;
#line 1151 "WindowModule.cs"
                            float ql = 0.0f;
#line 1152 "WindowModule.cs"
                            float rh = 0.0f;
#line 1153 "WindowModule.cs"
                            float rl = 0.0f;
#line 1154 "WindowModule.cs"
                            bool s1_zero = true;
#line 1155 "WindowModule.cs"
                            bool s2_zero = true;
#line 1156 "WindowModule.cs"
#line 1156 "WindowModule.cs"
                            float* csharp2cuda_temp_21 = &(s1h);
#line 1156 "WindowModule.cs"
                            float* csharp2cuda_temp_22 = &(s1l);
#line 1156 "WindowModule.cs"
                            bool* csharp2cuda_temp_23 = &(s1_zero);
                            mathblocks_window_exact_read_pair(first, csharp2cuda_temp_21, csharp2cuda_temp_22, csharp2cuda_temp_23);
#line 1157 "WindowModule.cs"
#line 1157 "WindowModule.cs"
                            float* csharp2cuda_temp_24 = &(s2h);
#line 1157 "WindowModule.cs"
                            float* csharp2cuda_temp_25 = &(s2l);
#line 1157 "WindowModule.cs"
                            bool* csharp2cuda_temp_26 = &(s2_zero);
                            mathblocks_window_exact_read_pair(second, csharp2cuda_temp_24, csharp2cuda_temp_25, csharp2cuda_temp_26);
#line 1158 "WindowModule.cs"
#line 1158 "WindowModule.cs"
                            float* csharp2cuda_temp_27 = &(qh);
#line 1158 "WindowModule.cs"
                            float* csharp2cuda_temp_28 = &(ql);
                            mathblocks_window_square(s1h, s1l, csharp2cuda_temp_27, csharp2cuda_temp_28);
#line 1159 "WindowModule.cs"
#line 1159 "WindowModule.cs"
                            float* csharp2cuda_temp_29 = &(rh);
#line 1159 "WindowModule.cs"
                            float* csharp2cuda_temp_30 = &(rl);
                            mathblocks_window_divide_by_integer(qh, ql, width, csharp2cuda_temp_29, csharp2cuda_temp_30);
#line 1160 "WindowModule.cs"
#line 1160 "WindowModule.cs"
                            float* csharp2cuda_temp_31 = &(moment);
#line 1160 "WindowModule.cs"
                            float csharp2cuda_temp_32 = mathblocks_window_subtract_rounded(s2h, s2l, rh, rl);
                            (*(csharp2cuda_temp_31) = csharp2cuda_temp_32);
#line 1161 "WindowModule.cs"
                            float largest = __int_as_float(2139095039);
#line 1162 "WindowModule.cs"
#line 1162 "WindowModule.cs"
                            bool csharp2cuda_temp_33;
#line 1162 "WindowModule.cs"
                            if (!((!(mathblocks_window_in_range(s2h, largest)))))
                            {
#line 1162 "WindowModule.cs"
                                csharp2cuda_temp_33 = (!(mathblocks_window_in_range(qh, largest)));
                            }
                            else
                            {
#line 1162 "WindowModule.cs"
                                csharp2cuda_temp_33 = true;
                            }
#line 1162 "WindowModule.cs"
                            bool csharp2cuda_temp_34;
#line 1162 "WindowModule.cs"
                            if (!(csharp2cuda_temp_33))
                            {
#line 1162 "WindowModule.cs"
                                csharp2cuda_temp_34 = (!(mathblocks_window_in_range(rh, mathblocks_window_power_of_two(115))));
                            }
                            else
                            {
#line 1162 "WindowModule.cs"
                                csharp2cuda_temp_34 = true;
                            }
#line 1162 "WindowModule.cs"
                            bool csharp2cuda_temp_35;
#line 1162 "WindowModule.cs"
                            if (!(csharp2cuda_temp_34))
                            {
#line 1165 "WindowModule.cs"
                                bool csharp2cuda_temp_36;
#line 1165 "WindowModule.cs"
                                if (((s2h) == (0.0f)))
                                {
#line 1165 "WindowModule.cs"
                                    csharp2cuda_temp_36 = (!(s2_zero));
                                }
                                else
                                {
#line 1165 "WindowModule.cs"
                                    csharp2cuda_temp_36 = false;
                                }
#line 1162 "WindowModule.cs"
                                csharp2cuda_temp_35 = csharp2cuda_temp_36;
                            }
                            else
                            {
#line 1162 "WindowModule.cs"
                                csharp2cuda_temp_35 = true;
                            }
#line 1162 "WindowModule.cs"
                            bool csharp2cuda_temp_37;
#line 1162 "WindowModule.cs"
                            if (!(csharp2cuda_temp_35))
                            {
#line 1165 "WindowModule.cs"
                                bool csharp2cuda_temp_38;
#line 1165 "WindowModule.cs"
                                if (((qh) == (0.0f)))
                                {
#line 1165 "WindowModule.cs"
                                    csharp2cuda_temp_38 = ((s1h) != (0.0f));
                                }
                                else
                                {
#line 1165 "WindowModule.cs"
                                    csharp2cuda_temp_38 = false;
                                }
#line 1162 "WindowModule.cs"
                                csharp2cuda_temp_37 = csharp2cuda_temp_38;
                            }
                            else
                            {
#line 1162 "WindowModule.cs"
                                csharp2cuda_temp_37 = true;
                            }
#line 1162 "WindowModule.cs"
                            bool csharp2cuda_temp_39;
#line 1162 "WindowModule.cs"
                            if (!(csharp2cuda_temp_37))
                            {
#line 1166 "WindowModule.cs"
                                bool csharp2cuda_temp_40;
#line 1166 "WindowModule.cs"
                                if (((moment) > (0.0f)))
                                {
#line 1166 "WindowModule.cs"
                                    csharp2cuda_temp_40 = ((moment) < (mathblocks_window_power_of_two(csharp2cuda_i32_neg(101))));
                                }
                                else
                                {
#line 1166 "WindowModule.cs"
                                    csharp2cuda_temp_40 = false;
                                }
#line 1162 "WindowModule.cs"
                                csharp2cuda_temp_39 = csharp2cuda_temp_40;
                            }
                            else
                            {
#line 1162 "WindowModule.cs"
                                csharp2cuda_temp_39 = true;
                            }
                            if (csharp2cuda_temp_39)
                            {
#line 1167 "WindowModule.cs"
#line 1167 "WindowModule.cs"
                                bool* csharp2cuda_temp_41 = &(in_range);
                                (*(csharp2cuda_temp_41) = false);
                            }
                            else
                            {
#line 1168 "WindowModule.cs"
                                if (((moment) <= (0.0f)))
                                {
#line 1169 "WindowModule.cs"
#line 1169 "WindowModule.cs"
                                    float* csharp2cuda_temp_42 = &(moment);
                                    (*(csharp2cuda_temp_42) = 0.0f);
                                }
                            }
                        }
#line 1171 "WindowModule.cs"
#line 1171 "WindowModule.cs"
                        float* csharp2cuda_temp_43 = &(value);
#line 1171 "WindowModule.cs"
                        float csharp2cuda_temp_44 = __fdiv_rn(moment, divisor);
                        (*(csharp2cuda_temp_43) = csharp2cuda_temp_44);
#line 1172 "WindowModule.cs"
                        if (deviation)
                        {
#line 1173 "WindowModule.cs"
#line 1173 "WindowModule.cs"
                            float* csharp2cuda_temp_45 = &(value);
                            (*(csharp2cuda_temp_45) = mathblocks_square_root(value));
                        }
#line 1174 "WindowModule.cs"
#line 1174 "WindowModule.cs"
                        bool* csharp2cuda_temp_46 = &(computed);
#line 1174 "WindowModule.cs"
                        bool csharp2cuda_temp_47;
#line 1174 "WindowModule.cs"
                        if (in_range)
                        {
#line 1174 "WindowModule.cs"
                            csharp2cuda_temp_47 = isfinite(value);
                        }
                        else
                        {
#line 1174 "WindowModule.cs"
                            csharp2cuda_temp_47 = false;
                        }
                        (*(csharp2cuda_temp_46) = csharp2cuda_temp_47);
                    }
                }
#line 1177 "WindowModule.cs"
                if (sibling)
                {
#line 1178 "WindowModule.cs"
#line 1178 "WindowModule.cs"
                    int* csharp2cuda_temp_48 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_48) = computed);
                }
                else
                {
#line 1180 "WindowModule.cs"
#line 1180 "WindowModule.cs"
                    float* csharp2cuda_temp_49 = &((result)[row]);
#line 1180 "WindowModule.cs"
                    float csharp2cuda_temp_50;
#line 1180 "WindowModule.cs"
                    if (computed)
                    {
#line 1180 "WindowModule.cs"
                        csharp2cuda_temp_50 = value;
                    }
                    else
                    {
#line 1180 "WindowModule.cs"
                        csharp2cuda_temp_50 = fill;
                    }
                    (*(csharp2cuda_temp_49) = csharp2cuda_temp_50);
                }
            }
            csharp2cuda_for_continue_0:
#line 1105 "WindowModule.cs"
            int* csharp2cuda_temp_3 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
        }
    }
}

#line 1383 "WindowModule.cs"
__device__ void mathblocks_window_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 1389 "WindowModule.cs"
{
#line 1390 "WindowModule.cs"
    mathblocks_window_run(opcode, inputs, input_count, output, threadIdx.x, blockDim.x, csharp2cuda_i32_neg(1));
}

#line 269 "WindowModule.cs"
__device__ bool mathblocks_window_distance_correlation(
    const float* left_values,
    const float* right_values,
    int count,
    float* row_means,
    float* value)
#line 276 "WindowModule.cs"
{
#line 277 "WindowModule.cs"
    if (((count) <= (0)))
    {
#line 278 "WindowModule.cs"
        return false;
    }
#line 279 "WindowModule.cs"
    float* left_means = row_means;
#line 280 "WindowModule.cs"
    float* right_means = csharp2cuda_pointer_add(row_means, count);
#line 281 "WindowModule.cs"
    float left_total = mathblocks_window_distance_row_means(left_values, count, left_means);
#line 282 "WindowModule.cs"
    float right_total = mathblocks_window_distance_row_means(right_values, count, right_means);
#line 283 "WindowModule.cs"
    float covariance_square = 0.0f;
#line 284 "WindowModule.cs"
    float left_variance_square = 0.0f;
#line 285 "WindowModule.cs"
    float right_variance_square = 0.0f;
#line 286 "WindowModule.cs"
    {
#line 286 "WindowModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 287 "WindowModule.cs"
            {
#line 288 "WindowModule.cs"
                {
#line 288 "WindowModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (count))))
                            break;
#line 289 "WindowModule.cs"
                        {
#line 290 "WindowModule.cs"
                            float csharp2cuda_temp_2 = (left_values)[row];
#line 290 "WindowModule.cs"
                            float csharp2cuda_temp_3 = (left_values)[column];
#line 291 "WindowModule.cs"
                            float csharp2cuda_temp_4 = (left_means)[row];
#line 291 "WindowModule.cs"
                            float csharp2cuda_temp_5 = (left_means)[column];
#line 290 "WindowModule.cs"
                            float left = __fsub_rn(fabsf(__fsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3)), __fsub_rn(__fadd_rn(csharp2cuda_temp_4, csharp2cuda_temp_5), left_total));
#line 292 "WindowModule.cs"
                            float csharp2cuda_temp_6 = (right_values)[row];
#line 292 "WindowModule.cs"
                            float csharp2cuda_temp_7 = (right_values)[column];
#line 293 "WindowModule.cs"
                            float csharp2cuda_temp_8 = (right_means)[row];
#line 293 "WindowModule.cs"
                            float csharp2cuda_temp_9 = (right_means)[column];
#line 292 "WindowModule.cs"
                            float right = __fsub_rn(fabsf(__fsub_rn(csharp2cuda_temp_6, csharp2cuda_temp_7)), __fsub_rn(__fadd_rn(csharp2cuda_temp_8, csharp2cuda_temp_9), right_total));
#line 294 "WindowModule.cs"
#line 294 "WindowModule.cs"
                            float* csharp2cuda_temp_10 = &(covariance_square);
#line 294 "WindowModule.cs"
                            float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                            (*(csharp2cuda_temp_10) = __fadd_rn(csharp2cuda_temp_11, __fmul_rn(left, right)));
#line 295 "WindowModule.cs"
#line 295 "WindowModule.cs"
                            float* csharp2cuda_temp_12 = &(left_variance_square);
#line 295 "WindowModule.cs"
                            float csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
                            (*(csharp2cuda_temp_12) = __fadd_rn(csharp2cuda_temp_13, __fmul_rn(left, left)));
#line 296 "WindowModule.cs"
#line 296 "WindowModule.cs"
                            float* csharp2cuda_temp_14 = &(right_variance_square);
#line 296 "WindowModule.cs"
                            float csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
                            (*(csharp2cuda_temp_14) = __fadd_rn(csharp2cuda_temp_15, __fmul_rn(right, right)));
                        }
#line 288 "WindowModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
            }
#line 286 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 299 "WindowModule.cs"
#line 299 "WindowModule.cs"
    float* csharp2cuda_temp_16 = &(covariance_square);
#line 299 "WindowModule.cs"
    float csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
    (*(csharp2cuda_temp_16) = __fdiv_rn(csharp2cuda_temp_17, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 300 "WindowModule.cs"
#line 300 "WindowModule.cs"
    float* csharp2cuda_temp_18 = &(left_variance_square);
#line 300 "WindowModule.cs"
    float csharp2cuda_temp_19 = *(csharp2cuda_temp_18);
    (*(csharp2cuda_temp_18) = __fdiv_rn(csharp2cuda_temp_19, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 301 "WindowModule.cs"
#line 301 "WindowModule.cs"
    float* csharp2cuda_temp_20 = &(right_variance_square);
#line 301 "WindowModule.cs"
    float csharp2cuda_temp_21 = *(csharp2cuda_temp_20);
    (*(csharp2cuda_temp_20) = __fdiv_rn(csharp2cuda_temp_21, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 302 "WindowModule.cs"
#line 302 "WindowModule.cs"
    float* csharp2cuda_temp_22 = value;
    (*(csharp2cuda_temp_22) = mathblocks_statistics_distance_correlation_value(covariance_square, left_variance_square, right_variance_square));
#line 304 "WindowModule.cs"
#line 304 "WindowModule.cs"
    float csharp2cuda_temp_23 = *(value);
    return isfinite(csharp2cuda_temp_23);
}

#line 244 "WindowModule.cs"
__device__ float mathblocks_window_distance_row_means(
    const float* values,
    int count,
    float* row_means)
#line 249 "WindowModule.cs"
{
#line 250 "WindowModule.cs"
    float total_mean = 0.0f;
#line 251 "WindowModule.cs"
    {
#line 251 "WindowModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 252 "WindowModule.cs"
            {
#line 253 "WindowModule.cs"
#line 253 "WindowModule.cs"
                float* csharp2cuda_temp_1 = &((row_means)[row]);
                (*(csharp2cuda_temp_1) = 0.0f);
#line 254 "WindowModule.cs"
                {
#line 254 "WindowModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (count))))
                            break;
#line 255 "WindowModule.cs"
                        {
#line 256 "WindowModule.cs"
                            float csharp2cuda_temp_3 = (values)[row];
#line 256 "WindowModule.cs"
                            float csharp2cuda_temp_4 = (values)[column];
#line 256 "WindowModule.cs"
                            float distance = fabsf(__fsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 257 "WindowModule.cs"
#line 257 "WindowModule.cs"
                            float* csharp2cuda_temp_5 = &((row_means)[row]);
#line 257 "WindowModule.cs"
                            float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
                            (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, distance));
#line 258 "WindowModule.cs"
#line 258 "WindowModule.cs"
                            float* csharp2cuda_temp_7 = &(total_mean);
#line 258 "WindowModule.cs"
                            float csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
                            (*(csharp2cuda_temp_7) = __fadd_rn(csharp2cuda_temp_8, distance));
                        }
#line 254 "WindowModule.cs"
                        int* csharp2cuda_temp_2 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                    }
                }
#line 260 "WindowModule.cs"
#line 260 "WindowModule.cs"
                float* csharp2cuda_temp_9 = &((row_means)[row]);
#line 260 "WindowModule.cs"
                float csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
                (*(csharp2cuda_temp_9) = __fdiv_rn(csharp2cuda_temp_10, ((float)(count))));
            }
#line 251 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 262 "WindowModule.cs"
#line 262 "WindowModule.cs"
    float* csharp2cuda_temp_11 = &(total_mean);
#line 262 "WindowModule.cs"
    float csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
    (*(csharp2cuda_temp_11) = __fdiv_rn(csharp2cuda_temp_12, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 263 "WindowModule.cs"
    return total_mean;
}

#line 1037 "WindowModule.cs"
__device__ void mathblocks_window_divide_by_integer(float h, float l, int width, float* qh, float* ql)
#line 1039 "WindowModule.cs"
{
#line 1040 "WindowModule.cs"
    float divisor = ((float)(width));
#line 1041 "WindowModule.cs"
    float high = __fdiv_rn(h, divisor);
#line 1042 "WindowModule.cs"
    float p = 0.0f;
#line 1043 "WindowModule.cs"
    float e = 0.0f;
#line 1044 "WindowModule.cs"
#line 1044 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &(p);
#line 1044 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(e);
    mathblocks_window_two_product(high, divisor, csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 1045 "WindowModule.cs"
    float low = __fdiv_rn(__fadd_rn(__fsub_rn(__fsub_rn(h, p), e), l), divisor);
#line 1046 "WindowModule.cs"
    mathblocks_window_fast_two_sum(high, low, qh, ql);
}

#line 784 "WindowModule.cs"
__device__ void mathblocks_window_exact_add(long long* accumulator, float value, int shift, bool subtract)
#line 786 "WindowModule.cs"
{
#line 787 "WindowModule.cs"
    if (((value) == (0.0f)))
    {
#line 788 "WindowModule.cs"
        return;
    }
#line 789 "WindowModule.cs"
    int index = mathblocks_window_exact_add_to(accumulator, value, shift, subtract);
#line 790 "WindowModule.cs"
#line 790 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (accumulator)[56];
    if (((((long long)(index))) < (csharp2cuda_temp_0)))
    {
#line 791 "WindowModule.cs"
#line 791 "WindowModule.cs"
        long long* csharp2cuda_temp_1 = &((accumulator)[56]);
        (*(csharp2cuda_temp_1) = ((long long)(index)));
    }
#line 792 "WindowModule.cs"
#line 792 "WindowModule.cs"
    long long csharp2cuda_temp_2 = (accumulator)[57];
    if (((((long long)(csharp2cuda_i32_add(index, 1)))) > (csharp2cuda_temp_2)))
    {
#line 793 "WindowModule.cs"
#line 793 "WindowModule.cs"
        long long* csharp2cuda_temp_3 = &((accumulator)[57]);
        (*(csharp2cuda_temp_3) = ((long long)(csharp2cuda_i32_add(index, 1))));
    }
#line 794 "WindowModule.cs"
#line 794 "WindowModule.cs"
    long long* csharp2cuda_temp_4 = &((accumulator)[58]);
#line 794 "WindowModule.cs"
    long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
    (*(csharp2cuda_temp_4) = csharp2cuda_i64_add(csharp2cuda_temp_5, 1LL));
#line 795 "WindowModule.cs"
#line 795 "WindowModule.cs"
    long long csharp2cuda_temp_6 = (accumulator)[58];
    if (((csharp2cuda_temp_6) == (134217728LL)))
#line 796 "WindowModule.cs"
    {
#line 797 "WindowModule.cs"
#line 797 "WindowModule.cs"
        long long csharp2cuda_temp_7 = (accumulator)[56];
#line 797 "WindowModule.cs"
        long long csharp2cuda_temp_8 = (accumulator)[57];
        mathblocks_window_exact_carry(accumulator, csharp2cuda_i32_from_bits(csharp2cuda_temp_7), csharp2cuda_i32_from_bits(csharp2cuda_temp_8));
#line 798 "WindowModule.cs"
#line 798 "WindowModule.cs"
        long long* csharp2cuda_temp_9 = &((accumulator)[57]);
#line 798 "WindowModule.cs"
        long long csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
        (*(csharp2cuda_temp_9) = csharp2cuda_i64_add(csharp2cuda_temp_10, 1LL));
#line 799 "WindowModule.cs"
#line 799 "WindowModule.cs"
        long long* csharp2cuda_temp_11 = &((accumulator)[58]);
        (*(csharp2cuda_temp_11) = 0LL);
    }
}

#line 827 "WindowModule.cs"
__device__ void mathblocks_window_exact_add_square(long long* accumulator, float value, bool subtract)
#line 829 "WindowModule.cs"
{
#line 830 "WindowModule.cs"
    if (((value) == (0.0f)))
    {
#line 831 "WindowModule.cs"
        return;
    }
#line 832 "WindowModule.cs"
    float magnitude = fabsf(value);
#line 833 "WindowModule.cs"
    float scaled = value;
#line 834 "WindowModule.cs"
    int shift = 0;
#line 835 "WindowModule.cs"
    if (((magnitude) < (mathblocks_window_power_of_two(csharp2cuda_i32_neg(40)))))
#line 836 "WindowModule.cs"
    {
#line 837 "WindowModule.cs"
#line 837 "WindowModule.cs"
        float* csharp2cuda_temp_0 = &(scaled);
        (*(csharp2cuda_temp_0) = __fmul_rn(value, mathblocks_window_power_of_two(90)));
#line 838 "WindowModule.cs"
#line 838 "WindowModule.cs"
        int* csharp2cuda_temp_1 = &(shift);
        (*(csharp2cuda_temp_1) = csharp2cuda_i32_neg(180));
    }
    else
    {
#line 840 "WindowModule.cs"
        if (((magnitude) > (mathblocks_window_power_of_two(40))))
#line 841 "WindowModule.cs"
        {
#line 842 "WindowModule.cs"
#line 842 "WindowModule.cs"
            float* csharp2cuda_temp_2 = &(scaled);
            (*(csharp2cuda_temp_2) = __fmul_rn(value, mathblocks_window_power_of_two(csharp2cuda_i32_neg(70))));
#line 843 "WindowModule.cs"
#line 843 "WindowModule.cs"
            int* csharp2cuda_temp_3 = &(shift);
            (*(csharp2cuda_temp_3) = 140);
        }
    }
#line 845 "WindowModule.cs"
    float product = 0.0f;
#line 846 "WindowModule.cs"
    float error = 0.0f;
#line 847 "WindowModule.cs"
#line 847 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(product);
#line 847 "WindowModule.cs"
    float* csharp2cuda_temp_5 = &(error);
    mathblocks_window_two_product(scaled, scaled, csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 848 "WindowModule.cs"
    mathblocks_window_exact_add(accumulator, product, shift, subtract);
#line 849 "WindowModule.cs"
    mathblocks_window_exact_add(accumulator, error, shift, subtract);
}

#line 725 "WindowModule.cs"
__device__ int mathblocks_window_exact_add_to(long long* target, float value, int shift, bool subtract)
#line 727 "WindowModule.cs"
{
#line 728 "WindowModule.cs"
    int bits = __float_as_int(value);
#line 729 "WindowModule.cs"
    bool negative = ((((bits) < (0))) != (subtract));
#line 730 "WindowModule.cs"
    int biased = csharp2cuda_i32_and(csharp2cuda_i32_shr(bits, 23), 255);
#line 731 "WindowModule.cs"
    long long significand = ((long long)(csharp2cuda_i32_and(bits, 8388607)));
#line 732 "WindowModule.cs"
    int exponent;
#line 733 "WindowModule.cs"
    if (((biased) == (0)))
#line 734 "WindowModule.cs"
    {
#line 735 "WindowModule.cs"
#line 735 "WindowModule.cs"
        int* csharp2cuda_temp_0 = &(exponent);
        (*(csharp2cuda_temp_0) = csharp2cuda_i32_neg(149));
    }
    else
#line 738 "WindowModule.cs"
    {
#line 739 "WindowModule.cs"
#line 739 "WindowModule.cs"
        long long* csharp2cuda_temp_1 = &(significand);
#line 739 "WindowModule.cs"
        long long csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
        (*(csharp2cuda_temp_1) = csharp2cuda_i64_or(csharp2cuda_temp_2, csharp2cuda_i64_shl(1LL, 23)));
#line 740 "WindowModule.cs"
#line 740 "WindowModule.cs"
        int* csharp2cuda_temp_3 = &(exponent);
        (*(csharp2cuda_temp_3) = csharp2cuda_i32_sub(biased, 150));
    }
#line 742 "WindowModule.cs"
    int position = csharp2cuda_i32_add(csharp2cuda_i32_add(exponent, shift), 352);
#line 743 "WindowModule.cs"
    int index = csharp2cuda_i32_shr(position, 5);
#line 744 "WindowModule.cs"
    int offset = csharp2cuda_i32_and(position, 31);
#line 745 "WindowModule.cs"
    long long shifted = csharp2cuda_i64_shl(significand, offset);
#line 746 "WindowModule.cs"
    long long first = csharp2cuda_i64_and(shifted, 4294967295LL);
#line 747 "WindowModule.cs"
    long long second = csharp2cuda_i64_shr(shifted, 32);
#line 748 "WindowModule.cs"
    if (negative)
#line 749 "WindowModule.cs"
    {
#line 750 "WindowModule.cs"
#line 750 "WindowModule.cs"
        long long* csharp2cuda_temp_4 = &((target)[index]);
#line 750 "WindowModule.cs"
        long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
        (*(csharp2cuda_temp_4) = csharp2cuda_i64_sub(csharp2cuda_temp_5, first));
#line 751 "WindowModule.cs"
#line 751 "WindowModule.cs"
        long long* csharp2cuda_temp_6 = &((target)[csharp2cuda_i32_add(index, 1)]);
#line 751 "WindowModule.cs"
        long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
        (*(csharp2cuda_temp_6) = csharp2cuda_i64_sub(csharp2cuda_temp_7, second));
    }
    else
#line 754 "WindowModule.cs"
    {
#line 755 "WindowModule.cs"
#line 755 "WindowModule.cs"
        long long* csharp2cuda_temp_8 = &((target)[index]);
#line 755 "WindowModule.cs"
        long long csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
        (*(csharp2cuda_temp_8) = csharp2cuda_i64_add(csharp2cuda_temp_9, first));
#line 756 "WindowModule.cs"
#line 756 "WindowModule.cs"
        long long* csharp2cuda_temp_10 = &((target)[csharp2cuda_i32_add(index, 1)]);
#line 756 "WindowModule.cs"
        long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
        (*(csharp2cuda_temp_10) = csharp2cuda_i64_add(csharp2cuda_temp_11, second));
    }
#line 758 "WindowModule.cs"
    return index;
}

#line 888 "WindowModule.cs"
__device__ bool mathblocks_window_exact_any_below(const long long* value, int lowest, int position)
#line 890 "WindowModule.cs"
{
#line 891 "WindowModule.cs"
    int relative = csharp2cuda_i32_add(position, 352);
#line 892 "WindowModule.cs"
    int index = csharp2cuda_i32_shr(relative, 5);
#line 893 "WindowModule.cs"
    int offset = csharp2cuda_i32_and(relative, 31);
#line 894 "WindowModule.cs"
#line 894 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (value)[index];
    if (((csharp2cuda_i64_and(csharp2cuda_temp_0, csharp2cuda_i64_sub(csharp2cuda_i64_shl(1LL, offset), 1LL))) != (0LL)))
    {
#line 895 "WindowModule.cs"
        return true;
    }
#line 896 "WindowModule.cs"
    {
#line 896 "WindowModule.cs"
        int chunk = lowest;
        while (true)
        {
            if (!(((chunk) < (index))))
                break;
#line 897 "WindowModule.cs"
#line 897 "WindowModule.cs"
            long long csharp2cuda_temp_2 = (value)[chunk];
            if (((csharp2cuda_temp_2) != (0LL)))
            {
#line 898 "WindowModule.cs"
                return true;
            }
#line 896 "WindowModule.cs"
            int* csharp2cuda_temp_1 = &(chunk);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 899 "WindowModule.cs"
    return false;
}

#line 874 "WindowModule.cs"
__device__ long long mathblocks_window_exact_bits(const long long* value, int position, int count)
#line 876 "WindowModule.cs"
{
#line 877 "WindowModule.cs"
    int relative = csharp2cuda_i32_add(position, 352);
#line 878 "WindowModule.cs"
    int index = csharp2cuda_i32_shr(relative, 5);
#line 879 "WindowModule.cs"
    int offset = csharp2cuda_i32_and(relative, 31);
#line 880 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (value)[index];
#line 880 "WindowModule.cs"
    long long csharp2cuda_temp_1 = (value)[csharp2cuda_i32_add(index, 1)];
#line 880 "WindowModule.cs"
    unsigned long long word = ((((unsigned long long)(csharp2cuda_temp_0))) | (csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_temp_1)), 32)));
#line 881 "WindowModule.cs"
    unsigned long long result = csharp2cuda_u64_shr(word, offset);
#line 882 "WindowModule.cs"
    if (((offset) != (0)))
    {
#line 883 "WindowModule.cs"
#line 883 "WindowModule.cs"
        unsigned long long* csharp2cuda_temp_2 = &(result);
#line 883 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 883 "WindowModule.cs"
        long long csharp2cuda_temp_4 = (value)[csharp2cuda_i32_add(index, 2)];
        (*(csharp2cuda_temp_2) = ((csharp2cuda_temp_3) | (csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_temp_4)), csharp2cuda_i32_sub(64, offset)))));
    }
#line 884 "WindowModule.cs"
    return csharp2cuda_i64_from_bits(((result) & (((csharp2cuda_u64_shl(1ull, count)) - (1ull)))));
}

#line 763 "WindowModule.cs"
__device__ long long mathblocks_window_exact_carry(long long* target, int first, int last)
#line 765 "WindowModule.cs"
{
#line 766 "WindowModule.cs"
    long long carry = 0LL;
#line 767 "WindowModule.cs"
    {
#line 767 "WindowModule.cs"
        int index = first;
        while (true)
        {
            if (!(((index) <= (last))))
                break;
#line 768 "WindowModule.cs"
            {
#line 769 "WindowModule.cs"
                long long csharp2cuda_temp_1 = (target)[index];
#line 769 "WindowModule.cs"
                long long current = csharp2cuda_i64_add(csharp2cuda_temp_1, carry);
#line 770 "WindowModule.cs"
#line 770 "WindowModule.cs"
                long long* csharp2cuda_temp_2 = &(carry);
                (*(csharp2cuda_temp_2) = csharp2cuda_i64_shr(current, 32));
#line 771 "WindowModule.cs"
#line 771 "WindowModule.cs"
                long long* csharp2cuda_temp_3 = &((target)[index]);
                (*(csharp2cuda_temp_3) = csharp2cuda_i64_and(current, 4294967295LL));
            }
#line 767 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 773 "WindowModule.cs"
#line 773 "WindowModule.cs"
    long long* csharp2cuda_temp_4 = &((target)[csharp2cuda_i32_add(last, 1)]);
#line 773 "WindowModule.cs"
    long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
    (*(csharp2cuda_temp_4) = csharp2cuda_i64_add(csharp2cuda_temp_5, carry));
#line 774 "WindowModule.cs"
    return (target)[csharp2cuda_i32_add(last, 1)];
}

#line 714 "WindowModule.cs"
__device__ void mathblocks_window_exact_clear(long long* accumulator)
#line 716 "WindowModule.cs"
{
#line 717 "WindowModule.cs"
    {
#line 717 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (56))))
                break;
#line 718 "WindowModule.cs"
#line 718 "WindowModule.cs"
            long long* csharp2cuda_temp_1 = &((accumulator)[index]);
            (*(csharp2cuda_temp_1) = 0LL);
#line 717 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 719 "WindowModule.cs"
#line 719 "WindowModule.cs"
    long long* csharp2cuda_temp_2 = &((accumulator)[56]);
    (*(csharp2cuda_temp_2) = 28LL);
#line 720 "WindowModule.cs"
#line 720 "WindowModule.cs"
    long long* csharp2cuda_temp_3 = &((accumulator)[57]);
    (*(csharp2cuda_temp_3) = csharp2cuda_i64_neg(1LL));
#line 721 "WindowModule.cs"
#line 721 "WindowModule.cs"
    long long* csharp2cuda_temp_4 = &((accumulator)[58]);
    (*(csharp2cuda_temp_4) = 0LL);
}

#line 854 "WindowModule.cs"
__device__ int mathblocks_window_exact_load(long long* accumulator, bool* negative)
#line 856 "WindowModule.cs"
{
#line 857 "WindowModule.cs"
    long long* scratch = csharp2cuda_pointer_add(accumulator, 28);
#line 858 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (accumulator)[56];
#line 858 "WindowModule.cs"
    int lowest = csharp2cuda_i32_from_bits(csharp2cuda_temp_0);
#line 859 "WindowModule.cs"
    long long csharp2cuda_temp_1 = (accumulator)[57];
#line 859 "WindowModule.cs"
    int highest = csharp2cuda_i32_from_bits(csharp2cuda_temp_1);
#line 860 "WindowModule.cs"
    {
#line 860 "WindowModule.cs"
        int index = lowest;
        while (true)
        {
            if (!(((index) <= (highest))))
                break;
#line 861 "WindowModule.cs"
#line 861 "WindowModule.cs"
            long long* csharp2cuda_temp_3 = &((scratch)[index]);
#line 861 "WindowModule.cs"
            long long csharp2cuda_temp_4 = (accumulator)[index];
            (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 860 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
#line 862 "WindowModule.cs"
    {
#line 862 "WindowModule.cs"
        int index = csharp2cuda_i32_add(highest, 1);
        while (true)
        {
            if (!(((index) <= (csharp2cuda_i32_add(highest, 4)))))
                break;
#line 863 "WindowModule.cs"
#line 863 "WindowModule.cs"
            long long* csharp2cuda_temp_6 = &((scratch)[index]);
            (*(csharp2cuda_temp_6) = 0LL);
#line 862 "WindowModule.cs"
            int* csharp2cuda_temp_5 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
        }
    }
#line 864 "WindowModule.cs"
#line 864 "WindowModule.cs"
    bool* csharp2cuda_temp_7 = negative;
#line 864 "WindowModule.cs"
    long long csharp2cuda_temp_8 = mathblocks_window_exact_carry(scratch, lowest, highest);
    (*(csharp2cuda_temp_7) = ((csharp2cuda_temp_8) < (0LL)));
#line 865 "WindowModule.cs"
    if (*(negative))
#line 866 "WindowModule.cs"
    {
#line 867 "WindowModule.cs"
        mathblocks_window_exact_negate(scratch, lowest, csharp2cuda_i32_add(highest, 1));
#line 868 "WindowModule.cs"
        mathblocks_window_exact_carry(scratch, lowest, csharp2cuda_i32_add(highest, 1));
    }
#line 870 "WindowModule.cs"
    return csharp2cuda_i32_add(highest, 1);
}

#line 777 "WindowModule.cs"
__device__ void mathblocks_window_exact_negate(long long* target, int first, int last)
#line 779 "WindowModule.cs"
{
#line 780 "WindowModule.cs"
    {
#line 780 "WindowModule.cs"
        int index = first;
        while (true)
        {
            if (!(((index) <= (last))))
                break;
#line 781 "WindowModule.cs"
#line 781 "WindowModule.cs"
            long long* csharp2cuda_temp_1 = &((target)[index]);
#line 781 "WindowModule.cs"
            long long csharp2cuda_temp_2 = (target)[index];
            (*(csharp2cuda_temp_1) = csharp2cuda_i64_neg(csharp2cuda_temp_2));
#line 780 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 940 "WindowModule.cs"
__device__ void mathblocks_window_exact_read_pair(long long* accumulator, float* high, float* low, bool* zero)
#line 942 "WindowModule.cs"
{
#line 943 "WindowModule.cs"
#line 943 "WindowModule.cs"
    float* csharp2cuda_temp_0 = high;
    (*(csharp2cuda_temp_0) = 0.0f);
#line 944 "WindowModule.cs"
#line 944 "WindowModule.cs"
    float* csharp2cuda_temp_1 = low;
    (*(csharp2cuda_temp_1) = 0.0f);
#line 945 "WindowModule.cs"
#line 945 "WindowModule.cs"
    bool* csharp2cuda_temp_2 = zero;
    (*(csharp2cuda_temp_2) = true);
#line 946 "WindowModule.cs"
#line 946 "WindowModule.cs"
    long long csharp2cuda_temp_3 = (accumulator)[57];
    if (((csharp2cuda_temp_3) < (0LL)))
    {
#line 947 "WindowModule.cs"
        return;
    }
#line 948 "WindowModule.cs"
    long long* scratch = csharp2cuda_pointer_add(accumulator, 28);
#line 949 "WindowModule.cs"
    long long csharp2cuda_temp_4 = (accumulator)[56];
#line 949 "WindowModule.cs"
    int lowest = csharp2cuda_i32_from_bits(csharp2cuda_temp_4);
#line 950 "WindowModule.cs"
    bool negative = false;
#line 951 "WindowModule.cs"
    bool* csharp2cuda_temp_5 = &(negative);
#line 951 "WindowModule.cs"
    int top = mathblocks_window_exact_load(accumulator, csharp2cuda_temp_5);
#line 952 "WindowModule.cs"
    {
#line 952 "WindowModule.cs"
        int index = lowest;
        while (true)
        {
            if (!(((index) <= (top))))
                break;
#line 953 "WindowModule.cs"
#line 953 "WindowModule.cs"
            long long csharp2cuda_temp_7 = (scratch)[index];
            if (((csharp2cuda_temp_7) != (0LL)))
            {
#line 954 "WindowModule.cs"
#line 954 "WindowModule.cs"
                bool* csharp2cuda_temp_8 = zero;
                (*(csharp2cuda_temp_8) = false);
            }
#line 952 "WindowModule.cs"
            int* csharp2cuda_temp_6 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 955 "WindowModule.cs"
#line 955 "WindowModule.cs"
    float* csharp2cuda_temp_9 = high;
#line 955 "WindowModule.cs"
    float csharp2cuda_temp_10 = mathblocks_window_exact_round(scratch, lowest, top, false);
    (*(csharp2cuda_temp_9) = csharp2cuda_temp_10);
#line 956 "WindowModule.cs"
#line 956 "WindowModule.cs"
    float csharp2cuda_temp_11 = *(high);
    if ((!(isfinite(csharp2cuda_temp_11))))
#line 957 "WindowModule.cs"
    {
#line 958 "WindowModule.cs"
#line 958 "WindowModule.cs"
        float* csharp2cuda_temp_12 = high;
#line 958 "WindowModule.cs"
        float csharp2cuda_temp_13;
#line 958 "WindowModule.cs"
        if (negative)
        {
#line 958 "WindowModule.cs"
            float csharp2cuda_temp_14 = *(high);
#line 958 "WindowModule.cs"
            csharp2cuda_temp_13 = (-(csharp2cuda_temp_14));
        }
        else
        {
#line 958 "WindowModule.cs"
            csharp2cuda_temp_13 = *(high);
        }
        (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
#line 959 "WindowModule.cs"
        return;
    }
#line 961 "WindowModule.cs"
#line 961 "WindowModule.cs"
    float csharp2cuda_temp_15 = *(high);
    mathblocks_window_exact_add_to(scratch, csharp2cuda_temp_15, 0, true);
#line 962 "WindowModule.cs"
    long long csharp2cuda_temp_16 = mathblocks_window_exact_carry(scratch, lowest, top);
#line 962 "WindowModule.cs"
    bool rest_negative = ((csharp2cuda_temp_16) < (0LL));
#line 963 "WindowModule.cs"
    if (rest_negative)
#line 964 "WindowModule.cs"
    {
#line 965 "WindowModule.cs"
        mathblocks_window_exact_negate(scratch, lowest, csharp2cuda_i32_add(top, 1));
#line 966 "WindowModule.cs"
        mathblocks_window_exact_carry(scratch, lowest, csharp2cuda_i32_add(top, 1));
    }
#line 968 "WindowModule.cs"
#line 968 "WindowModule.cs"
    float* csharp2cuda_temp_17 = low;
#line 968 "WindowModule.cs"
    float csharp2cuda_temp_18 = mathblocks_window_exact_round(scratch, lowest, csharp2cuda_i32_add(top, 1), false);
    (*(csharp2cuda_temp_17) = csharp2cuda_temp_18);
#line 969 "WindowModule.cs"
    if (rest_negative)
    {
#line 970 "WindowModule.cs"
#line 970 "WindowModule.cs"
        float* csharp2cuda_temp_19 = low;
#line 970 "WindowModule.cs"
        float csharp2cuda_temp_20 = *(low);
        (*(csharp2cuda_temp_19) = (-(csharp2cuda_temp_20)));
    }
#line 971 "WindowModule.cs"
    if (negative)
#line 972 "WindowModule.cs"
    {
#line 973 "WindowModule.cs"
#line 973 "WindowModule.cs"
        float* csharp2cuda_temp_21 = high;
#line 973 "WindowModule.cs"
        float csharp2cuda_temp_22 = *(high);
        (*(csharp2cuda_temp_21) = (-(csharp2cuda_temp_22)));
#line 974 "WindowModule.cs"
#line 974 "WindowModule.cs"
        float* csharp2cuda_temp_23 = low;
#line 974 "WindowModule.cs"
        float csharp2cuda_temp_24 = *(low);
        (*(csharp2cuda_temp_23) = (-(csharp2cuda_temp_24)));
    }
}

#line 981 "WindowModule.cs"
__device__ float mathblocks_window_exact_read_quotient(long long* accumulator, int divisor)
#line 983 "WindowModule.cs"
{
#line 984 "WindowModule.cs"
#line 984 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (accumulator)[57];
    if (((csharp2cuda_temp_0) < (0LL)))
    {
#line 985 "WindowModule.cs"
        return 0.0f;
    }
#line 986 "WindowModule.cs"
    long long* scratch = csharp2cuda_pointer_add(accumulator, 28);
#line 987 "WindowModule.cs"
    long long csharp2cuda_temp_1 = (accumulator)[56];
#line 987 "WindowModule.cs"
    int lowest = csharp2cuda_i32_from_bits(csharp2cuda_temp_1);
#line 988 "WindowModule.cs"
    bool negative = false;
#line 989 "WindowModule.cs"
    bool* csharp2cuda_temp_2 = &(negative);
#line 989 "WindowModule.cs"
    int top = mathblocks_window_exact_load(accumulator, csharp2cuda_temp_2);
#line 990 "WindowModule.cs"
    int leading = top;
#line 991 "WindowModule.cs"
    while (true)
    {
#line 991 "WindowModule.cs"
        bool csharp2cuda_temp_3;
#line 991 "WindowModule.cs"
        if (((leading) > (lowest)))
        {
#line 991 "WindowModule.cs"
            long long csharp2cuda_temp_4 = (scratch)[leading];
#line 991 "WindowModule.cs"
            csharp2cuda_temp_3 = ((csharp2cuda_temp_4) == (0LL));
        }
        else
        {
#line 991 "WindowModule.cs"
            csharp2cuda_temp_3 = false;
        }
        if (!(csharp2cuda_temp_3))
            break;
#line 992 "WindowModule.cs"
#line 992 "WindowModule.cs"
        int* csharp2cuda_temp_5 = &(leading);
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
    }
#line 993 "WindowModule.cs"
    int csharp2cuda_temp_6;
#line 993 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(leading, 4)) < (lowest)))
    {
#line 993 "WindowModule.cs"
        csharp2cuda_temp_6 = csharp2cuda_i32_sub(leading, 4);
    }
    else
    {
#line 993 "WindowModule.cs"
        csharp2cuda_temp_6 = lowest;
    }
#line 993 "WindowModule.cs"
    int start = csharp2cuda_temp_6;
#line 994 "WindowModule.cs"
    if (((start) < (0)))
    {
#line 995 "WindowModule.cs"
#line 995 "WindowModule.cs"
        int* csharp2cuda_temp_7 = &(start);
        (*(csharp2cuda_temp_7) = 0);
    }
#line 996 "WindowModule.cs"
    long long remainder = 0LL;
#line 997 "WindowModule.cs"
    {
#line 997 "WindowModule.cs"
        int index = csharp2cuda_i32_add(top, 1);
        while (true)
        {
            if (!(((index) >= (start))))
                break;
#line 998 "WindowModule.cs"
            {
#line 999 "WindowModule.cs"
                long long csharp2cuda_temp_9 = (scratch)[index];
#line 999 "WindowModule.cs"
                long long current = csharp2cuda_i64_or(csharp2cuda_i64_shl(remainder, 32), csharp2cuda_temp_9);
#line 1000 "WindowModule.cs"
#line 1000 "WindowModule.cs"
                long long* csharp2cuda_temp_10 = &((scratch)[index]);
#line 1000 "WindowModule.cs"
                long long csharp2cuda_temp_11 = csharp2cuda_i64_div(current, ((long long)(divisor)));
                (*(csharp2cuda_temp_10) = csharp2cuda_temp_11);
#line 1001 "WindowModule.cs"
#line 1001 "WindowModule.cs"
                long long* csharp2cuda_temp_12 = &(remainder);
#line 1001 "WindowModule.cs"
                long long csharp2cuda_temp_13 = csharp2cuda_i64_rem(current, ((long long)(divisor)));
                (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
            }
#line 997 "WindowModule.cs"
            int* csharp2cuda_temp_8 = &(index);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_8));
        }
    }
#line 1003 "WindowModule.cs"
    float result = mathblocks_window_exact_round(scratch, start, csharp2cuda_i32_add(top, 1), ((remainder) != (0LL)));
#line 1004 "WindowModule.cs"
    {
#line 1004 "WindowModule.cs"
        int index = start;
        while (true)
        {
            if (!(((index) < (lowest))))
                break;
#line 1005 "WindowModule.cs"
#line 1005 "WindowModule.cs"
            long long* csharp2cuda_temp_15 = &((scratch)[index]);
            (*(csharp2cuda_temp_15) = 0LL);
#line 1004 "WindowModule.cs"
            int* csharp2cuda_temp_14 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
        }
    }
#line 1006 "WindowModule.cs"
#line 1006 "WindowModule.cs"
    float csharp2cuda_temp_16;
#line 1006 "WindowModule.cs"
    if (negative)
    {
#line 1006 "WindowModule.cs"
        csharp2cuda_temp_16 = (-(result));
    }
    else
    {
#line 1006 "WindowModule.cs"
        csharp2cuda_temp_16 = result;
    }
    return csharp2cuda_temp_16;
}

#line 904 "WindowModule.cs"
__device__ float mathblocks_window_exact_round(const long long* value, int lowest, int top, bool sticky)
#line 906 "WindowModule.cs"
{
#line 907 "WindowModule.cs"
    int chunk = top;
#line 908 "WindowModule.cs"
    while (true)
    {
#line 908 "WindowModule.cs"
        bool csharp2cuda_temp_0;
#line 908 "WindowModule.cs"
        if (((chunk) >= (lowest)))
        {
#line 908 "WindowModule.cs"
            long long csharp2cuda_temp_1 = (value)[chunk];
#line 908 "WindowModule.cs"
            csharp2cuda_temp_0 = ((csharp2cuda_temp_1) == (0LL));
        }
        else
        {
#line 908 "WindowModule.cs"
            csharp2cuda_temp_0 = false;
        }
        if (!(csharp2cuda_temp_0))
            break;
#line 909 "WindowModule.cs"
#line 909 "WindowModule.cs"
        int* csharp2cuda_temp_2 = &(chunk);
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_2));
    }
#line 910 "WindowModule.cs"
    if (((chunk) < (lowest)))
    {
#line 911 "WindowModule.cs"
        return 0.0f;
    }
#line 912 "WindowModule.cs"
    int bit = 31;
#line 913 "WindowModule.cs"
    while (true)
    {
#line 913 "WindowModule.cs"
        long long csharp2cuda_temp_3 = (value)[chunk];
        if (!(((csharp2cuda_i64_and(csharp2cuda_i64_shr(csharp2cuda_temp_3, bit), 1LL)) == (0LL))))
            break;
#line 914 "WindowModule.cs"
#line 914 "WindowModule.cs"
        int* csharp2cuda_temp_4 = &(bit);
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_4));
    }
#line 915 "WindowModule.cs"
    int most = csharp2cuda_i32_add(csharp2cuda_i32_add(csharp2cuda_i32_neg(352), csharp2cuda_i32_mul(32, chunk)), bit);
#line 916 "WindowModule.cs"
    int csharp2cuda_temp_5;
#line 916 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(most, 23)) < (csharp2cuda_i32_neg(149))))
    {
#line 916 "WindowModule.cs"
        csharp2cuda_temp_5 = csharp2cuda_i32_neg(149);
    }
    else
    {
#line 916 "WindowModule.cs"
        csharp2cuda_temp_5 = csharp2cuda_i32_sub(most, 23);
    }
#line 916 "WindowModule.cs"
    int least = csharp2cuda_temp_5;
#line 917 "WindowModule.cs"
    int count = csharp2cuda_i32_add(csharp2cuda_i32_sub(most, least), 1);
#line 918 "WindowModule.cs"
    long long csharp2cuda_temp_6;
#line 918 "WindowModule.cs"
    if (((count) > (0)))
    {
#line 918 "WindowModule.cs"
        csharp2cuda_temp_6 = mathblocks_window_exact_bits(value, least, count);
    }
    else
    {
#line 918 "WindowModule.cs"
        csharp2cuda_temp_6 = 0LL;
    }
#line 918 "WindowModule.cs"
    long long significand = csharp2cuda_temp_6;
#line 919 "WindowModule.cs"
    long long csharp2cuda_temp_7 = mathblocks_window_exact_bits(value, csharp2cuda_i32_sub(least, 1), 1);
#line 919 "WindowModule.cs"
    bool round = ((csharp2cuda_temp_7) != (0LL));
#line 920 "WindowModule.cs"
    bool csharp2cuda_temp_8;
#line 920 "WindowModule.cs"
    if (!(sticky))
    {
#line 920 "WindowModule.cs"
        csharp2cuda_temp_8 = mathblocks_window_exact_any_below(value, lowest, csharp2cuda_i32_sub(least, 1));
    }
    else
    {
#line 920 "WindowModule.cs"
        csharp2cuda_temp_8 = true;
    }
#line 920 "WindowModule.cs"
    bool below = csharp2cuda_temp_8;
#line 921 "WindowModule.cs"
#line 921 "WindowModule.cs"
    bool csharp2cuda_temp_9;
#line 921 "WindowModule.cs"
    if (round)
    {
#line 921 "WindowModule.cs"
        bool csharp2cuda_temp_10;
#line 921 "WindowModule.cs"
        if (!(below))
        {
#line 921 "WindowModule.cs"
            csharp2cuda_temp_10 = ((csharp2cuda_i64_and(significand, 1LL)) != (0LL));
        }
        else
        {
#line 921 "WindowModule.cs"
            csharp2cuda_temp_10 = true;
        }
#line 921 "WindowModule.cs"
        csharp2cuda_temp_9 = csharp2cuda_temp_10;
    }
    else
    {
#line 921 "WindowModule.cs"
        csharp2cuda_temp_9 = false;
    }
    if (csharp2cuda_temp_9)
    {
#line 922 "WindowModule.cs"
#line 922 "WindowModule.cs"
        long long* csharp2cuda_temp_11 = &(significand);
        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_11));
    }
#line 923 "WindowModule.cs"
    if (((significand) == (csharp2cuda_i64_shl(1LL, 24))))
#line 924 "WindowModule.cs"
    {
#line 925 "WindowModule.cs"
#line 925 "WindowModule.cs"
        long long* csharp2cuda_temp_12 = &(significand);
        (*(csharp2cuda_temp_12) = csharp2cuda_i64_shl(1LL, 23));
#line 926 "WindowModule.cs"
#line 926 "WindowModule.cs"
        int* csharp2cuda_temp_13 = &(least);
        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
    }
#line 928 "WindowModule.cs"
    if (((significand) >= (csharp2cuda_i64_shl(1LL, 23))))
#line 929 "WindowModule.cs"
    {
#line 930 "WindowModule.cs"
        int biased = csharp2cuda_i32_add(least, 150);
#line 931 "WindowModule.cs"
        if (((biased) >= (255)))
        {
#line 932 "WindowModule.cs"
            return __int_as_float(2139095040);
        }
#line 933 "WindowModule.cs"
        return __int_as_float(csharp2cuda_i32_or(csharp2cuda_i32_shl(biased, 23), csharp2cuda_i32_from_bits(csharp2cuda_i64_sub(significand, csharp2cuda_i64_shl(1LL, 23)))));
    }
#line 935 "WindowModule.cs"
    return __int_as_float(csharp2cuda_i32_from_bits(significand));
}

#line 1018 "WindowModule.cs"
__device__ void mathblocks_window_fast_two_sum(float a, float b, float* s, float* e)
#line 1020 "WindowModule.cs"
{
#line 1021 "WindowModule.cs"
#line 1021 "WindowModule.cs"
    float* csharp2cuda_temp_0 = s;
    (*(csharp2cuda_temp_0) = __fadd_rn(a, b));
#line 1022 "WindowModule.cs"
#line 1022 "WindowModule.cs"
    float* csharp2cuda_temp_1 = e;
#line 1022 "WindowModule.cs"
    float csharp2cuda_temp_2 = *(s);
    (*(csharp2cuda_temp_1) = __fsub_rn(b, __fsub_rn(csharp2cuda_temp_2, a)));
}

#line 308 "WindowModule.cs"
__device__ void mathblocks_window_heap_sift(float* values, int root, int end)
#line 310 "WindowModule.cs"
{
#line 311 "WindowModule.cs"
    int child = csharp2cuda_i32_add(csharp2cuda_i32_mul(2, root), 1);
#line 312 "WindowModule.cs"
    while (true)
    {
        if (!(((child) < (end))))
            break;
#line 313 "WindowModule.cs"
        {
#line 314 "WindowModule.cs"
#line 314 "WindowModule.cs"
            bool csharp2cuda_temp_0;
#line 314 "WindowModule.cs"
            if (((csharp2cuda_i32_add(child, 1)) < (end)))
            {
#line 314 "WindowModule.cs"
                float csharp2cuda_temp_1 = (values)[csharp2cuda_i32_add(child, 1)];
#line 314 "WindowModule.cs"
                float csharp2cuda_temp_2 = (values)[child];
#line 314 "WindowModule.cs"
                csharp2cuda_temp_0 = ((csharp2cuda_temp_1) > (csharp2cuda_temp_2));
            }
            else
            {
#line 314 "WindowModule.cs"
                csharp2cuda_temp_0 = false;
            }
            if (csharp2cuda_temp_0)
            {
#line 315 "WindowModule.cs"
#line 315 "WindowModule.cs"
                int* csharp2cuda_temp_3 = &(child);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
            }
#line 316 "WindowModule.cs"
#line 316 "WindowModule.cs"
            float csharp2cuda_temp_4 = (values)[child];
#line 316 "WindowModule.cs"
            float csharp2cuda_temp_5 = (values)[root];
            if ((!(((csharp2cuda_temp_4) > (csharp2cuda_temp_5)))))
            {
#line 317 "WindowModule.cs"
                break;
            }
#line 318 "WindowModule.cs"
            float moved = (values)[root];
#line 319 "WindowModule.cs"
#line 319 "WindowModule.cs"
            float* csharp2cuda_temp_6 = &((values)[root]);
#line 319 "WindowModule.cs"
            float csharp2cuda_temp_7 = (values)[child];
            (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 320 "WindowModule.cs"
#line 320 "WindowModule.cs"
            float* csharp2cuda_temp_8 = &((values)[child]);
            (*(csharp2cuda_temp_8) = moved);
#line 321 "WindowModule.cs"
#line 321 "WindowModule.cs"
            int* csharp2cuda_temp_9 = &(root);
            (*(csharp2cuda_temp_9) = child);
#line 322 "WindowModule.cs"
#line 322 "WindowModule.cs"
            int* csharp2cuda_temp_10 = &(child);
            (*(csharp2cuda_temp_10) = csharp2cuda_i32_add(csharp2cuda_i32_mul(2, root), 1));
        }
    }
}

#line 328 "WindowModule.cs"
__device__ void mathblocks_window_heap_sort(float* values, int count)
#line 330 "WindowModule.cs"
{
#line 331 "WindowModule.cs"
    {
#line 331 "WindowModule.cs"
        int csharp2cuda_temp_0 = csharp2cuda_i32_div(count, 2);
#line 331 "WindowModule.cs"
        int start = csharp2cuda_i32_sub(csharp2cuda_temp_0, 1);
        while (true)
        {
            if (!(((start) >= (0))))
                break;
#line 332 "WindowModule.cs"
            mathblocks_window_heap_sift(values, start, count);
#line 331 "WindowModule.cs"
            int* csharp2cuda_temp_1 = &(start);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_1));
        }
    }
#line 333 "WindowModule.cs"
    {
#line 333 "WindowModule.cs"
        int end = csharp2cuda_i32_sub(count, 1);
        while (true)
        {
            if (!(((end) > (0))))
                break;
#line 334 "WindowModule.cs"
            {
#line 335 "WindowModule.cs"
                float top = (values)[0];
#line 336 "WindowModule.cs"
#line 336 "WindowModule.cs"
                float* csharp2cuda_temp_3 = &((values)[0]);
#line 336 "WindowModule.cs"
                float csharp2cuda_temp_4 = (values)[end];
                (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 337 "WindowModule.cs"
#line 337 "WindowModule.cs"
                float* csharp2cuda_temp_5 = &((values)[end]);
                (*(csharp2cuda_temp_5) = top);
#line 338 "WindowModule.cs"
                mathblocks_window_heap_sift(values, 0, end);
            }
#line 333 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(end);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_2));
        }
    }
}

#line 1071 "WindowModule.cs"
__device__ bool mathblocks_window_in_range(float value, float largest)
#line 1073 "WindowModule.cs"
{
#line 1074 "WindowModule.cs"
#line 1074 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 1074 "WindowModule.cs"
    if (!(((value) == (0.0f))))
    {
#line 1075 "WindowModule.cs"
        bool csharp2cuda_temp_1;
#line 1075 "WindowModule.cs"
        if (((fabsf(value)) >= (mathblocks_window_power_of_two(csharp2cuda_i32_neg(101)))))
        {
#line 1075 "WindowModule.cs"
            csharp2cuda_temp_1 = ((fabsf(value)) <= (largest));
        }
        else
        {
#line 1075 "WindowModule.cs"
            csharp2cuda_temp_1 = false;
        }
#line 1074 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
    }
    else
    {
#line 1074 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
    return csharp2cuda_temp_0;
}

#line 1411 "WindowModule.cs"
__device__ int mathblocks_window_pair_series(
    const float* values,
    int count,
    float* kept,
    int capacity)
#line 1417 "WindowModule.cs"
{
#line 1418 "WindowModule.cs"
    if (((capacity) >= (2)))
#line 1419 "WindowModule.cs"
    {
#line 1420 "WindowModule.cs"
#line 1420 "WindowModule.cs"
        float* csharp2cuda_temp_0 = &((kept)[0]);
        (*(csharp2cuda_temp_0) = mathblocks_compensated_sum(values, count));
#line 1421 "WindowModule.cs"
#line 1421 "WindowModule.cs"
        float* csharp2cuda_temp_1 = &((kept)[1]);
        (*(csharp2cuda_temp_1) = mathblocks_statistics_population_variance(values, count));
    }
#line 1423 "WindowModule.cs"
    return 2;
}

#line 1444 "WindowModule.cs"
__device__ void mathblocks_window_pair_values(
    const float* a,
    const float* b,
    int count,
    const float* a_kept,
    const float* b_kept,
    int capacity,
    float* values)
#line 1453 "WindowModule.cs"
{
#line 1454 "WindowModule.cs"
#line 1454 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 1454 "WindowModule.cs"
    if (!(((capacity) < (2))))
    {
#line 1454 "WindowModule.cs"
        csharp2cuda_temp_0 = ((count) < (1));
    }
    else
    {
#line 1454 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
#line 1455 "WindowModule.cs"
    {
#line 1456 "WindowModule.cs"
        {
#line 1456 "WindowModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (12))))
                    break;
#line 1457 "WindowModule.cs"
#line 1457 "WindowModule.cs"
                float* csharp2cuda_temp_2 = &((values)[index]);
                (*(csharp2cuda_temp_2) = mathblocks_quiet_nan());
#line 1456 "WindowModule.cs"
                int* csharp2cuda_temp_1 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
            }
        }
#line 1458 "WindowModule.cs"
        return;
    }
#line 1460 "WindowModule.cs"
    float a_sum = (a_kept)[0];
#line 1461 "WindowModule.cs"
    float a_variance = (a_kept)[1];
#line 1462 "WindowModule.cs"
    float b_sum = (b_kept)[0];
#line 1463 "WindowModule.cs"
    float b_variance = (b_kept)[1];
#line 1464 "WindowModule.cs"
    float a_mean = __fdiv_rn(a_sum, ((float)(count)));
#line 1465 "WindowModule.cs"
    float b_mean = __fdiv_rn(b_sum, ((float)(count)));
#line 1467 "WindowModule.cs"
    float centred = 0.0f;
#line 1468 "WindowModule.cs"
    float sum = 0.0f;
#line 1469 "WindowModule.cs"
    float correction = 0.0f;
#line 1470 "WindowModule.cs"
    {
#line 1470 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 1471 "WindowModule.cs"
            {
#line 1472 "WindowModule.cs"
#line 1472 "WindowModule.cs"
                float* csharp2cuda_temp_4 = &(centred);
#line 1472 "WindowModule.cs"
                float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 1472 "WindowModule.cs"
                float csharp2cuda_temp_6 = (a)[index];
#line 1472 "WindowModule.cs"
                float csharp2cuda_temp_7 = (b)[index];
                (*(csharp2cuda_temp_4) = __fadd_rn(csharp2cuda_temp_5, __fmul_rn(__fsub_rn(csharp2cuda_temp_6, a_mean), __fsub_rn(csharp2cuda_temp_7, b_mean))));
#line 1473 "WindowModule.cs"
                float csharp2cuda_temp_8 = (a)[index];
#line 1473 "WindowModule.cs"
                float csharp2cuda_temp_9 = (b)[index];
#line 1473 "WindowModule.cs"
                float product = __fmul_rn(csharp2cuda_temp_8, csharp2cuda_temp_9);
#line 1474 "WindowModule.cs"
                float next = __fadd_rn(sum, product);
#line 1475 "WindowModule.cs"
#line 1475 "WindowModule.cs"
                float* csharp2cuda_temp_10 = &(correction);
#line 1475 "WindowModule.cs"
                float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 1475 "WindowModule.cs"
                float csharp2cuda_temp_12;
#line 1475 "WindowModule.cs"
                if (((fabsf(sum)) >= (fabsf(product))))
                {
#line 1475 "WindowModule.cs"
                    csharp2cuda_temp_12 = __fadd_rn(__fsub_rn(sum, next), product);
                }
                else
                {
#line 1475 "WindowModule.cs"
                    csharp2cuda_temp_12 = __fadd_rn(__fsub_rn(product, next), sum);
                }
                (*(csharp2cuda_temp_10) = __fadd_rn(csharp2cuda_temp_11, csharp2cuda_temp_12));
#line 1478 "WindowModule.cs"
#line 1478 "WindowModule.cs"
                float* csharp2cuda_temp_13 = &(sum);
                (*(csharp2cuda_temp_13) = next);
            }
#line 1470 "WindowModule.cs"
            int* csharp2cuda_temp_3 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
        }
    }
#line 1480 "WindowModule.cs"
    float covariance = __fdiv_rn(centred, ((float)(count)));
#line 1481 "WindowModule.cs"
    float product_sum = __fadd_rn(sum, correction);
#line 1482 "WindowModule.cs"
    float a_weighted_mean = __fdiv_rn(product_sum, b_sum);
#line 1483 "WindowModule.cs"
    float b_weighted_mean = __fdiv_rn(product_sum, a_sum);
#line 1485 "WindowModule.cs"
    float a_numerator = 0.0f;
#line 1486 "WindowModule.cs"
    float b_numerator = 0.0f;
#line 1487 "WindowModule.cs"
    {
#line 1487 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 1488 "WindowModule.cs"
            {
#line 1489 "WindowModule.cs"
                float csharp2cuda_temp_15 = (a)[index];
#line 1489 "WindowModule.cs"
                float a_difference = __fsub_rn(csharp2cuda_temp_15, a_weighted_mean);
#line 1490 "WindowModule.cs"
                float csharp2cuda_temp_16 = (b)[index];
#line 1490 "WindowModule.cs"
                float b_difference = __fsub_rn(csharp2cuda_temp_16, b_weighted_mean);
#line 1491 "WindowModule.cs"
#line 1491 "WindowModule.cs"
                float* csharp2cuda_temp_17 = &(a_numerator);
#line 1491 "WindowModule.cs"
                float csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
#line 1491 "WindowModule.cs"
                float csharp2cuda_temp_19 = (b)[index];
                (*(csharp2cuda_temp_17) = __fadd_rn(csharp2cuda_temp_18, __fmul_rn(__fmul_rn(csharp2cuda_temp_19, a_difference), a_difference)));
#line 1492 "WindowModule.cs"
#line 1492 "WindowModule.cs"
                float* csharp2cuda_temp_20 = &(b_numerator);
#line 1492 "WindowModule.cs"
                float csharp2cuda_temp_21 = *(csharp2cuda_temp_20);
#line 1492 "WindowModule.cs"
                float csharp2cuda_temp_22 = (a)[index];
                (*(csharp2cuda_temp_20) = __fadd_rn(csharp2cuda_temp_21, __fmul_rn(__fmul_rn(csharp2cuda_temp_22, b_difference), b_difference)));
            }
#line 1487 "WindowModule.cs"
            int* csharp2cuda_temp_14 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
        }
    }
#line 1494 "WindowModule.cs"
    float correlation = mathblocks_statistics_correlation_value(covariance, a_variance, b_variance);
#line 1495 "WindowModule.cs"
    float a_slope = mathblocks_statistics_quotient_by_variance(covariance, a_variance);
#line 1496 "WindowModule.cs"
    float b_slope = mathblocks_statistics_quotient_by_variance(covariance, b_variance);
#line 1497 "WindowModule.cs"
#line 1497 "WindowModule.cs"
    float* csharp2cuda_temp_23 = &((values)[0]);
    (*(csharp2cuda_temp_23) = correlation);
#line 1498 "WindowModule.cs"
#line 1498 "WindowModule.cs"
    float* csharp2cuda_temp_24 = &((values)[1]);
    (*(csharp2cuda_temp_24) = __fmul_rn(correlation, correlation));
#line 1499 "WindowModule.cs"
#line 1499 "WindowModule.cs"
    float* csharp2cuda_temp_25 = &((values)[2]);
    (*(csharp2cuda_temp_25) = covariance);
#line 1500 "WindowModule.cs"
#line 1500 "WindowModule.cs"
    float* csharp2cuda_temp_26 = &((values)[3]);
#line 1500 "WindowModule.cs"
    float csharp2cuda_temp_27 = __fdiv_rn(__fmul_rn(covariance, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
    (*(csharp2cuda_temp_26) = csharp2cuda_temp_27);
#line 1501 "WindowModule.cs"
#line 1501 "WindowModule.cs"
    float* csharp2cuda_temp_28 = &((values)[4]);
    (*(csharp2cuda_temp_28) = a_slope);
#line 1502 "WindowModule.cs"
#line 1502 "WindowModule.cs"
    float* csharp2cuda_temp_29 = &((values)[5]);
    (*(csharp2cuda_temp_29) = __fsub_rn(b_mean, __fmul_rn(a_slope, a_mean)));
#line 1503 "WindowModule.cs"
#line 1503 "WindowModule.cs"
    float* csharp2cuda_temp_30 = &((values)[6]);
    (*(csharp2cuda_temp_30) = a_weighted_mean);
#line 1504 "WindowModule.cs"
#line 1504 "WindowModule.cs"
    float* csharp2cuda_temp_31 = &((values)[7]);
#line 1504 "WindowModule.cs"
    float csharp2cuda_temp_32 = __fdiv_rn(a_numerator, b_sum);
    (*(csharp2cuda_temp_31) = csharp2cuda_temp_32);
#line 1505 "WindowModule.cs"
#line 1505 "WindowModule.cs"
    float* csharp2cuda_temp_33 = &((values)[8]);
    (*(csharp2cuda_temp_33) = b_slope);
#line 1506 "WindowModule.cs"
#line 1506 "WindowModule.cs"
    float* csharp2cuda_temp_34 = &((values)[9]);
    (*(csharp2cuda_temp_34) = __fsub_rn(a_mean, __fmul_rn(b_slope, b_mean)));
#line 1507 "WindowModule.cs"
#line 1507 "WindowModule.cs"
    float* csharp2cuda_temp_35 = &((values)[10]);
    (*(csharp2cuda_temp_35) = b_weighted_mean);
#line 1508 "WindowModule.cs"
#line 1508 "WindowModule.cs"
    float* csharp2cuda_temp_36 = &((values)[11]);
#line 1508 "WindowModule.cs"
    float csharp2cuda_temp_37 = __fdiv_rn(b_numerator, a_sum);
    (*(csharp2cuda_temp_36) = csharp2cuda_temp_37);
#line 1509 "WindowModule.cs"
    {
#line 1509 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (12))))
                break;
#line 1510 "WindowModule.cs"
#line 1510 "WindowModule.cs"
            float csharp2cuda_temp_39 = (values)[index];
            if ((!(isfinite(csharp2cuda_temp_39))))
            {
#line 1511 "WindowModule.cs"
#line 1511 "WindowModule.cs"
                float* csharp2cuda_temp_40 = &((values)[index]);
                (*(csharp2cuda_temp_40) = mathblocks_quiet_nan());
            }
#line 1509 "WindowModule.cs"
            int* csharp2cuda_temp_38 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
        }
    }
}

#line 708 "WindowModule.cs"
__device__ float mathblocks_window_power_of_two(int exponent)
#line 710 "WindowModule.cs"
{
#line 711 "WindowModule.cs"
    return __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_add(exponent, 127), 23));
}

#line 1251 "WindowModule.cs"
__device__ void mathblocks_window_publish(MathBlockSlot* output, bool valid, int count, int thread)
#line 1253 "WindowModule.cs"
{
#line 1254 "WindowModule.cs"
    if (((thread) != (0)))
    {
#line 1255 "WindowModule.cs"
        return;
    }
#line 1256 "WindowModule.cs"
#line 1256 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &((output)->scalar_value);
    (*(csharp2cuda_temp_0) = 0.0f);
#line 1257 "WindowModule.cs"
#line 1257 "WindowModule.cs"
    int* csharp2cuda_temp_1 = &((output)->boolean_value);
    (*(csharp2cuda_temp_1) = 0);
#line 1258 "WindowModule.cs"
#line 1258 "WindowModule.cs"
    int* csharp2cuda_temp_2 = &((output)->rows);
#line 1258 "WindowModule.cs"
    int csharp2cuda_temp_3;
#line 1258 "WindowModule.cs"
    if (valid)
    {
#line 1258 "WindowModule.cs"
        csharp2cuda_temp_3 = count;
    }
    else
    {
#line 1258 "WindowModule.cs"
        csharp2cuda_temp_3 = 0;
    }
    (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 1259 "WindowModule.cs"
#line 1259 "WindowModule.cs"
    int* csharp2cuda_temp_4 = &((output)->count);
#line 1259 "WindowModule.cs"
    int csharp2cuda_temp_5;
#line 1259 "WindowModule.cs"
    if (valid)
    {
#line 1259 "WindowModule.cs"
        csharp2cuda_temp_5 = count;
    }
    else
    {
#line 1259 "WindowModule.cs"
        csharp2cuda_temp_5 = 0;
    }
    (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 1260 "WindowModule.cs"
#line 1260 "WindowModule.cs"
    int* csharp2cuda_temp_6 = &((output)->valid);
    (*(csharp2cuda_temp_6) = valid);
}

#line 376 "WindowModule.cs"
__device__ void mathblocks_window_ranks(
    const float* a,
    const float* b,
    int count,
    float* scratch)
#line 382 "WindowModule.cs"
{
#line 383 "WindowModule.cs"
    float* left = scratch;
#line 384 "WindowModule.cs"
    float* right = csharp2cuda_pointer_add(scratch, count);
#line 385 "WindowModule.cs"
    bool fast = ((count) <= (4095));
#line 386 "WindowModule.cs"
    {
#line 386 "WindowModule.cs"
        int index = 0;
        while (true)
        {
#line 386 "WindowModule.cs"
            bool csharp2cuda_temp_1;
#line 386 "WindowModule.cs"
            if (fast)
            {
#line 386 "WindowModule.cs"
                csharp2cuda_temp_1 = ((index) < (count));
            }
            else
            {
#line 386 "WindowModule.cs"
                csharp2cuda_temp_1 = false;
            }
            if (!(csharp2cuda_temp_1))
                break;
#line 387 "WindowModule.cs"
#line 387 "WindowModule.cs"
            float csharp2cuda_temp_2 = (a)[index];
#line 387 "WindowModule.cs"
            bool csharp2cuda_temp_3;
#line 387 "WindowModule.cs"
            if (!(isnan(csharp2cuda_temp_2)))
            {
#line 387 "WindowModule.cs"
                float csharp2cuda_temp_4 = (b)[index];
#line 387 "WindowModule.cs"
                csharp2cuda_temp_3 = isnan(csharp2cuda_temp_4);
            }
            else
            {
#line 387 "WindowModule.cs"
                csharp2cuda_temp_3 = true;
            }
            if (csharp2cuda_temp_3)
            {
#line 388 "WindowModule.cs"
#line 388 "WindowModule.cs"
                bool* csharp2cuda_temp_5 = &(fast);
                (*(csharp2cuda_temp_5) = false);
            }
#line 386 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 389 "WindowModule.cs"
    if ((!(fast)))
#line 390 "WindowModule.cs"
    {
#line 391 "WindowModule.cs"
        mathblocks_statistics_rank(a, count, left);
#line 392 "WindowModule.cs"
        mathblocks_statistics_rank(b, count, right);
#line 393 "WindowModule.cs"
        return;
    }
#line 395 "WindowModule.cs"
    {
#line 395 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 396 "WindowModule.cs"
#line 396 "WindowModule.cs"
            float* csharp2cuda_temp_7 = &((right)[index]);
#line 396 "WindowModule.cs"
            float csharp2cuda_temp_8 = (a)[index];
            (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 395 "WindowModule.cs"
            int* csharp2cuda_temp_6 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 397 "WindowModule.cs"
    mathblocks_window_heap_sort(right, count);
#line 403 "WindowModule.cs"
    {
#line 403 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 404 "WindowModule.cs"
            {
#line 405 "WindowModule.cs"
                float csharp2cuda_temp_10 = (a)[index];
#line 405 "WindowModule.cs"
                float csharp2cuda_temp_11 = mathblocks_window_sorted_rank(right, count, csharp2cuda_temp_10);
#line 405 "WindowModule.cs"
                int twice = csharp2cuda_f64_to_i32(__fmul_rn(csharp2cuda_temp_11, 2.0f));
#line 406 "WindowModule.cs"
#line 406 "WindowModule.cs"
                float* csharp2cuda_temp_12 = &((left)[index]);
                (*(csharp2cuda_temp_12) = __int_as_float(csharp2cuda_i32_shl(twice, 16)));
            }
#line 403 "WindowModule.cs"
            int* csharp2cuda_temp_9 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
        }
    }
#line 408 "WindowModule.cs"
    {
#line 408 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 409 "WindowModule.cs"
#line 409 "WindowModule.cs"
            float* csharp2cuda_temp_14 = &((right)[index]);
#line 409 "WindowModule.cs"
            float csharp2cuda_temp_15 = (b)[index];
            (*(csharp2cuda_temp_14) = csharp2cuda_temp_15);
#line 408 "WindowModule.cs"
            int* csharp2cuda_temp_13 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
        }
    }
#line 410 "WindowModule.cs"
    mathblocks_window_heap_sort(right, count);
#line 411 "WindowModule.cs"
    {
#line 411 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 412 "WindowModule.cs"
            {
#line 413 "WindowModule.cs"
                float csharp2cuda_temp_17 = (b)[index];
#line 413 "WindowModule.cs"
                float csharp2cuda_temp_18 = mathblocks_window_sorted_rank(right, count, csharp2cuda_temp_17);
#line 413 "WindowModule.cs"
                int twice = csharp2cuda_f64_to_i32(__fmul_rn(csharp2cuda_temp_18, 2.0f));
#line 414 "WindowModule.cs"
#line 414 "WindowModule.cs"
                float* csharp2cuda_temp_19 = &((left)[index]);
#line 414 "WindowModule.cs"
                float csharp2cuda_temp_20 = (left)[index];
                (*(csharp2cuda_temp_19) = __int_as_float(csharp2cuda_i32_or(__float_as_int(csharp2cuda_temp_20), twice)));
            }
#line 411 "WindowModule.cs"
            int* csharp2cuda_temp_16 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
        }
    }
#line 416 "WindowModule.cs"
    {
#line 416 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 417 "WindowModule.cs"
            {
#line 418 "WindowModule.cs"
                float csharp2cuda_temp_22 = (left)[index];
#line 418 "WindowModule.cs"
                int packed = __float_as_int(csharp2cuda_temp_22);
#line 419 "WindowModule.cs"
#line 419 "WindowModule.cs"
                float* csharp2cuda_temp_23 = &((right)[index]);
                (*(csharp2cuda_temp_23) = __fmul_rn(((float)(csharp2cuda_i32_and(packed, 65535))), 0.5f));
#line 420 "WindowModule.cs"
#line 420 "WindowModule.cs"
                float* csharp2cuda_temp_24 = &((left)[index]);
                (*(csharp2cuda_temp_24) = __fmul_rn(((float)(csharp2cuda_i32_and(csharp2cuda_i32_shr(packed, 16), 65535))), 0.5f));
            }
#line 416 "WindowModule.cs"
            int* csharp2cuda_temp_21 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
        }
    }
}

#line 1266 "WindowModule.cs"
__device__ void mathblocks_window_run(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int thread,
    int threads,
    int scratch_capacity)
#line 1275 "WindowModule.cs"
{
#line 1276 "WindowModule.cs"
    int source = csharp2cuda_i32_div(opcode, 2);
#line 1277 "WindowModule.cs"
    int csharp2cuda_temp_0 = csharp2cuda_i32_rem(opcode, 2);
#line 1277 "WindowModule.cs"
    bool sibling = ((csharp2cuda_temp_0) != (0));
#line 1278 "WindowModule.cs"
    int arity = mathblocks_window_source_arity(source);
#line 1279 "WindowModule.cs"
    int series = mathblocks_window_series_count(source);
#line 1280 "WindowModule.cs"
    bool csharp2cuda_temp_1;
#line 1280 "WindowModule.cs"
    if (((opcode) >= (0)))
    {
#line 1280 "WindowModule.cs"
        csharp2cuda_temp_1 = ((source) < (59));
    }
    else
    {
#line 1280 "WindowModule.cs"
        csharp2cuda_temp_1 = false;
    }
#line 1280 "WindowModule.cs"
    bool csharp2cuda_temp_2;
#line 1280 "WindowModule.cs"
    if (csharp2cuda_temp_1)
    {
#line 1280 "WindowModule.cs"
        int csharp2cuda_temp_3;
#line 1280 "WindowModule.cs"
        if (sibling)
        {
#line 1280 "WindowModule.cs"
            csharp2cuda_temp_3 = 1;
        }
        else
        {
#line 1280 "WindowModule.cs"
            csharp2cuda_temp_3 = 2;
        }
#line 1280 "WindowModule.cs"
        csharp2cuda_temp_2 = ((input_count) == (csharp2cuda_i32_add(arity, csharp2cuda_temp_3)));
    }
    else
    {
#line 1280 "WindowModule.cs"
        csharp2cuda_temp_2 = false;
    }
#line 1280 "WindowModule.cs"
    bool valid = csharp2cuda_temp_2;
#line 1281 "WindowModule.cs"
    {
#line 1281 "WindowModule.cs"
        int index = 0;
        while (true)
        {
#line 1281 "WindowModule.cs"
            bool csharp2cuda_temp_5;
#line 1281 "WindowModule.cs"
            if (valid)
            {
#line 1281 "WindowModule.cs"
                csharp2cuda_temp_5 = ((index) < (input_count));
            }
            else
            {
#line 1281 "WindowModule.cs"
                csharp2cuda_temp_5 = false;
            }
            if (!(csharp2cuda_temp_5))
                break;
#line 1282 "WindowModule.cs"
#line 1282 "WindowModule.cs"
            MathBlockSlot* csharp2cuda_temp_6 = (inputs)[index];
#line 1282 "WindowModule.cs"
            bool csharp2cuda_temp_7;
#line 1282 "WindowModule.cs"
            if (!(((((void*)(csharp2cuda_temp_6))) == (((void*)(nullptr))))))
            {
#line 1282 "WindowModule.cs"
                MathBlockSlot* csharp2cuda_temp_8 = (inputs)[index];
#line 1282 "WindowModule.cs"
                bool csharp2cuda_temp_9 = (csharp2cuda_temp_8)->valid;
#line 1282 "WindowModule.cs"
                csharp2cuda_temp_7 = (!(csharp2cuda_temp_9));
            }
            else
            {
#line 1282 "WindowModule.cs"
                csharp2cuda_temp_7 = true;
            }
            if (csharp2cuda_temp_7)
            {
#line 1283 "WindowModule.cs"
#line 1283 "WindowModule.cs"
                bool* csharp2cuda_temp_10 = &(valid);
                (*(csharp2cuda_temp_10) = false);
            }
#line 1281 "WindowModule.cs"
            int* csharp2cuda_temp_4 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
        }
    }
#line 1284 "WindowModule.cs"
    if ((!(valid)))
#line 1285 "WindowModule.cs"
    {
#line 1286 "WindowModule.cs"
        mathblocks_window_publish(output, false, 0, thread);
#line 1287 "WindowModule.cs"
        return;
    }
#line 1290 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_11;
#line 1290 "WindowModule.cs"
    if (((input_count) > (0)))
    {
#line 1290 "WindowModule.cs"
        csharp2cuda_temp_11 = (inputs)[0];
    }
    else
    {
#line 1290 "WindowModule.cs"
        csharp2cuda_temp_11 = ((MathBlockSlot*)(nullptr));
    }
#line 1290 "WindowModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_11;
#line 1291 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_12;
#line 1291 "WindowModule.cs"
    if (((series) > (1)))
    {
#line 1291 "WindowModule.cs"
        csharp2cuda_temp_12 = (inputs)[1];
    }
    else
    {
#line 1291 "WindowModule.cs"
        csharp2cuda_temp_12 = ((MathBlockSlot*)(nullptr));
    }
#line 1291 "WindowModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_12;
#line 1292 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_13;
#line 1292 "WindowModule.cs"
    if (((arity) > (series)))
    {
#line 1292 "WindowModule.cs"
        csharp2cuda_temp_13 = (inputs)[series];
    }
    else
    {
#line 1292 "WindowModule.cs"
        csharp2cuda_temp_13 = ((MathBlockSlot*)(nullptr));
    }
#line 1292 "WindowModule.cs"
    const MathBlockSlot* first_parameter = csharp2cuda_temp_13;
#line 1293 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_14;
#line 1293 "WindowModule.cs"
    if (((arity) > (csharp2cuda_i32_add(series, 1))))
    {
#line 1293 "WindowModule.cs"
        csharp2cuda_temp_14 = (inputs)[csharp2cuda_i32_add(series, 1)];
    }
    else
    {
#line 1293 "WindowModule.cs"
        csharp2cuda_temp_14 = ((MathBlockSlot*)(nullptr));
    }
#line 1293 "WindowModule.cs"
    const MathBlockSlot* second_parameter = csharp2cuda_temp_14;
#line 1294 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_15 = (inputs)[arity];
#line 1294 "WindowModule.cs"
    const MathBlockSlot* width_input = csharp2cuda_temp_15;
#line 1295 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_16;
#line 1295 "WindowModule.cs"
    if (sibling)
    {
#line 1295 "WindowModule.cs"
        csharp2cuda_temp_16 = ((MathBlockSlot*)(nullptr));
    }
    else
    {
#line 1295 "WindowModule.cs"
        csharp2cuda_temp_16 = (inputs)[csharp2cuda_i32_add(arity, 1)];
    }
#line 1295 "WindowModule.cs"
    const MathBlockSlot* fill_input = csharp2cuda_temp_16;
#line 1296 "WindowModule.cs"
    int count = (first)->count;
#line 1297 "WindowModule.cs"
    int width = 0;
#line 1298 "WindowModule.cs"
#line 1298 "WindowModule.cs"
    bool csharp2cuda_temp_17;
#line 1298 "WindowModule.cs"
    if (((((void*)(second))) != (((void*)(nullptr)))))
    {
#line 1298 "WindowModule.cs"
        int csharp2cuda_temp_18 = (second)->count;
#line 1298 "WindowModule.cs"
        csharp2cuda_temp_17 = ((csharp2cuda_temp_18) != (count));
    }
    else
    {
#line 1298 "WindowModule.cs"
        csharp2cuda_temp_17 = false;
    }
    if (csharp2cuda_temp_17)
    {
#line 1299 "WindowModule.cs"
#line 1299 "WindowModule.cs"
        bool* csharp2cuda_temp_19 = &(valid);
        (*(csharp2cuda_temp_19) = false);
    }
#line 1300 "WindowModule.cs"
#line 1300 "WindowModule.cs"
    float csharp2cuda_temp_20 = (width_input)->scalar_value;
#line 1300 "WindowModule.cs"
    int* csharp2cuda_temp_21 = &(width);
#line 1300 "WindowModule.cs"
    bool csharp2cuda_temp_22 = mathblocks_sequence_positive_integer(csharp2cuda_temp_20, csharp2cuda_temp_21);
#line 1300 "WindowModule.cs"
    bool csharp2cuda_temp_23;
#line 1300 "WindowModule.cs"
    if (!((!(csharp2cuda_temp_22))))
    {
#line 1300 "WindowModule.cs"
        csharp2cuda_temp_23 = ((width) > (count));
    }
    else
    {
#line 1300 "WindowModule.cs"
        csharp2cuda_temp_23 = true;
    }
    if (csharp2cuda_temp_23)
    {
#line 1301 "WindowModule.cs"
#line 1301 "WindowModule.cs"
        bool* csharp2cuda_temp_24 = &(valid);
        (*(csharp2cuda_temp_24) = false);
    }
#line 1302 "WindowModule.cs"
#line 1302 "WindowModule.cs"
    bool csharp2cuda_temp_25 = mathblocks_result_fits(output, ((long long)(count)));
    if ((!(csharp2cuda_temp_25)))
    {
#line 1303 "WindowModule.cs"
#line 1303 "WindowModule.cs"
        bool* csharp2cuda_temp_26 = &(valid);
        (*(csharp2cuda_temp_26) = false);
    }
#line 1304 "WindowModule.cs"
    long long csharp2cuda_temp_27;
#line 1304 "WindowModule.cs"
    if (valid)
    {
#line 1304 "WindowModule.cs"
        csharp2cuda_temp_27 = mathblocks_window_scratch_count(source, width);
    }
    else
    {
#line 1304 "WindowModule.cs"
        csharp2cuda_temp_27 = ((long long)(0));
    }
#line 1304 "WindowModule.cs"
    long long required = csharp2cuda_temp_27;
#line 1305 "WindowModule.cs"
    long long csharp2cuda_temp_28;
#line 1305 "WindowModule.cs"
    if (((scratch_capacity) < (0)))
    {
#line 1305 "WindowModule.cs"
        csharp2cuda_temp_28 = required;
    }
    else
    {
#line 1305 "WindowModule.cs"
        csharp2cuda_temp_28 = ((long long)(scratch_capacity));
    }
#line 1305 "WindowModule.cs"
    long long capacity = csharp2cuda_temp_28;
#line 1306 "WindowModule.cs"
#line 1306 "WindowModule.cs"
    bool csharp2cuda_temp_29;
#line 1306 "WindowModule.cs"
    if (!(((required) > (capacity))))
    {
#line 1306 "WindowModule.cs"
        bool csharp2cuda_temp_30;
#line 1306 "WindowModule.cs"
        if (((required) > (((long long)(0)))))
        {
#line 1306 "WindowModule.cs"
            unsigned long long csharp2cuda_temp_31 = (output)->scratch_pointer;
#line 1306 "WindowModule.cs"
            csharp2cuda_temp_30 = ((csharp2cuda_temp_31) == (((unsigned long long)(0))));
        }
        else
        {
#line 1306 "WindowModule.cs"
            csharp2cuda_temp_30 = false;
        }
#line 1306 "WindowModule.cs"
        csharp2cuda_temp_29 = csharp2cuda_temp_30;
    }
    else
    {
#line 1306 "WindowModule.cs"
        csharp2cuda_temp_29 = true;
    }
    if (csharp2cuda_temp_29)
    {
#line 1307 "WindowModule.cs"
#line 1307 "WindowModule.cs"
        bool* csharp2cuda_temp_32 = &(valid);
        (*(csharp2cuda_temp_32) = false);
    }
#line 1308 "WindowModule.cs"
    mathblocks_window_publish(output, valid, count, thread);
#line 1309 "WindowModule.cs"
    if ((!(valid)))
    {
#line 1310 "WindowModule.cs"
        return;
    }
#line 1312 "WindowModule.cs"
    float csharp2cuda_temp_33;
#line 1312 "WindowModule.cs"
    if (sibling)
    {
#line 1312 "WindowModule.cs"
        csharp2cuda_temp_33 = 0.0f;
    }
    else
    {
#line 1312 "WindowModule.cs"
        csharp2cuda_temp_33 = (fill_input)->scalar_value;
    }
#line 1312 "WindowModule.cs"
    float fill = csharp2cuda_temp_33;
#line 1313 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_34 = (first)->data_pointer;
#line 1313 "WindowModule.cs"
    const float* a = ((float*)(csharp2cuda_temp_34));
#line 1314 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_35 = (first)->data_pointer;
#line 1314 "WindowModule.cs"
    const int* flags = ((int*)(csharp2cuda_temp_35));
#line 1315 "WindowModule.cs"
    float* csharp2cuda_temp_36;
#line 1315 "WindowModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 1315 "WindowModule.cs"
        csharp2cuda_temp_36 = ((float*)(nullptr));
    }
    else
    {
#line 1315 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_37 = (second)->data_pointer;
#line 1315 "WindowModule.cs"
        csharp2cuda_temp_36 = ((float*)(csharp2cuda_temp_37));
    }
#line 1315 "WindowModule.cs"
    const float* b = csharp2cuda_temp_36;
#line 1316 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_38 = (output)->data_pointer;
#line 1316 "WindowModule.cs"
    float* result = ((float*)(csharp2cuda_temp_38));
#line 1317 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_39 = (output)->data_pointer;
#line 1317 "WindowModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_39));
#line 1318 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_40 = (output)->scratch_pointer;
#line 1318 "WindowModule.cs"
    float* scratch = csharp2cuda_pointer_add(((float*)(csharp2cuda_temp_40)), csharp2cuda_i32_mul(thread, csharp2cuda_i32_from_bits(capacity)));
#line 1319 "WindowModule.cs"
#line 1319 "WindowModule.cs"
    bool csharp2cuda_temp_41;
#line 1319 "WindowModule.cs"
    if (!(((source) == (47))))
    {
#line 1319 "WindowModule.cs"
        csharp2cuda_temp_41 = ((source) == (48));
    }
    else
    {
#line 1319 "WindowModule.cs"
        csharp2cuda_temp_41 = true;
    }
#line 1319 "WindowModule.cs"
    bool csharp2cuda_temp_42;
#line 1319 "WindowModule.cs"
    if (!(csharp2cuda_temp_41))
    {
#line 1319 "WindowModule.cs"
        csharp2cuda_temp_42 = ((source) >= (53));
    }
    else
    {
#line 1319 "WindowModule.cs"
        csharp2cuda_temp_42 = true;
    }
    if (csharp2cuda_temp_42)
#line 1320 "WindowModule.cs"
    {
#line 1322 "WindowModule.cs"
        long long rows_per_thread = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(count)), ((long long)(threads))), ((long long)(1))), ((long long)(threads)));
#line 1323 "WindowModule.cs"
        long long first_row = csharp2cuda_i64_mul(((long long)(thread)), rows_per_thread);
#line 1324 "WindowModule.cs"
        if (((first_row) >= (((long long)(count)))))
        {
#line 1325 "WindowModule.cs"
            return;
        }
#line 1326 "WindowModule.cs"
        long long csharp2cuda_temp_43;
#line 1326 "WindowModule.cs"
        if (((csharp2cuda_i64_sub(((long long)(count)), first_row)) < (rows_per_thread)))
        {
#line 1326 "WindowModule.cs"
            csharp2cuda_temp_43 = ((long long)(count));
        }
        else
        {
#line 1326 "WindowModule.cs"
            csharp2cuda_temp_43 = csharp2cuda_i64_add(first_row, rows_per_thread);
        }
#line 1326 "WindowModule.cs"
        long long last_row = csharp2cuda_temp_43;
#line 1327 "WindowModule.cs"
        if (((source) >= (53)))
#line 1328 "WindowModule.cs"
        {
#line 1329 "WindowModule.cs"
            mathblocks_window_accurate_rows(source, a, width, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), fill, sibling, result, boolean_result, ((long long*)(scratch)));
        }
        else
#line 1342 "WindowModule.cs"
        {
#line 1343 "WindowModule.cs"
#line 1346 "WindowModule.cs"
            float csharp2cuda_temp_44;
#line 1346 "WindowModule.cs"
            if (((source) == (47)))
            {
#line 1346 "WindowModule.cs"
                csharp2cuda_temp_44 = 0.5f;
            }
            else
            {
#line 1346 "WindowModule.cs"
                csharp2cuda_temp_44 = (first_parameter)->scalar_value;
            }
            mathblocks_window_sorted_rows(a, width, csharp2cuda_temp_44, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), fill, sibling, result, boolean_result, scratch);
        }
#line 1355 "WindowModule.cs"
        return;
    }
#line 1357 "WindowModule.cs"
    {
#line 1357 "WindowModule.cs"
        int end = thread;
        while (true)
        {
            if (!(((end) < (count))))
                break;
#line 1358 "WindowModule.cs"
            {
#line 1359 "WindowModule.cs"
                bool row_valid = false;
#line 1360 "WindowModule.cs"
                float value = 0.0f;
#line 1361 "WindowModule.cs"
                if (((end) >= (csharp2cuda_i32_sub(width, 1))))
#line 1362 "WindowModule.cs"
                {
#line 1364 "WindowModule.cs"
                    int start = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
#line 1365 "WindowModule.cs"
#line 1365 "WindowModule.cs"
                    bool* csharp2cuda_temp_47 = &(row_valid);
#line 1374 "WindowModule.cs"
                    float* csharp2cuda_temp_48 = &(value);
#line 1365 "WindowModule.cs"
                    bool csharp2cuda_temp_49 = mathblocks_window_value(source, csharp2cuda_pointer_add(a, start), csharp2cuda_pointer_add(b, start), csharp2cuda_pointer_add(flags, start), width, first_parameter, second_parameter, scratch, csharp2cuda_temp_48);
                    (*(csharp2cuda_temp_47) = csharp2cuda_temp_49);
                }
#line 1376 "WindowModule.cs"
                if (sibling)
                {
#line 1377 "WindowModule.cs"
#line 1377 "WindowModule.cs"
                    int* csharp2cuda_temp_50 = &((boolean_result)[end]);
                    (*(csharp2cuda_temp_50) = row_valid);
                }
                else
                {
#line 1379 "WindowModule.cs"
#line 1379 "WindowModule.cs"
                    float* csharp2cuda_temp_51 = &((result)[end]);
#line 1379 "WindowModule.cs"
                    float csharp2cuda_temp_52;
#line 1379 "WindowModule.cs"
                    if (row_valid)
                    {
#line 1379 "WindowModule.cs"
                        csharp2cuda_temp_52 = value;
                    }
                    else
                    {
#line 1379 "WindowModule.cs"
                        csharp2cuda_temp_52 = fill;
                    }
                    (*(csharp2cuda_temp_51) = csharp2cuda_temp_52);
                }
            }
#line 1357 "WindowModule.cs"
            int* csharp2cuda_temp_45 = &(end);
#line 1357 "WindowModule.cs"
            int csharp2cuda_temp_46 = *(csharp2cuda_temp_45);
            (*(csharp2cuda_temp_45) = csharp2cuda_i32_add(csharp2cuda_temp_46, threads));
        }
    }
}

#line 210 "WindowModule.cs"
__device__ long long mathblocks_window_scratch_count(int source, int width)
#line 212 "WindowModule.cs"
{
#line 213 "WindowModule.cs"
    long long count = ((long long)(width));
#line 214 "WindowModule.cs"
    switch (source)
    {
#line 216 "WindowModule.cs"
        case 44:
        case 47:
        case 48:
#line 219 "WindowModule.cs"
            return count;
#line 220 "WindowModule.cs"
        case 2:
        case 3:
        case 8:
        case 21:
#line 224 "WindowModule.cs"
            return csharp2cuda_i64_mul(count, ((long long)(2)));
#line 225 "WindowModule.cs"
        case 22:
#line 226 "WindowModule.cs"
            return csharp2cuda_i64_mul(count, csharp2cuda_i64_sub(count, ((long long)(1))));
#line 227 "WindowModule.cs"
        case 15:
#line 228 "WindowModule.cs"
            return csharp2cuda_i64_mul(count, csharp2cuda_i64_add(count, ((long long)(1))));
#line 229 "WindowModule.cs"
        case 53:
        case 54:
#line 231 "WindowModule.cs"
            return ((long long)(118));
#line 232 "WindowModule.cs"
        case 55:
        case 56:
        case 57:
        case 58:
#line 236 "WindowModule.cs"
            return ((long long)(236));
#line 237 "WindowModule.cs"
        default:
#line 238 "WindowModule.cs"
            return ((long long)(0));
    }
}

#line 425 "WindowModule.cs"
__device__ float mathblocks_window_scratch_median(float* scratch, int count)
#line 427 "WindowModule.cs"
{
#line 428 "WindowModule.cs"
    float* sorted = mathblocks_stable_merge_sort(scratch, csharp2cuda_pointer_add(scratch, count), count, false);
#line 429 "WindowModule.cs"
    return mathblocks_statistics_sorted_quantile(sorted, count, 0.5f);
}

#line 185 "WindowModule.cs"
__device__ int mathblocks_window_series_count(int source)
#line 187 "WindowModule.cs"
{
#line 188 "WindowModule.cs"
    switch (source)
    {
#line 190 "WindowModule.cs"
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
#line 202 "WindowModule.cs"
            return 2;
#line 203 "WindowModule.cs"
        default:
#line 204 "WindowModule.cs"
            return 1;
    }
}

#line 344 "WindowModule.cs"
__device__ float mathblocks_window_sorted_rank(const float* sorted, int count, float value)
#line 346 "WindowModule.cs"
{
#line 347 "WindowModule.cs"
    int low = 0;
#line 348 "WindowModule.cs"
    int high = count;
#line 349 "WindowModule.cs"
    while (true)
    {
        if (!(((low) < (high))))
            break;
#line 350 "WindowModule.cs"
        {
#line 351 "WindowModule.cs"
            int csharp2cuda_temp_0 = csharp2cuda_i32_div(csharp2cuda_i32_sub(high, low), 2);
#line 351 "WindowModule.cs"
            int middle = csharp2cuda_i32_add(low, csharp2cuda_temp_0);
#line 352 "WindowModule.cs"
#line 352 "WindowModule.cs"
            float csharp2cuda_temp_1 = (sorted)[middle];
            if (((csharp2cuda_temp_1) < (value)))
            {
#line 353 "WindowModule.cs"
#line 353 "WindowModule.cs"
                int* csharp2cuda_temp_2 = &(low);
                (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(middle, 1));
            }
            else
            {
#line 355 "WindowModule.cs"
#line 355 "WindowModule.cs"
                int* csharp2cuda_temp_3 = &(high);
                (*(csharp2cuda_temp_3) = middle);
            }
        }
    }
#line 357 "WindowModule.cs"
    int lower = low;
#line 358 "WindowModule.cs"
#line 358 "WindowModule.cs"
    int* csharp2cuda_temp_4 = &(high);
    (*(csharp2cuda_temp_4) = count);
#line 359 "WindowModule.cs"
    while (true)
    {
        if (!(((low) < (high))))
            break;
#line 360 "WindowModule.cs"
        {
#line 361 "WindowModule.cs"
            int csharp2cuda_temp_5 = csharp2cuda_i32_div(csharp2cuda_i32_sub(high, low), 2);
#line 361 "WindowModule.cs"
            int middle = csharp2cuda_i32_add(low, csharp2cuda_temp_5);
#line 362 "WindowModule.cs"
#line 362 "WindowModule.cs"
            float csharp2cuda_temp_6 = (sorted)[middle];
            if (((csharp2cuda_temp_6) > (value)))
            {
#line 363 "WindowModule.cs"
#line 363 "WindowModule.cs"
                int* csharp2cuda_temp_7 = &(high);
                (*(csharp2cuda_temp_7) = middle);
            }
            else
            {
#line 365 "WindowModule.cs"
#line 365 "WindowModule.cs"
                int* csharp2cuda_temp_8 = &(low);
                (*(csharp2cuda_temp_8) = csharp2cuda_i32_add(middle, 1));
            }
        }
    }
#line 367 "WindowModule.cs"
    int equal = csharp2cuda_i32_sub(low, lower);
#line 368 "WindowModule.cs"
#line 368 "WindowModule.cs"
    float csharp2cuda_temp_9 = __fdiv_rn(__fadd_rn(((float)(equal)), 1.0f), 2.0f);
    return __fadd_rn(((float)(lower)), csharp2cuda_temp_9);
}

#line 1190 "WindowModule.cs"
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
#line 1202 "WindowModule.cs"
{
#line 1203 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 1203 "WindowModule.cs"
    if (!(((probability) < (0.0f))))
    {
#line 1203 "WindowModule.cs"
        csharp2cuda_temp_0 = ((probability) > (1.0f));
    }
    else
    {
#line 1203 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 1203 "WindowModule.cs"
    bool probability_valid = (!(csharp2cuda_temp_0));
#line 1204 "WindowModule.cs"
    int csharp2cuda_temp_1;
#line 1204 "WindowModule.cs"
    if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1)) < (0)))
    {
#line 1204 "WindowModule.cs"
        csharp2cuda_temp_1 = 0;
    }
    else
    {
#line 1204 "WindowModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1);
    }
#line 1204 "WindowModule.cs"
    int begin = csharp2cuda_temp_1;
#line 1205 "WindowModule.cs"
    int size = 0;
#line 1206 "WindowModule.cs"
    {
#line 1206 "WindowModule.cs"
        int row = begin;
        while (true)
        {
            if (!(((row) < (last_row))))
                break;
#line 1207 "WindowModule.cs"
            {
#line 1208 "WindowModule.cs"
                if (((csharp2cuda_i32_sub(row, width)) >= (begin)))
#line 1209 "WindowModule.cs"
                {
#line 1210 "WindowModule.cs"
                    float leaving = (x)[csharp2cuda_i32_sub(row, width)];
#line 1211 "WindowModule.cs"
                    int low = 0;
#line 1212 "WindowModule.cs"
                    int high = size;
#line 1213 "WindowModule.cs"
                    while (true)
                    {
                        if (!(((low) < (high))))
                            break;
#line 1214 "WindowModule.cs"
                        {
#line 1215 "WindowModule.cs"
                            int middle = csharp2cuda_i32_div(csharp2cuda_i32_add(low, high), 2);
#line 1216 "WindowModule.cs"
#line 1216 "WindowModule.cs"
                            float csharp2cuda_temp_3 = (sorted)[middle];
                            if (((csharp2cuda_temp_3) < (leaving)))
                            {
#line 1217 "WindowModule.cs"
#line 1217 "WindowModule.cs"
                                int* csharp2cuda_temp_4 = &(low);
                                (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(middle, 1));
                            }
                            else
                            {
#line 1219 "WindowModule.cs"
#line 1219 "WindowModule.cs"
                                int* csharp2cuda_temp_5 = &(high);
                                (*(csharp2cuda_temp_5) = middle);
                            }
                        }
                    }
#line 1221 "WindowModule.cs"
                    {
#line 1221 "WindowModule.cs"
                        int index = low;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_sub(size, 1)))))
                                break;
#line 1222 "WindowModule.cs"
#line 1222 "WindowModule.cs"
                            float* csharp2cuda_temp_7 = &((sorted)[index]);
#line 1222 "WindowModule.cs"
                            float csharp2cuda_temp_8 = (sorted)[csharp2cuda_i32_add(index, 1)];
                            (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 1221 "WindowModule.cs"
                            int* csharp2cuda_temp_6 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                        }
                    }
#line 1223 "WindowModule.cs"
#line 1223 "WindowModule.cs"
                    int* csharp2cuda_temp_9 = &(size);
                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_9));
                }
#line 1225 "WindowModule.cs"
                float entering = (x)[row];
#line 1226 "WindowModule.cs"
                int position = size;
#line 1227 "WindowModule.cs"
                while (true)
                {
#line 1227 "WindowModule.cs"
                    bool csharp2cuda_temp_10;
#line 1227 "WindowModule.cs"
                    if (((position) > (0)))
                    {
#line 1227 "WindowModule.cs"
                        float csharp2cuda_temp_11 = (sorted)[csharp2cuda_i32_sub(position, 1)];
#line 1227 "WindowModule.cs"
                        csharp2cuda_temp_10 = ((csharp2cuda_temp_11) > (entering));
                    }
                    else
                    {
#line 1227 "WindowModule.cs"
                        csharp2cuda_temp_10 = false;
                    }
                    if (!(csharp2cuda_temp_10))
                        break;
#line 1228 "WindowModule.cs"
                    {
#line 1229 "WindowModule.cs"
#line 1229 "WindowModule.cs"
                        float* csharp2cuda_temp_12 = &((sorted)[position]);
#line 1229 "WindowModule.cs"
                        float csharp2cuda_temp_13 = (sorted)[csharp2cuda_i32_sub(position, 1)];
                        (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
#line 1230 "WindowModule.cs"
#line 1230 "WindowModule.cs"
                        int* csharp2cuda_temp_14 = &(position);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_14));
                    }
                }
#line 1232 "WindowModule.cs"
#line 1232 "WindowModule.cs"
                float* csharp2cuda_temp_15 = &((sorted)[position]);
                (*(csharp2cuda_temp_15) = entering);
#line 1233 "WindowModule.cs"
#line 1233 "WindowModule.cs"
                int* csharp2cuda_temp_16 = &(size);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
#line 1234 "WindowModule.cs"
                if (((row) < (first_row)))
                {
#line 1235 "WindowModule.cs"
                    goto csharp2cuda_for_continue_1;
                }
#line 1236 "WindowModule.cs"
                bool computed = false;
#line 1237 "WindowModule.cs"
                float value = 0.0f;
#line 1238 "WindowModule.cs"
#line 1238 "WindowModule.cs"
                bool csharp2cuda_temp_17;
#line 1238 "WindowModule.cs"
                if (((row) >= (csharp2cuda_i32_sub(width, 1))))
                {
#line 1238 "WindowModule.cs"
                    csharp2cuda_temp_17 = probability_valid;
                }
                else
                {
#line 1238 "WindowModule.cs"
                    csharp2cuda_temp_17 = false;
                }
                if (csharp2cuda_temp_17)
#line 1239 "WindowModule.cs"
                {
#line 1240 "WindowModule.cs"
#line 1240 "WindowModule.cs"
                    float* csharp2cuda_temp_18 = &(value);
                    (*(csharp2cuda_temp_18) = mathblocks_statistics_sorted_quantile(sorted, width, probability));
#line 1241 "WindowModule.cs"
#line 1241 "WindowModule.cs"
                    bool* csharp2cuda_temp_19 = &(computed);
                    (*(csharp2cuda_temp_19) = isfinite(value));
                }
#line 1243 "WindowModule.cs"
                if (sibling)
                {
#line 1244 "WindowModule.cs"
#line 1244 "WindowModule.cs"
                    int* csharp2cuda_temp_20 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_20) = computed);
                }
                else
                {
#line 1246 "WindowModule.cs"
#line 1246 "WindowModule.cs"
                    float* csharp2cuda_temp_21 = &((result)[row]);
#line 1246 "WindowModule.cs"
                    float csharp2cuda_temp_22;
#line 1246 "WindowModule.cs"
                    if (computed)
                    {
#line 1246 "WindowModule.cs"
                        csharp2cuda_temp_22 = value;
                    }
                    else
                    {
#line 1246 "WindowModule.cs"
                        csharp2cuda_temp_22 = fill;
                    }
                    (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
                }
            }
            csharp2cuda_for_continue_1:
#line 1206 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
}

#line 152 "WindowModule.cs"
__device__ int mathblocks_window_source_arity(int source)
#line 154 "WindowModule.cs"
{
#line 155 "WindowModule.cs"
    switch (source)
    {
#line 157 "WindowModule.cs"
        case 34:
#line 158 "WindowModule.cs"
            return 3;
#line 159 "WindowModule.cs"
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
#line 179 "WindowModule.cs"
            return 2;
#line 180 "WindowModule.cs"
        default:
#line 181 "WindowModule.cs"
            return 1;
    }
}

#line 803 "WindowModule.cs"
__device__ void mathblocks_window_split(float a, float* high, float* low)
#line 805 "WindowModule.cs"
{
#line 806 "WindowModule.cs"
    float c = __fmul_rn(4097.0f, a);
#line 807 "WindowModule.cs"
#line 807 "WindowModule.cs"
    float* csharp2cuda_temp_0 = high;
    (*(csharp2cuda_temp_0) = __fsub_rn(c, __fsub_rn(c, a)));
#line 808 "WindowModule.cs"
#line 808 "WindowModule.cs"
    float* csharp2cuda_temp_1 = low;
#line 808 "WindowModule.cs"
    float csharp2cuda_temp_2 = *(high);
    (*(csharp2cuda_temp_1) = __fsub_rn(a, csharp2cuda_temp_2));
}

#line 1026 "WindowModule.cs"
__device__ void mathblocks_window_square(float h, float l, float* sh, float* sl)
#line 1028 "WindowModule.cs"
{
#line 1029 "WindowModule.cs"
    float p = 0.0f;
#line 1030 "WindowModule.cs"
    float e = 0.0f;
#line 1031 "WindowModule.cs"
#line 1031 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &(p);
#line 1031 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(e);
    mathblocks_window_two_product(h, h, csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 1032 "WindowModule.cs"
    float low = __fadd_rn(e, __fmul_rn(__fadd_rn(h, h), l));
#line 1033 "WindowModule.cs"
    mathblocks_window_fast_two_sum(p, low, sh, sl);
}

#line 434 "WindowModule.cs"
__device__ bool mathblocks_window_standardize_last(
    const float* values,
    int count,
    float* value)
#line 439 "WindowModule.cs"
{
#line 440 "WindowModule.cs"
    if (((count) <= (0)))
    {
#line 441 "WindowModule.cs"
        return false;
    }
#line 442 "WindowModule.cs"
    float mean = 0.0f;
#line 443 "WindowModule.cs"
    float deviation = 0.0f;
#line 444 "WindowModule.cs"
#line 444 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &(mean);
#line 444 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(deviation);
    mathblocks_vector_standardize_moments(values, count, csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 445 "WindowModule.cs"
    {
#line 445 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 446 "WindowModule.cs"
#line 446 "WindowModule.cs"
            float csharp2cuda_temp_3 = (values)[index];
#line 446 "WindowModule.cs"
            float csharp2cuda_temp_4 = __fdiv_rn(__fsub_rn(csharp2cuda_temp_3, mean), deviation);
            if ((!(isfinite(csharp2cuda_temp_4))))
            {
#line 447 "WindowModule.cs"
                return false;
            }
#line 445 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
#line 448 "WindowModule.cs"
#line 448 "WindowModule.cs"
    float* csharp2cuda_temp_5 = value;
#line 448 "WindowModule.cs"
    float csharp2cuda_temp_6 = (values)[csharp2cuda_i32_sub(count, 1)];
#line 448 "WindowModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(__fsub_rn(csharp2cuda_temp_6, mean), deviation);
    (*(csharp2cuda_temp_5) = csharp2cuda_temp_7);
#line 449 "WindowModule.cs"
    return true;
}

#line 1050 "WindowModule.cs"
__device__ float mathblocks_window_subtract_rounded(float ah, float al, float bh, float bl)
#line 1052 "WindowModule.cs"
{
#line 1053 "WindowModule.cs"
    float sh = 0.0f;
#line 1054 "WindowModule.cs"
    float sl = 0.0f;
#line 1055 "WindowModule.cs"
    float th = 0.0f;
#line 1056 "WindowModule.cs"
    float tl = 0.0f;
#line 1057 "WindowModule.cs"
#line 1057 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &(sh);
#line 1057 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(sl);
    mathblocks_window_two_sum(ah, (-(bh)), csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 1058 "WindowModule.cs"
#line 1058 "WindowModule.cs"
    float* csharp2cuda_temp_2 = &(th);
#line 1058 "WindowModule.cs"
    float* csharp2cuda_temp_3 = &(tl);
    mathblocks_window_two_sum(al, (-(bl)), csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 1059 "WindowModule.cs"
    float c = __fadd_rn(sl, th);
#line 1060 "WindowModule.cs"
    float vh = 0.0f;
#line 1061 "WindowModule.cs"
    float vl = 0.0f;
#line 1062 "WindowModule.cs"
#line 1062 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(vh);
#line 1062 "WindowModule.cs"
    float* csharp2cuda_temp_5 = &(vl);
    mathblocks_window_fast_two_sum(sh, c, csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 1063 "WindowModule.cs"
    float w = __fadd_rn(tl, vl);
#line 1064 "WindowModule.cs"
    float zh = 0.0f;
#line 1065 "WindowModule.cs"
    float zl = 0.0f;
#line 1066 "WindowModule.cs"
#line 1066 "WindowModule.cs"
    float* csharp2cuda_temp_6 = &(zh);
#line 1066 "WindowModule.cs"
    float* csharp2cuda_temp_7 = &(zl);
    mathblocks_window_fast_two_sum(vh, w, csharp2cuda_temp_6, csharp2cuda_temp_7);
#line 1067 "WindowModule.cs"
    return zh;
}

#line 812 "WindowModule.cs"
__device__ void mathblocks_window_two_product(float a, float b, float* p, float* e)
#line 814 "WindowModule.cs"
{
#line 815 "WindowModule.cs"
#line 815 "WindowModule.cs"
    float* csharp2cuda_temp_0 = p;
    (*(csharp2cuda_temp_0) = __fmul_rn(a, b));
#line 816 "WindowModule.cs"
    float ah = 0.0f;
#line 817 "WindowModule.cs"
    float al = 0.0f;
#line 818 "WindowModule.cs"
    float bh = 0.0f;
#line 819 "WindowModule.cs"
    float bl = 0.0f;
#line 820 "WindowModule.cs"
#line 820 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(ah);
#line 820 "WindowModule.cs"
    float* csharp2cuda_temp_2 = &(al);
    mathblocks_window_split(a, csharp2cuda_temp_1, csharp2cuda_temp_2);
#line 821 "WindowModule.cs"
#line 821 "WindowModule.cs"
    float* csharp2cuda_temp_3 = &(bh);
#line 821 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(bl);
    mathblocks_window_split(b, csharp2cuda_temp_3, csharp2cuda_temp_4);
#line 822 "WindowModule.cs"
#line 822 "WindowModule.cs"
    float* csharp2cuda_temp_5 = e;
#line 822 "WindowModule.cs"
    float csharp2cuda_temp_6 = *(p);
    (*(csharp2cuda_temp_5) = __fadd_rn(__fadd_rn(__fadd_rn(__fsub_rn(__fmul_rn(ah, bh), csharp2cuda_temp_6), __fmul_rn(ah, bl)), __fmul_rn(al, bh)), __fmul_rn(al, bl)));
}

#line 1009 "WindowModule.cs"
__device__ void mathblocks_window_two_sum(float a, float b, float* s, float* e)
#line 1011 "WindowModule.cs"
{
#line 1012 "WindowModule.cs"
#line 1012 "WindowModule.cs"
    float* csharp2cuda_temp_0 = s;
    (*(csharp2cuda_temp_0) = __fadd_rn(a, b));
#line 1013 "WindowModule.cs"
    float csharp2cuda_temp_1 = *(s);
#line 1013 "WindowModule.cs"
    float b_virtual = __fsub_rn(csharp2cuda_temp_1, a);
#line 1014 "WindowModule.cs"
    float csharp2cuda_temp_2 = *(s);
#line 1014 "WindowModule.cs"
    float a_virtual = __fsub_rn(csharp2cuda_temp_2, b_virtual);
#line 1015 "WindowModule.cs"
#line 1015 "WindowModule.cs"
    float* csharp2cuda_temp_3 = e;
    (*(csharp2cuda_temp_3) = __fadd_rn(__fsub_rn(a, a_virtual), __fsub_rn(b, b_virtual)));
}

#line 456 "WindowModule.cs"
__device__ bool mathblocks_window_value(
    int source,
    const float* a,
    const float* b,
    const int* flags,
    int count,
    const MathBlockSlot* first_parameter,
    const MathBlockSlot* second_parameter,
    float* scratch,
    float* value)
#line 467 "WindowModule.cs"
{
#line 468 "WindowModule.cs"
    switch (source)
    {
#line 470 "WindowModule.cs"
        case 0:
#line 471 "WindowModule.cs"
            {
#line 472 "WindowModule.cs"
                int lag = 0;
#line 473 "WindowModule.cs"
#line 473 "WindowModule.cs"
                float csharp2cuda_temp_0 = (first_parameter)->scalar_value;
#line 473 "WindowModule.cs"
                int* csharp2cuda_temp_1 = &(lag);
#line 473 "WindowModule.cs"
                bool csharp2cuda_temp_2 = mathblocks_sequence_positive_integer(csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 473 "WindowModule.cs"
                bool csharp2cuda_temp_3;
#line 473 "WindowModule.cs"
                if (!((!(csharp2cuda_temp_2))))
                {
#line 473 "WindowModule.cs"
                    csharp2cuda_temp_3 = ((lag) >= (count));
                }
                else
                {
#line 473 "WindowModule.cs"
                    csharp2cuda_temp_3 = true;
                }
                if (csharp2cuda_temp_3)
                {
#line 474 "WindowModule.cs"
                    return false;
                }
#line 475 "WindowModule.cs"
#line 475 "WindowModule.cs"
                float* csharp2cuda_temp_4 = value;
                (*(csharp2cuda_temp_4) = mathblocks_statistics_pearson(a, csharp2cuda_pointer_add(a, lag), csharp2cuda_i32_sub(count, lag)));
#line 476 "WindowModule.cs"
                break;
            }
#line 478 "WindowModule.cs"
        case 1:
        case 16:
#line 480 "WindowModule.cs"
#line 480 "WindowModule.cs"
            float csharp2cuda_temp_5 = (first_parameter)->scalar_value;
            return mathblocks_statistics_moment_value(a, count, csharp2cuda_temp_5, ((source) == (1)), value);
#line 481 "WindowModule.cs"
        case 2:
#line 482 "WindowModule.cs"
            return mathblocks_window_distance_correlation(a, b, count, scratch, value);
#line 483 "WindowModule.cs"
        case 3:
#line 484 "WindowModule.cs"
#line 484 "WindowModule.cs"
            bool csharp2cuda_temp_6;
#line 484 "WindowModule.cs"
            if (!(((count) <= (0))))
            {
#line 484 "WindowModule.cs"
                csharp2cuda_temp_6 = ((((void*)(scratch))) == (((void*)(nullptr))));
            }
            else
            {
#line 484 "WindowModule.cs"
                csharp2cuda_temp_6 = true;
            }
            if (csharp2cuda_temp_6)
            {
#line 485 "WindowModule.cs"
                return false;
            }
#line 486 "WindowModule.cs"
            mathblocks_statistics_sort_copy(a, count, scratch, false);
#line 487 "WindowModule.cs"
#line 487 "WindowModule.cs"
            float* csharp2cuda_temp_7 = value;
            (*(csharp2cuda_temp_7) = __fsub_rn(mathblocks_statistics_sorted_quantile(scratch, count, 0.75f), mathblocks_statistics_sorted_quantile(scratch, count, 0.25f)));
#line 490 "WindowModule.cs"
            break;
#line 491 "WindowModule.cs"
        case 4:
#line 492 "WindowModule.cs"
            return mathblocks_statistics_kendall_value(a, b, count, value);
#line 493 "WindowModule.cs"
        case 5:
        case 6:
        case 7:
        case 9:
        case 10:
        case 18:
#line 499 "WindowModule.cs"
            {
#line 500 "WindowModule.cs"
                if (((count) <= (0)))
                {
#line 501 "WindowModule.cs"
                    return false;
                }
#line 502 "WindowModule.cs"
                float covariance = mathblocks_statistics_population_covariance(a, b, count);
#line 503 "WindowModule.cs"
#line 503 "WindowModule.cs"
                bool csharp2cuda_temp_8;
#line 503 "WindowModule.cs"
                if (!(((source) == (10))))
                {
#line 503 "WindowModule.cs"
                    csharp2cuda_temp_8 = ((source) == (18));
                }
                else
                {
#line 503 "WindowModule.cs"
                    csharp2cuda_temp_8 = true;
                }
                if (csharp2cuda_temp_8)
#line 504 "WindowModule.cs"
                {
#line 505 "WindowModule.cs"
#line 505 "WindowModule.cs"
                    float* csharp2cuda_temp_9 = value;
#line 505 "WindowModule.cs"
                    float csharp2cuda_temp_10;
#line 505 "WindowModule.cs"
                    if (((source) == (10)))
                    {
#line 505 "WindowModule.cs"
                        csharp2cuda_temp_10 = covariance;
                    }
                    else
                    {
#line 505 "WindowModule.cs"
                        csharp2cuda_temp_10 = __fdiv_rn(__fmul_rn(covariance, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
                    }
                    (*(csharp2cuda_temp_9) = csharp2cuda_temp_10);
                }
                else
                {
#line 509 "WindowModule.cs"
                    if (((source) == (7)))
#line 510 "WindowModule.cs"
                    {
#line 511 "WindowModule.cs"
#line 511 "WindowModule.cs"
                        float* csharp2cuda_temp_11 = value;
                        (*(csharp2cuda_temp_11) = mathblocks_statistics_quotient_by_variance(covariance, mathblocks_statistics_population_variance(a, count)));
                    }
                    else
                    {
#line 514 "WindowModule.cs"
                        if (((source) == (5)))
#line 515 "WindowModule.cs"
                        {
#line 516 "WindowModule.cs"
                            float slope = mathblocks_statistics_quotient_by_variance(covariance, mathblocks_statistics_population_variance(a, count));
#line 518 "WindowModule.cs"
#line 518 "WindowModule.cs"
                            float* csharp2cuda_temp_12 = value;
                            (*(csharp2cuda_temp_12) = __fsub_rn(mathblocks_statistics_mean(b, count), __fmul_rn(slope, mathblocks_statistics_mean(a, count))));
                        }
                        else
#line 522 "WindowModule.cs"
                        {
#line 523 "WindowModule.cs"
                            float correlation = mathblocks_statistics_correlation_value(covariance, mathblocks_statistics_population_variance(a, count), mathblocks_statistics_population_variance(b, count));
#line 527 "WindowModule.cs"
#line 527 "WindowModule.cs"
                            float* csharp2cuda_temp_13 = value;
#line 527 "WindowModule.cs"
                            float csharp2cuda_temp_14;
#line 527 "WindowModule.cs"
                            if (((source) == (6)))
                            {
#line 527 "WindowModule.cs"
                                csharp2cuda_temp_14 = __fmul_rn(correlation, correlation);
                            }
                            else
                            {
#line 527 "WindowModule.cs"
                                csharp2cuda_temp_14 = correlation;
                            }
                            (*(csharp2cuda_temp_13) = csharp2cuda_temp_14);
                        }
                    }
                }
#line 529 "WindowModule.cs"
                break;
            }
#line 531 "WindowModule.cs"
        case 8:
#line 532 "WindowModule.cs"
            {
#line 533 "WindowModule.cs"
#line 533 "WindowModule.cs"
                bool csharp2cuda_temp_15;
#line 533 "WindowModule.cs"
                if (!(((count) <= (0))))
                {
#line 533 "WindowModule.cs"
                    csharp2cuda_temp_15 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 533 "WindowModule.cs"
                    csharp2cuda_temp_15 = true;
                }
                if (csharp2cuda_temp_15)
                {
#line 534 "WindowModule.cs"
                    return false;
                }
#line 535 "WindowModule.cs"
                float* sorted = scratch;
#line 536 "WindowModule.cs"
                float* deviations = csharp2cuda_pointer_add(scratch, count);
#line 537 "WindowModule.cs"
                mathblocks_statistics_sort_copy(a, count, sorted, false);
#line 538 "WindowModule.cs"
                float median = mathblocks_statistics_sorted_quantile(sorted, count, 0.5f);
#line 539 "WindowModule.cs"
                {
#line 539 "WindowModule.cs"
                    int index = 0;
                    while (true)
                    {
                        if (!(((index) < (count))))
                            break;
#line 540 "WindowModule.cs"
#line 540 "WindowModule.cs"
                        float* csharp2cuda_temp_17 = &((deviations)[index]);
#line 540 "WindowModule.cs"
                        float csharp2cuda_temp_18 = (a)[index];
                        (*(csharp2cuda_temp_17) = fabsf(__fsub_rn(csharp2cuda_temp_18, median)));
#line 539 "WindowModule.cs"
                        int* csharp2cuda_temp_16 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
                    }
                }
#line 541 "WindowModule.cs"
                mathblocks_statistics_sort_copy(deviations, count, sorted, false);
#line 542 "WindowModule.cs"
#line 542 "WindowModule.cs"
                float* csharp2cuda_temp_19 = value;
                (*(csharp2cuda_temp_19) = mathblocks_statistics_sorted_quantile(sorted, count, 0.5f));
#line 543 "WindowModule.cs"
                break;
            }
#line 545 "WindowModule.cs"
        case 11:
        case 12:
#line 547 "WindowModule.cs"
            return mathblocks_statistics_shape_moment_value(a, count, ((source) == (11)), value);
#line 548 "WindowModule.cs"
        case 13:
        case 14:
        case 19:
        case 20:
#line 552 "WindowModule.cs"
            {
#line 553 "WindowModule.cs"
                if (((count) <= (0)))
                {
#line 554 "WindowModule.cs"
                    return false;
                }
#line 555 "WindowModule.cs"
                float variance = mathblocks_statistics_population_variance(a, count);
#line 556 "WindowModule.cs"
#line 556 "WindowModule.cs"
                bool csharp2cuda_temp_20;
#line 556 "WindowModule.cs"
                if (!(((source) == (19))))
                {
#line 556 "WindowModule.cs"
                    csharp2cuda_temp_20 = ((source) == (20));
                }
                else
                {
#line 556 "WindowModule.cs"
                    csharp2cuda_temp_20 = true;
                }
                if (csharp2cuda_temp_20)
                {
#line 557 "WindowModule.cs"
#line 557 "WindowModule.cs"
                    float* csharp2cuda_temp_21 = &(variance);
#line 557 "WindowModule.cs"
                    float csharp2cuda_temp_22 = __fdiv_rn(__fmul_rn(variance, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
                    (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
                }
#line 558 "WindowModule.cs"
#line 558 "WindowModule.cs"
                float* csharp2cuda_temp_23 = value;
#line 558 "WindowModule.cs"
                bool csharp2cuda_temp_24;
#line 558 "WindowModule.cs"
                if (!(((source) == (13))))
                {
#line 558 "WindowModule.cs"
                    csharp2cuda_temp_24 = ((source) == (19));
                }
                else
                {
#line 558 "WindowModule.cs"
                    csharp2cuda_temp_24 = true;
                }
#line 558 "WindowModule.cs"
                float csharp2cuda_temp_25;
#line 558 "WindowModule.cs"
                if (csharp2cuda_temp_24)
                {
#line 558 "WindowModule.cs"
                    csharp2cuda_temp_25 = mathblocks_square_root(variance);
                }
                else
                {
#line 558 "WindowModule.cs"
                    csharp2cuda_temp_25 = variance;
                }
                (*(csharp2cuda_temp_23) = csharp2cuda_temp_25);
#line 561 "WindowModule.cs"
                break;
            }
#line 563 "WindowModule.cs"
        case 15:
#line 564 "WindowModule.cs"
            {
#line 565 "WindowModule.cs"
#line 565 "WindowModule.cs"
                bool csharp2cuda_temp_26;
#line 565 "WindowModule.cs"
                if (!(((count) <= (0))))
                {
#line 565 "WindowModule.cs"
                    csharp2cuda_temp_26 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 565 "WindowModule.cs"
                    csharp2cuda_temp_26 = true;
                }
                if (csharp2cuda_temp_26)
                {
#line 566 "WindowModule.cs"
                    return false;
                }
#line 567 "WindowModule.cs"
                int average_count = mathblocks_statistics_pair_averages(a, count, scratch);
#line 568 "WindowModule.cs"
#line 568 "WindowModule.cs"
                float* csharp2cuda_temp_27 = value;
#line 568 "WindowModule.cs"
                float csharp2cuda_temp_28 = mathblocks_window_scratch_median(scratch, average_count);
                (*(csharp2cuda_temp_27) = csharp2cuda_temp_28);
#line 569 "WindowModule.cs"
                break;
            }
#line 571 "WindowModule.cs"
        case 17:
#line 572 "WindowModule.cs"
#line 572 "WindowModule.cs"
            float* csharp2cuda_temp_29 = value;
#line 573 "WindowModule.cs"
            float csharp2cuda_temp_30 = __fdiv_rn(mathblocks_compensated_product_sum(a, a, count), ((float)(count)));
            (*(csharp2cuda_temp_29) = mathblocks_square_root(csharp2cuda_temp_30));
#line 574 "WindowModule.cs"
            break;
#line 575 "WindowModule.cs"
        case 21:
#line 576 "WindowModule.cs"
            {
#line 577 "WindowModule.cs"
#line 577 "WindowModule.cs"
                bool csharp2cuda_temp_31;
#line 577 "WindowModule.cs"
                if (!(((count) <= (0))))
                {
#line 577 "WindowModule.cs"
                    csharp2cuda_temp_31 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 577 "WindowModule.cs"
                    csharp2cuda_temp_31 = true;
                }
                if (csharp2cuda_temp_31)
                {
#line 578 "WindowModule.cs"
                    return false;
                }
#line 579 "WindowModule.cs"
                float* left_ranks = scratch;
#line 580 "WindowModule.cs"
                float* right_ranks = csharp2cuda_pointer_add(scratch, count);
#line 581 "WindowModule.cs"
                mathblocks_window_ranks(a, b, count, scratch);
#line 582 "WindowModule.cs"
#line 582 "WindowModule.cs"
                float* csharp2cuda_temp_32 = value;
                (*(csharp2cuda_temp_32) = mathblocks_statistics_pearson(left_ranks, right_ranks, count));
#line 583 "WindowModule.cs"
                break;
            }
#line 585 "WindowModule.cs"
        case 22:
#line 586 "WindowModule.cs"
            {
#line 587 "WindowModule.cs"
                int slope_count = mathblocks_statistics_pair_slopes(a, b, count, scratch);
#line 588 "WindowModule.cs"
                if (((slope_count) <= (0)))
                {
#line 589 "WindowModule.cs"
                    return false;
                }
#line 590 "WindowModule.cs"
#line 590 "WindowModule.cs"
                float* csharp2cuda_temp_33 = value;
#line 590 "WindowModule.cs"
                float csharp2cuda_temp_34 = mathblocks_window_scratch_median(scratch, slope_count);
                (*(csharp2cuda_temp_33) = csharp2cuda_temp_34);
#line 591 "WindowModule.cs"
                break;
            }
#line 593 "WindowModule.cs"
        case 23:
        case 24:
#line 595 "WindowModule.cs"
            return mathblocks_statistics_weighted_value(a, b, count, ((source) == (24)), value);
#line 596 "WindowModule.cs"
        case 25:
#line 597 "WindowModule.cs"
#line 597 "WindowModule.cs"
            float* csharp2cuda_temp_35 = value;
            (*(csharp2cuda_temp_35) = mathblocks_sequence_longest_run_value(flags, count));
#line 598 "WindowModule.cs"
            return true;
#line 599 "WindowModule.cs"
        case 26:
        case 27:
#line 601 "WindowModule.cs"
            return mathblocks_sequence_decline_value(a, count, ((source) == (27)), value);
#line 602 "WindowModule.cs"
        case 28:
#line 603 "WindowModule.cs"
#line 603 "WindowModule.cs"
            float csharp2cuda_temp_36 = (first_parameter)->scalar_value;
            return mathblocks_sequence_variation_value(a, count, csharp2cuda_temp_36, false, value);
#line 604 "WindowModule.cs"
        case 29:
#line 605 "WindowModule.cs"
            return mathblocks_sequence_variation_value(a, count, 2.0f, false, value);
#line 606 "WindowModule.cs"
        case 30:
#line 607 "WindowModule.cs"
#line 607 "WindowModule.cs"
            float csharp2cuda_temp_37 = (first_parameter)->scalar_value;
            return mathblocks_sequence_recurrence_value(a, count, csharp2cuda_temp_37, value);
#line 608 "WindowModule.cs"
        case 31:
#line 609 "WindowModule.cs"
            return mathblocks_sequence_variation_value(a, count, 1.0f, true, value);
#line 610 "WindowModule.cs"
        case 32:
        case 33:
#line 612 "WindowModule.cs"
#line 612 "WindowModule.cs"
            float* csharp2cuda_temp_38 = value;
            (*(csharp2cuda_temp_38) = mathblocks_sequence_sign_change_value(a, count, ((source) == (32))));
#line 613 "WindowModule.cs"
            return true;
#line 614 "WindowModule.cs"
        case 34:
#line 615 "WindowModule.cs"
#line 615 "WindowModule.cs"
            float* csharp2cuda_temp_39 = value;
#line 618 "WindowModule.cs"
            float csharp2cuda_temp_40 = (first_parameter)->scalar_value;
#line 619 "WindowModule.cs"
            int csharp2cuda_temp_41 = (second_parameter)->boolean_value;
            (*(csharp2cuda_temp_39) = mathblocks_sequence_first_passage_value(a, count, csharp2cuda_temp_40, ((csharp2cuda_temp_41) != (0))));
#line 620 "WindowModule.cs"
            return true;
#line 621 "WindowModule.cs"
        case 35:
        case 36:
        case 37:
        case 38:
        case 39:
#line 626 "WindowModule.cs"
            if ((!(mathblocks_probability_distribution(a, count))))
            {
#line 627 "WindowModule.cs"
                return false;
            }
#line 628 "WindowModule.cs"
            if (((source) == (35)))
#line 629 "WindowModule.cs"
            {
#line 630 "WindowModule.cs"
#line 630 "WindowModule.cs"
                float* csharp2cuda_temp_42 = value;
                (*(csharp2cuda_temp_42) = mathblocks_probability_entropy(a, count));
            }
            else
            {
#line 632 "WindowModule.cs"
                if (((source) == (39)))
#line 633 "WindowModule.cs"
                {
#line 634 "WindowModule.cs"
#line 634 "WindowModule.cs"
                    float* csharp2cuda_temp_43 = value;
#line 634 "WindowModule.cs"
                    float csharp2cuda_temp_44 = __fdiv_rn(mathblocks_probability_entropy(a, count), mathblocks_natural_logarithm(2.0f));
                    (*(csharp2cuda_temp_43) = csharp2cuda_temp_44);
                }
                else
                {
#line 637 "WindowModule.cs"
                    if (((source) == (38)))
#line 638 "WindowModule.cs"
                    {
#line 639 "WindowModule.cs"
#line 639 "WindowModule.cs"
                        float* csharp2cuda_temp_45 = value;
                        (*(csharp2cuda_temp_45) = __fsub_rn(1.0f, mathblocks_compensated_product_sum(a, a, count)));
                    }
                    else
                    {
#line 641 "WindowModule.cs"
#line 644 "WindowModule.cs"
                        float csharp2cuda_temp_46 = (first_parameter)->scalar_value;
#line 641 "WindowModule.cs"
                        bool csharp2cuda_temp_47 = mathblocks_probability_ordered_entropy_value(a, count, csharp2cuda_temp_46, ((source) == (36)), value);
                        if ((!(csharp2cuda_temp_47)))
#line 647 "WindowModule.cs"
                        {
#line 648 "WindowModule.cs"
                            return false;
                        }
                    }
                }
            }
#line 650 "WindowModule.cs"
            break;
#line 651 "WindowModule.cs"
        case 40:
        case 41:
#line 653 "WindowModule.cs"
            {
#line 654 "WindowModule.cs"
                float sum = mathblocks_compensated_sum(a, count);
#line 655 "WindowModule.cs"
#line 655 "WindowModule.cs"
                float* csharp2cuda_temp_48 = value;
#line 655 "WindowModule.cs"
                float csharp2cuda_temp_49;
#line 655 "WindowModule.cs"
                if (((source) == (41)))
                {
#line 655 "WindowModule.cs"
                    csharp2cuda_temp_49 = __fdiv_rn(sum, ((float)(count)));
                }
                else
                {
#line 655 "WindowModule.cs"
                    csharp2cuda_temp_49 = sum;
                }
                (*(csharp2cuda_temp_48) = csharp2cuda_temp_49);
#line 656 "WindowModule.cs"
                break;
            }
#line 658 "WindowModule.cs"
        case 42:
        case 43:
#line 660 "WindowModule.cs"
            {
#line 661 "WindowModule.cs"
                if (((count) <= (0)))
                {
#line 662 "WindowModule.cs"
                    return false;
                }
#line 663 "WindowModule.cs"
                float selected = (a)[0];
#line 664 "WindowModule.cs"
                {
#line 664 "WindowModule.cs"
                    int index = 1;
                    while (true)
                    {
                        if (!(((index) < (count))))
                            break;
#line 665 "WindowModule.cs"
#line 665 "WindowModule.cs"
                        float* csharp2cuda_temp_51 = &(selected);
#line 665 "WindowModule.cs"
                        float csharp2cuda_temp_52;
#line 665 "WindowModule.cs"
                        if (((source) == (43)))
                        {
#line 666 "WindowModule.cs"
                            float csharp2cuda_temp_53 = (a)[index];
#line 665 "WindowModule.cs"
                            csharp2cuda_temp_52 = mathblocks_maximum(selected, csharp2cuda_temp_53);
                        }
                        else
                        {
#line 667 "WindowModule.cs"
                            float csharp2cuda_temp_54 = (a)[index];
#line 665 "WindowModule.cs"
                            csharp2cuda_temp_52 = mathblocks_minimum(selected, csharp2cuda_temp_54);
                        }
                        (*(csharp2cuda_temp_51) = csharp2cuda_temp_52);
#line 664 "WindowModule.cs"
                        int* csharp2cuda_temp_50 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_50));
                    }
                }
#line 668 "WindowModule.cs"
#line 668 "WindowModule.cs"
                float* csharp2cuda_temp_55 = value;
                (*(csharp2cuda_temp_55) = selected);
#line 669 "WindowModule.cs"
                return true;
            }
#line 671 "WindowModule.cs"
        case 44:
#line 672 "WindowModule.cs"
            return mathblocks_vector_geometric_mean_value(a, count, scratch, value);
#line 673 "WindowModule.cs"
        case 45:
#line 674 "WindowModule.cs"
#line 674 "WindowModule.cs"
            float* csharp2cuda_temp_56 = value;
            (*(csharp2cuda_temp_56) = mathblocks_compensated_absolute_sum(a, count));
#line 675 "WindowModule.cs"
            break;
#line 676 "WindowModule.cs"
        case 46:
#line 677 "WindowModule.cs"
#line 677 "WindowModule.cs"
            float* csharp2cuda_temp_57 = value;
            (*(csharp2cuda_temp_57) = mathblocks_square_root(mathblocks_compensated_product_sum(a, a, count)));
#line 678 "WindowModule.cs"
            break;
#line 679 "WindowModule.cs"
        case 47:
        case 48:
#line 681 "WindowModule.cs"
            {
#line 682 "WindowModule.cs"
                float csharp2cuda_temp_58;
#line 682 "WindowModule.cs"
                if (((source) == (47)))
                {
#line 682 "WindowModule.cs"
                    csharp2cuda_temp_58 = 0.5f;
                }
                else
                {
#line 682 "WindowModule.cs"
                    csharp2cuda_temp_58 = (first_parameter)->scalar_value;
                }
#line 682 "WindowModule.cs"
                float probability = csharp2cuda_temp_58;
#line 683 "WindowModule.cs"
#line 683 "WindowModule.cs"
                bool csharp2cuda_temp_59;
#line 683 "WindowModule.cs"
                if (!(((count) <= (0))))
                {
#line 683 "WindowModule.cs"
                    csharp2cuda_temp_59 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 683 "WindowModule.cs"
                    csharp2cuda_temp_59 = true;
                }
#line 683 "WindowModule.cs"
                bool csharp2cuda_temp_60;
#line 683 "WindowModule.cs"
                if (!(csharp2cuda_temp_59))
                {
#line 683 "WindowModule.cs"
                    csharp2cuda_temp_60 = ((probability) < (0.0f));
                }
                else
                {
#line 683 "WindowModule.cs"
                    csharp2cuda_temp_60 = true;
                }
#line 683 "WindowModule.cs"
                bool csharp2cuda_temp_61;
#line 683 "WindowModule.cs"
                if (!(csharp2cuda_temp_60))
                {
#line 683 "WindowModule.cs"
                    csharp2cuda_temp_61 = ((probability) > (1.0f));
                }
                else
                {
#line 683 "WindowModule.cs"
                    csharp2cuda_temp_61 = true;
                }
                if (csharp2cuda_temp_61)
                {
#line 684 "WindowModule.cs"
                    return false;
                }
#line 685 "WindowModule.cs"
#line 685 "WindowModule.cs"
                float* csharp2cuda_temp_62 = value;
#line 685 "WindowModule.cs"
                float csharp2cuda_temp_63 = mathblocks_quantile_values(a, count, scratch, probability);
                (*(csharp2cuda_temp_62) = csharp2cuda_temp_63);
#line 686 "WindowModule.cs"
                break;
            }
#line 688 "WindowModule.cs"
        case 49:
        case 50:
#line 690 "WindowModule.cs"
            return mathblocks_vector_arg_extreme_value(a, count, ((source) == (49)), value);
#line 691 "WindowModule.cs"
        case 51:
#line 692 "WindowModule.cs"
#line 692 "WindowModule.cs"
            float* csharp2cuda_temp_64 = value;
            (*(csharp2cuda_temp_64) = mathblocks_vector_rank_at(a, count, csharp2cuda_i32_sub(count, 1)));
#line 693 "WindowModule.cs"
            return true;
#line 694 "WindowModule.cs"
        case 52:
#line 695 "WindowModule.cs"
            return mathblocks_window_standardize_last(a, count, value);
#line 696 "WindowModule.cs"
        default:
#line 697 "WindowModule.cs"
            return false;
    }
#line 699 "WindowModule.cs"
#line 699 "WindowModule.cs"
    float csharp2cuda_temp_65 = *(value);
    return isfinite(csharp2cuda_temp_65);
}