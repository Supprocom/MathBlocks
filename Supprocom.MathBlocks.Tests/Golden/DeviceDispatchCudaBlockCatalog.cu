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

#line 338 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_advanced(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 77 "DeviceDispatchModule.cs"
__device__ void mathblocks_clear_reserved(MathBlockSlot* output);

#line 244 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_complex(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 84 "DeviceDispatchModule.cs"
__device__ MathBlockSlot** mathblocks_dispatch_inputs(
    const MathBlockSlot* const* inputs);

#line 412 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_elementwise(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 312 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_geometry(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 325 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_graph(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 257 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_matrix(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 148 "DeviceDispatchModule.cs"
__device__ void mathblocks_operation_dispatch(
    int family,
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 270 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_probability(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 195 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_scalar(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 116 "DeviceDispatchModule.cs"
__device__ bool mathblocks_scalar_inputs_finite(
    int family,
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 283 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_sequence_path(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 99 "DeviceDispatchModule.cs"
__device__ bool mathblocks_skip_scalar_finite_check(int family, int opcode, int index, int input_count);

#line 299 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_statistics(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 351 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_transport(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 208 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_vector(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output);

#line 223 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_vector_split(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output,
    int phase);

#line 367 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_window(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output,
    int scratch_capacity);

#line 391 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_window_head(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output,
    int scratch_capacity);

#line 338 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_advanced(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 344 "DeviceDispatchModule.cs"
{
    mathblocks_clear_reserved(output);
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(0, opcode, inputs, input_count, output);
#line 346 "DeviceDispatchModule.cs"
    if ((!(csharp2cuda_temp_0)))
#line 346 "DeviceDispatchModule.cs"
    {
        return;
#line 346 "DeviceDispatchModule.cs"
    }
#line 348 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
#line 348 "DeviceDispatchModule.cs"
    mathblocks_advanced_dispatch(opcode, csharp2cuda_temp_1, input_count, output);
#line 344 "DeviceDispatchModule.cs"
}

#line 77 "DeviceDispatchModule.cs"
__device__ void mathblocks_clear_reserved(MathBlockSlot* output)
#line 79 "DeviceDispatchModule.cs"
{
    if (((threadIdx.x) == (0)))
#line 80 "DeviceDispatchModule.cs"
    {
        int* csharp2cuda_temp_0 = &((output)->reserved);
#line 81 "DeviceDispatchModule.cs"
        (*(csharp2cuda_temp_0) = 0);
#line 80 "DeviceDispatchModule.cs"
    }
#line 79 "DeviceDispatchModule.cs"
}

#line 244 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_complex(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 250 "DeviceDispatchModule.cs"
{
    mathblocks_clear_reserved(output);
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(1, opcode, inputs, input_count, output);
#line 252 "DeviceDispatchModule.cs"
    if ((!(csharp2cuda_temp_0)))
#line 252 "DeviceDispatchModule.cs"
    {
        return;
#line 252 "DeviceDispatchModule.cs"
    }
#line 254 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
#line 254 "DeviceDispatchModule.cs"
    mathblocks_complex_dispatch(opcode, csharp2cuda_temp_1, input_count, output);
#line 250 "DeviceDispatchModule.cs"
}

#line 84 "DeviceDispatchModule.cs"
__device__ MathBlockSlot** mathblocks_dispatch_inputs(
    const MathBlockSlot* const* inputs)
#line 87 "DeviceDispatchModule.cs"
{
#line 91 "DeviceDispatchModule.cs"
    return ((MathBlockSlot**)(((unsigned long long)(inputs))));
#line 87 "DeviceDispatchModule.cs"
}

#line 412 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_elementwise(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 418 "DeviceDispatchModule.cs"
{
    mathblocks_clear_reserved(output);
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(12, opcode, inputs, input_count, output);
#line 420 "DeviceDispatchModule.cs"
    if ((!(csharp2cuda_temp_0)))
#line 420 "DeviceDispatchModule.cs"
    {
        return;
#line 420 "DeviceDispatchModule.cs"
    }
#line 424 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
#line 427 "DeviceDispatchModule.cs"
    int csharp2cuda_temp_2 = blockIdx.x;
#line 427 "DeviceDispatchModule.cs"
    int csharp2cuda_temp_3 = csharp2cuda_i32_mul(csharp2cuda_temp_2, blockDim.x);
#line 427 "DeviceDispatchModule.cs"
    int csharp2cuda_temp_4 = csharp2cuda_i32_add(csharp2cuda_temp_3, threadIdx.x);
    int csharp2cuda_temp_5 = gridDim.x;
#line 422 "DeviceDispatchModule.cs"
    mathblocks_elementwise_run(opcode, csharp2cuda_temp_1, input_count, output, csharp2cuda_temp_4, csharp2cuda_i32_mul(csharp2cuda_temp_5, blockDim.x));
#line 418 "DeviceDispatchModule.cs"
}

#line 312 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_geometry(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 318 "DeviceDispatchModule.cs"
{
    mathblocks_clear_reserved(output);
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(2, opcode, inputs, input_count, output);
#line 320 "DeviceDispatchModule.cs"
    if ((!(csharp2cuda_temp_0)))
#line 320 "DeviceDispatchModule.cs"
    {
        return;
#line 320 "DeviceDispatchModule.cs"
    }
#line 322 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
#line 322 "DeviceDispatchModule.cs"
    mathblocks_geometry_dispatch(opcode, csharp2cuda_temp_1, input_count, output);
#line 318 "DeviceDispatchModule.cs"
}

#line 325 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_graph(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 331 "DeviceDispatchModule.cs"
{
    mathblocks_clear_reserved(output);
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(3, opcode, inputs, input_count, output);
#line 333 "DeviceDispatchModule.cs"
    if ((!(csharp2cuda_temp_0)))
#line 333 "DeviceDispatchModule.cs"
    {
        return;
#line 333 "DeviceDispatchModule.cs"
    }
#line 335 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
#line 335 "DeviceDispatchModule.cs"
    mathblocks_graph_dispatch(opcode, csharp2cuda_temp_1, input_count, output);
#line 331 "DeviceDispatchModule.cs"
}

#line 257 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_matrix(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 263 "DeviceDispatchModule.cs"
{
    mathblocks_clear_reserved(output);
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(4, opcode, inputs, input_count, output);
#line 265 "DeviceDispatchModule.cs"
    if ((!(csharp2cuda_temp_0)))
#line 265 "DeviceDispatchModule.cs"
    {
        return;
#line 265 "DeviceDispatchModule.cs"
    }
#line 267 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
#line 267 "DeviceDispatchModule.cs"
    mathblocks_matrix_dispatch(opcode, csharp2cuda_temp_1, input_count, output);
#line 263 "DeviceDispatchModule.cs"
}

#line 148 "DeviceDispatchModule.cs"
__device__ void mathblocks_operation_dispatch(
    int family,
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 155 "DeviceDispatchModule.cs"
{
    mathblocks_clear_reserved(output);
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(family, opcode, inputs, input_count, output);
#line 157 "DeviceDispatchModule.cs"
    if ((!(csharp2cuda_temp_0)))
    {
        __syncthreads();
        return;
#line 158 "DeviceDispatchModule.cs"
    }
#line 162 "DeviceDispatchModule.cs"
    MathBlockSlot** dispatchInputs = mathblocks_dispatch_inputs(inputs);
    switch (family)
#line 163 "DeviceDispatchModule.cs"
    {
#line 165 "DeviceDispatchModule.cs"
        case 0:
#line 165 "DeviceDispatchModule.cs"
            mathblocks_advanced_dispatch(opcode, dispatchInputs, input_count, output);
#line 165 "DeviceDispatchModule.cs"
            break;
        case 1:
#line 166 "DeviceDispatchModule.cs"
            mathblocks_complex_dispatch(opcode, dispatchInputs, input_count, output);
#line 166 "DeviceDispatchModule.cs"
            break;
        case 2:
#line 167 "DeviceDispatchModule.cs"
            mathblocks_geometry_dispatch(opcode, dispatchInputs, input_count, output);
#line 167 "DeviceDispatchModule.cs"
            break;
        case 3:
#line 168 "DeviceDispatchModule.cs"
            mathblocks_graph_dispatch(opcode, dispatchInputs, input_count, output);
#line 168 "DeviceDispatchModule.cs"
            break;
        case 4:
#line 169 "DeviceDispatchModule.cs"
            mathblocks_matrix_dispatch(opcode, dispatchInputs, input_count, output);
#line 169 "DeviceDispatchModule.cs"
            break;
        case 5:
#line 170 "DeviceDispatchModule.cs"
            mathblocks_probability_dispatch(opcode, dispatchInputs, input_count, output);
#line 170 "DeviceDispatchModule.cs"
            break;
        case 6:
#line 171 "DeviceDispatchModule.cs"
            mathblocks_scalar_dispatch(opcode, dispatchInputs, input_count, output);
#line 171 "DeviceDispatchModule.cs"
            break;
        case 7:
#line 172 "DeviceDispatchModule.cs"
            {
#line 174 "DeviceDispatchModule.cs"
                bool csharp2cuda_temp_1;
#line 174 "DeviceDispatchModule.cs"
                if (!(((opcode) == (5))))
#line 174 "DeviceDispatchModule.cs"
                {
#line 174 "DeviceDispatchModule.cs"
                    csharp2cuda_temp_1 = ((opcode) == (7));
#line 174 "DeviceDispatchModule.cs"
                }
#line 174 "DeviceDispatchModule.cs"
                else
#line 174 "DeviceDispatchModule.cs"
                {
#line 174 "DeviceDispatchModule.cs"
                    csharp2cuda_temp_1 = true;
#line 174 "DeviceDispatchModule.cs"
                }
#line 174 "DeviceDispatchModule.cs"
                if (csharp2cuda_temp_1)
#line 174 "DeviceDispatchModule.cs"
                {
                    mathblocks_window_rolling_dispatch(opcode, dispatchInputs, input_count, output);
#line 174 "DeviceDispatchModule.cs"
                }
#line 174 "DeviceDispatchModule.cs"
                else
#line 174 "DeviceDispatchModule.cs"
                {
#line 177 "DeviceDispatchModule.cs"
                    mathblocks_sequence_path_dispatch(opcode, dispatchInputs, input_count, output);
#line 174 "DeviceDispatchModule.cs"
                }
#line 178 "DeviceDispatchModule.cs"
                break;
#line 172 "DeviceDispatchModule.cs"
            }
#line 179 "DeviceDispatchModule.cs"
        case 8:
#line 179 "DeviceDispatchModule.cs"
            mathblocks_statistics_dispatch(opcode, dispatchInputs, input_count, output);
#line 179 "DeviceDispatchModule.cs"
            break;
        case 9:
#line 180 "DeviceDispatchModule.cs"
            mathblocks_transport_dispatch(opcode, dispatchInputs, input_count, output);
#line 180 "DeviceDispatchModule.cs"
            break;
        case 10:
#line 181 "DeviceDispatchModule.cs"
            mathblocks_vector_dispatch(opcode, dispatchInputs, input_count, output);
#line 181 "DeviceDispatchModule.cs"
            break;
        case 11:
#line 182 "DeviceDispatchModule.cs"
            mathblocks_window_dispatch(opcode, dispatchInputs, input_count, output);
#line 182 "DeviceDispatchModule.cs"
            break;
        case 12:
#line 183 "DeviceDispatchModule.cs"
            mathblocks_elementwise_dispatch(opcode, dispatchInputs, input_count, output);
#line 183 "DeviceDispatchModule.cs"
            break;
        default:
            if (((threadIdx.x) == (0)))
            {
                int* csharp2cuda_temp_2 = &((output)->valid);
#line 187 "DeviceDispatchModule.cs"
                (*(csharp2cuda_temp_2) = 0);
                int* csharp2cuda_temp_3 = &((output)->count);
#line 188 "DeviceDispatchModule.cs"
                (*(csharp2cuda_temp_3) = 0);
#line 186 "DeviceDispatchModule.cs"
            }
#line 190 "DeviceDispatchModule.cs"
            break;
#line 163 "DeviceDispatchModule.cs"
    }
#line 192 "DeviceDispatchModule.cs"
    __syncthreads();
#line 155 "DeviceDispatchModule.cs"
}

#line 270 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_probability(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 276 "DeviceDispatchModule.cs"
{
    mathblocks_clear_reserved(output);
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(5, opcode, inputs, input_count, output);
#line 278 "DeviceDispatchModule.cs"
    if ((!(csharp2cuda_temp_0)))
#line 278 "DeviceDispatchModule.cs"
    {
        return;
#line 278 "DeviceDispatchModule.cs"
    }
#line 280 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
#line 280 "DeviceDispatchModule.cs"
    mathblocks_probability_dispatch(opcode, csharp2cuda_temp_1, input_count, output);
#line 276 "DeviceDispatchModule.cs"
}

#line 195 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_scalar(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 201 "DeviceDispatchModule.cs"
{
    mathblocks_clear_reserved(output);
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(6, opcode, inputs, input_count, output);
#line 203 "DeviceDispatchModule.cs"
    if ((!(csharp2cuda_temp_0)))
#line 203 "DeviceDispatchModule.cs"
    {
        return;
#line 203 "DeviceDispatchModule.cs"
    }
#line 205 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
#line 205 "DeviceDispatchModule.cs"
    mathblocks_scalar_dispatch(opcode, csharp2cuda_temp_1, input_count, output);
#line 201 "DeviceDispatchModule.cs"
}

#line 116 "DeviceDispatchModule.cs"
__device__ bool mathblocks_scalar_inputs_finite(
    int family,
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 123 "DeviceDispatchModule.cs"
{
    MathBlockSlot** slots = mathblocks_dispatch_inputs(inputs);
    bool finite = true;
    {
#line 126 "DeviceDispatchModule.cs"
        int index = 0;
#line 126 "DeviceDispatchModule.cs"
        while (true)
#line 126 "DeviceDispatchModule.cs"
        {
#line 126 "DeviceDispatchModule.cs"
            if (!(((index) < (input_count))))
#line 126 "DeviceDispatchModule.cs"
                break;
            {
                MathBlockSlot* csharp2cuda_temp_1 = (slots)[index];
#line 128 "DeviceDispatchModule.cs"
                bool csharp2cuda_temp_2;
#line 128 "DeviceDispatchModule.cs"
                if (((((void*)(csharp2cuda_temp_1))) != (((void*)(nullptr)))))
#line 128 "DeviceDispatchModule.cs"
                {
                    MathBlockSlot* csharp2cuda_temp_3 = (slots)[index];
#line 129 "DeviceDispatchModule.cs"
                    int csharp2cuda_temp_4 = (csharp2cuda_temp_3)->columns;
#line 128 "DeviceDispatchModule.cs"
                    csharp2cuda_temp_2 = ((csharp2cuda_temp_4) == (0));
#line 128 "DeviceDispatchModule.cs"
                }
#line 128 "DeviceDispatchModule.cs"
                else
#line 128 "DeviceDispatchModule.cs"
                {
#line 128 "DeviceDispatchModule.cs"
                    csharp2cuda_temp_2 = false;
#line 128 "DeviceDispatchModule.cs"
                }
#line 128 "DeviceDispatchModule.cs"
                bool csharp2cuda_temp_5;
#line 128 "DeviceDispatchModule.cs"
                if (csharp2cuda_temp_2)
#line 128 "DeviceDispatchModule.cs"
                {
#line 130 "DeviceDispatchModule.cs"
                    MathBlockSlot* csharp2cuda_temp_6 = (slots)[index];
#line 130 "DeviceDispatchModule.cs"
                    int csharp2cuda_temp_7 = (csharp2cuda_temp_6)->count;
#line 128 "DeviceDispatchModule.cs"
                    csharp2cuda_temp_5 = ((csharp2cuda_temp_7) == (0));
#line 128 "DeviceDispatchModule.cs"
                }
#line 128 "DeviceDispatchModule.cs"
                else
#line 128 "DeviceDispatchModule.cs"
                {
#line 128 "DeviceDispatchModule.cs"
                    csharp2cuda_temp_5 = false;
#line 128 "DeviceDispatchModule.cs"
                }
#line 128 "DeviceDispatchModule.cs"
                bool csharp2cuda_temp_8;
#line 128 "DeviceDispatchModule.cs"
                if (csharp2cuda_temp_5)
#line 128 "DeviceDispatchModule.cs"
                {
#line 128 "DeviceDispatchModule.cs"
                    csharp2cuda_temp_8 = (!(mathblocks_skip_scalar_finite_check(family, opcode, index, input_count)));
#line 128 "DeviceDispatchModule.cs"
                }
#line 128 "DeviceDispatchModule.cs"
                else
#line 128 "DeviceDispatchModule.cs"
                {
#line 128 "DeviceDispatchModule.cs"
                    csharp2cuda_temp_8 = false;
#line 128 "DeviceDispatchModule.cs"
                }
#line 128 "DeviceDispatchModule.cs"
                bool csharp2cuda_temp_9;
#line 128 "DeviceDispatchModule.cs"
                if (csharp2cuda_temp_8)
#line 128 "DeviceDispatchModule.cs"
                {
#line 132 "DeviceDispatchModule.cs"
                    MathBlockSlot* csharp2cuda_temp_10 = (slots)[index];
#line 132 "DeviceDispatchModule.cs"
                    float csharp2cuda_temp_11 = (csharp2cuda_temp_10)->scalar_value;
#line 128 "DeviceDispatchModule.cs"
                    csharp2cuda_temp_9 = (!(isfinite(csharp2cuda_temp_11)));
#line 128 "DeviceDispatchModule.cs"
                }
#line 128 "DeviceDispatchModule.cs"
                else
#line 128 "DeviceDispatchModule.cs"
                {
#line 128 "DeviceDispatchModule.cs"
                    csharp2cuda_temp_9 = false;
#line 128 "DeviceDispatchModule.cs"
                }
#line 128 "DeviceDispatchModule.cs"
                if (csharp2cuda_temp_9)
#line 133 "DeviceDispatchModule.cs"
                {
                    bool* csharp2cuda_temp_12 = &(finite);
#line 134 "DeviceDispatchModule.cs"
                    (*(csharp2cuda_temp_12) = false);
#line 133 "DeviceDispatchModule.cs"
                }
#line 127 "DeviceDispatchModule.cs"
            }
#line 126 "DeviceDispatchModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 126 "DeviceDispatchModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 126 "DeviceDispatchModule.cs"
        }
#line 126 "DeviceDispatchModule.cs"
    }
#line 137 "DeviceDispatchModule.cs"
    bool csharp2cuda_temp_13;
#line 137 "DeviceDispatchModule.cs"
    if ((!(finite)))
#line 137 "DeviceDispatchModule.cs"
    {
#line 137 "DeviceDispatchModule.cs"
        csharp2cuda_temp_13 = ((threadIdx.x) == (0));
#line 137 "DeviceDispatchModule.cs"
    }
#line 137 "DeviceDispatchModule.cs"
    else
#line 137 "DeviceDispatchModule.cs"
    {
#line 137 "DeviceDispatchModule.cs"
        csharp2cuda_temp_13 = false;
#line 137 "DeviceDispatchModule.cs"
    }
#line 137 "DeviceDispatchModule.cs"
    if (csharp2cuda_temp_13)
    {
        float* csharp2cuda_temp_14 = &((output)->scalar_value);
#line 139 "DeviceDispatchModule.cs"
        (*(csharp2cuda_temp_14) = 0.0f);
        int* csharp2cuda_temp_15 = &((output)->boolean_value);
#line 140 "DeviceDispatchModule.cs"
        (*(csharp2cuda_temp_15) = 0);
        int* csharp2cuda_temp_16 = &((output)->rows);
#line 141 "DeviceDispatchModule.cs"
        (*(csharp2cuda_temp_16) = 0);
        int* csharp2cuda_temp_17 = &((output)->count);
#line 142 "DeviceDispatchModule.cs"
        (*(csharp2cuda_temp_17) = 0);
        int* csharp2cuda_temp_18 = &((output)->valid);
#line 143 "DeviceDispatchModule.cs"
        (*(csharp2cuda_temp_18) = 0);
#line 138 "DeviceDispatchModule.cs"
    }
#line 145 "DeviceDispatchModule.cs"
    return finite;
#line 123 "DeviceDispatchModule.cs"
}

#line 283 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_sequence_path(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 289 "DeviceDispatchModule.cs"
{
    mathblocks_clear_reserved(output);
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(7, opcode, inputs, input_count, output);
#line 291 "DeviceDispatchModule.cs"
    if ((!(csharp2cuda_temp_0)))
#line 291 "DeviceDispatchModule.cs"
    {
        return;
#line 291 "DeviceDispatchModule.cs"
    }
#line 293 "DeviceDispatchModule.cs"
    bool csharp2cuda_temp_1;
#line 293 "DeviceDispatchModule.cs"
    if (!(((opcode) == (5))))
#line 293 "DeviceDispatchModule.cs"
    {
#line 293 "DeviceDispatchModule.cs"
        csharp2cuda_temp_1 = ((opcode) == (7));
#line 293 "DeviceDispatchModule.cs"
    }
#line 293 "DeviceDispatchModule.cs"
    else
#line 293 "DeviceDispatchModule.cs"
    {
#line 293 "DeviceDispatchModule.cs"
        csharp2cuda_temp_1 = true;
#line 293 "DeviceDispatchModule.cs"
    }
#line 293 "DeviceDispatchModule.cs"
    if (csharp2cuda_temp_1)
#line 293 "DeviceDispatchModule.cs"
    {
        MathBlockSlot** csharp2cuda_temp_2 = mathblocks_dispatch_inputs(inputs);
#line 294 "DeviceDispatchModule.cs"
        mathblocks_window_rolling_dispatch(opcode, csharp2cuda_temp_2, input_count, output);
#line 293 "DeviceDispatchModule.cs"
    }
#line 293 "DeviceDispatchModule.cs"
    else
#line 293 "DeviceDispatchModule.cs"
    {
#line 296 "DeviceDispatchModule.cs"
        MathBlockSlot** csharp2cuda_temp_3 = mathblocks_dispatch_inputs(inputs);
#line 296 "DeviceDispatchModule.cs"
        mathblocks_sequence_path_dispatch(opcode, csharp2cuda_temp_3, input_count, output);
#line 293 "DeviceDispatchModule.cs"
    }
#line 289 "DeviceDispatchModule.cs"
}

#line 99 "DeviceDispatchModule.cs"
__device__ bool mathblocks_skip_scalar_finite_check(int family, int opcode, int index, int input_count)
#line 101 "DeviceDispatchModule.cs"
{
    if (((family) == (6)))
#line 102 "DeviceDispatchModule.cs"
    {
        bool csharp2cuda_temp_0;
#line 103 "DeviceDispatchModule.cs"
        if (((opcode) >= (50)))
#line 103 "DeviceDispatchModule.cs"
        {
#line 103 "DeviceDispatchModule.cs"
            csharp2cuda_temp_0 = ((opcode) <= (52));
#line 103 "DeviceDispatchModule.cs"
        }
#line 103 "DeviceDispatchModule.cs"
        else
#line 103 "DeviceDispatchModule.cs"
        {
#line 103 "DeviceDispatchModule.cs"
            csharp2cuda_temp_0 = false;
#line 103 "DeviceDispatchModule.cs"
        }
#line 103 "DeviceDispatchModule.cs"
        bool csharp2cuda_temp_1;
#line 103 "DeviceDispatchModule.cs"
        if (csharp2cuda_temp_0)
#line 103 "DeviceDispatchModule.cs"
        {
#line 103 "DeviceDispatchModule.cs"
            bool csharp2cuda_temp_2;
#line 103 "DeviceDispatchModule.cs"
            if (!(((index) == (0))))
#line 103 "DeviceDispatchModule.cs"
            {
#line 103 "DeviceDispatchModule.cs"
                csharp2cuda_temp_2 = ((index) == (1));
#line 103 "DeviceDispatchModule.cs"
            }
#line 103 "DeviceDispatchModule.cs"
            else
#line 103 "DeviceDispatchModule.cs"
            {
#line 103 "DeviceDispatchModule.cs"
                csharp2cuda_temp_2 = true;
#line 103 "DeviceDispatchModule.cs"
            }
#line 103 "DeviceDispatchModule.cs"
            csharp2cuda_temp_1 = csharp2cuda_temp_2;
#line 103 "DeviceDispatchModule.cs"
        }
#line 103 "DeviceDispatchModule.cs"
        else
#line 103 "DeviceDispatchModule.cs"
        {
#line 103 "DeviceDispatchModule.cs"
            csharp2cuda_temp_1 = false;
#line 103 "DeviceDispatchModule.cs"
        }
#line 103 "DeviceDispatchModule.cs"
        bool csharp2cuda_temp_3;
#line 103 "DeviceDispatchModule.cs"
        if (!(csharp2cuda_temp_1))
#line 103 "DeviceDispatchModule.cs"
        {
#line 103 "DeviceDispatchModule.cs"
            bool csharp2cuda_temp_4;
#line 103 "DeviceDispatchModule.cs"
            if (!(((opcode) == (53))))
#line 103 "DeviceDispatchModule.cs"
            {
#line 103 "DeviceDispatchModule.cs"
                csharp2cuda_temp_4 = ((opcode) == (54));
#line 103 "DeviceDispatchModule.cs"
            }
#line 103 "DeviceDispatchModule.cs"
            else
#line 103 "DeviceDispatchModule.cs"
            {
#line 103 "DeviceDispatchModule.cs"
                csharp2cuda_temp_4 = true;
#line 103 "DeviceDispatchModule.cs"
            }
#line 103 "DeviceDispatchModule.cs"
            bool csharp2cuda_temp_5;
#line 103 "DeviceDispatchModule.cs"
            if (csharp2cuda_temp_4)
#line 103 "DeviceDispatchModule.cs"
            {
#line 103 "DeviceDispatchModule.cs"
                csharp2cuda_temp_5 = ((index) == (0));
#line 103 "DeviceDispatchModule.cs"
            }
#line 103 "DeviceDispatchModule.cs"
            else
#line 103 "DeviceDispatchModule.cs"
            {
#line 103 "DeviceDispatchModule.cs"
                csharp2cuda_temp_5 = false;
#line 103 "DeviceDispatchModule.cs"
            }
#line 103 "DeviceDispatchModule.cs"
            csharp2cuda_temp_3 = csharp2cuda_temp_5;
#line 103 "DeviceDispatchModule.cs"
        }
#line 103 "DeviceDispatchModule.cs"
        else
#line 103 "DeviceDispatchModule.cs"
        {
#line 103 "DeviceDispatchModule.cs"
            csharp2cuda_temp_3 = true;
#line 103 "DeviceDispatchModule.cs"
        }
#line 103 "DeviceDispatchModule.cs"
        return csharp2cuda_temp_3;
#line 102 "DeviceDispatchModule.cs"
    }
#line 104 "DeviceDispatchModule.cs"
    if (((family) == (7)))
#line 104 "DeviceDispatchModule.cs"
    {
        bool csharp2cuda_temp_6;
#line 105 "DeviceDispatchModule.cs"
        if (((opcode) == (15)))
#line 105 "DeviceDispatchModule.cs"
        {
#line 105 "DeviceDispatchModule.cs"
            csharp2cuda_temp_6 = ((index) == (2));
#line 105 "DeviceDispatchModule.cs"
        }
#line 105 "DeviceDispatchModule.cs"
        else
#line 105 "DeviceDispatchModule.cs"
        {
#line 105 "DeviceDispatchModule.cs"
            csharp2cuda_temp_6 = false;
#line 105 "DeviceDispatchModule.cs"
        }
#line 105 "DeviceDispatchModule.cs"
        return csharp2cuda_temp_6;
#line 104 "DeviceDispatchModule.cs"
    }
#line 106 "DeviceDispatchModule.cs"
    if (((family) == (11)))
#line 106 "DeviceDispatchModule.cs"
    {
        bool csharp2cuda_temp_7;
#line 107 "DeviceDispatchModule.cs"
        if (!(((opcode) == (68))))
#line 107 "DeviceDispatchModule.cs"
        {
#line 107 "DeviceDispatchModule.cs"
            csharp2cuda_temp_7 = ((opcode) == (69));
#line 107 "DeviceDispatchModule.cs"
        }
#line 107 "DeviceDispatchModule.cs"
        else
#line 107 "DeviceDispatchModule.cs"
        {
#line 107 "DeviceDispatchModule.cs"
            csharp2cuda_temp_7 = true;
#line 107 "DeviceDispatchModule.cs"
        }
#line 107 "DeviceDispatchModule.cs"
        bool csharp2cuda_temp_8;
#line 107 "DeviceDispatchModule.cs"
        if (csharp2cuda_temp_7)
#line 107 "DeviceDispatchModule.cs"
        {
#line 107 "DeviceDispatchModule.cs"
            csharp2cuda_temp_8 = ((index) == (2));
#line 107 "DeviceDispatchModule.cs"
        }
#line 107 "DeviceDispatchModule.cs"
        else
#line 107 "DeviceDispatchModule.cs"
        {
#line 107 "DeviceDispatchModule.cs"
            csharp2cuda_temp_8 = false;
#line 107 "DeviceDispatchModule.cs"
        }
#line 107 "DeviceDispatchModule.cs"
        return csharp2cuda_temp_8;
#line 106 "DeviceDispatchModule.cs"
    }
#line 108 "DeviceDispatchModule.cs"
    if (((family) == (12)))
#line 108 "DeviceDispatchModule.cs"
    {
        bool csharp2cuda_temp_9;
#line 109 "DeviceDispatchModule.cs"
        if (!(((csharp2cuda_i32_and(opcode, 1)) != (0))))
#line 109 "DeviceDispatchModule.cs"
        {
#line 109 "DeviceDispatchModule.cs"
            csharp2cuda_temp_9 = ((index) < (csharp2cuda_i32_sub(input_count, 1)));
#line 109 "DeviceDispatchModule.cs"
        }
#line 109 "DeviceDispatchModule.cs"
        else
#line 109 "DeviceDispatchModule.cs"
        {
#line 109 "DeviceDispatchModule.cs"
            csharp2cuda_temp_9 = true;
#line 109 "DeviceDispatchModule.cs"
        }
#line 109 "DeviceDispatchModule.cs"
        return csharp2cuda_temp_9;
#line 108 "DeviceDispatchModule.cs"
    }
#line 110 "DeviceDispatchModule.cs"
    return false;
#line 101 "DeviceDispatchModule.cs"
}

#line 299 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_statistics(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 305 "DeviceDispatchModule.cs"
{
    mathblocks_clear_reserved(output);
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(8, opcode, inputs, input_count, output);
#line 307 "DeviceDispatchModule.cs"
    if ((!(csharp2cuda_temp_0)))
#line 307 "DeviceDispatchModule.cs"
    {
        return;
#line 307 "DeviceDispatchModule.cs"
    }
#line 309 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
#line 309 "DeviceDispatchModule.cs"
    mathblocks_statistics_dispatch(opcode, csharp2cuda_temp_1, input_count, output);
#line 305 "DeviceDispatchModule.cs"
}

#line 351 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_transport(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 357 "DeviceDispatchModule.cs"
{
    mathblocks_clear_reserved(output);
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(9, opcode, inputs, input_count, output);
#line 359 "DeviceDispatchModule.cs"
    if ((!(csharp2cuda_temp_0)))
#line 359 "DeviceDispatchModule.cs"
    {
        return;
#line 359 "DeviceDispatchModule.cs"
    }
#line 361 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
#line 361 "DeviceDispatchModule.cs"
    mathblocks_transport_dispatch(opcode, csharp2cuda_temp_1, input_count, output);
#line 357 "DeviceDispatchModule.cs"
}

#line 208 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_vector(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output)
#line 214 "DeviceDispatchModule.cs"
{
    mathblocks_clear_reserved(output);
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(10, opcode, inputs, input_count, output);
#line 216 "DeviceDispatchModule.cs"
    if ((!(csharp2cuda_temp_0)))
#line 216 "DeviceDispatchModule.cs"
    {
        return;
#line 216 "DeviceDispatchModule.cs"
    }
#line 218 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
#line 218 "DeviceDispatchModule.cs"
    mathblocks_vector_dispatch(opcode, csharp2cuda_temp_1, input_count, output);
#line 214 "DeviceDispatchModule.cs"
}

#line 223 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_vector_split(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output,
    int phase)
#line 230 "DeviceDispatchModule.cs"
{
#line 232 "DeviceDispatchModule.cs"
    int csharp2cuda_temp_0;
#line 232 "DeviceDispatchModule.cs"
    if (((phase) == (2)))
#line 232 "DeviceDispatchModule.cs"
    {
        int csharp2cuda_temp_1 = blockIdx.x;
#line 233 "DeviceDispatchModule.cs"
        int csharp2cuda_temp_2 = csharp2cuda_i32_mul(csharp2cuda_temp_1, blockDim.x);
#line 232 "DeviceDispatchModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_add(csharp2cuda_temp_2, threadIdx.x);
#line 232 "DeviceDispatchModule.cs"
    }
#line 232 "DeviceDispatchModule.cs"
    else
#line 232 "DeviceDispatchModule.cs"
    {
#line 232 "DeviceDispatchModule.cs"
        csharp2cuda_temp_0 = 2147483647;
#line 232 "DeviceDispatchModule.cs"
    }
#line 232 "DeviceDispatchModule.cs"
    int row_start = csharp2cuda_temp_0;
#line 235 "DeviceDispatchModule.cs"
    int csharp2cuda_temp_3;
#line 235 "DeviceDispatchModule.cs"
    if (((phase) == (2)))
#line 235 "DeviceDispatchModule.cs"
    {
        int csharp2cuda_temp_4 = gridDim.x;
#line 235 "DeviceDispatchModule.cs"
        csharp2cuda_temp_3 = csharp2cuda_i32_mul(csharp2cuda_temp_4, blockDim.x);
#line 235 "DeviceDispatchModule.cs"
    }
#line 235 "DeviceDispatchModule.cs"
    else
#line 235 "DeviceDispatchModule.cs"
    {
#line 235 "DeviceDispatchModule.cs"
        csharp2cuda_temp_3 = blockDim.x;
#line 235 "DeviceDispatchModule.cs"
    }
#line 235 "DeviceDispatchModule.cs"
    int row_stride = csharp2cuda_temp_3;
#line 238 "DeviceDispatchModule.cs"
    mathblocks_clear_reserved(output);
    bool csharp2cuda_temp_5 = mathblocks_scalar_inputs_finite(10, opcode, inputs, input_count, output);
#line 239 "DeviceDispatchModule.cs"
    if ((!(csharp2cuda_temp_5)))
#line 239 "DeviceDispatchModule.cs"
    {
        return;
#line 239 "DeviceDispatchModule.cs"
    }
#line 241 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_6 = mathblocks_dispatch_inputs(inputs);
#line 241 "DeviceDispatchModule.cs"
    mathblocks_vector_phase(opcode, csharp2cuda_temp_6, input_count, output, phase, row_start, row_stride);
#line 230 "DeviceDispatchModule.cs"
}

#line 367 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_window(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output,
    int scratch_capacity)
#line 374 "DeviceDispatchModule.cs"
{
    mathblocks_clear_reserved(output);
    bool csharp2cuda_temp_0 = mathblocks_scalar_inputs_finite(11, opcode, inputs, input_count, output);
#line 376 "DeviceDispatchModule.cs"
    if ((!(csharp2cuda_temp_0)))
#line 376 "DeviceDispatchModule.cs"
    {
        return;
#line 376 "DeviceDispatchModule.cs"
    }
#line 380 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_1 = mathblocks_dispatch_inputs(inputs);
#line 383 "DeviceDispatchModule.cs"
    int csharp2cuda_temp_2 = blockIdx.x;
#line 383 "DeviceDispatchModule.cs"
    int csharp2cuda_temp_3 = csharp2cuda_i32_mul(csharp2cuda_temp_2, blockDim.x);
#line 383 "DeviceDispatchModule.cs"
    int csharp2cuda_temp_4 = csharp2cuda_i32_add(csharp2cuda_temp_3, threadIdx.x);
    int csharp2cuda_temp_5 = gridDim.x;
#line 378 "DeviceDispatchModule.cs"
    mathblocks_window_run(opcode, csharp2cuda_temp_1, input_count, output, csharp2cuda_temp_4, csharp2cuda_i32_mul(csharp2cuda_temp_5, blockDim.x), scratch_capacity, 2);
#line 374 "DeviceDispatchModule.cs"
}

#line 391 "DeviceDispatchModule.cs"
extern "C" __global__ void mathblocks_window_head(
    int opcode,
    const MathBlockSlot* const* inputs,
    int input_count,
    MathBlockSlot* output,
    int scratch_capacity)
#line 398 "DeviceDispatchModule.cs"
{
    mathblocks_clear_reserved(output);
#line 402 "DeviceDispatchModule.cs"
    MathBlockSlot** csharp2cuda_temp_0 = mathblocks_dispatch_inputs(inputs);
#line 405 "DeviceDispatchModule.cs"
    int csharp2cuda_temp_1 = threadIdx.x;
#line 400 "DeviceDispatchModule.cs"
    mathblocks_window_run(opcode, csharp2cuda_temp_0, input_count, output, csharp2cuda_temp_1, blockDim.x, scratch_capacity, 1);
#line 398 "DeviceDispatchModule.cs"
}