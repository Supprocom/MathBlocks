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

#line 66 "ComplexModule.cs"
struct MathBlockComplexValue
{
    float real;
    float imaginary;
};

#line 81 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_add(
    MathBlockComplexValue left,
    MathBlockComplexValue right);

#line 140 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_conjugate(MathBlockComplexValue value);

#line 234 "ComplexModule.cs"
__device__ void mathblocks_complex_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 107 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_divide(
    MathBlockComplexValue left,
    MathBlockComplexValue right);

#line 169 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_exponential(MathBlockComplexValue value);

#line 214 "ComplexModule.cs"
__device__ bool mathblocks_complex_finite(MathBlockComplexValue value);

#line 206 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_from_polar(float magnitude, float phase);

#line 178 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_logarithm(MathBlockComplexValue value);

#line 146 "ComplexModule.cs"
__device__ float mathblocks_complex_magnitude(MathBlockComplexValue value);

#line 72 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_make(float real, float imaginary);

#line 97 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_multiply(
    MathBlockComplexValue left,
    MathBlockComplexValue right);

#line 163 "ComplexModule.cs"
__device__ float mathblocks_complex_phase(MathBlockComplexValue value);

#line 197 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_power(
    MathBlockComplexValue value,
    MathBlockComplexValue exponent);

#line 220 "ComplexModule.cs"
__device__ bool mathblocks_complex_shape(MathBlockSlot* output, int count);

#line 186 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_square_root(MathBlockComplexValue value);

#line 89 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_subtract(
    MathBlockComplexValue left,
    MathBlockComplexValue right);

#line 81 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_add(
    MathBlockComplexValue left,
    MathBlockComplexValue right)
#line 85 "ComplexModule.cs"
{
    float csharp2cuda_temp_0 = (left).real;
#line 86 "ComplexModule.cs"
    float csharp2cuda_temp_1 = (right).real;
#line 86 "ComplexModule.cs"
    float csharp2cuda_temp_2 = (left).imaginary;
#line 86 "ComplexModule.cs"
    float csharp2cuda_temp_3 = (right).imaginary;
#line 86 "ComplexModule.cs"
    return mathblocks_complex_make(__fadd_rn(csharp2cuda_temp_0, csharp2cuda_temp_1), __fadd_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 85 "ComplexModule.cs"
}

#line 140 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_conjugate(MathBlockComplexValue value)
#line 142 "ComplexModule.cs"
{
    float csharp2cuda_temp_0 = (value).real;
#line 143 "ComplexModule.cs"
    float csharp2cuda_temp_1 = (value).imaginary;
#line 143 "ComplexModule.cs"
    return mathblocks_complex_make(csharp2cuda_temp_0, (-(csharp2cuda_temp_1)));
#line 142 "ComplexModule.cs"
}

#line 234 "ComplexModule.cs"
__device__ void mathblocks_complex_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 240 "ComplexModule.cs"
{
    int thread = threadIdx.x;
    MathBlockSlot* csharp2cuda_temp_0;
#line 242 "ComplexModule.cs"
    if (((input_count) > (0)))
#line 242 "ComplexModule.cs"
    {
#line 242 "ComplexModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
#line 242 "ComplexModule.cs"
    }
#line 242 "ComplexModule.cs"
    else
#line 242 "ComplexModule.cs"
    {
#line 242 "ComplexModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
#line 242 "ComplexModule.cs"
    }
#line 242 "ComplexModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
    MathBlockSlot* csharp2cuda_temp_1;
#line 243 "ComplexModule.cs"
    if (((input_count) > (1)))
#line 243 "ComplexModule.cs"
    {
#line 243 "ComplexModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
#line 243 "ComplexModule.cs"
    }
#line 243 "ComplexModule.cs"
    else
#line 243 "ComplexModule.cs"
    {
#line 243 "ComplexModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
#line 243 "ComplexModule.cs"
    }
#line 243 "ComplexModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
    if (((thread) == (0)))
    {
        float* csharp2cuda_temp_2 = &((output)->scalar_value);
#line 246 "ComplexModule.cs"
        (*(csharp2cuda_temp_2) = 0.0f);
        int* csharp2cuda_temp_3 = &((output)->boolean_value);
#line 247 "ComplexModule.cs"
        (*(csharp2cuda_temp_3) = 0);
        int* csharp2cuda_temp_4 = &((output)->valid);
#line 248 "ComplexModule.cs"
        (*(csharp2cuda_temp_4) = 1);
        {
#line 249 "ComplexModule.cs"
            int index = 0;
#line 249 "ComplexModule.cs"
            while (true)
#line 249 "ComplexModule.cs"
            {
#line 249 "ComplexModule.cs"
                if (!(((index) < (input_count))))
#line 249 "ComplexModule.cs"
                    break;
                MathBlockSlot* csharp2cuda_temp_6 = (inputs)[index];
#line 250 "ComplexModule.cs"
                bool csharp2cuda_temp_7;
#line 250 "ComplexModule.cs"
                if (!(((((void*)(csharp2cuda_temp_6))) == (((void*)(nullptr))))))
#line 250 "ComplexModule.cs"
                {
#line 250 "ComplexModule.cs"
                    MathBlockSlot* csharp2cuda_temp_8 = (inputs)[index];
#line 250 "ComplexModule.cs"
                    bool csharp2cuda_temp_9 = (csharp2cuda_temp_8)->valid;
#line 250 "ComplexModule.cs"
                    csharp2cuda_temp_7 = (!(csharp2cuda_temp_9));
#line 250 "ComplexModule.cs"
                }
#line 250 "ComplexModule.cs"
                else
#line 250 "ComplexModule.cs"
                {
#line 250 "ComplexModule.cs"
                    csharp2cuda_temp_7 = true;
#line 250 "ComplexModule.cs"
                }
#line 250 "ComplexModule.cs"
                if (csharp2cuda_temp_7)
#line 250 "ComplexModule.cs"
                {
#line 250 "ComplexModule.cs"
                    int* csharp2cuda_temp_10 = &((output)->valid);
#line 250 "ComplexModule.cs"
                    (*(csharp2cuda_temp_10) = 0);
#line 250 "ComplexModule.cs"
                }
#line 249 "ComplexModule.cs"
                int* csharp2cuda_temp_5 = &(index);
#line 249 "ComplexModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
#line 249 "ComplexModule.cs"
            }
#line 249 "ComplexModule.cs"
        }
#line 245 "ComplexModule.cs"
    }
#line 252 "ComplexModule.cs"
    __syncthreads();
    bool csharp2cuda_temp_11 = (output)->valid;
#line 253 "ComplexModule.cs"
    if ((!(csharp2cuda_temp_11)))
#line 253 "ComplexModule.cs"
    {
        return;
#line 253 "ComplexModule.cs"
    }
#line 256 "ComplexModule.cs"
    unsigned long long csharp2cuda_temp_12 = (output)->data_pointer;
#line 256 "ComplexModule.cs"
    MathBlockComplexValue* result = ((MathBlockComplexValue*)(csharp2cuda_temp_12));
#line 258 "ComplexModule.cs"
    MathBlockComplexValue* csharp2cuda_temp_13;
#line 258 "ComplexModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
#line 258 "ComplexModule.cs"
    {
#line 258 "ComplexModule.cs"
        csharp2cuda_temp_13 = ((MathBlockComplexValue*)(nullptr));
#line 258 "ComplexModule.cs"
    }
#line 258 "ComplexModule.cs"
    else
#line 258 "ComplexModule.cs"
    {
#line 258 "ComplexModule.cs"
        unsigned long long csharp2cuda_temp_14 = (first)->data_pointer;
#line 258 "ComplexModule.cs"
        csharp2cuda_temp_13 = ((MathBlockComplexValue*)(csharp2cuda_temp_14));
#line 258 "ComplexModule.cs"
    }
#line 257 "ComplexModule.cs"
    const MathBlockComplexValue* complex_first = csharp2cuda_temp_13;
#line 260 "ComplexModule.cs"
    MathBlockComplexValue* csharp2cuda_temp_15;
#line 260 "ComplexModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
#line 260 "ComplexModule.cs"
    {
#line 260 "ComplexModule.cs"
        csharp2cuda_temp_15 = ((MathBlockComplexValue*)(nullptr));
#line 260 "ComplexModule.cs"
    }
#line 260 "ComplexModule.cs"
    else
#line 260 "ComplexModule.cs"
    {
#line 260 "ComplexModule.cs"
        unsigned long long csharp2cuda_temp_16 = (second)->data_pointer;
#line 260 "ComplexModule.cs"
        csharp2cuda_temp_15 = ((MathBlockComplexValue*)(csharp2cuda_temp_16));
#line 260 "ComplexModule.cs"
    }
#line 259 "ComplexModule.cs"
    const MathBlockComplexValue* complex_second = csharp2cuda_temp_15;
#line 262 "ComplexModule.cs"
    if (((opcode) <= (13)))
    {
        if (((thread) != (0)))
#line 264 "ComplexModule.cs"
        {
            return;
#line 264 "ComplexModule.cs"
        }
#line 266 "ComplexModule.cs"
        MathBlockComplexValue value = mathblocks_complex_make(0.0f, 0.0f);
        switch (opcode)
#line 267 "ComplexModule.cs"
        {
#line 269 "ComplexModule.cs"
            case 0:
#line 269 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_17 = &(value);
#line 270 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_18 = (complex_first)[0];
#line 270 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_19 = (complex_second)[0];
#line 270 "ComplexModule.cs"
                    (*(csharp2cuda_temp_17) = mathblocks_complex_add(csharp2cuda_temp_18, csharp2cuda_temp_19));
                    break;
#line 269 "ComplexModule.cs"
                }
#line 272 "ComplexModule.cs"
            case 1:
#line 272 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_20 = &(value);
#line 273 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_21 = (complex_first)[0];
#line 273 "ComplexModule.cs"
                    (*(csharp2cuda_temp_20) = mathblocks_complex_conjugate(csharp2cuda_temp_21));
                    break;
#line 272 "ComplexModule.cs"
                }
#line 275 "ComplexModule.cs"
            case 2:
#line 275 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_22 = &(value);
#line 276 "ComplexModule.cs"
                    float csharp2cuda_temp_23 = (first)->scalar_value;
#line 276 "ComplexModule.cs"
                    float csharp2cuda_temp_24 = (second)->scalar_value;
#line 276 "ComplexModule.cs"
                    (*(csharp2cuda_temp_22) = mathblocks_complex_make(csharp2cuda_temp_23, csharp2cuda_temp_24));
                    break;
#line 275 "ComplexModule.cs"
                }
#line 278 "ComplexModule.cs"
            case 3:
#line 278 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_25 = &(value);
#line 279 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_26 = (complex_first)[0];
#line 279 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_27 = (complex_second)[0];
#line 279 "ComplexModule.cs"
                    (*(csharp2cuda_temp_25) = mathblocks_complex_divide(csharp2cuda_temp_26, csharp2cuda_temp_27));
                    break;
#line 278 "ComplexModule.cs"
                }
#line 281 "ComplexModule.cs"
            case 4:
#line 281 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_28 = &(value);
#line 282 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_29 = (complex_first)[0];
#line 282 "ComplexModule.cs"
                    (*(csharp2cuda_temp_28) = mathblocks_complex_exponential(csharp2cuda_temp_29));
                    break;
#line 281 "ComplexModule.cs"
                }
#line 284 "ComplexModule.cs"
            case 5:
#line 284 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_30 = &(value);
#line 285 "ComplexModule.cs"
                    float csharp2cuda_temp_31 = (first)->scalar_value;
#line 285 "ComplexModule.cs"
                    float csharp2cuda_temp_32 = (second)->scalar_value;
#line 285 "ComplexModule.cs"
                    (*(csharp2cuda_temp_30) = mathblocks_complex_from_polar(csharp2cuda_temp_31, csharp2cuda_temp_32));
                    break;
#line 284 "ComplexModule.cs"
                }
#line 287 "ComplexModule.cs"
            case 6:
#line 287 "ComplexModule.cs"
                {
                    float* csharp2cuda_temp_33 = &((output)->scalar_value);
#line 288 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_34 = (complex_first)[0];
#line 288 "ComplexModule.cs"
                    (*(csharp2cuda_temp_33) = mathblocks_complex_magnitude(csharp2cuda_temp_34));
                    float csharp2cuda_temp_35 = (output)->scalar_value;
#line 289 "ComplexModule.cs"
                    if ((!(isfinite(csharp2cuda_temp_35))))
#line 289 "ComplexModule.cs"
                    {
#line 289 "ComplexModule.cs"
                        int* csharp2cuda_temp_36 = &((output)->valid);
#line 289 "ComplexModule.cs"
                        (*(csharp2cuda_temp_36) = 0);
#line 289 "ComplexModule.cs"
                    }
                    int* csharp2cuda_temp_37 = &((output)->count);
#line 290 "ComplexModule.cs"
                    (*(csharp2cuda_temp_37) = 0);
                    return;
#line 287 "ComplexModule.cs"
                }
#line 292 "ComplexModule.cs"
            case 7:
#line 292 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_38 = &(value);
#line 293 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_39 = (complex_first)[0];
#line 293 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_40 = (complex_second)[0];
#line 293 "ComplexModule.cs"
                    (*(csharp2cuda_temp_38) = mathblocks_complex_multiply(csharp2cuda_temp_39, csharp2cuda_temp_40));
                    break;
#line 292 "ComplexModule.cs"
                }
#line 295 "ComplexModule.cs"
            case 8:
#line 295 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_41 = &(value);
#line 296 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_42 = (complex_first)[0];
#line 296 "ComplexModule.cs"
                    (*(csharp2cuda_temp_41) = mathblocks_complex_logarithm(csharp2cuda_temp_42));
                    break;
#line 295 "ComplexModule.cs"
                }
#line 298 "ComplexModule.cs"
            case 9:
#line 298 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_43 = &(value);
#line 299 "ComplexModule.cs"
                    float csharp2cuda_temp_44 = ((complex_first)[0]).real;
#line 299 "ComplexModule.cs"
                    float csharp2cuda_temp_45 = ((complex_first)[0]).imaginary;
#line 299 "ComplexModule.cs"
                    (*(csharp2cuda_temp_43) = mathblocks_complex_make((-(csharp2cuda_temp_44)), (-(csharp2cuda_temp_45))));
                    break;
#line 298 "ComplexModule.cs"
                }
#line 301 "ComplexModule.cs"
            case 10:
#line 301 "ComplexModule.cs"
                {
                    float* csharp2cuda_temp_46 = &((output)->scalar_value);
#line 302 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_47 = (complex_first)[0];
#line 302 "ComplexModule.cs"
                    (*(csharp2cuda_temp_46) = mathblocks_complex_phase(csharp2cuda_temp_47));
                    int* csharp2cuda_temp_48 = &((output)->count);
#line 303 "ComplexModule.cs"
                    (*(csharp2cuda_temp_48) = 0);
                    return;
#line 301 "ComplexModule.cs"
                }
#line 305 "ComplexModule.cs"
            case 11:
#line 305 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_49 = &(value);
#line 306 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_50 = (complex_first)[0];
#line 306 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_51 = (complex_second)[0];
#line 306 "ComplexModule.cs"
                    (*(csharp2cuda_temp_49) = mathblocks_complex_power(csharp2cuda_temp_50, csharp2cuda_temp_51));
                    break;
#line 305 "ComplexModule.cs"
                }
#line 308 "ComplexModule.cs"
            case 12:
#line 308 "ComplexModule.cs"
                {
                    MathBlockComplexValue* csharp2cuda_temp_52 = &(value);
#line 309 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_53 = (complex_first)[0];
#line 309 "ComplexModule.cs"
                    (*(csharp2cuda_temp_52) = mathblocks_complex_square_root(csharp2cuda_temp_53));
                    break;
#line 308 "ComplexModule.cs"
                }
#line 311 "ComplexModule.cs"
            case 13:
                MathBlockComplexValue* csharp2cuda_temp_54 = &(value);
#line 312 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_55 = (complex_first)[0];
#line 312 "ComplexModule.cs"
                MathBlockComplexValue csharp2cuda_temp_56 = (complex_second)[0];
#line 312 "ComplexModule.cs"
                (*(csharp2cuda_temp_54) = mathblocks_complex_subtract(csharp2cuda_temp_55, csharp2cuda_temp_56));
                break;
#line 267 "ComplexModule.cs"
        }
#line 315 "ComplexModule.cs"
        int* csharp2cuda_temp_57 = &((output)->rows);
#line 315 "ComplexModule.cs"
        (*(csharp2cuda_temp_57) = 0);
        int* csharp2cuda_temp_58 = &((output)->columns);
#line 316 "ComplexModule.cs"
        (*(csharp2cuda_temp_58) = 0);
        int* csharp2cuda_temp_59 = &((output)->count);
#line 317 "ComplexModule.cs"
        (*(csharp2cuda_temp_59) = 1);
#line 319 "ComplexModule.cs"
        bool csharp2cuda_temp_60 = mathblocks_result_fits(output, ((long long)(1)));
#line 319 "ComplexModule.cs"
        if ((!(csharp2cuda_temp_60)))
        {
            int* csharp2cuda_temp_61 = &((output)->valid);
#line 321 "ComplexModule.cs"
            (*(csharp2cuda_temp_61) = 0);
            return;
#line 320 "ComplexModule.cs"
        }
#line 324 "ComplexModule.cs"
        MathBlockComplexValue* csharp2cuda_temp_62 = &((result)[0]);
#line 324 "ComplexModule.cs"
        (*(csharp2cuda_temp_62) = value);
        if ((!(mathblocks_complex_finite(value))))
#line 325 "ComplexModule.cs"
        {
#line 325 "ComplexModule.cs"
            int* csharp2cuda_temp_63 = &((output)->valid);
#line 325 "ComplexModule.cs"
            (*(csharp2cuda_temp_63) = 0);
#line 325 "ComplexModule.cs"
        }
        return;
#line 263 "ComplexModule.cs"
    }
#line 329 "ComplexModule.cs"
    if (((opcode) == (14)))
    {
        int csharp2cuda_temp_64 = (first)->count;
#line 331 "ComplexModule.cs"
        bool csharp2cuda_temp_65 = mathblocks_complex_shape(output, csharp2cuda_temp_64);
#line 331 "ComplexModule.cs"
        if ((!(csharp2cuda_temp_65)))
#line 331 "ComplexModule.cs"
        {
            return;
#line 331 "ComplexModule.cs"
        }
#line 333 "ComplexModule.cs"
        if (((thread) == (0)))
        {
            int csharp2cuda_temp_66 = (first)->count;
#line 335 "ComplexModule.cs"
            int csharp2cuda_temp_67 = (second)->count;
#line 335 "ComplexModule.cs"
            if (((csharp2cuda_temp_66) != (csharp2cuda_temp_67)))
#line 335 "ComplexModule.cs"
            {
#line 335 "ComplexModule.cs"
                int* csharp2cuda_temp_68 = &((output)->valid);
#line 335 "ComplexModule.cs"
                (*(csharp2cuda_temp_68) = 0);
#line 335 "ComplexModule.cs"
            }
#line 334 "ComplexModule.cs"
        }
#line 337 "ComplexModule.cs"
        __syncthreads();
        unsigned long long csharp2cuda_temp_69 = (first)->data_pointer;
#line 338 "ComplexModule.cs"
        const float* real = ((float*)(csharp2cuda_temp_69));
        unsigned long long csharp2cuda_temp_70 = (second)->data_pointer;
#line 339 "ComplexModule.cs"
        const float* imaginary = ((float*)(csharp2cuda_temp_70));
        {
#line 340 "ComplexModule.cs"
            int index = thread;
#line 340 "ComplexModule.cs"
            while (true)
#line 340 "ComplexModule.cs"
            {
#line 340 "ComplexModule.cs"
                bool csharp2cuda_temp_73 = (output)->valid;
#line 340 "ComplexModule.cs"
                bool csharp2cuda_temp_74;
#line 340 "ComplexModule.cs"
                if (csharp2cuda_temp_73)
#line 340 "ComplexModule.cs"
                {
#line 340 "ComplexModule.cs"
                    int csharp2cuda_temp_75 = (first)->count;
#line 340 "ComplexModule.cs"
                    csharp2cuda_temp_74 = ((index) < (csharp2cuda_temp_75));
#line 340 "ComplexModule.cs"
                }
#line 340 "ComplexModule.cs"
                else
#line 340 "ComplexModule.cs"
                {
#line 340 "ComplexModule.cs"
                    csharp2cuda_temp_74 = false;
#line 340 "ComplexModule.cs"
                }
#line 340 "ComplexModule.cs"
                if (!(csharp2cuda_temp_74))
#line 340 "ComplexModule.cs"
                    break;
                MathBlockComplexValue* csharp2cuda_temp_76 = &((result)[index]);
#line 341 "ComplexModule.cs"
                float csharp2cuda_temp_77 = (real)[index];
#line 341 "ComplexModule.cs"
                float csharp2cuda_temp_78 = (imaginary)[index];
#line 341 "ComplexModule.cs"
                (*(csharp2cuda_temp_76) = mathblocks_complex_make(csharp2cuda_temp_77, csharp2cuda_temp_78));
#line 340 "ComplexModule.cs"
                int* csharp2cuda_temp_71 = &(index);
#line 340 "ComplexModule.cs"
                int csharp2cuda_temp_72 = *(csharp2cuda_temp_71);
#line 340 "ComplexModule.cs"
                (*(csharp2cuda_temp_71) = csharp2cuda_i32_add(csharp2cuda_temp_72, blockDim.x));
#line 340 "ComplexModule.cs"
            }
#line 340 "ComplexModule.cs"
        }
#line 342 "ComplexModule.cs"
        return;
#line 330 "ComplexModule.cs"
    }
#line 345 "ComplexModule.cs"
    bool csharp2cuda_temp_79;
#line 345 "ComplexModule.cs"
    if (((opcode) >= (15)))
#line 345 "ComplexModule.cs"
    {
#line 345 "ComplexModule.cs"
        csharp2cuda_temp_79 = ((opcode) <= (17));
#line 345 "ComplexModule.cs"
    }
#line 345 "ComplexModule.cs"
    else
#line 345 "ComplexModule.cs"
    {
#line 345 "ComplexModule.cs"
        csharp2cuda_temp_79 = false;
#line 345 "ComplexModule.cs"
    }
#line 345 "ComplexModule.cs"
    if (csharp2cuda_temp_79)
    {
        int csharp2cuda_temp_80 = (first)->count;
#line 347 "ComplexModule.cs"
        bool csharp2cuda_temp_81 = mathblocks_complex_shape(output, csharp2cuda_temp_80);
#line 347 "ComplexModule.cs"
        if ((!(csharp2cuda_temp_81)))
#line 347 "ComplexModule.cs"
        {
            return;
#line 347 "ComplexModule.cs"
        }
#line 349 "ComplexModule.cs"
        __syncthreads();
        unsigned long long csharp2cuda_temp_82 = (output)->data_pointer;
#line 350 "ComplexModule.cs"
        float* projected = ((float*)(csharp2cuda_temp_82));
        {
#line 351 "ComplexModule.cs"
            int index = thread;
#line 351 "ComplexModule.cs"
            while (true)
#line 351 "ComplexModule.cs"
            {
#line 351 "ComplexModule.cs"
                bool csharp2cuda_temp_85 = (output)->valid;
#line 351 "ComplexModule.cs"
                bool csharp2cuda_temp_86;
#line 351 "ComplexModule.cs"
                if (csharp2cuda_temp_85)
#line 351 "ComplexModule.cs"
                {
#line 351 "ComplexModule.cs"
                    int csharp2cuda_temp_87 = (first)->count;
#line 351 "ComplexModule.cs"
                    csharp2cuda_temp_86 = ((index) < (csharp2cuda_temp_87));
#line 351 "ComplexModule.cs"
                }
#line 351 "ComplexModule.cs"
                else
#line 351 "ComplexModule.cs"
                {
#line 351 "ComplexModule.cs"
                    csharp2cuda_temp_86 = false;
#line 351 "ComplexModule.cs"
                }
#line 351 "ComplexModule.cs"
                if (!(csharp2cuda_temp_86))
#line 351 "ComplexModule.cs"
                    break;
                {
                    if (((opcode) == (15)))
#line 353 "ComplexModule.cs"
                    {
#line 353 "ComplexModule.cs"
                        float* csharp2cuda_temp_88 = &((projected)[index]);
#line 353 "ComplexModule.cs"
                        float csharp2cuda_temp_89 = ((complex_first)[index]).imaginary;
#line 353 "ComplexModule.cs"
                        (*(csharp2cuda_temp_88) = csharp2cuda_temp_89);
#line 353 "ComplexModule.cs"
                    }
#line 353 "ComplexModule.cs"
                    else
#line 353 "ComplexModule.cs"
                    {
                        if (((opcode) == (16)))
#line 354 "ComplexModule.cs"
                        {
#line 354 "ComplexModule.cs"
                            float* csharp2cuda_temp_90 = &((projected)[index]);
#line 354 "ComplexModule.cs"
                            MathBlockComplexValue csharp2cuda_temp_91 = (complex_first)[index];
#line 354 "ComplexModule.cs"
                            (*(csharp2cuda_temp_90) = mathblocks_complex_magnitude(csharp2cuda_temp_91));
#line 354 "ComplexModule.cs"
                        }
#line 354 "ComplexModule.cs"
                        else
#line 354 "ComplexModule.cs"
                        {
                            float* csharp2cuda_temp_92 = &((projected)[index]);
#line 355 "ComplexModule.cs"
                            float csharp2cuda_temp_93 = ((complex_first)[index]).real;
#line 355 "ComplexModule.cs"
                            (*(csharp2cuda_temp_92) = csharp2cuda_temp_93);
#line 354 "ComplexModule.cs"
                        }
#line 353 "ComplexModule.cs"
                    }
#line 356 "ComplexModule.cs"
                    float csharp2cuda_temp_94 = (projected)[index];
#line 356 "ComplexModule.cs"
                    if ((!(isfinite(csharp2cuda_temp_94))))
#line 356 "ComplexModule.cs"
                    {
#line 356 "ComplexModule.cs"
                        atomicExch(&((output)->valid), 0);
#line 356 "ComplexModule.cs"
                    }
#line 352 "ComplexModule.cs"
                }
#line 351 "ComplexModule.cs"
                int* csharp2cuda_temp_83 = &(index);
#line 351 "ComplexModule.cs"
                int csharp2cuda_temp_84 = *(csharp2cuda_temp_83);
#line 351 "ComplexModule.cs"
                (*(csharp2cuda_temp_83) = csharp2cuda_i32_add(csharp2cuda_temp_84, blockDim.x));
#line 351 "ComplexModule.cs"
            }
#line 351 "ComplexModule.cs"
        }
#line 358 "ComplexModule.cs"
        return;
#line 346 "ComplexModule.cs"
    }
#line 361 "ComplexModule.cs"
    if (((opcode) == (18)))
    {
        int count = (first)->count;
        long long cells = csharp2cuda_i64_mul(((long long)(count)), ((long long)(count)));
        if (((thread) == (0)))
        {
            int* csharp2cuda_temp_95 = &((output)->rows);
#line 367 "ComplexModule.cs"
            (*(csharp2cuda_temp_95) = count);
            int* csharp2cuda_temp_96 = &((output)->columns);
#line 368 "ComplexModule.cs"
            (*(csharp2cuda_temp_96) = count);
            int* csharp2cuda_temp_97 = &((output)->count);
#line 369 "ComplexModule.cs"
            int csharp2cuda_temp_98;
#line 369 "ComplexModule.cs"
            if (((cells) > (2147483647LL)))
#line 369 "ComplexModule.cs"
            {
#line 369 "ComplexModule.cs"
                csharp2cuda_temp_98 = csharp2cuda_i32_neg(1);
#line 369 "ComplexModule.cs"
            }
#line 369 "ComplexModule.cs"
            else
#line 369 "ComplexModule.cs"
            {
#line 369 "ComplexModule.cs"
                csharp2cuda_temp_98 = csharp2cuda_i32_from_bits(cells);
#line 369 "ComplexModule.cs"
            }
#line 369 "ComplexModule.cs"
            (*(csharp2cuda_temp_97) = csharp2cuda_temp_98);
            bool csharp2cuda_temp_99;
#line 370 "ComplexModule.cs"
            if (!(((count) <= (0))))
#line 370 "ComplexModule.cs"
            {
#line 370 "ComplexModule.cs"
                int csharp2cuda_temp_100 = (second)->count;
#line 370 "ComplexModule.cs"
                csharp2cuda_temp_99 = ((count) != (csharp2cuda_temp_100));
#line 370 "ComplexModule.cs"
            }
#line 370 "ComplexModule.cs"
            else
#line 370 "ComplexModule.cs"
            {
#line 370 "ComplexModule.cs"
                csharp2cuda_temp_99 = true;
#line 370 "ComplexModule.cs"
            }
#line 370 "ComplexModule.cs"
            if (csharp2cuda_temp_99)
#line 370 "ComplexModule.cs"
            {
                int* csharp2cuda_temp_101 = &((output)->valid);
#line 371 "ComplexModule.cs"
                (*(csharp2cuda_temp_101) = 0);
#line 370 "ComplexModule.cs"
            }
#line 366 "ComplexModule.cs"
        }
#line 373 "ComplexModule.cs"
        bool csharp2cuda_temp_102 = mathblocks_result_fits(output, cells);
#line 373 "ComplexModule.cs"
        if ((!(csharp2cuda_temp_102)))
        {
            if (((thread) == (0)))
#line 375 "ComplexModule.cs"
            {
#line 375 "ComplexModule.cs"
                int* csharp2cuda_temp_103 = &((output)->valid);
#line 375 "ComplexModule.cs"
                (*(csharp2cuda_temp_103) = 0);
#line 375 "ComplexModule.cs"
            }
            return;
#line 374 "ComplexModule.cs"
        }
#line 379 "ComplexModule.cs"
        __syncthreads();
        {
#line 380 "ComplexModule.cs"
            int index = thread;
#line 380 "ComplexModule.cs"
            while (true)
#line 380 "ComplexModule.cs"
            {
#line 380 "ComplexModule.cs"
                bool csharp2cuda_temp_106 = (output)->valid;
#line 380 "ComplexModule.cs"
                bool csharp2cuda_temp_107;
#line 380 "ComplexModule.cs"
                if (csharp2cuda_temp_106)
#line 380 "ComplexModule.cs"
                {
#line 380 "ComplexModule.cs"
                    csharp2cuda_temp_107 = ((index) < (count));
#line 380 "ComplexModule.cs"
                }
#line 380 "ComplexModule.cs"
                else
#line 380 "ComplexModule.cs"
                {
#line 380 "ComplexModule.cs"
                    csharp2cuda_temp_107 = false;
#line 380 "ComplexModule.cs"
                }
#line 380 "ComplexModule.cs"
                if (!(csharp2cuda_temp_107))
#line 380 "ComplexModule.cs"
                    break;
                {
                    MathBlockComplexValue csharp2cuda_temp_108 = (complex_first)[index];
#line 382 "ComplexModule.cs"
                    bool csharp2cuda_temp_109;
#line 382 "ComplexModule.cs"
                    if (!(((mathblocks_complex_magnitude(csharp2cuda_temp_108)) >= (1.0f))))
#line 382 "ComplexModule.cs"
                    {
                        MathBlockComplexValue csharp2cuda_temp_110 = (complex_second)[index];
#line 382 "ComplexModule.cs"
                        csharp2cuda_temp_109 = ((mathblocks_complex_magnitude(csharp2cuda_temp_110)) > (1.0f));
#line 382 "ComplexModule.cs"
                    }
#line 382 "ComplexModule.cs"
                    else
#line 382 "ComplexModule.cs"
                    {
#line 382 "ComplexModule.cs"
                        csharp2cuda_temp_109 = true;
#line 382 "ComplexModule.cs"
                    }
#line 382 "ComplexModule.cs"
                    if (csharp2cuda_temp_109)
#line 384 "ComplexModule.cs"
                    {
                        atomicExch(&((output)->valid), 0);
#line 384 "ComplexModule.cs"
                    }
#line 381 "ComplexModule.cs"
                }
#line 380 "ComplexModule.cs"
                int* csharp2cuda_temp_104 = &(index);
#line 380 "ComplexModule.cs"
                int csharp2cuda_temp_105 = *(csharp2cuda_temp_104);
#line 380 "ComplexModule.cs"
                (*(csharp2cuda_temp_104) = csharp2cuda_i32_add(csharp2cuda_temp_105, blockDim.x));
#line 380 "ComplexModule.cs"
            }
#line 380 "ComplexModule.cs"
        }
#line 388 "ComplexModule.cs"
        __syncthreads();
        {
#line 389 "ComplexModule.cs"
            int flat = thread;
#line 389 "ComplexModule.cs"
            while (true)
#line 389 "ComplexModule.cs"
            {
#line 389 "ComplexModule.cs"
                bool csharp2cuda_temp_113 = (output)->valid;
#line 389 "ComplexModule.cs"
                bool csharp2cuda_temp_114;
#line 389 "ComplexModule.cs"
                if (csharp2cuda_temp_113)
#line 389 "ComplexModule.cs"
                {
#line 389 "ComplexModule.cs"
                    csharp2cuda_temp_114 = ((flat) < (csharp2cuda_i32_mul(count, count)));
#line 389 "ComplexModule.cs"
                }
#line 389 "ComplexModule.cs"
                else
#line 389 "ComplexModule.cs"
                {
#line 389 "ComplexModule.cs"
                    csharp2cuda_temp_114 = false;
#line 389 "ComplexModule.cs"
                }
#line 389 "ComplexModule.cs"
                if (!(csharp2cuda_temp_114))
#line 389 "ComplexModule.cs"
                    break;
                {
                    int row = csharp2cuda_i32_div(flat, count);
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, count));
                    MathBlockComplexValue one = mathblocks_complex_make(1.0f, 0.0f);
#line 397 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_115 = (complex_second)[row];
                    MathBlockComplexValue csharp2cuda_temp_116 = (complex_second)[column];
#line 394 "ComplexModule.cs"
                    MathBlockComplexValue numerator = mathblocks_complex_subtract(one, mathblocks_complex_multiply(csharp2cuda_temp_115, mathblocks_complex_conjugate(csharp2cuda_temp_116)));
#line 402 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_117 = (complex_first)[row];
                    MathBlockComplexValue csharp2cuda_temp_118 = (complex_first)[column];
#line 399 "ComplexModule.cs"
                    MathBlockComplexValue denominator = mathblocks_complex_subtract(one, mathblocks_complex_multiply(csharp2cuda_temp_117, mathblocks_complex_conjugate(csharp2cuda_temp_118)));
#line 404 "ComplexModule.cs"
                    MathBlockComplexValue* csharp2cuda_temp_119 = &((result)[flat]);
#line 404 "ComplexModule.cs"
                    (*(csharp2cuda_temp_119) = mathblocks_complex_divide(numerator, denominator));
                    MathBlockComplexValue csharp2cuda_temp_120 = (result)[flat];
#line 405 "ComplexModule.cs"
                    if ((!(mathblocks_complex_finite(csharp2cuda_temp_120))))
#line 405 "ComplexModule.cs"
                    {
#line 405 "ComplexModule.cs"
                        atomicExch(&((output)->valid), 0);
#line 405 "ComplexModule.cs"
                    }
#line 390 "ComplexModule.cs"
                }
#line 389 "ComplexModule.cs"
                int* csharp2cuda_temp_111 = &(flat);
#line 389 "ComplexModule.cs"
                int csharp2cuda_temp_112 = *(csharp2cuda_temp_111);
#line 389 "ComplexModule.cs"
                (*(csharp2cuda_temp_111) = csharp2cuda_i32_add(csharp2cuda_temp_112, blockDim.x));
#line 389 "ComplexModule.cs"
            }
#line 389 "ComplexModule.cs"
        }
#line 407 "ComplexModule.cs"
        return;
#line 362 "ComplexModule.cs"
    }
#line 410 "ComplexModule.cs"
    if (((opcode) == (19)))
    {
        int csharp2cuda_temp_121 = (first)->count;
#line 412 "ComplexModule.cs"
        bool csharp2cuda_temp_122 = mathblocks_complex_shape(output, csharp2cuda_temp_121);
#line 412 "ComplexModule.cs"
        if ((!(csharp2cuda_temp_122)))
#line 412 "ComplexModule.cs"
        {
            return;
#line 412 "ComplexModule.cs"
        }
#line 414 "ComplexModule.cs"
        if (((thread) == (0)))
        {
            int csharp2cuda_temp_123 = (first)->count;
#line 416 "ComplexModule.cs"
            if (((csharp2cuda_temp_123) <= (0)))
#line 416 "ComplexModule.cs"
            {
#line 416 "ComplexModule.cs"
                int* csharp2cuda_temp_124 = &((output)->valid);
#line 416 "ComplexModule.cs"
                (*(csharp2cuda_temp_124) = 0);
#line 416 "ComplexModule.cs"
            }
#line 415 "ComplexModule.cs"
        }
#line 418 "ComplexModule.cs"
        __syncthreads();
        unsigned long long csharp2cuda_temp_125 = (first)->data_pointer;
#line 419 "ComplexModule.cs"
        const float* source = ((float*)(csharp2cuda_temp_125));
        {
#line 420 "ComplexModule.cs"
            int frequency = thread;
#line 420 "ComplexModule.cs"
            while (true)
#line 420 "ComplexModule.cs"
            {
#line 420 "ComplexModule.cs"
                bool csharp2cuda_temp_128 = (output)->valid;
#line 420 "ComplexModule.cs"
                bool csharp2cuda_temp_129;
#line 420 "ComplexModule.cs"
                if (csharp2cuda_temp_128)
#line 420 "ComplexModule.cs"
                {
#line 420 "ComplexModule.cs"
                    int csharp2cuda_temp_130 = (first)->count;
#line 420 "ComplexModule.cs"
                    csharp2cuda_temp_129 = ((frequency) < (csharp2cuda_temp_130));
#line 420 "ComplexModule.cs"
                }
#line 420 "ComplexModule.cs"
                else
#line 420 "ComplexModule.cs"
                {
#line 420 "ComplexModule.cs"
                    csharp2cuda_temp_129 = false;
#line 420 "ComplexModule.cs"
                }
#line 420 "ComplexModule.cs"
                if (!(csharp2cuda_temp_129))
#line 420 "ComplexModule.cs"
                    break;
                {
                    MathBlockComplexValue sum = mathblocks_complex_make(0.0f, 0.0f);
                    {
#line 423 "ComplexModule.cs"
                        int index = 0;
#line 423 "ComplexModule.cs"
                        while (true)
#line 423 "ComplexModule.cs"
                        {
#line 423 "ComplexModule.cs"
                            int csharp2cuda_temp_132 = (first)->count;
#line 423 "ComplexModule.cs"
                            if (!(((index) < (csharp2cuda_temp_132))))
#line 423 "ComplexModule.cs"
                                break;
                            {
#line 426 "ComplexModule.cs"
                                int csharp2cuda_temp_133 = (first)->count;
#line 425 "ComplexModule.cs"
                                float angle = __fdiv_rn(__fmul_rn(__fmul_rn(__fmul_rn((-(2.0f)), 3.1415927f), ((float)(frequency))), ((float)(index))), ((float)(csharp2cuda_temp_133)));
#line 427 "ComplexModule.cs"
                                MathBlockComplexValue* csharp2cuda_temp_134 = &(sum);
#line 430 "ComplexModule.cs"
                                float csharp2cuda_temp_135 = (source)[index];
#line 427 "ComplexModule.cs"
                                (*(csharp2cuda_temp_134) = mathblocks_complex_add(sum, mathblocks_complex_multiply(mathblocks_complex_make(csharp2cuda_temp_135, 0.0f), mathblocks_complex_from_polar(1.0f, angle))));
#line 424 "ComplexModule.cs"
                            }
#line 423 "ComplexModule.cs"
                            int* csharp2cuda_temp_131 = &(index);
#line 423 "ComplexModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_131));
#line 423 "ComplexModule.cs"
                        }
#line 423 "ComplexModule.cs"
                    }
#line 433 "ComplexModule.cs"
                    MathBlockComplexValue* csharp2cuda_temp_136 = &((result)[frequency]);
#line 433 "ComplexModule.cs"
                    (*(csharp2cuda_temp_136) = sum);
                    if ((!(mathblocks_complex_finite(sum))))
#line 434 "ComplexModule.cs"
                    {
#line 434 "ComplexModule.cs"
                        atomicExch(&((output)->valid), 0);
#line 434 "ComplexModule.cs"
                    }
#line 421 "ComplexModule.cs"
                }
#line 420 "ComplexModule.cs"
                int* csharp2cuda_temp_126 = &(frequency);
#line 420 "ComplexModule.cs"
                int csharp2cuda_temp_127 = *(csharp2cuda_temp_126);
#line 420 "ComplexModule.cs"
                (*(csharp2cuda_temp_126) = csharp2cuda_i32_add(csharp2cuda_temp_127, blockDim.x));
#line 420 "ComplexModule.cs"
            }
#line 420 "ComplexModule.cs"
        }
#line 436 "ComplexModule.cs"
        return;
#line 411 "ComplexModule.cs"
    }
#line 439 "ComplexModule.cs"
    if (((opcode) == (20)))
    {
        int csharp2cuda_temp_137 = (first)->count;
#line 441 "ComplexModule.cs"
        bool csharp2cuda_temp_138 = mathblocks_complex_shape(output, csharp2cuda_temp_137);
#line 441 "ComplexModule.cs"
        if ((!(csharp2cuda_temp_138)))
#line 441 "ComplexModule.cs"
        {
            return;
#line 441 "ComplexModule.cs"
        }
#line 443 "ComplexModule.cs"
        if (((thread) == (0)))
        {
            int csharp2cuda_temp_139 = (first)->count;
#line 445 "ComplexModule.cs"
            if (((csharp2cuda_temp_139) <= (0)))
#line 445 "ComplexModule.cs"
            {
#line 445 "ComplexModule.cs"
                int* csharp2cuda_temp_140 = &((output)->valid);
#line 445 "ComplexModule.cs"
                (*(csharp2cuda_temp_140) = 0);
#line 445 "ComplexModule.cs"
            }
#line 444 "ComplexModule.cs"
        }
#line 447 "ComplexModule.cs"
        __syncthreads();
        {
#line 448 "ComplexModule.cs"
            int index = thread;
#line 448 "ComplexModule.cs"
            while (true)
#line 448 "ComplexModule.cs"
            {
#line 448 "ComplexModule.cs"
                bool csharp2cuda_temp_143 = (output)->valid;
#line 448 "ComplexModule.cs"
                bool csharp2cuda_temp_144;
#line 448 "ComplexModule.cs"
                if (csharp2cuda_temp_143)
#line 448 "ComplexModule.cs"
                {
#line 448 "ComplexModule.cs"
                    int csharp2cuda_temp_145 = (first)->count;
#line 448 "ComplexModule.cs"
                    csharp2cuda_temp_144 = ((index) < (csharp2cuda_temp_145));
#line 448 "ComplexModule.cs"
                }
#line 448 "ComplexModule.cs"
                else
#line 448 "ComplexModule.cs"
                {
#line 448 "ComplexModule.cs"
                    csharp2cuda_temp_144 = false;
#line 448 "ComplexModule.cs"
                }
#line 448 "ComplexModule.cs"
                if (!(csharp2cuda_temp_144))
#line 448 "ComplexModule.cs"
                    break;
                {
                    MathBlockComplexValue sum = mathblocks_complex_make(0.0f, 0.0f);
                    {
#line 451 "ComplexModule.cs"
                        int frequency = 0;
#line 451 "ComplexModule.cs"
                        while (true)
#line 451 "ComplexModule.cs"
                        {
#line 451 "ComplexModule.cs"
                            int csharp2cuda_temp_147 = (first)->count;
#line 451 "ComplexModule.cs"
                            if (!(((frequency) < (csharp2cuda_temp_147))))
#line 451 "ComplexModule.cs"
                                break;
                            {
#line 454 "ComplexModule.cs"
                                int csharp2cuda_temp_148 = (first)->count;
#line 453 "ComplexModule.cs"
                                float angle = __fdiv_rn(__fmul_rn(__fmul_rn(__fmul_rn(2.0f, 3.1415927f), ((float)(frequency))), ((float)(index))), ((float)(csharp2cuda_temp_148)));
#line 455 "ComplexModule.cs"
                                MathBlockComplexValue* csharp2cuda_temp_149 = &(sum);
#line 458 "ComplexModule.cs"
                                MathBlockComplexValue csharp2cuda_temp_150 = (complex_first)[frequency];
#line 455 "ComplexModule.cs"
                                (*(csharp2cuda_temp_149) = mathblocks_complex_add(sum, mathblocks_complex_multiply(csharp2cuda_temp_150, mathblocks_complex_from_polar(1.0f, angle))));
#line 452 "ComplexModule.cs"
                            }
#line 451 "ComplexModule.cs"
                            int* csharp2cuda_temp_146 = &(frequency);
#line 451 "ComplexModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_146));
#line 451 "ComplexModule.cs"
                        }
#line 451 "ComplexModule.cs"
                    }
#line 461 "ComplexModule.cs"
                    MathBlockComplexValue* csharp2cuda_temp_151 = &((result)[index]);
#line 463 "ComplexModule.cs"
                    int csharp2cuda_temp_152 = (first)->count;
#line 461 "ComplexModule.cs"
                    (*(csharp2cuda_temp_151) = mathblocks_complex_divide(sum, mathblocks_complex_make(((float)(csharp2cuda_temp_152)), 0.0f)));
#line 464 "ComplexModule.cs"
                    MathBlockComplexValue csharp2cuda_temp_153 = (result)[index];
#line 464 "ComplexModule.cs"
                    if ((!(mathblocks_complex_finite(csharp2cuda_temp_153))))
#line 464 "ComplexModule.cs"
                    {
#line 464 "ComplexModule.cs"
                        atomicExch(&((output)->valid), 0);
#line 464 "ComplexModule.cs"
                    }
#line 449 "ComplexModule.cs"
                }
#line 448 "ComplexModule.cs"
                int* csharp2cuda_temp_141 = &(index);
#line 448 "ComplexModule.cs"
                int csharp2cuda_temp_142 = *(csharp2cuda_temp_141);
#line 448 "ComplexModule.cs"
                (*(csharp2cuda_temp_141) = csharp2cuda_i32_add(csharp2cuda_temp_142, blockDim.x));
#line 448 "ComplexModule.cs"
            }
#line 448 "ComplexModule.cs"
        }
#line 440 "ComplexModule.cs"
    }
#line 240 "ComplexModule.cs"
}

#line 107 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_divide(
    MathBlockComplexValue left,
    MathBlockComplexValue right)
#line 111 "ComplexModule.cs"
{
#line 114 "ComplexModule.cs"
    float csharp2cuda_temp_0 = (left).real;
#line 114 "ComplexModule.cs"
    unsigned long long a = cs2cuda_global_namespace_MathBlockSoftDouble_FromSingle_b6df1c6fa35ace59(((unsigned int)(__float_as_int(csharp2cuda_temp_0))));
    float csharp2cuda_temp_1 = (left).imaginary;
#line 115 "ComplexModule.cs"
    unsigned long long b = cs2cuda_global_namespace_MathBlockSoftDouble_FromSingle_b6df1c6fa35ace59(((unsigned int)(__float_as_int(csharp2cuda_temp_1))));
    float csharp2cuda_temp_2 = (right).real;
#line 116 "ComplexModule.cs"
    unsigned long long c = cs2cuda_global_namespace_MathBlockSoftDouble_FromSingle_b6df1c6fa35ace59(((unsigned int)(__float_as_int(csharp2cuda_temp_2))));
    float csharp2cuda_temp_3 = (right).imaginary;
#line 117 "ComplexModule.cs"
    unsigned long long d = cs2cuda_global_namespace_MathBlockSoftDouble_FromSingle_b6df1c6fa35ace59(((unsigned int)(__float_as_int(csharp2cuda_temp_3))));
    unsigned long long reciprocal = cs2cuda_global_namespace_MathBlockSoftDouble_Div_e0b15a19922764e8(4607182418800017408ull, cs2cuda_global_namespace_MathBlockSoftDouble_Add_f9aee319a006c9b4(cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(c, c), cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(d, d)));
#line 123 "ComplexModule.cs"
    float real = __int_as_float(csharp2cuda_i32_from_bits(cs2cuda_global_namespace_MathBlockSoftDouble_ToSingle_beb6890c164566a0(cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(cs2cuda_global_namespace_MathBlockSoftDouble_Add_f9aee319a006c9b4(cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(a, c), cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(b, d)), reciprocal))));
#line 130 "ComplexModule.cs"
    float imaginary = __int_as_float(csharp2cuda_i32_from_bits(cs2cuda_global_namespace_MathBlockSoftDouble_ToSingle_beb6890c164566a0(cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(cs2cuda_global_namespace_MathBlockSoftDouble_Sub_987abd19fac8cf55(cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(b, c), cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(a, d)), reciprocal))));
#line 137 "ComplexModule.cs"
    return mathblocks_complex_make(real, imaginary);
#line 111 "ComplexModule.cs"
}

#line 169 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_exponential(MathBlockComplexValue value)
#line 171 "ComplexModule.cs"
{
    float csharp2cuda_temp_0 = (value).real;
#line 172 "ComplexModule.cs"
    float scale = mathblocks_exponential(csharp2cuda_temp_0);
#line 174 "ComplexModule.cs"
    float csharp2cuda_temp_1 = (value).imaginary;
    float csharp2cuda_temp_2 = (value).imaginary;
#line 173 "ComplexModule.cs"
    return mathblocks_complex_make(__fmul_rn(scale, mathblocks_cosine(csharp2cuda_temp_1)), __fmul_rn(scale, mathblocks_sine(csharp2cuda_temp_2)));
#line 171 "ComplexModule.cs"
}

#line 214 "ComplexModule.cs"
__device__ bool mathblocks_complex_finite(MathBlockComplexValue value)
#line 216 "ComplexModule.cs"
{
    float csharp2cuda_temp_0 = (value).real;
#line 217 "ComplexModule.cs"
    bool csharp2cuda_temp_1;
#line 217 "ComplexModule.cs"
    if (isfinite(csharp2cuda_temp_0))
#line 217 "ComplexModule.cs"
    {
#line 217 "ComplexModule.cs"
        float csharp2cuda_temp_2 = (value).imaginary;
#line 217 "ComplexModule.cs"
        csharp2cuda_temp_1 = isfinite(csharp2cuda_temp_2);
#line 217 "ComplexModule.cs"
    }
#line 217 "ComplexModule.cs"
    else
#line 217 "ComplexModule.cs"
    {
#line 217 "ComplexModule.cs"
        csharp2cuda_temp_1 = false;
#line 217 "ComplexModule.cs"
    }
#line 217 "ComplexModule.cs"
    return csharp2cuda_temp_1;
#line 216 "ComplexModule.cs"
}

#line 206 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_from_polar(float magnitude, float phase)
#line 208 "ComplexModule.cs"
{
    return mathblocks_complex_make(__fmul_rn(magnitude, mathblocks_cosine(phase)), __fmul_rn(magnitude, mathblocks_sine(phase)));
#line 208 "ComplexModule.cs"
}

#line 178 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_logarithm(MathBlockComplexValue value)
#line 180 "ComplexModule.cs"
{
    return mathblocks_complex_make(mathblocks_natural_logarithm(mathblocks_complex_magnitude(value)), mathblocks_complex_phase(value));
#line 180 "ComplexModule.cs"
}

#line 146 "ComplexModule.cs"
__device__ float mathblocks_complex_magnitude(MathBlockComplexValue value)
#line 148 "ComplexModule.cs"
{
    float csharp2cuda_temp_0 = (value).real;
#line 149 "ComplexModule.cs"
    float real = fabsf(csharp2cuda_temp_0);
    float csharp2cuda_temp_1 = (value).imaginary;
#line 150 "ComplexModule.cs"
    float imaginary = fabsf(csharp2cuda_temp_1);
    if (((real) < (imaginary)))
    {
        float temporary = real;
        float* csharp2cuda_temp_2 = &(real);
#line 154 "ComplexModule.cs"
        (*(csharp2cuda_temp_2) = imaginary);
        float* csharp2cuda_temp_3 = &(imaginary);
#line 155 "ComplexModule.cs"
        (*(csharp2cuda_temp_3) = temporary);
#line 152 "ComplexModule.cs"
    }
#line 157 "ComplexModule.cs"
    if (((real) == (0.0f)))
#line 157 "ComplexModule.cs"
    {
        return 0.0f;
#line 157 "ComplexModule.cs"
    }
#line 159 "ComplexModule.cs"
    float ratio = __fdiv_rn(imaginary, real);
    return __fmul_rn(real, mathblocks_square_root(__fadd_rn(1.0f, __fmul_rn(ratio, ratio))));
#line 148 "ComplexModule.cs"
}

#line 72 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_make(float real, float imaginary)
#line 74 "ComplexModule.cs"
{
    MathBlockComplexValue result;
    float* csharp2cuda_temp_0 = &((result).real);
#line 76 "ComplexModule.cs"
    (*(csharp2cuda_temp_0) = real);
    float* csharp2cuda_temp_1 = &((result).imaginary);
#line 77 "ComplexModule.cs"
    (*(csharp2cuda_temp_1) = imaginary);
    return result;
#line 74 "ComplexModule.cs"
}

#line 97 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_multiply(
    MathBlockComplexValue left,
    MathBlockComplexValue right)
#line 101 "ComplexModule.cs"
{
#line 103 "ComplexModule.cs"
    float csharp2cuda_temp_0 = (left).real;
#line 103 "ComplexModule.cs"
    float csharp2cuda_temp_1 = (right).real;
#line 103 "ComplexModule.cs"
    float csharp2cuda_temp_2 = (left).imaginary;
#line 103 "ComplexModule.cs"
    float csharp2cuda_temp_3 = (right).imaginary;
    float csharp2cuda_temp_4 = (left).real;
#line 104 "ComplexModule.cs"
    float csharp2cuda_temp_5 = (right).imaginary;
#line 104 "ComplexModule.cs"
    float csharp2cuda_temp_6 = (left).imaginary;
#line 104 "ComplexModule.cs"
    float csharp2cuda_temp_7 = (right).real;
#line 102 "ComplexModule.cs"
    return mathblocks_complex_make(__fsub_rn(__fmul_rn(csharp2cuda_temp_0, csharp2cuda_temp_1), __fmul_rn(csharp2cuda_temp_2, csharp2cuda_temp_3)), __fadd_rn(__fmul_rn(csharp2cuda_temp_4, csharp2cuda_temp_5), __fmul_rn(csharp2cuda_temp_6, csharp2cuda_temp_7)));
#line 101 "ComplexModule.cs"
}

#line 163 "ComplexModule.cs"
__device__ float mathblocks_complex_phase(MathBlockComplexValue value)
#line 165 "ComplexModule.cs"
{
    float csharp2cuda_temp_0 = (value).imaginary;
#line 166 "ComplexModule.cs"
    float csharp2cuda_temp_1 = (value).real;
#line 166 "ComplexModule.cs"
    return mathblocks_arc_tangent_2(csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 165 "ComplexModule.cs"
}

#line 197 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_power(
    MathBlockComplexValue value,
    MathBlockComplexValue exponent)
#line 201 "ComplexModule.cs"
{
    return mathblocks_complex_exponential(mathblocks_complex_multiply(exponent, mathblocks_complex_logarithm(value)));
#line 201 "ComplexModule.cs"
}

#line 220 "ComplexModule.cs"
__device__ bool mathblocks_complex_shape(MathBlockSlot* output, int count)
#line 222 "ComplexModule.cs"
{
    bool fits = mathblocks_result_fits(output, ((long long)(count)));
    if (((threadIdx.x) == (0)))
    {
        int* csharp2cuda_temp_0 = &((output)->rows);
#line 226 "ComplexModule.cs"
        (*(csharp2cuda_temp_0) = count);
        int* csharp2cuda_temp_1 = &((output)->count);
#line 227 "ComplexModule.cs"
        (*(csharp2cuda_temp_1) = count);
        if ((!(fits)))
#line 228 "ComplexModule.cs"
        {
            int* csharp2cuda_temp_2 = &((output)->valid);
#line 229 "ComplexModule.cs"
            (*(csharp2cuda_temp_2) = 0);
#line 228 "ComplexModule.cs"
        }
#line 225 "ComplexModule.cs"
    }
#line 231 "ComplexModule.cs"
    return fits;
#line 222 "ComplexModule.cs"
}

#line 186 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_square_root(MathBlockComplexValue value)
#line 188 "ComplexModule.cs"
{
    float csharp2cuda_temp_0 = (value).real;
#line 189 "ComplexModule.cs"
    bool csharp2cuda_temp_1;
#line 189 "ComplexModule.cs"
    if (((csharp2cuda_temp_0) == (0.0f)))
#line 189 "ComplexModule.cs"
    {
#line 189 "ComplexModule.cs"
        float csharp2cuda_temp_2 = (value).imaginary;
#line 189 "ComplexModule.cs"
        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) == (0.0f));
#line 189 "ComplexModule.cs"
    }
#line 189 "ComplexModule.cs"
    else
#line 189 "ComplexModule.cs"
    {
#line 189 "ComplexModule.cs"
        csharp2cuda_temp_1 = false;
#line 189 "ComplexModule.cs"
    }
#line 189 "ComplexModule.cs"
    if (csharp2cuda_temp_1)
#line 189 "ComplexModule.cs"
    {
        float csharp2cuda_temp_3 = (value).imaginary;
#line 190 "ComplexModule.cs"
        return mathblocks_complex_make(0.0f, csharp2cuda_temp_3);
#line 189 "ComplexModule.cs"
    }
#line 191 "ComplexModule.cs"
    float magnitude = mathblocks_complex_magnitude(value);
#line 193 "ComplexModule.cs"
    float csharp2cuda_temp_4 = (value).real;
#line 193 "ComplexModule.cs"
    float csharp2cuda_temp_5 = __fdiv_rn(__fadd_rn(magnitude, csharp2cuda_temp_4), 2.0f);
    float csharp2cuda_temp_6 = (value).real;
#line 194 "ComplexModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(__fsub_rn(magnitude, csharp2cuda_temp_6), 2.0f);
#line 194 "ComplexModule.cs"
    float csharp2cuda_temp_8 = (value).imaginary;
#line 192 "ComplexModule.cs"
    return mathblocks_complex_make(mathblocks_square_root(csharp2cuda_temp_5), copysignf(mathblocks_square_root(csharp2cuda_temp_7), csharp2cuda_temp_8));
#line 188 "ComplexModule.cs"
}

#line 89 "ComplexModule.cs"
__device__ MathBlockComplexValue mathblocks_complex_subtract(
    MathBlockComplexValue left,
    MathBlockComplexValue right)
#line 93 "ComplexModule.cs"
{
    float csharp2cuda_temp_0 = (left).real;
#line 94 "ComplexModule.cs"
    float csharp2cuda_temp_1 = (right).real;
#line 94 "ComplexModule.cs"
    float csharp2cuda_temp_2 = (left).imaginary;
#line 94 "ComplexModule.cs"
    float csharp2cuda_temp_3 = (right).imaginary;
#line 94 "ComplexModule.cs"
    return mathblocks_complex_make(__fsub_rn(csharp2cuda_temp_0, csharp2cuda_temp_1), __fsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 93 "ComplexModule.cs"
}