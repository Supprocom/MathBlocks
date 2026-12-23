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

#line 55 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Add_f9aee319a006c9b4(unsigned long long* low, unsigned long long* high, long long product);

#line 21 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Bits_096528a7d237b0f9(int width);

#line 77 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Distance_30d8afddc9716922(long long left, long long right);

#line 33 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Exponent_9b7c86ca8f588c46(double value);

#line 68 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(float value, double scale);

#line 85 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Row_a013e119fec906fb(float* x, float* y, int end, int width, int bits, long long* totals, unsigned int* sums, float* value);

#line 49 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ double cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Scale_2706a162264c46f1(int exponent);

#line 193 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Slide_eaf5b9cd31c0b966(float* x, float* y, int end, int width, double scaleX, double scaleY, long long* totals, unsigned int* sums);

#line 142 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Start_ae1c7f13b7c0c47f(
    float* x,
    float* y,
    int end,
    int width,
    double scaleX,
    double scaleY,
    int exponentX,
    int exponentY,
    long long* totals,
    unsigned int* sums);

#line 62 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ double cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_ToDouble_58d56dfec3547fd9(unsigned long long low, unsigned long long high);

#line 40 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Unit_8f26e0f086cc2787(double low, double high, int bits);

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

#line 140 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Deviation_44f02818f1246434(unsigned long long* words, int* counts, int capacity, float* sorted, int width, float median);

#line 134 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(unsigned long long* words, int* counts, int capacity, float* sorted, int k, float median);

#line 113 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_FirstMaximum_eff31c8c83c05e95(unsigned long long* words, int* counts, int capacity, float* sorted, int width);

#line 99 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Interpolate_988dee368cd25490(unsigned long long* words, float* sorted, int rank, int width, float probability);

#line 17 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ unsigned long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Key_506b6a19d12f414c(float value, int position);

#line 66 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Place_13b3f5afa0862d1c(int kind, int side, int width, float probability);

#line 73 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Seek_5788d924d55d3ff1(unsigned long long* words, int* cursor, int side, int place, int width);

#line 48 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Start_ae1c7f13b7c0c47f(int kind, unsigned long long* words, int* counts, int capacity, int width, float probability, int* cursor);

#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Track_9e85800d3700e31c(int* cursor, int changed, int change);

#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Value_41f7dca46d3f1b4a(
    int kind,
    unsigned long long* words,
    int* counts,
    int capacity,
    float* sorted,
    int width,
    float probability,
    int* cursor);

#line 136 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Average_467b030b9a34b3c8(float left, float right);

#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Insert_5ada999b33ccc808(float* sorted, int size, float value);

#line 138 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Quantile_0d7747b195b8e3e4(float* sorted, int width, float probability);

#line 32 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Slide_eaf5b9cd31c0b966(float* sorted, int width, float leaving, float entering);

#line 128 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Under_697400b541fbc3cd(float value);

#line 50 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Value_41f7dca46d3f1b4a(float* sorted, int width);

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

#line 979 "WindowModule.cs"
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

#line 324 "WindowModule.cs"
__device__ bool mathblocks_window_central_moment(
    const float* values,
    const int* present,
    int count,
    int rows,
    float order_value,
    float* value);

#line 2068 "WindowModule.cs"
__device__ void mathblocks_window_clear_owned(
    const float* a,
    int first_row,
    int last_row,
    MathBlockSlot* output);

#line 2426 "WindowModule.cs"
__device__ void mathblocks_window_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 224 "WindowModule.cs"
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

#line 935 "WindowModule.cs"
__device__ void mathblocks_window_divide_by_integer(float h, float l, int width, float* qh, float* ql);

#line 684 "WindowModule.cs"
__device__ void mathblocks_window_exact_add(long long* accumulator, float value, int shift, bool subtract);

#line 727 "WindowModule.cs"
__device__ void mathblocks_window_exact_add_square(long long* accumulator, float value, bool subtract);

#line 625 "WindowModule.cs"
__device__ int mathblocks_window_exact_add_to(long long* target, float value, int shift, bool subtract);

#line 788 "WindowModule.cs"
__device__ bool mathblocks_window_exact_any_below(const long long* value, int lowest, int position);

#line 774 "WindowModule.cs"
__device__ long long mathblocks_window_exact_bits(const long long* value, int position, int count);

#line 663 "WindowModule.cs"
__device__ long long mathblocks_window_exact_carry(long long* target, int first, int last);

#line 614 "WindowModule.cs"
__device__ void mathblocks_window_exact_clear(long long* accumulator);

#line 754 "WindowModule.cs"
__device__ int mathblocks_window_exact_load(long long* accumulator, bool* negative);

#line 677 "WindowModule.cs"
__device__ void mathblocks_window_exact_negate(long long* target, int first, int last);

#line 838 "WindowModule.cs"
__device__ void mathblocks_window_exact_read_pair(long long* accumulator, float* high, float* low, bool* zero);

#line 879 "WindowModule.cs"
__device__ float mathblocks_window_exact_read_quotient(long long* accumulator, int divisor);

#line 804 "WindowModule.cs"
__device__ float mathblocks_window_exact_round(const long long* value, int lowest, int top, bool sticky);

#line 916 "WindowModule.cs"
__device__ void mathblocks_window_fast_two_sum(float a, float b, float* s, float* e);

#line 1165 "WindowModule.cs"
__device__ void mathblocks_window_group_ranks(
    const float* group,
    int size,
    unsigned char* pool,
    int* rank,
    float* sorted,
    int lane,
    int lanes);

#line 1440 "WindowModule.cs"
__device__ bool mathblocks_window_has_terms(int source);

#line 969 "WindowModule.cs"
__device__ bool mathblocks_window_in_range(float value, float largest);

#line 293 "WindowModule.cs"
__device__ bool mathblocks_window_includes(const int* present, int row);

#line 1087 "WindowModule.cs"
__device__ bool mathblocks_window_is_order(int source);

#line 1127 "WindowModule.cs"
__device__ void mathblocks_window_key_sort(unsigned long long* keys, int count);

#line 2045 "WindowModule.cs"
__device__ long long mathblocks_window_masked_scratch_count(int index, int width);

#line 1940 "WindowModule.cs"
__device__ int mathblocks_window_masked_source(int index);

#line 1095 "WindowModule.cs"
__device__ long long mathblocks_window_order_group(int width, int lanes);

#line 1242 "WindowModule.cs"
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

#line 1114 "WindowModule.cs"
__device__ long long mathblocks_window_order_scratch_count(int width, int lanes);

#line 1104 "WindowModule.cs"
__device__ long long mathblocks_window_order_set_bytes(long long capacity);

#line 1614 "WindowModule.cs"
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

#line 1680 "WindowModule.cs"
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

#line 608 "WindowModule.cs"
__device__ float mathblocks_window_power_of_two(int exponent);

#line 300 "WindowModule.cs"
__device__ float mathblocks_window_present_sum(
    const float* values,
    const int* present,
    int count);

#line 1885 "WindowModule.cs"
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

#line 1925 "WindowModule.cs"
__device__ void mathblocks_window_publish(MathBlockSlot* output, bool valid, int count, int thread);

#line 398 "WindowModule.cs"
__device__ bool mathblocks_window_relative_decline(
    const float* values,
    const int* present,
    int count,
    float* value);

#line 1367 "WindowModule.cs"
__device__ void mathblocks_window_rolling_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 2092 "WindowModule.cs"
__device__ void mathblocks_window_run(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int thread,
    int threads,
    int scratch_capacity,
    int phase);

#line 193 "WindowModule.cs"
__device__ long long mathblocks_window_scratch_count(int source, int width);

#line 254 "WindowModule.cs"
__device__ float mathblocks_window_scratch_median(float* scratch, int count);

#line 168 "WindowModule.cs"
__device__ int mathblocks_window_series_count(int source);

#line 135 "WindowModule.cs"
__device__ int mathblocks_window_source_arity(int source);

#line 1791 "WindowModule.cs"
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

#line 703 "WindowModule.cs"
__device__ void mathblocks_window_split(float a, float* high, float* low);

#line 924 "WindowModule.cs"
__device__ void mathblocks_window_square(float h, float l, float* sh, float* sl);

#line 263 "WindowModule.cs"
__device__ bool mathblocks_window_standardize_last(
    const float* values,
    int count,
    float* value);

#line 948 "WindowModule.cs"
__device__ float mathblocks_window_subtract_rounded(float ah, float al, float bh, float bl);

#line 1448 "WindowModule.cs"
__device__ float mathblocks_window_term(
    int source,
    const float* a,
    const int* present,
    int width,
    int row,
    float order);

#line 1487 "WindowModule.cs"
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

#line 712 "WindowModule.cs"
__device__ void mathblocks_window_two_product(float a, float b, float* p, float* e);

#line 907 "WindowModule.cs"
__device__ void mathblocks_window_two_sum(float a, float b, float* s, float* e);

#line 451 "WindowModule.cs"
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

#line 55 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Add_f9aee319a006c9b4(unsigned long long* low, unsigned long long* high, long long product)
#line 56 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 57 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_0 = *(low);
#line 57 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long sum = ((csharp2cuda_temp_0) + (((unsigned long long)(product))));
#line 58 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 58 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long* csharp2cuda_temp_1 = high;
#line 58 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 58 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_3 = *(low);
#line 58 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long csharp2cuda_temp_4;
#line 58 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (((sum) < (csharp2cuda_temp_3)))
    {
#line 58 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_4 = 1ull;
    }
    else
    {
#line 58 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_4 = 0ull;
    }
    (*(csharp2cuda_temp_1) = ((csharp2cuda_temp_2) + (csharp2cuda_temp_4)));
#line 59 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 59 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long* csharp2cuda_temp_5 = low;
    (*(csharp2cuda_temp_5) = sum);
}

#line 21 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Bits_096528a7d237b0f9(int width)
#line 22 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 23 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long pairs = csharp2cuda_i64_mul(((long long)(width)), ((long long)(csharp2cuda_i32_sub(width, 1))));
#line 24 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int length = 0;
#line 25 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    while (true)
    {
        if (!(((pairs) > (0LL))))
            break;
#line 26 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        {
#line 27 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 27 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            int* csharp2cuda_temp_0 = &(length);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 28 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 28 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            long long* csharp2cuda_temp_1 = &(pairs);
#line 28 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            long long csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
            (*(csharp2cuda_temp_1) = csharp2cuda_i64_shr(csharp2cuda_temp_2, 1));
        }
    }
#line 30 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    return csharp2cuda_i32_div(csharp2cuda_i32_sub(63, length), 2);
}

#line 77 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Distance_30d8afddc9716922(long long left, long long right)
#line 78 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 79 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 79 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_0;
#line 79 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (((left) > (right)))
    {
#line 79 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_0 = csharp2cuda_i64_sub(left, right);
    }
    else
    {
#line 79 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_0 = csharp2cuda_i64_sub(right, left);
    }
    return csharp2cuda_temp_0;
}

#line 33 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Exponent_9b7c86ca8f588c46(double value)
#line 34 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 35 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    return csharp2cuda_i32_sub(csharp2cuda_i32_from_bits(csharp2cuda_i64_and(csharp2cuda_i64_shr(__double_as_longlong(value), 52), 2047LL)), 1023);
}

#line 68 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ long long cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(float value, double scale)
#line 69 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 70 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    double units = __dmul_rn(((double)(value)), scale);
#line 71 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    double whole = floor(units);
#line 72 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    double fraction = __dsub_rn(units, whole);
#line 73 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long below = csharp2cuda_f64_to_i64(whole);
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    bool csharp2cuda_temp_0;
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (!(((fraction) > (0.5))))
    {
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        bool csharp2cuda_temp_1;
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        if (((fraction) == (0.5)))
        {
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            csharp2cuda_temp_1 = ((csharp2cuda_i64_and(below, 1LL)) != (0LL));
        }
        else
        {
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            csharp2cuda_temp_1 = false;
        }
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
    }
    else
    {
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_0 = true;
    }
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_2;
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (csharp2cuda_temp_0)
    {
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_2 = csharp2cuda_i64_add(below, 1LL);
    }
    else
    {
#line 74 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_2 = below;
    }
    return csharp2cuda_temp_2;
}

#line 85 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Row_a013e119fec906fb(float* x, float* y, int end, int width, int bits, long long* totals, unsigned int* sums, float* value)
#line 86 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 87 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int first = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
#line 88 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float lowX = (x)[first];
#line 89 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float highX = lowX;
#line 90 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float lowY = (y)[first];
#line 91 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float highY = lowY;
#line 92 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 92 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        int row = csharp2cuda_i32_add(first, 1);
        while (true)
        {
            if (!(((row) <= (end))))
                break;
#line 93 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            {
#line 94 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float valueX = (x)[row];
#line 95 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float valueY = (y)[row];
#line 96 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 96 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float* csharp2cuda_temp_1 = &(lowX);
#line 96 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float csharp2cuda_temp_2;
#line 96 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                if (((valueX) < (lowX)))
                {
#line 96 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_2 = valueX;
                }
                else
                {
#line 96 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_2 = lowX;
                }
                (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 97 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 97 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float* csharp2cuda_temp_3 = &(highX);
#line 97 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float csharp2cuda_temp_4;
#line 97 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                if (((valueX) > (highX)))
                {
#line 97 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_4 = valueX;
                }
                else
                {
#line 97 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_4 = highX;
                }
                (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 98 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 98 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float* csharp2cuda_temp_5 = &(lowY);
#line 98 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float csharp2cuda_temp_6;
#line 98 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                if (((valueY) < (lowY)))
                {
#line 98 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_6 = valueY;
                }
                else
                {
#line 98 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_6 = lowY;
                }
                (*(csharp2cuda_temp_5) = csharp2cuda_temp_6);
#line 99 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 99 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float* csharp2cuda_temp_7 = &(highY);
#line 99 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float csharp2cuda_temp_8;
#line 99 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                if (((valueY) > (highY)))
                {
#line 99 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_8 = valueY;
                }
                else
                {
#line 99 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_8 = highY;
                }
                (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
            }
#line 92 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 101 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 101 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    bool csharp2cuda_temp_9;
#line 101 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (!((!(((highX) > (lowX))))))
    {
#line 101 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_9 = (!(((highY) > (lowY))));
    }
    else
    {
#line 101 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_9 = true;
    }
    if (csharp2cuda_temp_9)
#line 102 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 103 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 103 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        long long* csharp2cuda_temp_10 = &((totals)[0]);
        (*(csharp2cuda_temp_10) = 0LL);
#line 104 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        return false;
    }
#line 106 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int exponentX = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Unit_8f26e0f086cc2787(((double)(lowX)), ((double)(highX)), bits);
#line 107 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int exponentY = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Unit_8f26e0f086cc2787(((double)(lowY)), ((double)(highY)), bits);
#line 108 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    double scaleX = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Scale_2706a162264c46f1(exponentX);
#line 109 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    double scaleY = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Scale_2706a162264c46f1(exponentY);
#line 110 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int* a = sums;
#line 111 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int* b = csharp2cuda_pointer_add(sums, width);
#line 112 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 112 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_11 = (totals)[0];
#line 112 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    bool csharp2cuda_temp_12;
#line 112 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (((csharp2cuda_temp_11) == (1LL)))
    {
#line 112 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        long long csharp2cuda_temp_13 = (totals)[1];
#line 112 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_12 = ((csharp2cuda_temp_13) == (((long long)(exponentX))));
    }
    else
    {
#line 112 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_12 = false;
    }
#line 112 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    bool csharp2cuda_temp_14;
#line 112 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (csharp2cuda_temp_12)
    {
#line 112 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        long long csharp2cuda_temp_15 = (totals)[2];
#line 112 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_14 = ((csharp2cuda_temp_15) == (((long long)(exponentY))));
    }
    else
    {
#line 112 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_14 = false;
    }
    if (csharp2cuda_temp_14)
    {
#line 113 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Slide_eaf5b9cd31c0b966(x, y, end, width, scaleX, scaleY, totals, sums);
    }
    else
    {
#line 115 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Start_ae1c7f13b7c0c47f(x, y, end, width, scaleX, scaleY, exponentX, exponentY, totals, sums);
    }
#line 117 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long productsLow = 0ull;
#line 118 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long productsHigh = 0ull;
#line 119 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long squaresALow = 0ull;
#line 120 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long squaresAHigh = 0ull;
#line 121 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long squaresBLow = 0ull;
#line 122 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned long long squaresBHigh = 0ull;
#line 123 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 123 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        int place = 0;
        while (true)
        {
            if (!(((place) < (width))))
                break;
#line 124 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            {
#line 125 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 125 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned long long* csharp2cuda_temp_17 = &(productsLow);
#line 125 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned long long* csharp2cuda_temp_18 = &(productsHigh);
#line 125 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_19 = (a)[place];
#line 125 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_20 = (b)[place];
                cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Add_f9aee319a006c9b4(csharp2cuda_temp_17, csharp2cuda_temp_18, csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_19)), ((long long)(csharp2cuda_temp_20))));
#line 126 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 126 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned long long* csharp2cuda_temp_21 = &(squaresALow);
#line 126 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned long long* csharp2cuda_temp_22 = &(squaresAHigh);
#line 126 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_23 = (a)[place];
#line 126 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_24 = (a)[place];
                cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Add_f9aee319a006c9b4(csharp2cuda_temp_21, csharp2cuda_temp_22, csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_23)), ((long long)(csharp2cuda_temp_24))));
#line 127 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 127 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned long long* csharp2cuda_temp_25 = &(squaresBLow);
#line 127 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned long long* csharp2cuda_temp_26 = &(squaresBHigh);
#line 127 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_27 = (b)[place];
#line 127 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_28 = (b)[place];
                cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Add_f9aee319a006c9b4(csharp2cuda_temp_25, csharp2cuda_temp_26, csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_27)), ((long long)(csharp2cuda_temp_28))));
            }
#line 123 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            int* csharp2cuda_temp_16 = &(place);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
        }
    }
#line 129 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    double square = __dmul_rn(((double)(width)), ((double)(width)));
#line 130 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    double twice = __dmul_rn(2.0, ((double)(width)));
#line 131 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_29 = (totals)[6];
#line 131 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    double sa = ((double)(csharp2cuda_temp_29));
#line 132 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_30 = (totals)[7];
#line 132 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    double sb = ((double)(csharp2cuda_temp_30));
#line 133 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_31 = (totals)[3];
#line 133 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    double covariance = __dadd_rn(__dsub_rn(__dmul_rn(square, __dmul_rn(2.0, ((double)(csharp2cuda_temp_31)))), __dmul_rn(twice, cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_ToDouble_58d56dfec3547fd9(productsLow, productsHigh))), __dmul_rn(sa, sb));
#line 134 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_32 = (totals)[4];
#line 134 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    double varianceX = __dadd_rn(__dsub_rn(__dmul_rn(square, __dmul_rn(2.0, ((double)(csharp2cuda_temp_32)))), __dmul_rn(twice, cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_ToDouble_58d56dfec3547fd9(squaresALow, squaresAHigh))), __dmul_rn(sa, sa));
#line 135 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_33 = (totals)[5];
#line 135 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    double varianceY = __dadd_rn(__dsub_rn(__dmul_rn(square, __dmul_rn(2.0, ((double)(csharp2cuda_temp_33)))), __dmul_rn(twice, cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_ToDouble_58d56dfec3547fd9(squaresBLow, squaresBHigh))), __dmul_rn(sb, sb));
#line 136 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 136 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    double* csharp2cuda_temp_34 = &(covariance);
#line 136 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    double csharp2cuda_temp_35;
#line 136 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (((covariance) > (0.0)))
    {
#line 136 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_35 = covariance;
    }
    else
    {
#line 136 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_35 = 0.0;
    }
    (*(csharp2cuda_temp_34) = csharp2cuda_temp_35);
#line 137 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 137 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float* csharp2cuda_temp_36 = value;
#line 137 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    double csharp2cuda_temp_37 = __ddiv_rn(covariance, sqrt(__dmul_rn(varianceX, varianceY)));
    (*(csharp2cuda_temp_36) = ((float)(sqrt(csharp2cuda_temp_37))));
#line 138 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 138 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float csharp2cuda_temp_38 = *(value);
    return isfinite(csharp2cuda_temp_38);
}

#line 49 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ double cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Scale_2706a162264c46f1(int exponent)
#line 50 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 51 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    return __longlong_as_double(csharp2cuda_i64_shl(((long long)(csharp2cuda_i32_sub(1023, exponent))), 52));
}

#line 193 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Slide_eaf5b9cd31c0b966(float* x, float* y, int end, int width, double scaleX, double scaleY, long long* totals, unsigned int* sums)
#line 194 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 195 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int* a = sums;
#line 196 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int* b = csharp2cuda_pointer_add(sums, width);
#line 197 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int first = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
#line 198 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int newest = csharp2cuda_i32_rem(end, width);
#line 199 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float csharp2cuda_temp_0 = (x)[csharp2cuda_i32_sub(first, 1)];
#line 199 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long oldX = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_0, scaleX);
#line 200 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float csharp2cuda_temp_1 = (y)[csharp2cuda_i32_sub(first, 1)];
#line 200 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long oldY = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_1, scaleY);
#line 201 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float csharp2cuda_temp_2 = (x)[end];
#line 201 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long newX = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_2, scaleX);
#line 202 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    float csharp2cuda_temp_3 = (y)[end];
#line 202 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long newY = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_3, scaleY);
#line 203 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long sumX = 0LL;
#line 204 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long sumY = 0LL;
#line 205 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long goneX = 0LL;
#line 206 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long goneY = 0LL;
#line 207 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long p = 0LL;
#line 208 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long tx = 0LL;
#line 209 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long ty = 0LL;
#line 210 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int place = csharp2cuda_i32_rem(first, width);
#line 211 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 211 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        int row = first;
        while (true)
        {
            if (!(((row) < (end))))
                break;
#line 212 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            {
#line 213 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float csharp2cuda_temp_5 = (x)[row];
#line 213 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long q = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_5, scaleX);
#line 214 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float csharp2cuda_temp_6 = (y)[row];
#line 214 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long r = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_6, scaleY);
#line 215 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long dxOld = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Distance_30d8afddc9716922(q, oldX);
#line 216 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long dyOld = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Distance_30d8afddc9716922(r, oldY);
#line 217 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long dx = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Distance_30d8afddc9716922(q, newX);
#line 218 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long dy = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Distance_30d8afddc9716922(r, newY);
#line 219 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 219 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int* csharp2cuda_temp_7 = &((a)[place]);
#line 219 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_8 = (a)[place];
                (*(csharp2cuda_temp_7) = ((unsigned int)(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(csharp2cuda_temp_8)), dx), dxOld))));
#line 220 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 220 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int* csharp2cuda_temp_9 = &((b)[place]);
#line 220 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_10 = (b)[place];
                (*(csharp2cuda_temp_9) = ((unsigned int)(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(csharp2cuda_temp_10)), dy), dyOld))));
#line 221 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 221 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long* csharp2cuda_temp_11 = &(sumX);
#line 221 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
                (*(csharp2cuda_temp_11) = csharp2cuda_i64_add(csharp2cuda_temp_12, dx));
#line 222 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 222 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long* csharp2cuda_temp_13 = &(sumY);
#line 222 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
                (*(csharp2cuda_temp_13) = csharp2cuda_i64_add(csharp2cuda_temp_14, dy));
#line 223 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 223 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long* csharp2cuda_temp_15 = &(goneX);
#line 223 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long csharp2cuda_temp_16 = *(csharp2cuda_temp_15);
                (*(csharp2cuda_temp_15) = csharp2cuda_i64_add(csharp2cuda_temp_16, dxOld));
#line 224 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 224 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long* csharp2cuda_temp_17 = &(goneY);
#line 224 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
                (*(csharp2cuda_temp_17) = csharp2cuda_i64_add(csharp2cuda_temp_18, dyOld));
#line 225 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 225 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long* csharp2cuda_temp_19 = &(p);
#line 225 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
                (*(csharp2cuda_temp_19) = csharp2cuda_i64_add(csharp2cuda_temp_20, csharp2cuda_i64_sub(csharp2cuda_i64_mul(dx, dy), csharp2cuda_i64_mul(dxOld, dyOld))));
#line 226 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 226 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long* csharp2cuda_temp_21 = &(tx);
#line 226 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long csharp2cuda_temp_22 = *(csharp2cuda_temp_21);
                (*(csharp2cuda_temp_21) = csharp2cuda_i64_add(csharp2cuda_temp_22, csharp2cuda_i64_sub(csharp2cuda_i64_mul(dx, dx), csharp2cuda_i64_mul(dxOld, dxOld))));
#line 227 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 227 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long* csharp2cuda_temp_23 = &(ty);
#line 227 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long csharp2cuda_temp_24 = *(csharp2cuda_temp_23);
                (*(csharp2cuda_temp_23) = csharp2cuda_i64_add(csharp2cuda_temp_24, csharp2cuda_i64_sub(csharp2cuda_i64_mul(dy, dy), csharp2cuda_i64_mul(dyOld, dyOld))));
#line 228 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 228 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                int* csharp2cuda_temp_25 = &(place);
#line 228 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                int csharp2cuda_temp_26;
#line 228 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                if (((csharp2cuda_i32_add(place, 1)) == (width)))
                {
#line 228 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_26 = 0;
                }
                else
                {
#line 228 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    csharp2cuda_temp_26 = csharp2cuda_i32_add(place, 1);
                }
                (*(csharp2cuda_temp_25) = csharp2cuda_temp_26);
            }
#line 211 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            int* csharp2cuda_temp_4 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
        }
    }
#line 230 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 230 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int* csharp2cuda_temp_27 = &((a)[newest]);
    (*(csharp2cuda_temp_27) = ((unsigned int)(sumX)));
#line 231 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 231 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int* csharp2cuda_temp_28 = &((b)[newest]);
    (*(csharp2cuda_temp_28) = ((unsigned int)(sumY)));
#line 232 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 232 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_29 = &((totals)[3]);
#line 232 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_30 = *(csharp2cuda_temp_29);
    (*(csharp2cuda_temp_29) = csharp2cuda_i64_add(csharp2cuda_temp_30, p));
#line 233 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 233 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_31 = &((totals)[4]);
#line 233 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_32 = *(csharp2cuda_temp_31);
    (*(csharp2cuda_temp_31) = csharp2cuda_i64_add(csharp2cuda_temp_32, tx));
#line 234 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 234 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_33 = &((totals)[5]);
#line 234 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_34 = *(csharp2cuda_temp_33);
    (*(csharp2cuda_temp_33) = csharp2cuda_i64_add(csharp2cuda_temp_34, ty));
#line 235 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 235 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_35 = &((totals)[6]);
#line 235 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_36 = *(csharp2cuda_temp_35);
    (*(csharp2cuda_temp_35) = csharp2cuda_i64_add(csharp2cuda_temp_36, csharp2cuda_i64_mul(2LL, csharp2cuda_i64_sub(sumX, goneX))));
#line 236 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 236 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_37 = &((totals)[7]);
#line 236 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long csharp2cuda_temp_38 = *(csharp2cuda_temp_37);
    (*(csharp2cuda_temp_37) = csharp2cuda_i64_add(csharp2cuda_temp_38, csharp2cuda_i64_mul(2LL, csharp2cuda_i64_sub(sumY, goneY))));
}

#line 142 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Start_ae1c7f13b7c0c47f(
    float* x,
    float* y,
    int end,
    int width,
    double scaleX,
    double scaleY,
    int exponentX,
    int exponentY,
    long long* totals,
    unsigned int* sums)
#line 144 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 145 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int* a = sums;
#line 146 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    unsigned int* b = csharp2cuda_pointer_add(sums, width);
#line 147 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int first = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
#line 148 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 148 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        int place = 0;
        while (true)
        {
            if (!(((place) < (width))))
                break;
#line 149 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            {
#line 150 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 150 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int* csharp2cuda_temp_1 = &((a)[place]);
                (*(csharp2cuda_temp_1) = 0u);
#line 151 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 151 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int* csharp2cuda_temp_2 = &((b)[place]);
                (*(csharp2cuda_temp_2) = 0u);
            }
#line 148 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            int* csharp2cuda_temp_0 = &(place);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 153 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long p = 0LL;
#line 154 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long tx = 0LL;
#line 155 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long ty = 0LL;
#line 156 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long sumA = 0LL;
#line 157 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long sumB = 0LL;
#line 158 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 158 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        int row = csharp2cuda_i32_add(first, 1);
        while (true)
        {
            if (!(((row) <= (end))))
                break;
#line 159 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            {
#line 160 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float csharp2cuda_temp_4 = (x)[row];
#line 160 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long rowX = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_4, scaleX);
#line 161 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                float csharp2cuda_temp_5 = (y)[row];
#line 161 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long rowY = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_5, scaleY);
#line 162 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                int place = csharp2cuda_i32_rem(row, width);
#line 163 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                {
#line 163 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                    int other = first;
                    while (true)
                    {
                        if (!(((other) < (row))))
                            break;
#line 164 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                        {
#line 165 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            float csharp2cuda_temp_7 = (x)[other];
#line 165 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            long long dx = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Distance_30d8afddc9716922(rowX, cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_7, scaleX));
#line 166 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            float csharp2cuda_temp_8 = (y)[other];
#line 166 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            long long dy = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Distance_30d8afddc9716922(rowY, cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Quantise_0d6037b195a5e9d3(csharp2cuda_temp_8, scaleY));
#line 167 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            int slot = csharp2cuda_i32_rem(other, width);
#line 168 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 168 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            unsigned int* csharp2cuda_temp_9 = &((a)[place]);
#line 168 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            unsigned int csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
                            (*(csharp2cuda_temp_9) = ((csharp2cuda_temp_10) + (((unsigned int)(dx)))));
#line 169 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 169 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            unsigned int* csharp2cuda_temp_11 = &((a)[slot]);
#line 169 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            unsigned int csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
                            (*(csharp2cuda_temp_11) = ((csharp2cuda_temp_12) + (((unsigned int)(dx)))));
#line 170 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 170 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            unsigned int* csharp2cuda_temp_13 = &((b)[place]);
#line 170 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            unsigned int csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
                            (*(csharp2cuda_temp_13) = ((csharp2cuda_temp_14) + (((unsigned int)(dy)))));
#line 171 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 171 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            unsigned int* csharp2cuda_temp_15 = &((b)[slot]);
#line 171 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            unsigned int csharp2cuda_temp_16 = *(csharp2cuda_temp_15);
                            (*(csharp2cuda_temp_15) = ((csharp2cuda_temp_16) + (((unsigned int)(dy)))));
#line 172 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 172 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            long long* csharp2cuda_temp_17 = &(p);
#line 172 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            long long csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
                            (*(csharp2cuda_temp_17) = csharp2cuda_i64_add(csharp2cuda_temp_18, csharp2cuda_i64_mul(dx, dy)));
#line 173 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 173 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            long long* csharp2cuda_temp_19 = &(tx);
#line 173 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            long long csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
                            (*(csharp2cuda_temp_19) = csharp2cuda_i64_add(csharp2cuda_temp_20, csharp2cuda_i64_mul(dx, dx)));
#line 174 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 174 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            long long* csharp2cuda_temp_21 = &(ty);
#line 174 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                            long long csharp2cuda_temp_22 = *(csharp2cuda_temp_21);
                            (*(csharp2cuda_temp_21) = csharp2cuda_i64_add(csharp2cuda_temp_22, csharp2cuda_i64_mul(dy, dy)));
                        }
#line 163 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                        int* csharp2cuda_temp_6 = &(other);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                    }
                }
            }
#line 158 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            int* csharp2cuda_temp_3 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
        }
    }
#line 177 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    {
#line 177 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        int place = 0;
        while (true)
        {
            if (!(((place) < (width))))
                break;
#line 178 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            {
#line 179 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 179 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long* csharp2cuda_temp_24 = &(sumA);
#line 179 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
#line 179 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_26 = (a)[place];
                (*(csharp2cuda_temp_24) = csharp2cuda_i64_add(csharp2cuda_temp_25, ((long long)(csharp2cuda_temp_26))));
#line 180 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 180 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long* csharp2cuda_temp_27 = &(sumB);
#line 180 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                long long csharp2cuda_temp_28 = *(csharp2cuda_temp_27);
#line 180 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
                unsigned int csharp2cuda_temp_29 = (b)[place];
                (*(csharp2cuda_temp_27) = csharp2cuda_i64_add(csharp2cuda_temp_28, ((long long)(csharp2cuda_temp_29))));
            }
#line 177 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
            int* csharp2cuda_temp_23 = &(place);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_23));
        }
    }
#line 182 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 182 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_30 = &((totals)[0]);
    (*(csharp2cuda_temp_30) = 1LL);
#line 183 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 183 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_31 = &((totals)[1]);
    (*(csharp2cuda_temp_31) = ((long long)(exponentX)));
#line 184 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 184 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_32 = &((totals)[2]);
    (*(csharp2cuda_temp_32) = ((long long)(exponentY)));
#line 185 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 185 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_33 = &((totals)[3]);
    (*(csharp2cuda_temp_33) = p);
#line 186 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 186 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_34 = &((totals)[4]);
    (*(csharp2cuda_temp_34) = tx);
#line 187 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 187 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_35 = &((totals)[5]);
    (*(csharp2cuda_temp_35) = ty);
#line 188 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 188 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_36 = &((totals)[6]);
    (*(csharp2cuda_temp_36) = sumA);
#line 189 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 189 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    long long* csharp2cuda_temp_37 = &((totals)[7]);
    (*(csharp2cuda_temp_37) = sumB);
}

#line 62 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ double cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_ToDouble_58d56dfec3547fd9(unsigned long long low, unsigned long long high)
#line 63 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 64 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    return __dadd_rn(__dmul_rn(((double)(high)), 1.8446744073709552E+19), ((double)(low)));
}

#line 40 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Unit_8f26e0f086cc2787(double low, double high, int bits)
#line 41 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
{
#line 42 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int exponent = csharp2cuda_i32_sub(csharp2cuda_i32_add(cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Exponent_9b7c86ca8f588c46(__dsub_rn(high, low)), 1), bits);
#line 43 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    double csharp2cuda_temp_0;
#line 43 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (((high) > ((-(low)))))
    {
#line 43 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_0 = high;
    }
    else
    {
#line 43 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_0 = (-(low));
    }
#line 43 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    double largest = csharp2cuda_temp_0;
#line 44 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int lowest = csharp2cuda_i32_sub(cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Exponent_9b7c86ca8f588c46(largest), 60);
#line 45 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
#line 45 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int* csharp2cuda_temp_1 = &(exponent);
#line 45 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    int csharp2cuda_temp_2;
#line 45 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    if (((exponent) > (lowest)))
    {
#line 45 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_2 = exponent;
    }
    else
    {
#line 45 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
        csharp2cuda_temp_2 = lowest;
    }
    (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 46 "../../Supprocom.MathBlocks/Core/Distance/MathBlockDistanceWindow.cs"
    return csharp2cuda_i32_shl(csharp2cuda_i32_shr(csharp2cuda_i32_add(exponent, 3), 2), 2);
}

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

#line 140 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Deviation_44f02818f1246434(unsigned long long* words, int* counts, int capacity, float* sorted, int width, float median)
#line 141 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 142 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float position = __fmul_rn(0.5f, ((float)(csharp2cuda_i32_sub(width, 1))));
#line 143 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int lower = csharp2cuda_f64_to_i32(floorf(position));
#line 144 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
#line 145 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float weight = __fsub_rn(position, ((float)(lower)));
#line 146 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((width) == (1)))
    {
#line 147 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        return cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(words, counts, capacity, sorted, 0, median);
    }
#line 148 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int split = csharp2cuda_i32_add(lower, 1);
#line 150 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 150 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, lower);
#line 150 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float csharp2cuda_temp_1 = (sorted)[csharp2cuda_temp_0];
#line 150 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    bool csharp2cuda_temp_2;
#line 150 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((csharp2cuda_temp_1) <= (median)))
    {
#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, split);
#line 151 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_4 = (sorted)[csharp2cuda_temp_3];
#line 150 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_2 = ((csharp2cuda_temp_4) >= (median));
    }
    else
    {
#line 150 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_2 = false;
    }
    if ((!(csharp2cuda_temp_2)))
#line 152 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 153 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int low = 0;
#line 154 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int high = capacity;
#line 155 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        while (true)
        {
            if (!(((low) < (high))))
                break;
#line 156 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            {
#line 157 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int middle = csharp2cuda_i32_add(low, csharp2cuda_i32_shr(csharp2cuda_i32_sub(high, low), 1));
#line 159 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 159 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                float csharp2cuda_temp_5 = (sorted)[middle];
                if ((!(((csharp2cuda_temp_5) >= (median)))))
                {
#line 160 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 160 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    int* csharp2cuda_temp_6 = &(low);
                    (*(csharp2cuda_temp_6) = csharp2cuda_i32_add(middle, 1));
                }
                else
                {
#line 162 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 162 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                    int* csharp2cuda_temp_7 = &(high);
                    (*(csharp2cuda_temp_7) = middle);
                }
            }
        }
#line 164 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 164 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int* csharp2cuda_temp_8 = &(split);
#line 164 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_9 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountBelow_6925fd6819eed9a1(words, counts, capacity, low);
        (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
    }
#line 166 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int take = csharp2cuda_i32_add(lower, 1);
#line 167 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int right = csharp2cuda_i32_sub(width, split);
#line 168 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_10;
#line 168 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((take) > (right)))
    {
#line 168 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_10 = csharp2cuda_i32_sub(take, right);
    }
    else
    {
#line 168 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_10 = 0;
    }
#line 168 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int from = csharp2cuda_temp_10;
#line 169 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_11;
#line 169 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((take) < (split)))
    {
#line 169 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_11 = take;
    }
    else
    {
#line 169 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_11 = split;
    }
#line 169 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int to = csharp2cuda_temp_11;
#line 170 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    while (true)
    {
        if (!(((from) < (to))))
            break;
#line 171 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 172 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int middle = csharp2cuda_i32_add(from, csharp2cuda_i32_shr(csharp2cuda_i32_sub(to, from), 1));
#line 173 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 173 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float csharp2cuda_temp_12 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(words, counts, capacity, sorted, csharp2cuda_i32_sub(csharp2cuda_i32_sub(split, 1), middle), median);
#line 174 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float csharp2cuda_temp_13 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(words, counts, capacity, sorted, csharp2cuda_i32_sub(csharp2cuda_i32_add(split, lower), middle), median);
            if (((csharp2cuda_temp_12) < (csharp2cuda_temp_13)))
            {
#line 175 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 175 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_14 = &(from);
                (*(csharp2cuda_temp_14) = csharp2cuda_i32_add(middle, 1));
            }
            else
            {
#line 177 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 177 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_15 = &(to);
                (*(csharp2cuda_temp_15) = middle);
            }
        }
    }
#line 179 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int taken = from;
#line 180 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int fromRight = csharp2cuda_i32_sub(take, taken);
#line 181 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float lowerValue = 0.0f;
#line 182 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((taken) > (0)))
    {
#line 183 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 183 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float* csharp2cuda_temp_16 = &(lowerValue);
#line 183 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_17 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(words, counts, capacity, sorted, csharp2cuda_i32_sub(split, taken), median);
        (*(csharp2cuda_temp_16) = csharp2cuda_temp_17);
    }
#line 184 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((fromRight) > (0)))
    {
#line 185 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 185 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float* csharp2cuda_temp_18 = &(lowerValue);
#line 185 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_19 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(words, counts, capacity, sorted, csharp2cuda_i32_sub(csharp2cuda_i32_add(split, fromRight), 1), median);
        (*(csharp2cuda_temp_18) = csharp2cuda_f32_maximum(lowerValue, csharp2cuda_temp_19));
    }
#line 186 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float upperValue = lowerValue;
#line 187 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((upper) != (lower)))
#line 188 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 189 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 189 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float* csharp2cuda_temp_20 = &(upperValue);
        (*(csharp2cuda_temp_20) = __int_as_float(csharp2cuda_i32_from_bits(0x7f800000u)));
#line 190 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (((taken) < (split)))
        {
#line 191 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 191 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float* csharp2cuda_temp_21 = &(upperValue);
#line 191 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float csharp2cuda_temp_22 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(words, counts, capacity, sorted, csharp2cuda_i32_sub(csharp2cuda_i32_sub(split, 1), taken), median);
            (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
        }
#line 192 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (((fromRight) < (right)))
        {
#line 193 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 193 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float* csharp2cuda_temp_23 = &(upperValue);
#line 193 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float csharp2cuda_temp_24 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(words, counts, capacity, sorted, csharp2cuda_i32_add(split, fromRight), median);
            (*(csharp2cuda_temp_23) = csharp2cuda_f32_minimum(upperValue, csharp2cuda_temp_24));
        }
    }
#line 195 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return __fadd_rn(__fmul_rn(lowerValue, __fsub_rn(1.0f, weight)), __fmul_rn(upperValue, weight));
}

#line 134 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Distance_30d8afddc9716922(unsigned long long* words, int* counts, int capacity, float* sorted, int k, float median)
#line 134 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, k);
#line 135 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float csharp2cuda_temp_1 = (sorted)[csharp2cuda_temp_0];
    return fabsf(__fsub_rn(csharp2cuda_temp_1, median));
}

#line 113 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_FirstMaximum_eff31c8c83c05e95(unsigned long long* words, int* counts, int capacity, float* sorted, int width)
#line 114 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 115 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int rank = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, csharp2cuda_i32_sub(width, 1));
#line 116 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float value = (sorted)[rank];
#line 117 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((value) != (0.0f)))
    {
#line 118 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        return value;
    }
#line 119 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int low = 0;
#line 120 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int high = rank;
#line 121 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    while (true)
    {
        if (!(((low) < (high))))
            break;
#line 122 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 123 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int middle = csharp2cuda_i32_add(low, csharp2cuda_i32_shr(csharp2cuda_i32_sub(high, low), 1));
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 124 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float csharp2cuda_temp_0 = (sorted)[middle];
            if (((csharp2cuda_temp_0) < (0.0f)))
            {
#line 125 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 125 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_1 = &(low);
                (*(csharp2cuda_temp_1) = csharp2cuda_i32_add(middle, 1));
            }
            else
            {
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 127 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_2 = &(high);
                (*(csharp2cuda_temp_2) = middle);
            }
        }
    }
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int earliest = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountBelow_6925fd6819eed9a1(words, counts, capacity, low);
#line 130 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 130 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, earliest);
    return (sorted)[csharp2cuda_temp_3];
}

#line 99 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Interpolate_988dee368cd25490(unsigned long long* words, float* sorted, int rank, int width, float probability)
#line 100 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 101 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(width, 1))));
#line 102 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int lower = csharp2cuda_f64_to_i32(floorf(position));
#line 103 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
#line 104 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float weight = __fsub_rn(position, ((float)(lower)));
#line 105 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float lowerValue = (sorted)[rank];
#line 106 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((width) == (1)))
    {
#line 107 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        return lowerValue;
    }
#line 108 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float csharp2cuda_temp_0;
#line 108 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((upper) == (lower)))
    {
#line 108 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = lowerValue;
    }
    else
    {
#line 108 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(words, rank);
#line 108 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = (sorted)[csharp2cuda_temp_1];
    }
#line 108 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float upperValue = csharp2cuda_temp_0;
#line 109 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return __fadd_rn(__fmul_rn(lowerValue, __fsub_rn(1.0f, weight)), __fmul_rn(upperValue, weight));
}

#line 17 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ unsigned long long cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Key_506b6a19d12f414c(float value, int position)
#line 18 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_0;
#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((value) == (0.0f)))
    {
#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = 0;
    }
    else
    {
#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = __float_as_int(value);
    }
#line 19 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int bits = csharp2cuda_temp_0;
#line 20 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    unsigned int csharp2cuda_temp_1;
#line 20 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((bits) < (0)))
    {
#line 20 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_1 = (~(((unsigned int)(bits))));
    }
    else
    {
#line 20 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_1 = ((((unsigned int)(bits))) | (2147483648u));
    }
#line 20 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    unsigned int order = csharp2cuda_temp_1;
#line 21 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (isnan(value))
    {
#line 22 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 22 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        unsigned int* csharp2cuda_temp_2 = &(order);
        (*(csharp2cuda_temp_2) = 0u);
    }
#line 23 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return ((csharp2cuda_u64_shl(((unsigned long long)(order)), 32)) | (((unsigned long long)(((unsigned int)(position))))));
}

#line 66 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Place_13b3f5afa0862d1c(int kind, int side, int width, float probability)
#line 67 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float csharp2cuda_temp_0;
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((kind) == (0)))
    {
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = probability;
    }
    else
    {
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_1;
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (((kind) == (1)))
        {
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            float csharp2cuda_temp_2;
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            if (((side) == (0)))
            {
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                csharp2cuda_temp_2 = 0.25f;
            }
            else
            {
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                csharp2cuda_temp_2 = 0.75f;
            }
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_temp_1 = csharp2cuda_temp_2;
        }
        else
        {
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_temp_1 = 0.5f;
        }
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
    }
#line 68 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float at = csharp2cuda_temp_0;
#line 69 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return csharp2cuda_f64_to_i32(floorf(__fmul_rn(at, ((float)(csharp2cuda_i32_sub(width, 1))))));
}

#line 73 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Seek_5788d924d55d3ff1(unsigned long long* words, int* cursor, int side, int place, int width)
#line 74 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 75 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int rank = (cursor)[side];
#line 76 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int below = (cursor)[csharp2cuda_i32_add(2, side)];
#line 77 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 77 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    unsigned long long csharp2cuda_temp_0 = (words)[csharp2cuda_i32_shr(rank, 6)];
    if (((((csharp2cuda_temp_0) & (csharp2cuda_u64_shl(1ull, csharp2cuda_i32_and(rank, 63))))) == (0ull)))
#line 78 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 79 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (((below) < (width)))
#line 80 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 81 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 81 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_1 = &(rank);
#line 81 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int csharp2cuda_temp_2 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(words, rank);
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
        }
        else
#line 84 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        {
#line 85 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 85 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_3 = &(rank);
#line 85 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Previous_f3ff78cc329d3528(words, rank);
            (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 86 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 86 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_5 = &(below);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
        }
    }
#line 89 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
        while (true)
        {
            if (!(((below) < (place))))
                break;
#line 90 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 90 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_7 = &(rank);
#line 90 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int csharp2cuda_temp_8 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Next_0fbf6dc6a1966408(words, rank);
            (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 89 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_6 = &(below);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 91 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
        while (true)
        {
            if (!(((below) > (place))))
                break;
#line 92 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 92 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_10 = &(rank);
#line 92 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int csharp2cuda_temp_11 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Previous_f3ff78cc329d3528(words, rank);
            (*(csharp2cuda_temp_10) = csharp2cuda_temp_11);
#line 91 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_9 = &(below);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_9));
        }
    }
#line 93 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 93 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int* csharp2cuda_temp_12 = &((cursor)[side]);
    (*(csharp2cuda_temp_12) = rank);
#line 94 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 94 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int* csharp2cuda_temp_13 = &((cursor)[csharp2cuda_i32_add(2, side)]);
    (*(csharp2cuda_temp_13) = below);
#line 95 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return rank;
}

#line 48 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Start_ae1c7f13b7c0c47f(int kind, unsigned long long* words, int* counts, int capacity, int width, float probability, int* cursor)
#line 49 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 50 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 50 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int side = 0;
        while (true)
        {
            if (!(((side) < (2))))
                break;
#line 51 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            {
#line 52 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int place = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Place_13b3f5afa0862d1c(kind, side, width, probability);
#line 53 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 53 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_1 = &((cursor)[side]);
#line 53 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int csharp2cuda_temp_2 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Kth_509e7519d15aad96(words, counts, capacity, place);
                (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 54 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 54 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
                int* csharp2cuda_temp_3 = &((cursor)[csharp2cuda_i32_add(2, side)]);
                (*(csharp2cuda_temp_3) = place);
            }
#line 50 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            int* csharp2cuda_temp_0 = &(side);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 58 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Track_9e85800d3700e31c(int* cursor, int changed, int change)
#line 59 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 60 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 60 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_0 = (cursor)[0];
    if (((changed) < (csharp2cuda_temp_0)))
    {
#line 61 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 61 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int* csharp2cuda_temp_1 = &((cursor)[2]);
#line 61 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
        (*(csharp2cuda_temp_1) = csharp2cuda_i32_add(csharp2cuda_temp_2, change));
    }
#line 62 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 62 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int csharp2cuda_temp_3 = (cursor)[1];
    if (((changed) < (csharp2cuda_temp_3)))
    {
#line 63 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 63 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int* csharp2cuda_temp_4 = &((cursor)[3]);
#line 63 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
        (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(csharp2cuda_temp_5, change));
    }
}

#line 26 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Value_41f7dca46d3f1b4a(
    int kind,
    unsigned long long* words,
    int* counts,
    int capacity,
    float* sorted,
    int width,
    float probability,
    int* cursor)
#line 28 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
{
#line 29 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float csharp2cuda_temp_0;
#line 29 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((kind) == (0)))
    {
#line 29 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = probability;
    }
    else
    {
#line 29 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_1;
#line 29 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        if (((kind) == (1)))
        {
#line 29 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_temp_1 = 0.25f;
        }
        else
        {
#line 29 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
            csharp2cuda_temp_1 = 0.5f;
        }
#line 29 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
    }
#line 29 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float at = csharp2cuda_temp_0;
#line 30 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    int rank = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Seek_5788d924d55d3ff1(words, cursor, 0, cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Place_13b3f5afa0862d1c(kind, 0, width, probability), width);
#line 31 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    float first = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Interpolate_988dee368cd25490(words, sorted, rank, width, at);
#line 32 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((kind) == (0)))
    {
#line 33 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        return first;
    }
#line 34 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    if (((kind) == (1)))
#line 35 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    {
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int* csharp2cuda_temp_2 = &(rank);
#line 36 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        int csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Seek_5788d924d55d3ff1(words, cursor, 1, cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Place_13b3f5afa0862d1c(kind, 1, width, probability), width);
        (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 37 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
#line 37 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
        float csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Interpolate_988dee368cd25490(words, sorted, rank, width, 0.75f);
        return __fsub_rn(csharp2cuda_temp_4, first);
    }
#line 39 "../../Supprocom.MathBlocks/Core/Order/MathBlockOrderStatistic.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Deviation_44f02818f1246434(words, counts, capacity, sorted, width, first);
}

#line 136 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Average_467b030b9a34b3c8(float left, float right)
#line 136 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
{
#line 136 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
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

#line 138 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Quantile_0d7747b195b8e3e4(float* sorted, int width, float probability)
#line 139 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
{
#line 140 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(width, 1))));
#line 141 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int lower = csharp2cuda_f64_to_i32(position);
#line 142 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int csharp2cuda_temp_0;
#line 142 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (((csharp2cuda_i32_add(lower, 1)) < (width)))
    {
#line 142 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_add(lower, 1);
    }
    else
    {
#line 142 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_sub(width, 1);
    }
#line 142 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int upper = csharp2cuda_temp_0;
#line 143 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 143 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_1 = (sorted)[lower];
#line 143 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    float csharp2cuda_temp_2 = (sorted)[upper];
#line 143 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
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

#line 128 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Under_697400b541fbc3cd(float value)
#line 129 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
{
#line 130 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (((value) == (0.0f)))
    {
#line 131 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        return (-(1E-45f));
    }
#line 132 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int bits = __float_as_int(value);
#line 133 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
#line 133 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    int csharp2cuda_temp_0;
#line 133 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
    if (((value) > (0.0f)))
    {
#line 133 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_sub(bits, 1);
    }
    else
    {
#line 133 "../../Supprocom.MathBlocks/Core/Order/MathBlockPseudomedian.cs"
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
                        return __fadd_rn(__fmul_rn(largest, 0.5f), __fmul_rn(smallest, 0.5f));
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

#line 979 "WindowModule.cs"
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
#line 991 "WindowModule.cs"
{
#line 992 "WindowModule.cs"
    bool variance = ((source) >= (55));
#line 993 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 993 "WindowModule.cs"
    if (!(((source) == (56))))
    {
#line 993 "WindowModule.cs"
        csharp2cuda_temp_0 = ((source) == (58));
    }
    else
    {
#line 993 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 993 "WindowModule.cs"
    bool sample = csharp2cuda_temp_0;
#line 994 "WindowModule.cs"
    bool deviation = ((source) >= (57));
#line 995 "WindowModule.cs"
    long long* first = scratch;
#line 996 "WindowModule.cs"
    long long* second = csharp2cuda_pointer_add(scratch, 59);
#line 997 "WindowModule.cs"
    mathblocks_window_exact_clear(first);
#line 998 "WindowModule.cs"
    if (variance)
    {
#line 999 "WindowModule.cs"
        mathblocks_window_exact_clear(second);
    }
#line 1000 "WindowModule.cs"
    float csharp2cuda_temp_1;
#line 1000 "WindowModule.cs"
    if (sample)
    {
#line 1000 "WindowModule.cs"
        csharp2cuda_temp_1 = __fsub_rn(((float)(width)), 1.0f);
    }
    else
    {
#line 1000 "WindowModule.cs"
        csharp2cuda_temp_1 = ((float)(width));
    }
#line 1000 "WindowModule.cs"
    float divisor = csharp2cuda_temp_1;
#line 1001 "WindowModule.cs"
    int csharp2cuda_temp_2;
#line 1001 "WindowModule.cs"
    if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1)) < (0)))
    {
#line 1001 "WindowModule.cs"
        csharp2cuda_temp_2 = 0;
    }
    else
    {
#line 1001 "WindowModule.cs"
        csharp2cuda_temp_2 = csharp2cuda_i32_add(csharp2cuda_i32_sub(first_row, width), 1);
    }
#line 1001 "WindowModule.cs"
    int begin = csharp2cuda_temp_2;
#line 1002 "WindowModule.cs"
    int changes = 0;
#line 1003 "WindowModule.cs"
    {
#line 1003 "WindowModule.cs"
        int row = begin;
        while (true)
        {
            if (!(((row) < (last_row))))
                break;
#line 1004 "WindowModule.cs"
            {
#line 1005 "WindowModule.cs"
#line 1005 "WindowModule.cs"
                float csharp2cuda_temp_4 = (x)[row];
                mathblocks_window_exact_add(first, csharp2cuda_temp_4, 0, false);
#line 1006 "WindowModule.cs"
                if (variance)
#line 1007 "WindowModule.cs"
                {
#line 1008 "WindowModule.cs"
#line 1008 "WindowModule.cs"
                    float csharp2cuda_temp_5 = (x)[row];
                    mathblocks_window_exact_add_square(second, csharp2cuda_temp_5, false);
#line 1009 "WindowModule.cs"
#line 1009 "WindowModule.cs"
                    bool csharp2cuda_temp_6;
#line 1009 "WindowModule.cs"
                    if (((row) > (begin)))
                    {
#line 1009 "WindowModule.cs"
                        float csharp2cuda_temp_7 = (x)[row];
#line 1009 "WindowModule.cs"
                        float csharp2cuda_temp_8 = (x)[csharp2cuda_i32_sub(row, 1)];
#line 1009 "WindowModule.cs"
                        csharp2cuda_temp_6 = ((csharp2cuda_temp_7) != (csharp2cuda_temp_8));
                    }
                    else
                    {
#line 1009 "WindowModule.cs"
                        csharp2cuda_temp_6 = false;
                    }
                    if (csharp2cuda_temp_6)
                    {
#line 1010 "WindowModule.cs"
#line 1010 "WindowModule.cs"
                        int* csharp2cuda_temp_9 = &(changes);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
                    }
                }
#line 1012 "WindowModule.cs"
                if (((csharp2cuda_i32_sub(row, width)) >= (begin)))
#line 1013 "WindowModule.cs"
                {
#line 1014 "WindowModule.cs"
#line 1014 "WindowModule.cs"
                    float csharp2cuda_temp_10 = (x)[csharp2cuda_i32_sub(row, width)];
                    mathblocks_window_exact_add(first, csharp2cuda_temp_10, 0, true);
#line 1015 "WindowModule.cs"
                    if (variance)
#line 1016 "WindowModule.cs"
                    {
#line 1017 "WindowModule.cs"
#line 1017 "WindowModule.cs"
                        float csharp2cuda_temp_11 = (x)[csharp2cuda_i32_sub(row, width)];
                        mathblocks_window_exact_add_square(second, csharp2cuda_temp_11, true);
#line 1018 "WindowModule.cs"
#line 1018 "WindowModule.cs"
                        float csharp2cuda_temp_12 = (x)[csharp2cuda_i32_add(csharp2cuda_i32_sub(row, width), 1)];
#line 1018 "WindowModule.cs"
                        float csharp2cuda_temp_13 = (x)[csharp2cuda_i32_sub(row, width)];
                        if (((csharp2cuda_temp_12) != (csharp2cuda_temp_13)))
                        {
#line 1019 "WindowModule.cs"
#line 1019 "WindowModule.cs"
                            int* csharp2cuda_temp_14 = &(changes);
                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_14));
                        }
                    }
                }
#line 1022 "WindowModule.cs"
                if (((row) < (first_row)))
                {
#line 1023 "WindowModule.cs"
                    goto csharp2cuda_for_continue_0;
                }
#line 1024 "WindowModule.cs"
                bool computed = false;
#line 1025 "WindowModule.cs"
                float value = 0.0f;
#line 1026 "WindowModule.cs"
                if (((row) >= (csharp2cuda_i32_sub(width, 1))))
#line 1027 "WindowModule.cs"
                {
#line 1028 "WindowModule.cs"
                    if ((!(variance)))
#line 1029 "WindowModule.cs"
                    {
#line 1030 "WindowModule.cs"
                        float low = 0.0f;
#line 1031 "WindowModule.cs"
                        bool zero = true;
#line 1032 "WindowModule.cs"
                        if (((source) == (54)))
                        {
#line 1033 "WindowModule.cs"
#line 1033 "WindowModule.cs"
                            float* csharp2cuda_temp_15 = &(value);
#line 1033 "WindowModule.cs"
                            float csharp2cuda_temp_16 = mathblocks_window_exact_read_quotient(first, width);
                            (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
                        }
                        else
                        {
#line 1035 "WindowModule.cs"
#line 1035 "WindowModule.cs"
                            float* csharp2cuda_temp_17 = &(value);
#line 1035 "WindowModule.cs"
                            float* csharp2cuda_temp_18 = &(low);
#line 1035 "WindowModule.cs"
                            bool* csharp2cuda_temp_19 = &(zero);
                            mathblocks_window_exact_read_pair(first, csharp2cuda_temp_17, csharp2cuda_temp_18, csharp2cuda_temp_19);
                        }
#line 1036 "WindowModule.cs"
#line 1036 "WindowModule.cs"
                        bool* csharp2cuda_temp_20 = &(computed);
                        (*(csharp2cuda_temp_20) = isfinite(value));
                    }
                    else
#line 1039 "WindowModule.cs"
                    {
#line 1040 "WindowModule.cs"
                        float moment = 0.0f;
#line 1041 "WindowModule.cs"
                        bool in_range = true;
#line 1042 "WindowModule.cs"
                        if (((changes) != (0)))
#line 1043 "WindowModule.cs"
                        {
#line 1044 "WindowModule.cs"
                            float s1h = 0.0f;
#line 1045 "WindowModule.cs"
                            float s1l = 0.0f;
#line 1046 "WindowModule.cs"
                            float s2h = 0.0f;
#line 1047 "WindowModule.cs"
                            float s2l = 0.0f;
#line 1048 "WindowModule.cs"
                            float qh = 0.0f;
#line 1049 "WindowModule.cs"
                            float ql = 0.0f;
#line 1050 "WindowModule.cs"
                            float rh = 0.0f;
#line 1051 "WindowModule.cs"
                            float rl = 0.0f;
#line 1052 "WindowModule.cs"
                            bool s1_zero = true;
#line 1053 "WindowModule.cs"
                            bool s2_zero = true;
#line 1054 "WindowModule.cs"
#line 1054 "WindowModule.cs"
                            float* csharp2cuda_temp_21 = &(s1h);
#line 1054 "WindowModule.cs"
                            float* csharp2cuda_temp_22 = &(s1l);
#line 1054 "WindowModule.cs"
                            bool* csharp2cuda_temp_23 = &(s1_zero);
                            mathblocks_window_exact_read_pair(first, csharp2cuda_temp_21, csharp2cuda_temp_22, csharp2cuda_temp_23);
#line 1055 "WindowModule.cs"
#line 1055 "WindowModule.cs"
                            float* csharp2cuda_temp_24 = &(s2h);
#line 1055 "WindowModule.cs"
                            float* csharp2cuda_temp_25 = &(s2l);
#line 1055 "WindowModule.cs"
                            bool* csharp2cuda_temp_26 = &(s2_zero);
                            mathblocks_window_exact_read_pair(second, csharp2cuda_temp_24, csharp2cuda_temp_25, csharp2cuda_temp_26);
#line 1056 "WindowModule.cs"
#line 1056 "WindowModule.cs"
                            float* csharp2cuda_temp_27 = &(qh);
#line 1056 "WindowModule.cs"
                            float* csharp2cuda_temp_28 = &(ql);
                            mathblocks_window_square(s1h, s1l, csharp2cuda_temp_27, csharp2cuda_temp_28);
#line 1057 "WindowModule.cs"
#line 1057 "WindowModule.cs"
                            float* csharp2cuda_temp_29 = &(rh);
#line 1057 "WindowModule.cs"
                            float* csharp2cuda_temp_30 = &(rl);
                            mathblocks_window_divide_by_integer(qh, ql, width, csharp2cuda_temp_29, csharp2cuda_temp_30);
#line 1058 "WindowModule.cs"
#line 1058 "WindowModule.cs"
                            float* csharp2cuda_temp_31 = &(moment);
#line 1058 "WindowModule.cs"
                            float csharp2cuda_temp_32 = mathblocks_window_subtract_rounded(s2h, s2l, rh, rl);
                            (*(csharp2cuda_temp_31) = csharp2cuda_temp_32);
#line 1059 "WindowModule.cs"
                            float largest = __int_as_float(2139095039);
#line 1060 "WindowModule.cs"
#line 1060 "WindowModule.cs"
                            bool csharp2cuda_temp_33;
#line 1060 "WindowModule.cs"
                            if (!((!(mathblocks_window_in_range(s2h, largest)))))
                            {
#line 1060 "WindowModule.cs"
                                csharp2cuda_temp_33 = (!(mathblocks_window_in_range(qh, largest)));
                            }
                            else
                            {
#line 1060 "WindowModule.cs"
                                csharp2cuda_temp_33 = true;
                            }
#line 1060 "WindowModule.cs"
                            bool csharp2cuda_temp_34;
#line 1060 "WindowModule.cs"
                            if (!(csharp2cuda_temp_33))
                            {
#line 1060 "WindowModule.cs"
                                csharp2cuda_temp_34 = (!(mathblocks_window_in_range(rh, mathblocks_window_power_of_two(115))));
                            }
                            else
                            {
#line 1060 "WindowModule.cs"
                                csharp2cuda_temp_34 = true;
                            }
#line 1060 "WindowModule.cs"
                            bool csharp2cuda_temp_35;
#line 1060 "WindowModule.cs"
                            if (!(csharp2cuda_temp_34))
                            {
#line 1063 "WindowModule.cs"
                                bool csharp2cuda_temp_36;
#line 1063 "WindowModule.cs"
                                if (((s2h) == (0.0f)))
                                {
#line 1063 "WindowModule.cs"
                                    csharp2cuda_temp_36 = (!(s2_zero));
                                }
                                else
                                {
#line 1063 "WindowModule.cs"
                                    csharp2cuda_temp_36 = false;
                                }
#line 1060 "WindowModule.cs"
                                csharp2cuda_temp_35 = csharp2cuda_temp_36;
                            }
                            else
                            {
#line 1060 "WindowModule.cs"
                                csharp2cuda_temp_35 = true;
                            }
#line 1060 "WindowModule.cs"
                            bool csharp2cuda_temp_37;
#line 1060 "WindowModule.cs"
                            if (!(csharp2cuda_temp_35))
                            {
#line 1063 "WindowModule.cs"
                                bool csharp2cuda_temp_38;
#line 1063 "WindowModule.cs"
                                if (((qh) == (0.0f)))
                                {
#line 1063 "WindowModule.cs"
                                    csharp2cuda_temp_38 = ((s1h) != (0.0f));
                                }
                                else
                                {
#line 1063 "WindowModule.cs"
                                    csharp2cuda_temp_38 = false;
                                }
#line 1060 "WindowModule.cs"
                                csharp2cuda_temp_37 = csharp2cuda_temp_38;
                            }
                            else
                            {
#line 1060 "WindowModule.cs"
                                csharp2cuda_temp_37 = true;
                            }
#line 1060 "WindowModule.cs"
                            bool csharp2cuda_temp_39;
#line 1060 "WindowModule.cs"
                            if (!(csharp2cuda_temp_37))
                            {
#line 1064 "WindowModule.cs"
                                bool csharp2cuda_temp_40;
#line 1064 "WindowModule.cs"
                                if (((moment) > (0.0f)))
                                {
#line 1064 "WindowModule.cs"
                                    csharp2cuda_temp_40 = ((moment) < (mathblocks_window_power_of_two(csharp2cuda_i32_neg(101))));
                                }
                                else
                                {
#line 1064 "WindowModule.cs"
                                    csharp2cuda_temp_40 = false;
                                }
#line 1060 "WindowModule.cs"
                                csharp2cuda_temp_39 = csharp2cuda_temp_40;
                            }
                            else
                            {
#line 1060 "WindowModule.cs"
                                csharp2cuda_temp_39 = true;
                            }
                            if (csharp2cuda_temp_39)
                            {
#line 1065 "WindowModule.cs"
#line 1065 "WindowModule.cs"
                                bool* csharp2cuda_temp_41 = &(in_range);
                                (*(csharp2cuda_temp_41) = false);
                            }
                            else
                            {
#line 1066 "WindowModule.cs"
                                if (((moment) <= (0.0f)))
                                {
#line 1067 "WindowModule.cs"
#line 1067 "WindowModule.cs"
                                    float* csharp2cuda_temp_42 = &(moment);
                                    (*(csharp2cuda_temp_42) = 0.0f);
                                }
                            }
                        }
#line 1069 "WindowModule.cs"
#line 1069 "WindowModule.cs"
                        float* csharp2cuda_temp_43 = &(value);
#line 1069 "WindowModule.cs"
                        float csharp2cuda_temp_44 = __fdiv_rn(moment, divisor);
                        (*(csharp2cuda_temp_43) = csharp2cuda_temp_44);
#line 1070 "WindowModule.cs"
                        if (deviation)
                        {
#line 1071 "WindowModule.cs"
#line 1071 "WindowModule.cs"
                            float* csharp2cuda_temp_45 = &(value);
                            (*(csharp2cuda_temp_45) = mathblocks_square_root(value));
                        }
#line 1072 "WindowModule.cs"
#line 1072 "WindowModule.cs"
                        bool* csharp2cuda_temp_46 = &(computed);
#line 1072 "WindowModule.cs"
                        bool csharp2cuda_temp_47;
#line 1072 "WindowModule.cs"
                        if (in_range)
                        {
#line 1072 "WindowModule.cs"
                            csharp2cuda_temp_47 = isfinite(value);
                        }
                        else
                        {
#line 1072 "WindowModule.cs"
                            csharp2cuda_temp_47 = false;
                        }
                        (*(csharp2cuda_temp_46) = csharp2cuda_temp_47);
                    }
                }
#line 1075 "WindowModule.cs"
                if (sibling)
                {
#line 1076 "WindowModule.cs"
#line 1076 "WindowModule.cs"
                    int* csharp2cuda_temp_48 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_48) = computed);
                }
                else
                {
#line 1078 "WindowModule.cs"
#line 1078 "WindowModule.cs"
                    float* csharp2cuda_temp_49 = &((result)[row]);
#line 1078 "WindowModule.cs"
                    float csharp2cuda_temp_50;
#line 1078 "WindowModule.cs"
                    if (computed)
                    {
#line 1078 "WindowModule.cs"
                        csharp2cuda_temp_50 = value;
                    }
                    else
                    {
#line 1078 "WindowModule.cs"
                        csharp2cuda_temp_50 = fill;
                    }
                    (*(csharp2cuda_temp_49) = csharp2cuda_temp_50);
                }
            }
            csharp2cuda_for_continue_0:
#line 1003 "WindowModule.cs"
            int* csharp2cuda_temp_3 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
        }
    }
}

#line 324 "WindowModule.cs"
__device__ bool mathblocks_window_central_moment(
    const float* values,
    const int* present,
    int count,
    int rows,
    float order_value,
    float* value)
#line 332 "WindowModule.cs"
{
#line 333 "WindowModule.cs"
    int order = 0;
#line 334 "WindowModule.cs"
#line 334 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 334 "WindowModule.cs"
    if (!(((rows) <= (0))))
    {
#line 334 "WindowModule.cs"
        int* csharp2cuda_temp_1 = &(order);
#line 334 "WindowModule.cs"
        bool csharp2cuda_temp_2 = mathblocks_nonnegative_integer(order_value, csharp2cuda_temp_1);
#line 334 "WindowModule.cs"
        csharp2cuda_temp_0 = (!(csharp2cuda_temp_2));
    }
    else
    {
#line 334 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 335 "WindowModule.cs"
        return false;
    }
#line 336 "WindowModule.cs"
    float csharp2cuda_temp_3 = mathblocks_window_present_sum(values, present, count);
#line 336 "WindowModule.cs"
    float mean = __fdiv_rn(csharp2cuda_temp_3, ((float)(rows)));
#line 337 "WindowModule.cs"
    float sum = 0.0f;
#line 338 "WindowModule.cs"
    if (((order) == (0)))
#line 339 "WindowModule.cs"
    {
#line 340 "WindowModule.cs"
        {
#line 340 "WindowModule.cs"
            int index = 0;
            while (true)
            {
                if (!(((index) < (count))))
                    break;
#line 341 "WindowModule.cs"
#line 341 "WindowModule.cs"
                float* csharp2cuda_temp_5 = &(sum);
#line 341 "WindowModule.cs"
                float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 341 "WindowModule.cs"
                bool csharp2cuda_temp_7 = mathblocks_window_includes(present, index);
#line 341 "WindowModule.cs"
                float csharp2cuda_temp_8;
#line 341 "WindowModule.cs"
                if (csharp2cuda_temp_7)
                {
#line 341 "WindowModule.cs"
                    csharp2cuda_temp_8 = 1.0f;
                }
                else
                {
#line 341 "WindowModule.cs"
                    csharp2cuda_temp_8 = 0.0f;
                }
                (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, csharp2cuda_temp_8));
#line 340 "WindowModule.cs"
                int* csharp2cuda_temp_4 = &(index);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
            }
        }
    }
    else
    {
#line 343 "WindowModule.cs"
        if (((order) == (1)))
#line 344 "WindowModule.cs"
        {
#line 345 "WindowModule.cs"
            {
#line 345 "WindowModule.cs"
                int index = 0;
                while (true)
                {
                    if (!(((index) < (count))))
                        break;
#line 346 "WindowModule.cs"
#line 346 "WindowModule.cs"
                    float* csharp2cuda_temp_10 = &(sum);
#line 346 "WindowModule.cs"
                    float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 346 "WindowModule.cs"
                    bool csharp2cuda_temp_12 = mathblocks_window_includes(present, index);
#line 346 "WindowModule.cs"
                    float csharp2cuda_temp_13;
#line 346 "WindowModule.cs"
                    if (csharp2cuda_temp_12)
                    {
#line 346 "WindowModule.cs"
                        float csharp2cuda_temp_14 = (values)[index];
#line 346 "WindowModule.cs"
                        csharp2cuda_temp_13 = __fsub_rn(csharp2cuda_temp_14, mean);
                    }
                    else
                    {
#line 346 "WindowModule.cs"
                        csharp2cuda_temp_13 = 0.0f;
                    }
                    (*(csharp2cuda_temp_10) = __fadd_rn(csharp2cuda_temp_11, csharp2cuda_temp_13));
#line 345 "WindowModule.cs"
                    int* csharp2cuda_temp_9 = &(index);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
                }
            }
        }
        else
        {
#line 348 "WindowModule.cs"
            if (((order) == (2)))
#line 349 "WindowModule.cs"
            {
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
                            float csharp2cuda_temp_16 = (values)[index];
#line 352 "WindowModule.cs"
                            float change = __fsub_rn(csharp2cuda_temp_16, mean);
#line 353 "WindowModule.cs"
#line 353 "WindowModule.cs"
                            float* csharp2cuda_temp_17 = &(sum);
#line 353 "WindowModule.cs"
                            float csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
#line 353 "WindowModule.cs"
                            bool csharp2cuda_temp_19 = mathblocks_window_includes(present, index);
#line 353 "WindowModule.cs"
                            float csharp2cuda_temp_20;
#line 353 "WindowModule.cs"
                            if (csharp2cuda_temp_19)
                            {
#line 353 "WindowModule.cs"
                                csharp2cuda_temp_20 = __fmul_rn(change, change);
                            }
                            else
                            {
#line 353 "WindowModule.cs"
                                csharp2cuda_temp_20 = 0.0f;
                            }
                            (*(csharp2cuda_temp_17) = __fadd_rn(csharp2cuda_temp_18, csharp2cuda_temp_20));
                        }
#line 350 "WindowModule.cs"
                        int* csharp2cuda_temp_15 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
                    }
                }
            }
            else
            {
#line 356 "WindowModule.cs"
                if (((order) == (3)))
#line 357 "WindowModule.cs"
                {
#line 358 "WindowModule.cs"
                    {
#line 358 "WindowModule.cs"
                        int index = 0;
                        while (true)
                        {
                            if (!(((index) < (count))))
                                break;
#line 359 "WindowModule.cs"
                            {
#line 360 "WindowModule.cs"
                                float csharp2cuda_temp_22 = (values)[index];
#line 360 "WindowModule.cs"
                                float change = __fsub_rn(csharp2cuda_temp_22, mean);
#line 361 "WindowModule.cs"
#line 361 "WindowModule.cs"
                                float* csharp2cuda_temp_23 = &(sum);
#line 361 "WindowModule.cs"
                                float csharp2cuda_temp_24 = *(csharp2cuda_temp_23);
#line 361 "WindowModule.cs"
                                bool csharp2cuda_temp_25 = mathblocks_window_includes(present, index);
#line 361 "WindowModule.cs"
                                float csharp2cuda_temp_26;
#line 361 "WindowModule.cs"
                                if (csharp2cuda_temp_25)
                                {
#line 361 "WindowModule.cs"
                                    csharp2cuda_temp_26 = __fmul_rn(change, __fmul_rn(change, change));
                                }
                                else
                                {
#line 361 "WindowModule.cs"
                                    csharp2cuda_temp_26 = 0.0f;
                                }
                                (*(csharp2cuda_temp_23) = __fadd_rn(csharp2cuda_temp_24, csharp2cuda_temp_26));
                            }
#line 358 "WindowModule.cs"
                            int* csharp2cuda_temp_21 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
                        }
                    }
                }
                else
                {
#line 364 "WindowModule.cs"
                    if (((order) == (4)))
#line 365 "WindowModule.cs"
                    {
#line 366 "WindowModule.cs"
                        {
#line 366 "WindowModule.cs"
                            int index = 0;
                            while (true)
                            {
                                if (!(((index) < (count))))
                                    break;
#line 367 "WindowModule.cs"
                                {
#line 368 "WindowModule.cs"
                                    float csharp2cuda_temp_28 = (values)[index];
#line 368 "WindowModule.cs"
                                    float change = __fsub_rn(csharp2cuda_temp_28, mean);
#line 369 "WindowModule.cs"
                                    float square = __fmul_rn(change, change);
#line 370 "WindowModule.cs"
#line 370 "WindowModule.cs"
                                    float* csharp2cuda_temp_29 = &(sum);
#line 370 "WindowModule.cs"
                                    float csharp2cuda_temp_30 = *(csharp2cuda_temp_29);
#line 370 "WindowModule.cs"
                                    bool csharp2cuda_temp_31 = mathblocks_window_includes(present, index);
#line 370 "WindowModule.cs"
                                    float csharp2cuda_temp_32;
#line 370 "WindowModule.cs"
                                    if (csharp2cuda_temp_31)
                                    {
#line 370 "WindowModule.cs"
                                        csharp2cuda_temp_32 = __fmul_rn(square, square);
                                    }
                                    else
                                    {
#line 370 "WindowModule.cs"
                                        csharp2cuda_temp_32 = 0.0f;
                                    }
                                    (*(csharp2cuda_temp_29) = __fadd_rn(csharp2cuda_temp_30, csharp2cuda_temp_32));
                                }
#line 366 "WindowModule.cs"
                                int* csharp2cuda_temp_27 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
                            }
                        }
                    }
                    else
#line 374 "WindowModule.cs"
                    {
#line 375 "WindowModule.cs"
                        {
#line 375 "WindowModule.cs"
                            int index = 0;
                            while (true)
                            {
                                if (!(((index) < (count))))
                                    break;
#line 376 "WindowModule.cs"
                                {
#line 377 "WindowModule.cs"
#line 377 "WindowModule.cs"
                                    bool csharp2cuda_temp_34 = mathblocks_window_includes(present, index);
                                    if ((!(csharp2cuda_temp_34)))
                                    {
#line 378 "WindowModule.cs"
                                        goto csharp2cuda_for_continue_6;
                                    }
#line 379 "WindowModule.cs"
                                    float csharp2cuda_temp_35 = (values)[index];
#line 379 "WindowModule.cs"
                                    float power_base = __fsub_rn(csharp2cuda_temp_35, mean);
#line 380 "WindowModule.cs"
                                    float result = 1.0f;
#line 381 "WindowModule.cs"
                                    {
#line 381 "WindowModule.cs"
                                        int remaining = order;
                                        while (true)
                                        {
                                            if (!(((remaining) != (0))))
                                                break;
#line 382 "WindowModule.cs"
                                            {
#line 383 "WindowModule.cs"
                                                if (((csharp2cuda_i32_and(remaining, 1)) != (0)))
                                                {
#line 384 "WindowModule.cs"
#line 384 "WindowModule.cs"
                                                    float* csharp2cuda_temp_38 = &(result);
#line 384 "WindowModule.cs"
                                                    float csharp2cuda_temp_39 = *(csharp2cuda_temp_38);
                                                    (*(csharp2cuda_temp_38) = __fmul_rn(csharp2cuda_temp_39, power_base));
                                                }
#line 385 "WindowModule.cs"
                                                if (((remaining) > (1)))
                                                {
#line 386 "WindowModule.cs"
#line 386 "WindowModule.cs"
                                                    float* csharp2cuda_temp_40 = &(power_base);
#line 386 "WindowModule.cs"
                                                    float csharp2cuda_temp_41 = *(csharp2cuda_temp_40);
                                                    (*(csharp2cuda_temp_40) = __fmul_rn(csharp2cuda_temp_41, power_base));
                                                }
                                            }
#line 381 "WindowModule.cs"
                                            int* csharp2cuda_temp_36 = &(remaining);
#line 381 "WindowModule.cs"
                                            int csharp2cuda_temp_37 = *(csharp2cuda_temp_36);
                                            (*(csharp2cuda_temp_36) = csharp2cuda_i32_shr(csharp2cuda_temp_37, 1));
                                        }
                                    }
#line 388 "WindowModule.cs"
#line 388 "WindowModule.cs"
                                    float* csharp2cuda_temp_42 = &(sum);
#line 388 "WindowModule.cs"
                                    float csharp2cuda_temp_43 = *(csharp2cuda_temp_42);
                                    (*(csharp2cuda_temp_42) = __fadd_rn(csharp2cuda_temp_43, result));
                                }
                                csharp2cuda_for_continue_6:
#line 375 "WindowModule.cs"
                                int* csharp2cuda_temp_33 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_33));
                            }
                        }
                    }
                }
            }
        }
    }
#line 391 "WindowModule.cs"
#line 391 "WindowModule.cs"
    float* csharp2cuda_temp_44 = value;
#line 391 "WindowModule.cs"
    float csharp2cuda_temp_45 = __fdiv_rn(sum, ((float)(rows)));
    (*(csharp2cuda_temp_44) = csharp2cuda_temp_45);
#line 392 "WindowModule.cs"
#line 392 "WindowModule.cs"
    float csharp2cuda_temp_46 = *(value);
    return isfinite(csharp2cuda_temp_46);
}

#line 2068 "WindowModule.cs"
__device__ void mathblocks_window_clear_owned(
    const float* a,
    int first_row,
    int last_row,
    MathBlockSlot* output)
#line 2074 "WindowModule.cs"
{
#line 2075 "WindowModule.cs"
    bool finite = true;
#line 2076 "WindowModule.cs"
    {
#line 2076 "WindowModule.cs"
        int row = first_row;
        while (true)
        {
            if (!(((row) < (last_row))))
                break;
#line 2077 "WindowModule.cs"
#line 2077 "WindowModule.cs"
            bool* csharp2cuda_temp_1 = &(finite);
#line 2077 "WindowModule.cs"
            bool csharp2cuda_temp_2;
#line 2077 "WindowModule.cs"
            if (finite)
            {
#line 2077 "WindowModule.cs"
                float csharp2cuda_temp_3 = (a)[row];
#line 2077 "WindowModule.cs"
                csharp2cuda_temp_2 = isfinite(csharp2cuda_temp_3);
            }
            else
            {
#line 2077 "WindowModule.cs"
                csharp2cuda_temp_2 = false;
            }
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 2076 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 2078 "WindowModule.cs"
    if ((!(finite)))
    {
#line 2079 "WindowModule.cs"
        atomicExch(&((output)->valid), 0);
    }
}

#line 2426 "WindowModule.cs"
__device__ void mathblocks_window_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 2432 "WindowModule.cs"
{
#line 2433 "WindowModule.cs"
    mathblocks_window_run(opcode, inputs, input_count, output, threadIdx.x, blockDim.x, csharp2cuda_i32_neg(1), 0);
}

#line 224 "WindowModule.cs"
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
#line 236 "WindowModule.cs"
{
#line 237 "WindowModule.cs"
    int bits = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Bits_096528a7d237b0f9(width);
#line 238 "WindowModule.cs"
    long long csharp2cuda_temp_0_storage[8];
    long long* totals = csharp2cuda_temp_0_storage;
#line 239 "WindowModule.cs"
#line 239 "WindowModule.cs"
    long long* csharp2cuda_temp_1 = &((totals)[0]);
    (*(csharp2cuda_temp_1) = 0LL);
#line 240 "WindowModule.cs"
    {
#line 240 "WindowModule.cs"
        int end = first_row;
        while (true)
        {
            if (!(((end) < (last_row))))
                break;
#line 241 "WindowModule.cs"
            {
#line 242 "WindowModule.cs"
                bool row_valid = false;
#line 243 "WindowModule.cs"
                float value = 0.0f;
#line 244 "WindowModule.cs"
                if (((end) >= (csharp2cuda_i32_sub(width, 1))))
                {
#line 245 "WindowModule.cs"
#line 245 "WindowModule.cs"
                    bool* csharp2cuda_temp_3 = &(row_valid);
#line 245 "WindowModule.cs"
                    float* csharp2cuda_temp_4 = &(value);
#line 245 "WindowModule.cs"
                    bool csharp2cuda_temp_5 = cs2cuda_Supprocom_MathBlocks_MathBlockDistanceWindow_Row_a013e119fec906fb(x, y, end, width, bits, totals, sums, csharp2cuda_temp_4);
                    (*(csharp2cuda_temp_3) = csharp2cuda_temp_5);
                }
#line 246 "WindowModule.cs"
                if (sibling)
                {
#line 247 "WindowModule.cs"
#line 247 "WindowModule.cs"
                    int* csharp2cuda_temp_6 = &((boolean_result)[end]);
                    (*(csharp2cuda_temp_6) = row_valid);
                }
                else
                {
#line 249 "WindowModule.cs"
#line 249 "WindowModule.cs"
                    float* csharp2cuda_temp_7 = &((result)[end]);
#line 249 "WindowModule.cs"
                    float csharp2cuda_temp_8;
#line 249 "WindowModule.cs"
                    if (row_valid)
                    {
#line 249 "WindowModule.cs"
                        csharp2cuda_temp_8 = value;
                    }
                    else
                    {
#line 249 "WindowModule.cs"
                        csharp2cuda_temp_8 = fill;
                    }
                    (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
                }
            }
#line 240 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(end);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
}

#line 935 "WindowModule.cs"
__device__ void mathblocks_window_divide_by_integer(float h, float l, int width, float* qh, float* ql)
#line 937 "WindowModule.cs"
{
#line 938 "WindowModule.cs"
    float divisor = ((float)(width));
#line 939 "WindowModule.cs"
    float high = __fdiv_rn(h, divisor);
#line 940 "WindowModule.cs"
    float p = 0.0f;
#line 941 "WindowModule.cs"
    float e = 0.0f;
#line 942 "WindowModule.cs"
#line 942 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &(p);
#line 942 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(e);
    mathblocks_window_two_product(high, divisor, csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 943 "WindowModule.cs"
    float low = __fdiv_rn(__fadd_rn(__fsub_rn(__fsub_rn(h, p), e), l), divisor);
#line 944 "WindowModule.cs"
    mathblocks_window_fast_two_sum(high, low, qh, ql);
}

#line 684 "WindowModule.cs"
__device__ void mathblocks_window_exact_add(long long* accumulator, float value, int shift, bool subtract)
#line 686 "WindowModule.cs"
{
#line 687 "WindowModule.cs"
    if (((value) == (0.0f)))
    {
#line 688 "WindowModule.cs"
        return;
    }
#line 689 "WindowModule.cs"
    int index = mathblocks_window_exact_add_to(accumulator, value, shift, subtract);
#line 690 "WindowModule.cs"
#line 690 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (accumulator)[56];
    if (((((long long)(index))) < (csharp2cuda_temp_0)))
    {
#line 691 "WindowModule.cs"
#line 691 "WindowModule.cs"
        long long* csharp2cuda_temp_1 = &((accumulator)[56]);
        (*(csharp2cuda_temp_1) = ((long long)(index)));
    }
#line 692 "WindowModule.cs"
#line 692 "WindowModule.cs"
    long long csharp2cuda_temp_2 = (accumulator)[57];
    if (((((long long)(csharp2cuda_i32_add(index, 1)))) > (csharp2cuda_temp_2)))
    {
#line 693 "WindowModule.cs"
#line 693 "WindowModule.cs"
        long long* csharp2cuda_temp_3 = &((accumulator)[57]);
        (*(csharp2cuda_temp_3) = ((long long)(csharp2cuda_i32_add(index, 1))));
    }
#line 694 "WindowModule.cs"
#line 694 "WindowModule.cs"
    long long* csharp2cuda_temp_4 = &((accumulator)[58]);
#line 694 "WindowModule.cs"
    long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
    (*(csharp2cuda_temp_4) = csharp2cuda_i64_add(csharp2cuda_temp_5, 1LL));
#line 695 "WindowModule.cs"
#line 695 "WindowModule.cs"
    long long csharp2cuda_temp_6 = (accumulator)[58];
    if (((csharp2cuda_temp_6) == (134217728LL)))
#line 696 "WindowModule.cs"
    {
#line 697 "WindowModule.cs"
#line 697 "WindowModule.cs"
        long long csharp2cuda_temp_7 = (accumulator)[56];
#line 697 "WindowModule.cs"
        long long csharp2cuda_temp_8 = (accumulator)[57];
        mathblocks_window_exact_carry(accumulator, csharp2cuda_i32_from_bits(csharp2cuda_temp_7), csharp2cuda_i32_from_bits(csharp2cuda_temp_8));
#line 698 "WindowModule.cs"
#line 698 "WindowModule.cs"
        long long* csharp2cuda_temp_9 = &((accumulator)[57]);
#line 698 "WindowModule.cs"
        long long csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
        (*(csharp2cuda_temp_9) = csharp2cuda_i64_add(csharp2cuda_temp_10, 1LL));
#line 699 "WindowModule.cs"
#line 699 "WindowModule.cs"
        long long* csharp2cuda_temp_11 = &((accumulator)[58]);
        (*(csharp2cuda_temp_11) = 0LL);
    }
}

#line 727 "WindowModule.cs"
__device__ void mathblocks_window_exact_add_square(long long* accumulator, float value, bool subtract)
#line 729 "WindowModule.cs"
{
#line 730 "WindowModule.cs"
    if (((value) == (0.0f)))
    {
#line 731 "WindowModule.cs"
        return;
    }
#line 732 "WindowModule.cs"
    float magnitude = fabsf(value);
#line 733 "WindowModule.cs"
    float scaled = value;
#line 734 "WindowModule.cs"
    int shift = 0;
#line 735 "WindowModule.cs"
    if (((magnitude) < (mathblocks_window_power_of_two(csharp2cuda_i32_neg(40)))))
#line 736 "WindowModule.cs"
    {
#line 737 "WindowModule.cs"
#line 737 "WindowModule.cs"
        float* csharp2cuda_temp_0 = &(scaled);
        (*(csharp2cuda_temp_0) = __fmul_rn(value, mathblocks_window_power_of_two(90)));
#line 738 "WindowModule.cs"
#line 738 "WindowModule.cs"
        int* csharp2cuda_temp_1 = &(shift);
        (*(csharp2cuda_temp_1) = csharp2cuda_i32_neg(180));
    }
    else
    {
#line 740 "WindowModule.cs"
        if (((magnitude) > (mathblocks_window_power_of_two(40))))
#line 741 "WindowModule.cs"
        {
#line 742 "WindowModule.cs"
#line 742 "WindowModule.cs"
            float* csharp2cuda_temp_2 = &(scaled);
            (*(csharp2cuda_temp_2) = __fmul_rn(value, mathblocks_window_power_of_two(csharp2cuda_i32_neg(70))));
#line 743 "WindowModule.cs"
#line 743 "WindowModule.cs"
            int* csharp2cuda_temp_3 = &(shift);
            (*(csharp2cuda_temp_3) = 140);
        }
    }
#line 745 "WindowModule.cs"
    float product = 0.0f;
#line 746 "WindowModule.cs"
    float error = 0.0f;
#line 747 "WindowModule.cs"
#line 747 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(product);
#line 747 "WindowModule.cs"
    float* csharp2cuda_temp_5 = &(error);
    mathblocks_window_two_product(scaled, scaled, csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 748 "WindowModule.cs"
    mathblocks_window_exact_add(accumulator, product, shift, subtract);
#line 749 "WindowModule.cs"
    mathblocks_window_exact_add(accumulator, error, shift, subtract);
}

#line 625 "WindowModule.cs"
__device__ int mathblocks_window_exact_add_to(long long* target, float value, int shift, bool subtract)
#line 627 "WindowModule.cs"
{
#line 628 "WindowModule.cs"
    int bits = __float_as_int(value);
#line 629 "WindowModule.cs"
    bool negative = ((((bits) < (0))) != (subtract));
#line 630 "WindowModule.cs"
    int biased = csharp2cuda_i32_and(csharp2cuda_i32_shr(bits, 23), 255);
#line 631 "WindowModule.cs"
    long long significand = ((long long)(csharp2cuda_i32_and(bits, 8388607)));
#line 632 "WindowModule.cs"
    int exponent;
#line 633 "WindowModule.cs"
    if (((biased) == (0)))
#line 634 "WindowModule.cs"
    {
#line 635 "WindowModule.cs"
#line 635 "WindowModule.cs"
        int* csharp2cuda_temp_0 = &(exponent);
        (*(csharp2cuda_temp_0) = csharp2cuda_i32_neg(149));
    }
    else
#line 638 "WindowModule.cs"
    {
#line 639 "WindowModule.cs"
#line 639 "WindowModule.cs"
        long long* csharp2cuda_temp_1 = &(significand);
#line 639 "WindowModule.cs"
        long long csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
        (*(csharp2cuda_temp_1) = csharp2cuda_i64_or(csharp2cuda_temp_2, csharp2cuda_i64_shl(1LL, 23)));
#line 640 "WindowModule.cs"
#line 640 "WindowModule.cs"
        int* csharp2cuda_temp_3 = &(exponent);
        (*(csharp2cuda_temp_3) = csharp2cuda_i32_sub(biased, 150));
    }
#line 642 "WindowModule.cs"
    int position = csharp2cuda_i32_add(csharp2cuda_i32_add(exponent, shift), 352);
#line 643 "WindowModule.cs"
    int index = csharp2cuda_i32_shr(position, 5);
#line 644 "WindowModule.cs"
    int offset = csharp2cuda_i32_and(position, 31);
#line 645 "WindowModule.cs"
    long long shifted = csharp2cuda_i64_shl(significand, offset);
#line 646 "WindowModule.cs"
    long long first = csharp2cuda_i64_and(shifted, 4294967295LL);
#line 647 "WindowModule.cs"
    long long second = csharp2cuda_i64_shr(shifted, 32);
#line 648 "WindowModule.cs"
    if (negative)
#line 649 "WindowModule.cs"
    {
#line 650 "WindowModule.cs"
#line 650 "WindowModule.cs"
        long long* csharp2cuda_temp_4 = &((target)[index]);
#line 650 "WindowModule.cs"
        long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
        (*(csharp2cuda_temp_4) = csharp2cuda_i64_sub(csharp2cuda_temp_5, first));
#line 651 "WindowModule.cs"
#line 651 "WindowModule.cs"
        long long* csharp2cuda_temp_6 = &((target)[csharp2cuda_i32_add(index, 1)]);
#line 651 "WindowModule.cs"
        long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
        (*(csharp2cuda_temp_6) = csharp2cuda_i64_sub(csharp2cuda_temp_7, second));
    }
    else
#line 654 "WindowModule.cs"
    {
#line 655 "WindowModule.cs"
#line 655 "WindowModule.cs"
        long long* csharp2cuda_temp_8 = &((target)[index]);
#line 655 "WindowModule.cs"
        long long csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
        (*(csharp2cuda_temp_8) = csharp2cuda_i64_add(csharp2cuda_temp_9, first));
#line 656 "WindowModule.cs"
#line 656 "WindowModule.cs"
        long long* csharp2cuda_temp_10 = &((target)[csharp2cuda_i32_add(index, 1)]);
#line 656 "WindowModule.cs"
        long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
        (*(csharp2cuda_temp_10) = csharp2cuda_i64_add(csharp2cuda_temp_11, second));
    }
#line 658 "WindowModule.cs"
    return index;
}

#line 788 "WindowModule.cs"
__device__ bool mathblocks_window_exact_any_below(const long long* value, int lowest, int position)
#line 790 "WindowModule.cs"
{
#line 791 "WindowModule.cs"
    int relative = csharp2cuda_i32_add(position, 352);
#line 792 "WindowModule.cs"
    int index = csharp2cuda_i32_shr(relative, 5);
#line 793 "WindowModule.cs"
    int offset = csharp2cuda_i32_and(relative, 31);
#line 794 "WindowModule.cs"
#line 794 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (value)[index];
    if (((csharp2cuda_i64_and(csharp2cuda_temp_0, csharp2cuda_i64_sub(csharp2cuda_i64_shl(1LL, offset), 1LL))) != (0LL)))
    {
#line 795 "WindowModule.cs"
        return true;
    }
#line 796 "WindowModule.cs"
    {
#line 796 "WindowModule.cs"
        int chunk = lowest;
        while (true)
        {
            if (!(((chunk) < (index))))
                break;
#line 797 "WindowModule.cs"
#line 797 "WindowModule.cs"
            long long csharp2cuda_temp_2 = (value)[chunk];
            if (((csharp2cuda_temp_2) != (0LL)))
            {
#line 798 "WindowModule.cs"
                return true;
            }
#line 796 "WindowModule.cs"
            int* csharp2cuda_temp_1 = &(chunk);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
#line 799 "WindowModule.cs"
    return false;
}

#line 774 "WindowModule.cs"
__device__ long long mathblocks_window_exact_bits(const long long* value, int position, int count)
#line 776 "WindowModule.cs"
{
#line 777 "WindowModule.cs"
    int relative = csharp2cuda_i32_add(position, 352);
#line 778 "WindowModule.cs"
    int index = csharp2cuda_i32_shr(relative, 5);
#line 779 "WindowModule.cs"
    int offset = csharp2cuda_i32_and(relative, 31);
#line 780 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (value)[index];
#line 780 "WindowModule.cs"
    long long csharp2cuda_temp_1 = (value)[csharp2cuda_i32_add(index, 1)];
#line 780 "WindowModule.cs"
    unsigned long long word = ((((unsigned long long)(csharp2cuda_temp_0))) | (csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_temp_1)), 32)));
#line 781 "WindowModule.cs"
    unsigned long long result = csharp2cuda_u64_shr(word, offset);
#line 782 "WindowModule.cs"
    if (((offset) != (0)))
    {
#line 783 "WindowModule.cs"
#line 783 "WindowModule.cs"
        unsigned long long* csharp2cuda_temp_2 = &(result);
#line 783 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 783 "WindowModule.cs"
        long long csharp2cuda_temp_4 = (value)[csharp2cuda_i32_add(index, 2)];
        (*(csharp2cuda_temp_2) = ((csharp2cuda_temp_3) | (csharp2cuda_u64_shl(((unsigned long long)(csharp2cuda_temp_4)), csharp2cuda_i32_sub(64, offset)))));
    }
#line 784 "WindowModule.cs"
    return csharp2cuda_i64_from_bits(((result) & (((csharp2cuda_u64_shl(1ull, count)) - (1ull)))));
}

#line 663 "WindowModule.cs"
__device__ long long mathblocks_window_exact_carry(long long* target, int first, int last)
#line 665 "WindowModule.cs"
{
#line 666 "WindowModule.cs"
    long long carry = 0LL;
#line 667 "WindowModule.cs"
    {
#line 667 "WindowModule.cs"
        int index = first;
        while (true)
        {
            if (!(((index) <= (last))))
                break;
#line 668 "WindowModule.cs"
            {
#line 669 "WindowModule.cs"
                long long csharp2cuda_temp_1 = (target)[index];
#line 669 "WindowModule.cs"
                long long current = csharp2cuda_i64_add(csharp2cuda_temp_1, carry);
#line 670 "WindowModule.cs"
#line 670 "WindowModule.cs"
                long long* csharp2cuda_temp_2 = &(carry);
                (*(csharp2cuda_temp_2) = csharp2cuda_i64_shr(current, 32));
#line 671 "WindowModule.cs"
#line 671 "WindowModule.cs"
                long long* csharp2cuda_temp_3 = &((target)[index]);
                (*(csharp2cuda_temp_3) = csharp2cuda_i64_and(current, 4294967295LL));
            }
#line 667 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 673 "WindowModule.cs"
#line 673 "WindowModule.cs"
    long long* csharp2cuda_temp_4 = &((target)[csharp2cuda_i32_add(last, 1)]);
#line 673 "WindowModule.cs"
    long long csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
    (*(csharp2cuda_temp_4) = csharp2cuda_i64_add(csharp2cuda_temp_5, carry));
#line 674 "WindowModule.cs"
    return (target)[csharp2cuda_i32_add(last, 1)];
}

#line 614 "WindowModule.cs"
__device__ void mathblocks_window_exact_clear(long long* accumulator)
#line 616 "WindowModule.cs"
{
#line 617 "WindowModule.cs"
    {
#line 617 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (56))))
                break;
#line 618 "WindowModule.cs"
#line 618 "WindowModule.cs"
            long long* csharp2cuda_temp_1 = &((accumulator)[index]);
            (*(csharp2cuda_temp_1) = 0LL);
#line 617 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 619 "WindowModule.cs"
#line 619 "WindowModule.cs"
    long long* csharp2cuda_temp_2 = &((accumulator)[56]);
    (*(csharp2cuda_temp_2) = 28LL);
#line 620 "WindowModule.cs"
#line 620 "WindowModule.cs"
    long long* csharp2cuda_temp_3 = &((accumulator)[57]);
    (*(csharp2cuda_temp_3) = csharp2cuda_i64_neg(1LL));
#line 621 "WindowModule.cs"
#line 621 "WindowModule.cs"
    long long* csharp2cuda_temp_4 = &((accumulator)[58]);
    (*(csharp2cuda_temp_4) = 0LL);
}

#line 754 "WindowModule.cs"
__device__ int mathblocks_window_exact_load(long long* accumulator, bool* negative)
#line 756 "WindowModule.cs"
{
#line 757 "WindowModule.cs"
    long long* scratch = csharp2cuda_pointer_add(accumulator, 28);
#line 758 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (accumulator)[56];
#line 758 "WindowModule.cs"
    int lowest = csharp2cuda_i32_from_bits(csharp2cuda_temp_0);
#line 759 "WindowModule.cs"
    long long csharp2cuda_temp_1 = (accumulator)[57];
#line 759 "WindowModule.cs"
    int highest = csharp2cuda_i32_from_bits(csharp2cuda_temp_1);
#line 760 "WindowModule.cs"
    {
#line 760 "WindowModule.cs"
        int index = lowest;
        while (true)
        {
            if (!(((index) <= (highest))))
                break;
#line 761 "WindowModule.cs"
#line 761 "WindowModule.cs"
            long long* csharp2cuda_temp_3 = &((scratch)[index]);
#line 761 "WindowModule.cs"
            long long csharp2cuda_temp_4 = (accumulator)[index];
            (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 760 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
        }
    }
#line 762 "WindowModule.cs"
    {
#line 762 "WindowModule.cs"
        int index = csharp2cuda_i32_add(highest, 1);
        while (true)
        {
            if (!(((index) <= (csharp2cuda_i32_add(highest, 4)))))
                break;
#line 763 "WindowModule.cs"
#line 763 "WindowModule.cs"
            long long* csharp2cuda_temp_6 = &((scratch)[index]);
            (*(csharp2cuda_temp_6) = 0LL);
#line 762 "WindowModule.cs"
            int* csharp2cuda_temp_5 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
        }
    }
#line 764 "WindowModule.cs"
#line 764 "WindowModule.cs"
    bool* csharp2cuda_temp_7 = negative;
#line 764 "WindowModule.cs"
    long long csharp2cuda_temp_8 = mathblocks_window_exact_carry(scratch, lowest, highest);
    (*(csharp2cuda_temp_7) = ((csharp2cuda_temp_8) < (0LL)));
#line 765 "WindowModule.cs"
    if (*(negative))
#line 766 "WindowModule.cs"
    {
#line 767 "WindowModule.cs"
        mathblocks_window_exact_negate(scratch, lowest, csharp2cuda_i32_add(highest, 1));
#line 768 "WindowModule.cs"
        mathblocks_window_exact_carry(scratch, lowest, csharp2cuda_i32_add(highest, 1));
    }
#line 770 "WindowModule.cs"
    return csharp2cuda_i32_add(highest, 1);
}

#line 677 "WindowModule.cs"
__device__ void mathblocks_window_exact_negate(long long* target, int first, int last)
#line 679 "WindowModule.cs"
{
#line 680 "WindowModule.cs"
    {
#line 680 "WindowModule.cs"
        int index = first;
        while (true)
        {
            if (!(((index) <= (last))))
                break;
#line 681 "WindowModule.cs"
#line 681 "WindowModule.cs"
            long long* csharp2cuda_temp_1 = &((target)[index]);
#line 681 "WindowModule.cs"
            long long csharp2cuda_temp_2 = (target)[index];
            (*(csharp2cuda_temp_1) = csharp2cuda_i64_neg(csharp2cuda_temp_2));
#line 680 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
}

#line 838 "WindowModule.cs"
__device__ void mathblocks_window_exact_read_pair(long long* accumulator, float* high, float* low, bool* zero)
#line 840 "WindowModule.cs"
{
#line 841 "WindowModule.cs"
#line 841 "WindowModule.cs"
    float* csharp2cuda_temp_0 = high;
    (*(csharp2cuda_temp_0) = 0.0f);
#line 842 "WindowModule.cs"
#line 842 "WindowModule.cs"
    float* csharp2cuda_temp_1 = low;
    (*(csharp2cuda_temp_1) = 0.0f);
#line 843 "WindowModule.cs"
#line 843 "WindowModule.cs"
    bool* csharp2cuda_temp_2 = zero;
    (*(csharp2cuda_temp_2) = true);
#line 844 "WindowModule.cs"
#line 844 "WindowModule.cs"
    long long csharp2cuda_temp_3 = (accumulator)[57];
    if (((csharp2cuda_temp_3) < (0LL)))
    {
#line 845 "WindowModule.cs"
        return;
    }
#line 846 "WindowModule.cs"
    long long* scratch = csharp2cuda_pointer_add(accumulator, 28);
#line 847 "WindowModule.cs"
    long long csharp2cuda_temp_4 = (accumulator)[56];
#line 847 "WindowModule.cs"
    int lowest = csharp2cuda_i32_from_bits(csharp2cuda_temp_4);
#line 848 "WindowModule.cs"
    bool negative = false;
#line 849 "WindowModule.cs"
    bool* csharp2cuda_temp_5 = &(negative);
#line 849 "WindowModule.cs"
    int top = mathblocks_window_exact_load(accumulator, csharp2cuda_temp_5);
#line 850 "WindowModule.cs"
    {
#line 850 "WindowModule.cs"
        int index = lowest;
        while (true)
        {
            if (!(((index) <= (top))))
                break;
#line 851 "WindowModule.cs"
#line 851 "WindowModule.cs"
            long long csharp2cuda_temp_7 = (scratch)[index];
            if (((csharp2cuda_temp_7) != (0LL)))
            {
#line 852 "WindowModule.cs"
#line 852 "WindowModule.cs"
                bool* csharp2cuda_temp_8 = zero;
                (*(csharp2cuda_temp_8) = false);
            }
#line 850 "WindowModule.cs"
            int* csharp2cuda_temp_6 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 853 "WindowModule.cs"
#line 853 "WindowModule.cs"
    float* csharp2cuda_temp_9 = high;
#line 853 "WindowModule.cs"
    float csharp2cuda_temp_10 = mathblocks_window_exact_round(scratch, lowest, top, false);
    (*(csharp2cuda_temp_9) = csharp2cuda_temp_10);
#line 854 "WindowModule.cs"
#line 854 "WindowModule.cs"
    float csharp2cuda_temp_11 = *(high);
    if ((!(isfinite(csharp2cuda_temp_11))))
#line 855 "WindowModule.cs"
    {
#line 856 "WindowModule.cs"
#line 856 "WindowModule.cs"
        float* csharp2cuda_temp_12 = high;
#line 856 "WindowModule.cs"
        float csharp2cuda_temp_13;
#line 856 "WindowModule.cs"
        if (negative)
        {
#line 856 "WindowModule.cs"
            float csharp2cuda_temp_14 = *(high);
#line 856 "WindowModule.cs"
            csharp2cuda_temp_13 = (-(csharp2cuda_temp_14));
        }
        else
        {
#line 856 "WindowModule.cs"
            csharp2cuda_temp_13 = *(high);
        }
        (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
#line 857 "WindowModule.cs"
        return;
    }
#line 859 "WindowModule.cs"
#line 859 "WindowModule.cs"
    float csharp2cuda_temp_15 = *(high);
    mathblocks_window_exact_add_to(scratch, csharp2cuda_temp_15, 0, true);
#line 860 "WindowModule.cs"
    long long csharp2cuda_temp_16 = mathblocks_window_exact_carry(scratch, lowest, top);
#line 860 "WindowModule.cs"
    bool rest_negative = ((csharp2cuda_temp_16) < (0LL));
#line 861 "WindowModule.cs"
    if (rest_negative)
#line 862 "WindowModule.cs"
    {
#line 863 "WindowModule.cs"
        mathblocks_window_exact_negate(scratch, lowest, csharp2cuda_i32_add(top, 1));
#line 864 "WindowModule.cs"
        mathblocks_window_exact_carry(scratch, lowest, csharp2cuda_i32_add(top, 1));
    }
#line 866 "WindowModule.cs"
#line 866 "WindowModule.cs"
    float* csharp2cuda_temp_17 = low;
#line 866 "WindowModule.cs"
    float csharp2cuda_temp_18 = mathblocks_window_exact_round(scratch, lowest, csharp2cuda_i32_add(top, 1), false);
    (*(csharp2cuda_temp_17) = csharp2cuda_temp_18);
#line 867 "WindowModule.cs"
    if (rest_negative)
    {
#line 868 "WindowModule.cs"
#line 868 "WindowModule.cs"
        float* csharp2cuda_temp_19 = low;
#line 868 "WindowModule.cs"
        float csharp2cuda_temp_20 = *(low);
        (*(csharp2cuda_temp_19) = (-(csharp2cuda_temp_20)));
    }
#line 869 "WindowModule.cs"
    if (negative)
#line 870 "WindowModule.cs"
    {
#line 871 "WindowModule.cs"
#line 871 "WindowModule.cs"
        float* csharp2cuda_temp_21 = high;
#line 871 "WindowModule.cs"
        float csharp2cuda_temp_22 = *(high);
        (*(csharp2cuda_temp_21) = (-(csharp2cuda_temp_22)));
#line 872 "WindowModule.cs"
#line 872 "WindowModule.cs"
        float* csharp2cuda_temp_23 = low;
#line 872 "WindowModule.cs"
        float csharp2cuda_temp_24 = *(low);
        (*(csharp2cuda_temp_23) = (-(csharp2cuda_temp_24)));
    }
}

#line 879 "WindowModule.cs"
__device__ float mathblocks_window_exact_read_quotient(long long* accumulator, int divisor)
#line 881 "WindowModule.cs"
{
#line 882 "WindowModule.cs"
#line 882 "WindowModule.cs"
    long long csharp2cuda_temp_0 = (accumulator)[57];
    if (((csharp2cuda_temp_0) < (0LL)))
    {
#line 883 "WindowModule.cs"
        return 0.0f;
    }
#line 884 "WindowModule.cs"
    long long* scratch = csharp2cuda_pointer_add(accumulator, 28);
#line 885 "WindowModule.cs"
    long long csharp2cuda_temp_1 = (accumulator)[56];
#line 885 "WindowModule.cs"
    int lowest = csharp2cuda_i32_from_bits(csharp2cuda_temp_1);
#line 886 "WindowModule.cs"
    bool negative = false;
#line 887 "WindowModule.cs"
    bool* csharp2cuda_temp_2 = &(negative);
#line 887 "WindowModule.cs"
    int top = mathblocks_window_exact_load(accumulator, csharp2cuda_temp_2);
#line 888 "WindowModule.cs"
    int leading = top;
#line 889 "WindowModule.cs"
    while (true)
    {
#line 889 "WindowModule.cs"
        bool csharp2cuda_temp_3;
#line 889 "WindowModule.cs"
        if (((leading) > (lowest)))
        {
#line 889 "WindowModule.cs"
            long long csharp2cuda_temp_4 = (scratch)[leading];
#line 889 "WindowModule.cs"
            csharp2cuda_temp_3 = ((csharp2cuda_temp_4) == (0LL));
        }
        else
        {
#line 889 "WindowModule.cs"
            csharp2cuda_temp_3 = false;
        }
        if (!(csharp2cuda_temp_3))
            break;
#line 890 "WindowModule.cs"
#line 890 "WindowModule.cs"
        int* csharp2cuda_temp_5 = &(leading);
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
    }
#line 891 "WindowModule.cs"
    int csharp2cuda_temp_6;
#line 891 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(leading, 4)) < (lowest)))
    {
#line 891 "WindowModule.cs"
        csharp2cuda_temp_6 = csharp2cuda_i32_sub(leading, 4);
    }
    else
    {
#line 891 "WindowModule.cs"
        csharp2cuda_temp_6 = lowest;
    }
#line 891 "WindowModule.cs"
    int start = csharp2cuda_temp_6;
#line 892 "WindowModule.cs"
    if (((start) < (0)))
    {
#line 893 "WindowModule.cs"
#line 893 "WindowModule.cs"
        int* csharp2cuda_temp_7 = &(start);
        (*(csharp2cuda_temp_7) = 0);
    }
#line 894 "WindowModule.cs"
    long long remainder = 0LL;
#line 895 "WindowModule.cs"
    {
#line 895 "WindowModule.cs"
        int index = csharp2cuda_i32_add(top, 1);
        while (true)
        {
            if (!(((index) >= (start))))
                break;
#line 896 "WindowModule.cs"
            {
#line 897 "WindowModule.cs"
                long long csharp2cuda_temp_9 = (scratch)[index];
#line 897 "WindowModule.cs"
                long long current = csharp2cuda_i64_or(csharp2cuda_i64_shl(remainder, 32), csharp2cuda_temp_9);
#line 898 "WindowModule.cs"
#line 898 "WindowModule.cs"
                long long* csharp2cuda_temp_10 = &((scratch)[index]);
#line 898 "WindowModule.cs"
                long long csharp2cuda_temp_11 = csharp2cuda_i64_div(current, ((long long)(divisor)));
                (*(csharp2cuda_temp_10) = csharp2cuda_temp_11);
#line 899 "WindowModule.cs"
#line 899 "WindowModule.cs"
                long long* csharp2cuda_temp_12 = &(remainder);
#line 899 "WindowModule.cs"
                long long csharp2cuda_temp_13 = csharp2cuda_i64_rem(current, ((long long)(divisor)));
                (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
            }
#line 895 "WindowModule.cs"
            int* csharp2cuda_temp_8 = &(index);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_8));
        }
    }
#line 901 "WindowModule.cs"
    float result = mathblocks_window_exact_round(scratch, start, csharp2cuda_i32_add(top, 1), ((remainder) != (0LL)));
#line 902 "WindowModule.cs"
    {
#line 902 "WindowModule.cs"
        int index = start;
        while (true)
        {
            if (!(((index) < (lowest))))
                break;
#line 903 "WindowModule.cs"
#line 903 "WindowModule.cs"
            long long* csharp2cuda_temp_15 = &((scratch)[index]);
            (*(csharp2cuda_temp_15) = 0LL);
#line 902 "WindowModule.cs"
            int* csharp2cuda_temp_14 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
        }
    }
#line 904 "WindowModule.cs"
#line 904 "WindowModule.cs"
    float csharp2cuda_temp_16;
#line 904 "WindowModule.cs"
    if (negative)
    {
#line 904 "WindowModule.cs"
        csharp2cuda_temp_16 = (-(result));
    }
    else
    {
#line 904 "WindowModule.cs"
        csharp2cuda_temp_16 = result;
    }
    return csharp2cuda_temp_16;
}

#line 804 "WindowModule.cs"
__device__ float mathblocks_window_exact_round(const long long* value, int lowest, int top, bool sticky)
#line 806 "WindowModule.cs"
{
#line 807 "WindowModule.cs"
    int chunk = top;
#line 808 "WindowModule.cs"
    while (true)
    {
#line 808 "WindowModule.cs"
        bool csharp2cuda_temp_0;
#line 808 "WindowModule.cs"
        if (((chunk) >= (lowest)))
        {
#line 808 "WindowModule.cs"
            long long csharp2cuda_temp_1 = (value)[chunk];
#line 808 "WindowModule.cs"
            csharp2cuda_temp_0 = ((csharp2cuda_temp_1) == (0LL));
        }
        else
        {
#line 808 "WindowModule.cs"
            csharp2cuda_temp_0 = false;
        }
        if (!(csharp2cuda_temp_0))
            break;
#line 809 "WindowModule.cs"
#line 809 "WindowModule.cs"
        int* csharp2cuda_temp_2 = &(chunk);
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_2));
    }
#line 810 "WindowModule.cs"
    if (((chunk) < (lowest)))
    {
#line 811 "WindowModule.cs"
        return 0.0f;
    }
#line 812 "WindowModule.cs"
    long long csharp2cuda_temp_3 = (value)[chunk];
#line 812 "WindowModule.cs"
    int bit = csharp2cuda_i32_sub(31, mathblocks_leading_zeros(((unsigned int)(csharp2cuda_temp_3))));
#line 813 "WindowModule.cs"
    int most = csharp2cuda_i32_add(csharp2cuda_i32_add(csharp2cuda_i32_neg(352), csharp2cuda_i32_mul(32, chunk)), bit);
#line 814 "WindowModule.cs"
    int csharp2cuda_temp_4;
#line 814 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(most, 23)) < (csharp2cuda_i32_neg(149))))
    {
#line 814 "WindowModule.cs"
        csharp2cuda_temp_4 = csharp2cuda_i32_neg(149);
    }
    else
    {
#line 814 "WindowModule.cs"
        csharp2cuda_temp_4 = csharp2cuda_i32_sub(most, 23);
    }
#line 814 "WindowModule.cs"
    int least = csharp2cuda_temp_4;
#line 815 "WindowModule.cs"
    int count = csharp2cuda_i32_add(csharp2cuda_i32_sub(most, least), 1);
#line 816 "WindowModule.cs"
    long long csharp2cuda_temp_5;
#line 816 "WindowModule.cs"
    if (((count) > (0)))
    {
#line 816 "WindowModule.cs"
        csharp2cuda_temp_5 = mathblocks_window_exact_bits(value, least, count);
    }
    else
    {
#line 816 "WindowModule.cs"
        csharp2cuda_temp_5 = 0LL;
    }
#line 816 "WindowModule.cs"
    long long significand = csharp2cuda_temp_5;
#line 817 "WindowModule.cs"
    long long csharp2cuda_temp_6 = mathblocks_window_exact_bits(value, csharp2cuda_i32_sub(least, 1), 1);
#line 817 "WindowModule.cs"
    bool round = ((csharp2cuda_temp_6) != (0LL));
#line 818 "WindowModule.cs"
    bool csharp2cuda_temp_7;
#line 818 "WindowModule.cs"
    if (!(sticky))
    {
#line 818 "WindowModule.cs"
        csharp2cuda_temp_7 = mathblocks_window_exact_any_below(value, lowest, csharp2cuda_i32_sub(least, 1));
    }
    else
    {
#line 818 "WindowModule.cs"
        csharp2cuda_temp_7 = true;
    }
#line 818 "WindowModule.cs"
    bool below = csharp2cuda_temp_7;
#line 819 "WindowModule.cs"
#line 819 "WindowModule.cs"
    bool csharp2cuda_temp_8;
#line 819 "WindowModule.cs"
    if (round)
    {
#line 819 "WindowModule.cs"
        bool csharp2cuda_temp_9;
#line 819 "WindowModule.cs"
        if (!(below))
        {
#line 819 "WindowModule.cs"
            csharp2cuda_temp_9 = ((csharp2cuda_i64_and(significand, 1LL)) != (0LL));
        }
        else
        {
#line 819 "WindowModule.cs"
            csharp2cuda_temp_9 = true;
        }
#line 819 "WindowModule.cs"
        csharp2cuda_temp_8 = csharp2cuda_temp_9;
    }
    else
    {
#line 819 "WindowModule.cs"
        csharp2cuda_temp_8 = false;
    }
    if (csharp2cuda_temp_8)
    {
#line 820 "WindowModule.cs"
#line 820 "WindowModule.cs"
        long long* csharp2cuda_temp_10 = &(significand);
        csharp2cuda_i64_post_increment(*(csharp2cuda_temp_10));
    }
#line 821 "WindowModule.cs"
    if (((significand) == (csharp2cuda_i64_shl(1LL, 24))))
#line 822 "WindowModule.cs"
    {
#line 823 "WindowModule.cs"
#line 823 "WindowModule.cs"
        long long* csharp2cuda_temp_11 = &(significand);
        (*(csharp2cuda_temp_11) = csharp2cuda_i64_shl(1LL, 23));
#line 824 "WindowModule.cs"
#line 824 "WindowModule.cs"
        int* csharp2cuda_temp_12 = &(least);
        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
    }
#line 826 "WindowModule.cs"
    if (((significand) >= (csharp2cuda_i64_shl(1LL, 23))))
#line 827 "WindowModule.cs"
    {
#line 828 "WindowModule.cs"
        int biased = csharp2cuda_i32_add(least, 150);
#line 829 "WindowModule.cs"
        if (((biased) >= (255)))
        {
#line 830 "WindowModule.cs"
            return __int_as_float(2139095040);
        }
#line 831 "WindowModule.cs"
        return __int_as_float(csharp2cuda_i32_or(csharp2cuda_i32_shl(biased, 23), csharp2cuda_i32_from_bits(csharp2cuda_i64_sub(significand, csharp2cuda_i64_shl(1LL, 23)))));
    }
#line 833 "WindowModule.cs"
    return __int_as_float(csharp2cuda_i32_from_bits(significand));
}

#line 916 "WindowModule.cs"
__device__ void mathblocks_window_fast_two_sum(float a, float b, float* s, float* e)
#line 918 "WindowModule.cs"
{
#line 919 "WindowModule.cs"
#line 919 "WindowModule.cs"
    float* csharp2cuda_temp_0 = s;
    (*(csharp2cuda_temp_0) = __fadd_rn(a, b));
#line 920 "WindowModule.cs"
#line 920 "WindowModule.cs"
    float* csharp2cuda_temp_1 = e;
#line 920 "WindowModule.cs"
    float csharp2cuda_temp_2 = *(s);
    (*(csharp2cuda_temp_1) = __fsub_rn(b, __fsub_rn(csharp2cuda_temp_2, a)));
}

#line 1165 "WindowModule.cs"
__device__ void mathblocks_window_group_ranks(
    const float* group,
    int size,
    unsigned char* pool,
    int* rank,
    float* sorted,
    int lane,
    int lanes)
#line 1174 "WindowModule.cs"
{
#line 1175 "WindowModule.cs"
    int chunk = csharp2cuda_i32_div(csharp2cuda_i32_sub(csharp2cuda_i32_add(size, lanes), 1), lanes);
#line 1176 "WindowModule.cs"
    int rounds = 0;
#line 1177 "WindowModule.cs"
    {
#line 1177 "WindowModule.cs"
        long long run = ((long long)(chunk));
        while (true)
        {
            if (!(((run) < (((long long)(size))))))
                break;
#line 1178 "WindowModule.cs"
#line 1178 "WindowModule.cs"
            int* csharp2cuda_temp_2 = &(rounds);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 1177 "WindowModule.cs"
            long long* csharp2cuda_temp_0 = &(run);
#line 1177 "WindowModule.cs"
            long long csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
            (*(csharp2cuda_temp_0) = csharp2cuda_i64_mul(csharp2cuda_temp_1, ((long long)(2))));
        }
    }
#line 1180 "WindowModule.cs"
    unsigned long long* first_array = ((unsigned long long*)(pool));
#line 1181 "WindowModule.cs"
    unsigned long long* second_array = csharp2cuda_pointer_add(first_array, size);
#line 1182 "WindowModule.cs"
    int csharp2cuda_temp_3 = csharp2cuda_i32_rem(rounds, 2);
#line 1182 "WindowModule.cs"
    unsigned long long* csharp2cuda_temp_4;
#line 1182 "WindowModule.cs"
    if (((csharp2cuda_temp_3) == (0)))
    {
#line 1182 "WindowModule.cs"
        csharp2cuda_temp_4 = second_array;
    }
    else
    {
#line 1182 "WindowModule.cs"
        csharp2cuda_temp_4 = first_array;
    }
#line 1182 "WindowModule.cs"
    unsigned long long* from = csharp2cuda_temp_4;
#line 1183 "WindowModule.cs"
    int csharp2cuda_temp_5 = csharp2cuda_i32_rem(rounds, 2);
#line 1183 "WindowModule.cs"
    unsigned long long* csharp2cuda_temp_6;
#line 1183 "WindowModule.cs"
    if (((csharp2cuda_temp_5) == (0)))
    {
#line 1183 "WindowModule.cs"
        csharp2cuda_temp_6 = first_array;
    }
    else
    {
#line 1183 "WindowModule.cs"
        csharp2cuda_temp_6 = second_array;
    }
#line 1183 "WindowModule.cs"
    unsigned long long* to = csharp2cuda_temp_6;
#line 1184 "WindowModule.cs"
    long long begin_long = csharp2cuda_i64_mul(((long long)(lane)), ((long long)(chunk)));
#line 1185 "WindowModule.cs"
    int csharp2cuda_temp_7;
#line 1185 "WindowModule.cs"
    if (((begin_long) < (((long long)(size)))))
    {
#line 1185 "WindowModule.cs"
        csharp2cuda_temp_7 = csharp2cuda_i32_from_bits(begin_long);
    }
    else
    {
#line 1185 "WindowModule.cs"
        csharp2cuda_temp_7 = size;
    }
#line 1185 "WindowModule.cs"
    int begin = csharp2cuda_temp_7;
#line 1186 "WindowModule.cs"
    int csharp2cuda_temp_8;
#line 1186 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(size, begin)) < (chunk)))
    {
#line 1186 "WindowModule.cs"
        csharp2cuda_temp_8 = size;
    }
    else
    {
#line 1186 "WindowModule.cs"
        csharp2cuda_temp_8 = csharp2cuda_i32_add(begin, chunk);
    }
#line 1186 "WindowModule.cs"
    int stop = csharp2cuda_temp_8;
#line 1187 "WindowModule.cs"
    {
#line 1187 "WindowModule.cs"
        int position = begin;
        while (true)
        {
            if (!(((position) < (stop))))
                break;
#line 1188 "WindowModule.cs"
#line 1188 "WindowModule.cs"
            unsigned long long* csharp2cuda_temp_10 = &((from)[position]);
#line 1188 "WindowModule.cs"
            float csharp2cuda_temp_11 = (group)[position];
            (*(csharp2cuda_temp_10) = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Key_506b6a19d12f414c(csharp2cuda_temp_11, position));
#line 1187 "WindowModule.cs"
            int* csharp2cuda_temp_9 = &(position);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
        }
    }
#line 1189 "WindowModule.cs"
    mathblocks_window_key_sort(csharp2cuda_pointer_add(from, begin), csharp2cuda_i32_sub(stop, begin));
#line 1190 "WindowModule.cs"
    __syncthreads();
#line 1191 "WindowModule.cs"
    {
#line 1191 "WindowModule.cs"
        long long run = ((long long)(chunk));
        while (true)
        {
            if (!(((run) < (((long long)(size))))))
                break;
#line 1192 "WindowModule.cs"
            {
#line 1193 "WindowModule.cs"
                if (((begin) < (stop)))
#line 1194 "WindowModule.cs"
                {
#line 1195 "WindowModule.cs"
                    long long csharp2cuda_temp_14 = csharp2cuda_i64_div(((long long)(begin)), csharp2cuda_i64_mul(((long long)(2)), run));
#line 1195 "WindowModule.cs"
                    long long pair = csharp2cuda_i64_mul(csharp2cuda_temp_14, csharp2cuda_i64_mul(((long long)(2)), run));
#line 1196 "WindowModule.cs"
                    long long csharp2cuda_temp_15;
#line 1196 "WindowModule.cs"
                    if (((csharp2cuda_i64_add(pair, run)) < (((long long)(size)))))
                    {
#line 1196 "WindowModule.cs"
                        csharp2cuda_temp_15 = csharp2cuda_i64_add(pair, run);
                    }
                    else
                    {
#line 1196 "WindowModule.cs"
                        csharp2cuda_temp_15 = ((long long)(size));
                    }
#line 1196 "WindowModule.cs"
                    long long middle = csharp2cuda_temp_15;
#line 1197 "WindowModule.cs"
                    long long csharp2cuda_temp_16;
#line 1197 "WindowModule.cs"
                    if (((csharp2cuda_i64_add(pair, csharp2cuda_i64_mul(((long long)(2)), run))) < (((long long)(size)))))
                    {
#line 1197 "WindowModule.cs"
                        csharp2cuda_temp_16 = csharp2cuda_i64_add(pair, csharp2cuda_i64_mul(((long long)(2)), run));
                    }
                    else
                    {
#line 1197 "WindowModule.cs"
                        csharp2cuda_temp_16 = ((long long)(size));
                    }
#line 1197 "WindowModule.cs"
                    long long pair_end = csharp2cuda_temp_16;
#line 1198 "WindowModule.cs"
                    unsigned long long* a = csharp2cuda_pointer_add(from, csharp2cuda_i32_from_bits(pair));
#line 1199 "WindowModule.cs"
                    unsigned long long* b = csharp2cuda_pointer_add(from, csharp2cuda_i32_from_bits(middle));
#line 1200 "WindowModule.cs"
                    int a_count = csharp2cuda_i32_from_bits(csharp2cuda_i64_sub(middle, pair));
#line 1201 "WindowModule.cs"
                    int b_count = csharp2cuda_i32_from_bits(csharp2cuda_i64_sub(pair_end, middle));
#line 1202 "WindowModule.cs"
                    int diagonal = csharp2cuda_i32_from_bits(csharp2cuda_i64_sub(((long long)(begin)), pair));
#line 1203 "WindowModule.cs"
                    int csharp2cuda_temp_17;
#line 1203 "WindowModule.cs"
                    if (((diagonal) > (b_count)))
                    {
#line 1203 "WindowModule.cs"
                        csharp2cuda_temp_17 = csharp2cuda_i32_sub(diagonal, b_count);
                    }
                    else
                    {
#line 1203 "WindowModule.cs"
                        csharp2cuda_temp_17 = 0;
                    }
#line 1203 "WindowModule.cs"
                    int low = csharp2cuda_temp_17;
#line 1204 "WindowModule.cs"
                    int csharp2cuda_temp_18;
#line 1204 "WindowModule.cs"
                    if (((diagonal) < (a_count)))
                    {
#line 1204 "WindowModule.cs"
                        csharp2cuda_temp_18 = diagonal;
                    }
                    else
                    {
#line 1204 "WindowModule.cs"
                        csharp2cuda_temp_18 = a_count;
                    }
#line 1204 "WindowModule.cs"
                    int high = csharp2cuda_temp_18;
#line 1205 "WindowModule.cs"
                    while (true)
                    {
                        if (!(((low) < (high))))
                            break;
#line 1206 "WindowModule.cs"
                        {
#line 1207 "WindowModule.cs"
                            int csharp2cuda_temp_19 = csharp2cuda_i32_div(csharp2cuda_i32_sub(high, low), 2);
#line 1207 "WindowModule.cs"
                            int probe = csharp2cuda_i32_add(low, csharp2cuda_temp_19);
#line 1208 "WindowModule.cs"
#line 1208 "WindowModule.cs"
                            unsigned long long csharp2cuda_temp_20 = (a)[probe];
#line 1208 "WindowModule.cs"
                            unsigned long long csharp2cuda_temp_21 = (b)[csharp2cuda_i32_sub(csharp2cuda_i32_sub(diagonal, 1), probe)];
                            if (((csharp2cuda_temp_20) < (csharp2cuda_temp_21)))
                            {
#line 1209 "WindowModule.cs"
#line 1209 "WindowModule.cs"
                                int* csharp2cuda_temp_22 = &(low);
                                (*(csharp2cuda_temp_22) = csharp2cuda_i32_add(probe, 1));
                            }
                            else
                            {
#line 1211 "WindowModule.cs"
#line 1211 "WindowModule.cs"
                                int* csharp2cuda_temp_23 = &(high);
                                (*(csharp2cuda_temp_23) = probe);
                            }
                        }
                    }
#line 1213 "WindowModule.cs"
                    int i = low;
#line 1214 "WindowModule.cs"
                    int j = csharp2cuda_i32_sub(diagonal, low);
#line 1215 "WindowModule.cs"
                    {
#line 1215 "WindowModule.cs"
                        int index = begin;
                        while (true)
                        {
                            if (!(((index) < (stop))))
                                break;
#line 1216 "WindowModule.cs"
                            {
#line 1217 "WindowModule.cs"
#line 1217 "WindowModule.cs"
                                bool csharp2cuda_temp_25;
#line 1217 "WindowModule.cs"
                                if (!(((j) >= (b_count))))
                                {
#line 1217 "WindowModule.cs"
                                    bool csharp2cuda_temp_26;
#line 1217 "WindowModule.cs"
                                    if (((i) < (a_count)))
                                    {
#line 1217 "WindowModule.cs"
                                        unsigned long long csharp2cuda_temp_27 = (a)[i];
#line 1217 "WindowModule.cs"
                                        unsigned long long csharp2cuda_temp_28 = (b)[j];
#line 1217 "WindowModule.cs"
                                        csharp2cuda_temp_26 = ((csharp2cuda_temp_27) < (csharp2cuda_temp_28));
                                    }
                                    else
                                    {
#line 1217 "WindowModule.cs"
                                        csharp2cuda_temp_26 = false;
                                    }
#line 1217 "WindowModule.cs"
                                    csharp2cuda_temp_25 = csharp2cuda_temp_26;
                                }
                                else
                                {
#line 1217 "WindowModule.cs"
                                    csharp2cuda_temp_25 = true;
                                }
                                if (csharp2cuda_temp_25)
                                {
#line 1218 "WindowModule.cs"
#line 1218 "WindowModule.cs"
                                    unsigned long long* csharp2cuda_temp_29 = &((to)[index]);
#line 1218 "WindowModule.cs"
                                    int* csharp2cuda_temp_30 = &(i);
#line 1218 "WindowModule.cs"
                                    int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 1218 "WindowModule.cs"
                                    unsigned long long csharp2cuda_temp_32 = (a)[csharp2cuda_temp_31];
                                    (*(csharp2cuda_temp_29) = csharp2cuda_temp_32);
                                }
                                else
                                {
#line 1220 "WindowModule.cs"
#line 1220 "WindowModule.cs"
                                    unsigned long long* csharp2cuda_temp_33 = &((to)[index]);
#line 1220 "WindowModule.cs"
                                    int* csharp2cuda_temp_34 = &(j);
#line 1220 "WindowModule.cs"
                                    int csharp2cuda_temp_35 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_34));
#line 1220 "WindowModule.cs"
                                    unsigned long long csharp2cuda_temp_36 = (b)[csharp2cuda_temp_35];
                                    (*(csharp2cuda_temp_33) = csharp2cuda_temp_36);
                                }
                            }
#line 1215 "WindowModule.cs"
                            int* csharp2cuda_temp_24 = &(index);
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
                        }
                    }
                }
#line 1223 "WindowModule.cs"
                __syncthreads();
#line 1224 "WindowModule.cs"
                unsigned long long* swap = from;
#line 1225 "WindowModule.cs"
#line 1225 "WindowModule.cs"
                unsigned long long** csharp2cuda_temp_37 = &(from);
                (*(csharp2cuda_temp_37) = to);
#line 1226 "WindowModule.cs"
#line 1226 "WindowModule.cs"
                unsigned long long** csharp2cuda_temp_38 = &(to);
                (*(csharp2cuda_temp_38) = swap);
            }
#line 1191 "WindowModule.cs"
            long long* csharp2cuda_temp_12 = &(run);
#line 1191 "WindowModule.cs"
            long long csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
            (*(csharp2cuda_temp_12) = csharp2cuda_i64_mul(csharp2cuda_temp_13, ((long long)(2))));
        }
    }
#line 1228 "WindowModule.cs"
    {
#line 1228 "WindowModule.cs"
        int index = begin;
        while (true)
        {
            if (!(((index) < (stop))))
                break;
#line 1229 "WindowModule.cs"
            {
#line 1230 "WindowModule.cs"
                unsigned long long csharp2cuda_temp_40 = (from)[index];
#line 1230 "WindowModule.cs"
                int position = csharp2cuda_i32_from_bits(((unsigned int)(csharp2cuda_temp_40)));
#line 1231 "WindowModule.cs"
#line 1231 "WindowModule.cs"
                int* csharp2cuda_temp_41 = &((rank)[position]);
                (*(csharp2cuda_temp_41) = index);
#line 1232 "WindowModule.cs"
#line 1232 "WindowModule.cs"
                float* csharp2cuda_temp_42 = &((sorted)[index]);
#line 1232 "WindowModule.cs"
                float csharp2cuda_temp_43 = (group)[position];
                (*(csharp2cuda_temp_42) = csharp2cuda_temp_43);
            }
#line 1228 "WindowModule.cs"
            int* csharp2cuda_temp_39 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_39));
        }
    }
#line 1234 "WindowModule.cs"
    __syncthreads();
}

#line 1440 "WindowModule.cs"
__device__ bool mathblocks_window_has_terms(int source)
#line 1442 "WindowModule.cs"
{
#line 1443 "WindowModule.cs"
#line 1443 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 1443 "WindowModule.cs"
    if (!(((source) == (16))))
    {
#line 1443 "WindowModule.cs"
        csharp2cuda_temp_0 = ((source) == (28));
    }
    else
    {
#line 1443 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 1443 "WindowModule.cs"
    bool csharp2cuda_temp_1;
#line 1443 "WindowModule.cs"
    if (!(csharp2cuda_temp_0))
    {
#line 1443 "WindowModule.cs"
        bool csharp2cuda_temp_2;
#line 1443 "WindowModule.cs"
        if (((source) >= (35)))
        {
#line 1443 "WindowModule.cs"
            csharp2cuda_temp_2 = ((source) <= (39));
        }
        else
        {
#line 1443 "WindowModule.cs"
            csharp2cuda_temp_2 = false;
        }
#line 1443 "WindowModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_temp_2;
    }
    else
    {
#line 1443 "WindowModule.cs"
        csharp2cuda_temp_1 = true;
    }
#line 1443 "WindowModule.cs"
    bool csharp2cuda_temp_3;
#line 1443 "WindowModule.cs"
    if (!(csharp2cuda_temp_1))
    {
#line 1443 "WindowModule.cs"
        csharp2cuda_temp_3 = ((source) == (44));
    }
    else
    {
#line 1443 "WindowModule.cs"
        csharp2cuda_temp_3 = true;
    }
    return csharp2cuda_temp_3;
}

#line 969 "WindowModule.cs"
__device__ bool mathblocks_window_in_range(float value, float largest)
#line 971 "WindowModule.cs"
{
#line 972 "WindowModule.cs"
#line 972 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 972 "WindowModule.cs"
    if (!(((value) == (0.0f))))
    {
#line 973 "WindowModule.cs"
        bool csharp2cuda_temp_1;
#line 973 "WindowModule.cs"
        if (((fabsf(value)) >= (mathblocks_window_power_of_two(csharp2cuda_i32_neg(101)))))
        {
#line 973 "WindowModule.cs"
            csharp2cuda_temp_1 = ((fabsf(value)) <= (largest));
        }
        else
        {
#line 973 "WindowModule.cs"
            csharp2cuda_temp_1 = false;
        }
#line 972 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
    }
    else
    {
#line 972 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
    return csharp2cuda_temp_0;
}

#line 293 "WindowModule.cs"
__device__ bool mathblocks_window_includes(const int* present, int row)
#line 295 "WindowModule.cs"
{
#line 296 "WindowModule.cs"
#line 296 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 296 "WindowModule.cs"
    if (!(((((void*)(present))) == (((void*)(nullptr))))))
    {
#line 296 "WindowModule.cs"
        int csharp2cuda_temp_1 = (present)[row];
#line 296 "WindowModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_temp_1) != (0));
    }
    else
    {
#line 296 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
    return csharp2cuda_temp_0;
}

#line 1087 "WindowModule.cs"
__device__ bool mathblocks_window_is_order(int source)
#line 1089 "WindowModule.cs"
{
#line 1090 "WindowModule.cs"
#line 1090 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 1090 "WindowModule.cs"
    if (!(((source) == (3))))
    {
#line 1090 "WindowModule.cs"
        csharp2cuda_temp_0 = ((source) == (8));
    }
    else
    {
#line 1090 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
#line 1090 "WindowModule.cs"
    bool csharp2cuda_temp_1;
#line 1090 "WindowModule.cs"
    if (!(csharp2cuda_temp_0))
    {
#line 1090 "WindowModule.cs"
        csharp2cuda_temp_1 = ((source) == (47));
    }
    else
    {
#line 1090 "WindowModule.cs"
        csharp2cuda_temp_1 = true;
    }
#line 1090 "WindowModule.cs"
    bool csharp2cuda_temp_2;
#line 1090 "WindowModule.cs"
    if (!(csharp2cuda_temp_1))
    {
#line 1090 "WindowModule.cs"
        csharp2cuda_temp_2 = ((source) == (48));
    }
    else
    {
#line 1090 "WindowModule.cs"
        csharp2cuda_temp_2 = true;
    }
    return csharp2cuda_temp_2;
}

#line 1127 "WindowModule.cs"
__device__ void mathblocks_window_key_sort(unsigned long long* keys, int count)
#line 1129 "WindowModule.cs"
{
#line 1130 "WindowModule.cs"
    int start = csharp2cuda_i32_div(count, 2);
#line 1131 "WindowModule.cs"
    int end = count;
#line 1132 "WindowModule.cs"
    while (true)
    {
        if (!(((end) > (1))))
            break;
#line 1133 "WindowModule.cs"
        {
#line 1134 "WindowModule.cs"
            unsigned long long moved = 0ull;
#line 1135 "WindowModule.cs"
            if (((start) > (0)))
#line 1136 "WindowModule.cs"
            {
#line 1137 "WindowModule.cs"
#line 1137 "WindowModule.cs"
                int* csharp2cuda_temp_0 = &(start);
                csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_0));
#line 1138 "WindowModule.cs"
#line 1138 "WindowModule.cs"
                unsigned long long* csharp2cuda_temp_1 = &(moved);
#line 1138 "WindowModule.cs"
                unsigned long long csharp2cuda_temp_2 = (keys)[start];
                (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
            }
            else
#line 1141 "WindowModule.cs"
            {
#line 1142 "WindowModule.cs"
#line 1142 "WindowModule.cs"
                int* csharp2cuda_temp_3 = &(end);
                csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_3));
#line 1143 "WindowModule.cs"
#line 1143 "WindowModule.cs"
                unsigned long long* csharp2cuda_temp_4 = &(moved);
#line 1143 "WindowModule.cs"
                unsigned long long csharp2cuda_temp_5 = (keys)[end];
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 1144 "WindowModule.cs"
#line 1144 "WindowModule.cs"
                unsigned long long* csharp2cuda_temp_6 = &((keys)[end]);
#line 1144 "WindowModule.cs"
                unsigned long long csharp2cuda_temp_7 = (keys)[0];
                (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
            }
#line 1146 "WindowModule.cs"
            int root = start;
#line 1147 "WindowModule.cs"
            int child = csharp2cuda_i32_add(csharp2cuda_i32_mul(2, root), 1);
#line 1148 "WindowModule.cs"
            while (true)
            {
                if (!(((child) < (end))))
                    break;
#line 1149 "WindowModule.cs"
                {
#line 1150 "WindowModule.cs"
#line 1150 "WindowModule.cs"
                    bool csharp2cuda_temp_8;
#line 1150 "WindowModule.cs"
                    if (((csharp2cuda_i32_add(child, 1)) < (end)))
                    {
#line 1150 "WindowModule.cs"
                        unsigned long long csharp2cuda_temp_9 = (keys)[csharp2cuda_i32_add(child, 1)];
#line 1150 "WindowModule.cs"
                        unsigned long long csharp2cuda_temp_10 = (keys)[child];
#line 1150 "WindowModule.cs"
                        csharp2cuda_temp_8 = ((csharp2cuda_temp_9) > (csharp2cuda_temp_10));
                    }
                    else
                    {
#line 1150 "WindowModule.cs"
                        csharp2cuda_temp_8 = false;
                    }
                    if (csharp2cuda_temp_8)
                    {
#line 1151 "WindowModule.cs"
#line 1151 "WindowModule.cs"
                        int* csharp2cuda_temp_11 = &(child);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
                    }
#line 1152 "WindowModule.cs"
#line 1152 "WindowModule.cs"
                    unsigned long long csharp2cuda_temp_12 = (keys)[child];
                    if (((csharp2cuda_temp_12) <= (moved)))
                    {
#line 1153 "WindowModule.cs"
                        break;
                    }
#line 1154 "WindowModule.cs"
#line 1154 "WindowModule.cs"
                    unsigned long long* csharp2cuda_temp_13 = &((keys)[root]);
#line 1154 "WindowModule.cs"
                    unsigned long long csharp2cuda_temp_14 = (keys)[child];
                    (*(csharp2cuda_temp_13) = csharp2cuda_temp_14);
#line 1155 "WindowModule.cs"
#line 1155 "WindowModule.cs"
                    int* csharp2cuda_temp_15 = &(root);
                    (*(csharp2cuda_temp_15) = child);
#line 1156 "WindowModule.cs"
#line 1156 "WindowModule.cs"
                    int* csharp2cuda_temp_16 = &(child);
                    (*(csharp2cuda_temp_16) = csharp2cuda_i32_add(csharp2cuda_i32_mul(2, root), 1));
                }
            }
#line 1158 "WindowModule.cs"
#line 1158 "WindowModule.cs"
            unsigned long long* csharp2cuda_temp_17 = &((keys)[root]);
            (*(csharp2cuda_temp_17) = moved);
        }
    }
}

#line 2045 "WindowModule.cs"
__device__ long long mathblocks_window_masked_scratch_count(int index, int width)
#line 2047 "WindowModule.cs"
{
#line 2048 "WindowModule.cs"
    int source = mathblocks_window_masked_source(index);
#line 2049 "WindowModule.cs"
    if (mathblocks_window_has_terms(source))
    {
#line 2050 "WindowModule.cs"
        return ((long long)(width));
    }
#line 2051 "WindowModule.cs"
#line 2051 "WindowModule.cs"
    bool csharp2cuda_temp_0;
#line 2051 "WindowModule.cs"
    if (!(((source) == (1))))
    {
#line 2051 "WindowModule.cs"
        csharp2cuda_temp_0 = ((source) == (27));
    }
    else
    {
#line 2051 "WindowModule.cs"
        csharp2cuda_temp_0 = true;
    }
    if (csharp2cuda_temp_0)
    {
#line 2052 "WindowModule.cs"
        return ((long long)(0));
    }
#line 2053 "WindowModule.cs"
    int csharp2cuda_temp_1;
#line 2053 "WindowModule.cs"
    if (((source) == (25)))
    {
#line 2053 "WindowModule.cs"
        csharp2cuda_temp_1 = 0;
    }
    else
    {
#line 2053 "WindowModule.cs"
        csharp2cuda_temp_1 = mathblocks_window_series_count(source);
    }
#line 2053 "WindowModule.cs"
    long long float_series = ((long long)(csharp2cuda_temp_1));
#line 2054 "WindowModule.cs"
    int csharp2cuda_temp_2;
#line 2054 "WindowModule.cs"
    if (((source) == (25)))
    {
#line 2054 "WindowModule.cs"
        csharp2cuda_temp_2 = 2;
    }
    else
    {
#line 2054 "WindowModule.cs"
        csharp2cuda_temp_2 = 1;
    }
#line 2054 "WindowModule.cs"
    long long int_slots = ((long long)(csharp2cuda_temp_2));
#line 2055 "WindowModule.cs"
    return csharp2cuda_i64_add(mathblocks_window_scratch_count(source, width), csharp2cuda_i64_mul(csharp2cuda_i64_add(float_series, int_slots), ((long long)(width))));
}

#line 1940 "WindowModule.cs"
__device__ int mathblocks_window_masked_source(int index)
#line 1942 "WindowModule.cs"
{
#line 1943 "WindowModule.cs"
    switch (index)
    {
#line 1945 "WindowModule.cs"
        case 0:
#line 1946 "WindowModule.cs"
            return 42;
#line 1947 "WindowModule.cs"
        case 1:
#line 1948 "WindowModule.cs"
            return 41;
#line 1949 "WindowModule.cs"
        case 2:
#line 1950 "WindowModule.cs"
            return 17;
#line 1951 "WindowModule.cs"
        case 3:
#line 1952 "WindowModule.cs"
            return 50;
#line 1953 "WindowModule.cs"
        case 4:
#line 1954 "WindowModule.cs"
            return 52;
#line 1955 "WindowModule.cs"
        case 5:
#line 1956 "WindowModule.cs"
            return 19;
#line 1957 "WindowModule.cs"
        case 6:
#line 1958 "WindowModule.cs"
            return 13;
#line 1959 "WindowModule.cs"
        case 7:
#line 1960 "WindowModule.cs"
            return 31;
#line 1961 "WindowModule.cs"
        case 8:
#line 1962 "WindowModule.cs"
            return 26;
#line 1963 "WindowModule.cs"
        case 9:
#line 1964 "WindowModule.cs"
            return 43;
#line 1965 "WindowModule.cs"
        case 10:
#line 1966 "WindowModule.cs"
            return 40;
#line 1967 "WindowModule.cs"
        case 11:
#line 1968 "WindowModule.cs"
            return 27;
#line 1969 "WindowModule.cs"
        case 12:
#line 1970 "WindowModule.cs"
            return 45;
#line 1971 "WindowModule.cs"
        case 13:
#line 1972 "WindowModule.cs"
            return 11;
#line 1973 "WindowModule.cs"
        case 14:
#line 1974 "WindowModule.cs"
            return 38;
#line 1975 "WindowModule.cs"
        case 15:
#line 1976 "WindowModule.cs"
            return 32;
#line 1977 "WindowModule.cs"
        case 16:
#line 1978 "WindowModule.cs"
            return 35;
#line 1979 "WindowModule.cs"
        case 17:
#line 1980 "WindowModule.cs"
            return 39;
#line 1981 "WindowModule.cs"
        case 18:
#line 1982 "WindowModule.cs"
            return 12;
#line 1983 "WindowModule.cs"
        case 19:
#line 1984 "WindowModule.cs"
            return 46;
#line 1985 "WindowModule.cs"
        case 20:
#line 1986 "WindowModule.cs"
            return 49;
#line 1987 "WindowModule.cs"
        case 21:
#line 1988 "WindowModule.cs"
            return 33;
#line 1989 "WindowModule.cs"
        case 22:
#line 1990 "WindowModule.cs"
            return 47;
#line 1991 "WindowModule.cs"
        case 23:
#line 1992 "WindowModule.cs"
            return 48;
#line 1993 "WindowModule.cs"
        case 24:
#line 1994 "WindowModule.cs"
            return 44;
#line 1995 "WindowModule.cs"
        case 25:
#line 1996 "WindowModule.cs"
            return 0;
#line 1997 "WindowModule.cs"
        case 26:
#line 1998 "WindowModule.cs"
            return 1;
#line 1999 "WindowModule.cs"
        case 27:
#line 2000 "WindowModule.cs"
            return 16;
#line 2001 "WindowModule.cs"
        case 28:
#line 2002 "WindowModule.cs"
            return 3;
#line 2003 "WindowModule.cs"
        case 29:
#line 2004 "WindowModule.cs"
            return 8;
#line 2005 "WindowModule.cs"
        case 30:
#line 2006 "WindowModule.cs"
            return 7;
#line 2007 "WindowModule.cs"
        case 31:
#line 2008 "WindowModule.cs"
            return 5;
#line 2009 "WindowModule.cs"
        case 32:
#line 2010 "WindowModule.cs"
            return 6;
#line 2011 "WindowModule.cs"
        case 33:
#line 2012 "WindowModule.cs"
            return 9;
#line 2013 "WindowModule.cs"
        case 34:
#line 2014 "WindowModule.cs"
            return 10;
#line 2015 "WindowModule.cs"
        case 35:
#line 2016 "WindowModule.cs"
            return 18;
#line 2017 "WindowModule.cs"
        case 36:
#line 2018 "WindowModule.cs"
            return 14;
#line 2019 "WindowModule.cs"
        case 37:
#line 2020 "WindowModule.cs"
            return 20;
#line 2021 "WindowModule.cs"
        case 38:
#line 2022 "WindowModule.cs"
            return 23;
#line 2023 "WindowModule.cs"
        case 39:
#line 2024 "WindowModule.cs"
            return 24;
#line 2025 "WindowModule.cs"
        case 40:
#line 2026 "WindowModule.cs"
            return 29;
#line 2027 "WindowModule.cs"
        case 41:
#line 2028 "WindowModule.cs"
            return 28;
#line 2029 "WindowModule.cs"
        case 42:
#line 2030 "WindowModule.cs"
            return 25;
#line 2031 "WindowModule.cs"
        case 43:
#line 2032 "WindowModule.cs"
            return 36;
#line 2033 "WindowModule.cs"
        case 44:
#line 2034 "WindowModule.cs"
            return 37;
#line 2035 "WindowModule.cs"
        case 45:
#line 2036 "WindowModule.cs"
            return 51;
#line 2037 "WindowModule.cs"
        default:
#line 2038 "WindowModule.cs"
            return csharp2cuda_i32_neg(1);
    }
}

#line 1095 "WindowModule.cs"
__device__ long long mathblocks_window_order_group(int width, int lanes)
#line 1097 "WindowModule.cs"
{
#line 1098 "WindowModule.cs"
    long long by_lanes = csharp2cuda_i64_mul(64LL, ((long long)(lanes)));
#line 1099 "WindowModule.cs"
    long long by_width = csharp2cuda_i64_mul(4LL, ((long long)(width)));
#line 1100 "WindowModule.cs"
#line 1100 "WindowModule.cs"
    long long csharp2cuda_temp_0;
#line 1100 "WindowModule.cs"
    if (((by_lanes) > (by_width)))
    {
#line 1100 "WindowModule.cs"
        csharp2cuda_temp_0 = by_lanes;
    }
    else
    {
#line 1100 "WindowModule.cs"
        csharp2cuda_temp_0 = by_width;
    }
    return csharp2cuda_temp_0;
}

#line 1242 "WindowModule.cs"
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
#line 1262 "WindowModule.cs"
{
#line 1263 "WindowModule.cs"
    int csharp2cuda_temp_0;
#line 1263 "WindowModule.cs"
    if (((source) == (3)))
    {
#line 1263 "WindowModule.cs"
        csharp2cuda_temp_0 = 1;
    }
    else
    {
#line 1263 "WindowModule.cs"
        int csharp2cuda_temp_1;
#line 1263 "WindowModule.cs"
        if (((source) == (8)))
        {
#line 1263 "WindowModule.cs"
            csharp2cuda_temp_1 = 2;
        }
        else
        {
#line 1263 "WindowModule.cs"
            csharp2cuda_temp_1 = 0;
        }
#line 1263 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
    }
#line 1263 "WindowModule.cs"
    int kind = csharp2cuda_temp_0;
#line 1264 "WindowModule.cs"
    bool csharp2cuda_temp_2;
#line 1264 "WindowModule.cs"
    if (!(((source) == (3))))
    {
#line 1264 "WindowModule.cs"
        csharp2cuda_temp_2 = ((source) == (8));
    }
    else
    {
#line 1264 "WindowModule.cs"
        csharp2cuda_temp_2 = true;
    }
#line 1264 "WindowModule.cs"
    bool csharp2cuda_temp_3;
#line 1264 "WindowModule.cs"
    if (!(csharp2cuda_temp_2))
    {
#line 1264 "WindowModule.cs"
        bool csharp2cuda_temp_4;
#line 1264 "WindowModule.cs"
        if (!(((probability) < (0.0f))))
        {
#line 1264 "WindowModule.cs"
            csharp2cuda_temp_4 = ((probability) > (1.0f));
        }
        else
        {
#line 1264 "WindowModule.cs"
            csharp2cuda_temp_4 = true;
        }
#line 1264 "WindowModule.cs"
        csharp2cuda_temp_3 = (!(csharp2cuda_temp_4));
    }
    else
    {
#line 1264 "WindowModule.cs"
        csharp2cuda_temp_3 = true;
    }
#line 1264 "WindowModule.cs"
    bool computable = csharp2cuda_temp_3;
#line 1265 "WindowModule.cs"
    bool csharp2cuda_temp_5;
#line 1265 "WindowModule.cs"
    if (rolling)
    {
#line 1265 "WindowModule.cs"
        csharp2cuda_temp_5 = ((probability) == (1.0f));
    }
    else
    {
#line 1265 "WindowModule.cs"
        csharp2cuda_temp_5 = false;
    }
#line 1265 "WindowModule.cs"
    bool first_maximum = csharp2cuda_temp_5;
#line 1266 "WindowModule.cs"
    int csharp2cuda_temp_6;
#line 1266 "WindowModule.cs"
    if (rolling)
    {
#line 1266 "WindowModule.cs"
        csharp2cuda_temp_6 = 0;
    }
    else
    {
#line 1266 "WindowModule.cs"
        csharp2cuda_temp_6 = csharp2cuda_i32_sub(width, 1);
    }
#line 1266 "WindowModule.cs"
    int offset = csharp2cuda_temp_6;
#line 1267 "WindowModule.cs"
    if ((!(rolling)))
#line 1268 "WindowModule.cs"
    {
#line 1269 "WindowModule.cs"
        {
#line 1269 "WindowModule.cs"
            int row = csharp2cuda_i32_add(csharp2cuda_i32_mul(block, lanes), lane);
            while (true)
            {
                if (!(((row) < (csharp2cuda_i32_sub(width, 1)))))
                    break;
#line 1270 "WindowModule.cs"
                {
#line 1271 "WindowModule.cs"
                    if (sibling)
                    {
#line 1272 "WindowModule.cs"
#line 1272 "WindowModule.cs"
                        int* csharp2cuda_temp_9 = &((boolean_result)[row]);
                        (*(csharp2cuda_temp_9) = false);
                    }
                    else
                    {
#line 1274 "WindowModule.cs"
#line 1274 "WindowModule.cs"
                        float* csharp2cuda_temp_10 = &((result)[row]);
                        (*(csharp2cuda_temp_10) = fill);
                    }
                }
#line 1269 "WindowModule.cs"
                int* csharp2cuda_temp_7 = &(row);
#line 1269 "WindowModule.cs"
                int csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
                (*(csharp2cuda_temp_7) = csharp2cuda_i32_add(csharp2cuda_temp_8, csharp2cuda_i32_mul(blocks, lanes)));
            }
        }
#line 1277 "WindowModule.cs"
#line 1277 "WindowModule.cs"
        bool csharp2cuda_temp_11;
#line 1277 "WindowModule.cs"
        if (((block) == (0)))
        {
#line 1277 "WindowModule.cs"
            csharp2cuda_temp_11 = ((lane) == (0));
        }
        else
        {
#line 1277 "WindowModule.cs"
            csharp2cuda_temp_11 = false;
        }
        if (csharp2cuda_temp_11)
        {
#line 1278 "WindowModule.cs"
            mathblocks_window_clear_owned(x, 0, csharp2cuda_i32_sub(width, 1), output);
        }
    }
#line 1280 "WindowModule.cs"
    long long group_rows = mathblocks_window_order_group(width, lanes);
#line 1281 "WindowModule.cs"
    long long ends = csharp2cuda_i64_add(csharp2cuda_i64_sub(((long long)(count)), ((long long)(width))), ((long long)(1)));
#line 1282 "WindowModule.cs"
    {
#line 1282 "WindowModule.cs"
        long long first = csharp2cuda_i64_mul(((long long)(block)), group_rows);
        while (true)
        {
            if (!(((first) < (ends))))
                break;
#line 1283 "WindowModule.cs"
            {
#line 1284 "WindowModule.cs"
                long long csharp2cuda_temp_14;
#line 1284 "WindowModule.cs"
                if (((csharp2cuda_i64_sub(ends, first)) < (group_rows)))
                {
#line 1284 "WindowModule.cs"
                    csharp2cuda_temp_14 = csharp2cuda_i64_sub(ends, first);
                }
                else
                {
#line 1284 "WindowModule.cs"
                    csharp2cuda_temp_14 = group_rows;
                }
#line 1284 "WindowModule.cs"
                int rows = csharp2cuda_i32_from_bits(csharp2cuda_temp_14);
#line 1285 "WindowModule.cs"
                int size = csharp2cuda_i32_sub(csharp2cuda_i32_add(rows, width), 1);
#line 1286 "WindowModule.cs"
                int* rank = ((int*)(pool));
#line 1287 "WindowModule.cs"
                float* sorted = ((float*)(csharp2cuda_pointer_add(pool, csharp2cuda_i32_mul(4, size))));
#line 1289 "WindowModule.cs"
                __syncthreads();
#line 1290 "WindowModule.cs"
                mathblocks_window_group_ranks(csharp2cuda_pointer_add(x, csharp2cuda_i32_from_bits(first)), size, pool, rank, sorted, lane, lanes);
#line 1291 "WindowModule.cs"
                int share = csharp2cuda_i32_div(csharp2cuda_i32_sub(csharp2cuda_i32_add(rows, lanes), 1), lanes);
#line 1292 "WindowModule.cs"
                long long begin_long = csharp2cuda_i64_mul(((long long)(lane)), ((long long)(share)));
#line 1293 "WindowModule.cs"
                if (((begin_long) >= (((long long)(rows)))))
                {
#line 1294 "WindowModule.cs"
                    goto csharp2cuda_for_continue_3;
                }
#line 1295 "WindowModule.cs"
                int begin = csharp2cuda_i32_from_bits(begin_long);
#line 1296 "WindowModule.cs"
                int csharp2cuda_temp_15;
#line 1296 "WindowModule.cs"
                if (((csharp2cuda_i32_sub(rows, begin)) < (share)))
                {
#line 1296 "WindowModule.cs"
                    csharp2cuda_temp_15 = rows;
                }
                else
                {
#line 1296 "WindowModule.cs"
                    csharp2cuda_temp_15 = csharp2cuda_i32_add(begin, share);
                }
#line 1296 "WindowModule.cs"
                int stop = csharp2cuda_temp_15;
#line 1297 "WindowModule.cs"
                unsigned char* set = csharp2cuda_pointer_add(pool, csharp2cuda_i32_from_bits(csharp2cuda_i64_add(csharp2cuda_i64_mul(8LL, ((long long)(size))), csharp2cuda_i64_mul(((long long)(lane)), mathblocks_window_order_set_bytes(((long long)(size)))))));
#line 1298 "WindowModule.cs"
                unsigned long long* words = ((unsigned long long*)(set));
#line 1299 "WindowModule.cs"
                int csharp2cuda_temp_16 = csharp2cuda_i32_div(csharp2cuda_i32_add(size, 63), 64);
#line 1299 "WindowModule.cs"
                int* counts = ((int*)(csharp2cuda_pointer_add(words, csharp2cuda_temp_16)));
#line 1300 "WindowModule.cs"
                int csharp2cuda_temp_17 = cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_CountLength_5aa741d781c2c2d8(size);
#line 1300 "WindowModule.cs"
                int* cursor = csharp2cuda_pointer_add(counts, csharp2cuda_temp_17);
#line 1301 "WindowModule.cs"
                cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Clear_b4f1dffbb6be6302(words, counts, size);
#line 1304 "WindowModule.cs"
                int start = csharp2cuda_i32_from_bits(first);
#line 1305 "WindowModule.cs"
                int members = 0;
#line 1306 "WindowModule.cs"
                {
#line 1306 "WindowModule.cs"
                    int position = begin;
                    while (true)
                    {
                        if (!(((position) < (csharp2cuda_i32_sub(csharp2cuda_i32_add(begin, width), 1)))))
                            break;
#line 1307 "WindowModule.cs"
                        {
#line 1308 "WindowModule.cs"
#line 1308 "WindowModule.cs"
                            bool csharp2cuda_temp_19;
#line 1308 "WindowModule.cs"
                            if (!(((((void*)(present))) == (((void*)(nullptr))))))
                            {
#line 1308 "WindowModule.cs"
                                int csharp2cuda_temp_20 = (present)[csharp2cuda_i32_add(start, position)];
#line 1308 "WindowModule.cs"
                                csharp2cuda_temp_19 = ((csharp2cuda_temp_20) != (0));
                            }
                            else
                            {
#line 1308 "WindowModule.cs"
                                csharp2cuda_temp_19 = true;
                            }
                            if (csharp2cuda_temp_19)
#line 1309 "WindowModule.cs"
                            {
#line 1310 "WindowModule.cs"
#line 1310 "WindowModule.cs"
                                int csharp2cuda_temp_21 = (rank)[position];
                                cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Add_f9aee319a006c9b4(words, counts, size, csharp2cuda_temp_21);
#line 1311 "WindowModule.cs"
#line 1311 "WindowModule.cs"
                                int* csharp2cuda_temp_22 = &(members);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_22));
                            }
                        }
#line 1306 "WindowModule.cs"
                        int* csharp2cuda_temp_18 = &(position);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
                    }
                }
#line 1315 "WindowModule.cs"
                bool started = false;
#line 1316 "WindowModule.cs"
                {
#line 1316 "WindowModule.cs"
                    int index = begin;
                    while (true)
                    {
                        if (!(((index) < (stop))))
                            break;
#line 1317 "WindowModule.cs"
                        {
#line 1318 "WindowModule.cs"
                            bool csharp2cuda_temp_24;
#line 1318 "WindowModule.cs"
                            if (!(((((void*)(present))) == (((void*)(nullptr))))))
                            {
#line 1318 "WindowModule.cs"
                                int csharp2cuda_temp_25 = (present)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_add(start, index), width), 1)];
#line 1318 "WindowModule.cs"
                                csharp2cuda_temp_24 = ((csharp2cuda_temp_25) != (0));
                            }
                            else
                            {
#line 1318 "WindowModule.cs"
                                csharp2cuda_temp_24 = true;
                            }
#line 1318 "WindowModule.cs"
                            bool here = csharp2cuda_temp_24;
#line 1319 "WindowModule.cs"
                            if (here)
#line 1320 "WindowModule.cs"
                            {
#line 1321 "WindowModule.cs"
#line 1321 "WindowModule.cs"
                                int csharp2cuda_temp_26 = (rank)[csharp2cuda_i32_sub(csharp2cuda_i32_add(index, width), 1)];
                                cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Add_f9aee319a006c9b4(words, counts, size, csharp2cuda_temp_26);
#line 1322 "WindowModule.cs"
#line 1322 "WindowModule.cs"
                                int* csharp2cuda_temp_27 = &(members);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 1323 "WindowModule.cs"
                                if (started)
                                {
#line 1324 "WindowModule.cs"
#line 1324 "WindowModule.cs"
                                    int csharp2cuda_temp_28 = (rank)[csharp2cuda_i32_sub(csharp2cuda_i32_add(index, width), 1)];
                                    cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Track_9e85800d3700e31c(cursor, csharp2cuda_temp_28, 1);
                                }
                            }
#line 1326 "WindowModule.cs"
                            long long row = csharp2cuda_i64_add(csharp2cuda_i64_add(first, ((long long)(offset))), ((long long)(index)));
#line 1327 "WindowModule.cs"
                            bool computed = false;
#line 1328 "WindowModule.cs"
                            float value = 0.0f;
#line 1330 "WindowModule.cs"
#line 1330 "WindowModule.cs"
                            bool csharp2cuda_temp_29;
#line 1330 "WindowModule.cs"
                            if (computable)
                            {
#line 1330 "WindowModule.cs"
                                csharp2cuda_temp_29 = cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_IsAdmissible_1989fd809817ef90(here, width, members, missing);
                            }
                            else
                            {
#line 1330 "WindowModule.cs"
                                csharp2cuda_temp_29 = false;
                            }
                            if (csharp2cuda_temp_29)
#line 1331 "WindowModule.cs"
                            {
#line 1332 "WindowModule.cs"
                                if ((!(started)))
                                {
#line 1333 "WindowModule.cs"
                                    cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Start_ae1c7f13b7c0c47f(kind, words, counts, size, members, probability, cursor);
                                }
#line 1335 "WindowModule.cs"
#line 1335 "WindowModule.cs"
                                bool* csharp2cuda_temp_30 = &(started);
                                (*(csharp2cuda_temp_30) = true);
#line 1336 "WindowModule.cs"
#line 1336 "WindowModule.cs"
                                float* csharp2cuda_temp_31 = &(value);
#line 1336 "WindowModule.cs"
                                float csharp2cuda_temp_32;
#line 1336 "WindowModule.cs"
                                if (first_maximum)
                                {
#line 1336 "WindowModule.cs"
                                    csharp2cuda_temp_32 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_FirstMaximum_eff31c8c83c05e95(words, counts, size, sorted, members);
                                }
                                else
                                {
#line 1336 "WindowModule.cs"
                                    csharp2cuda_temp_32 = cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Value_41f7dca46d3f1b4a(kind, words, counts, size, sorted, members, probability, cursor);
                                }
                                (*(csharp2cuda_temp_31) = csharp2cuda_temp_32);
#line 1340 "WindowModule.cs"
#line 1340 "WindowModule.cs"
                                bool* csharp2cuda_temp_33 = &(computed);
                                (*(csharp2cuda_temp_33) = isfinite(value));
                            }
#line 1342 "WindowModule.cs"
                            if (rolling)
#line 1343 "WindowModule.cs"
                            {
#line 1344 "WindowModule.cs"
#line 1344 "WindowModule.cs"
                                float* csharp2cuda_temp_34 = &((result)[row]);
                                (*(csharp2cuda_temp_34) = value);
#line 1345 "WindowModule.cs"
                                if ((!(computed)))
                                {
#line 1346 "WindowModule.cs"
                                    atomicExch(&((output)->valid), 0);
                                }
                            }
                            else
                            {
#line 1348 "WindowModule.cs"
                                if (sibling)
                                {
#line 1349 "WindowModule.cs"
#line 1349 "WindowModule.cs"
                                    int* csharp2cuda_temp_35 = &((boolean_result)[row]);
                                    (*(csharp2cuda_temp_35) = computed);
                                }
                                else
                                {
#line 1351 "WindowModule.cs"
#line 1351 "WindowModule.cs"
                                    float* csharp2cuda_temp_36 = &((result)[row]);
#line 1351 "WindowModule.cs"
                                    float csharp2cuda_temp_37;
#line 1351 "WindowModule.cs"
                                    if (computed)
                                    {
#line 1351 "WindowModule.cs"
                                        csharp2cuda_temp_37 = value;
                                    }
                                    else
                                    {
#line 1351 "WindowModule.cs"
                                        csharp2cuda_temp_37 = fill;
                                    }
                                    (*(csharp2cuda_temp_36) = csharp2cuda_temp_37);
                                }
                            }
#line 1352 "WindowModule.cs"
#line 1352 "WindowModule.cs"
                            bool csharp2cuda_temp_38;
#line 1352 "WindowModule.cs"
                            if (!(((((void*)(present))) == (((void*)(nullptr))))))
                            {
#line 1352 "WindowModule.cs"
                                int csharp2cuda_temp_39 = (present)[csharp2cuda_i32_add(start, index)];
#line 1352 "WindowModule.cs"
                                csharp2cuda_temp_38 = ((csharp2cuda_temp_39) != (0));
                            }
                            else
                            {
#line 1352 "WindowModule.cs"
                                csharp2cuda_temp_38 = true;
                            }
                            if (csharp2cuda_temp_38)
#line 1353 "WindowModule.cs"
                            {
#line 1354 "WindowModule.cs"
#line 1354 "WindowModule.cs"
                                int csharp2cuda_temp_40 = (rank)[index];
                                cs2cuda_Supprocom_MathBlocks_MathBlockRankSet_Remove_ea4f08110bb8f15d(words, counts, size, csharp2cuda_temp_40);
#line 1355 "WindowModule.cs"
#line 1355 "WindowModule.cs"
                                int* csharp2cuda_temp_41 = &(members);
                                csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_41));
#line 1356 "WindowModule.cs"
                                if (started)
                                {
#line 1357 "WindowModule.cs"
#line 1357 "WindowModule.cs"
                                    int csharp2cuda_temp_42 = (rank)[index];
                                    cs2cuda_Supprocom_MathBlocks_MathBlockOrderStatistic_Track_9e85800d3700e31c(cursor, csharp2cuda_temp_42, csharp2cuda_i32_neg(1));
                                }
                            }
                        }
#line 1316 "WindowModule.cs"
                        int* csharp2cuda_temp_23 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_23));
                    }
                }
#line 1360 "WindowModule.cs"
                if ((!(rolling)))
                {
#line 1361 "WindowModule.cs"
                    mathblocks_window_clear_owned(x, csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_from_bits(first), width), 1), begin), csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_from_bits(first), width), 1), stop), output);
                }
            }
            csharp2cuda_for_continue_3:
#line 1282 "WindowModule.cs"
            long long* csharp2cuda_temp_12 = &(first);
#line 1282 "WindowModule.cs"
            long long csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
            (*(csharp2cuda_temp_12) = csharp2cuda_i64_add(csharp2cuda_temp_13, csharp2cuda_i64_mul(((long long)(blocks)), group_rows)));
        }
    }
}

#line 1114 "WindowModule.cs"
__device__ long long mathblocks_window_order_scratch_count(int width, int lanes)
#line 1116 "WindowModule.cs"
{
#line 1117 "WindowModule.cs"
    long long capacity = csharp2cuda_i64_sub(csharp2cuda_i64_add(mathblocks_window_order_group(width, lanes), ((long long)(width))), ((long long)(1)));
#line 1118 "WindowModule.cs"
    long long bytes = csharp2cuda_i64_mul(((long long)(16)), capacity);
#line 1119 "WindowModule.cs"
    long long sets = csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(8)), capacity), csharp2cuda_i64_mul(((long long)(lanes)), mathblocks_window_order_set_bytes(capacity)));
#line 1120 "WindowModule.cs"
    if (((sets) > (bytes)))
    {
#line 1121 "WindowModule.cs"
#line 1121 "WindowModule.cs"
        long long* csharp2cuda_temp_0 = &(bytes);
        (*(csharp2cuda_temp_0) = sets);
    }
#line 1122 "WindowModule.cs"
    long long floats = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(bytes, csharp2cuda_i64_mul(4LL, ((long long)(lanes)))), ((long long)(1))), csharp2cuda_i64_mul(4LL, ((long long)(lanes))));
#line 1123 "WindowModule.cs"
#line 1123 "WindowModule.cs"
    long long csharp2cuda_temp_1 = csharp2cuda_i64_div(csharp2cuda_i64_add(floats, ((long long)(1))), ((long long)(2)));
    return csharp2cuda_i64_mul(csharp2cuda_temp_1, ((long long)(2)));
}

#line 1104 "WindowModule.cs"
__device__ long long mathblocks_window_order_set_bytes(long long capacity)
#line 1106 "WindowModule.cs"
{
#line 1107 "WindowModule.cs"
    long long words = csharp2cuda_i64_div(csharp2cuda_i64_add(capacity, ((long long)(63))), ((long long)(64)));
#line 1108 "WindowModule.cs"
    long long csharp2cuda_temp_0 = csharp2cuda_i64_div(csharp2cuda_i64_add(capacity, ((long long)(16383))), ((long long)(16384)));
#line 1108 "WindowModule.cs"
    long long csharp2cuda_temp_1 = csharp2cuda_i64_div(csharp2cuda_i64_add(capacity, ((long long)(511))), ((long long)(512)));
#line 1108 "WindowModule.cs"
    long long counts = csharp2cuda_i64_add(csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 1109 "WindowModule.cs"
#line 1109 "WindowModule.cs"
    long long csharp2cuda_temp_2 = csharp2cuda_i64_div(csharp2cuda_i64_add(csharp2cuda_i64_add(csharp2cuda_i64_mul(((long long)(8)), words), csharp2cuda_i64_mul(((long long)(4)), csharp2cuda_i64_add(counts, ((long long)(4))))), ((long long)(7))), ((long long)(8)));
    return csharp2cuda_i64_mul(csharp2cuda_temp_2, ((long long)(8)));
}

#line 1614 "WindowModule.cs"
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
#line 1626 "WindowModule.cs"
{
#line 1627 "WindowModule.cs"
    int sum = 0;
#line 1628 "WindowModule.cs"
    int ties_a = 0;
#line 1629 "WindowModule.cs"
    int ties_b = 0;
#line 1630 "WindowModule.cs"
    int csharp2cuda_temp_0;
#line 1630 "WindowModule.cs"
    if (((csharp2cuda_i32_sub(row, first)) < (csharp2cuda_i32_sub(width, 1))))
    {
#line 1630 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_sub(row, first);
    }
    else
    {
#line 1630 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_sub(width, 1);
    }
#line 1630 "WindowModule.cs"
    int added = csharp2cuda_temp_0;
#line 1631 "WindowModule.cs"
    int leaving = csharp2cuda_i32_sub(row, width);
#line 1632 "WindowModule.cs"
    int csharp2cuda_temp_1;
#line 1632 "WindowModule.cs"
    if (((leaving) >= (first)))
    {
#line 1632 "WindowModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_sub(width, 1);
    }
    else
    {
#line 1632 "WindowModule.cs"
        csharp2cuda_temp_1 = 0;
    }
#line 1632 "WindowModule.cs"
    int removed = csharp2cuda_temp_1;
#line 1633 "WindowModule.cs"
    if (((source) == (30)))
#line 1634 "WindowModule.cs"
    {
#line 1635 "WindowModule.cs"
        float x = (a)[row];
#line 1636 "WindowModule.cs"
        {
#line 1636 "WindowModule.cs"
            int distance = 1;
            while (true)
            {
                if (!(((distance) <= (added))))
                    break;
#line 1637 "WindowModule.cs"
#line 1637 "WindowModule.cs"
                int* csharp2cuda_temp_3 = &(sum);
#line 1637 "WindowModule.cs"
                int csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 1637 "WindowModule.cs"
                float csharp2cuda_temp_5 = (a)[csharp2cuda_i32_sub(row, distance)];
#line 1637 "WindowModule.cs"
                int csharp2cuda_temp_6;
#line 1637 "WindowModule.cs"
                if (((fabsf(__fsub_rn(x, csharp2cuda_temp_5))) <= (radius)))
                {
#line 1637 "WindowModule.cs"
                    csharp2cuda_temp_6 = 1;
                }
                else
                {
#line 1637 "WindowModule.cs"
                    csharp2cuda_temp_6 = 0;
                }
                (*(csharp2cuda_temp_3) = csharp2cuda_i32_add(csharp2cuda_temp_4, csharp2cuda_temp_6));
#line 1636 "WindowModule.cs"
                int* csharp2cuda_temp_2 = &(distance);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
            }
        }
#line 1638 "WindowModule.cs"
        if (((removed) > (0)))
#line 1639 "WindowModule.cs"
        {
#line 1640 "WindowModule.cs"
            float old = (a)[leaving];
#line 1641 "WindowModule.cs"
            {
#line 1641 "WindowModule.cs"
                int distance = 1;
                while (true)
                {
                    if (!(((distance) <= (removed))))
                        break;
#line 1642 "WindowModule.cs"
#line 1642 "WindowModule.cs"
                    int* csharp2cuda_temp_8 = &(sum);
#line 1642 "WindowModule.cs"
                    int csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
#line 1642 "WindowModule.cs"
                    float csharp2cuda_temp_10 = (a)[csharp2cuda_i32_add(leaving, distance)];
#line 1642 "WindowModule.cs"
                    int csharp2cuda_temp_11;
#line 1642 "WindowModule.cs"
                    if (((fabsf(__fsub_rn(old, csharp2cuda_temp_10))) <= (radius)))
                    {
#line 1642 "WindowModule.cs"
                        csharp2cuda_temp_11 = 1;
                    }
                    else
                    {
#line 1642 "WindowModule.cs"
                        csharp2cuda_temp_11 = 0;
                    }
                    (*(csharp2cuda_temp_8) = csharp2cuda_i32_sub(csharp2cuda_temp_9, csharp2cuda_temp_11));
#line 1641 "WindowModule.cs"
                    int* csharp2cuda_temp_7 = &(distance);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
                }
            }
        }
    }
    else
#line 1646 "WindowModule.cs"
    {
#line 1647 "WindowModule.cs"
        float x = (a)[row];
#line 1648 "WindowModule.cs"
        float y = (b)[row];
#line 1649 "WindowModule.cs"
        {
#line 1649 "WindowModule.cs"
            int distance = 1;
            while (true)
            {
                if (!(((distance) <= (added))))
                    break;
#line 1650 "WindowModule.cs"
                {
#line 1651 "WindowModule.cs"
                    float other_x = (a)[csharp2cuda_i32_sub(row, distance)];
#line 1652 "WindowModule.cs"
                    float other_y = (b)[csharp2cuda_i32_sub(row, distance)];
#line 1653 "WindowModule.cs"
#line 1653 "WindowModule.cs"
                    int* csharp2cuda_temp_13 = &(sum);
#line 1653 "WindowModule.cs"
                    int csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
#line 1653 "WindowModule.cs"
                    int csharp2cuda_temp_15;
#line 1653 "WindowModule.cs"
                    if (((x) > (other_x)))
                    {
#line 1653 "WindowModule.cs"
                        csharp2cuda_temp_15 = 1;
                    }
                    else
                    {
#line 1653 "WindowModule.cs"
                        csharp2cuda_temp_15 = 0;
                    }
#line 1653 "WindowModule.cs"
                    int csharp2cuda_temp_16;
#line 1653 "WindowModule.cs"
                    if (((x) < (other_x)))
                    {
#line 1653 "WindowModule.cs"
                        csharp2cuda_temp_16 = 1;
                    }
                    else
                    {
#line 1653 "WindowModule.cs"
                        csharp2cuda_temp_16 = 0;
                    }
#line 1653 "WindowModule.cs"
                    int csharp2cuda_temp_17;
#line 1653 "WindowModule.cs"
                    if (((y) > (other_y)))
                    {
#line 1653 "WindowModule.cs"
                        csharp2cuda_temp_17 = 1;
                    }
                    else
                    {
#line 1653 "WindowModule.cs"
                        csharp2cuda_temp_17 = 0;
                    }
#line 1653 "WindowModule.cs"
                    int csharp2cuda_temp_18;
#line 1653 "WindowModule.cs"
                    if (((y) < (other_y)))
                    {
#line 1653 "WindowModule.cs"
                        csharp2cuda_temp_18 = 1;
                    }
                    else
                    {
#line 1653 "WindowModule.cs"
                        csharp2cuda_temp_18 = 0;
                    }
                    (*(csharp2cuda_temp_13) = csharp2cuda_i32_add(csharp2cuda_temp_14, csharp2cuda_i32_mul(csharp2cuda_i32_sub(csharp2cuda_temp_15, csharp2cuda_temp_16), csharp2cuda_i32_sub(csharp2cuda_temp_17, csharp2cuda_temp_18))));
#line 1654 "WindowModule.cs"
#line 1654 "WindowModule.cs"
                    int* csharp2cuda_temp_19 = &(ties_a);
#line 1654 "WindowModule.cs"
                    int csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
#line 1654 "WindowModule.cs"
                    int csharp2cuda_temp_21;
#line 1654 "WindowModule.cs"
                    if (((x) == (other_x)))
                    {
#line 1654 "WindowModule.cs"
                        csharp2cuda_temp_21 = 1;
                    }
                    else
                    {
#line 1654 "WindowModule.cs"
                        csharp2cuda_temp_21 = 0;
                    }
                    (*(csharp2cuda_temp_19) = csharp2cuda_i32_add(csharp2cuda_temp_20, csharp2cuda_temp_21));
#line 1655 "WindowModule.cs"
#line 1655 "WindowModule.cs"
                    int* csharp2cuda_temp_22 = &(ties_b);
#line 1655 "WindowModule.cs"
                    int csharp2cuda_temp_23 = *(csharp2cuda_temp_22);
#line 1655 "WindowModule.cs"
                    int csharp2cuda_temp_24;
#line 1655 "WindowModule.cs"
                    if (((y) == (other_y)))
                    {
#line 1655 "WindowModule.cs"
                        csharp2cuda_temp_24 = 1;
                    }
                    else
                    {
#line 1655 "WindowModule.cs"
                        csharp2cuda_temp_24 = 0;
                    }
                    (*(csharp2cuda_temp_22) = csharp2cuda_i32_add(csharp2cuda_temp_23, csharp2cuda_temp_24));
                }
#line 1649 "WindowModule.cs"
                int* csharp2cuda_temp_12 = &(distance);
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
            }
        }
#line 1657 "WindowModule.cs"
        if (((removed) > (0)))
#line 1658 "WindowModule.cs"
        {
#line 1659 "WindowModule.cs"
            float old_x = (a)[leaving];
#line 1660 "WindowModule.cs"
            float old_y = (b)[leaving];
#line 1661 "WindowModule.cs"
            {
#line 1661 "WindowModule.cs"
                int distance = 1;
                while (true)
                {
                    if (!(((distance) <= (removed))))
                        break;
#line 1662 "WindowModule.cs"
                    {
#line 1663 "WindowModule.cs"
                        float other_x = (a)[csharp2cuda_i32_add(leaving, distance)];
#line 1664 "WindowModule.cs"
                        float other_y = (b)[csharp2cuda_i32_add(leaving, distance)];
#line 1665 "WindowModule.cs"
#line 1665 "WindowModule.cs"
                        int* csharp2cuda_temp_26 = &(sum);
#line 1665 "WindowModule.cs"
                        int csharp2cuda_temp_27 = *(csharp2cuda_temp_26);
#line 1665 "WindowModule.cs"
                        int csharp2cuda_temp_28;
#line 1665 "WindowModule.cs"
                        if (((old_x) > (other_x)))
                        {
#line 1665 "WindowModule.cs"
                            csharp2cuda_temp_28 = 1;
                        }
                        else
                        {
#line 1665 "WindowModule.cs"
                            csharp2cuda_temp_28 = 0;
                        }
#line 1665 "WindowModule.cs"
                        int csharp2cuda_temp_29;
#line 1665 "WindowModule.cs"
                        if (((old_x) < (other_x)))
                        {
#line 1665 "WindowModule.cs"
                            csharp2cuda_temp_29 = 1;
                        }
                        else
                        {
#line 1665 "WindowModule.cs"
                            csharp2cuda_temp_29 = 0;
                        }
#line 1665 "WindowModule.cs"
                        int csharp2cuda_temp_30;
#line 1665 "WindowModule.cs"
                        if (((old_y) > (other_y)))
                        {
#line 1665 "WindowModule.cs"
                            csharp2cuda_temp_30 = 1;
                        }
                        else
                        {
#line 1665 "WindowModule.cs"
                            csharp2cuda_temp_30 = 0;
                        }
#line 1665 "WindowModule.cs"
                        int csharp2cuda_temp_31;
#line 1665 "WindowModule.cs"
                        if (((old_y) < (other_y)))
                        {
#line 1665 "WindowModule.cs"
                            csharp2cuda_temp_31 = 1;
                        }
                        else
                        {
#line 1665 "WindowModule.cs"
                            csharp2cuda_temp_31 = 0;
                        }
                        (*(csharp2cuda_temp_26) = csharp2cuda_i32_sub(csharp2cuda_temp_27, csharp2cuda_i32_mul(csharp2cuda_i32_sub(csharp2cuda_temp_28, csharp2cuda_temp_29), csharp2cuda_i32_sub(csharp2cuda_temp_30, csharp2cuda_temp_31))));
#line 1666 "WindowModule.cs"
#line 1666 "WindowModule.cs"
                        int* csharp2cuda_temp_32 = &(ties_a);
#line 1666 "WindowModule.cs"
                        int csharp2cuda_temp_33 = *(csharp2cuda_temp_32);
#line 1666 "WindowModule.cs"
                        int csharp2cuda_temp_34;
#line 1666 "WindowModule.cs"
                        if (((old_x) == (other_x)))
                        {
#line 1666 "WindowModule.cs"
                            csharp2cuda_temp_34 = 1;
                        }
                        else
                        {
#line 1666 "WindowModule.cs"
                            csharp2cuda_temp_34 = 0;
                        }
                        (*(csharp2cuda_temp_32) = csharp2cuda_i32_sub(csharp2cuda_temp_33, csharp2cuda_temp_34));
#line 1667 "WindowModule.cs"
#line 1667 "WindowModule.cs"
                        int* csharp2cuda_temp_35 = &(ties_b);
#line 1667 "WindowModule.cs"
                        int csharp2cuda_temp_36 = *(csharp2cuda_temp_35);
#line 1667 "WindowModule.cs"
                        int csharp2cuda_temp_37;
#line 1667 "WindowModule.cs"
                        if (((old_y) == (other_y)))
                        {
#line 1667 "WindowModule.cs"
                            csharp2cuda_temp_37 = 1;
                        }
                        else
                        {
#line 1667 "WindowModule.cs"
                            csharp2cuda_temp_37 = 0;
                        }
                        (*(csharp2cuda_temp_35) = csharp2cuda_i32_sub(csharp2cuda_temp_36, csharp2cuda_temp_37));
                    }
#line 1661 "WindowModule.cs"
                    int* csharp2cuda_temp_25 = &(distance);
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_25));
                }
            }
        }
    }
#line 1671 "WindowModule.cs"
#line 1671 "WindowModule.cs"
    int* csharp2cuda_temp_38 = change;
    (*(csharp2cuda_temp_38) = sum);
#line 1672 "WindowModule.cs"
#line 1672 "WindowModule.cs"
    int* csharp2cuda_temp_39 = left_ties;
    (*(csharp2cuda_temp_39) = ties_a);
#line 1673 "WindowModule.cs"
#line 1673 "WindowModule.cs"
    int* csharp2cuda_temp_40 = right_ties;
    (*(csharp2cuda_temp_40) = ties_b);
}

#line 1680 "WindowModule.cs"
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
#line 1696 "WindowModule.cs"
{
#line 1697 "WindowModule.cs"
    int lanes = blockDim.x;
#line 1698 "WindowModule.cs"
    int lane = csharp2cuda_i32_rem(thread, lanes);
#line 1699 "WindowModule.cs"
    int block = csharp2cuda_i32_div(thread, lanes);
#line 1700 "WindowModule.cs"
    int blocks = csharp2cuda_i32_div(threads, lanes);
#line 1701 "WindowModule.cs"
    long long rows_per_block = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(count)), ((long long)(blocks))), ((long long)(1))), ((long long)(blocks)));
#line 1702 "WindowModule.cs"
    long long first_row = csharp2cuda_i64_mul(((long long)(block)), rows_per_block);
#line 1703 "WindowModule.cs"
    if (((first_row) >= (((long long)(count)))))
    {
#line 1704 "WindowModule.cs"
        return;
    }
#line 1705 "WindowModule.cs"
    long long csharp2cuda_temp_0;
#line 1705 "WindowModule.cs"
    if (((csharp2cuda_i64_sub(((long long)(count)), first_row)) < (rows_per_block)))
    {
#line 1705 "WindowModule.cs"
        csharp2cuda_temp_0 = ((long long)(count));
    }
    else
    {
#line 1705 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_i64_add(first_row, rows_per_block);
    }
#line 1705 "WindowModule.cs"
    long long last_row = csharp2cuda_temp_0;
#line 1706 "WindowModule.cs"
    int begin = csharp2cuda_i32_sub(csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_sub(width, 1));
#line 1707 "WindowModule.cs"
    if (((begin) < (0)))
    {
#line 1708 "WindowModule.cs"
#line 1708 "WindowModule.cs"
        int* csharp2cuda_temp_1 = &(begin);
        (*(csharp2cuda_temp_1) = 0);
    }
#line 1709 "WindowModule.cs"
    int csharp2cuda_temp_2;
#line 1709 "WindowModule.cs"
    if (((source) == (30)))
    {
#line 1709 "WindowModule.cs"
        csharp2cuda_temp_2 = 1;
    }
    else
    {
#line 1709 "WindowModule.cs"
        csharp2cuda_temp_2 = 3;
    }
#line 1709 "WindowModule.cs"
    int counters = csharp2cuda_temp_2;
#line 1710 "WindowModule.cs"
    long long* shared = ((long long*)(shared_scratch));
#line 1711 "WindowModule.cs"
    long long total = ((long long)(0));
#line 1712 "WindowModule.cs"
    long long total_a = ((long long)(0));
#line 1713 "WindowModule.cs"
    long long total_b = ((long long)(0));
#line 1714 "WindowModule.cs"
    long long pairs = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(width)), ((long long)(csharp2cuda_i32_sub(width, 1)))), ((long long)(2)));
#line 1715 "WindowModule.cs"
    bool finite = true;
#line 1716 "WindowModule.cs"
    {
#line 1716 "WindowModule.cs"
        int tile = begin;
        while (true)
        {
            if (!(((tile) < (csharp2cuda_i32_from_bits(last_row)))))
                break;
#line 1717 "WindowModule.cs"
            {
#line 1718 "WindowModule.cs"
                int row = csharp2cuda_i32_add(tile, lane);
#line 1719 "WindowModule.cs"
                int change = 0;
#line 1720 "WindowModule.cs"
                int change_a = 0;
#line 1721 "WindowModule.cs"
                int change_b = 0;
#line 1722 "WindowModule.cs"
                if (((row) < (csharp2cuda_i32_from_bits(last_row))))
                {
#line 1723 "WindowModule.cs"
#line 1723 "WindowModule.cs"
                    int* csharp2cuda_temp_5 = &(change);
#line 1723 "WindowModule.cs"
                    int* csharp2cuda_temp_6 = &(change_a);
#line 1723 "WindowModule.cs"
                    int* csharp2cuda_temp_7 = &(change_b);
                    mathblocks_window_pair_change(source, a, b, width, radius, begin, row, csharp2cuda_temp_5, csharp2cuda_temp_6, csharp2cuda_temp_7);
                }
#line 1724 "WindowModule.cs"
                long long* from = shared;
#line 1725 "WindowModule.cs"
                long long* to = csharp2cuda_pointer_add(shared, csharp2cuda_i32_mul(counters, lanes));
#line 1726 "WindowModule.cs"
#line 1726 "WindowModule.cs"
                long long* csharp2cuda_temp_8 = &((from)[lane]);
                (*(csharp2cuda_temp_8) = ((long long)(change)));
#line 1727 "WindowModule.cs"
                if (((counters) == (3)))
#line 1728 "WindowModule.cs"
                {
#line 1729 "WindowModule.cs"
#line 1729 "WindowModule.cs"
                    long long* csharp2cuda_temp_9 = &((from)[csharp2cuda_i32_add(lanes, lane)]);
                    (*(csharp2cuda_temp_9) = ((long long)(change_a)));
#line 1730 "WindowModule.cs"
#line 1730 "WindowModule.cs"
                    long long* csharp2cuda_temp_10 = &((from)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, lanes), lane)]);
                    (*(csharp2cuda_temp_10) = ((long long)(change_b)));
                }
#line 1732 "WindowModule.cs"
                __syncthreads();
#line 1733 "WindowModule.cs"
                {
#line 1733 "WindowModule.cs"
                    int offset = 1;
                    while (true)
                    {
                        if (!(((offset) < (lanes))))
                            break;
#line 1734 "WindowModule.cs"
                        {
#line 1735 "WindowModule.cs"
                            {
#line 1735 "WindowModule.cs"
                                int counter = 0;
                                while (true)
                                {
                                    if (!(((counter) < (counters))))
                                        break;
#line 1736 "WindowModule.cs"
                                    {
#line 1737 "WindowModule.cs"
                                        long long sum = (from)[csharp2cuda_i32_add(csharp2cuda_i32_mul(counter, lanes), lane)];
#line 1738 "WindowModule.cs"
                                        if (((lane) >= (offset)))
                                        {
#line 1739 "WindowModule.cs"
#line 1739 "WindowModule.cs"
                                            long long* csharp2cuda_temp_14 = &(sum);
#line 1739 "WindowModule.cs"
                                            long long csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
#line 1739 "WindowModule.cs"
                                            long long csharp2cuda_temp_16 = (from)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(counter, lanes), lane), offset)];
                                            (*(csharp2cuda_temp_14) = csharp2cuda_i64_add(csharp2cuda_temp_15, csharp2cuda_temp_16));
                                        }
#line 1740 "WindowModule.cs"
#line 1740 "WindowModule.cs"
                                        long long* csharp2cuda_temp_17 = &((to)[csharp2cuda_i32_add(csharp2cuda_i32_mul(counter, lanes), lane)]);
                                        (*(csharp2cuda_temp_17) = sum);
                                    }
#line 1735 "WindowModule.cs"
                                    int* csharp2cuda_temp_13 = &(counter);
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
                                }
                            }
#line 1742 "WindowModule.cs"
                            __syncthreads();
#line 1743 "WindowModule.cs"
                            long long* swap = from;
#line 1744 "WindowModule.cs"
#line 1744 "WindowModule.cs"
                            long long** csharp2cuda_temp_18 = &(from);
                            (*(csharp2cuda_temp_18) = to);
#line 1745 "WindowModule.cs"
#line 1745 "WindowModule.cs"
                            long long** csharp2cuda_temp_19 = &(to);
                            (*(csharp2cuda_temp_19) = swap);
                        }
#line 1733 "WindowModule.cs"
                        int* csharp2cuda_temp_11 = &(offset);
#line 1733 "WindowModule.cs"
                        int csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
                        (*(csharp2cuda_temp_11) = csharp2cuda_i32_mul(csharp2cuda_temp_12, 2));
                    }
                }
#line 1747 "WindowModule.cs"
                long long csharp2cuda_temp_20 = (from)[lane];
#line 1747 "WindowModule.cs"
                long long here = csharp2cuda_i64_add(total, csharp2cuda_temp_20);
#line 1748 "WindowModule.cs"
                long long here_a = ((long long)(0));
#line 1749 "WindowModule.cs"
                long long here_b = ((long long)(0));
#line 1750 "WindowModule.cs"
#line 1750 "WindowModule.cs"
                long long* csharp2cuda_temp_21 = &(total);
#line 1750 "WindowModule.cs"
                long long csharp2cuda_temp_22 = *(csharp2cuda_temp_21);
#line 1750 "WindowModule.cs"
                long long csharp2cuda_temp_23 = (from)[csharp2cuda_i32_sub(lanes, 1)];
                (*(csharp2cuda_temp_21) = csharp2cuda_i64_add(csharp2cuda_temp_22, csharp2cuda_temp_23));
#line 1751 "WindowModule.cs"
                if (((counters) == (3)))
#line 1752 "WindowModule.cs"
                {
#line 1753 "WindowModule.cs"
#line 1753 "WindowModule.cs"
                    long long* csharp2cuda_temp_24 = &(here_a);
#line 1753 "WindowModule.cs"
                    long long csharp2cuda_temp_25 = (from)[csharp2cuda_i32_add(lanes, lane)];
                    (*(csharp2cuda_temp_24) = csharp2cuda_i64_add(total_a, csharp2cuda_temp_25));
#line 1754 "WindowModule.cs"
#line 1754 "WindowModule.cs"
                    long long* csharp2cuda_temp_26 = &(here_b);
#line 1754 "WindowModule.cs"
                    long long csharp2cuda_temp_27 = (from)[csharp2cuda_i32_add(csharp2cuda_i32_mul(2, lanes), lane)];
                    (*(csharp2cuda_temp_26) = csharp2cuda_i64_add(total_b, csharp2cuda_temp_27));
#line 1755 "WindowModule.cs"
#line 1755 "WindowModule.cs"
                    long long* csharp2cuda_temp_28 = &(total_a);
#line 1755 "WindowModule.cs"
                    long long csharp2cuda_temp_29 = *(csharp2cuda_temp_28);
#line 1755 "WindowModule.cs"
                    long long csharp2cuda_temp_30 = (from)[csharp2cuda_i32_sub(csharp2cuda_i32_mul(2, lanes), 1)];
                    (*(csharp2cuda_temp_28) = csharp2cuda_i64_add(csharp2cuda_temp_29, csharp2cuda_temp_30));
#line 1756 "WindowModule.cs"
#line 1756 "WindowModule.cs"
                    long long* csharp2cuda_temp_31 = &(total_b);
#line 1756 "WindowModule.cs"
                    long long csharp2cuda_temp_32 = *(csharp2cuda_temp_31);
#line 1756 "WindowModule.cs"
                    long long csharp2cuda_temp_33 = (from)[csharp2cuda_i32_sub(csharp2cuda_i32_mul(3, lanes), 1)];
                    (*(csharp2cuda_temp_31) = csharp2cuda_i64_add(csharp2cuda_temp_32, csharp2cuda_temp_33));
                }
#line 1759 "WindowModule.cs"
                __syncthreads();
#line 1760 "WindowModule.cs"
#line 1760 "WindowModule.cs"
                bool csharp2cuda_temp_34;
#line 1760 "WindowModule.cs"
                if (!(((row) < (csharp2cuda_i32_from_bits(first_row)))))
                {
#line 1760 "WindowModule.cs"
                    csharp2cuda_temp_34 = ((row) >= (csharp2cuda_i32_from_bits(last_row)));
                }
                else
                {
#line 1760 "WindowModule.cs"
                    csharp2cuda_temp_34 = true;
                }
                if (csharp2cuda_temp_34)
                {
#line 1761 "WindowModule.cs"
                    goto csharp2cuda_for_continue_2;
                }
#line 1762 "WindowModule.cs"
#line 1762 "WindowModule.cs"
                bool* csharp2cuda_temp_35 = &(finite);
#line 1762 "WindowModule.cs"
                bool csharp2cuda_temp_36;
#line 1762 "WindowModule.cs"
                if (finite)
                {
#line 1762 "WindowModule.cs"
                    float csharp2cuda_temp_37 = (a)[row];
#line 1762 "WindowModule.cs"
                    csharp2cuda_temp_36 = isfinite(csharp2cuda_temp_37);
                }
                else
                {
#line 1762 "WindowModule.cs"
                    csharp2cuda_temp_36 = false;
                }
#line 1762 "WindowModule.cs"
                bool csharp2cuda_temp_38;
#line 1762 "WindowModule.cs"
                if (csharp2cuda_temp_36)
                {
#line 1762 "WindowModule.cs"
                    bool csharp2cuda_temp_39;
#line 1762 "WindowModule.cs"
                    if (!(((((void*)(b))) == (((void*)(nullptr))))))
                    {
#line 1762 "WindowModule.cs"
                        float csharp2cuda_temp_40 = (b)[row];
#line 1762 "WindowModule.cs"
                        csharp2cuda_temp_39 = isfinite(csharp2cuda_temp_40);
                    }
                    else
                    {
#line 1762 "WindowModule.cs"
                        csharp2cuda_temp_39 = true;
                    }
#line 1762 "WindowModule.cs"
                    csharp2cuda_temp_38 = csharp2cuda_temp_39;
                }
                else
                {
#line 1762 "WindowModule.cs"
                    csharp2cuda_temp_38 = false;
                }
                (*(csharp2cuda_temp_35) = csharp2cuda_temp_38);
#line 1763 "WindowModule.cs"
                bool computed = false;
#line 1764 "WindowModule.cs"
                float value = 0.0f;
#line 1765 "WindowModule.cs"
                if (((row) >= (csharp2cuda_i32_sub(width, 1))))
#line 1766 "WindowModule.cs"
                {
#line 1767 "WindowModule.cs"
                    if (((source) == (30)))
#line 1768 "WindowModule.cs"
                    {
#line 1769 "WindowModule.cs"
#line 1769 "WindowModule.cs"
                        bool* csharp2cuda_temp_41 = &(computed);
                        (*(csharp2cuda_temp_41) = ((radius) >= (0.0f)));
#line 1770 "WindowModule.cs"
#line 1770 "WindowModule.cs"
                        float* csharp2cuda_temp_42 = &(value);
#line 1770 "WindowModule.cs"
                        float csharp2cuda_temp_43 = __fdiv_rn(((float)(csharp2cuda_i64_add(((long long)(width)), csharp2cuda_i64_mul(((long long)(2)), here)))), ((float)(csharp2cuda_i64_mul(((long long)(width)), ((long long)(width))))));
                        (*(csharp2cuda_temp_42) = csharp2cuda_temp_43);
                    }
                    else
#line 1773 "WindowModule.cs"
                    {
#line 1774 "WindowModule.cs"
#line 1774 "WindowModule.cs"
                        float* csharp2cuda_temp_44 = &(value);
#line 1774 "WindowModule.cs"
                        float csharp2cuda_temp_45 = __fdiv_rn(((float)(here)), mathblocks_square_root(__fmul_rn(((float)(csharp2cuda_i64_sub(pairs, here_b))), ((float)(csharp2cuda_i64_sub(pairs, here_a))))));
                        (*(csharp2cuda_temp_44) = csharp2cuda_temp_45);
#line 1775 "WindowModule.cs"
#line 1775 "WindowModule.cs"
                        bool* csharp2cuda_temp_46 = &(computed);
                        (*(csharp2cuda_temp_46) = isfinite(value));
                    }
                }
#line 1778 "WindowModule.cs"
                if (sibling)
                {
#line 1779 "WindowModule.cs"
#line 1779 "WindowModule.cs"
                    int* csharp2cuda_temp_47 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_47) = computed);
                }
                else
                {
#line 1781 "WindowModule.cs"
#line 1781 "WindowModule.cs"
                    float* csharp2cuda_temp_48 = &((result)[row]);
#line 1781 "WindowModule.cs"
                    float csharp2cuda_temp_49;
#line 1781 "WindowModule.cs"
                    if (computed)
                    {
#line 1781 "WindowModule.cs"
                        csharp2cuda_temp_49 = value;
                    }
                    else
                    {
#line 1781 "WindowModule.cs"
                        csharp2cuda_temp_49 = fill;
                    }
                    (*(csharp2cuda_temp_48) = csharp2cuda_temp_49);
                }
            }
            csharp2cuda_for_continue_2:
#line 1716 "WindowModule.cs"
            int* csharp2cuda_temp_3 = &(tile);
#line 1716 "WindowModule.cs"
            int csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
            (*(csharp2cuda_temp_3) = csharp2cuda_i32_add(csharp2cuda_temp_4, lanes));
        }
    }
#line 1783 "WindowModule.cs"
    if ((!(finite)))
    {
#line 1784 "WindowModule.cs"
        atomicExch(&((output)->valid), 0);
    }
}

#line 608 "WindowModule.cs"
__device__ float mathblocks_window_power_of_two(int exponent)
#line 610 "WindowModule.cs"
{
#line 611 "WindowModule.cs"
    return __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_add(exponent, 127), 23));
}

#line 300 "WindowModule.cs"
__device__ float mathblocks_window_present_sum(
    const float* values,
    const int* present,
    int count)
#line 305 "WindowModule.cs"
{
#line 306 "WindowModule.cs"
    float sum = 0.0f;
#line 307 "WindowModule.cs"
    float correction = 0.0f;
#line 308 "WindowModule.cs"
    {
#line 308 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 309 "WindowModule.cs"
            {
#line 310 "WindowModule.cs"
                bool csharp2cuda_temp_1 = mathblocks_window_includes(present, index);
#line 310 "WindowModule.cs"
                float csharp2cuda_temp_2;
#line 310 "WindowModule.cs"
                if (csharp2cuda_temp_1)
                {
#line 310 "WindowModule.cs"
                    csharp2cuda_temp_2 = (values)[index];
                }
                else
                {
#line 310 "WindowModule.cs"
                    csharp2cuda_temp_2 = 0.0f;
                }
#line 310 "WindowModule.cs"
                float value = csharp2cuda_temp_2;
#line 311 "WindowModule.cs"
                float next = __fadd_rn(sum, value);
#line 312 "WindowModule.cs"
#line 312 "WindowModule.cs"
                float* csharp2cuda_temp_3 = &(correction);
#line 312 "WindowModule.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 312 "WindowModule.cs"
                float csharp2cuda_temp_5;
#line 312 "WindowModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
                {
#line 312 "WindowModule.cs"
                    csharp2cuda_temp_5 = __fadd_rn(__fsub_rn(sum, next), value);
                }
                else
                {
#line 312 "WindowModule.cs"
                    csharp2cuda_temp_5 = __fadd_rn(__fsub_rn(value, next), sum);
                }
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, csharp2cuda_temp_5));
#line 313 "WindowModule.cs"
#line 313 "WindowModule.cs"
                float* csharp2cuda_temp_6 = &(sum);
                (*(csharp2cuda_temp_6) = next);
            }
#line 308 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 315 "WindowModule.cs"
    return __fadd_rn(sum, correction);
}

#line 1885 "WindowModule.cs"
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
#line 1896 "WindowModule.cs"
{
#line 1897 "WindowModule.cs"
    int row = first_row;
#line 1898 "WindowModule.cs"
    {
        while (true)
        {
#line 1898 "WindowModule.cs"
            bool csharp2cuda_temp_1;
#line 1898 "WindowModule.cs"
            if (((row) < (last_row)))
            {
#line 1898 "WindowModule.cs"
                csharp2cuda_temp_1 = ((row) < (csharp2cuda_i32_sub(width, 1)));
            }
            else
            {
#line 1898 "WindowModule.cs"
                csharp2cuda_temp_1 = false;
            }
            if (!(csharp2cuda_temp_1))
                break;
#line 1899 "WindowModule.cs"
            {
#line 1900 "WindowModule.cs"
                if (sibling)
                {
#line 1901 "WindowModule.cs"
#line 1901 "WindowModule.cs"
                    int* csharp2cuda_temp_2 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_2) = false);
                }
                else
                {
#line 1903 "WindowModule.cs"
#line 1903 "WindowModule.cs"
                    float* csharp2cuda_temp_3 = &((result)[row]);
                    (*(csharp2cuda_temp_3) = fill);
                }
            }
#line 1898 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 1905 "WindowModule.cs"
    if (((row) >= (last_row)))
    {
#line 1906 "WindowModule.cs"
        return;
    }
#line 1907 "WindowModule.cs"
    int start = csharp2cuda_i32_add(csharp2cuda_i32_sub(row, width), 1);
#line 1908 "WindowModule.cs"
    {
#line 1908 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (csharp2cuda_i32_sub(width, 1)))))
                break;
#line 1909 "WindowModule.cs"
#line 1909 "WindowModule.cs"
            float csharp2cuda_temp_5 = (x)[csharp2cuda_i32_add(start, index)];
            cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Insert_5ada999b33ccc808(sorted, index, csharp2cuda_temp_5);
#line 1908 "WindowModule.cs"
            int* csharp2cuda_temp_4 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
        }
    }
#line 1910 "WindowModule.cs"
#line 1910 "WindowModule.cs"
    float csharp2cuda_temp_6 = (x)[row];
    cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Insert_5ada999b33ccc808(sorted, csharp2cuda_i32_sub(width, 1), csharp2cuda_temp_6);
#line 1911 "WindowModule.cs"
    {
        while (true)
        {
            if (!(((row) < (last_row))))
                break;
#line 1912 "WindowModule.cs"
            {
#line 1913 "WindowModule.cs"
                float value = cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Value_41f7dca46d3f1b4a(sorted, width);
#line 1914 "WindowModule.cs"
                bool computed = isfinite(value);
#line 1915 "WindowModule.cs"
                if (sibling)
                {
#line 1916 "WindowModule.cs"
#line 1916 "WindowModule.cs"
                    int* csharp2cuda_temp_8 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_8) = computed);
                }
                else
                {
#line 1918 "WindowModule.cs"
#line 1918 "WindowModule.cs"
                    float* csharp2cuda_temp_9 = &((result)[row]);
#line 1918 "WindowModule.cs"
                    float csharp2cuda_temp_10;
#line 1918 "WindowModule.cs"
                    if (computed)
                    {
#line 1918 "WindowModule.cs"
                        csharp2cuda_temp_10 = value;
                    }
                    else
                    {
#line 1918 "WindowModule.cs"
                        csharp2cuda_temp_10 = fill;
                    }
                    (*(csharp2cuda_temp_9) = csharp2cuda_temp_10);
                }
#line 1919 "WindowModule.cs"
                if (((csharp2cuda_i32_add(row, 1)) < (last_row)))
                {
#line 1920 "WindowModule.cs"
#line 1920 "WindowModule.cs"
                    float csharp2cuda_temp_11 = (x)[csharp2cuda_i32_sub(csharp2cuda_i32_add(row, 1), width)];
#line 1920 "WindowModule.cs"
                    float csharp2cuda_temp_12 = (x)[csharp2cuda_i32_add(row, 1)];
                    cs2cuda_Supprocom_MathBlocks_MathBlockPseudomedian_Slide_eaf5b9cd31c0b966(sorted, width, csharp2cuda_temp_11, csharp2cuda_temp_12);
                }
            }
#line 1911 "WindowModule.cs"
            int* csharp2cuda_temp_7 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
        }
    }
}

#line 1925 "WindowModule.cs"
__device__ void mathblocks_window_publish(MathBlockSlot* output, bool valid, int count, int thread)
#line 1927 "WindowModule.cs"
{
#line 1928 "WindowModule.cs"
    if (((thread) != (0)))
    {
#line 1929 "WindowModule.cs"
        return;
    }
#line 1930 "WindowModule.cs"
#line 1930 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &((output)->scalar_value);
    (*(csharp2cuda_temp_0) = 0.0f);
#line 1931 "WindowModule.cs"
#line 1931 "WindowModule.cs"
    int* csharp2cuda_temp_1 = &((output)->boolean_value);
    (*(csharp2cuda_temp_1) = 0);
#line 1932 "WindowModule.cs"
#line 1932 "WindowModule.cs"
    int* csharp2cuda_temp_2 = &((output)->rows);
#line 1932 "WindowModule.cs"
    int csharp2cuda_temp_3;
#line 1932 "WindowModule.cs"
    if (valid)
    {
#line 1932 "WindowModule.cs"
        csharp2cuda_temp_3 = count;
    }
    else
    {
#line 1932 "WindowModule.cs"
        csharp2cuda_temp_3 = 0;
    }
    (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 1933 "WindowModule.cs"
#line 1933 "WindowModule.cs"
    int* csharp2cuda_temp_4 = &((output)->count);
#line 1933 "WindowModule.cs"
    int csharp2cuda_temp_5;
#line 1933 "WindowModule.cs"
    if (valid)
    {
#line 1933 "WindowModule.cs"
        csharp2cuda_temp_5 = count;
    }
    else
    {
#line 1933 "WindowModule.cs"
        csharp2cuda_temp_5 = 0;
    }
    (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 1934 "WindowModule.cs"
#line 1934 "WindowModule.cs"
    int* csharp2cuda_temp_6 = &((output)->valid);
    (*(csharp2cuda_temp_6) = valid);
}

#line 398 "WindowModule.cs"
__device__ bool mathblocks_window_relative_decline(
    const float* values,
    const int* present,
    int count,
    float* value)
#line 404 "WindowModule.cs"
{
#line 405 "WindowModule.cs"
    if (((count) <= (0)))
    {
#line 406 "WindowModule.cs"
        return false;
    }
#line 407 "WindowModule.cs"
    int head = 0;
#line 408 "WindowModule.cs"
    while (true)
    {
#line 408 "WindowModule.cs"
        bool csharp2cuda_temp_0;
#line 408 "WindowModule.cs"
        if (((head) < (count)))
        {
#line 408 "WindowModule.cs"
            bool csharp2cuda_temp_1 = mathblocks_window_includes(present, head);
#line 408 "WindowModule.cs"
            csharp2cuda_temp_0 = (!(csharp2cuda_temp_1));
        }
        else
        {
#line 408 "WindowModule.cs"
            csharp2cuda_temp_0 = false;
        }
        if (!(csharp2cuda_temp_0))
            break;
#line 409 "WindowModule.cs"
#line 409 "WindowModule.cs"
        int* csharp2cuda_temp_2 = &(head);
        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
    }
#line 410 "WindowModule.cs"
    if (((head) >= (count)))
    {
#line 411 "WindowModule.cs"
        return false;
    }
#line 412 "WindowModule.cs"
    float maximum = (values)[head];
#line 413 "WindowModule.cs"
    float lowest = maximum;
#line 414 "WindowModule.cs"
    float decline = 0.0f;
#line 415 "WindowModule.cs"
    {
#line 415 "WindowModule.cs"
        int index = csharp2cuda_i32_add(head, 1);
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 416 "WindowModule.cs"
            {
#line 417 "WindowModule.cs"
#line 417 "WindowModule.cs"
                bool csharp2cuda_temp_4 = mathblocks_window_includes(present, index);
                if ((!(csharp2cuda_temp_4)))
                {
#line 418 "WindowModule.cs"
                    goto csharp2cuda_for_continue_0;
                }
#line 419 "WindowModule.cs"
                float current = (values)[index];
#line 420 "WindowModule.cs"
                if (((current) > (maximum)))
#line 421 "WindowModule.cs"
                {
#line 422 "WindowModule.cs"
#line 422 "WindowModule.cs"
                    bool csharp2cuda_temp_5;
#line 422 "WindowModule.cs"
                    if (((lowest) < (maximum)))
                    {
#line 422 "WindowModule.cs"
                        csharp2cuda_temp_5 = ((maximum) > (0.0f));
                    }
                    else
                    {
#line 422 "WindowModule.cs"
                        csharp2cuda_temp_5 = false;
                    }
                    if (csharp2cuda_temp_5)
#line 423 "WindowModule.cs"
                    {
#line 424 "WindowModule.cs"
                        float candidate = __fdiv_rn(__fsub_rn(maximum, lowest), maximum);
#line 425 "WindowModule.cs"
                        if (((candidate) > (decline)))
                        {
#line 426 "WindowModule.cs"
#line 426 "WindowModule.cs"
                            float* csharp2cuda_temp_6 = &(decline);
                            (*(csharp2cuda_temp_6) = candidate);
                        }
                    }
#line 428 "WindowModule.cs"
#line 428 "WindowModule.cs"
                    float* csharp2cuda_temp_7 = &(maximum);
                    (*(csharp2cuda_temp_7) = current);
#line 429 "WindowModule.cs"
#line 429 "WindowModule.cs"
                    float* csharp2cuda_temp_8 = &(lowest);
                    (*(csharp2cuda_temp_8) = current);
#line 430 "WindowModule.cs"
                    if (((current) == (0.0f)))
                    {
#line 431 "WindowModule.cs"
                        return false;
                    }
                }
                else
#line 434 "WindowModule.cs"
                {
#line 435 "WindowModule.cs"
                    if (((current) < (lowest)))
                    {
#line 436 "WindowModule.cs"
#line 436 "WindowModule.cs"
                        float* csharp2cuda_temp_9 = &(lowest);
                        (*(csharp2cuda_temp_9) = current);
                    }
#line 437 "WindowModule.cs"
#line 437 "WindowModule.cs"
                    bool csharp2cuda_temp_10;
#line 437 "WindowModule.cs"
                    if (((maximum) == (0.0f)))
                    {
#line 437 "WindowModule.cs"
                        bool csharp2cuda_temp_11;
#line 437 "WindowModule.cs"
                        if (!(((current) == (0.0f))))
                        {
#line 437 "WindowModule.cs"
                            csharp2cuda_temp_11 = ((__float_as_int(maximum)) >= (0));
                        }
                        else
                        {
#line 437 "WindowModule.cs"
                            csharp2cuda_temp_11 = true;
                        }
#line 437 "WindowModule.cs"
                        csharp2cuda_temp_10 = csharp2cuda_temp_11;
                    }
                    else
                    {
#line 437 "WindowModule.cs"
                        csharp2cuda_temp_10 = false;
                    }
                    if (csharp2cuda_temp_10)
                    {
#line 438 "WindowModule.cs"
                        return false;
                    }
                }
            }
            csharp2cuda_for_continue_0:
#line 415 "WindowModule.cs"
            int* csharp2cuda_temp_3 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
        }
    }
#line 441 "WindowModule.cs"
#line 441 "WindowModule.cs"
    bool csharp2cuda_temp_12;
#line 441 "WindowModule.cs"
    if (((lowest) < (maximum)))
    {
#line 441 "WindowModule.cs"
        csharp2cuda_temp_12 = ((maximum) > (0.0f));
    }
    else
    {
#line 441 "WindowModule.cs"
        csharp2cuda_temp_12 = false;
    }
    if (csharp2cuda_temp_12)
#line 442 "WindowModule.cs"
    {
#line 443 "WindowModule.cs"
        float candidate = __fdiv_rn(__fsub_rn(maximum, lowest), maximum);
#line 444 "WindowModule.cs"
        if (((candidate) > (decline)))
        {
#line 445 "WindowModule.cs"
#line 445 "WindowModule.cs"
            float* csharp2cuda_temp_13 = &(decline);
            (*(csharp2cuda_temp_13) = candidate);
        }
    }
#line 447 "WindowModule.cs"
#line 447 "WindowModule.cs"
    float* csharp2cuda_temp_14 = value;
    (*(csharp2cuda_temp_14) = decline);
#line 448 "WindowModule.cs"
    return isfinite(decline);
}

#line 1367 "WindowModule.cs"
__device__ void mathblocks_window_rolling_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 1373 "WindowModule.cs"
{
#line 1374 "WindowModule.cs"
    int thread = threadIdx.x;
#line 1375 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 1375 "WindowModule.cs"
    if (((input_count) > (0)))
    {
#line 1375 "WindowModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
    }
    else
    {
#line 1375 "WindowModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
    }
#line 1375 "WindowModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
#line 1376 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_1;
#line 1376 "WindowModule.cs"
    if (((input_count) > (1)))
    {
#line 1376 "WindowModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
    }
    else
    {
#line 1376 "WindowModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
    }
#line 1376 "WindowModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
#line 1377 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_2;
#line 1377 "WindowModule.cs"
    if (((input_count) > (2)))
    {
#line 1377 "WindowModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
    }
    else
    {
#line 1377 "WindowModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
    }
#line 1377 "WindowModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 1378 "WindowModule.cs"
    if (((thread) == (0)))
#line 1379 "WindowModule.cs"
    {
#line 1380 "WindowModule.cs"
#line 1380 "WindowModule.cs"
        float* csharp2cuda_temp_3 = &((output)->scalar_value);
        (*(csharp2cuda_temp_3) = 0.0f);
#line 1381 "WindowModule.cs"
#line 1381 "WindowModule.cs"
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
        (*(csharp2cuda_temp_4) = 0);
#line 1382 "WindowModule.cs"
#line 1382 "WindowModule.cs"
        int* csharp2cuda_temp_5 = &((output)->rows);
        (*(csharp2cuda_temp_5) = 0);
#line 1383 "WindowModule.cs"
#line 1383 "WindowModule.cs"
        int* csharp2cuda_temp_6 = &((output)->count);
        (*(csharp2cuda_temp_6) = 0);
#line 1384 "WindowModule.cs"
#line 1384 "WindowModule.cs"
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 1384 "WindowModule.cs"
        bool csharp2cuda_temp_8;
#line 1384 "WindowModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
        {
#line 1384 "WindowModule.cs"
            csharp2cuda_temp_8 = (first)->valid;
        }
        else
        {
#line 1384 "WindowModule.cs"
            csharp2cuda_temp_8 = true;
        }
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 1385 "WindowModule.cs"
        if (((((void*)(second))) != (((void*)(nullptr)))))
        {
#line 1386 "WindowModule.cs"
#line 1386 "WindowModule.cs"
            int* csharp2cuda_temp_9 = &((output)->valid);
#line 1386 "WindowModule.cs"
            bool csharp2cuda_temp_10 = (output)->valid;
#line 1386 "WindowModule.cs"
            bool csharp2cuda_temp_11;
#line 1386 "WindowModule.cs"
            if (csharp2cuda_temp_10)
            {
#line 1386 "WindowModule.cs"
                csharp2cuda_temp_11 = (second)->valid;
            }
            else
            {
#line 1386 "WindowModule.cs"
                csharp2cuda_temp_11 = false;
            }
            (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
        }
#line 1387 "WindowModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
        {
#line 1388 "WindowModule.cs"
#line 1388 "WindowModule.cs"
            int* csharp2cuda_temp_12 = &((output)->valid);
#line 1388 "WindowModule.cs"
            bool csharp2cuda_temp_13 = (output)->valid;
#line 1388 "WindowModule.cs"
            bool csharp2cuda_temp_14;
#line 1388 "WindowModule.cs"
            if (csharp2cuda_temp_13)
            {
#line 1388 "WindowModule.cs"
                csharp2cuda_temp_14 = (third)->valid;
            }
            else
            {
#line 1388 "WindowModule.cs"
                csharp2cuda_temp_14 = false;
            }
            (*(csharp2cuda_temp_12) = csharp2cuda_temp_14);
        }
    }
#line 1390 "WindowModule.cs"
    __syncthreads();
#line 1391 "WindowModule.cs"
#line 1391 "WindowModule.cs"
    bool csharp2cuda_temp_15 = (output)->valid;
    if ((!(csharp2cuda_temp_15)))
    {
#line 1392 "WindowModule.cs"
        return;
    }
#line 1393 "WindowModule.cs"
    int width = 0;
#line 1394 "WindowModule.cs"
    float csharp2cuda_temp_16;
#line 1394 "WindowModule.cs"
    if (((opcode) == (5)))
    {
#line 1394 "WindowModule.cs"
        csharp2cuda_temp_16 = 0.5f;
    }
    else
    {
#line 1394 "WindowModule.cs"
        csharp2cuda_temp_16 = (third)->scalar_value;
    }
#line 1394 "WindowModule.cs"
    float probability = csharp2cuda_temp_16;
#line 1395 "WindowModule.cs"
#line 1395 "WindowModule.cs"
    float csharp2cuda_temp_17 = (second)->scalar_value;
#line 1395 "WindowModule.cs"
    int* csharp2cuda_temp_18 = &(width);
#line 1395 "WindowModule.cs"
    bool csharp2cuda_temp_19 = mathblocks_sequence_positive_integer(csharp2cuda_temp_17, csharp2cuda_temp_18);
#line 1395 "WindowModule.cs"
    bool csharp2cuda_temp_20;
#line 1395 "WindowModule.cs"
    if (!((!(csharp2cuda_temp_19))))
    {
#line 1395 "WindowModule.cs"
        int csharp2cuda_temp_21 = (first)->count;
#line 1395 "WindowModule.cs"
        csharp2cuda_temp_20 = ((width) > (csharp2cuda_temp_21));
    }
    else
    {
#line 1395 "WindowModule.cs"
        csharp2cuda_temp_20 = true;
    }
#line 1395 "WindowModule.cs"
    bool csharp2cuda_temp_22;
#line 1395 "WindowModule.cs"
    if (!(csharp2cuda_temp_20))
    {
#line 1396 "WindowModule.cs"
        bool csharp2cuda_temp_23;
#line 1396 "WindowModule.cs"
        if (((probability) >= (0.0f)))
        {
#line 1396 "WindowModule.cs"
            csharp2cuda_temp_23 = ((probability) <= (1.0f));
        }
        else
        {
#line 1396 "WindowModule.cs"
            csharp2cuda_temp_23 = false;
        }
#line 1395 "WindowModule.cs"
        csharp2cuda_temp_22 = (!(csharp2cuda_temp_23));
    }
    else
    {
#line 1395 "WindowModule.cs"
        csharp2cuda_temp_22 = true;
    }
#line 1395 "WindowModule.cs"
    bool csharp2cuda_temp_24;
#line 1395 "WindowModule.cs"
    if (!(csharp2cuda_temp_22))
    {
#line 1396 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_25 = (output)->scratch_pointer;
#line 1395 "WindowModule.cs"
        csharp2cuda_temp_24 = ((csharp2cuda_temp_25) == (((unsigned long long)(0))));
    }
    else
    {
#line 1395 "WindowModule.cs"
        csharp2cuda_temp_24 = true;
    }
    if (csharp2cuda_temp_24)
#line 1397 "WindowModule.cs"
    {
#line 1398 "WindowModule.cs"
        if (((thread) == (0)))
        {
#line 1399 "WindowModule.cs"
#line 1399 "WindowModule.cs"
            int* csharp2cuda_temp_26 = &((output)->valid);
            (*(csharp2cuda_temp_26) = 0);
        }
#line 1400 "WindowModule.cs"
        return;
    }
#line 1402 "WindowModule.cs"
    int csharp2cuda_temp_27 = (first)->count;
#line 1402 "WindowModule.cs"
    int rows = csharp2cuda_i32_add(csharp2cuda_i32_sub(csharp2cuda_temp_27, width), 1);
#line 1403 "WindowModule.cs"
    bool fits = mathblocks_result_fits(output, ((long long)(rows)));
#line 1404 "WindowModule.cs"
    if (((thread) == (0)))
#line 1405 "WindowModule.cs"
    {
#line 1406 "WindowModule.cs"
#line 1406 "WindowModule.cs"
        int* csharp2cuda_temp_28 = &((output)->rows);
        (*(csharp2cuda_temp_28) = rows);
#line 1407 "WindowModule.cs"
#line 1407 "WindowModule.cs"
        int* csharp2cuda_temp_29 = &((output)->count);
        (*(csharp2cuda_temp_29) = rows);
#line 1408 "WindowModule.cs"
        if ((!(fits)))
        {
#line 1409 "WindowModule.cs"
#line 1409 "WindowModule.cs"
            int* csharp2cuda_temp_30 = &((output)->valid);
            (*(csharp2cuda_temp_30) = 0);
        }
    }
#line 1411 "WindowModule.cs"
    if ((!(fits)))
    {
#line 1412 "WindowModule.cs"
        return;
    }
#line 1413 "WindowModule.cs"
    __syncthreads();
#line 1414 "WindowModule.cs"
    int csharp2cuda_temp_31;
#line 1414 "WindowModule.cs"
    if (((blockDim.x) < (128)))
    {
#line 1414 "WindowModule.cs"
        csharp2cuda_temp_31 = blockDim.x;
    }
    else
    {
#line 1414 "WindowModule.cs"
        csharp2cuda_temp_31 = 128;
    }
#line 1414 "WindowModule.cs"
    int lanes = csharp2cuda_temp_31;
#line 1415 "WindowModule.cs"
#line 1417 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_32 = (first)->data_pointer;
#line 1418 "WindowModule.cs"
    int csharp2cuda_temp_33 = (first)->count;
#line 1423 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_34 = (output)->data_pointer;
#line 1425 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_35 = (output)->scratch_pointer;
    mathblocks_window_order_rows(48, ((float*)(csharp2cuda_temp_32)), csharp2cuda_temp_33, width, probability, 0.0f, false, ((float*)(csharp2cuda_temp_34)), ((int*)(nullptr)), ((unsigned char*)(csharp2cuda_temp_35)), thread, lanes, 0, 1, true, ((int*)(nullptr)), 0, output);
}

#line 2092 "WindowModule.cs"
__device__ void mathblocks_window_run(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int thread,
    int threads,
    int scratch_capacity,
    int phase)
#line 2102 "WindowModule.cs"
{
#line 2103 "WindowModule.cs"
    bool masked = ((opcode) >= (118));
#line 2104 "WindowModule.cs"
    int masked_index = csharp2cuda_i32_div(csharp2cuda_i32_sub(opcode, 118), 2);
#line 2105 "WindowModule.cs"
    int csharp2cuda_temp_0 = csharp2cuda_i32_rem(opcode, 2);
#line 2105 "WindowModule.cs"
    bool sibling = ((csharp2cuda_temp_0) != (0));
#line 2106 "WindowModule.cs"
    int csharp2cuda_temp_1;
#line 2106 "WindowModule.cs"
    if (masked)
    {
#line 2106 "WindowModule.cs"
        csharp2cuda_temp_1 = mathblocks_window_masked_source(masked_index);
    }
    else
    {
#line 2106 "WindowModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_div(opcode, 2);
    }
#line 2106 "WindowModule.cs"
    int source = csharp2cuda_temp_1;
#line 2107 "WindowModule.cs"
    int csharp2cuda_temp_2;
#line 2107 "WindowModule.cs"
    if (((source) >= (0)))
    {
#line 2107 "WindowModule.cs"
        csharp2cuda_temp_2 = mathblocks_window_source_arity(source);
    }
    else
    {
#line 2107 "WindowModule.cs"
        csharp2cuda_temp_2 = 0;
    }
#line 2107 "WindowModule.cs"
    int arity = csharp2cuda_temp_2;
#line 2108 "WindowModule.cs"
    int csharp2cuda_temp_3;
#line 2108 "WindowModule.cs"
    if (((source) >= (0)))
    {
#line 2108 "WindowModule.cs"
        csharp2cuda_temp_3 = mathblocks_window_series_count(source);
    }
    else
    {
#line 2108 "WindowModule.cs"
        csharp2cuda_temp_3 = 0;
    }
#line 2108 "WindowModule.cs"
    int series = csharp2cuda_temp_3;
#line 2109 "WindowModule.cs"
    bool csharp2cuda_temp_4;
#line 2109 "WindowModule.cs"
    if (masked)
    {
#line 2110 "WindowModule.cs"
        bool csharp2cuda_temp_5;
#line 2110 "WindowModule.cs"
        if (((source) >= (0)))
        {
#line 2110 "WindowModule.cs"
            int csharp2cuda_temp_6;
#line 2110 "WindowModule.cs"
            if (sibling)
            {
#line 2110 "WindowModule.cs"
                csharp2cuda_temp_6 = 3;
            }
            else
            {
#line 2110 "WindowModule.cs"
                csharp2cuda_temp_6 = 4;
            }
#line 2110 "WindowModule.cs"
            csharp2cuda_temp_5 = ((input_count) == (csharp2cuda_i32_add(arity, csharp2cuda_temp_6)));
        }
        else
        {
#line 2110 "WindowModule.cs"
            csharp2cuda_temp_5 = false;
        }
#line 2109 "WindowModule.cs"
        csharp2cuda_temp_4 = csharp2cuda_temp_5;
    }
    else
    {
#line 2111 "WindowModule.cs"
        bool csharp2cuda_temp_7;
#line 2111 "WindowModule.cs"
        if (((opcode) >= (0)))
        {
#line 2111 "WindowModule.cs"
            csharp2cuda_temp_7 = ((source) < (59));
        }
        else
        {
#line 2111 "WindowModule.cs"
            csharp2cuda_temp_7 = false;
        }
#line 2111 "WindowModule.cs"
        bool csharp2cuda_temp_8;
#line 2111 "WindowModule.cs"
        if (csharp2cuda_temp_7)
        {
#line 2111 "WindowModule.cs"
            int csharp2cuda_temp_9;
#line 2111 "WindowModule.cs"
            if (sibling)
            {
#line 2111 "WindowModule.cs"
                csharp2cuda_temp_9 = 1;
            }
            else
            {
#line 2111 "WindowModule.cs"
                csharp2cuda_temp_9 = 2;
            }
#line 2111 "WindowModule.cs"
            csharp2cuda_temp_8 = ((input_count) == (csharp2cuda_i32_add(arity, csharp2cuda_temp_9)));
        }
        else
        {
#line 2111 "WindowModule.cs"
            csharp2cuda_temp_8 = false;
        }
#line 2109 "WindowModule.cs"
        csharp2cuda_temp_4 = csharp2cuda_temp_8;
    }
#line 2109 "WindowModule.cs"
    bool valid = csharp2cuda_temp_4;
#line 2112 "WindowModule.cs"
    {
#line 2112 "WindowModule.cs"
        int index = 0;
        while (true)
        {
#line 2112 "WindowModule.cs"
            bool csharp2cuda_temp_11;
#line 2112 "WindowModule.cs"
            if (valid)
            {
#line 2112 "WindowModule.cs"
                csharp2cuda_temp_11 = ((index) < (input_count));
            }
            else
            {
#line 2112 "WindowModule.cs"
                csharp2cuda_temp_11 = false;
            }
            if (!(csharp2cuda_temp_11))
                break;
#line 2113 "WindowModule.cs"
#line 2113 "WindowModule.cs"
            MathBlockSlot* csharp2cuda_temp_12 = (inputs)[index];
#line 2113 "WindowModule.cs"
            bool csharp2cuda_temp_13;
#line 2113 "WindowModule.cs"
            if (!(((((void*)(csharp2cuda_temp_12))) == (((void*)(nullptr))))))
            {
#line 2113 "WindowModule.cs"
                MathBlockSlot* csharp2cuda_temp_14 = (inputs)[index];
#line 2113 "WindowModule.cs"
                bool csharp2cuda_temp_15 = (csharp2cuda_temp_14)->valid;
#line 2113 "WindowModule.cs"
                csharp2cuda_temp_13 = (!(csharp2cuda_temp_15));
            }
            else
            {
#line 2113 "WindowModule.cs"
                csharp2cuda_temp_13 = true;
            }
            if (csharp2cuda_temp_13)
            {
#line 2114 "WindowModule.cs"
#line 2114 "WindowModule.cs"
                bool* csharp2cuda_temp_16 = &(valid);
                (*(csharp2cuda_temp_16) = false);
            }
#line 2112 "WindowModule.cs"
            int* csharp2cuda_temp_10 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_10));
        }
    }
#line 2118 "WindowModule.cs"
#line 2118 "WindowModule.cs"
    bool csharp2cuda_temp_17;
#line 2118 "WindowModule.cs"
    if (valid)
    {
#line 2118 "WindowModule.cs"
        csharp2cuda_temp_17 = ((arity) > (series));
    }
    else
    {
#line 2118 "WindowModule.cs"
        csharp2cuda_temp_17 = false;
    }
#line 2118 "WindowModule.cs"
    bool csharp2cuda_temp_18;
#line 2118 "WindowModule.cs"
    if (csharp2cuda_temp_17)
    {
#line 2118 "WindowModule.cs"
        int csharp2cuda_temp_19;
#line 2118 "WindowModule.cs"
        if (masked)
        {
#line 2118 "WindowModule.cs"
            csharp2cuda_temp_19 = csharp2cuda_i32_add(series, 1);
        }
        else
        {
#line 2118 "WindowModule.cs"
            csharp2cuda_temp_19 = series;
        }
#line 2118 "WindowModule.cs"
        MathBlockSlot* csharp2cuda_temp_20 = (inputs)[csharp2cuda_temp_19];
#line 2118 "WindowModule.cs"
        float csharp2cuda_temp_21 = (csharp2cuda_temp_20)->scalar_value;
#line 2118 "WindowModule.cs"
        csharp2cuda_temp_18 = (!(isfinite(csharp2cuda_temp_21)));
    }
    else
    {
#line 2118 "WindowModule.cs"
        csharp2cuda_temp_18 = false;
    }
    if (csharp2cuda_temp_18)
    {
#line 2119 "WindowModule.cs"
#line 2119 "WindowModule.cs"
        bool* csharp2cuda_temp_22 = &(valid);
        (*(csharp2cuda_temp_22) = false);
    }
#line 2120 "WindowModule.cs"
#line 2120 "WindowModule.cs"
    bool csharp2cuda_temp_23;
#line 2120 "WindowModule.cs"
    if (valid)
    {
#line 2120 "WindowModule.cs"
        csharp2cuda_temp_23 = (!(sibling));
    }
    else
    {
#line 2120 "WindowModule.cs"
        csharp2cuda_temp_23 = false;
    }
#line 2120 "WindowModule.cs"
    bool csharp2cuda_temp_24;
#line 2120 "WindowModule.cs"
    if (csharp2cuda_temp_23)
    {
#line 2120 "WindowModule.cs"
        MathBlockSlot* csharp2cuda_temp_25 = (inputs)[csharp2cuda_i32_sub(input_count, 1)];
#line 2120 "WindowModule.cs"
        float csharp2cuda_temp_26 = (csharp2cuda_temp_25)->scalar_value;
#line 2120 "WindowModule.cs"
        csharp2cuda_temp_24 = (!(isfinite(csharp2cuda_temp_26)));
    }
    else
    {
#line 2120 "WindowModule.cs"
        csharp2cuda_temp_24 = false;
    }
    if (csharp2cuda_temp_24)
    {
#line 2121 "WindowModule.cs"
#line 2121 "WindowModule.cs"
        bool* csharp2cuda_temp_27 = &(valid);
        (*(csharp2cuda_temp_27) = false);
    }
#line 2122 "WindowModule.cs"
    if ((!(valid)))
#line 2123 "WindowModule.cs"
    {
#line 2124 "WindowModule.cs"
        if (((phase) != (2)))
        {
#line 2125 "WindowModule.cs"
            mathblocks_window_publish(output, false, 0, thread);
        }
#line 2126 "WindowModule.cs"
        return;
    }
#line 2129 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_28;
#line 2129 "WindowModule.cs"
    if (((input_count) > (0)))
    {
#line 2129 "WindowModule.cs"
        csharp2cuda_temp_28 = (inputs)[0];
    }
    else
    {
#line 2129 "WindowModule.cs"
        csharp2cuda_temp_28 = ((MathBlockSlot*)(nullptr));
    }
#line 2129 "WindowModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_28;
#line 2130 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_29;
#line 2130 "WindowModule.cs"
    if (((series) > (1)))
    {
#line 2130 "WindowModule.cs"
        csharp2cuda_temp_29 = (inputs)[1];
    }
    else
    {
#line 2130 "WindowModule.cs"
        csharp2cuda_temp_29 = ((MathBlockSlot*)(nullptr));
    }
#line 2130 "WindowModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_29;
#line 2131 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_30;
#line 2131 "WindowModule.cs"
    if (masked)
    {
#line 2131 "WindowModule.cs"
        csharp2cuda_temp_30 = (inputs)[series];
    }
    else
    {
#line 2131 "WindowModule.cs"
        csharp2cuda_temp_30 = ((MathBlockSlot*)(nullptr));
    }
#line 2131 "WindowModule.cs"
    const MathBlockSlot* presence = csharp2cuda_temp_30;
#line 2132 "WindowModule.cs"
    int csharp2cuda_temp_31;
#line 2132 "WindowModule.cs"
    if (masked)
    {
#line 2132 "WindowModule.cs"
        csharp2cuda_temp_31 = csharp2cuda_i32_add(series, 1);
    }
    else
    {
#line 2132 "WindowModule.cs"
        csharp2cuda_temp_31 = series;
    }
#line 2132 "WindowModule.cs"
    int parameter_base = csharp2cuda_temp_31;
#line 2133 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_32;
#line 2133 "WindowModule.cs"
    if (((arity) > (series)))
    {
#line 2133 "WindowModule.cs"
        csharp2cuda_temp_32 = (inputs)[parameter_base];
    }
    else
    {
#line 2133 "WindowModule.cs"
        csharp2cuda_temp_32 = ((MathBlockSlot*)(nullptr));
    }
#line 2133 "WindowModule.cs"
    const MathBlockSlot* first_parameter = csharp2cuda_temp_32;
#line 2134 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_33;
#line 2134 "WindowModule.cs"
    if (((arity) > (csharp2cuda_i32_add(series, 1))))
    {
#line 2134 "WindowModule.cs"
        csharp2cuda_temp_33 = (inputs)[csharp2cuda_i32_add(parameter_base, 1)];
    }
    else
    {
#line 2134 "WindowModule.cs"
        csharp2cuda_temp_33 = ((MathBlockSlot*)(nullptr));
    }
#line 2134 "WindowModule.cs"
    const MathBlockSlot* second_parameter = csharp2cuda_temp_33;
#line 2135 "WindowModule.cs"
    int csharp2cuda_temp_34;
#line 2135 "WindowModule.cs"
    if (masked)
    {
#line 2135 "WindowModule.cs"
        csharp2cuda_temp_34 = csharp2cuda_i32_add(arity, 1);
    }
    else
    {
#line 2135 "WindowModule.cs"
        csharp2cuda_temp_34 = arity;
    }
#line 2135 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_35 = (inputs)[csharp2cuda_temp_34];
#line 2135 "WindowModule.cs"
    const MathBlockSlot* width_input = csharp2cuda_temp_35;
#line 2136 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_36;
#line 2136 "WindowModule.cs"
    if (masked)
    {
#line 2136 "WindowModule.cs"
        csharp2cuda_temp_36 = (inputs)[csharp2cuda_i32_add(arity, 2)];
    }
    else
    {
#line 2136 "WindowModule.cs"
        csharp2cuda_temp_36 = ((MathBlockSlot*)(nullptr));
    }
#line 2136 "WindowModule.cs"
    const MathBlockSlot* missing_input = csharp2cuda_temp_36;
#line 2137 "WindowModule.cs"
    MathBlockSlot* csharp2cuda_temp_37;
#line 2137 "WindowModule.cs"
    if (sibling)
    {
#line 2137 "WindowModule.cs"
        csharp2cuda_temp_37 = ((MathBlockSlot*)(nullptr));
    }
    else
    {
#line 2137 "WindowModule.cs"
        int csharp2cuda_temp_38;
#line 2137 "WindowModule.cs"
        if (masked)
        {
#line 2137 "WindowModule.cs"
            csharp2cuda_temp_38 = csharp2cuda_i32_add(arity, 3);
        }
        else
        {
#line 2137 "WindowModule.cs"
            csharp2cuda_temp_38 = csharp2cuda_i32_add(arity, 1);
        }
#line 2137 "WindowModule.cs"
        csharp2cuda_temp_37 = (inputs)[csharp2cuda_temp_38];
    }
#line 2137 "WindowModule.cs"
    const MathBlockSlot* fill_input = csharp2cuda_temp_37;
#line 2138 "WindowModule.cs"
    int count = (first)->count;
#line 2139 "WindowModule.cs"
    int width = 0;
#line 2140 "WindowModule.cs"
#line 2140 "WindowModule.cs"
    bool csharp2cuda_temp_39;
#line 2140 "WindowModule.cs"
    if (((((void*)(second))) != (((void*)(nullptr)))))
    {
#line 2140 "WindowModule.cs"
        int csharp2cuda_temp_40 = (second)->count;
#line 2140 "WindowModule.cs"
        csharp2cuda_temp_39 = ((csharp2cuda_temp_40) != (count));
    }
    else
    {
#line 2140 "WindowModule.cs"
        csharp2cuda_temp_39 = false;
    }
#line 2140 "WindowModule.cs"
    bool csharp2cuda_temp_41;
#line 2140 "WindowModule.cs"
    if (!(csharp2cuda_temp_39))
    {
#line 2140 "WindowModule.cs"
        bool csharp2cuda_temp_42;
#line 2140 "WindowModule.cs"
        if (((((void*)(presence))) != (((void*)(nullptr)))))
        {
#line 2140 "WindowModule.cs"
            int csharp2cuda_temp_43 = (presence)->count;
#line 2140 "WindowModule.cs"
            csharp2cuda_temp_42 = ((csharp2cuda_temp_43) != (count));
        }
        else
        {
#line 2140 "WindowModule.cs"
            csharp2cuda_temp_42 = false;
        }
#line 2140 "WindowModule.cs"
        csharp2cuda_temp_41 = csharp2cuda_temp_42;
    }
    else
    {
#line 2140 "WindowModule.cs"
        csharp2cuda_temp_41 = true;
    }
    if (csharp2cuda_temp_41)
    {
#line 2141 "WindowModule.cs"
#line 2141 "WindowModule.cs"
        bool* csharp2cuda_temp_44 = &(valid);
        (*(csharp2cuda_temp_44) = false);
    }
#line 2142 "WindowModule.cs"
#line 2142 "WindowModule.cs"
    float csharp2cuda_temp_45 = (width_input)->scalar_value;
#line 2142 "WindowModule.cs"
    int* csharp2cuda_temp_46 = &(width);
#line 2142 "WindowModule.cs"
    bool csharp2cuda_temp_47 = mathblocks_sequence_positive_integer(csharp2cuda_temp_45, csharp2cuda_temp_46);
#line 2142 "WindowModule.cs"
    bool csharp2cuda_temp_48;
#line 2142 "WindowModule.cs"
    if (!((!(csharp2cuda_temp_47))))
    {
#line 2142 "WindowModule.cs"
        csharp2cuda_temp_48 = ((width) > (count));
    }
    else
    {
#line 2142 "WindowModule.cs"
        csharp2cuda_temp_48 = true;
    }
    if (csharp2cuda_temp_48)
    {
#line 2143 "WindowModule.cs"
#line 2143 "WindowModule.cs"
        bool* csharp2cuda_temp_49 = &(valid);
        (*(csharp2cuda_temp_49) = false);
    }
#line 2144 "WindowModule.cs"
    float csharp2cuda_temp_50;
#line 2144 "WindowModule.cs"
    if (masked)
    {
#line 2144 "WindowModule.cs"
        csharp2cuda_temp_50 = (missing_input)->scalar_value;
    }
    else
    {
#line 2144 "WindowModule.cs"
        csharp2cuda_temp_50 = 0.0f;
    }
#line 2144 "WindowModule.cs"
    float missing_value = csharp2cuda_temp_50;
#line 2145 "WindowModule.cs"
#line 2145 "WindowModule.cs"
    bool csharp2cuda_temp_51;
#line 2145 "WindowModule.cs"
    if (masked)
    {
#line 2145 "WindowModule.cs"
        bool csharp2cuda_temp_52;
#line 2145 "WindowModule.cs"
        if (!((!(((missing_value) >= (0.0f))))))
        {
#line 2145 "WindowModule.cs"
            csharp2cuda_temp_52 = (!(((missing_value) < (((float)(width))))));
        }
        else
        {
#line 2145 "WindowModule.cs"
            csharp2cuda_temp_52 = true;
        }
#line 2145 "WindowModule.cs"
        bool csharp2cuda_temp_53;
#line 2145 "WindowModule.cs"
        if (!(csharp2cuda_temp_52))
        {
#line 2145 "WindowModule.cs"
            csharp2cuda_temp_53 = ((missing_value) != (truncf(missing_value)));
        }
        else
        {
#line 2145 "WindowModule.cs"
            csharp2cuda_temp_53 = true;
        }
#line 2145 "WindowModule.cs"
        csharp2cuda_temp_51 = csharp2cuda_temp_53;
    }
    else
    {
#line 2145 "WindowModule.cs"
        csharp2cuda_temp_51 = false;
    }
    if (csharp2cuda_temp_51)
    {
#line 2146 "WindowModule.cs"
#line 2146 "WindowModule.cs"
        bool* csharp2cuda_temp_54 = &(valid);
        (*(csharp2cuda_temp_54) = false);
    }
#line 2147 "WindowModule.cs"
#line 2147 "WindowModule.cs"
    bool csharp2cuda_temp_55 = mathblocks_result_fits(output, ((long long)(count)));
    if ((!(csharp2cuda_temp_55)))
    {
#line 2148 "WindowModule.cs"
#line 2148 "WindowModule.cs"
        bool* csharp2cuda_temp_56 = &(valid);
        (*(csharp2cuda_temp_56) = false);
    }
#line 2149 "WindowModule.cs"
    bool order = mathblocks_window_is_order(source);
#line 2150 "WindowModule.cs"
    bool terms = mathblocks_window_has_terms(source);
#line 2153 "WindowModule.cs"
    bool csharp2cuda_temp_57;
#line 2153 "WindowModule.cs"
    if (masked)
    {
#line 2153 "WindowModule.cs"
        bool csharp2cuda_temp_58;
#line 2153 "WindowModule.cs"
        if (!(((source) == (1))))
        {
#line 2153 "WindowModule.cs"
            csharp2cuda_temp_58 = ((source) == (27));
        }
        else
        {
#line 2153 "WindowModule.cs"
            csharp2cuda_temp_58 = true;
        }
#line 2153 "WindowModule.cs"
        csharp2cuda_temp_57 = csharp2cuda_temp_58;
    }
    else
    {
#line 2153 "WindowModule.cs"
        csharp2cuda_temp_57 = false;
    }
#line 2153 "WindowModule.cs"
    bool walks = csharp2cuda_temp_57;
#line 2154 "WindowModule.cs"
    long long required = ((long long)(0));
#line 2155 "WindowModule.cs"
    if (valid)
    {
#line 2156 "WindowModule.cs"
#line 2156 "WindowModule.cs"
        long long* csharp2cuda_temp_59 = &(required);
#line 2156 "WindowModule.cs"
        long long csharp2cuda_temp_60;
#line 2156 "WindowModule.cs"
        if (order)
        {
#line 2156 "WindowModule.cs"
            csharp2cuda_temp_60 = mathblocks_window_order_scratch_count(width, blockDim.x);
        }
        else
        {
#line 2158 "WindowModule.cs"
            long long csharp2cuda_temp_61;
#line 2158 "WindowModule.cs"
            if (terms)
            {
#line 2158 "WindowModule.cs"
                csharp2cuda_temp_61 = ((long long)(width));
            }
            else
            {
#line 2160 "WindowModule.cs"
                long long csharp2cuda_temp_62;
#line 2160 "WindowModule.cs"
                if (masked)
                {
#line 2160 "WindowModule.cs"
                    csharp2cuda_temp_62 = mathblocks_window_masked_scratch_count(masked_index, width);
                }
                else
                {
#line 2160 "WindowModule.cs"
                    csharp2cuda_temp_62 = mathblocks_window_scratch_count(source, width);
                }
#line 2158 "WindowModule.cs"
                csharp2cuda_temp_61 = csharp2cuda_temp_62;
            }
#line 2156 "WindowModule.cs"
            csharp2cuda_temp_60 = csharp2cuda_temp_61;
        }
        (*(csharp2cuda_temp_59) = csharp2cuda_temp_60);
    }
#line 2163 "WindowModule.cs"
    long long csharp2cuda_temp_63;
#line 2163 "WindowModule.cs"
    if (((scratch_capacity) < (0)))
    {
#line 2163 "WindowModule.cs"
        csharp2cuda_temp_63 = required;
    }
    else
    {
#line 2163 "WindowModule.cs"
        csharp2cuda_temp_63 = ((long long)(scratch_capacity));
    }
#line 2163 "WindowModule.cs"
    long long capacity = csharp2cuda_temp_63;
#line 2164 "WindowModule.cs"
#line 2164 "WindowModule.cs"
    bool csharp2cuda_temp_64;
#line 2164 "WindowModule.cs"
    if (!(((required) > (capacity))))
    {
#line 2164 "WindowModule.cs"
        bool csharp2cuda_temp_65;
#line 2164 "WindowModule.cs"
        if (((required) > (((long long)(0)))))
        {
#line 2164 "WindowModule.cs"
            unsigned long long csharp2cuda_temp_66 = (output)->scratch_pointer;
#line 2164 "WindowModule.cs"
            csharp2cuda_temp_65 = ((csharp2cuda_temp_66) == (((unsigned long long)(0))));
        }
        else
        {
#line 2164 "WindowModule.cs"
            csharp2cuda_temp_65 = false;
        }
#line 2164 "WindowModule.cs"
        csharp2cuda_temp_64 = csharp2cuda_temp_65;
    }
    else
    {
#line 2164 "WindowModule.cs"
        csharp2cuda_temp_64 = true;
    }
    if (csharp2cuda_temp_64)
    {
#line 2165 "WindowModule.cs"
#line 2165 "WindowModule.cs"
        bool* csharp2cuda_temp_67 = &(valid);
        (*(csharp2cuda_temp_67) = false);
    }
#line 2166 "WindowModule.cs"
    if (((phase) != (2)))
    {
#line 2167 "WindowModule.cs"
        mathblocks_window_publish(output, valid, count, thread);
    }
#line 2168 "WindowModule.cs"
#line 2168 "WindowModule.cs"
    bool csharp2cuda_temp_68;
#line 2168 "WindowModule.cs"
    if (!((!(valid))))
    {
#line 2168 "WindowModule.cs"
        csharp2cuda_temp_68 = ((phase) == (1));
    }
    else
    {
#line 2168 "WindowModule.cs"
        csharp2cuda_temp_68 = true;
    }
    if (csharp2cuda_temp_68)
    {
#line 2169 "WindowModule.cs"
        return;
    }
#line 2172 "WindowModule.cs"
    if (((phase) == (0)))
    {
#line 2173 "WindowModule.cs"
        __syncthreads();
    }
#line 2175 "WindowModule.cs"
    int missing = csharp2cuda_f64_to_i32(missing_value);
#line 2176 "WindowModule.cs"
    float csharp2cuda_temp_69;
#line 2176 "WindowModule.cs"
    if (sibling)
    {
#line 2176 "WindowModule.cs"
        csharp2cuda_temp_69 = 0.0f;
    }
    else
    {
#line 2176 "WindowModule.cs"
        csharp2cuda_temp_69 = (fill_input)->scalar_value;
    }
#line 2176 "WindowModule.cs"
    float fill = csharp2cuda_temp_69;
#line 2177 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_70 = (first)->data_pointer;
#line 2177 "WindowModule.cs"
    float* a = ((float*)(csharp2cuda_temp_70));
#line 2178 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_71 = (first)->data_pointer;
#line 2178 "WindowModule.cs"
    int* flags = ((int*)(csharp2cuda_temp_71));
#line 2179 "WindowModule.cs"
    float* csharp2cuda_temp_72;
#line 2179 "WindowModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
    {
#line 2179 "WindowModule.cs"
        csharp2cuda_temp_72 = ((float*)(nullptr));
    }
    else
    {
#line 2179 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_73 = (second)->data_pointer;
#line 2179 "WindowModule.cs"
        csharp2cuda_temp_72 = ((float*)(csharp2cuda_temp_73));
    }
#line 2179 "WindowModule.cs"
    float* b = csharp2cuda_temp_72;
#line 2180 "WindowModule.cs"
    int* csharp2cuda_temp_74;
#line 2180 "WindowModule.cs"
    if (((((void*)(presence))) == (((void*)(nullptr)))))
    {
#line 2180 "WindowModule.cs"
        csharp2cuda_temp_74 = ((int*)(nullptr));
    }
    else
    {
#line 2180 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_75 = (presence)->data_pointer;
#line 2180 "WindowModule.cs"
        csharp2cuda_temp_74 = ((int*)(csharp2cuda_temp_75));
    }
#line 2180 "WindowModule.cs"
    int* present = csharp2cuda_temp_74;
#line 2181 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_76 = (output)->data_pointer;
#line 2181 "WindowModule.cs"
    float* result = ((float*)(csharp2cuda_temp_76));
#line 2182 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_77 = (output)->data_pointer;
#line 2182 "WindowModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_77));
#line 2183 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_78 = (output)->scratch_pointer;
#line 2183 "WindowModule.cs"
    float* scratch = csharp2cuda_pointer_add(((float*)(csharp2cuda_temp_78)), csharp2cuda_i32_mul(thread, csharp2cuda_i32_from_bits(capacity)));
#line 2185 "WindowModule.cs"
    unsigned long long csharp2cuda_temp_79 = (output)->scratch_pointer;
#line 2185 "WindowModule.cs"
    float* strided_scratch = csharp2cuda_pointer_add(((float*)(csharp2cuda_temp_79)), thread);
#line 2186 "WindowModule.cs"
    int scratch_stride = threads;
#line 2187 "WindowModule.cs"
    int csharp2cuda_temp_80;
#line 2187 "WindowModule.cs"
    if (masked)
    {
#line 2187 "WindowModule.cs"
        csharp2cuda_temp_80 = csharp2cuda_i32_from_bits(mathblocks_window_scratch_count(source, width));
    }
    else
    {
#line 2187 "WindowModule.cs"
        csharp2cuda_temp_80 = 0;
    }
#line 2187 "WindowModule.cs"
    int base_count = csharp2cuda_temp_80;
#line 2188 "WindowModule.cs"
    int csharp2cuda_temp_81;
#line 2188 "WindowModule.cs"
    if (((source) == (25)))
    {
#line 2188 "WindowModule.cs"
        csharp2cuda_temp_81 = 0;
    }
    else
    {
#line 2188 "WindowModule.cs"
        csharp2cuda_temp_81 = series;
    }
#line 2188 "WindowModule.cs"
    int float_series = csharp2cuda_temp_81;
#line 2189 "WindowModule.cs"
    float* gathered_first = csharp2cuda_pointer_add(scratch, base_count);
#line 2190 "WindowModule.cs"
    float* gathered_second = csharp2cuda_pointer_add(gathered_first, width);
#line 2191 "WindowModule.cs"
    int* offsets = ((int*)(csharp2cuda_pointer_add(gathered_first, csharp2cuda_i32_mul(float_series, width))));
#line 2192 "WindowModule.cs"
    int* gathered_flags = csharp2cuda_pointer_add(offsets, width);
#line 2193 "WindowModule.cs"
    bool csharp2cuda_temp_82;
#line 2193 "WindowModule.cs"
    if (!(((source) == (49))))
    {
#line 2193 "WindowModule.cs"
        csharp2cuda_temp_82 = ((source) == (50));
    }
    else
    {
#line 2193 "WindowModule.cs"
        csharp2cuda_temp_82 = true;
    }
#line 2193 "WindowModule.cs"
    int csharp2cuda_temp_83;
#line 2193 "WindowModule.cs"
    if (csharp2cuda_temp_82)
    {
#line 2193 "WindowModule.cs"
        csharp2cuda_temp_83 = 1;
    }
    else
    {
#line 2193 "WindowModule.cs"
        csharp2cuda_temp_83 = 0;
    }
#line 2193 "WindowModule.cs"
    int maps_index = csharp2cuda_temp_83;
#line 2194 "WindowModule.cs"
#line 2194 "WindowModule.cs"
    bool csharp2cuda_temp_84;
#line 2194 "WindowModule.cs"
    if (masked)
    {
#line 2194 "WindowModule.cs"
        bool csharp2cuda_temp_85;
#line 2194 "WindowModule.cs"
        if (!(((source) == (42))))
        {
#line 2194 "WindowModule.cs"
            csharp2cuda_temp_85 = ((source) == (43));
        }
        else
        {
#line 2194 "WindowModule.cs"
            csharp2cuda_temp_85 = true;
        }
#line 2194 "WindowModule.cs"
        bool csharp2cuda_temp_86;
#line 2194 "WindowModule.cs"
        if (!(csharp2cuda_temp_85))
        {
#line 2194 "WindowModule.cs"
            csharp2cuda_temp_86 = ((source) == (49));
        }
        else
        {
#line 2194 "WindowModule.cs"
            csharp2cuda_temp_86 = true;
        }
#line 2194 "WindowModule.cs"
        bool csharp2cuda_temp_87;
#line 2194 "WindowModule.cs"
        if (!(csharp2cuda_temp_86))
        {
#line 2194 "WindowModule.cs"
            csharp2cuda_temp_87 = ((source) == (50));
        }
        else
        {
#line 2194 "WindowModule.cs"
            csharp2cuda_temp_87 = true;
        }
#line 2194 "WindowModule.cs"
        csharp2cuda_temp_84 = csharp2cuda_temp_87;
    }
    else
    {
#line 2194 "WindowModule.cs"
        csharp2cuda_temp_84 = false;
    }
    if (csharp2cuda_temp_84)
#line 2195 "WindowModule.cs"
    {
#line 2196 "WindowModule.cs"
        int chunk = csharp2cuda_i32_div(csharp2cuda_i32_sub(csharp2cuda_i32_add(count, threads), 1), threads);
#line 2197 "WindowModule.cs"
        int begin = csharp2cuda_i32_mul(thread, chunk);
#line 2198 "WindowModule.cs"
        int stop = csharp2cuda_i32_add(begin, chunk);
#line 2199 "WindowModule.cs"
        if (((stop) > (count)))
        {
#line 2200 "WindowModule.cs"
#line 2200 "WindowModule.cs"
            int* csharp2cuda_temp_88 = &(stop);
            (*(csharp2cuda_temp_88) = count);
        }
#line 2201 "WindowModule.cs"
        if (((begin) < (stop)))
        {
#line 2202 "WindowModule.cs"
#line 2207 "WindowModule.cs"
            bool csharp2cuda_temp_89;
#line 2207 "WindowModule.cs"
            if (!(((source) == (43))))
            {
#line 2207 "WindowModule.cs"
                csharp2cuda_temp_89 = ((source) == (49));
            }
            else
            {
#line 2207 "WindowModule.cs"
                csharp2cuda_temp_89 = true;
            }
#line 2208 "WindowModule.cs"
            bool csharp2cuda_temp_90;
#line 2208 "WindowModule.cs"
            if (!(((source) == (49))))
            {
#line 2208 "WindowModule.cs"
                csharp2cuda_temp_90 = ((source) == (50));
            }
            else
            {
#line 2208 "WindowModule.cs"
                csharp2cuda_temp_90 = true;
            }
#line 2215 "WindowModule.cs"
            unsigned long long csharp2cuda_temp_91 = (output)->data_pointer;
            cs2cuda_Supprocom_MathBlocks_MathBlockMaskedExtreme_Rows_cace072bef961918(a, present, width, missing, csharp2cuda_temp_89, csharp2cuda_temp_90, begin, stop, offsets, fill, sibling, result, ((int*)(csharp2cuda_temp_91)));
        }
#line 2216 "WindowModule.cs"
        if (((begin) < (stop)))
        {
#line 2217 "WindowModule.cs"
            mathblocks_window_clear_owned(a, begin, stop, output);
        }
#line 2218 "WindowModule.cs"
        return;
    }
#line 2220 "WindowModule.cs"
    if (order)
#line 2221 "WindowModule.cs"
    {
#line 2222 "WindowModule.cs"
        int lanes = blockDim.x;
#line 2223 "WindowModule.cs"
        int block = csharp2cuda_i32_div(thread, lanes);
#line 2224 "WindowModule.cs"
#line 2229 "WindowModule.cs"
        float csharp2cuda_temp_92;
#line 2229 "WindowModule.cs"
        if (((source) == (48)))
        {
#line 2229 "WindowModule.cs"
            csharp2cuda_temp_92 = (first_parameter)->scalar_value;
        }
        else
        {
#line 2229 "WindowModule.cs"
            csharp2cuda_temp_92 = 0.5f;
        }
#line 2234 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_93 = (output)->scratch_pointer;
#line 2235 "WindowModule.cs"
        int csharp2cuda_temp_94 = csharp2cuda_i32_rem(thread, lanes);
#line 2238 "WindowModule.cs"
        int csharp2cuda_temp_95 = csharp2cuda_i32_div(threads, lanes);
        mathblocks_window_order_rows(source, a, count, width, csharp2cuda_temp_92, fill, sibling, result, boolean_result, csharp2cuda_pointer_add(((unsigned char*)(csharp2cuda_temp_93)), csharp2cuda_i32_from_bits(csharp2cuda_i64_mul(csharp2cuda_i64_mul(csharp2cuda_i64_mul(((long long)(block)), ((long long)(lanes))), capacity), ((long long)(4))))), csharp2cuda_temp_94, lanes, block, csharp2cuda_temp_95, false, present, missing, output);
#line 2243 "WindowModule.cs"
        return;
    }
#line 2245 "WindowModule.cs"
#line 2245 "WindowModule.cs"
    bool csharp2cuda_temp_96;
#line 2245 "WindowModule.cs"
    if ((!(masked)))
    {
#line 2245 "WindowModule.cs"
        bool csharp2cuda_temp_97;
#line 2245 "WindowModule.cs"
        if (!(((source) == (4))))
        {
#line 2245 "WindowModule.cs"
            csharp2cuda_temp_97 = ((source) == (30));
        }
        else
        {
#line 2245 "WindowModule.cs"
            csharp2cuda_temp_97 = true;
        }
#line 2245 "WindowModule.cs"
        csharp2cuda_temp_96 = csharp2cuda_temp_97;
    }
    else
    {
#line 2245 "WindowModule.cs"
        csharp2cuda_temp_96 = false;
    }
    if (csharp2cuda_temp_96)
#line 2246 "WindowModule.cs"
    {
#line 2247 "WindowModule.cs"
#line 2253 "WindowModule.cs"
        float csharp2cuda_temp_98;
#line 2253 "WindowModule.cs"
        if (((source) == (30)))
        {
#line 2253 "WindowModule.cs"
            csharp2cuda_temp_98 = (first_parameter)->scalar_value;
        }
        else
        {
#line 2253 "WindowModule.cs"
            csharp2cuda_temp_98 = 0.0f;
        }
#line 2258 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_99 = (output)->scratch_pointer;
#line 2258 "WindowModule.cs"
        int csharp2cuda_temp_100 = csharp2cuda_i32_rem(thread, blockDim.x);
        mathblocks_window_pair_count_rows(source, a, b, count, width, csharp2cuda_temp_98, fill, sibling, result, boolean_result, csharp2cuda_pointer_add(((float*)(csharp2cuda_temp_99)), csharp2cuda_i32_mul(csharp2cuda_i32_sub(thread, csharp2cuda_temp_100), csharp2cuda_i32_from_bits(capacity))), thread, threads, output);
#line 2262 "WindowModule.cs"
        return;
    }
#line 2264 "WindowModule.cs"
    if (terms)
#line 2265 "WindowModule.cs"
    {
#line 2266 "WindowModule.cs"
#line 2273 "WindowModule.cs"
        float csharp2cuda_temp_101;
#line 2273 "WindowModule.cs"
        if (((((void*)(first_parameter))) == (((void*)(nullptr)))))
        {
#line 2273 "WindowModule.cs"
            csharp2cuda_temp_101 = 0.0f;
        }
        else
        {
#line 2273 "WindowModule.cs"
            csharp2cuda_temp_101 = (first_parameter)->scalar_value;
        }
#line 2276 "WindowModule.cs"
        unsigned long long csharp2cuda_temp_102 = (output)->scratch_pointer;
        mathblocks_window_term_rows(source, a, present, count, width, missing, csharp2cuda_temp_101, thread, threads, ((float*)(csharp2cuda_temp_102)), csharp2cuda_i32_from_bits(capacity), fill, sibling, result, boolean_result, output);
#line 2283 "WindowModule.cs"
        return;
    }
#line 2285 "WindowModule.cs"
#line 2285 "WindowModule.cs"
    bool csharp2cuda_temp_103;
#line 2285 "WindowModule.cs"
    if ((!(masked)))
    {
#line 2285 "WindowModule.cs"
        csharp2cuda_temp_103 = ((source) == (2));
    }
    else
    {
#line 2285 "WindowModule.cs"
        csharp2cuda_temp_103 = false;
    }
    if (csharp2cuda_temp_103)
#line 2286 "WindowModule.cs"
    {
#line 2288 "WindowModule.cs"
        long long share = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(count)), ((long long)(threads))), ((long long)(1))), ((long long)(threads)));
#line 2289 "WindowModule.cs"
        long long begin = csharp2cuda_i64_mul(((long long)(thread)), share);
#line 2290 "WindowModule.cs"
        if (((begin) >= (((long long)(count)))))
        {
#line 2291 "WindowModule.cs"
            return;
        }
#line 2292 "WindowModule.cs"
        long long csharp2cuda_temp_104;
#line 2292 "WindowModule.cs"
        if (((csharp2cuda_i64_sub(((long long)(count)), begin)) < (share)))
        {
#line 2292 "WindowModule.cs"
            csharp2cuda_temp_104 = ((long long)(count));
        }
        else
        {
#line 2292 "WindowModule.cs"
            csharp2cuda_temp_104 = csharp2cuda_i64_add(begin, share);
        }
#line 2292 "WindowModule.cs"
        long long stop = csharp2cuda_temp_104;
#line 2293 "WindowModule.cs"
        mathblocks_window_distance_rows(a, b, width, csharp2cuda_i32_from_bits(begin), csharp2cuda_i32_from_bits(stop), fill, sibling, result, boolean_result, ((unsigned int*)(scratch)));
#line 2295 "WindowModule.cs"
        mathblocks_window_clear_owned(a, csharp2cuda_i32_from_bits(begin), csharp2cuda_i32_from_bits(stop), output);
#line 2296 "WindowModule.cs"
        mathblocks_window_clear_owned(b, csharp2cuda_i32_from_bits(begin), csharp2cuda_i32_from_bits(stop), output);
#line 2297 "WindowModule.cs"
        return;
    }
#line 2299 "WindowModule.cs"
#line 2299 "WindowModule.cs"
    bool csharp2cuda_temp_105;
#line 2299 "WindowModule.cs"
    if ((!(masked)))
    {
#line 2299 "WindowModule.cs"
        bool csharp2cuda_temp_106;
#line 2299 "WindowModule.cs"
        if (!(((source) == (21))))
        {
#line 2299 "WindowModule.cs"
            csharp2cuda_temp_106 = ((source) == (15));
        }
        else
        {
#line 2299 "WindowModule.cs"
            csharp2cuda_temp_106 = true;
        }
#line 2299 "WindowModule.cs"
        bool csharp2cuda_temp_107;
#line 2299 "WindowModule.cs"
        if (!(csharp2cuda_temp_106))
        {
#line 2299 "WindowModule.cs"
            csharp2cuda_temp_107 = ((source) >= (53));
        }
        else
        {
#line 2299 "WindowModule.cs"
            csharp2cuda_temp_107 = true;
        }
#line 2299 "WindowModule.cs"
        csharp2cuda_temp_105 = csharp2cuda_temp_107;
    }
    else
    {
#line 2299 "WindowModule.cs"
        csharp2cuda_temp_105 = false;
    }
    if (csharp2cuda_temp_105)
#line 2300 "WindowModule.cs"
    {
#line 2302 "WindowModule.cs"
        long long rows_per_thread = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(count)), ((long long)(threads))), ((long long)(1))), ((long long)(threads)));
#line 2303 "WindowModule.cs"
        long long first_row = csharp2cuda_i64_mul(((long long)(thread)), rows_per_thread);
#line 2304 "WindowModule.cs"
        if (((first_row) >= (((long long)(count)))))
        {
#line 2305 "WindowModule.cs"
            return;
        }
#line 2306 "WindowModule.cs"
        long long csharp2cuda_temp_108;
#line 2306 "WindowModule.cs"
        if (((csharp2cuda_i64_sub(((long long)(count)), first_row)) < (rows_per_thread)))
        {
#line 2306 "WindowModule.cs"
            csharp2cuda_temp_108 = ((long long)(count));
        }
        else
        {
#line 2306 "WindowModule.cs"
            csharp2cuda_temp_108 = csharp2cuda_i64_add(first_row, rows_per_thread);
        }
#line 2306 "WindowModule.cs"
        long long last_row = csharp2cuda_temp_108;
#line 2307 "WindowModule.cs"
        if (((source) == (21)))
#line 2308 "WindowModule.cs"
        {
#line 2309 "WindowModule.cs"
            mathblocks_window_spearman_rows(a, b, width, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), fill, sibling, result, boolean_result, strided_scratch, scratch_stride);
#line 2321 "WindowModule.cs"
            mathblocks_window_clear_owned(b, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), output);
        }
        else
        {
#line 2323 "WindowModule.cs"
            if (((source) == (15)))
#line 2324 "WindowModule.cs"
            {
#line 2325 "WindowModule.cs"
                mathblocks_window_pseudomedian_rows(a, width, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), fill, sibling, result, boolean_result, scratch);
            }
            else
#line 2337 "WindowModule.cs"
            {
#line 2338 "WindowModule.cs"
                mathblocks_window_accurate_rows(source, a, width, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), fill, sibling, result, boolean_result, ((long long*)(scratch)));
            }
        }
#line 2350 "WindowModule.cs"
        mathblocks_window_clear_owned(a, csharp2cuda_i32_from_bits(first_row), csharp2cuda_i32_from_bits(last_row), output);
#line 2351 "WindowModule.cs"
        return;
    }
#line 2353 "WindowModule.cs"
    bool finite = true;
#line 2354 "WindowModule.cs"
    {
#line 2354 "WindowModule.cs"
        int end = thread;
        while (true)
        {
            if (!(((end) < (count))))
                break;
#line 2355 "WindowModule.cs"
            {
#line 2356 "WindowModule.cs"
                bool row_valid = false;
#line 2357 "WindowModule.cs"
                float value = 0.0f;
#line 2358 "WindowModule.cs"
                if (((end) >= (csharp2cuda_i32_sub(width, 1))))
#line 2359 "WindowModule.cs"
                {
#line 2360 "WindowModule.cs"
                    int start = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
#line 2361 "WindowModule.cs"
                    int window_count = width;
#line 2362 "WindowModule.cs"
                    int rows = width;
#line 2363 "WindowModule.cs"
                    if (walks)
#line 2364 "WindowModule.cs"
                    {
#line 2365 "WindowModule.cs"
#line 2365 "WindowModule.cs"
                        int* csharp2cuda_temp_111 = &(rows);
                        (*(csharp2cuda_temp_111) = 0);
#line 2366 "WindowModule.cs"
                        {
#line 2366 "WindowModule.cs"
                            int index = start;
                            while (true)
                            {
                                if (!(((index) <= (end))))
                                    break;
#line 2367 "WindowModule.cs"
#line 2367 "WindowModule.cs"
                                int* csharp2cuda_temp_113 = &(rows);
#line 2367 "WindowModule.cs"
                                int csharp2cuda_temp_114 = *(csharp2cuda_temp_113);
#line 2367 "WindowModule.cs"
                                int csharp2cuda_temp_115 = (present)[index];
#line 2367 "WindowModule.cs"
                                int csharp2cuda_temp_116;
#line 2367 "WindowModule.cs"
                                if (((csharp2cuda_temp_115) != (0)))
                                {
#line 2367 "WindowModule.cs"
                                    csharp2cuda_temp_116 = 1;
                                }
                                else
                                {
#line 2367 "WindowModule.cs"
                                    csharp2cuda_temp_116 = 0;
                                }
                                (*(csharp2cuda_temp_113) = csharp2cuda_i32_add(csharp2cuda_temp_114, csharp2cuda_temp_116));
#line 2366 "WindowModule.cs"
                                int* csharp2cuda_temp_112 = &(index);
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_112));
                            }
                        }
#line 2368 "WindowModule.cs"
#line 2368 "WindowModule.cs"
                        int csharp2cuda_temp_117 = (present)[end];
#line 2368 "WindowModule.cs"
                        bool csharp2cuda_temp_118;
#line 2368 "WindowModule.cs"
                        if (!(((csharp2cuda_temp_117) == (0))))
                        {
#line 2368 "WindowModule.cs"
                            csharp2cuda_temp_118 = ((csharp2cuda_i32_sub(width, rows)) > (missing));
                        }
                        else
                        {
#line 2368 "WindowModule.cs"
                            csharp2cuda_temp_118 = true;
                        }
                        if (csharp2cuda_temp_118)
                        {
#line 2369 "WindowModule.cs"
#line 2369 "WindowModule.cs"
                            int* csharp2cuda_temp_119 = &(window_count);
                            (*(csharp2cuda_temp_119) = csharp2cuda_i32_neg(1));
                        }
                    }
                    else
                    {
#line 2371 "WindowModule.cs"
                        if (masked)
#line 2372 "WindowModule.cs"
                        {
#line 2373 "WindowModule.cs"
#line 2373 "WindowModule.cs"
                            int* csharp2cuda_temp_120 = &(window_count);
#line 2373 "WindowModule.cs"
                            int csharp2cuda_temp_121 = cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_Row_a013e119fec906fb(present, end, width, missing, offsets);
                            (*(csharp2cuda_temp_120) = csharp2cuda_temp_121);
#line 2374 "WindowModule.cs"
#line 2374 "WindowModule.cs"
                            int* csharp2cuda_temp_122 = &(rows);
                            (*(csharp2cuda_temp_122) = window_count);
                        }
                    }
#line 2376 "WindowModule.cs"
                    if (((window_count) >= (0)))
#line 2377 "WindowModule.cs"
                    {
#line 2378 "WindowModule.cs"
                        float* window_a = csharp2cuda_pointer_add(a, start);
#line 2379 "WindowModule.cs"
                        float* csharp2cuda_temp_123;
#line 2379 "WindowModule.cs"
                        if (((((void*)(b))) == (((void*)(nullptr)))))
                        {
#line 2379 "WindowModule.cs"
                            csharp2cuda_temp_123 = a;
                        }
                        else
                        {
#line 2379 "WindowModule.cs"
                            csharp2cuda_temp_123 = csharp2cuda_pointer_add(b, start);
                        }
#line 2379 "WindowModule.cs"
                        float* window_b = csharp2cuda_temp_123;
#line 2380 "WindowModule.cs"
                        int* window_flags = csharp2cuda_pointer_add(flags, start);
#line 2381 "WindowModule.cs"
#line 2381 "WindowModule.cs"
                        bool csharp2cuda_temp_124;
#line 2381 "WindowModule.cs"
                        if (masked)
                        {
#line 2381 "WindowModule.cs"
                            csharp2cuda_temp_124 = (!(walks));
                        }
                        else
                        {
#line 2381 "WindowModule.cs"
                            csharp2cuda_temp_124 = false;
                        }
                        if (csharp2cuda_temp_124)
#line 2382 "WindowModule.cs"
                        {
#line 2383 "WindowModule.cs"
                            if (((source) == (25)))
#line 2384 "WindowModule.cs"
                            {
#line 2385 "WindowModule.cs"
#line 2385 "WindowModule.cs"
                                unsigned long long csharp2cuda_temp_125 = (first)->data_pointer;
                                cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_GatherFlags_65ed1edc65eb1945(((int*)(csharp2cuda_temp_125)), start, offsets, window_count, gathered_flags);
#line 2386 "WindowModule.cs"
#line 2386 "WindowModule.cs"
                                int** csharp2cuda_temp_126 = &(window_flags);
                                (*(csharp2cuda_temp_126) = ((int*)(gathered_flags)));
                            }
                            else
#line 2389 "WindowModule.cs"
                            {
#line 2390 "WindowModule.cs"
                                cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_GatherValues_2a8392fabd147ae0(a, start, offsets, window_count, gathered_first);
#line 2391 "WindowModule.cs"
#line 2391 "WindowModule.cs"
                                float** csharp2cuda_temp_127 = &(window_a);
                                (*(csharp2cuda_temp_127) = gathered_first);
#line 2392 "WindowModule.cs"
                                if (((series) > (1)))
#line 2393 "WindowModule.cs"
                                {
#line 2394 "WindowModule.cs"
                                    cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_GatherValues_2a8392fabd147ae0(b, start, offsets, window_count, gathered_second);
#line 2395 "WindowModule.cs"
#line 2395 "WindowModule.cs"
                                    float** csharp2cuda_temp_128 = &(window_b);
                                    (*(csharp2cuda_temp_128) = gathered_second);
                                }
                            }
                        }
#line 2399 "WindowModule.cs"
#line 2399 "WindowModule.cs"
                        bool* csharp2cuda_temp_129 = &(row_valid);
#line 2405 "WindowModule.cs"
                        int* csharp2cuda_temp_130;
#line 2405 "WindowModule.cs"
                        if (walks)
                        {
#line 2405 "WindowModule.cs"
                            csharp2cuda_temp_130 = csharp2cuda_pointer_add(present, start);
                        }
                        else
                        {
#line 2405 "WindowModule.cs"
                            csharp2cuda_temp_130 = ((int*)(nullptr));
                        }
#line 2410 "WindowModule.cs"
                        float* csharp2cuda_temp_131 = &(value);
#line 2399 "WindowModule.cs"
                        bool csharp2cuda_temp_132 = mathblocks_window_value(source, window_a, window_b, window_flags, window_count, csharp2cuda_temp_130, rows, first_parameter, second_parameter, scratch, csharp2cuda_temp_131);
                        (*(csharp2cuda_temp_129) = csharp2cuda_temp_132);
#line 2411 "WindowModule.cs"
#line 2411 "WindowModule.cs"
                        bool csharp2cuda_temp_133;
#line 2411 "WindowModule.cs"
                        if (masked)
                        {
#line 2411 "WindowModule.cs"
                            csharp2cuda_temp_133 = row_valid;
                        }
                        else
                        {
#line 2411 "WindowModule.cs"
                            csharp2cuda_temp_133 = false;
                        }
                        if (csharp2cuda_temp_133)
                        {
#line 2412 "WindowModule.cs"
#line 2412 "WindowModule.cs"
                            float* csharp2cuda_temp_134 = &(value);
#line 2412 "WindowModule.cs"
                            float csharp2cuda_temp_135 = cs2cuda_Supprocom_MathBlocks_MathBlockMaskedGather_Result_890e983a7be64da4(maps_index, value, offsets, window_count);
                            (*(csharp2cuda_temp_134) = csharp2cuda_temp_135);
                        }
                    }
                }
#line 2416 "WindowModule.cs"
#line 2416 "WindowModule.cs"
                bool* csharp2cuda_temp_136 = &(finite);
#line 2416 "WindowModule.cs"
                bool csharp2cuda_temp_137;
#line 2416 "WindowModule.cs"
                if (finite)
                {
#line 2416 "WindowModule.cs"
                    bool csharp2cuda_temp_138;
#line 2416 "WindowModule.cs"
                    if (!(((source) == (25))))
                    {
#line 2416 "WindowModule.cs"
                        float csharp2cuda_temp_139 = (a)[end];
#line 2416 "WindowModule.cs"
                        csharp2cuda_temp_138 = isfinite(csharp2cuda_temp_139);
                    }
                    else
                    {
#line 2416 "WindowModule.cs"
                        csharp2cuda_temp_138 = true;
                    }
#line 2416 "WindowModule.cs"
                    csharp2cuda_temp_137 = csharp2cuda_temp_138;
                }
                else
                {
#line 2416 "WindowModule.cs"
                    csharp2cuda_temp_137 = false;
                }
#line 2416 "WindowModule.cs"
                bool csharp2cuda_temp_140;
#line 2416 "WindowModule.cs"
                if (csharp2cuda_temp_137)
                {
#line 2416 "WindowModule.cs"
                    bool csharp2cuda_temp_141;
#line 2416 "WindowModule.cs"
                    if (!(((((void*)(b))) == (((void*)(nullptr))))))
                    {
#line 2416 "WindowModule.cs"
                        float csharp2cuda_temp_142 = (b)[end];
#line 2416 "WindowModule.cs"
                        csharp2cuda_temp_141 = isfinite(csharp2cuda_temp_142);
                    }
                    else
                    {
#line 2416 "WindowModule.cs"
                        csharp2cuda_temp_141 = true;
                    }
#line 2416 "WindowModule.cs"
                    csharp2cuda_temp_140 = csharp2cuda_temp_141;
                }
                else
                {
#line 2416 "WindowModule.cs"
                    csharp2cuda_temp_140 = false;
                }
                (*(csharp2cuda_temp_136) = csharp2cuda_temp_140);
#line 2417 "WindowModule.cs"
                if (sibling)
                {
#line 2418 "WindowModule.cs"
#line 2418 "WindowModule.cs"
                    int* csharp2cuda_temp_143 = &((boolean_result)[end]);
                    (*(csharp2cuda_temp_143) = row_valid);
                }
                else
                {
#line 2420 "WindowModule.cs"
#line 2420 "WindowModule.cs"
                    float* csharp2cuda_temp_144 = &((result)[end]);
#line 2420 "WindowModule.cs"
                    float csharp2cuda_temp_145;
#line 2420 "WindowModule.cs"
                    if (row_valid)
                    {
#line 2420 "WindowModule.cs"
                        csharp2cuda_temp_145 = value;
                    }
                    else
                    {
#line 2420 "WindowModule.cs"
                        csharp2cuda_temp_145 = fill;
                    }
                    (*(csharp2cuda_temp_144) = csharp2cuda_temp_145);
                }
            }
#line 2354 "WindowModule.cs"
            int* csharp2cuda_temp_109 = &(end);
#line 2354 "WindowModule.cs"
            int csharp2cuda_temp_110 = *(csharp2cuda_temp_109);
            (*(csharp2cuda_temp_109) = csharp2cuda_i32_add(csharp2cuda_temp_110, threads));
        }
    }
#line 2422 "WindowModule.cs"
    if ((!(finite)))
    {
#line 2423 "WindowModule.cs"
        atomicExch(&((output)->valid), 0);
    }
}

#line 193 "WindowModule.cs"
__device__ long long mathblocks_window_scratch_count(int source, int width)
#line 195 "WindowModule.cs"
{
#line 196 "WindowModule.cs"
    long long count = ((long long)(width));
#line 197 "WindowModule.cs"
    switch (source)
    {
#line 199 "WindowModule.cs"
        case 2:
        case 21:
#line 201 "WindowModule.cs"
            return csharp2cuda_i64_mul(count, ((long long)(2)));
#line 202 "WindowModule.cs"
        case 4:
#line 203 "WindowModule.cs"
            return ((long long)(12));
#line 204 "WindowModule.cs"
        case 30:
#line 205 "WindowModule.cs"
            return ((long long)(4));
#line 206 "WindowModule.cs"
        case 22:
#line 207 "WindowModule.cs"
            return csharp2cuda_i64_mul(count, csharp2cuda_i64_sub(count, ((long long)(1))));
#line 208 "WindowModule.cs"
        case 15:
#line 209 "WindowModule.cs"
            return count;
#line 210 "WindowModule.cs"
        case 53:
        case 54:
#line 212 "WindowModule.cs"
            return ((long long)(118));
#line 213 "WindowModule.cs"
        case 55:
        case 56:
        case 57:
        case 58:
#line 217 "WindowModule.cs"
            return ((long long)(236));
#line 218 "WindowModule.cs"
        default:
#line 219 "WindowModule.cs"
            return ((long long)(0));
    }
}

#line 254 "WindowModule.cs"
__device__ float mathblocks_window_scratch_median(float* scratch, int count)
#line 256 "WindowModule.cs"
{
#line 257 "WindowModule.cs"
    float* sorted = mathblocks_stable_merge_sort(scratch, csharp2cuda_pointer_add(scratch, count), count, false);
#line 258 "WindowModule.cs"
    return mathblocks_statistics_sorted_quantile(sorted, count, 0.5f);
}

#line 168 "WindowModule.cs"
__device__ int mathblocks_window_series_count(int source)
#line 170 "WindowModule.cs"
{
#line 171 "WindowModule.cs"
    switch (source)
    {
#line 173 "WindowModule.cs"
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
#line 185 "WindowModule.cs"
            return 2;
#line 186 "WindowModule.cs"
        default:
#line 187 "WindowModule.cs"
            return 1;
    }
}

#line 135 "WindowModule.cs"
__device__ int mathblocks_window_source_arity(int source)
#line 137 "WindowModule.cs"
{
#line 138 "WindowModule.cs"
    switch (source)
    {
#line 140 "WindowModule.cs"
        case 34:
#line 141 "WindowModule.cs"
            return 3;
#line 142 "WindowModule.cs"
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
#line 162 "WindowModule.cs"
            return 2;
#line 163 "WindowModule.cs"
        default:
#line 164 "WindowModule.cs"
            return 1;
    }
}

#line 1791 "WindowModule.cs"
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
#line 1804 "WindowModule.cs"
{
#line 1805 "WindowModule.cs"
    float* x_ranks = ranks;
#line 1806 "WindowModule.cs"
    float* y_ranks = csharp2cuda_pointer_add(ranks, csharp2cuda_i32_mul(width, stride));
#line 1807 "WindowModule.cs"
    int begin = csharp2cuda_i32_sub(first_row, csharp2cuda_i32_sub(width, 1));
#line 1808 "WindowModule.cs"
    if (((begin) < (0)))
    {
#line 1809 "WindowModule.cs"
#line 1809 "WindowModule.cs"
        int* csharp2cuda_temp_0 = &(begin);
        (*(csharp2cuda_temp_0) = 0);
    }
#line 1810 "WindowModule.cs"
    int slot = csharp2cuda_i32_rem(begin, width);
#line 1811 "WindowModule.cs"
    {
#line 1811 "WindowModule.cs"
        int row = begin;
        while (true)
        {
            if (!(((row) < (last_row))))
                break;
#line 1812 "WindowModule.cs"
            {
#line 1813 "WindowModule.cs"
                float x = (a)[row];
#line 1814 "WindowModule.cs"
                float y = (b)[row];
#line 1815 "WindowModule.cs"
                int leaving = csharp2cuda_i32_sub(row, width);
#line 1816 "WindowModule.cs"
                bool full = ((leaving) >= (begin));
#line 1817 "WindowModule.cs"
                float csharp2cuda_temp_2;
#line 1817 "WindowModule.cs"
                if (full)
                {
#line 1817 "WindowModule.cs"
                    csharp2cuda_temp_2 = (a)[leaving];
                }
                else
                {
#line 1817 "WindowModule.cs"
                    csharp2cuda_temp_2 = 0.0f;
                }
#line 1817 "WindowModule.cs"
                float old_x = csharp2cuda_temp_2;
#line 1818 "WindowModule.cs"
                float csharp2cuda_temp_3;
#line 1818 "WindowModule.cs"
                if (full)
                {
#line 1818 "WindowModule.cs"
                    csharp2cuda_temp_3 = (b)[leaving];
                }
                else
                {
#line 1818 "WindowModule.cs"
                    csharp2cuda_temp_3 = 0.0f;
                }
#line 1818 "WindowModule.cs"
                float old_y = csharp2cuda_temp_3;
#line 1819 "WindowModule.cs"
                int csharp2cuda_temp_4;
#line 1819 "WindowModule.cs"
                if (((csharp2cuda_i32_sub(row, begin)) < (csharp2cuda_i32_sub(width, 1))))
                {
#line 1819 "WindowModule.cs"
                    csharp2cuda_temp_4 = csharp2cuda_i32_sub(row, begin);
                }
                else
                {
#line 1819 "WindowModule.cs"
                    csharp2cuda_temp_4 = csharp2cuda_i32_sub(width, 1);
                }
#line 1819 "WindowModule.cs"
                int members = csharp2cuda_temp_4;
#line 1820 "WindowModule.cs"
                int x_less = 0;
#line 1821 "WindowModule.cs"
                int y_less = 0;
#line 1822 "WindowModule.cs"
                int x_equal = 0;
#line 1823 "WindowModule.cs"
                int y_equal = 0;
#line 1824 "WindowModule.cs"
                long long xy = ((long long)(0));
#line 1825 "WindowModule.cs"
                long long xx = ((long long)(0));
#line 1826 "WindowModule.cs"
                long long yy = ((long long)(0));
#line 1827 "WindowModule.cs"
                int other = csharp2cuda_i32_sub(slot, members);
#line 1828 "WindowModule.cs"
                if (((other) < (0)))
                {
#line 1829 "WindowModule.cs"
#line 1829 "WindowModule.cs"
                    int* csharp2cuda_temp_5 = &(other);
#line 1829 "WindowModule.cs"
                    int csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
                    (*(csharp2cuda_temp_5) = csharp2cuda_i32_add(csharp2cuda_temp_6, width));
                }
#line 1830 "WindowModule.cs"
                {
#line 1830 "WindowModule.cs"
                    int index = csharp2cuda_i32_sub(row, members);
                    while (true)
                    {
                        if (!(((index) < (row))))
                            break;
#line 1831 "WindowModule.cs"
                        {
#line 1832 "WindowModule.cs"
                            float member_x = (a)[index];
#line 1833 "WindowModule.cs"
                            float member_y = (b)[index];
#line 1834 "WindowModule.cs"
                            int csharp2cuda_temp_8;
#line 1834 "WindowModule.cs"
                            if (((x) < (member_x)))
                            {
#line 1834 "WindowModule.cs"
                                csharp2cuda_temp_8 = 2;
                            }
                            else
                            {
#line 1834 "WindowModule.cs"
                                csharp2cuda_temp_8 = 0;
                            }
#line 1834 "WindowModule.cs"
                            int csharp2cuda_temp_9;
#line 1834 "WindowModule.cs"
                            if (((x) == (member_x)))
                            {
#line 1834 "WindowModule.cs"
                                csharp2cuda_temp_9 = 1;
                            }
                            else
                            {
#line 1834 "WindowModule.cs"
                                csharp2cuda_temp_9 = 0;
                            }
#line 1834 "WindowModule.cs"
                            int x_change = csharp2cuda_i32_add(csharp2cuda_temp_8, csharp2cuda_temp_9);
#line 1835 "WindowModule.cs"
                            int csharp2cuda_temp_10;
#line 1835 "WindowModule.cs"
                            if (((y) < (member_y)))
                            {
#line 1835 "WindowModule.cs"
                                csharp2cuda_temp_10 = 2;
                            }
                            else
                            {
#line 1835 "WindowModule.cs"
                                csharp2cuda_temp_10 = 0;
                            }
#line 1835 "WindowModule.cs"
                            int csharp2cuda_temp_11;
#line 1835 "WindowModule.cs"
                            if (((y) == (member_y)))
                            {
#line 1835 "WindowModule.cs"
                                csharp2cuda_temp_11 = 1;
                            }
                            else
                            {
#line 1835 "WindowModule.cs"
                                csharp2cuda_temp_11 = 0;
                            }
#line 1835 "WindowModule.cs"
                            int y_change = csharp2cuda_i32_add(csharp2cuda_temp_10, csharp2cuda_temp_11);
#line 1836 "WindowModule.cs"
                            if (full)
#line 1837 "WindowModule.cs"
                            {
#line 1838 "WindowModule.cs"
#line 1838 "WindowModule.cs"
                                int* csharp2cuda_temp_12 = &(x_change);
#line 1838 "WindowModule.cs"
                                int csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
#line 1838 "WindowModule.cs"
                                int csharp2cuda_temp_14;
#line 1838 "WindowModule.cs"
                                if (((old_x) < (member_x)))
                                {
#line 1838 "WindowModule.cs"
                                    csharp2cuda_temp_14 = 2;
                                }
                                else
                                {
#line 1838 "WindowModule.cs"
                                    csharp2cuda_temp_14 = 0;
                                }
#line 1838 "WindowModule.cs"
                                int csharp2cuda_temp_15;
#line 1838 "WindowModule.cs"
                                if (((old_x) == (member_x)))
                                {
#line 1838 "WindowModule.cs"
                                    csharp2cuda_temp_15 = 1;
                                }
                                else
                                {
#line 1838 "WindowModule.cs"
                                    csharp2cuda_temp_15 = 0;
                                }
                                (*(csharp2cuda_temp_12) = csharp2cuda_i32_sub(csharp2cuda_temp_13, csharp2cuda_i32_add(csharp2cuda_temp_14, csharp2cuda_temp_15)));
#line 1839 "WindowModule.cs"
#line 1839 "WindowModule.cs"
                                int* csharp2cuda_temp_16 = &(y_change);
#line 1839 "WindowModule.cs"
                                int csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 1839 "WindowModule.cs"
                                int csharp2cuda_temp_18;
#line 1839 "WindowModule.cs"
                                if (((old_y) < (member_y)))
                                {
#line 1839 "WindowModule.cs"
                                    csharp2cuda_temp_18 = 2;
                                }
                                else
                                {
#line 1839 "WindowModule.cs"
                                    csharp2cuda_temp_18 = 0;
                                }
#line 1839 "WindowModule.cs"
                                int csharp2cuda_temp_19;
#line 1839 "WindowModule.cs"
                                if (((old_y) == (member_y)))
                                {
#line 1839 "WindowModule.cs"
                                    csharp2cuda_temp_19 = 1;
                                }
                                else
                                {
#line 1839 "WindowModule.cs"
                                    csharp2cuda_temp_19 = 0;
                                }
                                (*(csharp2cuda_temp_16) = csharp2cuda_i32_sub(csharp2cuda_temp_17, csharp2cuda_i32_add(csharp2cuda_temp_18, csharp2cuda_temp_19)));
                            }
#line 1841 "WindowModule.cs"
                            float csharp2cuda_temp_20 = (x_ranks)[csharp2cuda_i32_mul(other, stride)];
#line 1841 "WindowModule.cs"
                            int x_rank = csharp2cuda_i32_add(csharp2cuda_f64_to_i32(csharp2cuda_temp_20), x_change);
#line 1842 "WindowModule.cs"
                            float csharp2cuda_temp_21 = (y_ranks)[csharp2cuda_i32_mul(other, stride)];
#line 1842 "WindowModule.cs"
                            int y_rank = csharp2cuda_i32_add(csharp2cuda_f64_to_i32(csharp2cuda_temp_21), y_change);
#line 1843 "WindowModule.cs"
#line 1843 "WindowModule.cs"
                            float* csharp2cuda_temp_22 = &((x_ranks)[csharp2cuda_i32_mul(other, stride)]);
                            (*(csharp2cuda_temp_22) = ((float)(x_rank)));
#line 1844 "WindowModule.cs"
#line 1844 "WindowModule.cs"
                            float* csharp2cuda_temp_23 = &((y_ranks)[csharp2cuda_i32_mul(other, stride)]);
                            (*(csharp2cuda_temp_23) = ((float)(y_rank)));
#line 1845 "WindowModule.cs"
#line 1845 "WindowModule.cs"
                            int* csharp2cuda_temp_24 = &(x_less);
#line 1845 "WindowModule.cs"
                            int csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
#line 1845 "WindowModule.cs"
                            int csharp2cuda_temp_26;
#line 1845 "WindowModule.cs"
                            if (((member_x) < (x)))
                            {
#line 1845 "WindowModule.cs"
                                csharp2cuda_temp_26 = 1;
                            }
                            else
                            {
#line 1845 "WindowModule.cs"
                                csharp2cuda_temp_26 = 0;
                            }
                            (*(csharp2cuda_temp_24) = csharp2cuda_i32_add(csharp2cuda_temp_25, csharp2cuda_temp_26));
#line 1846 "WindowModule.cs"
#line 1846 "WindowModule.cs"
                            int* csharp2cuda_temp_27 = &(y_less);
#line 1846 "WindowModule.cs"
                            int csharp2cuda_temp_28 = *(csharp2cuda_temp_27);
#line 1846 "WindowModule.cs"
                            int csharp2cuda_temp_29;
#line 1846 "WindowModule.cs"
                            if (((member_y) < (y)))
                            {
#line 1846 "WindowModule.cs"
                                csharp2cuda_temp_29 = 1;
                            }
                            else
                            {
#line 1846 "WindowModule.cs"
                                csharp2cuda_temp_29 = 0;
                            }
                            (*(csharp2cuda_temp_27) = csharp2cuda_i32_add(csharp2cuda_temp_28, csharp2cuda_temp_29));
#line 1847 "WindowModule.cs"
#line 1847 "WindowModule.cs"
                            int* csharp2cuda_temp_30 = &(x_equal);
#line 1847 "WindowModule.cs"
                            int csharp2cuda_temp_31 = *(csharp2cuda_temp_30);
#line 1847 "WindowModule.cs"
                            int csharp2cuda_temp_32;
#line 1847 "WindowModule.cs"
                            if (((member_x) == (x)))
                            {
#line 1847 "WindowModule.cs"
                                csharp2cuda_temp_32 = 1;
                            }
                            else
                            {
#line 1847 "WindowModule.cs"
                                csharp2cuda_temp_32 = 0;
                            }
                            (*(csharp2cuda_temp_30) = csharp2cuda_i32_add(csharp2cuda_temp_31, csharp2cuda_temp_32));
#line 1848 "WindowModule.cs"
#line 1848 "WindowModule.cs"
                            int* csharp2cuda_temp_33 = &(y_equal);
#line 1848 "WindowModule.cs"
                            int csharp2cuda_temp_34 = *(csharp2cuda_temp_33);
#line 1848 "WindowModule.cs"
                            int csharp2cuda_temp_35;
#line 1848 "WindowModule.cs"
                            if (((member_y) == (y)))
                            {
#line 1848 "WindowModule.cs"
                                csharp2cuda_temp_35 = 1;
                            }
                            else
                            {
#line 1848 "WindowModule.cs"
                                csharp2cuda_temp_35 = 0;
                            }
                            (*(csharp2cuda_temp_33) = csharp2cuda_i32_add(csharp2cuda_temp_34, csharp2cuda_temp_35));
#line 1849 "WindowModule.cs"
                            long long x_centred = ((long long)(csharp2cuda_i32_sub(x_rank, csharp2cuda_i32_add(width, 1))));
#line 1850 "WindowModule.cs"
                            long long y_centred = ((long long)(csharp2cuda_i32_sub(y_rank, csharp2cuda_i32_add(width, 1))));
#line 1851 "WindowModule.cs"
#line 1851 "WindowModule.cs"
                            long long* csharp2cuda_temp_36 = &(xy);
#line 1851 "WindowModule.cs"
                            long long csharp2cuda_temp_37 = *(csharp2cuda_temp_36);
                            (*(csharp2cuda_temp_36) = csharp2cuda_i64_add(csharp2cuda_temp_37, csharp2cuda_i64_mul(x_centred, y_centred)));
#line 1852 "WindowModule.cs"
#line 1852 "WindowModule.cs"
                            long long* csharp2cuda_temp_38 = &(xx);
#line 1852 "WindowModule.cs"
                            long long csharp2cuda_temp_39 = *(csharp2cuda_temp_38);
                            (*(csharp2cuda_temp_38) = csharp2cuda_i64_add(csharp2cuda_temp_39, csharp2cuda_i64_mul(x_centred, x_centred)));
#line 1853 "WindowModule.cs"
#line 1853 "WindowModule.cs"
                            long long* csharp2cuda_temp_40 = &(yy);
#line 1853 "WindowModule.cs"
                            long long csharp2cuda_temp_41 = *(csharp2cuda_temp_40);
                            (*(csharp2cuda_temp_40) = csharp2cuda_i64_add(csharp2cuda_temp_41, csharp2cuda_i64_mul(y_centred, y_centred)));
#line 1854 "WindowModule.cs"
#line 1854 "WindowModule.cs"
                            int* csharp2cuda_temp_42 = &(other);
#line 1854 "WindowModule.cs"
                            int csharp2cuda_temp_43;
#line 1854 "WindowModule.cs"
                            if (((csharp2cuda_i32_add(other, 1)) == (width)))
                            {
#line 1854 "WindowModule.cs"
                                csharp2cuda_temp_43 = 0;
                            }
                            else
                            {
#line 1854 "WindowModule.cs"
                                csharp2cuda_temp_43 = csharp2cuda_i32_add(other, 1);
                            }
                            (*(csharp2cuda_temp_42) = csharp2cuda_temp_43);
                        }
#line 1830 "WindowModule.cs"
                        int* csharp2cuda_temp_7 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
                    }
                }
#line 1857 "WindowModule.cs"
                int x_own = csharp2cuda_i32_add(csharp2cuda_i32_add(csharp2cuda_i32_mul(2, x_less), x_equal), 2);
#line 1858 "WindowModule.cs"
                int y_own = csharp2cuda_i32_add(csharp2cuda_i32_add(csharp2cuda_i32_mul(2, y_less), y_equal), 2);
#line 1859 "WindowModule.cs"
#line 1859 "WindowModule.cs"
                float* csharp2cuda_temp_44 = &((x_ranks)[csharp2cuda_i32_mul(slot, stride)]);
                (*(csharp2cuda_temp_44) = ((float)(x_own)));
#line 1860 "WindowModule.cs"
#line 1860 "WindowModule.cs"
                float* csharp2cuda_temp_45 = &((y_ranks)[csharp2cuda_i32_mul(slot, stride)]);
                (*(csharp2cuda_temp_45) = ((float)(y_own)));
#line 1861 "WindowModule.cs"
#line 1861 "WindowModule.cs"
                int* csharp2cuda_temp_46 = &(slot);
#line 1861 "WindowModule.cs"
                int csharp2cuda_temp_47;
#line 1861 "WindowModule.cs"
                if (((csharp2cuda_i32_add(slot, 1)) == (width)))
                {
#line 1861 "WindowModule.cs"
                    csharp2cuda_temp_47 = 0;
                }
                else
                {
#line 1861 "WindowModule.cs"
                    csharp2cuda_temp_47 = csharp2cuda_i32_add(slot, 1);
                }
                (*(csharp2cuda_temp_46) = csharp2cuda_temp_47);
#line 1862 "WindowModule.cs"
                if (((row) < (first_row)))
                {
#line 1863 "WindowModule.cs"
                    goto csharp2cuda_for_continue_1;
                }
#line 1864 "WindowModule.cs"
                bool computed = false;
#line 1865 "WindowModule.cs"
                float value = 0.0f;
#line 1866 "WindowModule.cs"
                if (((row) >= (csharp2cuda_i32_sub(width, 1))))
#line 1867 "WindowModule.cs"
                {
#line 1868 "WindowModule.cs"
                    long long x_centred = ((long long)(csharp2cuda_i32_sub(x_own, csharp2cuda_i32_add(width, 1))));
#line 1869 "WindowModule.cs"
                    long long y_centred = ((long long)(csharp2cuda_i32_sub(y_own, csharp2cuda_i32_add(width, 1))));
#line 1870 "WindowModule.cs"
                    float covariance = __fdiv_rn(__fmul_rn(((float)(csharp2cuda_i64_add(xy, csharp2cuda_i64_mul(x_centred, y_centred)))), 0.25f), ((float)(width)));
#line 1871 "WindowModule.cs"
                    float left_variance = __fdiv_rn(__fmul_rn(((float)(csharp2cuda_i64_add(xx, csharp2cuda_i64_mul(x_centred, x_centred)))), 0.25f), ((float)(width)));
#line 1872 "WindowModule.cs"
                    float right_variance = __fdiv_rn(__fmul_rn(((float)(csharp2cuda_i64_add(yy, csharp2cuda_i64_mul(y_centred, y_centred)))), 0.25f), ((float)(width)));
#line 1873 "WindowModule.cs"
#line 1873 "WindowModule.cs"
                    float* csharp2cuda_temp_48 = &(value);
#line 1873 "WindowModule.cs"
                    float csharp2cuda_temp_49 = __fdiv_rn(covariance, __fmul_rn(mathblocks_square_root(left_variance), mathblocks_square_root(right_variance)));
                    (*(csharp2cuda_temp_48) = csharp2cuda_temp_49);
#line 1874 "WindowModule.cs"
#line 1874 "WindowModule.cs"
                    bool* csharp2cuda_temp_50 = &(computed);
                    (*(csharp2cuda_temp_50) = isfinite(value));
                }
#line 1876 "WindowModule.cs"
                if (sibling)
                {
#line 1877 "WindowModule.cs"
#line 1877 "WindowModule.cs"
                    int* csharp2cuda_temp_51 = &((boolean_result)[row]);
                    (*(csharp2cuda_temp_51) = computed);
                }
                else
                {
#line 1879 "WindowModule.cs"
#line 1879 "WindowModule.cs"
                    float* csharp2cuda_temp_52 = &((result)[row]);
#line 1879 "WindowModule.cs"
                    float csharp2cuda_temp_53;
#line 1879 "WindowModule.cs"
                    if (computed)
                    {
#line 1879 "WindowModule.cs"
                        csharp2cuda_temp_53 = value;
                    }
                    else
                    {
#line 1879 "WindowModule.cs"
                        csharp2cuda_temp_53 = fill;
                    }
                    (*(csharp2cuda_temp_52) = csharp2cuda_temp_53);
                }
            }
            csharp2cuda_for_continue_1:
#line 1811 "WindowModule.cs"
            int* csharp2cuda_temp_1 = &(row);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
        }
    }
}

#line 703 "WindowModule.cs"
__device__ void mathblocks_window_split(float a, float* high, float* low)
#line 705 "WindowModule.cs"
{
#line 706 "WindowModule.cs"
    float c = __fmul_rn(4097.0f, a);
#line 707 "WindowModule.cs"
#line 707 "WindowModule.cs"
    float* csharp2cuda_temp_0 = high;
    (*(csharp2cuda_temp_0) = __fsub_rn(c, __fsub_rn(c, a)));
#line 708 "WindowModule.cs"
#line 708 "WindowModule.cs"
    float* csharp2cuda_temp_1 = low;
#line 708 "WindowModule.cs"
    float csharp2cuda_temp_2 = *(high);
    (*(csharp2cuda_temp_1) = __fsub_rn(a, csharp2cuda_temp_2));
}

#line 924 "WindowModule.cs"
__device__ void mathblocks_window_square(float h, float l, float* sh, float* sl)
#line 926 "WindowModule.cs"
{
#line 927 "WindowModule.cs"
    float p = 0.0f;
#line 928 "WindowModule.cs"
    float e = 0.0f;
#line 929 "WindowModule.cs"
#line 929 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &(p);
#line 929 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(e);
    mathblocks_window_two_product(h, h, csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 930 "WindowModule.cs"
    float low = __fadd_rn(e, __fmul_rn(__fadd_rn(h, h), l));
#line 931 "WindowModule.cs"
    mathblocks_window_fast_two_sum(p, low, sh, sl);
}

#line 263 "WindowModule.cs"
__device__ bool mathblocks_window_standardize_last(
    const float* values,
    int count,
    float* value)
#line 268 "WindowModule.cs"
{
#line 269 "WindowModule.cs"
    if (((count) <= (0)))
    {
#line 270 "WindowModule.cs"
        return false;
    }
#line 274 "WindowModule.cs"
    float scale = mathblocks_square_values_scale(values, count, 16);
#line 275 "WindowModule.cs"
    float mean = __fdiv_rn(mathblocks_scaled_sum(values, count, scale), ((float)(count)));
#line 276 "WindowModule.cs"
    float variance = 0.0f;
#line 277 "WindowModule.cs"
    {
#line 277 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 278 "WindowModule.cs"
            {
#line 279 "WindowModule.cs"
                float csharp2cuda_temp_1 = (values)[index];
#line 279 "WindowModule.cs"
                float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_1, scale), mean);
#line 280 "WindowModule.cs"
#line 280 "WindowModule.cs"
                float* csharp2cuda_temp_2 = &(variance);
#line 280 "WindowModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, __fmul_rn(difference, difference)));
            }
#line 277 "WindowModule.cs"
            int* csharp2cuda_temp_0 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
        }
    }
#line 282 "WindowModule.cs"
#line 282 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(variance);
#line 282 "WindowModule.cs"
    float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
    (*(csharp2cuda_temp_4) = __fdiv_rn(csharp2cuda_temp_5, ((float)(count))));
#line 283 "WindowModule.cs"
    float deviation = sqrtf(variance);
#line 284 "WindowModule.cs"
    bool finite = true;
#line 285 "WindowModule.cs"
    {
#line 285 "WindowModule.cs"
        int index = 0;
        while (true)
        {
            if (!(((index) < (count))))
                break;
#line 286 "WindowModule.cs"
#line 286 "WindowModule.cs"
            float csharp2cuda_temp_7 = (values)[index];
#line 286 "WindowModule.cs"
            float csharp2cuda_temp_8 = __fdiv_rn(__fsub_rn(__fmul_rn(csharp2cuda_temp_7, scale), mean), deviation);
            if ((!(isfinite(csharp2cuda_temp_8))))
            {
#line 287 "WindowModule.cs"
#line 287 "WindowModule.cs"
                bool* csharp2cuda_temp_9 = &(finite);
                (*(csharp2cuda_temp_9) = false);
            }
#line 285 "WindowModule.cs"
            int* csharp2cuda_temp_6 = &(index);
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
        }
    }
#line 288 "WindowModule.cs"
#line 288 "WindowModule.cs"
    float* csharp2cuda_temp_10 = value;
#line 288 "WindowModule.cs"
    float csharp2cuda_temp_11 = (values)[csharp2cuda_i32_sub(count, 1)];
#line 288 "WindowModule.cs"
    float csharp2cuda_temp_12 = __fdiv_rn(__fsub_rn(__fmul_rn(csharp2cuda_temp_11, scale), mean), deviation);
    (*(csharp2cuda_temp_10) = csharp2cuda_temp_12);
#line 289 "WindowModule.cs"
    return finite;
}

#line 948 "WindowModule.cs"
__device__ float mathblocks_window_subtract_rounded(float ah, float al, float bh, float bl)
#line 950 "WindowModule.cs"
{
#line 951 "WindowModule.cs"
    float sh = 0.0f;
#line 952 "WindowModule.cs"
    float sl = 0.0f;
#line 953 "WindowModule.cs"
    float th = 0.0f;
#line 954 "WindowModule.cs"
    float tl = 0.0f;
#line 955 "WindowModule.cs"
#line 955 "WindowModule.cs"
    float* csharp2cuda_temp_0 = &(sh);
#line 955 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(sl);
    mathblocks_window_two_sum(ah, (-(bh)), csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 956 "WindowModule.cs"
#line 956 "WindowModule.cs"
    float* csharp2cuda_temp_2 = &(th);
#line 956 "WindowModule.cs"
    float* csharp2cuda_temp_3 = &(tl);
    mathblocks_window_two_sum(al, (-(bl)), csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 957 "WindowModule.cs"
    float c = __fadd_rn(sl, th);
#line 958 "WindowModule.cs"
    float vh = 0.0f;
#line 959 "WindowModule.cs"
    float vl = 0.0f;
#line 960 "WindowModule.cs"
#line 960 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(vh);
#line 960 "WindowModule.cs"
    float* csharp2cuda_temp_5 = &(vl);
    mathblocks_window_fast_two_sum(sh, c, csharp2cuda_temp_4, csharp2cuda_temp_5);
#line 961 "WindowModule.cs"
    float w = __fadd_rn(tl, vl);
#line 962 "WindowModule.cs"
    float zh = 0.0f;
#line 963 "WindowModule.cs"
    float zl = 0.0f;
#line 964 "WindowModule.cs"
#line 964 "WindowModule.cs"
    float* csharp2cuda_temp_6 = &(zh);
#line 964 "WindowModule.cs"
    float* csharp2cuda_temp_7 = &(zl);
    mathblocks_window_fast_two_sum(vh, w, csharp2cuda_temp_6, csharp2cuda_temp_7);
#line 965 "WindowModule.cs"
    return zh;
}

#line 1448 "WindowModule.cs"
__device__ float mathblocks_window_term(
    int source,
    const float* a,
    const int* present,
    int width,
    int row,
    float order)
#line 1456 "WindowModule.cs"
{
#line 1457 "WindowModule.cs"
#line 1457 "WindowModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_window_includes(present, row);
    if ((!(csharp2cuda_temp_0)))
    {
#line 1458 "WindowModule.cs"
        return 0.0f;
    }
#line 1459 "WindowModule.cs"
    float current = (a)[row];
#line 1460 "WindowModule.cs"
    if (((source) == (16)))
    {
#line 1461 "WindowModule.cs"
        return mathblocks_power(current, order);
    }
#line 1462 "WindowModule.cs"
    if (((source) == (28)))
#line 1463 "WindowModule.cs"
    {
#line 1464 "WindowModule.cs"
        int previous = csharp2cuda_i32_sub(row, 1);
#line 1465 "WindowModule.cs"
        while (true)
        {
#line 1465 "WindowModule.cs"
            bool csharp2cuda_temp_1;
#line 1465 "WindowModule.cs"
            if (((previous) >= (0)))
            {
#line 1465 "WindowModule.cs"
                csharp2cuda_temp_1 = ((previous) > (csharp2cuda_i32_sub(row, width)));
            }
            else
            {
#line 1465 "WindowModule.cs"
                csharp2cuda_temp_1 = false;
            }
#line 1465 "WindowModule.cs"
            bool csharp2cuda_temp_2;
#line 1465 "WindowModule.cs"
            if (csharp2cuda_temp_1)
            {
#line 1465 "WindowModule.cs"
                bool csharp2cuda_temp_3 = mathblocks_window_includes(present, previous);
#line 1465 "WindowModule.cs"
                csharp2cuda_temp_2 = (!(csharp2cuda_temp_3));
            }
            else
            {
#line 1465 "WindowModule.cs"
                csharp2cuda_temp_2 = false;
            }
            if (!(csharp2cuda_temp_2))
                break;
#line 1466 "WindowModule.cs"
#line 1466 "WindowModule.cs"
            int* csharp2cuda_temp_4 = &(previous);
            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_4));
        }
#line 1467 "WindowModule.cs"
#line 1467 "WindowModule.cs"
        bool csharp2cuda_temp_5;
#line 1467 "WindowModule.cs"
        if (!(((previous) < (0))))
        {
#line 1467 "WindowModule.cs"
            bool csharp2cuda_temp_6 = mathblocks_window_includes(present, previous);
#line 1467 "WindowModule.cs"
            csharp2cuda_temp_5 = (!(csharp2cuda_temp_6));
        }
        else
        {
#line 1467 "WindowModule.cs"
            csharp2cuda_temp_5 = true;
        }
        if (csharp2cuda_temp_5)
        {
#line 1468 "WindowModule.cs"
            return 0.0f;
        }
#line 1469 "WindowModule.cs"
#line 1469 "WindowModule.cs"
        float csharp2cuda_temp_7 = (a)[previous];
        return mathblocks_power(fabsf(__fsub_rn(current, csharp2cuda_temp_7)), order);
    }
#line 1471 "WindowModule.cs"
    if (((source) == (44)))
#line 1472 "WindowModule.cs"
    {
#line 1473 "WindowModule.cs"
        float logarithm = mathblocks_natural_logarithm(current);
#line 1474 "WindowModule.cs"
#line 1474 "WindowModule.cs"
        float csharp2cuda_temp_8;
#line 1474 "WindowModule.cs"
        if (isfinite(logarithm))
        {
#line 1474 "WindowModule.cs"
            csharp2cuda_temp_8 = logarithm;
        }
        else
        {
#line 1474 "WindowModule.cs"
            csharp2cuda_temp_8 = __int_as_float(2143289344);
        }
        return csharp2cuda_temp_8;
    }
#line 1476 "WindowModule.cs"
    if (((current) < (0.0f)))
    {
#line 1477 "WindowModule.cs"
        return __int_as_float(2143289344);
    }
#line 1478 "WindowModule.cs"
    if (((source) == (38)))
    {
#line 1479 "WindowModule.cs"
        return __fmul_rn(current, current);
    }
#line 1480 "WindowModule.cs"
#line 1480 "WindowModule.cs"
    bool csharp2cuda_temp_9;
#line 1480 "WindowModule.cs"
    if (!(((source) == (35))))
    {
#line 1480 "WindowModule.cs"
        csharp2cuda_temp_9 = ((source) == (39));
    }
    else
    {
#line 1480 "WindowModule.cs"
        csharp2cuda_temp_9 = true;
    }
#line 1480 "WindowModule.cs"
    bool csharp2cuda_temp_10;
#line 1480 "WindowModule.cs"
    if (!(csharp2cuda_temp_9))
    {
#line 1480 "WindowModule.cs"
        csharp2cuda_temp_10 = ((order) == (1.0f));
    }
    else
    {
#line 1480 "WindowModule.cs"
        csharp2cuda_temp_10 = true;
    }
    if (csharp2cuda_temp_10)
    {
#line 1481 "WindowModule.cs"
#line 1481 "WindowModule.cs"
        float csharp2cuda_temp_11;
#line 1481 "WindowModule.cs"
        if (((current) > (0.0f)))
        {
#line 1481 "WindowModule.cs"
            csharp2cuda_temp_11 = __fmul_rn(current, mathblocks_natural_logarithm(current));
        }
        else
        {
#line 1481 "WindowModule.cs"
            csharp2cuda_temp_11 = 0.0f;
        }
        return csharp2cuda_temp_11;
    }
#line 1482 "WindowModule.cs"
    return mathblocks_power(current, order);
}

#line 1487 "WindowModule.cs"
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
#line 1505 "WindowModule.cs"
{
#line 1506 "WindowModule.cs"
    int lanes = blockDim.x;
#line 1507 "WindowModule.cs"
    int lane = csharp2cuda_i32_rem(thread, lanes);
#line 1508 "WindowModule.cs"
    int block = csharp2cuda_i32_div(thread, lanes);
#line 1509 "WindowModule.cs"
    int blocks = csharp2cuda_i32_div(threads, lanes);
#line 1510 "WindowModule.cs"
    long long chunk = csharp2cuda_i64_div(csharp2cuda_i64_sub(csharp2cuda_i64_add(((long long)(count)), ((long long)(blocks))), ((long long)(1))), ((long long)(blocks)));
#line 1511 "WindowModule.cs"
    long long first_row = csharp2cuda_i64_mul(((long long)(block)), chunk);
#line 1512 "WindowModule.cs"
    if (((first_row) >= (((long long)(count)))))
    {
#line 1513 "WindowModule.cs"
        return;
    }
#line 1514 "WindowModule.cs"
    long long csharp2cuda_temp_0;
#line 1514 "WindowModule.cs"
    if (((csharp2cuda_i64_sub(((long long)(count)), first_row)) < (chunk)))
    {
#line 1514 "WindowModule.cs"
        csharp2cuda_temp_0 = ((long long)(count));
    }
    else
    {
#line 1514 "WindowModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_i64_add(first_row, chunk);
    }
#line 1514 "WindowModule.cs"
    long long last_row = csharp2cuda_temp_0;
#line 1515 "WindowModule.cs"
    long long tile = csharp2cuda_i64_sub(csharp2cuda_i64_mul(((long long)(lanes)), ((long long)(capacity))), ((long long)(csharp2cuda_i32_sub(width, 1))));
#line 1516 "WindowModule.cs"
    float* terms = csharp2cuda_pointer_add(block_scratch, csharp2cuda_i32_mul(csharp2cuda_i32_mul(block, lanes), capacity));
#line 1517 "WindowModule.cs"
    bool order_valid = true;
#line 1518 "WindowModule.cs"
    if (((source) == (16)))
#line 1519 "WindowModule.cs"
    {
#line 1520 "WindowModule.cs"
        int whole = 0;
#line 1521 "WindowModule.cs"
#line 1521 "WindowModule.cs"
        bool* csharp2cuda_temp_1 = &(order_valid);
#line 1521 "WindowModule.cs"
        int* csharp2cuda_temp_2 = &(whole);
#line 1521 "WindowModule.cs"
        bool csharp2cuda_temp_3 = mathblocks_nonnegative_integer(order, csharp2cuda_temp_2);
        (*(csharp2cuda_temp_1) = csharp2cuda_temp_3);
#line 1522 "WindowModule.cs"
#line 1522 "WindowModule.cs"
        float* csharp2cuda_temp_4 = &(order);
        (*(csharp2cuda_temp_4) = ((float)(whole)));
    }
    else
    {
#line 1524 "WindowModule.cs"
#line 1524 "WindowModule.cs"
        bool csharp2cuda_temp_5;
#line 1524 "WindowModule.cs"
        if (!(((source) == (28))))
        {
#line 1524 "WindowModule.cs"
            csharp2cuda_temp_5 = ((source) == (36));
        }
        else
        {
#line 1524 "WindowModule.cs"
            csharp2cuda_temp_5 = true;
        }
#line 1524 "WindowModule.cs"
        bool csharp2cuda_temp_6;
#line 1524 "WindowModule.cs"
        if (!(csharp2cuda_temp_5))
        {
#line 1524 "WindowModule.cs"
            csharp2cuda_temp_6 = ((source) == (37));
        }
        else
        {
#line 1524 "WindowModule.cs"
            csharp2cuda_temp_6 = true;
        }
        if (csharp2cuda_temp_6)
#line 1525 "WindowModule.cs"
        {
#line 1526 "WindowModule.cs"
#line 1526 "WindowModule.cs"
            bool* csharp2cuda_temp_7 = &(order_valid);
            (*(csharp2cuda_temp_7) = ((order) > (0.0f)));
        }
    }
#line 1528 "WindowModule.cs"
    bool finite = true;
#line 1529 "WindowModule.cs"
    {
#line 1529 "WindowModule.cs"
        long long start_row = first_row;
        while (true)
        {
            if (!(((start_row) < (last_row))))
                break;
#line 1530 "WindowModule.cs"
            {
#line 1531 "WindowModule.cs"
                int tile_first = csharp2cuda_i32_from_bits(start_row);
#line 1532 "WindowModule.cs"
                long long csharp2cuda_temp_10;
#line 1532 "WindowModule.cs"
                if (((csharp2cuda_i64_sub(last_row, start_row)) < (tile)))
                {
#line 1532 "WindowModule.cs"
                    csharp2cuda_temp_10 = last_row;
                }
                else
                {
#line 1532 "WindowModule.cs"
                    csharp2cuda_temp_10 = csharp2cuda_i64_add(start_row, tile);
                }
#line 1532 "WindowModule.cs"
                int tile_end = csharp2cuda_i32_from_bits(csharp2cuda_temp_10);
#line 1533 "WindowModule.cs"
                int csharp2cuda_temp_11;
#line 1533 "WindowModule.cs"
                if (((csharp2cuda_i32_add(csharp2cuda_i32_sub(tile_first, width), 1)) < (0)))
                {
#line 1533 "WindowModule.cs"
                    csharp2cuda_temp_11 = 0;
                }
                else
                {
#line 1533 "WindowModule.cs"
                    csharp2cuda_temp_11 = csharp2cuda_i32_add(csharp2cuda_i32_sub(tile_first, width), 1);
                }
#line 1533 "WindowModule.cs"
                int low = csharp2cuda_temp_11;
#line 1534 "WindowModule.cs"
                if (order_valid)
                {
#line 1535 "WindowModule.cs"
                    {
#line 1535 "WindowModule.cs"
                        int row = csharp2cuda_i32_add(low, lane);
                        while (true)
                        {
                            if (!(((row) < (tile_end))))
                                break;
#line 1536 "WindowModule.cs"
#line 1536 "WindowModule.cs"
                            float* csharp2cuda_temp_14 = &((terms)[csharp2cuda_i32_sub(row, low)]);
#line 1536 "WindowModule.cs"
                            float csharp2cuda_temp_15 = mathblocks_window_term(source, a, present, width, row, order);
                            (*(csharp2cuda_temp_14) = csharp2cuda_temp_15);
#line 1535 "WindowModule.cs"
                            int* csharp2cuda_temp_12 = &(row);
#line 1535 "WindowModule.cs"
                            int csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
                            (*(csharp2cuda_temp_12) = csharp2cuda_i32_add(csharp2cuda_temp_13, lanes));
                        }
                    }
                }
#line 1537 "WindowModule.cs"
                __syncthreads();
#line 1538 "WindowModule.cs"
                {
#line 1538 "WindowModule.cs"
                    int end = csharp2cuda_i32_add(tile_first, lane);
                    while (true)
                    {
                        if (!(((end) < (tile_end))))
                            break;
#line 1539 "WindowModule.cs"
                        {
#line 1540 "WindowModule.cs"
                            bool row_valid = false;
#line 1541 "WindowModule.cs"
                            float value = 0.0f;
#line 1542 "WindowModule.cs"
#line 1542 "WindowModule.cs"
                            bool csharp2cuda_temp_18;
#line 1542 "WindowModule.cs"
                            if (((end) >= (csharp2cuda_i32_sub(width, 1))))
                            {
#line 1542 "WindowModule.cs"
                                csharp2cuda_temp_18 = order_valid;
                            }
                            else
                            {
#line 1542 "WindowModule.cs"
                                csharp2cuda_temp_18 = false;
                            }
                            if (csharp2cuda_temp_18)
#line 1543 "WindowModule.cs"
                            {
#line 1544 "WindowModule.cs"
                                int start = csharp2cuda_i32_add(csharp2cuda_i32_sub(end, width), 1);
#line 1545 "WindowModule.cs"
                                float* window = csharp2cuda_pointer_add(terms, csharp2cuda_i32_sub(start, low));
#line 1546 "WindowModule.cs"
                                int* csharp2cuda_temp_19;
#line 1546 "WindowModule.cs"
                                if (((((void*)(present))) == (((void*)(nullptr)))))
                                {
#line 1546 "WindowModule.cs"
                                    csharp2cuda_temp_19 = ((int*)(nullptr));
                                }
                                else
                                {
#line 1546 "WindowModule.cs"
                                    csharp2cuda_temp_19 = csharp2cuda_pointer_add(present, start);
                                }
#line 1546 "WindowModule.cs"
                                int* held = csharp2cuda_temp_19;
#line 1547 "WindowModule.cs"
                                int rows = width;
#line 1548 "WindowModule.cs"
                                if (((((void*)(held))) != (((void*)(nullptr)))))
#line 1549 "WindowModule.cs"
                                {
#line 1550 "WindowModule.cs"
#line 1550 "WindowModule.cs"
                                    int* csharp2cuda_temp_20 = &(rows);
                                    (*(csharp2cuda_temp_20) = 0);
#line 1551 "WindowModule.cs"
                                    {
#line 1551 "WindowModule.cs"
                                        int index = 0;
                                        while (true)
                                        {
                                            if (!(((index) < (width))))
                                                break;
#line 1552 "WindowModule.cs"
#line 1552 "WindowModule.cs"
                                            int* csharp2cuda_temp_22 = &(rows);
#line 1552 "WindowModule.cs"
                                            int csharp2cuda_temp_23 = *(csharp2cuda_temp_22);
#line 1552 "WindowModule.cs"
                                            int csharp2cuda_temp_24 = (held)[index];
#line 1552 "WindowModule.cs"
                                            int csharp2cuda_temp_25;
#line 1552 "WindowModule.cs"
                                            if (((csharp2cuda_temp_24) != (0)))
                                            {
#line 1552 "WindowModule.cs"
                                                csharp2cuda_temp_25 = 1;
                                            }
                                            else
                                            {
#line 1552 "WindowModule.cs"
                                                csharp2cuda_temp_25 = 0;
                                            }
                                            (*(csharp2cuda_temp_22) = csharp2cuda_i32_add(csharp2cuda_temp_23, csharp2cuda_temp_25));
#line 1551 "WindowModule.cs"
                                            int* csharp2cuda_temp_21 = &(index);
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
                                        }
                                    }
                                }
#line 1554 "WindowModule.cs"
                                bool csharp2cuda_temp_26;
#line 1554 "WindowModule.cs"
                                if (((source) >= (35)))
                                {
#line 1554 "WindowModule.cs"
                                    csharp2cuda_temp_26 = ((source) <= (39));
                                }
                                else
                                {
#line 1554 "WindowModule.cs"
                                    csharp2cuda_temp_26 = false;
                                }
#line 1554 "WindowModule.cs"
                                bool distribution = csharp2cuda_temp_26;
#line 1555 "WindowModule.cs"
#line 1555 "WindowModule.cs"
                                bool csharp2cuda_temp_27 = mathblocks_window_includes(present, end);
#line 1555 "WindowModule.cs"
                                bool csharp2cuda_temp_28;
#line 1555 "WindowModule.cs"
                                if (csharp2cuda_temp_27)
                                {
#line 1555 "WindowModule.cs"
                                    csharp2cuda_temp_28 = ((csharp2cuda_i32_sub(width, rows)) <= (missing));
                                }
                                else
                                {
#line 1555 "WindowModule.cs"
                                    csharp2cuda_temp_28 = false;
                                }
#line 1555 "WindowModule.cs"
                                bool csharp2cuda_temp_29;
#line 1555 "WindowModule.cs"
                                if (csharp2cuda_temp_28)
                                {
#line 1556 "WindowModule.cs"
                                    bool csharp2cuda_temp_30;
#line 1556 "WindowModule.cs"
                                    if (!((!(distribution))))
                                    {
#line 1556 "WindowModule.cs"
                                        float csharp2cuda_temp_31 = mathblocks_window_present_sum(csharp2cuda_pointer_add(a, start), held, width);
#line 1556 "WindowModule.cs"
                                        csharp2cuda_temp_30 = ((fabsf(__fsub_rn(csharp2cuda_temp_31, 1.0f))) <= (1E-05f));
                                    }
                                    else
                                    {
#line 1556 "WindowModule.cs"
                                        csharp2cuda_temp_30 = true;
                                    }
#line 1555 "WindowModule.cs"
                                    csharp2cuda_temp_29 = csharp2cuda_temp_30;
                                }
                                else
                                {
#line 1555 "WindowModule.cs"
                                    csharp2cuda_temp_29 = false;
                                }
                                if (csharp2cuda_temp_29)
#line 1557 "WindowModule.cs"
                                {
#line 1558 "WindowModule.cs"
                                    if (((source) == (44)))
#line 1559 "WindowModule.cs"
                                    {
#line 1560 "WindowModule.cs"
#line 1560 "WindowModule.cs"
                                        float* csharp2cuda_temp_32 = &(value);
#line 1560 "WindowModule.cs"
                                        float csharp2cuda_temp_33 = __fdiv_rn(mathblocks_compensated_sum(window, width), ((float)(rows)));
                                        (*(csharp2cuda_temp_32) = mathblocks_exponential(csharp2cuda_temp_33));
                                    }
                                    else
                                    {
#line 1562 "WindowModule.cs"
                                        if (((source) == (38)))
#line 1563 "WindowModule.cs"
                                        {
#line 1564 "WindowModule.cs"
#line 1564 "WindowModule.cs"
                                            float* csharp2cuda_temp_34 = &(value);
                                            (*(csharp2cuda_temp_34) = __fsub_rn(1.0f, mathblocks_compensated_sum(window, width)));
                                        }
                                        else
                                        {
#line 1566 "WindowModule.cs"
#line 1566 "WindowModule.cs"
                                            bool csharp2cuda_temp_35;
#line 1566 "WindowModule.cs"
                                            if (!(((source) == (35))))
                                            {
#line 1566 "WindowModule.cs"
                                                csharp2cuda_temp_35 = ((source) == (39));
                                            }
                                            else
                                            {
#line 1566 "WindowModule.cs"
                                                csharp2cuda_temp_35 = true;
                                            }
#line 1566 "WindowModule.cs"
                                            bool csharp2cuda_temp_36;
#line 1566 "WindowModule.cs"
                                            if (!(csharp2cuda_temp_35))
                                            {
#line 1566 "WindowModule.cs"
                                                bool csharp2cuda_temp_37;
#line 1566 "WindowModule.cs"
                                                if (!(((source) == (36))))
                                                {
#line 1566 "WindowModule.cs"
                                                    csharp2cuda_temp_37 = ((source) == (37));
                                                }
                                                else
                                                {
#line 1566 "WindowModule.cs"
                                                    csharp2cuda_temp_37 = true;
                                                }
#line 1566 "WindowModule.cs"
                                                bool csharp2cuda_temp_38;
#line 1566 "WindowModule.cs"
                                                if (csharp2cuda_temp_37)
                                                {
#line 1566 "WindowModule.cs"
                                                    csharp2cuda_temp_38 = ((order) == (1.0f));
                                                }
                                                else
                                                {
#line 1566 "WindowModule.cs"
                                                    csharp2cuda_temp_38 = false;
                                                }
#line 1566 "WindowModule.cs"
                                                csharp2cuda_temp_36 = csharp2cuda_temp_38;
                                            }
                                            else
                                            {
#line 1566 "WindowModule.cs"
                                                csharp2cuda_temp_36 = true;
                                            }
                                            if (csharp2cuda_temp_36)
#line 1567 "WindowModule.cs"
                                            {
#line 1568 "WindowModule.cs"
                                                {
#line 1568 "WindowModule.cs"
                                                    int index = 0;
                                                    while (true)
                                                    {
                                                        if (!(((index) < (width))))
                                                            break;
#line 1569 "WindowModule.cs"
#line 1569 "WindowModule.cs"
                                                        float* csharp2cuda_temp_40 = &(value);
#line 1569 "WindowModule.cs"
                                                        float csharp2cuda_temp_41 = *(csharp2cuda_temp_40);
#line 1569 "WindowModule.cs"
                                                        float csharp2cuda_temp_42 = (window)[index];
                                                        (*(csharp2cuda_temp_40) = __fsub_rn(csharp2cuda_temp_41, csharp2cuda_temp_42));
#line 1568 "WindowModule.cs"
                                                        int* csharp2cuda_temp_39 = &(index);
                                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_39));
                                                    }
                                                }
#line 1570 "WindowModule.cs"
                                                if (((source) == (39)))
                                                {
#line 1571 "WindowModule.cs"
#line 1571 "WindowModule.cs"
                                                    float* csharp2cuda_temp_43 = &(value);
#line 1571 "WindowModule.cs"
                                                    float csharp2cuda_temp_44 = __fdiv_rn(value, 0.6931472f);
                                                    (*(csharp2cuda_temp_43) = csharp2cuda_temp_44);
                                                }
                                            }
                                            else
#line 1574 "WindowModule.cs"
                                            {
#line 1577 "WindowModule.cs"
                                                int first_term = 0;
#line 1578 "WindowModule.cs"
                                                if (((source) == (28)))
#line 1579 "WindowModule.cs"
                                                {
#line 1580 "WindowModule.cs"
                                                    while (true)
                                                    {
#line 1580 "WindowModule.cs"
                                                        bool csharp2cuda_temp_45 = mathblocks_window_includes(held, first_term);
                                                        if (!((!(csharp2cuda_temp_45))))
                                                            break;
#line 1581 "WindowModule.cs"
#line 1581 "WindowModule.cs"
                                                        int* csharp2cuda_temp_46 = &(first_term);
                                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_46));
                                                    }
#line 1582 "WindowModule.cs"
#line 1582 "WindowModule.cs"
                                                    int* csharp2cuda_temp_47 = &(first_term);
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_47));
                                                }
#line 1584 "WindowModule.cs"
                                                float sum = 0.0f;
#line 1585 "WindowModule.cs"
                                                {
#line 1585 "WindowModule.cs"
                                                    int index = first_term;
                                                    while (true)
                                                    {
                                                        if (!(((index) < (width))))
                                                            break;
#line 1586 "WindowModule.cs"
#line 1586 "WindowModule.cs"
                                                        float* csharp2cuda_temp_49 = &(sum);
#line 1586 "WindowModule.cs"
                                                        float csharp2cuda_temp_50 = *(csharp2cuda_temp_49);
#line 1586 "WindowModule.cs"
                                                        float csharp2cuda_temp_51 = (window)[index];
                                                        (*(csharp2cuda_temp_49) = __fadd_rn(csharp2cuda_temp_50, csharp2cuda_temp_51));
#line 1585 "WindowModule.cs"
                                                        int* csharp2cuda_temp_48 = &(index);
                                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_48));
                                                    }
                                                }
#line 1587 "WindowModule.cs"
                                                if (((source) == (16)))
                                                {
#line 1588 "WindowModule.cs"
#line 1588 "WindowModule.cs"
                                                    float* csharp2cuda_temp_52 = &(value);
#line 1588 "WindowModule.cs"
                                                    float csharp2cuda_temp_53 = __fdiv_rn(sum, ((float)(rows)));
                                                    (*(csharp2cuda_temp_52) = csharp2cuda_temp_53);
                                                }
                                                else
                                                {
#line 1589 "WindowModule.cs"
                                                    if (((source) == (28)))
                                                    {
#line 1590 "WindowModule.cs"
#line 1590 "WindowModule.cs"
                                                        float* csharp2cuda_temp_54 = &(value);
                                                        (*(csharp2cuda_temp_54) = sum);
                                                    }
                                                    else
                                                    {
#line 1591 "WindowModule.cs"
                                                        if (((source) == (36)))
                                                        {
#line 1592 "WindowModule.cs"
#line 1592 "WindowModule.cs"
                                                            float* csharp2cuda_temp_55 = &(value);
#line 1592 "WindowModule.cs"
                                                            float csharp2cuda_temp_56 = __fdiv_rn(mathblocks_natural_logarithm(sum), __fsub_rn(1.0f, order));
                                                            (*(csharp2cuda_temp_55) = csharp2cuda_temp_56);
                                                        }
                                                        else
                                                        {
#line 1594 "WindowModule.cs"
#line 1594 "WindowModule.cs"
                                                            float* csharp2cuda_temp_57 = &(value);
#line 1594 "WindowModule.cs"
                                                            float csharp2cuda_temp_58 = __fdiv_rn(__fsub_rn(1.0f, sum), __fsub_rn(order, 1.0f));
                                                            (*(csharp2cuda_temp_57) = csharp2cuda_temp_58);
                                                        }
                                                    }
                                                }
                                            }
                                        }
                                    }
#line 1596 "WindowModule.cs"
#line 1596 "WindowModule.cs"
                                    bool* csharp2cuda_temp_59 = &(row_valid);
                                    (*(csharp2cuda_temp_59) = isfinite(value));
                                }
                            }
#line 1599 "WindowModule.cs"
#line 1599 "WindowModule.cs"
                            bool* csharp2cuda_temp_60 = &(finite);
#line 1599 "WindowModule.cs"
                            bool csharp2cuda_temp_61;
#line 1599 "WindowModule.cs"
                            if (finite)
                            {
#line 1599 "WindowModule.cs"
                                float csharp2cuda_temp_62 = (a)[end];
#line 1599 "WindowModule.cs"
                                csharp2cuda_temp_61 = isfinite(csharp2cuda_temp_62);
                            }
                            else
                            {
#line 1599 "WindowModule.cs"
                                csharp2cuda_temp_61 = false;
                            }
                            (*(csharp2cuda_temp_60) = csharp2cuda_temp_61);
#line 1600 "WindowModule.cs"
                            if (sibling)
                            {
#line 1601 "WindowModule.cs"
#line 1601 "WindowModule.cs"
                                int* csharp2cuda_temp_63 = &((boolean_result)[end]);
                                (*(csharp2cuda_temp_63) = row_valid);
                            }
                            else
                            {
#line 1603 "WindowModule.cs"
#line 1603 "WindowModule.cs"
                                float* csharp2cuda_temp_64 = &((result)[end]);
#line 1603 "WindowModule.cs"
                                float csharp2cuda_temp_65;
#line 1603 "WindowModule.cs"
                                if (row_valid)
                                {
#line 1603 "WindowModule.cs"
                                    csharp2cuda_temp_65 = value;
                                }
                                else
                                {
#line 1603 "WindowModule.cs"
                                    csharp2cuda_temp_65 = fill;
                                }
                                (*(csharp2cuda_temp_64) = csharp2cuda_temp_65);
                            }
                        }
#line 1538 "WindowModule.cs"
                        int* csharp2cuda_temp_16 = &(end);
#line 1538 "WindowModule.cs"
                        int csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
                        (*(csharp2cuda_temp_16) = csharp2cuda_i32_add(csharp2cuda_temp_17, lanes));
                    }
                }
#line 1605 "WindowModule.cs"
                __syncthreads();
            }
#line 1529 "WindowModule.cs"
            long long* csharp2cuda_temp_8 = &(start_row);
#line 1529 "WindowModule.cs"
            long long csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
            (*(csharp2cuda_temp_8) = csharp2cuda_i64_add(csharp2cuda_temp_9, tile));
        }
    }
#line 1607 "WindowModule.cs"
    if ((!(finite)))
    {
#line 1608 "WindowModule.cs"
        atomicExch(&((output)->valid), 0);
    }
}

#line 712 "WindowModule.cs"
__device__ void mathblocks_window_two_product(float a, float b, float* p, float* e)
#line 714 "WindowModule.cs"
{
#line 715 "WindowModule.cs"
#line 715 "WindowModule.cs"
    float* csharp2cuda_temp_0 = p;
    (*(csharp2cuda_temp_0) = __fmul_rn(a, b));
#line 716 "WindowModule.cs"
    float ah = 0.0f;
#line 717 "WindowModule.cs"
    float al = 0.0f;
#line 718 "WindowModule.cs"
    float bh = 0.0f;
#line 719 "WindowModule.cs"
    float bl = 0.0f;
#line 720 "WindowModule.cs"
#line 720 "WindowModule.cs"
    float* csharp2cuda_temp_1 = &(ah);
#line 720 "WindowModule.cs"
    float* csharp2cuda_temp_2 = &(al);
    mathblocks_window_split(a, csharp2cuda_temp_1, csharp2cuda_temp_2);
#line 721 "WindowModule.cs"
#line 721 "WindowModule.cs"
    float* csharp2cuda_temp_3 = &(bh);
#line 721 "WindowModule.cs"
    float* csharp2cuda_temp_4 = &(bl);
    mathblocks_window_split(b, csharp2cuda_temp_3, csharp2cuda_temp_4);
#line 722 "WindowModule.cs"
#line 722 "WindowModule.cs"
    float* csharp2cuda_temp_5 = e;
#line 722 "WindowModule.cs"
    float csharp2cuda_temp_6 = *(p);
    (*(csharp2cuda_temp_5) = __fadd_rn(__fadd_rn(__fadd_rn(__fsub_rn(__fmul_rn(ah, bh), csharp2cuda_temp_6), __fmul_rn(ah, bl)), __fmul_rn(al, bh)), __fmul_rn(al, bl)));
}

#line 907 "WindowModule.cs"
__device__ void mathblocks_window_two_sum(float a, float b, float* s, float* e)
#line 909 "WindowModule.cs"
{
#line 910 "WindowModule.cs"
#line 910 "WindowModule.cs"
    float* csharp2cuda_temp_0 = s;
    (*(csharp2cuda_temp_0) = __fadd_rn(a, b));
#line 911 "WindowModule.cs"
    float csharp2cuda_temp_1 = *(s);
#line 911 "WindowModule.cs"
    float b_virtual = __fsub_rn(csharp2cuda_temp_1, a);
#line 912 "WindowModule.cs"
    float csharp2cuda_temp_2 = *(s);
#line 912 "WindowModule.cs"
    float a_virtual = __fsub_rn(csharp2cuda_temp_2, b_virtual);
#line 913 "WindowModule.cs"
#line 913 "WindowModule.cs"
    float* csharp2cuda_temp_3 = e;
    (*(csharp2cuda_temp_3) = __fadd_rn(__fsub_rn(a, a_virtual), __fsub_rn(b, b_virtual)));
}

#line 451 "WindowModule.cs"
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
#line 464 "WindowModule.cs"
{
#line 465 "WindowModule.cs"
    switch (source)
    {
#line 467 "WindowModule.cs"
        case 0:
#line 468 "WindowModule.cs"
            {
#line 469 "WindowModule.cs"
                int lag = 0;
#line 470 "WindowModule.cs"
#line 470 "WindowModule.cs"
                float csharp2cuda_temp_0 = (first_parameter)->scalar_value;
#line 470 "WindowModule.cs"
                int* csharp2cuda_temp_1 = &(lag);
#line 470 "WindowModule.cs"
                bool csharp2cuda_temp_2 = mathblocks_sequence_positive_integer(csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 470 "WindowModule.cs"
                bool csharp2cuda_temp_3;
#line 470 "WindowModule.cs"
                if (!((!(csharp2cuda_temp_2))))
                {
#line 470 "WindowModule.cs"
                    csharp2cuda_temp_3 = ((lag) >= (count));
                }
                else
                {
#line 470 "WindowModule.cs"
                    csharp2cuda_temp_3 = true;
                }
                if (csharp2cuda_temp_3)
                {
#line 471 "WindowModule.cs"
                    return false;
                }
#line 472 "WindowModule.cs"
#line 472 "WindowModule.cs"
                float* csharp2cuda_temp_4 = value;
                (*(csharp2cuda_temp_4) = mathblocks_statistics_pearson(a, csharp2cuda_pointer_add(a, lag), csharp2cuda_i32_sub(count, lag)));
#line 473 "WindowModule.cs"
                break;
            }
#line 475 "WindowModule.cs"
        case 1:
#line 476 "WindowModule.cs"
#line 476 "WindowModule.cs"
            float csharp2cuda_temp_5 = (first_parameter)->scalar_value;
            return mathblocks_window_central_moment(a, present, count, rows, csharp2cuda_temp_5, value);
#line 477 "WindowModule.cs"
        case 5:
        case 6:
        case 7:
        case 9:
        case 10:
        case 18:
#line 483 "WindowModule.cs"
            {
#line 484 "WindowModule.cs"
                if (((count) <= (0)))
                {
#line 485 "WindowModule.cs"
                    return false;
                }
#line 486 "WindowModule.cs"
#line 486 "WindowModule.cs"
                bool csharp2cuda_temp_6;
#line 486 "WindowModule.cs"
                if (!(((source) == (10))))
                {
#line 486 "WindowModule.cs"
                    csharp2cuda_temp_6 = ((source) == (18));
                }
                else
                {
#line 486 "WindowModule.cs"
                    csharp2cuda_temp_6 = true;
                }
                if (csharp2cuda_temp_6)
#line 487 "WindowModule.cs"
                {
#line 488 "WindowModule.cs"
                    float covariance = mathblocks_statistics_population_covariance(a, b, count);
#line 489 "WindowModule.cs"
#line 489 "WindowModule.cs"
                    float* csharp2cuda_temp_7 = value;
#line 489 "WindowModule.cs"
                    float csharp2cuda_temp_8;
#line 489 "WindowModule.cs"
                    if (((source) == (10)))
                    {
#line 489 "WindowModule.cs"
                        csharp2cuda_temp_8 = covariance;
                    }
                    else
                    {
#line 489 "WindowModule.cs"
                        csharp2cuda_temp_8 = __fdiv_rn(__fmul_rn(covariance, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
                    }
                    (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
                }
                else
                {
#line 493 "WindowModule.cs"
                    if (((source) == (7)))
#line 494 "WindowModule.cs"
                    {
#line 495 "WindowModule.cs"
#line 495 "WindowModule.cs"
                        float* csharp2cuda_temp_9 = value;
                        (*(csharp2cuda_temp_9) = mathblocks_statistics_linear_slope(a, b, count));
                    }
                    else
                    {
#line 497 "WindowModule.cs"
                        if (((source) == (5)))
#line 498 "WindowModule.cs"
                        {
#line 499 "WindowModule.cs"
#line 499 "WindowModule.cs"
                            float* csharp2cuda_temp_10 = value;
                            (*(csharp2cuda_temp_10) = mathblocks_statistics_linear_intercept(a, b, count));
                        }
                        else
#line 502 "WindowModule.cs"
                        {
#line 503 "WindowModule.cs"
                            float correlation = mathblocks_statistics_pearson(a, b, count);
#line 504 "WindowModule.cs"
#line 504 "WindowModule.cs"
                            float* csharp2cuda_temp_11 = value;
#line 504 "WindowModule.cs"
                            float csharp2cuda_temp_12;
#line 504 "WindowModule.cs"
                            if (((source) == (6)))
                            {
#line 504 "WindowModule.cs"
                                csharp2cuda_temp_12 = __fmul_rn(correlation, correlation);
                            }
                            else
                            {
#line 504 "WindowModule.cs"
                                csharp2cuda_temp_12 = correlation;
                            }
                            (*(csharp2cuda_temp_11) = csharp2cuda_temp_12);
                        }
                    }
                }
#line 506 "WindowModule.cs"
                break;
            }
#line 508 "WindowModule.cs"
        case 11:
        case 12:
#line 510 "WindowModule.cs"
            return mathblocks_statistics_shape_moment_value(a, count, ((source) == (11)), value);
#line 511 "WindowModule.cs"
        case 13:
        case 14:
        case 19:
        case 20:
#line 515 "WindowModule.cs"
            {
#line 516 "WindowModule.cs"
                if (((count) <= (0)))
                {
#line 517 "WindowModule.cs"
                    return false;
                }
#line 518 "WindowModule.cs"
#line 518 "WindowModule.cs"
                bool csharp2cuda_temp_13;
#line 518 "WindowModule.cs"
                if (!(((source) == (13))))
                {
#line 518 "WindowModule.cs"
                    csharp2cuda_temp_13 = ((source) == (19));
                }
                else
                {
#line 518 "WindowModule.cs"
                    csharp2cuda_temp_13 = true;
                }
                if (csharp2cuda_temp_13)
#line 519 "WindowModule.cs"
                {
#line 520 "WindowModule.cs"
#line 520 "WindowModule.cs"
                    float* csharp2cuda_temp_14 = value;
                    (*(csharp2cuda_temp_14) = mathblocks_statistics_standard_deviation(a, count, ((source) == (19))));
#line 521 "WindowModule.cs"
                    break;
                }
#line 523 "WindowModule.cs"
#line 523 "WindowModule.cs"
                float* csharp2cuda_temp_15 = value;
                (*(csharp2cuda_temp_15) = mathblocks_statistics_variance(a, count, ((source) == (20))));
#line 524 "WindowModule.cs"
                break;
            }
#line 526 "WindowModule.cs"
        case 17:
#line 527 "WindowModule.cs"
#line 527 "WindowModule.cs"
            float* csharp2cuda_temp_16 = value;
            (*(csharp2cuda_temp_16) = mathblocks_root_mean_square(a, count));
#line 528 "WindowModule.cs"
            break;
#line 529 "WindowModule.cs"
        case 22:
#line 530 "WindowModule.cs"
            {
#line 531 "WindowModule.cs"
                int slope_count = mathblocks_statistics_pair_slopes(a, b, count, scratch);
#line 532 "WindowModule.cs"
                if (((slope_count) <= (0)))
                {
#line 533 "WindowModule.cs"
                    return false;
                }
#line 534 "WindowModule.cs"
#line 534 "WindowModule.cs"
                float* csharp2cuda_temp_17 = value;
#line 534 "WindowModule.cs"
                float csharp2cuda_temp_18 = mathblocks_window_scratch_median(scratch, slope_count);
                (*(csharp2cuda_temp_17) = csharp2cuda_temp_18);
#line 535 "WindowModule.cs"
                break;
            }
#line 537 "WindowModule.cs"
        case 23:
        case 24:
#line 539 "WindowModule.cs"
            return mathblocks_statistics_weighted_value(a, b, count, count, ((source) == (24)), value);
#line 540 "WindowModule.cs"
        case 25:
#line 541 "WindowModule.cs"
#line 541 "WindowModule.cs"
            float* csharp2cuda_temp_19 = value;
            (*(csharp2cuda_temp_19) = mathblocks_sequence_longest_run_value(flags, count));
#line 542 "WindowModule.cs"
            return true;
#line 543 "WindowModule.cs"
        case 26:
#line 544 "WindowModule.cs"
            return mathblocks_sequence_decline_value(a, count, false, value);
#line 545 "WindowModule.cs"
        case 27:
#line 546 "WindowModule.cs"
            return mathblocks_window_relative_decline(a, present, count, value);
#line 547 "WindowModule.cs"
        case 29:
#line 548 "WindowModule.cs"
            return mathblocks_sequence_variation_value(a, count, 2.0f, false, value);
#line 549 "WindowModule.cs"
        case 31:
#line 550 "WindowModule.cs"
            return mathblocks_sequence_variation_value(a, count, 1.0f, true, value);
#line 551 "WindowModule.cs"
        case 32:
        case 33:
#line 553 "WindowModule.cs"
#line 553 "WindowModule.cs"
            float* csharp2cuda_temp_20 = value;
            (*(csharp2cuda_temp_20) = mathblocks_sequence_sign_change_value(a, count, ((source) == (32))));
#line 554 "WindowModule.cs"
            return true;
#line 555 "WindowModule.cs"
        case 34:
#line 556 "WindowModule.cs"
#line 556 "WindowModule.cs"
            float* csharp2cuda_temp_21 = value;
#line 559 "WindowModule.cs"
            float csharp2cuda_temp_22 = (first_parameter)->scalar_value;
#line 560 "WindowModule.cs"
            int csharp2cuda_temp_23 = (second_parameter)->boolean_value;
            (*(csharp2cuda_temp_21) = mathblocks_sequence_first_passage_value(a, count, csharp2cuda_temp_22, ((csharp2cuda_temp_23) != (0))));
#line 561 "WindowModule.cs"
            return true;
#line 562 "WindowModule.cs"
        case 40:
        case 41:
#line 564 "WindowModule.cs"
            {
#line 565 "WindowModule.cs"
                float sum = mathblocks_compensated_sum(a, count);
#line 566 "WindowModule.cs"
#line 566 "WindowModule.cs"
                float* csharp2cuda_temp_24 = value;
#line 566 "WindowModule.cs"
                float csharp2cuda_temp_25;
#line 566 "WindowModule.cs"
                if (((source) == (41)))
                {
#line 566 "WindowModule.cs"
                    csharp2cuda_temp_25 = __fdiv_rn(sum, ((float)(count)));
                }
                else
                {
#line 566 "WindowModule.cs"
                    csharp2cuda_temp_25 = sum;
                }
                (*(csharp2cuda_temp_24) = csharp2cuda_temp_25);
#line 567 "WindowModule.cs"
                break;
            }
#line 569 "WindowModule.cs"
        case 42:
        case 43:
#line 571 "WindowModule.cs"
            {
#line 572 "WindowModule.cs"
                if (((count) <= (0)))
                {
#line 573 "WindowModule.cs"
                    return false;
                }
#line 574 "WindowModule.cs"
                float selected = (a)[0];
#line 575 "WindowModule.cs"
                {
#line 575 "WindowModule.cs"
                    int index = 1;
                    while (true)
                    {
                        if (!(((index) < (count))))
                            break;
#line 576 "WindowModule.cs"
#line 576 "WindowModule.cs"
                        float* csharp2cuda_temp_27 = &(selected);
#line 576 "WindowModule.cs"
                        float csharp2cuda_temp_28;
#line 576 "WindowModule.cs"
                        if (((source) == (43)))
                        {
#line 577 "WindowModule.cs"
                            float csharp2cuda_temp_29 = (a)[index];
#line 576 "WindowModule.cs"
                            csharp2cuda_temp_28 = mathblocks_maximum(selected, csharp2cuda_temp_29);
                        }
                        else
                        {
#line 578 "WindowModule.cs"
                            float csharp2cuda_temp_30 = (a)[index];
#line 576 "WindowModule.cs"
                            csharp2cuda_temp_28 = mathblocks_minimum(selected, csharp2cuda_temp_30);
                        }
                        (*(csharp2cuda_temp_27) = csharp2cuda_temp_28);
#line 575 "WindowModule.cs"
                        int* csharp2cuda_temp_26 = &(index);
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_26));
                    }
                }
#line 579 "WindowModule.cs"
#line 579 "WindowModule.cs"
                float* csharp2cuda_temp_31 = value;
                (*(csharp2cuda_temp_31) = selected);
#line 580 "WindowModule.cs"
                return true;
            }
#line 582 "WindowModule.cs"
        case 45:
#line 583 "WindowModule.cs"
#line 583 "WindowModule.cs"
            float* csharp2cuda_temp_32 = value;
            (*(csharp2cuda_temp_32) = mathblocks_compensated_absolute_sum(a, count));
#line 584 "WindowModule.cs"
            break;
#line 585 "WindowModule.cs"
        case 46:
#line 586 "WindowModule.cs"
#line 586 "WindowModule.cs"
            float* csharp2cuda_temp_33 = value;
            (*(csharp2cuda_temp_33) = mathblocks_l2_norm(a, count));
#line 587 "WindowModule.cs"
            break;
#line 588 "WindowModule.cs"
        case 49:
        case 50:
#line 590 "WindowModule.cs"
            return mathblocks_vector_arg_extreme_value(a, count, ((source) == (49)), value);
#line 591 "WindowModule.cs"
        case 51:
#line 592 "WindowModule.cs"
#line 592 "WindowModule.cs"
            float* csharp2cuda_temp_34 = value;
            (*(csharp2cuda_temp_34) = mathblocks_vector_rank_at(a, count, csharp2cuda_i32_sub(count, 1)));
#line 593 "WindowModule.cs"
            return true;
#line 594 "WindowModule.cs"
        case 52:
#line 595 "WindowModule.cs"
            return mathblocks_window_standardize_last(a, count, value);
#line 596 "WindowModule.cs"
        default:
#line 597 "WindowModule.cs"
            return false;
    }
#line 599 "WindowModule.cs"
#line 599 "WindowModule.cs"
    float csharp2cuda_temp_35 = *(value);
    return isfinite(csharp2cuda_temp_35);
}