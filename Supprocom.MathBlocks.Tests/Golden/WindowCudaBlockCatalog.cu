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

#line 964 "WindowModule.cs"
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

#line 1274 "WindowModule.cs"
__device__ void mathblocks_window_clear_owned(
    const float* a,
    int first_row,
    int last_row,
    MathBlockSlot* output);

#line 1513 "WindowModule.cs"
__device__ void mathblocks_window_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 264 "WindowModule.cs"
__device__ bool mathblocks_window_distance_correlation(
    const float* left_values,
    const float* right_values,
    int count,
    float* row_means,
    float* value);

#line 239 "WindowModule.cs"
__device__ float mathblocks_window_distance_row_means(
    const float* values,
    int count,
    float* row_means);

#line 920 "WindowModule.cs"
__device__ void mathblocks_window_divide_by_integer(float h, float l, int width, float* qh, float* ql);

#line 667 "WindowModule.cs"
__device__ void mathblocks_window_exact_add(long long* accumulator, float value, int shift, bool subtract);

#line 710 "WindowModule.cs"
__device__ void mathblocks_window_exact_add_square(long long* accumulator, float value, bool subtract);

#line 608 "WindowModule.cs"
__device__ int mathblocks_window_exact_add_to(long long* target, float value, int shift, bool subtract);

#line 771 "WindowModule.cs"
__device__ bool mathblocks_window_exact_any_below(const long long* value, int lowest, int position);

#line 757 "WindowModule.cs"
__device__ long long mathblocks_window_exact_bits(const long long* value, int position, int count);

#line 646 "WindowModule.cs"
__device__ long long mathblocks_window_exact_carry(long long* target, int first, int last);

#line 597 "WindowModule.cs"
__device__ void mathblocks_window_exact_clear(long long* accumulator);

#line 737 "WindowModule.cs"
__device__ int mathblocks_window_exact_load(long long* accumulator, bool* negative);

#line 660 "WindowModule.cs"
__device__ void mathblocks_window_exact_negate(long long* target, int first, int last);

#line 823 "WindowModule.cs"
__device__ void mathblocks_window_exact_read_pair(long long* accumulator, float* high, float* low, bool* zero);

#line 864 "WindowModule.cs"
__device__ float mathblocks_window_exact_read_quotient(long long* accumulator, int divisor);

#line 787 "WindowModule.cs"
__device__ float mathblocks_window_exact_round(const long long* value, int lowest, int top, bool sticky);

#line 901 "WindowModule.cs"
__device__ void mathblocks_window_fast_two_sum(float a, float b, float* s, float* e);

#line 954 "WindowModule.cs"
__device__ bool mathblocks_window_in_range(float value, float largest);

#line 1255 "WindowModule.cs"
__device__ long long mathblocks_window_masked_scratch_count(int index, int width);

#line 1150 "WindowModule.cs"
__device__ int mathblocks_window_masked_source(int index);

#line 591 "WindowModule.cs"
__device__ float mathblocks_window_power_of_two(int exponent);

#line 1134 "WindowModule.cs"
__device__ void mathblocks_window_publish(MathBlockSlot* output, bool valid, int count, int thread);

#line 1298 "WindowModule.cs"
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

#line 303 "WindowModule.cs"
__device__ float mathblocks_window_scratch_median(float* scratch, int count);

#line 178 "WindowModule.cs"
__device__ int mathblocks_window_series_count(int source);

#line 1073 "WindowModule.cs"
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

#line 686 "WindowModule.cs"
__device__ void mathblocks_window_split(float a, float* high, float* low);

#line 909 "WindowModule.cs"
__device__ void mathblocks_window_square(float h, float l, float* sh, float* sl);

#line 312 "WindowModule.cs"
__device__ bool mathblocks_window_standardize_last(
    const float* values,
    int count,
    float* value);

#line 933 "WindowModule.cs"
__device__ float mathblocks_window_subtract_rounded(float ah, float al, float bh, float bl);

#line 695 "WindowModule.cs"
__device__ void mathblocks_window_two_product(float a, float b, float* p, float* e);

#line 892 "WindowModule.cs"
__device__ void mathblocks_window_two_sum(float a, float b, float* s, float* e);

#line 345 "WindowModule.cs"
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

#line 964 "WindowModule.cs"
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
#line 976 "WindowModule.cs"
{
#line 977 "WindowModule.cs"
    bool variance = ((source) >= (55));
#line 978 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 978 "WindowModule.cs"
    if (!(((source) == (56))))
    {
#line 978 "WindowModule.cs"
        csharp2cuda_temp_0 = ((source) == (58));
    }
    else
    {
#line 978 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 978 "WindowModule.cs"
    bool sample = csharp2cuda_temp_0;
#line 979 "WindowModule.cs"
    bool deviation = ((source) >= (57));
#line 980 "WindowModule.cs"
    long long* first = scratch;
#line 981 "WindowModule.cs"
    long long* second = csharp2cuda_pointer_add(scratch, 59);
#line 982 "WindowModule.cs"
    mathblocks_window_exact_clear(first);
#line 983 "WindowModule.cs"
    if (variance)
    {
#line 984 "WindowModule.cs"
        mathblocks_window_exact_clear(second);
    }
#line 985 "WindowModule.cs"
    float csharp2cuda_temp_1;
#line 985 "WindowModule.cs"
    if (sample)
    {
#line 985 "WindowModule.cs"
        csharp2cuda_temp_1 = __fsub_rn(((float)(width)), 1.0f);
    }
    else
    {
#line 985 "WindowModule.cs"
        csharp2cuda_temp_1 = ((float)(width));
    }
#line 985 "WindowModule.cs"
    float divisor = csharp2cuda_temp_1;
#line 986 "WindowModule.cs"
    int csharp2cuda_temp_2;
#line 986 "WindowModule.cs"
    if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1)) < (0)))
    {
#line 986 "WindowModule.cs"
        csharp2cuda_temp_2 = 0;
    }
    else
    {
#line 986 "WindowModule.cs"
        csharp2cuda_temp_2 = csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1);
    }
#line 986 "WindowModule.cs"
    int begin = csharp2cuda_temp_2;
#line 987 "WindowModule.cs"
    int changes = 0;
#line 988 "WindowModule.cs"
    {
#line 988 "WindowModule.cs"
        int row = begin;
        while (true)
        {
            if (!(((row) < (last_row))))
                break;
#line 989 "WindowModule.cs"
            {
#line 990 "WindowModule.cs"
#line 990 "WindowModule.cs"
                float csharp2cuda_temp_4 = (x)[row];
                mathblocks_window_exact_add(first, csharp2cuda_temp_4, 0, false);
#line 991 "WindowModule.cs"
                if (variance)
#line 992 "WindowModule.cs"
                {
#line 993 "WindowModule.cs"
#line 993 "WindowModule.cs"
                    float csharp2cuda_temp_5 = (x)[row];
                    mathblocks_window_exact_add_square(second, csharp2cuda_temp_5, false);
#line 994 "WindowModule.cs"
#line 994 "WindowModule.cs"
                    bool csharp2cuda_temp_6;
#line 994 "WindowModule.cs"
                    if (((row) > (begin)))
                    {
#line 994 "WindowModule.cs"
                        float csharp2cuda_temp_7 = (x)[row];
#line 994 "WindowModule.cs"
                        float csharp2cuda_temp_8 = (x)[csharp2cuda_i32_sub(row, 1)];
#line 994 "WindowModule.cs"
                        csharp2cuda_temp_6 = ((csharp2cuda_temp_7) != (csharp2cuda_temp_8));
                    }
                    else
                    {
#line 994 "WindowModule.cs"
                        csharp2cuda_temp_6 = false;
                    }
                    if (csharp2cuda_temp_6)
                    {
#line 995 "WindowModule.cs"
#line 995 "WindowModule.cs"
                        int* csharp2cuda_temp_9 = &(changes);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
                    }
                }
#line 997 "WindowModule.cs"
                if (((csharp2cuda_i32_sub(row, width)) >= (begin)))
#line 998 "WindowModule.cs"
                {
#line 999 "WindowModule.cs"
#line 999 "WindowModule.cs"
                    float csharp2cuda_temp_10 = (x)[csharp2cuda_i32_sub(row, width)];
                    mathblocks_window_exact_add(first, csharp2cuda_temp_10, 0, true);
#line 1000 "WindowModule.cs"
                    if (variance)
#line 1001 "WindowModule.cs"
                    {
#line 1002 "WindowModule.cs"
#line 1002 "WindowModule.cs"
                        float csharp2cuda_temp_11 = (x)[csharp2cuda_i32_sub(row, width)];
                        mathblocks_window_exact_add_square(second, csharp2cuda_temp_11, true);
#line 1003 "WindowModule.cs"
#line 1003 "WindowModule.cs"
                        float csharp2cuda_temp_12 = (x)[csharp2cuda_i32_add(csharp2cuda_i32_sub(row, width), 1)];
#line 1003 "WindowModule.cs"
                        float csharp2cuda_temp_13 = (x)[csharp2cuda_i32_sub(row, width)];
                        if (((csharp2cuda_temp_12) != (csharp2cuda_temp_13)))
                        {
#line 1004 "WindowModule.cs"
#line 1004 "WindowModule.cs"
                            int* csharp2cuda_temp_14 = &(changes);
                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_14));
                        }
                    }
                }
#line 1007 "WindowModule.cs"
                if (((row) < (first_row)))
                {
#line 1008 "WindowModule.cs"
                    goto csharp2cuda_for_continue_0;
                }
#line 1009 "WindowModule.cs"
                bool computed = false;
#line 1010 "WindowModule.cs"
                float value = 0.0f;
#line 1011 "WindowModule.cs"
                if (((row) >= (csharp2cuda_i32_sub(width, 1))))
#line 1012 "WindowModule.cs"
                {
#line 1013 "WindowModule.cs"
                    if ((!(variance)))
#line 1014 "WindowModule.cs"
                    {
#line 1015 "WindowModule.cs"
                        float low = 0.0f;
#line 1016 "WindowModule.cs"
                        bool zero = true;
#line 1017 "WindowModule.cs"
                        if (((source) == (54)))
                        {
#line 1018 "WindowModule.cs"
#line 1018 "WindowModule.cs"
                            float* csharp2cuda_temp_15 = &(value);
#line 1018 "WindowModule.cs"
                            float csharp2cuda_temp_16 = mathblocks_window_exact_read_quotient(first, width);
                            (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
                        }
                        else
                        {
#line 1020 "WindowModule.cs"
#line 1020 "WindowModule.cs"
                            float* csharp2cuda_temp_17 = &(value);
#line 1020 "WindowModule.cs"
                            float* csharp2cuda_temp_18 = &(low);
#line 1020 "WindowModule.cs"
                            bool* csharp2cuda_temp_19 = &(zero);
                            mathblocks_window_exact_read_pair(first, csharp2cuda_temp_17, csharp2cuda_temp_18, csharp2cuda_temp_19);
                        }
#line 1021 "WindowModule.cs"
#line 1021 "WindowModule.cs"
                        bool* csharp2cuda_temp_20 = &(computed);
                        (*(csharp2cuda_temp_20) = isfinite(value));
                    }
                    else
#line 1024 "WindowModule.cs"
                    {
#line 1025 "WindowModule.cs"
                        float moment = 0.0f;
#line 1026 "WindowModule.cs"
                        bool in_range = true;
#line 1027 "WindowModule.cs"
                        if (((changes) != (0)))
#line 1028 "WindowModule.cs"
                        {
#line 1029 "WindowModule.cs"
                            float s1h = 0.0f;
#line 1030 "WindowModule.cs"
                            float s1l = 0.0f;
#line 1031 "WindowModule.cs"
                            float s2h = 0.0f;
#line 1032 "WindowModule.cs"
                            float s2l = 0.0f;
#line 1033 "WindowModule.cs"
                            float qh = 0.0f;
#line 1034 "WindowModule.cs"
                            float ql = 0.0f;
#line 1035 "WindowModule.cs"
                            float rh = 0.0f;
#line 1036 "WindowModule.cs"
                            float rl = 0.0f;
#line 1037 "WindowModule.cs"
                            bool s1_zero = true;
#line 1038 "WindowModule.cs"
                            bool s2_zero = true;
#line 1039 "WindowModule.cs"
#line 1039 "WindowModule.cs"
                            float* csharp2cuda_temp_21 = &(s1h);
#line 1039 "WindowModule.cs"
                            float* csharp2cuda_temp_22 = &(s1l);
#line 1039 "WindowModule.cs"
                            bool* csharp2cuda_temp_23 = &(s1_zero);
                            mathblocks_window_exact_read_pair(first, csharp2cuda_temp_21, csharp2cuda_temp_22, csharp2cuda_temp_23);
#line 1040 "WindowModule.cs"
#line 1040 "WindowModule.cs"
                            float* csharp2cuda_temp_24 = &(s2h);
#line 1040 "WindowModule.cs"
                            float* csharp2cuda_temp_25 = &(s2l);
#line 1040 "WindowModule.cs"
                            bool* csharp2cuda_temp_26 = &(s2_zero);
                            mathblocks_window_exact_read_pair(second, csharp2cuda_temp_24, csharp2cuda_temp_25, csharp2cuda_temp_26);
#line 1041 "WindowModule.cs"
#line 1041 "WindowModule.cs"
                            float* csharp2cuda_temp_27 = &(qh);
#line 1041 "WindowModule.cs"
                            float* csharp2cuda_temp_28 = &(ql);
                            mathblocks_window_square(s1h, s1l, csharp2cuda_temp_27, csharp2cuda_temp_28);
#line 1042 "WindowModule.cs"
#line 1042 "WindowModule.cs"
                            float* csharp2cuda_temp_29 = &(rh);
#line 1042 "WindowModule.cs"
                            float* csharp2cuda_temp_30 = &(rl);
                            mathblocks_window_divide_by_integer(qh, ql, width, csharp2cuda_temp_29, csharp2cuda_temp_30);
#line 1043 "WindowModule.cs"
#line 1043 "WindowModule.cs"
                            float* csharp2cuda_temp_31 = &(moment);
#line 1043 "WindowModule.cs"
                            float csharp2cuda_temp_32 = mathblocks_window_subtract_rounded(s2h, s2l, rh, rl);
                            (*(csharp2cuda_temp_31) = csharp2cuda_temp_32);
#line 1044 "WindowModule.cs"
                            float largest = __int_as_float(2139095039);
#line 1045 "WindowModule.cs"
#line 1045 "WindowModule.cs"
                            bool csharp2cuda_temp_33;
#line 1045 "WindowModule.cs"
                            if (!((!(mathblocks_window_in_range(s2h, largest)))))
                            {
#line 1045 "WindowModule.cs"
                                csharp2cuda_temp_33 = (!(mathblocks_window_in_range(qh, largest)));
                            }
                            else
                            {
#line 1045 "WindowModule.cs"
                                csharp2cuda_temp_33 = true;
                            }
#line 1045 "WindowModule.cs"
                            bool csharp2cuda_temp_34;
#line 1045 "WindowModule.cs"
                            if (!(csharp2cuda_temp_33))
                            {
#line 1045 "WindowModule.cs"
                                csharp2cuda_temp_34 = (!(mathblocks_window_in_range(rh, mathblocks_window_power_of_two(115))));
                            }
                            else
                            {
#line 1045 "WindowModule.cs"
                                csharp2cuda_temp_34 = true;
                            }
#line 1045 "WindowModule.cs"
                            bool csharp2cuda_temp_35;
#line 1045 "WindowModule.cs"
                            if (!(csharp2cuda_temp_34))
                            {
#line 1048 "WindowModule.cs"
                                bool csharp2cuda_temp_36;
#line 1048 "WindowModule.cs"
                                if (((s2h) == (0.0f)))
                                {
#line 1048 "WindowModule.cs"
                                    csharp2cuda_temp_36 = (!(s2_zero));
                                }
                                else
                                {
#line 1048 "WindowModule.cs"
                                    csharp2cuda_temp_36 = false;
                                }
#line 1045 "WindowModule.cs"
                                csharp2cuda_temp_35 = csharp2cuda_temp_36;
                            }
                            else
                            {
#line 1045 "WindowModule.cs"
                                csharp2cuda_temp_35 = true;
                            }
#line 1045 "WindowModule.cs"
                            bool csharp2cuda_temp_37;
#line 1045 "WindowModule.cs"
                            if (!(csharp2cuda_temp_35))
                            {
#line 1048 "WindowModule.cs"
                                bool csharp2cuda_temp_38;
#line 1048 "WindowModule.cs"
                                if (((qh) == (0.0f)))
                                {
#line 1048 "WindowModule.cs"
                                    csharp2cuda_temp_38 = ((s1h) != (0.0f));
                                }
                                else
                                {
#line 1048 "WindowModule.cs"
                                    csharp2cuda_temp_38 = false;
                                }
#line 1045 "WindowModule.cs"
                                csharp2cuda_temp_37 = csharp2cuda_temp_38;
                            }
                            else
                            {
#line 1045 "WindowModule.cs"
                                csharp2cuda_temp_37 = true;
                            }
#line 1045 "WindowModule.cs"
                            bool csharp2cuda_temp_39;
#line 1045 "WindowModule.cs"
                            if (!(csharp2cuda_temp_37))
                            {
#line 1049 "WindowModule.cs"
                                bool csharp2cuda_temp_40;
#line 1049 "WindowModule.cs"
                                if (((moment) > (0.0f)))
                                {
#line 1049 "WindowModule.cs"
                                    csharp2cuda_temp_40 = ((moment) < (mathblocks_window_power_of_two(csharp2cuda_i32_neg(101))));
                                }
                                else
                                {
#line 1049 "WindowModule.cs"
                                    csharp2cuda_temp_40 = false;
                                }
#line 1045 "WindowModule.cs"
                                csharp2cuda_temp_39 = csharp2cuda_temp_40;
                            }
                            else
                            {
#line 1045 "WindowModule.cs"
                                csharp2cuda_temp_39 = true;
                            }
                            if (csharp2cuda_temp_39)
                            {
#line 1050 "WindowModule.cs"
#line 1050 "WindowModule.cs"
                                bool* csharp2cuda_temp_41 = &(in_range);
                                (*(csharp2cuda_temp_41) = false);
                            }
                            else
                            {
#line 1051 "WindowModule.cs"
                                if (((moment) <= (0.0f)))
                                {
#line 1052 "WindowModule.cs"
#line 1052 "WindowModule.cs"
                                    float* csharp2cuda_temp_42 = &(moment);
                                    (*(csharp2cuda_temp_42) = 0.0f);
                                }
                            }
                        }
#line 1054 "WindowModule.cs"
#line 1054 "WindowModule.cs"
                        float* csharp2cuda_temp_43 = &(value);
#line 1054 "WindowModule.cs"
                        float csharp2cuda_temp_44 = __fdiv_rn(moment, divisor);
                        (*(csharp2cuda_temp_43) = csharp2cuda_temp_44);
#line 1055 "WindowModule.cs"
                        if (deviation)
                        {
#line 1056 "WindowModule.cs"
#line 1056 "WindowModule.cs"
                            float* csharp2cuda_temp_45 = &(value);
                            (*(csharp2cuda_temp_45) = mathblocks_square_root(value));
                        }
#line 1057 "WindowModule.cs"
#line 1057 "WindowModule.cs"
                        bool* csharp2cuda_temp_46 = &(computed);
#line 1057 "WindowModule.cs"
                        bool csharp2cuda_temp_47;
#line 1057 "WindowModule.cs"
                        if (in_range)
                        {
#line 1057 "WindowModule.cs"
                            csharp2cuda_temp_47 = isfinite(value);
                        }
                        else
                        {
#line 1057 "WindowModule.cs"
                            csharp2cuda_temp_47 = false;
                        }
                        (*(csharp2cuda_temp_46) = csharp2cuda_temp_47);
                    }
                }
#line 1060 "WindowModule.cs"
                if (sibling)
                {
#line 1061 "WindowModule.cs"
#line 1061 "WindowModule.cs"
                    int* csharp2cuda_temp_48 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_48) = computed);
                }
                else
                {
#line 1063 "WindowModule.cs"
#line 1063 "WindowModule.cs"
                    float* csharp2cuda_temp_49 = &((result)[row]);
#line 1063 "WindowModule.cs"
                    float csharp2cuda_temp_50;
#line 1063 "WindowModule.cs"
                    if (computed)
                    {
#line 1063 "WindowModule.cs"
                        csharp2cuda_temp_50 = value;
                    }
                    else
                    {
#line 1063 "WindowModule.cs"
                        csharp2cuda_temp_50 = fill;
                    }
                    (*(csharp2cuda_temp_49) = csharp2cuda_temp_50);
                }
            }
            csharp2cuda_for_continue_0:
#line 988 "WindowModule.cs"
            int* csharp2cuda_temp_3 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
        }
    }
}

#line 1274 "WindowModule.cs"
__device__ void mathblocks_window_clear_owned(
    const float* a,
    int first_row,
    int last_row,
    MathBlockSlot* output)
#line 1280 "WindowModule.cs"
{
#line 1281 "WindowModule.cs"
    bool finite = true;
#line 1282 "WindowModule.cs"
    {
#line 1282 "WindowModule.cs"
        int row = first_row;
        while (true)
        {
            if (!(((row) < (last_row))))
                break;
#line 1283 "WindowModule.cs"
#line 1283 "WindowModule.cs"
            bool* csharp2cuda_temp_1 = &(finite);
#line 1283 "WindowModule.cs"
            bool csharp2cuda_temp_2;
#line 1283 "WindowModule.cs"
            if (finite)
            {
#line 1283 "WindowModule.cs"
                float csharp2cuda_temp_3 = (a)[row];
#line 1283 "WindowModule.cs"
                csharp2cuda_temp_2 = isfinite(csharp2cuda_temp_3);
            }
            else
            {
#line 1283 "WindowModule.cs"
                csharp2cuda_temp_2 = false;
            }
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 1282 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 1284 "WindowModule.cs"
    if ((!(finite)))
    {
#line 1285 "WindowModule.cs"
        atomicExch(&((output)->valid), 0);
    }
}

#line 1513 "WindowModule.cs"
__device__ void mathblocks_window_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 1519 "WindowModule.cs"
{
#line 1520 "WindowModule.cs"
    mathblocks_window_run(opcode, inputs, input_count, output, threadIdx.x, blockDim.x, csharp2cuda_i32_neg(1), 0);
}

#line 264 "WindowModule.cs"
__device__ bool mathblocks_window_distance_correlation(
    const float* left_values,
    const float* right_values,
    int count,
    float* row_means,
    float* value)
#line 271 "WindowModule.cs"
{
#line 272 "WindowModule.cs"
    if (((count) <= (0)))
    {
#line 273 "WindowModule.cs"
        return false;
    }
#line 274 "WindowModule.cs"
    float* left_means = row_means;
#line 275 "WindowModule.cs"
    float* right_means = csharp2cuda_pointer_add(row_means, count);
#line 276 "WindowModule.cs"
    float left_total = mathblocks_window_distance_row_means(left_values, count, left_means);
#line 277 "WindowModule.cs"
    float right_total = mathblocks_window_distance_row_means(right_values, count, right_means);
#line 278 "WindowModule.cs"
    float covariance_square = 0.0f;
#line 279 "WindowModule.cs"
    float left_variance_square = 0.0f;
#line 280 "WindowModule.cs"
    float right_variance_square = 0.0f;
#line 281 "WindowModule.cs"
    {
#line 281 "WindowModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 282 "WindowModule.cs"
            {
#line 283 "WindowModule.cs"
                {
#line 283 "WindowModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (count))))
                            break;
#line 284 "WindowModule.cs"
                        {
#line 285 "WindowModule.cs"
                            float csharp2cuda_temp_2 = (left_values)[row];
#line 285 "WindowModule.cs"
                            float csharp2cuda_temp_3 = (left_values)[column];
#line 286 "WindowModule.cs"
                            float csharp2cuda_temp_4 = (left_means)[row];
#line 286 "WindowModule.cs"
                            float csharp2cuda_temp_5 = (left_means)[column];
#line 285 "WindowModule.cs"
                            float left = __fsub_rn(fabsf(__fsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3)), __fsub_rn(__fadd_rn(csharp2cuda_temp_4, csharp2cuda_temp_5), left_total));
#line 287 "WindowModule.cs"
                            float csharp2cuda_temp_6 = (right_values)[row];
#line 287 "WindowModule.cs"
                            float csharp2cuda_temp_7 = (right_values)[column];
#line 288 "WindowModule.cs"
                            float csharp2cuda_temp_8 = (right_means)[row];
#line 288 "WindowModule.cs"
                            float csharp2cuda_temp_9 = (right_means)[column];
#line 287 "WindowModule.cs"
                            float right = __fsub_rn(fabsf(__fsub_rn(csharp2cuda_temp_6, csharp2cuda_temp_7)), __fsub_rn(__fadd_rn(csharp2cuda_temp_8, csharp2cuda_temp_9), right_total));
#line 289 "WindowModule.cs"
#line 289 "WindowModule.cs"
                            float* csharp2cuda_temp_10 = &(covariance_square);
#line 289 "WindowModule.cs"
                            float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
                            (*(csharp2cuda_temp_10) = __fadd_rn(csharp2cuda_temp_11, __fmul_rn(left, right)));
#line 290 "WindowModule.cs"
#line 290 "WindowModule.cs"
                            float* csharp2cuda_temp_12 = &(left_variance_square);
#line 290 "WindowModule.cs"
                            float csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
                            (*(csharp2cuda_temp_12) = __fadd_rn(csharp2cuda_temp_13, __fmul_rn(left, left)));
#line 291 "WindowModule.cs"
#line 291 "WindowModule.cs"
                            float* csharp2cuda_temp_14 = &(right_variance_square);
#line 291 "WindowModule.cs"
                            float csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
                            (*(csharp2cuda_temp_14) = __fadd_rn(csharp2cuda_temp_15, __fmul_rn(right, right)));
                        }
#line 283 "WindowModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
                    }
                }
            }
#line 281 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 294 "WindowModule.cs"
#line 294 "WindowModule.cs"
    float* csharp2cuda_temp_16 = &(covariance_square);
#line 294 "WindowModule.cs"
    float csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
    (*(csharp2cuda_temp_16) = __fdiv_rn(csharp2cuda_temp_17, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 295 "WindowModule.cs"
#line 295 "WindowModule.cs"
    float* csharp2cuda_temp_18 = &(left_variance_square);
#line 295 "WindowModule.cs"
    float csharp2cuda_temp_19 = *(csharp2cuda_temp_18);
    (*(csharp2cuda_temp_18) = __fdiv_rn(csharp2cuda_temp_19, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 296 "WindowModule.cs"
#line 296 "WindowModule.cs"
    float* csharp2cuda_temp_20 = &(right_variance_square);
#line 296 "WindowModule.cs"
    float csharp2cuda_temp_21 = *(csharp2cuda_temp_20);
    (*(csharp2cuda_temp_20) = __fdiv_rn(csharp2cuda_temp_21, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 297 "WindowModule.cs"
#line 297 "WindowModule.cs"
    float* csharp2cuda_temp_22 = value;
    (*(csharp2cuda_temp_22) = mathblocks_statistics_distance_correlation_value(covariance_square, left_variance_square, right_variance_square));
#line 299 "WindowModule.cs"
#line 299 "WindowModule.cs"
    float csharp2cuda_temp_23 = *(value);
    return isfinite(csharp2cuda_temp_23);
}

#line 239 "WindowModule.cs"
__device__ float mathblocks_window_distance_row_means(
    const float* values,
    int count,
    float* row_means)
#line 244 "WindowModule.cs"
{
#line 245 "WindowModule.cs"
    float total_mean = 0.0f;
#line 246 "WindowModule.cs"
    {
#line 246 "WindowModule.cs"
        int row = 0;
        while (true)
        {
            if (!(((row) < (count))))
                break;
#line 247 "WindowModule.cs"
            {
#line 248 "WindowModule.cs"
#line 248 "WindowModule.cs"
                float* csharp2cuda_temp_1 = &((row_means)[row]);
                (*(csharp2cuda_temp_1) = 0.0f);
#line 249 "WindowModule.cs"
                {
#line 249 "WindowModule.cs"
                    int column = 0;
                    while (true)
                    {
                        if (!(((column) < (count))))
                            break;
#line 250 "WindowModule.cs"
                        {
#line 251 "WindowModule.cs"
                            float csharp2cuda_temp_3 = (values)[row];
#line 251 "WindowModule.cs"
                            float csharp2cuda_temp_4 = (values)[column];
#line 251 "WindowModule.cs"
                            float distance = fabsf(__fsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 252 "WindowModule.cs"
#line 252 "WindowModule.cs"
                            float* csharp2cuda_temp_5 = &((row_means)[row]);
#line 252 "WindowModule.cs"
                            float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
                            (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, distance));
#line 253 "WindowModule.cs"
#line 253 "WindowModule.cs"
                            float* csharp2cuda_temp_7 = &(total_mean);
#line 253 "WindowModule.cs"
                            float csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
                            (*(csharp2cuda_temp_7) = __fadd_rn(csharp2cuda_temp_8, distance));
                        }
#line 249 "WindowModule.cs"
                        int* csharp2cuda_temp_2 = &(column);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
                    }
                }
#line 255 "WindowModule.cs"
#line 255 "WindowModule.cs"
                float* csharp2cuda_temp_9 = &((row_means)[row]);
#line 255 "WindowModule.cs"
                float csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
                (*(csharp2cuda_temp_9) = __fdiv_rn(csharp2cuda_temp_10, ((float)(count))));
            }
#line 246 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 257 "WindowModule.cs"
#line 257 "WindowModule.cs"
    float* csharp2cuda_temp_11 = &(total_mean);
#line 257 "WindowModule.cs"
    float csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
    (*(csharp2cuda_temp_11) = __fdiv_rn(csharp2cuda_temp_12, ((float)(csharp2cuda_i32_mul(count, count)))));
#line 258 "WindowModule.cs"
    return total_mean;
}

#line 920 "WindowModule.cs"
__device__ void mathblocks_window_divide_by_integer(float h, float l, int width, float* qh, float* ql)
#line 922 "WindowModule.cs"
{
#line 923 "WindowModule.cs"
    float divisor = ((float)(width));
#line 924 "WindowModule.cs"
    float high = __fdiv_rn(h, divisor);
#line 925 "WindowModule.cs"
    float p = 0.0f;
#line 926 "WindowModule.cs"
    float e = 0.0f;
#line 927 "WindowModule.cs"
#line 927 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &(p);
#line 927 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(e);
    mathblocks_window_two_product(high, divisor, csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 928 "WindowModule.cs"
    float low = __fdiv_rn(__fadd_rn(__fsub_rn(__fsub_rn(h, p), e), l), divisor);
#line 929 "WindowModule.cs"
    mathblocks_window_fast_two_sum(high, low, qh, ql);
}

#line 667 "WindowModule.cs"
__device__ void mathblocks_window_exact_add(long long* accumulator, float value, int shift, bool subtract)
#line 669 "WindowModule.cs"
{
#line 670 "WindowModule.cs"
    if (((value) == (0.0f)))
    {
#line 671 "WindowModule.cs"
        return;
    }
#line 672 "WindowModule.cs"
    int index = mathblocks_window_exact_add_to(accumulator, value, shift, subtract);
#line 673 "WindowModule.cs"
#line 673 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (accumulator)[56];
    if (((((long long)(index))) < (csharp2cuda_temp_0)))
    {
#line 674 "WindowModule.cs"
#line 674 "WindowModule.cs"
        long long* csharp2cuda_temp_1 = &((accumulator)[56]);
        (*(csharp2cuda_temp_1) = ((long long)(index)));
    }
#line 675 "WindowModule.cs"
#line 675 "WindowModule.cs"
    long long csharp2cuda_temp_2 = (accumulator)[57];
    if (((((long long)(csharp2cuda_i32_add(index, 1)))) > (csharp2cuda_temp_2)))
    {
#line 676 "WindowModule.cs"
#line 676 "WindowModule.cs"
        long long* csharp2cuda_temp_3 = &((accumulator)[57]);
        (*(csharp2cuda_temp_3) = ((long long)(csharp2cuda_i32_add(index, 1))));
    }
#line 677 "WindowModule.cs"
#line 677 "WindowModule.cs"
    long long* csharp2cuda_temp_4 = &((accumulator)[58]);
#line 677 "WindowModule.cs"
    long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
    (*(csharp2cuda_temp_4) = csharp2cuda_i64_add(csharp2cuda_temp_5, 1LL));
#line 678 "WindowModule.cs"
#line 678 "WindowModule.cs"
    long long csharp2cuda_temp_6 = (accumulator)[58];
    if (((csharp2cuda_temp_6) == (134217728LL)))
#line 679 "WindowModule.cs"
    {
#line 680 "WindowModule.cs"
#line 680 "WindowModule.cs"
        long long csharp2cuda_temp_7 = (accumulator)[56];
#line 680 "WindowModule.cs"
        long long csharp2cuda_temp_8 = (accumulator)[57];
        mathblocks_window_exact_carry(accumulator, csharp2cuda_i32_from_bits(csharp2cuda_temp_7), csharp2cuda_i32_from_bits(csharp2cuda_temp_8));
#line 681 "WindowModule.cs"
#line 681 "WindowModule.cs"
        long long* csharp2cuda_temp_9 = &((accumulator)[57]);
#line 681 "WindowModule.cs"
        long long csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
        (*(csharp2cuda_temp_9) = csharp2cuda_i64_add(csharp2cuda_temp_10, 1LL));
#line 682 "WindowModule.cs"
#line 682 "WindowModule.cs"
        long long* csharp2cuda_temp_11 = &((accumulator)[58]);
        (*(csharp2cuda_temp_11) = 0LL);
    }
}

#line 710 "WindowModule.cs"
__device__ void mathblocks_window_exact_add_square(long long* accumulator, float value, bool subtract)
#line 712 "WindowModule.cs"
{
#line 713 "WindowModule.cs"
    if (((value) == (0.0f)))
    {
#line 714 "WindowModule.cs"
        return;
    }
#line 715 "WindowModule.cs"
    float magnitude = fabsf(value);
#line 716 "WindowModule.cs"
    float scaled = value;
#line 717 "WindowModule.cs"
    int shift = 0;
#line 718 "WindowModule.cs"
    if (((magnitude) < (mathblocks_window_power_of_two(csharp2cuda_i32_neg(40)))))
#line 719 "WindowModule.cs"
    {
#line 720 "WindowModule.cs"
#line 720 "WindowModule.cs"
        float* csharp2cuda_temp_0 = &(scaled);
        (*(csharp2cuda_temp_0) = __fmul_rn(value, mathblocks_window_power_of_two(90)));
#line 721 "WindowModule.cs"
#line 721 "WindowModule.cs"
        int* csharp2cuda_temp_1 = &(shift);
        (*(csharp2cuda_temp_1) = csharp2cuda_i32_neg(180));
    }
    else
    {
#line 723 "WindowModule.cs"
        if (((magnitude) > (mathblocks_window_power_of_two(40))))
#line 724 "WindowModule.cs"
        {
#line 725 "WindowModule.cs"
#line 725 "WindowModule.cs"
            float* csharp2cuda_temp_2 = &(scaled);
            (*(csharp2cuda_temp_2) = __fmul_rn(value, mathblocks_window_power_of_two(csharp2cuda_i32_neg(70))));
#line 726 "WindowModule.cs"
#line 726 "WindowModule.cs"
            int* csharp2cuda_temp_3 = &(shift);
            (*(csharp2cuda_temp_3) = 140);
        }
    }
#line 728 "WindowModule.cs"
    float product = 0.0f;
#line 729 "WindowModule.cs"
    float error = 0.0f;
#line 730 "WindowModule.cs"
#line 730 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(product);
#line 730 "WindowModule.cs"
    float* csharp2cuda_temp_5 = &(error);
    mathblocks_window_two_product(scaled, scaled, csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 731 "WindowModule.cs"
    mathblocks_window_exact_add(accumulator, product, shift, subtract);
#line 732 "WindowModule.cs"
    mathblocks_window_exact_add(accumulator, error, shift, subtract);
}

#line 608 "WindowModule.cs"
__device__ int mathblocks_window_exact_add_to(long long* target, float value, int shift, bool subtract)
#line 610 "WindowModule.cs"
{
#line 611 "WindowModule.cs"
    int bits = __float_as_int(value);
#line 612 "WindowModule.cs"
    bool negative = ((((bits) < (0))) != (subtract));
#line 613 "WindowModule.cs"
    int biased = csharp2cuda_i32_and(csharp2cuda_i32_shr(bits, 23), 255);
#line 614 "WindowModule.cs"
    long long significand = ((long long)(csharp2cuda_i32_and(bits, 8388607)));
#line 615 "WindowModule.cs"
    int exponent;
#line 616 "WindowModule.cs"
    if (((biased) == (0)))
#line 617 "WindowModule.cs"
    {
#line 618 "WindowModule.cs"
#line 618 "WindowModule.cs"
        int* csharp2cuda_temp_0 = &(exponent);
        (*(csharp2cuda_temp_0) = csharp2cuda_i32_neg(149));
    }
    else
#line 621 "WindowModule.cs"
    {
#line 622 "WindowModule.cs"
#line 622 "WindowModule.cs"
        long long* csharp2cuda_temp_1 = &(significand);
#line 622 "WindowModule.cs"
        long long csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
        (*(csharp2cuda_temp_1) = csharp2cuda_i64_or(csharp2cuda_temp_2, csharp2cuda_i64_shl(1LL, 23)));
#line 623 "WindowModule.cs"
#line 623 "WindowModule.cs"
        int* csharp2cuda_temp_3 = &(exponent);
        (*(csharp2cuda_temp_3) = csharp2cuda_i32_sub(biased, 150));
    }
#line 625 "WindowModule.cs"
    int position = csharp2cuda_i32_add(csharp2cuda_i32_add(exponent, shift), 352);
#line 626 "WindowModule.cs"
    int index = csharp2cuda_i32_shr(position, 5);
#line 627 "WindowModule.cs"
    int offset = csharp2cuda_i32_and(position, 31);
#line 628 "WindowModule.cs"
    long long shifted = csharp2cuda_i64_shl(significand, offset);
#line 629 "WindowModule.cs"
    long long first = csharp2cuda_i64_and(shifted, 4294967295LL);
#line 630 "WindowModule.cs"
    long long second = csharp2cuda_i64_shr(shifted, 32);
#line 631 "WindowModule.cs"
    if (negative)
#line 632 "WindowModule.cs"
    {
#line 633 "WindowModule.cs"
#line 633 "WindowModule.cs"
        long long* csharp2cuda_temp_4 = &((target)[index]);
#line 633 "WindowModule.cs"
        long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
        (*(csharp2cuda_temp_4) = csharp2cuda_i64_sub(csharp2cuda_temp_5, first));
#line 634 "WindowModule.cs"
#line 634 "WindowModule.cs"
        long long* csharp2cuda_temp_6 = &((target)[csharp2cuda_i32_add(index, 1)]);
#line 634 "WindowModule.cs"
        long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
        (*(csharp2cuda_temp_6) = csharp2cuda_i64_sub(csharp2cuda_temp_7, second));
    }
    else
#line 637 "WindowModule.cs"
    {
#line 638 "WindowModule.cs"
#line 638 "WindowModule.cs"
        long long* csharp2cuda_temp_8 = &((target)[index]);
#line 638 "WindowModule.cs"
        long long csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
        (*(csharp2cuda_temp_8) = csharp2cuda_i64_add(csharp2cuda_temp_9, first));
#line 639 "WindowModule.cs"
#line 639 "WindowModule.cs"
        long long* csharp2cuda_temp_10 = &((target)[csharp2cuda_i32_add(index, 1)]);
#line 639 "WindowModule.cs"
        long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
        (*(csharp2cuda_temp_10) = csharp2cuda_i64_add(csharp2cuda_temp_11, second));
    }
#line 641 "WindowModule.cs"
    return index;
}

#line 771 "WindowModule.cs"
__device__ bool mathblocks_window_exact_any_below(const long long* value, int lowest, int position)
#line 773 "WindowModule.cs"
{
#line 774 "WindowModule.cs"
    int relative = csharp2cuda_i32_add(position, 352);
#line 775 "WindowModule.cs"
    int index = csharp2cuda_i32_shr(relative, 5);
#line 776 "WindowModule.cs"
    int offset = csharp2cuda_i32_and(relative, 31);
#line 777 "WindowModule.cs"
#line 777 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (value)[index];
    if (((csharp2cuda_i64_and(csharp2cuda_temp_0, csharp2cuda_i64_sub(csharp2cuda_i64_shl(1LL, offset), 1LL))) != (0LL)))
    {
#line 778 "WindowModule.cs"
        return true;
    }
#line 779 "WindowModule.cs"
    {
#line 779 "WindowModule.cs"
        int chunk = lowest;
        while (true)
        {
            if (!(((chunk) < (index))))
                break;
#line 780 "WindowModule.cs"
#line 780 "WindowModule.cs"
            long long csharp2cuda_temp_2 = (value)[chunk];
            if (((csharp2cuda_temp_2) != (0LL)))
            {
#line 781 "WindowModule.cs"
                return true;
            }
#line 779 "WindowModule.cs"
            int* csharp2cuda_temp_1 = &(chunk);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 782 "WindowModule.cs"
    return false;
}

#line 757 "WindowModule.cs"
__device__ long long mathblocks_window_exact_bits(const long long* value, int position, int count)
#line 759 "WindowModule.cs"
{
#line 760 "WindowModule.cs"
    int relative = csharp2cuda_i32_add(position, 352);
#line 761 "WindowModule.cs"
    int index = csharp2cuda_i32_shr(relative, 5);
#line 762 "WindowModule.cs"
    int offset = csharp2cuda_i32_and(relative, 31);
#line 763 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (value)[index];
#line 763 "WindowModule.cs"
    long long csharp2cuda_temp_1 = (value)[csharp2cuda_i32_add(index, 1)];
#line 763 "WindowModule.cs"
    unsigned long long word = ((((unsigned long long)(csharp2cuda_temp_0))) | (csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_temp_1)), 32)));
#line 764 "WindowModule.cs"
    unsigned long long result = csharp2cuda_u64_shr(word, offset);
#line 765 "WindowModule.cs"
    if (((offset) != (0)))
    {
#line 766 "WindowModule.cs"
#line 766 "WindowModule.cs"
        unsigned long long* csharp2cuda_temp_2 = &(result);
#line 766 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 766 "WindowModule.cs"
        long long csharp2cuda_temp_4 = (value)[csharp2cuda_i32_add(index, 2)];
        (*(csharp2cuda_temp_2) = ((csharp2cuda_temp_3) | (csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_temp_4)), csharp2cuda_i32_sub(64, offset)))));
    }
#line 767 "WindowModule.cs"
    return csharp2cuda_i64_from_bits(((result) & (((csharp2cuda_u64_shl(1ull, count)) - (1ull)))));
}

#line 646 "WindowModule.cs"
__device__ long long mathblocks_window_exact_carry(long long* target, int first, int last)
#line 648 "WindowModule.cs"
{
#line 649 "WindowModule.cs"
    long long carry = 0LL;
#line 650 "WindowModule.cs"
    {
#line 650 "WindowModule.cs"
        int index = first;
        while (true)
        {
            if (!(((index) <= (last))))
                break;
#line 651 "WindowModule.cs"
            {
#line 652 "WindowModule.cs"
                long long csharp2cuda_temp_1 = (target)[index];
#line 652 "WindowModule.cs"
                long long current = csharp2cuda_i64_add(csharp2cuda_temp_1, carry);
#line 653 "WindowModule.cs"
#line 653 "WindowModule.cs"
                long long* csharp2cuda_temp_2 = &(carry);
                (*(csharp2cuda_temp_2) = csharp2cuda_i64_shr(current, 32));
#line 654 "WindowModule.cs"
#line 654 "WindowModule.cs"
                long long* csharp2cuda_temp_3 = &((target)[index]);
                (*(csharp2cuda_temp_3) = csharp2cuda_i64_and(current, 4294967295LL));
            }
#line 650 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 656 "WindowModule.cs"
#line 656 "WindowModule.cs"
    long long* csharp2cuda_temp_4 = &((target)[csharp2cuda_i32_add(last, 1)]);
#line 656 "WindowModule.cs"
    long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
    (*(csharp2cuda_temp_4) = csharp2cuda_i64_add(csharp2cuda_temp_5, carry));
#line 657 "WindowModule.cs"
    return (target)[csharp2cuda_i32_add(last, 1)];
}

#line 597 "WindowModule.cs"
__device__ void mathblocks_window_exact_clear(long long* accumulator)
#line 599 "WindowModule.cs"
{
#line 600 "WindowModule.cs"
    {
#line 600 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (56))))
                break;
#line 601 "WindowModule.cs"
#line 601 "WindowModule.cs"
            long long* csharp2cuda_temp_1 = &((accumulator)[index]);
            (*(csharp2cuda_temp_1) = 0LL);
#line 600 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 602 "WindowModule.cs"
#line 602 "WindowModule.cs"
    long long* csharp2cuda_temp_2 = &((accumulator)[56]);
    (*(csharp2cuda_temp_2) = 28LL);
#line 603 "WindowModule.cs"
#line 603 "WindowModule.cs"
    long long* csharp2cuda_temp_3 = &((accumulator)[57]);
    (*(csharp2cuda_temp_3) = csharp2cuda_i64_neg(1LL));
#line 604 "WindowModule.cs"
#line 604 "WindowModule.cs"
    long long* csharp2cuda_temp_4 = &((accumulator)[58]);
    (*(csharp2cuda_temp_4) = 0LL);
}

#line 737 "WindowModule.cs"
__device__ int mathblocks_window_exact_load(long long* accumulator, bool* negative)
#line 739 "WindowModule.cs"
{
#line 740 "WindowModule.cs"
    long long* scratch = csharp2cuda_pointer_add(accumulator, 28);
#line 741 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (accumulator)[56];
#line 741 "WindowModule.cs"
    int lowest = csharp2cuda_i32_from_bits(csharp2cuda_temp_0);
#line 742 "WindowModule.cs"
    long long csharp2cuda_temp_1 = (accumulator)[57];
#line 742 "WindowModule.cs"
    int highest = csharp2cuda_i32_from_bits(csharp2cuda_temp_1);
#line 743 "WindowModule.cs"
    {
#line 743 "WindowModule.cs"
        int index = lowest;
        while (true)
        {
            if (!(((index) <= (highest))))
                break;
#line 744 "WindowModule.cs"
#line 744 "WindowModule.cs"
            long long* csharp2cuda_temp_3 = &((scratch)[index]);
#line 744 "WindowModule.cs"
            long long csharp2cuda_temp_4 = (accumulator)[index];
            (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 743 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
#line 745 "WindowModule.cs"
    {
#line 745 "WindowModule.cs"
        int index = csharp2cuda_i32_add(highest, 1);
        while (true)
        {
            if (!(((index) <= (csharp2cuda_i32_add(highest, 4)))))
                break;
#line 746 "WindowModule.cs"
#line 746 "WindowModule.cs"
            long long* csharp2cuda_temp_6 = &((scratch)[index]);
            (*(csharp2cuda_temp_6) = 0LL);
#line 745 "WindowModule.cs"
            int* csharp2cuda_temp_5 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
        }
    }
#line 747 "WindowModule.cs"
#line 747 "WindowModule.cs"
    bool* csharp2cuda_temp_7 = negative;
#line 747 "WindowModule.cs"
    long long csharp2cuda_temp_8 = mathblocks_window_exact_carry(scratch, lowest, highest);
    (*(csharp2cuda_temp_7) = ((csharp2cuda_temp_8) < (0LL)));
#line 748 "WindowModule.cs"
    if (*(negative))
#line 749 "WindowModule.cs"
    {
#line 750 "WindowModule.cs"
        mathblocks_window_exact_negate(scratch, lowest, csharp2cuda_i32_add(highest, 1));
#line 751 "WindowModule.cs"
        mathblocks_window_exact_carry(scratch, lowest, csharp2cuda_i32_add(highest, 1));
    }
#line 753 "WindowModule.cs"
    return csharp2cuda_i32_add(highest, 1);
}

#line 660 "WindowModule.cs"
__device__ void mathblocks_window_exact_negate(long long* target, int first, int last)
#line 662 "WindowModule.cs"
{
#line 663 "WindowModule.cs"
    {
#line 663 "WindowModule.cs"
        int index = first;
        while (true)
        {
            if (!(((index) <= (last))))
                break;
#line 664 "WindowModule.cs"
#line 664 "WindowModule.cs"
            long long* csharp2cuda_temp_1 = &((target)[index]);
#line 664 "WindowModule.cs"
            long long csharp2cuda_temp_2 = (target)[index];
            (*(csharp2cuda_temp_1) = csharp2cuda_i64_neg(csharp2cuda_temp_2));
#line 663 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 823 "WindowModule.cs"
__device__ void mathblocks_window_exact_read_pair(long long* accumulator, float* high, float* low, bool* zero)
#line 825 "WindowModule.cs"
{
#line 826 "WindowModule.cs"
#line 826 "WindowModule.cs"
    float* csharp2cuda_temp_0 = high;
    (*(csharp2cuda_temp_0) = 0.0f);
#line 827 "WindowModule.cs"
#line 827 "WindowModule.cs"
    float* csharp2cuda_temp_1 = low;
    (*(csharp2cuda_temp_1) = 0.0f);
#line 828 "WindowModule.cs"
#line 828 "WindowModule.cs"
    bool* csharp2cuda_temp_2 = zero;
    (*(csharp2cuda_temp_2) = true);
#line 829 "WindowModule.cs"
#line 829 "WindowModule.cs"
    long long csharp2cuda_temp_3 = (accumulator)[57];
    if (((csharp2cuda_temp_3) < (0LL)))
    {
#line 830 "WindowModule.cs"
        return;
    }
#line 831 "WindowModule.cs"
    long long* scratch = csharp2cuda_pointer_add(accumulator, 28);
#line 832 "WindowModule.cs"
    long long csharp2cuda_temp_4 = (accumulator)[56];
#line 832 "WindowModule.cs"
    int lowest = csharp2cuda_i32_from_bits(csharp2cuda_temp_4);
#line 833 "WindowModule.cs"
    bool negative = false;
#line 834 "WindowModule.cs"
    bool* csharp2cuda_temp_5 = &(negative);
#line 834 "WindowModule.cs"
    int top = mathblocks_window_exact_load(accumulator, csharp2cuda_temp_5);
#line 835 "WindowModule.cs"
    {
#line 835 "WindowModule.cs"
        int index = lowest;
        while (true)
        {
            if (!(((index) <= (top))))
                break;
#line 836 "WindowModule.cs"
#line 836 "WindowModule.cs"
            long long csharp2cuda_temp_7 = (scratch)[index];
            if (((csharp2cuda_temp_7) != (0LL)))
            {
#line 837 "WindowModule.cs"
#line 837 "WindowModule.cs"
                bool* csharp2cuda_temp_8 = zero;
                (*(csharp2cuda_temp_8) = false);
            }
#line 835 "WindowModule.cs"
            int* csharp2cuda_temp_6 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 838 "WindowModule.cs"
#line 838 "WindowModule.cs"
    float* csharp2cuda_temp_9 = high;
#line 838 "WindowModule.cs"
    float csharp2cuda_temp_10 = mathblocks_window_exact_round(scratch, lowest, top, false);
    (*(csharp2cuda_temp_9) = csharp2cuda_temp_10);
#line 839 "WindowModule.cs"
#line 839 "WindowModule.cs"
    float csharp2cuda_temp_11 = *(high);
    if ((!(isfinite(csharp2cuda_temp_11))))
#line 840 "WindowModule.cs"
    {
#line 841 "WindowModule.cs"
#line 841 "WindowModule.cs"
        float* csharp2cuda_temp_12 = high;
#line 841 "WindowModule.cs"
        float csharp2cuda_temp_13;
#line 841 "WindowModule.cs"
        if (negative)
        {
#line 841 "WindowModule.cs"
            float csharp2cuda_temp_14 = *(high);
#line 841 "WindowModule.cs"
            csharp2cuda_temp_13 = (-(csharp2cuda_temp_14));
        }
        else
        {
#line 841 "WindowModule.cs"
            csharp2cuda_temp_13 = *(high);
        }
        (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
#line 842 "WindowModule.cs"
        return;
    }
#line 844 "WindowModule.cs"
#line 844 "WindowModule.cs"
    float csharp2cuda_temp_15 = *(high);
    mathblocks_window_exact_add_to(scratch, csharp2cuda_temp_15, 0, true);
#line 845 "WindowModule.cs"
    long long csharp2cuda_temp_16 = mathblocks_window_exact_carry(scratch, lowest, top);
#line 845 "WindowModule.cs"
    bool rest_negative = ((csharp2cuda_temp_16) < (0LL));
#line 846 "WindowModule.cs"
    if (rest_negative)
#line 847 "WindowModule.cs"
    {
#line 848 "WindowModule.cs"
        mathblocks_window_exact_negate(scratch, lowest, csharp2cuda_i32_add(top, 1));
#line 849 "WindowModule.cs"
        mathblocks_window_exact_carry(scratch, lowest, csharp2cuda_i32_add(top, 1));
    }
#line 851 "WindowModule.cs"
#line 851 "WindowModule.cs"
    float* csharp2cuda_temp_17 = low;
#line 851 "WindowModule.cs"
    float csharp2cuda_temp_18 = mathblocks_window_exact_round(scratch, lowest, csharp2cuda_i32_add(top, 1), false);
    (*(csharp2cuda_temp_17) = csharp2cuda_temp_18);
#line 852 "WindowModule.cs"
    if (rest_negative)
    {
#line 853 "WindowModule.cs"
#line 853 "WindowModule.cs"
        float* csharp2cuda_temp_19 = low;
#line 853 "WindowModule.cs"
        float csharp2cuda_temp_20 = *(low);
        (*(csharp2cuda_temp_19) = (-(csharp2cuda_temp_20)));
    }
#line 854 "WindowModule.cs"
    if (negative)
#line 855 "WindowModule.cs"
    {
#line 856 "WindowModule.cs"
#line 856 "WindowModule.cs"
        float* csharp2cuda_temp_21 = high;
#line 856 "WindowModule.cs"
        float csharp2cuda_temp_22 = *(high);
        (*(csharp2cuda_temp_21) = (-(csharp2cuda_temp_22)));
#line 857 "WindowModule.cs"
#line 857 "WindowModule.cs"
        float* csharp2cuda_temp_23 = low;
#line 857 "WindowModule.cs"
        float csharp2cuda_temp_24 = *(low);
        (*(csharp2cuda_temp_23) = (-(csharp2cuda_temp_24)));
    }
}

#line 864 "WindowModule.cs"
__device__ float mathblocks_window_exact_read_quotient(long long* accumulator, int divisor)
#line 866 "WindowModule.cs"
{
#line 867 "WindowModule.cs"
#line 867 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (accumulator)[57];
    if (((csharp2cuda_temp_0) < (0LL)))
    {
#line 868 "WindowModule.cs"
        return 0.0f;
    }
#line 869 "WindowModule.cs"
    long long* scratch = csharp2cuda_pointer_add(accumulator, 28);
#line 870 "WindowModule.cs"
    long long csharp2cuda_temp_1 = (accumulator)[56];
#line 870 "WindowModule.cs"
    int lowest = csharp2cuda_i32_from_bits(csharp2cuda_temp_1);
#line 871 "WindowModule.cs"
    bool negative = false;
#line 872 "WindowModule.cs"
    bool* csharp2cuda_temp_2 = &(negative);
#line 872 "WindowModule.cs"
    int top = mathblocks_window_exact_load(accumulator, csharp2cuda_temp_2);
#line 873 "WindowModule.cs"
    int leading = top;
#line 874 "WindowModule.cs"
    while (true)
    {
#line 874 "WindowModule.cs"
        bool csharp2cuda_temp_3;
#line 874 "WindowModule.cs"
        if (((leading) > (lowest)))
        {
#line 874 "WindowModule.cs"
            long long csharp2cuda_temp_4 = (scratch)[leading];
#line 874 "WindowModule.cs"
            csharp2cuda_temp_3 = ((csharp2cuda_temp_4) == (0LL));
        }
        else
        {
#line 874 "WindowModule.cs"
            csharp2cuda_temp_3 = false;
        }
        if (!(csharp2cuda_temp_3))
            break;
#line 875 "WindowModule.cs"
#line 875 "WindowModule.cs"
        int* csharp2cuda_temp_5 = &(leading);
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
    }
#line 876 "WindowModule.cs"
    int csharp2cuda_temp_6;
#line 876 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(leading, 4)) < (lowest)))
    {
#line 876 "WindowModule.cs"
        csharp2cuda_temp_6 = csharp2cuda_i32_sub(leading, 4);
    }
    else
    {
#line 876 "WindowModule.cs"
        csharp2cuda_temp_6 = lowest;
    }
#line 876 "WindowModule.cs"
    int start = csharp2cuda_temp_6;
#line 877 "WindowModule.cs"
    if (((start) < (0)))
    {
#line 878 "WindowModule.cs"
#line 878 "WindowModule.cs"
        int* csharp2cuda_temp_7 = &(start);
        (*(csharp2cuda_temp_7) = 0);
    }
#line 879 "WindowModule.cs"
    long long remainder = 0LL;
#line 880 "WindowModule.cs"
    {
#line 880 "WindowModule.cs"
        int index = csharp2cuda_i32_add(top, 1);
        while (true)
        {
            if (!(((index) >= (start))))
                break;
#line 881 "WindowModule.cs"
            {
#line 882 "WindowModule.cs"
                long long csharp2cuda_temp_9 = (scratch)[index];
#line 882 "WindowModule.cs"
                long long current = csharp2cuda_i64_or(csharp2cuda_i64_shl(remainder, 32), csharp2cuda_temp_9);
#line 883 "WindowModule.cs"
#line 883 "WindowModule.cs"
                long long* csharp2cuda_temp_10 = &((scratch)[index]);
#line 883 "WindowModule.cs"
                long long csharp2cuda_temp_11 = csharp2cuda_i64_div(current, ((long long)(divisor)));
                (*(csharp2cuda_temp_10) = csharp2cuda_temp_11);
#line 884 "WindowModule.cs"
#line 884 "WindowModule.cs"
                long long* csharp2cuda_temp_12 = &(remainder);
#line 884 "WindowModule.cs"
                long long csharp2cuda_temp_13 = csharp2cuda_i64_rem(current, ((long long)(divisor)));
                (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
            }
#line 880 "WindowModule.cs"
            int* csharp2cuda_temp_8 = &(index);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_8));
        }
    }
#line 886 "WindowModule.cs"
    float result = mathblocks_window_exact_round(scratch, start, csharp2cuda_i32_add(top, 1), ((remainder) != (0LL)));
#line 887 "WindowModule.cs"
    {
#line 887 "WindowModule.cs"
        int index = start;
        while (true)
        {
            if (!(((index) < (lowest))))
                break;
#line 888 "WindowModule.cs"
#line 888 "WindowModule.cs"
            long long* csharp2cuda_temp_15 = &((scratch)[index]);
            (*(csharp2cuda_temp_15) = 0LL);
#line 887 "WindowModule.cs"
            int* csharp2cuda_temp_14 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
        }
    }
#line 889 "WindowModule.cs"
#line 889 "WindowModule.cs"
    float csharp2cuda_temp_16;
#line 889 "WindowModule.cs"
    if (negative)
    {
#line 889 "WindowModule.cs"
        csharp2cuda_temp_16 = (-(result));
    }
    else
    {
#line 889 "WindowModule.cs"
        csharp2cuda_temp_16 = result;
    }
    return csharp2cuda_temp_16;
}

#line 787 "WindowModule.cs"
__device__ float mathblocks_window_exact_round(const long long* value, int lowest, int top, bool sticky)
#line 789 "WindowModule.cs"
{
#line 790 "WindowModule.cs"
    int chunk = top;
#line 791 "WindowModule.cs"
    while (true)
    {
#line 791 "WindowModule.cs"
        bool csharp2cuda_temp_0;
#line 791 "WindowModule.cs"
        if (((chunk) >= (lowest)))
        {
#line 791 "WindowModule.cs"
            long long csharp2cuda_temp_1 = (value)[chunk];
#line 791 "WindowModule.cs"
            csharp2cuda_temp_0 = ((csharp2cuda_temp_1) == (0LL));
        }
        else
        {
#line 791 "WindowModule.cs"
            csharp2cuda_temp_0 = false;
        }
        if (!(csharp2cuda_temp_0))
            break;
#line 792 "WindowModule.cs"
#line 792 "WindowModule.cs"
        int* csharp2cuda_temp_2 = &(chunk);
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_2));
    }
#line 793 "WindowModule.cs"
    if (((chunk) < (lowest)))
    {
#line 794 "WindowModule.cs"
        return 0.0f;
    }
#line 795 "WindowModule.cs"
    int bit = 31;
#line 796 "WindowModule.cs"
    while (true)
    {
#line 796 "WindowModule.cs"
        long long csharp2cuda_temp_3 = (value)[chunk];
        if (!(((csharp2cuda_i64_and(csharp2cuda_i64_shr(csharp2cuda_temp_3, bit), 1LL)) == (0LL))))
            break;
#line 797 "WindowModule.cs"
#line 797 "WindowModule.cs"
        int* csharp2cuda_temp_4 = &(bit);
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_4));
    }
#line 798 "WindowModule.cs"
    int most = csharp2cuda_i32_add(csharp2cuda_i32_add(csharp2cuda_i32_neg(352), csharp2cuda_i32_mul(32, chunk)), bit);
#line 799 "WindowModule.cs"
    int csharp2cuda_temp_5;
#line 799 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(most, 23)) < (csharp2cuda_i32_neg(149))))
    {
#line 799 "WindowModule.cs"
        csharp2cuda_temp_5 = csharp2cuda_i32_neg(149);
    }
    else
    {
#line 799 "WindowModule.cs"
        csharp2cuda_temp_5 = csharp2cuda_i32_sub(most, 23);
    }
#line 799 "WindowModule.cs"
    int least = csharp2cuda_temp_5;
#line 800 "WindowModule.cs"
    int count = csharp2cuda_i32_add(csharp2cuda_i32_sub(most, least), 1);
#line 801 "WindowModule.cs"
    long long csharp2cuda_temp_6;
#line 801 "WindowModule.cs"
    if (((count) > (0)))
    {
#line 801 "WindowModule.cs"
        csharp2cuda_temp_6 = mathblocks_window_exact_bits(value, least, count);
    }
    else
    {
#line 801 "WindowModule.cs"
        csharp2cuda_temp_6 = 0LL;
    }
#line 801 "WindowModule.cs"
    long long significand = csharp2cuda_temp_6;
#line 802 "WindowModule.cs"
    long long csharp2cuda_temp_7 = mathblocks_window_exact_bits(value, csharp2cuda_i32_sub(least, 1), 1);
#line 802 "WindowModule.cs"
    bool round = ((csharp2cuda_temp_7) != (0LL));
#line 803 "WindowModule.cs"
    bool csharp2cuda_temp_8;
#line 803 "WindowModule.cs"
    if (!(sticky))
    {
#line 803 "WindowModule.cs"
        csharp2cuda_temp_8 = mathblocks_window_exact_any_below(value, lowest, csharp2cuda_i32_sub(least, 1));
    }
    else
    {
#line 803 "WindowModule.cs"
        csharp2cuda_temp_8 = true;
    }
#line 803 "WindowModule.cs"
    bool below = csharp2cuda_temp_8;
#line 804 "WindowModule.cs"
#line 804 "WindowModule.cs"
    bool csharp2cuda_temp_9;
#line 804 "WindowModule.cs"
    if (round)
    {
#line 804 "WindowModule.cs"
        bool csharp2cuda_temp_10;
#line 804 "WindowModule.cs"
        if (!(below))
        {
#line 804 "WindowModule.cs"
            csharp2cuda_temp_10 = ((csharp2cuda_i64_and(significand, 1LL)) != (0LL));
        }
        else
        {
#line 804 "WindowModule.cs"
            csharp2cuda_temp_10 = true;
        }
#line 804 "WindowModule.cs"
        csharp2cuda_temp_9 = csharp2cuda_temp_10;
    }
    else
    {
#line 804 "WindowModule.cs"
        csharp2cuda_temp_9 = false;
    }
    if (csharp2cuda_temp_9)
    {
#line 805 "WindowModule.cs"
#line 805 "WindowModule.cs"
        long long* csharp2cuda_temp_11 = &(significand);
        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_11));
    }
#line 806 "WindowModule.cs"
    if (((significand) == (csharp2cuda_i64_shl(1LL, 24))))
#line 807 "WindowModule.cs"
    {
#line 808 "WindowModule.cs"
#line 808 "WindowModule.cs"
        long long* csharp2cuda_temp_12 = &(significand);
        (*(csharp2cuda_temp_12) = csharp2cuda_i64_shl(1LL, 23));
#line 809 "WindowModule.cs"
#line 809 "WindowModule.cs"
        int* csharp2cuda_temp_13 = &(least);
        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
    }
#line 811 "WindowModule.cs"
    if (((significand) >= (csharp2cuda_i64_shl(1LL, 23))))
#line 812 "WindowModule.cs"
    {
#line 813 "WindowModule.cs"
        int biased = csharp2cuda_i32_add(least, 150);
#line 814 "WindowModule.cs"
        if (((biased) >= (255)))
        {
#line 815 "WindowModule.cs"
            return __int_as_float(2139095040);
        }
#line 816 "WindowModule.cs"
        return __int_as_float(csharp2cuda_i32_or(csharp2cuda_i32_shl(biased, 23), csharp2cuda_i32_from_bits(csharp2cuda_i64_sub(significand, csharp2cuda_i64_shl(1LL, 23)))));
    }
#line 818 "WindowModule.cs"
    return __int_as_float(csharp2cuda_i32_from_bits(significand));
}

#line 901 "WindowModule.cs"
__device__ void mathblocks_window_fast_two_sum(float a, float b, float* s, float* e)
#line 903 "WindowModule.cs"
{
#line 904 "WindowModule.cs"
#line 904 "WindowModule.cs"
    float* csharp2cuda_temp_0 = s;
    (*(csharp2cuda_temp_0) = __fadd_rn(a, b));
#line 905 "WindowModule.cs"
#line 905 "WindowModule.cs"
    float* csharp2cuda_temp_1 = e;
#line 905 "WindowModule.cs"
    float csharp2cuda_temp_2 = *(s);
    (*(csharp2cuda_temp_1) = __fsub_rn(b, __fsub_rn(csharp2cuda_temp_2, a)));
}

#line 954 "WindowModule.cs"
__device__ bool mathblocks_window_in_range(float value, float largest)
#line 956 "WindowModule.cs"
{
#line 957 "WindowModule.cs"
#line 957 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 957 "WindowModule.cs"
    if (!(((value) == (0.0f))))
    {
#line 958 "WindowModule.cs"
        bool csharp2cuda_temp_1;
#line 958 "WindowModule.cs"
        if (((fabsf(value)) >= (mathblocks_window_power_of_two(csharp2cuda_i32_neg(101)))))
        {
#line 958 "WindowModule.cs"
            csharp2cuda_temp_1 = ((fabsf(value)) <= (largest));
        }
        else
        {
#line 958 "WindowModule.cs"
            csharp2cuda_temp_1 = false;
        }
#line 957 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
    }
    else
    {
#line 957 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
    return csharp2cuda_temp_0;
}

#line 1255 "WindowModule.cs"
__device__ long long mathblocks_window_masked_scratch_count(int index, int width)
#line 1257 "WindowModule.cs"
{
#line 1258 "WindowModule.cs"
    int source = mathblocks_window_masked_source(index);
#line 1259 "WindowModule.cs"
    int csharp2cuda_temp_0;
#line 1259 "WindowModule.cs"
    if (((source) == (25)))
    {
#line 1259 "WindowModule.cs"
        csharp2cuda_temp_0 = 0;
    }
    else
    {
#line 1259 "WindowModule.cs"
        csharp2cuda_temp_0 = mathblocks_window_series_count(source);
    }
#line 1259 "WindowModule.cs"
    long long float_series = ((long long)(csharp2cuda_temp_0));
#line 1260 "WindowModule.cs"
    int csharp2cuda_temp_1;
#line 1260 "WindowModule.cs"
    if (((source) == (25)))
    {
#line 1260 "WindowModule.cs"
        csharp2cuda_temp_1 = 2;
    }
    else
    {
#line 1260 "WindowModule.cs"
        csharp2cuda_temp_1 = 1;
    }
#line 1260 "WindowModule.cs"
    long long int_slots = ((long long)(csharp2cuda_temp_1));
#line 1261 "WindowModule.cs"
    return csharp2cuda_i64_add(mathblocks_window_scratch_count(source, width), csharp2cuda_i64_mul(csharp2cuda_i64_add(float_series, int_slots), ((long long)(width))));
}

#line 1150 "WindowModule.cs"
__device__ int mathblocks_window_masked_source(int index)
#line 1152 "WindowModule.cs"
{
#line 1153 "WindowModule.cs"
    switch (index)
    {
#line 1155 "WindowModule.cs"
        case 0:
#line 1156 "WindowModule.cs"
            return 42;
#line 1157 "WindowModule.cs"
        case 1:
#line 1158 "WindowModule.cs"
            return 41;
#line 1159 "WindowModule.cs"
        case 2:
#line 1160 "WindowModule.cs"
            return 17;
#line 1161 "WindowModule.cs"
        case 3:
#line 1162 "WindowModule.cs"
            return 50;
#line 1163 "WindowModule.cs"
        case 4:
#line 1164 "WindowModule.cs"
            return 52;
#line 1165 "WindowModule.cs"
        case 5:
#line 1166 "WindowModule.cs"
            return 19;
#line 1167 "WindowModule.cs"
        case 6:
#line 1168 "WindowModule.cs"
            return 13;
#line 1169 "WindowModule.cs"
        case 7:
#line 1170 "WindowModule.cs"
            return 31;
#line 1171 "WindowModule.cs"
        case 8:
#line 1172 "WindowModule.cs"
            return 26;
#line 1173 "WindowModule.cs"
        case 9:
#line 1174 "WindowModule.cs"
            return 43;
#line 1175 "WindowModule.cs"
        case 10:
#line 1176 "WindowModule.cs"
            return 40;
#line 1177 "WindowModule.cs"
        case 11:
#line 1178 "WindowModule.cs"
            return 27;
#line 1179 "WindowModule.cs"
        case 12:
#line 1180 "WindowModule.cs"
            return 45;
#line 1181 "WindowModule.cs"
        case 13:
#line 1182 "WindowModule.cs"
            return 11;
#line 1183 "WindowModule.cs"
        case 14:
#line 1184 "WindowModule.cs"
            return 38;
#line 1185 "WindowModule.cs"
        case 15:
#line 1186 "WindowModule.cs"
            return 32;
#line 1187 "WindowModule.cs"
        case 16:
#line 1188 "WindowModule.cs"
            return 35;
#line 1189 "WindowModule.cs"
        case 17:
#line 1190 "WindowModule.cs"
            return 39;
#line 1191 "WindowModule.cs"
        case 18:
#line 1192 "WindowModule.cs"
            return 12;
#line 1193 "WindowModule.cs"
        case 19:
#line 1194 "WindowModule.cs"
            return 46;
#line 1195 "WindowModule.cs"
        case 20:
#line 1196 "WindowModule.cs"
            return 49;
#line 1197 "WindowModule.cs"
        case 21:
#line 1198 "WindowModule.cs"
            return 33;
#line 1199 "WindowModule.cs"
        case 22:
#line 1200 "WindowModule.cs"
            return 47;
#line 1201 "WindowModule.cs"
        case 23:
#line 1202 "WindowModule.cs"
            return 48;
#line 1203 "WindowModule.cs"
        case 24:
#line 1204 "WindowModule.cs"
            return 44;
#line 1205 "WindowModule.cs"
        case 25:
#line 1206 "WindowModule.cs"
            return 0;
#line 1207 "WindowModule.cs"
        case 26:
#line 1208 "WindowModule.cs"
            return 1;
#line 1209 "WindowModule.cs"
        case 27:
#line 1210 "WindowModule.cs"
            return 16;
#line 1211 "WindowModule.cs"
        case 28:
#line 1212 "WindowModule.cs"
            return 3;
#line 1213 "WindowModule.cs"
        case 29:
#line 1214 "WindowModule.cs"
            return 8;
#line 1215 "WindowModule.cs"
        case 30:
#line 1216 "WindowModule.cs"
            return 7;
#line 1217 "WindowModule.cs"
        case 31:
#line 1218 "WindowModule.cs"
            return 5;
#line 1219 "WindowModule.cs"
        case 32:
#line 1220 "WindowModule.cs"
            return 6;
#line 1221 "WindowModule.cs"
        case 33:
#line 1222 "WindowModule.cs"
            return 9;
#line 1223 "WindowModule.cs"
        case 34:
#line 1224 "WindowModule.cs"
            return 10;
#line 1225 "WindowModule.cs"
        case 35:
#line 1226 "WindowModule.cs"
            return 18;
#line 1227 "WindowModule.cs"
        case 36:
#line 1228 "WindowModule.cs"
            return 14;
#line 1229 "WindowModule.cs"
        case 37:
#line 1230 "WindowModule.cs"
            return 20;
#line 1231 "WindowModule.cs"
        case 38:
#line 1232 "WindowModule.cs"
            return 23;
#line 1233 "WindowModule.cs"
        case 39:
#line 1234 "WindowModule.cs"
            return 24;
#line 1235 "WindowModule.cs"
        case 40:
#line 1236 "WindowModule.cs"
            return 29;
#line 1237 "WindowModule.cs"
        case 41:
#line 1238 "WindowModule.cs"
            return 28;
#line 1239 "WindowModule.cs"
        case 42:
#line 1240 "WindowModule.cs"
            return 25;
#line 1241 "WindowModule.cs"
        case 43:
#line 1242 "WindowModule.cs"
            return 36;
#line 1243 "WindowModule.cs"
        case 44:
#line 1244 "WindowModule.cs"
            return 37;
#line 1245 "WindowModule.cs"
        case 45:
#line 1246 "WindowModule.cs"
            return 51;
#line 1247 "WindowModule.cs"
        default:
#line 1248 "WindowModule.cs"
            return csharp2cuda_i32_neg(1);
    }
}

#line 591 "WindowModule.cs"
__device__ float mathblocks_window_power_of_two(int exponent)
#line 593 "WindowModule.cs"
{
#line 594 "WindowModule.cs"
    return __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_add(exponent, 127), 23));
}

#line 1134 "WindowModule.cs"
__device__ void mathblocks_window_publish(MathBlockSlot* output, bool valid, int count, int thread)
#line 1136 "WindowModule.cs"
{
#line 1137 "WindowModule.cs"
    if (((thread) != (0)))
    {
#line 1138 "WindowModule.cs"
        return;
    }
#line 1139 "WindowModule.cs"
#line 1139 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &((output)->scalar_value);
    (*(csharp2cuda_temp_0) = 0.0f);
#line 1140 "WindowModule.cs"
#line 1140 "WindowModule.cs"
    int* csharp2cuda_temp_1 = &((output)->boolean_value);
    (*(csharp2cuda_temp_1) = 0);
#line 1141 "WindowModule.cs"
#line 1141 "WindowModule.cs"
    int* csharp2cuda_temp_2 = &((output)->columns);
    (*(csharp2cuda_temp_2) = 0);
#line 1142 "WindowModule.cs"
#line 1142 "WindowModule.cs"
    int* csharp2cuda_temp_3 = &((output)->rows);
#line 1142 "WindowModule.cs"
    int csharp2cuda_temp_4;
#line 1142 "WindowModule.cs"
    if (valid)
    {
#line 1142 "WindowModule.cs"
        csharp2cuda_temp_4 = count;
    }
    else
    {
#line 1142 "WindowModule.cs"
        csharp2cuda_temp_4 = 0;
    }
    (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 1143 "WindowModule.cs"
#line 1143 "WindowModule.cs"
    int* csharp2cuda_temp_5 = &((output)->count);
#line 1143 "WindowModule.cs"
    int csharp2cuda_temp_6;
#line 1143 "WindowModule.cs"
    if (valid)
    {
#line 1143 "WindowModule.cs"
        csharp2cuda_temp_6 = count;
    }
    else
    {
#line 1143 "WindowModule.cs"
        csharp2cuda_temp_6 = 0;
    }
    (*(csharp2cuda_temp_5) = csharp2cuda_temp_6);
#line 1144 "WindowModule.cs"
#line 1144 "WindowModule.cs"
    int* csharp2cuda_temp_7 = &((output)->valid);
    (*(csharp2cuda_temp_7) = valid);
}

#line 1298 "WindowModule.cs"
__device__ void mathblocks_window_run(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int thread,
    int threads,
    int scratch_capacity,
    int phase)
#line 1308 "WindowModule.cs"
{
#line 1309 "WindowModule.cs"
    bool masked = ((opcode) >= (118));
#line 1310 "WindowModule.cs"
    int masked_index = csharp2cuda_i32_div(csharp2cuda_i32_sub(opcode, 118), 2);
#line 1311 "WindowModule.cs"
    int csharp2cuda_temp_0 = csharp2cuda_i32_rem(opcode, 2);
#line 1311 "WindowModule.cs"
    bool sibling = ((csharp2cuda_temp_0) != (0));
#line 1312 "WindowModule.cs"
    int csharp2cuda_temp_1;
#line 1312 "WindowModule.cs"
    if (masked)
    {
#line 1312 "WindowModule.cs"
        csharp2cuda_temp_1 = mathblocks_window_masked_source(masked_index);
    }
    else
    {
#line 1312 "WindowModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_div(opcode, 2);
    }
#line 1312 "WindowModule.cs"
    int source = csharp2cuda_temp_1;
#line 1313 "WindowModule.cs"
    int csharp2cuda_temp_2;
#line 1313 "WindowModule.cs"
    if (((source) >= (0)))
    {
#line 1313 "WindowModule.cs"
        csharp2cuda_temp_2 = mathblocks_window_source_arity(source);
    }
    else
    {
#line 1313 "WindowModule.cs"
        csharp2cuda_temp_2 = 0;
    }
#line 1313 "WindowModule.cs"
    int arity = csharp2cuda_temp_2;
#line 1314 "WindowModule.cs"
    int csharp2cuda_temp_3;
#line 1314 "WindowModule.cs"
    if (((source) >= (0)))
    {
#line 1314 "WindowModule.cs"
        csharp2cuda_temp_3 = mathblocks_window_series_count(source);
    }
    else
    {
#line 1314 "WindowModule.cs"
        csharp2cuda_temp_3 = 0;
    }
#line 1314 "WindowModule.cs"
    int series = csharp2cuda_temp_3;
#line 1315 "WindowModule.cs"
    bool csharp2cuda_temp_4;
#line 1315 "WindowModule.cs"
    if (masked)
    {
#line 1316 "WindowModule.cs"
        bool csharp2cuda_temp_5;
#line 1316 "WindowModule.cs"
        if (((source) >= (0)))
        {
#line 1316 "WindowModule.cs"
            int csharp2cuda_temp_6;
#line 1316 "WindowModule.cs"
            if (sibling)
            {
#line 1316 "WindowModule.cs"
                csharp2cuda_temp_6 = 3;
            }
            else
            {
#line 1316 "WindowModule.cs"
                csharp2cuda_temp_6 = 4;
            }
#line 1316 "WindowModule.cs"
            csharp2cuda_temp_5 = ((input_count) == (csharp2cuda_i32_add(arity, csharp2cuda_temp_6)));
        }
        else
        {
#line 1316 "WindowModule.cs"
            csharp2cuda_temp_5 = false;
        }
#line 1315 "WindowModule.cs"
        csharp2cuda_temp_4 = csharp2cuda_temp_5;
    }
    else
    {
#line 1317 "WindowModule.cs"
        bool csharp2cuda_temp_7;
#line 1317 "WindowModule.cs"
        if (((opcode) >= (0)))
        {
#line 1317 "WindowModule.cs"
            csharp2cuda_temp_7 = ((source) < (59));
        }
        else
        {
#line 1317 "WindowModule.cs"
            csharp2cuda_temp_7 = false;
        }
#line 1317 "WindowModule.cs"
        bool csharp2cuda_temp_8;
#line 1317 "WindowModule.cs"
        if (csharp2cuda_temp_7)
        {
#line 1317 "WindowModule.cs"
            int csharp2cuda_temp_9;
#line 1317 "WindowModule.cs"
            if (sibling)
            {
#line 1317 "WindowModule.cs"
                csharp2cuda_temp_9 = 1;
            }
            else
            {
#line 1317 "WindowModule.cs"
                csharp2cuda_temp_9 = 2;
            }
#line 1317 "WindowModule.cs"
            csharp2cuda_temp_8 = ((input_count) == (csharp2cuda_i32_add(arity, csharp2cuda_temp_9)));
        }
        else
        {
#line 1317 "WindowModule.cs"
            csharp2cuda_temp_8 = false;
        }
#line 1315 "WindowModule.cs"
        csharp2cuda_temp_4 = csharp2cuda_temp_8;
    }
#line 1315 "WindowModule.cs"
    bool valid = csharp2cuda_temp_4;
#line 1318 "WindowModule.cs"
    {
#line 1318 "WindowModule.cs"
        int index = 0;
        while (true)
        {
#line 1318 "WindowModule.cs"
            bool csharp2cuda_temp_11;
#line 1318 "WindowModule.cs"
            if (valid)
            {
#line 1318 "WindowModule.cs"
                csharp2cuda_temp_11 = ((index) < (input_count));
            }
            else
            {
#line 1318 "WindowModule.cs"
                csharp2cuda_temp_11 = false;
            }
            if (!(csharp2cuda_temp_11))
                break;
#line 1319 "WindowModule.cs"
#line 1319 "WindowModule.cs"
            MathBlockSlot* csharp2cuda_temp_12 = (inputs)[index];
#line 1319 "WindowModule.cs"
            bool csharp2cuda_temp_13;
#line 1319 "WindowModule.cs"
            if (!(((((void*)(csharp2cuda_temp_12))) == (((void*)(nullptr))))))
            {
#line 1319 "WindowModule.cs"
                MathBlockSlot* csharp2cuda_temp_14 = (inputs)[index];
#line 1319 "WindowModule.cs"
                bool csharp2cuda_temp_15 = (csharp2cuda_temp_14)->valid;
#line 1319 "WindowModule.cs"
                csharp2cuda_temp_13 = (!(csharp2cuda_temp_15));
            }
            else
            {
#line 1319 "WindowModule.cs"
                csharp2cuda_temp_13 = true;
            }
            if (csharp2cuda_temp_13)
            {
#line 1320 "WindowModule.cs"
#line 1320 "WindowModule.cs"
                bool* csharp2cuda_temp_16 = &(valid);
                (*(csharp2cuda_temp_16) = false);
            }
#line 1318 "WindowModule.cs"
            int* csharp2cuda_temp_10 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_10));
        }
    }
#line 1323 "WindowModule.cs"
    int csharp2cuda_temp_17;
#line 1323 "WindowModule.cs"
    if (masked)
    {
#line 1323 "WindowModule.cs"
        csharp2cuda_temp_17 = csharp2cuda_i32_add(series, 1);
    }
    else
    {
#line 1323 "WindowModule.cs"
        csharp2cuda_temp_17 = series;
    }
#line 1323 "WindowModule.cs"
    int first_scalar = csharp2cuda_temp_17;
#line 1324 "WindowModule.cs"
    {
#line 1324 "WindowModule.cs"
        int index = first_scalar;
        while (true)
        {
#line 1324 "WindowModule.cs"
            bool csharp2cuda_temp_19;
#line 1324 "WindowModule.cs"
            if (valid)
            {
#line 1324 "WindowModule.cs"
                csharp2cuda_temp_19 = ((index) < (input_count));
            }
            else
            {
#line 1324 "WindowModule.cs"
                csharp2cuda_temp_19 = false;
            }
            if (!(csharp2cuda_temp_19))
                break;
#line 1325 "WindowModule.cs"
#line 1325 "WindowModule.cs"
            MathBlockSlot* csharp2cuda_temp_20 = (inputs)[index];
#line 1325 "WindowModule.cs"
            float csharp2cuda_temp_21 = (csharp2cuda_temp_20)->scalar_value;
            if ((!(isfinite(csharp2cuda_temp_21))))
            {
#line 1326 "WindowModule.cs"
#line 1326 "WindowModule.cs"
                bool* csharp2cuda_temp_22 = &(valid);
                (*(csharp2cuda_temp_22) = false);
            }
#line 1324 "WindowModule.cs"
            int* csharp2cuda_temp_18 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
        }
    }
#line 1327 "WindowModule.cs"
    if ((!(valid)))
#line 1328 "WindowModule.cs"
    {
#line 1329 "WindowModule.cs"
        if (((phase) != (2)))
        {
#line 1330 "WindowModule.cs"
            mathblocks_window_publish(output, false, 0, thread);
        }
#line 1331 "WindowModule.cs"
        return;
    }
#line 1334 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_23;
#line 1334 "WindowModule.cs"
    if (((input_count) > (0)))
    {
#line 1334 "WindowModule.cs"
        csharp2cuda_temp_23 = (inputs)[0];
    }
    else
    {
#line 1334 "WindowModule.cs"
        csharp2cuda_temp_23 = ((MathBlockSlot*)(nullptr));
    }
#line 1334 "WindowModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_23;
#line 1335 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_24;
#line 1335 "WindowModule.cs"
    if (((series) > (1)))
    {
#line 1335 "WindowModule.cs"
        csharp2cuda_temp_24 = (inputs)[1];
    }
    else
    {
#line 1335 "WindowModule.cs"
        csharp2cuda_temp_24 = ((MathBlockSlot*)(nullptr));
    }
#line 1335 "WindowModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_24;
#line 1336 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_25;
#line 1336 "WindowModule.cs"
    if (masked)
    {
#line 1336 "WindowModule.cs"
        csharp2cuda_temp_25 = (inputs)[series];
    }
    else
    {
#line 1336 "WindowModule.cs"
        csharp2cuda_temp_25 = ((MathBlockSlot*)(nullptr));
    }
#line 1336 "WindowModule.cs"
    const MathBlockSlot* presence = csharp2cuda_temp_25;
#line 1337 "WindowModule.cs"
    int csharp2cuda_temp_26;
#line 1337 "WindowModule.cs"
    if (masked)
    {
#line 1337 "WindowModule.cs"
        csharp2cuda_temp_26 = csharp2cuda_i32_add(series, 1);
    }
    else
    {
#line 1337 "WindowModule.cs"
        csharp2cuda_temp_26 = series;
    }
#line 1337 "WindowModule.cs"
    int parameter_base = csharp2cuda_temp_26;
#line 1338 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_27;
#line 1338 "WindowModule.cs"
    if (((arity) > (series)))
    {
#line 1338 "WindowModule.cs"
        csharp2cuda_temp_27 = (inputs)[parameter_base];
    }
    else
    {
#line 1338 "WindowModule.cs"
        csharp2cuda_temp_27 = ((MathBlockSlot*)(nullptr));
    }
#line 1338 "WindowModule.cs"
    const MathBlockSlot* first_parameter = csharp2cuda_temp_27;
#line 1339 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_28;
#line 1339 "WindowModule.cs"
    if (((arity) > (csharp2cuda_i32_add(series, 1))))
    {
#line 1339 "WindowModule.cs"
        csharp2cuda_temp_28 = (inputs)[csharp2cuda_i32_add(parameter_base, 1)];
    }
    else
    {
#line 1339 "WindowModule.cs"
        csharp2cuda_temp_28 = ((MathBlockSlot*)(nullptr));
    }
#line 1339 "WindowModule.cs"
    const MathBlockSlot* second_parameter = csharp2cuda_temp_28;
#line 1340 "WindowModule.cs"
    int csharp2cuda_temp_29;
#line 1340 "WindowModule.cs"
    if (masked)
    {
#line 1340 "WindowModule.cs"
        csharp2cuda_temp_29 = csharp2cuda_i32_add(arity, 1);
    }
    else
    {
#line 1340 "WindowModule.cs"
        csharp2cuda_temp_29 = arity;
    }
#line 1340 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_30 = (inputs)[csharp2cuda_temp_29];
#line 1340 "WindowModule.cs"
    const MathBlockSlot* width_input = csharp2cuda_temp_30;
#line 1341 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_31;
#line 1341 "WindowModule.cs"
    if (masked)
    {
#line 1341 "WindowModule.cs"
        csharp2cuda_temp_31 = (inputs)[csharp2cuda_i32_add(arity, 2)];
    }
    else
    {
#line 1341 "WindowModule.cs"
        csharp2cuda_temp_31 = ((MathBlockSlot*)(nullptr));
    }
#line 1341 "WindowModule.cs"
    const MathBlockSlot* missing_input = csharp2cuda_temp_31;
#line 1342 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_32;
#line 1342 "WindowModule.cs"
    if (sibling)
    {
#line 1342 "WindowModule.cs"
        csharp2cuda_temp_32 = ((MathBlockSlot*)(nullptr));
    }
    else
    {
#line 1342 "WindowModule.cs"
        int csharp2cuda_temp_33;
#line 1342 "WindowModule.cs"
        if (masked)
        {
#line 1342 "WindowModule.cs"
            csharp2cuda_temp_33 = csharp2cuda_i32_add(arity, 3);
        }
        else
        {
#line 1342 "WindowModule.cs"
            csharp2cuda_temp_33 = csharp2cuda_i32_add(arity, 1);
        }
#line 1342 "WindowModule.cs"
        csharp2cuda_temp_32 = (inputs)[csharp2cuda_temp_33];
    }
#line 1342 "WindowModule.cs"
    const MathBlockSlot* fill_input = csharp2cuda_temp_32;
#line 1343 "WindowModule.cs"
    int count = (first)->count;
#line 1344 "WindowModule.cs"
    int width = 0;
#line 1345 "WindowModule.cs"
#line 1345 "WindowModule.cs"
    bool csharp2cuda_temp_34;
#line 1345 "WindowModule.cs"
    if (((((void*)(second))) != (((void*)(nullptr)))))
    {
#line 1345 "WindowModule.cs"
        int csharp2cuda_temp_35 = (second)->count;
#line 1345 "WindowModule.cs"
        csharp2cuda_temp_34 = ((csharp2cuda_temp_35) != (count));
    }
    else
    {
#line 1345 "WindowModule.cs"
        csharp2cuda_temp_34 = false;
    }
#line 1345 "WindowModule.cs"
    bool csharp2cuda_temp_36;
#line 1345 "WindowModule.cs"
    if (!(csharp2cuda_temp_34))
    {
#line 1345 "WindowModule.cs"
        bool csharp2cuda_temp_37;
#line 1345 "WindowModule.cs"
        if (((((void*)(presence))) != (((void*)(nullptr)))))
        {
#line 1345 "WindowModule.cs"
            int csharp2cuda_temp_38 = (presence)->count;
#line 1345 "WindowModule.cs"
            csharp2cuda_temp_37 = ((csharp2cuda_temp_38) != (count));
        }
        else
        {
#line 1345 "WindowModule.cs"
            csharp2cuda_temp_37 = false;
        }
#line 1345 "WindowModule.cs"
        csharp2cuda_temp_36 = csharp2cuda_temp_37;
    }
    else
    {
#line 1345 "WindowModule.cs"
        csharp2cuda_temp_36 = true;
    }
    if (csharp2cuda_temp_36)
    {
#line 1346 "WindowModule.cs"
#line 1346 "WindowModule.cs"
        bool* csharp2cuda_temp_39 = &(valid);
        (*(csharp2cuda_temp_39) = false);
    }
#line 1347 "WindowModule.cs"
#line 1347 "WindowModule.cs"
    float csharp2cuda_temp_40 = (width_input)->scalar_value;
#line 1347 "WindowModule.cs"
    int* csharp2cuda_temp_41 = &(width);
#line 1347 "WindowModule.cs"
    bool csharp2cuda_temp_42 = mathblocks_sequence_positive_integer(csharp2cuda_temp_40, csharp2cuda_temp_41);
#line 1347 "WindowModule.cs"
    bool csharp2cuda_temp_43;
#line 1347 "WindowModule.cs"
    if (!((!(csharp2cuda_temp_42))))
    {
#line 1347 "WindowModule.cs"
        csharp2cuda_temp_43 = ((width) > (count));
    }
    else
    {
#line 1347 "WindowModule.cs"
        csharp2cuda_temp_43 = true;
    }
    if (csharp2cuda_temp_43)
    {
#line 1348 "WindowModule.cs"
#line 1348 "WindowModule.cs"
        bool* csharp2cuda_temp_44 = &(valid);
        (*(csharp2cuda_temp_44) = false);
    }
#line 1349 "WindowModule.cs"
    float csharp2cuda_temp_45;
#line 1349 "WindowModule.cs"
    if (masked)
    {
#line 1349 "WindowModule.cs"
        csharp2cuda_temp_45 = (missing_input)->scalar_value;
    }
    else
    {
#line 1349 "WindowModule.cs"
        csharp2cuda_temp_45 = 0.0f;
    }
#line 1349 "WindowModule.cs"
    float missing_value = csharp2cuda_temp_45;
#line 1350 "WindowModule.cs"
#line 1350 "WindowModule.cs"
    bool csharp2cuda_temp_46;
#line 1350 "WindowModule.cs"
    if (masked)
    {
#line 1350 "WindowModule.cs"
        bool csharp2cuda_temp_47;
#line 1350 "WindowModule.cs"
        if (!((!(((missing_value) >= (0.0f))))))
        {
#line 1350 "WindowModule.cs"
            csharp2cuda_temp_47 = (!(((missing_value) < (((float)(width))))));
        }
        else
        {
#line 1350 "WindowModule.cs"
            csharp2cuda_temp_47 = true;
        }
#line 1350 "WindowModule.cs"
        bool csharp2cuda_temp_48;
#line 1350 "WindowModule.cs"
        if (!(csharp2cuda_temp_47))
        {
#line 1350 "WindowModule.cs"
            csharp2cuda_temp_48 = ((missing_value) != (truncf(missing_value)));
        }
        else
        {
#line 1350 "WindowModule.cs"
            csharp2cuda_temp_48 = true;
        }
#line 1350 "WindowModule.cs"
        csharp2cuda_temp_46 = csharp2cuda_temp_48;
    }
    else
    {
#line 1350 "WindowModule.cs"
        csharp2cuda_temp_46 = false;
    }
    if (csharp2cuda_temp_46)
    {
#line 1351 "WindowModule.cs"
#line 1351 "WindowModule.cs"
        bool* csharp2cuda_temp_49 = &(valid);
        (*(csharp2cuda_temp_49) = false);
    }
#line 1352 "WindowModule.cs"
#line 1352 "WindowModule.cs"
    int csharp2cuda_temp_50 = (output)->capacity;
    if (((count) > (csharp2cuda_temp_50)))
    {
#line 1353 "WindowModule.cs"
#line 1353 "WindowModule.cs"
        bool* csharp2cuda_temp_51 = &(valid);
        (*(csharp2cuda_temp_51) = false);
    }
#line 1354 "WindowModule.cs"
    long long csharp2cuda_temp_52;
#line 1354 "WindowModule.cs"
    if (valid)
    {
#line 1355 "WindowModule.cs"
        long long csharp2cuda_temp_53;
#line 1355 "WindowModule.cs"
        if (masked)
        {
#line 1355 "WindowModule.cs"
            csharp2cuda_temp_53 = mathblocks_window_masked_scratch_count(masked_index, width);
        }
        else
        {
#line 1355 "WindowModule.cs"
            csharp2cuda_temp_53 = mathblocks_window_scratch_count(source, width);
        }
#line 1354 "WindowModule.cs"
        csharp2cuda_temp_52 = csharp2cuda_temp_53;
    }
    else
    {
#line 1354 "WindowModule.cs"
        csharp2cuda_temp_52 = ((long long)(0));
    }
#line 1354 "WindowModule.cs"
    long long required = csharp2cuda_temp_52;
#line 1357 "WindowModule.cs"
    long long csharp2cuda_temp_54;
#line 1357 "WindowModule.cs"
    if (((scratch_capacity) < (0)))
    {
#line 1357 "WindowModule.cs"
        csharp2cuda_temp_54 = required;
    }
    else
    {
#line 1357 "WindowModule.cs"
        csharp2cuda_temp_54 = ((long long)(scratch_capacity));
    }
#line 1357 "WindowModule.cs"
    long long capacity = csharp2cuda_temp_54;
#line 1358 "WindowModule.cs"
#line 1358 "WindowModule.cs"
    bool csharp2cuda_temp_55;
#line 1358 "WindowModule.cs"
    if (!(((required) > (capacity))))
    {
#line 1358 "WindowModule.cs"
        bool csharp2cuda_temp_56;
#line 1358 "WindowModule.cs"
        if (((required) > (((long long)(0)))))
        {
#line 1358 "WindowModule.cs"
            unsigned long long csharp2cuda_temp_57 = (output)->scratch_pointer;
#line 1358 "WindowModule.cs"
            csharp2cuda_temp_56 = ((csharp2cuda_temp_57) == (((unsigned long long)(0))));
        }
        else
        {
#line 1358 "WindowModule.cs"
            csharp2cuda_temp_56 = false;
        }
#line 1358 "WindowModule.cs"
        csharp2cuda_temp_55 = csharp2cuda_temp_56;
    }
    else
    {
#line 1358 "WindowModule.cs"
        csharp2cuda_temp_55 = true;
    }
    if (csharp2cuda_temp_55)
    {
#line 1359 "WindowModule.cs"
#line 1359 "WindowModule.cs"
        bool* csharp2cuda_temp_58 = &(valid);
        (*(csharp2cuda_temp_58) = false);
    }
#line 1360 "WindowModule.cs"
    if (((phase) != (2)))
    {
#line 1361 "WindowModule.cs"
        mathblocks_window_publish(output, valid, count, thread);
    }
#line 1362 "WindowModule.cs"
#line 1362 "WindowModule.cs"
    bool csharp2cuda_temp_59;
#line 1362 "WindowModule.cs"
    if (!((!(valid))))
    {
#line 1362 "WindowModule.cs"
        csharp2cuda_temp_59 = ((phase) == (1));
    }
    else
    {
#line 1362 "WindowModule.cs"
        csharp2cuda_temp_59 = true;
    }
    if (csharp2cuda_temp_59)
    {
#line 1363 "WindowModule.cs"
        return;
    }
#line 1366 "WindowModule.cs"
    if (((phase) == (0)))
    {
#line 1367 "WindowModule.cs"
        __syncthreads();
    }
#line 1369 "WindowModule.cs"
    int missing = csharp2cuda_f64_to_i32(missing_value);
#line 1370 "WindowModule.cs"
    float csharp2cuda_temp_60;
#line 1370 "WindowModule.cs"
    if (sibling)
    {
#line 1370 "WindowModule.cs"
        csharp2cuda_temp_60 = 0.0f;
    }
    else
    {
#line 1370 "WindowModule.cs"
        csharp2cuda_temp_60 = (fill_input)->scalar_value;
    }
#line 1370 "WindowModule.cs"
    float fill = csharp2cuda_temp_60;
#line 1371 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_61 = (first)->data_pointer;
#line 1371 "WindowModule.cs"
    float* a = ((float*)(csharp2cuda_temp_61));
#line 1372 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_62 = (first)->data_pointer;
#line 1372 "WindowModule.cs"
    int* flags = ((int*)(csharp2cuda_temp_62));
#line 1373 "WindowModule.cs"
    float* csharp2cuda_temp_63;
#line 1373 "WindowModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 1373 "WindowModule.cs"
        csharp2cuda_temp_63 = ((float*)(nullptr));
    }
    else
    {
#line 1373 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_64 = (second)->data_pointer;
#line 1373 "WindowModule.cs"
        csharp2cuda_temp_63 = ((float*)(csharp2cuda_temp_64));
    }
#line 1373 "WindowModule.cs"
    float* b = csharp2cuda_temp_63;
#line 1374 "WindowModule.cs"
    int* csharp2cuda_temp_65;
#line 1374 "WindowModule.cs"
    if (((((void*)(presence))) == (((void*)(nullptr)))))
    {
#line 1374 "WindowModule.cs"
        csharp2cuda_temp_65 = ((int*)(nullptr));
    }
    else
    {
#line 1374 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_66 = (presence)->data_pointer;
#line 1374 "WindowModule.cs"
        csharp2cuda_temp_65 = ((int*)(csharp2cuda_temp_66));
    }
#line 1374 "WindowModule.cs"
    int* present = csharp2cuda_temp_65;
#line 1375 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_67 = (output)->data_pointer;
#line 1375 "WindowModule.cs"
    float* result = ((float*)(csharp2cuda_temp_67));
#line 1376 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_68 = (output)->data_pointer;
#line 1376 "WindowModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_68));
#line 1377 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_69 = (output)->scratch_pointer;
#line 1377 "WindowModule.cs"
    float* scratch = csharp2cuda_pointer_add(((float*)(csharp2cuda_temp_69)), csharp2cuda_i32_mul(thread, csharp2cuda_i32_from_bits(capacity)));
#line 1378 "WindowModule.cs"
    float* csharp2cuda_temp_70;
#line 1378 "WindowModule.cs"
    if (masked)
    {
#line 1378 "WindowModule.cs"
        csharp2cuda_temp_70 = scratch;
    }
    else
    {
#line 1378 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_71 = (output)->scratch_pointer;
#line 1378 "WindowModule.cs"
        csharp2cuda_temp_70 = csharp2cuda_pointer_add(((float*)(csharp2cuda_temp_71)), thread);
    }
#line 1378 "WindowModule.cs"
    float* strided_scratch = csharp2cuda_temp_70;
#line 1379 "WindowModule.cs"
    int csharp2cuda_temp_72;
#line 1379 "WindowModule.cs"
    if (masked)
    {
#line 1379 "WindowModule.cs"
        csharp2cuda_temp_72 = 1;
    }
    else
    {
#line 1379 "WindowModule.cs"
        csharp2cuda_temp_72 = threads;
    }
#line 1379 "WindowModule.cs"
    int scratch_stride = csharp2cuda_temp_72;
#line 1380 "WindowModule.cs"
    int csharp2cuda_temp_73;
#line 1380 "WindowModule.cs"
    if (masked)
    {
#line 1380 "WindowModule.cs"
        csharp2cuda_temp_73 = csharp2cuda_i32_from_bits(mathblocks_window_scratch_count(source, width));
    }
    else
    {
#line 1380 "WindowModule.cs"
        csharp2cuda_temp_73 = 0;
    }
#line 1380 "WindowModule.cs"
    int base_count = csharp2cuda_temp_73;
#line 1381 "WindowModule.cs"
    int csharp2cuda_temp_74;
#line 1381 "WindowModule.cs"
    if (((source) == (25)))
    {
#line 1381 "WindowModule.cs"
        csharp2cuda_temp_74 = 0;
    }
    else
    {
#line 1381 "WindowModule.cs"
        csharp2cuda_temp_74 = series;
    }
#line 1381 "WindowModule.cs"
    int float_series = csharp2cuda_temp_74;
#line 1382 "WindowModule.cs"
    float* gathered_first = csharp2cuda_pointer_add(scratch, base_count);
#line 1383 "WindowModule.cs"
    float* gathered_second = csharp2cuda_pointer_add(gathered_first, width);
#line 1384 "WindowModule.cs"
    int* offsets = ((int*)(csharp2cuda_pointer_add(gathered_first, csharp2cuda_i32_mul(float_series, width))));
#line 1385 "WindowModule.cs"
    int* gathered_flags = csharp2cuda_pointer_add(offsets, width);
#line 1386 "WindowModule.cs"
    bool csharp2cuda_temp_75;
#line 1386 "WindowModule.cs"
    if (!(((source) == (49))))
    {
#line 1386 "WindowModule.cs"
        csharp2cuda_temp_75 = ((source) == (50));
    }
    else
    {
#line 1386 "WindowModule.cs"
        csharp2cuda_temp_75 = true;
    }
#line 1386 "WindowModule.cs"
    int csharp2cuda_temp_76;
#line 1386 "WindowModule.cs"
    if (csharp2cuda_temp_75)
    {
#line 1386 "WindowModule.cs"
        csharp2cuda_temp_76 = 1;
    }
    else
    {
#line 1386 "WindowModule.cs"
        csharp2cuda_temp_76 = 0;
    }
#line 1386 "WindowModule.cs"
    int maps_index = csharp2cuda_temp_76;
#line 1387 "WindowModule.cs"
#line 1387 "WindowModule.cs"
    bool csharp2cuda_temp_77;
#line 1387 "WindowModule.cs"
    if (masked)
    {
#line 1387 "WindowModule.cs"
        bool csharp2cuda_temp_78;
#line 1387 "WindowModule.cs"
        if (!(((source) == (42))))
        {
#line 1387 "WindowModule.cs"
            csharp2cuda_temp_78 = ((source) == (43));
        }
        else
        {
#line 1387 "WindowModule.cs"
            csharp2cuda_temp_78 = true;
        }
#line 1387 "WindowModule.cs"
        bool csharp2cuda_temp_79;
#line 1387 "WindowModule.cs"
        if (!(csharp2cuda_temp_78))
        {
#line 1387 "WindowModule.cs"
            csharp2cuda_temp_79 = ((source) == (49));
        }
        else
        {
#line 1387 "WindowModule.cs"
            csharp2cuda_temp_79 = true;
        }
#line 1387 "WindowModule.cs"
        bool csharp2cuda_temp_80;
#line 1387 "WindowModule.cs"
        if (!(csharp2cuda_temp_79))
        {
#line 1387 "WindowModule.cs"
            csharp2cuda_temp_80 = ((source) == (50));
        }
        else
        {
#line 1387 "WindowModule.cs"
            csharp2cuda_temp_80 = true;
        }
#line 1387 "WindowModule.cs"
        csharp2cuda_temp_77 = csharp2cuda_temp_80;
    }
    else
    {
#line 1387 "WindowModule.cs"
        csharp2cuda_temp_77 = false;
    }
    if (csharp2cuda_temp_77)
#line 1388 "WindowModule.cs"
    {
#line 1389 "WindowModule.cs"
        int chunk = csharp2cuda_i32_div(csharp2cuda_i32_sub(csharp2cuda_i32_add(count, threads), 1), threads);
#line 1390 "WindowModule.cs"
        int begin = csharp2cuda_i32_mul(thread, chunk);
#line 1391 "WindowModule.cs"
        int stop = csharp2cuda_i32_add(begin, chunk);
#line 1392 "WindowModule.cs"
        if (((stop) > (count)))
        {
#line 1393 "WindowModule.cs"
#line 1393 "WindowModule.cs"
            int* csharp2cuda_temp_81 = &(stop);
            (*(csharp2cuda_temp_81) = count);
        }
#line 1394 "WindowModule.cs"
        if (((begin) < (stop)))
        {
#line 1395 "WindowModule.cs"
#line 1400 "WindowModule.cs"
            bool csharp2cuda_temp_82;
#line 1400 "WindowModule.cs"
            if (!(((source) == (43))))
            {
#line 1400 "WindowModule.cs"
                csharp2cuda_temp_82 = ((source) == (49));
            }
            else
            {
#line 1400 "WindowModule.cs"
                csharp2cuda_temp_82 = true;
            }
#line 1401 "WindowModule.cs"
            bool csharp2cuda_temp_83;
#line 1401 "WindowModule.cs"
            if (!(((source) == (49))))
            {
#line 1401 "WindowModule.cs"
                csharp2cuda_temp_83 = ((source) == (50));
            }
            else
            {
#line 1401 "WindowModule.cs"
                csharp2cuda_temp_83 = true;
            }
#line 1408 "WindowModule.cs"
            unsigned long long csharp2cuda_temp_84 = (output)->data_pointer;
            cs2cuda_Supprocom_MathBlocks_MathBlockMaskedExtreme_Rows_cace072bef961918(a, present, width, missing, csharp2cuda_temp_82, csharp2cuda_temp_83, begin, stop, offsets, fill, sibling, result, ((int*)(csharp2cuda_temp_84)));
        }
#line 1409 "WindowModule.cs"
        if (((begin) < (stop)))
        {
#line 1410 "WindowModule.cs"
            mathblocks_window_clear_owned(a, begin, stop, output);
        }
#line 1411 "WindowModule.cs"
        return;
    }
#line 1413 "WindowModule.cs"
#line 1413 "WindowModule.cs"
    bool csharp2cuda_temp_85;
#line 1413 "WindowModule.cs"
    if ((!(masked)))
    {
#line 1413 "WindowModule.cs"
        bool csharp2cuda_temp_86;
#line 1413 "WindowModule.cs"
        if (!(((source) == (47))))
        {
#line 1413 "WindowModule.cs"
            csharp2cuda_temp_86 = ((source) == (48));
        }
        else
        {
#line 1413 "WindowModule.cs"
            csharp2cuda_temp_86 = true;
        }
#line 1413 "WindowModule.cs"
        bool csharp2cuda_temp_87;
#line 1413 "WindowModule.cs"
        if (!(csharp2cuda_temp_86))
        {
#line 1413 "WindowModule.cs"
            csharp2cuda_temp_87 = ((source) >= (53));
        }
        else
        {
#line 1413 "WindowModule.cs"
            csharp2cuda_temp_87 = true;
        }
#line 1413 "WindowModule.cs"
        csharp2cuda_temp_85 = csharp2cuda_temp_87;
    }
    else
    {
#line 1413 "WindowModule.cs"
        csharp2cuda_temp_85 = false;
    }
    if (csharp2cuda_temp_85)
#line 1414 "WindowModule.cs"
    {
#line 1416 "WindowModule.cs"
        long long rows_per_thread = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(count)), ((long long)(threads))), ((long long)(1))), ((long long)(threads)));
#line 1417 "WindowModule.cs"
        long long first_row = csharp2cuda_i64_mul(((long long)(thread)), rows_per_thread);
#line 1418 "WindowModule.cs"
        if (((first_row) >= (((long long)(count)))))
        {
#line 1419 "WindowModule.cs"
            return;
        }
#line 1420 "WindowModule.cs"
        long long csharp2cuda_temp_88;
#line 1420 "WindowModule.cs"
        if (((csharp2cuda_i64_sub(((long long)(count)), first_row)) < (rows_per_thread)))
        {
#line 1420 "WindowModule.cs"
            csharp2cuda_temp_88 = ((long long)(count));
        }
        else
        {
#line 1420 "WindowModule.cs"
            csharp2cuda_temp_88 = csharp2cuda_i64_add(first_row, rows_per_thread);
        }
#line 1420 "WindowModule.cs"
        long long last_row = csharp2cuda_temp_88;
#line 1421 "WindowModule.cs"
        if (((source) >= (53)))
#line 1422 "WindowModule.cs"
        {
#line 1423 "WindowModule.cs"
            mathblocks_window_accurate_rows(source, a, width, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), fill, sibling, result, boolean_result, ((long long*)(scratch)));
        }
        else
#line 1436 "WindowModule.cs"
        {
#line 1437 "WindowModule.cs"
#line 1440 "WindowModule.cs"
            float csharp2cuda_temp_89;
#line 1440 "WindowModule.cs"
            if (((source) == (47)))
            {
#line 1440 "WindowModule.cs"
                csharp2cuda_temp_89 = 0.5f;
            }
            else
            {
#line 1440 "WindowModule.cs"
                csharp2cuda_temp_89 = (first_parameter)->scalar_value;
            }
            mathblocks_window_sorted_rows(a, width, csharp2cuda_temp_89, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), fill, sibling, result, boolean_result, scratch);
        }
#line 1449 "WindowModule.cs"
        mathblocks_window_clear_owned(a, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), output);
#line 1450 "WindowModule.cs"
        return;
    }
#line 1452 "WindowModule.cs"
    bool finite = true;
#line 1453 "WindowModule.cs"
    {
#line 1453 "WindowModule.cs"
        int end = thread;
        while (true)
        {
            if (!(((end) < (count))))
                break;
#line 1454 "WindowModule.cs"
            {
#line 1455 "WindowModule.cs"
                bool row_valid = false;
#line 1456 "WindowModule.cs"
                float value = 0.0f;
#line 1457 "WindowModule.cs"
                if (((end) >= (csharp2cuda_i32_sub(width, 1))))
#line 1458 "WindowModule.cs"
                {
#line 1459 "WindowModule.cs"
                    int start = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
#line 1460 "WindowModule.cs"
                    int csharp2cuda_temp_92;
#line 1460 "WindowModule.cs"
                    if (masked)
                    {
#line 1460 "WindowModule.cs"
                        csharp2cuda_temp_92 = cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_Row_a013e119fec906fb(present, end, width, missing, offsets);
                    }
                    else
                    {
#line 1460 "WindowModule.cs"
                        csharp2cuda_temp_92 = width;
                    }
#line 1460 "WindowModule.cs"
                    int window_count = csharp2cuda_temp_92;
#line 1463 "WindowModule.cs"
                    if (((window_count) >= (0)))
#line 1464 "WindowModule.cs"
                    {
#line 1465 "WindowModule.cs"
                        float* window_a = csharp2cuda_pointer_add(a, start);
#line 1466 "WindowModule.cs"
                        float* csharp2cuda_temp_93;
#line 1466 "WindowModule.cs"
                        if (((((void*)(b))) == (((void*)(nullptr)))))
                        {
#line 1466 "WindowModule.cs"
                            csharp2cuda_temp_93 = a;
                        }
                        else
                        {
#line 1466 "WindowModule.cs"
                            csharp2cuda_temp_93 = csharp2cuda_pointer_add(b, start);
                        }
#line 1466 "WindowModule.cs"
                        float* window_b = csharp2cuda_temp_93;
#line 1467 "WindowModule.cs"
                        int* window_flags = csharp2cuda_pointer_add(flags, start);
#line 1468 "WindowModule.cs"
                        if (masked)
#line 1469 "WindowModule.cs"
                        {
#line 1470 "WindowModule.cs"
                            if (((source) == (25)))
#line 1471 "WindowModule.cs"
                            {
#line 1472 "WindowModule.cs"
#line 1472 "WindowModule.cs"
                                unsigned long long csharp2cuda_temp_94 = (first)->data_pointer;
                                cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_GatherFlags_65ed1edc65eb1945(((int*)(csharp2cuda_temp_94)), start, offsets, window_count, gathered_flags);
#line 1473 "WindowModule.cs"
#line 1473 "WindowModule.cs"
                                int** csharp2cuda_temp_95 = &(window_flags);
                                (*(csharp2cuda_temp_95) = ((int*)(gathered_flags)));
                            }
                            else
#line 1476 "WindowModule.cs"
                            {
#line 1477 "WindowModule.cs"
                                cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_GatherValues_2a8392fabd147ae0(a, start, offsets, window_count, gathered_first);
#line 1478 "WindowModule.cs"
#line 1478 "WindowModule.cs"
                                float** csharp2cuda_temp_96 = &(window_a);
                                (*(csharp2cuda_temp_96) = gathered_first);
#line 1479 "WindowModule.cs"
                                if (((series) > (1)))
#line 1480 "WindowModule.cs"
                                {
#line 1481 "WindowModule.cs"
                                    cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_GatherValues_2a8392fabd147ae0(b, start, offsets, window_count, gathered_second);
#line 1482 "WindowModule.cs"
#line 1482 "WindowModule.cs"
                                    float** csharp2cuda_temp_97 = &(window_b);
                                    (*(csharp2cuda_temp_97) = gathered_second);
                                }
                            }
                        }
#line 1486 "WindowModule.cs"
#line 1486 "WindowModule.cs"
                        bool* csharp2cuda_temp_98 = &(row_valid);
#line 1497 "WindowModule.cs"
                        float* csharp2cuda_temp_99 = &(value);
#line 1486 "WindowModule.cs"
                        bool csharp2cuda_temp_100 = mathblocks_window_value(source, window_a, window_b, window_flags, window_count, first_parameter, second_parameter, scratch, strided_scratch, scratch_stride, csharp2cuda_temp_99);
                        (*(csharp2cuda_temp_98) = csharp2cuda_temp_100);
#line 1498 "WindowModule.cs"
#line 1498 "WindowModule.cs"
                        bool csharp2cuda_temp_101;
#line 1498 "WindowModule.cs"
                        if (masked)
                        {
#line 1498 "WindowModule.cs"
                            csharp2cuda_temp_101 = row_valid;
                        }
                        else
                        {
#line 1498 "WindowModule.cs"
                            csharp2cuda_temp_101 = false;
                        }
                        if (csharp2cuda_temp_101)
                        {
#line 1499 "WindowModule.cs"
#line 1499 "WindowModule.cs"
                            float* csharp2cuda_temp_102 = &(value);
#line 1499 "WindowModule.cs"
                            float csharp2cuda_temp_103 = cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_Result_890e983a7be64da4(maps_index, value, offsets, window_count);
                            (*(csharp2cuda_temp_102) = csharp2cuda_temp_103);
                        }
                    }
                }
#line 1503 "WindowModule.cs"
#line 1503 "WindowModule.cs"
                bool* csharp2cuda_temp_104 = &(finite);
#line 1503 "WindowModule.cs"
                bool csharp2cuda_temp_105;
#line 1503 "WindowModule.cs"
                if (finite)
                {
#line 1503 "WindowModule.cs"
                    bool csharp2cuda_temp_106;
#line 1503 "WindowModule.cs"
                    if (!(((source) == (25))))
                    {
#line 1503 "WindowModule.cs"
                        float csharp2cuda_temp_107 = (a)[end];
#line 1503 "WindowModule.cs"
                        csharp2cuda_temp_106 = isfinite(csharp2cuda_temp_107);
                    }
                    else
                    {
#line 1503 "WindowModule.cs"
                        csharp2cuda_temp_106 = true;
                    }
#line 1503 "WindowModule.cs"
                    csharp2cuda_temp_105 = csharp2cuda_temp_106;
                }
                else
                {
#line 1503 "WindowModule.cs"
                    csharp2cuda_temp_105 = false;
                }
#line 1503 "WindowModule.cs"
                bool csharp2cuda_temp_108;
#line 1503 "WindowModule.cs"
                if (csharp2cuda_temp_105)
                {
#line 1503 "WindowModule.cs"
                    bool csharp2cuda_temp_109;
#line 1503 "WindowModule.cs"
                    if (!(((((void*)(b))) == (((void*)(nullptr))))))
                    {
#line 1503 "WindowModule.cs"
                        float csharp2cuda_temp_110 = (b)[end];
#line 1503 "WindowModule.cs"
                        csharp2cuda_temp_109 = isfinite(csharp2cuda_temp_110);
                    }
                    else
                    {
#line 1503 "WindowModule.cs"
                        csharp2cuda_temp_109 = true;
                    }
#line 1503 "WindowModule.cs"
                    csharp2cuda_temp_108 = csharp2cuda_temp_109;
                }
                else
                {
#line 1503 "WindowModule.cs"
                    csharp2cuda_temp_108 = false;
                }
                (*(csharp2cuda_temp_104) = csharp2cuda_temp_108);
#line 1504 "WindowModule.cs"
                if (sibling)
                {
#line 1505 "WindowModule.cs"
#line 1505 "WindowModule.cs"
                    int* csharp2cuda_temp_111 = &((boolean_result)[end]);
                    (*(csharp2cuda_temp_111) = row_valid);
                }
                else
                {
#line 1507 "WindowModule.cs"
#line 1507 "WindowModule.cs"
                    float* csharp2cuda_temp_112 = &((result)[end]);
#line 1507 "WindowModule.cs"
                    float csharp2cuda_temp_113;
#line 1507 "WindowModule.cs"
                    if (row_valid)
                    {
#line 1507 "WindowModule.cs"
                        csharp2cuda_temp_113 = value;
                    }
                    else
                    {
#line 1507 "WindowModule.cs"
                        csharp2cuda_temp_113 = fill;
                    }
                    (*(csharp2cuda_temp_112) = csharp2cuda_temp_113);
                }
            }
#line 1453 "WindowModule.cs"
            int* csharp2cuda_temp_90 = &(end);
#line 1453 "WindowModule.cs"
            int csharp2cuda_temp_91 = *(csharp2cuda_temp_90);
            (*(csharp2cuda_temp_90) = csharp2cuda_i32_add(csharp2cuda_temp_91, threads));
        }
    }
#line 1509 "WindowModule.cs"
    if ((!(finite)))
    {
#line 1510 "WindowModule.cs"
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
#line 217 "WindowModule.cs"
            return csharp2cuda_i64_mul(count, ((long long)(2)));
#line 218 "WindowModule.cs"
        case 21:
#line 219 "WindowModule.cs"
            return csharp2cuda_i64_mul(count, ((long long)(3)));
#line 220 "WindowModule.cs"
        case 22:
#line 221 "WindowModule.cs"
            return csharp2cuda_i64_mul(count, csharp2cuda_i64_sub(count, ((long long)(1))));
#line 222 "WindowModule.cs"
        case 15:
#line 223 "WindowModule.cs"
            return csharp2cuda_i64_mul(count, csharp2cuda_i64_add(count, ((long long)(1))));
#line 224 "WindowModule.cs"
        case 53:
        case 54:
#line 226 "WindowModule.cs"
            return ((long long)(118));
#line 227 "WindowModule.cs"
        case 55:
        case 56:
        case 57:
        case 58:
#line 231 "WindowModule.cs"
            return ((long long)(236));
#line 232 "WindowModule.cs"
        default:
#line 233 "WindowModule.cs"
            return ((long long)(0));
    }
}

#line 303 "WindowModule.cs"
__device__ float mathblocks_window_scratch_median(float* scratch, int count)
#line 305 "WindowModule.cs"
{
#line 306 "WindowModule.cs"
    float* sorted = mathblocks_stable_merge_sort(scratch, csharp2cuda_pointer_add(scratch, count), count, false);
#line 307 "WindowModule.cs"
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

#line 1073 "WindowModule.cs"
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
#line 1085 "WindowModule.cs"
{
#line 1086 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 1086 "WindowModule.cs"
    if (!(((probability) < (0.0f))))
    {
#line 1086 "WindowModule.cs"
        csharp2cuda_temp_0 = ((probability) > (1.0f));
    }
    else
    {
#line 1086 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 1086 "WindowModule.cs"
    bool probability_valid = (!(csharp2cuda_temp_0));
#line 1087 "WindowModule.cs"
    int csharp2cuda_temp_1;
#line 1087 "WindowModule.cs"
    if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1)) < (0)))
    {
#line 1087 "WindowModule.cs"
        csharp2cuda_temp_1 = 0;
    }
    else
    {
#line 1087 "WindowModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1);
    }
#line 1087 "WindowModule.cs"
    int begin = csharp2cuda_temp_1;
#line 1088 "WindowModule.cs"
    int size = 0;
#line 1089 "WindowModule.cs"
    {
#line 1089 "WindowModule.cs"
        int row = begin;
        while (true)
        {
            if (!(((row) < (last_row))))
                break;
#line 1090 "WindowModule.cs"
            {
#line 1091 "WindowModule.cs"
                if (((csharp2cuda_i32_sub(row, width)) >= (begin)))
#line 1092 "WindowModule.cs"
                {
#line 1093 "WindowModule.cs"
                    float leaving = (x)[csharp2cuda_i32_sub(row, width)];
#line 1094 "WindowModule.cs"
                    int low = 0;
#line 1095 "WindowModule.cs"
                    int high = size;
#line 1096 "WindowModule.cs"
                    while (true)
                    {
                        if (!(((low) < (high))))
                            break;
#line 1097 "WindowModule.cs"
                        {
#line 1098 "WindowModule.cs"
                            int middle = csharp2cuda_i32_div(csharp2cuda_i32_add(low, high), 2);
#line 1099 "WindowModule.cs"
#line 1099 "WindowModule.cs"
                            float csharp2cuda_temp_3 = (sorted)[middle];
                            if (((csharp2cuda_temp_3) < (leaving)))
                            {
#line 1100 "WindowModule.cs"
#line 1100 "WindowModule.cs"
                                int* csharp2cuda_temp_4 = &(low);
                                (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(middle, 1));
                            }
                            else
                            {
#line 1102 "WindowModule.cs"
#line 1102 "WindowModule.cs"
                                int* csharp2cuda_temp_5 = &(high);
                                (*(csharp2cuda_temp_5) = middle);
                            }
                        }
                    }
#line 1104 "WindowModule.cs"
                    {
#line 1104 "WindowModule.cs"
                        int index = low;
                        while (true)
                        {
                            if (!(((index) < (csharp2cuda_i32_sub(size, 1)))))
                                break;
#line 1105 "WindowModule.cs"
#line 1105 "WindowModule.cs"
                            float* csharp2cuda_temp_7 = &((sorted)[index]);
#line 1105 "WindowModule.cs"
                            float csharp2cuda_temp_8 = (sorted)[csharp2cuda_i32_add(index, 1)];
                            (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 1104 "WindowModule.cs"
                            int* csharp2cuda_temp_6 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                        }
                    }
#line 1106 "WindowModule.cs"
#line 1106 "WindowModule.cs"
                    int* csharp2cuda_temp_9 = &(size);
                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_9));
                }
#line 1108 "WindowModule.cs"
                float entering = (x)[row];
#line 1109 "WindowModule.cs"
                int position = size;
#line 1110 "WindowModule.cs"
                while (true)
                {
#line 1110 "WindowModule.cs"
                    bool csharp2cuda_temp_10;
#line 1110 "WindowModule.cs"
                    if (((position) > (0)))
                    {
#line 1110 "WindowModule.cs"
                        float csharp2cuda_temp_11 = (sorted)[csharp2cuda_i32_sub(position, 1)];
#line 1110 "WindowModule.cs"
                        csharp2cuda_temp_10 = ((csharp2cuda_temp_11) > (entering));
                    }
                    else
                    {
#line 1110 "WindowModule.cs"
                        csharp2cuda_temp_10 = false;
                    }
                    if (!(csharp2cuda_temp_10))
                        break;
#line 1111 "WindowModule.cs"
                    {
#line 1112 "WindowModule.cs"
#line 1112 "WindowModule.cs"
                        float* csharp2cuda_temp_12 = &((sorted)[position]);
#line 1112 "WindowModule.cs"
                        float csharp2cuda_temp_13 = (sorted)[csharp2cuda_i32_sub(position, 1)];
                        (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
#line 1113 "WindowModule.cs"
#line 1113 "WindowModule.cs"
                        int* csharp2cuda_temp_14 = &(position);
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_14));
                    }
                }
#line 1115 "WindowModule.cs"
#line 1115 "WindowModule.cs"
                float* csharp2cuda_temp_15 = &((sorted)[position]);
                (*(csharp2cuda_temp_15) = entering);
#line 1116 "WindowModule.cs"
#line 1116 "WindowModule.cs"
                int* csharp2cuda_temp_16 = &(size);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
#line 1117 "WindowModule.cs"
                if (((row) < (first_row)))
                {
#line 1118 "WindowModule.cs"
                    goto csharp2cuda_for_continue_1;
                }
#line 1119 "WindowModule.cs"
                bool computed = false;
#line 1120 "WindowModule.cs"
                float value = 0.0f;
#line 1121 "WindowModule.cs"
#line 1121 "WindowModule.cs"
                bool csharp2cuda_temp_17;
#line 1121 "WindowModule.cs"
                if (((row) >= (csharp2cuda_i32_sub(width, 1))))
                {
#line 1121 "WindowModule.cs"
                    csharp2cuda_temp_17 = probability_valid;
                }
                else
                {
#line 1121 "WindowModule.cs"
                    csharp2cuda_temp_17 = false;
                }
                if (csharp2cuda_temp_17)
#line 1122 "WindowModule.cs"
                {
#line 1123 "WindowModule.cs"
#line 1123 "WindowModule.cs"
                    float* csharp2cuda_temp_18 = &(value);
                    (*(csharp2cuda_temp_18) = mathblocks_statistics_sorted_quantile(sorted, width, probability));
#line 1124 "WindowModule.cs"
#line 1124 "WindowModule.cs"
                    bool* csharp2cuda_temp_19 = &(computed);
                    (*(csharp2cuda_temp_19) = isfinite(value));
                }
#line 1126 "WindowModule.cs"
                if (sibling)
                {
#line 1127 "WindowModule.cs"
#line 1127 "WindowModule.cs"
                    int* csharp2cuda_temp_20 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_20) = computed);
                }
                else
                {
#line 1129 "WindowModule.cs"
#line 1129 "WindowModule.cs"
                    float* csharp2cuda_temp_21 = &((result)[row]);
#line 1129 "WindowModule.cs"
                    float csharp2cuda_temp_22;
#line 1129 "WindowModule.cs"
                    if (computed)
                    {
#line 1129 "WindowModule.cs"
                        csharp2cuda_temp_22 = value;
                    }
                    else
                    {
#line 1129 "WindowModule.cs"
                        csharp2cuda_temp_22 = fill;
                    }
                    (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
                }
            }
            csharp2cuda_for_continue_1:
#line 1089 "WindowModule.cs"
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

#line 686 "WindowModule.cs"
__device__ void mathblocks_window_split(float a, float* high, float* low)
#line 688 "WindowModule.cs"
{
#line 689 "WindowModule.cs"
    float c = __fmul_rn(4097.0f, a);
#line 690 "WindowModule.cs"
#line 690 "WindowModule.cs"
    float* csharp2cuda_temp_0 = high;
    (*(csharp2cuda_temp_0) = __fsub_rn(c, __fsub_rn(c, a)));
#line 691 "WindowModule.cs"
#line 691 "WindowModule.cs"
    float* csharp2cuda_temp_1 = low;
#line 691 "WindowModule.cs"
    float csharp2cuda_temp_2 = *(high);
    (*(csharp2cuda_temp_1) = __fsub_rn(a, csharp2cuda_temp_2));
}

#line 909 "WindowModule.cs"
__device__ void mathblocks_window_square(float h, float l, float* sh, float* sl)
#line 911 "WindowModule.cs"
{
#line 912 "WindowModule.cs"
    float p = 0.0f;
#line 913 "WindowModule.cs"
    float e = 0.0f;
#line 914 "WindowModule.cs"
#line 914 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &(p);
#line 914 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(e);
    mathblocks_window_two_product(h, h, csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 915 "WindowModule.cs"
    float low = __fadd_rn(e, __fmul_rn(__fadd_rn(h, h), l));
#line 916 "WindowModule.cs"
    mathblocks_window_fast_two_sum(p, low, sh, sl);
}

#line 312 "WindowModule.cs"
__device__ bool mathblocks_window_standardize_last(
    const float* values,
    int count,
    float* value)
#line 317 "WindowModule.cs"
{
#line 318 "WindowModule.cs"
    if (((count) <= (0)))
    {
#line 319 "WindowModule.cs"
        return false;
    }
#line 324 "WindowModule.cs"
    float mean = __fdiv_rn(mathblocks_compensated_sum(values, count), ((float)(count)));
#line 325 "WindowModule.cs"
    float variance = 0.0f;
#line 326 "WindowModule.cs"
    {
#line 326 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 327 "WindowModule.cs"
            {
#line 328 "WindowModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 328 "WindowModule.cs"
                float difference = __fsub_rn(csharp2cuda_temp_1, mean);
#line 329 "WindowModule.cs"
#line 329 "WindowModule.cs"
                float* csharp2cuda_temp_2 = &(variance);
#line 329 "WindowModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, __fmul_rn(difference, difference)));
            }
#line 326 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 331 "WindowModule.cs"
#line 331 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(variance);
#line 331 "WindowModule.cs"
    float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
    (*(csharp2cuda_temp_4) = __fdiv_rn(csharp2cuda_temp_5, ((float)(count))));
#line 332 "WindowModule.cs"
    float deviation = sqrtf(variance);
#line 333 "WindowModule.cs"
    bool finite = isfinite(variance);
#line 334 "WindowModule.cs"
    {
#line 334 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 335 "WindowModule.cs"
#line 335 "WindowModule.cs"
            float csharp2cuda_temp_7 = (values)[index];
#line 335 "WindowModule.cs"
            float csharp2cuda_temp_8 = __fdiv_rn(__fsub_rn(csharp2cuda_temp_7, mean), deviation);
            if ((!(isfinite(csharp2cuda_temp_8))))
            {
#line 336 "WindowModule.cs"
#line 336 "WindowModule.cs"
                bool* csharp2cuda_temp_9 = &(finite);
                (*(csharp2cuda_temp_9) = false);
            }
#line 334 "WindowModule.cs"
            int* csharp2cuda_temp_6 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 337 "WindowModule.cs"
#line 337 "WindowModule.cs"
    float* csharp2cuda_temp_10 = value;
#line 337 "WindowModule.cs"
    float csharp2cuda_temp_11 = (values)[csharp2cuda_i32_sub(count, 1)];
#line 337 "WindowModule.cs"
    float csharp2cuda_temp_12 = __fdiv_rn(__fsub_rn(csharp2cuda_temp_11, mean), deviation);
    (*(csharp2cuda_temp_10) = csharp2cuda_temp_12);
#line 338 "WindowModule.cs"
    return finite;
}

#line 933 "WindowModule.cs"
__device__ float mathblocks_window_subtract_rounded(float ah, float al, float bh, float bl)
#line 935 "WindowModule.cs"
{
#line 936 "WindowModule.cs"
    float sh = 0.0f;
#line 937 "WindowModule.cs"
    float sl = 0.0f;
#line 938 "WindowModule.cs"
    float th = 0.0f;
#line 939 "WindowModule.cs"
    float tl = 0.0f;
#line 940 "WindowModule.cs"
#line 940 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &(sh);
#line 940 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(sl);
    mathblocks_window_two_sum(ah, (-(bh)), csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 941 "WindowModule.cs"
#line 941 "WindowModule.cs"
    float* csharp2cuda_temp_2 = &(th);
#line 941 "WindowModule.cs"
    float* csharp2cuda_temp_3 = &(tl);
    mathblocks_window_two_sum(al, (-(bl)), csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 942 "WindowModule.cs"
    float c = __fadd_rn(sl, th);
#line 943 "WindowModule.cs"
    float vh = 0.0f;
#line 944 "WindowModule.cs"
    float vl = 0.0f;
#line 945 "WindowModule.cs"
#line 945 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(vh);
#line 945 "WindowModule.cs"
    float* csharp2cuda_temp_5 = &(vl);
    mathblocks_window_fast_two_sum(sh, c, csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 946 "WindowModule.cs"
    float w = __fadd_rn(tl, vl);
#line 947 "WindowModule.cs"
    float zh = 0.0f;
#line 948 "WindowModule.cs"
    float zl = 0.0f;
#line 949 "WindowModule.cs"
#line 949 "WindowModule.cs"
    float* csharp2cuda_temp_6 = &(zh);
#line 949 "WindowModule.cs"
    float* csharp2cuda_temp_7 = &(zl);
    mathblocks_window_fast_two_sum(vh, w, csharp2cuda_temp_6, csharp2cuda_temp_7);
#line 950 "WindowModule.cs"
    return zh;
}

#line 695 "WindowModule.cs"
__device__ void mathblocks_window_two_product(float a, float b, float* p, float* e)
#line 697 "WindowModule.cs"
{
#line 698 "WindowModule.cs"
#line 698 "WindowModule.cs"
    float* csharp2cuda_temp_0 = p;
    (*(csharp2cuda_temp_0) = __fmul_rn(a, b));
#line 699 "WindowModule.cs"
    float ah = 0.0f;
#line 700 "WindowModule.cs"
    float al = 0.0f;
#line 701 "WindowModule.cs"
    float bh = 0.0f;
#line 702 "WindowModule.cs"
    float bl = 0.0f;
#line 703 "WindowModule.cs"
#line 703 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(ah);
#line 703 "WindowModule.cs"
    float* csharp2cuda_temp_2 = &(al);
    mathblocks_window_split(a, csharp2cuda_temp_1, csharp2cuda_temp_2);
#line 704 "WindowModule.cs"
#line 704 "WindowModule.cs"
    float* csharp2cuda_temp_3 = &(bh);
#line 704 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(bl);
    mathblocks_window_split(b, csharp2cuda_temp_3, csharp2cuda_temp_4);
#line 705 "WindowModule.cs"
#line 705 "WindowModule.cs"
    float* csharp2cuda_temp_5 = e;
#line 705 "WindowModule.cs"
    float csharp2cuda_temp_6 = *(p);
    (*(csharp2cuda_temp_5) = __fadd_rn(__fadd_rn(__fadd_rn(__fsub_rn(__fmul_rn(ah, bh), csharp2cuda_temp_6), __fmul_rn(ah, bl)), __fmul_rn(al, bh)), __fmul_rn(al, bl)));
}

#line 892 "WindowModule.cs"
__device__ void mathblocks_window_two_sum(float a, float b, float* s, float* e)
#line 894 "WindowModule.cs"
{
#line 895 "WindowModule.cs"
#line 895 "WindowModule.cs"
    float* csharp2cuda_temp_0 = s;
    (*(csharp2cuda_temp_0) = __fadd_rn(a, b));
#line 896 "WindowModule.cs"
    float csharp2cuda_temp_1 = *(s);
#line 896 "WindowModule.cs"
    float b_virtual = __fsub_rn(csharp2cuda_temp_1, a);
#line 897 "WindowModule.cs"
    float csharp2cuda_temp_2 = *(s);
#line 897 "WindowModule.cs"
    float a_virtual = __fsub_rn(csharp2cuda_temp_2, b_virtual);
#line 898 "WindowModule.cs"
#line 898 "WindowModule.cs"
    float* csharp2cuda_temp_3 = e;
    (*(csharp2cuda_temp_3) = __fadd_rn(__fsub_rn(a, a_virtual), __fsub_rn(b, b_virtual)));
}

#line 345 "WindowModule.cs"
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
#line 358 "WindowModule.cs"
{
#line 359 "WindowModule.cs"
    switch (source)
    {
#line 361 "WindowModule.cs"
        case 0:
#line 362 "WindowModule.cs"
            {
#line 363 "WindowModule.cs"
                int lag = 0;
#line 364 "WindowModule.cs"
#line 364 "WindowModule.cs"
                float csharp2cuda_temp_0 = (first_parameter)->scalar_value;
#line 364 "WindowModule.cs"
                int* csharp2cuda_temp_1 = &(lag);
#line 364 "WindowModule.cs"
                bool csharp2cuda_temp_2 = mathblocks_sequence_positive_integer(csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 364 "WindowModule.cs"
                bool csharp2cuda_temp_3;
#line 364 "WindowModule.cs"
                if (!((!(csharp2cuda_temp_2))))
                {
#line 364 "WindowModule.cs"
                    csharp2cuda_temp_3 = ((lag) >= (count));
                }
                else
                {
#line 364 "WindowModule.cs"
                    csharp2cuda_temp_3 = true;
                }
                if (csharp2cuda_temp_3)
                {
#line 365 "WindowModule.cs"
                    return false;
                }
#line 366 "WindowModule.cs"
#line 366 "WindowModule.cs"
                float* csharp2cuda_temp_4 = value;
                (*(csharp2cuda_temp_4) = mathblocks_statistics_pearson(a, csharp2cuda_pointer_add(a, lag), csharp2cuda_i32_sub(count, lag)));
#line 367 "WindowModule.cs"
                break;
            }
#line 369 "WindowModule.cs"
        case 1:
        case 16:
#line 371 "WindowModule.cs"
#line 371 "WindowModule.cs"
            float csharp2cuda_temp_5 = (first_parameter)->scalar_value;
            return mathblocks_statistics_moment_value(a, count, csharp2cuda_temp_5, ((source) == (1)), value);
#line 372 "WindowModule.cs"
        case 2:
#line 373 "WindowModule.cs"
            return mathblocks_window_distance_correlation(a, b, count, scratch, value);
#line 374 "WindowModule.cs"
        case 3:
#line 375 "WindowModule.cs"
#line 375 "WindowModule.cs"
            bool csharp2cuda_temp_6;
#line 375 "WindowModule.cs"
            if (!(((count) <= (0))))
            {
#line 375 "WindowModule.cs"
                csharp2cuda_temp_6 = ((((void*)(scratch))) == (((void*)(nullptr))));
            }
            else
            {
#line 375 "WindowModule.cs"
                csharp2cuda_temp_6 = true;
            }
            if (csharp2cuda_temp_6)
            {
#line 376 "WindowModule.cs"
                return false;
            }
#line 377 "WindowModule.cs"
            mathblocks_statistics_sort_copy(a, count, scratch, false);
#line 378 "WindowModule.cs"
#line 378 "WindowModule.cs"
            float* csharp2cuda_temp_7 = value;
            (*(csharp2cuda_temp_7) = __fsub_rn(mathblocks_statistics_sorted_quantile(scratch, count, 0.75f), mathblocks_statistics_sorted_quantile(scratch, count, 0.25f)));
#line 381 "WindowModule.cs"
            break;
#line 382 "WindowModule.cs"
        case 4:
#line 383 "WindowModule.cs"
            return mathblocks_statistics_kendall_value(a, b, count, strided_scratch, scratch_stride, value);
#line 384 "WindowModule.cs"
        case 5:
        case 6:
        case 7:
        case 9:
        case 10:
        case 18:
#line 390 "WindowModule.cs"
            {
#line 391 "WindowModule.cs"
                if (((count) <= (0)))
                {
#line 392 "WindowModule.cs"
                    return false;
                }
#line 393 "WindowModule.cs"
                float covariance = mathblocks_statistics_population_covariance(a, b, count);
#line 394 "WindowModule.cs"
#line 394 "WindowModule.cs"
                bool csharp2cuda_temp_8;
#line 394 "WindowModule.cs"
                if (!(((source) == (10))))
                {
#line 394 "WindowModule.cs"
                    csharp2cuda_temp_8 = ((source) == (18));
                }
                else
                {
#line 394 "WindowModule.cs"
                    csharp2cuda_temp_8 = true;
                }
                if (csharp2cuda_temp_8)
#line 395 "WindowModule.cs"
                {
#line 396 "WindowModule.cs"
#line 396 "WindowModule.cs"
                    float* csharp2cuda_temp_9 = value;
#line 396 "WindowModule.cs"
                    float csharp2cuda_temp_10;
#line 396 "WindowModule.cs"
                    if (((source) == (10)))
                    {
#line 396 "WindowModule.cs"
                        csharp2cuda_temp_10 = covariance;
                    }
                    else
                    {
#line 396 "WindowModule.cs"
                        csharp2cuda_temp_10 = __fdiv_rn(__fmul_rn(covariance, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
                    }
                    (*(csharp2cuda_temp_9) = csharp2cuda_temp_10);
                }
                else
                {
#line 400 "WindowModule.cs"
                    if (((source) == (7)))
#line 401 "WindowModule.cs"
                    {
#line 402 "WindowModule.cs"
#line 402 "WindowModule.cs"
                        float* csharp2cuda_temp_11 = value;
                        (*(csharp2cuda_temp_11) = mathblocks_statistics_quotient_by_variance(covariance, mathblocks_statistics_population_variance(a, count)));
                    }
                    else
                    {
#line 405 "WindowModule.cs"
                        if (((source) == (5)))
#line 406 "WindowModule.cs"
                        {
#line 407 "WindowModule.cs"
                            float slope = mathblocks_statistics_quotient_by_variance(covariance, mathblocks_statistics_population_variance(a, count));
#line 409 "WindowModule.cs"
#line 409 "WindowModule.cs"
                            float* csharp2cuda_temp_12 = value;
                            (*(csharp2cuda_temp_12) = __fsub_rn(mathblocks_statistics_mean(b, count), __fmul_rn(slope, mathblocks_statistics_mean(a, count))));
                        }
                        else
#line 413 "WindowModule.cs"
                        {
#line 414 "WindowModule.cs"
                            float correlation = mathblocks_statistics_correlation_value(covariance, mathblocks_statistics_population_variance(a, count), mathblocks_statistics_population_variance(b, count));
#line 418 "WindowModule.cs"
#line 418 "WindowModule.cs"
                            float* csharp2cuda_temp_13 = value;
#line 418 "WindowModule.cs"
                            float csharp2cuda_temp_14;
#line 418 "WindowModule.cs"
                            if (((source) == (6)))
                            {
#line 418 "WindowModule.cs"
                                csharp2cuda_temp_14 = __fmul_rn(correlation, correlation);
                            }
                            else
                            {
#line 418 "WindowModule.cs"
                                csharp2cuda_temp_14 = correlation;
                            }
                            (*(csharp2cuda_temp_13) = csharp2cuda_temp_14);
                        }
                    }
                }
#line 420 "WindowModule.cs"
                break;
            }
#line 422 "WindowModule.cs"
        case 8:
#line 423 "WindowModule.cs"
            {
#line 424 "WindowModule.cs"
#line 424 "WindowModule.cs"
                bool csharp2cuda_temp_15;
#line 424 "WindowModule.cs"
                if (!(((count) <= (0))))
                {
#line 424 "WindowModule.cs"
                    csharp2cuda_temp_15 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 424 "WindowModule.cs"
                    csharp2cuda_temp_15 = true;
                }
                if (csharp2cuda_temp_15)
                {
#line 425 "WindowModule.cs"
                    return false;
                }
#line 426 "WindowModule.cs"
                float* sorted = scratch;
#line 427 "WindowModule.cs"
                float* deviations = csharp2cuda_pointer_add(scratch, count);
#line 428 "WindowModule.cs"
                mathblocks_statistics_sort_copy(a, count, sorted, false);
#line 429 "WindowModule.cs"
                float median = mathblocks_statistics_sorted_quantile(sorted, count, 0.5f);
#line 430 "WindowModule.cs"
                {
#line 430 "WindowModule.cs"
                    int index = 0;
                    while (true)
                    {
                        if (!(((index) < (count))))
                            break;
#line 431 "WindowModule.cs"
#line 431 "WindowModule.cs"
                        float* csharp2cuda_temp_17 = &((deviations)[index]);
#line 431 "WindowModule.cs"
                        float csharp2cuda_temp_18 = (a)[index];
                        (*(csharp2cuda_temp_17) = fabsf(__fsub_rn(csharp2cuda_temp_18, median)));
#line 430 "WindowModule.cs"
                        int* csharp2cuda_temp_16 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
                    }
                }
#line 432 "WindowModule.cs"
                mathblocks_statistics_sort_copy(deviations, count, sorted, false);
#line 433 "WindowModule.cs"
#line 433 "WindowModule.cs"
                float* csharp2cuda_temp_19 = value;
                (*(csharp2cuda_temp_19) = mathblocks_statistics_sorted_quantile(sorted, count, 0.5f));
#line 434 "WindowModule.cs"
                break;
            }
#line 436 "WindowModule.cs"
        case 11:
        case 12:
#line 438 "WindowModule.cs"
            return mathblocks_statistics_shape_moment_value(a, count, ((source) == (11)), value);
#line 439 "WindowModule.cs"
        case 13:
        case 14:
        case 19:
        case 20:
#line 443 "WindowModule.cs"
            {
#line 444 "WindowModule.cs"
                if (((count) <= (0)))
                {
#line 445 "WindowModule.cs"
                    return false;
                }
#line 446 "WindowModule.cs"
                float variance = mathblocks_statistics_population_variance(a, count);
#line 447 "WindowModule.cs"
#line 447 "WindowModule.cs"
                bool csharp2cuda_temp_20;
#line 447 "WindowModule.cs"
                if (!(((source) == (19))))
                {
#line 447 "WindowModule.cs"
                    csharp2cuda_temp_20 = ((source) == (20));
                }
                else
                {
#line 447 "WindowModule.cs"
                    csharp2cuda_temp_20 = true;
                }
                if (csharp2cuda_temp_20)
                {
#line 448 "WindowModule.cs"
#line 448 "WindowModule.cs"
                    float* csharp2cuda_temp_21 = &(variance);
#line 448 "WindowModule.cs"
                    float csharp2cuda_temp_22 = __fdiv_rn(__fmul_rn(variance, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
                    (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
                }
#line 449 "WindowModule.cs"
#line 449 "WindowModule.cs"
                float* csharp2cuda_temp_23 = value;
#line 449 "WindowModule.cs"
                bool csharp2cuda_temp_24;
#line 449 "WindowModule.cs"
                if (!(((source) == (13))))
                {
#line 449 "WindowModule.cs"
                    csharp2cuda_temp_24 = ((source) == (19));
                }
                else
                {
#line 449 "WindowModule.cs"
                    csharp2cuda_temp_24 = true;
                }
#line 449 "WindowModule.cs"
                float csharp2cuda_temp_25;
#line 449 "WindowModule.cs"
                if (csharp2cuda_temp_24)
                {
#line 449 "WindowModule.cs"
                    csharp2cuda_temp_25 = mathblocks_square_root(variance);
                }
                else
                {
#line 449 "WindowModule.cs"
                    csharp2cuda_temp_25 = variance;
                }
                (*(csharp2cuda_temp_23) = csharp2cuda_temp_25);
#line 452 "WindowModule.cs"
                break;
            }
#line 454 "WindowModule.cs"
        case 15:
#line 455 "WindowModule.cs"
            {
#line 456 "WindowModule.cs"
#line 456 "WindowModule.cs"
                bool csharp2cuda_temp_26;
#line 456 "WindowModule.cs"
                if (!(((count) <= (0))))
                {
#line 456 "WindowModule.cs"
                    csharp2cuda_temp_26 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 456 "WindowModule.cs"
                    csharp2cuda_temp_26 = true;
                }
                if (csharp2cuda_temp_26)
                {
#line 457 "WindowModule.cs"
                    return false;
                }
#line 458 "WindowModule.cs"
                int average_count = mathblocks_statistics_pair_averages(a, count, scratch);
#line 459 "WindowModule.cs"
#line 459 "WindowModule.cs"
                float* csharp2cuda_temp_27 = value;
#line 459 "WindowModule.cs"
                float csharp2cuda_temp_28 = mathblocks_window_scratch_median(scratch, average_count);
                (*(csharp2cuda_temp_27) = csharp2cuda_temp_28);
#line 460 "WindowModule.cs"
                break;
            }
#line 462 "WindowModule.cs"
        case 17:
#line 463 "WindowModule.cs"
#line 463 "WindowModule.cs"
            float* csharp2cuda_temp_29 = value;
#line 464 "WindowModule.cs"
            float csharp2cuda_temp_30 = __fdiv_rn(mathblocks_compensated_product_sum(a, a, count), ((float)(count)));
            (*(csharp2cuda_temp_29) = mathblocks_square_root(csharp2cuda_temp_30));
#line 465 "WindowModule.cs"
            break;
#line 466 "WindowModule.cs"
        case 21:
#line 467 "WindowModule.cs"
            return mathblocks_statistics_spearman_window_value(a, b, count, strided_scratch, scratch_stride, value);
#line 468 "WindowModule.cs"
        case 22:
#line 469 "WindowModule.cs"
            {
#line 470 "WindowModule.cs"
                int slope_count = mathblocks_statistics_pair_slopes(a, b, count, scratch);
#line 471 "WindowModule.cs"
                if (((slope_count) <= (0)))
                {
#line 472 "WindowModule.cs"
                    return false;
                }
#line 473 "WindowModule.cs"
#line 473 "WindowModule.cs"
                float* csharp2cuda_temp_31 = value;
#line 473 "WindowModule.cs"
                float csharp2cuda_temp_32 = mathblocks_window_scratch_median(scratch, slope_count);
                (*(csharp2cuda_temp_31) = csharp2cuda_temp_32);
#line 474 "WindowModule.cs"
                break;
            }
#line 476 "WindowModule.cs"
        case 23:
        case 24:
#line 478 "WindowModule.cs"
            return mathblocks_statistics_weighted_value(a, b, count, ((source) == (24)), value);
#line 479 "WindowModule.cs"
        case 25:
#line 480 "WindowModule.cs"
#line 480 "WindowModule.cs"
            float* csharp2cuda_temp_33 = value;
            (*(csharp2cuda_temp_33) = mathblocks_sequence_longest_run_value(flags, count));
#line 481 "WindowModule.cs"
            return true;
#line 482 "WindowModule.cs"
        case 26:
        case 27:
#line 484 "WindowModule.cs"
            return mathblocks_sequence_decline_value(a, count, ((source) == (27)), value);
#line 485 "WindowModule.cs"
        case 28:
#line 486 "WindowModule.cs"
#line 486 "WindowModule.cs"
            float csharp2cuda_temp_34 = (first_parameter)->scalar_value;
            return mathblocks_sequence_variation_value(a, count, csharp2cuda_temp_34, false, value);
#line 487 "WindowModule.cs"
        case 29:
#line 488 "WindowModule.cs"
            return mathblocks_sequence_variation_value(a, count, 2.0f, false, value);
#line 489 "WindowModule.cs"
        case 30:
#line 490 "WindowModule.cs"
#line 490 "WindowModule.cs"
            float csharp2cuda_temp_35 = (first_parameter)->scalar_value;
            return mathblocks_sequence_recurrence_value(a, count, csharp2cuda_temp_35, value);
#line 491 "WindowModule.cs"
        case 31:
#line 492 "WindowModule.cs"
            return mathblocks_sequence_variation_value(a, count, 1.0f, true, value);
#line 493 "WindowModule.cs"
        case 32:
        case 33:
#line 495 "WindowModule.cs"
#line 495 "WindowModule.cs"
            float* csharp2cuda_temp_36 = value;
            (*(csharp2cuda_temp_36) = mathblocks_sequence_sign_change_value(a, count, ((source) == (32))));
#line 496 "WindowModule.cs"
            return true;
#line 497 "WindowModule.cs"
        case 34:
#line 498 "WindowModule.cs"
#line 498 "WindowModule.cs"
            float* csharp2cuda_temp_37 = value;
#line 501 "WindowModule.cs"
            float csharp2cuda_temp_38 = (first_parameter)->scalar_value;
#line 502 "WindowModule.cs"
            int csharp2cuda_temp_39 = (second_parameter)->boolean_value;
            (*(csharp2cuda_temp_37) = mathblocks_sequence_first_passage_value(a, count, csharp2cuda_temp_38, ((csharp2cuda_temp_39) != (0))));
#line 503 "WindowModule.cs"
            return true;
#line 504 "WindowModule.cs"
        case 35:
        case 36:
        case 37:
        case 38:
        case 39:
#line 509 "WindowModule.cs"
            if ((!(mathblocks_probability_distribution(a, count))))
            {
#line 510 "WindowModule.cs"
                return false;
            }
#line 511 "WindowModule.cs"
            if (((source) == (35)))
#line 512 "WindowModule.cs"
            {
#line 513 "WindowModule.cs"
#line 513 "WindowModule.cs"
                float* csharp2cuda_temp_40 = value;
                (*(csharp2cuda_temp_40) = mathblocks_probability_entropy(a, count));
            }
            else
            {
#line 515 "WindowModule.cs"
                if (((source) == (39)))
#line 516 "WindowModule.cs"
                {
#line 518 "WindowModule.cs"
#line 518 "WindowModule.cs"
                    float* csharp2cuda_temp_41 = value;
#line 518 "WindowModule.cs"
                    float csharp2cuda_temp_42 = __fdiv_rn(mathblocks_probability_entropy(a, count), 0.6931472f);
                    (*(csharp2cuda_temp_41) = csharp2cuda_temp_42);
                }
                else
                {
#line 520 "WindowModule.cs"
                    if (((source) == (38)))
#line 521 "WindowModule.cs"
                    {
#line 522 "WindowModule.cs"
#line 522 "WindowModule.cs"
                        float* csharp2cuda_temp_43 = value;
                        (*(csharp2cuda_temp_43) = __fsub_rn(1.0f, mathblocks_compensated_product_sum(a, a, count)));
                    }
                    else
                    {
#line 524 "WindowModule.cs"
#line 527 "WindowModule.cs"
                        float csharp2cuda_temp_44 = (first_parameter)->scalar_value;
#line 524 "WindowModule.cs"
                        bool csharp2cuda_temp_45 = mathblocks_probability_ordered_entropy_value(a, count, csharp2cuda_temp_44, ((source) == (36)), value);
                        if ((!(csharp2cuda_temp_45)))
#line 530 "WindowModule.cs"
                        {
#line 531 "WindowModule.cs"
                            return false;
                        }
                    }
                }
            }
#line 533 "WindowModule.cs"
            break;
#line 534 "WindowModule.cs"
        case 40:
        case 41:
#line 536 "WindowModule.cs"
            {
#line 537 "WindowModule.cs"
                float sum = mathblocks_compensated_sum(a, count);
#line 538 "WindowModule.cs"
#line 538 "WindowModule.cs"
                float* csharp2cuda_temp_46 = value;
#line 538 "WindowModule.cs"
                float csharp2cuda_temp_47;
#line 538 "WindowModule.cs"
                if (((source) == (41)))
                {
#line 538 "WindowModule.cs"
                    csharp2cuda_temp_47 = __fdiv_rn(sum, ((float)(count)));
                }
                else
                {
#line 538 "WindowModule.cs"
                    csharp2cuda_temp_47 = sum;
                }
                (*(csharp2cuda_temp_46) = csharp2cuda_temp_47);
#line 539 "WindowModule.cs"
                break;
            }
#line 541 "WindowModule.cs"
        case 42:
        case 43:
#line 543 "WindowModule.cs"
            {
#line 544 "WindowModule.cs"
                if (((count) <= (0)))
                {
#line 545 "WindowModule.cs"
                    return false;
                }
#line 546 "WindowModule.cs"
                float selected = (a)[0];
#line 547 "WindowModule.cs"
                {
#line 547 "WindowModule.cs"
                    int index = 1;
                    while (true)
                    {
                        if (!(((index) < (count))))
                            break;
#line 548 "WindowModule.cs"
#line 548 "WindowModule.cs"
                        float* csharp2cuda_temp_49 = &(selected);
#line 548 "WindowModule.cs"
                        float csharp2cuda_temp_50;
#line 548 "WindowModule.cs"
                        if (((source) == (43)))
                        {
#line 549 "WindowModule.cs"
                            float csharp2cuda_temp_51 = (a)[index];
#line 548 "WindowModule.cs"
                            csharp2cuda_temp_50 = mathblocks_maximum(selected, csharp2cuda_temp_51);
                        }
                        else
                        {
#line 550 "WindowModule.cs"
                            float csharp2cuda_temp_52 = (a)[index];
#line 548 "WindowModule.cs"
                            csharp2cuda_temp_50 = mathblocks_minimum(selected, csharp2cuda_temp_52);
                        }
                        (*(csharp2cuda_temp_49) = csharp2cuda_temp_50);
#line 547 "WindowModule.cs"
                        int* csharp2cuda_temp_48 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_48));
                    }
                }
#line 551 "WindowModule.cs"
#line 551 "WindowModule.cs"
                float* csharp2cuda_temp_53 = value;
                (*(csharp2cuda_temp_53) = selected);
#line 552 "WindowModule.cs"
                return true;
            }
#line 554 "WindowModule.cs"
        case 44:
#line 555 "WindowModule.cs"
            return mathblocks_vector_geometric_mean_value(a, count, scratch, value);
#line 556 "WindowModule.cs"
        case 45:
#line 557 "WindowModule.cs"
#line 557 "WindowModule.cs"
            float* csharp2cuda_temp_54 = value;
            (*(csharp2cuda_temp_54) = mathblocks_compensated_absolute_sum(a, count));
#line 558 "WindowModule.cs"
            break;
#line 559 "WindowModule.cs"
        case 46:
#line 560 "WindowModule.cs"
#line 560 "WindowModule.cs"
            float* csharp2cuda_temp_55 = value;
            (*(csharp2cuda_temp_55) = mathblocks_square_root(mathblocks_compensated_product_sum(a, a, count)));
#line 561 "WindowModule.cs"
            break;
#line 562 "WindowModule.cs"
        case 47:
        case 48:
#line 564 "WindowModule.cs"
            {
#line 565 "WindowModule.cs"
                float csharp2cuda_temp_56;
#line 565 "WindowModule.cs"
                if (((source) == (47)))
                {
#line 565 "WindowModule.cs"
                    csharp2cuda_temp_56 = 0.5f;
                }
                else
                {
#line 565 "WindowModule.cs"
                    csharp2cuda_temp_56 = (first_parameter)->scalar_value;
                }
#line 565 "WindowModule.cs"
                float probability = csharp2cuda_temp_56;
#line 566 "WindowModule.cs"
#line 566 "WindowModule.cs"
                bool csharp2cuda_temp_57;
#line 566 "WindowModule.cs"
                if (!(((count) <= (0))))
                {
#line 566 "WindowModule.cs"
                    csharp2cuda_temp_57 = ((((void*)(scratch))) == (((void*)(nullptr))));
                }
                else
                {
#line 566 "WindowModule.cs"
                    csharp2cuda_temp_57 = true;
                }
#line 566 "WindowModule.cs"
                bool csharp2cuda_temp_58;
#line 566 "WindowModule.cs"
                if (!(csharp2cuda_temp_57))
                {
#line 566 "WindowModule.cs"
                    csharp2cuda_temp_58 = ((probability) < (0.0f));
                }
                else
                {
#line 566 "WindowModule.cs"
                    csharp2cuda_temp_58 = true;
                }
#line 566 "WindowModule.cs"
                bool csharp2cuda_temp_59;
#line 566 "WindowModule.cs"
                if (!(csharp2cuda_temp_58))
                {
#line 566 "WindowModule.cs"
                    csharp2cuda_temp_59 = ((probability) > (1.0f));
                }
                else
                {
#line 566 "WindowModule.cs"
                    csharp2cuda_temp_59 = true;
                }
                if (csharp2cuda_temp_59)
                {
#line 567 "WindowModule.cs"
                    return false;
                }
#line 568 "WindowModule.cs"
#line 568 "WindowModule.cs"
                float* csharp2cuda_temp_60 = value;
#line 568 "WindowModule.cs"
                float csharp2cuda_temp_61 = mathblocks_quantile_values(a, count, scratch, probability);
                (*(csharp2cuda_temp_60) = csharp2cuda_temp_61);
#line 569 "WindowModule.cs"
                break;
            }
#line 571 "WindowModule.cs"
        case 49:
        case 50:
#line 573 "WindowModule.cs"
            return mathblocks_vector_arg_extreme_value(a, count, ((source) == (49)), value);
#line 574 "WindowModule.cs"
        case 51:
#line 575 "WindowModule.cs"
#line 575 "WindowModule.cs"
            float* csharp2cuda_temp_62 = value;
            (*(csharp2cuda_temp_62) = mathblocks_vector_rank_at(a, count, csharp2cuda_i32_sub(count, 1)));
#line 576 "WindowModule.cs"
            return true;
#line 577 "WindowModule.cs"
        case 52:
#line 578 "WindowModule.cs"
            return mathblocks_window_standardize_last(a, count, value);
#line 579 "WindowModule.cs"
        default:
#line 580 "WindowModule.cs"
            return false;
    }
#line 582 "WindowModule.cs"
#line 582 "WindowModule.cs"
    float csharp2cuda_temp_63 = *(value);
    return isfinite(csharp2cuda_temp_63);
}