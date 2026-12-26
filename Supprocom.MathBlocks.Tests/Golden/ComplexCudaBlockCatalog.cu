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

struct MathBlockComplexValue;

#line 48 "ComplexModule.cs"
struct MathBlockComplexValue
{
    float real;
    float imaginary;
};

#line 63 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_add(
    MathBlockComplexValue left,
    MathBlockComplexValue right);

#line 105 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_conjugate(MathBlockComplexValue value);

#line 199 "ComplexModule.cs"
__device__ void mathblocks_complex_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 89 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_divide(
    MathBlockComplexValue left,
    MathBlockComplexValue right);

#line 134 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_exponential(MathBlockComplexValue value);

#line 179 "ComplexModule.cs"
__device__ bool mathblocks_complex_finite(MathBlockComplexValue value);

#line 171 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_from_polar(float magnitude, float phase);

#line 143 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_logarithm(MathBlockComplexValue value);

#line 111 "ComplexModule.cs"
__device__ float mathblocks_complex_magnitude(MathBlockComplexValue value);

#line 54 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_make(float real, float imaginary);

#line 79 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_multiply(
    MathBlockComplexValue left,
    MathBlockComplexValue right);

#line 128 "ComplexModule.cs"
__device__ float mathblocks_complex_phase(MathBlockComplexValue value);

#line 162 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_power(
    MathBlockComplexValue value,
    MathBlockComplexValue exponent);

#line 185 "ComplexModule.cs"
__device__ bool mathblocks_complex_shape(MathBlockSlot* output, int count);

#line 151 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_square_root(MathBlockComplexValue value);

#line 71 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_subtract(
    MathBlockComplexValue left,
    MathBlockComplexValue right);

#line 63 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_add(
    MathBlockComplexValue left,
    MathBlockComplexValue right)
#line 67 "ComplexModule.cs"
{
    float csharp2cuda_temp_0 = (left).real;
#line 68 "ComplexModule.cs"
    float csharp2cuda_temp_1 = (right).real;
#line 68 "ComplexModule.cs"
    float csharp2cuda_temp_2 = (left).imaginary;
#line 68 "ComplexModule.cs"
    float csharp2cuda_temp_3 = (right).imaginary;
#line 68 "ComplexModule.cs"
    return mathblocks_complex_make(__fadd_rn(csharp2cuda_temp_0, csharp2cuda_temp_1), __fadd_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 67 "ComplexModule.cs"
}

#line 105 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_conjugate(MathBlockComplexValue value)
#line 107 "ComplexModule.cs"
{
    float csharp2cuda_temp_0 = (value).real;
#line 108 "ComplexModule.cs"
    float csharp2cuda_temp_1 = (value).imaginary;
#line 108 "ComplexModule.cs"
    return mathblocks_complex_make(csharp2cuda_temp_0, (-(csharp2cuda_temp_1)));
#line 107 "ComplexModule.cs"
}

#line 199 "ComplexModule.cs"
__device__ void mathblocks_complex_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 205 "ComplexModule.cs"
{
    int thread = threadIdx.x;
    MathBlockSlot* csharp2cuda_temp_0;
#line 207 "ComplexModule.cs"
    if (((input_count) > (0)))
#line 207 "ComplexModule.cs"
    {
#line 207 "ComplexModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
#line 207 "ComplexModule.cs"
    }
#line 207 "ComplexModule.cs"
    else
#line 207 "ComplexModule.cs"
    {
#line 207 "ComplexModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
#line 207 "ComplexModule.cs"
    }
#line 207 "ComplexModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
    MathBlockSlot* csharp2cuda_temp_1;
#line 208 "ComplexModule.cs"
    if (((input_count) > (1)))
#line 208 "ComplexModule.cs"
    {
#line 208 "ComplexModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
#line 208 "ComplexModule.cs"
    }
#line 208 "ComplexModule.cs"
    else
#line 208 "ComplexModule.cs"
    {
#line 208 "ComplexModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
#line 208 "ComplexModule.cs"
    }
#line 208 "ComplexModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
    if (((thread) == (0)))
    {
        float* csharp2cuda_temp_2 = &((output)->scalar_value);
#line 211 "ComplexModule.cs"
        (*(csharp2cuda_temp_2) = 0.0f);
        int* csharp2cuda_temp_3 = &((output)->boolean_value);
#line 212 "ComplexModule.cs"
        (*(csharp2cuda_temp_3) = 0);
        int* csharp2cuda_temp_4 = &((output)->valid);
#line 213 "ComplexModule.cs"
        (*(csharp2cuda_temp_4) = 1);
        {
#line 214 "ComplexModule.cs"
            int index = 0;
#line 214 "ComplexModule.cs"
            while (true)
#line 214 "ComplexModule.cs"
            {
#line 214 "ComplexModule.cs"
                if (!(((index) < (input_count))))
#line 214 "ComplexModule.cs"
                    break;
                MathBlockSlot* csharp2cuda_temp_6 = (inputs)[index];
#line 215 "ComplexModule.cs"
                bool csharp2cuda_temp_7;
#line 215 "ComplexModule.cs"
                if (!(((((void*)(csharp2cuda_temp_6))) == (((void*)(nullptr))))))
#line 215 "ComplexModule.cs"
                {
#line 215 "ComplexModule.cs"
                    MathBlockSlot* csharp2cuda_temp_8 = (inputs)[index];
#line 215 "ComplexModule.cs"
                    bool csharp2cuda_temp_9 = (csharp2cuda_temp_8)->valid;
#line 215 "ComplexModule.cs"
                    csharp2cuda_temp_7 = (!(csharp2cuda_temp_9));
#line 215 "ComplexModule.cs"
                }
#line 215 "ComplexModule.cs"
                else
#line 215 "ComplexModule.cs"
                {
#line 215 "ComplexModule.cs"
                    csharp2cuda_temp_7 = true;
#line 215 "ComplexModule.cs"
                }
#line 215 "ComplexModule.cs"
                if (csharp2cuda_temp_7)
#line 215 "ComplexModule.cs"
                {
#line 215 "ComplexModule.cs"
                    int* csharp2cuda_temp_10 = &((output)->valid);
#line 215 "ComplexModule.cs"
                    (*(csharp2cuda_temp_10) = 0);
#line 215 "ComplexModule.cs"
                }
#line 214 "ComplexModule.cs"
                int* csharp2cuda_temp_5 = &(index);
#line 214 "ComplexModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
#line 214 "ComplexModule.cs"
            }
#line 214 "ComplexModule.cs"
        }
#line 210 "ComplexModule.cs"
    }
#line 217 "ComplexModule.cs"
    __syncthreads();
    bool csharp2cuda_temp_11 = (output)->valid;
#line 218 "ComplexModule.cs"
    if ((!(csharp2cuda_temp_11)))
#line 218 "ComplexModule.cs"
    {
        return;
#line 218 "ComplexModule.cs"
    }
#line 221 "ComplexModule.cs"
    unsigned long long csharp2cuda_temp_12 = (output)->data_pointer;
#line 221 "ComplexModule.cs"
    MathBlockComplexValue* result = ((MathBlockComplexValue*)(csharp2cuda_temp_12));
#line 223 "ComplexModule.cs"
    MathBlockComplexValue* csharp2cuda_temp_13;
#line 223 "ComplexModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
#line 223 "ComplexModule.cs"
    {
#line 223 "ComplexModule.cs"
        csharp2cuda_temp_13 = ((MathBlockComplexValue*)(nullptr));
#line 223 "ComplexModule.cs"
    }
#line 223 "ComplexModule.cs"
    else
#line 223 "ComplexModule.cs"
    {
#line 223 "ComplexModule.cs"
        unsigned long long csharp2cuda_temp_14 = (first)->data_pointer;
#line 223 "ComplexModule.cs"
        csharp2cuda_temp_13 = ((MathBlockComplexValue*)(csharp2cuda_temp_14));
#line 223 "ComplexModule.cs"
    }
#line 222 "ComplexModule.cs"
    const MathBlockComplexValue* complex_first = csharp2cuda_temp_13;
#line 225 "ComplexModule.cs"
    MathBlockComplexValue* csharp2cuda_temp_15;
#line 225 "ComplexModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
#line 225 "ComplexModule.cs"
    {
#line 225 "ComplexModule.cs"
        csharp2cuda_temp_15 = ((MathBlockComplexValue*)(nullptr));
#line 225 "ComplexModule.cs"
    }
#line 225 "ComplexModule.cs"
    else
#line 225 "ComplexModule.cs"
    {
#line 225 "ComplexModule.cs"
        unsigned long long csharp2cuda_temp_16 = (second)->data_pointer;
#line 225 "ComplexModule.cs"
        csharp2cuda_temp_15 = ((MathBlockComplexValue*)(csharp2cuda_temp_16));
#line 225 "ComplexModule.cs"
    }
#line 224 "ComplexModule.cs"
    const MathBlockComplexValue* complex_second = csharp2cuda_temp_15;
#line 227 "ComplexModule.cs"
    if (((opcode) <= (13)))
    {
        if (((thread) != (0)))
#line 229 "ComplexModule.cs"
        {
            return;
#line 229 "ComplexModule.cs"
        }
#line 231 "ComplexModule.cs"
        MathBlockComplexValue value = mathblocks_complex_make(0.0f, 0.0f);
        switch (opcode)
#line 232 "ComplexModule.cs"
        {
#line 234 "ComplexModule.cs"
            case 0:
#line 234 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_17 = &(value);
#line 235 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_18 = (complex_first)[0];
#line 235 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_19 = (complex_second)[0];
#line 235 "ComplexModule.cs"
                    (*(csharp2cuda_temp_17) = mathblocks_complex_add(csharp2cuda_temp_18, csharp2cuda_temp_19));
                    break;
#line 234 "ComplexModule.cs"
                }
#line 237 "ComplexModule.cs"
            case 1:
#line 237 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_20 = &(value);
#line 238 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_21 = (complex_first)[0];
#line 238 "ComplexModule.cs"
                    (*(csharp2cuda_temp_20) = mathblocks_complex_conjugate(csharp2cuda_temp_21));
                    break;
#line 237 "ComplexModule.cs"
                }
#line 240 "ComplexModule.cs"
            case 2:
#line 240 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_22 = &(value);
#line 241 "ComplexModule.cs"
                    float csharp2cuda_temp_23 = (first)->scalar_value;
#line 241 "ComplexModule.cs"
                    float csharp2cuda_temp_24 = (second)->scalar_value;
#line 241 "ComplexModule.cs"
                    (*(csharp2cuda_temp_22) = mathblocks_complex_make(csharp2cuda_temp_23, csharp2cuda_temp_24));
                    break;
#line 240 "ComplexModule.cs"
                }
#line 243 "ComplexModule.cs"
            case 3:
#line 243 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_25 = &(value);
#line 244 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_26 = (complex_first)[0];
#line 244 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_27 = (complex_second)[0];
#line 244 "ComplexModule.cs"
                    (*(csharp2cuda_temp_25) = mathblocks_complex_divide(csharp2cuda_temp_26, csharp2cuda_temp_27));
                    break;
#line 243 "ComplexModule.cs"
                }
#line 246 "ComplexModule.cs"
            case 4:
#line 246 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_28 = &(value);
#line 247 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_29 = (complex_first)[0];
#line 247 "ComplexModule.cs"
                    (*(csharp2cuda_temp_28) = mathblocks_complex_exponential(csharp2cuda_temp_29));
                    break;
#line 246 "ComplexModule.cs"
                }
#line 249 "ComplexModule.cs"
            case 5:
#line 249 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_30 = &(value);
#line 250 "ComplexModule.cs"
                    float csharp2cuda_temp_31 = (first)->scalar_value;
#line 250 "ComplexModule.cs"
                    float csharp2cuda_temp_32 = (second)->scalar_value;
#line 250 "ComplexModule.cs"
                    (*(csharp2cuda_temp_30) = mathblocks_complex_from_polar(csharp2cuda_temp_31, csharp2cuda_temp_32));
                    break;
#line 249 "ComplexModule.cs"
                }
#line 252 "ComplexModule.cs"
            case 6:
#line 252 "ComplexModule.cs"
                {
                    float* csharp2cuda_temp_33 = &((output)->scalar_value);
#line 253 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_34 = (complex_first)[0];
#line 253 "ComplexModule.cs"
                    (*(csharp2cuda_temp_33) = mathblocks_complex_magnitude(csharp2cuda_temp_34));
                    float csharp2cuda_temp_35 = (output)->scalar_value;
#line 254 "ComplexModule.cs"
                    if ((!(isfinite(csharp2cuda_temp_35))))
#line 254 "ComplexModule.cs"
                    {
#line 254 "ComplexModule.cs"
                        int* csharp2cuda_temp_36 = &((output)->valid);
#line 254 "ComplexModule.cs"
                        (*(csharp2cuda_temp_36) = 0);
#line 254 "ComplexModule.cs"
                    }
                    int* csharp2cuda_temp_37 = &((output)->count);
#line 255 "ComplexModule.cs"
                    (*(csharp2cuda_temp_37) = 0);
                    return;
#line 252 "ComplexModule.cs"
                }
#line 257 "ComplexModule.cs"
            case 7:
#line 257 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_38 = &(value);
#line 258 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_39 = (complex_first)[0];
#line 258 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_40 = (complex_second)[0];
#line 258 "ComplexModule.cs"
                    (*(csharp2cuda_temp_38) = mathblocks_complex_multiply(csharp2cuda_temp_39, csharp2cuda_temp_40));
                    break;
#line 257 "ComplexModule.cs"
                }
#line 260 "ComplexModule.cs"
            case 8:
#line 260 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_41 = &(value);
#line 261 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_42 = (complex_first)[0];
#line 261 "ComplexModule.cs"
                    (*(csharp2cuda_temp_41) = mathblocks_complex_logarithm(csharp2cuda_temp_42));
                    break;
#line 260 "ComplexModule.cs"
                }
#line 263 "ComplexModule.cs"
            case 9:
#line 263 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_43 = &(value);
#line 264 "ComplexModule.cs"
                    float csharp2cuda_temp_44 = ((complex_first)[0]).real;
#line 264 "ComplexModule.cs"
                    float csharp2cuda_temp_45 = ((complex_first)[0]).imaginary;
#line 264 "ComplexModule.cs"
                    (*(csharp2cuda_temp_43) = mathblocks_complex_make((-(csharp2cuda_temp_44)), (-(csharp2cuda_temp_45))));
                    break;
#line 263 "ComplexModule.cs"
                }
#line 266 "ComplexModule.cs"
            case 10:
#line 266 "ComplexModule.cs"
                {
                    float* csharp2cuda_temp_46 = &((output)->scalar_value);
#line 267 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_47 = (complex_first)[0];
#line 267 "ComplexModule.cs"
                    (*(csharp2cuda_temp_46) = mathblocks_complex_phase(csharp2cuda_temp_47));
                    int* csharp2cuda_temp_48 = &((output)->count);
#line 268 "ComplexModule.cs"
                    (*(csharp2cuda_temp_48) = 0);
                    return;
#line 266 "ComplexModule.cs"
                }
#line 270 "ComplexModule.cs"
            case 11:
#line 270 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_49 = &(value);
#line 271 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_50 = (complex_first)[0];
#line 271 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_51 = (complex_second)[0];
#line 271 "ComplexModule.cs"
                    (*(csharp2cuda_temp_49) = mathblocks_complex_power(csharp2cuda_temp_50, csharp2cuda_temp_51));
                    break;
#line 270 "ComplexModule.cs"
                }
#line 273 "ComplexModule.cs"
            case 12:
#line 273 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_52 = &(value);
#line 274 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_53 = (complex_first)[0];
#line 274 "ComplexModule.cs"
                    (*(csharp2cuda_temp_52) = mathblocks_complex_square_root(csharp2cuda_temp_53));
                    break;
#line 273 "ComplexModule.cs"
                }
#line 276 "ComplexModule.cs"
            case 13:
                MathBlockComplexValue* csharp2cuda_temp_54 = &(value);
#line 277 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_55 = (complex_first)[0];
#line 277 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_56 = (complex_second)[0];
#line 277 "ComplexModule.cs"
                (*(csharp2cuda_temp_54) = mathblocks_complex_subtract(csharp2cuda_temp_55, csharp2cuda_temp_56));
                break;
#line 232 "ComplexModule.cs"
        }
#line 280 "ComplexModule.cs"
        int* csharp2cuda_temp_57 = &((output)->rows);
#line 280 "ComplexModule.cs"
        (*(csharp2cuda_temp_57) = 0);
        int* csharp2cuda_temp_58 = &((output)->columns);
#line 281 "ComplexModule.cs"
        (*(csharp2cuda_temp_58) = 0);
        int* csharp2cuda_temp_59 = &((output)->count);
#line 282 "ComplexModule.cs"
        (*(csharp2cuda_temp_59) = 1);
#line 284 "ComplexModule.cs"
        bool csharp2cuda_temp_60 = mathblocks_result_fits(output, ((long long)(1)));
#line 284 "ComplexModule.cs"
        if ((!(csharp2cuda_temp_60)))
        {
            int* csharp2cuda_temp_61 = &((output)->valid);
#line 286 "ComplexModule.cs"
            (*(csharp2cuda_temp_61) = 0);
            return;
#line 285 "ComplexModule.cs"
        }
#line 289 "ComplexModule.cs"
        MathBlockComplexValue* csharp2cuda_temp_62 = &((result)[0]);
#line 289 "ComplexModule.cs"
        (*(csharp2cuda_temp_62) = value);
        if ((!(mathblocks_complex_finite(value))))
#line 290 "ComplexModule.cs"
        {
#line 290 "ComplexModule.cs"
            int* csharp2cuda_temp_63 = &((output)->valid);
#line 290 "ComplexModule.cs"
            (*(csharp2cuda_temp_63) = 0);
#line 290 "ComplexModule.cs"
        }
        return;
#line 228 "ComplexModule.cs"
    }
#line 294 "ComplexModule.cs"
    if (((opcode) == (14)))
    {
        int csharp2cuda_temp_64 = (first)->count;
#line 296 "ComplexModule.cs"
        bool csharp2cuda_temp_65 = mathblocks_complex_shape(output, csharp2cuda_temp_64);
#line 296 "ComplexModule.cs"
        if ((!(csharp2cuda_temp_65)))
#line 296 "ComplexModule.cs"
        {
            return;
#line 296 "ComplexModule.cs"
        }
#line 298 "ComplexModule.cs"
        if (((thread) == (0)))
        {
            int csharp2cuda_temp_66 = (first)->count;
#line 300 "ComplexModule.cs"
            int csharp2cuda_temp_67 = (second)->count;
#line 300 "ComplexModule.cs"
            if (((csharp2cuda_temp_66) != (csharp2cuda_temp_67)))
#line 300 "ComplexModule.cs"
            {
#line 300 "ComplexModule.cs"
                int* csharp2cuda_temp_68 = &((output)->valid);
#line 300 "ComplexModule.cs"
                (*(csharp2cuda_temp_68) = 0);
#line 300 "ComplexModule.cs"
            }
#line 299 "ComplexModule.cs"
        }
#line 302 "ComplexModule.cs"
        __syncthreads();
        unsigned long long csharp2cuda_temp_69 = (first)->data_pointer;
#line 303 "ComplexModule.cs"
        const float* real = ((float*)(csharp2cuda_temp_69));
        unsigned long long csharp2cuda_temp_70 = (second)->data_pointer;
#line 304 "ComplexModule.cs"
        const float* imaginary = ((float*)(csharp2cuda_temp_70));
        {
#line 305 "ComplexModule.cs"
            int index = thread;
#line 305 "ComplexModule.cs"
            while (true)
#line 305 "ComplexModule.cs"
            {
#line 305 "ComplexModule.cs"
                bool csharp2cuda_temp_73 = (output)->valid;
#line 305 "ComplexModule.cs"
                bool csharp2cuda_temp_74;
#line 305 "ComplexModule.cs"
                if (csharp2cuda_temp_73)
#line 305 "ComplexModule.cs"
                {
#line 305 "ComplexModule.cs"
                    int csharp2cuda_temp_75 = (first)->count;
#line 305 "ComplexModule.cs"
                    csharp2cuda_temp_74 = ((index) < (csharp2cuda_temp_75));
#line 305 "ComplexModule.cs"
                }
#line 305 "ComplexModule.cs"
                else
#line 305 "ComplexModule.cs"
                {
#line 305 "ComplexModule.cs"
                    csharp2cuda_temp_74 = false;
#line 305 "ComplexModule.cs"
                }
#line 305 "ComplexModule.cs"
                if (!(csharp2cuda_temp_74))
#line 305 "ComplexModule.cs"
                    break;
                MathBlockComplexValue* csharp2cuda_temp_76 = &((result)[index]);
#line 306 "ComplexModule.cs"
                float csharp2cuda_temp_77 = (real)[index];
#line 306 "ComplexModule.cs"
                float csharp2cuda_temp_78 = (imaginary)[index];
#line 306 "ComplexModule.cs"
                (*(csharp2cuda_temp_76) = mathblocks_complex_make(csharp2cuda_temp_77, csharp2cuda_temp_78));
#line 305 "ComplexModule.cs"
                int* csharp2cuda_temp_71 = &(index);
#line 305 "ComplexModule.cs"
                int csharp2cuda_temp_72 = *(csharp2cuda_temp_71);
#line 305 "ComplexModule.cs"
                (*(csharp2cuda_temp_71) = csharp2cuda_i32_add(csharp2cuda_temp_72, blockDim.x));
#line 305 "ComplexModule.cs"
            }
#line 305 "ComplexModule.cs"
        }
#line 307 "ComplexModule.cs"
        return;
#line 295 "ComplexModule.cs"
    }
#line 310 "ComplexModule.cs"
    bool csharp2cuda_temp_79;
#line 310 "ComplexModule.cs"
    if (((opcode) >= (15)))
#line 310 "ComplexModule.cs"
    {
#line 310 "ComplexModule.cs"
        csharp2cuda_temp_79 = ((opcode) <= (17));
#line 310 "ComplexModule.cs"
    }
#line 310 "ComplexModule.cs"
    else
#line 310 "ComplexModule.cs"
    {
#line 310 "ComplexModule.cs"
        csharp2cuda_temp_79 = false;
#line 310 "ComplexModule.cs"
    }
#line 310 "ComplexModule.cs"
    if (csharp2cuda_temp_79)
    {
        int csharp2cuda_temp_80 = (first)->count;
#line 312 "ComplexModule.cs"
        bool csharp2cuda_temp_81 = mathblocks_complex_shape(output, csharp2cuda_temp_80);
#line 312 "ComplexModule.cs"
        if ((!(csharp2cuda_temp_81)))
#line 312 "ComplexModule.cs"
        {
            return;
#line 312 "ComplexModule.cs"
        }
#line 314 "ComplexModule.cs"
        __syncthreads();
        unsigned long long csharp2cuda_temp_82 = (output)->data_pointer;
#line 315 "ComplexModule.cs"
        float* projected = ((float*)(csharp2cuda_temp_82));
        {
#line 316 "ComplexModule.cs"
            int index = thread;
#line 316 "ComplexModule.cs"
            while (true)
#line 316 "ComplexModule.cs"
            {
#line 316 "ComplexModule.cs"
                bool csharp2cuda_temp_85 = (output)->valid;
#line 316 "ComplexModule.cs"
                bool csharp2cuda_temp_86;
#line 316 "ComplexModule.cs"
                if (csharp2cuda_temp_85)
#line 316 "ComplexModule.cs"
                {
#line 316 "ComplexModule.cs"
                    int csharp2cuda_temp_87 = (first)->count;
#line 316 "ComplexModule.cs"
                    csharp2cuda_temp_86 = ((index) < (csharp2cuda_temp_87));
#line 316 "ComplexModule.cs"
                }
#line 316 "ComplexModule.cs"
                else
#line 316 "ComplexModule.cs"
                {
#line 316 "ComplexModule.cs"
                    csharp2cuda_temp_86 = false;
#line 316 "ComplexModule.cs"
                }
#line 316 "ComplexModule.cs"
                if (!(csharp2cuda_temp_86))
#line 316 "ComplexModule.cs"
                    break;
                {
                    if (((opcode) == (15)))
#line 318 "ComplexModule.cs"
                    {
#line 318 "ComplexModule.cs"
                        float* csharp2cuda_temp_88 = &((projected)[index]);
#line 318 "ComplexModule.cs"
                        float csharp2cuda_temp_89 = ((complex_first)[index]).imaginary;
#line 318 "ComplexModule.cs"
                        (*(csharp2cuda_temp_88) = csharp2cuda_temp_89);
#line 318 "ComplexModule.cs"
                    }
#line 318 "ComplexModule.cs"
                    else
#line 318 "ComplexModule.cs"
                    {
                        if (((opcode) == (16)))
#line 319 "ComplexModule.cs"
                        {
#line 319 "ComplexModule.cs"
                            float* csharp2cuda_temp_90 = &((projected)[index]);
#line 319 "ComplexModule.cs"
                            MathBlockComplexValue csharp2cuda_temp_91 = (complex_first)[index];
#line 319 "ComplexModule.cs"
                            (*(csharp2cuda_temp_90) = mathblocks_complex_magnitude(csharp2cuda_temp_91));
#line 319 "ComplexModule.cs"
                        }
#line 319 "ComplexModule.cs"
                        else
#line 319 "ComplexModule.cs"
                        {
                            float* csharp2cuda_temp_92 = &((projected)[index]);
#line 320 "ComplexModule.cs"
                            float csharp2cuda_temp_93 = ((complex_first)[index]).real;
#line 320 "ComplexModule.cs"
                            (*(csharp2cuda_temp_92) = csharp2cuda_temp_93);
#line 319 "ComplexModule.cs"
                        }
#line 318 "ComplexModule.cs"
                    }
#line 321 "ComplexModule.cs"
                    float csharp2cuda_temp_94 = (projected)[index];
#line 321 "ComplexModule.cs"
                    if ((!(isfinite(csharp2cuda_temp_94))))
#line 321 "ComplexModule.cs"
                    {
#line 321 "ComplexModule.cs"
                        atomicExch(&((output)->valid), 0);
#line 321 "ComplexModule.cs"
                    }
#line 317 "ComplexModule.cs"
                }
#line 316 "ComplexModule.cs"
                int* csharp2cuda_temp_83 = &(index);
#line 316 "ComplexModule.cs"
                int csharp2cuda_temp_84 = *(csharp2cuda_temp_83);
#line 316 "ComplexModule.cs"
                (*(csharp2cuda_temp_83) = csharp2cuda_i32_add(csharp2cuda_temp_84, blockDim.x));
#line 316 "ComplexModule.cs"
            }
#line 316 "ComplexModule.cs"
        }
#line 323 "ComplexModule.cs"
        return;
#line 311 "ComplexModule.cs"
    }
#line 326 "ComplexModule.cs"
    if (((opcode) == (18)))
    {
        int count = (first)->count;
        long long cells = csharp2cuda_i64_mul(((long long)(count)), ((long long)(count)));
        if (((thread) == (0)))
        {
            int* csharp2cuda_temp_95 = &((output)->rows);
#line 332 "ComplexModule.cs"
            (*(csharp2cuda_temp_95) = count);
            int* csharp2cuda_temp_96 = &((output)->columns);
#line 333 "ComplexModule.cs"
            (*(csharp2cuda_temp_96) = count);
            int* csharp2cuda_temp_97 = &((output)->count);
#line 334 "ComplexModule.cs"
            int csharp2cuda_temp_98;
#line 334 "ComplexModule.cs"
            if (((cells) > (2147483647LL)))
#line 334 "ComplexModule.cs"
            {
#line 334 "ComplexModule.cs"
                csharp2cuda_temp_98 = csharp2cuda_i32_neg(1);
#line 334 "ComplexModule.cs"
            }
#line 334 "ComplexModule.cs"
            else
#line 334 "ComplexModule.cs"
            {
#line 334 "ComplexModule.cs"
                csharp2cuda_temp_98 = csharp2cuda_i32_from_bits(cells);
#line 334 "ComplexModule.cs"
            }
#line 334 "ComplexModule.cs"
            (*(csharp2cuda_temp_97) = csharp2cuda_temp_98);
            bool csharp2cuda_temp_99;
#line 335 "ComplexModule.cs"
            if (!(((count) <= (0))))
#line 335 "ComplexModule.cs"
            {
#line 335 "ComplexModule.cs"
                int csharp2cuda_temp_100 = (second)->count;
#line 335 "ComplexModule.cs"
                csharp2cuda_temp_99 = ((count) != (csharp2cuda_temp_100));
#line 335 "ComplexModule.cs"
            }
#line 335 "ComplexModule.cs"
            else
#line 335 "ComplexModule.cs"
            {
#line 335 "ComplexModule.cs"
                csharp2cuda_temp_99 = true;
#line 335 "ComplexModule.cs"
            }
#line 335 "ComplexModule.cs"
            if (csharp2cuda_temp_99)
#line 335 "ComplexModule.cs"
            {
                int* csharp2cuda_temp_101 = &((output)->valid);
#line 336 "ComplexModule.cs"
                (*(csharp2cuda_temp_101) = 0);
#line 335 "ComplexModule.cs"
            }
#line 331 "ComplexModule.cs"
        }
#line 338 "ComplexModule.cs"
        bool csharp2cuda_temp_102 = mathblocks_result_fits(output, cells);
#line 338 "ComplexModule.cs"
        if ((!(csharp2cuda_temp_102)))
        {
            if (((thread) == (0)))
#line 340 "ComplexModule.cs"
            {
#line 340 "ComplexModule.cs"
                int* csharp2cuda_temp_103 = &((output)->valid);
#line 340 "ComplexModule.cs"
                (*(csharp2cuda_temp_103) = 0);
#line 340 "ComplexModule.cs"
            }
            return;
#line 339 "ComplexModule.cs"
        }
#line 344 "ComplexModule.cs"
        __syncthreads();
        {
#line 345 "ComplexModule.cs"
            int index = thread;
#line 345 "ComplexModule.cs"
            while (true)
#line 345 "ComplexModule.cs"
            {
#line 345 "ComplexModule.cs"
                bool csharp2cuda_temp_106 = (output)->valid;
#line 345 "ComplexModule.cs"
                bool csharp2cuda_temp_107;
#line 345 "ComplexModule.cs"
                if (csharp2cuda_temp_106)
#line 345 "ComplexModule.cs"
                {
#line 345 "ComplexModule.cs"
                    csharp2cuda_temp_107 = ((index) < (count));
#line 345 "ComplexModule.cs"
                }
#line 345 "ComplexModule.cs"
                else
#line 345 "ComplexModule.cs"
                {
#line 345 "ComplexModule.cs"
                    csharp2cuda_temp_107 = false;
#line 345 "ComplexModule.cs"
                }
#line 345 "ComplexModule.cs"
                if (!(csharp2cuda_temp_107))
#line 345 "ComplexModule.cs"
                    break;
                {
                    MathBlockComplexValue csharp2cuda_temp_108 = (complex_first)[index];
#line 347 "ComplexModule.cs"
                    bool csharp2cuda_temp_109;
#line 347 "ComplexModule.cs"
                    if (!(((mathblocks_complex_magnitude(csharp2cuda_temp_108)) >= (1.0f))))
#line 347 "ComplexModule.cs"
                    {
                        MathBlockComplexValue csharp2cuda_temp_110 = (complex_second)[index];
#line 347 "ComplexModule.cs"
                        csharp2cuda_temp_109 = ((mathblocks_complex_magnitude(csharp2cuda_temp_110)) > (1.0f));
#line 347 "ComplexModule.cs"
                    }
#line 347 "ComplexModule.cs"
                    else
#line 347 "ComplexModule.cs"
                    {
#line 347 "ComplexModule.cs"
                        csharp2cuda_temp_109 = true;
#line 347 "ComplexModule.cs"
                    }
#line 347 "ComplexModule.cs"
                    if (csharp2cuda_temp_109)
#line 349 "ComplexModule.cs"
                    {
                        atomicExch(&((output)->valid), 0);
#line 349 "ComplexModule.cs"
                    }
#line 346 "ComplexModule.cs"
                }
#line 345 "ComplexModule.cs"
                int* csharp2cuda_temp_104 = &(index);
#line 345 "ComplexModule.cs"
                int csharp2cuda_temp_105 = *(csharp2cuda_temp_104);
#line 345 "ComplexModule.cs"
                (*(csharp2cuda_temp_104) = csharp2cuda_i32_add(csharp2cuda_temp_105, blockDim.x));
#line 345 "ComplexModule.cs"
            }
#line 345 "ComplexModule.cs"
        }
#line 353 "ComplexModule.cs"
        __syncthreads();
        {
#line 354 "ComplexModule.cs"
            int flat = thread;
#line 354 "ComplexModule.cs"
            while (true)
#line 354 "ComplexModule.cs"
            {
#line 354 "ComplexModule.cs"
                bool csharp2cuda_temp_113 = (output)->valid;
#line 354 "ComplexModule.cs"
                bool csharp2cuda_temp_114;
#line 354 "ComplexModule.cs"
                if (csharp2cuda_temp_113)
#line 354 "ComplexModule.cs"
                {
#line 354 "ComplexModule.cs"
                    csharp2cuda_temp_114 = ((flat) < (csharp2cuda_i32_mul(count, count)));
#line 354 "ComplexModule.cs"
                }
#line 354 "ComplexModule.cs"
                else
#line 354 "ComplexModule.cs"
                {
#line 354 "ComplexModule.cs"
                    csharp2cuda_temp_114 = false;
#line 354 "ComplexModule.cs"
                }
#line 354 "ComplexModule.cs"
                if (!(csharp2cuda_temp_114))
#line 354 "ComplexModule.cs"
                    break;
                {
                    int row = csharp2cuda_i32_div(flat, count);
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, count));
                    MathBlockComplexValue one = mathblocks_complex_make(1.0f, 0.0f);
#line 362 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_115 = (complex_second)[row];
                    MathBlockComplexValue csharp2cuda_temp_116 = (complex_second)[column];
#line 359 "ComplexModule.cs"
                    MathBlockComplexValue numerator = mathblocks_complex_subtract(one, mathblocks_complex_multiply(csharp2cuda_temp_115, mathblocks_complex_conjugate(csharp2cuda_temp_116)));
#line 367 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_117 = (complex_first)[row];
                    MathBlockComplexValue csharp2cuda_temp_118 = (complex_first)[column];
#line 364 "ComplexModule.cs"
                    MathBlockComplexValue denominator = mathblocks_complex_subtract(one, mathblocks_complex_multiply(csharp2cuda_temp_117, mathblocks_complex_conjugate(csharp2cuda_temp_118)));
#line 369 "ComplexModule.cs"
                    MathBlockComplexValue* csharp2cuda_temp_119 = &((result)[flat]);
#line 369 "ComplexModule.cs"
                    (*(csharp2cuda_temp_119) = mathblocks_complex_divide(numerator, denominator));
                    MathBlockComplexValue csharp2cuda_temp_120 = (result)[flat];
#line 370 "ComplexModule.cs"
                    if ((!(mathblocks_complex_finite(csharp2cuda_temp_120))))
#line 370 "ComplexModule.cs"
                    {
#line 370 "ComplexModule.cs"
                        atomicExch(&((output)->valid), 0);
#line 370 "ComplexModule.cs"
                    }
#line 355 "ComplexModule.cs"
                }
#line 354 "ComplexModule.cs"
                int* csharp2cuda_temp_111 = &(flat);
#line 354 "ComplexModule.cs"
                int csharp2cuda_temp_112 = *(csharp2cuda_temp_111);
#line 354 "ComplexModule.cs"
                (*(csharp2cuda_temp_111) = csharp2cuda_i32_add(csharp2cuda_temp_112, blockDim.x));
#line 354 "ComplexModule.cs"
            }
#line 354 "ComplexModule.cs"
        }
#line 372 "ComplexModule.cs"
        return;
#line 327 "ComplexModule.cs"
    }
#line 375 "ComplexModule.cs"
    if (((opcode) == (19)))
    {
        int csharp2cuda_temp_121 = (first)->count;
#line 377 "ComplexModule.cs"
        bool csharp2cuda_temp_122 = mathblocks_complex_shape(output, csharp2cuda_temp_121);
#line 377 "ComplexModule.cs"
        if ((!(csharp2cuda_temp_122)))
#line 377 "ComplexModule.cs"
        {
            return;
#line 377 "ComplexModule.cs"
        }
#line 379 "ComplexModule.cs"
        if (((thread) == (0)))
        {
            int csharp2cuda_temp_123 = (first)->count;
#line 381 "ComplexModule.cs"
            if (((csharp2cuda_temp_123) <= (0)))
#line 381 "ComplexModule.cs"
            {
#line 381 "ComplexModule.cs"
                int* csharp2cuda_temp_124 = &((output)->valid);
#line 381 "ComplexModule.cs"
                (*(csharp2cuda_temp_124) = 0);
#line 381 "ComplexModule.cs"
            }
#line 380 "ComplexModule.cs"
        }
#line 383 "ComplexModule.cs"
        __syncthreads();
        unsigned long long csharp2cuda_temp_125 = (first)->data_pointer;
#line 384 "ComplexModule.cs"
        const float* source = ((float*)(csharp2cuda_temp_125));
        {
#line 385 "ComplexModule.cs"
            int frequency = thread;
#line 385 "ComplexModule.cs"
            while (true)
#line 385 "ComplexModule.cs"
            {
#line 385 "ComplexModule.cs"
                bool csharp2cuda_temp_128 = (output)->valid;
#line 385 "ComplexModule.cs"
                bool csharp2cuda_temp_129;
#line 385 "ComplexModule.cs"
                if (csharp2cuda_temp_128)
#line 385 "ComplexModule.cs"
                {
#line 385 "ComplexModule.cs"
                    int csharp2cuda_temp_130 = (first)->count;
#line 385 "ComplexModule.cs"
                    csharp2cuda_temp_129 = ((frequency) < (csharp2cuda_temp_130));
#line 385 "ComplexModule.cs"
                }
#line 385 "ComplexModule.cs"
                else
#line 385 "ComplexModule.cs"
                {
#line 385 "ComplexModule.cs"
                    csharp2cuda_temp_129 = false;
#line 385 "ComplexModule.cs"
                }
#line 385 "ComplexModule.cs"
                if (!(csharp2cuda_temp_129))
#line 385 "ComplexModule.cs"
                    break;
                {
                    MathBlockComplexValue sum = mathblocks_complex_make(0.0f, 0.0f);
                    {
#line 388 "ComplexModule.cs"
                        int index = 0;
#line 388 "ComplexModule.cs"
                        while (true)
#line 388 "ComplexModule.cs"
                        {
#line 388 "ComplexModule.cs"
                            int csharp2cuda_temp_132 = (first)->count;
#line 388 "ComplexModule.cs"
                            if (!(((index) < (csharp2cuda_temp_132))))
#line 388 "ComplexModule.cs"
                                break;
                            {
#line 391 "ComplexModule.cs"
                                int csharp2cuda_temp_133 = (first)->count;
#line 390 "ComplexModule.cs"
                                float angle = __fdiv_rn(__fmul_rn(__fmul_rn(__fmul_rn((-(2.0f)), 3.1415927f), ((float)(frequency))), ((float)(index))), ((float)(csharp2cuda_temp_133)));
#line 392 "ComplexModule.cs"
                                MathBlockComplexValue* csharp2cuda_temp_134 = &(sum);
#line 395 "ComplexModule.cs"
                                float csharp2cuda_temp_135 = (source)[index];
#line 392 "ComplexModule.cs"
                                (*(csharp2cuda_temp_134) = mathblocks_complex_add(sum, mathblocks_complex_multiply(mathblocks_complex_make(csharp2cuda_temp_135, 0.0f), mathblocks_complex_from_polar(1.0f, angle))));
#line 389 "ComplexModule.cs"
                            }
#line 388 "ComplexModule.cs"
                            int* csharp2cuda_temp_131 = &(index);
#line 388 "ComplexModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_131));
#line 388 "ComplexModule.cs"
                        }
#line 388 "ComplexModule.cs"
                    }
#line 398 "ComplexModule.cs"
                    MathBlockComplexValue* csharp2cuda_temp_136 = &((result)[frequency]);
#line 398 "ComplexModule.cs"
                    (*(csharp2cuda_temp_136) = sum);
                    if ((!(mathblocks_complex_finite(sum))))
#line 399 "ComplexModule.cs"
                    {
#line 399 "ComplexModule.cs"
                        atomicExch(&((output)->valid), 0);
#line 399 "ComplexModule.cs"
                    }
#line 386 "ComplexModule.cs"
                }
#line 385 "ComplexModule.cs"
                int* csharp2cuda_temp_126 = &(frequency);
#line 385 "ComplexModule.cs"
                int csharp2cuda_temp_127 = *(csharp2cuda_temp_126);
#line 385 "ComplexModule.cs"
                (*(csharp2cuda_temp_126) = csharp2cuda_i32_add(csharp2cuda_temp_127, blockDim.x));
#line 385 "ComplexModule.cs"
            }
#line 385 "ComplexModule.cs"
        }
#line 401 "ComplexModule.cs"
        return;
#line 376 "ComplexModule.cs"
    }
#line 404 "ComplexModule.cs"
    if (((opcode) == (20)))
    {
        int csharp2cuda_temp_137 = (first)->count;
#line 406 "ComplexModule.cs"
        bool csharp2cuda_temp_138 = mathblocks_complex_shape(output, csharp2cuda_temp_137);
#line 406 "ComplexModule.cs"
        if ((!(csharp2cuda_temp_138)))
#line 406 "ComplexModule.cs"
        {
            return;
#line 406 "ComplexModule.cs"
        }
#line 408 "ComplexModule.cs"
        if (((thread) == (0)))
        {
            int csharp2cuda_temp_139 = (first)->count;
#line 410 "ComplexModule.cs"
            if (((csharp2cuda_temp_139) <= (0)))
#line 410 "ComplexModule.cs"
            {
#line 410 "ComplexModule.cs"
                int* csharp2cuda_temp_140 = &((output)->valid);
#line 410 "ComplexModule.cs"
                (*(csharp2cuda_temp_140) = 0);
#line 410 "ComplexModule.cs"
            }
#line 409 "ComplexModule.cs"
        }
#line 412 "ComplexModule.cs"
        __syncthreads();
        {
#line 413 "ComplexModule.cs"
            int index = thread;
#line 413 "ComplexModule.cs"
            while (true)
#line 413 "ComplexModule.cs"
            {
#line 413 "ComplexModule.cs"
                bool csharp2cuda_temp_143 = (output)->valid;
#line 413 "ComplexModule.cs"
                bool csharp2cuda_temp_144;
#line 413 "ComplexModule.cs"
                if (csharp2cuda_temp_143)
#line 413 "ComplexModule.cs"
                {
#line 413 "ComplexModule.cs"
                    int csharp2cuda_temp_145 = (first)->count;
#line 413 "ComplexModule.cs"
                    csharp2cuda_temp_144 = ((index) < (csharp2cuda_temp_145));
#line 413 "ComplexModule.cs"
                }
#line 413 "ComplexModule.cs"
                else
#line 413 "ComplexModule.cs"
                {
#line 413 "ComplexModule.cs"
                    csharp2cuda_temp_144 = false;
#line 413 "ComplexModule.cs"
                }
#line 413 "ComplexModule.cs"
                if (!(csharp2cuda_temp_144))
#line 413 "ComplexModule.cs"
                    break;
                {
                    MathBlockComplexValue sum = mathblocks_complex_make(0.0f, 0.0f);
                    {
#line 416 "ComplexModule.cs"
                        int frequency = 0;
#line 416 "ComplexModule.cs"
                        while (true)
#line 416 "ComplexModule.cs"
                        {
#line 416 "ComplexModule.cs"
                            int csharp2cuda_temp_147 = (first)->count;
#line 416 "ComplexModule.cs"
                            if (!(((frequency) < (csharp2cuda_temp_147))))
#line 416 "ComplexModule.cs"
                                break;
                            {
#line 419 "ComplexModule.cs"
                                int csharp2cuda_temp_148 = (first)->count;
#line 418 "ComplexModule.cs"
                                float angle = __fdiv_rn(__fmul_rn(__fmul_rn(__fmul_rn(2.0f, 3.1415927f), ((float)(frequency))), ((float)(index))), ((float)(csharp2cuda_temp_148)));
#line 420 "ComplexModule.cs"
                                MathBlockComplexValue* csharp2cuda_temp_149 = &(sum);
#line 423 "ComplexModule.cs"
                                MathBlockComplexValue csharp2cuda_temp_150 = (complex_first)[frequency];
#line 420 "ComplexModule.cs"
                                (*(csharp2cuda_temp_149) = mathblocks_complex_add(sum, mathblocks_complex_multiply(csharp2cuda_temp_150, mathblocks_complex_from_polar(1.0f, angle))));
#line 417 "ComplexModule.cs"
                            }
#line 416 "ComplexModule.cs"
                            int* csharp2cuda_temp_146 = &(frequency);
#line 416 "ComplexModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_146));
#line 416 "ComplexModule.cs"
                        }
#line 416 "ComplexModule.cs"
                    }
#line 426 "ComplexModule.cs"
                    MathBlockComplexValue* csharp2cuda_temp_151 = &((result)[index]);
#line 428 "ComplexModule.cs"
                    int csharp2cuda_temp_152 = (first)->count;
#line 426 "ComplexModule.cs"
                    (*(csharp2cuda_temp_151) = mathblocks_complex_divide(sum, mathblocks_complex_make(((float)(csharp2cuda_temp_152)), 0.0f)));
#line 429 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_153 = (result)[index];
#line 429 "ComplexModule.cs"
                    if ((!(mathblocks_complex_finite(csharp2cuda_temp_153))))
#line 429 "ComplexModule.cs"
                    {
#line 429 "ComplexModule.cs"
                        atomicExch(&((output)->valid), 0);
#line 429 "ComplexModule.cs"
                    }
#line 414 "ComplexModule.cs"
                }
#line 413 "ComplexModule.cs"
                int* csharp2cuda_temp_141 = &(index);
#line 413 "ComplexModule.cs"
                int csharp2cuda_temp_142 = *(csharp2cuda_temp_141);
#line 413 "ComplexModule.cs"
                (*(csharp2cuda_temp_141) = csharp2cuda_i32_add(csharp2cuda_temp_142, blockDim.x));
#line 413 "ComplexModule.cs"
            }
#line 413 "ComplexModule.cs"
        }
#line 405 "ComplexModule.cs"
    }
#line 205 "ComplexModule.cs"
}

#line 89 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_divide(
    MathBlockComplexValue left,
    MathBlockComplexValue right)
#line 93 "ComplexModule.cs"
{
#line 95 "ComplexModule.cs"
    float csharp2cuda_temp_0 = (left).real;
#line 95 "ComplexModule.cs"
    double a = ((double)(csharp2cuda_temp_0));
    float csharp2cuda_temp_1 = (left).imaginary;
#line 96 "ComplexModule.cs"
    double b = ((double)(csharp2cuda_temp_1));
    float csharp2cuda_temp_2 = (right).real;
#line 97 "ComplexModule.cs"
    double c = ((double)(csharp2cuda_temp_2));
    float csharp2cuda_temp_3 = (right).imaginary;
#line 98 "ComplexModule.cs"
    double d = ((double)(csharp2cuda_temp_3));
    double reciprocal = __ddiv_rn(1.0, __dadd_rn(__dmul_rn(c, c), __dmul_rn(d, d)));
    return mathblocks_complex_make(((float)(__dmul_rn(__dadd_rn(__dmul_rn(a, c), __dmul_rn(b, d)), reciprocal))), ((float)(__dmul_rn(__dsub_rn(__dmul_rn(b, c), __dmul_rn(a, d)), reciprocal))));
#line 93 "ComplexModule.cs"
}

#line 134 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_exponential(MathBlockComplexValue value)
#line 136 "ComplexModule.cs"
{
    float csharp2cuda_temp_0 = (value).real;
#line 137 "ComplexModule.cs"
    float scale = mathblocks_exponential(csharp2cuda_temp_0);
#line 139 "ComplexModule.cs"
    float csharp2cuda_temp_1 = (value).imaginary;
    float csharp2cuda_temp_2 = (value).imaginary;
#line 138 "ComplexModule.cs"
    return mathblocks_complex_make(__fmul_rn(scale, mathblocks_cosine(csharp2cuda_temp_1)), __fmul_rn(scale, mathblocks_sine(csharp2cuda_temp_2)));
#line 136 "ComplexModule.cs"
}

#line 179 "ComplexModule.cs"
__device__ bool mathblocks_complex_finite(MathBlockComplexValue value)
#line 181 "ComplexModule.cs"
{
    float csharp2cuda_temp_0 = (value).real;
#line 182 "ComplexModule.cs"
    bool csharp2cuda_temp_1;
#line 182 "ComplexModule.cs"
    if (isfinite(csharp2cuda_temp_0))
#line 182 "ComplexModule.cs"
    {
#line 182 "ComplexModule.cs"
        float csharp2cuda_temp_2 = (value).imaginary;
#line 182 "ComplexModule.cs"
        csharp2cuda_temp_1 = isfinite(csharp2cuda_temp_2);
#line 182 "ComplexModule.cs"
    }
#line 182 "ComplexModule.cs"
    else
#line 182 "ComplexModule.cs"
    {
#line 182 "ComplexModule.cs"
        csharp2cuda_temp_1 = false;
#line 182 "ComplexModule.cs"
    }
#line 182 "ComplexModule.cs"
    return csharp2cuda_temp_1;
#line 181 "ComplexModule.cs"
}

#line 171 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_from_polar(float magnitude, float phase)
#line 173 "ComplexModule.cs"
{
    return mathblocks_complex_make(__fmul_rn(magnitude, mathblocks_cosine(phase)), __fmul_rn(magnitude, mathblocks_sine(phase)));
#line 173 "ComplexModule.cs"
}

#line 143 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_logarithm(MathBlockComplexValue value)
#line 145 "ComplexModule.cs"
{
    return mathblocks_complex_make(mathblocks_natural_logarithm(mathblocks_complex_magnitude(value)), mathblocks_complex_phase(value));
#line 145 "ComplexModule.cs"
}

#line 111 "ComplexModule.cs"
__device__ float mathblocks_complex_magnitude(MathBlockComplexValue value)
#line 113 "ComplexModule.cs"
{
    float csharp2cuda_temp_0 = (value).real;
#line 114 "ComplexModule.cs"
    float real = fabsf(csharp2cuda_temp_0);
    float csharp2cuda_temp_1 = (value).imaginary;
#line 115 "ComplexModule.cs"
    float imaginary = fabsf(csharp2cuda_temp_1);
    if (((real) < (imaginary)))
    {
        float temporary = real;
        float* csharp2cuda_temp_2 = &(real);
#line 119 "ComplexModule.cs"
        (*(csharp2cuda_temp_2) = imaginary);
        float* csharp2cuda_temp_3 = &(imaginary);
#line 120 "ComplexModule.cs"
        (*(csharp2cuda_temp_3) = temporary);
#line 117 "ComplexModule.cs"
    }
#line 122 "ComplexModule.cs"
    if (((real) == (0.0f)))
#line 122 "ComplexModule.cs"
    {
        return 0.0f;
#line 122 "ComplexModule.cs"
    }
#line 124 "ComplexModule.cs"
    float ratio = __fdiv_rn(imaginary, real);
    return __fmul_rn(real, mathblocks_square_root(__fadd_rn(1.0f, __fmul_rn(ratio, ratio))));
#line 113 "ComplexModule.cs"
}

#line 54 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_make(float real, float imaginary)
#line 56 "ComplexModule.cs"
{
    MathBlockComplexValue result;
    float* csharp2cuda_temp_0 = &((result).real);
#line 58 "ComplexModule.cs"
    (*(csharp2cuda_temp_0) = real);
    float* csharp2cuda_temp_1 = &((result).imaginary);
#line 59 "ComplexModule.cs"
    (*(csharp2cuda_temp_1) = imaginary);
    return result;
#line 56 "ComplexModule.cs"
}

#line 79 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_multiply(
    MathBlockComplexValue left,
    MathBlockComplexValue right)
#line 83 "ComplexModule.cs"
{
#line 85 "ComplexModule.cs"
    float csharp2cuda_temp_0 = (left).real;
#line 85 "ComplexModule.cs"
    float csharp2cuda_temp_1 = (right).real;
#line 85 "ComplexModule.cs"
    float csharp2cuda_temp_2 = (left).imaginary;
#line 85 "ComplexModule.cs"
    float csharp2cuda_temp_3 = (right).imaginary;
    float csharp2cuda_temp_4 = (left).real;
#line 86 "ComplexModule.cs"
    float csharp2cuda_temp_5 = (right).imaginary;
#line 86 "ComplexModule.cs"
    float csharp2cuda_temp_6 = (left).imaginary;
#line 86 "ComplexModule.cs"
    float csharp2cuda_temp_7 = (right).real;
#line 84 "ComplexModule.cs"
    return mathblocks_complex_make(__fsub_rn(__fmul_rn(csharp2cuda_temp_0, csharp2cuda_temp_1), __fmul_rn(csharp2cuda_temp_2, csharp2cuda_temp_3)), __fadd_rn(__fmul_rn(csharp2cuda_temp_4, csharp2cuda_temp_5), __fmul_rn(csharp2cuda_temp_6, csharp2cuda_temp_7)));
#line 83 "ComplexModule.cs"
}

#line 128 "ComplexModule.cs"
__device__ float mathblocks_complex_phase(MathBlockComplexValue value)
#line 130 "ComplexModule.cs"
{
    float csharp2cuda_temp_0 = (value).imaginary;
#line 131 "ComplexModule.cs"
    float csharp2cuda_temp_1 = (value).real;
#line 131 "ComplexModule.cs"
    return mathblocks_arc_tangent_2(csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 130 "ComplexModule.cs"
}

#line 162 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_power(
    MathBlockComplexValue value,
    MathBlockComplexValue exponent)
#line 166 "ComplexModule.cs"
{
    return mathblocks_complex_exponential(mathblocks_complex_multiply(exponent, mathblocks_complex_logarithm(value)));
#line 166 "ComplexModule.cs"
}

#line 185 "ComplexModule.cs"
__device__ bool mathblocks_complex_shape(MathBlockSlot* output, int count)
#line 187 "ComplexModule.cs"
{
    bool fits = mathblocks_result_fits(output, ((long long)(count)));
    if (((threadIdx.x) == (0)))
    {
        int* csharp2cuda_temp_0 = &((output)->rows);
#line 191 "ComplexModule.cs"
        (*(csharp2cuda_temp_0) = count);
        int* csharp2cuda_temp_1 = &((output)->count);
#line 192 "ComplexModule.cs"
        (*(csharp2cuda_temp_1) = count);
        if ((!(fits)))
#line 193 "ComplexModule.cs"
        {
            int* csharp2cuda_temp_2 = &((output)->valid);
#line 194 "ComplexModule.cs"
            (*(csharp2cuda_temp_2) = 0);
#line 193 "ComplexModule.cs"
        }
#line 190 "ComplexModule.cs"
    }
#line 196 "ComplexModule.cs"
    return fits;
#line 187 "ComplexModule.cs"
}

#line 151 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_square_root(MathBlockComplexValue value)
#line 153 "ComplexModule.cs"
{
    float csharp2cuda_temp_0 = (value).real;
#line 154 "ComplexModule.cs"
    bool csharp2cuda_temp_1;
#line 154 "ComplexModule.cs"
    if (((csharp2cuda_temp_0) == (0.0f)))
#line 154 "ComplexModule.cs"
    {
#line 154 "ComplexModule.cs"
        float csharp2cuda_temp_2 = (value).imaginary;
#line 154 "ComplexModule.cs"
        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) == (0.0f));
#line 154 "ComplexModule.cs"
    }
#line 154 "ComplexModule.cs"
    else
#line 154 "ComplexModule.cs"
    {
#line 154 "ComplexModule.cs"
        csharp2cuda_temp_1 = false;
#line 154 "ComplexModule.cs"
    }
#line 154 "ComplexModule.cs"
    if (csharp2cuda_temp_1)
#line 154 "ComplexModule.cs"
    {
        float csharp2cuda_temp_3 = (value).imaginary;
#line 155 "ComplexModule.cs"
        return mathblocks_complex_make(0.0f, csharp2cuda_temp_3);
#line 154 "ComplexModule.cs"
    }
#line 156 "ComplexModule.cs"
    float magnitude = mathblocks_complex_magnitude(value);
#line 158 "ComplexModule.cs"
    float csharp2cuda_temp_4 = (value).real;
#line 158 "ComplexModule.cs"
    float csharp2cuda_temp_5 = __fdiv_rn(__fadd_rn(magnitude, csharp2cuda_temp_4), 2.0f);
    float csharp2cuda_temp_6 = (value).real;
#line 159 "ComplexModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(__fsub_rn(magnitude, csharp2cuda_temp_6), 2.0f);
#line 159 "ComplexModule.cs"
    float csharp2cuda_temp_8 = (value).imaginary;
#line 157 "ComplexModule.cs"
    return mathblocks_complex_make(mathblocks_square_root(csharp2cuda_temp_5), copysignf(mathblocks_square_root(csharp2cuda_temp_7), csharp2cuda_temp_8));
#line 153 "ComplexModule.cs"
}

#line 71 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_subtract(
    MathBlockComplexValue left,
    MathBlockComplexValue right)
#line 75 "ComplexModule.cs"
{
    float csharp2cuda_temp_0 = (left).real;
#line 76 "ComplexModule.cs"
    float csharp2cuda_temp_1 = (right).real;
#line 76 "ComplexModule.cs"
    float csharp2cuda_temp_2 = (left).imaginary;
#line 76 "ComplexModule.cs"
    float csharp2cuda_temp_3 = (right).imaginary;
#line 76 "ComplexModule.cs"
    return mathblocks_complex_make(__fsub_rn(csharp2cuda_temp_0, csharp2cuda_temp_1), __fsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 75 "ComplexModule.cs"
}