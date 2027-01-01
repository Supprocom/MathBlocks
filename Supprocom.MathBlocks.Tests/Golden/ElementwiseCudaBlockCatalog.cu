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

#line 148 "ElementwiseModule.cs"
__device__ float mathblocks_elementwise_argument(const MathBlockSlot* slot, bool vector, int row);

#line 171 "ElementwiseModule.cs"
__device__ int mathblocks_elementwise_decode(int opcode, int* source, bool* sibling);

#line 316 "ElementwiseModule.cs"
__device__ void mathblocks_elementwise_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 156 "ElementwiseModule.cs"
__device__ void mathblocks_elementwise_publish(MathBlockSlot* output, bool valid, int count, int thread);

#line 299 "ElementwiseModule.cs"
__device__ bool mathblocks_elementwise_row(int opcode, float a, float b, float c, float fill, float* result);

#line 188 "ElementwiseModule.cs"
__device__ bool mathblocks_elementwise_row_core(
    int form,
    int source_opcode,
    int arity,
    float a,
    float b,
    float c,
    float fill,
    float* result);

#line 138 "ElementwiseModule.cs"
__device__ bool mathblocks_elementwise_row_value(int source_opcode, float a, float b, float c, float* value, bool* converged);

#line 218 "ElementwiseModule.cs"
__device__ void mathblocks_elementwise_run(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int thread,
    int threads);

#line 110 "ElementwiseModule.cs"
__device__ int mathblocks_elementwise_source_arity(int source);

#line 47 "ElementwiseModule.cs"
__device__ int mathblocks_elementwise_source_opcode(int source);

#line 385 "ElementwiseModule.cs"
__device__ bool mathblocks_operation_row(int family, int opcode, float a, float b, float c, float fill, float* result);

#line 340 "ElementwiseModule.cs"
__device__ bool mathblocks_vector_row(int opcode, float a, float b, float c, float fill, float* result);

#line 148 "ElementwiseModule.cs"
__device__ float mathblocks_elementwise_argument(const MathBlockSlot* slot, bool vector, int row)
#line 150 "ElementwiseModule.cs"
{
    if (((((void*)(slot))) == (((void*)(nullptr)))))
#line 151 "ElementwiseModule.cs"
    {
        return 0.0f;
#line 151 "ElementwiseModule.cs"
    }
#line 153 "ElementwiseModule.cs"
    float csharp2cuda_temp_0;
#line 153 "ElementwiseModule.cs"
    if (vector)
#line 153 "ElementwiseModule.cs"
    {
#line 153 "ElementwiseModule.cs"
        unsigned long long csharp2cuda_temp_1 = (slot)->data_pointer;
#line 153 "ElementwiseModule.cs"
        csharp2cuda_temp_0 = (((float*)(csharp2cuda_temp_1)))[row];
#line 153 "ElementwiseModule.cs"
    }
#line 153 "ElementwiseModule.cs"
    else
#line 153 "ElementwiseModule.cs"
    {
#line 153 "ElementwiseModule.cs"
        csharp2cuda_temp_0 = (slot)->scalar_value;
#line 153 "ElementwiseModule.cs"
    }
#line 153 "ElementwiseModule.cs"
    return csharp2cuda_temp_0;
#line 150 "ElementwiseModule.cs"
}

#line 171 "ElementwiseModule.cs"
__device__ int mathblocks_elementwise_decode(int opcode, int* source, bool* sibling)
#line 173 "ElementwiseModule.cs"
{
    int form = csharp2cuda_i32_rem(opcode, 128);
    if (((opcode) >= (1024)))
    {
        int relative = csharp2cuda_i32_sub(opcode, 1024);
        int* csharp2cuda_temp_0 = &(form);
#line 178 "ElementwiseModule.cs"
        int csharp2cuda_temp_1 = csharp2cuda_i32_rem(relative, 65536);
#line 178 "ElementwiseModule.cs"
        (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
#line 176 "ElementwiseModule.cs"
    }
#line 180 "ElementwiseModule.cs"
    int* csharp2cuda_temp_2 = source;
#line 180 "ElementwiseModule.cs"
    int csharp2cuda_temp_3 = csharp2cuda_i32_div(form, 2);
#line 180 "ElementwiseModule.cs"
    (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
    bool* csharp2cuda_temp_4 = sibling;
#line 181 "ElementwiseModule.cs"
    int csharp2cuda_temp_5 = csharp2cuda_i32_rem(form, 2);
#line 181 "ElementwiseModule.cs"
    (*(csharp2cuda_temp_4) = ((csharp2cuda_temp_5) != (0)));
    return form;
#line 173 "ElementwiseModule.cs"
}

#line 316 "ElementwiseModule.cs"
__device__ void mathblocks_elementwise_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 322 "ElementwiseModule.cs"
{
#line 328 "ElementwiseModule.cs"
    int csharp2cuda_temp_0 = threadIdx.x;
#line 323 "ElementwiseModule.cs"
    mathblocks_elementwise_run(opcode, inputs, input_count, output, csharp2cuda_temp_0, blockDim.x);
#line 322 "ElementwiseModule.cs"
}

#line 156 "ElementwiseModule.cs"
__device__ void mathblocks_elementwise_publish(MathBlockSlot* output, bool valid, int count, int thread)
#line 158 "ElementwiseModule.cs"
{
    if (((thread) != (0)))
#line 159 "ElementwiseModule.cs"
    {
        return;
#line 159 "ElementwiseModule.cs"
    }
#line 161 "ElementwiseModule.cs"
    float* csharp2cuda_temp_0 = &((output)->scalar_value);
#line 161 "ElementwiseModule.cs"
    (*(csharp2cuda_temp_0) = 0.0f);
    int* csharp2cuda_temp_1 = &((output)->boolean_value);
#line 162 "ElementwiseModule.cs"
    (*(csharp2cuda_temp_1) = 0);
    int* csharp2cuda_temp_2 = &((output)->rows);
#line 163 "ElementwiseModule.cs"
    int csharp2cuda_temp_3;
#line 163 "ElementwiseModule.cs"
    if (valid)
#line 163 "ElementwiseModule.cs"
    {
#line 163 "ElementwiseModule.cs"
        csharp2cuda_temp_3 = count;
#line 163 "ElementwiseModule.cs"
    }
#line 163 "ElementwiseModule.cs"
    else
#line 163 "ElementwiseModule.cs"
    {
#line 163 "ElementwiseModule.cs"
        csharp2cuda_temp_3 = 0;
#line 163 "ElementwiseModule.cs"
    }
#line 163 "ElementwiseModule.cs"
    (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
    int* csharp2cuda_temp_4 = &((output)->count);
#line 164 "ElementwiseModule.cs"
    int csharp2cuda_temp_5;
#line 164 "ElementwiseModule.cs"
    if (valid)
#line 164 "ElementwiseModule.cs"
    {
#line 164 "ElementwiseModule.cs"
        csharp2cuda_temp_5 = count;
#line 164 "ElementwiseModule.cs"
    }
#line 164 "ElementwiseModule.cs"
    else
#line 164 "ElementwiseModule.cs"
    {
#line 164 "ElementwiseModule.cs"
        csharp2cuda_temp_5 = 0;
#line 164 "ElementwiseModule.cs"
    }
#line 164 "ElementwiseModule.cs"
    (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
    int* csharp2cuda_temp_6 = &((output)->valid);
#line 165 "ElementwiseModule.cs"
    (*(csharp2cuda_temp_6) = valid);
#line 158 "ElementwiseModule.cs"
}

#line 299 "ElementwiseModule.cs"
__device__ bool mathblocks_elementwise_row(int opcode, float a, float b, float c, float fill, float* result)
#line 301 "ElementwiseModule.cs"
{
    int source = 0;
    bool sibling = false;
    int* csharp2cuda_temp_0 = &(source);
#line 304 "ElementwiseModule.cs"
    bool* csharp2cuda_temp_1 = &(sibling);
#line 304 "ElementwiseModule.cs"
    int form = mathblocks_elementwise_decode(opcode, csharp2cuda_temp_0, csharp2cuda_temp_1);
    bool csharp2cuda_temp_2;
#line 305 "ElementwiseModule.cs"
    if (!(((opcode) < (0))))
#line 305 "ElementwiseModule.cs"
    {
#line 305 "ElementwiseModule.cs"
        csharp2cuda_temp_2 = ((source) >= (mathblocks_limit_elementwise_source_count()));
#line 305 "ElementwiseModule.cs"
    }
#line 305 "ElementwiseModule.cs"
    else
#line 305 "ElementwiseModule.cs"
    {
#line 305 "ElementwiseModule.cs"
        csharp2cuda_temp_2 = true;
#line 305 "ElementwiseModule.cs"
    }
#line 305 "ElementwiseModule.cs"
    if (csharp2cuda_temp_2)
    {
        float* csharp2cuda_temp_3 = result;
#line 307 "ElementwiseModule.cs"
        (*(csharp2cuda_temp_3) = fill);
        return false;
#line 306 "ElementwiseModule.cs"
    }
#line 310 "ElementwiseModule.cs"
    int arity = mathblocks_elementwise_source_arity(source);
    float csharp2cuda_temp_4;
#line 311 "ElementwiseModule.cs"
    if (((arity) > (1)))
#line 311 "ElementwiseModule.cs"
    {
#line 311 "ElementwiseModule.cs"
        csharp2cuda_temp_4 = b;
#line 311 "ElementwiseModule.cs"
    }
#line 311 "ElementwiseModule.cs"
    else
#line 311 "ElementwiseModule.cs"
    {
#line 311 "ElementwiseModule.cs"
        csharp2cuda_temp_4 = 0.0f;
#line 311 "ElementwiseModule.cs"
    }
#line 311 "ElementwiseModule.cs"
    float argument_b = csharp2cuda_temp_4;
    float csharp2cuda_temp_5;
#line 312 "ElementwiseModule.cs"
    if (((arity) > (2)))
#line 312 "ElementwiseModule.cs"
    {
#line 312 "ElementwiseModule.cs"
        csharp2cuda_temp_5 = c;
#line 312 "ElementwiseModule.cs"
    }
#line 312 "ElementwiseModule.cs"
    else
#line 312 "ElementwiseModule.cs"
    {
#line 312 "ElementwiseModule.cs"
        csharp2cuda_temp_5 = 0.0f;
#line 312 "ElementwiseModule.cs"
    }
#line 312 "ElementwiseModule.cs"
    float argument_c = csharp2cuda_temp_5;
    return mathblocks_elementwise_row_core(form, mathblocks_elementwise_source_opcode(source), arity, a, argument_b, argument_c, fill, result);
#line 301 "ElementwiseModule.cs"
}

#line 188 "ElementwiseModule.cs"
__device__ bool mathblocks_elementwise_row_core(
    int form,
    int source_opcode,
    int arity,
    float a,
    float b,
    float c,
    float fill,
    float* result)
#line 198 "ElementwiseModule.cs"
{
    float value = 0.0f;
    bool converged = true;
    bool csharp2cuda_temp_0;
#line 201 "ElementwiseModule.cs"
    if (isfinite(a))
#line 201 "ElementwiseModule.cs"
    {
        bool csharp2cuda_temp_1;
#line 202 "ElementwiseModule.cs"
        if (!(((arity) < (2))))
#line 202 "ElementwiseModule.cs"
        {
#line 202 "ElementwiseModule.cs"
            csharp2cuda_temp_1 = isfinite(b);
#line 202 "ElementwiseModule.cs"
        }
#line 202 "ElementwiseModule.cs"
        else
#line 202 "ElementwiseModule.cs"
        {
#line 202 "ElementwiseModule.cs"
            csharp2cuda_temp_1 = true;
#line 202 "ElementwiseModule.cs"
        }
#line 201 "ElementwiseModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
#line 201 "ElementwiseModule.cs"
    }
#line 201 "ElementwiseModule.cs"
    else
#line 201 "ElementwiseModule.cs"
    {
#line 201 "ElementwiseModule.cs"
        csharp2cuda_temp_0 = false;
#line 201 "ElementwiseModule.cs"
    }
#line 201 "ElementwiseModule.cs"
    bool csharp2cuda_temp_2;
#line 201 "ElementwiseModule.cs"
    if (csharp2cuda_temp_0)
#line 201 "ElementwiseModule.cs"
    {
#line 203 "ElementwiseModule.cs"
        bool csharp2cuda_temp_3;
#line 203 "ElementwiseModule.cs"
        if (!(((arity) < (3))))
#line 203 "ElementwiseModule.cs"
        {
#line 203 "ElementwiseModule.cs"
            csharp2cuda_temp_3 = isfinite(c);
#line 203 "ElementwiseModule.cs"
        }
#line 203 "ElementwiseModule.cs"
        else
#line 203 "ElementwiseModule.cs"
        {
#line 203 "ElementwiseModule.cs"
            csharp2cuda_temp_3 = true;
#line 203 "ElementwiseModule.cs"
        }
#line 201 "ElementwiseModule.cs"
        csharp2cuda_temp_2 = csharp2cuda_temp_3;
#line 201 "ElementwiseModule.cs"
    }
#line 201 "ElementwiseModule.cs"
    else
#line 201 "ElementwiseModule.cs"
    {
#line 201 "ElementwiseModule.cs"
        csharp2cuda_temp_2 = false;
#line 201 "ElementwiseModule.cs"
    }
#line 201 "ElementwiseModule.cs"
    bool row_valid = csharp2cuda_temp_2;
#line 204 "ElementwiseModule.cs"
    if (row_valid)
#line 204 "ElementwiseModule.cs"
    {
        bool* csharp2cuda_temp_4 = &(row_valid);
#line 210 "ElementwiseModule.cs"
        float* csharp2cuda_temp_5 = &(value);
        bool* csharp2cuda_temp_6 = &(converged);
#line 205 "ElementwiseModule.cs"
        bool csharp2cuda_temp_7 = mathblocks_elementwise_row_value(source_opcode, a, b, c, csharp2cuda_temp_5, csharp2cuda_temp_6);
#line 205 "ElementwiseModule.cs"
        (*(csharp2cuda_temp_4) = csharp2cuda_temp_7);
#line 204 "ElementwiseModule.cs"
    }
#line 212 "ElementwiseModule.cs"
    if ((!(converged)))
#line 212 "ElementwiseModule.cs"
    {
#line 212 "ElementwiseModule.cs"
        mathblocks_nonconvergence_record_elementwise(form);
#line 212 "ElementwiseModule.cs"
    }
    float* csharp2cuda_temp_8 = result;
#line 213 "ElementwiseModule.cs"
    float csharp2cuda_temp_9;
#line 213 "ElementwiseModule.cs"
    if (row_valid)
#line 213 "ElementwiseModule.cs"
    {
#line 213 "ElementwiseModule.cs"
        csharp2cuda_temp_9 = value;
#line 213 "ElementwiseModule.cs"
    }
#line 213 "ElementwiseModule.cs"
    else
#line 213 "ElementwiseModule.cs"
    {
#line 213 "ElementwiseModule.cs"
        csharp2cuda_temp_9 = fill;
#line 213 "ElementwiseModule.cs"
    }
#line 213 "ElementwiseModule.cs"
    (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
    return row_valid;
#line 198 "ElementwiseModule.cs"
}

#line 138 "ElementwiseModule.cs"
__device__ bool mathblocks_elementwise_row_value(int source_opcode, float a, float b, float c, float* value, bool* converged)
#line 140 "ElementwiseModule.cs"
{
    bool* csharp2cuda_temp_0 = converged;
#line 141 "ElementwiseModule.cs"
    (*(csharp2cuda_temp_0) = true);
    bool csharp2cuda_temp_1;
#line 142 "ElementwiseModule.cs"
    if (((source_opcode) >= (64)))
#line 142 "ElementwiseModule.cs"
    {
#line 142 "ElementwiseModule.cs"
        csharp2cuda_temp_1 = mathblocks_probability_scalar_value(csharp2cuda_i32_sub(source_opcode, 64), a, b, c, value, converged);
#line 142 "ElementwiseModule.cs"
    }
#line 142 "ElementwiseModule.cs"
    else
#line 142 "ElementwiseModule.cs"
    {
#line 142 "ElementwiseModule.cs"
        csharp2cuda_temp_1 = mathblocks_scalar_value(source_opcode, a, b, c, value);
#line 142 "ElementwiseModule.cs"
    }
#line 142 "ElementwiseModule.cs"
    return csharp2cuda_temp_1;
#line 140 "ElementwiseModule.cs"
}

#line 218 "ElementwiseModule.cs"
__device__ void mathblocks_elementwise_run(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int thread,
    int threads)
#line 226 "ElementwiseModule.cs"
{
    int source = 0;
    bool sibling = false;
    int* csharp2cuda_temp_0 = &(source);
#line 229 "ElementwiseModule.cs"
    bool* csharp2cuda_temp_1 = &(sibling);
#line 229 "ElementwiseModule.cs"
    int form = mathblocks_elementwise_decode(opcode, csharp2cuda_temp_0, csharp2cuda_temp_1);
    int arity = mathblocks_elementwise_source_arity(source);
#line 233 "ElementwiseModule.cs"
    int mask = 0;
    bool csharp2cuda_temp_2;
#line 234 "ElementwiseModule.cs"
    if (((opcode) >= (0)))
#line 234 "ElementwiseModule.cs"
    {
#line 234 "ElementwiseModule.cs"
        csharp2cuda_temp_2 = ((source) < (mathblocks_limit_elementwise_source_count()));
#line 234 "ElementwiseModule.cs"
    }
#line 234 "ElementwiseModule.cs"
    else
#line 234 "ElementwiseModule.cs"
    {
#line 234 "ElementwiseModule.cs"
        csharp2cuda_temp_2 = false;
#line 234 "ElementwiseModule.cs"
    }
#line 234 "ElementwiseModule.cs"
    bool csharp2cuda_temp_3;
#line 234 "ElementwiseModule.cs"
    if (csharp2cuda_temp_2)
#line 234 "ElementwiseModule.cs"
    {
#line 234 "ElementwiseModule.cs"
        int csharp2cuda_temp_4;
#line 234 "ElementwiseModule.cs"
        if (sibling)
#line 234 "ElementwiseModule.cs"
        {
#line 234 "ElementwiseModule.cs"
            csharp2cuda_temp_4 = 0;
#line 234 "ElementwiseModule.cs"
        }
#line 234 "ElementwiseModule.cs"
        else
#line 234 "ElementwiseModule.cs"
        {
#line 234 "ElementwiseModule.cs"
            csharp2cuda_temp_4 = 1;
#line 234 "ElementwiseModule.cs"
        }
#line 234 "ElementwiseModule.cs"
        csharp2cuda_temp_3 = ((input_count) == (csharp2cuda_i32_add(arity, csharp2cuda_temp_4)));
#line 234 "ElementwiseModule.cs"
    }
#line 234 "ElementwiseModule.cs"
    else
#line 234 "ElementwiseModule.cs"
    {
#line 234 "ElementwiseModule.cs"
        csharp2cuda_temp_3 = false;
#line 234 "ElementwiseModule.cs"
    }
#line 234 "ElementwiseModule.cs"
    bool valid = csharp2cuda_temp_3;
    {
#line 235 "ElementwiseModule.cs"
        int index = 0;
#line 235 "ElementwiseModule.cs"
        while (true)
#line 235 "ElementwiseModule.cs"
        {
#line 235 "ElementwiseModule.cs"
            bool csharp2cuda_temp_6;
#line 235 "ElementwiseModule.cs"
            if (valid)
#line 235 "ElementwiseModule.cs"
            {
#line 235 "ElementwiseModule.cs"
                csharp2cuda_temp_6 = ((index) < (input_count));
#line 235 "ElementwiseModule.cs"
            }
#line 235 "ElementwiseModule.cs"
            else
#line 235 "ElementwiseModule.cs"
            {
#line 235 "ElementwiseModule.cs"
                csharp2cuda_temp_6 = false;
#line 235 "ElementwiseModule.cs"
            }
#line 235 "ElementwiseModule.cs"
            if (!(csharp2cuda_temp_6))
#line 235 "ElementwiseModule.cs"
                break;
            MathBlockSlot* csharp2cuda_temp_7 = (inputs)[index];
#line 236 "ElementwiseModule.cs"
            bool csharp2cuda_temp_8;
#line 236 "ElementwiseModule.cs"
            if (!(((((void*)(csharp2cuda_temp_7))) == (((void*)(nullptr))))))
#line 236 "ElementwiseModule.cs"
            {
#line 236 "ElementwiseModule.cs"
                MathBlockSlot* csharp2cuda_temp_9 = (inputs)[index];
#line 236 "ElementwiseModule.cs"
                bool csharp2cuda_temp_10 = (csharp2cuda_temp_9)->valid;
#line 236 "ElementwiseModule.cs"
                csharp2cuda_temp_8 = (!(csharp2cuda_temp_10));
#line 236 "ElementwiseModule.cs"
            }
#line 236 "ElementwiseModule.cs"
            else
#line 236 "ElementwiseModule.cs"
            {
#line 236 "ElementwiseModule.cs"
                csharp2cuda_temp_8 = true;
#line 236 "ElementwiseModule.cs"
            }
#line 236 "ElementwiseModule.cs"
            if (csharp2cuda_temp_8)
#line 236 "ElementwiseModule.cs"
            {
                bool* csharp2cuda_temp_11 = &(valid);
#line 237 "ElementwiseModule.cs"
                (*(csharp2cuda_temp_11) = false);
#line 236 "ElementwiseModule.cs"
            }
#line 235 "ElementwiseModule.cs"
            int* csharp2cuda_temp_5 = &(index);
#line 235 "ElementwiseModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
#line 235 "ElementwiseModule.cs"
        }
#line 235 "ElementwiseModule.cs"
    }
#line 238 "ElementwiseModule.cs"
    {
#line 238 "ElementwiseModule.cs"
        int index = 0;
#line 238 "ElementwiseModule.cs"
        while (true)
#line 238 "ElementwiseModule.cs"
        {
#line 238 "ElementwiseModule.cs"
            bool csharp2cuda_temp_13;
#line 238 "ElementwiseModule.cs"
            if (valid)
#line 238 "ElementwiseModule.cs"
            {
#line 238 "ElementwiseModule.cs"
                csharp2cuda_temp_13 = ((index) < (arity));
#line 238 "ElementwiseModule.cs"
            }
#line 238 "ElementwiseModule.cs"
            else
#line 238 "ElementwiseModule.cs"
            {
#line 238 "ElementwiseModule.cs"
                csharp2cuda_temp_13 = false;
#line 238 "ElementwiseModule.cs"
            }
#line 238 "ElementwiseModule.cs"
            if (!(csharp2cuda_temp_13))
#line 238 "ElementwiseModule.cs"
                break;
            {
                MathBlockSlot* csharp2cuda_temp_14 = (inputs)[index];
#line 240 "ElementwiseModule.cs"
                int csharp2cuda_temp_15 = (csharp2cuda_temp_14)->columns;
#line 240 "ElementwiseModule.cs"
                if (((csharp2cuda_temp_15) == (1)))
#line 240 "ElementwiseModule.cs"
                {
                    int* csharp2cuda_temp_16 = &(mask);
#line 241 "ElementwiseModule.cs"
                    int csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 241 "ElementwiseModule.cs"
                    (*(csharp2cuda_temp_16) = csharp2cuda_i32_or(csharp2cuda_temp_17, csharp2cuda_i32_shl(1, index)));
#line 240 "ElementwiseModule.cs"
                }
#line 240 "ElementwiseModule.cs"
                else
#line 240 "ElementwiseModule.cs"
                {
#line 242 "ElementwiseModule.cs"
                    MathBlockSlot* csharp2cuda_temp_18 = (inputs)[index];
#line 242 "ElementwiseModule.cs"
                    int csharp2cuda_temp_19 = (csharp2cuda_temp_18)->columns;
#line 242 "ElementwiseModule.cs"
                    bool csharp2cuda_temp_20;
#line 242 "ElementwiseModule.cs"
                    if (!(((csharp2cuda_temp_19) != (0))))
#line 242 "ElementwiseModule.cs"
                    {
#line 242 "ElementwiseModule.cs"
                        MathBlockSlot* csharp2cuda_temp_21 = (inputs)[index];
#line 242 "ElementwiseModule.cs"
                        int csharp2cuda_temp_22 = (csharp2cuda_temp_21)->count;
#line 242 "ElementwiseModule.cs"
                        csharp2cuda_temp_20 = ((csharp2cuda_temp_22) > (0));
#line 242 "ElementwiseModule.cs"
                    }
#line 242 "ElementwiseModule.cs"
                    else
#line 242 "ElementwiseModule.cs"
                    {
#line 242 "ElementwiseModule.cs"
                        csharp2cuda_temp_20 = true;
#line 242 "ElementwiseModule.cs"
                    }
#line 242 "ElementwiseModule.cs"
                    if (csharp2cuda_temp_20)
#line 242 "ElementwiseModule.cs"
                    {
                        bool* csharp2cuda_temp_23 = &(valid);
#line 243 "ElementwiseModule.cs"
                        (*(csharp2cuda_temp_23) = false);
#line 242 "ElementwiseModule.cs"
                    }
#line 240 "ElementwiseModule.cs"
                }
#line 239 "ElementwiseModule.cs"
            }
#line 238 "ElementwiseModule.cs"
            int* csharp2cuda_temp_12 = &(index);
#line 238 "ElementwiseModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 238 "ElementwiseModule.cs"
        }
#line 238 "ElementwiseModule.cs"
    }
#line 245 "ElementwiseModule.cs"
    bool* csharp2cuda_temp_24 = &(valid);
#line 245 "ElementwiseModule.cs"
    bool csharp2cuda_temp_25;
#line 245 "ElementwiseModule.cs"
    if (valid)
#line 245 "ElementwiseModule.cs"
    {
#line 245 "ElementwiseModule.cs"
        csharp2cuda_temp_25 = ((mask) > (0));
#line 245 "ElementwiseModule.cs"
    }
#line 245 "ElementwiseModule.cs"
    else
#line 245 "ElementwiseModule.cs"
    {
#line 245 "ElementwiseModule.cs"
        csharp2cuda_temp_25 = false;
#line 245 "ElementwiseModule.cs"
    }
#line 245 "ElementwiseModule.cs"
    (*(csharp2cuda_temp_24) = csharp2cuda_temp_25);
    int count = -1;
    {
#line 247 "ElementwiseModule.cs"
        int index = 0;
#line 247 "ElementwiseModule.cs"
        while (true)
#line 247 "ElementwiseModule.cs"
        {
#line 247 "ElementwiseModule.cs"
            bool csharp2cuda_temp_27;
#line 247 "ElementwiseModule.cs"
            if (valid)
#line 247 "ElementwiseModule.cs"
            {
#line 247 "ElementwiseModule.cs"
                csharp2cuda_temp_27 = ((index) < (arity));
#line 247 "ElementwiseModule.cs"
            }
#line 247 "ElementwiseModule.cs"
            else
#line 247 "ElementwiseModule.cs"
            {
#line 247 "ElementwiseModule.cs"
                csharp2cuda_temp_27 = false;
#line 247 "ElementwiseModule.cs"
            }
#line 247 "ElementwiseModule.cs"
            if (!(csharp2cuda_temp_27))
#line 247 "ElementwiseModule.cs"
                break;
            {
                if (((csharp2cuda_i32_and(mask, csharp2cuda_i32_shl(1, index))) == (0)))
#line 249 "ElementwiseModule.cs"
                {
                    goto csharp2cuda_for_continue_2;
#line 249 "ElementwiseModule.cs"
                }
#line 251 "ElementwiseModule.cs"
                if (((count) < (0)))
#line 251 "ElementwiseModule.cs"
                {
                    int* csharp2cuda_temp_28 = &(count);
#line 252 "ElementwiseModule.cs"
                    MathBlockSlot* csharp2cuda_temp_29 = (inputs)[index];
#line 252 "ElementwiseModule.cs"
                    int csharp2cuda_temp_30 = (csharp2cuda_temp_29)->count;
#line 252 "ElementwiseModule.cs"
                    (*(csharp2cuda_temp_28) = csharp2cuda_temp_30);
#line 251 "ElementwiseModule.cs"
                }
#line 251 "ElementwiseModule.cs"
                else
#line 251 "ElementwiseModule.cs"
                {
#line 253 "ElementwiseModule.cs"
                    MathBlockSlot* csharp2cuda_temp_31 = (inputs)[index];
#line 253 "ElementwiseModule.cs"
                    int csharp2cuda_temp_32 = (csharp2cuda_temp_31)->count;
#line 253 "ElementwiseModule.cs"
                    if (((csharp2cuda_temp_32) != (count)))
#line 253 "ElementwiseModule.cs"
                    {
                        bool* csharp2cuda_temp_33 = &(valid);
#line 254 "ElementwiseModule.cs"
                        (*(csharp2cuda_temp_33) = false);
#line 253 "ElementwiseModule.cs"
                    }
#line 251 "ElementwiseModule.cs"
                }
#line 248 "ElementwiseModule.cs"
            }
#line 247 "ElementwiseModule.cs"
            csharp2cuda_for_continue_2:
#line 247 "ElementwiseModule.cs"
            int* csharp2cuda_temp_26 = &(index);
#line 247 "ElementwiseModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_26));
#line 247 "ElementwiseModule.cs"
        }
#line 247 "ElementwiseModule.cs"
    }
#line 256 "ElementwiseModule.cs"
    bool csharp2cuda_temp_34;
#line 256 "ElementwiseModule.cs"
    if (valid)
#line 256 "ElementwiseModule.cs"
    {
#line 256 "ElementwiseModule.cs"
        bool csharp2cuda_temp_35 = mathblocks_result_fits(output, ((long long)(count)));
#line 256 "ElementwiseModule.cs"
        csharp2cuda_temp_34 = (!(csharp2cuda_temp_35));
#line 256 "ElementwiseModule.cs"
    }
#line 256 "ElementwiseModule.cs"
    else
#line 256 "ElementwiseModule.cs"
    {
#line 256 "ElementwiseModule.cs"
        csharp2cuda_temp_34 = false;
#line 256 "ElementwiseModule.cs"
    }
#line 256 "ElementwiseModule.cs"
    if (csharp2cuda_temp_34)
#line 256 "ElementwiseModule.cs"
    {
        bool* csharp2cuda_temp_36 = &(valid);
#line 257 "ElementwiseModule.cs"
        (*(csharp2cuda_temp_36) = false);
#line 256 "ElementwiseModule.cs"
    }
#line 258 "ElementwiseModule.cs"
    mathblocks_elementwise_publish(output, valid, count, thread);
    if ((!(valid)))
#line 259 "ElementwiseModule.cs"
    {
        return;
#line 259 "ElementwiseModule.cs"
    }
#line 262 "ElementwiseModule.cs"
    MathBlockSlot* csharp2cuda_temp_37 = (inputs)[0];
#line 262 "ElementwiseModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_37;
    MathBlockSlot* csharp2cuda_temp_38;
#line 263 "ElementwiseModule.cs"
    if (((arity) > (1)))
#line 263 "ElementwiseModule.cs"
    {
#line 263 "ElementwiseModule.cs"
        csharp2cuda_temp_38 = (inputs)[1];
#line 263 "ElementwiseModule.cs"
    }
#line 263 "ElementwiseModule.cs"
    else
#line 263 "ElementwiseModule.cs"
    {
#line 263 "ElementwiseModule.cs"
        csharp2cuda_temp_38 = ((MathBlockSlot*)(nullptr));
#line 263 "ElementwiseModule.cs"
    }
#line 263 "ElementwiseModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_38;
    MathBlockSlot* csharp2cuda_temp_39;
#line 264 "ElementwiseModule.cs"
    if (((arity) > (2)))
#line 264 "ElementwiseModule.cs"
    {
#line 264 "ElementwiseModule.cs"
        csharp2cuda_temp_39 = (inputs)[2];
#line 264 "ElementwiseModule.cs"
    }
#line 264 "ElementwiseModule.cs"
    else
#line 264 "ElementwiseModule.cs"
    {
#line 264 "ElementwiseModule.cs"
        csharp2cuda_temp_39 = ((MathBlockSlot*)(nullptr));
#line 264 "ElementwiseModule.cs"
    }
#line 264 "ElementwiseModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_39;
    bool first_vector = ((csharp2cuda_i32_and(mask, 1)) != (0));
    bool second_vector = ((csharp2cuda_i32_and(mask, 2)) != (0));
    bool third_vector = ((csharp2cuda_i32_and(mask, 4)) != (0));
    float csharp2cuda_temp_40;
#line 268 "ElementwiseModule.cs"
    if (sibling)
#line 268 "ElementwiseModule.cs"
    {
#line 268 "ElementwiseModule.cs"
        csharp2cuda_temp_40 = 0.0f;
#line 268 "ElementwiseModule.cs"
    }
#line 268 "ElementwiseModule.cs"
    else
#line 268 "ElementwiseModule.cs"
    {
#line 268 "ElementwiseModule.cs"
        MathBlockSlot* csharp2cuda_temp_41 = (inputs)[arity];
#line 268 "ElementwiseModule.cs"
        csharp2cuda_temp_40 = (csharp2cuda_temp_41)->scalar_value;
#line 268 "ElementwiseModule.cs"
    }
#line 268 "ElementwiseModule.cs"
    float fill = csharp2cuda_temp_40;
    int source_opcode = mathblocks_elementwise_source_opcode(source);
    unsigned long long csharp2cuda_temp_42 = (output)->data_pointer;
#line 270 "ElementwiseModule.cs"
    float* result = ((float*)(csharp2cuda_temp_42));
    unsigned long long csharp2cuda_temp_43 = (output)->data_pointer;
#line 271 "ElementwiseModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_43));
    {
#line 272 "ElementwiseModule.cs"
        int row = thread;
#line 272 "ElementwiseModule.cs"
        while (true)
#line 272 "ElementwiseModule.cs"
        {
#line 272 "ElementwiseModule.cs"
            if (!(((row) < (count))))
#line 272 "ElementwiseModule.cs"
                break;
            {
                float value = 0.0f;
                float argument_a = mathblocks_elementwise_argument(first, first_vector, row);
                float argument_b = mathblocks_elementwise_argument(second, second_vector, row);
                float argument_c = mathblocks_elementwise_argument(third, third_vector, row);
#line 286 "ElementwiseModule.cs"
                float* csharp2cuda_temp_46 = &(value);
#line 278 "ElementwiseModule.cs"
                bool row_valid = mathblocks_elementwise_row_core(form, source_opcode, arity, argument_a, argument_b, argument_c, fill, csharp2cuda_temp_46);
#line 287 "ElementwiseModule.cs"
                if (sibling)
#line 287 "ElementwiseModule.cs"
                {
                    int* csharp2cuda_temp_47 = &((boolean_result)[row]);
#line 288 "ElementwiseModule.cs"
                    (*(csharp2cuda_temp_47) = row_valid);
#line 287 "ElementwiseModule.cs"
                }
#line 287 "ElementwiseModule.cs"
                else
#line 287 "ElementwiseModule.cs"
                {
#line 290 "ElementwiseModule.cs"
                    float* csharp2cuda_temp_48 = &((result)[row]);
#line 290 "ElementwiseModule.cs"
                    (*(csharp2cuda_temp_48) = value);
#line 287 "ElementwiseModule.cs"
                }
#line 273 "ElementwiseModule.cs"
            }
#line 272 "ElementwiseModule.cs"
            int* csharp2cuda_temp_44 = &(row);
#line 272 "ElementwiseModule.cs"
            int csharp2cuda_temp_45 = *(csharp2cuda_temp_44);
#line 272 "ElementwiseModule.cs"
            (*(csharp2cuda_temp_44) = csharp2cuda_i32_add(csharp2cuda_temp_45, threads));
#line 272 "ElementwiseModule.cs"
        }
#line 272 "ElementwiseModule.cs"
    }
#line 226 "ElementwiseModule.cs"
}

#line 110 "ElementwiseModule.cs"
__device__ int mathblocks_elementwise_source_arity(int source)
#line 112 "ElementwiseModule.cs"
{
    switch (source)
#line 113 "ElementwiseModule.cs"
    {
#line 115 "ElementwiseModule.cs"
        case 0:
#line 115 "ElementwiseModule.cs"
        case 1:
#line 115 "ElementwiseModule.cs"
        case 4:
#line 115 "ElementwiseModule.cs"
        case 5:
#line 115 "ElementwiseModule.cs"
        case 8:
#line 115 "ElementwiseModule.cs"
        case 27:
#line 115 "ElementwiseModule.cs"
        case 28:
#line 115 "ElementwiseModule.cs"
        case 29:
#line 115 "ElementwiseModule.cs"
        case 37:
#line 115 "ElementwiseModule.cs"
        case 42:
#line 115 "ElementwiseModule.cs"
        case 43:
#line 115 "ElementwiseModule.cs"
        case 44:
#line 115 "ElementwiseModule.cs"
        case 45:
#line 115 "ElementwiseModule.cs"
        case 46:
#line 129 "ElementwiseModule.cs"
            return 2;
        case 12:
#line 130 "ElementwiseModule.cs"
        case 40:
#line 132 "ElementwiseModule.cs"
            return 3;
        default:
            return 1;
#line 113 "ElementwiseModule.cs"
    }
#line 112 "ElementwiseModule.cs"
}

#line 47 "ElementwiseModule.cs"
__device__ int mathblocks_elementwise_source_opcode(int source)
#line 49 "ElementwiseModule.cs"
{
    switch (source)
#line 50 "ElementwiseModule.cs"
    {
#line 52 "ElementwiseModule.cs"
        case 0:
#line 52 "ElementwiseModule.cs"
            return 64;
        case 1:
#line 53 "ElementwiseModule.cs"
            return 65;
        case 2:
#line 54 "ElementwiseModule.cs"
            return 66;
        case 3:
#line 55 "ElementwiseModule.cs"
            return 87;
        case 4:
#line 56 "ElementwiseModule.cs"
            return 89;
        case 5:
#line 57 "ElementwiseModule.cs"
            return 90;
        case 6:
#line 58 "ElementwiseModule.cs"
            return 25;
        case 7:
#line 59 "ElementwiseModule.cs"
            return 24;
        case 8:
#line 60 "ElementwiseModule.cs"
            return 27;
        case 9:
#line 61 "ElementwiseModule.cs"
            return 26;
        case 10:
#line 62 "ElementwiseModule.cs"
            return 19;
        case 11:
#line 63 "ElementwiseModule.cs"
            return 35;
        case 12:
#line 64 "ElementwiseModule.cs"
            return 10;
        case 13:
#line 65 "ElementwiseModule.cs"
            return 20;
        case 14:
#line 66 "ElementwiseModule.cs"
            return 22;
        case 15:
#line 67 "ElementwiseModule.cs"
            return 15;
        case 16:
#line 68 "ElementwiseModule.cs"
            return 13;
        case 17:
#line 69 "ElementwiseModule.cs"
            return 34;
        case 18:
#line 70 "ElementwiseModule.cs"
            return 29;
        case 19:
#line 71 "ElementwiseModule.cs"
            return 28;
        case 20:
#line 72 "ElementwiseModule.cs"
            return 30;
        case 21:
#line 73 "ElementwiseModule.cs"
            return 32;
        case 22:
#line 74 "ElementwiseModule.cs"
            return 31;
        case 23:
#line 75 "ElementwiseModule.cs"
            return 33;
        case 24:
#line 76 "ElementwiseModule.cs"
            return 42;
        case 25:
#line 77 "ElementwiseModule.cs"
            return 39;
        case 26:
#line 78 "ElementwiseModule.cs"
            return 40;
        case 27:
#line 79 "ElementwiseModule.cs"
            return 9;
        case 28:
#line 80 "ElementwiseModule.cs"
            return 8;
        case 29:
#line 81 "ElementwiseModule.cs"
            return 38;
        case 30:
#line 82 "ElementwiseModule.cs"
            return 4;
        case 31:
#line 83 "ElementwiseModule.cs"
            return 11;
        case 32:
#line 84 "ElementwiseModule.cs"
            return 36;
        case 33:
#line 85 "ElementwiseModule.cs"
            return 21;
        case 34:
#line 86 "ElementwiseModule.cs"
            return 41;
        case 35:
#line 87 "ElementwiseModule.cs"
            return 23;
        case 36:
#line 88 "ElementwiseModule.cs"
            return 37;
        case 37:
#line 89 "ElementwiseModule.cs"
            return 92;
        case 38:
#line 90 "ElementwiseModule.cs"
            return 43;
        case 39:
#line 91 "ElementwiseModule.cs"
            return 93;
        case 40:
#line 92 "ElementwiseModule.cs"
            return 94;
        case 41:
#line 93 "ElementwiseModule.cs"
            return 5;
        case 42:
#line 94 "ElementwiseModule.cs"
            return 0;
        case 43:
#line 95 "ElementwiseModule.cs"
            return 1;
        case 44:
#line 96 "ElementwiseModule.cs"
            return 2;
        case 45:
#line 97 "ElementwiseModule.cs"
            return 3;
        case 46:
#line 98 "ElementwiseModule.cs"
            return 16;
        case 47:
#line 99 "ElementwiseModule.cs"
            return 18;
        case 48:
#line 100 "ElementwiseModule.cs"
            return 14;
        case 49:
#line 101 "ElementwiseModule.cs"
            return 12;
        case 50:
#line 102 "ElementwiseModule.cs"
            return 17;
        case 51:
#line 103 "ElementwiseModule.cs"
            return 7;
        case 52:
#line 104 "ElementwiseModule.cs"
            return 6;
        default:
#line 105 "ElementwiseModule.cs"
            return csharp2cuda_i32_neg(1);
#line 50 "ElementwiseModule.cs"
    }
#line 49 "ElementwiseModule.cs"
}

#line 385 "ElementwiseModule.cs"
__device__ bool mathblocks_operation_row(int family, int opcode, float a, float b, float c, float fill, float* result)
#line 387 "ElementwiseModule.cs"
{
    if (((family) == (12)))
#line 388 "ElementwiseModule.cs"
    {
        return mathblocks_elementwise_row(opcode, a, b, c, fill, result);
#line 388 "ElementwiseModule.cs"
    }
#line 390 "ElementwiseModule.cs"
    if (((family) == (10)))
#line 390 "ElementwiseModule.cs"
    {
        return mathblocks_vector_row(opcode, a, b, c, fill, result);
#line 390 "ElementwiseModule.cs"
    }
#line 392 "ElementwiseModule.cs"
    float* csharp2cuda_temp_0 = result;
#line 392 "ElementwiseModule.cs"
    (*(csharp2cuda_temp_0) = fill);
    return false;
#line 387 "ElementwiseModule.cs"
}

#line 340 "ElementwiseModule.cs"
__device__ bool mathblocks_vector_row(int opcode, float a, float b, float c, float fill, float* result)
#line 342 "ElementwiseModule.cs"
{
    float value = 0.0f;
    switch (opcode)
#line 344 "ElementwiseModule.cs"
    {
#line 346 "ElementwiseModule.cs"
        case 11:
#line 346 "ElementwiseModule.cs"
            {
                float* csharp2cuda_temp_0 = &(value);
#line 347 "ElementwiseModule.cs"
                float csharp2cuda_temp_1;
#line 347 "ElementwiseModule.cs"
                if (((a) == (b)))
#line 347 "ElementwiseModule.cs"
                {
#line 347 "ElementwiseModule.cs"
                    csharp2cuda_temp_1 = 1.0f;
#line 347 "ElementwiseModule.cs"
                }
#line 347 "ElementwiseModule.cs"
                else
#line 347 "ElementwiseModule.cs"
                {
#line 347 "ElementwiseModule.cs"
                    csharp2cuda_temp_1 = 0.0f;
#line 347 "ElementwiseModule.cs"
                }
#line 347 "ElementwiseModule.cs"
                (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
                break;
#line 346 "ElementwiseModule.cs"
            }
#line 349 "ElementwiseModule.cs"
        case 15:
#line 349 "ElementwiseModule.cs"
            {
                float* csharp2cuda_temp_2 = &(value);
#line 350 "ElementwiseModule.cs"
                float csharp2cuda_temp_3;
#line 350 "ElementwiseModule.cs"
                if (((a) > (b)))
#line 350 "ElementwiseModule.cs"
                {
#line 350 "ElementwiseModule.cs"
                    csharp2cuda_temp_3 = 1.0f;
#line 350 "ElementwiseModule.cs"
                }
#line 350 "ElementwiseModule.cs"
                else
#line 350 "ElementwiseModule.cs"
                {
#line 350 "ElementwiseModule.cs"
                    csharp2cuda_temp_3 = 0.0f;
#line 350 "ElementwiseModule.cs"
                }
#line 350 "ElementwiseModule.cs"
                (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
                break;
#line 349 "ElementwiseModule.cs"
            }
#line 352 "ElementwiseModule.cs"
        case 20:
#line 352 "ElementwiseModule.cs"
            {
                float* csharp2cuda_temp_4 = &(value);
#line 353 "ElementwiseModule.cs"
                float csharp2cuda_temp_5;
#line 353 "ElementwiseModule.cs"
                if (((a) < (b)))
#line 353 "ElementwiseModule.cs"
                {
#line 353 "ElementwiseModule.cs"
                    csharp2cuda_temp_5 = 1.0f;
#line 353 "ElementwiseModule.cs"
                }
#line 353 "ElementwiseModule.cs"
                else
#line 353 "ElementwiseModule.cs"
                {
#line 353 "ElementwiseModule.cs"
                    csharp2cuda_temp_5 = 0.0f;
#line 353 "ElementwiseModule.cs"
                }
#line 353 "ElementwiseModule.cs"
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
                break;
#line 352 "ElementwiseModule.cs"
            }
#line 355 "ElementwiseModule.cs"
        case 40:
#line 355 "ElementwiseModule.cs"
            {
                float* csharp2cuda_temp_6 = &(value);
#line 356 "ElementwiseModule.cs"
                float csharp2cuda_temp_7;
#line 356 "ElementwiseModule.cs"
                if (((a) != (0.0f)))
#line 356 "ElementwiseModule.cs"
                {
#line 356 "ElementwiseModule.cs"
                    csharp2cuda_temp_7 = b;
#line 356 "ElementwiseModule.cs"
                }
#line 356 "ElementwiseModule.cs"
                else
#line 356 "ElementwiseModule.cs"
                {
#line 356 "ElementwiseModule.cs"
                    csharp2cuda_temp_7 = c;
#line 356 "ElementwiseModule.cs"
                }
#line 356 "ElementwiseModule.cs"
                (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
                break;
#line 355 "ElementwiseModule.cs"
            }
#line 358 "ElementwiseModule.cs"
        case 51:
#line 358 "ElementwiseModule.cs"
            {
                float* csharp2cuda_temp_8 = &(value);
#line 359 "ElementwiseModule.cs"
                bool csharp2cuda_temp_9;
#line 359 "ElementwiseModule.cs"
                if (((a) != (0.0f)))
#line 359 "ElementwiseModule.cs"
                {
#line 359 "ElementwiseModule.cs"
                    csharp2cuda_temp_9 = ((b) != (0.0f));
#line 359 "ElementwiseModule.cs"
                }
#line 359 "ElementwiseModule.cs"
                else
#line 359 "ElementwiseModule.cs"
                {
#line 359 "ElementwiseModule.cs"
                    csharp2cuda_temp_9 = false;
#line 359 "ElementwiseModule.cs"
                }
#line 359 "ElementwiseModule.cs"
                float csharp2cuda_temp_10;
#line 359 "ElementwiseModule.cs"
                if (csharp2cuda_temp_9)
#line 359 "ElementwiseModule.cs"
                {
#line 359 "ElementwiseModule.cs"
                    csharp2cuda_temp_10 = 1.0f;
#line 359 "ElementwiseModule.cs"
                }
#line 359 "ElementwiseModule.cs"
                else
#line 359 "ElementwiseModule.cs"
                {
#line 359 "ElementwiseModule.cs"
                    csharp2cuda_temp_10 = 0.0f;
#line 359 "ElementwiseModule.cs"
                }
#line 359 "ElementwiseModule.cs"
                (*(csharp2cuda_temp_8) = csharp2cuda_temp_10);
                break;
#line 358 "ElementwiseModule.cs"
            }
#line 361 "ElementwiseModule.cs"
        case 53:
#line 361 "ElementwiseModule.cs"
            {
                float* csharp2cuda_temp_11 = &(value);
#line 362 "ElementwiseModule.cs"
                float csharp2cuda_temp_12;
#line 362 "ElementwiseModule.cs"
                if (((a) != (0.0f)))
#line 362 "ElementwiseModule.cs"
                {
#line 362 "ElementwiseModule.cs"
                    csharp2cuda_temp_12 = 0.0f;
#line 362 "ElementwiseModule.cs"
                }
#line 362 "ElementwiseModule.cs"
                else
#line 362 "ElementwiseModule.cs"
                {
#line 362 "ElementwiseModule.cs"
                    csharp2cuda_temp_12 = 1.0f;
#line 362 "ElementwiseModule.cs"
                }
#line 362 "ElementwiseModule.cs"
                (*(csharp2cuda_temp_11) = csharp2cuda_temp_12);
                break;
#line 361 "ElementwiseModule.cs"
            }
#line 364 "ElementwiseModule.cs"
        case 54:
#line 364 "ElementwiseModule.cs"
            {
                float* csharp2cuda_temp_13 = &(value);
#line 365 "ElementwiseModule.cs"
                bool csharp2cuda_temp_14;
#line 365 "ElementwiseModule.cs"
                if (!(((a) != (0.0f))))
#line 365 "ElementwiseModule.cs"
                {
#line 365 "ElementwiseModule.cs"
                    csharp2cuda_temp_14 = ((b) != (0.0f));
#line 365 "ElementwiseModule.cs"
                }
#line 365 "ElementwiseModule.cs"
                else
#line 365 "ElementwiseModule.cs"
                {
#line 365 "ElementwiseModule.cs"
                    csharp2cuda_temp_14 = true;
#line 365 "ElementwiseModule.cs"
                }
#line 365 "ElementwiseModule.cs"
                float csharp2cuda_temp_15;
#line 365 "ElementwiseModule.cs"
                if (csharp2cuda_temp_14)
#line 365 "ElementwiseModule.cs"
                {
#line 365 "ElementwiseModule.cs"
                    csharp2cuda_temp_15 = 1.0f;
#line 365 "ElementwiseModule.cs"
                }
#line 365 "ElementwiseModule.cs"
                else
#line 365 "ElementwiseModule.cs"
                {
#line 365 "ElementwiseModule.cs"
                    csharp2cuda_temp_15 = 0.0f;
#line 365 "ElementwiseModule.cs"
                }
#line 365 "ElementwiseModule.cs"
                (*(csharp2cuda_temp_13) = csharp2cuda_temp_15);
                break;
#line 364 "ElementwiseModule.cs"
            }
#line 367 "ElementwiseModule.cs"
        case 57:
#line 367 "ElementwiseModule.cs"
            {
                float* csharp2cuda_temp_16 = &(value);
#line 368 "ElementwiseModule.cs"
                float csharp2cuda_temp_17;
#line 368 "ElementwiseModule.cs"
                if (((((a) != (0.0f))) != (((b) != (0.0f)))))
#line 368 "ElementwiseModule.cs"
                {
#line 368 "ElementwiseModule.cs"
                    csharp2cuda_temp_17 = 1.0f;
#line 368 "ElementwiseModule.cs"
                }
#line 368 "ElementwiseModule.cs"
                else
#line 368 "ElementwiseModule.cs"
                {
#line 368 "ElementwiseModule.cs"
                    csharp2cuda_temp_17 = 0.0f;
#line 368 "ElementwiseModule.cs"
                }
#line 368 "ElementwiseModule.cs"
                (*(csharp2cuda_temp_16) = csharp2cuda_temp_17);
                break;
#line 367 "ElementwiseModule.cs"
            }
#line 370 "ElementwiseModule.cs"
        default:
            float* csharp2cuda_temp_18 = result;
#line 371 "ElementwiseModule.cs"
            (*(csharp2cuda_temp_18) = fill);
            return false;
#line 344 "ElementwiseModule.cs"
    }
#line 374 "ElementwiseModule.cs"
    bool row_valid = isfinite(value);
    float* csharp2cuda_temp_19 = result;
#line 375 "ElementwiseModule.cs"
    float csharp2cuda_temp_20;
#line 375 "ElementwiseModule.cs"
    if (row_valid)
#line 375 "ElementwiseModule.cs"
    {
#line 375 "ElementwiseModule.cs"
        csharp2cuda_temp_20 = value;
#line 375 "ElementwiseModule.cs"
    }
#line 375 "ElementwiseModule.cs"
    else
#line 375 "ElementwiseModule.cs"
    {
#line 375 "ElementwiseModule.cs"
        csharp2cuda_temp_20 = fill;
#line 375 "ElementwiseModule.cs"
    }
#line 375 "ElementwiseModule.cs"
    (*(csharp2cuda_temp_19) = csharp2cuda_temp_20);
    return row_valid;
#line 342 "ElementwiseModule.cs"
}