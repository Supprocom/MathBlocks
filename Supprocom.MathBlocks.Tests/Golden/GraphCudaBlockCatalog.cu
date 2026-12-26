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

struct MathBlockGraphKernelEdge;

#line 65 "GraphModule.cs"
struct MathBlockGraphKernelEdge
{
    int from;
    int to;
    float weight;
};

#line 289 "GraphModule.cs"
__device__ int mathblocks_graph_component_count(
    const MathBlockGraphKernelEdge* edges,
    int edge_count,
    int vertex_count,
    int* visited,
    int* queue);

#line 163 "GraphModule.cs"
__device__ int mathblocks_graph_connected_pairs(
    const MathBlockGraphKernelEdge* edges,
    int edge_count,
    long long* pairs,
    long long* buffer);

#line 356 "GraphModule.cs"
__device__ void mathblocks_graph_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 329 "GraphModule.cs"
__device__ bool mathblocks_graph_edge_less(
    const MathBlockGraphKernelEdge* left,
    const MathBlockGraphKernelEdge* right);

#line 193 "GraphModule.cs"
__device__ int mathblocks_graph_end_ids(
    const long long* pairs,
    const long long* swapped,
    int pair_count,
    int* ids);

#line 345 "GraphModule.cs"
__device__ int mathblocks_graph_find(int* parent, int vertex);

#line 146 "GraphModule.cs"
__device__ int mathblocks_graph_id_position(const int* ids, int count, int value);

#line 74 "GraphModule.cs"
__device__ void mathblocks_graph_sort_edges(MathBlockGraphKernelEdge* edges, MathBlockGraphKernelEdge* buffer, int count);

#line 110 "GraphModule.cs"
__device__ void mathblocks_graph_sort_keys(long long* keys, long long* buffer, int count);

#line 220 "GraphModule.cs"
__device__ long long mathblocks_graph_triangle_count(
    const MathBlockGraphKernelEdge* edges,
    int edge_count,
    long long* scratch);

#line 289 "GraphModule.cs"
__device__ int mathblocks_graph_component_count(
    const MathBlockGraphKernelEdge* edges,
    int edge_count,
    int vertex_count,
    int* visited,
    int* queue)
#line 296 "GraphModule.cs"
{
    {
#line 297 "GraphModule.cs"
        int index = 0;
#line 297 "GraphModule.cs"
        while (true)
#line 297 "GraphModule.cs"
        {
#line 297 "GraphModule.cs"
            if (!(((index) < (vertex_count))))
#line 297 "GraphModule.cs"
                break;
            int* csharp2cuda_temp_1 = &((visited)[index]);
#line 298 "GraphModule.cs"
            (*(csharp2cuda_temp_1) = 0);
#line 297 "GraphModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 297 "GraphModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 297 "GraphModule.cs"
        }
#line 297 "GraphModule.cs"
    }
#line 299 "GraphModule.cs"
    int components = 0;
    {
#line 300 "GraphModule.cs"
        int start = 0;
#line 300 "GraphModule.cs"
        while (true)
#line 300 "GraphModule.cs"
        {
#line 300 "GraphModule.cs"
            if (!(((start) < (vertex_count))))
#line 300 "GraphModule.cs"
                break;
            {
                int csharp2cuda_temp_3 = (visited)[start];
#line 302 "GraphModule.cs"
                if (((csharp2cuda_temp_3) != 0))
#line 302 "GraphModule.cs"
                {
                    goto csharp2cuda_for_continue_2;
#line 302 "GraphModule.cs"
                }
#line 304 "GraphModule.cs"
                int* csharp2cuda_temp_4 = &(components);
#line 304 "GraphModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
                int head = 0;
                int tail = 0;
                int* csharp2cuda_temp_5 = &(tail);
#line 307 "GraphModule.cs"
                int csharp2cuda_temp_6 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
#line 307 "GraphModule.cs"
                int* csharp2cuda_temp_7 = &((queue)[csharp2cuda_temp_6]);
#line 307 "GraphModule.cs"
                (*(csharp2cuda_temp_7) = start);
                int* csharp2cuda_temp_8 = &((visited)[start]);
#line 308 "GraphModule.cs"
                (*(csharp2cuda_temp_8) = 1);
                while (true)
#line 309 "GraphModule.cs"
                {
#line 309 "GraphModule.cs"
                    if (!(((head) < (tail))))
#line 309 "GraphModule.cs"
                        break;
                    {
                        int* csharp2cuda_temp_9 = &(head);
#line 311 "GraphModule.cs"
                        int csharp2cuda_temp_10 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
#line 311 "GraphModule.cs"
                        int vertex = (queue)[csharp2cuda_temp_10];
                        {
#line 312 "GraphModule.cs"
                            int edge_index = 0;
#line 312 "GraphModule.cs"
                            while (true)
#line 312 "GraphModule.cs"
                            {
#line 312 "GraphModule.cs"
                                if (!(((edge_index) < (edge_count))))
#line 312 "GraphModule.cs"
                                    break;
                                {
                                    int csharp2cuda_temp_12 = ((edges)[edge_index]).from;
#line 314 "GraphModule.cs"
                                    int csharp2cuda_temp_13;
#line 314 "GraphModule.cs"
                                    if (((csharp2cuda_temp_12) == (vertex)))
#line 314 "GraphModule.cs"
                                    {
#line 314 "GraphModule.cs"
                                        csharp2cuda_temp_13 = ((edges)[edge_index]).to;
#line 314 "GraphModule.cs"
                                    }
#line 314 "GraphModule.cs"
                                    else
#line 314 "GraphModule.cs"
                                    {
#line 316 "GraphModule.cs"
                                        int csharp2cuda_temp_14 = ((edges)[edge_index]).to;
#line 316 "GraphModule.cs"
                                        int csharp2cuda_temp_15;
#line 316 "GraphModule.cs"
                                        if (((csharp2cuda_temp_14) == (vertex)))
#line 316 "GraphModule.cs"
                                        {
#line 316 "GraphModule.cs"
                                            csharp2cuda_temp_15 = ((edges)[edge_index]).from;
#line 316 "GraphModule.cs"
                                        }
#line 316 "GraphModule.cs"
                                        else
#line 316 "GraphModule.cs"
                                        {
#line 316 "GraphModule.cs"
                                            csharp2cuda_temp_15 = csharp2cuda_i32_neg(1);
#line 316 "GraphModule.cs"
                                        }
#line 314 "GraphModule.cs"
                                        csharp2cuda_temp_13 = csharp2cuda_temp_15;
#line 314 "GraphModule.cs"
                                    }
#line 314 "GraphModule.cs"
                                    int neighbor = csharp2cuda_temp_13;
#line 319 "GraphModule.cs"
                                    bool csharp2cuda_temp_16;
#line 319 "GraphModule.cs"
                                    if (!(((neighbor) < (0))))
#line 319 "GraphModule.cs"
                                    {
#line 319 "GraphModule.cs"
                                        int csharp2cuda_temp_17 = (visited)[neighbor];
#line 319 "GraphModule.cs"
                                        csharp2cuda_temp_16 = ((csharp2cuda_temp_17) != 0);
#line 319 "GraphModule.cs"
                                    }
#line 319 "GraphModule.cs"
                                    else
#line 319 "GraphModule.cs"
                                    {
#line 319 "GraphModule.cs"
                                        csharp2cuda_temp_16 = true;
#line 319 "GraphModule.cs"
                                    }
#line 319 "GraphModule.cs"
                                    if (csharp2cuda_temp_16)
#line 319 "GraphModule.cs"
                                    {
                                        goto csharp2cuda_for_continue_1;
#line 319 "GraphModule.cs"
                                    }
#line 321 "GraphModule.cs"
                                    int* csharp2cuda_temp_18 = &((visited)[neighbor]);
#line 321 "GraphModule.cs"
                                    (*(csharp2cuda_temp_18) = 1);
                                    int* csharp2cuda_temp_19 = &(tail);
#line 322 "GraphModule.cs"
                                    int csharp2cuda_temp_20 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_19));
#line 322 "GraphModule.cs"
                                    int* csharp2cuda_temp_21 = &((queue)[csharp2cuda_temp_20]);
#line 322 "GraphModule.cs"
                                    (*(csharp2cuda_temp_21) = neighbor);
#line 313 "GraphModule.cs"
                                }
#line 312 "GraphModule.cs"
                                csharp2cuda_for_continue_1:
#line 312 "GraphModule.cs"
                                int* csharp2cuda_temp_11 = &(edge_index);
#line 312 "GraphModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
#line 312 "GraphModule.cs"
                            }
#line 312 "GraphModule.cs"
                        }
#line 310 "GraphModule.cs"
                    }
#line 309 "GraphModule.cs"
                }
#line 301 "GraphModule.cs"
            }
#line 300 "GraphModule.cs"
            csharp2cuda_for_continue_2:
#line 300 "GraphModule.cs"
            int* csharp2cuda_temp_2 = &(start);
#line 300 "GraphModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 300 "GraphModule.cs"
        }
#line 300 "GraphModule.cs"
    }
#line 326 "GraphModule.cs"
    return components;
#line 296 "GraphModule.cs"
}

#line 163 "GraphModule.cs"
__device__ int mathblocks_graph_connected_pairs(
    const MathBlockGraphKernelEdge* edges,
    int edge_count,
    long long* pairs,
    long long* buffer)
#line 169 "GraphModule.cs"
{
    int count = 0;
    {
#line 171 "GraphModule.cs"
        int index = 0;
#line 171 "GraphModule.cs"
        while (true)
#line 171 "GraphModule.cs"
        {
#line 171 "GraphModule.cs"
            if (!(((index) < (edge_count))))
#line 171 "GraphModule.cs"
                break;
            {
                int from = ((edges)[index]).from;
                int to = ((edges)[index]).to;
                if (((from) == (to)))
#line 175 "GraphModule.cs"
                {
                    goto csharp2cuda_for_continue_0;
#line 175 "GraphModule.cs"
                }
#line 177 "GraphModule.cs"
                int csharp2cuda_temp_1;
#line 177 "GraphModule.cs"
                if (((from) < (to)))
#line 177 "GraphModule.cs"
                {
#line 177 "GraphModule.cs"
                    csharp2cuda_temp_1 = from;
#line 177 "GraphModule.cs"
                }
#line 177 "GraphModule.cs"
                else
#line 177 "GraphModule.cs"
                {
#line 177 "GraphModule.cs"
                    csharp2cuda_temp_1 = to;
#line 177 "GraphModule.cs"
                }
#line 177 "GraphModule.cs"
                long long low = ((long long)(csharp2cuda_temp_1));
                int csharp2cuda_temp_2;
#line 178 "GraphModule.cs"
                if (((from) < (to)))
#line 178 "GraphModule.cs"
                {
#line 178 "GraphModule.cs"
                    csharp2cuda_temp_2 = to;
#line 178 "GraphModule.cs"
                }
#line 178 "GraphModule.cs"
                else
#line 178 "GraphModule.cs"
                {
#line 178 "GraphModule.cs"
                    csharp2cuda_temp_2 = from;
#line 178 "GraphModule.cs"
                }
#line 178 "GraphModule.cs"
                long long high = ((long long)(csharp2cuda_temp_2));
                int* csharp2cuda_temp_3 = &(count);
#line 179 "GraphModule.cs"
                int csharp2cuda_temp_4 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
#line 179 "GraphModule.cs"
                long long* csharp2cuda_temp_5 = &((pairs)[csharp2cuda_temp_4]);
#line 179 "GraphModule.cs"
                (*(csharp2cuda_temp_5) = csharp2cuda_i64_add(csharp2cuda_i64_shl(low, 32), high));
#line 172 "GraphModule.cs"
            }
#line 171 "GraphModule.cs"
            csharp2cuda_for_continue_0:
#line 171 "GraphModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 171 "GraphModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 171 "GraphModule.cs"
        }
#line 171 "GraphModule.cs"
    }
#line 181 "GraphModule.cs"
    mathblocks_graph_sort_keys(pairs, buffer, count);
    int distinct = 0;
    {
#line 183 "GraphModule.cs"
        int index = 0;
#line 183 "GraphModule.cs"
        while (true)
#line 183 "GraphModule.cs"
        {
#line 183 "GraphModule.cs"
            if (!(((index) < (count))))
#line 183 "GraphModule.cs"
                break;
            {
                long long pair = (pairs)[index];
                bool csharp2cuda_temp_7;
#line 186 "GraphModule.cs"
                if (!(((distinct) == (0))))
#line 186 "GraphModule.cs"
                {
#line 186 "GraphModule.cs"
                    long long csharp2cuda_temp_8 = (pairs)[csharp2cuda_i32_sub(distinct, 1)];
#line 186 "GraphModule.cs"
                    csharp2cuda_temp_7 = ((csharp2cuda_temp_8) != (pair));
#line 186 "GraphModule.cs"
                }
#line 186 "GraphModule.cs"
                else
#line 186 "GraphModule.cs"
                {
#line 186 "GraphModule.cs"
                    csharp2cuda_temp_7 = true;
#line 186 "GraphModule.cs"
                }
#line 186 "GraphModule.cs"
                if (csharp2cuda_temp_7)
#line 186 "GraphModule.cs"
                {
                    int* csharp2cuda_temp_9 = &(distinct);
#line 187 "GraphModule.cs"
                    int csharp2cuda_temp_10 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
#line 187 "GraphModule.cs"
                    long long* csharp2cuda_temp_11 = &((pairs)[csharp2cuda_temp_10]);
#line 187 "GraphModule.cs"
                    (*(csharp2cuda_temp_11) = pair);
#line 186 "GraphModule.cs"
                }
#line 184 "GraphModule.cs"
            }
#line 183 "GraphModule.cs"
            int* csharp2cuda_temp_6 = &(index);
#line 183 "GraphModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
#line 183 "GraphModule.cs"
        }
#line 183 "GraphModule.cs"
    }
#line 189 "GraphModule.cs"
    return distinct;
#line 169 "GraphModule.cs"
}

#line 356 "GraphModule.cs"
__device__ void mathblocks_graph_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 362 "GraphModule.cs"
{
    int thread = threadIdx.x;
    MathBlockSlot* csharp2cuda_temp_0;
#line 364 "GraphModule.cs"
    if (((input_count) > (0)))
#line 364 "GraphModule.cs"
    {
#line 364 "GraphModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
#line 364 "GraphModule.cs"
    }
#line 364 "GraphModule.cs"
    else
#line 364 "GraphModule.cs"
    {
#line 364 "GraphModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
#line 364 "GraphModule.cs"
    }
#line 364 "GraphModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
    MathBlockSlot* csharp2cuda_temp_1;
#line 365 "GraphModule.cs"
    if (((input_count) > (1)))
#line 365 "GraphModule.cs"
    {
#line 365 "GraphModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
#line 365 "GraphModule.cs"
    }
#line 365 "GraphModule.cs"
    else
#line 365 "GraphModule.cs"
    {
#line 365 "GraphModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
#line 365 "GraphModule.cs"
    }
#line 365 "GraphModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
    MathBlockSlot* csharp2cuda_temp_2;
#line 366 "GraphModule.cs"
    if (((input_count) > (2)))
#line 366 "GraphModule.cs"
    {
#line 366 "GraphModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
#line 366 "GraphModule.cs"
    }
#line 366 "GraphModule.cs"
    else
#line 366 "GraphModule.cs"
    {
#line 366 "GraphModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
#line 366 "GraphModule.cs"
    }
#line 366 "GraphModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
    if (((thread) == (0)))
    {
        float* csharp2cuda_temp_3 = &((output)->scalar_value);
#line 369 "GraphModule.cs"
        (*(csharp2cuda_temp_3) = 0.0f);
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
#line 370 "GraphModule.cs"
        (*(csharp2cuda_temp_4) = 0);
        int* csharp2cuda_temp_5 = &((output)->rows);
#line 371 "GraphModule.cs"
        (*(csharp2cuda_temp_5) = 0);
        int* csharp2cuda_temp_6 = &((output)->count);
#line 372 "GraphModule.cs"
        (*(csharp2cuda_temp_6) = 0);
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 373 "GraphModule.cs"
        bool csharp2cuda_temp_8;
#line 373 "GraphModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
#line 373 "GraphModule.cs"
        {
#line 373 "GraphModule.cs"
            csharp2cuda_temp_8 = (first)->valid;
#line 373 "GraphModule.cs"
        }
#line 373 "GraphModule.cs"
        else
#line 373 "GraphModule.cs"
        {
#line 373 "GraphModule.cs"
            csharp2cuda_temp_8 = true;
#line 373 "GraphModule.cs"
        }
#line 373 "GraphModule.cs"
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
        if (((((void*)(second))) != (((void*)(nullptr)))))
#line 374 "GraphModule.cs"
        {
            int* csharp2cuda_temp_9 = &((output)->valid);
#line 375 "GraphModule.cs"
            bool csharp2cuda_temp_10 = (output)->valid;
#line 375 "GraphModule.cs"
            bool csharp2cuda_temp_11;
#line 375 "GraphModule.cs"
            if (csharp2cuda_temp_10)
#line 375 "GraphModule.cs"
            {
#line 375 "GraphModule.cs"
                csharp2cuda_temp_11 = (second)->valid;
#line 375 "GraphModule.cs"
            }
#line 375 "GraphModule.cs"
            else
#line 375 "GraphModule.cs"
            {
#line 375 "GraphModule.cs"
                csharp2cuda_temp_11 = false;
#line 375 "GraphModule.cs"
            }
#line 375 "GraphModule.cs"
            (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
#line 374 "GraphModule.cs"
        }
#line 376 "GraphModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
#line 376 "GraphModule.cs"
        {
            int* csharp2cuda_temp_12 = &((output)->valid);
#line 377 "GraphModule.cs"
            bool csharp2cuda_temp_13 = (output)->valid;
#line 377 "GraphModule.cs"
            bool csharp2cuda_temp_14;
#line 377 "GraphModule.cs"
            if (csharp2cuda_temp_13)
#line 377 "GraphModule.cs"
            {
#line 377 "GraphModule.cs"
                csharp2cuda_temp_14 = (third)->valid;
#line 377 "GraphModule.cs"
            }
#line 377 "GraphModule.cs"
            else
#line 377 "GraphModule.cs"
            {
#line 377 "GraphModule.cs"
                csharp2cuda_temp_14 = false;
#line 377 "GraphModule.cs"
            }
#line 377 "GraphModule.cs"
            (*(csharp2cuda_temp_12) = csharp2cuda_temp_14);
#line 376 "GraphModule.cs"
        }
#line 368 "GraphModule.cs"
    }
#line 379 "GraphModule.cs"
    __syncthreads();
    bool csharp2cuda_temp_15 = (output)->valid;
#line 380 "GraphModule.cs"
    if ((!(csharp2cuda_temp_15)))
#line 380 "GraphModule.cs"
    {
        return;
#line 380 "GraphModule.cs"
    }
#line 384 "GraphModule.cs"
    MathBlockGraphKernelEdge* csharp2cuda_temp_16;
#line 384 "GraphModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
#line 384 "GraphModule.cs"
    {
#line 384 "GraphModule.cs"
        csharp2cuda_temp_16 = ((MathBlockGraphKernelEdge*)(nullptr));
#line 384 "GraphModule.cs"
    }
#line 384 "GraphModule.cs"
    else
#line 384 "GraphModule.cs"
    {
#line 384 "GraphModule.cs"
        unsigned long long csharp2cuda_temp_17 = (first)->data_pointer;
#line 384 "GraphModule.cs"
        csharp2cuda_temp_16 = ((MathBlockGraphKernelEdge*)(csharp2cuda_temp_17));
#line 384 "GraphModule.cs"
    }
#line 383 "GraphModule.cs"
    const MathBlockGraphKernelEdge* edges = csharp2cuda_temp_16;
#line 385 "GraphModule.cs"
    float* csharp2cuda_temp_18;
#line 385 "GraphModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
#line 385 "GraphModule.cs"
    {
#line 385 "GraphModule.cs"
        csharp2cuda_temp_18 = ((float*)(nullptr));
#line 385 "GraphModule.cs"
    }
#line 385 "GraphModule.cs"
    else
#line 385 "GraphModule.cs"
    {
#line 385 "GraphModule.cs"
        unsigned long long csharp2cuda_temp_19 = (first)->data_pointer;
#line 385 "GraphModule.cs"
        csharp2cuda_temp_18 = ((float*)(csharp2cuda_temp_19));
#line 385 "GraphModule.cs"
    }
#line 385 "GraphModule.cs"
    const float* matrix = csharp2cuda_temp_18;
    int* csharp2cuda_temp_20;
#line 386 "GraphModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
#line 386 "GraphModule.cs"
    {
#line 386 "GraphModule.cs"
        csharp2cuda_temp_20 = ((int*)(nullptr));
#line 386 "GraphModule.cs"
    }
#line 386 "GraphModule.cs"
    else
#line 386 "GraphModule.cs"
    {
#line 386 "GraphModule.cs"
        unsigned long long csharp2cuda_temp_21 = (second)->data_pointer;
#line 386 "GraphModule.cs"
        csharp2cuda_temp_20 = ((int*)(csharp2cuda_temp_21));
#line 386 "GraphModule.cs"
    }
#line 386 "GraphModule.cs"
    const int* boolean_values = csharp2cuda_temp_20;
    float* csharp2cuda_temp_22;
#line 387 "GraphModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
#line 387 "GraphModule.cs"
    {
#line 387 "GraphModule.cs"
        csharp2cuda_temp_22 = ((float*)(nullptr));
#line 387 "GraphModule.cs"
    }
#line 387 "GraphModule.cs"
    else
#line 387 "GraphModule.cs"
    {
#line 387 "GraphModule.cs"
        unsigned long long csharp2cuda_temp_23 = (second)->data_pointer;
#line 387 "GraphModule.cs"
        csharp2cuda_temp_22 = ((float*)(csharp2cuda_temp_23));
#line 387 "GraphModule.cs"
    }
#line 387 "GraphModule.cs"
    const float* vector = csharp2cuda_temp_22;
    unsigned long long csharp2cuda_temp_24 = (output)->data_pointer;
#line 388 "GraphModule.cs"
    float* result = ((float*)(csharp2cuda_temp_24));
    unsigned long long csharp2cuda_temp_25 = (output)->scratch_pointer;
#line 389 "GraphModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_25));
#line 391 "GraphModule.cs"
    if (((thread) == (0)))
    {
        int vertex_count = (first)->rows;
        switch (opcode)
#line 394 "GraphModule.cs"
        {
#line 396 "GraphModule.cs"
            case 0:
                if (((vertex_count) <= (1)))
                {
                    float* csharp2cuda_temp_26 = &((output)->scalar_value);
#line 399 "GraphModule.cs"
                    (*(csharp2cuda_temp_26) = 0.0f);
                    break;
#line 398 "GraphModule.cs"
                }
#line 402 "GraphModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
                {
                    int* csharp2cuda_temp_27 = &((output)->valid);
#line 404 "GraphModule.cs"
                    (*(csharp2cuda_temp_27) = 0);
                    break;
#line 403 "GraphModule.cs"
                }
#line 407 "GraphModule.cs"
                {
                    float* laplacian = scratch;
                    float* work = csharp2cuda_pointer_add(laplacian, csharp2cuda_i32_mul(vertex_count, vertex_count));
                    float* eigenvalues = csharp2cuda_pointer_add(work, csharp2cuda_i32_mul(vertex_count, vertex_count));
                    {
#line 411 "GraphModule.cs"
                        int index = 0;
#line 411 "GraphModule.cs"
                        while (true)
#line 411 "GraphModule.cs"
                        {
#line 411 "GraphModule.cs"
                            if (!(((index) < (csharp2cuda_i32_mul(vertex_count, vertex_count)))))
#line 411 "GraphModule.cs"
                                break;
                            float* csharp2cuda_temp_29 = &((laplacian)[index]);
#line 412 "GraphModule.cs"
                            (*(csharp2cuda_temp_29) = 0.0f);
#line 411 "GraphModule.cs"
                            int* csharp2cuda_temp_28 = &(index);
#line 411 "GraphModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
#line 411 "GraphModule.cs"
                        }
#line 411 "GraphModule.cs"
                    }
#line 414 "GraphModule.cs"
                    float largest_weight = 0.0f;
                    {
#line 415 "GraphModule.cs"
                        int index = 0;
#line 415 "GraphModule.cs"
                        while (true)
#line 415 "GraphModule.cs"
                        {
#line 415 "GraphModule.cs"
                            int csharp2cuda_temp_31 = (first)->count;
#line 415 "GraphModule.cs"
                            if (!(((index) < (csharp2cuda_temp_31))))
#line 415 "GraphModule.cs"
                                break;
                            {
                                float csharp2cuda_temp_32 = ((edges)[index]).weight;
#line 417 "GraphModule.cs"
                                float magnitude = fabsf(csharp2cuda_temp_32);
                                bool csharp2cuda_temp_33;
#line 418 "GraphModule.cs"
                                if (!(((magnitude) > (largest_weight))))
#line 418 "GraphModule.cs"
                                {
#line 418 "GraphModule.cs"
                                    csharp2cuda_temp_33 = isnan(magnitude);
#line 418 "GraphModule.cs"
                                }
#line 418 "GraphModule.cs"
                                else
#line 418 "GraphModule.cs"
                                {
#line 418 "GraphModule.cs"
                                    csharp2cuda_temp_33 = true;
#line 418 "GraphModule.cs"
                                }
#line 418 "GraphModule.cs"
                                if (csharp2cuda_temp_33)
#line 418 "GraphModule.cs"
                                {
                                    float* csharp2cuda_temp_34 = &(largest_weight);
#line 419 "GraphModule.cs"
                                    (*(csharp2cuda_temp_34) = magnitude);
#line 418 "GraphModule.cs"
                                }
#line 416 "GraphModule.cs"
                            }
#line 415 "GraphModule.cs"
                            int* csharp2cuda_temp_30 = &(index);
#line 415 "GraphModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 415 "GraphModule.cs"
                        }
#line 415 "GraphModule.cs"
                    }
#line 423 "GraphModule.cs"
                    const int symmetric_scale_limit = 60;
                    float scale = mathblocks_matrix_power_of_two_scale(largest_weight, symmetric_scale_limit);
                    {
#line 425 "GraphModule.cs"
                        int index = 0;
#line 425 "GraphModule.cs"
                        while (true)
#line 425 "GraphModule.cs"
                        {
#line 425 "GraphModule.cs"
                            int csharp2cuda_temp_36 = (first)->count;
#line 425 "GraphModule.cs"
                            if (!(((index) < (csharp2cuda_temp_36))))
#line 425 "GraphModule.cs"
                                break;
                            {
                                int from = ((edges)[index]).from;
                                int to = ((edges)[index]).to;
                                float csharp2cuda_temp_37;
#line 429 "GraphModule.cs"
                                if (((scale) == (1.0f)))
#line 429 "GraphModule.cs"
                                {
#line 429 "GraphModule.cs"
                                    csharp2cuda_temp_37 = ((edges)[index]).weight;
#line 429 "GraphModule.cs"
                                }
#line 429 "GraphModule.cs"
                                else
#line 429 "GraphModule.cs"
                                {
#line 429 "GraphModule.cs"
                                    float csharp2cuda_temp_38 = ((edges)[index]).weight;
#line 429 "GraphModule.cs"
                                    csharp2cuda_temp_37 = __fmul_rn(csharp2cuda_temp_38, scale);
#line 429 "GraphModule.cs"
                                }
#line 429 "GraphModule.cs"
                                float weight = csharp2cuda_temp_37;
                                float* csharp2cuda_temp_39 = &((laplacian)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), from)]);
#line 430 "GraphModule.cs"
                                float csharp2cuda_temp_40 = *(csharp2cuda_temp_39);
#line 430 "GraphModule.cs"
                                (*(csharp2cuda_temp_39) = __fadd_rn(csharp2cuda_temp_40, weight));
                                float* csharp2cuda_temp_41 = &((laplacian)[csharp2cuda_i32_add(csharp2cuda_i32_mul(to, vertex_count), to)]);
#line 431 "GraphModule.cs"
                                float csharp2cuda_temp_42 = *(csharp2cuda_temp_41);
#line 431 "GraphModule.cs"
                                (*(csharp2cuda_temp_41) = __fadd_rn(csharp2cuda_temp_42, weight));
                                float* csharp2cuda_temp_43 = &((laplacian)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), to)]);
#line 432 "GraphModule.cs"
                                float csharp2cuda_temp_44 = *(csharp2cuda_temp_43);
#line 432 "GraphModule.cs"
                                (*(csharp2cuda_temp_43) = __fsub_rn(csharp2cuda_temp_44, weight));
                                float* csharp2cuda_temp_45 = &((laplacian)[csharp2cuda_i32_add(csharp2cuda_i32_mul(to, vertex_count), from)]);
#line 433 "GraphModule.cs"
                                float csharp2cuda_temp_46 = *(csharp2cuda_temp_45);
#line 433 "GraphModule.cs"
                                (*(csharp2cuda_temp_45) = __fsub_rn(csharp2cuda_temp_46, weight));
#line 426 "GraphModule.cs"
                            }
#line 425 "GraphModule.cs"
                            int* csharp2cuda_temp_35 = &(index);
#line 425 "GraphModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
#line 425 "GraphModule.cs"
                        }
#line 425 "GraphModule.cs"
                    }
#line 435 "GraphModule.cs"
                    bool converged = mathblocks_matrix_symmetric_eigenvalues(laplacian, vertex_count, work, eigenvalues, csharp2cuda_pointer_add(eigenvalues, vertex_count));
#line 441 "GraphModule.cs"
                    if ((!(converged)))
                    {
                        mathblocks_nonconvergence_record_graph(opcode);
                        if (((mathblocks_limit_jacobi_policy()) == (1)))
                        {
                            int* csharp2cuda_temp_47 = &((output)->valid);
#line 446 "GraphModule.cs"
                            (*(csharp2cuda_temp_47) = 0);
                            break;
#line 445 "GraphModule.cs"
                        }
#line 442 "GraphModule.cs"
                    }
#line 450 "GraphModule.cs"
                    float* csharp2cuda_temp_48 = &((output)->scalar_value);
#line 450 "GraphModule.cs"
                    float csharp2cuda_temp_49 = (eigenvalues)[1];
#line 450 "GraphModule.cs"
                    float csharp2cuda_temp_50 = __fdiv_rn(csharp2cuda_temp_49, scale);
#line 450 "GraphModule.cs"
                    (*(csharp2cuda_temp_48) = csharp2cuda_temp_50);
                    break;
#line 407 "GraphModule.cs"
                }
#line 453 "GraphModule.cs"
            case 1:
#line 453 "GraphModule.cs"
                {
                    int csharp2cuda_temp_51 = (second)->count;
#line 454 "GraphModule.cs"
                    if (((csharp2cuda_temp_51) != (vertex_count)))
                    {
                        int* csharp2cuda_temp_52 = &((output)->valid);
#line 456 "GraphModule.cs"
                        (*(csharp2cuda_temp_52) = 0);
                        break;
#line 455 "GraphModule.cs"
                    }
#line 459 "GraphModule.cs"
                    {
                        bool all = true;
                        bool none = true;
                        {
#line 462 "GraphModule.cs"
                            int index = 0;
#line 462 "GraphModule.cs"
                            while (true)
#line 462 "GraphModule.cs"
                            {
#line 462 "GraphModule.cs"
                                int csharp2cuda_temp_54 = (second)->count;
#line 462 "GraphModule.cs"
                                if (!(((index) < (csharp2cuda_temp_54))))
#line 462 "GraphModule.cs"
                                    break;
                                {
                                    bool* csharp2cuda_temp_55 = &(all);
#line 464 "GraphModule.cs"
                                    bool csharp2cuda_temp_56;
#line 464 "GraphModule.cs"
                                    if (all)
#line 464 "GraphModule.cs"
                                    {
#line 464 "GraphModule.cs"
                                        int csharp2cuda_temp_57 = (boolean_values)[index];
#line 464 "GraphModule.cs"
                                        csharp2cuda_temp_56 = ((csharp2cuda_temp_57) != (0));
#line 464 "GraphModule.cs"
                                    }
#line 464 "GraphModule.cs"
                                    else
#line 464 "GraphModule.cs"
                                    {
#line 464 "GraphModule.cs"
                                        csharp2cuda_temp_56 = false;
#line 464 "GraphModule.cs"
                                    }
#line 464 "GraphModule.cs"
                                    (*(csharp2cuda_temp_55) = csharp2cuda_temp_56);
                                    bool* csharp2cuda_temp_58 = &(none);
#line 465 "GraphModule.cs"
                                    bool csharp2cuda_temp_59;
#line 465 "GraphModule.cs"
                                    if (none)
#line 465 "GraphModule.cs"
                                    {
#line 465 "GraphModule.cs"
                                        int csharp2cuda_temp_60 = (boolean_values)[index];
#line 465 "GraphModule.cs"
                                        csharp2cuda_temp_59 = ((csharp2cuda_temp_60) == (0));
#line 465 "GraphModule.cs"
                                    }
#line 465 "GraphModule.cs"
                                    else
#line 465 "GraphModule.cs"
                                    {
#line 465 "GraphModule.cs"
                                        csharp2cuda_temp_59 = false;
#line 465 "GraphModule.cs"
                                    }
#line 465 "GraphModule.cs"
                                    (*(csharp2cuda_temp_58) = csharp2cuda_temp_59);
#line 463 "GraphModule.cs"
                                }
#line 462 "GraphModule.cs"
                                int* csharp2cuda_temp_53 = &(index);
#line 462 "GraphModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_53));
#line 462 "GraphModule.cs"
                            }
#line 462 "GraphModule.cs"
                        }
#line 467 "GraphModule.cs"
                        float cut = 0.0f;
                        float left_volume = 0.0f;
                        float right_volume = 0.0f;
                        {
#line 470 "GraphModule.cs"
                            int index = 0;
#line 470 "GraphModule.cs"
                            while (true)
#line 470 "GraphModule.cs"
                            {
#line 470 "GraphModule.cs"
                                int csharp2cuda_temp_62 = (first)->count;
#line 470 "GraphModule.cs"
                                if (!(((index) < (csharp2cuda_temp_62))))
#line 470 "GraphModule.cs"
                                    break;
                                {
                                    float csharp2cuda_temp_63 = ((edges)[index]).weight;
#line 472 "GraphModule.cs"
                                    if (((csharp2cuda_temp_63) < (0.0f)))
                                    {
                                        int* csharp2cuda_temp_64 = &((output)->valid);
#line 474 "GraphModule.cs"
                                        (*(csharp2cuda_temp_64) = 0);
                                        break;
#line 473 "GraphModule.cs"
                                    }
#line 477 "GraphModule.cs"
                                    int csharp2cuda_temp_65 = ((edges)[index]).from;
#line 477 "GraphModule.cs"
                                    int csharp2cuda_temp_66 = (boolean_values)[csharp2cuda_temp_65];
#line 477 "GraphModule.cs"
                                    if (((csharp2cuda_temp_66) != 0))
#line 477 "GraphModule.cs"
                                    {
                                        float* csharp2cuda_temp_67 = &(left_volume);
#line 478 "GraphModule.cs"
                                        float csharp2cuda_temp_68 = *(csharp2cuda_temp_67);
#line 478 "GraphModule.cs"
                                        float csharp2cuda_temp_69 = ((edges)[index]).weight;
#line 478 "GraphModule.cs"
                                        (*(csharp2cuda_temp_67) = __fadd_rn(csharp2cuda_temp_68, csharp2cuda_temp_69));
#line 477 "GraphModule.cs"
                                    }
#line 477 "GraphModule.cs"
                                    else
#line 477 "GraphModule.cs"
                                    {
#line 480 "GraphModule.cs"
                                        float* csharp2cuda_temp_70 = &(right_volume);
#line 480 "GraphModule.cs"
                                        float csharp2cuda_temp_71 = *(csharp2cuda_temp_70);
#line 480 "GraphModule.cs"
                                        float csharp2cuda_temp_72 = ((edges)[index]).weight;
#line 480 "GraphModule.cs"
                                        (*(csharp2cuda_temp_70) = __fadd_rn(csharp2cuda_temp_71, csharp2cuda_temp_72));
#line 477 "GraphModule.cs"
                                    }
#line 481 "GraphModule.cs"
                                    int csharp2cuda_temp_73 = ((edges)[index]).to;
#line 481 "GraphModule.cs"
                                    int csharp2cuda_temp_74 = (boolean_values)[csharp2cuda_temp_73];
#line 481 "GraphModule.cs"
                                    if (((csharp2cuda_temp_74) != 0))
#line 481 "GraphModule.cs"
                                    {
                                        float* csharp2cuda_temp_75 = &(left_volume);
#line 482 "GraphModule.cs"
                                        float csharp2cuda_temp_76 = *(csharp2cuda_temp_75);
#line 482 "GraphModule.cs"
                                        float csharp2cuda_temp_77 = ((edges)[index]).weight;
#line 482 "GraphModule.cs"
                                        (*(csharp2cuda_temp_75) = __fadd_rn(csharp2cuda_temp_76, csharp2cuda_temp_77));
#line 481 "GraphModule.cs"
                                    }
#line 481 "GraphModule.cs"
                                    else
#line 481 "GraphModule.cs"
                                    {
#line 484 "GraphModule.cs"
                                        float* csharp2cuda_temp_78 = &(right_volume);
#line 484 "GraphModule.cs"
                                        float csharp2cuda_temp_79 = *(csharp2cuda_temp_78);
#line 484 "GraphModule.cs"
                                        float csharp2cuda_temp_80 = ((edges)[index]).weight;
#line 484 "GraphModule.cs"
                                        (*(csharp2cuda_temp_78) = __fadd_rn(csharp2cuda_temp_79, csharp2cuda_temp_80));
#line 481 "GraphModule.cs"
                                    }
#line 485 "GraphModule.cs"
                                    int csharp2cuda_temp_81 = ((edges)[index]).from;
#line 485 "GraphModule.cs"
                                    int csharp2cuda_temp_82 = (boolean_values)[csharp2cuda_temp_81];
#line 485 "GraphModule.cs"
                                    int csharp2cuda_temp_83 = ((edges)[index]).to;
#line 485 "GraphModule.cs"
                                    int csharp2cuda_temp_84 = (boolean_values)[csharp2cuda_temp_83];
#line 485 "GraphModule.cs"
                                    if (((csharp2cuda_temp_82) != (csharp2cuda_temp_84)))
#line 485 "GraphModule.cs"
                                    {
                                        float* csharp2cuda_temp_85 = &(cut);
#line 486 "GraphModule.cs"
                                        float csharp2cuda_temp_86 = *(csharp2cuda_temp_85);
#line 486 "GraphModule.cs"
                                        float csharp2cuda_temp_87 = ((edges)[index]).weight;
#line 486 "GraphModule.cs"
                                        (*(csharp2cuda_temp_85) = __fadd_rn(csharp2cuda_temp_86, csharp2cuda_temp_87));
#line 485 "GraphModule.cs"
                                    }
#line 471 "GraphModule.cs"
                                }
#line 470 "GraphModule.cs"
                                int* csharp2cuda_temp_61 = &(index);
#line 470 "GraphModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_61));
#line 470 "GraphModule.cs"
                            }
#line 470 "GraphModule.cs"
                        }
#line 488 "GraphModule.cs"
                        bool csharp2cuda_temp_88;
#line 488 "GraphModule.cs"
                        if (!(all))
#line 488 "GraphModule.cs"
                        {
#line 488 "GraphModule.cs"
                            csharp2cuda_temp_88 = none;
#line 488 "GraphModule.cs"
                        }
#line 488 "GraphModule.cs"
                        else
#line 488 "GraphModule.cs"
                        {
#line 488 "GraphModule.cs"
                            csharp2cuda_temp_88 = true;
#line 488 "GraphModule.cs"
                        }
#line 488 "GraphModule.cs"
                        if (csharp2cuda_temp_88)
#line 488 "GraphModule.cs"
                        {
                            int* csharp2cuda_temp_89 = &((output)->valid);
#line 489 "GraphModule.cs"
                            (*(csharp2cuda_temp_89) = 0);
#line 488 "GraphModule.cs"
                        }
#line 488 "GraphModule.cs"
                        else
#line 488 "GraphModule.cs"
                        {
#line 491 "GraphModule.cs"
                            float* csharp2cuda_temp_90 = &((output)->scalar_value);
                            float csharp2cuda_temp_91;
#line 492 "GraphModule.cs"
                            if (((left_volume) < (right_volume)))
#line 492 "GraphModule.cs"
                            {
#line 492 "GraphModule.cs"
                                csharp2cuda_temp_91 = left_volume;
#line 492 "GraphModule.cs"
                            }
#line 492 "GraphModule.cs"
                            else
#line 492 "GraphModule.cs"
                            {
#line 492 "GraphModule.cs"
                                csharp2cuda_temp_91 = right_volume;
#line 492 "GraphModule.cs"
                            }
#line 491 "GraphModule.cs"
                            float csharp2cuda_temp_92 = __fdiv_rn(cut, csharp2cuda_temp_91);
#line 491 "GraphModule.cs"
                            (*(csharp2cuda_temp_90) = csharp2cuda_temp_92);
#line 488 "GraphModule.cs"
                        }
#line 493 "GraphModule.cs"
                        break;
#line 459 "GraphModule.cs"
                    }
#line 453 "GraphModule.cs"
                }
#line 495 "GraphModule.cs"
            case 2:
#line 495 "GraphModule.cs"
            case 7:
#line 495 "GraphModule.cs"
                {
#line 498 "GraphModule.cs"
                    bool csharp2cuda_temp_93;
#line 498 "GraphModule.cs"
                    if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 498 "GraphModule.cs"
                    {
#line 498 "GraphModule.cs"
                        csharp2cuda_temp_93 = ((vertex_count) > (0));
#line 498 "GraphModule.cs"
                    }
#line 498 "GraphModule.cs"
                    else
#line 498 "GraphModule.cs"
                    {
#line 498 "GraphModule.cs"
                        csharp2cuda_temp_93 = false;
#line 498 "GraphModule.cs"
                    }
#line 498 "GraphModule.cs"
                    if (csharp2cuda_temp_93)
                    {
                        int* csharp2cuda_temp_94 = &((output)->valid);
#line 500 "GraphModule.cs"
                        (*(csharp2cuda_temp_94) = 0);
                        break;
#line 499 "GraphModule.cs"
                    }
#line 503 "GraphModule.cs"
                    {
                        int* visited = ((int*)(scratch));
                        int* queue = csharp2cuda_pointer_add(visited, vertex_count);
#line 508 "GraphModule.cs"
                        int csharp2cuda_temp_95 = (first)->count;
#line 506 "GraphModule.cs"
                        int components = mathblocks_graph_component_count(edges, csharp2cuda_temp_95, vertex_count, visited, queue);
#line 512 "GraphModule.cs"
                        if (((opcode) == (2)))
#line 512 "GraphModule.cs"
                        {
                            float* csharp2cuda_temp_96 = &((output)->scalar_value);
#line 513 "GraphModule.cs"
                            (*(csharp2cuda_temp_96) = ((float)(components)));
#line 512 "GraphModule.cs"
                        }
#line 512 "GraphModule.cs"
                        else
#line 512 "GraphModule.cs"
                        {
#line 515 "GraphModule.cs"
                            int* csharp2cuda_temp_97 = &((output)->boolean_value);
#line 515 "GraphModule.cs"
                            int csharp2cuda_temp_98;
#line 515 "GraphModule.cs"
                            if (((components) == (1)))
#line 515 "GraphModule.cs"
                            {
#line 515 "GraphModule.cs"
                                csharp2cuda_temp_98 = 1;
#line 515 "GraphModule.cs"
                            }
#line 515 "GraphModule.cs"
                            else
#line 515 "GraphModule.cs"
                            {
#line 515 "GraphModule.cs"
                                csharp2cuda_temp_98 = 0;
#line 515 "GraphModule.cs"
                            }
#line 515 "GraphModule.cs"
                            (*(csharp2cuda_temp_97) = csharp2cuda_temp_98);
#line 512 "GraphModule.cs"
                        }
#line 516 "GraphModule.cs"
                        break;
#line 503 "GraphModule.cs"
                    }
#line 495 "GraphModule.cs"
                }
#line 518 "GraphModule.cs"
            case 3:
#line 518 "GraphModule.cs"
            case 15:
#line 518 "GraphModule.cs"
                {
#line 520 "GraphModule.cs"
                    bool csharp2cuda_temp_99 = mathblocks_sequence_set_vector_shape(output, vertex_count);
#line 520 "GraphModule.cs"
                    if ((!(csharp2cuda_temp_99)))
#line 520 "GraphModule.cs"
                    {
                        break;
#line 520 "GraphModule.cs"
                    }
#line 522 "GraphModule.cs"
                    {
#line 522 "GraphModule.cs"
                        int index = 0;
#line 522 "GraphModule.cs"
                        while (true)
#line 522 "GraphModule.cs"
                        {
#line 522 "GraphModule.cs"
                            if (!(((index) < (vertex_count))))
#line 522 "GraphModule.cs"
                                break;
                            float* csharp2cuda_temp_101 = &((result)[index]);
#line 523 "GraphModule.cs"
                            (*(csharp2cuda_temp_101) = 0.0f);
#line 522 "GraphModule.cs"
                            int* csharp2cuda_temp_100 = &(index);
#line 522 "GraphModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_100));
#line 522 "GraphModule.cs"
                        }
#line 522 "GraphModule.cs"
                    }
#line 524 "GraphModule.cs"
                    {
#line 524 "GraphModule.cs"
                        int index = 0;
#line 524 "GraphModule.cs"
                        while (true)
#line 524 "GraphModule.cs"
                        {
#line 524 "GraphModule.cs"
                            int csharp2cuda_temp_103 = (first)->count;
#line 524 "GraphModule.cs"
                            if (!(((index) < (csharp2cuda_temp_103))))
#line 524 "GraphModule.cs"
                                break;
                            {
                                float csharp2cuda_temp_104;
#line 526 "GraphModule.cs"
                                if (((opcode) == (3)))
#line 526 "GraphModule.cs"
                                {
#line 526 "GraphModule.cs"
                                    csharp2cuda_temp_104 = 1.0f;
#line 526 "GraphModule.cs"
                                }
#line 526 "GraphModule.cs"
                                else
#line 526 "GraphModule.cs"
                                {
#line 526 "GraphModule.cs"
                                    csharp2cuda_temp_104 = ((edges)[index]).weight;
#line 526 "GraphModule.cs"
                                }
#line 526 "GraphModule.cs"
                                float amount = csharp2cuda_temp_104;
                                int csharp2cuda_temp_105 = ((edges)[index]).from;
#line 527 "GraphModule.cs"
                                float* csharp2cuda_temp_106 = &((result)[csharp2cuda_temp_105]);
#line 527 "GraphModule.cs"
                                float csharp2cuda_temp_107 = *(csharp2cuda_temp_106);
#line 527 "GraphModule.cs"
                                (*(csharp2cuda_temp_106) = __fadd_rn(csharp2cuda_temp_107, amount));
                                int csharp2cuda_temp_108 = ((edges)[index]).to;
#line 528 "GraphModule.cs"
                                float* csharp2cuda_temp_109 = &((result)[csharp2cuda_temp_108]);
#line 528 "GraphModule.cs"
                                float csharp2cuda_temp_110 = *(csharp2cuda_temp_109);
#line 528 "GraphModule.cs"
                                (*(csharp2cuda_temp_109) = __fadd_rn(csharp2cuda_temp_110, amount));
#line 525 "GraphModule.cs"
                            }
#line 524 "GraphModule.cs"
                            int* csharp2cuda_temp_102 = &(index);
#line 524 "GraphModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_102));
#line 524 "GraphModule.cs"
                        }
#line 524 "GraphModule.cs"
                    }
#line 530 "GraphModule.cs"
                    break;
#line 518 "GraphModule.cs"
                }
#line 531 "GraphModule.cs"
            case 4:
#line 531 "GraphModule.cs"
                {
                    int csharp2cuda_temp_111 = (first)->rows;
#line 532 "GraphModule.cs"
                    int csharp2cuda_temp_112 = (first)->columns;
#line 532 "GraphModule.cs"
                    if (((csharp2cuda_temp_111) != (csharp2cuda_temp_112)))
                    {
                        int* csharp2cuda_temp_113 = &((output)->valid);
#line 534 "GraphModule.cs"
                        (*(csharp2cuda_temp_113) = 0);
                        break;
#line 533 "GraphModule.cs"
                    }
#line 537 "GraphModule.cs"
                    {
#line 539 "GraphModule.cs"
                        unsigned long long csharp2cuda_temp_114 = (output)->data_pointer;
#line 538 "GraphModule.cs"
                        MathBlockGraphKernelEdge* graph = ((MathBlockGraphKernelEdge*)(csharp2cuda_temp_114));
#line 540 "GraphModule.cs"
                        int edge_count = 0;
                        {
#line 541 "GraphModule.cs"
                            int row = 0;
#line 541 "GraphModule.cs"
                            while (true)
#line 541 "GraphModule.cs"
                            {
#line 541 "GraphModule.cs"
                                int csharp2cuda_temp_116 = (first)->rows;
#line 541 "GraphModule.cs"
                                if (!(((row) < (csharp2cuda_temp_116))))
#line 541 "GraphModule.cs"
                                    break;
                                {
#line 542 "GraphModule.cs"
                                    int column = 0;
#line 542 "GraphModule.cs"
                                    while (true)
#line 542 "GraphModule.cs"
                                    {
#line 542 "GraphModule.cs"
                                        int csharp2cuda_temp_118 = (first)->columns;
#line 542 "GraphModule.cs"
                                        if (!(((column) < (csharp2cuda_temp_118))))
#line 542 "GraphModule.cs"
                                            break;
                                        bool csharp2cuda_temp_119;
#line 543 "GraphModule.cs"
                                        if (((row) != (column)))
#line 543 "GraphModule.cs"
                                        {
#line 543 "GraphModule.cs"
                                            int csharp2cuda_temp_120 = (first)->columns;
#line 543 "GraphModule.cs"
                                            float csharp2cuda_temp_121 = (matrix)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_120), column)];
#line 543 "GraphModule.cs"
                                            csharp2cuda_temp_119 = ((csharp2cuda_temp_121) != (0.0f));
#line 543 "GraphModule.cs"
                                        }
#line 543 "GraphModule.cs"
                                        else
#line 543 "GraphModule.cs"
                                        {
#line 543 "GraphModule.cs"
                                            csharp2cuda_temp_119 = false;
#line 543 "GraphModule.cs"
                                        }
#line 543 "GraphModule.cs"
                                        if (csharp2cuda_temp_119)
                                        {
                                            bool csharp2cuda_temp_122 = mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(edge_count)), ((long long)(1))));
#line 545 "GraphModule.cs"
                                            if ((!(csharp2cuda_temp_122)))
                                            {
                                                int* csharp2cuda_temp_123 = &((output)->count);
#line 547 "GraphModule.cs"
                                                int csharp2cuda_temp_124 = (output)->capacity;
#line 547 "GraphModule.cs"
                                                int csharp2cuda_temp_125;
#line 547 "GraphModule.cs"
                                                if (((csharp2cuda_temp_124) == (2147483647)))
#line 547 "GraphModule.cs"
                                                {
#line 547 "GraphModule.cs"
                                                    csharp2cuda_temp_125 = csharp2cuda_i32_neg(1);
#line 547 "GraphModule.cs"
                                                }
#line 547 "GraphModule.cs"
                                                else
#line 547 "GraphModule.cs"
                                                {
#line 549 "GraphModule.cs"
                                                    int csharp2cuda_temp_126 = (output)->capacity;
#line 547 "GraphModule.cs"
                                                    csharp2cuda_temp_125 = csharp2cuda_i32_add(csharp2cuda_temp_126, 1);
#line 547 "GraphModule.cs"
                                                }
#line 547 "GraphModule.cs"
                                                (*(csharp2cuda_temp_123) = csharp2cuda_temp_125);
#line 550 "GraphModule.cs"
                                                int* csharp2cuda_temp_127 = &((output)->valid);
#line 550 "GraphModule.cs"
                                                (*(csharp2cuda_temp_127) = 0);
                                                break;
#line 546 "GraphModule.cs"
                                            }
#line 553 "GraphModule.cs"
                                            int* csharp2cuda_temp_128 = &(((graph)[edge_count]).from);
#line 553 "GraphModule.cs"
                                            (*(csharp2cuda_temp_128) = row);
                                            int* csharp2cuda_temp_129 = &(((graph)[edge_count]).to);
#line 554 "GraphModule.cs"
                                            (*(csharp2cuda_temp_129) = column);
                                            float* csharp2cuda_temp_130 = &(((graph)[edge_count]).weight);
#line 555 "GraphModule.cs"
                                            int csharp2cuda_temp_131 = (first)->columns;
#line 555 "GraphModule.cs"
                                            float csharp2cuda_temp_132 = (matrix)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_131), column)];
#line 555 "GraphModule.cs"
                                            (*(csharp2cuda_temp_130) = csharp2cuda_temp_132);
                                            int* csharp2cuda_temp_133 = &(edge_count);
#line 556 "GraphModule.cs"
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_133));
#line 544 "GraphModule.cs"
                                        }
#line 542 "GraphModule.cs"
                                        int* csharp2cuda_temp_117 = &(column);
#line 542 "GraphModule.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_117));
#line 542 "GraphModule.cs"
                                    }
#line 542 "GraphModule.cs"
                                }
#line 541 "GraphModule.cs"
                                int* csharp2cuda_temp_115 = &(row);
#line 541 "GraphModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_115));
#line 541 "GraphModule.cs"
                            }
#line 541 "GraphModule.cs"
                        }
#line 558 "GraphModule.cs"
                        int* csharp2cuda_temp_134 = &((output)->rows);
#line 558 "GraphModule.cs"
                        int csharp2cuda_temp_135 = (first)->rows;
#line 558 "GraphModule.cs"
                        (*(csharp2cuda_temp_134) = csharp2cuda_temp_135);
                        if ((output)->valid)
#line 559 "GraphModule.cs"
                        {
                            int* csharp2cuda_temp_136 = &((output)->count);
#line 560 "GraphModule.cs"
                            (*(csharp2cuda_temp_136) = edge_count);
#line 559 "GraphModule.cs"
                        }
#line 561 "GraphModule.cs"
                        break;
#line 537 "GraphModule.cs"
                    }
#line 531 "GraphModule.cs"
                }
#line 563 "GraphModule.cs"
            case 5:
#line 563 "GraphModule.cs"
                {
                    bool csharp2cuda_temp_137 = mathblocks_sequence_set_vector_shape(output, vertex_count);
#line 564 "GraphModule.cs"
                    if ((!(csharp2cuda_temp_137)))
#line 564 "GraphModule.cs"
                    {
                        break;
#line 564 "GraphModule.cs"
                    }
#line 566 "GraphModule.cs"
                    if (((vertex_count) <= (0)))
                    {
                        int* csharp2cuda_temp_138 = &((output)->valid);
#line 568 "GraphModule.cs"
                        (*(csharp2cuda_temp_138) = 0);
                        break;
#line 567 "GraphModule.cs"
                    }
#line 572 "GraphModule.cs"
                    if (((vertex_count) == (1)))
                    {
                        float* csharp2cuda_temp_139 = &((result)[0]);
#line 574 "GraphModule.cs"
                        (*(csharp2cuda_temp_139) = 0.0f);
                        break;
#line 573 "GraphModule.cs"
                    }
#line 577 "GraphModule.cs"
                    if (((((void*)(scratch))) == (((void*)(nullptr)))))
                    {
                        int* csharp2cuda_temp_140 = &((output)->valid);
#line 579 "GraphModule.cs"
                        (*(csharp2cuda_temp_140) = 0);
                        break;
#line 578 "GraphModule.cs"
                    }
#line 582 "GraphModule.cs"
                    float* csharp2cuda_temp_141 = &((result)[0]);
#line 582 "GraphModule.cs"
                    (*(csharp2cuda_temp_141) = 0.0f);
                    {
                        int size = csharp2cuda_i32_sub(vertex_count, 1);
                        float* reduced_matrix = scratch;
                        float* right = csharp2cuda_pointer_add(reduced_matrix, csharp2cuda_i32_mul(size, size));
                        float* augmented = csharp2cuda_pointer_add(right, size);
                        {
#line 588 "GraphModule.cs"
                            int index = 0;
#line 588 "GraphModule.cs"
                            while (true)
#line 588 "GraphModule.cs"
                            {
#line 588 "GraphModule.cs"
                                if (!(((index) < (csharp2cuda_i32_mul(size, size)))))
#line 588 "GraphModule.cs"
                                    break;
                                float* csharp2cuda_temp_143 = &((reduced_matrix)[index]);
#line 589 "GraphModule.cs"
                                (*(csharp2cuda_temp_143) = 0.0f);
#line 588 "GraphModule.cs"
                                int* csharp2cuda_temp_142 = &(index);
#line 588 "GraphModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_142));
#line 588 "GraphModule.cs"
                            }
#line 588 "GraphModule.cs"
                        }
#line 590 "GraphModule.cs"
                        {
#line 590 "GraphModule.cs"
                            int index = 0;
#line 590 "GraphModule.cs"
                            while (true)
#line 590 "GraphModule.cs"
                            {
#line 590 "GraphModule.cs"
                                if (!(((index) < (size))))
#line 590 "GraphModule.cs"
                                    break;
                                float* csharp2cuda_temp_145 = &((right)[index]);
#line 591 "GraphModule.cs"
                                (*(csharp2cuda_temp_145) = 0.0f);
#line 590 "GraphModule.cs"
                                int* csharp2cuda_temp_144 = &(index);
#line 590 "GraphModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_144));
#line 590 "GraphModule.cs"
                            }
#line 590 "GraphModule.cs"
                        }
#line 592 "GraphModule.cs"
                        {
#line 592 "GraphModule.cs"
                            int index = 0;
#line 592 "GraphModule.cs"
                            while (true)
#line 592 "GraphModule.cs"
                            {
#line 592 "GraphModule.cs"
                                int csharp2cuda_temp_147 = (first)->count;
#line 592 "GraphModule.cs"
                                if (!(((index) < (csharp2cuda_temp_147))))
#line 592 "GraphModule.cs"
                                    break;
                                {
                                    int from = ((edges)[index]).from;
                                    int to = ((edges)[index]).to;
                                    if (((from) != (0)))
                                    {
                                        float* csharp2cuda_temp_148 = &((reduced_matrix)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(from, 1), size), from), 1)]);
#line 598 "GraphModule.cs"
                                        float csharp2cuda_temp_149 = *(csharp2cuda_temp_148);
#line 598 "GraphModule.cs"
                                        (*(csharp2cuda_temp_148) = __fadd_rn(csharp2cuda_temp_149, 1.0f));
                                        float* csharp2cuda_temp_150 = &((right)[csharp2cuda_i32_sub(from, 1)]);
#line 599 "GraphModule.cs"
                                        float csharp2cuda_temp_151 = *(csharp2cuda_temp_150);
#line 599 "GraphModule.cs"
                                        float csharp2cuda_temp_152 = ((edges)[index]).weight;
#line 599 "GraphModule.cs"
                                        (*(csharp2cuda_temp_150) = __fsub_rn(csharp2cuda_temp_151, csharp2cuda_temp_152));
#line 597 "GraphModule.cs"
                                    }
#line 601 "GraphModule.cs"
                                    if (((to) != (0)))
                                    {
                                        float* csharp2cuda_temp_153 = &((reduced_matrix)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(to, 1), size), to), 1)]);
#line 603 "GraphModule.cs"
                                        float csharp2cuda_temp_154 = *(csharp2cuda_temp_153);
#line 603 "GraphModule.cs"
                                        (*(csharp2cuda_temp_153) = __fadd_rn(csharp2cuda_temp_154, 1.0f));
                                        float* csharp2cuda_temp_155 = &((right)[csharp2cuda_i32_sub(to, 1)]);
#line 604 "GraphModule.cs"
                                        float csharp2cuda_temp_156 = *(csharp2cuda_temp_155);
#line 604 "GraphModule.cs"
                                        float csharp2cuda_temp_157 = ((edges)[index]).weight;
#line 604 "GraphModule.cs"
                                        (*(csharp2cuda_temp_155) = __fadd_rn(csharp2cuda_temp_156, csharp2cuda_temp_157));
#line 602 "GraphModule.cs"
                                    }
#line 606 "GraphModule.cs"
                                    bool csharp2cuda_temp_158;
#line 606 "GraphModule.cs"
                                    if (((from) != (0)))
#line 606 "GraphModule.cs"
                                    {
#line 606 "GraphModule.cs"
                                        csharp2cuda_temp_158 = ((to) != (0));
#line 606 "GraphModule.cs"
                                    }
#line 606 "GraphModule.cs"
                                    else
#line 606 "GraphModule.cs"
                                    {
#line 606 "GraphModule.cs"
                                        csharp2cuda_temp_158 = false;
#line 606 "GraphModule.cs"
                                    }
#line 606 "GraphModule.cs"
                                    if (csharp2cuda_temp_158)
                                    {
                                        float* csharp2cuda_temp_159 = &((reduced_matrix)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(from, 1), size), to), 1)]);
#line 608 "GraphModule.cs"
                                        float csharp2cuda_temp_160 = *(csharp2cuda_temp_159);
#line 608 "GraphModule.cs"
                                        (*(csharp2cuda_temp_159) = __fsub_rn(csharp2cuda_temp_160, 1.0f));
                                        float* csharp2cuda_temp_161 = &((reduced_matrix)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(to, 1), size), from), 1)]);
#line 609 "GraphModule.cs"
                                        float csharp2cuda_temp_162 = *(csharp2cuda_temp_161);
#line 609 "GraphModule.cs"
                                        (*(csharp2cuda_temp_161) = __fsub_rn(csharp2cuda_temp_162, 1.0f));
#line 607 "GraphModule.cs"
                                    }
#line 593 "GraphModule.cs"
                                }
#line 592 "GraphModule.cs"
                                int* csharp2cuda_temp_146 = &(index);
#line 592 "GraphModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_146));
#line 592 "GraphModule.cs"
                            }
#line 592 "GraphModule.cs"
                        }
#line 612 "GraphModule.cs"
                        bool csharp2cuda_temp_163 = mathblocks_matrix_try_solve(reduced_matrix, right, size, augmented, csharp2cuda_pointer_add(result, 1));
#line 612 "GraphModule.cs"
                        if ((!(csharp2cuda_temp_163)))
#line 618 "GraphModule.cs"
                        {
                            int* csharp2cuda_temp_164 = &((output)->valid);
#line 619 "GraphModule.cs"
                            (*(csharp2cuda_temp_164) = 0);
#line 618 "GraphModule.cs"
                        }
#line 621 "GraphModule.cs"
                        break;
#line 583 "GraphModule.cs"
                    }
#line 563 "GraphModule.cs"
                }
#line 623 "GraphModule.cs"
            case 6:
#line 623 "GraphModule.cs"
                {
#line 625 "GraphModule.cs"
                    int csharp2cuda_temp_165 = (second)->count;
#line 625 "GraphModule.cs"
                    if (((csharp2cuda_temp_165) != (vertex_count)))
                    {
                        int* csharp2cuda_temp_166 = &((output)->valid);
#line 627 "GraphModule.cs"
                        (*(csharp2cuda_temp_166) = 0);
                        break;
#line 626 "GraphModule.cs"
                    }
#line 630 "GraphModule.cs"
                    {
                        float largest = 0.0f;
                        {
#line 632 "GraphModule.cs"
                            int index = 0;
#line 632 "GraphModule.cs"
                            while (true)
#line 632 "GraphModule.cs"
                            {
#line 632 "GraphModule.cs"
                                int csharp2cuda_temp_168 = (first)->count;
#line 632 "GraphModule.cs"
                                if (!(((index) < (csharp2cuda_temp_168))))
#line 632 "GraphModule.cs"
                                    break;
                                {
                                    int csharp2cuda_temp_169 = ((edges)[index]).to;
#line 634 "GraphModule.cs"
                                    float csharp2cuda_temp_170 = (vector)[csharp2cuda_temp_169];
                                    int csharp2cuda_temp_171 = ((edges)[index]).from;
#line 635 "GraphModule.cs"
                                    float csharp2cuda_temp_172 = (vector)[csharp2cuda_temp_171];
                                    float csharp2cuda_temp_173 = ((edges)[index]).weight;
#line 634 "GraphModule.cs"
                                    float magnitude = fabsf(__fsub_rn(__fsub_rn(csharp2cuda_temp_170, csharp2cuda_temp_172), csharp2cuda_temp_173));
#line 637 "GraphModule.cs"
                                    bool csharp2cuda_temp_174;
#line 637 "GraphModule.cs"
                                    if (!(((magnitude) > (largest))))
#line 637 "GraphModule.cs"
                                    {
#line 637 "GraphModule.cs"
                                        csharp2cuda_temp_174 = isnan(magnitude);
#line 637 "GraphModule.cs"
                                    }
#line 637 "GraphModule.cs"
                                    else
#line 637 "GraphModule.cs"
                                    {
#line 637 "GraphModule.cs"
                                        csharp2cuda_temp_174 = true;
#line 637 "GraphModule.cs"
                                    }
#line 637 "GraphModule.cs"
                                    if (csharp2cuda_temp_174)
#line 637 "GraphModule.cs"
                                    {
                                        float* csharp2cuda_temp_175 = &(largest);
#line 638 "GraphModule.cs"
                                        (*(csharp2cuda_temp_175) = magnitude);
#line 637 "GraphModule.cs"
                                    }
#line 633 "GraphModule.cs"
                                }
#line 632 "GraphModule.cs"
                                int* csharp2cuda_temp_167 = &(index);
#line 632 "GraphModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_167));
#line 632 "GraphModule.cs"
                            }
#line 632 "GraphModule.cs"
                        }
#line 640 "GraphModule.cs"
                        float scale = mathblocks_square_scale(largest, 16);
                        float sum_squares = 0.0f;
                        {
#line 642 "GraphModule.cs"
                            int index = 0;
#line 642 "GraphModule.cs"
                            while (true)
#line 642 "GraphModule.cs"
                            {
#line 642 "GraphModule.cs"
                                int csharp2cuda_temp_177 = (first)->count;
#line 642 "GraphModule.cs"
                                if (!(((index) < (csharp2cuda_temp_177))))
#line 642 "GraphModule.cs"
                                    break;
                                {
                                    int csharp2cuda_temp_178 = ((edges)[index]).to;
#line 644 "GraphModule.cs"
                                    float csharp2cuda_temp_179 = (vector)[csharp2cuda_temp_178];
                                    int csharp2cuda_temp_180 = ((edges)[index]).from;
#line 645 "GraphModule.cs"
                                    float csharp2cuda_temp_181 = (vector)[csharp2cuda_temp_180];
                                    float csharp2cuda_temp_182 = ((edges)[index]).weight;
#line 644 "GraphModule.cs"
                                    float residual = __fmul_rn(__fsub_rn(__fsub_rn(csharp2cuda_temp_179, csharp2cuda_temp_181), csharp2cuda_temp_182), scale);
#line 647 "GraphModule.cs"
                                    float* csharp2cuda_temp_183 = &(sum_squares);
#line 647 "GraphModule.cs"
                                    float csharp2cuda_temp_184 = *(csharp2cuda_temp_183);
#line 647 "GraphModule.cs"
                                    (*(csharp2cuda_temp_183) = __fadd_rn(csharp2cuda_temp_184, __fmul_rn(residual, residual)));
#line 643 "GraphModule.cs"
                                }
#line 642 "GraphModule.cs"
                                int* csharp2cuda_temp_176 = &(index);
#line 642 "GraphModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_176));
#line 642 "GraphModule.cs"
                            }
#line 642 "GraphModule.cs"
                        }
#line 649 "GraphModule.cs"
                        float* csharp2cuda_temp_185 = &((output)->scalar_value);
#line 649 "GraphModule.cs"
                        float csharp2cuda_temp_186 = __fdiv_rn(mathblocks_square_root(sum_squares), scale);
#line 649 "GraphModule.cs"
                        (*(csharp2cuda_temp_185) = csharp2cuda_temp_186);
                        break;
#line 630 "GraphModule.cs"
                    }
#line 623 "GraphModule.cs"
                }
#line 652 "GraphModule.cs"
            case 8:
#line 652 "GraphModule.cs"
                {
                    bool csharp2cuda_temp_187;
#line 653 "GraphModule.cs"
                    if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 653 "GraphModule.cs"
                    {
#line 653 "GraphModule.cs"
                        csharp2cuda_temp_187 = ((vertex_count) > (0));
#line 653 "GraphModule.cs"
                    }
#line 653 "GraphModule.cs"
                    else
#line 653 "GraphModule.cs"
                    {
#line 653 "GraphModule.cs"
                        csharp2cuda_temp_187 = false;
#line 653 "GraphModule.cs"
                    }
#line 653 "GraphModule.cs"
                    if (csharp2cuda_temp_187)
                    {
                        int* csharp2cuda_temp_188 = &((output)->valid);
#line 655 "GraphModule.cs"
                        (*(csharp2cuda_temp_188) = 0);
                        break;
#line 654 "GraphModule.cs"
                    }
#line 658 "GraphModule.cs"
                    {
                        MathBlockGraphKernelEdge* work = ((MathBlockGraphKernelEdge*)(scratch));
                        {
#line 660 "GraphModule.cs"
                            int index = 0;
#line 660 "GraphModule.cs"
                            while (true)
#line 660 "GraphModule.cs"
                            {
#line 660 "GraphModule.cs"
                                int csharp2cuda_temp_190 = (first)->count;
#line 660 "GraphModule.cs"
                                if (!(((index) < (csharp2cuda_temp_190))))
#line 660 "GraphModule.cs"
                                    break;
                                MathBlockGraphKernelEdge* csharp2cuda_temp_191 = &((work)[index]);
#line 661 "GraphModule.cs"
                                MathBlockGraphKernelEdge csharp2cuda_temp_192 = (edges)[index];
#line 661 "GraphModule.cs"
                                (*(csharp2cuda_temp_191) = csharp2cuda_temp_192);
#line 660 "GraphModule.cs"
                                int* csharp2cuda_temp_189 = &(index);
#line 660 "GraphModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_189));
#line 660 "GraphModule.cs"
                            }
#line 660 "GraphModule.cs"
                        }
#line 662 "GraphModule.cs"
                        int csharp2cuda_temp_193 = (first)->count;
#line 662 "GraphModule.cs"
                        int csharp2cuda_temp_194 = (first)->count;
#line 662 "GraphModule.cs"
                        mathblocks_graph_sort_edges(work, csharp2cuda_pointer_add(work, csharp2cuda_temp_193), csharp2cuda_temp_194);
                        int csharp2cuda_temp_195 = (first)->count;
#line 663 "GraphModule.cs"
                        int* parent = ((int*)(csharp2cuda_pointer_add(work, csharp2cuda_i32_mul(2, csharp2cuda_temp_195))));
                        unsigned char* rank = ((unsigned char*)(csharp2cuda_pointer_add(parent, vertex_count)));
                        {
#line 665 "GraphModule.cs"
                            int index = 0;
#line 665 "GraphModule.cs"
                            while (true)
#line 665 "GraphModule.cs"
                            {
#line 665 "GraphModule.cs"
                                if (!(((index) < (vertex_count))))
#line 665 "GraphModule.cs"
                                    break;
                                {
                                    int* csharp2cuda_temp_197 = &((parent)[index]);
#line 667 "GraphModule.cs"
                                    (*(csharp2cuda_temp_197) = index);
                                    unsigned char* csharp2cuda_temp_198 = &((rank)[index]);
#line 668 "GraphModule.cs"
                                    (*(csharp2cuda_temp_198) = ((unsigned char)(0)));
#line 666 "GraphModule.cs"
                                }
#line 665 "GraphModule.cs"
                                int* csharp2cuda_temp_196 = &(index);
#line 665 "GraphModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_196));
#line 665 "GraphModule.cs"
                            }
#line 665 "GraphModule.cs"
                        }
#line 671 "GraphModule.cs"
                        unsigned long long csharp2cuda_temp_199 = (output)->data_pointer;
#line 670 "GraphModule.cs"
                        MathBlockGraphKernelEdge* selected = ((MathBlockGraphKernelEdge*)(csharp2cuda_temp_199));
#line 672 "GraphModule.cs"
                        int selected_count = 0;
                        {
#line 673 "GraphModule.cs"
                            int index = 0;
#line 673 "GraphModule.cs"
                            while (true)
#line 673 "GraphModule.cs"
                            {
#line 673 "GraphModule.cs"
                                int csharp2cuda_temp_201 = (first)->count;
#line 673 "GraphModule.cs"
                                if (!(((index) < (csharp2cuda_temp_201))))
#line 673 "GraphModule.cs"
                                    break;
                                {
                                    int csharp2cuda_temp_202 = ((work)[index]).from;
#line 675 "GraphModule.cs"
                                    int left = mathblocks_graph_find(parent, csharp2cuda_temp_202);
                                    int csharp2cuda_temp_203 = ((work)[index]).to;
#line 676 "GraphModule.cs"
                                    int right = mathblocks_graph_find(parent, csharp2cuda_temp_203);
                                    if (((left) == (right)))
#line 677 "GraphModule.cs"
                                    {
                                        goto csharp2cuda_for_continue_16;
#line 677 "GraphModule.cs"
                                    }
#line 679 "GraphModule.cs"
                                    unsigned char csharp2cuda_temp_204 = (rank)[left];
#line 679 "GraphModule.cs"
                                    unsigned char csharp2cuda_temp_205 = (rank)[right];
#line 679 "GraphModule.cs"
                                    if (((((int)(csharp2cuda_temp_204))) < (((int)(csharp2cuda_temp_205)))))
#line 679 "GraphModule.cs"
                                    {
                                        int* csharp2cuda_temp_206 = &((parent)[left]);
#line 680 "GraphModule.cs"
                                        (*(csharp2cuda_temp_206) = right);
#line 679 "GraphModule.cs"
                                    }
#line 679 "GraphModule.cs"
                                    else
#line 679 "GraphModule.cs"
                                    {
#line 681 "GraphModule.cs"
                                        unsigned char csharp2cuda_temp_207 = (rank)[left];
#line 681 "GraphModule.cs"
                                        unsigned char csharp2cuda_temp_208 = (rank)[right];
#line 681 "GraphModule.cs"
                                        if (((((int)(csharp2cuda_temp_207))) > (((int)(csharp2cuda_temp_208)))))
#line 681 "GraphModule.cs"
                                        {
                                            int* csharp2cuda_temp_209 = &((parent)[right]);
#line 682 "GraphModule.cs"
                                            (*(csharp2cuda_temp_209) = left);
#line 681 "GraphModule.cs"
                                        }
#line 681 "GraphModule.cs"
                                        else
#line 684 "GraphModule.cs"
                                        {
                                            int* csharp2cuda_temp_210 = &((parent)[right]);
#line 685 "GraphModule.cs"
                                            (*(csharp2cuda_temp_210) = left);
                                            unsigned char* csharp2cuda_temp_211 = &((rank)[left]);
#line 686 "GraphModule.cs"
                                            (*(csharp2cuda_temp_211))++;
#line 684 "GraphModule.cs"
                                        }
#line 679 "GraphModule.cs"
                                    }
#line 689 "GraphModule.cs"
                                    if (mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(selected_count)), ((long long)(1)))))
#line 689 "GraphModule.cs"
                                    {
                                        MathBlockGraphKernelEdge* csharp2cuda_temp_212 = &((selected)[selected_count]);
#line 690 "GraphModule.cs"
                                        MathBlockGraphKernelEdge csharp2cuda_temp_213 = (work)[index];
#line 690 "GraphModule.cs"
                                        (*(csharp2cuda_temp_212) = csharp2cuda_temp_213);
#line 689 "GraphModule.cs"
                                    }
#line 691 "GraphModule.cs"
                                    int* csharp2cuda_temp_214 = &(selected_count);
#line 691 "GraphModule.cs"
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_214));
#line 674 "GraphModule.cs"
                                }
#line 673 "GraphModule.cs"
                                csharp2cuda_for_continue_16:
#line 673 "GraphModule.cs"
                                int* csharp2cuda_temp_200 = &(index);
#line 673 "GraphModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_200));
#line 673 "GraphModule.cs"
                            }
#line 673 "GraphModule.cs"
                        }
#line 693 "GraphModule.cs"
                        int* csharp2cuda_temp_215 = &((output)->rows);
#line 693 "GraphModule.cs"
                        (*(csharp2cuda_temp_215) = vertex_count);
                        int* csharp2cuda_temp_216 = &((output)->count);
#line 694 "GraphModule.cs"
                        (*(csharp2cuda_temp_216) = selected_count);
                        bool csharp2cuda_temp_217 = mathblocks_result_fits(output, ((long long)(selected_count)));
#line 695 "GraphModule.cs"
                        if ((!(csharp2cuda_temp_217)))
#line 695 "GraphModule.cs"
                        {
                            int* csharp2cuda_temp_218 = &((output)->valid);
#line 696 "GraphModule.cs"
                            (*(csharp2cuda_temp_218) = 0);
#line 695 "GraphModule.cs"
                        }
#line 697 "GraphModule.cs"
                        break;
#line 658 "GraphModule.cs"
                    }
#line 652 "GraphModule.cs"
                }
#line 699 "GraphModule.cs"
            case 9:
#line 699 "GraphModule.cs"
                {
                    bool csharp2cuda_temp_219 = mathblocks_sequence_set_vector_shape(output, vertex_count);
#line 700 "GraphModule.cs"
                    if ((!(csharp2cuda_temp_219)))
#line 700 "GraphModule.cs"
                    {
                        break;
#line 700 "GraphModule.cs"
                    }
#line 702 "GraphModule.cs"
                    bool csharp2cuda_temp_220;
#line 702 "GraphModule.cs"
                    if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 702 "GraphModule.cs"
                    {
#line 702 "GraphModule.cs"
                        csharp2cuda_temp_220 = ((vertex_count) > (0));
#line 702 "GraphModule.cs"
                    }
#line 702 "GraphModule.cs"
                    else
#line 702 "GraphModule.cs"
                    {
#line 702 "GraphModule.cs"
                        csharp2cuda_temp_220 = false;
#line 702 "GraphModule.cs"
                    }
#line 702 "GraphModule.cs"
                    if (csharp2cuda_temp_220)
                    {
                        int* csharp2cuda_temp_221 = &((output)->valid);
#line 704 "GraphModule.cs"
                        (*(csharp2cuda_temp_221) = 0);
                        break;
#line 703 "GraphModule.cs"
                    }
#line 707 "GraphModule.cs"
                    {
                        float damping = (second)->scalar_value;
                        int iterations = 0;
                        bool csharp2cuda_temp_222;
#line 710 "GraphModule.cs"
                        if (!(((damping) < (0.0f))))
#line 710 "GraphModule.cs"
                        {
#line 710 "GraphModule.cs"
                            csharp2cuda_temp_222 = ((damping) > (1.0f));
#line 710 "GraphModule.cs"
                        }
#line 710 "GraphModule.cs"
                        else
#line 710 "GraphModule.cs"
                        {
#line 710 "GraphModule.cs"
                            csharp2cuda_temp_222 = true;
#line 710 "GraphModule.cs"
                        }
#line 710 "GraphModule.cs"
                        bool csharp2cuda_temp_223;
#line 710 "GraphModule.cs"
                        if (!(csharp2cuda_temp_222))
#line 710 "GraphModule.cs"
                        {
                            float csharp2cuda_temp_224 = (third)->scalar_value;
#line 711 "GraphModule.cs"
                            int* csharp2cuda_temp_225 = &(iterations);
#line 711 "GraphModule.cs"
                            bool csharp2cuda_temp_226 = mathblocks_sequence_positive_integer(csharp2cuda_temp_224, csharp2cuda_temp_225);
#line 710 "GraphModule.cs"
                            csharp2cuda_temp_223 = (!(csharp2cuda_temp_226));
#line 710 "GraphModule.cs"
                        }
#line 710 "GraphModule.cs"
                        else
#line 710 "GraphModule.cs"
                        {
#line 710 "GraphModule.cs"
                            csharp2cuda_temp_223 = true;
#line 710 "GraphModule.cs"
                        }
#line 710 "GraphModule.cs"
                        bool csharp2cuda_temp_227;
#line 710 "GraphModule.cs"
                        if (!(csharp2cuda_temp_223))
#line 710 "GraphModule.cs"
                        {
#line 710 "GraphModule.cs"
                            csharp2cuda_temp_227 = ((iterations) > (mathblocks_limit_iteration_count()));
#line 710 "GraphModule.cs"
                        }
#line 710 "GraphModule.cs"
                        else
#line 710 "GraphModule.cs"
                        {
#line 710 "GraphModule.cs"
                            csharp2cuda_temp_227 = true;
#line 710 "GraphModule.cs"
                        }
#line 710 "GraphModule.cs"
                        if (csharp2cuda_temp_227)
#line 713 "GraphModule.cs"
                        {
                            int* csharp2cuda_temp_228 = &((output)->valid);
#line 714 "GraphModule.cs"
                            (*(csharp2cuda_temp_228) = 0);
                            break;
#line 713 "GraphModule.cs"
                        }
#line 717 "GraphModule.cs"
                        float* outgoing = scratch;
                        float* next = csharp2cuda_pointer_add(scratch, vertex_count);
                        {
#line 719 "GraphModule.cs"
                            int vertex = 0;
#line 719 "GraphModule.cs"
                            while (true)
#line 719 "GraphModule.cs"
                            {
#line 719 "GraphModule.cs"
                                if (!(((vertex) < (vertex_count))))
#line 719 "GraphModule.cs"
                                    break;
                                {
                                    float* csharp2cuda_temp_230 = &((result)[vertex]);
#line 721 "GraphModule.cs"
                                    float csharp2cuda_temp_231 = __fdiv_rn(1.0f, ((float)(vertex_count)));
#line 721 "GraphModule.cs"
                                    (*(csharp2cuda_temp_230) = csharp2cuda_temp_231);
                                    float* csharp2cuda_temp_232 = &((outgoing)[vertex]);
#line 722 "GraphModule.cs"
                                    (*(csharp2cuda_temp_232) = 0.0f);
#line 720 "GraphModule.cs"
                                }
#line 719 "GraphModule.cs"
                                int* csharp2cuda_temp_229 = &(vertex);
#line 719 "GraphModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_229));
#line 719 "GraphModule.cs"
                            }
#line 719 "GraphModule.cs"
                        }
#line 724 "GraphModule.cs"
                        {
#line 724 "GraphModule.cs"
                            int index = 0;
#line 724 "GraphModule.cs"
                            while (true)
#line 724 "GraphModule.cs"
                            {
#line 724 "GraphModule.cs"
                                int csharp2cuda_temp_234 = (first)->count;
#line 724 "GraphModule.cs"
                                if (!(((index) < (csharp2cuda_temp_234))))
#line 724 "GraphModule.cs"
                                    break;
                                {
                                    float csharp2cuda_temp_235 = ((edges)[index]).weight;
#line 726 "GraphModule.cs"
                                    if (((csharp2cuda_temp_235) < (0.0f)))
                                    {
                                        int* csharp2cuda_temp_236 = &((output)->valid);
#line 728 "GraphModule.cs"
                                        (*(csharp2cuda_temp_236) = 0);
                                        break;
#line 727 "GraphModule.cs"
                                    }
#line 731 "GraphModule.cs"
                                    int csharp2cuda_temp_237 = ((edges)[index]).from;
#line 731 "GraphModule.cs"
                                    float* csharp2cuda_temp_238 = &((outgoing)[csharp2cuda_temp_237]);
#line 731 "GraphModule.cs"
                                    float csharp2cuda_temp_239 = *(csharp2cuda_temp_238);
#line 731 "GraphModule.cs"
                                    float csharp2cuda_temp_240 = ((edges)[index]).weight;
#line 731 "GraphModule.cs"
                                    (*(csharp2cuda_temp_238) = __fadd_rn(csharp2cuda_temp_239, csharp2cuda_temp_240));
#line 725 "GraphModule.cs"
                                }
#line 724 "GraphModule.cs"
                                int* csharp2cuda_temp_233 = &(index);
#line 724 "GraphModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_233));
#line 724 "GraphModule.cs"
                            }
#line 724 "GraphModule.cs"
                        }
#line 733 "GraphModule.cs"
                        {
#line 733 "GraphModule.cs"
                            int iteration = 0;
#line 733 "GraphModule.cs"
                            while (true)
#line 733 "GraphModule.cs"
                            {
#line 733 "GraphModule.cs"
                                bool csharp2cuda_temp_242 = (output)->valid;
#line 733 "GraphModule.cs"
                                bool csharp2cuda_temp_243;
#line 733 "GraphModule.cs"
                                if (csharp2cuda_temp_242)
#line 733 "GraphModule.cs"
                                {
#line 733 "GraphModule.cs"
                                    csharp2cuda_temp_243 = ((iteration) < (iterations));
#line 733 "GraphModule.cs"
                                }
#line 733 "GraphModule.cs"
                                else
#line 733 "GraphModule.cs"
                                {
#line 733 "GraphModule.cs"
                                    csharp2cuda_temp_243 = false;
#line 733 "GraphModule.cs"
                                }
#line 733 "GraphModule.cs"
                                if (!(csharp2cuda_temp_243))
#line 733 "GraphModule.cs"
                                    break;
                                {
                                    {
#line 735 "GraphModule.cs"
                                        int vertex = 0;
#line 735 "GraphModule.cs"
                                        while (true)
#line 735 "GraphModule.cs"
                                        {
#line 735 "GraphModule.cs"
                                            if (!(((vertex) < (vertex_count))))
#line 735 "GraphModule.cs"
                                                break;
                                            float* csharp2cuda_temp_245 = &((next)[vertex]);
#line 736 "GraphModule.cs"
                                            float csharp2cuda_temp_246 = __fdiv_rn(__fsub_rn(1.0f, damping), ((float)(vertex_count)));
#line 736 "GraphModule.cs"
                                            (*(csharp2cuda_temp_245) = csharp2cuda_temp_246);
#line 735 "GraphModule.cs"
                                            int* csharp2cuda_temp_244 = &(vertex);
#line 735 "GraphModule.cs"
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_244));
#line 735 "GraphModule.cs"
                                        }
#line 735 "GraphModule.cs"
                                    }
#line 737 "GraphModule.cs"
                                    float dangling = 0.0f;
                                    {
#line 738 "GraphModule.cs"
                                        int vertex = 0;
#line 738 "GraphModule.cs"
                                        while (true)
#line 738 "GraphModule.cs"
                                        {
#line 738 "GraphModule.cs"
                                            if (!(((vertex) < (vertex_count))))
#line 738 "GraphModule.cs"
                                                break;
                                            float csharp2cuda_temp_248 = (outgoing)[vertex];
#line 739 "GraphModule.cs"
                                            if (((csharp2cuda_temp_248) == (0.0f)))
#line 739 "GraphModule.cs"
                                            {
                                                float* csharp2cuda_temp_249 = &(dangling);
#line 740 "GraphModule.cs"
                                                float csharp2cuda_temp_250 = *(csharp2cuda_temp_249);
#line 740 "GraphModule.cs"
                                                float csharp2cuda_temp_251 = (result)[vertex];
#line 740 "GraphModule.cs"
                                                (*(csharp2cuda_temp_249) = __fadd_rn(csharp2cuda_temp_250, csharp2cuda_temp_251));
#line 739 "GraphModule.cs"
                                            }
#line 738 "GraphModule.cs"
                                            int* csharp2cuda_temp_247 = &(vertex);
#line 738 "GraphModule.cs"
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_247));
#line 738 "GraphModule.cs"
                                        }
#line 738 "GraphModule.cs"
                                    }
#line 741 "GraphModule.cs"
                                    float dangling_share = __fdiv_rn(__fmul_rn(damping, dangling), ((float)(vertex_count)));
                                    {
#line 742 "GraphModule.cs"
                                        int vertex = 0;
#line 742 "GraphModule.cs"
                                        while (true)
#line 742 "GraphModule.cs"
                                        {
#line 742 "GraphModule.cs"
                                            if (!(((vertex) < (vertex_count))))
#line 742 "GraphModule.cs"
                                                break;
                                            float* csharp2cuda_temp_253 = &((next)[vertex]);
#line 743 "GraphModule.cs"
                                            float csharp2cuda_temp_254 = *(csharp2cuda_temp_253);
#line 743 "GraphModule.cs"
                                            (*(csharp2cuda_temp_253) = __fadd_rn(csharp2cuda_temp_254, dangling_share));
#line 742 "GraphModule.cs"
                                            int* csharp2cuda_temp_252 = &(vertex);
#line 742 "GraphModule.cs"
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_252));
#line 742 "GraphModule.cs"
                                        }
#line 742 "GraphModule.cs"
                                    }
#line 744 "GraphModule.cs"
                                    {
#line 744 "GraphModule.cs"
                                        int index = 0;
#line 744 "GraphModule.cs"
                                        while (true)
#line 744 "GraphModule.cs"
                                        {
#line 744 "GraphModule.cs"
                                            int csharp2cuda_temp_256 = (first)->count;
#line 744 "GraphModule.cs"
                                            if (!(((index) < (csharp2cuda_temp_256))))
#line 744 "GraphModule.cs"
                                                break;
                                            int csharp2cuda_temp_257 = ((edges)[index]).to;
#line 745 "GraphModule.cs"
                                            float* csharp2cuda_temp_258 = &((next)[csharp2cuda_temp_257]);
#line 745 "GraphModule.cs"
                                            float csharp2cuda_temp_259 = *(csharp2cuda_temp_258);
#line 745 "GraphModule.cs"
                                            int csharp2cuda_temp_260 = ((edges)[index]).from;
#line 745 "GraphModule.cs"
                                            float csharp2cuda_temp_261 = (result)[csharp2cuda_temp_260];
                                            float csharp2cuda_temp_262 = ((edges)[index]).weight;
#line 746 "GraphModule.cs"
                                            int csharp2cuda_temp_263 = ((edges)[index]).from;
#line 746 "GraphModule.cs"
                                            float csharp2cuda_temp_264 = (outgoing)[csharp2cuda_temp_263];
#line 745 "GraphModule.cs"
                                            float csharp2cuda_temp_265 = __fdiv_rn(__fmul_rn(__fmul_rn(damping, csharp2cuda_temp_261), csharp2cuda_temp_262), csharp2cuda_temp_264);
#line 745 "GraphModule.cs"
                                            (*(csharp2cuda_temp_258) = __fadd_rn(csharp2cuda_temp_259, csharp2cuda_temp_265));
#line 744 "GraphModule.cs"
                                            int* csharp2cuda_temp_255 = &(index);
#line 744 "GraphModule.cs"
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_255));
#line 744 "GraphModule.cs"
                                        }
#line 744 "GraphModule.cs"
                                    }
#line 747 "GraphModule.cs"
                                    {
#line 747 "GraphModule.cs"
                                        int vertex = 0;
#line 747 "GraphModule.cs"
                                        while (true)
#line 747 "GraphModule.cs"
                                        {
#line 747 "GraphModule.cs"
                                            if (!(((vertex) < (vertex_count))))
#line 747 "GraphModule.cs"
                                                break;
                                            float* csharp2cuda_temp_267 = &((result)[vertex]);
#line 748 "GraphModule.cs"
                                            float csharp2cuda_temp_268 = (next)[vertex];
#line 748 "GraphModule.cs"
                                            (*(csharp2cuda_temp_267) = csharp2cuda_temp_268);
#line 747 "GraphModule.cs"
                                            int* csharp2cuda_temp_266 = &(vertex);
#line 747 "GraphModule.cs"
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_266));
#line 747 "GraphModule.cs"
                                        }
#line 747 "GraphModule.cs"
                                    }
#line 734 "GraphModule.cs"
                                }
#line 733 "GraphModule.cs"
                                int* csharp2cuda_temp_241 = &(iteration);
#line 733 "GraphModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_241));
#line 733 "GraphModule.cs"
                            }
#line 733 "GraphModule.cs"
                        }
#line 750 "GraphModule.cs"
                        break;
#line 707 "GraphModule.cs"
                    }
#line 699 "GraphModule.cs"
                }
#line 752 "GraphModule.cs"
            case 10:
#line 752 "GraphModule.cs"
            case 12:
#line 752 "GraphModule.cs"
            case 13:
#line 752 "GraphModule.cs"
                {
#line 755 "GraphModule.cs"
                    bool csharp2cuda_temp_269 = mathblocks_sequence_set_matrix_shape(output, vertex_count, vertex_count);
#line 755 "GraphModule.cs"
                    if ((!(csharp2cuda_temp_269)))
#line 755 "GraphModule.cs"
                    {
                        break;
#line 755 "GraphModule.cs"
                    }
#line 757 "GraphModule.cs"
                    {
#line 757 "GraphModule.cs"
                        int index = 0;
#line 757 "GraphModule.cs"
                        while (true)
#line 757 "GraphModule.cs"
                        {
#line 757 "GraphModule.cs"
                            if (!(((index) < (csharp2cuda_i32_mul(vertex_count, vertex_count)))))
#line 757 "GraphModule.cs"
                                break;
                            float* csharp2cuda_temp_271 = &((result)[index]);
#line 758 "GraphModule.cs"
                            (*(csharp2cuda_temp_271) = 0.0f);
#line 757 "GraphModule.cs"
                            int* csharp2cuda_temp_270 = &(index);
#line 757 "GraphModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_270));
#line 757 "GraphModule.cs"
                        }
#line 757 "GraphModule.cs"
                    }
#line 759 "GraphModule.cs"
                    {
#line 759 "GraphModule.cs"
                        int index = 0;
#line 759 "GraphModule.cs"
                        while (true)
#line 759 "GraphModule.cs"
                        {
#line 759 "GraphModule.cs"
                            int csharp2cuda_temp_273 = (first)->count;
#line 759 "GraphModule.cs"
                            if (!(((index) < (csharp2cuda_temp_273))))
#line 759 "GraphModule.cs"
                                break;
                            {
                                int from = ((edges)[index]).from;
                                int to = ((edges)[index]).to;
                                float weight = ((edges)[index]).weight;
                                if (((opcode) == (10)))
                                {
                                    float* csharp2cuda_temp_274 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), to)]);
#line 766 "GraphModule.cs"
                                    float csharp2cuda_temp_275 = *(csharp2cuda_temp_274);
#line 766 "GraphModule.cs"
                                    (*(csharp2cuda_temp_274) = __fadd_rn(csharp2cuda_temp_275, weight));
#line 765 "GraphModule.cs"
                                }
#line 764 "GraphModule.cs"
                                else
#line 764 "GraphModule.cs"
                                {
#line 768 "GraphModule.cs"
                                    if (((opcode) == (12)))
                                    {
                                        float* csharp2cuda_temp_276 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), to)]);
#line 770 "GraphModule.cs"
                                        float csharp2cuda_temp_277 = *(csharp2cuda_temp_276);
#line 770 "GraphModule.cs"
                                        (*(csharp2cuda_temp_276) = __fadd_rn(csharp2cuda_temp_277, weight));
                                        float* csharp2cuda_temp_278 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(to, vertex_count), from)]);
#line 771 "GraphModule.cs"
                                        float csharp2cuda_temp_279 = *(csharp2cuda_temp_278);
#line 771 "GraphModule.cs"
                                        (*(csharp2cuda_temp_278) = __fadd_rn(csharp2cuda_temp_279, weight));
#line 769 "GraphModule.cs"
                                    }
#line 768 "GraphModule.cs"
                                    else
#line 774 "GraphModule.cs"
                                    {
                                        float* csharp2cuda_temp_280 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), from)]);
#line 775 "GraphModule.cs"
                                        float csharp2cuda_temp_281 = *(csharp2cuda_temp_280);
#line 775 "GraphModule.cs"
                                        (*(csharp2cuda_temp_280) = __fadd_rn(csharp2cuda_temp_281, weight));
                                        float* csharp2cuda_temp_282 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(to, vertex_count), to)]);
#line 776 "GraphModule.cs"
                                        float csharp2cuda_temp_283 = *(csharp2cuda_temp_282);
#line 776 "GraphModule.cs"
                                        (*(csharp2cuda_temp_282) = __fadd_rn(csharp2cuda_temp_283, weight));
                                        float* csharp2cuda_temp_284 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(from, vertex_count), to)]);
#line 777 "GraphModule.cs"
                                        float csharp2cuda_temp_285 = *(csharp2cuda_temp_284);
#line 777 "GraphModule.cs"
                                        (*(csharp2cuda_temp_284) = __fsub_rn(csharp2cuda_temp_285, weight));
                                        float* csharp2cuda_temp_286 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(to, vertex_count), from)]);
#line 778 "GraphModule.cs"
                                        float csharp2cuda_temp_287 = *(csharp2cuda_temp_286);
#line 778 "GraphModule.cs"
                                        (*(csharp2cuda_temp_286) = __fsub_rn(csharp2cuda_temp_287, weight));
#line 774 "GraphModule.cs"
                                    }
#line 764 "GraphModule.cs"
                                }
#line 760 "GraphModule.cs"
                            }
#line 759 "GraphModule.cs"
                            int* csharp2cuda_temp_272 = &(index);
#line 759 "GraphModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_272));
#line 759 "GraphModule.cs"
                        }
#line 759 "GraphModule.cs"
                    }
#line 781 "GraphModule.cs"
                    break;
#line 752 "GraphModule.cs"
                }
#line 782 "GraphModule.cs"
            case 11:
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
                {
                    int* csharp2cuda_temp_288 = &((output)->valid);
#line 785 "GraphModule.cs"
                    (*(csharp2cuda_temp_288) = 0);
                    break;
#line 784 "GraphModule.cs"
                }
#line 788 "GraphModule.cs"
                {
                    int csharp2cuda_temp_289 = (first)->count;
#line 789 "GraphModule.cs"
                    long long count = mathblocks_graph_triangle_count(edges, csharp2cuda_temp_289, ((long long*)(scratch)));
                    if (((count) > (2147483647LL)))
#line 790 "GraphModule.cs"
                    {
                        int* csharp2cuda_temp_290 = &((output)->valid);
#line 791 "GraphModule.cs"
                        (*(csharp2cuda_temp_290) = 0);
#line 790 "GraphModule.cs"
                    }
#line 790 "GraphModule.cs"
                    else
#line 790 "GraphModule.cs"
                    {
#line 793 "GraphModule.cs"
                        float* csharp2cuda_temp_291 = &((output)->scalar_value);
#line 793 "GraphModule.cs"
                        (*(csharp2cuda_temp_291) = ((float)(count)));
#line 790 "GraphModule.cs"
                    }
#line 794 "GraphModule.cs"
                    break;
#line 788 "GraphModule.cs"
                }
#line 796 "GraphModule.cs"
            case 14:
                bool csharp2cuda_temp_292 = mathblocks_sequence_set_vector_shape(output, vertex_count);
#line 797 "GraphModule.cs"
                if ((!(csharp2cuda_temp_292)))
#line 797 "GraphModule.cs"
                {
                    break;
#line 797 "GraphModule.cs"
                }
#line 799 "GraphModule.cs"
                if (((((void*)(scratch))) == (((void*)(nullptr)))))
                {
                    int* csharp2cuda_temp_293 = &((output)->valid);
#line 801 "GraphModule.cs"
                    (*(csharp2cuda_temp_293) = 0);
                    break;
#line 800 "GraphModule.cs"
                }
#line 804 "GraphModule.cs"
                {
                    int source = 0;
                    float csharp2cuda_temp_294 = (second)->scalar_value;
#line 806 "GraphModule.cs"
                    int* csharp2cuda_temp_295 = &(source);
#line 806 "GraphModule.cs"
                    bool csharp2cuda_temp_296 = mathblocks_nonnegative_integer(csharp2cuda_temp_294, csharp2cuda_temp_295);
#line 806 "GraphModule.cs"
                    bool csharp2cuda_temp_297;
#line 806 "GraphModule.cs"
                    if (!((!(csharp2cuda_temp_296))))
#line 806 "GraphModule.cs"
                    {
#line 806 "GraphModule.cs"
                        csharp2cuda_temp_297 = ((source) >= (vertex_count));
#line 806 "GraphModule.cs"
                    }
#line 806 "GraphModule.cs"
                    else
#line 806 "GraphModule.cs"
                    {
#line 806 "GraphModule.cs"
                        csharp2cuda_temp_297 = true;
#line 806 "GraphModule.cs"
                    }
#line 806 "GraphModule.cs"
                    if (csharp2cuda_temp_297)
                    {
                        int* csharp2cuda_temp_298 = &((output)->valid);
#line 808 "GraphModule.cs"
                        (*(csharp2cuda_temp_298) = 0);
                        break;
#line 807 "GraphModule.cs"
                    }
#line 811 "GraphModule.cs"
                    int* visited = ((int*)(scratch));
                    {
#line 812 "GraphModule.cs"
                        int vertex = 0;
#line 812 "GraphModule.cs"
                        while (true)
#line 812 "GraphModule.cs"
                        {
#line 812 "GraphModule.cs"
                            if (!(((vertex) < (vertex_count))))
#line 812 "GraphModule.cs"
                                break;
                            {
                                float* csharp2cuda_temp_300 = &((result)[vertex]);
#line 814 "GraphModule.cs"
                                (*(csharp2cuda_temp_300) = mathblocks_positive_infinity());
                                int* csharp2cuda_temp_301 = &((visited)[vertex]);
#line 815 "GraphModule.cs"
                                (*(csharp2cuda_temp_301) = 0);
#line 813 "GraphModule.cs"
                            }
#line 812 "GraphModule.cs"
                            int* csharp2cuda_temp_299 = &(vertex);
#line 812 "GraphModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_299));
#line 812 "GraphModule.cs"
                        }
#line 812 "GraphModule.cs"
                    }
#line 817 "GraphModule.cs"
                    float* csharp2cuda_temp_302 = &((result)[source]);
#line 817 "GraphModule.cs"
                    (*(csharp2cuda_temp_302) = 0.0f);
                    {
#line 818 "GraphModule.cs"
                        int iteration = 0;
#line 818 "GraphModule.cs"
                        while (true)
#line 818 "GraphModule.cs"
                        {
#line 818 "GraphModule.cs"
                            if (!(((iteration) < (vertex_count))))
#line 818 "GraphModule.cs"
                                break;
                            {
                                int vertex = -1;
                                float best = mathblocks_positive_infinity();
                                {
#line 822 "GraphModule.cs"
                                    int candidate = 0;
#line 822 "GraphModule.cs"
                                    while (true)
#line 822 "GraphModule.cs"
                                    {
#line 822 "GraphModule.cs"
                                        if (!(((candidate) < (vertex_count))))
#line 822 "GraphModule.cs"
                                            break;
                                        int csharp2cuda_temp_305 = (visited)[candidate];
#line 823 "GraphModule.cs"
                                        bool csharp2cuda_temp_306;
#line 823 "GraphModule.cs"
                                        if ((!(((csharp2cuda_temp_305) != 0))))
#line 823 "GraphModule.cs"
                                        {
#line 823 "GraphModule.cs"
                                            float csharp2cuda_temp_307 = (result)[candidate];
#line 823 "GraphModule.cs"
                                            csharp2cuda_temp_306 = ((csharp2cuda_temp_307) < (best));
#line 823 "GraphModule.cs"
                                        }
#line 823 "GraphModule.cs"
                                        else
#line 823 "GraphModule.cs"
                                        {
#line 823 "GraphModule.cs"
                                            csharp2cuda_temp_306 = false;
#line 823 "GraphModule.cs"
                                        }
#line 823 "GraphModule.cs"
                                        if (csharp2cuda_temp_306)
                                        {
                                            float* csharp2cuda_temp_308 = &(best);
#line 825 "GraphModule.cs"
                                            float csharp2cuda_temp_309 = (result)[candidate];
#line 825 "GraphModule.cs"
                                            (*(csharp2cuda_temp_308) = csharp2cuda_temp_309);
                                            int* csharp2cuda_temp_310 = &(vertex);
#line 826 "GraphModule.cs"
                                            (*(csharp2cuda_temp_310) = candidate);
#line 824 "GraphModule.cs"
                                        }
#line 822 "GraphModule.cs"
                                        int* csharp2cuda_temp_304 = &(candidate);
#line 822 "GraphModule.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_304));
#line 822 "GraphModule.cs"
                                    }
#line 822 "GraphModule.cs"
                                }
#line 828 "GraphModule.cs"
                                if (((vertex) < (0)))
#line 828 "GraphModule.cs"
                                {
                                    break;
#line 828 "GraphModule.cs"
                                }
#line 830 "GraphModule.cs"
                                int* csharp2cuda_temp_311 = &((visited)[vertex]);
#line 830 "GraphModule.cs"
                                (*(csharp2cuda_temp_311) = 1);
                                {
#line 831 "GraphModule.cs"
                                    int index = 0;
#line 831 "GraphModule.cs"
                                    while (true)
#line 831 "GraphModule.cs"
                                    {
#line 831 "GraphModule.cs"
                                        int csharp2cuda_temp_313 = (first)->count;
#line 831 "GraphModule.cs"
                                        if (!(((index) < (csharp2cuda_temp_313))))
#line 831 "GraphModule.cs"
                                            break;
                                        {
                                            float csharp2cuda_temp_314 = ((edges)[index]).weight;
#line 833 "GraphModule.cs"
                                            if (((csharp2cuda_temp_314) < (0.0f)))
                                            {
                                                int* csharp2cuda_temp_315 = &((output)->valid);
#line 835 "GraphModule.cs"
                                                (*(csharp2cuda_temp_315) = 0);
                                                break;
#line 834 "GraphModule.cs"
                                            }
#line 838 "GraphModule.cs"
                                            int csharp2cuda_temp_316 = ((edges)[index]).from;
#line 838 "GraphModule.cs"
                                            int csharp2cuda_temp_317;
#line 838 "GraphModule.cs"
                                            if (((csharp2cuda_temp_316) == (vertex)))
#line 838 "GraphModule.cs"
                                            {
#line 838 "GraphModule.cs"
                                                csharp2cuda_temp_317 = ((edges)[index]).to;
#line 838 "GraphModule.cs"
                                            }
#line 838 "GraphModule.cs"
                                            else
#line 838 "GraphModule.cs"
                                            {
#line 840 "GraphModule.cs"
                                                int csharp2cuda_temp_318 = ((edges)[index]).to;
#line 840 "GraphModule.cs"
                                                int csharp2cuda_temp_319;
#line 840 "GraphModule.cs"
                                                if (((csharp2cuda_temp_318) == (vertex)))
#line 840 "GraphModule.cs"
                                                {
#line 840 "GraphModule.cs"
                                                    csharp2cuda_temp_319 = ((edges)[index]).from;
#line 840 "GraphModule.cs"
                                                }
#line 840 "GraphModule.cs"
                                                else
#line 840 "GraphModule.cs"
                                                {
#line 840 "GraphModule.cs"
                                                    csharp2cuda_temp_319 = csharp2cuda_i32_neg(1);
#line 840 "GraphModule.cs"
                                                }
#line 838 "GraphModule.cs"
                                                csharp2cuda_temp_317 = csharp2cuda_temp_319;
#line 838 "GraphModule.cs"
                                            }
#line 838 "GraphModule.cs"
                                            int neighbor = csharp2cuda_temp_317;
#line 843 "GraphModule.cs"
                                            if (((neighbor) < (0)))
#line 843 "GraphModule.cs"
                                            {
                                                goto csharp2cuda_for_continue_29;
#line 843 "GraphModule.cs"
                                            }
#line 845 "GraphModule.cs"
                                            float csharp2cuda_temp_320 = (result)[vertex];
#line 845 "GraphModule.cs"
                                            float csharp2cuda_temp_321 = ((edges)[index]).weight;
#line 845 "GraphModule.cs"
                                            float candidate = __fadd_rn(csharp2cuda_temp_320, csharp2cuda_temp_321);
                                            float* csharp2cuda_temp_322 = &((result)[neighbor]);
#line 846 "GraphModule.cs"
                                            float csharp2cuda_temp_323 = (result)[neighbor];
#line 846 "GraphModule.cs"
                                            float csharp2cuda_temp_324;
#line 846 "GraphModule.cs"
                                            if (((csharp2cuda_temp_323) < (candidate)))
#line 846 "GraphModule.cs"
                                            {
#line 846 "GraphModule.cs"
                                                csharp2cuda_temp_324 = (result)[neighbor];
#line 846 "GraphModule.cs"
                                            }
#line 846 "GraphModule.cs"
                                            else
#line 846 "GraphModule.cs"
                                            {
#line 846 "GraphModule.cs"
                                                csharp2cuda_temp_324 = candidate;
#line 846 "GraphModule.cs"
                                            }
#line 846 "GraphModule.cs"
                                            (*(csharp2cuda_temp_322) = csharp2cuda_temp_324);
#line 832 "GraphModule.cs"
                                        }
#line 831 "GraphModule.cs"
                                        csharp2cuda_for_continue_29:
#line 831 "GraphModule.cs"
                                        int* csharp2cuda_temp_312 = &(index);
#line 831 "GraphModule.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_312));
#line 831 "GraphModule.cs"
                                    }
#line 831 "GraphModule.cs"
                                }
#line 819 "GraphModule.cs"
                            }
#line 818 "GraphModule.cs"
                            int* csharp2cuda_temp_303 = &(iteration);
#line 818 "GraphModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_303));
#line 818 "GraphModule.cs"
                        }
#line 818 "GraphModule.cs"
                    }
#line 851 "GraphModule.cs"
                    break;
#line 804 "GraphModule.cs"
                }
#line 394 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_325 = (output)->valid;
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_326;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_325)
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_326 = ((opcode) != (3));
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        else
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_326 = false;
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_327;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_326)
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_327 = ((opcode) != (4));
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        else
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_327 = false;
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_328;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_327)
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_328 = ((opcode) != (5));
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        else
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_328 = false;
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_329;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_328)
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_329 = ((opcode) != (7));
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        else
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_329 = false;
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_330;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_329)
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_330 = ((opcode) != (8));
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        else
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_330 = false;
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_331;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_330)
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_331 = ((opcode) != (9));
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        else
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_331 = false;
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_332;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_331)
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_332 = ((opcode) != (10));
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        else
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_332 = false;
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_333;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_332)
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_333 = ((opcode) != (12));
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        else
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_333 = false;
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_334;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_333)
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_334 = ((opcode) != (13));
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        else
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_334 = false;
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_335;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_334)
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_335 = ((opcode) != (14));
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        else
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_335 = false;
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_336;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_335)
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_336 = ((opcode) != (15));
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        else
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_336 = false;
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        bool csharp2cuda_temp_337;
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_336)
#line 855 "GraphModule.cs"
        {
#line 858 "GraphModule.cs"
            float csharp2cuda_temp_338 = (output)->scalar_value;
#line 855 "GraphModule.cs"
            csharp2cuda_temp_337 = (!(isfinite(csharp2cuda_temp_338)));
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        else
#line 855 "GraphModule.cs"
        {
#line 855 "GraphModule.cs"
            csharp2cuda_temp_337 = false;
#line 855 "GraphModule.cs"
        }
#line 855 "GraphModule.cs"
        if (csharp2cuda_temp_337)
#line 859 "GraphModule.cs"
        {
            int* csharp2cuda_temp_339 = &((output)->valid);
#line 860 "GraphModule.cs"
            (*(csharp2cuda_temp_339) = 0);
#line 859 "GraphModule.cs"
        }
#line 862 "GraphModule.cs"
        bool csharp2cuda_temp_340 = (output)->valid;
#line 862 "GraphModule.cs"
        bool csharp2cuda_temp_341;
#line 862 "GraphModule.cs"
        if (csharp2cuda_temp_340)
#line 862 "GraphModule.cs"
        {
            bool csharp2cuda_temp_342;
#line 863 "GraphModule.cs"
            if (!(((opcode) == (3))))
#line 863 "GraphModule.cs"
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_342 = ((opcode) == (5));
#line 863 "GraphModule.cs"
            }
#line 863 "GraphModule.cs"
            else
#line 863 "GraphModule.cs"
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_342 = true;
#line 863 "GraphModule.cs"
            }
#line 863 "GraphModule.cs"
            bool csharp2cuda_temp_343;
#line 863 "GraphModule.cs"
            if (!(csharp2cuda_temp_342))
#line 863 "GraphModule.cs"
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_343 = ((opcode) == (9));
#line 863 "GraphModule.cs"
            }
#line 863 "GraphModule.cs"
            else
#line 863 "GraphModule.cs"
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_343 = true;
#line 863 "GraphModule.cs"
            }
#line 863 "GraphModule.cs"
            bool csharp2cuda_temp_344;
#line 863 "GraphModule.cs"
            if (!(csharp2cuda_temp_343))
#line 863 "GraphModule.cs"
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_344 = ((opcode) == (10));
#line 863 "GraphModule.cs"
            }
#line 863 "GraphModule.cs"
            else
#line 863 "GraphModule.cs"
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_344 = true;
#line 863 "GraphModule.cs"
            }
#line 863 "GraphModule.cs"
            bool csharp2cuda_temp_345;
#line 863 "GraphModule.cs"
            if (!(csharp2cuda_temp_344))
#line 863 "GraphModule.cs"
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_345 = ((opcode) == (12));
#line 863 "GraphModule.cs"
            }
#line 863 "GraphModule.cs"
            else
#line 863 "GraphModule.cs"
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_345 = true;
#line 863 "GraphModule.cs"
            }
#line 863 "GraphModule.cs"
            bool csharp2cuda_temp_346;
#line 863 "GraphModule.cs"
            if (!(csharp2cuda_temp_345))
#line 863 "GraphModule.cs"
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_346 = ((opcode) == (13));
#line 863 "GraphModule.cs"
            }
#line 863 "GraphModule.cs"
            else
#line 863 "GraphModule.cs"
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_346 = true;
#line 863 "GraphModule.cs"
            }
#line 863 "GraphModule.cs"
            bool csharp2cuda_temp_347;
#line 863 "GraphModule.cs"
            if (!(csharp2cuda_temp_346))
#line 863 "GraphModule.cs"
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_347 = ((opcode) == (14));
#line 863 "GraphModule.cs"
            }
#line 863 "GraphModule.cs"
            else
#line 863 "GraphModule.cs"
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_347 = true;
#line 863 "GraphModule.cs"
            }
#line 863 "GraphModule.cs"
            bool csharp2cuda_temp_348;
#line 863 "GraphModule.cs"
            if (!(csharp2cuda_temp_347))
#line 863 "GraphModule.cs"
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_348 = ((opcode) == (15));
#line 863 "GraphModule.cs"
            }
#line 863 "GraphModule.cs"
            else
#line 863 "GraphModule.cs"
            {
#line 863 "GraphModule.cs"
                csharp2cuda_temp_348 = true;
#line 863 "GraphModule.cs"
            }
#line 862 "GraphModule.cs"
            csharp2cuda_temp_341 = csharp2cuda_temp_348;
#line 862 "GraphModule.cs"
        }
#line 862 "GraphModule.cs"
        else
#line 862 "GraphModule.cs"
        {
#line 862 "GraphModule.cs"
            csharp2cuda_temp_341 = false;
#line 862 "GraphModule.cs"
        }
#line 862 "GraphModule.cs"
        if (csharp2cuda_temp_341)
#line 865 "GraphModule.cs"
        {
            {
#line 866 "GraphModule.cs"
                int index = 0;
#line 866 "GraphModule.cs"
                while (true)
#line 866 "GraphModule.cs"
                {
#line 866 "GraphModule.cs"
                    int csharp2cuda_temp_350 = (output)->count;
#line 866 "GraphModule.cs"
                    if (!(((index) < (csharp2cuda_temp_350))))
#line 866 "GraphModule.cs"
                        break;
                    float csharp2cuda_temp_351 = (result)[index];
#line 867 "GraphModule.cs"
                    if ((!(isfinite(csharp2cuda_temp_351))))
#line 867 "GraphModule.cs"
                    {
#line 867 "GraphModule.cs"
                        int* csharp2cuda_temp_352 = &((output)->valid);
#line 867 "GraphModule.cs"
                        (*(csharp2cuda_temp_352) = 0);
#line 867 "GraphModule.cs"
                    }
#line 866 "GraphModule.cs"
                    int* csharp2cuda_temp_349 = &(index);
#line 866 "GraphModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_349));
#line 866 "GraphModule.cs"
                }
#line 866 "GraphModule.cs"
            }
#line 865 "GraphModule.cs"
        }
#line 392 "GraphModule.cs"
    }
#line 362 "GraphModule.cs"
}

#line 329 "GraphModule.cs"
__device__ bool mathblocks_graph_edge_less(
    const MathBlockGraphKernelEdge* left,
    const MathBlockGraphKernelEdge* right)
#line 333 "GraphModule.cs"
{
    float csharp2cuda_temp_0 = (*(left)).weight;
#line 334 "GraphModule.cs"
    float csharp2cuda_temp_1 = (*(right)).weight;
#line 334 "GraphModule.cs"
    if (((csharp2cuda_temp_0) < (csharp2cuda_temp_1)))
#line 334 "GraphModule.cs"
    {
        return true;
#line 334 "GraphModule.cs"
    }
#line 336 "GraphModule.cs"
    float csharp2cuda_temp_2 = (*(right)).weight;
#line 336 "GraphModule.cs"
    float csharp2cuda_temp_3 = (*(left)).weight;
#line 336 "GraphModule.cs"
    if (((csharp2cuda_temp_2) < (csharp2cuda_temp_3)))
#line 336 "GraphModule.cs"
    {
        return false;
#line 336 "GraphModule.cs"
    }
#line 338 "GraphModule.cs"
    int csharp2cuda_temp_4 = (*(left)).from;
#line 338 "GraphModule.cs"
    int csharp2cuda_temp_5 = (*(right)).from;
#line 338 "GraphModule.cs"
    if (((csharp2cuda_temp_4) < (csharp2cuda_temp_5)))
#line 338 "GraphModule.cs"
    {
        return true;
#line 338 "GraphModule.cs"
    }
#line 340 "GraphModule.cs"
    int csharp2cuda_temp_6 = (*(right)).from;
#line 340 "GraphModule.cs"
    int csharp2cuda_temp_7 = (*(left)).from;
#line 340 "GraphModule.cs"
    if (((csharp2cuda_temp_6) < (csharp2cuda_temp_7)))
#line 340 "GraphModule.cs"
    {
        return false;
#line 340 "GraphModule.cs"
    }
#line 342 "GraphModule.cs"
    int csharp2cuda_temp_8 = (*(left)).to;
#line 342 "GraphModule.cs"
    int csharp2cuda_temp_9 = (*(right)).to;
#line 342 "GraphModule.cs"
    return ((csharp2cuda_temp_8) < (csharp2cuda_temp_9));
#line 333 "GraphModule.cs"
}

#line 193 "GraphModule.cs"
__device__ int mathblocks_graph_end_ids(
    const long long* pairs,
    const long long* swapped,
    int pair_count,
    int* ids)
#line 199 "GraphModule.cs"
{
    int count = 0;
    int left = 0;
    int right = 0;
    while (true)
#line 203 "GraphModule.cs"
    {
#line 203 "GraphModule.cs"
        bool csharp2cuda_temp_0;
#line 203 "GraphModule.cs"
        if (!(((left) < (pair_count))))
#line 203 "GraphModule.cs"
        {
#line 203 "GraphModule.cs"
            csharp2cuda_temp_0 = ((right) < (pair_count));
#line 203 "GraphModule.cs"
        }
#line 203 "GraphModule.cs"
        else
#line 203 "GraphModule.cs"
        {
#line 203 "GraphModule.cs"
            csharp2cuda_temp_0 = true;
#line 203 "GraphModule.cs"
        }
#line 203 "GraphModule.cs"
        if (!(csharp2cuda_temp_0))
#line 203 "GraphModule.cs"
            break;
        {
            int csharp2cuda_temp_1;
#line 205 "GraphModule.cs"
            if (((left) < (pair_count)))
#line 205 "GraphModule.cs"
            {
#line 205 "GraphModule.cs"
                long long csharp2cuda_temp_2 = (pairs)[left];
#line 205 "GraphModule.cs"
                csharp2cuda_temp_1 = csharp2cuda_i32_from_bits(csharp2cuda_i64_shr(csharp2cuda_temp_2, 32));
#line 205 "GraphModule.cs"
            }
#line 205 "GraphModule.cs"
            else
#line 205 "GraphModule.cs"
            {
#line 205 "GraphModule.cs"
                csharp2cuda_temp_1 = 2147483647;
#line 205 "GraphModule.cs"
            }
#line 205 "GraphModule.cs"
            int low = csharp2cuda_temp_1;
            int csharp2cuda_temp_3;
#line 206 "GraphModule.cs"
            if (((right) < (pair_count)))
#line 206 "GraphModule.cs"
            {
#line 206 "GraphModule.cs"
                long long csharp2cuda_temp_4 = (swapped)[right];
#line 206 "GraphModule.cs"
                csharp2cuda_temp_3 = csharp2cuda_i32_from_bits(csharp2cuda_i64_shr(csharp2cuda_temp_4, 32));
#line 206 "GraphModule.cs"
            }
#line 206 "GraphModule.cs"
            else
#line 206 "GraphModule.cs"
            {
#line 206 "GraphModule.cs"
                csharp2cuda_temp_3 = 2147483647;
#line 206 "GraphModule.cs"
            }
#line 206 "GraphModule.cs"
            int high = csharp2cuda_temp_3;
            int csharp2cuda_temp_5;
#line 207 "GraphModule.cs"
            if (((low) < (high)))
#line 207 "GraphModule.cs"
            {
#line 207 "GraphModule.cs"
                csharp2cuda_temp_5 = low;
#line 207 "GraphModule.cs"
            }
#line 207 "GraphModule.cs"
            else
#line 207 "GraphModule.cs"
            {
#line 207 "GraphModule.cs"
                csharp2cuda_temp_5 = high;
#line 207 "GraphModule.cs"
            }
#line 207 "GraphModule.cs"
            int next = csharp2cuda_temp_5;
            int* csharp2cuda_temp_6 = &(count);
#line 208 "GraphModule.cs"
            int csharp2cuda_temp_7 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
#line 208 "GraphModule.cs"
            int* csharp2cuda_temp_8 = &((ids)[csharp2cuda_temp_7]);
#line 208 "GraphModule.cs"
            (*(csharp2cuda_temp_8) = next);
            while (true)
#line 209 "GraphModule.cs"
            {
#line 209 "GraphModule.cs"
                bool csharp2cuda_temp_9;
#line 209 "GraphModule.cs"
                if (((left) < (pair_count)))
#line 209 "GraphModule.cs"
                {
#line 209 "GraphModule.cs"
                    long long csharp2cuda_temp_10 = (pairs)[left];
#line 209 "GraphModule.cs"
                    csharp2cuda_temp_9 = ((csharp2cuda_i32_from_bits(csharp2cuda_i64_shr(csharp2cuda_temp_10, 32))) == (next));
#line 209 "GraphModule.cs"
                }
#line 209 "GraphModule.cs"
                else
#line 209 "GraphModule.cs"
                {
#line 209 "GraphModule.cs"
                    csharp2cuda_temp_9 = false;
#line 209 "GraphModule.cs"
                }
#line 209 "GraphModule.cs"
                if (!(csharp2cuda_temp_9))
#line 209 "GraphModule.cs"
                    break;
                int* csharp2cuda_temp_11 = &(left);
#line 210 "GraphModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
#line 209 "GraphModule.cs"
            }
#line 211 "GraphModule.cs"
            while (true)
#line 211 "GraphModule.cs"
            {
#line 211 "GraphModule.cs"
                bool csharp2cuda_temp_12;
#line 211 "GraphModule.cs"
                if (((right) < (pair_count)))
#line 211 "GraphModule.cs"
                {
#line 211 "GraphModule.cs"
                    long long csharp2cuda_temp_13 = (swapped)[right];
#line 211 "GraphModule.cs"
                    csharp2cuda_temp_12 = ((csharp2cuda_i32_from_bits(csharp2cuda_i64_shr(csharp2cuda_temp_13, 32))) == (next));
#line 211 "GraphModule.cs"
                }
#line 211 "GraphModule.cs"
                else
#line 211 "GraphModule.cs"
                {
#line 211 "GraphModule.cs"
                    csharp2cuda_temp_12 = false;
#line 211 "GraphModule.cs"
                }
#line 211 "GraphModule.cs"
                if (!(csharp2cuda_temp_12))
#line 211 "GraphModule.cs"
                    break;
                int* csharp2cuda_temp_14 = &(right);
#line 212 "GraphModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
#line 211 "GraphModule.cs"
            }
#line 204 "GraphModule.cs"
        }
#line 203 "GraphModule.cs"
    }
#line 214 "GraphModule.cs"
    return count;
#line 199 "GraphModule.cs"
}

#line 345 "GraphModule.cs"
__device__ int mathblocks_graph_find(int* parent, int vertex)
#line 347 "GraphModule.cs"
{
    while (true)
#line 348 "GraphModule.cs"
    {
#line 348 "GraphModule.cs"
        int csharp2cuda_temp_0 = (parent)[vertex];
#line 348 "GraphModule.cs"
        if (!(((csharp2cuda_temp_0) != (vertex))))
#line 348 "GraphModule.cs"
            break;
        {
            int* csharp2cuda_temp_1 = &((parent)[vertex]);
#line 350 "GraphModule.cs"
            int csharp2cuda_temp_2 = (parent)[vertex];
#line 350 "GraphModule.cs"
            int csharp2cuda_temp_3 = (parent)[csharp2cuda_temp_2];
#line 350 "GraphModule.cs"
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_3);
            int* csharp2cuda_temp_4 = &(vertex);
#line 351 "GraphModule.cs"
            int csharp2cuda_temp_5 = (parent)[vertex];
#line 351 "GraphModule.cs"
            (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 349 "GraphModule.cs"
        }
#line 348 "GraphModule.cs"
    }
#line 353 "GraphModule.cs"
    return vertex;
#line 347 "GraphModule.cs"
}

#line 146 "GraphModule.cs"
__device__ int mathblocks_graph_id_position(const int* ids, int count, int value)
#line 148 "GraphModule.cs"
{
    int low = 0;
    int high = csharp2cuda_i32_sub(count, 1);
    while (true)
#line 151 "GraphModule.cs"
    {
#line 151 "GraphModule.cs"
        if (!(((low) < (high))))
#line 151 "GraphModule.cs"
            break;
        {
            int csharp2cuda_temp_0 = csharp2cuda_i32_div(csharp2cuda_i32_sub(high, low), 2);
#line 153 "GraphModule.cs"
            int middle = csharp2cuda_i32_add(low, csharp2cuda_temp_0);
            int csharp2cuda_temp_1 = (ids)[middle];
#line 154 "GraphModule.cs"
            if (((csharp2cuda_temp_1) < (value)))
#line 154 "GraphModule.cs"
            {
                int* csharp2cuda_temp_2 = &(low);
#line 155 "GraphModule.cs"
                (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(middle, 1));
#line 154 "GraphModule.cs"
            }
#line 154 "GraphModule.cs"
            else
#line 154 "GraphModule.cs"
            {
#line 157 "GraphModule.cs"
                int* csharp2cuda_temp_3 = &(high);
#line 157 "GraphModule.cs"
                (*(csharp2cuda_temp_3) = middle);
#line 154 "GraphModule.cs"
            }
#line 152 "GraphModule.cs"
        }
#line 151 "GraphModule.cs"
    }
#line 159 "GraphModule.cs"
    return low;
#line 148 "GraphModule.cs"
}

#line 74 "GraphModule.cs"
__device__ void mathblocks_graph_sort_edges(MathBlockGraphKernelEdge* edges, MathBlockGraphKernelEdge* buffer, int count)
#line 76 "GraphModule.cs"
{
    MathBlockGraphKernelEdge* source = edges;
    MathBlockGraphKernelEdge* target = buffer;
    {
#line 79 "GraphModule.cs"
        int width = 1;
#line 79 "GraphModule.cs"
        while (true)
#line 79 "GraphModule.cs"
        {
#line 79 "GraphModule.cs"
            if (!(((width) < (count))))
#line 79 "GraphModule.cs"
                break;
            {
                {
#line 81 "GraphModule.cs"
                    int start = 0;
#line 81 "GraphModule.cs"
                    while (true)
#line 81 "GraphModule.cs"
                    {
#line 81 "GraphModule.cs"
                        if (!(((start) < (count))))
#line 81 "GraphModule.cs"
                            break;
                        {
                            int csharp2cuda_temp_4;
#line 83 "GraphModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
#line 83 "GraphModule.cs"
                            {
#line 83 "GraphModule.cs"
                                csharp2cuda_temp_4 = csharp2cuda_i32_add(start, width);
#line 83 "GraphModule.cs"
                            }
#line 83 "GraphModule.cs"
                            else
#line 83 "GraphModule.cs"
                            {
#line 83 "GraphModule.cs"
                                csharp2cuda_temp_4 = count;
#line 83 "GraphModule.cs"
                            }
#line 83 "GraphModule.cs"
                            int middle = csharp2cuda_temp_4;
                            int csharp2cuda_temp_5;
#line 84 "GraphModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
#line 84 "GraphModule.cs"
                            {
#line 84 "GraphModule.cs"
                                csharp2cuda_temp_5 = csharp2cuda_i32_add(middle, width);
#line 84 "GraphModule.cs"
                            }
#line 84 "GraphModule.cs"
                            else
#line 84 "GraphModule.cs"
                            {
#line 84 "GraphModule.cs"
                                csharp2cuda_temp_5 = count;
#line 84 "GraphModule.cs"
                            }
#line 84 "GraphModule.cs"
                            int end = csharp2cuda_temp_5;
                            int left = start;
                            int right = middle;
                            int position = start;
                            while (true)
#line 88 "GraphModule.cs"
                            {
#line 88 "GraphModule.cs"
                                bool csharp2cuda_temp_6;
#line 88 "GraphModule.cs"
                                if (((left) < (middle)))
#line 88 "GraphModule.cs"
                                {
#line 88 "GraphModule.cs"
                                    csharp2cuda_temp_6 = ((right) < (end));
#line 88 "GraphModule.cs"
                                }
#line 88 "GraphModule.cs"
                                else
#line 88 "GraphModule.cs"
                                {
#line 88 "GraphModule.cs"
                                    csharp2cuda_temp_6 = false;
#line 88 "GraphModule.cs"
                                }
#line 88 "GraphModule.cs"
                                if (!(csharp2cuda_temp_6))
#line 88 "GraphModule.cs"
                                    break;
                                {
                                    MathBlockGraphKernelEdge* csharp2cuda_temp_7 = &((source)[right]);
#line 90 "GraphModule.cs"
                                    MathBlockGraphKernelEdge* csharp2cuda_temp_8 = &((source)[left]);
#line 90 "GraphModule.cs"
                                    if (mathblocks_graph_edge_less(csharp2cuda_temp_7, csharp2cuda_temp_8))
#line 90 "GraphModule.cs"
                                    {
                                        int* csharp2cuda_temp_9 = &(position);
#line 91 "GraphModule.cs"
                                        int csharp2cuda_temp_10 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
#line 91 "GraphModule.cs"
                                        MathBlockGraphKernelEdge* csharp2cuda_temp_11 = &((target)[csharp2cuda_temp_10]);
#line 91 "GraphModule.cs"
                                        int* csharp2cuda_temp_12 = &(right);
#line 91 "GraphModule.cs"
                                        int csharp2cuda_temp_13 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 91 "GraphModule.cs"
                                        MathBlockGraphKernelEdge csharp2cuda_temp_14 = (source)[csharp2cuda_temp_13];
#line 91 "GraphModule.cs"
                                        (*(csharp2cuda_temp_11) = csharp2cuda_temp_14);
#line 90 "GraphModule.cs"
                                    }
#line 90 "GraphModule.cs"
                                    else
#line 90 "GraphModule.cs"
                                    {
#line 93 "GraphModule.cs"
                                        int* csharp2cuda_temp_15 = &(position);
#line 93 "GraphModule.cs"
                                        int csharp2cuda_temp_16 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
#line 93 "GraphModule.cs"
                                        MathBlockGraphKernelEdge* csharp2cuda_temp_17 = &((target)[csharp2cuda_temp_16]);
#line 93 "GraphModule.cs"
                                        int* csharp2cuda_temp_18 = &(left);
#line 93 "GraphModule.cs"
                                        int csharp2cuda_temp_19 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
#line 93 "GraphModule.cs"
                                        MathBlockGraphKernelEdge csharp2cuda_temp_20 = (source)[csharp2cuda_temp_19];
#line 93 "GraphModule.cs"
                                        (*(csharp2cuda_temp_17) = csharp2cuda_temp_20);
#line 90 "GraphModule.cs"
                                    }
#line 89 "GraphModule.cs"
                                }
#line 88 "GraphModule.cs"
                            }
#line 95 "GraphModule.cs"
                            while (true)
#line 95 "GraphModule.cs"
                            {
#line 95 "GraphModule.cs"
                                if (!(((left) < (middle))))
#line 95 "GraphModule.cs"
                                    break;
                                int* csharp2cuda_temp_21 = &(position);
#line 96 "GraphModule.cs"
                                int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 96 "GraphModule.cs"
                                MathBlockGraphKernelEdge* csharp2cuda_temp_23 = &((target)[csharp2cuda_temp_22]);
#line 96 "GraphModule.cs"
                                int* csharp2cuda_temp_24 = &(left);
#line 96 "GraphModule.cs"
                                int csharp2cuda_temp_25 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
#line 96 "GraphModule.cs"
                                MathBlockGraphKernelEdge csharp2cuda_temp_26 = (source)[csharp2cuda_temp_25];
#line 96 "GraphModule.cs"
                                (*(csharp2cuda_temp_23) = csharp2cuda_temp_26);
#line 95 "GraphModule.cs"
                            }
#line 97 "GraphModule.cs"
                            while (true)
#line 97 "GraphModule.cs"
                            {
#line 97 "GraphModule.cs"
                                if (!(((right) < (end))))
#line 97 "GraphModule.cs"
                                    break;
                                int* csharp2cuda_temp_27 = &(position);
#line 98 "GraphModule.cs"
                                int csharp2cuda_temp_28 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 98 "GraphModule.cs"
                                MathBlockGraphKernelEdge* csharp2cuda_temp_29 = &((target)[csharp2cuda_temp_28]);
#line 98 "GraphModule.cs"
                                int* csharp2cuda_temp_30 = &(right);
#line 98 "GraphModule.cs"
                                int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 98 "GraphModule.cs"
                                MathBlockGraphKernelEdge csharp2cuda_temp_32 = (source)[csharp2cuda_temp_31];
#line 98 "GraphModule.cs"
                                (*(csharp2cuda_temp_29) = csharp2cuda_temp_32);
#line 97 "GraphModule.cs"
                            }
#line 82 "GraphModule.cs"
                        }
#line 81 "GraphModule.cs"
                        int* csharp2cuda_temp_2 = &(start);
#line 81 "GraphModule.cs"
                        int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 81 "GraphModule.cs"
                        (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_add(width, width)));
#line 81 "GraphModule.cs"
                    }
#line 81 "GraphModule.cs"
                }
#line 100 "GraphModule.cs"
                MathBlockGraphKernelEdge* sorted = target;
                MathBlockGraphKernelEdge** csharp2cuda_temp_33 = &(target);
#line 101 "GraphModule.cs"
                (*(csharp2cuda_temp_33) = source);
                MathBlockGraphKernelEdge** csharp2cuda_temp_34 = &(source);
#line 102 "GraphModule.cs"
                (*(csharp2cuda_temp_34) = sorted);
#line 80 "GraphModule.cs"
            }
#line 79 "GraphModule.cs"
            int* csharp2cuda_temp_0 = &(width);
#line 79 "GraphModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 79 "GraphModule.cs"
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, width));
#line 79 "GraphModule.cs"
        }
#line 79 "GraphModule.cs"
    }
#line 104 "GraphModule.cs"
    if (((((void*)(source))) != (((void*)(edges)))))
#line 104 "GraphModule.cs"
    {
        {
#line 105 "GraphModule.cs"
            int index = 0;
#line 105 "GraphModule.cs"
            while (true)
#line 105 "GraphModule.cs"
            {
#line 105 "GraphModule.cs"
                if (!(((index) < (count))))
#line 105 "GraphModule.cs"
                    break;
                MathBlockGraphKernelEdge* csharp2cuda_temp_36 = &((edges)[index]);
#line 106 "GraphModule.cs"
                MathBlockGraphKernelEdge csharp2cuda_temp_37 = (source)[index];
#line 106 "GraphModule.cs"
                (*(csharp2cuda_temp_36) = csharp2cuda_temp_37);
#line 105 "GraphModule.cs"
                int* csharp2cuda_temp_35 = &(index);
#line 105 "GraphModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
#line 105 "GraphModule.cs"
            }
#line 105 "GraphModule.cs"
        }
#line 104 "GraphModule.cs"
    }
#line 76 "GraphModule.cs"
}

#line 110 "GraphModule.cs"
__device__ void mathblocks_graph_sort_keys(long long* keys, long long* buffer, int count)
#line 112 "GraphModule.cs"
{
    long long* source = keys;
    long long* target = buffer;
    {
#line 115 "GraphModule.cs"
        int width = 1;
#line 115 "GraphModule.cs"
        while (true)
#line 115 "GraphModule.cs"
        {
#line 115 "GraphModule.cs"
            if (!(((width) < (count))))
#line 115 "GraphModule.cs"
                break;
            {
                {
#line 117 "GraphModule.cs"
                    int start = 0;
#line 117 "GraphModule.cs"
                    while (true)
#line 117 "GraphModule.cs"
                    {
#line 117 "GraphModule.cs"
                        if (!(((start) < (count))))
#line 117 "GraphModule.cs"
                            break;
                        {
                            int csharp2cuda_temp_4;
#line 119 "GraphModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
#line 119 "GraphModule.cs"
                            {
#line 119 "GraphModule.cs"
                                csharp2cuda_temp_4 = csharp2cuda_i32_add(start, width);
#line 119 "GraphModule.cs"
                            }
#line 119 "GraphModule.cs"
                            else
#line 119 "GraphModule.cs"
                            {
#line 119 "GraphModule.cs"
                                csharp2cuda_temp_4 = count;
#line 119 "GraphModule.cs"
                            }
#line 119 "GraphModule.cs"
                            int middle = csharp2cuda_temp_4;
                            int csharp2cuda_temp_5;
#line 120 "GraphModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
#line 120 "GraphModule.cs"
                            {
#line 120 "GraphModule.cs"
                                csharp2cuda_temp_5 = csharp2cuda_i32_add(middle, width);
#line 120 "GraphModule.cs"
                            }
#line 120 "GraphModule.cs"
                            else
#line 120 "GraphModule.cs"
                            {
#line 120 "GraphModule.cs"
                                csharp2cuda_temp_5 = count;
#line 120 "GraphModule.cs"
                            }
#line 120 "GraphModule.cs"
                            int end = csharp2cuda_temp_5;
                            int left = start;
                            int right = middle;
                            int position = start;
                            while (true)
#line 124 "GraphModule.cs"
                            {
#line 124 "GraphModule.cs"
                                bool csharp2cuda_temp_6;
#line 124 "GraphModule.cs"
                                if (((left) < (middle)))
#line 124 "GraphModule.cs"
                                {
#line 124 "GraphModule.cs"
                                    csharp2cuda_temp_6 = ((right) < (end));
#line 124 "GraphModule.cs"
                                }
#line 124 "GraphModule.cs"
                                else
#line 124 "GraphModule.cs"
                                {
#line 124 "GraphModule.cs"
                                    csharp2cuda_temp_6 = false;
#line 124 "GraphModule.cs"
                                }
#line 124 "GraphModule.cs"
                                if (!(csharp2cuda_temp_6))
#line 124 "GraphModule.cs"
                                    break;
                                {
                                    long long csharp2cuda_temp_7 = (source)[right];
#line 126 "GraphModule.cs"
                                    long long csharp2cuda_temp_8 = (source)[left];
#line 126 "GraphModule.cs"
                                    if (((csharp2cuda_temp_7) < (csharp2cuda_temp_8)))
#line 126 "GraphModule.cs"
                                    {
                                        int* csharp2cuda_temp_9 = &(position);
#line 127 "GraphModule.cs"
                                        int csharp2cuda_temp_10 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
#line 127 "GraphModule.cs"
                                        long long* csharp2cuda_temp_11 = &((target)[csharp2cuda_temp_10]);
#line 127 "GraphModule.cs"
                                        int* csharp2cuda_temp_12 = &(right);
#line 127 "GraphModule.cs"
                                        int csharp2cuda_temp_13 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 127 "GraphModule.cs"
                                        long long csharp2cuda_temp_14 = (source)[csharp2cuda_temp_13];
#line 127 "GraphModule.cs"
                                        (*(csharp2cuda_temp_11) = csharp2cuda_temp_14);
#line 126 "GraphModule.cs"
                                    }
#line 126 "GraphModule.cs"
                                    else
#line 126 "GraphModule.cs"
                                    {
#line 129 "GraphModule.cs"
                                        int* csharp2cuda_temp_15 = &(position);
#line 129 "GraphModule.cs"
                                        int csharp2cuda_temp_16 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
#line 129 "GraphModule.cs"
                                        long long* csharp2cuda_temp_17 = &((target)[csharp2cuda_temp_16]);
#line 129 "GraphModule.cs"
                                        int* csharp2cuda_temp_18 = &(left);
#line 129 "GraphModule.cs"
                                        int csharp2cuda_temp_19 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
#line 129 "GraphModule.cs"
                                        long long csharp2cuda_temp_20 = (source)[csharp2cuda_temp_19];
#line 129 "GraphModule.cs"
                                        (*(csharp2cuda_temp_17) = csharp2cuda_temp_20);
#line 126 "GraphModule.cs"
                                    }
#line 125 "GraphModule.cs"
                                }
#line 124 "GraphModule.cs"
                            }
#line 131 "GraphModule.cs"
                            while (true)
#line 131 "GraphModule.cs"
                            {
#line 131 "GraphModule.cs"
                                if (!(((left) < (middle))))
#line 131 "GraphModule.cs"
                                    break;
                                int* csharp2cuda_temp_21 = &(position);
#line 132 "GraphModule.cs"
                                int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 132 "GraphModule.cs"
                                long long* csharp2cuda_temp_23 = &((target)[csharp2cuda_temp_22]);
#line 132 "GraphModule.cs"
                                int* csharp2cuda_temp_24 = &(left);
#line 132 "GraphModule.cs"
                                int csharp2cuda_temp_25 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
#line 132 "GraphModule.cs"
                                long long csharp2cuda_temp_26 = (source)[csharp2cuda_temp_25];
#line 132 "GraphModule.cs"
                                (*(csharp2cuda_temp_23) = csharp2cuda_temp_26);
#line 131 "GraphModule.cs"
                            }
#line 133 "GraphModule.cs"
                            while (true)
#line 133 "GraphModule.cs"
                            {
#line 133 "GraphModule.cs"
                                if (!(((right) < (end))))
#line 133 "GraphModule.cs"
                                    break;
                                int* csharp2cuda_temp_27 = &(position);
#line 134 "GraphModule.cs"
                                int csharp2cuda_temp_28 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 134 "GraphModule.cs"
                                long long* csharp2cuda_temp_29 = &((target)[csharp2cuda_temp_28]);
#line 134 "GraphModule.cs"
                                int* csharp2cuda_temp_30 = &(right);
#line 134 "GraphModule.cs"
                                int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 134 "GraphModule.cs"
                                long long csharp2cuda_temp_32 = (source)[csharp2cuda_temp_31];
#line 134 "GraphModule.cs"
                                (*(csharp2cuda_temp_29) = csharp2cuda_temp_32);
#line 133 "GraphModule.cs"
                            }
#line 118 "GraphModule.cs"
                        }
#line 117 "GraphModule.cs"
                        int* csharp2cuda_temp_2 = &(start);
#line 117 "GraphModule.cs"
                        int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 117 "GraphModule.cs"
                        (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_add(width, width)));
#line 117 "GraphModule.cs"
                    }
#line 117 "GraphModule.cs"
                }
#line 136 "GraphModule.cs"
                long long* sorted = target;
                long long** csharp2cuda_temp_33 = &(target);
#line 137 "GraphModule.cs"
                (*(csharp2cuda_temp_33) = source);
                long long** csharp2cuda_temp_34 = &(source);
#line 138 "GraphModule.cs"
                (*(csharp2cuda_temp_34) = sorted);
#line 116 "GraphModule.cs"
            }
#line 115 "GraphModule.cs"
            int* csharp2cuda_temp_0 = &(width);
#line 115 "GraphModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 115 "GraphModule.cs"
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, width));
#line 115 "GraphModule.cs"
        }
#line 115 "GraphModule.cs"
    }
#line 140 "GraphModule.cs"
    if (((((void*)(source))) != (((void*)(keys)))))
#line 140 "GraphModule.cs"
    {
        {
#line 141 "GraphModule.cs"
            int index = 0;
#line 141 "GraphModule.cs"
            while (true)
#line 141 "GraphModule.cs"
            {
#line 141 "GraphModule.cs"
                if (!(((index) < (count))))
#line 141 "GraphModule.cs"
                    break;
                long long* csharp2cuda_temp_36 = &((keys)[index]);
#line 142 "GraphModule.cs"
                long long csharp2cuda_temp_37 = (source)[index];
#line 142 "GraphModule.cs"
                (*(csharp2cuda_temp_36) = csharp2cuda_temp_37);
#line 141 "GraphModule.cs"
                int* csharp2cuda_temp_35 = &(index);
#line 141 "GraphModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
#line 141 "GraphModule.cs"
            }
#line 141 "GraphModule.cs"
        }
#line 140 "GraphModule.cs"
    }
#line 112 "GraphModule.cs"
}

#line 220 "GraphModule.cs"
__device__ long long mathblocks_graph_triangle_count(
    const MathBlockGraphKernelEdge* edges,
    int edge_count,
    long long* scratch)
#line 225 "GraphModule.cs"
{
    long long* pairs = scratch;
    long long* buffer = csharp2cuda_pointer_add(pairs, edge_count);
    long long* swapped = csharp2cuda_pointer_add(buffer, edge_count);
    int pair_count = mathblocks_graph_connected_pairs(edges, edge_count, pairs, buffer);
    {
#line 230 "GraphModule.cs"
        int index = 0;
#line 230 "GraphModule.cs"
        while (true)
#line 230 "GraphModule.cs"
        {
#line 230 "GraphModule.cs"
            if (!(((index) < (pair_count))))
#line 230 "GraphModule.cs"
                break;
            long long* csharp2cuda_temp_1 = &((swapped)[index]);
#line 231 "GraphModule.cs"
            long long csharp2cuda_temp_2 = (pairs)[index];
#line 231 "GraphModule.cs"
            long long csharp2cuda_temp_3 = (pairs)[index];
#line 231 "GraphModule.cs"
            (*(csharp2cuda_temp_1) = csharp2cuda_i64_add(csharp2cuda_i64_shl(csharp2cuda_i64_and(csharp2cuda_temp_2, 4294967295LL), 32), csharp2cuda_i64_shr(csharp2cuda_temp_3, 32)));
#line 230 "GraphModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 230 "GraphModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 230 "GraphModule.cs"
        }
#line 230 "GraphModule.cs"
    }
#line 232 "GraphModule.cs"
    mathblocks_graph_sort_keys(swapped, buffer, pair_count);
    int* ids = ((int*)(buffer));
    int id_count = mathblocks_graph_end_ids(pairs, swapped, pair_count, ids);
#line 236 "GraphModule.cs"
    int* degrees = ((int*)(swapped));
    {
#line 237 "GraphModule.cs"
        int vertex = 0;
#line 237 "GraphModule.cs"
        while (true)
#line 237 "GraphModule.cs"
        {
#line 237 "GraphModule.cs"
            if (!(((vertex) <= (id_count))))
#line 237 "GraphModule.cs"
                break;
            int* csharp2cuda_temp_5 = &((degrees)[vertex]);
#line 238 "GraphModule.cs"
            (*(csharp2cuda_temp_5) = 0);
#line 237 "GraphModule.cs"
            int* csharp2cuda_temp_4 = &(vertex);
#line 237 "GraphModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
#line 237 "GraphModule.cs"
        }
#line 237 "GraphModule.cs"
    }
#line 239 "GraphModule.cs"
    {
#line 239 "GraphModule.cs"
        int index = 0;
#line 239 "GraphModule.cs"
        while (true)
#line 239 "GraphModule.cs"
        {
#line 239 "GraphModule.cs"
            if (!(((index) < (pair_count))))
#line 239 "GraphModule.cs"
                break;
            {
                long long csharp2cuda_temp_7 = (pairs)[index];
#line 241 "GraphModule.cs"
                int one = mathblocks_graph_id_position(ids, id_count, csharp2cuda_i32_from_bits(csharp2cuda_i64_shr(csharp2cuda_temp_7, 32)));
                long long csharp2cuda_temp_8 = (pairs)[index];
#line 242 "GraphModule.cs"
                int two = mathblocks_graph_id_position(ids, id_count, csharp2cuda_i32_from_bits(csharp2cuda_i64_and(csharp2cuda_temp_8, 4294967295LL)));
                long long* csharp2cuda_temp_9 = &((pairs)[index]);
#line 243 "GraphModule.cs"
                (*(csharp2cuda_temp_9) = csharp2cuda_i64_add(csharp2cuda_i64_shl(((long long)(one)), 32), ((long long)(two))));
                int* csharp2cuda_temp_10 = &((degrees)[one]);
#line 244 "GraphModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_10));
                int* csharp2cuda_temp_11 = &((degrees)[two]);
#line 245 "GraphModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
#line 240 "GraphModule.cs"
            }
#line 239 "GraphModule.cs"
            int* csharp2cuda_temp_6 = &(index);
#line 239 "GraphModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
#line 239 "GraphModule.cs"
        }
#line 239 "GraphModule.cs"
    }
#line 247 "GraphModule.cs"
    {
#line 247 "GraphModule.cs"
        int index = 0;
#line 247 "GraphModule.cs"
        while (true)
#line 247 "GraphModule.cs"
        {
#line 247 "GraphModule.cs"
            if (!(((index) < (pair_count))))
#line 247 "GraphModule.cs"
                break;
            {
                long long csharp2cuda_temp_13 = (pairs)[index];
#line 249 "GraphModule.cs"
                int one = csharp2cuda_i32_from_bits(csharp2cuda_i64_shr(csharp2cuda_temp_13, 32));
                long long csharp2cuda_temp_14 = (pairs)[index];
#line 250 "GraphModule.cs"
                int two = csharp2cuda_i32_from_bits(csharp2cuda_i64_and(csharp2cuda_temp_14, 4294967295LL));
                int csharp2cuda_temp_15 = (degrees)[one];
#line 251 "GraphModule.cs"
                int csharp2cuda_temp_16 = (degrees)[two];
#line 251 "GraphModule.cs"
                if (((csharp2cuda_temp_15) > (csharp2cuda_temp_16)))
#line 251 "GraphModule.cs"
                {
                    long long* csharp2cuda_temp_17 = &((pairs)[index]);
#line 252 "GraphModule.cs"
                    (*(csharp2cuda_temp_17) = csharp2cuda_i64_add(csharp2cuda_i64_shl(((long long)(two)), 32), ((long long)(one))));
#line 251 "GraphModule.cs"
                }
#line 248 "GraphModule.cs"
            }
#line 247 "GraphModule.cs"
            int* csharp2cuda_temp_12 = &(index);
#line 247 "GraphModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 247 "GraphModule.cs"
        }
#line 247 "GraphModule.cs"
    }
#line 255 "GraphModule.cs"
    mathblocks_graph_sort_keys(pairs, buffer, pair_count);
#line 257 "GraphModule.cs"
    int* starts = degrees;
    {
#line 258 "GraphModule.cs"
        int vertex = 0;
#line 258 "GraphModule.cs"
        while (true)
#line 258 "GraphModule.cs"
        {
#line 258 "GraphModule.cs"
            if (!(((vertex) <= (id_count))))
#line 258 "GraphModule.cs"
                break;
            int* csharp2cuda_temp_19 = &((starts)[vertex]);
#line 259 "GraphModule.cs"
            (*(csharp2cuda_temp_19) = 0);
#line 258 "GraphModule.cs"
            int* csharp2cuda_temp_18 = &(vertex);
#line 258 "GraphModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
#line 258 "GraphModule.cs"
        }
#line 258 "GraphModule.cs"
    }
#line 260 "GraphModule.cs"
    {
#line 260 "GraphModule.cs"
        int index = 0;
#line 260 "GraphModule.cs"
        while (true)
#line 260 "GraphModule.cs"
        {
#line 260 "GraphModule.cs"
            if (!(((index) < (pair_count))))
#line 260 "GraphModule.cs"
                break;
            long long csharp2cuda_temp_21 = (pairs)[index];
#line 261 "GraphModule.cs"
            int* csharp2cuda_temp_22 = &((starts)[csharp2cuda_i32_add(csharp2cuda_i32_from_bits(csharp2cuda_i64_shr(csharp2cuda_temp_21, 32)), 1)]);
#line 261 "GraphModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_22));
#line 260 "GraphModule.cs"
            int* csharp2cuda_temp_20 = &(index);
#line 260 "GraphModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_20));
#line 260 "GraphModule.cs"
        }
#line 260 "GraphModule.cs"
    }
#line 262 "GraphModule.cs"
    {
#line 262 "GraphModule.cs"
        int vertex = 0;
#line 262 "GraphModule.cs"
        while (true)
#line 262 "GraphModule.cs"
        {
#line 262 "GraphModule.cs"
            if (!(((vertex) < (id_count))))
#line 262 "GraphModule.cs"
                break;
            int* csharp2cuda_temp_24 = &((starts)[csharp2cuda_i32_add(vertex, 1)]);
#line 263 "GraphModule.cs"
            int csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
#line 263 "GraphModule.cs"
            int csharp2cuda_temp_26 = (starts)[vertex];
#line 263 "GraphModule.cs"
            (*(csharp2cuda_temp_24) = csharp2cuda_i32_add(csharp2cuda_temp_25, csharp2cuda_temp_26));
#line 262 "GraphModule.cs"
            int* csharp2cuda_temp_23 = &(vertex);
#line 262 "GraphModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_23));
#line 262 "GraphModule.cs"
        }
#line 262 "GraphModule.cs"
    }
#line 265 "GraphModule.cs"
    long long count = 0LL;
    {
#line 266 "GraphModule.cs"
        int index = 0;
#line 266 "GraphModule.cs"
        while (true)
#line 266 "GraphModule.cs"
        {
#line 266 "GraphModule.cs"
            if (!(((index) < (pair_count))))
#line 266 "GraphModule.cs"
                break;
            {
                long long csharp2cuda_temp_28 = (pairs)[index];
#line 268 "GraphModule.cs"
                int one = csharp2cuda_i32_from_bits(csharp2cuda_i64_shr(csharp2cuda_temp_28, 32));
                long long csharp2cuda_temp_29 = (pairs)[index];
#line 269 "GraphModule.cs"
                int two = csharp2cuda_i32_from_bits(csharp2cuda_i64_and(csharp2cuda_temp_29, 4294967295LL));
                int left = (starts)[one];
                int left_end = (starts)[csharp2cuda_i32_add(one, 1)];
                int right = (starts)[two];
                int right_end = (starts)[csharp2cuda_i32_add(two, 1)];
                while (true)
#line 274 "GraphModule.cs"
                {
#line 274 "GraphModule.cs"
                    bool csharp2cuda_temp_30;
#line 274 "GraphModule.cs"
                    if (((left) < (left_end)))
#line 274 "GraphModule.cs"
                    {
#line 274 "GraphModule.cs"
                        csharp2cuda_temp_30 = ((right) < (right_end));
#line 274 "GraphModule.cs"
                    }
#line 274 "GraphModule.cs"
                    else
#line 274 "GraphModule.cs"
                    {
#line 274 "GraphModule.cs"
                        csharp2cuda_temp_30 = false;
#line 274 "GraphModule.cs"
                    }
#line 274 "GraphModule.cs"
                    if (!(csharp2cuda_temp_30))
#line 274 "GraphModule.cs"
                        break;
                    {
                        long long csharp2cuda_temp_31 = (pairs)[left];
#line 276 "GraphModule.cs"
                        int left_neighbor = csharp2cuda_i32_from_bits(csharp2cuda_i64_and(csharp2cuda_temp_31, 4294967295LL));
                        long long csharp2cuda_temp_32 = (pairs)[right];
#line 277 "GraphModule.cs"
                        int right_neighbor = csharp2cuda_i32_from_bits(csharp2cuda_i64_and(csharp2cuda_temp_32, 4294967295LL));
                        if (((left_neighbor) == (right_neighbor)))
#line 278 "GraphModule.cs"
                        {
                            long long* csharp2cuda_temp_33 = &(count);
#line 279 "GraphModule.cs"
                            csharp2cuda_i64_post_increment(*(csharp2cuda_temp_33));
#line 278 "GraphModule.cs"
                        }
#line 280 "GraphModule.cs"
                        if (((left_neighbor) <= (right_neighbor)))
#line 280 "GraphModule.cs"
                        {
                            int* csharp2cuda_temp_34 = &(left);
#line 281 "GraphModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_34));
#line 280 "GraphModule.cs"
                        }
#line 282 "GraphModule.cs"
                        if (((left_neighbor) >= (right_neighbor)))
#line 282 "GraphModule.cs"
                        {
                            int* csharp2cuda_temp_35 = &(right);
#line 283 "GraphModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
#line 282 "GraphModule.cs"
                        }
#line 275 "GraphModule.cs"
                    }
#line 274 "GraphModule.cs"
                }
#line 267 "GraphModule.cs"
            }
#line 266 "GraphModule.cs"
            int* csharp2cuda_temp_27 = &(index);
#line 266 "GraphModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 266 "GraphModule.cs"
        }
#line 266 "GraphModule.cs"
    }
#line 286 "GraphModule.cs"
    return count;
#line 225 "GraphModule.cs"
}