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

#line 106 "MatrixModule.cs"
__device__ bool mathblocks_matrix_compatible(
    const MathBlockSlot* left,
    const MathBlockSlot* right);

#line 114 "MatrixModule.cs"
__device__ void mathblocks_matrix_copy(const float* source, float* destination, int count);

#line 138 "MatrixModule.cs"
__device__ float mathblocks_matrix_determinant(
    const float* source,
    int size,
    float* work);

#line 535 "MatrixModule.cs"
__device__ void mathblocks_matrix_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 283 "MatrixModule.cs"
__device__ bool mathblocks_matrix_is_positive_definite(
    const float* values,
    int size,
    float* lower);

#line 271 "MatrixModule.cs"
__device__ bool mathblocks_matrix_is_symmetric(const float* values, int rows, int columns);

#line 477 "MatrixModule.cs"
__device__ void mathblocks_matrix_multiply_square(
    const float* left,
    const float* right,
    int size,
    float* destination);

#line 321 "MatrixModule.cs"
__device__ float mathblocks_matrix_power_of_two_scale(float largest, int limit);

#line 443 "MatrixModule.cs"
__device__ int mathblocks_matrix_rank(const float* source, int rows, int columns, float* work);

#line 90 "MatrixModule.cs"
__device__ bool mathblocks_matrix_shape(MathBlockSlot* output, int rows, int columns);

#line 508 "MatrixModule.cs"
__device__ void mathblocks_matrix_submatrix_from_masks(
    const float* source,
    int source_columns,
    int row_mask,
    int column_mask,
    int order,
    float* destination);

#line 121 "MatrixModule.cs"
__device__ void mathblocks_matrix_swap_rows(
    float* values,
    int columns,
    int left,
    int right);

#line 346 "MatrixModule.cs"
__device__ bool mathblocks_matrix_symmetric_eigenvalues(
    const float* source,
    int size,
    float* work,
    float* eigenvalues,
    float* buffer);

#line 171 "MatrixModule.cs"
__device__ bool mathblocks_matrix_try_solve(
    const float* matrix,
    const float* right,
    int size,
    float* augmented,
    float* solution);

#line 221 "MatrixModule.cs"
__device__ bool mathblocks_matrix_try_solve_basis(
    const float* matrix,
    int size,
    int basis,
    float* augmented,
    float* solution);

#line 333 "MatrixModule.cs"
__device__ float mathblocks_matrix_values_scale(const float* values, int count, int limit);

#line 496 "MatrixModule.cs"
__device__ int mathblocks_pop_count(int value);

#line 106 "MatrixModule.cs"
__device__ bool mathblocks_matrix_compatible(
    const MathBlockSlot* left,
    const MathBlockSlot* right)
#line 110 "MatrixModule.cs"
{
    int csharp2cuda_temp_0 = (left)->rows;
#line 111 "MatrixModule.cs"
    int csharp2cuda_temp_1 = (right)->rows;
#line 111 "MatrixModule.cs"
    bool csharp2cuda_temp_2;
#line 111 "MatrixModule.cs"
    if (((csharp2cuda_temp_0) == (csharp2cuda_temp_1)))
#line 111 "MatrixModule.cs"
    {
#line 111 "MatrixModule.cs"
        int csharp2cuda_temp_3 = (left)->columns;
#line 111 "MatrixModule.cs"
        int csharp2cuda_temp_4 = (right)->columns;
#line 111 "MatrixModule.cs"
        csharp2cuda_temp_2 = ((csharp2cuda_temp_3) == (csharp2cuda_temp_4));
#line 111 "MatrixModule.cs"
    }
#line 111 "MatrixModule.cs"
    else
#line 111 "MatrixModule.cs"
    {
#line 111 "MatrixModule.cs"
        csharp2cuda_temp_2 = false;
#line 111 "MatrixModule.cs"
    }
#line 111 "MatrixModule.cs"
    return csharp2cuda_temp_2;
#line 110 "MatrixModule.cs"
}

#line 114 "MatrixModule.cs"
__device__ void mathblocks_matrix_copy(const float* source, float* destination, int count)
#line 116 "MatrixModule.cs"
{
    {
#line 117 "MatrixModule.cs"
        int index = 0;
#line 117 "MatrixModule.cs"
        while (true)
#line 117 "MatrixModule.cs"
        {
#line 117 "MatrixModule.cs"
            if (!(((index) < (count))))
#line 117 "MatrixModule.cs"
                break;
            float* csharp2cuda_temp_1 = &((destination)[index]);
#line 118 "MatrixModule.cs"
            float csharp2cuda_temp_2 = (source)[index];
#line 118 "MatrixModule.cs"
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 117 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 117 "MatrixModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 117 "MatrixModule.cs"
        }
#line 117 "MatrixModule.cs"
    }
#line 116 "MatrixModule.cs"
}

#line 138 "MatrixModule.cs"
__device__ float mathblocks_matrix_determinant(
    const float* source,
    int size,
    float* work)
#line 143 "MatrixModule.cs"
{
    mathblocks_matrix_copy(source, work, csharp2cuda_i32_mul(size, size));
    float determinant = 1.0f;
    {
#line 146 "MatrixModule.cs"
        int pivot = 0;
#line 146 "MatrixModule.cs"
        while (true)
#line 146 "MatrixModule.cs"
        {
#line 146 "MatrixModule.cs"
            if (!(((pivot) < (size))))
#line 146 "MatrixModule.cs"
                break;
            {
                int pivot_row = pivot;
                {
#line 149 "MatrixModule.cs"
                    int row = csharp2cuda_i32_add(pivot, 1);
#line 149 "MatrixModule.cs"
                    while (true)
#line 149 "MatrixModule.cs"
                    {
#line 149 "MatrixModule.cs"
                        if (!(((row) < (size))))
#line 149 "MatrixModule.cs"
                            break;
                        float csharp2cuda_temp_2 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), pivot)];
#line 150 "MatrixModule.cs"
                        float csharp2cuda_temp_3 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot)];
#line 150 "MatrixModule.cs"
                        if (((fabsf(csharp2cuda_temp_2)) > (fabsf(csharp2cuda_temp_3))))
#line 150 "MatrixModule.cs"
                        {
                            int* csharp2cuda_temp_4 = &(pivot_row);
#line 151 "MatrixModule.cs"
                            (*(csharp2cuda_temp_4) = row);
#line 150 "MatrixModule.cs"
                        }
#line 149 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(row);
#line 149 "MatrixModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 149 "MatrixModule.cs"
                    }
#line 149 "MatrixModule.cs"
                }
#line 152 "MatrixModule.cs"
                float csharp2cuda_temp_5 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot)];
#line 152 "MatrixModule.cs"
                if (((csharp2cuda_temp_5) == (0.0f)))
#line 152 "MatrixModule.cs"
                {
                    return 0.0f;
#line 152 "MatrixModule.cs"
                }
#line 154 "MatrixModule.cs"
                if (((pivot_row) != (pivot)))
                {
                    mathblocks_matrix_swap_rows(work, size, pivot, pivot_row);
                    float* csharp2cuda_temp_6 = &(determinant);
#line 157 "MatrixModule.cs"
                    (*(csharp2cuda_temp_6) = (-(determinant)));
#line 155 "MatrixModule.cs"
                }
#line 159 "MatrixModule.cs"
                float diagonal = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, size), pivot)];
                float* csharp2cuda_temp_7 = &(determinant);
#line 160 "MatrixModule.cs"
                float csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
#line 160 "MatrixModule.cs"
                (*(csharp2cuda_temp_7) = __fmul_rn(csharp2cuda_temp_8, diagonal));
                {
#line 161 "MatrixModule.cs"
                    int row = csharp2cuda_i32_add(pivot, 1);
#line 161 "MatrixModule.cs"
                    while (true)
#line 161 "MatrixModule.cs"
                    {
#line 161 "MatrixModule.cs"
                        if (!(((row) < (size))))
#line 161 "MatrixModule.cs"
                            break;
                        {
                            float csharp2cuda_temp_10 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), pivot)];
#line 163 "MatrixModule.cs"
                            float scale = __fdiv_rn(csharp2cuda_temp_10, diagonal);
                            {
#line 164 "MatrixModule.cs"
                                int column = csharp2cuda_i32_add(pivot, 1);
#line 164 "MatrixModule.cs"
                                while (true)
#line 164 "MatrixModule.cs"
                                {
#line 164 "MatrixModule.cs"
                                    if (!(((column) < (size))))
#line 164 "MatrixModule.cs"
                                        break;
                                    float* csharp2cuda_temp_12 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
#line 165 "MatrixModule.cs"
                                    float csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
#line 165 "MatrixModule.cs"
                                    float csharp2cuda_temp_14 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, size), column)];
#line 165 "MatrixModule.cs"
                                    (*(csharp2cuda_temp_12) = __fsub_rn(csharp2cuda_temp_13, __fmul_rn(scale, csharp2cuda_temp_14)));
#line 164 "MatrixModule.cs"
                                    int* csharp2cuda_temp_11 = &(column);
#line 164 "MatrixModule.cs"
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
#line 164 "MatrixModule.cs"
                                }
#line 164 "MatrixModule.cs"
                            }
#line 162 "MatrixModule.cs"
                        }
#line 161 "MatrixModule.cs"
                        int* csharp2cuda_temp_9 = &(row);
#line 161 "MatrixModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
#line 161 "MatrixModule.cs"
                    }
#line 161 "MatrixModule.cs"
                }
#line 147 "MatrixModule.cs"
            }
#line 146 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(pivot);
#line 146 "MatrixModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 146 "MatrixModule.cs"
        }
#line 146 "MatrixModule.cs"
    }
#line 168 "MatrixModule.cs"
    return determinant;
#line 143 "MatrixModule.cs"
}

#line 535 "MatrixModule.cs"
__device__ void mathblocks_matrix_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 541 "MatrixModule.cs"
{
    int thread = threadIdx.x;
    MathBlockSlot* csharp2cuda_temp_0;
#line 543 "MatrixModule.cs"
    if (((input_count) > (0)))
#line 543 "MatrixModule.cs"
    {
#line 543 "MatrixModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
#line 543 "MatrixModule.cs"
    }
#line 543 "MatrixModule.cs"
    else
#line 543 "MatrixModule.cs"
    {
#line 543 "MatrixModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
#line 543 "MatrixModule.cs"
    }
#line 543 "MatrixModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
    MathBlockSlot* csharp2cuda_temp_1;
#line 544 "MatrixModule.cs"
    if (((input_count) > (1)))
#line 544 "MatrixModule.cs"
    {
#line 544 "MatrixModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
#line 544 "MatrixModule.cs"
    }
#line 544 "MatrixModule.cs"
    else
#line 544 "MatrixModule.cs"
    {
#line 544 "MatrixModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
#line 544 "MatrixModule.cs"
    }
#line 544 "MatrixModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
    MathBlockSlot* csharp2cuda_temp_2;
#line 545 "MatrixModule.cs"
    if (((input_count) > (2)))
#line 545 "MatrixModule.cs"
    {
#line 545 "MatrixModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
#line 545 "MatrixModule.cs"
    }
#line 545 "MatrixModule.cs"
    else
#line 545 "MatrixModule.cs"
    {
#line 545 "MatrixModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
#line 545 "MatrixModule.cs"
    }
#line 545 "MatrixModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
    if (((thread) == (0)))
    {
        float* csharp2cuda_temp_3 = &((output)->scalar_value);
#line 548 "MatrixModule.cs"
        (*(csharp2cuda_temp_3) = 0.0f);
        int* csharp2cuda_temp_4 = &((output)->boolean_value);
#line 549 "MatrixModule.cs"
        (*(csharp2cuda_temp_4) = 0);
        int* csharp2cuda_temp_5 = &((output)->rows);
#line 550 "MatrixModule.cs"
        (*(csharp2cuda_temp_5) = 0);
        int* csharp2cuda_temp_6 = &((output)->count);
#line 551 "MatrixModule.cs"
        (*(csharp2cuda_temp_6) = 0);
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 552 "MatrixModule.cs"
        (*(csharp2cuda_temp_7) = 1);
        {
#line 553 "MatrixModule.cs"
            int index = 0;
#line 553 "MatrixModule.cs"
            while (true)
#line 553 "MatrixModule.cs"
            {
#line 553 "MatrixModule.cs"
                if (!(((index) < (input_count))))
#line 553 "MatrixModule.cs"
                    break;
                MathBlockSlot* csharp2cuda_temp_9 = (inputs)[index];
#line 554 "MatrixModule.cs"
                bool csharp2cuda_temp_10;
#line 554 "MatrixModule.cs"
                if (!(((((void*)(csharp2cuda_temp_9))) == (((void*)(nullptr))))))
#line 554 "MatrixModule.cs"
                {
#line 554 "MatrixModule.cs"
                    MathBlockSlot* csharp2cuda_temp_11 = (inputs)[index];
#line 554 "MatrixModule.cs"
                    bool csharp2cuda_temp_12 = (csharp2cuda_temp_11)->valid;
#line 554 "MatrixModule.cs"
                    csharp2cuda_temp_10 = (!(csharp2cuda_temp_12));
#line 554 "MatrixModule.cs"
                }
#line 554 "MatrixModule.cs"
                else
#line 554 "MatrixModule.cs"
                {
#line 554 "MatrixModule.cs"
                    csharp2cuda_temp_10 = true;
#line 554 "MatrixModule.cs"
                }
#line 554 "MatrixModule.cs"
                if (csharp2cuda_temp_10)
#line 554 "MatrixModule.cs"
                {
#line 554 "MatrixModule.cs"
                    int* csharp2cuda_temp_13 = &((output)->valid);
#line 554 "MatrixModule.cs"
                    (*(csharp2cuda_temp_13) = 0);
#line 554 "MatrixModule.cs"
                }
#line 553 "MatrixModule.cs"
                int* csharp2cuda_temp_8 = &(index);
#line 553 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_8));
#line 553 "MatrixModule.cs"
            }
#line 553 "MatrixModule.cs"
        }
#line 547 "MatrixModule.cs"
    }
#line 556 "MatrixModule.cs"
    __syncthreads();
    bool csharp2cuda_temp_14 = (output)->valid;
#line 557 "MatrixModule.cs"
    if ((!(csharp2cuda_temp_14)))
#line 557 "MatrixModule.cs"
    {
        return;
#line 557 "MatrixModule.cs"
    }
#line 560 "MatrixModule.cs"
    float* csharp2cuda_temp_15;
#line 560 "MatrixModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
#line 560 "MatrixModule.cs"
    {
#line 560 "MatrixModule.cs"
        csharp2cuda_temp_15 = ((float*)(nullptr));
#line 560 "MatrixModule.cs"
    }
#line 560 "MatrixModule.cs"
    else
#line 560 "MatrixModule.cs"
    {
#line 560 "MatrixModule.cs"
        unsigned long long csharp2cuda_temp_16 = (first)->data_pointer;
#line 560 "MatrixModule.cs"
        csharp2cuda_temp_15 = ((float*)(csharp2cuda_temp_16));
#line 560 "MatrixModule.cs"
    }
#line 560 "MatrixModule.cs"
    const float* a = csharp2cuda_temp_15;
    float* csharp2cuda_temp_17;
#line 561 "MatrixModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
#line 561 "MatrixModule.cs"
    {
#line 561 "MatrixModule.cs"
        csharp2cuda_temp_17 = ((float*)(nullptr));
#line 561 "MatrixModule.cs"
    }
#line 561 "MatrixModule.cs"
    else
#line 561 "MatrixModule.cs"
    {
#line 561 "MatrixModule.cs"
        unsigned long long csharp2cuda_temp_18 = (second)->data_pointer;
#line 561 "MatrixModule.cs"
        csharp2cuda_temp_17 = ((float*)(csharp2cuda_temp_18));
#line 561 "MatrixModule.cs"
    }
#line 561 "MatrixModule.cs"
    const float* b = csharp2cuda_temp_17;
    unsigned long long csharp2cuda_temp_19 = (output)->data_pointer;
#line 562 "MatrixModule.cs"
    float* result = ((float*)(csharp2cuda_temp_19));
    unsigned long long csharp2cuda_temp_20 = (output)->scratch_pointer;
#line 563 "MatrixModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_20));
#line 565 "MatrixModule.cs"
    bool csharp2cuda_temp_21;
#line 565 "MatrixModule.cs"
    if (!(((opcode) == (0))))
#line 565 "MatrixModule.cs"
    {
#line 565 "MatrixModule.cs"
        csharp2cuda_temp_21 = ((opcode) == (10));
#line 565 "MatrixModule.cs"
    }
#line 565 "MatrixModule.cs"
    else
#line 565 "MatrixModule.cs"
    {
#line 565 "MatrixModule.cs"
        csharp2cuda_temp_21 = true;
#line 565 "MatrixModule.cs"
    }
#line 565 "MatrixModule.cs"
    bool csharp2cuda_temp_22;
#line 565 "MatrixModule.cs"
    if (!(csharp2cuda_temp_21))
#line 565 "MatrixModule.cs"
    {
#line 565 "MatrixModule.cs"
        csharp2cuda_temp_22 = ((opcode) == (22));
#line 565 "MatrixModule.cs"
    }
#line 565 "MatrixModule.cs"
    else
#line 565 "MatrixModule.cs"
    {
#line 565 "MatrixModule.cs"
        csharp2cuda_temp_22 = true;
#line 565 "MatrixModule.cs"
    }
#line 565 "MatrixModule.cs"
    if (csharp2cuda_temp_22)
    {
        int csharp2cuda_temp_23 = (first)->rows;
#line 567 "MatrixModule.cs"
        int csharp2cuda_temp_24 = (first)->columns;
#line 567 "MatrixModule.cs"
        bool csharp2cuda_temp_25 = mathblocks_matrix_shape(output, csharp2cuda_temp_23, csharp2cuda_temp_24);
#line 567 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_25)))
#line 567 "MatrixModule.cs"
        {
            return;
#line 567 "MatrixModule.cs"
        }
#line 569 "MatrixModule.cs"
        if (((thread) == (0)))
        {
            bool csharp2cuda_temp_26 = mathblocks_matrix_compatible(first, second);
#line 571 "MatrixModule.cs"
            if ((!(csharp2cuda_temp_26)))
#line 571 "MatrixModule.cs"
            {
#line 571 "MatrixModule.cs"
                int* csharp2cuda_temp_27 = &((output)->valid);
#line 571 "MatrixModule.cs"
                (*(csharp2cuda_temp_27) = 0);
#line 571 "MatrixModule.cs"
            }
#line 570 "MatrixModule.cs"
        }
#line 573 "MatrixModule.cs"
        __syncthreads();
        {
#line 574 "MatrixModule.cs"
            int index = thread;
#line 574 "MatrixModule.cs"
            while (true)
#line 574 "MatrixModule.cs"
            {
#line 574 "MatrixModule.cs"
                bool csharp2cuda_temp_30 = (output)->valid;
#line 574 "MatrixModule.cs"
                bool csharp2cuda_temp_31;
#line 574 "MatrixModule.cs"
                if (csharp2cuda_temp_30)
#line 574 "MatrixModule.cs"
                {
#line 574 "MatrixModule.cs"
                    int csharp2cuda_temp_32 = (first)->count;
#line 574 "MatrixModule.cs"
                    csharp2cuda_temp_31 = ((index) < (csharp2cuda_temp_32));
#line 574 "MatrixModule.cs"
                }
#line 574 "MatrixModule.cs"
                else
#line 574 "MatrixModule.cs"
                {
#line 574 "MatrixModule.cs"
                    csharp2cuda_temp_31 = false;
#line 574 "MatrixModule.cs"
                }
#line 574 "MatrixModule.cs"
                if (!(csharp2cuda_temp_31))
#line 574 "MatrixModule.cs"
                    break;
                {
                    float csharp2cuda_temp_33;
#line 576 "MatrixModule.cs"
                    if (((opcode) == (0)))
#line 576 "MatrixModule.cs"
                    {
#line 576 "MatrixModule.cs"
                        float csharp2cuda_temp_34 = (a)[index];
#line 576 "MatrixModule.cs"
                        float csharp2cuda_temp_35 = (b)[index];
#line 576 "MatrixModule.cs"
                        csharp2cuda_temp_33 = __fadd_rn(csharp2cuda_temp_34, csharp2cuda_temp_35);
#line 576 "MatrixModule.cs"
                    }
#line 576 "MatrixModule.cs"
                    else
#line 576 "MatrixModule.cs"
                    {
                        float csharp2cuda_temp_36;
#line 577 "MatrixModule.cs"
                        if (((opcode) == (10)))
#line 577 "MatrixModule.cs"
                        {
#line 577 "MatrixModule.cs"
                            float csharp2cuda_temp_37 = (a)[index];
#line 577 "MatrixModule.cs"
                            float csharp2cuda_temp_38 = (b)[index];
#line 577 "MatrixModule.cs"
                            csharp2cuda_temp_36 = __fmul_rn(csharp2cuda_temp_37, csharp2cuda_temp_38);
#line 577 "MatrixModule.cs"
                        }
#line 577 "MatrixModule.cs"
                        else
#line 577 "MatrixModule.cs"
                        {
                            float csharp2cuda_temp_39 = (a)[index];
#line 578 "MatrixModule.cs"
                            float csharp2cuda_temp_40 = (b)[index];
#line 577 "MatrixModule.cs"
                            csharp2cuda_temp_36 = __fsub_rn(csharp2cuda_temp_39, csharp2cuda_temp_40);
#line 577 "MatrixModule.cs"
                        }
#line 576 "MatrixModule.cs"
                        csharp2cuda_temp_33 = csharp2cuda_temp_36;
#line 576 "MatrixModule.cs"
                    }
#line 576 "MatrixModule.cs"
                    float value = csharp2cuda_temp_33;
#line 579 "MatrixModule.cs"
                    float* csharp2cuda_temp_41 = &((result)[index]);
#line 579 "MatrixModule.cs"
                    (*(csharp2cuda_temp_41) = value);
                    if ((!(isfinite(value))))
#line 580 "MatrixModule.cs"
                    {
#line 580 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
#line 580 "MatrixModule.cs"
                    }
#line 575 "MatrixModule.cs"
                }
#line 574 "MatrixModule.cs"
                int* csharp2cuda_temp_28 = &(index);
#line 574 "MatrixModule.cs"
                int csharp2cuda_temp_29 = *(csharp2cuda_temp_28);
#line 574 "MatrixModule.cs"
                (*(csharp2cuda_temp_28) = csharp2cuda_i32_add(csharp2cuda_temp_29, blockDim.x));
#line 574 "MatrixModule.cs"
            }
#line 574 "MatrixModule.cs"
        }
#line 582 "MatrixModule.cs"
        return;
#line 566 "MatrixModule.cs"
    }
#line 585 "MatrixModule.cs"
    if (((opcode) == (1)))
    {
        int csharp2cuda_temp_42 = (first)->rows;
#line 587 "MatrixModule.cs"
        int csharp2cuda_temp_43 = (first)->columns;
#line 587 "MatrixModule.cs"
        bool csharp2cuda_temp_44 = mathblocks_matrix_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_42, 1), csharp2cuda_temp_43);
#line 587 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_44)))
#line 587 "MatrixModule.cs"
        {
            return;
#line 587 "MatrixModule.cs"
        }
#line 589 "MatrixModule.cs"
        if (((thread) == (0)))
        {
            int csharp2cuda_temp_45 = (second)->count;
#line 591 "MatrixModule.cs"
            int csharp2cuda_temp_46 = (first)->columns;
#line 591 "MatrixModule.cs"
            if (((csharp2cuda_temp_45) != (csharp2cuda_temp_46)))
#line 591 "MatrixModule.cs"
            {
#line 591 "MatrixModule.cs"
                int* csharp2cuda_temp_47 = &((output)->valid);
#line 591 "MatrixModule.cs"
                (*(csharp2cuda_temp_47) = 0);
#line 591 "MatrixModule.cs"
            }
#line 590 "MatrixModule.cs"
        }
#line 593 "MatrixModule.cs"
        __syncthreads();
        {
#line 594 "MatrixModule.cs"
            int index = thread;
#line 594 "MatrixModule.cs"
            while (true)
#line 594 "MatrixModule.cs"
            {
#line 594 "MatrixModule.cs"
                bool csharp2cuda_temp_50 = (output)->valid;
#line 594 "MatrixModule.cs"
                bool csharp2cuda_temp_51;
#line 594 "MatrixModule.cs"
                if (csharp2cuda_temp_50)
#line 594 "MatrixModule.cs"
                {
#line 594 "MatrixModule.cs"
                    int csharp2cuda_temp_52 = (output)->count;
#line 594 "MatrixModule.cs"
                    csharp2cuda_temp_51 = ((index) < (csharp2cuda_temp_52));
#line 594 "MatrixModule.cs"
                }
#line 594 "MatrixModule.cs"
                else
#line 594 "MatrixModule.cs"
                {
#line 594 "MatrixModule.cs"
                    csharp2cuda_temp_51 = false;
#line 594 "MatrixModule.cs"
                }
#line 594 "MatrixModule.cs"
                if (!(csharp2cuda_temp_51))
#line 594 "MatrixModule.cs"
                    break;
                float* csharp2cuda_temp_53 = &((result)[index]);
#line 595 "MatrixModule.cs"
                int csharp2cuda_temp_54 = (first)->count;
#line 595 "MatrixModule.cs"
                float csharp2cuda_temp_55;
#line 595 "MatrixModule.cs"
                if (((index) < (csharp2cuda_temp_54)))
#line 595 "MatrixModule.cs"
                {
#line 595 "MatrixModule.cs"
                    csharp2cuda_temp_55 = (a)[index];
#line 595 "MatrixModule.cs"
                }
#line 595 "MatrixModule.cs"
                else
#line 595 "MatrixModule.cs"
                {
#line 595 "MatrixModule.cs"
                    int csharp2cuda_temp_56 = (first)->count;
#line 595 "MatrixModule.cs"
                    csharp2cuda_temp_55 = (b)[csharp2cuda_i32_sub(index, csharp2cuda_temp_56)];
#line 595 "MatrixModule.cs"
                }
#line 595 "MatrixModule.cs"
                (*(csharp2cuda_temp_53) = csharp2cuda_temp_55);
#line 594 "MatrixModule.cs"
                int* csharp2cuda_temp_48 = &(index);
#line 594 "MatrixModule.cs"
                int csharp2cuda_temp_49 = *(csharp2cuda_temp_48);
#line 594 "MatrixModule.cs"
                (*(csharp2cuda_temp_48) = csharp2cuda_i32_add(csharp2cuda_temp_49, blockDim.x));
#line 594 "MatrixModule.cs"
            }
#line 594 "MatrixModule.cs"
        }
#line 596 "MatrixModule.cs"
        return;
#line 586 "MatrixModule.cs"
    }
#line 599 "MatrixModule.cs"
    bool csharp2cuda_temp_57;
#line 599 "MatrixModule.cs"
    if (!(((opcode) == (2))))
#line 599 "MatrixModule.cs"
    {
#line 599 "MatrixModule.cs"
        csharp2cuda_temp_57 = ((opcode) == (18));
#line 599 "MatrixModule.cs"
    }
#line 599 "MatrixModule.cs"
    else
#line 599 "MatrixModule.cs"
    {
#line 599 "MatrixModule.cs"
        csharp2cuda_temp_57 = true;
#line 599 "MatrixModule.cs"
    }
#line 599 "MatrixModule.cs"
    if (csharp2cuda_temp_57)
    {
        int csharp2cuda_temp_58;
#line 601 "MatrixModule.cs"
        if (((opcode) == (2)))
#line 601 "MatrixModule.cs"
        {
#line 601 "MatrixModule.cs"
            csharp2cuda_temp_58 = (first)->columns;
#line 601 "MatrixModule.cs"
        }
#line 601 "MatrixModule.cs"
        else
#line 601 "MatrixModule.cs"
        {
#line 601 "MatrixModule.cs"
            csharp2cuda_temp_58 = (first)->rows;
#line 601 "MatrixModule.cs"
        }
#line 601 "MatrixModule.cs"
        int count = csharp2cuda_temp_58;
        bool csharp2cuda_temp_59 = mathblocks_set_vector_shape(output, count, thread);
#line 602 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_59)))
#line 602 "MatrixModule.cs"
        {
            return;
#line 602 "MatrixModule.cs"
        }
#line 604 "MatrixModule.cs"
        __syncthreads();
        {
#line 605 "MatrixModule.cs"
            int index = thread;
#line 605 "MatrixModule.cs"
            while (true)
#line 605 "MatrixModule.cs"
            {
#line 605 "MatrixModule.cs"
                bool csharp2cuda_temp_62 = (output)->valid;
#line 605 "MatrixModule.cs"
                bool csharp2cuda_temp_63;
#line 605 "MatrixModule.cs"
                if (csharp2cuda_temp_62)
#line 605 "MatrixModule.cs"
                {
#line 605 "MatrixModule.cs"
                    csharp2cuda_temp_63 = ((index) < (count));
#line 605 "MatrixModule.cs"
                }
#line 605 "MatrixModule.cs"
                else
#line 605 "MatrixModule.cs"
                {
#line 605 "MatrixModule.cs"
                    csharp2cuda_temp_63 = false;
#line 605 "MatrixModule.cs"
                }
#line 605 "MatrixModule.cs"
                if (!(csharp2cuda_temp_63))
#line 605 "MatrixModule.cs"
                    break;
                {
                    float sum = 0.0f;
                    if (((opcode) == (2)))
                    {
                        {
#line 610 "MatrixModule.cs"
                            int row = 0;
#line 610 "MatrixModule.cs"
                            while (true)
#line 610 "MatrixModule.cs"
                            {
#line 610 "MatrixModule.cs"
                                int csharp2cuda_temp_65 = (first)->rows;
#line 610 "MatrixModule.cs"
                                if (!(((row) < (csharp2cuda_temp_65))))
#line 610 "MatrixModule.cs"
                                    break;
                                float* csharp2cuda_temp_66 = &(sum);
#line 611 "MatrixModule.cs"
                                float csharp2cuda_temp_67 = *(csharp2cuda_temp_66);
#line 611 "MatrixModule.cs"
                                int csharp2cuda_temp_68 = (first)->columns;
#line 611 "MatrixModule.cs"
                                float csharp2cuda_temp_69 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_68), index)];
#line 611 "MatrixModule.cs"
                                (*(csharp2cuda_temp_66) = __fadd_rn(csharp2cuda_temp_67, csharp2cuda_temp_69));
#line 610 "MatrixModule.cs"
                                int* csharp2cuda_temp_64 = &(row);
#line 610 "MatrixModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_64));
#line 610 "MatrixModule.cs"
                            }
#line 610 "MatrixModule.cs"
                        }
#line 609 "MatrixModule.cs"
                    }
#line 608 "MatrixModule.cs"
                    else
#line 614 "MatrixModule.cs"
                    {
                        {
#line 615 "MatrixModule.cs"
                            int column = 0;
#line 615 "MatrixModule.cs"
                            while (true)
#line 615 "MatrixModule.cs"
                            {
#line 615 "MatrixModule.cs"
                                int csharp2cuda_temp_71 = (first)->columns;
#line 615 "MatrixModule.cs"
                                if (!(((column) < (csharp2cuda_temp_71))))
#line 615 "MatrixModule.cs"
                                    break;
                                float* csharp2cuda_temp_72 = &(sum);
#line 616 "MatrixModule.cs"
                                float csharp2cuda_temp_73 = *(csharp2cuda_temp_72);
#line 616 "MatrixModule.cs"
                                int csharp2cuda_temp_74 = (first)->columns;
#line 616 "MatrixModule.cs"
                                float csharp2cuda_temp_75 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, csharp2cuda_temp_74), column)];
#line 616 "MatrixModule.cs"
                                (*(csharp2cuda_temp_72) = __fadd_rn(csharp2cuda_temp_73, csharp2cuda_temp_75));
#line 615 "MatrixModule.cs"
                                int* csharp2cuda_temp_70 = &(column);
#line 615 "MatrixModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_70));
#line 615 "MatrixModule.cs"
                            }
#line 615 "MatrixModule.cs"
                        }
#line 614 "MatrixModule.cs"
                    }
#line 618 "MatrixModule.cs"
                    float* csharp2cuda_temp_76 = &((result)[index]);
#line 618 "MatrixModule.cs"
                    (*(csharp2cuda_temp_76) = sum);
                    if ((!(isfinite(sum))))
#line 619 "MatrixModule.cs"
                    {
#line 619 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
#line 619 "MatrixModule.cs"
                    }
#line 606 "MatrixModule.cs"
                }
#line 605 "MatrixModule.cs"
                int* csharp2cuda_temp_60 = &(index);
#line 605 "MatrixModule.cs"
                int csharp2cuda_temp_61 = *(csharp2cuda_temp_60);
#line 605 "MatrixModule.cs"
                (*(csharp2cuda_temp_60) = csharp2cuda_i32_add(csharp2cuda_temp_61, blockDim.x));
#line 605 "MatrixModule.cs"
            }
#line 605 "MatrixModule.cs"
        }
#line 621 "MatrixModule.cs"
        return;
#line 600 "MatrixModule.cs"
    }
#line 624 "MatrixModule.cs"
    bool csharp2cuda_temp_77;
#line 624 "MatrixModule.cs"
    if (!(((opcode) == (3))))
#line 624 "MatrixModule.cs"
    {
#line 624 "MatrixModule.cs"
        csharp2cuda_temp_77 = ((opcode) == (19));
#line 624 "MatrixModule.cs"
    }
#line 624 "MatrixModule.cs"
    else
#line 624 "MatrixModule.cs"
    {
#line 624 "MatrixModule.cs"
        csharp2cuda_temp_77 = true;
#line 624 "MatrixModule.cs"
    }
#line 624 "MatrixModule.cs"
    if (csharp2cuda_temp_77)
    {
        int selected = 0;
        float csharp2cuda_temp_78 = (second)->scalar_value;
#line 627 "MatrixModule.cs"
        int* csharp2cuda_temp_79 = &(selected);
#line 627 "MatrixModule.cs"
        bool valid_index = mathblocks_nonnegative_integer(csharp2cuda_temp_78, csharp2cuda_temp_79);
        int csharp2cuda_temp_80;
#line 628 "MatrixModule.cs"
        if (((opcode) == (3)))
#line 628 "MatrixModule.cs"
        {
#line 628 "MatrixModule.cs"
            csharp2cuda_temp_80 = (first)->columns;
#line 628 "MatrixModule.cs"
        }
#line 628 "MatrixModule.cs"
        else
#line 628 "MatrixModule.cs"
        {
#line 628 "MatrixModule.cs"
            csharp2cuda_temp_80 = (first)->rows;
#line 628 "MatrixModule.cs"
        }
#line 628 "MatrixModule.cs"
        int limit = csharp2cuda_temp_80;
        int csharp2cuda_temp_81;
#line 629 "MatrixModule.cs"
        if (((opcode) == (3)))
#line 629 "MatrixModule.cs"
        {
#line 629 "MatrixModule.cs"
            csharp2cuda_temp_81 = (first)->rows;
#line 629 "MatrixModule.cs"
        }
#line 629 "MatrixModule.cs"
        else
#line 629 "MatrixModule.cs"
        {
#line 629 "MatrixModule.cs"
            csharp2cuda_temp_81 = (first)->columns;
#line 629 "MatrixModule.cs"
        }
#line 629 "MatrixModule.cs"
        int count = csharp2cuda_temp_81;
        bool csharp2cuda_temp_82 = mathblocks_set_vector_shape(output, count, thread);
#line 630 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_82)))
#line 630 "MatrixModule.cs"
        {
            return;
#line 630 "MatrixModule.cs"
        }
#line 632 "MatrixModule.cs"
        if (((thread) == (0)))
        {
            bool csharp2cuda_temp_83;
#line 634 "MatrixModule.cs"
            if (!((!(valid_index))))
#line 634 "MatrixModule.cs"
            {
#line 634 "MatrixModule.cs"
                csharp2cuda_temp_83 = ((selected) >= (limit));
#line 634 "MatrixModule.cs"
            }
#line 634 "MatrixModule.cs"
            else
#line 634 "MatrixModule.cs"
            {
#line 634 "MatrixModule.cs"
                csharp2cuda_temp_83 = true;
#line 634 "MatrixModule.cs"
            }
#line 634 "MatrixModule.cs"
            if (csharp2cuda_temp_83)
#line 634 "MatrixModule.cs"
            {
#line 634 "MatrixModule.cs"
                int* csharp2cuda_temp_84 = &((output)->valid);
#line 634 "MatrixModule.cs"
                (*(csharp2cuda_temp_84) = 0);
#line 634 "MatrixModule.cs"
            }
#line 633 "MatrixModule.cs"
        }
#line 636 "MatrixModule.cs"
        __syncthreads();
        {
#line 637 "MatrixModule.cs"
            int index = thread;
#line 637 "MatrixModule.cs"
            while (true)
#line 637 "MatrixModule.cs"
            {
#line 637 "MatrixModule.cs"
                bool csharp2cuda_temp_87 = (output)->valid;
#line 637 "MatrixModule.cs"
                bool csharp2cuda_temp_88;
#line 637 "MatrixModule.cs"
                if (csharp2cuda_temp_87)
#line 637 "MatrixModule.cs"
                {
#line 637 "MatrixModule.cs"
                    csharp2cuda_temp_88 = ((index) < (count));
#line 637 "MatrixModule.cs"
                }
#line 637 "MatrixModule.cs"
                else
#line 637 "MatrixModule.cs"
                {
#line 637 "MatrixModule.cs"
                    csharp2cuda_temp_88 = false;
#line 637 "MatrixModule.cs"
                }
#line 637 "MatrixModule.cs"
                if (!(csharp2cuda_temp_88))
#line 637 "MatrixModule.cs"
                    break;
                float* csharp2cuda_temp_89 = &((result)[index]);
#line 638 "MatrixModule.cs"
                float csharp2cuda_temp_90;
#line 638 "MatrixModule.cs"
                if (((opcode) == (3)))
#line 638 "MatrixModule.cs"
                {
                    int csharp2cuda_temp_91 = (first)->columns;
#line 638 "MatrixModule.cs"
                    csharp2cuda_temp_90 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, csharp2cuda_temp_91), selected)];
#line 638 "MatrixModule.cs"
                }
#line 638 "MatrixModule.cs"
                else
#line 638 "MatrixModule.cs"
                {
#line 640 "MatrixModule.cs"
                    int csharp2cuda_temp_92 = (first)->columns;
#line 638 "MatrixModule.cs"
                    csharp2cuda_temp_90 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(selected, csharp2cuda_temp_92), index)];
#line 638 "MatrixModule.cs"
                }
#line 638 "MatrixModule.cs"
                (*(csharp2cuda_temp_89) = csharp2cuda_temp_90);
#line 637 "MatrixModule.cs"
                int* csharp2cuda_temp_85 = &(index);
#line 637 "MatrixModule.cs"
                int csharp2cuda_temp_86 = *(csharp2cuda_temp_85);
#line 637 "MatrixModule.cs"
                (*(csharp2cuda_temp_85) = csharp2cuda_i32_add(csharp2cuda_temp_86, blockDim.x));
#line 637 "MatrixModule.cs"
            }
#line 637 "MatrixModule.cs"
        }
#line 641 "MatrixModule.cs"
        return;
#line 625 "MatrixModule.cs"
    }
#line 644 "MatrixModule.cs"
    if (((opcode) == (4)))
    {
        int csharp2cuda_temp_93 = (first)->rows;
#line 646 "MatrixModule.cs"
        int csharp2cuda_temp_94 = (first)->columns;
#line 646 "MatrixModule.cs"
        bool csharp2cuda_temp_95 = mathblocks_matrix_shape(output, csharp2cuda_temp_93, csharp2cuda_temp_94);
#line 646 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_95)))
#line 646 "MatrixModule.cs"
        {
            return;
#line 646 "MatrixModule.cs"
        }
#line 648 "MatrixModule.cs"
        if (((thread) == (0)))
        {
            bool csharp2cuda_temp_96 = mathblocks_matrix_compatible(first, second);
#line 650 "MatrixModule.cs"
            bool csharp2cuda_temp_97;
#line 650 "MatrixModule.cs"
            if (!((!(csharp2cuda_temp_96))))
#line 650 "MatrixModule.cs"
            {
#line 650 "MatrixModule.cs"
                int csharp2cuda_temp_98 = (first)->rows;
#line 650 "MatrixModule.cs"
                int csharp2cuda_temp_99 = (first)->columns;
#line 650 "MatrixModule.cs"
                csharp2cuda_temp_97 = ((csharp2cuda_temp_98) != (csharp2cuda_temp_99));
#line 650 "MatrixModule.cs"
            }
#line 650 "MatrixModule.cs"
            else
#line 650 "MatrixModule.cs"
            {
#line 650 "MatrixModule.cs"
                csharp2cuda_temp_97 = true;
#line 650 "MatrixModule.cs"
            }
#line 650 "MatrixModule.cs"
            if (csharp2cuda_temp_97)
#line 650 "MatrixModule.cs"
            {
                int* csharp2cuda_temp_100 = &((output)->valid);
#line 651 "MatrixModule.cs"
                (*(csharp2cuda_temp_100) = 0);
#line 650 "MatrixModule.cs"
            }
#line 649 "MatrixModule.cs"
        }
#line 653 "MatrixModule.cs"
        __syncthreads();
        {
#line 654 "MatrixModule.cs"
            int flat = thread;
#line 654 "MatrixModule.cs"
            while (true)
#line 654 "MatrixModule.cs"
            {
#line 654 "MatrixModule.cs"
                bool csharp2cuda_temp_103 = (output)->valid;
#line 654 "MatrixModule.cs"
                bool csharp2cuda_temp_104;
#line 654 "MatrixModule.cs"
                if (csharp2cuda_temp_103)
#line 654 "MatrixModule.cs"
                {
#line 654 "MatrixModule.cs"
                    int csharp2cuda_temp_105 = (output)->count;
#line 654 "MatrixModule.cs"
                    csharp2cuda_temp_104 = ((flat) < (csharp2cuda_temp_105));
#line 654 "MatrixModule.cs"
                }
#line 654 "MatrixModule.cs"
                else
#line 654 "MatrixModule.cs"
                {
#line 654 "MatrixModule.cs"
                    csharp2cuda_temp_104 = false;
#line 654 "MatrixModule.cs"
                }
#line 654 "MatrixModule.cs"
                if (!(csharp2cuda_temp_104))
#line 654 "MatrixModule.cs"
                    break;
                {
                    int csharp2cuda_temp_106 = (first)->columns;
#line 656 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, csharp2cuda_temp_106);
                    int csharp2cuda_temp_107 = (first)->columns;
#line 657 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, csharp2cuda_temp_107));
                    float left_product = 0.0f;
                    float right_product = 0.0f;
                    {
#line 660 "MatrixModule.cs"
                        int inner = 0;
#line 660 "MatrixModule.cs"
                        while (true)
#line 660 "MatrixModule.cs"
                        {
#line 660 "MatrixModule.cs"
                            int csharp2cuda_temp_109 = (first)->columns;
#line 660 "MatrixModule.cs"
                            if (!(((inner) < (csharp2cuda_temp_109))))
#line 660 "MatrixModule.cs"
                                break;
                            {
                                float* csharp2cuda_temp_110 = &(left_product);
#line 662 "MatrixModule.cs"
                                float csharp2cuda_temp_111 = *(csharp2cuda_temp_110);
#line 662 "MatrixModule.cs"
                                int csharp2cuda_temp_112 = (first)->columns;
#line 662 "MatrixModule.cs"
                                float csharp2cuda_temp_113 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_112), inner)];
                                int csharp2cuda_temp_114 = (second)->columns;
#line 663 "MatrixModule.cs"
                                float csharp2cuda_temp_115 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_114), column)];
#line 662 "MatrixModule.cs"
                                (*(csharp2cuda_temp_110) = __fadd_rn(csharp2cuda_temp_111, __fmul_rn(csharp2cuda_temp_113, csharp2cuda_temp_115)));
#line 664 "MatrixModule.cs"
                                float* csharp2cuda_temp_116 = &(right_product);
#line 664 "MatrixModule.cs"
                                float csharp2cuda_temp_117 = *(csharp2cuda_temp_116);
#line 664 "MatrixModule.cs"
                                int csharp2cuda_temp_118 = (second)->columns;
#line 664 "MatrixModule.cs"
                                float csharp2cuda_temp_119 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_118), inner)];
                                int csharp2cuda_temp_120 = (first)->columns;
#line 665 "MatrixModule.cs"
                                float csharp2cuda_temp_121 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_120), column)];
#line 664 "MatrixModule.cs"
                                (*(csharp2cuda_temp_116) = __fadd_rn(csharp2cuda_temp_117, __fmul_rn(csharp2cuda_temp_119, csharp2cuda_temp_121)));
#line 661 "MatrixModule.cs"
                            }
#line 660 "MatrixModule.cs"
                            int* csharp2cuda_temp_108 = &(inner);
#line 660 "MatrixModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_108));
#line 660 "MatrixModule.cs"
                        }
#line 660 "MatrixModule.cs"
                    }
#line 667 "MatrixModule.cs"
                    float* csharp2cuda_temp_122 = &((result)[flat]);
#line 667 "MatrixModule.cs"
                    (*(csharp2cuda_temp_122) = __fsub_rn(left_product, right_product));
                    float csharp2cuda_temp_123 = (result)[flat];
#line 668 "MatrixModule.cs"
                    if ((!(isfinite(csharp2cuda_temp_123))))
#line 668 "MatrixModule.cs"
                    {
#line 668 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
#line 668 "MatrixModule.cs"
                    }
#line 655 "MatrixModule.cs"
                }
#line 654 "MatrixModule.cs"
                int* csharp2cuda_temp_101 = &(flat);
#line 654 "MatrixModule.cs"
                int csharp2cuda_temp_102 = *(csharp2cuda_temp_101);
#line 654 "MatrixModule.cs"
                (*(csharp2cuda_temp_101) = csharp2cuda_i32_add(csharp2cuda_temp_102, blockDim.x));
#line 654 "MatrixModule.cs"
            }
#line 654 "MatrixModule.cs"
        }
#line 670 "MatrixModule.cs"
        return;
#line 645 "MatrixModule.cs"
    }
#line 673 "MatrixModule.cs"
    if (((opcode) == (5)))
    {
        int size = (first)->count;
        bool csharp2cuda_temp_124 = mathblocks_matrix_shape(output, size, size);
#line 676 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_124)))
#line 676 "MatrixModule.cs"
        {
            return;
#line 676 "MatrixModule.cs"
        }
#line 678 "MatrixModule.cs"
        if (((thread) == (0)))
        {
            if (((size) <= (0)))
#line 680 "MatrixModule.cs"
            {
#line 680 "MatrixModule.cs"
                int* csharp2cuda_temp_125 = &((output)->valid);
#line 680 "MatrixModule.cs"
                (*(csharp2cuda_temp_125) = 0);
#line 680 "MatrixModule.cs"
            }
#line 679 "MatrixModule.cs"
        }
#line 682 "MatrixModule.cs"
        __syncthreads();
        {
#line 683 "MatrixModule.cs"
            int flat = thread;
#line 683 "MatrixModule.cs"
            while (true)
#line 683 "MatrixModule.cs"
            {
#line 683 "MatrixModule.cs"
                bool csharp2cuda_temp_128 = (output)->valid;
#line 683 "MatrixModule.cs"
                bool csharp2cuda_temp_129;
#line 683 "MatrixModule.cs"
                if (csharp2cuda_temp_128)
#line 683 "MatrixModule.cs"
                {
#line 683 "MatrixModule.cs"
                    csharp2cuda_temp_129 = ((flat) < (csharp2cuda_i32_mul(size, size)));
#line 683 "MatrixModule.cs"
                }
#line 683 "MatrixModule.cs"
                else
#line 683 "MatrixModule.cs"
                {
#line 683 "MatrixModule.cs"
                    csharp2cuda_temp_129 = false;
#line 683 "MatrixModule.cs"
                }
#line 683 "MatrixModule.cs"
                if (!(csharp2cuda_temp_129))
#line 683 "MatrixModule.cs"
                    break;
                {
                    int row = csharp2cuda_i32_div(flat, size);
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, size));
                    float* csharp2cuda_temp_130 = &((result)[flat]);
#line 687 "MatrixModule.cs"
                    float csharp2cuda_temp_131;
#line 687 "MatrixModule.cs"
                    if (((row) == (column)))
#line 687 "MatrixModule.cs"
                    {
#line 687 "MatrixModule.cs"
                        csharp2cuda_temp_131 = (a)[row];
#line 687 "MatrixModule.cs"
                    }
#line 687 "MatrixModule.cs"
                    else
#line 687 "MatrixModule.cs"
                    {
#line 687 "MatrixModule.cs"
                        csharp2cuda_temp_131 = 0.0f;
#line 687 "MatrixModule.cs"
                    }
#line 687 "MatrixModule.cs"
                    (*(csharp2cuda_temp_130) = csharp2cuda_temp_131);
#line 684 "MatrixModule.cs"
                }
#line 683 "MatrixModule.cs"
                int* csharp2cuda_temp_126 = &(flat);
#line 683 "MatrixModule.cs"
                int csharp2cuda_temp_127 = *(csharp2cuda_temp_126);
#line 683 "MatrixModule.cs"
                (*(csharp2cuda_temp_126) = csharp2cuda_i32_add(csharp2cuda_temp_127, blockDim.x));
#line 683 "MatrixModule.cs"
            }
#line 683 "MatrixModule.cs"
        }
#line 689 "MatrixModule.cs"
        return;
#line 674 "MatrixModule.cs"
    }
#line 692 "MatrixModule.cs"
    if (((opcode) == (6)))
    {
        int csharp2cuda_temp_132 = (first)->rows;
#line 694 "MatrixModule.cs"
        int csharp2cuda_temp_133 = (first)->columns;
#line 694 "MatrixModule.cs"
        int csharp2cuda_temp_134;
#line 694 "MatrixModule.cs"
        if (((csharp2cuda_temp_132) < (csharp2cuda_temp_133)))
#line 694 "MatrixModule.cs"
        {
#line 694 "MatrixModule.cs"
            csharp2cuda_temp_134 = (first)->rows;
#line 694 "MatrixModule.cs"
        }
#line 694 "MatrixModule.cs"
        else
#line 694 "MatrixModule.cs"
        {
#line 694 "MatrixModule.cs"
            csharp2cuda_temp_134 = (first)->columns;
#line 694 "MatrixModule.cs"
        }
#line 694 "MatrixModule.cs"
        int count = csharp2cuda_temp_134;
        bool csharp2cuda_temp_135 = mathblocks_set_vector_shape(output, count, thread);
#line 695 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_135)))
#line 695 "MatrixModule.cs"
        {
            return;
#line 695 "MatrixModule.cs"
        }
#line 697 "MatrixModule.cs"
        __syncthreads();
        {
#line 698 "MatrixModule.cs"
            int index = thread;
#line 698 "MatrixModule.cs"
            while (true)
#line 698 "MatrixModule.cs"
            {
#line 698 "MatrixModule.cs"
                bool csharp2cuda_temp_138 = (output)->valid;
#line 698 "MatrixModule.cs"
                bool csharp2cuda_temp_139;
#line 698 "MatrixModule.cs"
                if (csharp2cuda_temp_138)
#line 698 "MatrixModule.cs"
                {
#line 698 "MatrixModule.cs"
                    csharp2cuda_temp_139 = ((index) < (count));
#line 698 "MatrixModule.cs"
                }
#line 698 "MatrixModule.cs"
                else
#line 698 "MatrixModule.cs"
                {
#line 698 "MatrixModule.cs"
                    csharp2cuda_temp_139 = false;
#line 698 "MatrixModule.cs"
                }
#line 698 "MatrixModule.cs"
                if (!(csharp2cuda_temp_139))
#line 698 "MatrixModule.cs"
                    break;
                float* csharp2cuda_temp_140 = &((result)[index]);
#line 699 "MatrixModule.cs"
                int csharp2cuda_temp_141 = (first)->columns;
#line 699 "MatrixModule.cs"
                float csharp2cuda_temp_142 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, csharp2cuda_temp_141), index)];
#line 699 "MatrixModule.cs"
                (*(csharp2cuda_temp_140) = csharp2cuda_temp_142);
#line 698 "MatrixModule.cs"
                int* csharp2cuda_temp_136 = &(index);
#line 698 "MatrixModule.cs"
                int csharp2cuda_temp_137 = *(csharp2cuda_temp_136);
#line 698 "MatrixModule.cs"
                (*(csharp2cuda_temp_136) = csharp2cuda_i32_add(csharp2cuda_temp_137, blockDim.x));
#line 698 "MatrixModule.cs"
            }
#line 698 "MatrixModule.cs"
        }
#line 700 "MatrixModule.cs"
        return;
#line 693 "MatrixModule.cs"
    }
#line 703 "MatrixModule.cs"
    if (((opcode) == (7)))
    {
        int csharp2cuda_temp_143 = (first)->count;
#line 705 "MatrixModule.cs"
        bool csharp2cuda_temp_144 = mathblocks_set_vector_shape(output, csharp2cuda_temp_143, thread);
#line 705 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_144)))
#line 705 "MatrixModule.cs"
        {
            return;
#line 705 "MatrixModule.cs"
        }
#line 707 "MatrixModule.cs"
        __syncthreads();
        {
#line 708 "MatrixModule.cs"
            int index = thread;
#line 708 "MatrixModule.cs"
            while (true)
#line 708 "MatrixModule.cs"
            {
#line 708 "MatrixModule.cs"
                bool csharp2cuda_temp_147 = (output)->valid;
#line 708 "MatrixModule.cs"
                bool csharp2cuda_temp_148;
#line 708 "MatrixModule.cs"
                if (csharp2cuda_temp_147)
#line 708 "MatrixModule.cs"
                {
#line 708 "MatrixModule.cs"
                    int csharp2cuda_temp_149 = (first)->count;
#line 708 "MatrixModule.cs"
                    csharp2cuda_temp_148 = ((index) < (csharp2cuda_temp_149));
#line 708 "MatrixModule.cs"
                }
#line 708 "MatrixModule.cs"
                else
#line 708 "MatrixModule.cs"
                {
#line 708 "MatrixModule.cs"
                    csharp2cuda_temp_148 = false;
#line 708 "MatrixModule.cs"
                }
#line 708 "MatrixModule.cs"
                if (!(csharp2cuda_temp_148))
#line 708 "MatrixModule.cs"
                    break;
                float* csharp2cuda_temp_150 = &((result)[index]);
#line 709 "MatrixModule.cs"
                float csharp2cuda_temp_151 = (a)[index];
#line 709 "MatrixModule.cs"
                (*(csharp2cuda_temp_150) = csharp2cuda_temp_151);
#line 708 "MatrixModule.cs"
                int* csharp2cuda_temp_145 = &(index);
#line 708 "MatrixModule.cs"
                int csharp2cuda_temp_146 = *(csharp2cuda_temp_145);
#line 708 "MatrixModule.cs"
                (*(csharp2cuda_temp_145) = csharp2cuda_i32_add(csharp2cuda_temp_146, blockDim.x));
#line 708 "MatrixModule.cs"
            }
#line 708 "MatrixModule.cs"
        }
#line 710 "MatrixModule.cs"
        return;
#line 704 "MatrixModule.cs"
    }
#line 713 "MatrixModule.cs"
    if (((opcode) == (8)))
    {
        if (((thread) == (0)))
        {
            float* csharp2cuda_temp_152 = &((output)->scalar_value);
#line 717 "MatrixModule.cs"
            int csharp2cuda_temp_153 = (first)->count;
#line 717 "MatrixModule.cs"
            (*(csharp2cuda_temp_152) = mathblocks_l2_norm(a, csharp2cuda_temp_153));
            float csharp2cuda_temp_154 = (output)->scalar_value;
#line 718 "MatrixModule.cs"
            if ((!(isfinite(csharp2cuda_temp_154))))
#line 718 "MatrixModule.cs"
            {
#line 718 "MatrixModule.cs"
                int* csharp2cuda_temp_155 = &((output)->valid);
#line 718 "MatrixModule.cs"
                (*(csharp2cuda_temp_155) = 0);
#line 718 "MatrixModule.cs"
            }
#line 716 "MatrixModule.cs"
        }
#line 720 "MatrixModule.cs"
        return;
#line 714 "MatrixModule.cs"
    }
#line 723 "MatrixModule.cs"
    if (((opcode) == (9)))
    {
        int size = (first)->columns;
        bool csharp2cuda_temp_156 = mathblocks_matrix_shape(output, size, size);
#line 726 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_156)))
#line 726 "MatrixModule.cs"
        {
            return;
#line 726 "MatrixModule.cs"
        }
#line 728 "MatrixModule.cs"
        __syncthreads();
        {
#line 729 "MatrixModule.cs"
            int flat = thread;
#line 729 "MatrixModule.cs"
            while (true)
#line 729 "MatrixModule.cs"
            {
#line 729 "MatrixModule.cs"
                bool csharp2cuda_temp_159 = (output)->valid;
#line 729 "MatrixModule.cs"
                bool csharp2cuda_temp_160;
#line 729 "MatrixModule.cs"
                if (csharp2cuda_temp_159)
#line 729 "MatrixModule.cs"
                {
#line 729 "MatrixModule.cs"
                    csharp2cuda_temp_160 = ((flat) < (csharp2cuda_i32_mul(size, size)));
#line 729 "MatrixModule.cs"
                }
#line 729 "MatrixModule.cs"
                else
#line 729 "MatrixModule.cs"
                {
#line 729 "MatrixModule.cs"
                    csharp2cuda_temp_160 = false;
#line 729 "MatrixModule.cs"
                }
#line 729 "MatrixModule.cs"
                if (!(csharp2cuda_temp_160))
#line 729 "MatrixModule.cs"
                    break;
                {
                    int row = csharp2cuda_i32_div(flat, size);
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, size));
                    float sum = 0.0f;
                    {
#line 734 "MatrixModule.cs"
                        int inner = 0;
#line 734 "MatrixModule.cs"
                        while (true)
#line 734 "MatrixModule.cs"
                        {
#line 734 "MatrixModule.cs"
                            int csharp2cuda_temp_162 = (first)->rows;
#line 734 "MatrixModule.cs"
                            if (!(((inner) < (csharp2cuda_temp_162))))
#line 734 "MatrixModule.cs"
                                break;
                            float* csharp2cuda_temp_163 = &(sum);
#line 735 "MatrixModule.cs"
                            float csharp2cuda_temp_164 = *(csharp2cuda_temp_163);
#line 735 "MatrixModule.cs"
                            int csharp2cuda_temp_165 = (first)->columns;
#line 735 "MatrixModule.cs"
                            float csharp2cuda_temp_166 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_165), row)];
#line 735 "MatrixModule.cs"
                            int csharp2cuda_temp_167 = (first)->columns;
#line 735 "MatrixModule.cs"
                            float csharp2cuda_temp_168 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_167), column)];
#line 735 "MatrixModule.cs"
                            (*(csharp2cuda_temp_163) = __fadd_rn(csharp2cuda_temp_164, __fmul_rn(csharp2cuda_temp_166, csharp2cuda_temp_168)));
#line 734 "MatrixModule.cs"
                            int* csharp2cuda_temp_161 = &(inner);
#line 734 "MatrixModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_161));
#line 734 "MatrixModule.cs"
                        }
#line 734 "MatrixModule.cs"
                    }
#line 736 "MatrixModule.cs"
                    float* csharp2cuda_temp_169 = &((result)[flat]);
#line 736 "MatrixModule.cs"
                    (*(csharp2cuda_temp_169) = sum);
                    if ((!(isfinite(sum))))
#line 737 "MatrixModule.cs"
                    {
#line 737 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
#line 737 "MatrixModule.cs"
                    }
#line 730 "MatrixModule.cs"
                }
#line 729 "MatrixModule.cs"
                int* csharp2cuda_temp_157 = &(flat);
#line 729 "MatrixModule.cs"
                int csharp2cuda_temp_158 = *(csharp2cuda_temp_157);
#line 729 "MatrixModule.cs"
                (*(csharp2cuda_temp_157) = csharp2cuda_i32_add(csharp2cuda_temp_158, blockDim.x));
#line 729 "MatrixModule.cs"
            }
#line 729 "MatrixModule.cs"
        }
#line 739 "MatrixModule.cs"
        return;
#line 724 "MatrixModule.cs"
    }
#line 742 "MatrixModule.cs"
    bool csharp2cuda_temp_170;
#line 742 "MatrixModule.cs"
    if (!(((opcode) == (11))))
#line 742 "MatrixModule.cs"
    {
#line 742 "MatrixModule.cs"
        csharp2cuda_temp_170 = ((opcode) == (23));
#line 742 "MatrixModule.cs"
    }
#line 742 "MatrixModule.cs"
    else
#line 742 "MatrixModule.cs"
    {
#line 742 "MatrixModule.cs"
        csharp2cuda_temp_170 = true;
#line 742 "MatrixModule.cs"
    }
#line 742 "MatrixModule.cs"
    if (csharp2cuda_temp_170)
    {
        int csharp2cuda_temp_171 = (first)->count;
#line 744 "MatrixModule.cs"
        int csharp2cuda_temp_172 = (second)->count;
#line 744 "MatrixModule.cs"
        bool csharp2cuda_temp_173 = mathblocks_matrix_shape(output, csharp2cuda_temp_171, csharp2cuda_temp_172);
#line 744 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_173)))
#line 744 "MatrixModule.cs"
        {
            return;
#line 744 "MatrixModule.cs"
        }
#line 746 "MatrixModule.cs"
        if (((thread) == (0)))
        {
            int csharp2cuda_temp_174 = (first)->count;
#line 748 "MatrixModule.cs"
            bool csharp2cuda_temp_175;
#line 748 "MatrixModule.cs"
            if (!(((csharp2cuda_temp_174) <= (0))))
#line 748 "MatrixModule.cs"
            {
#line 748 "MatrixModule.cs"
                int csharp2cuda_temp_176 = (second)->count;
#line 748 "MatrixModule.cs"
                csharp2cuda_temp_175 = ((csharp2cuda_temp_176) <= (0));
#line 748 "MatrixModule.cs"
            }
#line 748 "MatrixModule.cs"
            else
#line 748 "MatrixModule.cs"
            {
#line 748 "MatrixModule.cs"
                csharp2cuda_temp_175 = true;
#line 748 "MatrixModule.cs"
            }
#line 748 "MatrixModule.cs"
            bool csharp2cuda_temp_177;
#line 748 "MatrixModule.cs"
            if (!(csharp2cuda_temp_175))
#line 748 "MatrixModule.cs"
            {
                bool csharp2cuda_temp_178;
#line 749 "MatrixModule.cs"
                if (((opcode) == (11)))
#line 749 "MatrixModule.cs"
                {
#line 749 "MatrixModule.cs"
                    int csharp2cuda_temp_179 = (first)->count;
#line 749 "MatrixModule.cs"
                    float csharp2cuda_temp_180 = (a)[csharp2cuda_i32_sub(csharp2cuda_temp_179, 1)];
#line 749 "MatrixModule.cs"
                    float csharp2cuda_temp_181 = (b)[0];
#line 749 "MatrixModule.cs"
                    csharp2cuda_temp_178 = ((csharp2cuda_temp_180) != (csharp2cuda_temp_181));
#line 749 "MatrixModule.cs"
                }
#line 749 "MatrixModule.cs"
                else
#line 749 "MatrixModule.cs"
                {
#line 749 "MatrixModule.cs"
                    float csharp2cuda_temp_182 = (a)[0];
#line 749 "MatrixModule.cs"
                    float csharp2cuda_temp_183 = (b)[0];
#line 749 "MatrixModule.cs"
                    csharp2cuda_temp_178 = ((csharp2cuda_temp_182) != (csharp2cuda_temp_183));
#line 749 "MatrixModule.cs"
                }
#line 748 "MatrixModule.cs"
                csharp2cuda_temp_177 = csharp2cuda_temp_178;
#line 748 "MatrixModule.cs"
            }
#line 748 "MatrixModule.cs"
            else
#line 748 "MatrixModule.cs"
            {
#line 748 "MatrixModule.cs"
                csharp2cuda_temp_177 = true;
#line 748 "MatrixModule.cs"
            }
#line 748 "MatrixModule.cs"
            if (csharp2cuda_temp_177)
#line 750 "MatrixModule.cs"
            {
                int* csharp2cuda_temp_184 = &((output)->valid);
#line 751 "MatrixModule.cs"
                (*(csharp2cuda_temp_184) = 0);
#line 750 "MatrixModule.cs"
            }
#line 747 "MatrixModule.cs"
        }
#line 754 "MatrixModule.cs"
        __syncthreads();
        {
#line 755 "MatrixModule.cs"
            int flat = thread;
#line 755 "MatrixModule.cs"
            while (true)
#line 755 "MatrixModule.cs"
            {
#line 755 "MatrixModule.cs"
                bool csharp2cuda_temp_187 = (output)->valid;
#line 755 "MatrixModule.cs"
                bool csharp2cuda_temp_188;
#line 755 "MatrixModule.cs"
                if (csharp2cuda_temp_187)
#line 755 "MatrixModule.cs"
                {
#line 755 "MatrixModule.cs"
                    int csharp2cuda_temp_189 = (output)->count;
#line 755 "MatrixModule.cs"
                    csharp2cuda_temp_188 = ((flat) < (csharp2cuda_temp_189));
#line 755 "MatrixModule.cs"
                }
#line 755 "MatrixModule.cs"
                else
#line 755 "MatrixModule.cs"
                {
#line 755 "MatrixModule.cs"
                    csharp2cuda_temp_188 = false;
#line 755 "MatrixModule.cs"
                }
#line 755 "MatrixModule.cs"
                if (!(csharp2cuda_temp_188))
#line 755 "MatrixModule.cs"
                    break;
                {
                    int csharp2cuda_temp_190 = (second)->count;
#line 757 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, csharp2cuda_temp_190);
                    int csharp2cuda_temp_191 = (second)->count;
#line 758 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, csharp2cuda_temp_191));
                    if (((opcode) == (23)))
                    {
                        float* csharp2cuda_temp_192 = &((result)[flat]);
#line 761 "MatrixModule.cs"
                        float csharp2cuda_temp_193;
#line 761 "MatrixModule.cs"
                        if (((column) >= (row)))
#line 761 "MatrixModule.cs"
                        {
#line 761 "MatrixModule.cs"
                            csharp2cuda_temp_193 = (b)[csharp2cuda_i32_sub(column, row)];
#line 761 "MatrixModule.cs"
                        }
#line 761 "MatrixModule.cs"
                        else
#line 761 "MatrixModule.cs"
                        {
#line 761 "MatrixModule.cs"
                            csharp2cuda_temp_193 = (a)[csharp2cuda_i32_sub(row, column)];
#line 761 "MatrixModule.cs"
                        }
#line 761 "MatrixModule.cs"
                        (*(csharp2cuda_temp_192) = csharp2cuda_temp_193);
#line 760 "MatrixModule.cs"
                    }
#line 759 "MatrixModule.cs"
                    else
#line 764 "MatrixModule.cs"
                    {
                        int index = csharp2cuda_i32_add(row, column);
                        float* csharp2cuda_temp_194 = &((result)[flat]);
#line 766 "MatrixModule.cs"
                        int csharp2cuda_temp_195 = (first)->count;
#line 766 "MatrixModule.cs"
                        float csharp2cuda_temp_196;
#line 766 "MatrixModule.cs"
                        if (((index) < (csharp2cuda_temp_195)))
#line 766 "MatrixModule.cs"
                        {
#line 766 "MatrixModule.cs"
                            csharp2cuda_temp_196 = (a)[index];
#line 766 "MatrixModule.cs"
                        }
#line 766 "MatrixModule.cs"
                        else
#line 766 "MatrixModule.cs"
                        {
#line 766 "MatrixModule.cs"
                            int csharp2cuda_temp_197 = (first)->count;
#line 766 "MatrixModule.cs"
                            csharp2cuda_temp_196 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_sub(index, csharp2cuda_temp_197), 1)];
#line 766 "MatrixModule.cs"
                        }
#line 766 "MatrixModule.cs"
                        (*(csharp2cuda_temp_194) = csharp2cuda_temp_196);
#line 764 "MatrixModule.cs"
                    }
#line 756 "MatrixModule.cs"
                }
#line 755 "MatrixModule.cs"
                int* csharp2cuda_temp_185 = &(flat);
#line 755 "MatrixModule.cs"
                int csharp2cuda_temp_186 = *(csharp2cuda_temp_185);
#line 755 "MatrixModule.cs"
                (*(csharp2cuda_temp_185) = csharp2cuda_i32_add(csharp2cuda_temp_186, blockDim.x));
#line 755 "MatrixModule.cs"
            }
#line 755 "MatrixModule.cs"
        }
#line 769 "MatrixModule.cs"
        return;
#line 743 "MatrixModule.cs"
    }
#line 772 "MatrixModule.cs"
    if (((opcode) == (12)))
    {
        int size = 0;
        float csharp2cuda_temp_198 = (first)->scalar_value;
#line 775 "MatrixModule.cs"
        int* csharp2cuda_temp_199 = &(size);
#line 775 "MatrixModule.cs"
        bool valid_size = mathblocks_nonnegative_integer(csharp2cuda_temp_198, csharp2cuda_temp_199);
        bool csharp2cuda_temp_200 = mathblocks_matrix_shape(output, size, size);
#line 776 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_200)))
#line 776 "MatrixModule.cs"
        {
            return;
#line 776 "MatrixModule.cs"
        }
#line 778 "MatrixModule.cs"
        if (((thread) == (0)))
        {
            bool csharp2cuda_temp_201;
#line 780 "MatrixModule.cs"
            if (!((!(valid_size))))
#line 780 "MatrixModule.cs"
            {
#line 780 "MatrixModule.cs"
                csharp2cuda_temp_201 = ((size) <= (0));
#line 780 "MatrixModule.cs"
            }
#line 780 "MatrixModule.cs"
            else
#line 780 "MatrixModule.cs"
            {
#line 780 "MatrixModule.cs"
                csharp2cuda_temp_201 = true;
#line 780 "MatrixModule.cs"
            }
#line 780 "MatrixModule.cs"
            bool csharp2cuda_temp_202;
#line 780 "MatrixModule.cs"
            if (!(csharp2cuda_temp_201))
#line 780 "MatrixModule.cs"
            {
#line 780 "MatrixModule.cs"
                csharp2cuda_temp_202 = ((size) > (mathblocks_limit_matrix_size()));
#line 780 "MatrixModule.cs"
            }
#line 780 "MatrixModule.cs"
            else
#line 780 "MatrixModule.cs"
            {
#line 780 "MatrixModule.cs"
                csharp2cuda_temp_202 = true;
#line 780 "MatrixModule.cs"
            }
#line 780 "MatrixModule.cs"
            if (csharp2cuda_temp_202)
#line 780 "MatrixModule.cs"
            {
#line 780 "MatrixModule.cs"
                int* csharp2cuda_temp_203 = &((output)->valid);
#line 780 "MatrixModule.cs"
                (*(csharp2cuda_temp_203) = 0);
#line 780 "MatrixModule.cs"
            }
#line 779 "MatrixModule.cs"
        }
#line 782 "MatrixModule.cs"
        __syncthreads();
        {
#line 783 "MatrixModule.cs"
            int flat = thread;
#line 783 "MatrixModule.cs"
            while (true)
#line 783 "MatrixModule.cs"
            {
#line 783 "MatrixModule.cs"
                bool csharp2cuda_temp_206 = (output)->valid;
#line 783 "MatrixModule.cs"
                bool csharp2cuda_temp_207;
#line 783 "MatrixModule.cs"
                if (csharp2cuda_temp_206)
#line 783 "MatrixModule.cs"
                {
#line 783 "MatrixModule.cs"
                    csharp2cuda_temp_207 = ((flat) < (csharp2cuda_i32_mul(size, size)));
#line 783 "MatrixModule.cs"
                }
#line 783 "MatrixModule.cs"
                else
#line 783 "MatrixModule.cs"
                {
#line 783 "MatrixModule.cs"
                    csharp2cuda_temp_207 = false;
#line 783 "MatrixModule.cs"
                }
#line 783 "MatrixModule.cs"
                if (!(csharp2cuda_temp_207))
#line 783 "MatrixModule.cs"
                    break;
                {
                    int row = csharp2cuda_i32_div(flat, size);
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, size));
                    float* csharp2cuda_temp_208 = &((result)[flat]);
#line 787 "MatrixModule.cs"
                    float csharp2cuda_temp_209;
#line 787 "MatrixModule.cs"
                    if (((row) == (column)))
#line 787 "MatrixModule.cs"
                    {
#line 787 "MatrixModule.cs"
                        csharp2cuda_temp_209 = 1.0f;
#line 787 "MatrixModule.cs"
                    }
#line 787 "MatrixModule.cs"
                    else
#line 787 "MatrixModule.cs"
                    {
#line 787 "MatrixModule.cs"
                        csharp2cuda_temp_209 = 0.0f;
#line 787 "MatrixModule.cs"
                    }
#line 787 "MatrixModule.cs"
                    (*(csharp2cuda_temp_208) = csharp2cuda_temp_209);
#line 784 "MatrixModule.cs"
                }
#line 783 "MatrixModule.cs"
                int* csharp2cuda_temp_204 = &(flat);
#line 783 "MatrixModule.cs"
                int csharp2cuda_temp_205 = *(csharp2cuda_temp_204);
#line 783 "MatrixModule.cs"
                (*(csharp2cuda_temp_204) = csharp2cuda_i32_add(csharp2cuda_temp_205, blockDim.x));
#line 783 "MatrixModule.cs"
            }
#line 783 "MatrixModule.cs"
        }
#line 789 "MatrixModule.cs"
        return;
#line 773 "MatrixModule.cs"
    }
#line 792 "MatrixModule.cs"
    if (((opcode) == (13)))
    {
#line 795 "MatrixModule.cs"
        int csharp2cuda_temp_210 = (first)->rows;
#line 795 "MatrixModule.cs"
        int csharp2cuda_temp_211 = (second)->rows;
#line 795 "MatrixModule.cs"
        long long tall = csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_210)), ((long long)(csharp2cuda_temp_211)));
        int csharp2cuda_temp_212 = (first)->columns;
#line 796 "MatrixModule.cs"
        int csharp2cuda_temp_213 = (second)->columns;
#line 796 "MatrixModule.cs"
        long long wide = csharp2cuda_i64_mul(((long long)(csharp2cuda_temp_212)), ((long long)(csharp2cuda_temp_213)));
        bool csharp2cuda_temp_214;
#line 797 "MatrixModule.cs"
        if (!(((tall) > (2147483647LL))))
#line 797 "MatrixModule.cs"
        {
#line 797 "MatrixModule.cs"
            csharp2cuda_temp_214 = ((wide) > (2147483647LL));
#line 797 "MatrixModule.cs"
        }
#line 797 "MatrixModule.cs"
        else
#line 797 "MatrixModule.cs"
        {
#line 797 "MatrixModule.cs"
            csharp2cuda_temp_214 = true;
#line 797 "MatrixModule.cs"
        }
#line 797 "MatrixModule.cs"
        if (csharp2cuda_temp_214)
        {
            if (((thread) == (0)))
            {
                int* csharp2cuda_temp_215 = &((output)->count);
#line 801 "MatrixModule.cs"
                (*(csharp2cuda_temp_215) = csharp2cuda_i32_neg(1));
                int* csharp2cuda_temp_216 = &((output)->valid);
#line 802 "MatrixModule.cs"
                (*(csharp2cuda_temp_216) = 0);
#line 800 "MatrixModule.cs"
            }
#line 804 "MatrixModule.cs"
            return;
#line 798 "MatrixModule.cs"
        }
#line 806 "MatrixModule.cs"
        int rows = csharp2cuda_i32_from_bits(tall);
        int columns = csharp2cuda_i32_from_bits(wide);
        bool csharp2cuda_temp_217 = mathblocks_matrix_shape(output, rows, columns);
#line 808 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_217)))
#line 808 "MatrixModule.cs"
        {
            return;
#line 808 "MatrixModule.cs"
        }
#line 810 "MatrixModule.cs"
        __syncthreads();
        {
#line 811 "MatrixModule.cs"
            int flat = thread;
#line 811 "MatrixModule.cs"
            while (true)
#line 811 "MatrixModule.cs"
            {
#line 811 "MatrixModule.cs"
                bool csharp2cuda_temp_220 = (output)->valid;
#line 811 "MatrixModule.cs"
                bool csharp2cuda_temp_221;
#line 811 "MatrixModule.cs"
                if (csharp2cuda_temp_220)
#line 811 "MatrixModule.cs"
                {
#line 811 "MatrixModule.cs"
                    csharp2cuda_temp_221 = ((flat) < (csharp2cuda_i32_mul(rows, columns)));
#line 811 "MatrixModule.cs"
                }
#line 811 "MatrixModule.cs"
                else
#line 811 "MatrixModule.cs"
                {
#line 811 "MatrixModule.cs"
                    csharp2cuda_temp_221 = false;
#line 811 "MatrixModule.cs"
                }
#line 811 "MatrixModule.cs"
                if (!(csharp2cuda_temp_221))
#line 811 "MatrixModule.cs"
                    break;
                {
                    int row = csharp2cuda_i32_div(flat, columns);
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, columns));
                    int csharp2cuda_temp_222 = (second)->rows;
#line 815 "MatrixModule.cs"
                    int left_row = csharp2cuda_i32_div(row, csharp2cuda_temp_222);
                    int csharp2cuda_temp_223 = (second)->rows;
#line 816 "MatrixModule.cs"
                    int right_row = csharp2cuda_i32_sub(row, csharp2cuda_i32_mul(left_row, csharp2cuda_temp_223));
                    int csharp2cuda_temp_224 = (second)->columns;
#line 817 "MatrixModule.cs"
                    int left_column = csharp2cuda_i32_div(column, csharp2cuda_temp_224);
                    int csharp2cuda_temp_225 = (second)->columns;
#line 818 "MatrixModule.cs"
                    int right_column = csharp2cuda_i32_sub(column, csharp2cuda_i32_mul(left_column, csharp2cuda_temp_225));
                    float* csharp2cuda_temp_226 = &((result)[flat]);
#line 819 "MatrixModule.cs"
                    int csharp2cuda_temp_227 = (first)->columns;
#line 819 "MatrixModule.cs"
                    float csharp2cuda_temp_228 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left_row, csharp2cuda_temp_227), left_column)];
                    int csharp2cuda_temp_229 = (second)->columns;
#line 820 "MatrixModule.cs"
                    float csharp2cuda_temp_230 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right_row, csharp2cuda_temp_229), right_column)];
#line 819 "MatrixModule.cs"
                    (*(csharp2cuda_temp_226) = __fmul_rn(csharp2cuda_temp_228, csharp2cuda_temp_230));
#line 821 "MatrixModule.cs"
                    float csharp2cuda_temp_231 = (result)[flat];
#line 821 "MatrixModule.cs"
                    if ((!(isfinite(csharp2cuda_temp_231))))
#line 821 "MatrixModule.cs"
                    {
#line 821 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
#line 821 "MatrixModule.cs"
                    }
#line 812 "MatrixModule.cs"
                }
#line 811 "MatrixModule.cs"
                int* csharp2cuda_temp_218 = &(flat);
#line 811 "MatrixModule.cs"
                int csharp2cuda_temp_219 = *(csharp2cuda_temp_218);
#line 811 "MatrixModule.cs"
                (*(csharp2cuda_temp_218) = csharp2cuda_i32_add(csharp2cuda_temp_219, blockDim.x));
#line 811 "MatrixModule.cs"
            }
#line 811 "MatrixModule.cs"
        }
#line 823 "MatrixModule.cs"
        return;
#line 793 "MatrixModule.cs"
    }
#line 826 "MatrixModule.cs"
    if (((opcode) == (14)))
    {
        int csharp2cuda_temp_232 = (first)->rows;
#line 828 "MatrixModule.cs"
        bool csharp2cuda_temp_233 = mathblocks_set_vector_shape(output, csharp2cuda_temp_232, thread);
#line 828 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_233)))
#line 828 "MatrixModule.cs"
        {
            return;
#line 828 "MatrixModule.cs"
        }
#line 830 "MatrixModule.cs"
        if (((thread) == (0)))
        {
            int csharp2cuda_temp_234 = (first)->columns;
#line 832 "MatrixModule.cs"
            int csharp2cuda_temp_235 = (second)->count;
#line 832 "MatrixModule.cs"
            if (((csharp2cuda_temp_234) != (csharp2cuda_temp_235)))
#line 832 "MatrixModule.cs"
            {
#line 832 "MatrixModule.cs"
                int* csharp2cuda_temp_236 = &((output)->valid);
#line 832 "MatrixModule.cs"
                (*(csharp2cuda_temp_236) = 0);
#line 832 "MatrixModule.cs"
            }
#line 831 "MatrixModule.cs"
        }
#line 834 "MatrixModule.cs"
        __syncthreads();
        {
#line 835 "MatrixModule.cs"
            int row = thread;
#line 835 "MatrixModule.cs"
            while (true)
#line 835 "MatrixModule.cs"
            {
#line 835 "MatrixModule.cs"
                bool csharp2cuda_temp_239 = (output)->valid;
#line 835 "MatrixModule.cs"
                bool csharp2cuda_temp_240;
#line 835 "MatrixModule.cs"
                if (csharp2cuda_temp_239)
#line 835 "MatrixModule.cs"
                {
#line 835 "MatrixModule.cs"
                    int csharp2cuda_temp_241 = (first)->rows;
#line 835 "MatrixModule.cs"
                    csharp2cuda_temp_240 = ((row) < (csharp2cuda_temp_241));
#line 835 "MatrixModule.cs"
                }
#line 835 "MatrixModule.cs"
                else
#line 835 "MatrixModule.cs"
                {
#line 835 "MatrixModule.cs"
                    csharp2cuda_temp_240 = false;
#line 835 "MatrixModule.cs"
                }
#line 835 "MatrixModule.cs"
                if (!(csharp2cuda_temp_240))
#line 835 "MatrixModule.cs"
                    break;
                {
                    float sum = 0.0f;
                    {
#line 838 "MatrixModule.cs"
                        int column = 0;
#line 838 "MatrixModule.cs"
                        while (true)
#line 838 "MatrixModule.cs"
                        {
#line 838 "MatrixModule.cs"
                            int csharp2cuda_temp_243 = (first)->columns;
#line 838 "MatrixModule.cs"
                            if (!(((column) < (csharp2cuda_temp_243))))
#line 838 "MatrixModule.cs"
                                break;
                            float* csharp2cuda_temp_244 = &(sum);
#line 839 "MatrixModule.cs"
                            float csharp2cuda_temp_245 = *(csharp2cuda_temp_244);
#line 839 "MatrixModule.cs"
                            int csharp2cuda_temp_246 = (first)->columns;
#line 839 "MatrixModule.cs"
                            float csharp2cuda_temp_247 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_246), column)];
#line 839 "MatrixModule.cs"
                            float csharp2cuda_temp_248 = (b)[column];
#line 839 "MatrixModule.cs"
                            (*(csharp2cuda_temp_244) = __fadd_rn(csharp2cuda_temp_245, __fmul_rn(csharp2cuda_temp_247, csharp2cuda_temp_248)));
#line 838 "MatrixModule.cs"
                            int* csharp2cuda_temp_242 = &(column);
#line 838 "MatrixModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_242));
#line 838 "MatrixModule.cs"
                        }
#line 838 "MatrixModule.cs"
                    }
#line 840 "MatrixModule.cs"
                    float* csharp2cuda_temp_249 = &((result)[row]);
#line 840 "MatrixModule.cs"
                    (*(csharp2cuda_temp_249) = sum);
                    if ((!(isfinite(sum))))
#line 841 "MatrixModule.cs"
                    {
#line 841 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
#line 841 "MatrixModule.cs"
                    }
#line 836 "MatrixModule.cs"
                }
#line 835 "MatrixModule.cs"
                int* csharp2cuda_temp_237 = &(row);
#line 835 "MatrixModule.cs"
                int csharp2cuda_temp_238 = *(csharp2cuda_temp_237);
#line 835 "MatrixModule.cs"
                (*(csharp2cuda_temp_237) = csharp2cuda_i32_add(csharp2cuda_temp_238, blockDim.x));
#line 835 "MatrixModule.cs"
            }
#line 835 "MatrixModule.cs"
        }
#line 843 "MatrixModule.cs"
        return;
#line 827 "MatrixModule.cs"
    }
#line 846 "MatrixModule.cs"
    if (((opcode) == (15)))
    {
        int csharp2cuda_temp_250 = (first)->rows;
#line 848 "MatrixModule.cs"
        int csharp2cuda_temp_251 = (second)->columns;
#line 848 "MatrixModule.cs"
        bool csharp2cuda_temp_252 = mathblocks_matrix_shape(output, csharp2cuda_temp_250, csharp2cuda_temp_251);
#line 848 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_252)))
#line 848 "MatrixModule.cs"
        {
            return;
#line 848 "MatrixModule.cs"
        }
#line 850 "MatrixModule.cs"
        if (((thread) == (0)))
        {
            int csharp2cuda_temp_253 = (first)->columns;
#line 852 "MatrixModule.cs"
            int csharp2cuda_temp_254 = (second)->rows;
#line 852 "MatrixModule.cs"
            if (((csharp2cuda_temp_253) != (csharp2cuda_temp_254)))
#line 852 "MatrixModule.cs"
            {
#line 852 "MatrixModule.cs"
                int* csharp2cuda_temp_255 = &((output)->valid);
#line 852 "MatrixModule.cs"
                (*(csharp2cuda_temp_255) = 0);
#line 852 "MatrixModule.cs"
            }
#line 851 "MatrixModule.cs"
        }
#line 854 "MatrixModule.cs"
        __syncthreads();
        {
#line 855 "MatrixModule.cs"
            int flat = thread;
#line 855 "MatrixModule.cs"
            while (true)
#line 855 "MatrixModule.cs"
            {
#line 855 "MatrixModule.cs"
                bool csharp2cuda_temp_258 = (output)->valid;
#line 855 "MatrixModule.cs"
                bool csharp2cuda_temp_259;
#line 855 "MatrixModule.cs"
                if (csharp2cuda_temp_258)
#line 855 "MatrixModule.cs"
                {
#line 855 "MatrixModule.cs"
                    int csharp2cuda_temp_260 = (output)->count;
#line 855 "MatrixModule.cs"
                    csharp2cuda_temp_259 = ((flat) < (csharp2cuda_temp_260));
#line 855 "MatrixModule.cs"
                }
#line 855 "MatrixModule.cs"
                else
#line 855 "MatrixModule.cs"
                {
#line 855 "MatrixModule.cs"
                    csharp2cuda_temp_259 = false;
#line 855 "MatrixModule.cs"
                }
#line 855 "MatrixModule.cs"
                if (!(csharp2cuda_temp_259))
#line 855 "MatrixModule.cs"
                    break;
                {
                    int csharp2cuda_temp_261 = (second)->columns;
#line 857 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, csharp2cuda_temp_261);
                    int csharp2cuda_temp_262 = (second)->columns;
#line 858 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, csharp2cuda_temp_262));
                    float sum = 0.0f;
                    {
#line 860 "MatrixModule.cs"
                        int inner = 0;
#line 860 "MatrixModule.cs"
                        while (true)
#line 860 "MatrixModule.cs"
                        {
#line 860 "MatrixModule.cs"
                            int csharp2cuda_temp_264 = (first)->columns;
#line 860 "MatrixModule.cs"
                            if (!(((inner) < (csharp2cuda_temp_264))))
#line 860 "MatrixModule.cs"
                                break;
                            float* csharp2cuda_temp_265 = &(sum);
#line 861 "MatrixModule.cs"
                            float csharp2cuda_temp_266 = *(csharp2cuda_temp_265);
#line 861 "MatrixModule.cs"
                            int csharp2cuda_temp_267 = (first)->columns;
#line 861 "MatrixModule.cs"
                            float csharp2cuda_temp_268 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_267), inner)];
#line 861 "MatrixModule.cs"
                            int csharp2cuda_temp_269 = (second)->columns;
#line 861 "MatrixModule.cs"
                            float csharp2cuda_temp_270 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_269), column)];
#line 861 "MatrixModule.cs"
                            (*(csharp2cuda_temp_265) = __fadd_rn(csharp2cuda_temp_266, __fmul_rn(csharp2cuda_temp_268, csharp2cuda_temp_270)));
#line 860 "MatrixModule.cs"
                            int* csharp2cuda_temp_263 = &(inner);
#line 860 "MatrixModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_263));
#line 860 "MatrixModule.cs"
                        }
#line 860 "MatrixModule.cs"
                    }
#line 862 "MatrixModule.cs"
                    float* csharp2cuda_temp_271 = &((result)[flat]);
#line 862 "MatrixModule.cs"
                    (*(csharp2cuda_temp_271) = sum);
                    if ((!(isfinite(sum))))
#line 863 "MatrixModule.cs"
                    {
#line 863 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
#line 863 "MatrixModule.cs"
                    }
#line 856 "MatrixModule.cs"
                }
#line 855 "MatrixModule.cs"
                int* csharp2cuda_temp_256 = &(flat);
#line 855 "MatrixModule.cs"
                int csharp2cuda_temp_257 = *(csharp2cuda_temp_256);
#line 855 "MatrixModule.cs"
                (*(csharp2cuda_temp_256) = csharp2cuda_i32_add(csharp2cuda_temp_257, blockDim.x));
#line 855 "MatrixModule.cs"
            }
#line 855 "MatrixModule.cs"
        }
#line 865 "MatrixModule.cs"
        return;
#line 847 "MatrixModule.cs"
    }
#line 868 "MatrixModule.cs"
    if (((opcode) == (16)))
    {
        int csharp2cuda_temp_272 = (first)->count;
#line 870 "MatrixModule.cs"
        int csharp2cuda_temp_273 = (second)->count;
#line 870 "MatrixModule.cs"
        bool csharp2cuda_temp_274 = mathblocks_matrix_shape(output, csharp2cuda_temp_272, csharp2cuda_temp_273);
#line 870 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_274)))
#line 870 "MatrixModule.cs"
        {
            return;
#line 870 "MatrixModule.cs"
        }
#line 872 "MatrixModule.cs"
        __syncthreads();
        {
#line 873 "MatrixModule.cs"
            int flat = thread;
#line 873 "MatrixModule.cs"
            while (true)
#line 873 "MatrixModule.cs"
            {
#line 873 "MatrixModule.cs"
                bool csharp2cuda_temp_277 = (output)->valid;
#line 873 "MatrixModule.cs"
                bool csharp2cuda_temp_278;
#line 873 "MatrixModule.cs"
                if (csharp2cuda_temp_277)
#line 873 "MatrixModule.cs"
                {
#line 873 "MatrixModule.cs"
                    int csharp2cuda_temp_279 = (output)->count;
#line 873 "MatrixModule.cs"
                    csharp2cuda_temp_278 = ((flat) < (csharp2cuda_temp_279));
#line 873 "MatrixModule.cs"
                }
#line 873 "MatrixModule.cs"
                else
#line 873 "MatrixModule.cs"
                {
#line 873 "MatrixModule.cs"
                    csharp2cuda_temp_278 = false;
#line 873 "MatrixModule.cs"
                }
#line 873 "MatrixModule.cs"
                if (!(csharp2cuda_temp_278))
#line 873 "MatrixModule.cs"
                    break;
                {
                    int csharp2cuda_temp_280 = (second)->count;
#line 875 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, csharp2cuda_temp_280);
                    int csharp2cuda_temp_281 = (second)->count;
#line 876 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, csharp2cuda_temp_281));
                    float* csharp2cuda_temp_282 = &((result)[flat]);
#line 877 "MatrixModule.cs"
                    float csharp2cuda_temp_283 = (a)[row];
#line 877 "MatrixModule.cs"
                    float csharp2cuda_temp_284 = (b)[column];
#line 877 "MatrixModule.cs"
                    (*(csharp2cuda_temp_282) = __fmul_rn(csharp2cuda_temp_283, csharp2cuda_temp_284));
                    float csharp2cuda_temp_285 = (result)[flat];
#line 878 "MatrixModule.cs"
                    if ((!(isfinite(csharp2cuda_temp_285))))
#line 878 "MatrixModule.cs"
                    {
#line 878 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
#line 878 "MatrixModule.cs"
                    }
#line 874 "MatrixModule.cs"
                }
#line 873 "MatrixModule.cs"
                int* csharp2cuda_temp_275 = &(flat);
#line 873 "MatrixModule.cs"
                int csharp2cuda_temp_276 = *(csharp2cuda_temp_275);
#line 873 "MatrixModule.cs"
                (*(csharp2cuda_temp_275) = csharp2cuda_i32_add(csharp2cuda_temp_276, blockDim.x));
#line 873 "MatrixModule.cs"
            }
#line 873 "MatrixModule.cs"
        }
#line 880 "MatrixModule.cs"
        return;
#line 869 "MatrixModule.cs"
    }
#line 883 "MatrixModule.cs"
    if (((opcode) == (17)))
    {
        int rows = 0;
        int columns = 0;
        float csharp2cuda_temp_286 = (second)->scalar_value;
#line 887 "MatrixModule.cs"
        int* csharp2cuda_temp_287 = &(rows);
#line 887 "MatrixModule.cs"
        bool valid_rows = mathblocks_nonnegative_integer(csharp2cuda_temp_286, csharp2cuda_temp_287);
        float csharp2cuda_temp_288 = (third)->scalar_value;
#line 888 "MatrixModule.cs"
        int* csharp2cuda_temp_289 = &(columns);
#line 888 "MatrixModule.cs"
        bool valid_columns = mathblocks_nonnegative_integer(csharp2cuda_temp_288, csharp2cuda_temp_289);
        bool csharp2cuda_temp_290 = mathblocks_matrix_shape(output, rows, columns);
#line 889 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_290)))
#line 889 "MatrixModule.cs"
        {
            return;
#line 889 "MatrixModule.cs"
        }
#line 891 "MatrixModule.cs"
        if (((thread) == (0)))
        {
            bool csharp2cuda_temp_291;
#line 893 "MatrixModule.cs"
            if (!((!(valid_rows))))
#line 893 "MatrixModule.cs"
            {
#line 893 "MatrixModule.cs"
                csharp2cuda_temp_291 = (!(valid_columns));
#line 893 "MatrixModule.cs"
            }
#line 893 "MatrixModule.cs"
            else
#line 893 "MatrixModule.cs"
            {
#line 893 "MatrixModule.cs"
                csharp2cuda_temp_291 = true;
#line 893 "MatrixModule.cs"
            }
#line 893 "MatrixModule.cs"
            bool csharp2cuda_temp_292;
#line 893 "MatrixModule.cs"
            if (!(csharp2cuda_temp_291))
#line 893 "MatrixModule.cs"
            {
#line 893 "MatrixModule.cs"
                csharp2cuda_temp_292 = ((rows) <= (0));
#line 893 "MatrixModule.cs"
            }
#line 893 "MatrixModule.cs"
            else
#line 893 "MatrixModule.cs"
            {
#line 893 "MatrixModule.cs"
                csharp2cuda_temp_292 = true;
#line 893 "MatrixModule.cs"
            }
#line 893 "MatrixModule.cs"
            bool csharp2cuda_temp_293;
#line 893 "MatrixModule.cs"
            if (!(csharp2cuda_temp_292))
#line 893 "MatrixModule.cs"
            {
#line 893 "MatrixModule.cs"
                csharp2cuda_temp_293 = ((columns) <= (0));
#line 893 "MatrixModule.cs"
            }
#line 893 "MatrixModule.cs"
            else
#line 893 "MatrixModule.cs"
            {
#line 893 "MatrixModule.cs"
                csharp2cuda_temp_293 = true;
#line 893 "MatrixModule.cs"
            }
#line 893 "MatrixModule.cs"
            bool csharp2cuda_temp_294;
#line 893 "MatrixModule.cs"
            if (!(csharp2cuda_temp_293))
#line 893 "MatrixModule.cs"
            {
                int csharp2cuda_temp_295 = (first)->count;
#line 893 "MatrixModule.cs"
                csharp2cuda_temp_294 = ((csharp2cuda_i64_mul(((long long)(rows)), ((long long)(columns)))) != (((long long)(csharp2cuda_temp_295))));
#line 893 "MatrixModule.cs"
            }
#line 893 "MatrixModule.cs"
            else
#line 893 "MatrixModule.cs"
            {
#line 893 "MatrixModule.cs"
                csharp2cuda_temp_294 = true;
#line 893 "MatrixModule.cs"
            }
#line 893 "MatrixModule.cs"
            if (csharp2cuda_temp_294)
#line 895 "MatrixModule.cs"
            {
                int* csharp2cuda_temp_296 = &((output)->valid);
#line 896 "MatrixModule.cs"
                (*(csharp2cuda_temp_296) = 0);
#line 895 "MatrixModule.cs"
            }
#line 892 "MatrixModule.cs"
        }
#line 899 "MatrixModule.cs"
        __syncthreads();
        {
#line 900 "MatrixModule.cs"
            int index = thread;
#line 900 "MatrixModule.cs"
            while (true)
#line 900 "MatrixModule.cs"
            {
#line 900 "MatrixModule.cs"
                bool csharp2cuda_temp_299 = (output)->valid;
#line 900 "MatrixModule.cs"
                bool csharp2cuda_temp_300;
#line 900 "MatrixModule.cs"
                if (csharp2cuda_temp_299)
#line 900 "MatrixModule.cs"
                {
#line 900 "MatrixModule.cs"
                    int csharp2cuda_temp_301 = (first)->count;
#line 900 "MatrixModule.cs"
                    csharp2cuda_temp_300 = ((index) < (csharp2cuda_temp_301));
#line 900 "MatrixModule.cs"
                }
#line 900 "MatrixModule.cs"
                else
#line 900 "MatrixModule.cs"
                {
#line 900 "MatrixModule.cs"
                    csharp2cuda_temp_300 = false;
#line 900 "MatrixModule.cs"
                }
#line 900 "MatrixModule.cs"
                if (!(csharp2cuda_temp_300))
#line 900 "MatrixModule.cs"
                    break;
                float* csharp2cuda_temp_302 = &((result)[index]);
#line 901 "MatrixModule.cs"
                float csharp2cuda_temp_303 = (a)[index];
#line 901 "MatrixModule.cs"
                (*(csharp2cuda_temp_302) = csharp2cuda_temp_303);
#line 900 "MatrixModule.cs"
                int* csharp2cuda_temp_297 = &(index);
#line 900 "MatrixModule.cs"
                int csharp2cuda_temp_298 = *(csharp2cuda_temp_297);
#line 900 "MatrixModule.cs"
                (*(csharp2cuda_temp_297) = csharp2cuda_i32_add(csharp2cuda_temp_298, blockDim.x));
#line 900 "MatrixModule.cs"
            }
#line 900 "MatrixModule.cs"
        }
#line 902 "MatrixModule.cs"
        return;
#line 884 "MatrixModule.cs"
    }
#line 905 "MatrixModule.cs"
    if (((opcode) == (20)))
    {
        int csharp2cuda_temp_304 = (first)->rows;
#line 907 "MatrixModule.cs"
        int csharp2cuda_temp_305 = (first)->columns;
#line 907 "MatrixModule.cs"
        bool csharp2cuda_temp_306 = mathblocks_matrix_shape(output, csharp2cuda_temp_304, csharp2cuda_temp_305);
#line 907 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_306)))
#line 907 "MatrixModule.cs"
        {
            return;
#line 907 "MatrixModule.cs"
        }
#line 909 "MatrixModule.cs"
        __syncthreads();
        {
#line 910 "MatrixModule.cs"
            int index = thread;
#line 910 "MatrixModule.cs"
            while (true)
#line 910 "MatrixModule.cs"
            {
#line 910 "MatrixModule.cs"
                bool csharp2cuda_temp_309 = (output)->valid;
#line 910 "MatrixModule.cs"
                bool csharp2cuda_temp_310;
#line 910 "MatrixModule.cs"
                if (csharp2cuda_temp_309)
#line 910 "MatrixModule.cs"
                {
#line 910 "MatrixModule.cs"
                    int csharp2cuda_temp_311 = (first)->count;
#line 910 "MatrixModule.cs"
                    csharp2cuda_temp_310 = ((index) < (csharp2cuda_temp_311));
#line 910 "MatrixModule.cs"
                }
#line 910 "MatrixModule.cs"
                else
#line 910 "MatrixModule.cs"
                {
#line 910 "MatrixModule.cs"
                    csharp2cuda_temp_310 = false;
#line 910 "MatrixModule.cs"
                }
#line 910 "MatrixModule.cs"
                if (!(csharp2cuda_temp_310))
#line 910 "MatrixModule.cs"
                    break;
                {
                    float* csharp2cuda_temp_312 = &((result)[index]);
#line 912 "MatrixModule.cs"
                    float csharp2cuda_temp_313 = (a)[index];
#line 912 "MatrixModule.cs"
                    float csharp2cuda_temp_314 = (second)->scalar_value;
#line 912 "MatrixModule.cs"
                    (*(csharp2cuda_temp_312) = __fmul_rn(csharp2cuda_temp_313, csharp2cuda_temp_314));
                    float csharp2cuda_temp_315 = (result)[index];
#line 913 "MatrixModule.cs"
                    if ((!(isfinite(csharp2cuda_temp_315))))
#line 913 "MatrixModule.cs"
                    {
#line 913 "MatrixModule.cs"
                        atomicExch(&((output)->valid), 0);
#line 913 "MatrixModule.cs"
                    }
#line 911 "MatrixModule.cs"
                }
#line 910 "MatrixModule.cs"
                int* csharp2cuda_temp_307 = &(index);
#line 910 "MatrixModule.cs"
                int csharp2cuda_temp_308 = *(csharp2cuda_temp_307);
#line 910 "MatrixModule.cs"
                (*(csharp2cuda_temp_307) = csharp2cuda_i32_add(csharp2cuda_temp_308, blockDim.x));
#line 910 "MatrixModule.cs"
            }
#line 910 "MatrixModule.cs"
        }
#line 915 "MatrixModule.cs"
        return;
#line 906 "MatrixModule.cs"
    }
#line 918 "MatrixModule.cs"
    if (((opcode) == (21)))
    {
        int csharp2cuda_temp_316 = (first)->count;
#line 920 "MatrixModule.cs"
        bool csharp2cuda_temp_317 = mathblocks_matrix_shape(output, 2, csharp2cuda_temp_316);
#line 920 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_317)))
#line 920 "MatrixModule.cs"
        {
            return;
#line 920 "MatrixModule.cs"
        }
#line 922 "MatrixModule.cs"
        if (((thread) == (0)))
        {
            int csharp2cuda_temp_318 = (first)->count;
#line 924 "MatrixModule.cs"
            int csharp2cuda_temp_319 = (second)->count;
#line 924 "MatrixModule.cs"
            if (((csharp2cuda_temp_318) != (csharp2cuda_temp_319)))
#line 924 "MatrixModule.cs"
            {
#line 924 "MatrixModule.cs"
                int* csharp2cuda_temp_320 = &((output)->valid);
#line 924 "MatrixModule.cs"
                (*(csharp2cuda_temp_320) = 0);
#line 924 "MatrixModule.cs"
            }
#line 923 "MatrixModule.cs"
        }
#line 926 "MatrixModule.cs"
        __syncthreads();
        {
#line 927 "MatrixModule.cs"
            int index = thread;
#line 927 "MatrixModule.cs"
            while (true)
#line 927 "MatrixModule.cs"
            {
#line 927 "MatrixModule.cs"
                bool csharp2cuda_temp_323 = (output)->valid;
#line 927 "MatrixModule.cs"
                bool csharp2cuda_temp_324;
#line 927 "MatrixModule.cs"
                if (csharp2cuda_temp_323)
#line 927 "MatrixModule.cs"
                {
#line 927 "MatrixModule.cs"
                    int csharp2cuda_temp_325 = (first)->count;
#line 927 "MatrixModule.cs"
                    csharp2cuda_temp_324 = ((index) < (csharp2cuda_temp_325));
#line 927 "MatrixModule.cs"
                }
#line 927 "MatrixModule.cs"
                else
#line 927 "MatrixModule.cs"
                {
#line 927 "MatrixModule.cs"
                    csharp2cuda_temp_324 = false;
#line 927 "MatrixModule.cs"
                }
#line 927 "MatrixModule.cs"
                if (!(csharp2cuda_temp_324))
#line 927 "MatrixModule.cs"
                    break;
                {
                    float* csharp2cuda_temp_326 = &((result)[index]);
#line 929 "MatrixModule.cs"
                    float csharp2cuda_temp_327 = (a)[index];
#line 929 "MatrixModule.cs"
                    (*(csharp2cuda_temp_326) = csharp2cuda_temp_327);
                    int csharp2cuda_temp_328 = (first)->count;
#line 930 "MatrixModule.cs"
                    float* csharp2cuda_temp_329 = &((result)[csharp2cuda_i32_add(csharp2cuda_temp_328, index)]);
#line 930 "MatrixModule.cs"
                    float csharp2cuda_temp_330 = (b)[index];
#line 930 "MatrixModule.cs"
                    (*(csharp2cuda_temp_329) = csharp2cuda_temp_330);
#line 928 "MatrixModule.cs"
                }
#line 927 "MatrixModule.cs"
                int* csharp2cuda_temp_321 = &(index);
#line 927 "MatrixModule.cs"
                int csharp2cuda_temp_322 = *(csharp2cuda_temp_321);
#line 927 "MatrixModule.cs"
                (*(csharp2cuda_temp_321) = csharp2cuda_i32_add(csharp2cuda_temp_322, blockDim.x));
#line 927 "MatrixModule.cs"
            }
#line 927 "MatrixModule.cs"
        }
#line 932 "MatrixModule.cs"
        return;
#line 919 "MatrixModule.cs"
    }
#line 935 "MatrixModule.cs"
    if (((opcode) == (24)))
    {
        if (((thread) == (0)))
        {
            int csharp2cuda_temp_331 = (first)->rows;
#line 939 "MatrixModule.cs"
            int csharp2cuda_temp_332 = (first)->columns;
#line 939 "MatrixModule.cs"
            if (((csharp2cuda_temp_331) != (csharp2cuda_temp_332)))
            {
                int* csharp2cuda_temp_333 = &((output)->valid);
#line 941 "MatrixModule.cs"
                (*(csharp2cuda_temp_333) = 0);
                return;
#line 940 "MatrixModule.cs"
            }
#line 944 "MatrixModule.cs"
            float trace = 0.0f;
            {
#line 945 "MatrixModule.cs"
                int index = 0;
#line 945 "MatrixModule.cs"
                while (true)
#line 945 "MatrixModule.cs"
                {
#line 945 "MatrixModule.cs"
                    int csharp2cuda_temp_335 = (first)->rows;
#line 945 "MatrixModule.cs"
                    if (!(((index) < (csharp2cuda_temp_335))))
#line 945 "MatrixModule.cs"
                        break;
                    float* csharp2cuda_temp_336 = &(trace);
#line 946 "MatrixModule.cs"
                    float csharp2cuda_temp_337 = *(csharp2cuda_temp_336);
#line 946 "MatrixModule.cs"
                    int csharp2cuda_temp_338 = (first)->columns;
#line 946 "MatrixModule.cs"
                    float csharp2cuda_temp_339 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, csharp2cuda_temp_338), index)];
#line 946 "MatrixModule.cs"
                    (*(csharp2cuda_temp_336) = __fadd_rn(csharp2cuda_temp_337, csharp2cuda_temp_339));
#line 945 "MatrixModule.cs"
                    int* csharp2cuda_temp_334 = &(index);
#line 945 "MatrixModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_334));
#line 945 "MatrixModule.cs"
                }
#line 945 "MatrixModule.cs"
            }
#line 947 "MatrixModule.cs"
            float* csharp2cuda_temp_340 = &((output)->scalar_value);
#line 947 "MatrixModule.cs"
            (*(csharp2cuda_temp_340) = trace);
            if ((!(isfinite(trace))))
#line 948 "MatrixModule.cs"
            {
#line 948 "MatrixModule.cs"
                int* csharp2cuda_temp_341 = &((output)->valid);
#line 948 "MatrixModule.cs"
                (*(csharp2cuda_temp_341) = 0);
#line 948 "MatrixModule.cs"
            }
#line 938 "MatrixModule.cs"
        }
#line 950 "MatrixModule.cs"
        return;
#line 936 "MatrixModule.cs"
    }
#line 953 "MatrixModule.cs"
    if (((opcode) == (25)))
    {
        int csharp2cuda_temp_342 = (first)->columns;
#line 955 "MatrixModule.cs"
        int csharp2cuda_temp_343 = (first)->rows;
#line 955 "MatrixModule.cs"
        bool csharp2cuda_temp_344 = mathblocks_matrix_shape(output, csharp2cuda_temp_342, csharp2cuda_temp_343);
#line 955 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_344)))
#line 955 "MatrixModule.cs"
        {
            return;
#line 955 "MatrixModule.cs"
        }
#line 957 "MatrixModule.cs"
        __syncthreads();
        {
#line 958 "MatrixModule.cs"
            int flat = thread;
#line 958 "MatrixModule.cs"
            while (true)
#line 958 "MatrixModule.cs"
            {
#line 958 "MatrixModule.cs"
                bool csharp2cuda_temp_347 = (output)->valid;
#line 958 "MatrixModule.cs"
                bool csharp2cuda_temp_348;
#line 958 "MatrixModule.cs"
                if (csharp2cuda_temp_347)
#line 958 "MatrixModule.cs"
                {
#line 958 "MatrixModule.cs"
                    int csharp2cuda_temp_349 = (output)->count;
#line 958 "MatrixModule.cs"
                    csharp2cuda_temp_348 = ((flat) < (csharp2cuda_temp_349));
#line 958 "MatrixModule.cs"
                }
#line 958 "MatrixModule.cs"
                else
#line 958 "MatrixModule.cs"
                {
#line 958 "MatrixModule.cs"
                    csharp2cuda_temp_348 = false;
#line 958 "MatrixModule.cs"
                }
#line 958 "MatrixModule.cs"
                if (!(csharp2cuda_temp_348))
#line 958 "MatrixModule.cs"
                    break;
                {
                    int csharp2cuda_temp_350 = (first)->rows;
#line 960 "MatrixModule.cs"
                    int row = csharp2cuda_i32_div(flat, csharp2cuda_temp_350);
                    int csharp2cuda_temp_351 = (first)->rows;
#line 961 "MatrixModule.cs"
                    int column = csharp2cuda_i32_sub(flat, csharp2cuda_i32_mul(row, csharp2cuda_temp_351));
                    float* csharp2cuda_temp_352 = &((result)[flat]);
#line 962 "MatrixModule.cs"
                    int csharp2cuda_temp_353 = (first)->columns;
#line 962 "MatrixModule.cs"
                    float csharp2cuda_temp_354 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(column, csharp2cuda_temp_353), row)];
#line 962 "MatrixModule.cs"
                    (*(csharp2cuda_temp_352) = csharp2cuda_temp_354);
#line 959 "MatrixModule.cs"
                }
#line 958 "MatrixModule.cs"
                int* csharp2cuda_temp_345 = &(flat);
#line 958 "MatrixModule.cs"
                int csharp2cuda_temp_346 = *(csharp2cuda_temp_345);
#line 958 "MatrixModule.cs"
                (*(csharp2cuda_temp_345) = csharp2cuda_i32_add(csharp2cuda_temp_346, blockDim.x));
#line 958 "MatrixModule.cs"
            }
#line 958 "MatrixModule.cs"
        }
#line 964 "MatrixModule.cs"
        return;
#line 954 "MatrixModule.cs"
    }
#line 967 "MatrixModule.cs"
    if (((thread) != (0)))
#line 967 "MatrixModule.cs"
    {
        return;
#line 967 "MatrixModule.cs"
    }
#line 970 "MatrixModule.cs"
    if (((opcode) == (26)))
    {
        int csharp2cuda_temp_355 = (first)->rows;
#line 972 "MatrixModule.cs"
        int csharp2cuda_temp_356 = (first)->columns;
#line 972 "MatrixModule.cs"
        bool csharp2cuda_temp_357;
#line 972 "MatrixModule.cs"
        if (!(((csharp2cuda_temp_355) != (csharp2cuda_temp_356))))
#line 972 "MatrixModule.cs"
        {
#line 972 "MatrixModule.cs"
            csharp2cuda_temp_357 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 972 "MatrixModule.cs"
        }
#line 972 "MatrixModule.cs"
        else
#line 972 "MatrixModule.cs"
        {
#line 972 "MatrixModule.cs"
            csharp2cuda_temp_357 = true;
#line 972 "MatrixModule.cs"
        }
#line 972 "MatrixModule.cs"
        if (csharp2cuda_temp_357)
        {
            int* csharp2cuda_temp_358 = &((output)->valid);
#line 974 "MatrixModule.cs"
            (*(csharp2cuda_temp_358) = 0);
            return;
#line 973 "MatrixModule.cs"
        }
#line 977 "MatrixModule.cs"
        float* csharp2cuda_temp_359 = &((output)->scalar_value);
#line 977 "MatrixModule.cs"
        int csharp2cuda_temp_360 = (first)->rows;
#line 977 "MatrixModule.cs"
        float csharp2cuda_temp_361 = mathblocks_matrix_determinant(a, csharp2cuda_temp_360, scratch);
#line 977 "MatrixModule.cs"
        (*(csharp2cuda_temp_359) = csharp2cuda_temp_361);
        float csharp2cuda_temp_362 = (output)->scalar_value;
#line 978 "MatrixModule.cs"
        if ((!(isfinite(csharp2cuda_temp_362))))
#line 978 "MatrixModule.cs"
        {
#line 978 "MatrixModule.cs"
            int* csharp2cuda_temp_363 = &((output)->valid);
#line 978 "MatrixModule.cs"
            (*(csharp2cuda_temp_363) = 0);
#line 978 "MatrixModule.cs"
        }
        return;
#line 971 "MatrixModule.cs"
    }
#line 982 "MatrixModule.cs"
    if (((opcode) == (27)))
    {
        int size = (first)->rows;
        int count = (first)->count;
        int csharp2cuda_temp_364 = (first)->columns;
#line 986 "MatrixModule.cs"
        bool csharp2cuda_temp_365;
#line 986 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_364))))
#line 986 "MatrixModule.cs"
        {
#line 986 "MatrixModule.cs"
            bool csharp2cuda_temp_366;
#line 986 "MatrixModule.cs"
            if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 986 "MatrixModule.cs"
            {
#line 986 "MatrixModule.cs"
                int csharp2cuda_temp_367 = (first)->count;
#line 986 "MatrixModule.cs"
                csharp2cuda_temp_366 = ((csharp2cuda_temp_367) > (0));
#line 986 "MatrixModule.cs"
            }
#line 986 "MatrixModule.cs"
            else
#line 986 "MatrixModule.cs"
            {
#line 986 "MatrixModule.cs"
                csharp2cuda_temp_366 = false;
#line 986 "MatrixModule.cs"
            }
#line 986 "MatrixModule.cs"
            csharp2cuda_temp_365 = csharp2cuda_temp_366;
#line 986 "MatrixModule.cs"
        }
#line 986 "MatrixModule.cs"
        else
#line 986 "MatrixModule.cs"
        {
#line 986 "MatrixModule.cs"
            csharp2cuda_temp_365 = true;
#line 986 "MatrixModule.cs"
        }
#line 986 "MatrixModule.cs"
        if (csharp2cuda_temp_365)
        {
            int* csharp2cuda_temp_368 = &((output)->valid);
#line 988 "MatrixModule.cs"
            (*(csharp2cuda_temp_368) = 0);
            return;
#line 987 "MatrixModule.cs"
        }
#line 991 "MatrixModule.cs"
        bool csharp2cuda_temp_369 = mathblocks_matrix_shape(output, size, size);
#line 991 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_369)))
#line 991 "MatrixModule.cs"
        {
            return;
#line 991 "MatrixModule.cs"
        }
#line 993 "MatrixModule.cs"
        float norm = 0.0f;
        {
#line 994 "MatrixModule.cs"
            int row = 0;
#line 994 "MatrixModule.cs"
            while (true)
#line 994 "MatrixModule.cs"
            {
#line 994 "MatrixModule.cs"
                if (!(((row) < (size))))
#line 994 "MatrixModule.cs"
                    break;
                {
                    float row_sum = 0.0f;
                    {
#line 997 "MatrixModule.cs"
                        int column = 0;
#line 997 "MatrixModule.cs"
                        while (true)
#line 997 "MatrixModule.cs"
                        {
#line 997 "MatrixModule.cs"
                            if (!(((column) < (size))))
#line 997 "MatrixModule.cs"
                                break;
                            float* csharp2cuda_temp_372 = &(row_sum);
#line 998 "MatrixModule.cs"
                            float csharp2cuda_temp_373 = *(csharp2cuda_temp_372);
#line 998 "MatrixModule.cs"
                            float csharp2cuda_temp_374 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 998 "MatrixModule.cs"
                            (*(csharp2cuda_temp_372) = __fadd_rn(csharp2cuda_temp_373, fabsf(csharp2cuda_temp_374)));
#line 997 "MatrixModule.cs"
                            int* csharp2cuda_temp_371 = &(column);
#line 997 "MatrixModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_371));
#line 997 "MatrixModule.cs"
                        }
#line 997 "MatrixModule.cs"
                    }
#line 999 "MatrixModule.cs"
                    if (((row_sum) > (norm)))
#line 999 "MatrixModule.cs"
                    {
#line 999 "MatrixModule.cs"
                        float* csharp2cuda_temp_375 = &(norm);
#line 999 "MatrixModule.cs"
                        (*(csharp2cuda_temp_375) = row_sum);
#line 999 "MatrixModule.cs"
                    }
#line 995 "MatrixModule.cs"
                }
#line 994 "MatrixModule.cs"
                int* csharp2cuda_temp_370 = &(row);
#line 994 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_370));
#line 994 "MatrixModule.cs"
            }
#line 994 "MatrixModule.cs"
        }
#line 1002 "MatrixModule.cs"
        if ((!(isfinite(norm))))
        {
            int* csharp2cuda_temp_376 = &((output)->valid);
#line 1004 "MatrixModule.cs"
            (*(csharp2cuda_temp_376) = 0);
            return;
#line 1003 "MatrixModule.cs"
        }
#line 1009 "MatrixModule.cs"
        float trace = 0.0f;
        {
#line 1010 "MatrixModule.cs"
            int index = 0;
#line 1010 "MatrixModule.cs"
            while (true)
#line 1010 "MatrixModule.cs"
            {
#line 1010 "MatrixModule.cs"
                if (!(((index) < (size))))
#line 1010 "MatrixModule.cs"
                    break;
                float* csharp2cuda_temp_378 = &(trace);
#line 1011 "MatrixModule.cs"
                float csharp2cuda_temp_379 = *(csharp2cuda_temp_378);
#line 1011 "MatrixModule.cs"
                float csharp2cuda_temp_380 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), index)];
#line 1011 "MatrixModule.cs"
                (*(csharp2cuda_temp_378) = __fadd_rn(csharp2cuda_temp_379, csharp2cuda_temp_380));
#line 1010 "MatrixModule.cs"
                int* csharp2cuda_temp_377 = &(index);
#line 1010 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_377));
#line 1010 "MatrixModule.cs"
            }
#line 1010 "MatrixModule.cs"
        }
#line 1012 "MatrixModule.cs"
        float csharp2cuda_temp_381 = __fdiv_rn(trace, ((float)(size)));
#line 1012 "MatrixModule.cs"
        if (((csharp2cuda_temp_381) > (__fadd_rn(88.72284f, __fmul_rn(0.5f, __fmul_rn(mathblocks_binary_logarithm(((float)(size))), 0.6931472f))))))
        {
            int* csharp2cuda_temp_382 = &((output)->valid);
#line 1014 "MatrixModule.cs"
            (*(csharp2cuda_temp_382) = 0);
            return;
#line 1013 "MatrixModule.cs"
        }
#line 1017 "MatrixModule.cs"
        int csharp2cuda_temp_383;
#line 1017 "MatrixModule.cs"
        if (((norm) > (1.0f)))
#line 1017 "MatrixModule.cs"
        {
#line 1017 "MatrixModule.cs"
            csharp2cuda_temp_383 = csharp2cuda_f64_to_i32(ceilf(mathblocks_binary_logarithm(norm)));
#line 1017 "MatrixModule.cs"
        }
#line 1017 "MatrixModule.cs"
        else
#line 1017 "MatrixModule.cs"
        {
#line 1017 "MatrixModule.cs"
            csharp2cuda_temp_383 = 0;
#line 1017 "MatrixModule.cs"
        }
#line 1017 "MatrixModule.cs"
        int scaling = csharp2cuda_temp_383;
        if (((scaling) < (0)))
#line 1018 "MatrixModule.cs"
        {
#line 1018 "MatrixModule.cs"
            int* csharp2cuda_temp_384 = &(scaling);
#line 1018 "MatrixModule.cs"
            (*(csharp2cuda_temp_384) = 0);
#line 1018 "MatrixModule.cs"
        }
        float scale = mathblocks_power(2.0f, ((float)(csharp2cuda_i32_neg(scaling))));
        float* scaled = scratch;
        float* term = csharp2cuda_pointer_add(scratch, count);
        float* temporary = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(count, 2));
#line 1025 "MatrixModule.cs"
        {
#line 1025 "MatrixModule.cs"
            int index = 0;
#line 1025 "MatrixModule.cs"
            while (true)
#line 1025 "MatrixModule.cs"
            {
#line 1025 "MatrixModule.cs"
                if (!(((index) < (count))))
#line 1025 "MatrixModule.cs"
                    break;
                {
                    float* csharp2cuda_temp_386 = &((scaled)[index]);
#line 1027 "MatrixModule.cs"
                    float csharp2cuda_temp_387 = (a)[index];
#line 1027 "MatrixModule.cs"
                    (*(csharp2cuda_temp_386) = __fmul_rn(csharp2cuda_temp_387, scale));
                    float* csharp2cuda_temp_388 = &((result)[index]);
#line 1028 "MatrixModule.cs"
                    float csharp2cuda_temp_389 = (scaled)[index];
#line 1028 "MatrixModule.cs"
                    (*(csharp2cuda_temp_388) = csharp2cuda_temp_389);
                    float* csharp2cuda_temp_390 = &((term)[index]);
#line 1029 "MatrixModule.cs"
                    float csharp2cuda_temp_391 = (scaled)[index];
#line 1029 "MatrixModule.cs"
                    (*(csharp2cuda_temp_390) = csharp2cuda_temp_391);
#line 1026 "MatrixModule.cs"
                }
#line 1025 "MatrixModule.cs"
                int* csharp2cuda_temp_385 = &(index);
#line 1025 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_385));
#line 1025 "MatrixModule.cs"
            }
#line 1025 "MatrixModule.cs"
        }
#line 1031 "MatrixModule.cs"
        {
#line 1031 "MatrixModule.cs"
            int order = 2;
#line 1031 "MatrixModule.cs"
            while (true)
#line 1031 "MatrixModule.cs"
            {
#line 1031 "MatrixModule.cs"
                if (!(((order) <= (mathblocks_limit_matrix_exponential_taylor_terms()))))
#line 1031 "MatrixModule.cs"
                    break;
                {
                    mathblocks_matrix_multiply_square(term, scaled, size, temporary);
                    float order_scale = __fdiv_rn(1.0f, ((float)(order)));
                    {
#line 1035 "MatrixModule.cs"
                        int index = 0;
#line 1035 "MatrixModule.cs"
                        while (true)
#line 1035 "MatrixModule.cs"
                        {
#line 1035 "MatrixModule.cs"
                            if (!(((index) < (count))))
#line 1035 "MatrixModule.cs"
                                break;
                            {
                                float* csharp2cuda_temp_394 = &((term)[index]);
#line 1037 "MatrixModule.cs"
                                float csharp2cuda_temp_395 = (temporary)[index];
#line 1037 "MatrixModule.cs"
                                (*(csharp2cuda_temp_394) = __fmul_rn(csharp2cuda_temp_395, order_scale));
                                float* csharp2cuda_temp_396 = &((result)[index]);
#line 1038 "MatrixModule.cs"
                                float csharp2cuda_temp_397 = *(csharp2cuda_temp_396);
#line 1038 "MatrixModule.cs"
                                float csharp2cuda_temp_398 = (term)[index];
#line 1038 "MatrixModule.cs"
                                (*(csharp2cuda_temp_396) = __fadd_rn(csharp2cuda_temp_397, csharp2cuda_temp_398));
#line 1036 "MatrixModule.cs"
                            }
#line 1035 "MatrixModule.cs"
                            int* csharp2cuda_temp_393 = &(index);
#line 1035 "MatrixModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_393));
#line 1035 "MatrixModule.cs"
                        }
#line 1035 "MatrixModule.cs"
                    }
#line 1032 "MatrixModule.cs"
                }
#line 1031 "MatrixModule.cs"
                int* csharp2cuda_temp_392 = &(order);
#line 1031 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_392));
#line 1031 "MatrixModule.cs"
            }
#line 1031 "MatrixModule.cs"
        }
#line 1041 "MatrixModule.cs"
        float* diagonal = scaled;
        {
#line 1042 "MatrixModule.cs"
            int index = 0;
#line 1042 "MatrixModule.cs"
            while (true)
#line 1042 "MatrixModule.cs"
            {
#line 1042 "MatrixModule.cs"
                if (!(((index) < (size))))
#line 1042 "MatrixModule.cs"
                    break;
                {
                    float* csharp2cuda_temp_400 = &((diagonal)[index]);
#line 1044 "MatrixModule.cs"
                    float csharp2cuda_temp_401 = (result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), index)];
#line 1044 "MatrixModule.cs"
                    (*(csharp2cuda_temp_400) = csharp2cuda_temp_401);
                    float* csharp2cuda_temp_402 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), index)]);
#line 1045 "MatrixModule.cs"
                    float csharp2cuda_temp_403 = (diagonal)[index];
#line 1045 "MatrixModule.cs"
                    (*(csharp2cuda_temp_402) = __fadd_rn(1.0f, csharp2cuda_temp_403));
#line 1043 "MatrixModule.cs"
                }
#line 1042 "MatrixModule.cs"
                int* csharp2cuda_temp_399 = &(index);
#line 1042 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_399));
#line 1042 "MatrixModule.cs"
            }
#line 1042 "MatrixModule.cs"
        }
#line 1047 "MatrixModule.cs"
        {
#line 1047 "MatrixModule.cs"
            int iteration = 0;
#line 1047 "MatrixModule.cs"
            while (true)
#line 1047 "MatrixModule.cs"
            {
#line 1047 "MatrixModule.cs"
                if (!(((iteration) < (scaling))))
#line 1047 "MatrixModule.cs"
                    break;
                {
                    mathblocks_matrix_multiply_square(result, result, size, temporary);
                    {
#line 1050 "MatrixModule.cs"
                        int index = 0;
#line 1050 "MatrixModule.cs"
                        while (true)
#line 1050 "MatrixModule.cs"
                        {
#line 1050 "MatrixModule.cs"
                            if (!(((index) < (size))))
#line 1050 "MatrixModule.cs"
                                break;
                            {
                                float rest = 0.0f;
                                {
#line 1053 "MatrixModule.cs"
                                    int inner = 0;
#line 1053 "MatrixModule.cs"
                                    while (true)
#line 1053 "MatrixModule.cs"
                                    {
#line 1053 "MatrixModule.cs"
                                        if (!(((inner) < (size))))
#line 1053 "MatrixModule.cs"
                                            break;
                                        float* csharp2cuda_temp_407 = &(rest);
#line 1054 "MatrixModule.cs"
                                        float csharp2cuda_temp_408 = *(csharp2cuda_temp_407);
#line 1054 "MatrixModule.cs"
                                        float csharp2cuda_temp_409;
#line 1054 "MatrixModule.cs"
                                        if (((inner) == (index)))
#line 1054 "MatrixModule.cs"
                                        {
#line 1054 "MatrixModule.cs"
                                            csharp2cuda_temp_409 = 0.0f;
#line 1054 "MatrixModule.cs"
                                        }
#line 1054 "MatrixModule.cs"
                                        else
#line 1054 "MatrixModule.cs"
                                        {
#line 1054 "MatrixModule.cs"
                                            float csharp2cuda_temp_410 = (result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), inner)];
#line 1054 "MatrixModule.cs"
                                            float csharp2cuda_temp_411 = (result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, size), index)];
#line 1054 "MatrixModule.cs"
                                            csharp2cuda_temp_409 = __fmul_rn(csharp2cuda_temp_410, csharp2cuda_temp_411);
#line 1054 "MatrixModule.cs"
                                        }
#line 1054 "MatrixModule.cs"
                                        (*(csharp2cuda_temp_407) = __fadd_rn(csharp2cuda_temp_408, csharp2cuda_temp_409));
#line 1053 "MatrixModule.cs"
                                        int* csharp2cuda_temp_406 = &(inner);
#line 1053 "MatrixModule.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_406));
#line 1053 "MatrixModule.cs"
                                    }
#line 1053 "MatrixModule.cs"
                                }
#line 1055 "MatrixModule.cs"
                                float excess = (diagonal)[index];
                                float entry = (result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), index)];
                                float near = __fadd_rn(__fmul_rn(excess, __fadd_rn(2.0f, excess)), rest);
                                float direct = __fadd_rn(__fmul_rn(entry, entry), rest);
                                bool small = ((fabsf(__fadd_rn(1.0f, near))) < (0.5f));
                                float* csharp2cuda_temp_412 = &((temporary)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), index)]);
#line 1060 "MatrixModule.cs"
                                float csharp2cuda_temp_413;
#line 1060 "MatrixModule.cs"
                                if (small)
#line 1060 "MatrixModule.cs"
                                {
#line 1060 "MatrixModule.cs"
                                    csharp2cuda_temp_413 = direct;
#line 1060 "MatrixModule.cs"
                                }
#line 1060 "MatrixModule.cs"
                                else
#line 1060 "MatrixModule.cs"
                                {
#line 1060 "MatrixModule.cs"
                                    csharp2cuda_temp_413 = __fadd_rn(1.0f, near);
#line 1060 "MatrixModule.cs"
                                }
#line 1060 "MatrixModule.cs"
                                (*(csharp2cuda_temp_412) = csharp2cuda_temp_413);
                                float* csharp2cuda_temp_414 = &((diagonal)[index]);
#line 1061 "MatrixModule.cs"
                                float csharp2cuda_temp_415;
#line 1061 "MatrixModule.cs"
                                if (small)
#line 1061 "MatrixModule.cs"
                                {
#line 1061 "MatrixModule.cs"
                                    csharp2cuda_temp_415 = __fsub_rn(direct, 1.0f);
#line 1061 "MatrixModule.cs"
                                }
#line 1061 "MatrixModule.cs"
                                else
#line 1061 "MatrixModule.cs"
                                {
#line 1061 "MatrixModule.cs"
                                    csharp2cuda_temp_415 = near;
#line 1061 "MatrixModule.cs"
                                }
#line 1061 "MatrixModule.cs"
                                (*(csharp2cuda_temp_414) = csharp2cuda_temp_415);
#line 1051 "MatrixModule.cs"
                            }
#line 1050 "MatrixModule.cs"
                            int* csharp2cuda_temp_405 = &(index);
#line 1050 "MatrixModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_405));
#line 1050 "MatrixModule.cs"
                        }
#line 1050 "MatrixModule.cs"
                    }
#line 1063 "MatrixModule.cs"
                    mathblocks_matrix_copy(temporary, result, count);
#line 1048 "MatrixModule.cs"
                }
#line 1047 "MatrixModule.cs"
                int* csharp2cuda_temp_404 = &(iteration);
#line 1047 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_404));
#line 1047 "MatrixModule.cs"
            }
#line 1047 "MatrixModule.cs"
        }
#line 1065 "MatrixModule.cs"
        {
#line 1065 "MatrixModule.cs"
            int index = 0;
#line 1065 "MatrixModule.cs"
            while (true)
#line 1065 "MatrixModule.cs"
            {
#line 1065 "MatrixModule.cs"
                if (!(((index) < (count))))
#line 1065 "MatrixModule.cs"
                    break;
                float csharp2cuda_temp_417 = (result)[index];
#line 1066 "MatrixModule.cs"
                if ((!(isfinite(csharp2cuda_temp_417))))
#line 1066 "MatrixModule.cs"
                {
#line 1066 "MatrixModule.cs"
                    int* csharp2cuda_temp_418 = &((output)->valid);
#line 1066 "MatrixModule.cs"
                    (*(csharp2cuda_temp_418) = 0);
#line 1066 "MatrixModule.cs"
                }
#line 1065 "MatrixModule.cs"
                int* csharp2cuda_temp_416 = &(index);
#line 1065 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_416));
#line 1065 "MatrixModule.cs"
            }
#line 1065 "MatrixModule.cs"
        }
#line 1067 "MatrixModule.cs"
        return;
#line 983 "MatrixModule.cs"
    }
#line 1070 "MatrixModule.cs"
    if (((opcode) == (28)))
    {
        int exponent = 0;
        int csharp2cuda_temp_419 = (first)->rows;
#line 1073 "MatrixModule.cs"
        int csharp2cuda_temp_420 = (first)->columns;
#line 1073 "MatrixModule.cs"
        bool csharp2cuda_temp_421;
#line 1073 "MatrixModule.cs"
        if (!(((csharp2cuda_temp_419) != (csharp2cuda_temp_420))))
#line 1073 "MatrixModule.cs"
        {
            float csharp2cuda_temp_422 = (second)->scalar_value;
#line 1074 "MatrixModule.cs"
            int* csharp2cuda_temp_423 = &(exponent);
#line 1074 "MatrixModule.cs"
            bool csharp2cuda_temp_424 = mathblocks_nonnegative_integer(csharp2cuda_temp_422, csharp2cuda_temp_423);
#line 1073 "MatrixModule.cs"
            csharp2cuda_temp_421 = (!(csharp2cuda_temp_424));
#line 1073 "MatrixModule.cs"
        }
#line 1073 "MatrixModule.cs"
        else
#line 1073 "MatrixModule.cs"
        {
#line 1073 "MatrixModule.cs"
            csharp2cuda_temp_421 = true;
#line 1073 "MatrixModule.cs"
        }
#line 1073 "MatrixModule.cs"
        bool csharp2cuda_temp_425;
#line 1073 "MatrixModule.cs"
        if (!(csharp2cuda_temp_421))
#line 1073 "MatrixModule.cs"
        {
#line 1075 "MatrixModule.cs"
            bool csharp2cuda_temp_426;
#line 1075 "MatrixModule.cs"
            if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 1075 "MatrixModule.cs"
            {
#line 1075 "MatrixModule.cs"
                int csharp2cuda_temp_427 = (first)->count;
#line 1075 "MatrixModule.cs"
                csharp2cuda_temp_426 = ((csharp2cuda_temp_427) > (0));
#line 1075 "MatrixModule.cs"
            }
#line 1075 "MatrixModule.cs"
            else
#line 1075 "MatrixModule.cs"
            {
#line 1075 "MatrixModule.cs"
                csharp2cuda_temp_426 = false;
#line 1075 "MatrixModule.cs"
            }
#line 1073 "MatrixModule.cs"
            csharp2cuda_temp_425 = csharp2cuda_temp_426;
#line 1073 "MatrixModule.cs"
        }
#line 1073 "MatrixModule.cs"
        else
#line 1073 "MatrixModule.cs"
        {
#line 1073 "MatrixModule.cs"
            csharp2cuda_temp_425 = true;
#line 1073 "MatrixModule.cs"
        }
#line 1073 "MatrixModule.cs"
        if (csharp2cuda_temp_425)
#line 1076 "MatrixModule.cs"
        {
            int* csharp2cuda_temp_428 = &((output)->valid);
#line 1077 "MatrixModule.cs"
            (*(csharp2cuda_temp_428) = 0);
            return;
#line 1076 "MatrixModule.cs"
        }
#line 1080 "MatrixModule.cs"
        int size = (first)->rows;
        int count = (first)->count;
        bool csharp2cuda_temp_429 = mathblocks_matrix_shape(output, size, size);
#line 1082 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_429)))
#line 1082 "MatrixModule.cs"
        {
            return;
#line 1082 "MatrixModule.cs"
        }
#line 1084 "MatrixModule.cs"
        float* power = scratch;
        float* temporary = csharp2cuda_pointer_add(scratch, count);
        mathblocks_matrix_copy(a, power, count);
        {
#line 1087 "MatrixModule.cs"
            int index = 0;
#line 1087 "MatrixModule.cs"
            while (true)
#line 1087 "MatrixModule.cs"
            {
#line 1087 "MatrixModule.cs"
                if (!(((index) < (count))))
#line 1087 "MatrixModule.cs"
                    break;
                float* csharp2cuda_temp_431 = &((result)[index]);
#line 1088 "MatrixModule.cs"
                (*(csharp2cuda_temp_431) = 0.0f);
#line 1087 "MatrixModule.cs"
                int* csharp2cuda_temp_430 = &(index);
#line 1087 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_430));
#line 1087 "MatrixModule.cs"
            }
#line 1087 "MatrixModule.cs"
        }
#line 1089 "MatrixModule.cs"
        {
#line 1089 "MatrixModule.cs"
            int index = 0;
#line 1089 "MatrixModule.cs"
            while (true)
#line 1089 "MatrixModule.cs"
            {
#line 1089 "MatrixModule.cs"
                if (!(((index) < (size))))
#line 1089 "MatrixModule.cs"
                    break;
                float* csharp2cuda_temp_433 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), index)]);
#line 1090 "MatrixModule.cs"
                (*(csharp2cuda_temp_433) = 1.0f);
#line 1089 "MatrixModule.cs"
                int* csharp2cuda_temp_432 = &(index);
#line 1089 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_432));
#line 1089 "MatrixModule.cs"
            }
#line 1089 "MatrixModule.cs"
        }
#line 1091 "MatrixModule.cs"
        while (true)
#line 1091 "MatrixModule.cs"
        {
#line 1091 "MatrixModule.cs"
            if (!(((exponent) > (0))))
#line 1091 "MatrixModule.cs"
                break;
            {
                if (((csharp2cuda_i32_and(exponent, 1)) != (0)))
                {
                    mathblocks_matrix_multiply_square(result, power, size, temporary);
                    mathblocks_matrix_copy(temporary, result, count);
#line 1094 "MatrixModule.cs"
                }
#line 1098 "MatrixModule.cs"
                int* csharp2cuda_temp_434 = &(exponent);
#line 1098 "MatrixModule.cs"
                int csharp2cuda_temp_435 = *(csharp2cuda_temp_434);
#line 1098 "MatrixModule.cs"
                (*(csharp2cuda_temp_434) = csharp2cuda_i32_shr(csharp2cuda_temp_435, 1));
                if (((exponent) > (0)))
                {
                    mathblocks_matrix_multiply_square(power, power, size, temporary);
                    mathblocks_matrix_copy(temporary, power, count);
#line 1100 "MatrixModule.cs"
                }
#line 1092 "MatrixModule.cs"
            }
#line 1091 "MatrixModule.cs"
        }
#line 1105 "MatrixModule.cs"
        {
#line 1105 "MatrixModule.cs"
            int index = 0;
#line 1105 "MatrixModule.cs"
            while (true)
#line 1105 "MatrixModule.cs"
            {
#line 1105 "MatrixModule.cs"
                if (!(((index) < (count))))
#line 1105 "MatrixModule.cs"
                    break;
                float csharp2cuda_temp_437 = (result)[index];
#line 1106 "MatrixModule.cs"
                if ((!(isfinite(csharp2cuda_temp_437))))
#line 1106 "MatrixModule.cs"
                {
#line 1106 "MatrixModule.cs"
                    int* csharp2cuda_temp_438 = &((output)->valid);
#line 1106 "MatrixModule.cs"
                    (*(csharp2cuda_temp_438) = 0);
#line 1106 "MatrixModule.cs"
                }
#line 1105 "MatrixModule.cs"
                int* csharp2cuda_temp_436 = &(index);
#line 1105 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_436));
#line 1105 "MatrixModule.cs"
            }
#line 1105 "MatrixModule.cs"
        }
#line 1107 "MatrixModule.cs"
        return;
#line 1071 "MatrixModule.cs"
    }
#line 1110 "MatrixModule.cs"
    if (((opcode) == (29)))
    {
        int size = (first)->rows;
        int csharp2cuda_temp_439 = (first)->columns;
#line 1113 "MatrixModule.cs"
        bool csharp2cuda_temp_440;
#line 1113 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_439))))
#line 1113 "MatrixModule.cs"
        {
#line 1113 "MatrixModule.cs"
            bool csharp2cuda_temp_441;
#line 1113 "MatrixModule.cs"
            if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 1113 "MatrixModule.cs"
            {
#line 1113 "MatrixModule.cs"
                int csharp2cuda_temp_442 = (first)->count;
#line 1113 "MatrixModule.cs"
                csharp2cuda_temp_441 = ((csharp2cuda_temp_442) > (0));
#line 1113 "MatrixModule.cs"
            }
#line 1113 "MatrixModule.cs"
            else
#line 1113 "MatrixModule.cs"
            {
#line 1113 "MatrixModule.cs"
                csharp2cuda_temp_441 = false;
#line 1113 "MatrixModule.cs"
            }
#line 1113 "MatrixModule.cs"
            csharp2cuda_temp_440 = csharp2cuda_temp_441;
#line 1113 "MatrixModule.cs"
        }
#line 1113 "MatrixModule.cs"
        else
#line 1113 "MatrixModule.cs"
        {
#line 1113 "MatrixModule.cs"
            csharp2cuda_temp_440 = true;
#line 1113 "MatrixModule.cs"
        }
#line 1113 "MatrixModule.cs"
        if (csharp2cuda_temp_440)
        {
            int* csharp2cuda_temp_443 = &((output)->valid);
#line 1115 "MatrixModule.cs"
            (*(csharp2cuda_temp_443) = 0);
            return;
#line 1114 "MatrixModule.cs"
        }
#line 1118 "MatrixModule.cs"
        bool csharp2cuda_temp_444 = mathblocks_matrix_shape(output, size, size);
#line 1118 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_444)))
#line 1118 "MatrixModule.cs"
        {
            return;
#line 1118 "MatrixModule.cs"
        }
#line 1120 "MatrixModule.cs"
        float* augmented = scratch;
        float* solution = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(size, csharp2cuda_i32_add(size, 1)));
        {
#line 1122 "MatrixModule.cs"
            int column = 0;
#line 1122 "MatrixModule.cs"
            while (true)
#line 1122 "MatrixModule.cs"
            {
#line 1122 "MatrixModule.cs"
                if (!(((column) < (size))))
#line 1122 "MatrixModule.cs"
                    break;
                {
                    bool csharp2cuda_temp_446 = mathblocks_matrix_try_solve_basis(a, size, column, augmented, solution);
#line 1124 "MatrixModule.cs"
                    if ((!(csharp2cuda_temp_446)))
                    {
                        int* csharp2cuda_temp_447 = &((output)->valid);
#line 1126 "MatrixModule.cs"
                        (*(csharp2cuda_temp_447) = 0);
                        return;
#line 1125 "MatrixModule.cs"
                    }
#line 1129 "MatrixModule.cs"
                    {
#line 1129 "MatrixModule.cs"
                        int row = 0;
#line 1129 "MatrixModule.cs"
                        while (true)
#line 1129 "MatrixModule.cs"
                        {
#line 1129 "MatrixModule.cs"
                            if (!(((row) < (size))))
#line 1129 "MatrixModule.cs"
                                break;
                            float* csharp2cuda_temp_449 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
#line 1130 "MatrixModule.cs"
                            float csharp2cuda_temp_450 = (solution)[row];
#line 1130 "MatrixModule.cs"
                            (*(csharp2cuda_temp_449) = csharp2cuda_temp_450);
#line 1129 "MatrixModule.cs"
                            int* csharp2cuda_temp_448 = &(row);
#line 1129 "MatrixModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_448));
#line 1129 "MatrixModule.cs"
                        }
#line 1129 "MatrixModule.cs"
                    }
#line 1123 "MatrixModule.cs"
                }
#line 1122 "MatrixModule.cs"
                int* csharp2cuda_temp_445 = &(column);
#line 1122 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_445));
#line 1122 "MatrixModule.cs"
            }
#line 1122 "MatrixModule.cs"
        }
#line 1132 "MatrixModule.cs"
        return;
#line 1111 "MatrixModule.cs"
    }
#line 1135 "MatrixModule.cs"
    if (((opcode) == (30)))
    {
#line 1138 "MatrixModule.cs"
        int csharp2cuda_temp_451 = (first)->rows;
#line 1138 "MatrixModule.cs"
        int csharp2cuda_temp_452 = (first)->columns;
#line 1138 "MatrixModule.cs"
        bool csharp2cuda_temp_453;
#line 1138 "MatrixModule.cs"
        if (((csharp2cuda_temp_451) == (csharp2cuda_temp_452)))
#line 1138 "MatrixModule.cs"
        {
#line 1138 "MatrixModule.cs"
            int csharp2cuda_temp_454 = (first)->rows;
#line 1138 "MatrixModule.cs"
            csharp2cuda_temp_453 = ((csharp2cuda_temp_454) > (0));
#line 1138 "MatrixModule.cs"
        }
#line 1138 "MatrixModule.cs"
        else
#line 1138 "MatrixModule.cs"
        {
#line 1138 "MatrixModule.cs"
            csharp2cuda_temp_453 = false;
#line 1138 "MatrixModule.cs"
        }
#line 1138 "MatrixModule.cs"
        bool csharp2cuda_temp_455;
#line 1138 "MatrixModule.cs"
        if (csharp2cuda_temp_453)
#line 1138 "MatrixModule.cs"
        {
#line 1138 "MatrixModule.cs"
            csharp2cuda_temp_455 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 1138 "MatrixModule.cs"
        }
#line 1138 "MatrixModule.cs"
        else
#line 1138 "MatrixModule.cs"
        {
#line 1138 "MatrixModule.cs"
            csharp2cuda_temp_455 = false;
#line 1138 "MatrixModule.cs"
        }
#line 1138 "MatrixModule.cs"
        if (csharp2cuda_temp_455)
        {
            int* csharp2cuda_temp_456 = &((output)->valid);
#line 1140 "MatrixModule.cs"
            (*(csharp2cuda_temp_456) = 0);
            return;
#line 1139 "MatrixModule.cs"
        }
#line 1143 "MatrixModule.cs"
        int* csharp2cuda_temp_457 = &((output)->boolean_value);
#line 1143 "MatrixModule.cs"
        int csharp2cuda_temp_458 = (first)->rows;
#line 1143 "MatrixModule.cs"
        int csharp2cuda_temp_459 = (first)->columns;
#line 1143 "MatrixModule.cs"
        bool csharp2cuda_temp_460;
#line 1143 "MatrixModule.cs"
        if (((csharp2cuda_temp_458) == (csharp2cuda_temp_459)))
#line 1143 "MatrixModule.cs"
        {
            int csharp2cuda_temp_461 = (first)->rows;
#line 1143 "MatrixModule.cs"
            csharp2cuda_temp_460 = mathblocks_matrix_is_positive_definite(a, csharp2cuda_temp_461, scratch);
#line 1143 "MatrixModule.cs"
        }
#line 1143 "MatrixModule.cs"
        else
#line 1143 "MatrixModule.cs"
        {
#line 1143 "MatrixModule.cs"
            csharp2cuda_temp_460 = false;
#line 1143 "MatrixModule.cs"
        }
#line 1143 "MatrixModule.cs"
        (*(csharp2cuda_temp_457) = csharp2cuda_temp_460);
#line 1145 "MatrixModule.cs"
        return;
#line 1136 "MatrixModule.cs"
    }
#line 1148 "MatrixModule.cs"
    if (((opcode) == (31)))
    {
        int* csharp2cuda_temp_462 = &((output)->boolean_value);
#line 1150 "MatrixModule.cs"
        int csharp2cuda_temp_463 = (first)->rows;
#line 1150 "MatrixModule.cs"
        int csharp2cuda_temp_464 = (first)->columns;
#line 1150 "MatrixModule.cs"
        int csharp2cuda_temp_465 = mathblocks_matrix_is_symmetric(a, csharp2cuda_temp_463, csharp2cuda_temp_464);
#line 1150 "MatrixModule.cs"
        (*(csharp2cuda_temp_462) = csharp2cuda_temp_465);
        return;
#line 1149 "MatrixModule.cs"
    }
#line 1154 "MatrixModule.cs"
    if (((opcode) == (32)))
    {
        int csharp2cuda_temp_466 = (first)->rows;
#line 1156 "MatrixModule.cs"
        bool csharp2cuda_temp_467;
#line 1156 "MatrixModule.cs"
        if (!(((csharp2cuda_temp_466) > (mathblocks_limit_totally_nonnegative_size()))))
#line 1156 "MatrixModule.cs"
        {
#line 1156 "MatrixModule.cs"
            int csharp2cuda_temp_468 = (first)->columns;
#line 1156 "MatrixModule.cs"
            csharp2cuda_temp_467 = ((csharp2cuda_temp_468) > (mathblocks_limit_totally_nonnegative_size()));
#line 1156 "MatrixModule.cs"
        }
#line 1156 "MatrixModule.cs"
        else
#line 1156 "MatrixModule.cs"
        {
#line 1156 "MatrixModule.cs"
            csharp2cuda_temp_467 = true;
#line 1156 "MatrixModule.cs"
        }
#line 1156 "MatrixModule.cs"
        bool csharp2cuda_temp_469;
#line 1156 "MatrixModule.cs"
        if (!(csharp2cuda_temp_467))
#line 1156 "MatrixModule.cs"
        {
#line 1156 "MatrixModule.cs"
            bool csharp2cuda_temp_470;
#line 1156 "MatrixModule.cs"
            if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 1156 "MatrixModule.cs"
            {
#line 1156 "MatrixModule.cs"
                int csharp2cuda_temp_471 = (first)->count;
#line 1156 "MatrixModule.cs"
                csharp2cuda_temp_470 = ((csharp2cuda_temp_471) > (0));
#line 1156 "MatrixModule.cs"
            }
#line 1156 "MatrixModule.cs"
            else
#line 1156 "MatrixModule.cs"
            {
#line 1156 "MatrixModule.cs"
                csharp2cuda_temp_470 = false;
#line 1156 "MatrixModule.cs"
            }
#line 1156 "MatrixModule.cs"
            csharp2cuda_temp_469 = csharp2cuda_temp_470;
#line 1156 "MatrixModule.cs"
        }
#line 1156 "MatrixModule.cs"
        else
#line 1156 "MatrixModule.cs"
        {
#line 1156 "MatrixModule.cs"
            csharp2cuda_temp_469 = true;
#line 1156 "MatrixModule.cs"
        }
#line 1156 "MatrixModule.cs"
        if (csharp2cuda_temp_469)
        {
            int* csharp2cuda_temp_472 = &((output)->valid);
#line 1158 "MatrixModule.cs"
            (*(csharp2cuda_temp_472) = 0);
            return;
#line 1157 "MatrixModule.cs"
        }
#line 1161 "MatrixModule.cs"
        float* submatrix = scratch;
        int csharp2cuda_temp_473 = (first)->count;
#line 1162 "MatrixModule.cs"
        float* work = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_473);
        int* csharp2cuda_temp_474 = &((output)->boolean_value);
#line 1163 "MatrixModule.cs"
        (*(csharp2cuda_temp_474) = 1);
        {
#line 1164 "MatrixModule.cs"
            int order = 1;
#line 1164 "MatrixModule.cs"
            while (true)
#line 1164 "MatrixModule.cs"
            {
#line 1164 "MatrixModule.cs"
                bool csharp2cuda_temp_476 = (output)->boolean_value;
#line 1164 "MatrixModule.cs"
                bool csharp2cuda_temp_477;
#line 1164 "MatrixModule.cs"
                if (csharp2cuda_temp_476)
#line 1164 "MatrixModule.cs"
                {
                    int csharp2cuda_temp_478 = (first)->rows;
#line 1165 "MatrixModule.cs"
                    int csharp2cuda_temp_479 = (first)->columns;
#line 1165 "MatrixModule.cs"
                    int csharp2cuda_temp_480;
#line 1165 "MatrixModule.cs"
                    if (((csharp2cuda_temp_478) < (csharp2cuda_temp_479)))
#line 1165 "MatrixModule.cs"
                    {
#line 1165 "MatrixModule.cs"
                        csharp2cuda_temp_480 = (first)->rows;
#line 1165 "MatrixModule.cs"
                    }
#line 1165 "MatrixModule.cs"
                    else
#line 1165 "MatrixModule.cs"
                    {
#line 1165 "MatrixModule.cs"
                        csharp2cuda_temp_480 = (first)->columns;
#line 1165 "MatrixModule.cs"
                    }
#line 1164 "MatrixModule.cs"
                    csharp2cuda_temp_477 = ((order) <= (csharp2cuda_temp_480));
#line 1164 "MatrixModule.cs"
                }
#line 1164 "MatrixModule.cs"
                else
#line 1164 "MatrixModule.cs"
                {
#line 1164 "MatrixModule.cs"
                    csharp2cuda_temp_477 = false;
#line 1164 "MatrixModule.cs"
                }
#line 1164 "MatrixModule.cs"
                if (!(csharp2cuda_temp_477))
#line 1164 "MatrixModule.cs"
                    break;
#line 1166 "MatrixModule.cs"
                {
                    int csharp2cuda_temp_481 = (first)->rows;
#line 1167 "MatrixModule.cs"
                    int row_limit = csharp2cuda_i32_shl(1, csharp2cuda_temp_481);
                    int csharp2cuda_temp_482 = (first)->columns;
#line 1168 "MatrixModule.cs"
                    int column_limit = csharp2cuda_i32_shl(1, csharp2cuda_temp_482);
                    {
#line 1169 "MatrixModule.cs"
                        int row_mask = 1;
#line 1169 "MatrixModule.cs"
                        while (true)
#line 1169 "MatrixModule.cs"
                        {
#line 1169 "MatrixModule.cs"
                            bool csharp2cuda_temp_484 = (output)->boolean_value;
#line 1169 "MatrixModule.cs"
                            bool csharp2cuda_temp_485;
#line 1169 "MatrixModule.cs"
                            if (csharp2cuda_temp_484)
#line 1169 "MatrixModule.cs"
                            {
#line 1169 "MatrixModule.cs"
                                csharp2cuda_temp_485 = ((row_mask) < (row_limit));
#line 1169 "MatrixModule.cs"
                            }
#line 1169 "MatrixModule.cs"
                            else
#line 1169 "MatrixModule.cs"
                            {
#line 1169 "MatrixModule.cs"
                                csharp2cuda_temp_485 = false;
#line 1169 "MatrixModule.cs"
                            }
#line 1169 "MatrixModule.cs"
                            if (!(csharp2cuda_temp_485))
#line 1169 "MatrixModule.cs"
                                break;
                            {
                                if (((mathblocks_pop_count(row_mask)) != (order)))
#line 1171 "MatrixModule.cs"
                                {
                                    goto csharp2cuda_for_continue_44;
#line 1171 "MatrixModule.cs"
                                }
#line 1173 "MatrixModule.cs"
                                {
#line 1173 "MatrixModule.cs"
                                    int column_mask = 1;
#line 1173 "MatrixModule.cs"
                                    while (true)
#line 1173 "MatrixModule.cs"
                                    {
#line 1173 "MatrixModule.cs"
                                        if (!(((column_mask) < (column_limit))))
#line 1173 "MatrixModule.cs"
                                            break;
                                        {
                                            if (((mathblocks_pop_count(column_mask)) != (order)))
#line 1175 "MatrixModule.cs"
                                            {
                                                goto csharp2cuda_for_continue_43;
#line 1175 "MatrixModule.cs"
                                            }
#line 1179 "MatrixModule.cs"
                                            int csharp2cuda_temp_487 = (first)->columns;
#line 1177 "MatrixModule.cs"
                                            mathblocks_matrix_submatrix_from_masks(a, csharp2cuda_temp_487, row_mask, column_mask, order, submatrix);
#line 1184 "MatrixModule.cs"
                                            float csharp2cuda_temp_488 = mathblocks_matrix_determinant(submatrix, order, work);
#line 1184 "MatrixModule.cs"
                                            if (((csharp2cuda_temp_488) < (0.0f)))
                                            {
                                                int* csharp2cuda_temp_489 = &((output)->boolean_value);
#line 1186 "MatrixModule.cs"
                                                (*(csharp2cuda_temp_489) = 0);
                                                break;
#line 1185 "MatrixModule.cs"
                                            }
#line 1174 "MatrixModule.cs"
                                        }
#line 1173 "MatrixModule.cs"
                                        csharp2cuda_for_continue_43:
#line 1173 "MatrixModule.cs"
                                        int* csharp2cuda_temp_486 = &(column_mask);
#line 1173 "MatrixModule.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_486));
#line 1173 "MatrixModule.cs"
                                    }
#line 1173 "MatrixModule.cs"
                                }
#line 1170 "MatrixModule.cs"
                            }
#line 1169 "MatrixModule.cs"
                            csharp2cuda_for_continue_44:
#line 1169 "MatrixModule.cs"
                            int* csharp2cuda_temp_483 = &(row_mask);
#line 1169 "MatrixModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_483));
#line 1169 "MatrixModule.cs"
                        }
#line 1169 "MatrixModule.cs"
                    }
#line 1166 "MatrixModule.cs"
                }
#line 1165 "MatrixModule.cs"
                int* csharp2cuda_temp_475 = &(order);
#line 1164 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_475));
#line 1164 "MatrixModule.cs"
            }
#line 1164 "MatrixModule.cs"
        }
#line 1192 "MatrixModule.cs"
        return;
#line 1155 "MatrixModule.cs"
    }
#line 1195 "MatrixModule.cs"
    bool csharp2cuda_temp_490;
#line 1195 "MatrixModule.cs"
    if (!(((opcode) == (33))))
#line 1195 "MatrixModule.cs"
    {
#line 1195 "MatrixModule.cs"
        csharp2cuda_temp_490 = ((opcode) == (40));
#line 1195 "MatrixModule.cs"
    }
#line 1195 "MatrixModule.cs"
    else
#line 1195 "MatrixModule.cs"
    {
#line 1195 "MatrixModule.cs"
        csharp2cuda_temp_490 = true;
#line 1195 "MatrixModule.cs"
    }
#line 1195 "MatrixModule.cs"
    bool csharp2cuda_temp_491;
#line 1195 "MatrixModule.cs"
    if (!(csharp2cuda_temp_490))
#line 1195 "MatrixModule.cs"
    {
#line 1195 "MatrixModule.cs"
        csharp2cuda_temp_491 = ((opcode) == (43));
#line 1195 "MatrixModule.cs"
    }
#line 1195 "MatrixModule.cs"
    else
#line 1195 "MatrixModule.cs"
    {
#line 1195 "MatrixModule.cs"
        csharp2cuda_temp_491 = true;
#line 1195 "MatrixModule.cs"
    }
#line 1195 "MatrixModule.cs"
    if (csharp2cuda_temp_491)
    {
        int size = (first)->rows;
#line 1199 "MatrixModule.cs"
        int csharp2cuda_temp_492 = (first)->columns;
#line 1199 "MatrixModule.cs"
        bool csharp2cuda_temp_493;
#line 1199 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_492))))
#line 1199 "MatrixModule.cs"
        {
#line 1199 "MatrixModule.cs"
            bool csharp2cuda_temp_494;
#line 1199 "MatrixModule.cs"
            if (((opcode) != (43)))
#line 1199 "MatrixModule.cs"
            {
#line 1199 "MatrixModule.cs"
                csharp2cuda_temp_494 = ((size) == (0));
#line 1199 "MatrixModule.cs"
            }
#line 1199 "MatrixModule.cs"
            else
#line 1199 "MatrixModule.cs"
            {
#line 1199 "MatrixModule.cs"
                csharp2cuda_temp_494 = false;
#line 1199 "MatrixModule.cs"
            }
#line 1199 "MatrixModule.cs"
            csharp2cuda_temp_493 = csharp2cuda_temp_494;
#line 1199 "MatrixModule.cs"
        }
#line 1199 "MatrixModule.cs"
        else
#line 1199 "MatrixModule.cs"
        {
#line 1199 "MatrixModule.cs"
            csharp2cuda_temp_493 = true;
#line 1199 "MatrixModule.cs"
        }
#line 1199 "MatrixModule.cs"
        bool csharp2cuda_temp_495;
#line 1199 "MatrixModule.cs"
        if (!(csharp2cuda_temp_493))
#line 1199 "MatrixModule.cs"
        {
#line 1199 "MatrixModule.cs"
            bool csharp2cuda_temp_496;
#line 1199 "MatrixModule.cs"
            if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 1199 "MatrixModule.cs"
            {
#line 1199 "MatrixModule.cs"
                csharp2cuda_temp_496 = ((size) > (0));
#line 1199 "MatrixModule.cs"
            }
#line 1199 "MatrixModule.cs"
            else
#line 1199 "MatrixModule.cs"
            {
#line 1199 "MatrixModule.cs"
                csharp2cuda_temp_496 = false;
#line 1199 "MatrixModule.cs"
            }
#line 1199 "MatrixModule.cs"
            csharp2cuda_temp_495 = csharp2cuda_temp_496;
#line 1199 "MatrixModule.cs"
        }
#line 1199 "MatrixModule.cs"
        else
#line 1199 "MatrixModule.cs"
        {
#line 1199 "MatrixModule.cs"
            csharp2cuda_temp_495 = true;
#line 1199 "MatrixModule.cs"
        }
#line 1199 "MatrixModule.cs"
        if (csharp2cuda_temp_495)
        {
            int* csharp2cuda_temp_497 = &((output)->valid);
#line 1201 "MatrixModule.cs"
            (*(csharp2cuda_temp_497) = 0);
            return;
#line 1200 "MatrixModule.cs"
        }
#line 1204 "MatrixModule.cs"
        float* csharp2cuda_temp_498;
#line 1204 "MatrixModule.cs"
        if (((opcode) == (43)))
#line 1204 "MatrixModule.cs"
        {
#line 1204 "MatrixModule.cs"
            csharp2cuda_temp_498 = result;
#line 1204 "MatrixModule.cs"
        }
#line 1204 "MatrixModule.cs"
        else
#line 1204 "MatrixModule.cs"
        {
#line 1204 "MatrixModule.cs"
            int csharp2cuda_temp_499 = (first)->count;
#line 1204 "MatrixModule.cs"
            csharp2cuda_temp_498 = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_499);
#line 1204 "MatrixModule.cs"
        }
#line 1204 "MatrixModule.cs"
        float* eigenvalues = csharp2cuda_temp_498;
        bool csharp2cuda_temp_500;
#line 1205 "MatrixModule.cs"
        if (((opcode) == (43)))
#line 1205 "MatrixModule.cs"
        {
#line 1205 "MatrixModule.cs"
            bool csharp2cuda_temp_501 = mathblocks_matrix_is_symmetric(a, size, size);
#line 1205 "MatrixModule.cs"
            csharp2cuda_temp_500 = (!(csharp2cuda_temp_501));
#line 1205 "MatrixModule.cs"
        }
#line 1205 "MatrixModule.cs"
        else
#line 1205 "MatrixModule.cs"
        {
#line 1205 "MatrixModule.cs"
            csharp2cuda_temp_500 = false;
#line 1205 "MatrixModule.cs"
        }
#line 1205 "MatrixModule.cs"
        if (csharp2cuda_temp_500)
        {
            int* csharp2cuda_temp_502 = &((output)->valid);
#line 1207 "MatrixModule.cs"
            (*(csharp2cuda_temp_502) = 0);
            return;
#line 1206 "MatrixModule.cs"
        }
#line 1210 "MatrixModule.cs"
        bool csharp2cuda_temp_503;
#line 1210 "MatrixModule.cs"
        if (((opcode) == (43)))
#line 1210 "MatrixModule.cs"
        {
#line 1210 "MatrixModule.cs"
            bool csharp2cuda_temp_504 = mathblocks_set_vector_shape(output, size, thread);
#line 1210 "MatrixModule.cs"
            csharp2cuda_temp_503 = (!(csharp2cuda_temp_504));
#line 1210 "MatrixModule.cs"
        }
#line 1210 "MatrixModule.cs"
        else
#line 1210 "MatrixModule.cs"
        {
#line 1210 "MatrixModule.cs"
            csharp2cuda_temp_503 = false;
#line 1210 "MatrixModule.cs"
        }
#line 1210 "MatrixModule.cs"
        if (csharp2cuda_temp_503)
#line 1210 "MatrixModule.cs"
        {
            return;
#line 1210 "MatrixModule.cs"
        }
#line 1212 "MatrixModule.cs"
        int csharp2cuda_temp_505 = (first)->count;
#line 1212 "MatrixModule.cs"
        int csharp2cuda_temp_506;
#line 1212 "MatrixModule.cs"
        if (((opcode) == (43)))
#line 1212 "MatrixModule.cs"
        {
#line 1212 "MatrixModule.cs"
            csharp2cuda_temp_506 = 0;
#line 1212 "MatrixModule.cs"
        }
#line 1212 "MatrixModule.cs"
        else
#line 1212 "MatrixModule.cs"
        {
#line 1212 "MatrixModule.cs"
            csharp2cuda_temp_506 = size;
#line 1212 "MatrixModule.cs"
        }
#line 1212 "MatrixModule.cs"
        bool converged = mathblocks_matrix_symmetric_eigenvalues(a, size, scratch, eigenvalues, csharp2cuda_pointer_add(csharp2cuda_pointer_add(scratch, csharp2cuda_temp_505), csharp2cuda_temp_506));
        if ((!(converged)))
        {
            mathblocks_nonconvergence_record_matrix(opcode);
            if (((mathblocks_limit_jacobi_policy()) == (1)))
            {
                int* csharp2cuda_temp_507 = &((output)->valid);
#line 1218 "MatrixModule.cs"
                (*(csharp2cuda_temp_507) = 0);
                return;
#line 1217 "MatrixModule.cs"
            }
#line 1214 "MatrixModule.cs"
        }
#line 1222 "MatrixModule.cs"
        if (((opcode) == (33)))
#line 1222 "MatrixModule.cs"
        {
#line 1222 "MatrixModule.cs"
            float* csharp2cuda_temp_508 = &((output)->scalar_value);
#line 1222 "MatrixModule.cs"
            float csharp2cuda_temp_509 = (eigenvalues)[csharp2cuda_i32_sub(size, 1)];
#line 1222 "MatrixModule.cs"
            (*(csharp2cuda_temp_508) = csharp2cuda_temp_509);
#line 1222 "MatrixModule.cs"
        }
#line 1222 "MatrixModule.cs"
        else
#line 1222 "MatrixModule.cs"
        {
            if (((opcode) == (40)))
#line 1223 "MatrixModule.cs"
            {
#line 1223 "MatrixModule.cs"
                float* csharp2cuda_temp_510 = &((output)->scalar_value);
#line 1223 "MatrixModule.cs"
                float csharp2cuda_temp_511 = (eigenvalues)[0];
#line 1223 "MatrixModule.cs"
                (*(csharp2cuda_temp_510) = csharp2cuda_temp_511);
#line 1223 "MatrixModule.cs"
            }
#line 1222 "MatrixModule.cs"
        }
#line 1224 "MatrixModule.cs"
        if (((opcode) == (43)))
        {
            {
#line 1226 "MatrixModule.cs"
                int index = 0;
#line 1226 "MatrixModule.cs"
                while (true)
#line 1226 "MatrixModule.cs"
                {
#line 1226 "MatrixModule.cs"
                    if (!(((index) < (size))))
#line 1226 "MatrixModule.cs"
                        break;
                    float csharp2cuda_temp_513 = (eigenvalues)[index];
#line 1227 "MatrixModule.cs"
                    if ((!(isfinite(csharp2cuda_temp_513))))
#line 1227 "MatrixModule.cs"
                    {
#line 1227 "MatrixModule.cs"
                        int* csharp2cuda_temp_514 = &((output)->valid);
#line 1227 "MatrixModule.cs"
                        (*(csharp2cuda_temp_514) = 0);
#line 1227 "MatrixModule.cs"
                    }
#line 1226 "MatrixModule.cs"
                    int* csharp2cuda_temp_512 = &(index);
#line 1226 "MatrixModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_512));
#line 1226 "MatrixModule.cs"
                }
#line 1226 "MatrixModule.cs"
            }
#line 1225 "MatrixModule.cs"
        }
#line 1224 "MatrixModule.cs"
        else
#line 1224 "MatrixModule.cs"
        {
#line 1229 "MatrixModule.cs"
            float csharp2cuda_temp_515 = (output)->scalar_value;
#line 1229 "MatrixModule.cs"
            if ((!(isfinite(csharp2cuda_temp_515))))
            {
#line 1232 "MatrixModule.cs"
                int* csharp2cuda_temp_516 = &((output)->valid);
#line 1232 "MatrixModule.cs"
                (*(csharp2cuda_temp_516) = 0);
#line 1230 "MatrixModule.cs"
            }
#line 1224 "MatrixModule.cs"
        }
#line 1234 "MatrixModule.cs"
        return;
#line 1196 "MatrixModule.cs"
    }
#line 1237 "MatrixModule.cs"
    if (((opcode) == (34)))
    {
        int csharp2cuda_temp_517 = (first)->rows;
#line 1239 "MatrixModule.cs"
        int csharp2cuda_temp_518 = (first)->columns;
#line 1239 "MatrixModule.cs"
        bool csharp2cuda_temp_519;
#line 1239 "MatrixModule.cs"
        if (!(((csharp2cuda_temp_517) > (csharp2cuda_temp_518))))
#line 1239 "MatrixModule.cs"
        {
#line 1239 "MatrixModule.cs"
            int csharp2cuda_temp_520 = (first)->columns;
#line 1239 "MatrixModule.cs"
            csharp2cuda_temp_519 = ((csharp2cuda_temp_520) > (mathblocks_limit_maximal_minor_columns()));
#line 1239 "MatrixModule.cs"
        }
#line 1239 "MatrixModule.cs"
        else
#line 1239 "MatrixModule.cs"
        {
#line 1239 "MatrixModule.cs"
            csharp2cuda_temp_519 = true;
#line 1239 "MatrixModule.cs"
        }
#line 1239 "MatrixModule.cs"
        bool csharp2cuda_temp_521;
#line 1239 "MatrixModule.cs"
        if (!(csharp2cuda_temp_519))
#line 1239 "MatrixModule.cs"
        {
#line 1239 "MatrixModule.cs"
            bool csharp2cuda_temp_522;
#line 1239 "MatrixModule.cs"
            if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 1239 "MatrixModule.cs"
            {
#line 1239 "MatrixModule.cs"
                int csharp2cuda_temp_523 = (first)->count;
#line 1239 "MatrixModule.cs"
                csharp2cuda_temp_522 = ((csharp2cuda_temp_523) > (0));
#line 1239 "MatrixModule.cs"
            }
#line 1239 "MatrixModule.cs"
            else
#line 1239 "MatrixModule.cs"
            {
#line 1239 "MatrixModule.cs"
                csharp2cuda_temp_522 = false;
#line 1239 "MatrixModule.cs"
            }
#line 1239 "MatrixModule.cs"
            csharp2cuda_temp_521 = csharp2cuda_temp_522;
#line 1239 "MatrixModule.cs"
        }
#line 1239 "MatrixModule.cs"
        else
#line 1239 "MatrixModule.cs"
        {
#line 1239 "MatrixModule.cs"
            csharp2cuda_temp_521 = true;
#line 1239 "MatrixModule.cs"
        }
#line 1239 "MatrixModule.cs"
        if (csharp2cuda_temp_521)
        {
            int* csharp2cuda_temp_524 = &((output)->valid);
#line 1241 "MatrixModule.cs"
            (*(csharp2cuda_temp_524) = 0);
            return;
#line 1240 "MatrixModule.cs"
        }
#line 1244 "MatrixModule.cs"
        float* submatrix = scratch;
        int csharp2cuda_temp_525 = (first)->count;
#line 1245 "MatrixModule.cs"
        float* work = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_525);
        int csharp2cuda_temp_526 = (first)->rows;
#line 1246 "MatrixModule.cs"
        int row_mask = csharp2cuda_i32_sub(csharp2cuda_i32_shl(1, csharp2cuda_temp_526), 1);
        int csharp2cuda_temp_527 = (first)->columns;
#line 1247 "MatrixModule.cs"
        int limit = csharp2cuda_i32_shl(1, csharp2cuda_temp_527);
        int output_index = 0;
#line 1251 "MatrixModule.cs"
        int reversed_mask = csharp2cuda_i32_sub(limit, 1);
#line 1253 "MatrixModule.cs"
        while (true)
#line 1253 "MatrixModule.cs"
        {
#line 1253 "MatrixModule.cs"
            if (!(((reversed_mask) >= (0))))
#line 1253 "MatrixModule.cs"
                break;
            {
                int csharp2cuda_temp_528 = (first)->rows;
#line 1255 "MatrixModule.cs"
                if (((mathblocks_pop_count(reversed_mask)) == (csharp2cuda_temp_528)))
                {
                    int column_mask = 0;
                    {
#line 1258 "MatrixModule.cs"
                        int column = 0;
#line 1258 "MatrixModule.cs"
                        while (true)
#line 1258 "MatrixModule.cs"
                        {
#line 1258 "MatrixModule.cs"
                            int csharp2cuda_temp_530 = (first)->columns;
#line 1258 "MatrixModule.cs"
                            if (!(((column) < (csharp2cuda_temp_530))))
#line 1258 "MatrixModule.cs"
                                break;
                            {
                                if (((csharp2cuda_i32_and(csharp2cuda_i32_shr(reversed_mask, column), 1)) != (0)))
#line 1260 "MatrixModule.cs"
                                {
                                    int* csharp2cuda_temp_531 = &(column_mask);
#line 1261 "MatrixModule.cs"
                                    int csharp2cuda_temp_532 = *(csharp2cuda_temp_531);
#line 1261 "MatrixModule.cs"
                                    int csharp2cuda_temp_533 = (first)->columns;
#line 1261 "MatrixModule.cs"
                                    (*(csharp2cuda_temp_531) = csharp2cuda_i32_add(csharp2cuda_temp_532, csharp2cuda_i32_shl(1, csharp2cuda_i32_sub(csharp2cuda_i32_sub(csharp2cuda_temp_533, 1), column))));
#line 1260 "MatrixModule.cs"
                                }
#line 1259 "MatrixModule.cs"
                            }
#line 1258 "MatrixModule.cs"
                            int* csharp2cuda_temp_529 = &(column);
#line 1258 "MatrixModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_529));
#line 1258 "MatrixModule.cs"
                        }
#line 1258 "MatrixModule.cs"
                    }
#line 1265 "MatrixModule.cs"
                    int csharp2cuda_temp_534 = (first)->columns;
#line 1268 "MatrixModule.cs"
                    int csharp2cuda_temp_535 = (first)->rows;
#line 1263 "MatrixModule.cs"
                    mathblocks_matrix_submatrix_from_masks(a, csharp2cuda_temp_534, row_mask, column_mask, csharp2cuda_temp_535, submatrix);
#line 1272 "MatrixModule.cs"
                    int csharp2cuda_temp_536 = (first)->rows;
#line 1270 "MatrixModule.cs"
                    float minor = mathblocks_matrix_determinant(submatrix, csharp2cuda_temp_536, work);
#line 1275 "MatrixModule.cs"
                    if (mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(output_index)), ((long long)(1)))))
#line 1275 "MatrixModule.cs"
                    {
                        float* csharp2cuda_temp_537 = &((result)[output_index]);
#line 1276 "MatrixModule.cs"
                        (*(csharp2cuda_temp_537) = minor);
#line 1275 "MatrixModule.cs"
                    }
#line 1277 "MatrixModule.cs"
                    int* csharp2cuda_temp_538 = &(output_index);
#line 1277 "MatrixModule.cs"
                    int csharp2cuda_temp_539 = *(csharp2cuda_temp_538);
#line 1277 "MatrixModule.cs"
                    (*(csharp2cuda_temp_538) = csharp2cuda_i32_add(csharp2cuda_temp_539, 1));
#line 1256 "MatrixModule.cs"
                }
#line 1279 "MatrixModule.cs"
                int* csharp2cuda_temp_540 = &(reversed_mask);
#line 1279 "MatrixModule.cs"
                int csharp2cuda_temp_541 = *(csharp2cuda_temp_540);
#line 1279 "MatrixModule.cs"
                (*(csharp2cuda_temp_540) = csharp2cuda_i32_sub(csharp2cuda_temp_541, 1));
#line 1254 "MatrixModule.cs"
            }
#line 1253 "MatrixModule.cs"
        }
#line 1281 "MatrixModule.cs"
        bool csharp2cuda_temp_542 = mathblocks_set_vector_shape(output, output_index, thread);
#line 1281 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_542)))
#line 1281 "MatrixModule.cs"
        {
            return;
#line 1281 "MatrixModule.cs"
        }
#line 1283 "MatrixModule.cs"
        {
#line 1283 "MatrixModule.cs"
            int index = 0;
#line 1283 "MatrixModule.cs"
            while (true)
#line 1283 "MatrixModule.cs"
            {
#line 1283 "MatrixModule.cs"
                if (!(((index) < (output_index))))
#line 1283 "MatrixModule.cs"
                    break;
                float csharp2cuda_temp_544 = (result)[index];
#line 1284 "MatrixModule.cs"
                if ((!(isfinite(csharp2cuda_temp_544))))
#line 1284 "MatrixModule.cs"
                {
#line 1284 "MatrixModule.cs"
                    int* csharp2cuda_temp_545 = &((output)->valid);
#line 1284 "MatrixModule.cs"
                    (*(csharp2cuda_temp_545) = 0);
#line 1284 "MatrixModule.cs"
                }
#line 1283 "MatrixModule.cs"
                int* csharp2cuda_temp_543 = &(index);
#line 1283 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_543));
#line 1283 "MatrixModule.cs"
            }
#line 1283 "MatrixModule.cs"
        }
#line 1285 "MatrixModule.cs"
        return;
#line 1238 "MatrixModule.cs"
    }
#line 1288 "MatrixModule.cs"
    bool csharp2cuda_temp_546;
#line 1288 "MatrixModule.cs"
    if (!(((opcode) == (35))))
#line 1288 "MatrixModule.cs"
    {
#line 1288 "MatrixModule.cs"
        csharp2cuda_temp_546 = ((opcode) == (36));
#line 1288 "MatrixModule.cs"
    }
#line 1288 "MatrixModule.cs"
    else
#line 1288 "MatrixModule.cs"
    {
#line 1288 "MatrixModule.cs"
        csharp2cuda_temp_546 = true;
#line 1288 "MatrixModule.cs"
    }
#line 1288 "MatrixModule.cs"
    if (csharp2cuda_temp_546)
    {
        int iterations = 0;
        int size = (first)->rows;
        int csharp2cuda_temp_547 = (first)->columns;
#line 1292 "MatrixModule.cs"
        bool csharp2cuda_temp_548;
#line 1292 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_547))))
#line 1292 "MatrixModule.cs"
        {
            float csharp2cuda_temp_549 = (second)->scalar_value;
#line 1293 "MatrixModule.cs"
            int* csharp2cuda_temp_550 = &(iterations);
#line 1293 "MatrixModule.cs"
            bool csharp2cuda_temp_551 = mathblocks_nonnegative_integer(csharp2cuda_temp_549, csharp2cuda_temp_550);
#line 1292 "MatrixModule.cs"
            csharp2cuda_temp_548 = (!(csharp2cuda_temp_551));
#line 1292 "MatrixModule.cs"
        }
#line 1292 "MatrixModule.cs"
        else
#line 1292 "MatrixModule.cs"
        {
#line 1292 "MatrixModule.cs"
            csharp2cuda_temp_548 = true;
#line 1292 "MatrixModule.cs"
        }
#line 1292 "MatrixModule.cs"
        bool csharp2cuda_temp_552;
#line 1292 "MatrixModule.cs"
        if (!(csharp2cuda_temp_548))
#line 1292 "MatrixModule.cs"
        {
#line 1292 "MatrixModule.cs"
            csharp2cuda_temp_552 = ((iterations) <= (0));
#line 1292 "MatrixModule.cs"
        }
#line 1292 "MatrixModule.cs"
        else
#line 1292 "MatrixModule.cs"
        {
#line 1292 "MatrixModule.cs"
            csharp2cuda_temp_552 = true;
#line 1292 "MatrixModule.cs"
        }
#line 1292 "MatrixModule.cs"
        bool csharp2cuda_temp_553;
#line 1292 "MatrixModule.cs"
        if (!(csharp2cuda_temp_552))
#line 1292 "MatrixModule.cs"
        {
#line 1292 "MatrixModule.cs"
            csharp2cuda_temp_553 = ((iterations) > (mathblocks_limit_iteration_count()));
#line 1292 "MatrixModule.cs"
        }
#line 1292 "MatrixModule.cs"
        else
#line 1292 "MatrixModule.cs"
        {
#line 1292 "MatrixModule.cs"
            csharp2cuda_temp_553 = true;
#line 1292 "MatrixModule.cs"
        }
#line 1292 "MatrixModule.cs"
        bool csharp2cuda_temp_554;
#line 1292 "MatrixModule.cs"
        if (!(csharp2cuda_temp_553))
#line 1292 "MatrixModule.cs"
        {
#line 1294 "MatrixModule.cs"
            bool csharp2cuda_temp_555;
#line 1294 "MatrixModule.cs"
            if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 1294 "MatrixModule.cs"
            {
#line 1294 "MatrixModule.cs"
                int csharp2cuda_temp_556 = (first)->count;
#line 1294 "MatrixModule.cs"
                csharp2cuda_temp_555 = ((csharp2cuda_temp_556) > (0));
#line 1294 "MatrixModule.cs"
            }
#line 1294 "MatrixModule.cs"
            else
#line 1294 "MatrixModule.cs"
            {
#line 1294 "MatrixModule.cs"
                csharp2cuda_temp_555 = false;
#line 1294 "MatrixModule.cs"
            }
#line 1292 "MatrixModule.cs"
            csharp2cuda_temp_554 = csharp2cuda_temp_555;
#line 1292 "MatrixModule.cs"
        }
#line 1292 "MatrixModule.cs"
        else
#line 1292 "MatrixModule.cs"
        {
#line 1292 "MatrixModule.cs"
            csharp2cuda_temp_554 = true;
#line 1292 "MatrixModule.cs"
        }
#line 1292 "MatrixModule.cs"
        if (csharp2cuda_temp_554)
#line 1295 "MatrixModule.cs"
        {
            int* csharp2cuda_temp_557 = &((output)->valid);
#line 1296 "MatrixModule.cs"
            (*(csharp2cuda_temp_557) = 0);
            return;
#line 1295 "MatrixModule.cs"
        }
#line 1299 "MatrixModule.cs"
        {
#line 1299 "MatrixModule.cs"
            int index = 0;
#line 1299 "MatrixModule.cs"
            while (true)
#line 1299 "MatrixModule.cs"
            {
#line 1299 "MatrixModule.cs"
                int csharp2cuda_temp_559 = (first)->count;
#line 1299 "MatrixModule.cs"
                if (!(((index) < (csharp2cuda_temp_559))))
#line 1299 "MatrixModule.cs"
                    break;
                float csharp2cuda_temp_560 = (a)[index];
#line 1300 "MatrixModule.cs"
                if (((csharp2cuda_temp_560) < (0.0f)))
#line 1300 "MatrixModule.cs"
                {
#line 1300 "MatrixModule.cs"
                    int* csharp2cuda_temp_561 = &((output)->valid);
#line 1300 "MatrixModule.cs"
                    (*(csharp2cuda_temp_561) = 0);
#line 1300 "MatrixModule.cs"
                }
#line 1299 "MatrixModule.cs"
                int* csharp2cuda_temp_558 = &(index);
#line 1299 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_558));
#line 1299 "MatrixModule.cs"
            }
#line 1299 "MatrixModule.cs"
        }
#line 1301 "MatrixModule.cs"
        bool csharp2cuda_temp_562 = (output)->valid;
#line 1301 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_562)))
#line 1301 "MatrixModule.cs"
        {
            return;
#line 1301 "MatrixModule.cs"
        }
#line 1303 "MatrixModule.cs"
        bool csharp2cuda_temp_563;
#line 1303 "MatrixModule.cs"
        if (((opcode) == (36)))
#line 1303 "MatrixModule.cs"
        {
#line 1303 "MatrixModule.cs"
            bool csharp2cuda_temp_564 = mathblocks_set_vector_shape(output, size, thread);
#line 1303 "MatrixModule.cs"
            csharp2cuda_temp_563 = (!(csharp2cuda_temp_564));
#line 1303 "MatrixModule.cs"
        }
#line 1303 "MatrixModule.cs"
        else
#line 1303 "MatrixModule.cs"
        {
#line 1303 "MatrixModule.cs"
            csharp2cuda_temp_563 = false;
#line 1303 "MatrixModule.cs"
        }
#line 1303 "MatrixModule.cs"
        if (csharp2cuda_temp_563)
#line 1303 "MatrixModule.cs"
        {
            return;
#line 1303 "MatrixModule.cs"
        }
#line 1305 "MatrixModule.cs"
        float* csharp2cuda_temp_565;
#line 1305 "MatrixModule.cs"
        if (((opcode) == (36)))
#line 1305 "MatrixModule.cs"
        {
#line 1305 "MatrixModule.cs"
            csharp2cuda_temp_565 = result;
#line 1305 "MatrixModule.cs"
        }
#line 1305 "MatrixModule.cs"
        else
#line 1305 "MatrixModule.cs"
        {
#line 1305 "MatrixModule.cs"
            csharp2cuda_temp_565 = scratch;
#line 1305 "MatrixModule.cs"
        }
#line 1305 "MatrixModule.cs"
        float* vector = csharp2cuda_temp_565;
        float* csharp2cuda_temp_566;
#line 1306 "MatrixModule.cs"
        if (((opcode) == (36)))
#line 1306 "MatrixModule.cs"
        {
#line 1306 "MatrixModule.cs"
            csharp2cuda_temp_566 = scratch;
#line 1306 "MatrixModule.cs"
        }
#line 1306 "MatrixModule.cs"
        else
#line 1306 "MatrixModule.cs"
        {
#line 1306 "MatrixModule.cs"
            csharp2cuda_temp_566 = csharp2cuda_pointer_add(scratch, size);
#line 1306 "MatrixModule.cs"
        }
#line 1306 "MatrixModule.cs"
        float* next = csharp2cuda_temp_566;
        float* csharp2cuda_temp_567;
#line 1307 "MatrixModule.cs"
        if (((opcode) == (36)))
#line 1307 "MatrixModule.cs"
        {
#line 1307 "MatrixModule.cs"
            csharp2cuda_temp_567 = csharp2cuda_pointer_add(scratch, size);
#line 1307 "MatrixModule.cs"
        }
#line 1307 "MatrixModule.cs"
        else
#line 1307 "MatrixModule.cs"
        {
#line 1307 "MatrixModule.cs"
            csharp2cuda_temp_567 = csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(size, 2));
#line 1307 "MatrixModule.cs"
        }
#line 1307 "MatrixModule.cs"
        float* products = csharp2cuda_temp_567;
        {
#line 1308 "MatrixModule.cs"
            int index = 0;
#line 1308 "MatrixModule.cs"
            while (true)
#line 1308 "MatrixModule.cs"
            {
#line 1308 "MatrixModule.cs"
                if (!(((index) < (size))))
#line 1308 "MatrixModule.cs"
                    break;
                float* csharp2cuda_temp_569 = &((vector)[index]);
#line 1309 "MatrixModule.cs"
                float csharp2cuda_temp_570 = __fdiv_rn(1.0f, ((float)(size)));
#line 1309 "MatrixModule.cs"
                (*(csharp2cuda_temp_569) = csharp2cuda_temp_570);
#line 1308 "MatrixModule.cs"
                int* csharp2cuda_temp_568 = &(index);
#line 1308 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_568));
#line 1308 "MatrixModule.cs"
            }
#line 1308 "MatrixModule.cs"
        }
#line 1310 "MatrixModule.cs"
        {
#line 1310 "MatrixModule.cs"
            int iteration = 0;
#line 1310 "MatrixModule.cs"
            while (true)
#line 1310 "MatrixModule.cs"
            {
#line 1310 "MatrixModule.cs"
                if (!(((iteration) < (iterations))))
#line 1310 "MatrixModule.cs"
                    break;
                {
                    {
#line 1312 "MatrixModule.cs"
                        int row = 0;
#line 1312 "MatrixModule.cs"
                        while (true)
#line 1312 "MatrixModule.cs"
                        {
#line 1312 "MatrixModule.cs"
                            if (!(((row) < (size))))
#line 1312 "MatrixModule.cs"
                                break;
                            {
                                float sum = 0.0f;
                                {
#line 1315 "MatrixModule.cs"
                                    int column = 0;
#line 1315 "MatrixModule.cs"
                                    while (true)
#line 1315 "MatrixModule.cs"
                                    {
#line 1315 "MatrixModule.cs"
                                        if (!(((column) < (size))))
#line 1315 "MatrixModule.cs"
                                            break;
                                        float* csharp2cuda_temp_574 = &(sum);
#line 1316 "MatrixModule.cs"
                                        float csharp2cuda_temp_575 = *(csharp2cuda_temp_574);
#line 1316 "MatrixModule.cs"
                                        float csharp2cuda_temp_576 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 1316 "MatrixModule.cs"
                                        float csharp2cuda_temp_577 = (vector)[column];
#line 1316 "MatrixModule.cs"
                                        (*(csharp2cuda_temp_574) = __fadd_rn(csharp2cuda_temp_575, __fmul_rn(csharp2cuda_temp_576, csharp2cuda_temp_577)));
#line 1315 "MatrixModule.cs"
                                        int* csharp2cuda_temp_573 = &(column);
#line 1315 "MatrixModule.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_573));
#line 1315 "MatrixModule.cs"
                                    }
#line 1315 "MatrixModule.cs"
                                }
#line 1317 "MatrixModule.cs"
                                float* csharp2cuda_temp_578 = &((next)[row]);
#line 1317 "MatrixModule.cs"
                                float csharp2cuda_temp_579 = (vector)[row];
#line 1317 "MatrixModule.cs"
                                (*(csharp2cuda_temp_578) = __fadd_rn(sum, csharp2cuda_temp_579));
#line 1313 "MatrixModule.cs"
                            }
#line 1312 "MatrixModule.cs"
                            int* csharp2cuda_temp_572 = &(row);
#line 1312 "MatrixModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_572));
#line 1312 "MatrixModule.cs"
                        }
#line 1312 "MatrixModule.cs"
                    }
#line 1319 "MatrixModule.cs"
                    float norm = mathblocks_compensated_sum(next, size);
                    {
#line 1320 "MatrixModule.cs"
                        int index = 0;
#line 1320 "MatrixModule.cs"
                        while (true)
#line 1320 "MatrixModule.cs"
                        {
#line 1320 "MatrixModule.cs"
                            if (!(((index) < (size))))
#line 1320 "MatrixModule.cs"
                                break;
                            float* csharp2cuda_temp_581 = &((vector)[index]);
#line 1321 "MatrixModule.cs"
                            float csharp2cuda_temp_582 = (next)[index];
#line 1321 "MatrixModule.cs"
                            float csharp2cuda_temp_583 = __fdiv_rn(csharp2cuda_temp_582, norm);
#line 1321 "MatrixModule.cs"
                            (*(csharp2cuda_temp_581) = csharp2cuda_temp_583);
#line 1320 "MatrixModule.cs"
                            int* csharp2cuda_temp_580 = &(index);
#line 1320 "MatrixModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_580));
#line 1320 "MatrixModule.cs"
                        }
#line 1320 "MatrixModule.cs"
                    }
#line 1311 "MatrixModule.cs"
                }
#line 1310 "MatrixModule.cs"
                int* csharp2cuda_temp_571 = &(iteration);
#line 1310 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_571));
#line 1310 "MatrixModule.cs"
            }
#line 1310 "MatrixModule.cs"
        }
#line 1323 "MatrixModule.cs"
        if (((opcode) == (36)))
        {
            {
#line 1325 "MatrixModule.cs"
                int index = 0;
#line 1325 "MatrixModule.cs"
                while (true)
#line 1325 "MatrixModule.cs"
                {
#line 1325 "MatrixModule.cs"
                    if (!(((index) < (size))))
#line 1325 "MatrixModule.cs"
                        break;
                    float csharp2cuda_temp_585 = (result)[index];
#line 1326 "MatrixModule.cs"
                    if ((!(isfinite(csharp2cuda_temp_585))))
#line 1326 "MatrixModule.cs"
                    {
#line 1326 "MatrixModule.cs"
                        int* csharp2cuda_temp_586 = &((output)->valid);
#line 1326 "MatrixModule.cs"
                        (*(csharp2cuda_temp_586) = 0);
#line 1326 "MatrixModule.cs"
                    }
#line 1325 "MatrixModule.cs"
                    int* csharp2cuda_temp_584 = &(index);
#line 1325 "MatrixModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_584));
#line 1325 "MatrixModule.cs"
                }
#line 1325 "MatrixModule.cs"
            }
#line 1327 "MatrixModule.cs"
            return;
#line 1324 "MatrixModule.cs"
        }
#line 1329 "MatrixModule.cs"
        {
#line 1329 "MatrixModule.cs"
            int row = 0;
#line 1329 "MatrixModule.cs"
            while (true)
#line 1329 "MatrixModule.cs"
            {
#line 1329 "MatrixModule.cs"
                if (!(((row) < (size))))
#line 1329 "MatrixModule.cs"
                    break;
                {
                    float sum = 0.0f;
                    {
#line 1332 "MatrixModule.cs"
                        int column = 0;
#line 1332 "MatrixModule.cs"
                        while (true)
#line 1332 "MatrixModule.cs"
                        {
#line 1332 "MatrixModule.cs"
                            if (!(((column) < (size))))
#line 1332 "MatrixModule.cs"
                                break;
                            float* csharp2cuda_temp_589 = &(sum);
#line 1333 "MatrixModule.cs"
                            float csharp2cuda_temp_590 = *(csharp2cuda_temp_589);
#line 1333 "MatrixModule.cs"
                            float csharp2cuda_temp_591 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 1333 "MatrixModule.cs"
                            float csharp2cuda_temp_592 = (vector)[column];
#line 1333 "MatrixModule.cs"
                            (*(csharp2cuda_temp_589) = __fadd_rn(csharp2cuda_temp_590, __fmul_rn(csharp2cuda_temp_591, csharp2cuda_temp_592)));
#line 1332 "MatrixModule.cs"
                            int* csharp2cuda_temp_588 = &(column);
#line 1332 "MatrixModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_588));
#line 1332 "MatrixModule.cs"
                        }
#line 1332 "MatrixModule.cs"
                    }
#line 1334 "MatrixModule.cs"
                    float* csharp2cuda_temp_593 = &((next)[row]);
#line 1334 "MatrixModule.cs"
                    (*(csharp2cuda_temp_593) = sum);
#line 1330 "MatrixModule.cs"
                }
#line 1329 "MatrixModule.cs"
                int* csharp2cuda_temp_587 = &(row);
#line 1329 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_587));
#line 1329 "MatrixModule.cs"
            }
#line 1329 "MatrixModule.cs"
        }
#line 1336 "MatrixModule.cs"
        {
#line 1336 "MatrixModule.cs"
            int index = 0;
#line 1336 "MatrixModule.cs"
            while (true)
#line 1336 "MatrixModule.cs"
            {
#line 1336 "MatrixModule.cs"
                if (!(((index) < (size))))
#line 1336 "MatrixModule.cs"
                    break;
                float* csharp2cuda_temp_595 = &((products)[index]);
#line 1337 "MatrixModule.cs"
                float csharp2cuda_temp_596 = (vector)[index];
#line 1337 "MatrixModule.cs"
                float csharp2cuda_temp_597 = (next)[index];
#line 1337 "MatrixModule.cs"
                (*(csharp2cuda_temp_595) = __fmul_rn(csharp2cuda_temp_596, csharp2cuda_temp_597));
#line 1336 "MatrixModule.cs"
                int* csharp2cuda_temp_594 = &(index);
#line 1336 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_594));
#line 1336 "MatrixModule.cs"
            }
#line 1336 "MatrixModule.cs"
        }
#line 1338 "MatrixModule.cs"
        float numerator = mathblocks_compensated_sum(products, size);
        {
#line 1339 "MatrixModule.cs"
            int index = 0;
#line 1339 "MatrixModule.cs"
            while (true)
#line 1339 "MatrixModule.cs"
            {
#line 1339 "MatrixModule.cs"
                if (!(((index) < (size))))
#line 1339 "MatrixModule.cs"
                    break;
                float* csharp2cuda_temp_599 = &((products)[index]);
#line 1340 "MatrixModule.cs"
                float csharp2cuda_temp_600 = (vector)[index];
#line 1340 "MatrixModule.cs"
                float csharp2cuda_temp_601 = (vector)[index];
#line 1340 "MatrixModule.cs"
                (*(csharp2cuda_temp_599) = __fmul_rn(csharp2cuda_temp_600, csharp2cuda_temp_601));
#line 1339 "MatrixModule.cs"
                int* csharp2cuda_temp_598 = &(index);
#line 1339 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_598));
#line 1339 "MatrixModule.cs"
            }
#line 1339 "MatrixModule.cs"
        }
#line 1341 "MatrixModule.cs"
        float denominator = mathblocks_compensated_sum(products, size);
        float* csharp2cuda_temp_602 = &((output)->scalar_value);
#line 1342 "MatrixModule.cs"
        float csharp2cuda_temp_603 = __fdiv_rn(numerator, denominator);
#line 1342 "MatrixModule.cs"
        (*(csharp2cuda_temp_602) = csharp2cuda_temp_603);
        float csharp2cuda_temp_604 = (output)->scalar_value;
#line 1343 "MatrixModule.cs"
        if ((!(isfinite(csharp2cuda_temp_604))))
#line 1343 "MatrixModule.cs"
        {
#line 1343 "MatrixModule.cs"
            int* csharp2cuda_temp_605 = &((output)->valid);
#line 1343 "MatrixModule.cs"
            (*(csharp2cuda_temp_605) = 0);
#line 1343 "MatrixModule.cs"
        }
        return;
#line 1289 "MatrixModule.cs"
    }
#line 1347 "MatrixModule.cs"
    if (((opcode) == (37)))
    {
        int size = (first)->rows;
        int csharp2cuda_temp_606 = (first)->columns;
#line 1350 "MatrixModule.cs"
        bool csharp2cuda_temp_607;
#line 1350 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_606))))
#line 1350 "MatrixModule.cs"
        {
#line 1350 "MatrixModule.cs"
            csharp2cuda_temp_607 = ((size) > (mathblocks_limit_explicit_subset_size()));
#line 1350 "MatrixModule.cs"
        }
#line 1350 "MatrixModule.cs"
        else
#line 1350 "MatrixModule.cs"
        {
#line 1350 "MatrixModule.cs"
            csharp2cuda_temp_607 = true;
#line 1350 "MatrixModule.cs"
        }
#line 1350 "MatrixModule.cs"
        bool csharp2cuda_temp_608;
#line 1350 "MatrixModule.cs"
        if (!(csharp2cuda_temp_607))
#line 1350 "MatrixModule.cs"
        {
#line 1350 "MatrixModule.cs"
            bool csharp2cuda_temp_609;
#line 1350 "MatrixModule.cs"
            if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 1350 "MatrixModule.cs"
            {
#line 1350 "MatrixModule.cs"
                int csharp2cuda_temp_610 = (first)->count;
#line 1350 "MatrixModule.cs"
                csharp2cuda_temp_609 = ((csharp2cuda_temp_610) > (0));
#line 1350 "MatrixModule.cs"
            }
#line 1350 "MatrixModule.cs"
            else
#line 1350 "MatrixModule.cs"
            {
#line 1350 "MatrixModule.cs"
                csharp2cuda_temp_609 = false;
#line 1350 "MatrixModule.cs"
            }
#line 1350 "MatrixModule.cs"
            csharp2cuda_temp_608 = csharp2cuda_temp_609;
#line 1350 "MatrixModule.cs"
        }
#line 1350 "MatrixModule.cs"
        else
#line 1350 "MatrixModule.cs"
        {
#line 1350 "MatrixModule.cs"
            csharp2cuda_temp_608 = true;
#line 1350 "MatrixModule.cs"
        }
#line 1350 "MatrixModule.cs"
        if (csharp2cuda_temp_608)
        {
            int* csharp2cuda_temp_611 = &((output)->valid);
#line 1352 "MatrixModule.cs"
            (*(csharp2cuda_temp_611) = 0);
            return;
#line 1351 "MatrixModule.cs"
        }
#line 1355 "MatrixModule.cs"
        int limit = csharp2cuda_i32_shl(1, size);
        bool csharp2cuda_temp_612 = mathblocks_set_vector_shape(output, csharp2cuda_i32_sub(limit, 1), thread);
#line 1356 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_612)))
#line 1356 "MatrixModule.cs"
        {
            return;
#line 1356 "MatrixModule.cs"
        }
#line 1358 "MatrixModule.cs"
        float* submatrix = scratch;
        int csharp2cuda_temp_613 = (first)->count;
#line 1359 "MatrixModule.cs"
        float* work = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_613);
        {
#line 1360 "MatrixModule.cs"
            int mask = 1;
#line 1360 "MatrixModule.cs"
            while (true)
#line 1360 "MatrixModule.cs"
            {
#line 1360 "MatrixModule.cs"
                if (!(((mask) < (limit))))
#line 1360 "MatrixModule.cs"
                    break;
                {
                    int order = mathblocks_pop_count(mask);
                    mathblocks_matrix_submatrix_from_masks(a, size, mask, mask, order, submatrix);
#line 1370 "MatrixModule.cs"
                    float* csharp2cuda_temp_615 = &((result)[csharp2cuda_i32_sub(mask, 1)]);
#line 1370 "MatrixModule.cs"
                    float csharp2cuda_temp_616 = mathblocks_matrix_determinant(submatrix, order, work);
#line 1370 "MatrixModule.cs"
                    (*(csharp2cuda_temp_615) = csharp2cuda_temp_616);
                    float csharp2cuda_temp_617 = (result)[csharp2cuda_i32_sub(mask, 1)];
#line 1371 "MatrixModule.cs"
                    if ((!(isfinite(csharp2cuda_temp_617))))
#line 1371 "MatrixModule.cs"
                    {
#line 1371 "MatrixModule.cs"
                        int* csharp2cuda_temp_618 = &((output)->valid);
#line 1371 "MatrixModule.cs"
                        (*(csharp2cuda_temp_618) = 0);
#line 1371 "MatrixModule.cs"
                    }
#line 1361 "MatrixModule.cs"
                }
#line 1360 "MatrixModule.cs"
                int* csharp2cuda_temp_614 = &(mask);
#line 1360 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_614));
#line 1360 "MatrixModule.cs"
            }
#line 1360 "MatrixModule.cs"
        }
#line 1373 "MatrixModule.cs"
        return;
#line 1348 "MatrixModule.cs"
    }
#line 1376 "MatrixModule.cs"
    if (((opcode) == (38)))
    {
        bool csharp2cuda_temp_619;
#line 1378 "MatrixModule.cs"
        if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 1378 "MatrixModule.cs"
        {
#line 1378 "MatrixModule.cs"
            int csharp2cuda_temp_620 = (first)->count;
#line 1378 "MatrixModule.cs"
            csharp2cuda_temp_619 = ((csharp2cuda_temp_620) > (0));
#line 1378 "MatrixModule.cs"
        }
#line 1378 "MatrixModule.cs"
        else
#line 1378 "MatrixModule.cs"
        {
#line 1378 "MatrixModule.cs"
            csharp2cuda_temp_619 = false;
#line 1378 "MatrixModule.cs"
        }
#line 1378 "MatrixModule.cs"
        if (csharp2cuda_temp_619)
        {
            int* csharp2cuda_temp_621 = &((output)->valid);
#line 1380 "MatrixModule.cs"
            (*(csharp2cuda_temp_621) = 0);
            return;
#line 1379 "MatrixModule.cs"
        }
#line 1383 "MatrixModule.cs"
        float* csharp2cuda_temp_622 = &((output)->scalar_value);
#line 1385 "MatrixModule.cs"
        int csharp2cuda_temp_623 = (first)->rows;
        int csharp2cuda_temp_624 = (first)->columns;
#line 1383 "MatrixModule.cs"
        int csharp2cuda_temp_625 = mathblocks_matrix_rank(a, csharp2cuda_temp_623, csharp2cuda_temp_624, scratch);
#line 1383 "MatrixModule.cs"
        (*(csharp2cuda_temp_622) = ((float)(csharp2cuda_temp_625)));
#line 1388 "MatrixModule.cs"
        return;
#line 1377 "MatrixModule.cs"
    }
#line 1391 "MatrixModule.cs"
    if (((opcode) == (39)))
    {
        int retained = 0;
        int size = (first)->rows;
        int csharp2cuda_temp_626 = (first)->columns;
#line 1395 "MatrixModule.cs"
        bool csharp2cuda_temp_627;
#line 1395 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_626))))
#line 1395 "MatrixModule.cs"
        {
            float csharp2cuda_temp_628 = (second)->scalar_value;
#line 1396 "MatrixModule.cs"
            int* csharp2cuda_temp_629 = &(retained);
#line 1396 "MatrixModule.cs"
            bool csharp2cuda_temp_630 = mathblocks_nonnegative_integer(csharp2cuda_temp_628, csharp2cuda_temp_629);
#line 1395 "MatrixModule.cs"
            csharp2cuda_temp_627 = (!(csharp2cuda_temp_630));
#line 1395 "MatrixModule.cs"
        }
#line 1395 "MatrixModule.cs"
        else
#line 1395 "MatrixModule.cs"
        {
#line 1395 "MatrixModule.cs"
            csharp2cuda_temp_627 = true;
#line 1395 "MatrixModule.cs"
        }
#line 1395 "MatrixModule.cs"
        bool csharp2cuda_temp_631;
#line 1395 "MatrixModule.cs"
        if (!(csharp2cuda_temp_627))
#line 1395 "MatrixModule.cs"
        {
#line 1395 "MatrixModule.cs"
            csharp2cuda_temp_631 = ((retained) <= (0));
#line 1395 "MatrixModule.cs"
        }
#line 1395 "MatrixModule.cs"
        else
#line 1395 "MatrixModule.cs"
        {
#line 1395 "MatrixModule.cs"
            csharp2cuda_temp_631 = true;
#line 1395 "MatrixModule.cs"
        }
#line 1395 "MatrixModule.cs"
        bool csharp2cuda_temp_632;
#line 1395 "MatrixModule.cs"
        if (!(csharp2cuda_temp_631))
#line 1395 "MatrixModule.cs"
        {
#line 1395 "MatrixModule.cs"
            csharp2cuda_temp_632 = ((retained) >= (size));
#line 1395 "MatrixModule.cs"
        }
#line 1395 "MatrixModule.cs"
        else
#line 1395 "MatrixModule.cs"
        {
#line 1395 "MatrixModule.cs"
            csharp2cuda_temp_632 = true;
#line 1395 "MatrixModule.cs"
        }
#line 1395 "MatrixModule.cs"
        bool csharp2cuda_temp_633;
#line 1395 "MatrixModule.cs"
        if (!(csharp2cuda_temp_632))
#line 1395 "MatrixModule.cs"
        {
#line 1395 "MatrixModule.cs"
            csharp2cuda_temp_633 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 1395 "MatrixModule.cs"
        }
#line 1395 "MatrixModule.cs"
        else
#line 1395 "MatrixModule.cs"
        {
#line 1395 "MatrixModule.cs"
            csharp2cuda_temp_633 = true;
#line 1395 "MatrixModule.cs"
        }
#line 1395 "MatrixModule.cs"
        if (csharp2cuda_temp_633)
#line 1398 "MatrixModule.cs"
        {
            int* csharp2cuda_temp_634 = &((output)->valid);
#line 1399 "MatrixModule.cs"
            (*(csharp2cuda_temp_634) = 0);
            return;
#line 1398 "MatrixModule.cs"
        }
#line 1402 "MatrixModule.cs"
        int eliminated = csharp2cuda_i32_sub(size, retained);
        float* leading = scratch;
        float* upper = csharp2cuda_pointer_add(leading, csharp2cuda_i32_mul(retained, retained));
        float* lower = csharp2cuda_pointer_add(upper, csharp2cuda_i32_mul(retained, eliminated));
        float* trailing = csharp2cuda_pointer_add(lower, csharp2cuda_i32_mul(eliminated, retained));
        float* inverse = csharp2cuda_pointer_add(trailing, csharp2cuda_i32_mul(eliminated, eliminated));
        float* augmented = csharp2cuda_pointer_add(inverse, csharp2cuda_i32_mul(eliminated, eliminated));
        float* solution = csharp2cuda_pointer_add(augmented, csharp2cuda_i32_mul(eliminated, csharp2cuda_i32_add(eliminated, 1)));
        float* upper_inverse = csharp2cuda_pointer_add(solution, eliminated);
        float* product = csharp2cuda_pointer_add(upper_inverse, csharp2cuda_i32_mul(retained, eliminated));
        {
#line 1412 "MatrixModule.cs"
            int row = 0;
#line 1412 "MatrixModule.cs"
            while (true)
#line 1412 "MatrixModule.cs"
            {
#line 1412 "MatrixModule.cs"
                if (!(((row) < (size))))
#line 1412 "MatrixModule.cs"
                    break;
                {
                    {
#line 1414 "MatrixModule.cs"
                        int column = 0;
#line 1414 "MatrixModule.cs"
                        while (true)
#line 1414 "MatrixModule.cs"
                        {
#line 1414 "MatrixModule.cs"
                            if (!(((column) < (size))))
#line 1414 "MatrixModule.cs"
                                break;
                            {
                                float value = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
                                bool csharp2cuda_temp_637;
#line 1417 "MatrixModule.cs"
                                if (((row) < (retained)))
#line 1417 "MatrixModule.cs"
                                {
#line 1417 "MatrixModule.cs"
                                    csharp2cuda_temp_637 = ((column) < (retained));
#line 1417 "MatrixModule.cs"
                                }
#line 1417 "MatrixModule.cs"
                                else
#line 1417 "MatrixModule.cs"
                                {
#line 1417 "MatrixModule.cs"
                                    csharp2cuda_temp_637 = false;
#line 1417 "MatrixModule.cs"
                                }
#line 1417 "MatrixModule.cs"
                                if (csharp2cuda_temp_637)
#line 1417 "MatrixModule.cs"
                                {
                                    float* csharp2cuda_temp_638 = &((leading)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, retained), column)]);
#line 1418 "MatrixModule.cs"
                                    (*(csharp2cuda_temp_638) = value);
#line 1417 "MatrixModule.cs"
                                }
#line 1417 "MatrixModule.cs"
                                else
#line 1417 "MatrixModule.cs"
                                {
#line 1419 "MatrixModule.cs"
                                    if (((row) < (retained)))
#line 1419 "MatrixModule.cs"
                                    {
                                        float* csharp2cuda_temp_639 = &((upper)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(row, eliminated), column), retained)]);
#line 1420 "MatrixModule.cs"
                                        (*(csharp2cuda_temp_639) = value);
#line 1419 "MatrixModule.cs"
                                    }
#line 1419 "MatrixModule.cs"
                                    else
#line 1419 "MatrixModule.cs"
                                    {
#line 1421 "MatrixModule.cs"
                                        if (((column) < (retained)))
#line 1421 "MatrixModule.cs"
                                        {
                                            float* csharp2cuda_temp_640 = &((lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, retained), retained), column)]);
#line 1422 "MatrixModule.cs"
                                            (*(csharp2cuda_temp_640) = value);
#line 1421 "MatrixModule.cs"
                                        }
#line 1421 "MatrixModule.cs"
                                        else
#line 1421 "MatrixModule.cs"
                                        {
#line 1424 "MatrixModule.cs"
                                            float* csharp2cuda_temp_641 = &((trailing)[csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_mul(csharp2cuda_i32_sub(row, retained), eliminated), column), retained)]);
#line 1424 "MatrixModule.cs"
                                            (*(csharp2cuda_temp_641) = value);
#line 1421 "MatrixModule.cs"
                                        }
#line 1419 "MatrixModule.cs"
                                    }
#line 1417 "MatrixModule.cs"
                                }
#line 1415 "MatrixModule.cs"
                            }
#line 1414 "MatrixModule.cs"
                            int* csharp2cuda_temp_636 = &(column);
#line 1414 "MatrixModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_636));
#line 1414 "MatrixModule.cs"
                        }
#line 1414 "MatrixModule.cs"
                    }
#line 1413 "MatrixModule.cs"
                }
#line 1412 "MatrixModule.cs"
                int* csharp2cuda_temp_635 = &(row);
#line 1412 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_635));
#line 1412 "MatrixModule.cs"
            }
#line 1412 "MatrixModule.cs"
        }
#line 1427 "MatrixModule.cs"
        {
#line 1427 "MatrixModule.cs"
            int column = 0;
#line 1427 "MatrixModule.cs"
            while (true)
#line 1427 "MatrixModule.cs"
            {
#line 1427 "MatrixModule.cs"
                if (!(((column) < (eliminated))))
#line 1427 "MatrixModule.cs"
                    break;
                {
                    bool csharp2cuda_temp_643 = mathblocks_matrix_try_solve_basis(trailing, eliminated, column, augmented, solution);
#line 1429 "MatrixModule.cs"
                    if ((!(csharp2cuda_temp_643)))
#line 1435 "MatrixModule.cs"
                    {
                        int* csharp2cuda_temp_644 = &((output)->valid);
#line 1436 "MatrixModule.cs"
                        (*(csharp2cuda_temp_644) = 0);
                        return;
#line 1435 "MatrixModule.cs"
                    }
#line 1439 "MatrixModule.cs"
                    {
#line 1439 "MatrixModule.cs"
                        int row = 0;
#line 1439 "MatrixModule.cs"
                        while (true)
#line 1439 "MatrixModule.cs"
                        {
#line 1439 "MatrixModule.cs"
                            if (!(((row) < (eliminated))))
#line 1439 "MatrixModule.cs"
                                break;
                            float* csharp2cuda_temp_646 = &((inverse)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, eliminated), column)]);
#line 1440 "MatrixModule.cs"
                            float csharp2cuda_temp_647 = (solution)[row];
#line 1440 "MatrixModule.cs"
                            (*(csharp2cuda_temp_646) = csharp2cuda_temp_647);
#line 1439 "MatrixModule.cs"
                            int* csharp2cuda_temp_645 = &(row);
#line 1439 "MatrixModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_645));
#line 1439 "MatrixModule.cs"
                        }
#line 1439 "MatrixModule.cs"
                    }
#line 1428 "MatrixModule.cs"
                }
#line 1427 "MatrixModule.cs"
                int* csharp2cuda_temp_642 = &(column);
#line 1427 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_642));
#line 1427 "MatrixModule.cs"
            }
#line 1427 "MatrixModule.cs"
        }
#line 1442 "MatrixModule.cs"
        {
#line 1442 "MatrixModule.cs"
            int row = 0;
#line 1442 "MatrixModule.cs"
            while (true)
#line 1442 "MatrixModule.cs"
            {
#line 1442 "MatrixModule.cs"
                if (!(((row) < (retained))))
#line 1442 "MatrixModule.cs"
                    break;
                {
                    {
#line 1444 "MatrixModule.cs"
                        int column = 0;
#line 1444 "MatrixModule.cs"
                        while (true)
#line 1444 "MatrixModule.cs"
                        {
#line 1444 "MatrixModule.cs"
                            if (!(((column) < (eliminated))))
#line 1444 "MatrixModule.cs"
                                break;
                            {
                                float sum = 0.0f;
                                {
#line 1447 "MatrixModule.cs"
                                    int inner = 0;
#line 1447 "MatrixModule.cs"
                                    while (true)
#line 1447 "MatrixModule.cs"
                                    {
#line 1447 "MatrixModule.cs"
                                        if (!(((inner) < (eliminated))))
#line 1447 "MatrixModule.cs"
                                            break;
                                        float* csharp2cuda_temp_651 = &(sum);
#line 1448 "MatrixModule.cs"
                                        float csharp2cuda_temp_652 = *(csharp2cuda_temp_651);
#line 1448 "MatrixModule.cs"
                                        float csharp2cuda_temp_653 = (upper)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, eliminated), inner)];
                                        float csharp2cuda_temp_654 = (inverse)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, eliminated), column)];
#line 1448 "MatrixModule.cs"
                                        (*(csharp2cuda_temp_651) = __fadd_rn(csharp2cuda_temp_652, __fmul_rn(csharp2cuda_temp_653, csharp2cuda_temp_654)));
#line 1447 "MatrixModule.cs"
                                        int* csharp2cuda_temp_650 = &(inner);
#line 1447 "MatrixModule.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_650));
#line 1447 "MatrixModule.cs"
                                    }
#line 1447 "MatrixModule.cs"
                                }
#line 1450 "MatrixModule.cs"
                                float* csharp2cuda_temp_655 = &((upper_inverse)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, eliminated), column)]);
#line 1450 "MatrixModule.cs"
                                (*(csharp2cuda_temp_655) = sum);
#line 1445 "MatrixModule.cs"
                            }
#line 1444 "MatrixModule.cs"
                            int* csharp2cuda_temp_649 = &(column);
#line 1444 "MatrixModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_649));
#line 1444 "MatrixModule.cs"
                        }
#line 1444 "MatrixModule.cs"
                    }
#line 1443 "MatrixModule.cs"
                }
#line 1442 "MatrixModule.cs"
                int* csharp2cuda_temp_648 = &(row);
#line 1442 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_648));
#line 1442 "MatrixModule.cs"
            }
#line 1442 "MatrixModule.cs"
        }
#line 1453 "MatrixModule.cs"
        {
#line 1453 "MatrixModule.cs"
            int row = 0;
#line 1453 "MatrixModule.cs"
            while (true)
#line 1453 "MatrixModule.cs"
            {
#line 1453 "MatrixModule.cs"
                if (!(((row) < (retained))))
#line 1453 "MatrixModule.cs"
                    break;
                {
                    {
#line 1455 "MatrixModule.cs"
                        int column = 0;
#line 1455 "MatrixModule.cs"
                        while (true)
#line 1455 "MatrixModule.cs"
                        {
#line 1455 "MatrixModule.cs"
                            if (!(((column) < (retained))))
#line 1455 "MatrixModule.cs"
                                break;
                            {
                                float sum = 0.0f;
                                {
#line 1458 "MatrixModule.cs"
                                    int inner = 0;
#line 1458 "MatrixModule.cs"
                                    while (true)
#line 1458 "MatrixModule.cs"
                                    {
#line 1458 "MatrixModule.cs"
                                        if (!(((inner) < (eliminated))))
#line 1458 "MatrixModule.cs"
                                            break;
                                        float* csharp2cuda_temp_659 = &(sum);
#line 1459 "MatrixModule.cs"
                                        float csharp2cuda_temp_660 = *(csharp2cuda_temp_659);
#line 1459 "MatrixModule.cs"
                                        float csharp2cuda_temp_661 = (upper_inverse)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, eliminated), inner)];
                                        float csharp2cuda_temp_662 = (lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, retained), column)];
#line 1459 "MatrixModule.cs"
                                        (*(csharp2cuda_temp_659) = __fadd_rn(csharp2cuda_temp_660, __fmul_rn(csharp2cuda_temp_661, csharp2cuda_temp_662)));
#line 1458 "MatrixModule.cs"
                                        int* csharp2cuda_temp_658 = &(inner);
#line 1458 "MatrixModule.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_658));
#line 1458 "MatrixModule.cs"
                                    }
#line 1458 "MatrixModule.cs"
                                }
#line 1461 "MatrixModule.cs"
                                float* csharp2cuda_temp_663 = &((product)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, retained), column)]);
#line 1461 "MatrixModule.cs"
                                (*(csharp2cuda_temp_663) = sum);
#line 1456 "MatrixModule.cs"
                            }
#line 1455 "MatrixModule.cs"
                            int* csharp2cuda_temp_657 = &(column);
#line 1455 "MatrixModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_657));
#line 1455 "MatrixModule.cs"
                        }
#line 1455 "MatrixModule.cs"
                    }
#line 1454 "MatrixModule.cs"
                }
#line 1453 "MatrixModule.cs"
                int* csharp2cuda_temp_656 = &(row);
#line 1453 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_656));
#line 1453 "MatrixModule.cs"
            }
#line 1453 "MatrixModule.cs"
        }
#line 1464 "MatrixModule.cs"
        bool csharp2cuda_temp_664 = mathblocks_matrix_shape(output, retained, retained);
#line 1464 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_664)))
#line 1464 "MatrixModule.cs"
        {
            return;
#line 1464 "MatrixModule.cs"
        }
#line 1466 "MatrixModule.cs"
        {
#line 1466 "MatrixModule.cs"
            int index = 0;
#line 1466 "MatrixModule.cs"
            while (true)
#line 1466 "MatrixModule.cs"
            {
#line 1466 "MatrixModule.cs"
                if (!(((index) < (csharp2cuda_i32_mul(retained, retained)))))
#line 1466 "MatrixModule.cs"
                    break;
                {
                    float* csharp2cuda_temp_666 = &((result)[index]);
#line 1468 "MatrixModule.cs"
                    float csharp2cuda_temp_667 = (leading)[index];
#line 1468 "MatrixModule.cs"
                    float csharp2cuda_temp_668 = (product)[index];
#line 1468 "MatrixModule.cs"
                    (*(csharp2cuda_temp_666) = __fsub_rn(csharp2cuda_temp_667, csharp2cuda_temp_668));
                    float csharp2cuda_temp_669 = (result)[index];
#line 1469 "MatrixModule.cs"
                    if ((!(isfinite(csharp2cuda_temp_669))))
#line 1469 "MatrixModule.cs"
                    {
#line 1469 "MatrixModule.cs"
                        int* csharp2cuda_temp_670 = &((output)->valid);
#line 1469 "MatrixModule.cs"
                        (*(csharp2cuda_temp_670) = 0);
#line 1469 "MatrixModule.cs"
                    }
#line 1467 "MatrixModule.cs"
                }
#line 1466 "MatrixModule.cs"
                int* csharp2cuda_temp_665 = &(index);
#line 1466 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_665));
#line 1466 "MatrixModule.cs"
            }
#line 1466 "MatrixModule.cs"
        }
#line 1471 "MatrixModule.cs"
        return;
#line 1392 "MatrixModule.cs"
    }
#line 1474 "MatrixModule.cs"
    if (((opcode) == (41)))
    {
        int size = (first)->rows;
        int csharp2cuda_temp_671 = (first)->columns;
#line 1477 "MatrixModule.cs"
        bool csharp2cuda_temp_672;
#line 1477 "MatrixModule.cs"
        if (!(((size) != (csharp2cuda_temp_671))))
#line 1477 "MatrixModule.cs"
        {
#line 1477 "MatrixModule.cs"
            int csharp2cuda_temp_673 = (second)->count;
#line 1477 "MatrixModule.cs"
            csharp2cuda_temp_672 = ((csharp2cuda_temp_673) != (size));
#line 1477 "MatrixModule.cs"
        }
#line 1477 "MatrixModule.cs"
        else
#line 1477 "MatrixModule.cs"
        {
#line 1477 "MatrixModule.cs"
            csharp2cuda_temp_672 = true;
#line 1477 "MatrixModule.cs"
        }
#line 1477 "MatrixModule.cs"
        bool csharp2cuda_temp_674;
#line 1477 "MatrixModule.cs"
        if (!(csharp2cuda_temp_672))
#line 1477 "MatrixModule.cs"
        {
#line 1477 "MatrixModule.cs"
            bool csharp2cuda_temp_675;
#line 1477 "MatrixModule.cs"
            if (((((void*)(scratch))) == (((void*)(nullptr)))))
#line 1477 "MatrixModule.cs"
            {
#line 1477 "MatrixModule.cs"
                int csharp2cuda_temp_676 = (first)->count;
#line 1477 "MatrixModule.cs"
                csharp2cuda_temp_675 = ((csharp2cuda_temp_676) > (0));
#line 1477 "MatrixModule.cs"
            }
#line 1477 "MatrixModule.cs"
            else
#line 1477 "MatrixModule.cs"
            {
#line 1477 "MatrixModule.cs"
                csharp2cuda_temp_675 = false;
#line 1477 "MatrixModule.cs"
            }
#line 1477 "MatrixModule.cs"
            csharp2cuda_temp_674 = csharp2cuda_temp_675;
#line 1477 "MatrixModule.cs"
        }
#line 1477 "MatrixModule.cs"
        else
#line 1477 "MatrixModule.cs"
        {
#line 1477 "MatrixModule.cs"
            csharp2cuda_temp_674 = true;
#line 1477 "MatrixModule.cs"
        }
#line 1477 "MatrixModule.cs"
        if (csharp2cuda_temp_674)
        {
            int* csharp2cuda_temp_677 = &((output)->valid);
#line 1479 "MatrixModule.cs"
            (*(csharp2cuda_temp_677) = 0);
            return;
#line 1478 "MatrixModule.cs"
        }
#line 1482 "MatrixModule.cs"
        bool csharp2cuda_temp_678 = mathblocks_set_vector_shape(output, size, thread);
#line 1482 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_678)))
#line 1482 "MatrixModule.cs"
        {
            return;
#line 1482 "MatrixModule.cs"
        }
#line 1484 "MatrixModule.cs"
        bool csharp2cuda_temp_679 = mathblocks_matrix_try_solve(a, b, size, scratch, result);
#line 1484 "MatrixModule.cs"
        if ((!(csharp2cuda_temp_679)))
#line 1484 "MatrixModule.cs"
        {
            int* csharp2cuda_temp_680 = &((output)->valid);
#line 1485 "MatrixModule.cs"
            (*(csharp2cuda_temp_680) = 0);
#line 1484 "MatrixModule.cs"
        }
#line 1486 "MatrixModule.cs"
        return;
#line 1475 "MatrixModule.cs"
    }
#line 1489 "MatrixModule.cs"
    if (((opcode) == (42)))
    {
        int iterations = 0;
        float csharp2cuda_temp_681 = (second)->scalar_value;
#line 1492 "MatrixModule.cs"
        int* csharp2cuda_temp_682 = &(iterations);
#line 1492 "MatrixModule.cs"
        bool csharp2cuda_temp_683 = mathblocks_nonnegative_integer(csharp2cuda_temp_681, csharp2cuda_temp_682);
#line 1492 "MatrixModule.cs"
        bool csharp2cuda_temp_684;
#line 1492 "MatrixModule.cs"
        if (!((!(csharp2cuda_temp_683))))
#line 1492 "MatrixModule.cs"
        {
#line 1492 "MatrixModule.cs"
            csharp2cuda_temp_684 = ((iterations) <= (0));
#line 1492 "MatrixModule.cs"
        }
#line 1492 "MatrixModule.cs"
        else
#line 1492 "MatrixModule.cs"
        {
#line 1492 "MatrixModule.cs"
            csharp2cuda_temp_684 = true;
#line 1492 "MatrixModule.cs"
        }
#line 1492 "MatrixModule.cs"
        bool csharp2cuda_temp_685;
#line 1492 "MatrixModule.cs"
        if (!(csharp2cuda_temp_684))
#line 1492 "MatrixModule.cs"
        {
#line 1492 "MatrixModule.cs"
            csharp2cuda_temp_685 = ((iterations) > (mathblocks_limit_iteration_count()));
#line 1492 "MatrixModule.cs"
        }
#line 1492 "MatrixModule.cs"
        else
#line 1492 "MatrixModule.cs"
        {
#line 1492 "MatrixModule.cs"
            csharp2cuda_temp_685 = true;
#line 1492 "MatrixModule.cs"
        }
#line 1492 "MatrixModule.cs"
        bool csharp2cuda_temp_686;
#line 1492 "MatrixModule.cs"
        if (!(csharp2cuda_temp_685))
#line 1492 "MatrixModule.cs"
        {
#line 1494 "MatrixModule.cs"
            int csharp2cuda_temp_687 = (first)->columns;
#line 1492 "MatrixModule.cs"
            csharp2cuda_temp_686 = ((csharp2cuda_temp_687) == (0));
#line 1492 "MatrixModule.cs"
        }
#line 1492 "MatrixModule.cs"
        else
#line 1492 "MatrixModule.cs"
        {
#line 1492 "MatrixModule.cs"
            csharp2cuda_temp_686 = true;
#line 1492 "MatrixModule.cs"
        }
#line 1492 "MatrixModule.cs"
        bool csharp2cuda_temp_688;
#line 1492 "MatrixModule.cs"
        if (!(csharp2cuda_temp_686))
#line 1492 "MatrixModule.cs"
        {
#line 1492 "MatrixModule.cs"
            csharp2cuda_temp_688 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 1492 "MatrixModule.cs"
        }
#line 1492 "MatrixModule.cs"
        else
#line 1492 "MatrixModule.cs"
        {
#line 1492 "MatrixModule.cs"
            csharp2cuda_temp_688 = true;
#line 1492 "MatrixModule.cs"
        }
#line 1492 "MatrixModule.cs"
        if (csharp2cuda_temp_688)
#line 1495 "MatrixModule.cs"
        {
            int* csharp2cuda_temp_689 = &((output)->valid);
#line 1496 "MatrixModule.cs"
            (*(csharp2cuda_temp_689) = 0);
            return;
#line 1495 "MatrixModule.cs"
        }
#line 1499 "MatrixModule.cs"
        int size = (first)->columns;
        float* gram = scratch;
        float* work = csharp2cuda_pointer_add(gram, csharp2cuda_i32_mul(size, size));
        float* eigenvalues = csharp2cuda_pointer_add(work, csharp2cuda_i32_mul(size, size));
#line 1506 "MatrixModule.cs"
        const int gram_scale_limit = 30;
        int csharp2cuda_temp_690 = (first)->count;
#line 1507 "MatrixModule.cs"
        float scale = mathblocks_matrix_values_scale(a, csharp2cuda_temp_690, gram_scale_limit);
        if (isnan(scale))
        {
            int* csharp2cuda_temp_691 = &((output)->valid);
#line 1510 "MatrixModule.cs"
            (*(csharp2cuda_temp_691) = 0);
            return;
#line 1509 "MatrixModule.cs"
        }
#line 1513 "MatrixModule.cs"
        {
#line 1513 "MatrixModule.cs"
            int row = 0;
#line 1513 "MatrixModule.cs"
            while (true)
#line 1513 "MatrixModule.cs"
            {
#line 1513 "MatrixModule.cs"
                if (!(((row) < (size))))
#line 1513 "MatrixModule.cs"
                    break;
                {
                    {
#line 1515 "MatrixModule.cs"
                        int column = 0;
#line 1515 "MatrixModule.cs"
                        while (true)
#line 1515 "MatrixModule.cs"
                        {
#line 1515 "MatrixModule.cs"
                            if (!(((column) < (size))))
#line 1515 "MatrixModule.cs"
                                break;
                            {
                                float sum = 0.0f;
                                {
#line 1518 "MatrixModule.cs"
                                    int inner = 0;
#line 1518 "MatrixModule.cs"
                                    while (true)
#line 1518 "MatrixModule.cs"
                                    {
#line 1518 "MatrixModule.cs"
                                        int csharp2cuda_temp_695 = (first)->rows;
#line 1518 "MatrixModule.cs"
                                        if (!(((inner) < (csharp2cuda_temp_695))))
#line 1518 "MatrixModule.cs"
                                            break;
                                        float* csharp2cuda_temp_696 = &(sum);
#line 1519 "MatrixModule.cs"
                                        float csharp2cuda_temp_697 = *(csharp2cuda_temp_696);
#line 1519 "MatrixModule.cs"
                                        float csharp2cuda_temp_698;
#line 1519 "MatrixModule.cs"
                                        if (((scale) == (1.0f)))
#line 1519 "MatrixModule.cs"
                                        {
#line 1519 "MatrixModule.cs"
                                            int csharp2cuda_temp_699 = (first)->columns;
#line 1519 "MatrixModule.cs"
                                            csharp2cuda_temp_698 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_699), row)];
#line 1519 "MatrixModule.cs"
                                        }
#line 1519 "MatrixModule.cs"
                                        else
#line 1519 "MatrixModule.cs"
                                        {
#line 1519 "MatrixModule.cs"
                                            int csharp2cuda_temp_700 = (first)->columns;
#line 1519 "MatrixModule.cs"
                                            float csharp2cuda_temp_701 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_700), row)];
#line 1519 "MatrixModule.cs"
                                            csharp2cuda_temp_698 = __fmul_rn(csharp2cuda_temp_701, scale);
#line 1519 "MatrixModule.cs"
                                        }
                                        float csharp2cuda_temp_702;
#line 1520 "MatrixModule.cs"
                                        if (((scale) == (1.0f)))
#line 1520 "MatrixModule.cs"
                                        {
#line 1520 "MatrixModule.cs"
                                            int csharp2cuda_temp_703 = (first)->columns;
#line 1520 "MatrixModule.cs"
                                            csharp2cuda_temp_702 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_703), column)];
#line 1520 "MatrixModule.cs"
                                        }
#line 1520 "MatrixModule.cs"
                                        else
#line 1520 "MatrixModule.cs"
                                        {
#line 1520 "MatrixModule.cs"
                                            int csharp2cuda_temp_704 = (first)->columns;
#line 1520 "MatrixModule.cs"
                                            float csharp2cuda_temp_705 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_704), column)];
#line 1520 "MatrixModule.cs"
                                            csharp2cuda_temp_702 = __fmul_rn(csharp2cuda_temp_705, scale);
#line 1520 "MatrixModule.cs"
                                        }
#line 1519 "MatrixModule.cs"
                                        (*(csharp2cuda_temp_696) = __fadd_rn(csharp2cuda_temp_697, __fmul_rn(csharp2cuda_temp_698, csharp2cuda_temp_702)));
#line 1518 "MatrixModule.cs"
                                        int* csharp2cuda_temp_694 = &(inner);
#line 1518 "MatrixModule.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_694));
#line 1518 "MatrixModule.cs"
                                    }
#line 1518 "MatrixModule.cs"
                                }
#line 1521 "MatrixModule.cs"
                                float* csharp2cuda_temp_706 = &((gram)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
#line 1521 "MatrixModule.cs"
                                (*(csharp2cuda_temp_706) = sum);
#line 1516 "MatrixModule.cs"
                            }
#line 1515 "MatrixModule.cs"
                            int* csharp2cuda_temp_693 = &(column);
#line 1515 "MatrixModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_693));
#line 1515 "MatrixModule.cs"
                        }
#line 1515 "MatrixModule.cs"
                    }
#line 1514 "MatrixModule.cs"
                }
#line 1513 "MatrixModule.cs"
                int* csharp2cuda_temp_692 = &(row);
#line 1513 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_692));
#line 1513 "MatrixModule.cs"
            }
#line 1513 "MatrixModule.cs"
        }
#line 1524 "MatrixModule.cs"
        bool converged = mathblocks_matrix_symmetric_eigenvalues(gram, size, work, eigenvalues, csharp2cuda_pointer_add(eigenvalues, size));
        if ((!(converged)))
        {
            mathblocks_nonconvergence_record_matrix(opcode);
            if (((mathblocks_limit_jacobi_policy()) == (1)))
            {
                int* csharp2cuda_temp_707 = &((output)->valid);
#line 1530 "MatrixModule.cs"
                (*(csharp2cuda_temp_707) = 0);
                return;
#line 1529 "MatrixModule.cs"
            }
#line 1526 "MatrixModule.cs"
        }
#line 1534 "MatrixModule.cs"
        float largest = (eigenvalues)[csharp2cuda_i32_sub(size, 1)];
#line 1536 "MatrixModule.cs"
        float* csharp2cuda_temp_708 = &(largest);
#line 1536 "MatrixModule.cs"
        (*(csharp2cuda_temp_708) = mathblocks_maximum(0.0f, largest));
        float* csharp2cuda_temp_709 = &((output)->scalar_value);
#line 1537 "MatrixModule.cs"
        float csharp2cuda_temp_710 = __fdiv_rn(mathblocks_square_root(largest), scale);
#line 1537 "MatrixModule.cs"
        (*(csharp2cuda_temp_709) = csharp2cuda_temp_710);
        float csharp2cuda_temp_711 = (output)->scalar_value;
#line 1538 "MatrixModule.cs"
        if ((!(isfinite(csharp2cuda_temp_711))))
#line 1538 "MatrixModule.cs"
        {
#line 1538 "MatrixModule.cs"
            int* csharp2cuda_temp_712 = &((output)->valid);
#line 1538 "MatrixModule.cs"
            (*(csharp2cuda_temp_712) = 0);
#line 1538 "MatrixModule.cs"
        }
#line 1490 "MatrixModule.cs"
    }
#line 541 "MatrixModule.cs"
}

#line 283 "MatrixModule.cs"
__device__ bool mathblocks_matrix_is_positive_definite(
    const float* values,
    int size,
    float* lower)
#line 288 "MatrixModule.cs"
{
    bool csharp2cuda_temp_0 = mathblocks_matrix_is_symmetric(values, size, size);
#line 289 "MatrixModule.cs"
    if ((!(csharp2cuda_temp_0)))
#line 289 "MatrixModule.cs"
    {
        return false;
#line 289 "MatrixModule.cs"
    }
#line 291 "MatrixModule.cs"
    {
#line 291 "MatrixModule.cs"
        int index = 0;
#line 291 "MatrixModule.cs"
        while (true)
#line 291 "MatrixModule.cs"
        {
#line 291 "MatrixModule.cs"
            if (!(((index) < (csharp2cuda_i32_mul(size, size)))))
#line 291 "MatrixModule.cs"
                break;
            float* csharp2cuda_temp_2 = &((lower)[index]);
#line 292 "MatrixModule.cs"
            (*(csharp2cuda_temp_2) = 0.0f);
#line 291 "MatrixModule.cs"
            int* csharp2cuda_temp_1 = &(index);
#line 291 "MatrixModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 291 "MatrixModule.cs"
        }
#line 291 "MatrixModule.cs"
    }
#line 293 "MatrixModule.cs"
    {
#line 293 "MatrixModule.cs"
        int row = 0;
#line 293 "MatrixModule.cs"
        while (true)
#line 293 "MatrixModule.cs"
        {
#line 293 "MatrixModule.cs"
            if (!(((row) < (size))))
#line 293 "MatrixModule.cs"
                break;
            {
                {
#line 295 "MatrixModule.cs"
                    int column = 0;
#line 295 "MatrixModule.cs"
                    while (true)
#line 295 "MatrixModule.cs"
                    {
#line 295 "MatrixModule.cs"
                        if (!(((column) <= (row))))
#line 295 "MatrixModule.cs"
                            break;
                        {
                            float sum = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
                            {
#line 298 "MatrixModule.cs"
                                int inner = 0;
#line 298 "MatrixModule.cs"
                                while (true)
#line 298 "MatrixModule.cs"
                                {
#line 298 "MatrixModule.cs"
                                    if (!(((inner) < (column))))
#line 298 "MatrixModule.cs"
                                        break;
                                    float* csharp2cuda_temp_6 = &(sum);
#line 299 "MatrixModule.cs"
                                    float csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 299 "MatrixModule.cs"
                                    float csharp2cuda_temp_8 = (lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), inner)];
#line 299 "MatrixModule.cs"
                                    float csharp2cuda_temp_9 = (lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(column, size), inner)];
#line 299 "MatrixModule.cs"
                                    (*(csharp2cuda_temp_6) = __fsub_rn(csharp2cuda_temp_7, __fmul_rn(csharp2cuda_temp_8, csharp2cuda_temp_9)));
#line 298 "MatrixModule.cs"
                                    int* csharp2cuda_temp_5 = &(inner);
#line 298 "MatrixModule.cs"
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
#line 298 "MatrixModule.cs"
                                }
#line 298 "MatrixModule.cs"
                            }
#line 300 "MatrixModule.cs"
                            if (((row) == (column)))
                            {
                                if (((sum) <= (0.0f)))
#line 302 "MatrixModule.cs"
                                {
                                    return false;
#line 302 "MatrixModule.cs"
                                }
#line 304 "MatrixModule.cs"
                                float* csharp2cuda_temp_10 = &((lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
#line 304 "MatrixModule.cs"
                                (*(csharp2cuda_temp_10) = mathblocks_square_root(sum));
#line 301 "MatrixModule.cs"
                            }
#line 300 "MatrixModule.cs"
                            else
#line 307 "MatrixModule.cs"
                            {
                                float* csharp2cuda_temp_11 = &((lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
#line 308 "MatrixModule.cs"
                                float csharp2cuda_temp_12 = (lower)[csharp2cuda_i32_add(csharp2cuda_i32_mul(column, size), column)];
#line 308 "MatrixModule.cs"
                                float csharp2cuda_temp_13 = __fdiv_rn(sum, csharp2cuda_temp_12);
#line 308 "MatrixModule.cs"
                                (*(csharp2cuda_temp_11) = csharp2cuda_temp_13);
#line 307 "MatrixModule.cs"
                            }
#line 296 "MatrixModule.cs"
                        }
#line 295 "MatrixModule.cs"
                        int* csharp2cuda_temp_4 = &(column);
#line 295 "MatrixModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
#line 295 "MatrixModule.cs"
                    }
#line 295 "MatrixModule.cs"
                }
#line 294 "MatrixModule.cs"
            }
#line 293 "MatrixModule.cs"
            int* csharp2cuda_temp_3 = &(row);
#line 293 "MatrixModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
#line 293 "MatrixModule.cs"
        }
#line 293 "MatrixModule.cs"
    }
#line 312 "MatrixModule.cs"
    return true;
#line 288 "MatrixModule.cs"
}

#line 271 "MatrixModule.cs"
__device__ bool mathblocks_matrix_is_symmetric(const float* values, int rows, int columns)
#line 273 "MatrixModule.cs"
{
    if (((rows) != (columns)))
#line 274 "MatrixModule.cs"
    {
        return false;
#line 274 "MatrixModule.cs"
    }
#line 276 "MatrixModule.cs"
    {
#line 276 "MatrixModule.cs"
        int row = 0;
#line 276 "MatrixModule.cs"
        while (true)
#line 276 "MatrixModule.cs"
        {
#line 276 "MatrixModule.cs"
            if (!(((row) < (rows))))
#line 276 "MatrixModule.cs"
                break;
            {
#line 277 "MatrixModule.cs"
                int column = csharp2cuda_i32_add(row, 1);
#line 277 "MatrixModule.cs"
                while (true)
#line 277 "MatrixModule.cs"
                {
#line 277 "MatrixModule.cs"
                    if (!(((column) < (columns))))
#line 277 "MatrixModule.cs"
                        break;
                    float csharp2cuda_temp_2 = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 278 "MatrixModule.cs"
                    float csharp2cuda_temp_3 = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(column, columns), row)];
#line 278 "MatrixModule.cs"
                    if (((csharp2cuda_temp_2) != (csharp2cuda_temp_3)))
#line 278 "MatrixModule.cs"
                    {
                        return false;
#line 278 "MatrixModule.cs"
                    }
#line 277 "MatrixModule.cs"
                    int* csharp2cuda_temp_1 = &(column);
#line 277 "MatrixModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 277 "MatrixModule.cs"
                }
#line 277 "MatrixModule.cs"
            }
#line 276 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(row);
#line 276 "MatrixModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 276 "MatrixModule.cs"
        }
#line 276 "MatrixModule.cs"
    }
#line 280 "MatrixModule.cs"
    return true;
#line 273 "MatrixModule.cs"
}

#line 477 "MatrixModule.cs"
__device__ void mathblocks_matrix_multiply_square(
    const float* left,
    const float* right,
    int size,
    float* destination)
#line 483 "MatrixModule.cs"
{
    {
#line 484 "MatrixModule.cs"
        int row = 0;
#line 484 "MatrixModule.cs"
        while (true)
#line 484 "MatrixModule.cs"
        {
#line 484 "MatrixModule.cs"
            if (!(((row) < (size))))
#line 484 "MatrixModule.cs"
                break;
            {
                {
#line 486 "MatrixModule.cs"
                    int column = 0;
#line 486 "MatrixModule.cs"
                    while (true)
#line 486 "MatrixModule.cs"
                    {
#line 486 "MatrixModule.cs"
                        if (!(((column) < (size))))
#line 486 "MatrixModule.cs"
                            break;
                        {
                            float sum = 0.0f;
                            {
#line 489 "MatrixModule.cs"
                                int inner = 0;
#line 489 "MatrixModule.cs"
                                while (true)
#line 489 "MatrixModule.cs"
                                {
#line 489 "MatrixModule.cs"
                                    if (!(((inner) < (size))))
#line 489 "MatrixModule.cs"
                                        break;
                                    float* csharp2cuda_temp_3 = &(sum);
#line 490 "MatrixModule.cs"
                                    float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 490 "MatrixModule.cs"
                                    float csharp2cuda_temp_5 = (left)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), inner)];
#line 490 "MatrixModule.cs"
                                    float csharp2cuda_temp_6 = (right)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, size), column)];
#line 490 "MatrixModule.cs"
                                    (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, __fmul_rn(csharp2cuda_temp_5, csharp2cuda_temp_6)));
#line 489 "MatrixModule.cs"
                                    int* csharp2cuda_temp_2 = &(inner);
#line 489 "MatrixModule.cs"
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 489 "MatrixModule.cs"
                                }
#line 489 "MatrixModule.cs"
                            }
#line 491 "MatrixModule.cs"
                            float* csharp2cuda_temp_7 = &((destination)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)]);
#line 491 "MatrixModule.cs"
                            (*(csharp2cuda_temp_7) = sum);
#line 487 "MatrixModule.cs"
                        }
#line 486 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
#line 486 "MatrixModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 486 "MatrixModule.cs"
                    }
#line 486 "MatrixModule.cs"
                }
#line 485 "MatrixModule.cs"
            }
#line 484 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(row);
#line 484 "MatrixModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 484 "MatrixModule.cs"
        }
#line 484 "MatrixModule.cs"
    }
#line 483 "MatrixModule.cs"
}

#line 321 "MatrixModule.cs"
__device__ float mathblocks_matrix_power_of_two_scale(float largest, int limit)
#line 323 "MatrixModule.cs"
{
    if ((!(isfinite(largest))))
#line 324 "MatrixModule.cs"
    {
        return mathblocks_quiet_nan();
#line 324 "MatrixModule.cs"
    }
#line 327 "MatrixModule.cs"
    const int ExponentShift = 23;
#line 327 "MatrixModule.cs"
    const int Bias = 127;
    int exponent = csharp2cuda_i32_sub(csharp2cuda_i32_shr(__float_as_int(largest), ExponentShift), Bias);
    float csharp2cuda_temp_0;
#line 329 "MatrixModule.cs"
    if (((exponent) < (limit)))
#line 329 "MatrixModule.cs"
    {
#line 329 "MatrixModule.cs"
        csharp2cuda_temp_0 = 1.0f;
#line 329 "MatrixModule.cs"
    }
#line 329 "MatrixModule.cs"
    else
#line 329 "MatrixModule.cs"
    {
#line 329 "MatrixModule.cs"
        csharp2cuda_temp_0 = __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_sub(csharp2cuda_i32_sub(csharp2cuda_i32_add(Bias, limit), 1), exponent), ExponentShift));
#line 329 "MatrixModule.cs"
    }
#line 329 "MatrixModule.cs"
    return csharp2cuda_temp_0;
#line 323 "MatrixModule.cs"
}

#line 443 "MatrixModule.cs"
__device__ int mathblocks_matrix_rank(const float* source, int rows, int columns, float* work)
#line 445 "MatrixModule.cs"
{
    mathblocks_matrix_copy(source, work, csharp2cuda_i32_mul(rows, columns));
    int rank = 0;
    int pivot_column = 0;
    while (true)
#line 449 "MatrixModule.cs"
    {
#line 449 "MatrixModule.cs"
        bool csharp2cuda_temp_0;
#line 449 "MatrixModule.cs"
        if (((rank) < (rows)))
#line 449 "MatrixModule.cs"
        {
#line 449 "MatrixModule.cs"
            csharp2cuda_temp_0 = ((pivot_column) < (columns));
#line 449 "MatrixModule.cs"
        }
#line 449 "MatrixModule.cs"
        else
#line 449 "MatrixModule.cs"
        {
#line 449 "MatrixModule.cs"
            csharp2cuda_temp_0 = false;
#line 449 "MatrixModule.cs"
        }
#line 449 "MatrixModule.cs"
        if (!(csharp2cuda_temp_0))
#line 449 "MatrixModule.cs"
            break;
        {
            int pivot_row = rank;
            {
#line 452 "MatrixModule.cs"
                int row = csharp2cuda_i32_add(rank, 1);
#line 452 "MatrixModule.cs"
                while (true)
#line 452 "MatrixModule.cs"
                {
#line 452 "MatrixModule.cs"
                    if (!(((row) < (rows))))
#line 452 "MatrixModule.cs"
                        break;
                    float csharp2cuda_temp_2 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot_column)];
                    float csharp2cuda_temp_3 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot_column)];
#line 453 "MatrixModule.cs"
                    if (((fabsf(csharp2cuda_temp_2)) > (fabsf(csharp2cuda_temp_3))))
#line 455 "MatrixModule.cs"
                    {
                        int* csharp2cuda_temp_4 = &(pivot_row);
#line 456 "MatrixModule.cs"
                        (*(csharp2cuda_temp_4) = row);
#line 455 "MatrixModule.cs"
                    }
#line 452 "MatrixModule.cs"
                    int* csharp2cuda_temp_1 = &(row);
#line 452 "MatrixModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 452 "MatrixModule.cs"
                }
#line 452 "MatrixModule.cs"
            }
#line 458 "MatrixModule.cs"
            float csharp2cuda_temp_5 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot_column)];
#line 458 "MatrixModule.cs"
            if (((csharp2cuda_temp_5) == (0.0f)))
            {
                int* csharp2cuda_temp_6 = &(pivot_column);
#line 460 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
                continue;
#line 459 "MatrixModule.cs"
            }
#line 463 "MatrixModule.cs"
            mathblocks_matrix_swap_rows(work, columns, rank, pivot_row);
            float pivot = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(rank, columns), pivot_column)];
            {
#line 465 "MatrixModule.cs"
                int row = csharp2cuda_i32_add(rank, 1);
#line 465 "MatrixModule.cs"
                while (true)
#line 465 "MatrixModule.cs"
                {
#line 465 "MatrixModule.cs"
                    if (!(((row) < (rows))))
#line 465 "MatrixModule.cs"
                        break;
                    {
                        float csharp2cuda_temp_8 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot_column)];
#line 467 "MatrixModule.cs"
                        float scale = __fdiv_rn(csharp2cuda_temp_8, pivot);
                        {
#line 468 "MatrixModule.cs"
                            int column = pivot_column;
#line 468 "MatrixModule.cs"
                            while (true)
#line 468 "MatrixModule.cs"
                            {
#line 468 "MatrixModule.cs"
                                if (!(((column) < (columns))))
#line 468 "MatrixModule.cs"
                                    break;
                                float* csharp2cuda_temp_10 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)]);
#line 469 "MatrixModule.cs"
                                float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 469 "MatrixModule.cs"
                                float csharp2cuda_temp_12 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(rank, columns), column)];
#line 469 "MatrixModule.cs"
                                (*(csharp2cuda_temp_10) = __fsub_rn(csharp2cuda_temp_11, __fmul_rn(scale, csharp2cuda_temp_12)));
#line 468 "MatrixModule.cs"
                                int* csharp2cuda_temp_9 = &(column);
#line 468 "MatrixModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
#line 468 "MatrixModule.cs"
                            }
#line 468 "MatrixModule.cs"
                        }
#line 466 "MatrixModule.cs"
                    }
#line 465 "MatrixModule.cs"
                    int* csharp2cuda_temp_7 = &(row);
#line 465 "MatrixModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
#line 465 "MatrixModule.cs"
                }
#line 465 "MatrixModule.cs"
            }
#line 471 "MatrixModule.cs"
            int* csharp2cuda_temp_13 = &(rank);
#line 471 "MatrixModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
            int* csharp2cuda_temp_14 = &(pivot_column);
#line 472 "MatrixModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
#line 450 "MatrixModule.cs"
        }
#line 449 "MatrixModule.cs"
    }
#line 474 "MatrixModule.cs"
    return rank;
#line 445 "MatrixModule.cs"
}

#line 90 "MatrixModule.cs"
__device__ bool mathblocks_matrix_shape(MathBlockSlot* output, int rows, int columns)
#line 92 "MatrixModule.cs"
{
    long long count = csharp2cuda_i64_mul(((long long)(rows)), ((long long)(columns)));
    bool csharp2cuda_temp_0;
#line 94 "MatrixModule.cs"
    if (((rows) >= (0)))
#line 94 "MatrixModule.cs"
    {
#line 94 "MatrixModule.cs"
        csharp2cuda_temp_0 = ((columns) >= (0));
#line 94 "MatrixModule.cs"
    }
#line 94 "MatrixModule.cs"
    else
#line 94 "MatrixModule.cs"
    {
#line 94 "MatrixModule.cs"
        csharp2cuda_temp_0 = false;
#line 94 "MatrixModule.cs"
    }
#line 94 "MatrixModule.cs"
    bool csharp2cuda_temp_1;
#line 94 "MatrixModule.cs"
    if (csharp2cuda_temp_0)
#line 94 "MatrixModule.cs"
    {
#line 94 "MatrixModule.cs"
        csharp2cuda_temp_1 = mathblocks_result_fits(output, count);
#line 94 "MatrixModule.cs"
    }
#line 94 "MatrixModule.cs"
    else
#line 94 "MatrixModule.cs"
    {
#line 94 "MatrixModule.cs"
        csharp2cuda_temp_1 = false;
#line 94 "MatrixModule.cs"
    }
#line 94 "MatrixModule.cs"
    bool fits = csharp2cuda_temp_1;
    if (((threadIdx.x) == (0)))
    {
        int* csharp2cuda_temp_2 = &((output)->rows);
#line 97 "MatrixModule.cs"
        (*(csharp2cuda_temp_2) = rows);
        int* csharp2cuda_temp_3 = &((output)->columns);
#line 98 "MatrixModule.cs"
        (*(csharp2cuda_temp_3) = columns);
        int* csharp2cuda_temp_4 = &((output)->count);
#line 99 "MatrixModule.cs"
        int csharp2cuda_temp_5;
#line 99 "MatrixModule.cs"
        if (((count) > (2147483647LL)))
#line 99 "MatrixModule.cs"
        {
#line 99 "MatrixModule.cs"
            csharp2cuda_temp_5 = csharp2cuda_i32_neg(1);
#line 99 "MatrixModule.cs"
        }
#line 99 "MatrixModule.cs"
        else
#line 99 "MatrixModule.cs"
        {
#line 99 "MatrixModule.cs"
            csharp2cuda_temp_5 = csharp2cuda_i32_from_bits(count);
#line 99 "MatrixModule.cs"
        }
#line 99 "MatrixModule.cs"
        (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
        if ((!(fits)))
#line 100 "MatrixModule.cs"
        {
            int* csharp2cuda_temp_6 = &((output)->valid);
#line 101 "MatrixModule.cs"
            (*(csharp2cuda_temp_6) = 0);
#line 100 "MatrixModule.cs"
        }
#line 96 "MatrixModule.cs"
    }
#line 103 "MatrixModule.cs"
    return fits;
#line 92 "MatrixModule.cs"
}

#line 508 "MatrixModule.cs"
__device__ void mathblocks_matrix_submatrix_from_masks(
    const float* source,
    int source_columns,
    int row_mask,
    int column_mask,
    int order,
    float* destination)
#line 516 "MatrixModule.cs"
{
    int output_row = 0;
    {
#line 518 "MatrixModule.cs"
        int row = 0;
#line 518 "MatrixModule.cs"
        while (true)
#line 518 "MatrixModule.cs"
        {
#line 518 "MatrixModule.cs"
            if (!(((row) < (31))))
#line 518 "MatrixModule.cs"
                break;
            {
                if (((csharp2cuda_i32_and(row_mask, csharp2cuda_i32_shl(1, row))) == (0)))
#line 520 "MatrixModule.cs"
                {
                    goto csharp2cuda_for_continue_1;
#line 520 "MatrixModule.cs"
                }
#line 522 "MatrixModule.cs"
                int output_column = 0;
                {
#line 523 "MatrixModule.cs"
                    int column = 0;
#line 523 "MatrixModule.cs"
                    while (true)
#line 523 "MatrixModule.cs"
                    {
#line 523 "MatrixModule.cs"
                        if (!(((column) < (31))))
#line 523 "MatrixModule.cs"
                            break;
                        {
                            if (((csharp2cuda_i32_and(column_mask, csharp2cuda_i32_shl(1, column))) == (0)))
#line 525 "MatrixModule.cs"
                            {
                                goto csharp2cuda_for_continue_0;
#line 525 "MatrixModule.cs"
                            }
#line 527 "MatrixModule.cs"
                            float* csharp2cuda_temp_2 = &((destination)[csharp2cuda_i32_add(csharp2cuda_i32_mul(output_row, order), output_column)]);
                            float csharp2cuda_temp_3 = (source)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, source_columns), column)];
#line 527 "MatrixModule.cs"
                            (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 529 "MatrixModule.cs"
                            int* csharp2cuda_temp_4 = &(output_column);
#line 529 "MatrixModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
#line 524 "MatrixModule.cs"
                        }
#line 523 "MatrixModule.cs"
                        csharp2cuda_for_continue_0:
#line 523 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
#line 523 "MatrixModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 523 "MatrixModule.cs"
                    }
#line 523 "MatrixModule.cs"
                }
#line 531 "MatrixModule.cs"
                int* csharp2cuda_temp_5 = &(output_row);
#line 531 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
#line 519 "MatrixModule.cs"
            }
#line 518 "MatrixModule.cs"
            csharp2cuda_for_continue_1:
#line 518 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(row);
#line 518 "MatrixModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 518 "MatrixModule.cs"
        }
#line 518 "MatrixModule.cs"
    }
#line 516 "MatrixModule.cs"
}

#line 121 "MatrixModule.cs"
__device__ void mathblocks_matrix_swap_rows(
    float* values,
    int columns,
    int left,
    int right)
#line 127 "MatrixModule.cs"
{
    if (((left) == (right)))
#line 128 "MatrixModule.cs"
    {
        return;
#line 128 "MatrixModule.cs"
    }
#line 130 "MatrixModule.cs"
    {
#line 130 "MatrixModule.cs"
        int column = 0;
#line 130 "MatrixModule.cs"
        while (true)
#line 130 "MatrixModule.cs"
        {
#line 130 "MatrixModule.cs"
            if (!(((column) < (columns))))
#line 130 "MatrixModule.cs"
                break;
            {
                float temporary = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, columns), column)];
                float* csharp2cuda_temp_1 = &((values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, columns), column)]);
#line 133 "MatrixModule.cs"
                float csharp2cuda_temp_2 = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right, columns), column)];
#line 133 "MatrixModule.cs"
                (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
                float* csharp2cuda_temp_3 = &((values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right, columns), column)]);
#line 134 "MatrixModule.cs"
                (*(csharp2cuda_temp_3) = temporary);
#line 131 "MatrixModule.cs"
            }
#line 130 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(column);
#line 130 "MatrixModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 130 "MatrixModule.cs"
        }
#line 130 "MatrixModule.cs"
    }
#line 127 "MatrixModule.cs"
}

#line 346 "MatrixModule.cs"
__device__ bool mathblocks_matrix_symmetric_eigenvalues(
    const float* source,
    int size,
    float* work,
    float* eigenvalues,
    float* buffer)
#line 353 "MatrixModule.cs"
{
#line 357 "MatrixModule.cs"
    const int symmetric_scale_limit = 60;
    float scale = mathblocks_matrix_values_scale(source, csharp2cuda_i32_mul(size, size), symmetric_scale_limit);
    if (isnan(scale))
    {
        {
#line 361 "MatrixModule.cs"
            int index = 0;
#line 361 "MatrixModule.cs"
            while (true)
#line 361 "MatrixModule.cs"
            {
#line 361 "MatrixModule.cs"
                if (!(((index) < (size))))
#line 361 "MatrixModule.cs"
                    break;
                float* csharp2cuda_temp_1 = &((eigenvalues)[index]);
#line 362 "MatrixModule.cs"
                (*(csharp2cuda_temp_1) = scale);
#line 361 "MatrixModule.cs"
                int* csharp2cuda_temp_0 = &(index);
#line 361 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 361 "MatrixModule.cs"
            }
#line 361 "MatrixModule.cs"
        }
#line 363 "MatrixModule.cs"
        return true;
#line 360 "MatrixModule.cs"
    }
#line 365 "MatrixModule.cs"
    mathblocks_matrix_copy(source, work, csharp2cuda_i32_mul(size, size));
    if (((scale) != (1.0f)))
    {
        {
#line 368 "MatrixModule.cs"
            int index = 0;
#line 368 "MatrixModule.cs"
            while (true)
#line 368 "MatrixModule.cs"
            {
#line 368 "MatrixModule.cs"
                if (!(((index) < (csharp2cuda_i32_mul(size, size)))))
#line 368 "MatrixModule.cs"
                    break;
                float* csharp2cuda_temp_3 = &((work)[index]);
#line 369 "MatrixModule.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 369 "MatrixModule.cs"
                (*(csharp2cuda_temp_3) = __fmul_rn(csharp2cuda_temp_4, scale));
#line 368 "MatrixModule.cs"
                int* csharp2cuda_temp_2 = &(index);
#line 368 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 368 "MatrixModule.cs"
            }
#line 368 "MatrixModule.cs"
        }
#line 367 "MatrixModule.cs"
    }
#line 371 "MatrixModule.cs"
    long long budget = mathblocks_limit_jacobi_rotation_budget(size);
    bool converged = false;
#line 375 "MatrixModule.cs"
    {
#line 375 "MatrixModule.cs"
        long long iteration = ((long long)(0));
#line 375 "MatrixModule.cs"
        while (true)
#line 375 "MatrixModule.cs"
        {
#line 375 "MatrixModule.cs"
            if (!(((iteration) <= (budget))))
#line 375 "MatrixModule.cs"
                break;
            {
                int pivot_row = 0;
                int pivot_column = 0;
                float largest = 0.0f;
                {
#line 380 "MatrixModule.cs"
                    int row = 0;
#line 380 "MatrixModule.cs"
                    while (true)
#line 380 "MatrixModule.cs"
                    {
#line 380 "MatrixModule.cs"
                        if (!(((row) < (size))))
#line 380 "MatrixModule.cs"
                            break;
                        {
                            {
#line 382 "MatrixModule.cs"
                                int column = csharp2cuda_i32_add(row, 1);
#line 382 "MatrixModule.cs"
                                while (true)
#line 382 "MatrixModule.cs"
                                {
#line 382 "MatrixModule.cs"
                                    if (!(((column) < (size))))
#line 382 "MatrixModule.cs"
                                        break;
                                    {
                                        float csharp2cuda_temp_8 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 384 "MatrixModule.cs"
                                        float magnitude = fabsf(csharp2cuda_temp_8);
                                        if (((magnitude) <= (largest)))
#line 385 "MatrixModule.cs"
                                        {
                                            goto csharp2cuda_for_continue_2;
#line 385 "MatrixModule.cs"
                                        }
#line 387 "MatrixModule.cs"
                                        float* csharp2cuda_temp_9 = &(largest);
#line 387 "MatrixModule.cs"
                                        (*(csharp2cuda_temp_9) = magnitude);
                                        int* csharp2cuda_temp_10 = &(pivot_row);
#line 388 "MatrixModule.cs"
                                        (*(csharp2cuda_temp_10) = row);
                                        int* csharp2cuda_temp_11 = &(pivot_column);
#line 389 "MatrixModule.cs"
                                        (*(csharp2cuda_temp_11) = column);
#line 383 "MatrixModule.cs"
                                    }
#line 382 "MatrixModule.cs"
                                    csharp2cuda_for_continue_2:
#line 382 "MatrixModule.cs"
                                    int* csharp2cuda_temp_7 = &(column);
#line 382 "MatrixModule.cs"
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
#line 382 "MatrixModule.cs"
                                }
#line 382 "MatrixModule.cs"
                            }
#line 381 "MatrixModule.cs"
                        }
#line 380 "MatrixModule.cs"
                        int* csharp2cuda_temp_6 = &(row);
#line 380 "MatrixModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
#line 380 "MatrixModule.cs"
                    }
#line 380 "MatrixModule.cs"
                }
#line 392 "MatrixModule.cs"
                if (((largest) == (0.0f)))
                {
                    bool* csharp2cuda_temp_12 = &(converged);
#line 394 "MatrixModule.cs"
                    (*(csharp2cuda_temp_12) = true);
                    break;
#line 393 "MatrixModule.cs"
                }
#line 397 "MatrixModule.cs"
                if (((iteration) >= (budget)))
#line 397 "MatrixModule.cs"
                {
                    break;
#line 397 "MatrixModule.cs"
                }
#line 400 "MatrixModule.cs"
                float csharp2cuda_temp_13 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_column)];
                float csharp2cuda_temp_14 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_column, size), pivot_column)];
                float csharp2cuda_temp_15 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_row)];
#line 399 "MatrixModule.cs"
                float angle = __fmul_rn(0.5f, mathblocks_arc_tangent_2(__fmul_rn(2.0f, csharp2cuda_temp_13), __fsub_rn(csharp2cuda_temp_14, csharp2cuda_temp_15)));
#line 403 "MatrixModule.cs"
                float cosine = mathblocks_cosine(angle);
                float sine = mathblocks_sine(angle);
                float aa = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_row)];
                float bb = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_column, size), pivot_column)];
                float ab = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_column)];
                float* csharp2cuda_temp_16 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_row)]);
#line 408 "MatrixModule.cs"
                (*(csharp2cuda_temp_16) = __fadd_rn(__fsub_rn(__fmul_rn(__fmul_rn(cosine, cosine), aa), __fmul_rn(__fmul_rn(__fmul_rn(2.0f, sine), cosine), ab)), __fmul_rn(__fmul_rn(sine, sine), bb)));
#line 410 "MatrixModule.cs"
                float* csharp2cuda_temp_17 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_column, size), pivot_column)]);
#line 410 "MatrixModule.cs"
                (*(csharp2cuda_temp_17) = __fadd_rn(__fadd_rn(__fmul_rn(__fmul_rn(sine, sine), aa), __fmul_rn(__fmul_rn(__fmul_rn(2.0f, sine), cosine), ab)), __fmul_rn(__fmul_rn(cosine, cosine), bb)));
#line 412 "MatrixModule.cs"
                float* csharp2cuda_temp_18 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), pivot_column)]);
#line 412 "MatrixModule.cs"
                (*(csharp2cuda_temp_18) = 0.0f);
                float* csharp2cuda_temp_19 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_column, size), pivot_row)]);
#line 413 "MatrixModule.cs"
                (*(csharp2cuda_temp_19) = 0.0f);
                {
#line 414 "MatrixModule.cs"
                    int other = 0;
#line 414 "MatrixModule.cs"
                    while (true)
#line 414 "MatrixModule.cs"
                    {
#line 414 "MatrixModule.cs"
                        if (!(((other) < (size))))
#line 414 "MatrixModule.cs"
                            break;
                        {
                            bool csharp2cuda_temp_21;
#line 416 "MatrixModule.cs"
                            if (!(((other) == (pivot_row))))
#line 416 "MatrixModule.cs"
                            {
#line 416 "MatrixModule.cs"
                                csharp2cuda_temp_21 = ((other) == (pivot_column));
#line 416 "MatrixModule.cs"
                            }
#line 416 "MatrixModule.cs"
                            else
#line 416 "MatrixModule.cs"
                            {
#line 416 "MatrixModule.cs"
                                csharp2cuda_temp_21 = true;
#line 416 "MatrixModule.cs"
                            }
#line 416 "MatrixModule.cs"
                            if (csharp2cuda_temp_21)
#line 416 "MatrixModule.cs"
                            {
                                goto csharp2cuda_for_continue_4;
#line 416 "MatrixModule.cs"
                            }
#line 418 "MatrixModule.cs"
                            float first = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(other, size), pivot_row)];
                            float second = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(other, size), pivot_column)];
                            float first_value = __fsub_rn(__fmul_rn(cosine, first), __fmul_rn(sine, second));
                            float second_value = __fadd_rn(__fmul_rn(sine, first), __fmul_rn(cosine, second));
                            float* csharp2cuda_temp_22 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(other, size), pivot_row)]);
#line 422 "MatrixModule.cs"
                            (*(csharp2cuda_temp_22) = first_value);
                            float* csharp2cuda_temp_23 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, size), other)]);
#line 423 "MatrixModule.cs"
                            (*(csharp2cuda_temp_23) = first_value);
                            float* csharp2cuda_temp_24 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(other, size), pivot_column)]);
#line 424 "MatrixModule.cs"
                            (*(csharp2cuda_temp_24) = second_value);
                            float* csharp2cuda_temp_25 = &((work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_column, size), other)]);
#line 425 "MatrixModule.cs"
                            (*(csharp2cuda_temp_25) = second_value);
#line 415 "MatrixModule.cs"
                        }
#line 414 "MatrixModule.cs"
                        csharp2cuda_for_continue_4:
#line 414 "MatrixModule.cs"
                        int* csharp2cuda_temp_20 = &(other);
#line 414 "MatrixModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_20));
#line 414 "MatrixModule.cs"
                    }
#line 414 "MatrixModule.cs"
                }
#line 376 "MatrixModule.cs"
            }
#line 375 "MatrixModule.cs"
            long long* csharp2cuda_temp_5 = &(iteration);
#line 375 "MatrixModule.cs"
            csharp2cuda_i64_post_increment(*(csharp2cuda_temp_5));
#line 375 "MatrixModule.cs"
        }
#line 375 "MatrixModule.cs"
    }
#line 428 "MatrixModule.cs"
    {
#line 428 "MatrixModule.cs"
        int index = 0;
#line 428 "MatrixModule.cs"
        while (true)
#line 428 "MatrixModule.cs"
        {
#line 428 "MatrixModule.cs"
            if (!(((index) < (size))))
#line 428 "MatrixModule.cs"
                break;
            float* csharp2cuda_temp_27 = &((eigenvalues)[index]);
#line 429 "MatrixModule.cs"
            float csharp2cuda_temp_28 = (work)[csharp2cuda_i32_add(csharp2cuda_i32_mul(index, size), index)];
#line 429 "MatrixModule.cs"
            (*(csharp2cuda_temp_27) = csharp2cuda_temp_28);
#line 428 "MatrixModule.cs"
            int* csharp2cuda_temp_26 = &(index);
#line 428 "MatrixModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_26));
#line 428 "MatrixModule.cs"
        }
#line 428 "MatrixModule.cs"
    }
#line 431 "MatrixModule.cs"
    float* sorted = mathblocks_stable_merge_sort(eigenvalues, buffer, size, false);
    if (((((void*)(sorted))) != (((void*)(eigenvalues)))))
#line 432 "MatrixModule.cs"
    {
        {
#line 433 "MatrixModule.cs"
            int index = 0;
#line 433 "MatrixModule.cs"
            while (true)
#line 433 "MatrixModule.cs"
            {
#line 433 "MatrixModule.cs"
                if (!(((index) < (size))))
#line 433 "MatrixModule.cs"
                    break;
                float* csharp2cuda_temp_30 = &((eigenvalues)[index]);
#line 434 "MatrixModule.cs"
                float csharp2cuda_temp_31 = (sorted)[index];
#line 434 "MatrixModule.cs"
                (*(csharp2cuda_temp_30) = csharp2cuda_temp_31);
#line 433 "MatrixModule.cs"
                int* csharp2cuda_temp_29 = &(index);
#line 433 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
#line 433 "MatrixModule.cs"
            }
#line 433 "MatrixModule.cs"
        }
#line 432 "MatrixModule.cs"
    }
#line 435 "MatrixModule.cs"
    if (((scale) != (1.0f)))
    {
        {
#line 437 "MatrixModule.cs"
            int index = 0;
#line 437 "MatrixModule.cs"
            while (true)
#line 437 "MatrixModule.cs"
            {
#line 437 "MatrixModule.cs"
                if (!(((index) < (size))))
#line 437 "MatrixModule.cs"
                    break;
                float* csharp2cuda_temp_33 = &((eigenvalues)[index]);
#line 438 "MatrixModule.cs"
                float csharp2cuda_temp_34 = *(csharp2cuda_temp_33);
#line 438 "MatrixModule.cs"
                (*(csharp2cuda_temp_33) = __fdiv_rn(csharp2cuda_temp_34, scale));
#line 437 "MatrixModule.cs"
                int* csharp2cuda_temp_32 = &(index);
#line 437 "MatrixModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_32));
#line 437 "MatrixModule.cs"
            }
#line 437 "MatrixModule.cs"
        }
#line 436 "MatrixModule.cs"
    }
#line 440 "MatrixModule.cs"
    return converged;
#line 353 "MatrixModule.cs"
}

#line 171 "MatrixModule.cs"
__device__ bool mathblocks_matrix_try_solve(
    const float* matrix,
    const float* right,
    int size,
    float* augmented,
    float* solution)
#line 178 "MatrixModule.cs"
{
    int columns = csharp2cuda_i32_add(size, 1);
    {
#line 180 "MatrixModule.cs"
        int row = 0;
#line 180 "MatrixModule.cs"
        while (true)
#line 180 "MatrixModule.cs"
        {
#line 180 "MatrixModule.cs"
            if (!(((row) < (size))))
#line 180 "MatrixModule.cs"
                break;
            {
                {
#line 182 "MatrixModule.cs"
                    int column = 0;
#line 182 "MatrixModule.cs"
                    while (true)
#line 182 "MatrixModule.cs"
                    {
#line 182 "MatrixModule.cs"
                        if (!(((column) < (size))))
#line 182 "MatrixModule.cs"
                            break;
                        float* csharp2cuda_temp_2 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)]);
#line 183 "MatrixModule.cs"
                        float csharp2cuda_temp_3 = (matrix)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 183 "MatrixModule.cs"
                        (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 182 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
#line 182 "MatrixModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 182 "MatrixModule.cs"
                    }
#line 182 "MatrixModule.cs"
                }
#line 184 "MatrixModule.cs"
                float* csharp2cuda_temp_4 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), size)]);
#line 184 "MatrixModule.cs"
                float csharp2cuda_temp_5 = (right)[row];
#line 184 "MatrixModule.cs"
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 181 "MatrixModule.cs"
            }
#line 180 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(row);
#line 180 "MatrixModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 180 "MatrixModule.cs"
        }
#line 180 "MatrixModule.cs"
    }
#line 186 "MatrixModule.cs"
    {
#line 186 "MatrixModule.cs"
        int pivot = 0;
#line 186 "MatrixModule.cs"
        while (true)
#line 186 "MatrixModule.cs"
        {
#line 186 "MatrixModule.cs"
            if (!(((pivot) < (size))))
#line 186 "MatrixModule.cs"
                break;
            {
                int pivot_row = pivot;
                {
#line 189 "MatrixModule.cs"
                    int row = csharp2cuda_i32_add(pivot, 1);
#line 189 "MatrixModule.cs"
                    while (true)
#line 189 "MatrixModule.cs"
                    {
#line 189 "MatrixModule.cs"
                        if (!(((row) < (size))))
#line 189 "MatrixModule.cs"
                            break;
                        float csharp2cuda_temp_8 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot)];
                        float csharp2cuda_temp_9 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot)];
#line 190 "MatrixModule.cs"
                        if (((fabsf(csharp2cuda_temp_8)) > (fabsf(csharp2cuda_temp_9))))
#line 192 "MatrixModule.cs"
                        {
                            int* csharp2cuda_temp_10 = &(pivot_row);
#line 193 "MatrixModule.cs"
                            (*(csharp2cuda_temp_10) = row);
#line 192 "MatrixModule.cs"
                        }
#line 189 "MatrixModule.cs"
                        int* csharp2cuda_temp_7 = &(row);
#line 189 "MatrixModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
#line 189 "MatrixModule.cs"
                    }
#line 189 "MatrixModule.cs"
                }
#line 195 "MatrixModule.cs"
                float csharp2cuda_temp_11 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot)];
#line 195 "MatrixModule.cs"
                if (((csharp2cuda_temp_11) == (0.0f)))
#line 195 "MatrixModule.cs"
                {
                    return false;
#line 195 "MatrixModule.cs"
                }
#line 197 "MatrixModule.cs"
                if (((pivot_row) != (pivot)))
#line 197 "MatrixModule.cs"
                {
                    mathblocks_matrix_swap_rows(augmented, columns, pivot, pivot_row);
#line 197 "MatrixModule.cs"
                }
#line 199 "MatrixModule.cs"
                float diagonal = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), pivot)];
                {
#line 200 "MatrixModule.cs"
                    int column = pivot;
#line 200 "MatrixModule.cs"
                    while (true)
#line 200 "MatrixModule.cs"
                    {
#line 200 "MatrixModule.cs"
                        if (!(((column) <= (size))))
#line 200 "MatrixModule.cs"
                            break;
                        float* csharp2cuda_temp_13 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), column)]);
#line 201 "MatrixModule.cs"
                        float csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
#line 201 "MatrixModule.cs"
                        (*(csharp2cuda_temp_13) = __fdiv_rn(csharp2cuda_temp_14, diagonal));
#line 200 "MatrixModule.cs"
                        int* csharp2cuda_temp_12 = &(column);
#line 200 "MatrixModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 200 "MatrixModule.cs"
                    }
#line 200 "MatrixModule.cs"
                }
#line 202 "MatrixModule.cs"
                {
#line 202 "MatrixModule.cs"
                    int row = 0;
#line 202 "MatrixModule.cs"
                    while (true)
#line 202 "MatrixModule.cs"
                    {
#line 202 "MatrixModule.cs"
                        if (!(((row) < (size))))
#line 202 "MatrixModule.cs"
                            break;
                        {
                            if (((row) == (pivot)))
#line 204 "MatrixModule.cs"
                            {
                                goto csharp2cuda_for_continue_5;
#line 204 "MatrixModule.cs"
                            }
#line 206 "MatrixModule.cs"
                            float scale = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot)];
                            {
#line 207 "MatrixModule.cs"
                                int column = pivot;
#line 207 "MatrixModule.cs"
                                while (true)
#line 207 "MatrixModule.cs"
                                {
#line 207 "MatrixModule.cs"
                                    if (!(((column) <= (size))))
#line 207 "MatrixModule.cs"
                                        break;
                                    float* csharp2cuda_temp_17 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)]);
#line 208 "MatrixModule.cs"
                                    float csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
                                    float csharp2cuda_temp_19 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), column)];
#line 208 "MatrixModule.cs"
                                    (*(csharp2cuda_temp_17) = __fsub_rn(csharp2cuda_temp_18, __fmul_rn(scale, csharp2cuda_temp_19)));
#line 207 "MatrixModule.cs"
                                    int* csharp2cuda_temp_16 = &(column);
#line 207 "MatrixModule.cs"
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
#line 207 "MatrixModule.cs"
                                }
#line 207 "MatrixModule.cs"
                            }
#line 203 "MatrixModule.cs"
                        }
#line 202 "MatrixModule.cs"
                        csharp2cuda_for_continue_5:
#line 202 "MatrixModule.cs"
                        int* csharp2cuda_temp_15 = &(row);
#line 202 "MatrixModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
#line 202 "MatrixModule.cs"
                    }
#line 202 "MatrixModule.cs"
                }
#line 187 "MatrixModule.cs"
            }
#line 186 "MatrixModule.cs"
            int* csharp2cuda_temp_6 = &(pivot);
#line 186 "MatrixModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
#line 186 "MatrixModule.cs"
        }
#line 186 "MatrixModule.cs"
    }
#line 212 "MatrixModule.cs"
    {
#line 212 "MatrixModule.cs"
        int row = 0;
#line 212 "MatrixModule.cs"
        while (true)
#line 212 "MatrixModule.cs"
        {
#line 212 "MatrixModule.cs"
            if (!(((row) < (size))))
#line 212 "MatrixModule.cs"
                break;
            {
                float* csharp2cuda_temp_21 = &((solution)[row]);
#line 214 "MatrixModule.cs"
                float csharp2cuda_temp_22 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), size)];
#line 214 "MatrixModule.cs"
                (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
                float csharp2cuda_temp_23 = (solution)[row];
#line 215 "MatrixModule.cs"
                if ((!(isfinite(csharp2cuda_temp_23))))
#line 215 "MatrixModule.cs"
                {
                    return false;
#line 215 "MatrixModule.cs"
                }
#line 213 "MatrixModule.cs"
            }
#line 212 "MatrixModule.cs"
            int* csharp2cuda_temp_20 = &(row);
#line 212 "MatrixModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_20));
#line 212 "MatrixModule.cs"
        }
#line 212 "MatrixModule.cs"
    }
#line 218 "MatrixModule.cs"
    return true;
#line 178 "MatrixModule.cs"
}

#line 221 "MatrixModule.cs"
__device__ bool mathblocks_matrix_try_solve_basis(
    const float* matrix,
    int size,
    int basis,
    float* augmented,
    float* solution)
#line 228 "MatrixModule.cs"
{
    int columns = csharp2cuda_i32_add(size, 1);
    {
#line 230 "MatrixModule.cs"
        int row = 0;
#line 230 "MatrixModule.cs"
        while (true)
#line 230 "MatrixModule.cs"
        {
#line 230 "MatrixModule.cs"
            if (!(((row) < (size))))
#line 230 "MatrixModule.cs"
                break;
            {
                {
#line 232 "MatrixModule.cs"
                    int column = 0;
#line 232 "MatrixModule.cs"
                    while (true)
#line 232 "MatrixModule.cs"
                    {
#line 232 "MatrixModule.cs"
                        if (!(((column) < (size))))
#line 232 "MatrixModule.cs"
                            break;
                        float* csharp2cuda_temp_2 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)]);
#line 233 "MatrixModule.cs"
                        float csharp2cuda_temp_3 = (matrix)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 233 "MatrixModule.cs"
                        (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 232 "MatrixModule.cs"
                        int* csharp2cuda_temp_1 = &(column);
#line 232 "MatrixModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 232 "MatrixModule.cs"
                    }
#line 232 "MatrixModule.cs"
                }
#line 234 "MatrixModule.cs"
                float* csharp2cuda_temp_4 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), size)]);
#line 234 "MatrixModule.cs"
                float csharp2cuda_temp_5;
#line 234 "MatrixModule.cs"
                if (((row) == (basis)))
#line 234 "MatrixModule.cs"
                {
#line 234 "MatrixModule.cs"
                    csharp2cuda_temp_5 = 1.0f;
#line 234 "MatrixModule.cs"
                }
#line 234 "MatrixModule.cs"
                else
#line 234 "MatrixModule.cs"
                {
#line 234 "MatrixModule.cs"
                    csharp2cuda_temp_5 = 0.0f;
#line 234 "MatrixModule.cs"
                }
#line 234 "MatrixModule.cs"
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 231 "MatrixModule.cs"
            }
#line 230 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(row);
#line 230 "MatrixModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 230 "MatrixModule.cs"
        }
#line 230 "MatrixModule.cs"
    }
#line 236 "MatrixModule.cs"
    {
#line 236 "MatrixModule.cs"
        int pivot = 0;
#line 236 "MatrixModule.cs"
        while (true)
#line 236 "MatrixModule.cs"
        {
#line 236 "MatrixModule.cs"
            if (!(((pivot) < (size))))
#line 236 "MatrixModule.cs"
                break;
            {
                int pivot_row = pivot;
                {
#line 239 "MatrixModule.cs"
                    int row = csharp2cuda_i32_add(pivot, 1);
#line 239 "MatrixModule.cs"
                    while (true)
#line 239 "MatrixModule.cs"
                    {
#line 239 "MatrixModule.cs"
                        if (!(((row) < (size))))
#line 239 "MatrixModule.cs"
                            break;
                        float csharp2cuda_temp_8 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot)];
                        float csharp2cuda_temp_9 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot)];
#line 240 "MatrixModule.cs"
                        if (((fabsf(csharp2cuda_temp_8)) > (fabsf(csharp2cuda_temp_9))))
#line 242 "MatrixModule.cs"
                        {
                            int* csharp2cuda_temp_10 = &(pivot_row);
#line 243 "MatrixModule.cs"
                            (*(csharp2cuda_temp_10) = row);
#line 242 "MatrixModule.cs"
                        }
#line 239 "MatrixModule.cs"
                        int* csharp2cuda_temp_7 = &(row);
#line 239 "MatrixModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
#line 239 "MatrixModule.cs"
                    }
#line 239 "MatrixModule.cs"
                }
#line 245 "MatrixModule.cs"
                float csharp2cuda_temp_11 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot_row, columns), pivot)];
#line 245 "MatrixModule.cs"
                if (((csharp2cuda_temp_11) == (0.0f)))
#line 245 "MatrixModule.cs"
                {
                    return false;
#line 245 "MatrixModule.cs"
                }
#line 247 "MatrixModule.cs"
                if (((pivot_row) != (pivot)))
#line 247 "MatrixModule.cs"
                {
                    mathblocks_matrix_swap_rows(augmented, columns, pivot, pivot_row);
#line 247 "MatrixModule.cs"
                }
#line 249 "MatrixModule.cs"
                float diagonal = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), pivot)];
                {
#line 250 "MatrixModule.cs"
                    int column = pivot;
#line 250 "MatrixModule.cs"
                    while (true)
#line 250 "MatrixModule.cs"
                    {
#line 250 "MatrixModule.cs"
                        if (!(((column) <= (size))))
#line 250 "MatrixModule.cs"
                            break;
                        float* csharp2cuda_temp_13 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), column)]);
#line 251 "MatrixModule.cs"
                        float csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
#line 251 "MatrixModule.cs"
                        (*(csharp2cuda_temp_13) = __fdiv_rn(csharp2cuda_temp_14, diagonal));
#line 250 "MatrixModule.cs"
                        int* csharp2cuda_temp_12 = &(column);
#line 250 "MatrixModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 250 "MatrixModule.cs"
                    }
#line 250 "MatrixModule.cs"
                }
#line 252 "MatrixModule.cs"
                {
#line 252 "MatrixModule.cs"
                    int row = 0;
#line 252 "MatrixModule.cs"
                    while (true)
#line 252 "MatrixModule.cs"
                    {
#line 252 "MatrixModule.cs"
                        if (!(((row) < (size))))
#line 252 "MatrixModule.cs"
                            break;
                        {
                            if (((row) == (pivot)))
#line 254 "MatrixModule.cs"
                            {
                                goto csharp2cuda_for_continue_5;
#line 254 "MatrixModule.cs"
                            }
#line 256 "MatrixModule.cs"
                            float scale = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), pivot)];
                            {
#line 257 "MatrixModule.cs"
                                int column = pivot;
#line 257 "MatrixModule.cs"
                                while (true)
#line 257 "MatrixModule.cs"
                                {
#line 257 "MatrixModule.cs"
                                    if (!(((column) <= (size))))
#line 257 "MatrixModule.cs"
                                        break;
                                    float* csharp2cuda_temp_17 = &((augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)]);
#line 258 "MatrixModule.cs"
                                    float csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
                                    float csharp2cuda_temp_19 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(pivot, columns), column)];
#line 258 "MatrixModule.cs"
                                    (*(csharp2cuda_temp_17) = __fsub_rn(csharp2cuda_temp_18, __fmul_rn(scale, csharp2cuda_temp_19)));
#line 257 "MatrixModule.cs"
                                    int* csharp2cuda_temp_16 = &(column);
#line 257 "MatrixModule.cs"
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
#line 257 "MatrixModule.cs"
                                }
#line 257 "MatrixModule.cs"
                            }
#line 253 "MatrixModule.cs"
                        }
#line 252 "MatrixModule.cs"
                        csharp2cuda_for_continue_5:
#line 252 "MatrixModule.cs"
                        int* csharp2cuda_temp_15 = &(row);
#line 252 "MatrixModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
#line 252 "MatrixModule.cs"
                    }
#line 252 "MatrixModule.cs"
                }
#line 237 "MatrixModule.cs"
            }
#line 236 "MatrixModule.cs"
            int* csharp2cuda_temp_6 = &(pivot);
#line 236 "MatrixModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
#line 236 "MatrixModule.cs"
        }
#line 236 "MatrixModule.cs"
    }
#line 262 "MatrixModule.cs"
    {
#line 262 "MatrixModule.cs"
        int row = 0;
#line 262 "MatrixModule.cs"
        while (true)
#line 262 "MatrixModule.cs"
        {
#line 262 "MatrixModule.cs"
            if (!(((row) < (size))))
#line 262 "MatrixModule.cs"
                break;
            {
                float* csharp2cuda_temp_21 = &((solution)[row]);
#line 264 "MatrixModule.cs"
                float csharp2cuda_temp_22 = (augmented)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), size)];
#line 264 "MatrixModule.cs"
                (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
                float csharp2cuda_temp_23 = (solution)[row];
#line 265 "MatrixModule.cs"
                if ((!(isfinite(csharp2cuda_temp_23))))
#line 265 "MatrixModule.cs"
                {
                    return false;
#line 265 "MatrixModule.cs"
                }
#line 263 "MatrixModule.cs"
            }
#line 262 "MatrixModule.cs"
            int* csharp2cuda_temp_20 = &(row);
#line 262 "MatrixModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_20));
#line 262 "MatrixModule.cs"
        }
#line 262 "MatrixModule.cs"
    }
#line 268 "MatrixModule.cs"
    return true;
#line 228 "MatrixModule.cs"
}

#line 333 "MatrixModule.cs"
__device__ float mathblocks_matrix_values_scale(const float* values, int count, int limit)
#line 335 "MatrixModule.cs"
{
    float largest = 0.0f;
    {
#line 337 "MatrixModule.cs"
        int index = 0;
#line 337 "MatrixModule.cs"
        while (true)
#line 337 "MatrixModule.cs"
        {
#line 337 "MatrixModule.cs"
            if (!(((index) < (count))))
#line 337 "MatrixModule.cs"
                break;
            {
                float csharp2cuda_temp_1 = (values)[index];
#line 339 "MatrixModule.cs"
                float magnitude = fabsf(csharp2cuda_temp_1);
                bool csharp2cuda_temp_2;
#line 340 "MatrixModule.cs"
                if (!(((magnitude) > (largest))))
#line 340 "MatrixModule.cs"
                {
#line 340 "MatrixModule.cs"
                    csharp2cuda_temp_2 = isnan(magnitude);
#line 340 "MatrixModule.cs"
                }
#line 340 "MatrixModule.cs"
                else
#line 340 "MatrixModule.cs"
                {
#line 340 "MatrixModule.cs"
                    csharp2cuda_temp_2 = true;
#line 340 "MatrixModule.cs"
                }
#line 340 "MatrixModule.cs"
                if (csharp2cuda_temp_2)
#line 340 "MatrixModule.cs"
                {
                    float* csharp2cuda_temp_3 = &(largest);
#line 341 "MatrixModule.cs"
                    (*(csharp2cuda_temp_3) = magnitude);
#line 340 "MatrixModule.cs"
                }
#line 338 "MatrixModule.cs"
            }
#line 337 "MatrixModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 337 "MatrixModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 337 "MatrixModule.cs"
        }
#line 337 "MatrixModule.cs"
    }
#line 343 "MatrixModule.cs"
    return mathblocks_matrix_power_of_two_scale(largest, limit);
#line 335 "MatrixModule.cs"
}

#line 496 "MatrixModule.cs"
__device__ int mathblocks_pop_count(int value)
#line 498 "MatrixModule.cs"
{
    int count = 0;
    while (true)
#line 500 "MatrixModule.cs"
    {
#line 500 "MatrixModule.cs"
        if (!(((value) != (0))))
#line 500 "MatrixModule.cs"
            break;
        {
            int* csharp2cuda_temp_0 = &(count);
#line 502 "MatrixModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 502 "MatrixModule.cs"
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, csharp2cuda_i32_and(value, 1)));
            int* csharp2cuda_temp_2 = &(value);
#line 503 "MatrixModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 503 "MatrixModule.cs"
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_shr(csharp2cuda_temp_3, 1));
#line 501 "MatrixModule.cs"
        }
#line 500 "MatrixModule.cs"
    }
#line 505 "MatrixModule.cs"
    return count;
#line 498 "MatrixModule.cs"
}