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
static __device__ __forceinline__ T* csharp2cuda_pointer_add(T* pointer, unsigned long long offset)
{
    // int arrives sign-extended and uint zero-extended; the arithmetic wraps in 64 bits.
    unsigned long long address = (unsigned long long)pointer;
    unsigned long long displacement = offset * (unsigned long long)sizeof(T);
    return (T*)(address + displacement);
}

template <typename T>
static __device__ __forceinline__ T* csharp2cuda_pointer_add_reverse(unsigned long long offset, T* pointer)
{
    return csharp2cuda_pointer_add(pointer, offset);
}

template <typename T>
static __device__ __forceinline__ T* csharp2cuda_pointer_sub(T* pointer, unsigned long long offset)
{
    return csharp2cuda_pointer_add(pointer, 0ULL - offset);
}

template <typename T>
static __device__ __forceinline__ T* csharp2cuda_pointer_pre_increment(T*& target)
{
    return target = csharp2cuda_pointer_add(target, 1ULL);
}

template <typename T>
static __device__ __forceinline__ T* csharp2cuda_pointer_post_increment(T*& target)
{
    T* result = target;
    target = csharp2cuda_pointer_add(target, 1ULL);
    return result;
}

template <typename T>
static __device__ __forceinline__ T* csharp2cuda_pointer_pre_decrement(T*& target)
{
    return target = csharp2cuda_pointer_sub(target, 1ULL);
}

template <typename T>
static __device__ __forceinline__ T* csharp2cuda_pointer_post_decrement(T*& target)
{
    T* result = target;
    target = csharp2cuda_pointer_sub(target, 1ULL);
    return result;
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
    {
        __trap();
        return 0;
    }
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
    {
        __trap();
        return 0LL;
    }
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

#line 137 "AdvancedModule.cs"
__device__ void mathblocks_advanced_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 101 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_distribution(const float* values, int count);

#line 92 "AdvancedModule.cs"
__device__ float mathblocks_advanced_factorial(int value);

#line 68 "AdvancedModule.cs"
__device__ int mathblocks_advanced_log_two(int value);

#line 80 "AdvancedModule.cs"
__device__ int mathblocks_advanced_popcount(int value);

#line 62 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_power_of_two(int value);

#line 107 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_transition(
    const float* values,
    int rows,
    int columns);

#line 137 "AdvancedModule.cs"
__device__ void mathblocks_advanced_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 143 "AdvancedModule.cs"
{
    int thread = threadIdx.x;
    MathBlockSlot* csharp2cuda_temp_0;
#line 145 "AdvancedModule.cs"
    if (((input_count) > (0)))
#line 145 "AdvancedModule.cs"
    {
#line 145 "AdvancedModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
#line 145 "AdvancedModule.cs"
    }
#line 145 "AdvancedModule.cs"
    else
#line 145 "AdvancedModule.cs"
    {
#line 145 "AdvancedModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
#line 145 "AdvancedModule.cs"
    }
#line 145 "AdvancedModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
    MathBlockSlot* csharp2cuda_temp_1;
#line 146 "AdvancedModule.cs"
    if (((input_count) > (1)))
#line 146 "AdvancedModule.cs"
    {
#line 146 "AdvancedModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
#line 146 "AdvancedModule.cs"
    }
#line 146 "AdvancedModule.cs"
    else
#line 146 "AdvancedModule.cs"
    {
#line 146 "AdvancedModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
#line 146 "AdvancedModule.cs"
    }
#line 146 "AdvancedModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
    MathBlockSlot* csharp2cuda_temp_2;
#line 147 "AdvancedModule.cs"
    if (((input_count) > (2)))
#line 147 "AdvancedModule.cs"
    {
#line 147 "AdvancedModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
#line 147 "AdvancedModule.cs"
    }
#line 147 "AdvancedModule.cs"
    else
#line 147 "AdvancedModule.cs"
    {
#line 147 "AdvancedModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
#line 147 "AdvancedModule.cs"
    }
#line 147 "AdvancedModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
    MathBlockSlot* csharp2cuda_temp_3;
#line 148 "AdvancedModule.cs"
    if (((input_count) > (3)))
#line 148 "AdvancedModule.cs"
    {
#line 148 "AdvancedModule.cs"
        csharp2cuda_temp_3 = (inputs)[3];
#line 148 "AdvancedModule.cs"
    }
#line 148 "AdvancedModule.cs"
    else
#line 148 "AdvancedModule.cs"
    {
#line 148 "AdvancedModule.cs"
        csharp2cuda_temp_3 = ((MathBlockSlot*)(nullptr));
#line 148 "AdvancedModule.cs"
    }
#line 148 "AdvancedModule.cs"
    const MathBlockSlot* fourth = csharp2cuda_temp_3;
    if (((thread) == (0)))
    {
        float* csharp2cuda_temp_4 = &((output)->scalar_value);
#line 151 "AdvancedModule.cs"
        (*(csharp2cuda_temp_4) = 0.0f);
        int* csharp2cuda_temp_5 = &((output)->boolean_value);
#line 152 "AdvancedModule.cs"
        (*(csharp2cuda_temp_5) = 0);
        int* csharp2cuda_temp_6 = &((output)->rows);
#line 153 "AdvancedModule.cs"
        (*(csharp2cuda_temp_6) = 0);
        int* csharp2cuda_temp_7 = &((output)->count);
#line 154 "AdvancedModule.cs"
        (*(csharp2cuda_temp_7) = 0);
        int* csharp2cuda_temp_8 = &((output)->valid);
#line 155 "AdvancedModule.cs"
        (*(csharp2cuda_temp_8) = 1);
        {
#line 156 "AdvancedModule.cs"
            int index = 0;
#line 156 "AdvancedModule.cs"
            while (true)
#line 156 "AdvancedModule.cs"
            {
#line 156 "AdvancedModule.cs"
                if (!(((index) < (input_count))))
#line 156 "AdvancedModule.cs"
                    break;
                MathBlockSlot* csharp2cuda_temp_10 = (inputs)[index];
#line 157 "AdvancedModule.cs"
                bool csharp2cuda_temp_11;
#line 157 "AdvancedModule.cs"
                if (!(((((void*)(csharp2cuda_temp_10))) == (((void*)(nullptr))))))
#line 157 "AdvancedModule.cs"
                {
#line 157 "AdvancedModule.cs"
                    MathBlockSlot* csharp2cuda_temp_12 = (inputs)[index];
#line 157 "AdvancedModule.cs"
                    bool csharp2cuda_temp_13 = (csharp2cuda_temp_12)->valid;
#line 157 "AdvancedModule.cs"
                    csharp2cuda_temp_11 = (!(csharp2cuda_temp_13));
#line 157 "AdvancedModule.cs"
                }
#line 157 "AdvancedModule.cs"
                else
#line 157 "AdvancedModule.cs"
                {
#line 157 "AdvancedModule.cs"
                    csharp2cuda_temp_11 = true;
#line 157 "AdvancedModule.cs"
                }
#line 157 "AdvancedModule.cs"
                if (csharp2cuda_temp_11)
#line 157 "AdvancedModule.cs"
                {
#line 157 "AdvancedModule.cs"
                    int* csharp2cuda_temp_14 = &((output)->valid);
#line 157 "AdvancedModule.cs"
                    (*(csharp2cuda_temp_14) = 0);
#line 157 "AdvancedModule.cs"
                }
#line 156 "AdvancedModule.cs"
                int* csharp2cuda_temp_9 = &(index);
#line 156 "AdvancedModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
#line 156 "AdvancedModule.cs"
            }
#line 156 "AdvancedModule.cs"
        }
#line 150 "AdvancedModule.cs"
    }
#line 159 "AdvancedModule.cs"
    __syncthreads();
    bool csharp2cuda_temp_15 = (output)->valid;
#line 160 "AdvancedModule.cs"
    if ((!(csharp2cuda_temp_15)))
#line 160 "AdvancedModule.cs"
    {
        return;
#line 160 "AdvancedModule.cs"
    }
#line 163 "AdvancedModule.cs"
    float* csharp2cuda_temp_16;
#line 163 "AdvancedModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
#line 163 "AdvancedModule.cs"
    {
#line 163 "AdvancedModule.cs"
        csharp2cuda_temp_16 = ((float*)(nullptr));
#line 163 "AdvancedModule.cs"
    }
#line 163 "AdvancedModule.cs"
    else
#line 163 "AdvancedModule.cs"
    {
#line 163 "AdvancedModule.cs"
        unsigned long long csharp2cuda_temp_17 = (first)->data_pointer;
#line 163 "AdvancedModule.cs"
        csharp2cuda_temp_16 = ((float*)(csharp2cuda_temp_17));
#line 163 "AdvancedModule.cs"
    }
#line 163 "AdvancedModule.cs"
    const float* a = csharp2cuda_temp_16;
    float* csharp2cuda_temp_18;
#line 164 "AdvancedModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
#line 164 "AdvancedModule.cs"
    {
#line 164 "AdvancedModule.cs"
        csharp2cuda_temp_18 = ((float*)(nullptr));
#line 164 "AdvancedModule.cs"
    }
#line 164 "AdvancedModule.cs"
    else
#line 164 "AdvancedModule.cs"
    {
#line 164 "AdvancedModule.cs"
        unsigned long long csharp2cuda_temp_19 = (second)->data_pointer;
#line 164 "AdvancedModule.cs"
        csharp2cuda_temp_18 = ((float*)(csharp2cuda_temp_19));
#line 164 "AdvancedModule.cs"
    }
#line 164 "AdvancedModule.cs"
    const float* b = csharp2cuda_temp_18;
    float* csharp2cuda_temp_20;
#line 165 "AdvancedModule.cs"
    if (((((void*)(third))) == (((void*)(nullptr)))))
#line 165 "AdvancedModule.cs"
    {
#line 165 "AdvancedModule.cs"
        csharp2cuda_temp_20 = ((float*)(nullptr));
#line 165 "AdvancedModule.cs"
    }
#line 165 "AdvancedModule.cs"
    else
#line 165 "AdvancedModule.cs"
    {
#line 165 "AdvancedModule.cs"
        unsigned long long csharp2cuda_temp_21 = (third)->data_pointer;
#line 165 "AdvancedModule.cs"
        csharp2cuda_temp_20 = ((float*)(csharp2cuda_temp_21));
#line 165 "AdvancedModule.cs"
    }
#line 165 "AdvancedModule.cs"
    const float* c = csharp2cuda_temp_20;
    unsigned long long csharp2cuda_temp_22 = (output)->data_pointer;
#line 166 "AdvancedModule.cs"
    float* result = ((float*)(csharp2cuda_temp_22));
    unsigned long long csharp2cuda_temp_23 = (output)->scratch_pointer;
#line 167 "AdvancedModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_23));
#line 174 "AdvancedModule.cs"
    bool csharp2cuda_temp_24;
#line 174 "AdvancedModule.cs"
    if (!(((opcode) == (4))))
#line 174 "AdvancedModule.cs"
    {
#line 174 "AdvancedModule.cs"
        csharp2cuda_temp_24 = ((opcode) == (5));
#line 174 "AdvancedModule.cs"
    }
#line 174 "AdvancedModule.cs"
    else
#line 174 "AdvancedModule.cs"
    {
#line 174 "AdvancedModule.cs"
        csharp2cuda_temp_24 = true;
#line 174 "AdvancedModule.cs"
    }
#line 174 "AdvancedModule.cs"
    if (csharp2cuda_temp_24)
    {
        int csharp2cuda_temp_25 = (first)->count;
#line 176 "AdvancedModule.cs"
        bool csharp2cuda_temp_26;
#line 176 "AdvancedModule.cs"
        if (!(((csharp2cuda_temp_25) <= (0))))
#line 176 "AdvancedModule.cs"
        {
#line 176 "AdvancedModule.cs"
            int csharp2cuda_temp_27 = (first)->count;
#line 176 "AdvancedModule.cs"
            int csharp2cuda_temp_28 = (second)->count;
#line 176 "AdvancedModule.cs"
            csharp2cuda_temp_26 = ((csharp2cuda_temp_27) != (csharp2cuda_temp_28));
#line 176 "AdvancedModule.cs"
        }
#line 176 "AdvancedModule.cs"
        else
#line 176 "AdvancedModule.cs"
        {
#line 176 "AdvancedModule.cs"
            csharp2cuda_temp_26 = true;
#line 176 "AdvancedModule.cs"
        }
#line 176 "AdvancedModule.cs"
        bool csharp2cuda_temp_29;
#line 176 "AdvancedModule.cs"
        if (!(csharp2cuda_temp_26))
#line 176 "AdvancedModule.cs"
        {
#line 176 "AdvancedModule.cs"
            float csharp2cuda_temp_30 = (fourth)->scalar_value;
#line 176 "AdvancedModule.cs"
            csharp2cuda_temp_29 = ((csharp2cuda_temp_30) < (0.0f));
#line 176 "AdvancedModule.cs"
        }
#line 176 "AdvancedModule.cs"
        else
#line 176 "AdvancedModule.cs"
        {
#line 176 "AdvancedModule.cs"
            csharp2cuda_temp_29 = true;
#line 176 "AdvancedModule.cs"
        }
#line 176 "AdvancedModule.cs"
        bool lipschitz_invalid = csharp2cuda_temp_29;
        bool csharp2cuda_temp_31;
#line 177 "AdvancedModule.cs"
        if ((!(lipschitz_invalid)))
#line 177 "AdvancedModule.cs"
        {
#line 177 "AdvancedModule.cs"
            int csharp2cuda_temp_32 = (third)->count;
#line 177 "AdvancedModule.cs"
            csharp2cuda_temp_31 = mathblocks_result_fits(output, ((long long)(csharp2cuda_temp_32)));
#line 177 "AdvancedModule.cs"
        }
#line 177 "AdvancedModule.cs"
        else
#line 177 "AdvancedModule.cs"
        {
#line 177 "AdvancedModule.cs"
            csharp2cuda_temp_31 = false;
#line 177 "AdvancedModule.cs"
        }
#line 177 "AdvancedModule.cs"
        if (csharp2cuda_temp_31)
        {
            {
#line 179 "AdvancedModule.cs"
                int query = thread;
#line 179 "AdvancedModule.cs"
                while (true)
#line 179 "AdvancedModule.cs"
                {
#line 179 "AdvancedModule.cs"
                    int csharp2cuda_temp_35 = (third)->count;
#line 179 "AdvancedModule.cs"
                    if (!(((query) < (csharp2cuda_temp_35))))
#line 179 "AdvancedModule.cs"
                        break;
                    {
                        float csharp2cuda_temp_36;
#line 181 "AdvancedModule.cs"
                        if (((opcode) == (4)))
#line 181 "AdvancedModule.cs"
                        {
#line 181 "AdvancedModule.cs"
                            csharp2cuda_temp_36 = mathblocks_positive_infinity();
#line 181 "AdvancedModule.cs"
                        }
#line 181 "AdvancedModule.cs"
                        else
#line 181 "AdvancedModule.cs"
                        {
#line 181 "AdvancedModule.cs"
                            csharp2cuda_temp_36 = (-(mathblocks_positive_infinity()));
#line 181 "AdvancedModule.cs"
                        }
#line 181 "AdvancedModule.cs"
                        float selected = csharp2cuda_temp_36;
#line 184 "AdvancedModule.cs"
                        {
#line 184 "AdvancedModule.cs"
                            int index = 0;
#line 184 "AdvancedModule.cs"
                            while (true)
#line 184 "AdvancedModule.cs"
                            {
#line 184 "AdvancedModule.cs"
                                int csharp2cuda_temp_38 = (first)->count;
#line 184 "AdvancedModule.cs"
                                if (!(((index) < (csharp2cuda_temp_38))))
#line 184 "AdvancedModule.cs"
                                    break;
                                {
                                    float csharp2cuda_temp_39;
#line 186 "AdvancedModule.cs"
                                    if (((opcode) == (4)))
#line 186 "AdvancedModule.cs"
                                    {
                                        float csharp2cuda_temp_40 = (b)[index];
#line 187 "AdvancedModule.cs"
                                        float csharp2cuda_temp_41 = (fourth)->scalar_value;
#line 187 "AdvancedModule.cs"
                                        float csharp2cuda_temp_42 = (c)[query];
#line 187 "AdvancedModule.cs"
                                        float csharp2cuda_temp_43 = (a)[index];
#line 186 "AdvancedModule.cs"
                                        csharp2cuda_temp_39 = __fadd_rn(csharp2cuda_temp_40, __fmul_rn(csharp2cuda_temp_41, fabsf(__fsub_rn(csharp2cuda_temp_42, csharp2cuda_temp_43))));
#line 186 "AdvancedModule.cs"
                                    }
#line 186 "AdvancedModule.cs"
                                    else
#line 186 "AdvancedModule.cs"
                                    {
#line 188 "AdvancedModule.cs"
                                        float csharp2cuda_temp_44 = (b)[index];
#line 188 "AdvancedModule.cs"
                                        float csharp2cuda_temp_45 = (fourth)->scalar_value;
#line 188 "AdvancedModule.cs"
                                        float csharp2cuda_temp_46 = (c)[query];
#line 188 "AdvancedModule.cs"
                                        float csharp2cuda_temp_47 = (a)[index];
#line 186 "AdvancedModule.cs"
                                        csharp2cuda_temp_39 = __fsub_rn(csharp2cuda_temp_44, __fmul_rn(csharp2cuda_temp_45, fabsf(__fsub_rn(csharp2cuda_temp_46, csharp2cuda_temp_47))));
#line 186 "AdvancedModule.cs"
                                    }
#line 186 "AdvancedModule.cs"
                                    float candidate = csharp2cuda_temp_39;
#line 191 "AdvancedModule.cs"
                                    float* csharp2cuda_temp_48 = &(selected);
#line 191 "AdvancedModule.cs"
                                    float csharp2cuda_temp_49;
#line 191 "AdvancedModule.cs"
                                    if (((opcode) == (4)))
#line 191 "AdvancedModule.cs"
                                    {
#line 191 "AdvancedModule.cs"
                                        csharp2cuda_temp_49 = mathblocks_minimum(selected, candidate);
#line 191 "AdvancedModule.cs"
                                    }
#line 191 "AdvancedModule.cs"
                                    else
#line 191 "AdvancedModule.cs"
                                    {
#line 191 "AdvancedModule.cs"
                                        csharp2cuda_temp_49 = mathblocks_maximum(selected, candidate);
#line 191 "AdvancedModule.cs"
                                    }
#line 191 "AdvancedModule.cs"
                                    (*(csharp2cuda_temp_48) = csharp2cuda_temp_49);
#line 185 "AdvancedModule.cs"
                                }
#line 184 "AdvancedModule.cs"
                                int* csharp2cuda_temp_37 = &(index);
#line 184 "AdvancedModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_37));
#line 184 "AdvancedModule.cs"
                            }
#line 184 "AdvancedModule.cs"
                        }
#line 195 "AdvancedModule.cs"
                        float* csharp2cuda_temp_50 = &((result)[query]);
#line 195 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_50) = selected);
#line 180 "AdvancedModule.cs"
                    }
#line 179 "AdvancedModule.cs"
                    int* csharp2cuda_temp_33 = &(query);
#line 179 "AdvancedModule.cs"
                    int csharp2cuda_temp_34 = *(csharp2cuda_temp_33);
#line 179 "AdvancedModule.cs"
                    (*(csharp2cuda_temp_33) = csharp2cuda_i32_add(csharp2cuda_temp_34, blockDim.x));
#line 179 "AdvancedModule.cs"
                }
#line 179 "AdvancedModule.cs"
            }
#line 178 "AdvancedModule.cs"
        }
#line 198 "AdvancedModule.cs"
        __syncthreads();
#line 175 "AdvancedModule.cs"
    }
#line 201 "AdvancedModule.cs"
    if (((thread) == (0)))
    {
        switch (opcode)
#line 203 "AdvancedModule.cs"
        {
#line 205 "AdvancedModule.cs"
            case 0:
#line 205 "AdvancedModule.cs"
                {
#line 207 "AdvancedModule.cs"
                    int csharp2cuda_temp_51 = (first)->count;
#line 207 "AdvancedModule.cs"
                    bool csharp2cuda_temp_52;
#line 207 "AdvancedModule.cs"
                    if (!(((csharp2cuda_temp_51) > (mathblocks_limit_choquet_player_count()))))
#line 207 "AdvancedModule.cs"
                    {
                        int csharp2cuda_temp_53 = (second)->count;
#line 208 "AdvancedModule.cs"
                        int csharp2cuda_temp_54 = (first)->count;
#line 207 "AdvancedModule.cs"
                        csharp2cuda_temp_52 = ((csharp2cuda_temp_53) != (csharp2cuda_i32_shl(1, csharp2cuda_temp_54)));
#line 207 "AdvancedModule.cs"
                    }
#line 207 "AdvancedModule.cs"
                    else
#line 207 "AdvancedModule.cs"
                    {
#line 207 "AdvancedModule.cs"
                        csharp2cuda_temp_52 = true;
#line 207 "AdvancedModule.cs"
                    }
#line 207 "AdvancedModule.cs"
                    bool csharp2cuda_temp_55;
#line 207 "AdvancedModule.cs"
                    if (!(csharp2cuda_temp_52))
#line 207 "AdvancedModule.cs"
                    {
                        bool csharp2cuda_temp_56;
#line 208 "AdvancedModule.cs"
                        if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 208 "AdvancedModule.cs"
                        {
#line 208 "AdvancedModule.cs"
                            int csharp2cuda_temp_57 = (first)->count;
#line 208 "AdvancedModule.cs"
                            csharp2cuda_temp_56 = ((csharp2cuda_temp_57) > (0));
#line 208 "AdvancedModule.cs"
                        }
#line 208 "AdvancedModule.cs"
                        else
#line 208 "AdvancedModule.cs"
                        {
#line 208 "AdvancedModule.cs"
                            csharp2cuda_temp_56 = false;
#line 208 "AdvancedModule.cs"
                        }
#line 207 "AdvancedModule.cs"
                        csharp2cuda_temp_55 = csharp2cuda_temp_56;
#line 207 "AdvancedModule.cs"
                    }
#line 207 "AdvancedModule.cs"
                    else
#line 207 "AdvancedModule.cs"
                    {
#line 207 "AdvancedModule.cs"
                        csharp2cuda_temp_55 = true;
#line 207 "AdvancedModule.cs"
                    }
#line 207 "AdvancedModule.cs"
                    if (csharp2cuda_temp_55)
#line 209 "AdvancedModule.cs"
                    {
                        int* csharp2cuda_temp_58 = &((output)->valid);
#line 210 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_58) = 0);
                        break;
#line 209 "AdvancedModule.cs"
                    }
#line 213 "AdvancedModule.cs"
                    {
#line 213 "AdvancedModule.cs"
                        int index = 0;
#line 213 "AdvancedModule.cs"
                        while (true)
#line 213 "AdvancedModule.cs"
                        {
#line 213 "AdvancedModule.cs"
                            int csharp2cuda_temp_60 = (first)->count;
#line 213 "AdvancedModule.cs"
                            if (!(((index) < (csharp2cuda_temp_60))))
#line 213 "AdvancedModule.cs"
                                break;
                            {
                                float csharp2cuda_temp_61 = (a)[index];
#line 215 "AdvancedModule.cs"
                                if (((csharp2cuda_temp_61) < (0.0f)))
                                {
                                    int* csharp2cuda_temp_62 = &((output)->valid);
#line 217 "AdvancedModule.cs"
                                    (*(csharp2cuda_temp_62) = 0);
                                    break;
#line 216 "AdvancedModule.cs"
                                }
#line 220 "AdvancedModule.cs"
                                int position = index;
                                while (true)
#line 221 "AdvancedModule.cs"
                                {
#line 221 "AdvancedModule.cs"
                                    bool csharp2cuda_temp_63;
#line 221 "AdvancedModule.cs"
                                    if (((position) > (0)))
#line 221 "AdvancedModule.cs"
                                    {
#line 221 "AdvancedModule.cs"
                                        float csharp2cuda_temp_64 = (scratch)[csharp2cuda_i32_sub(position, 1)];
#line 221 "AdvancedModule.cs"
                                        float csharp2cuda_temp_65 = (a)[csharp2cuda_f64_to_i32(csharp2cuda_temp_64)];
#line 221 "AdvancedModule.cs"
                                        float csharp2cuda_temp_66 = (a)[index];
#line 221 "AdvancedModule.cs"
                                        csharp2cuda_temp_63 = ((csharp2cuda_temp_65) > (csharp2cuda_temp_66));
#line 221 "AdvancedModule.cs"
                                    }
#line 221 "AdvancedModule.cs"
                                    else
#line 221 "AdvancedModule.cs"
                                    {
#line 221 "AdvancedModule.cs"
                                        csharp2cuda_temp_63 = false;
#line 221 "AdvancedModule.cs"
                                    }
#line 221 "AdvancedModule.cs"
                                    if (!(csharp2cuda_temp_63))
#line 221 "AdvancedModule.cs"
                                        break;
                                    {
                                        float* csharp2cuda_temp_67 = &((scratch)[position]);
#line 223 "AdvancedModule.cs"
                                        float csharp2cuda_temp_68 = (scratch)[csharp2cuda_i32_sub(position, 1)];
#line 223 "AdvancedModule.cs"
                                        (*(csharp2cuda_temp_67) = csharp2cuda_temp_68);
                                        int* csharp2cuda_temp_69 = &(position);
#line 224 "AdvancedModule.cs"
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_69));
#line 222 "AdvancedModule.cs"
                                    }
#line 221 "AdvancedModule.cs"
                                }
#line 226 "AdvancedModule.cs"
                                float* csharp2cuda_temp_70 = &((scratch)[position]);
#line 226 "AdvancedModule.cs"
                                (*(csharp2cuda_temp_70) = ((float)(index)));
#line 214 "AdvancedModule.cs"
                            }
#line 213 "AdvancedModule.cs"
                            int* csharp2cuda_temp_59 = &(index);
#line 213 "AdvancedModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_59));
#line 213 "AdvancedModule.cs"
                        }
#line 213 "AdvancedModule.cs"
                    }
#line 228 "AdvancedModule.cs"
                    if ((output)->valid)
                    {
                        float total = 0.0f;
                        float previous = 0.0f;
                        {
#line 232 "AdvancedModule.cs"
                            int position = 0;
#line 232 "AdvancedModule.cs"
                            while (true)
#line 232 "AdvancedModule.cs"
                            {
#line 232 "AdvancedModule.cs"
                                int csharp2cuda_temp_72 = (first)->count;
#line 232 "AdvancedModule.cs"
                                if (!(((position) < (csharp2cuda_temp_72))))
#line 232 "AdvancedModule.cs"
                                    break;
                                {
                                    int coalition = 0;
                                    {
#line 235 "AdvancedModule.cs"
                                        int index = position;
#line 235 "AdvancedModule.cs"
                                        while (true)
#line 235 "AdvancedModule.cs"
                                        {
#line 235 "AdvancedModule.cs"
                                            int csharp2cuda_temp_74 = (first)->count;
#line 235 "AdvancedModule.cs"
                                            if (!(((index) < (csharp2cuda_temp_74))))
#line 235 "AdvancedModule.cs"
                                                break;
                                            int* csharp2cuda_temp_75 = &(coalition);
#line 236 "AdvancedModule.cs"
                                            int csharp2cuda_temp_76 = *(csharp2cuda_temp_75);
#line 236 "AdvancedModule.cs"
                                            float csharp2cuda_temp_77 = (scratch)[index];
#line 236 "AdvancedModule.cs"
                                            (*(csharp2cuda_temp_75) = csharp2cuda_i32_or(csharp2cuda_temp_76, csharp2cuda_i32_shl(1, csharp2cuda_f64_to_i32(csharp2cuda_temp_77))));
#line 235 "AdvancedModule.cs"
                                            int* csharp2cuda_temp_73 = &(index);
#line 235 "AdvancedModule.cs"
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_73));
#line 235 "AdvancedModule.cs"
                                        }
#line 235 "AdvancedModule.cs"
                                    }
#line 237 "AdvancedModule.cs"
                                    float csharp2cuda_temp_78 = (scratch)[position];
#line 237 "AdvancedModule.cs"
                                    int ordered = csharp2cuda_f64_to_i32(csharp2cuda_temp_78);
                                    float* csharp2cuda_temp_79 = &(total);
#line 238 "AdvancedModule.cs"
                                    float csharp2cuda_temp_80 = *(csharp2cuda_temp_79);
#line 238 "AdvancedModule.cs"
                                    float csharp2cuda_temp_81 = (a)[ordered];
#line 238 "AdvancedModule.cs"
                                    float csharp2cuda_temp_82 = (b)[coalition];
#line 238 "AdvancedModule.cs"
                                    (*(csharp2cuda_temp_79) = __fadd_rn(csharp2cuda_temp_80, __fmul_rn(__fsub_rn(csharp2cuda_temp_81, previous), csharp2cuda_temp_82)));
                                    float* csharp2cuda_temp_83 = &(previous);
#line 239 "AdvancedModule.cs"
                                    float csharp2cuda_temp_84 = (a)[ordered];
#line 239 "AdvancedModule.cs"
                                    (*(csharp2cuda_temp_83) = csharp2cuda_temp_84);
#line 233 "AdvancedModule.cs"
                                }
#line 232 "AdvancedModule.cs"
                                int* csharp2cuda_temp_71 = &(position);
#line 232 "AdvancedModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_71));
#line 232 "AdvancedModule.cs"
                            }
#line 232 "AdvancedModule.cs"
                        }
#line 241 "AdvancedModule.cs"
                        float* csharp2cuda_temp_85 = &((output)->scalar_value);
#line 241 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_85) = total);
#line 229 "AdvancedModule.cs"
                    }
#line 243 "AdvancedModule.cs"
                    break;
#line 205 "AdvancedModule.cs"
                }
#line 244 "AdvancedModule.cs"
            case 1:
#line 244 "AdvancedModule.cs"
                {
                    int csharp2cuda_temp_86 = (first)->count;
#line 245 "AdvancedModule.cs"
                    bool csharp2cuda_temp_87;
#line 245 "AdvancedModule.cs"
                    if (!((!(mathblocks_advanced_power_of_two(csharp2cuda_temp_86)))))
#line 245 "AdvancedModule.cs"
                    {
#line 245 "AdvancedModule.cs"
                        int csharp2cuda_temp_88 = (first)->count;
#line 245 "AdvancedModule.cs"
                        csharp2cuda_temp_87 = ((csharp2cuda_temp_88) > (mathblocks_limit_submodular_set_function_values()));
#line 245 "AdvancedModule.cs"
                    }
#line 245 "AdvancedModule.cs"
                    else
#line 245 "AdvancedModule.cs"
                    {
#line 245 "AdvancedModule.cs"
                        csharp2cuda_temp_87 = true;
#line 245 "AdvancedModule.cs"
                    }
#line 245 "AdvancedModule.cs"
                    if (csharp2cuda_temp_87)
                    {
                        int* csharp2cuda_temp_89 = &((output)->valid);
#line 247 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_89) = 0);
                        break;
#line 246 "AdvancedModule.cs"
                    }
#line 250 "AdvancedModule.cs"
                    int* csharp2cuda_temp_90 = &((output)->boolean_value);
#line 250 "AdvancedModule.cs"
                    (*(csharp2cuda_temp_90) = 1);
                    {
#line 251 "AdvancedModule.cs"
                        int left = 0;
#line 251 "AdvancedModule.cs"
                        while (true)
#line 251 "AdvancedModule.cs"
                        {
#line 251 "AdvancedModule.cs"
                            int csharp2cuda_temp_92 = (first)->count;
#line 251 "AdvancedModule.cs"
                            bool csharp2cuda_temp_93;
#line 251 "AdvancedModule.cs"
                            if (((left) < (csharp2cuda_temp_92)))
#line 251 "AdvancedModule.cs"
                            {
#line 251 "AdvancedModule.cs"
                                csharp2cuda_temp_93 = (output)->boolean_value;
#line 251 "AdvancedModule.cs"
                            }
#line 251 "AdvancedModule.cs"
                            else
#line 251 "AdvancedModule.cs"
                            {
#line 251 "AdvancedModule.cs"
                                csharp2cuda_temp_93 = false;
#line 251 "AdvancedModule.cs"
                            }
#line 251 "AdvancedModule.cs"
                            if (!(csharp2cuda_temp_93))
#line 251 "AdvancedModule.cs"
                                break;
                            {
#line 252 "AdvancedModule.cs"
                                int right = 0;
#line 252 "AdvancedModule.cs"
                                while (true)
#line 252 "AdvancedModule.cs"
                                {
#line 252 "AdvancedModule.cs"
                                    int csharp2cuda_temp_95 = (first)->count;
#line 252 "AdvancedModule.cs"
                                    if (!(((right) < (csharp2cuda_temp_95))))
#line 252 "AdvancedModule.cs"
                                        break;
                                    float csharp2cuda_temp_96 = (a)[left];
#line 253 "AdvancedModule.cs"
                                    float csharp2cuda_temp_97 = (a)[right];
#line 253 "AdvancedModule.cs"
                                    float csharp2cuda_temp_98 = (a)[csharp2cuda_i32_or(left, right)];
#line 253 "AdvancedModule.cs"
                                    float csharp2cuda_temp_99 = (a)[csharp2cuda_i32_and(left, right)];
#line 253 "AdvancedModule.cs"
                                    if (((__fadd_rn(csharp2cuda_temp_96, csharp2cuda_temp_97)) < (__fadd_rn(csharp2cuda_temp_98, csharp2cuda_temp_99))))
                                    {
                                        int* csharp2cuda_temp_100 = &((output)->boolean_value);
#line 255 "AdvancedModule.cs"
                                        (*(csharp2cuda_temp_100) = 0);
                                        break;
#line 254 "AdvancedModule.cs"
                                    }
#line 252 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_94 = &(right);
#line 252 "AdvancedModule.cs"
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_94));
#line 252 "AdvancedModule.cs"
                                }
#line 252 "AdvancedModule.cs"
                            }
#line 251 "AdvancedModule.cs"
                            int* csharp2cuda_temp_91 = &(left);
#line 251 "AdvancedModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_91));
#line 251 "AdvancedModule.cs"
                        }
#line 251 "AdvancedModule.cs"
                    }
#line 258 "AdvancedModule.cs"
                    break;
#line 244 "AdvancedModule.cs"
                }
#line 259 "AdvancedModule.cs"
            case 2:
#line 259 "AdvancedModule.cs"
                {
                    int csharp2cuda_temp_101 = (first)->count;
#line 260 "AdvancedModule.cs"
                    bool csharp2cuda_temp_102 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_101);
#line 260 "AdvancedModule.cs"
                    if ((!(csharp2cuda_temp_102)))
#line 260 "AdvancedModule.cs"
                    {
                        break;
#line 260 "AdvancedModule.cs"
                    }
#line 262 "AdvancedModule.cs"
                    int csharp2cuda_temp_103 = (first)->count;
#line 262 "AdvancedModule.cs"
                    if ((!(mathblocks_advanced_power_of_two(csharp2cuda_temp_103))))
                    {
                        int* csharp2cuda_temp_104 = &((output)->valid);
#line 264 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_104) = 0);
                        break;
#line 263 "AdvancedModule.cs"
                    }
#line 267 "AdvancedModule.cs"
                    {
#line 267 "AdvancedModule.cs"
                        int index = 0;
#line 267 "AdvancedModule.cs"
                        while (true)
#line 267 "AdvancedModule.cs"
                        {
#line 267 "AdvancedModule.cs"
                            int csharp2cuda_temp_106 = (first)->count;
#line 267 "AdvancedModule.cs"
                            if (!(((index) < (csharp2cuda_temp_106))))
#line 267 "AdvancedModule.cs"
                                break;
                            float* csharp2cuda_temp_107 = &((result)[index]);
#line 268 "AdvancedModule.cs"
                            float csharp2cuda_temp_108 = (a)[index];
#line 268 "AdvancedModule.cs"
                            (*(csharp2cuda_temp_107) = csharp2cuda_temp_108);
#line 267 "AdvancedModule.cs"
                            int* csharp2cuda_temp_105 = &(index);
#line 267 "AdvancedModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_105));
#line 267 "AdvancedModule.cs"
                        }
#line 267 "AdvancedModule.cs"
                    }
#line 269 "AdvancedModule.cs"
                    {
#line 269 "AdvancedModule.cs"
                        int bit = 0;
#line 269 "AdvancedModule.cs"
                        while (true)
#line 269 "AdvancedModule.cs"
                        {
#line 269 "AdvancedModule.cs"
                            int csharp2cuda_temp_110 = (first)->count;
#line 269 "AdvancedModule.cs"
                            if (!(((bit) < (mathblocks_advanced_log_two(csharp2cuda_temp_110)))))
#line 269 "AdvancedModule.cs"
                                break;
                            {
#line 270 "AdvancedModule.cs"
                                int mask = 0;
#line 270 "AdvancedModule.cs"
                                while (true)
#line 270 "AdvancedModule.cs"
                                {
#line 270 "AdvancedModule.cs"
                                    int csharp2cuda_temp_112 = (first)->count;
#line 270 "AdvancedModule.cs"
                                    if (!(((mask) < (csharp2cuda_temp_112))))
#line 270 "AdvancedModule.cs"
                                        break;
                                    if (((csharp2cuda_i32_and(mask, csharp2cuda_i32_shl(1, bit))) != (0)))
#line 271 "AdvancedModule.cs"
                                    {
                                        float* csharp2cuda_temp_113 = &((result)[mask]);
#line 272 "AdvancedModule.cs"
                                        float csharp2cuda_temp_114 = *(csharp2cuda_temp_113);
#line 272 "AdvancedModule.cs"
                                        float csharp2cuda_temp_115 = (result)[csharp2cuda_i32_xor(mask, csharp2cuda_i32_shl(1, bit))];
#line 272 "AdvancedModule.cs"
                                        (*(csharp2cuda_temp_113) = __fsub_rn(csharp2cuda_temp_114, csharp2cuda_temp_115));
#line 271 "AdvancedModule.cs"
                                    }
#line 270 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_111 = &(mask);
#line 270 "AdvancedModule.cs"
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_111));
#line 270 "AdvancedModule.cs"
                                }
#line 270 "AdvancedModule.cs"
                            }
#line 269 "AdvancedModule.cs"
                            int* csharp2cuda_temp_109 = &(bit);
#line 269 "AdvancedModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_109));
#line 269 "AdvancedModule.cs"
                        }
#line 269 "AdvancedModule.cs"
                    }
#line 273 "AdvancedModule.cs"
                    break;
#line 259 "AdvancedModule.cs"
                }
#line 274 "AdvancedModule.cs"
            case 3:
#line 274 "AdvancedModule.cs"
                {
                    int csharp2cuda_temp_116 = (first)->count;
#line 275 "AdvancedModule.cs"
                    bool csharp2cuda_temp_117;
#line 275 "AdvancedModule.cs"
                    if (!((!(mathblocks_advanced_power_of_two(csharp2cuda_temp_116)))))
#line 275 "AdvancedModule.cs"
                    {
#line 275 "AdvancedModule.cs"
                        int csharp2cuda_temp_118 = (first)->count;
#line 275 "AdvancedModule.cs"
                        csharp2cuda_temp_117 = ((csharp2cuda_temp_118) > (mathblocks_limit_shapley_coalition_values()));
#line 275 "AdvancedModule.cs"
                    }
#line 275 "AdvancedModule.cs"
                    else
#line 275 "AdvancedModule.cs"
                    {
#line 275 "AdvancedModule.cs"
                        csharp2cuda_temp_117 = true;
#line 275 "AdvancedModule.cs"
                    }
#line 275 "AdvancedModule.cs"
                    if (csharp2cuda_temp_117)
                    {
                        int* csharp2cuda_temp_119 = &((output)->valid);
#line 277 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_119) = 0);
                        break;
#line 276 "AdvancedModule.cs"
                    }
#line 280 "AdvancedModule.cs"
                    {
                        int csharp2cuda_temp_120 = (first)->count;
#line 281 "AdvancedModule.cs"
                        int player_count = mathblocks_advanced_log_two(csharp2cuda_temp_120);
                        bool csharp2cuda_temp_121 = mathblocks_sequence_set_vector_shape(output, player_count);
#line 282 "AdvancedModule.cs"
                        if ((!(csharp2cuda_temp_121)))
#line 282 "AdvancedModule.cs"
                        {
                            break;
#line 282 "AdvancedModule.cs"
                        }
#line 284 "AdvancedModule.cs"
                        float denominator = mathblocks_advanced_factorial(player_count);
                        {
#line 285 "AdvancedModule.cs"
                            int player = 0;
#line 285 "AdvancedModule.cs"
                            while (true)
#line 285 "AdvancedModule.cs"
                            {
#line 285 "AdvancedModule.cs"
                                if (!(((player) < (player_count))))
#line 285 "AdvancedModule.cs"
                                    break;
                                {
                                    float* csharp2cuda_temp_123 = &((result)[player]);
#line 287 "AdvancedModule.cs"
                                    (*(csharp2cuda_temp_123) = 0.0f);
                                    {
#line 288 "AdvancedModule.cs"
                                        int coalition = 0;
#line 288 "AdvancedModule.cs"
                                        while (true)
#line 288 "AdvancedModule.cs"
                                        {
#line 288 "AdvancedModule.cs"
                                            int csharp2cuda_temp_125 = (first)->count;
#line 288 "AdvancedModule.cs"
                                            if (!(((coalition) < (csharp2cuda_temp_125))))
#line 288 "AdvancedModule.cs"
                                                break;
                                            {
                                                if (((csharp2cuda_i32_and(coalition, csharp2cuda_i32_shl(1, player))) != (0)))
#line 290 "AdvancedModule.cs"
                                                {
                                                    goto csharp2cuda_for_continue_11;
#line 290 "AdvancedModule.cs"
                                                }
#line 292 "AdvancedModule.cs"
                                                int size = mathblocks_advanced_popcount(coalition);
                                                float weight = __fdiv_rn(__fmul_rn(mathblocks_advanced_factorial(size), mathblocks_advanced_factorial(csharp2cuda_i32_sub(csharp2cuda_i32_sub(player_count, size), 1))), denominator);
#line 296 "AdvancedModule.cs"
                                                float* csharp2cuda_temp_126 = &((result)[player]);
#line 296 "AdvancedModule.cs"
                                                float csharp2cuda_temp_127 = *(csharp2cuda_temp_126);
                                                float csharp2cuda_temp_128 = (a)[csharp2cuda_i32_or(coalition, csharp2cuda_i32_shl(1, player))];
#line 297 "AdvancedModule.cs"
                                                float csharp2cuda_temp_129 = (a)[coalition];
#line 296 "AdvancedModule.cs"
                                                (*(csharp2cuda_temp_126) = __fadd_rn(csharp2cuda_temp_127, __fmul_rn(weight, __fsub_rn(csharp2cuda_temp_128, csharp2cuda_temp_129))));
#line 289 "AdvancedModule.cs"
                                            }
#line 288 "AdvancedModule.cs"
                                            csharp2cuda_for_continue_11:
#line 288 "AdvancedModule.cs"
                                            int* csharp2cuda_temp_124 = &(coalition);
#line 288 "AdvancedModule.cs"
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_124));
#line 288 "AdvancedModule.cs"
                                        }
#line 288 "AdvancedModule.cs"
                                    }
#line 286 "AdvancedModule.cs"
                                }
#line 285 "AdvancedModule.cs"
                                int* csharp2cuda_temp_122 = &(player);
#line 285 "AdvancedModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_122));
#line 285 "AdvancedModule.cs"
                            }
#line 285 "AdvancedModule.cs"
                        }
#line 300 "AdvancedModule.cs"
                        break;
#line 280 "AdvancedModule.cs"
                    }
#line 274 "AdvancedModule.cs"
                }
#line 302 "AdvancedModule.cs"
            case 4:
#line 302 "AdvancedModule.cs"
            case 5:
#line 302 "AdvancedModule.cs"
                {
#line 304 "AdvancedModule.cs"
                    int csharp2cuda_temp_130 = (third)->count;
#line 304 "AdvancedModule.cs"
                    bool csharp2cuda_temp_131 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_130);
#line 304 "AdvancedModule.cs"
                    if ((!(csharp2cuda_temp_131)))
#line 304 "AdvancedModule.cs"
                    {
                        break;
#line 304 "AdvancedModule.cs"
                    }
#line 306 "AdvancedModule.cs"
                    int csharp2cuda_temp_132 = (first)->count;
#line 306 "AdvancedModule.cs"
                    bool csharp2cuda_temp_133;
#line 306 "AdvancedModule.cs"
                    if (!(((csharp2cuda_temp_132) <= (0))))
#line 306 "AdvancedModule.cs"
                    {
#line 306 "AdvancedModule.cs"
                        int csharp2cuda_temp_134 = (first)->count;
#line 306 "AdvancedModule.cs"
                        int csharp2cuda_temp_135 = (second)->count;
#line 306 "AdvancedModule.cs"
                        csharp2cuda_temp_133 = ((csharp2cuda_temp_134) != (csharp2cuda_temp_135));
#line 306 "AdvancedModule.cs"
                    }
#line 306 "AdvancedModule.cs"
                    else
#line 306 "AdvancedModule.cs"
                    {
#line 306 "AdvancedModule.cs"
                        csharp2cuda_temp_133 = true;
#line 306 "AdvancedModule.cs"
                    }
#line 306 "AdvancedModule.cs"
                    bool csharp2cuda_temp_136;
#line 306 "AdvancedModule.cs"
                    if (!(csharp2cuda_temp_133))
#line 306 "AdvancedModule.cs"
                    {
#line 306 "AdvancedModule.cs"
                        float csharp2cuda_temp_137 = (fourth)->scalar_value;
#line 306 "AdvancedModule.cs"
                        csharp2cuda_temp_136 = ((csharp2cuda_temp_137) < (0.0f));
#line 306 "AdvancedModule.cs"
                    }
#line 306 "AdvancedModule.cs"
                    else
#line 306 "AdvancedModule.cs"
                    {
#line 306 "AdvancedModule.cs"
                        csharp2cuda_temp_136 = true;
#line 306 "AdvancedModule.cs"
                    }
#line 306 "AdvancedModule.cs"
                    if (csharp2cuda_temp_136)
                    {
                        int* csharp2cuda_temp_138 = &((output)->valid);
#line 308 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_138) = 0);
                        break;
#line 307 "AdvancedModule.cs"
                    }
#line 311 "AdvancedModule.cs"
                    break;
#line 302 "AdvancedModule.cs"
                }
#line 312 "AdvancedModule.cs"
            case 6:
#line 312 "AdvancedModule.cs"
                {
                    int csharp2cuda_temp_139 = (first)->count;
#line 313 "AdvancedModule.cs"
                    if (((csharp2cuda_temp_139) <= (0)))
                    {
                        int* csharp2cuda_temp_140 = &((output)->valid);
#line 315 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_140) = 0);
                        break;
#line 314 "AdvancedModule.cs"
                    }
#line 318 "AdvancedModule.cs"
                    {
                        float sum = 0.0f;
                        {
#line 320 "AdvancedModule.cs"
                            int left = 0;
#line 320 "AdvancedModule.cs"
                            while (true)
#line 320 "AdvancedModule.cs"
                            {
#line 320 "AdvancedModule.cs"
                                int csharp2cuda_temp_142 = (first)->count;
#line 320 "AdvancedModule.cs"
                                if (!(((left) < (csharp2cuda_temp_142))))
#line 320 "AdvancedModule.cs"
                                    break;
                                {
#line 321 "AdvancedModule.cs"
                                    int right = 0;
#line 321 "AdvancedModule.cs"
                                    while (true)
#line 321 "AdvancedModule.cs"
                                    {
#line 321 "AdvancedModule.cs"
                                        int csharp2cuda_temp_144 = (first)->count;
#line 321 "AdvancedModule.cs"
                                        if (!(((right) < (csharp2cuda_temp_144))))
#line 321 "AdvancedModule.cs"
                                            break;
                                        float* csharp2cuda_temp_145 = &(sum);
#line 322 "AdvancedModule.cs"
                                        float csharp2cuda_temp_146 = *(csharp2cuda_temp_145);
#line 322 "AdvancedModule.cs"
                                        float csharp2cuda_temp_147 = (a)[left];
#line 322 "AdvancedModule.cs"
                                        float csharp2cuda_temp_148 = (a)[right];
#line 322 "AdvancedModule.cs"
                                        (*(csharp2cuda_temp_145) = __fadd_rn(csharp2cuda_temp_146, fabsf(__fsub_rn(csharp2cuda_temp_147, csharp2cuda_temp_148))));
#line 321 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_143 = &(right);
#line 321 "AdvancedModule.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_143));
#line 321 "AdvancedModule.cs"
                                    }
#line 321 "AdvancedModule.cs"
                                }
#line 320 "AdvancedModule.cs"
                                int* csharp2cuda_temp_141 = &(left);
#line 320 "AdvancedModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_141));
#line 320 "AdvancedModule.cs"
                            }
#line 320 "AdvancedModule.cs"
                        }
#line 323 "AdvancedModule.cs"
                        float* csharp2cuda_temp_149 = &((output)->scalar_value);
                        int csharp2cuda_temp_150 = (first)->count;
#line 324 "AdvancedModule.cs"
                        int csharp2cuda_temp_151 = (first)->count;
#line 323 "AdvancedModule.cs"
                        float csharp2cuda_temp_152 = __fdiv_rn(sum, __fmul_rn(__fmul_rn(2.0f, ((float)(csharp2cuda_temp_150))), mathblocks_compensated_sum(a, csharp2cuda_temp_151)));
#line 323 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_149) = csharp2cuda_temp_152);
#line 325 "AdvancedModule.cs"
                        break;
#line 318 "AdvancedModule.cs"
                    }
#line 312 "AdvancedModule.cs"
                }
#line 327 "AdvancedModule.cs"
            case 7:
#line 327 "AdvancedModule.cs"
                {
                    int csharp2cuda_temp_153 = (first)->count;
#line 328 "AdvancedModule.cs"
                    bool csharp2cuda_temp_154 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_153, 1));
#line 328 "AdvancedModule.cs"
                    if ((!(csharp2cuda_temp_154)))
#line 328 "AdvancedModule.cs"
                    {
                        break;
#line 328 "AdvancedModule.cs"
                    }
#line 330 "AdvancedModule.cs"
                    int csharp2cuda_temp_155 = (first)->count;
#line 330 "AdvancedModule.cs"
                    bool csharp2cuda_temp_156;
#line 330 "AdvancedModule.cs"
                    if (!(((csharp2cuda_temp_155) <= (0))))
#line 330 "AdvancedModule.cs"
                    {
#line 330 "AdvancedModule.cs"
                        csharp2cuda_temp_156 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 330 "AdvancedModule.cs"
                    }
#line 330 "AdvancedModule.cs"
                    else
#line 330 "AdvancedModule.cs"
                    {
#line 330 "AdvancedModule.cs"
                        csharp2cuda_temp_156 = true;
#line 330 "AdvancedModule.cs"
                    }
#line 330 "AdvancedModule.cs"
                    if (csharp2cuda_temp_156)
                    {
                        int* csharp2cuda_temp_157 = &((output)->valid);
#line 332 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_157) = 0);
                        break;
#line 331 "AdvancedModule.cs"
                    }
#line 335 "AdvancedModule.cs"
                    float* csharp2cuda_temp_158 = &((result)[0]);
#line 335 "AdvancedModule.cs"
                    (*(csharp2cuda_temp_158) = 0.0f);
                    {
#line 336 "AdvancedModule.cs"
                        int index = 0;
#line 336 "AdvancedModule.cs"
                        while (true)
#line 336 "AdvancedModule.cs"
                        {
#line 336 "AdvancedModule.cs"
                            int csharp2cuda_temp_160 = (first)->count;
#line 336 "AdvancedModule.cs"
                            if (!(((index) < (csharp2cuda_temp_160))))
#line 336 "AdvancedModule.cs"
                                break;
                            float* csharp2cuda_temp_161 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 337 "AdvancedModule.cs"
                            float csharp2cuda_temp_162 = (a)[index];
#line 337 "AdvancedModule.cs"
                            (*(csharp2cuda_temp_161) = csharp2cuda_temp_162);
#line 336 "AdvancedModule.cs"
                            int* csharp2cuda_temp_159 = &(index);
#line 336 "AdvancedModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_159));
#line 336 "AdvancedModule.cs"
                        }
#line 336 "AdvancedModule.cs"
                    }
#line 338 "AdvancedModule.cs"
                    {
                        int csharp2cuda_temp_163 = (first)->count;
#line 339 "AdvancedModule.cs"
                        float* sorted = mathblocks_stable_merge_sort(csharp2cuda_pointer_add(result, 1), scratch, csharp2cuda_temp_163, false);
                        if (((((void*)(sorted))) != (((void*)(csharp2cuda_pointer_add(result, 1))))))
#line 340 "AdvancedModule.cs"
                        {
                            {
#line 341 "AdvancedModule.cs"
                                int index = 0;
#line 341 "AdvancedModule.cs"
                                while (true)
#line 341 "AdvancedModule.cs"
                                {
#line 341 "AdvancedModule.cs"
                                    int csharp2cuda_temp_165 = (first)->count;
#line 341 "AdvancedModule.cs"
                                    if (!(((index) < (csharp2cuda_temp_165))))
#line 341 "AdvancedModule.cs"
                                        break;
                                    float* csharp2cuda_temp_166 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 342 "AdvancedModule.cs"
                                    float csharp2cuda_temp_167 = (sorted)[index];
#line 342 "AdvancedModule.cs"
                                    (*(csharp2cuda_temp_166) = csharp2cuda_temp_167);
#line 341 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_164 = &(index);
#line 341 "AdvancedModule.cs"
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_164));
#line 341 "AdvancedModule.cs"
                                }
#line 341 "AdvancedModule.cs"
                            }
#line 340 "AdvancedModule.cs"
                        }
#line 338 "AdvancedModule.cs"
                    }
#line 344 "AdvancedModule.cs"
                    {
                        int csharp2cuda_temp_168 = (first)->count;
#line 345 "AdvancedModule.cs"
                        float total = mathblocks_compensated_sum(csharp2cuda_pointer_add(result, 1), csharp2cuda_temp_168);
                        {
#line 346 "AdvancedModule.cs"
                            int index = 0;
#line 346 "AdvancedModule.cs"
                            while (true)
#line 346 "AdvancedModule.cs"
                            {
#line 346 "AdvancedModule.cs"
                                int csharp2cuda_temp_170 = (first)->count;
#line 346 "AdvancedModule.cs"
                                if (!(((index) < (csharp2cuda_temp_170))))
#line 346 "AdvancedModule.cs"
                                    break;
                                float* csharp2cuda_temp_171 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 347 "AdvancedModule.cs"
                                float csharp2cuda_temp_172 = (result)[index];
#line 347 "AdvancedModule.cs"
                                float csharp2cuda_temp_173 = (result)[csharp2cuda_i32_add(index, 1)];
#line 347 "AdvancedModule.cs"
                                float csharp2cuda_temp_174 = __fdiv_rn(csharp2cuda_temp_173, total);
#line 347 "AdvancedModule.cs"
                                (*(csharp2cuda_temp_171) = __fadd_rn(csharp2cuda_temp_172, csharp2cuda_temp_174));
#line 346 "AdvancedModule.cs"
                                int* csharp2cuda_temp_169 = &(index);
#line 346 "AdvancedModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_169));
#line 346 "AdvancedModule.cs"
                            }
#line 346 "AdvancedModule.cs"
                        }
#line 348 "AdvancedModule.cs"
                        break;
#line 344 "AdvancedModule.cs"
                    }
#line 327 "AdvancedModule.cs"
                }
#line 350 "AdvancedModule.cs"
            case 8:
#line 350 "AdvancedModule.cs"
                {
                    int csharp2cuda_temp_175 = (first)->rows;
#line 351 "AdvancedModule.cs"
                    int csharp2cuda_temp_176 = (first)->columns;
#line 351 "AdvancedModule.cs"
                    bool csharp2cuda_temp_177;
#line 351 "AdvancedModule.cs"
                    if (!(((csharp2cuda_temp_175) != (csharp2cuda_temp_176))))
#line 351 "AdvancedModule.cs"
                    {
#line 351 "AdvancedModule.cs"
                        int csharp2cuda_temp_178 = (first)->rows;
#line 351 "AdvancedModule.cs"
                        int csharp2cuda_temp_179 = (second)->count;
#line 351 "AdvancedModule.cs"
                        csharp2cuda_temp_177 = ((csharp2cuda_temp_178) != (csharp2cuda_temp_179));
#line 351 "AdvancedModule.cs"
                    }
#line 351 "AdvancedModule.cs"
                    else
#line 351 "AdvancedModule.cs"
                    {
#line 351 "AdvancedModule.cs"
                        csharp2cuda_temp_177 = true;
#line 351 "AdvancedModule.cs"
                    }
#line 351 "AdvancedModule.cs"
                    bool csharp2cuda_temp_180;
#line 351 "AdvancedModule.cs"
                    if (!(csharp2cuda_temp_177))
#line 351 "AdvancedModule.cs"
                    {
                        int csharp2cuda_temp_181 = (first)->rows;
#line 352 "AdvancedModule.cs"
                        int csharp2cuda_temp_182 = (first)->columns;
#line 352 "AdvancedModule.cs"
                        bool csharp2cuda_temp_183 = mathblocks_advanced_transition(a, csharp2cuda_temp_181, csharp2cuda_temp_182);
#line 351 "AdvancedModule.cs"
                        csharp2cuda_temp_180 = (!(csharp2cuda_temp_183));
#line 351 "AdvancedModule.cs"
                    }
#line 351 "AdvancedModule.cs"
                    else
#line 351 "AdvancedModule.cs"
                    {
#line 351 "AdvancedModule.cs"
                        csharp2cuda_temp_180 = true;
#line 351 "AdvancedModule.cs"
                    }
#line 351 "AdvancedModule.cs"
                    bool csharp2cuda_temp_184;
#line 351 "AdvancedModule.cs"
                    if (!(csharp2cuda_temp_180))
#line 351 "AdvancedModule.cs"
                    {
#line 353 "AdvancedModule.cs"
                        int csharp2cuda_temp_185 = (second)->count;
#line 353 "AdvancedModule.cs"
                        bool csharp2cuda_temp_186 = mathblocks_advanced_distribution(b, csharp2cuda_temp_185);
#line 351 "AdvancedModule.cs"
                        csharp2cuda_temp_184 = (!(csharp2cuda_temp_186));
#line 351 "AdvancedModule.cs"
                    }
#line 351 "AdvancedModule.cs"
                    else
#line 351 "AdvancedModule.cs"
                    {
#line 351 "AdvancedModule.cs"
                        csharp2cuda_temp_184 = true;
#line 351 "AdvancedModule.cs"
                    }
#line 351 "AdvancedModule.cs"
                    if (csharp2cuda_temp_184)
#line 354 "AdvancedModule.cs"
                    {
                        int* csharp2cuda_temp_187 = &((output)->valid);
#line 355 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_187) = 0);
                        break;
#line 354 "AdvancedModule.cs"
                    }
#line 358 "AdvancedModule.cs"
                    {
                        float total = 0.0f;
                        {
#line 360 "AdvancedModule.cs"
                            int row = 0;
#line 360 "AdvancedModule.cs"
                            while (true)
#line 360 "AdvancedModule.cs"
                            {
#line 360 "AdvancedModule.cs"
                                int csharp2cuda_temp_189 = (first)->rows;
#line 360 "AdvancedModule.cs"
                                if (!(((row) < (csharp2cuda_temp_189))))
#line 360 "AdvancedModule.cs"
                                    break;
                                {
#line 361 "AdvancedModule.cs"
                                    int column = 0;
#line 361 "AdvancedModule.cs"
                                    while (true)
#line 361 "AdvancedModule.cs"
                                    {
#line 361 "AdvancedModule.cs"
                                        int csharp2cuda_temp_191 = (first)->columns;
#line 361 "AdvancedModule.cs"
                                        if (!(((column) < (csharp2cuda_temp_191))))
#line 361 "AdvancedModule.cs"
                                            break;
                                        {
                                            float csharp2cuda_temp_192 = (b)[row];
#line 363 "AdvancedModule.cs"
                                            int csharp2cuda_temp_193 = (first)->columns;
#line 363 "AdvancedModule.cs"
                                            float csharp2cuda_temp_194 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_193), column)];
#line 363 "AdvancedModule.cs"
                                            float forward = __fmul_rn(csharp2cuda_temp_192, csharp2cuda_temp_194);
                                            float csharp2cuda_temp_195 = (b)[column];
#line 364 "AdvancedModule.cs"
                                            int csharp2cuda_temp_196 = (first)->columns;
#line 364 "AdvancedModule.cs"
                                            float csharp2cuda_temp_197 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(column, csharp2cuda_temp_196), row)];
#line 364 "AdvancedModule.cs"
                                            float reverse = __fmul_rn(csharp2cuda_temp_195, csharp2cuda_temp_197);
                                            bool csharp2cuda_temp_198;
#line 365 "AdvancedModule.cs"
                                            if (((forward) > (0.0f)))
#line 365 "AdvancedModule.cs"
                                            {
#line 365 "AdvancedModule.cs"
                                                csharp2cuda_temp_198 = ((reverse) == (0.0f));
#line 365 "AdvancedModule.cs"
                                            }
#line 365 "AdvancedModule.cs"
                                            else
#line 365 "AdvancedModule.cs"
                                            {
#line 365 "AdvancedModule.cs"
                                                csharp2cuda_temp_198 = false;
#line 365 "AdvancedModule.cs"
                                            }
#line 365 "AdvancedModule.cs"
                                            if (csharp2cuda_temp_198)
                                            {
                                                int* csharp2cuda_temp_199 = &((output)->valid);
#line 367 "AdvancedModule.cs"
                                                (*(csharp2cuda_temp_199) = 0);
                                                break;
#line 366 "AdvancedModule.cs"
                                            }
#line 370 "AdvancedModule.cs"
                                            bool csharp2cuda_temp_200;
#line 370 "AdvancedModule.cs"
                                            if (((forward) > (0.0f)))
#line 370 "AdvancedModule.cs"
                                            {
#line 370 "AdvancedModule.cs"
                                                csharp2cuda_temp_200 = ((reverse) > (0.0f));
#line 370 "AdvancedModule.cs"
                                            }
#line 370 "AdvancedModule.cs"
                                            else
#line 370 "AdvancedModule.cs"
                                            {
#line 370 "AdvancedModule.cs"
                                                csharp2cuda_temp_200 = false;
#line 370 "AdvancedModule.cs"
                                            }
#line 370 "AdvancedModule.cs"
                                            if (csharp2cuda_temp_200)
#line 370 "AdvancedModule.cs"
                                            {
                                                float* csharp2cuda_temp_201 = &(total);
#line 371 "AdvancedModule.cs"
                                                float csharp2cuda_temp_202 = *(csharp2cuda_temp_201);
#line 371 "AdvancedModule.cs"
                                                float csharp2cuda_temp_203 = __fdiv_rn(forward, reverse);
#line 371 "AdvancedModule.cs"
                                                (*(csharp2cuda_temp_201) = __fadd_rn(csharp2cuda_temp_202, __fmul_rn(forward, mathblocks_natural_logarithm(csharp2cuda_temp_203))));
#line 370 "AdvancedModule.cs"
                                            }
#line 362 "AdvancedModule.cs"
                                        }
#line 361 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_190 = &(column);
#line 361 "AdvancedModule.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_190));
#line 361 "AdvancedModule.cs"
                                    }
#line 361 "AdvancedModule.cs"
                                }
#line 360 "AdvancedModule.cs"
                                int* csharp2cuda_temp_188 = &(row);
#line 360 "AdvancedModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_188));
#line 360 "AdvancedModule.cs"
                            }
#line 360 "AdvancedModule.cs"
                        }
#line 373 "AdvancedModule.cs"
                        float* csharp2cuda_temp_204 = &((output)->scalar_value);
#line 373 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_204) = total);
                        break;
#line 358 "AdvancedModule.cs"
                    }
#line 350 "AdvancedModule.cs"
                }
#line 376 "AdvancedModule.cs"
            case 9:
#line 376 "AdvancedModule.cs"
                {
                    int csharp2cuda_temp_205 = (first)->rows;
#line 377 "AdvancedModule.cs"
                    bool csharp2cuda_temp_206 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_205);
#line 377 "AdvancedModule.cs"
                    if ((!(csharp2cuda_temp_206)))
#line 377 "AdvancedModule.cs"
                    {
                        break;
#line 377 "AdvancedModule.cs"
                    }
#line 379 "AdvancedModule.cs"
                    int csharp2cuda_temp_207 = (first)->rows;
#line 379 "AdvancedModule.cs"
                    int csharp2cuda_temp_208 = (first)->columns;
#line 379 "AdvancedModule.cs"
                    bool csharp2cuda_temp_209 = mathblocks_advanced_transition(a, csharp2cuda_temp_207, csharp2cuda_temp_208);
#line 379 "AdvancedModule.cs"
                    bool csharp2cuda_temp_210;
#line 379 "AdvancedModule.cs"
                    if (!((!(csharp2cuda_temp_209))))
#line 379 "AdvancedModule.cs"
                    {
#line 379 "AdvancedModule.cs"
                        bool csharp2cuda_temp_211;
#line 379 "AdvancedModule.cs"
                        if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 379 "AdvancedModule.cs"
                        {
#line 379 "AdvancedModule.cs"
                            int csharp2cuda_temp_212 = (first)->rows;
#line 379 "AdvancedModule.cs"
                            csharp2cuda_temp_211 = ((csharp2cuda_temp_212) > (0));
#line 379 "AdvancedModule.cs"
                        }
#line 379 "AdvancedModule.cs"
                        else
#line 379 "AdvancedModule.cs"
                        {
#line 379 "AdvancedModule.cs"
                            csharp2cuda_temp_211 = false;
#line 379 "AdvancedModule.cs"
                        }
#line 379 "AdvancedModule.cs"
                        csharp2cuda_temp_210 = csharp2cuda_temp_211;
#line 379 "AdvancedModule.cs"
                    }
#line 379 "AdvancedModule.cs"
                    else
#line 379 "AdvancedModule.cs"
                    {
#line 379 "AdvancedModule.cs"
                        csharp2cuda_temp_210 = true;
#line 379 "AdvancedModule.cs"
                    }
#line 379 "AdvancedModule.cs"
                    if (csharp2cuda_temp_210)
                    {
                        int* csharp2cuda_temp_213 = &((output)->valid);
#line 381 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_213) = 0);
                        break;
#line 380 "AdvancedModule.cs"
                    }
#line 384 "AdvancedModule.cs"
                    {
                        int iterations = 0;
                        float csharp2cuda_temp_214 = (second)->scalar_value;
#line 386 "AdvancedModule.cs"
                        int* csharp2cuda_temp_215 = &(iterations);
#line 386 "AdvancedModule.cs"
                        bool csharp2cuda_temp_216 = mathblocks_sequence_positive_integer(csharp2cuda_temp_214, csharp2cuda_temp_215);
#line 386 "AdvancedModule.cs"
                        bool csharp2cuda_temp_217;
#line 386 "AdvancedModule.cs"
                        if (!((!(csharp2cuda_temp_216))))
#line 386 "AdvancedModule.cs"
                        {
#line 386 "AdvancedModule.cs"
                            csharp2cuda_temp_217 = ((iterations) > (mathblocks_limit_iteration_count()));
#line 386 "AdvancedModule.cs"
                        }
#line 386 "AdvancedModule.cs"
                        else
#line 386 "AdvancedModule.cs"
                        {
#line 386 "AdvancedModule.cs"
                            csharp2cuda_temp_217 = true;
#line 386 "AdvancedModule.cs"
                        }
#line 386 "AdvancedModule.cs"
                        if (csharp2cuda_temp_217)
                        {
                            int* csharp2cuda_temp_218 = &((output)->valid);
#line 388 "AdvancedModule.cs"
                            (*(csharp2cuda_temp_218) = 0);
                            break;
#line 387 "AdvancedModule.cs"
                        }
#line 391 "AdvancedModule.cs"
                        {
#line 391 "AdvancedModule.cs"
                            int index = 0;
#line 391 "AdvancedModule.cs"
                            while (true)
#line 391 "AdvancedModule.cs"
                            {
#line 391 "AdvancedModule.cs"
                                int csharp2cuda_temp_220 = (first)->rows;
#line 391 "AdvancedModule.cs"
                                if (!(((index) < (csharp2cuda_temp_220))))
#line 391 "AdvancedModule.cs"
                                    break;
                                float* csharp2cuda_temp_221 = &((result)[index]);
#line 392 "AdvancedModule.cs"
                                int csharp2cuda_temp_222 = (first)->rows;
#line 392 "AdvancedModule.cs"
                                float csharp2cuda_temp_223 = __fdiv_rn(1.0f, ((float)(csharp2cuda_temp_222)));
#line 392 "AdvancedModule.cs"
                                (*(csharp2cuda_temp_221) = csharp2cuda_temp_223);
#line 391 "AdvancedModule.cs"
                                int* csharp2cuda_temp_219 = &(index);
#line 391 "AdvancedModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_219));
#line 391 "AdvancedModule.cs"
                            }
#line 391 "AdvancedModule.cs"
                        }
#line 393 "AdvancedModule.cs"
                        {
#line 393 "AdvancedModule.cs"
                            int iteration = 0;
#line 393 "AdvancedModule.cs"
                            while (true)
#line 393 "AdvancedModule.cs"
                            {
#line 393 "AdvancedModule.cs"
                                if (!(((iteration) < (iterations))))
#line 393 "AdvancedModule.cs"
                                    break;
                                {
                                    {
#line 395 "AdvancedModule.cs"
                                        int index = 0;
#line 395 "AdvancedModule.cs"
                                        while (true)
#line 395 "AdvancedModule.cs"
                                        {
#line 395 "AdvancedModule.cs"
                                            int csharp2cuda_temp_226 = (first)->rows;
#line 395 "AdvancedModule.cs"
                                            if (!(((index) < (csharp2cuda_temp_226))))
#line 395 "AdvancedModule.cs"
                                                break;
                                            float* csharp2cuda_temp_227 = &((scratch)[index]);
#line 396 "AdvancedModule.cs"
                                            (*(csharp2cuda_temp_227) = 0.0f);
#line 395 "AdvancedModule.cs"
                                            int* csharp2cuda_temp_225 = &(index);
#line 395 "AdvancedModule.cs"
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_225));
#line 395 "AdvancedModule.cs"
                                        }
#line 395 "AdvancedModule.cs"
                                    }
#line 397 "AdvancedModule.cs"
                                    {
#line 397 "AdvancedModule.cs"
                                        int row = 0;
#line 397 "AdvancedModule.cs"
                                        while (true)
#line 397 "AdvancedModule.cs"
                                        {
#line 397 "AdvancedModule.cs"
                                            int csharp2cuda_temp_229 = (first)->rows;
#line 397 "AdvancedModule.cs"
                                            if (!(((row) < (csharp2cuda_temp_229))))
#line 397 "AdvancedModule.cs"
                                                break;
                                            {
#line 398 "AdvancedModule.cs"
                                                int column = 0;
#line 398 "AdvancedModule.cs"
                                                while (true)
#line 398 "AdvancedModule.cs"
                                                {
#line 398 "AdvancedModule.cs"
                                                    int csharp2cuda_temp_231 = (first)->columns;
#line 398 "AdvancedModule.cs"
                                                    if (!(((column) < (csharp2cuda_temp_231))))
#line 398 "AdvancedModule.cs"
                                                        break;
                                                    float* csharp2cuda_temp_232 = &((scratch)[column]);
#line 399 "AdvancedModule.cs"
                                                    float csharp2cuda_temp_233 = *(csharp2cuda_temp_232);
#line 399 "AdvancedModule.cs"
                                                    float csharp2cuda_temp_234 = (result)[row];
#line 399 "AdvancedModule.cs"
                                                    int csharp2cuda_temp_235 = (first)->columns;
#line 399 "AdvancedModule.cs"
                                                    float csharp2cuda_temp_236 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_235), column)];
#line 399 "AdvancedModule.cs"
                                                    (*(csharp2cuda_temp_232) = __fadd_rn(csharp2cuda_temp_233, __fmul_rn(csharp2cuda_temp_234, csharp2cuda_temp_236)));
#line 398 "AdvancedModule.cs"
                                                    int* csharp2cuda_temp_230 = &(column);
#line 398 "AdvancedModule.cs"
                                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_230));
#line 398 "AdvancedModule.cs"
                                                }
#line 398 "AdvancedModule.cs"
                                            }
#line 397 "AdvancedModule.cs"
                                            int* csharp2cuda_temp_228 = &(row);
#line 397 "AdvancedModule.cs"
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_228));
#line 397 "AdvancedModule.cs"
                                        }
#line 397 "AdvancedModule.cs"
                                    }
#line 400 "AdvancedModule.cs"
                                    {
#line 400 "AdvancedModule.cs"
                                        int index = 0;
#line 400 "AdvancedModule.cs"
                                        while (true)
#line 400 "AdvancedModule.cs"
                                        {
#line 400 "AdvancedModule.cs"
                                            int csharp2cuda_temp_238 = (first)->rows;
#line 400 "AdvancedModule.cs"
                                            if (!(((index) < (csharp2cuda_temp_238))))
#line 400 "AdvancedModule.cs"
                                                break;
                                            float* csharp2cuda_temp_239 = &((result)[index]);
#line 401 "AdvancedModule.cs"
                                            float csharp2cuda_temp_240 = (scratch)[index];
#line 401 "AdvancedModule.cs"
                                            (*(csharp2cuda_temp_239) = csharp2cuda_temp_240);
#line 400 "AdvancedModule.cs"
                                            int* csharp2cuda_temp_237 = &(index);
#line 400 "AdvancedModule.cs"
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_237));
#line 400 "AdvancedModule.cs"
                                        }
#line 400 "AdvancedModule.cs"
                                    }
#line 394 "AdvancedModule.cs"
                                }
#line 393 "AdvancedModule.cs"
                                int* csharp2cuda_temp_224 = &(iteration);
#line 393 "AdvancedModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_224));
#line 393 "AdvancedModule.cs"
                            }
#line 393 "AdvancedModule.cs"
                        }
#line 403 "AdvancedModule.cs"
                        break;
#line 384 "AdvancedModule.cs"
                    }
#line 376 "AdvancedModule.cs"
                }
#line 405 "AdvancedModule.cs"
            case 10:
#line 405 "AdvancedModule.cs"
                {
                    int csharp2cuda_temp_241 = (first)->count;
#line 406 "AdvancedModule.cs"
                    bool csharp2cuda_temp_242 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_241);
#line 406 "AdvancedModule.cs"
                    if ((!(csharp2cuda_temp_242)))
#line 406 "AdvancedModule.cs"
                    {
                        break;
#line 406 "AdvancedModule.cs"
                    }
#line 408 "AdvancedModule.cs"
                    int csharp2cuda_temp_243 = (first)->count;
#line 408 "AdvancedModule.cs"
                    bool csharp2cuda_temp_244;
#line 408 "AdvancedModule.cs"
                    if (!(((csharp2cuda_temp_243) <= (0))))
#line 408 "AdvancedModule.cs"
                    {
#line 408 "AdvancedModule.cs"
                        csharp2cuda_temp_244 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 408 "AdvancedModule.cs"
                    }
#line 408 "AdvancedModule.cs"
                    else
#line 408 "AdvancedModule.cs"
                    {
#line 408 "AdvancedModule.cs"
                        csharp2cuda_temp_244 = true;
#line 408 "AdvancedModule.cs"
                    }
#line 408 "AdvancedModule.cs"
                    if (csharp2cuda_temp_244)
                    {
                        int* csharp2cuda_temp_245 = &((output)->valid);
#line 410 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_245) = 0);
                        break;
#line 409 "AdvancedModule.cs"
                    }
#line 413 "AdvancedModule.cs"
                    {
                        float* means = scratch;
                        int csharp2cuda_temp_246 = (first)->count;
#line 415 "AdvancedModule.cs"
                        int* weights = ((int*)(csharp2cuda_pointer_add(means, csharp2cuda_temp_246)));
                        int csharp2cuda_temp_247 = (first)->count;
#line 416 "AdvancedModule.cs"
                        int* starts = csharp2cuda_pointer_add(weights, csharp2cuda_temp_247);
                        int block_count = 0;
                        {
#line 418 "AdvancedModule.cs"
                            int index = 0;
#line 418 "AdvancedModule.cs"
                            while (true)
#line 418 "AdvancedModule.cs"
                            {
#line 418 "AdvancedModule.cs"
                                int csharp2cuda_temp_249 = (first)->count;
#line 418 "AdvancedModule.cs"
                                if (!(((index) < (csharp2cuda_temp_249))))
#line 418 "AdvancedModule.cs"
                                    break;
                                {
                                    float* csharp2cuda_temp_250 = &((means)[block_count]);
#line 420 "AdvancedModule.cs"
                                    float csharp2cuda_temp_251 = (a)[index];
#line 420 "AdvancedModule.cs"
                                    (*(csharp2cuda_temp_250) = csharp2cuda_temp_251);
                                    int* csharp2cuda_temp_252 = &((weights)[block_count]);
#line 421 "AdvancedModule.cs"
                                    (*(csharp2cuda_temp_252) = 1);
                                    int* csharp2cuda_temp_253 = &((starts)[block_count]);
#line 422 "AdvancedModule.cs"
                                    (*(csharp2cuda_temp_253) = index);
                                    int* csharp2cuda_temp_254 = &(block_count);
#line 423 "AdvancedModule.cs"
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_254));
                                    while (true)
#line 424 "AdvancedModule.cs"
                                    {
#line 424 "AdvancedModule.cs"
                                        bool csharp2cuda_temp_255;
#line 424 "AdvancedModule.cs"
                                        if (((block_count) >= (2)))
#line 424 "AdvancedModule.cs"
                                        {
#line 424 "AdvancedModule.cs"
                                            float csharp2cuda_temp_256 = (means)[csharp2cuda_i32_sub(block_count, 2)];
#line 424 "AdvancedModule.cs"
                                            float csharp2cuda_temp_257 = (means)[csharp2cuda_i32_sub(block_count, 1)];
#line 424 "AdvancedModule.cs"
                                            csharp2cuda_temp_255 = ((csharp2cuda_temp_256) > (csharp2cuda_temp_257));
#line 424 "AdvancedModule.cs"
                                        }
#line 424 "AdvancedModule.cs"
                                        else
#line 424 "AdvancedModule.cs"
                                        {
#line 424 "AdvancedModule.cs"
                                            csharp2cuda_temp_255 = false;
#line 424 "AdvancedModule.cs"
                                        }
#line 424 "AdvancedModule.cs"
                                        if (!(csharp2cuda_temp_255))
#line 424 "AdvancedModule.cs"
                                            break;
                                        {
                                            int csharp2cuda_temp_258 = (weights)[csharp2cuda_i32_sub(block_count, 2)];
#line 426 "AdvancedModule.cs"
                                            int csharp2cuda_temp_259 = (weights)[csharp2cuda_i32_sub(block_count, 1)];
#line 426 "AdvancedModule.cs"
                                            int combined_weight = csharp2cuda_i32_add(csharp2cuda_temp_258, csharp2cuda_temp_259);
                                            float* csharp2cuda_temp_260 = &((means)[csharp2cuda_i32_sub(block_count, 2)]);
                                            float csharp2cuda_temp_261 = (means)[csharp2cuda_i32_sub(block_count, 2)];
#line 428 "AdvancedModule.cs"
                                            int csharp2cuda_temp_262 = (weights)[csharp2cuda_i32_sub(block_count, 2)];
                                            float csharp2cuda_temp_263 = (means)[csharp2cuda_i32_sub(block_count, 1)];
#line 429 "AdvancedModule.cs"
                                            int csharp2cuda_temp_264 = (weights)[csharp2cuda_i32_sub(block_count, 1)];
#line 428 "AdvancedModule.cs"
                                            float csharp2cuda_temp_265 = __fdiv_rn(__fadd_rn(__fmul_rn(csharp2cuda_temp_261, ((float)(csharp2cuda_temp_262))), __fmul_rn(csharp2cuda_temp_263, ((float)(csharp2cuda_temp_264)))), ((float)(combined_weight)));
#line 427 "AdvancedModule.cs"
                                            (*(csharp2cuda_temp_260) = csharp2cuda_temp_265);
#line 431 "AdvancedModule.cs"
                                            int* csharp2cuda_temp_266 = &((weights)[csharp2cuda_i32_sub(block_count, 2)]);
#line 431 "AdvancedModule.cs"
                                            (*(csharp2cuda_temp_266) = combined_weight);
                                            int* csharp2cuda_temp_267 = &(block_count);
#line 432 "AdvancedModule.cs"
                                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_267));
#line 425 "AdvancedModule.cs"
                                        }
#line 424 "AdvancedModule.cs"
                                    }
#line 419 "AdvancedModule.cs"
                                }
#line 418 "AdvancedModule.cs"
                                int* csharp2cuda_temp_248 = &(index);
#line 418 "AdvancedModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_248));
#line 418 "AdvancedModule.cs"
                            }
#line 418 "AdvancedModule.cs"
                        }
#line 435 "AdvancedModule.cs"
                        {
#line 435 "AdvancedModule.cs"
                            int block = 0;
#line 435 "AdvancedModule.cs"
                            while (true)
#line 435 "AdvancedModule.cs"
                            {
#line 435 "AdvancedModule.cs"
                                if (!(((block) < (block_count))))
#line 435 "AdvancedModule.cs"
                                    break;
                                {
                                    int csharp2cuda_temp_269;
#line 437 "AdvancedModule.cs"
                                    if (((csharp2cuda_i32_add(block, 1)) < (block_count)))
#line 437 "AdvancedModule.cs"
                                    {
#line 437 "AdvancedModule.cs"
                                        csharp2cuda_temp_269 = (starts)[csharp2cuda_i32_add(block, 1)];
#line 437 "AdvancedModule.cs"
                                    }
#line 437 "AdvancedModule.cs"
                                    else
#line 437 "AdvancedModule.cs"
                                    {
#line 437 "AdvancedModule.cs"
                                        csharp2cuda_temp_269 = (first)->count;
#line 437 "AdvancedModule.cs"
                                    }
#line 437 "AdvancedModule.cs"
                                    int end = csharp2cuda_temp_269;
                                    {
#line 438 "AdvancedModule.cs"
                                        int index = (starts)[block];
#line 438 "AdvancedModule.cs"
                                        while (true)
#line 438 "AdvancedModule.cs"
                                        {
#line 438 "AdvancedModule.cs"
                                            if (!(((index) < (end))))
#line 438 "AdvancedModule.cs"
                                                break;
                                            float* csharp2cuda_temp_271 = &((result)[index]);
#line 439 "AdvancedModule.cs"
                                            float csharp2cuda_temp_272 = (means)[block];
#line 439 "AdvancedModule.cs"
                                            (*(csharp2cuda_temp_271) = csharp2cuda_temp_272);
#line 438 "AdvancedModule.cs"
                                            int* csharp2cuda_temp_270 = &(index);
#line 438 "AdvancedModule.cs"
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_270));
#line 438 "AdvancedModule.cs"
                                        }
#line 438 "AdvancedModule.cs"
                                    }
#line 436 "AdvancedModule.cs"
                                }
#line 435 "AdvancedModule.cs"
                                int* csharp2cuda_temp_268 = &(block);
#line 435 "AdvancedModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_268));
#line 435 "AdvancedModule.cs"
                            }
#line 435 "AdvancedModule.cs"
                        }
#line 441 "AdvancedModule.cs"
                        break;
#line 413 "AdvancedModule.cs"
                    }
#line 405 "AdvancedModule.cs"
                }
#line 443 "AdvancedModule.cs"
            case 11:
#line 443 "AdvancedModule.cs"
                {
                    int csharp2cuda_temp_273 = (first)->count;
#line 444 "AdvancedModule.cs"
                    int csharp2cuda_temp_274 = (second)->count;
#line 444 "AdvancedModule.cs"
                    bool csharp2cuda_temp_275;
#line 444 "AdvancedModule.cs"
                    if (!(((csharp2cuda_temp_273) != (csharp2cuda_temp_274))))
#line 444 "AdvancedModule.cs"
                    {
#line 444 "AdvancedModule.cs"
                        bool csharp2cuda_temp_276;
#line 444 "AdvancedModule.cs"
                        if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 444 "AdvancedModule.cs"
                        {
#line 444 "AdvancedModule.cs"
                            int csharp2cuda_temp_277 = (first)->count;
#line 444 "AdvancedModule.cs"
                            csharp2cuda_temp_276 = ((csharp2cuda_temp_277) > (0));
#line 444 "AdvancedModule.cs"
                        }
#line 444 "AdvancedModule.cs"
                        else
#line 444 "AdvancedModule.cs"
                        {
#line 444 "AdvancedModule.cs"
                            csharp2cuda_temp_276 = false;
#line 444 "AdvancedModule.cs"
                        }
#line 444 "AdvancedModule.cs"
                        csharp2cuda_temp_275 = csharp2cuda_temp_276;
#line 444 "AdvancedModule.cs"
                    }
#line 444 "AdvancedModule.cs"
                    else
#line 444 "AdvancedModule.cs"
                    {
#line 444 "AdvancedModule.cs"
                        csharp2cuda_temp_275 = true;
#line 444 "AdvancedModule.cs"
                    }
#line 444 "AdvancedModule.cs"
                    if (csharp2cuda_temp_275)
                    {
                        int* csharp2cuda_temp_278 = &((output)->valid);
#line 446 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_278) = 0);
                        break;
#line 445 "AdvancedModule.cs"
                    }
#line 450 "AdvancedModule.cs"
                    int csharp2cuda_temp_279 = (first)->count;
#line 450 "AdvancedModule.cs"
                    if (((csharp2cuda_temp_279) == (0)))
                    {
                        int* csharp2cuda_temp_280 = &((output)->boolean_value);
#line 452 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_280) = 1);
                        break;
#line 451 "AdvancedModule.cs"
                    }
#line 455 "AdvancedModule.cs"
                    {
                        float* left_sorted = scratch;
                        int csharp2cuda_temp_281 = (first)->count;
#line 457 "AdvancedModule.cs"
                        float* right_sorted = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_281);
                        int csharp2cuda_temp_282 = (first)->count;
#line 458 "AdvancedModule.cs"
                        mathblocks_statistics_sort_copy(a, csharp2cuda_temp_282, left_sorted, true);
                        int csharp2cuda_temp_283 = (first)->count;
#line 459 "AdvancedModule.cs"
                        mathblocks_statistics_sort_copy(b, csharp2cuda_temp_283, right_sorted, true);
                        float left_sum = 0.0f;
                        float right_sum = 0.0f;
                        bool majorizes = true;
                        {
#line 463 "AdvancedModule.cs"
                            int index = 0;
#line 463 "AdvancedModule.cs"
                            while (true)
#line 463 "AdvancedModule.cs"
                            {
#line 463 "AdvancedModule.cs"
                                int csharp2cuda_temp_285 = (first)->count;
#line 463 "AdvancedModule.cs"
                                if (!(((index) < (csharp2cuda_temp_285))))
#line 463 "AdvancedModule.cs"
                                    break;
                                {
                                    float* csharp2cuda_temp_286 = &(left_sum);
#line 465 "AdvancedModule.cs"
                                    float csharp2cuda_temp_287 = *(csharp2cuda_temp_286);
#line 465 "AdvancedModule.cs"
                                    float csharp2cuda_temp_288 = (left_sorted)[index];
#line 465 "AdvancedModule.cs"
                                    (*(csharp2cuda_temp_286) = __fadd_rn(csharp2cuda_temp_287, csharp2cuda_temp_288));
                                    float* csharp2cuda_temp_289 = &(right_sum);
#line 466 "AdvancedModule.cs"
                                    float csharp2cuda_temp_290 = *(csharp2cuda_temp_289);
#line 466 "AdvancedModule.cs"
                                    float csharp2cuda_temp_291 = (right_sorted)[index];
#line 466 "AdvancedModule.cs"
                                    (*(csharp2cuda_temp_289) = __fadd_rn(csharp2cuda_temp_290, csharp2cuda_temp_291));
                                    int csharp2cuda_temp_292 = (first)->count;
#line 467 "AdvancedModule.cs"
                                    bool csharp2cuda_temp_293;
#line 467 "AdvancedModule.cs"
                                    if (((index) < (csharp2cuda_i32_sub(csharp2cuda_temp_292, 1))))
#line 467 "AdvancedModule.cs"
                                    {
#line 467 "AdvancedModule.cs"
                                        csharp2cuda_temp_293 = ((left_sum) < (right_sum));
#line 467 "AdvancedModule.cs"
                                    }
#line 467 "AdvancedModule.cs"
                                    else
#line 467 "AdvancedModule.cs"
                                    {
#line 467 "AdvancedModule.cs"
                                        csharp2cuda_temp_293 = false;
#line 467 "AdvancedModule.cs"
                                    }
#line 467 "AdvancedModule.cs"
                                    if (csharp2cuda_temp_293)
#line 467 "AdvancedModule.cs"
                                    {
                                        bool* csharp2cuda_temp_294 = &(majorizes);
#line 468 "AdvancedModule.cs"
                                        (*(csharp2cuda_temp_294) = false);
#line 467 "AdvancedModule.cs"
                                    }
#line 464 "AdvancedModule.cs"
                                }
#line 463 "AdvancedModule.cs"
                                int* csharp2cuda_temp_284 = &(index);
#line 463 "AdvancedModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_284));
#line 463 "AdvancedModule.cs"
                            }
#line 463 "AdvancedModule.cs"
                        }
#line 470 "AdvancedModule.cs"
                        int* csharp2cuda_temp_295 = &((output)->boolean_value);
#line 470 "AdvancedModule.cs"
                        bool csharp2cuda_temp_296;
#line 470 "AdvancedModule.cs"
                        if (majorizes)
#line 470 "AdvancedModule.cs"
                        {
#line 470 "AdvancedModule.cs"
                            csharp2cuda_temp_296 = ((left_sum) == (right_sum));
#line 470 "AdvancedModule.cs"
                        }
#line 470 "AdvancedModule.cs"
                        else
#line 470 "AdvancedModule.cs"
                        {
#line 470 "AdvancedModule.cs"
                            csharp2cuda_temp_296 = false;
#line 470 "AdvancedModule.cs"
                        }
#line 470 "AdvancedModule.cs"
                        int csharp2cuda_temp_297;
#line 470 "AdvancedModule.cs"
                        if (csharp2cuda_temp_296)
#line 470 "AdvancedModule.cs"
                        {
#line 470 "AdvancedModule.cs"
                            csharp2cuda_temp_297 = 1;
#line 470 "AdvancedModule.cs"
                        }
#line 470 "AdvancedModule.cs"
                        else
#line 470 "AdvancedModule.cs"
                        {
#line 470 "AdvancedModule.cs"
                            csharp2cuda_temp_297 = 0;
#line 470 "AdvancedModule.cs"
                        }
#line 470 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_295) = csharp2cuda_temp_297);
                        break;
#line 455 "AdvancedModule.cs"
                    }
#line 443 "AdvancedModule.cs"
                }
#line 473 "AdvancedModule.cs"
            case 12:
#line 473 "AdvancedModule.cs"
                {
                    int csharp2cuda_temp_298 = (first)->count;
#line 474 "AdvancedModule.cs"
                    bool csharp2cuda_temp_299;
#line 474 "AdvancedModule.cs"
                    if (!(((csharp2cuda_temp_298) <= (0))))
#line 474 "AdvancedModule.cs"
                    {
#line 474 "AdvancedModule.cs"
                        int csharp2cuda_temp_300 = (first)->count;
#line 474 "AdvancedModule.cs"
                        int csharp2cuda_temp_301 = (second)->count;
#line 474 "AdvancedModule.cs"
                        csharp2cuda_temp_299 = ((csharp2cuda_temp_300) != (csharp2cuda_temp_301));
#line 474 "AdvancedModule.cs"
                    }
#line 474 "AdvancedModule.cs"
                    else
#line 474 "AdvancedModule.cs"
                    {
#line 474 "AdvancedModule.cs"
                        csharp2cuda_temp_299 = true;
#line 474 "AdvancedModule.cs"
                    }
#line 474 "AdvancedModule.cs"
                    if (csharp2cuda_temp_299)
                    {
                        int* csharp2cuda_temp_302 = &((output)->valid);
#line 476 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_302) = 0);
                        break;
#line 475 "AdvancedModule.cs"
                    }
#line 479 "AdvancedModule.cs"
                    {
                        float minimum = mathblocks_positive_infinity();
                        float maximum = (-(mathblocks_positive_infinity()));
                        {
#line 482 "AdvancedModule.cs"
                            int index = 0;
#line 482 "AdvancedModule.cs"
                            while (true)
#line 482 "AdvancedModule.cs"
                            {
#line 482 "AdvancedModule.cs"
                                int csharp2cuda_temp_304 = (first)->count;
#line 482 "AdvancedModule.cs"
                                if (!(((index) < (csharp2cuda_temp_304))))
#line 482 "AdvancedModule.cs"
                                    break;
                                {
                                    float csharp2cuda_temp_305 = (a)[index];
#line 484 "AdvancedModule.cs"
                                    bool csharp2cuda_temp_306;
#line 484 "AdvancedModule.cs"
                                    if (!(((csharp2cuda_temp_305) <= (0.0f))))
#line 484 "AdvancedModule.cs"
                                    {
#line 484 "AdvancedModule.cs"
                                        float csharp2cuda_temp_307 = (b)[index];
#line 484 "AdvancedModule.cs"
                                        csharp2cuda_temp_306 = ((csharp2cuda_temp_307) <= (0.0f));
#line 484 "AdvancedModule.cs"
                                    }
#line 484 "AdvancedModule.cs"
                                    else
#line 484 "AdvancedModule.cs"
                                    {
#line 484 "AdvancedModule.cs"
                                        csharp2cuda_temp_306 = true;
#line 484 "AdvancedModule.cs"
                                    }
#line 484 "AdvancedModule.cs"
                                    if (csharp2cuda_temp_306)
                                    {
                                        int* csharp2cuda_temp_308 = &((output)->valid);
#line 486 "AdvancedModule.cs"
                                        (*(csharp2cuda_temp_308) = 0);
                                        break;
#line 485 "AdvancedModule.cs"
                                    }
#line 489 "AdvancedModule.cs"
                                    float csharp2cuda_temp_309 = (a)[index];
#line 489 "AdvancedModule.cs"
                                    float csharp2cuda_temp_310 = (b)[index];
#line 489 "AdvancedModule.cs"
                                    float ratio = __fdiv_rn(csharp2cuda_temp_309, csharp2cuda_temp_310);
                                    float* csharp2cuda_temp_311 = &(minimum);
#line 490 "AdvancedModule.cs"
                                    float csharp2cuda_temp_312;
#line 490 "AdvancedModule.cs"
                                    if (((minimum) < (ratio)))
#line 490 "AdvancedModule.cs"
                                    {
#line 490 "AdvancedModule.cs"
                                        csharp2cuda_temp_312 = minimum;
#line 490 "AdvancedModule.cs"
                                    }
#line 490 "AdvancedModule.cs"
                                    else
#line 490 "AdvancedModule.cs"
                                    {
#line 490 "AdvancedModule.cs"
                                        csharp2cuda_temp_312 = ratio;
#line 490 "AdvancedModule.cs"
                                    }
#line 490 "AdvancedModule.cs"
                                    (*(csharp2cuda_temp_311) = csharp2cuda_temp_312);
                                    float* csharp2cuda_temp_313 = &(maximum);
#line 491 "AdvancedModule.cs"
                                    float csharp2cuda_temp_314;
#line 491 "AdvancedModule.cs"
                                    if (((maximum) > (ratio)))
#line 491 "AdvancedModule.cs"
                                    {
#line 491 "AdvancedModule.cs"
                                        csharp2cuda_temp_314 = maximum;
#line 491 "AdvancedModule.cs"
                                    }
#line 491 "AdvancedModule.cs"
                                    else
#line 491 "AdvancedModule.cs"
                                    {
#line 491 "AdvancedModule.cs"
                                        csharp2cuda_temp_314 = ratio;
#line 491 "AdvancedModule.cs"
                                    }
#line 491 "AdvancedModule.cs"
                                    (*(csharp2cuda_temp_313) = csharp2cuda_temp_314);
#line 483 "AdvancedModule.cs"
                                }
#line 482 "AdvancedModule.cs"
                                int* csharp2cuda_temp_303 = &(index);
#line 482 "AdvancedModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_303));
#line 482 "AdvancedModule.cs"
                            }
#line 482 "AdvancedModule.cs"
                        }
#line 493 "AdvancedModule.cs"
                        float* csharp2cuda_temp_315 = &((output)->scalar_value);
#line 493 "AdvancedModule.cs"
                        float csharp2cuda_temp_316 = __fdiv_rn(maximum, minimum);
#line 493 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_315) = mathblocks_natural_logarithm(csharp2cuda_temp_316));
                        break;
#line 479 "AdvancedModule.cs"
                    }
#line 473 "AdvancedModule.cs"
                }
#line 496 "AdvancedModule.cs"
            case 13:
#line 496 "AdvancedModule.cs"
            case 16:
#line 496 "AdvancedModule.cs"
                {
#line 498 "AdvancedModule.cs"
                    int csharp2cuda_temp_317 = (first)->count;
#line 498 "AdvancedModule.cs"
                    bool csharp2cuda_temp_318 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_317);
#line 498 "AdvancedModule.cs"
                    if ((!(csharp2cuda_temp_318)))
#line 498 "AdvancedModule.cs"
                    {
                        break;
#line 498 "AdvancedModule.cs"
                    }
#line 500 "AdvancedModule.cs"
                    int csharp2cuda_temp_319 = (first)->count;
#line 500 "AdvancedModule.cs"
                    bool csharp2cuda_temp_320;
#line 500 "AdvancedModule.cs"
                    if (!(((csharp2cuda_temp_319) <= (0))))
#line 500 "AdvancedModule.cs"
                    {
#line 500 "AdvancedModule.cs"
                        csharp2cuda_temp_320 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 500 "AdvancedModule.cs"
                    }
#line 500 "AdvancedModule.cs"
                    else
#line 500 "AdvancedModule.cs"
                    {
#line 500 "AdvancedModule.cs"
                        csharp2cuda_temp_320 = true;
#line 500 "AdvancedModule.cs"
                    }
#line 500 "AdvancedModule.cs"
                    if (csharp2cuda_temp_320)
                    {
                        int* csharp2cuda_temp_321 = &((output)->valid);
#line 502 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_321) = 0);
                        break;
#line 501 "AdvancedModule.cs"
                    }
#line 505 "AdvancedModule.cs"
                    {
                        int* hull = ((int*)(scratch));
                        int hull_count = 0;
                        bool concave = ((opcode) == (16));
                        {
#line 509 "AdvancedModule.cs"
                            int index = 0;
#line 509 "AdvancedModule.cs"
                            while (true)
#line 509 "AdvancedModule.cs"
                            {
#line 509 "AdvancedModule.cs"
                                int csharp2cuda_temp_323 = (first)->count;
#line 509 "AdvancedModule.cs"
                                if (!(((index) < (csharp2cuda_temp_323))))
#line 509 "AdvancedModule.cs"
                                    break;
                                {
                                    int* csharp2cuda_temp_324 = &(hull_count);
#line 511 "AdvancedModule.cs"
                                    int csharp2cuda_temp_325 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_324));
#line 511 "AdvancedModule.cs"
                                    int* csharp2cuda_temp_326 = &((hull)[csharp2cuda_temp_325]);
#line 511 "AdvancedModule.cs"
                                    (*(csharp2cuda_temp_326) = index);
                                    while (true)
#line 512 "AdvancedModule.cs"
                                    {
#line 512 "AdvancedModule.cs"
                                        if (!(((hull_count) >= (3))))
#line 512 "AdvancedModule.cs"
                                            break;
                                        {
                                            int one = (hull)[csharp2cuda_i32_sub(hull_count, 3)];
                                            int middle = (hull)[csharp2cuda_i32_sub(hull_count, 2)];
                                            int last = (hull)[csharp2cuda_i32_sub(hull_count, 1)];
                                            float csharp2cuda_temp_327 = (a)[middle];
#line 517 "AdvancedModule.cs"
                                            float csharp2cuda_temp_328 = (a)[one];
#line 517 "AdvancedModule.cs"
                                            float first_slope = __fdiv_rn(__fsub_rn(csharp2cuda_temp_327, csharp2cuda_temp_328), ((float)(csharp2cuda_i32_sub(middle, one))));
                                            float csharp2cuda_temp_329 = (a)[last];
#line 518 "AdvancedModule.cs"
                                            float csharp2cuda_temp_330 = (a)[middle];
#line 518 "AdvancedModule.cs"
                                            float second_slope = __fdiv_rn(__fsub_rn(csharp2cuda_temp_329, csharp2cuda_temp_330), ((float)(csharp2cuda_i32_sub(last, middle))));
                                            bool csharp2cuda_temp_331;
#line 519 "AdvancedModule.cs"
                                            if (concave)
#line 519 "AdvancedModule.cs"
                                            {
#line 519 "AdvancedModule.cs"
                                                csharp2cuda_temp_331 = ((first_slope) >= (second_slope));
#line 519 "AdvancedModule.cs"
                                            }
#line 519 "AdvancedModule.cs"
                                            else
#line 519 "AdvancedModule.cs"
                                            {
#line 519 "AdvancedModule.cs"
                                                csharp2cuda_temp_331 = ((first_slope) <= (second_slope));
#line 519 "AdvancedModule.cs"
                                            }
#line 519 "AdvancedModule.cs"
                                            if (csharp2cuda_temp_331)
#line 519 "AdvancedModule.cs"
                                            {
                                                break;
#line 519 "AdvancedModule.cs"
                                            }
#line 521 "AdvancedModule.cs"
                                            int* csharp2cuda_temp_332 = &((hull)[csharp2cuda_i32_sub(hull_count, 2)]);
#line 521 "AdvancedModule.cs"
                                            int csharp2cuda_temp_333 = (hull)[csharp2cuda_i32_sub(hull_count, 1)];
#line 521 "AdvancedModule.cs"
                                            (*(csharp2cuda_temp_332) = csharp2cuda_temp_333);
                                            int* csharp2cuda_temp_334 = &(hull_count);
#line 522 "AdvancedModule.cs"
                                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_334));
#line 513 "AdvancedModule.cs"
                                        }
#line 512 "AdvancedModule.cs"
                                    }
#line 510 "AdvancedModule.cs"
                                }
#line 509 "AdvancedModule.cs"
                                int* csharp2cuda_temp_322 = &(index);
#line 509 "AdvancedModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_322));
#line 509 "AdvancedModule.cs"
                            }
#line 509 "AdvancedModule.cs"
                        }
#line 525 "AdvancedModule.cs"
                        {
#line 525 "AdvancedModule.cs"
                            int segment = 1;
#line 525 "AdvancedModule.cs"
                            while (true)
#line 525 "AdvancedModule.cs"
                            {
#line 525 "AdvancedModule.cs"
                                if (!(((segment) < (hull_count))))
#line 525 "AdvancedModule.cs"
                                    break;
                                {
                                    int start = (hull)[csharp2cuda_i32_sub(segment, 1)];
                                    int end = (hull)[segment];
                                    {
#line 529 "AdvancedModule.cs"
                                        int index = start;
#line 529 "AdvancedModule.cs"
                                        while (true)
#line 529 "AdvancedModule.cs"
                                        {
#line 529 "AdvancedModule.cs"
                                            if (!(((index) <= (end))))
#line 529 "AdvancedModule.cs"
                                                break;
                                            {
                                                float weight = __fdiv_rn(((float)(csharp2cuda_i32_sub(index, start))), ((float)(csharp2cuda_i32_sub(end, start))));
                                                float* csharp2cuda_temp_337 = &((result)[index]);
#line 532 "AdvancedModule.cs"
                                                float csharp2cuda_temp_338 = (a)[start];
#line 532 "AdvancedModule.cs"
                                                float csharp2cuda_temp_339 = (a)[end];
#line 532 "AdvancedModule.cs"
                                                (*(csharp2cuda_temp_337) = __fadd_rn(__fmul_rn(csharp2cuda_temp_338, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_339, weight)));
#line 530 "AdvancedModule.cs"
                                            }
#line 529 "AdvancedModule.cs"
                                            int* csharp2cuda_temp_336 = &(index);
#line 529 "AdvancedModule.cs"
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_336));
#line 529 "AdvancedModule.cs"
                                        }
#line 529 "AdvancedModule.cs"
                                    }
#line 526 "AdvancedModule.cs"
                                }
#line 525 "AdvancedModule.cs"
                                int* csharp2cuda_temp_335 = &(segment);
#line 525 "AdvancedModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_335));
#line 525 "AdvancedModule.cs"
                            }
#line 525 "AdvancedModule.cs"
                        }
#line 535 "AdvancedModule.cs"
                        break;
#line 505 "AdvancedModule.cs"
                    }
#line 496 "AdvancedModule.cs"
                }
#line 537 "AdvancedModule.cs"
            case 14:
#line 537 "AdvancedModule.cs"
                {
                    int csharp2cuda_temp_340 = (first)->count;
#line 538 "AdvancedModule.cs"
                    bool csharp2cuda_temp_341;
#line 538 "AdvancedModule.cs"
                    if (((csharp2cuda_temp_340) > (0)))
#line 538 "AdvancedModule.cs"
                    {
#line 538 "AdvancedModule.cs"
                        csharp2cuda_temp_341 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 538 "AdvancedModule.cs"
                    }
#line 538 "AdvancedModule.cs"
                    else
#line 538 "AdvancedModule.cs"
                    {
#line 538 "AdvancedModule.cs"
                        csharp2cuda_temp_341 = false;
#line 538 "AdvancedModule.cs"
                    }
#line 538 "AdvancedModule.cs"
                    if (csharp2cuda_temp_341)
                    {
                        int* csharp2cuda_temp_342 = &((output)->valid);
#line 540 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_342) = 0);
                        break;
#line 539 "AdvancedModule.cs"
                    }
#line 543 "AdvancedModule.cs"
                    {
#line 543 "AdvancedModule.cs"
                        int index = 0;
#line 543 "AdvancedModule.cs"
                        while (true)
#line 543 "AdvancedModule.cs"
                        {
#line 543 "AdvancedModule.cs"
                            int csharp2cuda_temp_344 = (first)->count;
#line 543 "AdvancedModule.cs"
                            if (!(((index) < (csharp2cuda_temp_344))))
#line 543 "AdvancedModule.cs"
                                break;
                            float* csharp2cuda_temp_345 = &((scratch)[index]);
#line 544 "AdvancedModule.cs"
                            float csharp2cuda_temp_346 = (a)[index];
#line 544 "AdvancedModule.cs"
                            (*(csharp2cuda_temp_345) = csharp2cuda_temp_346);
#line 543 "AdvancedModule.cs"
                            int* csharp2cuda_temp_343 = &(index);
#line 543 "AdvancedModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_343));
#line 543 "AdvancedModule.cs"
                        }
#line 543 "AdvancedModule.cs"
                    }
#line 545 "AdvancedModule.cs"
                    int* csharp2cuda_temp_347 = &((output)->boolean_value);
#line 545 "AdvancedModule.cs"
                    (*(csharp2cuda_temp_347) = 1);
                    {
#line 546 "AdvancedModule.cs"
                        int order = 0;
#line 546 "AdvancedModule.cs"
                        int length = (first)->count;
#line 546 "AdvancedModule.cs"
                        while (true)
#line 546 "AdvancedModule.cs"
                        {
                            int csharp2cuda_temp_350 = (first)->count;
#line 547 "AdvancedModule.cs"
                            bool csharp2cuda_temp_351;
#line 547 "AdvancedModule.cs"
                            if (((order) < (csharp2cuda_temp_350)))
#line 547 "AdvancedModule.cs"
                            {
#line 547 "AdvancedModule.cs"
                                csharp2cuda_temp_351 = (output)->boolean_value;
#line 547 "AdvancedModule.cs"
                            }
#line 547 "AdvancedModule.cs"
                            else
#line 547 "AdvancedModule.cs"
                            {
#line 547 "AdvancedModule.cs"
                                csharp2cuda_temp_351 = false;
#line 547 "AdvancedModule.cs"
                            }
#line 546 "AdvancedModule.cs"
                            if (!(csharp2cuda_temp_351))
#line 546 "AdvancedModule.cs"
                                break;
#line 549 "AdvancedModule.cs"
                            {
                                float csharp2cuda_temp_352;
#line 550 "AdvancedModule.cs"
                                if (((csharp2cuda_i32_and(order, 1)) == (0)))
#line 550 "AdvancedModule.cs"
                                {
#line 550 "AdvancedModule.cs"
                                    csharp2cuda_temp_352 = 1.0f;
#line 550 "AdvancedModule.cs"
                                }
#line 550 "AdvancedModule.cs"
                                else
#line 550 "AdvancedModule.cs"
                                {
#line 550 "AdvancedModule.cs"
                                    csharp2cuda_temp_352 = (-(1.0f));
#line 550 "AdvancedModule.cs"
                                }
#line 550 "AdvancedModule.cs"
                                float sign = csharp2cuda_temp_352;
                                {
#line 551 "AdvancedModule.cs"
                                    int index = 0;
#line 551 "AdvancedModule.cs"
                                    while (true)
#line 551 "AdvancedModule.cs"
                                    {
#line 551 "AdvancedModule.cs"
                                        if (!(((index) < (length))))
#line 551 "AdvancedModule.cs"
                                            break;
                                        float csharp2cuda_temp_354 = (scratch)[index];
#line 552 "AdvancedModule.cs"
                                        if (((__fmul_rn(sign, csharp2cuda_temp_354)) < (0.0f)))
                                        {
                                            int* csharp2cuda_temp_355 = &((output)->boolean_value);
#line 554 "AdvancedModule.cs"
                                            (*(csharp2cuda_temp_355) = 0);
                                            break;
#line 553 "AdvancedModule.cs"
                                        }
#line 551 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_353 = &(index);
#line 551 "AdvancedModule.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_353));
#line 551 "AdvancedModule.cs"
                                    }
#line 551 "AdvancedModule.cs"
                                }
#line 557 "AdvancedModule.cs"
                                {
#line 557 "AdvancedModule.cs"
                                    int index = 1;
#line 557 "AdvancedModule.cs"
                                    while (true)
#line 557 "AdvancedModule.cs"
                                    {
#line 557 "AdvancedModule.cs"
                                        bool csharp2cuda_temp_357 = (output)->boolean_value;
#line 557 "AdvancedModule.cs"
                                        bool csharp2cuda_temp_358;
#line 557 "AdvancedModule.cs"
                                        if (csharp2cuda_temp_357)
#line 557 "AdvancedModule.cs"
                                        {
#line 557 "AdvancedModule.cs"
                                            csharp2cuda_temp_358 = ((index) < (length));
#line 557 "AdvancedModule.cs"
                                        }
#line 557 "AdvancedModule.cs"
                                        else
#line 557 "AdvancedModule.cs"
                                        {
#line 557 "AdvancedModule.cs"
                                            csharp2cuda_temp_358 = false;
#line 557 "AdvancedModule.cs"
                                        }
#line 557 "AdvancedModule.cs"
                                        if (!(csharp2cuda_temp_358))
#line 557 "AdvancedModule.cs"
                                            break;
                                        float* csharp2cuda_temp_359 = &((scratch)[csharp2cuda_i32_sub(index, 1)]);
#line 558 "AdvancedModule.cs"
                                        float csharp2cuda_temp_360 = (scratch)[index];
#line 558 "AdvancedModule.cs"
                                        float csharp2cuda_temp_361 = (scratch)[csharp2cuda_i32_sub(index, 1)];
#line 558 "AdvancedModule.cs"
                                        (*(csharp2cuda_temp_359) = __fsub_rn(csharp2cuda_temp_360, csharp2cuda_temp_361));
#line 557 "AdvancedModule.cs"
                                        int* csharp2cuda_temp_356 = &(index);
#line 557 "AdvancedModule.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_356));
#line 557 "AdvancedModule.cs"
                                    }
#line 557 "AdvancedModule.cs"
                                }
#line 549 "AdvancedModule.cs"
                            }
#line 548 "AdvancedModule.cs"
                            int* csharp2cuda_temp_348 = &(order);
#line 546 "AdvancedModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_348));
#line 548 "AdvancedModule.cs"
                            int* csharp2cuda_temp_349 = &(length);
#line 546 "AdvancedModule.cs"
                            csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_349));
#line 546 "AdvancedModule.cs"
                        }
#line 546 "AdvancedModule.cs"
                    }
#line 560 "AdvancedModule.cs"
                    break;
#line 537 "AdvancedModule.cs"
                }
#line 561 "AdvancedModule.cs"
            case 15:
#line 561 "AdvancedModule.cs"
                {
                    int* csharp2cuda_temp_362 = &((output)->boolean_value);
#line 562 "AdvancedModule.cs"
                    (*(csharp2cuda_temp_362) = 1);
                    {
#line 563 "AdvancedModule.cs"
                        int index = 0;
#line 563 "AdvancedModule.cs"
                        while (true)
#line 563 "AdvancedModule.cs"
                        {
#line 563 "AdvancedModule.cs"
                            int csharp2cuda_temp_364 = (first)->count;
#line 563 "AdvancedModule.cs"
                            if (!(((index) < (csharp2cuda_temp_364))))
#line 563 "AdvancedModule.cs"
                                break;
                            float csharp2cuda_temp_365 = (a)[index];
#line 564 "AdvancedModule.cs"
                            if (((csharp2cuda_temp_365) < (0.0f)))
#line 564 "AdvancedModule.cs"
                            {
#line 564 "AdvancedModule.cs"
                                int* csharp2cuda_temp_366 = &((output)->boolean_value);
#line 564 "AdvancedModule.cs"
                                (*(csharp2cuda_temp_366) = 0);
#line 564 "AdvancedModule.cs"
                            }
#line 563 "AdvancedModule.cs"
                            int* csharp2cuda_temp_363 = &(index);
#line 563 "AdvancedModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_363));
#line 563 "AdvancedModule.cs"
                        }
#line 563 "AdvancedModule.cs"
                    }
#line 565 "AdvancedModule.cs"
                    {
#line 565 "AdvancedModule.cs"
                        int index = 1;
#line 565 "AdvancedModule.cs"
                        while (true)
#line 565 "AdvancedModule.cs"
                        {
#line 565 "AdvancedModule.cs"
                            bool csharp2cuda_temp_368 = (output)->boolean_value;
#line 565 "AdvancedModule.cs"
                            bool csharp2cuda_temp_369;
#line 565 "AdvancedModule.cs"
                            if (csharp2cuda_temp_368)
#line 565 "AdvancedModule.cs"
                            {
#line 565 "AdvancedModule.cs"
                                int csharp2cuda_temp_370 = (first)->count;
#line 565 "AdvancedModule.cs"
                                csharp2cuda_temp_369 = ((index) < (csharp2cuda_i32_sub(csharp2cuda_temp_370, 1)));
#line 565 "AdvancedModule.cs"
                            }
#line 565 "AdvancedModule.cs"
                            else
#line 565 "AdvancedModule.cs"
                            {
#line 565 "AdvancedModule.cs"
                                csharp2cuda_temp_369 = false;
#line 565 "AdvancedModule.cs"
                            }
#line 565 "AdvancedModule.cs"
                            if (!(csharp2cuda_temp_369))
#line 565 "AdvancedModule.cs"
                                break;
                            float csharp2cuda_temp_371 = (a)[index];
#line 566 "AdvancedModule.cs"
                            float csharp2cuda_temp_372 = (a)[index];
#line 566 "AdvancedModule.cs"
                            float csharp2cuda_temp_373 = (a)[csharp2cuda_i32_sub(index, 1)];
#line 566 "AdvancedModule.cs"
                            float csharp2cuda_temp_374 = (a)[csharp2cuda_i32_add(index, 1)];
#line 566 "AdvancedModule.cs"
                            if (((__fmul_rn(csharp2cuda_temp_371, csharp2cuda_temp_372)) < (__fmul_rn(csharp2cuda_temp_373, csharp2cuda_temp_374))))
#line 566 "AdvancedModule.cs"
                            {
                                int* csharp2cuda_temp_375 = &((output)->boolean_value);
#line 567 "AdvancedModule.cs"
                                (*(csharp2cuda_temp_375) = 0);
#line 566 "AdvancedModule.cs"
                            }
#line 565 "AdvancedModule.cs"
                            int* csharp2cuda_temp_367 = &(index);
#line 565 "AdvancedModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_367));
#line 565 "AdvancedModule.cs"
                        }
#line 565 "AdvancedModule.cs"
                    }
#line 568 "AdvancedModule.cs"
                    break;
#line 561 "AdvancedModule.cs"
                }
#line 569 "AdvancedModule.cs"
            case 17:
#line 569 "AdvancedModule.cs"
                {
                    int csharp2cuda_temp_376 = (first)->count;
#line 570 "AdvancedModule.cs"
                    bool csharp2cuda_temp_377 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_376);
#line 570 "AdvancedModule.cs"
                    if ((!(csharp2cuda_temp_377)))
#line 570 "AdvancedModule.cs"
                    {
                        break;
#line 570 "AdvancedModule.cs"
                    }
#line 572 "AdvancedModule.cs"
                    int csharp2cuda_temp_378 = (first)->count;
#line 572 "AdvancedModule.cs"
                    bool csharp2cuda_temp_379 = mathblocks_advanced_distribution(a, csharp2cuda_temp_378);
#line 572 "AdvancedModule.cs"
                    if ((!(csharp2cuda_temp_379)))
                    {
                        int* csharp2cuda_temp_380 = &((output)->valid);
#line 574 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_380) = 0);
                        break;
#line 573 "AdvancedModule.cs"
                    }
#line 577 "AdvancedModule.cs"
                    {
                        float survival = 1.0f;
                        {
#line 579 "AdvancedModule.cs"
                            int index = 0;
#line 579 "AdvancedModule.cs"
                            while (true)
#line 579 "AdvancedModule.cs"
                            {
#line 579 "AdvancedModule.cs"
                                int csharp2cuda_temp_382 = (first)->count;
#line 579 "AdvancedModule.cs"
                                if (!(((index) < (csharp2cuda_temp_382))))
#line 579 "AdvancedModule.cs"
                                    break;
                                {
                                    float* csharp2cuda_temp_383 = &((result)[index]);
#line 581 "AdvancedModule.cs"
                                    float csharp2cuda_temp_384 = (a)[index];
#line 581 "AdvancedModule.cs"
                                    float csharp2cuda_temp_385 = __fdiv_rn(csharp2cuda_temp_384, survival);
#line 581 "AdvancedModule.cs"
                                    (*(csharp2cuda_temp_383) = csharp2cuda_temp_385);
                                    float* csharp2cuda_temp_386 = &(survival);
#line 582 "AdvancedModule.cs"
                                    float csharp2cuda_temp_387 = *(csharp2cuda_temp_386);
#line 582 "AdvancedModule.cs"
                                    float csharp2cuda_temp_388 = (a)[index];
#line 582 "AdvancedModule.cs"
                                    (*(csharp2cuda_temp_386) = __fsub_rn(csharp2cuda_temp_387, csharp2cuda_temp_388));
#line 580 "AdvancedModule.cs"
                                }
#line 579 "AdvancedModule.cs"
                                int* csharp2cuda_temp_381 = &(index);
#line 579 "AdvancedModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_381));
#line 579 "AdvancedModule.cs"
                            }
#line 579 "AdvancedModule.cs"
                        }
#line 584 "AdvancedModule.cs"
                        break;
#line 577 "AdvancedModule.cs"
                    }
#line 569 "AdvancedModule.cs"
                }
#line 586 "AdvancedModule.cs"
            case 18:
                int csharp2cuda_temp_389 = (first)->count;
#line 587 "AdvancedModule.cs"
                bool csharp2cuda_temp_390 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_temp_389);
#line 587 "AdvancedModule.cs"
                if ((!(csharp2cuda_temp_390)))
#line 587 "AdvancedModule.cs"
                {
                    break;
#line 587 "AdvancedModule.cs"
                }
#line 589 "AdvancedModule.cs"
                int csharp2cuda_temp_391 = (first)->count;
#line 589 "AdvancedModule.cs"
                int csharp2cuda_temp_392 = (second)->count;
#line 589 "AdvancedModule.cs"
                if (((csharp2cuda_temp_391) != (csharp2cuda_temp_392)))
                {
                    int* csharp2cuda_temp_393 = &((output)->valid);
#line 591 "AdvancedModule.cs"
                    (*(csharp2cuda_temp_393) = 0);
                    break;
#line 590 "AdvancedModule.cs"
                }
#line 594 "AdvancedModule.cs"
                {
                    float survival = 1.0f;
                    {
#line 596 "AdvancedModule.cs"
                        int index = 0;
#line 596 "AdvancedModule.cs"
                        while (true)
#line 596 "AdvancedModule.cs"
                        {
#line 596 "AdvancedModule.cs"
                            int csharp2cuda_temp_395 = (first)->count;
#line 596 "AdvancedModule.cs"
                            if (!(((index) < (csharp2cuda_temp_395))))
#line 596 "AdvancedModule.cs"
                                break;
                            {
                                float csharp2cuda_temp_396 = (a)[index];
#line 598 "AdvancedModule.cs"
                                bool csharp2cuda_temp_397;
#line 598 "AdvancedModule.cs"
                                if (!(((csharp2cuda_temp_396) < (0.0f))))
#line 598 "AdvancedModule.cs"
                                {
#line 598 "AdvancedModule.cs"
                                    float csharp2cuda_temp_398 = (b)[index];
#line 598 "AdvancedModule.cs"
                                    csharp2cuda_temp_397 = ((csharp2cuda_temp_398) <= (0.0f));
#line 598 "AdvancedModule.cs"
                                }
#line 598 "AdvancedModule.cs"
                                else
#line 598 "AdvancedModule.cs"
                                {
#line 598 "AdvancedModule.cs"
                                    csharp2cuda_temp_397 = true;
#line 598 "AdvancedModule.cs"
                                }
#line 598 "AdvancedModule.cs"
                                bool csharp2cuda_temp_399;
#line 598 "AdvancedModule.cs"
                                if (!(csharp2cuda_temp_397))
#line 598 "AdvancedModule.cs"
                                {
#line 598 "AdvancedModule.cs"
                                    float csharp2cuda_temp_400 = (a)[index];
#line 598 "AdvancedModule.cs"
                                    float csharp2cuda_temp_401 = (b)[index];
#line 598 "AdvancedModule.cs"
                                    csharp2cuda_temp_399 = ((csharp2cuda_temp_400) > (csharp2cuda_temp_401));
#line 598 "AdvancedModule.cs"
                                }
#line 598 "AdvancedModule.cs"
                                else
#line 598 "AdvancedModule.cs"
                                {
#line 598 "AdvancedModule.cs"
                                    csharp2cuda_temp_399 = true;
#line 598 "AdvancedModule.cs"
                                }
#line 598 "AdvancedModule.cs"
                                if (csharp2cuda_temp_399)
                                {
                                    int* csharp2cuda_temp_402 = &((output)->valid);
#line 600 "AdvancedModule.cs"
                                    (*(csharp2cuda_temp_402) = 0);
                                    break;
#line 599 "AdvancedModule.cs"
                                }
#line 603 "AdvancedModule.cs"
                                float* csharp2cuda_temp_403 = &(survival);
#line 603 "AdvancedModule.cs"
                                float csharp2cuda_temp_404 = *(csharp2cuda_temp_403);
#line 603 "AdvancedModule.cs"
                                float csharp2cuda_temp_405 = (a)[index];
#line 603 "AdvancedModule.cs"
                                float csharp2cuda_temp_406 = (b)[index];
#line 603 "AdvancedModule.cs"
                                float csharp2cuda_temp_407 = __fdiv_rn(csharp2cuda_temp_405, csharp2cuda_temp_406);
#line 603 "AdvancedModule.cs"
                                (*(csharp2cuda_temp_403) = __fmul_rn(csharp2cuda_temp_404, __fsub_rn(1.0f, csharp2cuda_temp_407)));
                                float* csharp2cuda_temp_408 = &((result)[index]);
#line 604 "AdvancedModule.cs"
                                (*(csharp2cuda_temp_408) = survival);
#line 597 "AdvancedModule.cs"
                            }
#line 596 "AdvancedModule.cs"
                            int* csharp2cuda_temp_394 = &(index);
#line 596 "AdvancedModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_394));
#line 596 "AdvancedModule.cs"
                        }
#line 596 "AdvancedModule.cs"
                    }
#line 606 "AdvancedModule.cs"
                    break;
#line 594 "AdvancedModule.cs"
                }
#line 203 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        bool csharp2cuda_temp_409 = (output)->valid;
#line 610 "AdvancedModule.cs"
        bool csharp2cuda_temp_410;
#line 610 "AdvancedModule.cs"
        if (csharp2cuda_temp_409)
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_410 = ((opcode) != (1));
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        else
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_410 = false;
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        bool csharp2cuda_temp_411;
#line 610 "AdvancedModule.cs"
        if (csharp2cuda_temp_410)
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_411 = ((opcode) != (2));
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        else
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_411 = false;
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        bool csharp2cuda_temp_412;
#line 610 "AdvancedModule.cs"
        if (csharp2cuda_temp_411)
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_412 = ((opcode) != (3));
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        else
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_412 = false;
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        bool csharp2cuda_temp_413;
#line 610 "AdvancedModule.cs"
        if (csharp2cuda_temp_412)
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_413 = ((opcode) != (4));
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        else
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_413 = false;
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        bool csharp2cuda_temp_414;
#line 610 "AdvancedModule.cs"
        if (csharp2cuda_temp_413)
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_414 = ((opcode) != (5));
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        else
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_414 = false;
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        bool csharp2cuda_temp_415;
#line 610 "AdvancedModule.cs"
        if (csharp2cuda_temp_414)
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_415 = ((opcode) != (7));
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        else
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_415 = false;
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        bool csharp2cuda_temp_416;
#line 610 "AdvancedModule.cs"
        if (csharp2cuda_temp_415)
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_416 = ((opcode) != (9));
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        else
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_416 = false;
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        bool csharp2cuda_temp_417;
#line 610 "AdvancedModule.cs"
        if (csharp2cuda_temp_416)
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_417 = ((opcode) != (10));
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        else
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_417 = false;
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        bool csharp2cuda_temp_418;
#line 610 "AdvancedModule.cs"
        if (csharp2cuda_temp_417)
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_418 = ((opcode) != (11));
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        else
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_418 = false;
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        bool csharp2cuda_temp_419;
#line 610 "AdvancedModule.cs"
        if (csharp2cuda_temp_418)
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_419 = ((opcode) != (13));
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        else
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_419 = false;
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        bool csharp2cuda_temp_420;
#line 610 "AdvancedModule.cs"
        if (csharp2cuda_temp_419)
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_420 = ((opcode) != (14));
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        else
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_420 = false;
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        bool csharp2cuda_temp_421;
#line 610 "AdvancedModule.cs"
        if (csharp2cuda_temp_420)
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_421 = ((opcode) != (15));
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        else
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_421 = false;
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        bool csharp2cuda_temp_422;
#line 610 "AdvancedModule.cs"
        if (csharp2cuda_temp_421)
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_422 = ((opcode) != (16));
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        else
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_422 = false;
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        bool csharp2cuda_temp_423;
#line 610 "AdvancedModule.cs"
        if (csharp2cuda_temp_422)
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_423 = ((opcode) != (17));
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        else
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_423 = false;
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        bool csharp2cuda_temp_424;
#line 610 "AdvancedModule.cs"
        if (csharp2cuda_temp_423)
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_424 = ((opcode) != (18));
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        else
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_424 = false;
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        bool csharp2cuda_temp_425;
#line 610 "AdvancedModule.cs"
        if (csharp2cuda_temp_424)
#line 610 "AdvancedModule.cs"
        {
#line 614 "AdvancedModule.cs"
            float csharp2cuda_temp_426 = (output)->scalar_value;
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_425 = (!(isfinite(csharp2cuda_temp_426)));
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        else
#line 610 "AdvancedModule.cs"
        {
#line 610 "AdvancedModule.cs"
            csharp2cuda_temp_425 = false;
#line 610 "AdvancedModule.cs"
        }
#line 610 "AdvancedModule.cs"
        if (csharp2cuda_temp_425)
#line 615 "AdvancedModule.cs"
        {
            int* csharp2cuda_temp_427 = &((output)->valid);
#line 616 "AdvancedModule.cs"
            (*(csharp2cuda_temp_427) = 0);
#line 615 "AdvancedModule.cs"
        }
#line 618 "AdvancedModule.cs"
        bool csharp2cuda_temp_428 = (output)->valid;
#line 618 "AdvancedModule.cs"
        bool csharp2cuda_temp_429;
#line 618 "AdvancedModule.cs"
        if (csharp2cuda_temp_428)
#line 618 "AdvancedModule.cs"
        {
            bool csharp2cuda_temp_430;
#line 619 "AdvancedModule.cs"
            if (!(((opcode) == (2))))
#line 619 "AdvancedModule.cs"
            {
#line 619 "AdvancedModule.cs"
                csharp2cuda_temp_430 = ((opcode) == (3));
#line 619 "AdvancedModule.cs"
            }
#line 619 "AdvancedModule.cs"
            else
#line 619 "AdvancedModule.cs"
            {
#line 619 "AdvancedModule.cs"
                csharp2cuda_temp_430 = true;
#line 619 "AdvancedModule.cs"
            }
#line 619 "AdvancedModule.cs"
            bool csharp2cuda_temp_431;
#line 619 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_430))
#line 619 "AdvancedModule.cs"
            {
#line 619 "AdvancedModule.cs"
                csharp2cuda_temp_431 = ((opcode) == (4));
#line 619 "AdvancedModule.cs"
            }
#line 619 "AdvancedModule.cs"
            else
#line 619 "AdvancedModule.cs"
            {
#line 619 "AdvancedModule.cs"
                csharp2cuda_temp_431 = true;
#line 619 "AdvancedModule.cs"
            }
#line 619 "AdvancedModule.cs"
            bool csharp2cuda_temp_432;
#line 619 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_431))
#line 619 "AdvancedModule.cs"
            {
#line 619 "AdvancedModule.cs"
                csharp2cuda_temp_432 = ((opcode) == (5));
#line 619 "AdvancedModule.cs"
            }
#line 619 "AdvancedModule.cs"
            else
#line 619 "AdvancedModule.cs"
            {
#line 619 "AdvancedModule.cs"
                csharp2cuda_temp_432 = true;
#line 619 "AdvancedModule.cs"
            }
#line 619 "AdvancedModule.cs"
            bool csharp2cuda_temp_433;
#line 619 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_432))
#line 619 "AdvancedModule.cs"
            {
#line 619 "AdvancedModule.cs"
                csharp2cuda_temp_433 = ((opcode) == (7));
#line 619 "AdvancedModule.cs"
            }
#line 619 "AdvancedModule.cs"
            else
#line 619 "AdvancedModule.cs"
            {
#line 619 "AdvancedModule.cs"
                csharp2cuda_temp_433 = true;
#line 619 "AdvancedModule.cs"
            }
#line 619 "AdvancedModule.cs"
            bool csharp2cuda_temp_434;
#line 619 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_433))
#line 619 "AdvancedModule.cs"
            {
#line 619 "AdvancedModule.cs"
                csharp2cuda_temp_434 = ((opcode) == (9));
#line 619 "AdvancedModule.cs"
            }
#line 619 "AdvancedModule.cs"
            else
#line 619 "AdvancedModule.cs"
            {
#line 619 "AdvancedModule.cs"
                csharp2cuda_temp_434 = true;
#line 619 "AdvancedModule.cs"
            }
#line 619 "AdvancedModule.cs"
            bool csharp2cuda_temp_435;
#line 619 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_434))
#line 619 "AdvancedModule.cs"
            {
#line 619 "AdvancedModule.cs"
                csharp2cuda_temp_435 = ((opcode) == (10));
#line 619 "AdvancedModule.cs"
            }
#line 619 "AdvancedModule.cs"
            else
#line 619 "AdvancedModule.cs"
            {
#line 619 "AdvancedModule.cs"
                csharp2cuda_temp_435 = true;
#line 619 "AdvancedModule.cs"
            }
#line 619 "AdvancedModule.cs"
            bool csharp2cuda_temp_436;
#line 619 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_435))
#line 619 "AdvancedModule.cs"
            {
#line 619 "AdvancedModule.cs"
                csharp2cuda_temp_436 = ((opcode) == (13));
#line 619 "AdvancedModule.cs"
            }
#line 619 "AdvancedModule.cs"
            else
#line 619 "AdvancedModule.cs"
            {
#line 619 "AdvancedModule.cs"
                csharp2cuda_temp_436 = true;
#line 619 "AdvancedModule.cs"
            }
#line 619 "AdvancedModule.cs"
            bool csharp2cuda_temp_437;
#line 619 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_436))
#line 619 "AdvancedModule.cs"
            {
#line 619 "AdvancedModule.cs"
                csharp2cuda_temp_437 = ((opcode) == (16));
#line 619 "AdvancedModule.cs"
            }
#line 619 "AdvancedModule.cs"
            else
#line 619 "AdvancedModule.cs"
            {
#line 619 "AdvancedModule.cs"
                csharp2cuda_temp_437 = true;
#line 619 "AdvancedModule.cs"
            }
#line 619 "AdvancedModule.cs"
            bool csharp2cuda_temp_438;
#line 619 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_437))
#line 619 "AdvancedModule.cs"
            {
#line 619 "AdvancedModule.cs"
                csharp2cuda_temp_438 = ((opcode) == (17));
#line 619 "AdvancedModule.cs"
            }
#line 619 "AdvancedModule.cs"
            else
#line 619 "AdvancedModule.cs"
            {
#line 619 "AdvancedModule.cs"
                csharp2cuda_temp_438 = true;
#line 619 "AdvancedModule.cs"
            }
#line 619 "AdvancedModule.cs"
            bool csharp2cuda_temp_439;
#line 619 "AdvancedModule.cs"
            if (!(csharp2cuda_temp_438))
#line 619 "AdvancedModule.cs"
            {
#line 619 "AdvancedModule.cs"
                csharp2cuda_temp_439 = ((opcode) == (18));
#line 619 "AdvancedModule.cs"
            }
#line 619 "AdvancedModule.cs"
            else
#line 619 "AdvancedModule.cs"
            {
#line 619 "AdvancedModule.cs"
                csharp2cuda_temp_439 = true;
#line 619 "AdvancedModule.cs"
            }
#line 618 "AdvancedModule.cs"
            csharp2cuda_temp_429 = csharp2cuda_temp_439;
#line 618 "AdvancedModule.cs"
        }
#line 618 "AdvancedModule.cs"
        else
#line 618 "AdvancedModule.cs"
        {
#line 618 "AdvancedModule.cs"
            csharp2cuda_temp_429 = false;
#line 618 "AdvancedModule.cs"
        }
#line 618 "AdvancedModule.cs"
        if (csharp2cuda_temp_429)
#line 622 "AdvancedModule.cs"
        {
            {
#line 623 "AdvancedModule.cs"
                int index = 0;
#line 623 "AdvancedModule.cs"
                while (true)
#line 623 "AdvancedModule.cs"
                {
#line 623 "AdvancedModule.cs"
                    int csharp2cuda_temp_441 = (output)->count;
#line 623 "AdvancedModule.cs"
                    if (!(((index) < (csharp2cuda_temp_441))))
#line 623 "AdvancedModule.cs"
                        break;
                    float csharp2cuda_temp_442 = (result)[index];
#line 624 "AdvancedModule.cs"
                    if ((!(isfinite(csharp2cuda_temp_442))))
#line 624 "AdvancedModule.cs"
                    {
#line 624 "AdvancedModule.cs"
                        int* csharp2cuda_temp_443 = &((output)->valid);
#line 624 "AdvancedModule.cs"
                        (*(csharp2cuda_temp_443) = 0);
#line 624 "AdvancedModule.cs"
                    }
#line 623 "AdvancedModule.cs"
                    int* csharp2cuda_temp_440 = &(index);
#line 623 "AdvancedModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_440));
#line 623 "AdvancedModule.cs"
                }
#line 623 "AdvancedModule.cs"
            }
#line 622 "AdvancedModule.cs"
        }
#line 202 "AdvancedModule.cs"
    }
#line 143 "AdvancedModule.cs"
}

#line 101 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_distribution(const float* values, int count)
#line 103 "AdvancedModule.cs"
{
    return mathblocks_probability_distribution(values, count);
#line 103 "AdvancedModule.cs"
}

#line 92 "AdvancedModule.cs"
__device__ float mathblocks_advanced_factorial(int value)
#line 94 "AdvancedModule.cs"
{
    float result = 1.0f;
    {
#line 96 "AdvancedModule.cs"
        int index = 2;
#line 96 "AdvancedModule.cs"
        while (true)
#line 96 "AdvancedModule.cs"
        {
#line 96 "AdvancedModule.cs"
            if (!(((index) <= (value))))
#line 96 "AdvancedModule.cs"
                break;
            float* csharp2cuda_temp_1 = &(result);
#line 97 "AdvancedModule.cs"
            float csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 97 "AdvancedModule.cs"
            (*(csharp2cuda_temp_1) = __fmul_rn(csharp2cuda_temp_2, ((float)(index))));
#line 96 "AdvancedModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 96 "AdvancedModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 96 "AdvancedModule.cs"
        }
#line 96 "AdvancedModule.cs"
    }
#line 98 "AdvancedModule.cs"
    return result;
#line 94 "AdvancedModule.cs"
}

#line 68 "AdvancedModule.cs"
__device__ int mathblocks_advanced_log_two(int value)
#line 70 "AdvancedModule.cs"
{
    int result = 0;
    while (true)
#line 72 "AdvancedModule.cs"
    {
#line 72 "AdvancedModule.cs"
        if (!(((value) > (1))))
#line 72 "AdvancedModule.cs"
            break;
        {
            int* csharp2cuda_temp_0 = &(value);
#line 74 "AdvancedModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 74 "AdvancedModule.cs"
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_shr(csharp2cuda_temp_1, 1));
            int* csharp2cuda_temp_2 = &(result);
#line 75 "AdvancedModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 73 "AdvancedModule.cs"
        }
#line 72 "AdvancedModule.cs"
    }
#line 77 "AdvancedModule.cs"
    return result;
#line 70 "AdvancedModule.cs"
}

#line 80 "AdvancedModule.cs"
__device__ int mathblocks_advanced_popcount(int value)
#line 82 "AdvancedModule.cs"
{
    int result = 0;
    while (true)
#line 84 "AdvancedModule.cs"
    {
#line 84 "AdvancedModule.cs"
        if (!(((value) != (0))))
#line 84 "AdvancedModule.cs"
            break;
        {
            int* csharp2cuda_temp_0 = &(result);
#line 86 "AdvancedModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 86 "AdvancedModule.cs"
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, csharp2cuda_i32_and(value, 1)));
            int* csharp2cuda_temp_2 = &(value);
#line 87 "AdvancedModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 87 "AdvancedModule.cs"
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_shr(csharp2cuda_temp_3, 1));
#line 85 "AdvancedModule.cs"
        }
#line 84 "AdvancedModule.cs"
    }
#line 89 "AdvancedModule.cs"
    return result;
#line 82 "AdvancedModule.cs"
}

#line 62 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_power_of_two(int value)
#line 64 "AdvancedModule.cs"
{
    bool csharp2cuda_temp_0;
#line 65 "AdvancedModule.cs"
    if (((value) > (0)))
#line 65 "AdvancedModule.cs"
    {
#line 65 "AdvancedModule.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_i32_and(value, csharp2cuda_i32_sub(value, 1))) == (0));
#line 65 "AdvancedModule.cs"
    }
#line 65 "AdvancedModule.cs"
    else
#line 65 "AdvancedModule.cs"
    {
#line 65 "AdvancedModule.cs"
        csharp2cuda_temp_0 = false;
#line 65 "AdvancedModule.cs"
    }
#line 65 "AdvancedModule.cs"
    return csharp2cuda_temp_0;
#line 64 "AdvancedModule.cs"
}

#line 107 "AdvancedModule.cs"
__device__ bool mathblocks_advanced_transition(
    const float* values,
    int rows,
    int columns)
#line 112 "AdvancedModule.cs"
{
    if (((rows) != (columns)))
#line 113 "AdvancedModule.cs"
    {
        return false;
#line 113 "AdvancedModule.cs"
    }
#line 115 "AdvancedModule.cs"
    {
#line 115 "AdvancedModule.cs"
        int row = 0;
#line 115 "AdvancedModule.cs"
        while (true)
#line 115 "AdvancedModule.cs"
        {
#line 115 "AdvancedModule.cs"
            if (!(((row) < (rows))))
#line 115 "AdvancedModule.cs"
                break;
            {
                float sum = 0.0f;
                {
#line 118 "AdvancedModule.cs"
                    int column = 0;
#line 118 "AdvancedModule.cs"
                    while (true)
#line 118 "AdvancedModule.cs"
                    {
#line 118 "AdvancedModule.cs"
                        if (!(((column) < (columns))))
#line 118 "AdvancedModule.cs"
                            break;
                        {
                            float value = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
                            if (((value) < (0.0f)))
#line 121 "AdvancedModule.cs"
                            {
                                return false;
#line 121 "AdvancedModule.cs"
                            }
#line 123 "AdvancedModule.cs"
                            float* csharp2cuda_temp_2 = &(sum);
#line 123 "AdvancedModule.cs"
                            float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 123 "AdvancedModule.cs"
                            (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, value));
#line 119 "AdvancedModule.cs"
                        }
#line 118 "AdvancedModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
#line 118 "AdvancedModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 118 "AdvancedModule.cs"
                    }
#line 118 "AdvancedModule.cs"
                }
#line 125 "AdvancedModule.cs"
                if (((fabsf(__fsub_rn(sum, 1.0f))) > (1E-05f)))
#line 125 "AdvancedModule.cs"
                {
                    return false;
#line 125 "AdvancedModule.cs"
                }
#line 116 "AdvancedModule.cs"
            }
#line 115 "AdvancedModule.cs"
            int* csharp2cuda_temp_0 = &(row);
#line 115 "AdvancedModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 115 "AdvancedModule.cs"
        }
#line 115 "AdvancedModule.cs"
    }
#line 128 "AdvancedModule.cs"
    return true;
#line 112 "AdvancedModule.cs"
}