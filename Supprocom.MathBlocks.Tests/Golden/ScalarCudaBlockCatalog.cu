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

struct MathBlockSlot;

#line 32 "ScalarModule.cs"
struct MathBlockSlot
{
    float scalar_value;
    int valid;
    unsigned long long data_pointer;
    unsigned long long scratch_pointer;
    int boolean_value;
    int reserved;
    int rows;
    int columns;
    int count;
    int capacity;
};

#line 15 "Shared/MathBlockSoftDoubleExternals.cs"
__device__ unsigned long long Div(unsigned long long left, unsigned long long right);

#line 9 "Shared/MathBlockSoftDoubleExternals.cs"
__device__ unsigned long long FromSingle(unsigned int bits);

#line 12 "Shared/MathBlockSoftDoubleExternals.cs"
__device__ unsigned long long Mul(unsigned long long left, unsigned long long right);

#line 18 "Shared/MathBlockSoftDoubleExternals.cs"
__device__ unsigned int ToSingle(unsigned long long value);

#line 475 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_CosineKernel_557a4c1982e83b1b(float r, float low, float square, float squareError, float* resultLow);

#line 510 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Cosine_c5e35ae3ed59afa2(float value);

#line 96 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Divide_10253b356ad6d310(float aHigh, float aLow, float bHigh, float bLow, float* low);

#line 127 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ExponentialMinusOne_eff4a20649dae314(float x, float* low);

#line 117 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ExponentialParts_2a99743cac23140a(float x, float xLow, float* low, int* exponent);

#line 53 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_FromBits_01761850b1be2be9(int bits);

#line 239 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_HyperbolicCosine_64b7a088567939cd(float value);

#line 212 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_HyperbolicSine_29e7e10b7c9b8e83(float value);

#line 196 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_HyperbolicTangent_beeed1c02351084f(float value);

#line 64 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Infinity_0c0230002435da99();

#line 541 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_IntegerPower_5cb553ffc1e5fa86(float value, int exponent);

#line 302 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_InverseHyperbolicCosineRadicand_6ce83057ec77fd23(float value);

#line 309 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_InverseHyperbolicCosine_cc7f798d72372c2b(float value, float root);

#line 260 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_InverseHyperbolicSineRadicand_43288584cb4ba12d(float value);

#line 268 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_InverseHyperbolicSine_de4b288a26bb9141(float value, float root);

#line 340 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_InverseHyperbolicTangent_3c9f4ed983044555(float value);

#line 360 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_LogOnePlus_2acd741090c1605f(float value);

#line 177 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_LogarithmForPower_7ca0ccfc0c48d9e4(float x, float* low);

#line 142 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_LogarithmStep_5ac4304d569fcc6e(float n, float nLow, float d, float dLow, float* qLow, int* exponent);

#line 164 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Logarithm_9a7c8520b5e957dc(float n, float nLow, float d, float dLow, float* low);

#line 395 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Logistic_79c723f67f71c663(float value);

#line 376 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Logit_c8da52c71de65d94(float probability);

#line 57 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Magnitude_4d8bccd6f856a9f5(float value);

#line 66 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(int exponent);

#line 563 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Power_053eb89714fe5c46(float value, float exponent);

#line 87 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ProductError_b8340024fdd5079a(float a, float b, float product);

#line 62 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_QuietNaN_ebde4f02a54b6380();

#line 440 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ReduceByQuarterTurns_b6201be8c1e18776(float magnitude, float* low, int* quadrant);

#line 105 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Reduce_73d3a9c4688253c7(float x, float xLow, float* low, int* exponent);

#line 69 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Scale_2706a162264c46f1(float value, int exponent);

#line 60 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Signed_38be98a354b0a135(float value, float signSource);

#line 468 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_SineKernel_35dff79457cbed6d(float r, float low, float square, float* resultLow);

#line 485 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_SineOrCosine_037f943e3f9ccaa2(float value, int turn);

#line 508 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sine_78bc8724e7c2d3b8(float value);

#line 416 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Softplus_6ef2a61b6ea961c5(float value);

#line 78 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(float a, float b, float* error);

#line 512 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Tangent_b85c82927a41bb82(float value);

#line 55 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ToBits_d44b5aaac11eda54(float value);

#line 349 "ScalarModule.cs"
__device__ float mathblocks_arc_cosine(float value);

#line 521 "ScalarModule.cs"
__device__ float mathblocks_arc_sine(float value);

#line 299 "ScalarModule.cs"
__device__ float mathblocks_arc_tangent(float value);

#line 331 "ScalarModule.cs"
__device__ float mathblocks_arc_tangent_2(float y, float x);

#line 263 "ScalarModule.cs"
__device__ float mathblocks_binary_logarithm(float value);

#line 296 "ScalarModule.cs"
__device__ float mathblocks_cosine(float value);

#line 278 "ScalarModule.cs"
__device__ float mathblocks_cube_root(float value);

#line 281 "ScalarModule.cs"
__device__ float mathblocks_cube_root_steps(float value, int newton_steps);

#line 359 "ScalarModule.cs"
__device__ float mathblocks_error_function(float value);

#line 147 "ScalarModule.cs"
__device__ float mathblocks_exponential(float value);

#line 176 "ScalarModule.cs"
__device__ int mathblocks_leading_zeros(unsigned int value);

#line 260 "ScalarModule.cs"
__device__ float mathblocks_log_one_plus(float value);

#line 108 "ScalarModule.cs"
__device__ float mathblocks_modulo(float value, float modulus);

#line 211 "ScalarModule.cs"
__device__ float mathblocks_natural_logarithm(float value);

#line 46 "ScalarModule.cs"
__device__ float mathblocks_positive_infinity();

#line 274 "ScalarModule.cs"
__device__ float mathblocks_power(float value, float exponent);

#line 52 "ScalarModule.cs"
__device__ float mathblocks_quiet_nan();

#line 450 "ScalarModule.cs"
__device__ void mathblocks_scalar_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 382 "ScalarModule.cs"
__device__ bool mathblocks_scalar_value(int opcode, float a, float b, float c, float* value);

#line 72 "ScalarModule.cs"
__device__ float mathblocks_scale_binary(float value, int exponent);

#line 293 "ScalarModule.cs"
__device__ float mathblocks_sine(float value);

#line 58 "ScalarModule.cs"
__device__ float mathblocks_square_root(float value);

#line 15 "Shared/MathBlockSoftDoubleExternals.cs"
__device__ unsigned long long Div(unsigned long long left, unsigned long long right)
#line 15 "Shared/MathBlockSoftDoubleExternals.cs"
{
    return cs2cuda_global_namespace_MathBlockSoftDouble_Div_e0b15a19922764e8(left, right);
#line 15 "Shared/MathBlockSoftDoubleExternals.cs"
}

#line 9 "Shared/MathBlockSoftDoubleExternals.cs"
__device__ unsigned long long FromSingle(unsigned int bits)
#line 9 "Shared/MathBlockSoftDoubleExternals.cs"
{
    return cs2cuda_global_namespace_MathBlockSoftDouble_FromSingle_b6df1c6fa35ace59(bits);
#line 9 "Shared/MathBlockSoftDoubleExternals.cs"
}

#line 12 "Shared/MathBlockSoftDoubleExternals.cs"
__device__ unsigned long long Mul(unsigned long long left, unsigned long long right)
#line 12 "Shared/MathBlockSoftDoubleExternals.cs"
{
    return cs2cuda_global_namespace_MathBlockSoftDouble_Mul_1def8519b5034941(left, right);
#line 12 "Shared/MathBlockSoftDoubleExternals.cs"
}

#line 18 "Shared/MathBlockSoftDoubleExternals.cs"
__device__ unsigned int ToSingle(unsigned long long value)
#line 18 "Shared/MathBlockSoftDoubleExternals.cs"
{
    return cs2cuda_global_namespace_MathBlockSoftDouble_ToSingle_beb6890c164566a0(value);
#line 18 "Shared/MathBlockSoftDoubleExternals.cs"
}

#line 475 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_CosineKernel_557a4c1982e83b1b(float r, float low, float square, float squareError, float* resultLow)
#line 476 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    float half = __fmul_rn(0.5f, square);
    float leading = __fsub_rn(1.0f, half);
    float series = __fadd_rn(0.041666668f, __fmul_rn(square, __fadd_rn(-0.0013888889f, __fmul_rn(square, __fadd_rn(2.4801588E-05f, __fmul_rn(square, __fadd_rn(-2.755732E-07f, __fmul_rn(square, 2.0876758E-09f))))))));
    float correction = __fadd_rn(__fsub_rn(__fsub_rn(1.0f, leading), half), __fsub_rn(__fmul_rn(__fmul_rn(square, square), series), __fadd_rn(__fmul_rn(r, low), __fmul_rn(0.5f, squareError))));
    float* csharp2cuda_temp_0 = resultLow;
#line 481 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(leading, correction, csharp2cuda_temp_0);
#line 476 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 510 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Cosine_c5e35ae3ed59afa2(float value)
#line 510 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
#line 510 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_SineOrCosine_037f943e3f9ccaa2(value, 1);
#line 510 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 96 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Divide_10253b356ad6d310(float aHigh, float aLow, float bHigh, float bLow, float* low)
#line 97 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    float quotient = __fdiv_rn(aHigh, bHigh);
    float product = __fmul_rn(quotient, bHigh);
    float* csharp2cuda_temp_0 = low;
#line 100 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ProductError_b8340024fdd5079a(quotient, bHigh, product);
#line 100 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_2 = __fdiv_rn(__fsub_rn(__fadd_rn(__fsub_rn(__fsub_rn(aHigh, product), csharp2cuda_temp_1), aLow), __fmul_rn(quotient, bLow)), bHigh);
#line 100 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_2);
    return quotient;
#line 97 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 127 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ExponentialMinusOne_eff4a20649dae314(float x, float* low)
#line 128 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    float rLow;
    int exponent;
    float* csharp2cuda_temp_0 = &(rLow);
#line 131 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int* csharp2cuda_temp_1 = &(exponent);
#line 131 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float r = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Reduce_73d3a9c4688253c7(x, 0.0f, csharp2cuda_temp_0, csharp2cuda_temp_1);
    float scale = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(exponent);
    float offsetError;
    float* csharp2cuda_temp_2 = &(offsetError);
#line 134 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float offset = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(scale, (-(1.0f)), csharp2cuda_temp_2);
    float error;
    float* csharp2cuda_temp_3 = &(error);
#line 136 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float high = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(offset, __fmul_rn(scale, r), csharp2cuda_temp_3);
    float* csharp2cuda_temp_4 = low;
#line 137 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(high, __fadd_rn(error, __fadd_rn(offsetError, __fmul_rn(scale, rLow))), csharp2cuda_temp_4);
#line 128 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 117 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ExponentialParts_2a99743cac23140a(float x, float xLow, float* low, int* exponent)
#line 118 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    float rLow;
    float* csharp2cuda_temp_0 = &(rLow);
#line 120 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int* csharp2cuda_temp_1 = exponent;
#line 120 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float r = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Reduce_73d3a9c4688253c7(x, xLow, csharp2cuda_temp_0, csharp2cuda_temp_1);
    float error;
    float* csharp2cuda_temp_2 = &(error);
#line 122 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float high = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(1.0f, r, csharp2cuda_temp_2);
    float* csharp2cuda_temp_3 = low;
#line 123 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(high, __fadd_rn(error, rLow), csharp2cuda_temp_3);
#line 118 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 53 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_FromBits_01761850b1be2be9(int bits)
#line 53 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
#line 53 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return __int_as_float(bits);
#line 53 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 239 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_HyperbolicCosine_64b7a088567939cd(float value)
#line 240 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    if (isnan(value))
#line 241 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return value;
#line 241 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 243 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float magnitude = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Magnitude_4d8bccd6f856a9f5(value);
    float* csharp2cuda_temp_0 = &(magnitude);
#line 244 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_1;
#line 244 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((magnitude) < (100.0f)))
#line 244 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 244 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = magnitude;
#line 244 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 244 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 244 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 244 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = 100.0f;
#line 244 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 244 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
    float eLow;
    int exponent;
    float* csharp2cuda_temp_2 = &(eLow);
#line 247 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int* csharp2cuda_temp_3 = &(exponent);
#line 247 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float e = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ExponentialParts_2a99743cac23140a(magnitude, 0.0f, csharp2cuda_temp_2, csharp2cuda_temp_3);
    int csharp2cuda_temp_4;
#line 248 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((exponent) > (100)))
#line 248 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 248 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_4 = 40;
#line 248 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 248 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 248 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 248 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_4 = 0;
#line 248 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 248 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int shift = csharp2cuda_temp_4;
    float scale = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(csharp2cuda_i32_sub(csharp2cuda_i32_sub(exponent, shift), 1));
    float h = __fmul_rn(e, scale);
    float hLow = __fmul_rn(eLow, scale);
#line 253 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_5 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(csharp2cuda_i32_neg(shift));
#line 253 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_6 = __fdiv_rn(__fmul_rn(0.25f, csharp2cuda_temp_5), h);
#line 253 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_7 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(csharp2cuda_i32_neg(shift));
#line 253 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float inverse = __fmul_rn(csharp2cuda_temp_6, csharp2cuda_temp_7);
    float error;
    float* csharp2cuda_temp_8 = &(error);
#line 255 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float total = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(h, inverse, csharp2cuda_temp_8);
    float csharp2cuda_temp_9 = __fadd_rn(total, __fadd_rn(error, hLow));
#line 256 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int csharp2cuda_temp_10 = csharp2cuda_i32_div(shift, 2);
#line 256 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_11 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(csharp2cuda_temp_10);
#line 256 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_12 = __fmul_rn(csharp2cuda_temp_9, csharp2cuda_temp_11);
#line 256 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int csharp2cuda_temp_13 = csharp2cuda_i32_div(shift, 2);
#line 256 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_14 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(csharp2cuda_temp_13);
#line 256 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return __fmul_rn(csharp2cuda_temp_12, csharp2cuda_temp_14);
#line 240 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 212 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_HyperbolicSine_29e7e10b7c9b8e83(float value)
#line 213 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    if (isnan(value))
#line 214 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return value;
#line 214 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 216 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float magnitude = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Magnitude_4d8bccd6f856a9f5(value);
    float* csharp2cuda_temp_0 = &(magnitude);
#line 217 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_1;
#line 217 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((magnitude) < (100.0f)))
#line 217 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 217 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = magnitude;
#line 217 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 217 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 217 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 217 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = 100.0f;
#line 217 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 217 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
    float rLow;
    int exponent;
    float* csharp2cuda_temp_2 = &(rLow);
#line 220 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int* csharp2cuda_temp_3 = &(exponent);
#line 220 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float r = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Reduce_73d3a9c4688253c7(magnitude, 0.0f, csharp2cuda_temp_2, csharp2cuda_temp_3);
    int csharp2cuda_temp_4;
#line 221 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((exponent) > (100)))
#line 221 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 221 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_4 = 40;
#line 221 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 221 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 221 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 221 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_4 = 0;
#line 221 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 221 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int shift = csharp2cuda_temp_4;
    float scale = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(csharp2cuda_i32_sub(exponent, shift));
    float one = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(csharp2cuda_i32_neg(shift));
    float offsetError;
    float* csharp2cuda_temp_5 = &(offsetError);
#line 225 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float offset = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(scale, (-(one)), csharp2cuda_temp_5);
    float error;
    float* csharp2cuda_temp_6 = &(error);
#line 227 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float high = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(offset, __fmul_rn(scale, r), csharp2cuda_temp_6);
    float mLow;
    float* csharp2cuda_temp_7 = &(mLow);
#line 229 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float m = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(high, __fadd_rn(error, __fadd_rn(offsetError, __fmul_rn(scale, rLow))), csharp2cuda_temp_7);
    float denominatorError;
    float* csharp2cuda_temp_8 = &(denominatorError);
#line 231 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float denominator = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(m, one, csharp2cuda_temp_8);
    float qLow;
    float* csharp2cuda_temp_9 = &(qLow);
#line 233 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float q = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Divide_10253b356ad6d310(m, mLow, denominator, __fadd_rn(denominatorError, mLow), csharp2cuda_temp_9);
    float totalError;
    float* csharp2cuda_temp_10 = &(totalError);
#line 235 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float total = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(m, __fmul_rn(q, one), csharp2cuda_temp_10);
    float csharp2cuda_temp_11 = __fmul_rn(__fadd_rn(total, __fadd_rn(totalError, __fadd_rn(mLow, __fmul_rn(qLow, one)))), 0.5f);
#line 236 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int csharp2cuda_temp_12 = csharp2cuda_i32_div(shift, 2);
#line 236 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_13 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(csharp2cuda_temp_12);
#line 236 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_14 = __fmul_rn(csharp2cuda_temp_11, csharp2cuda_temp_13);
#line 236 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int csharp2cuda_temp_15 = csharp2cuda_i32_div(shift, 2);
#line 236 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_16 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(csharp2cuda_temp_15);
#line 236 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Signed_38be98a354b0a135(__fmul_rn(csharp2cuda_temp_14, csharp2cuda_temp_16), value);
#line 213 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 196 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_HyperbolicTangent_beeed1c02351084f(float value)
#line 197 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    if (isnan(value))
#line 198 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return value;
#line 198 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 200 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float magnitude = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Magnitude_4d8bccd6f856a9f5(value);
    float* csharp2cuda_temp_0 = &(magnitude);
#line 201 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_1;
#line 201 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((magnitude) < (10.0f)))
#line 201 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 201 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = magnitude;
#line 201 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 201 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 201 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 201 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = 10.0f;
#line 201 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 201 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
    float mLow;
    float* csharp2cuda_temp_2 = &(mLow);
#line 203 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float m = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ExponentialMinusOne_eff4a20649dae314(__fmul_rn(2.0f, magnitude), csharp2cuda_temp_2);
    float denominatorError;
    float* csharp2cuda_temp_3 = &(denominatorError);
#line 205 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float denominator = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(2.0f, m, csharp2cuda_temp_3);
    float qLow;
    float* csharp2cuda_temp_4 = &(qLow);
#line 207 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float q = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Divide_10253b356ad6d310(m, mLow, denominator, __fadd_rn(denominatorError, mLow), csharp2cuda_temp_4);
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Signed_38be98a354b0a135(__fadd_rn(q, qLow), value);
#line 197 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 64 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Infinity_0c0230002435da99()
#line 64 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
#line 64 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_FromBits_01761850b1be2be9(2139095040);
#line 64 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 541 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_IntegerPower_5cb553ffc1e5fa86(float value, int exponent)
#line 542 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    int csharp2cuda_temp_0;
#line 543 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((exponent) < (0)))
#line 543 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 543 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_neg(exponent);
#line 543 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 543 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 543 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 543 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_0 = exponent;
#line 543 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 543 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int remaining = csharp2cuda_temp_0;
    int csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ToBits_d44b5aaac11eda54(value);
#line 544 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    unsigned long long powerBase = FromSingle(((unsigned int)(csharp2cuda_temp_1)));
    unsigned long long result = 4607182418800017408ull;
    while (true)
#line 546 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 546 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        if (!(((remaining) != (0))))
#line 546 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            break;
        {
            if (((csharp2cuda_i32_and(remaining, 1)) != (0)))
#line 548 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            {
                unsigned long long* csharp2cuda_temp_2 = &(result);
#line 549 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
                unsigned long long csharp2cuda_temp_3 = Mul(result, powerBase);
#line 549 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
                (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 548 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            }
#line 552 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            int* csharp2cuda_temp_4 = &(remaining);
#line 552 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            int csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 552 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            (*(csharp2cuda_temp_4) = csharp2cuda_i32_shr(csharp2cuda_temp_5, 1));
            if (((remaining) != (0)))
#line 553 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            {
                unsigned long long* csharp2cuda_temp_6 = &(powerBase);
#line 554 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
                unsigned long long csharp2cuda_temp_7 = Mul(powerBase, powerBase);
#line 554 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
                (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 553 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            }
#line 547 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        }
#line 546 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 557 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    unsigned long long csharp2cuda_temp_8;
#line 557 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((exponent) < (0)))
#line 557 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 557 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_8 = Div(4607182418800017408ull, result);
#line 557 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 557 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 557 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 557 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_8 = result;
#line 557 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 557 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    unsigned long long finalValue = csharp2cuda_temp_8;
    unsigned int csharp2cuda_temp_9 = ToSingle(finalValue);
#line 558 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_FromBits_01761850b1be2be9(csharp2cuda_i32_from_bits(csharp2cuda_temp_9));
#line 542 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 302 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_InverseHyperbolicCosineRadicand_6ce83057ec77fd23(float value)
#line 303 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    float csharp2cuda_temp_0;
#line 304 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((value) < (4096.0f)))
#line 304 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 304 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_0 = value;
#line 304 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 304 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 304 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 304 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_0 = 4096.0f;
#line 304 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 304 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float x = csharp2cuda_temp_0;
    return __fmul_rn(__fsub_rn(x, 1.0f), __fadd_rn(x, 1.0f));
#line 303 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 309 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_InverseHyperbolicCosine_cc7f798d72372c2b(float value, float root)
#line 310 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    if (isnan(value))
#line 311 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return value;
#line 311 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 315 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((value) < (1.0f)))
#line 315 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_QuietNaN_ebde4f02a54b6380();
#line 315 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 317 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Infinity_0c0230002435da99();
#line 317 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if ((!(((value) < (csharp2cuda_temp_0)))))
#line 317 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return value;
#line 317 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 319 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    bool small = ((value) < (4096.0f));
    float csharp2cuda_temp_1;
#line 320 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (small)
#line 320 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 320 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = value;
#line 320 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 320 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 320 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 320 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = 1.0f;
#line 320 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 320 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float x = csharp2cuda_temp_1;
    float minusError;
    float* csharp2cuda_temp_2 = &(minusError);
#line 322 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float minus = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(x, (-(1.0f)), csharp2cuda_temp_2);
    float plusError;
    float* csharp2cuda_temp_3 = &(plusError);
#line 324 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float plus = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(x, 1.0f, csharp2cuda_temp_3);
    float radicand = __fmul_rn(minus, plus);
    float csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ProductError_b8340024fdd5079a(minus, plus, radicand);
#line 326 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float radicandLow = __fadd_rn(csharp2cuda_temp_4, __fadd_rn(__fmul_rn(minus, plusError), __fmul_rn(minusError, plus)));
    float rootSquare = __fmul_rn(root, root);
    bool csharp2cuda_temp_5;
#line 328 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (small)
#line 328 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 328 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_5 = ((root) > (0.0f));
#line 328 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 328 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 328 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 328 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_5 = false;
#line 328 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 328 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_6;
#line 328 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (csharp2cuda_temp_5)
#line 328 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 328 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        float csharp2cuda_temp_7 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ProductError_b8340024fdd5079a(root, root, rootSquare);
#line 328 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_6 = __fdiv_rn(__fadd_rn(__fsub_rn(__fsub_rn(radicand, rootSquare), csharp2cuda_temp_7), radicandLow), __fmul_rn(2.0f, root));
#line 328 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 328 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 328 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 328 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_6 = 0.0f;
#line 328 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 328 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float rootLow = csharp2cuda_temp_6;
    float csharp2cuda_temp_8;
#line 329 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (small)
#line 329 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 329 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_8 = root;
#line 329 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 329 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 329 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 329 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_8 = value;
#line 329 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 329 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float h = csharp2cuda_temp_8;
    int csharp2cuda_temp_9;
#line 330 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((value) > (1.2676506E+30f)))
#line 330 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 330 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_9 = 8;
#line 330 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 330 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 330 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 330 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_9 = 0;
#line 330 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 330 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int shift = csharp2cuda_temp_9;
    float down = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(csharp2cuda_i32_neg(shift));
    float totalError;
    float* csharp2cuda_temp_10 = &(totalError);
#line 333 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float total = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(__fmul_rn(value, down), __fmul_rn(h, down), csharp2cuda_temp_10);
    float low;
    float* csharp2cuda_temp_11 = &(low);
#line 335 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float high = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Logarithm_9a7c8520b5e957dc(total, __fadd_rn(totalError, __fmul_rn(rootLow, down)), down, 0.0f, csharp2cuda_temp_11);
    return __fadd_rn(high, low);
#line 310 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 260 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_InverseHyperbolicSineRadicand_43288584cb4ba12d(float value)
#line 261 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    float magnitude = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Magnitude_4d8bccd6f856a9f5(value);
    float* csharp2cuda_temp_0 = &(magnitude);
#line 263 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_1;
#line 263 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((magnitude) < (4096.0f)))
#line 263 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 263 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = magnitude;
#line 263 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 263 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 263 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 263 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = 4096.0f;
#line 263 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 263 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
    return __fadd_rn(1.0f, __fmul_rn(magnitude, magnitude));
#line 261 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 268 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_InverseHyperbolicSine_de4b288a26bb9141(float value, float root)
#line 269 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    float x = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Magnitude_4d8bccd6f856a9f5(value);
    float csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Infinity_0c0230002435da99();
#line 271 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if ((!(((x) < (csharp2cuda_temp_0)))))
#line 271 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return value;
#line 271 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 273 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    bool small = ((x) < (4096.0f));
    float csharp2cuda_temp_1;
#line 274 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (small)
#line 274 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 274 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = x;
#line 274 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 274 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 274 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 274 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = 0.0f;
#line 274 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 274 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float xSmall = csharp2cuda_temp_1;
    float square = __fmul_rn(xSmall, xSmall);
    float squareError = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ProductError_b8340024fdd5079a(xSmall, xSmall, square);
    float radicandError;
    float* csharp2cuda_temp_2 = &(radicandError);
#line 278 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float radicand = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(1.0f, square, csharp2cuda_temp_2);
    float rootSquare = __fmul_rn(root, root);
    float csharp2cuda_temp_3;
#line 280 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (small)
#line 280 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 280 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        float csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ProductError_b8340024fdd5079a(root, root, rootSquare);
#line 280 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_3 = __fdiv_rn(__fadd_rn(__fsub_rn(__fsub_rn(radicand, rootSquare), csharp2cuda_temp_4), __fadd_rn(radicandError, squareError)), __fmul_rn(2.0f, root));
#line 280 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 280 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 280 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 280 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_3 = 0.0f;
#line 280 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 280 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float rootLow = csharp2cuda_temp_3;
    float csharp2cuda_temp_5;
#line 281 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (small)
#line 281 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 281 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_5 = root;
#line 281 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 281 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 281 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 281 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_5 = x;
#line 281 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 281 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float h = csharp2cuda_temp_5;
    float belowError;
    float* csharp2cuda_temp_6 = &(belowError);
#line 283 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float below = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(1.0f, h, csharp2cuda_temp_6);
    float ratioLow;
    float* csharp2cuda_temp_7 = &(ratioLow);
#line 285 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float ratio = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Divide_10253b356ad6d310(x, 0.0f, below, __fadd_rn(belowError, rootLow), csharp2cuda_temp_7);
#line 287 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int csharp2cuda_temp_8;
#line 287 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((x) > (1.2676506E+30f)))
#line 287 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 287 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_8 = 8;
#line 287 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 287 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 287 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 287 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_8 = 0;
#line 287 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 287 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int shift = csharp2cuda_temp_8;
    float down = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(csharp2cuda_i32_neg(shift));
    float part = __fmul_rn(x, ratio);
    float csharp2cuda_temp_9 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ProductError_b8340024fdd5079a(__fmul_rn(x, down), ratio, __fmul_rn(part, down));
#line 290 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_10 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(shift);
#line 290 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float partLow = __fadd_rn(__fmul_rn(csharp2cuda_temp_9, csharp2cuda_temp_10), __fmul_rn(x, ratioLow));
    float one = down;
    float firstError;
    float* csharp2cuda_temp_11 = &(firstError);
#line 293 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float first = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(__fmul_rn(x, down), __fmul_rn(part, down), csharp2cuda_temp_11);
    float totalError;
    float* csharp2cuda_temp_12 = &(totalError);
#line 295 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float total = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(one, first, csharp2cuda_temp_12);
    float low;
    float* csharp2cuda_temp_13 = &(low);
#line 297 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float high = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Logarithm_9a7c8520b5e957dc(total, __fadd_rn(totalError, __fadd_rn(firstError, __fmul_rn(partLow, down))), one, 0.0f, csharp2cuda_temp_13);
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Signed_38be98a354b0a135(__fadd_rn(high, low), value);
#line 269 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 340 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_InverseHyperbolicTangent_3c9f4ed983044555(float value)
#line 341 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    if (isnan(value))
#line 342 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return value;
#line 342 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 344 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float x = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Magnitude_4d8bccd6f856a9f5(value);
#line 347 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if ((!(((x) < (1.0f)))))
#line 347 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_QuietNaN_ebde4f02a54b6380();
#line 347 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 350 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float plusError;
    float* csharp2cuda_temp_0 = &(plusError);
#line 351 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float plus = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(1.0f, x, csharp2cuda_temp_0);
    float minusError;
    float* csharp2cuda_temp_1 = &(minusError);
#line 353 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float minus = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(1.0f, (-(x)), csharp2cuda_temp_1);
    float low;
    float* csharp2cuda_temp_2 = &(low);
#line 355 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float high = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Logarithm_9a7c8520b5e957dc(plus, plusError, minus, minusError, csharp2cuda_temp_2);
    float csharp2cuda_temp_3;
#line 356 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((x) < (0.00024414062f)))
#line 356 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 356 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_3 = value;
#line 356 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 356 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 356 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 356 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Signed_38be98a354b0a135(__fmul_rn(0.5f, __fadd_rn(high, low)), value);
#line 356 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 356 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return csharp2cuda_temp_3;
#line 341 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 360 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_LogOnePlus_2acd741090c1605f(float value)
#line 361 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    if (isnan(value))
#line 362 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return value;
#line 362 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 366 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    bool csharp2cuda_temp_0;
#line 366 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (!((!(((value) > ((-(1.0f))))))))
#line 366 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 366 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        float csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Infinity_0c0230002435da99();
#line 366 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_0 = (!(((value) < (csharp2cuda_temp_1))));
#line 366 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 366 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 366 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 366 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_0 = true;
#line 366 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 366 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (csharp2cuda_temp_0)
#line 366 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_QuietNaN_ebde4f02a54b6380();
#line 366 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 368 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float error;
    float* csharp2cuda_temp_2 = &(error);
#line 369 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float total = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(1.0f, value, csharp2cuda_temp_2);
    float low;
    float* csharp2cuda_temp_3 = &(low);
#line 371 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float high = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Logarithm_9a7c8520b5e957dc(total, error, 1.0f, 0.0f, csharp2cuda_temp_3);
#line 373 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Magnitude_4d8bccd6f856a9f5(value);
#line 373 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_5;
#line 373 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((csharp2cuda_temp_4) < (2.9802322E-08f)))
#line 373 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 373 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_5 = value;
#line 373 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 373 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 373 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 373 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_5 = __fadd_rn(high, low);
#line 373 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 373 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return csharp2cuda_temp_5;
#line 361 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 177 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_LogarithmForPower_7ca0ccfc0c48d9e4(float x, float* low)
#line 178 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    float qLow;
    int exponent;
    float* csharp2cuda_temp_0 = &(qLow);
#line 181 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int* csharp2cuda_temp_1 = &(exponent);
#line 181 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float q = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_LogarithmStep_5ac4304d569fcc6e(x, 0.0f, 1.0f, 0.0f, csharp2cuda_temp_0, csharp2cuda_temp_1);
    float square = __fmul_rn(q, q);
    float squareError = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ProductError_b8340024fdd5079a(q, q, square);
    float cube = __fmul_rn(q, square);
    float csharp2cuda_temp_2 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ProductError_b8340024fdd5079a(q, square, cube);
#line 185 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float cubeLow = __fadd_rn(__fadd_rn(csharp2cuda_temp_2, __fmul_rn(q, squareError)), __fmul_rn(__fmul_rn(3.0f, square), qLow));
    float third = __fmul_rn(cube, 0.083333336f);
    float csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ProductError_b8340024fdd5079a(cube, 0.083333336f, third);
#line 187 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float thirdLow = __fadd_rn(__fadd_rn(csharp2cuda_temp_3, __fmul_rn(cube, -2.483527E-09f)), __fmul_rn(cubeLow, 0.083333336f));
    float rest = __fmul_rn(__fmul_rn(cube, square), __fadd_rn(0.0125f, __fmul_rn(square, __fadd_rn(0.002232143f, __fmul_rn(square, __fadd_rn(0.00043402778f, __fmul_rn(square, __fadd_rn(8.877841E-05f, __fmul_rn(square, 1.8780049E-05f)))))))));
    float middleError;
    float* csharp2cuda_temp_4 = &(middleError);
#line 190 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float middle = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(q, third, csharp2cuda_temp_4);
    float error;
    float* csharp2cuda_temp_5 = &(error);
#line 192 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float high = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(__fmul_rn(((float)(exponent)), 0.69311523f), middle, csharp2cuda_temp_5);
    float* csharp2cuda_temp_6 = low;
#line 193 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(high, __fadd_rn(error, __fadd_rn(middleError, __fadd_rn(__fmul_rn(((float)(exponent)), 3.1946183E-05f), __fadd_rn(qLow, __fadd_rn(thirdLow, rest))))), csharp2cuda_temp_6);
#line 178 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 142 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_LogarithmStep_5ac4304d569fcc6e(float n, float nLow, float d, float dLow, float* qLow, int* exponent)
#line 143 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    int csharp2cuda_temp_0;
#line 144 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((n) < (7.888609E-31f)))
#line 144 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 144 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_0 = 64;
#line 144 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 144 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 144 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 144 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_0 = 0;
#line 144 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 144 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int lift = csharp2cuda_temp_0;
    float csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(lift);
#line 145 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float liftedN = __fmul_rn(n, csharp2cuda_temp_1);
    float estimate = __fdiv_rn(liftedN, d);
    int* csharp2cuda_temp_2 = exponent;
#line 147 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ToBits_d44b5aaac11eda54(estimate);
#line 147 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    (*(csharp2cuda_temp_2) = csharp2cuda_i32_shr(csharp2cuda_i32_sub(csharp2cuda_temp_3, 1060439283), 23));
    int half = csharp2cuda_i32_div(*(exponent), 2);
    float firstScale = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(csharp2cuda_i32_neg(half));
    float secondScale = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(csharp2cuda_i32_sub(half, *(exponent)));
    float scaledN = __fmul_rn(__fmul_rn(liftedN, firstScale), secondScale);
    float csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(lift);
#line 152 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float scaledLow = __fmul_rn(__fmul_rn(__fmul_rn(nLow, csharp2cuda_temp_4), firstScale), secondScale);
    int* csharp2cuda_temp_5 = exponent;
#line 153 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 153 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    (*(csharp2cuda_temp_5) = csharp2cuda_i32_sub(csharp2cuda_temp_6, lift));
    float topLow;
    float* csharp2cuda_temp_7 = &(topLow);
#line 155 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float top = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(__fsub_rn(scaledN, d), __fsub_rn(scaledLow, dLow), csharp2cuda_temp_7);
    float bottomError;
    float* csharp2cuda_temp_8 = &(bottomError);
#line 157 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float bottom = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(scaledN, d, csharp2cuda_temp_8);
    float bottomLow;
    float* csharp2cuda_temp_9 = &(bottom);
#line 159 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float* csharp2cuda_temp_10 = &(bottomLow);
#line 159 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_11 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(bottom, __fadd_rn(bottomError, __fadd_rn(scaledLow, dLow)), csharp2cuda_temp_10);
#line 159 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
    float* csharp2cuda_temp_12 = qLow;
#line 160 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Divide_10253b356ad6d310(__fmul_rn(2.0f, top), __fmul_rn(2.0f, topLow), bottom, bottomLow, csharp2cuda_temp_12);
#line 143 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 164 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Logarithm_9a7c8520b5e957dc(float n, float nLow, float d, float dLow, float* low)
#line 165 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    float qLow;
    int exponent;
    float* csharp2cuda_temp_0 = &(qLow);
#line 168 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int* csharp2cuda_temp_1 = &(exponent);
#line 168 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float q = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_LogarithmStep_5ac4304d569fcc6e(n, nLow, d, dLow, csharp2cuda_temp_0, csharp2cuda_temp_1);
    float square = __fmul_rn(q, q);
    float series = __fmul_rn(__fmul_rn(q, square), __fadd_rn(0.083333336f, __fmul_rn(square, __fadd_rn(0.0125f, __fmul_rn(square, __fadd_rn(0.002232143f, __fmul_rn(square, __fadd_rn(0.00043402778f, __fmul_rn(square, 8.877841E-05f)))))))));
    float error;
    float* csharp2cuda_temp_2 = &(error);
#line 172 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float high = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(__fmul_rn(((float)(exponent)), 0.69311523f), q, csharp2cuda_temp_2);
    float* csharp2cuda_temp_3 = low;
#line 173 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(high, __fadd_rn(error, __fadd_rn(__fadd_rn(__fmul_rn(((float)(exponent)), 3.1946183E-05f), qLow), series)), csharp2cuda_temp_3);
#line 165 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 395 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Logistic_79c723f67f71c663(float value)
#line 396 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    if (isnan(value))
#line 397 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return value;
#line 397 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 399 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float magnitude = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Magnitude_4d8bccd6f856a9f5(value);
    float* csharp2cuda_temp_0 = &(magnitude);
#line 400 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_1;
#line 400 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((magnitude) < (110.0f)))
#line 400 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 400 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = magnitude;
#line 400 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 400 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 400 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 400 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = 110.0f;
#line 400 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 400 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
#line 402 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float eLow;
    int exponent;
    float* csharp2cuda_temp_2 = &(eLow);
#line 404 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int* csharp2cuda_temp_3 = &(exponent);
#line 404 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float e = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ExponentialParts_2a99743cac23140a((-(magnitude)), 0.0f, csharp2cuda_temp_2, csharp2cuda_temp_3);
    float z = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Scale_2706a162264c46f1(e, exponent);
    float zLow = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Scale_2706a162264c46f1(eLow, exponent);
    float denominatorError;
    float* csharp2cuda_temp_4 = &(denominatorError);
#line 408 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float denominator = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(1.0f, z, csharp2cuda_temp_4);
    bool negative = ((value) < (0.0f));
    float qLow;
    float csharp2cuda_temp_5;
#line 411 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (negative)
#line 411 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 411 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_5 = e;
#line 411 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 411 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 411 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 411 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_5 = 1.0f;
#line 411 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 411 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_6;
#line 411 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (negative)
#line 411 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 411 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_6 = eLow;
#line 411 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 411 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 411 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 411 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_6 = 0.0f;
#line 411 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 411 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float* csharp2cuda_temp_7 = &(qLow);
#line 411 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float q = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Divide_10253b356ad6d310(csharp2cuda_temp_5, csharp2cuda_temp_6, denominator, __fadd_rn(denominatorError, zLow), csharp2cuda_temp_7);
    int csharp2cuda_temp_8;
#line 412 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (negative)
#line 412 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 412 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_8 = exponent;
#line 412 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 412 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 412 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 412 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_8 = 0;
#line 412 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 412 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Scale_2706a162264c46f1(__fadd_rn(q, qLow), csharp2cuda_temp_8);
#line 396 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 376 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Logit_c8da52c71de65d94(float probability)
#line 377 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    if (isnan(probability))
#line 378 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return probability;
#line 378 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 380 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((probability) == (0.0f)))
#line 380 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        float csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Infinity_0c0230002435da99();
#line 381 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        return (-(csharp2cuda_temp_0));
#line 380 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 382 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((probability) == (1.0f)))
#line 382 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Infinity_0c0230002435da99();
#line 382 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 386 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    bool csharp2cuda_temp_1;
#line 386 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (!(((probability) < (0.0f))))
#line 386 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 386 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = ((probability) > (1.0f));
#line 386 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 386 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 386 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 386 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = true;
#line 386 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 386 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (csharp2cuda_temp_1)
#line 386 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_QuietNaN_ebde4f02a54b6380();
#line 386 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 388 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float restError;
    float* csharp2cuda_temp_2 = &(restError);
#line 389 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float rest = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(1.0f, (-(probability)), csharp2cuda_temp_2);
    float low;
    float* csharp2cuda_temp_3 = &(low);
#line 391 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float high = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Logarithm_9a7c8520b5e957dc(probability, 0.0f, rest, restError, csharp2cuda_temp_3);
    return __fadd_rn(high, low);
#line 377 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 57 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Magnitude_4d8bccd6f856a9f5(float value)
#line 57 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
#line 57 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ToBits_d44b5aaac11eda54(value);
#line 57 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_FromBits_01761850b1be2be9(csharp2cuda_i32_and(csharp2cuda_temp_0, 2147483647));
#line 57 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 66 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(int exponent)
#line 66 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
#line 66 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_FromBits_01761850b1be2be9(csharp2cuda_i32_shl(csharp2cuda_i32_add(exponent, 127), 23));
#line 66 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 563 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Power_053eb89714fe5c46(float value, float exponent)
#line 564 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
#line 566 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((exponent) == (2.0f)))
#line 566 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return __fmul_rn(value, value);
#line 566 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 568 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Magnitude_4d8bccd6f856a9f5(exponent);
#line 568 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    bool csharp2cuda_temp_1;
#line 568 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((csharp2cuda_temp_0) < (16777216.0f)))
#line 568 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 568 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = ((((float)(csharp2cuda_f64_to_i32(exponent)))) == (exponent));
#line 568 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 568 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 568 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 568 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = false;
#line 568 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 568 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (csharp2cuda_temp_1)
#line 568 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_IntegerPower_5cb553ffc1e5fa86(value, csharp2cuda_f64_to_i32(exponent));
#line 568 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 570 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    bool csharp2cuda_temp_2;
#line 570 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (!(isnan(value)))
#line 570 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 570 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_2 = isnan(exponent);
#line 570 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 570 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 570 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 570 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_2 = true;
#line 570 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 570 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (csharp2cuda_temp_2)
#line 570 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        float csharp2cuda_temp_3;
#line 571 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        if (((value) == (0.0f)))
#line 571 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        {
#line 571 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Infinity_0c0230002435da99();
#line 571 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        }
#line 571 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        else
#line 571 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        {
#line 571 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_QuietNaN_ebde4f02a54b6380();
#line 571 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        }
#line 571 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        return csharp2cuda_temp_3;
#line 570 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 572 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float magnitude = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Magnitude_4d8bccd6f856a9f5(value);
    float size = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Magnitude_4d8bccd6f856a9f5(exponent);
    float csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Infinity_0c0230002435da99();
#line 574 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    bool finite = ((size) < (csharp2cuda_temp_4));
#line 576 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    bool csharp2cuda_temp_5;
#line 576 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (finite)
#line 576 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 576 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_5 = ((size) >= (16777216.0f));
#line 576 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 576 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 576 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 576 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_5 = false;
#line 576 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 576 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    bool whole = csharp2cuda_temp_5;
    bool csharp2cuda_temp_6;
#line 577 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((value) < (0.0f)))
#line 577 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 577 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_6 = (!(whole));
#line 577 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 577 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 577 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 577 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_6 = false;
#line 577 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 577 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (csharp2cuda_temp_6)
#line 577 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_QuietNaN_ebde4f02a54b6380();
#line 577 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 579 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((magnitude) == (0.0f)))
#line 579 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        float csharp2cuda_temp_7;
#line 580 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        if (((exponent) > (0.0f)))
#line 580 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        {
#line 580 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            csharp2cuda_temp_7 = 0.0f;
#line 580 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        }
#line 580 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        else
#line 580 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        {
#line 580 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            csharp2cuda_temp_7 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Infinity_0c0230002435da99();
#line 580 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        }
#line 580 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        return csharp2cuda_temp_7;
#line 579 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 581 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_8 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Infinity_0c0230002435da99();
#line 581 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if ((!(((magnitude) < (csharp2cuda_temp_8)))))
#line 581 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        float csharp2cuda_temp_9;
#line 582 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        if (((exponent) > (0.0f)))
#line 582 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        {
#line 582 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            csharp2cuda_temp_9 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Infinity_0c0230002435da99();
#line 582 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        }
#line 582 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        else
#line 582 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        {
#line 582 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            csharp2cuda_temp_9 = 0.0f;
#line 582 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        }
#line 582 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        return csharp2cuda_temp_9;
#line 581 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 584 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float logarithmLow;
    float* csharp2cuda_temp_10 = &(logarithmLow);
#line 585 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float logarithm = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_LogarithmForPower_7ca0ccfc0c48d9e4(magnitude, csharp2cuda_temp_10);
    float product = __fmul_rn(exponent, logarithm);
    float result;
    float csharp2cuda_temp_11 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Magnitude_4d8bccd6f856a9f5(product);
#line 588 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if ((!(((csharp2cuda_temp_11) < (150.0f)))))
    {
#line 591 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        float* csharp2cuda_temp_12 = &(result);
#line 591 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        float csharp2cuda_temp_13;
#line 591 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        if (((product) > (0.0f)))
#line 591 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        {
#line 591 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            csharp2cuda_temp_13 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Infinity_0c0230002435da99();
#line 591 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        }
#line 591 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        else
#line 591 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        {
#line 591 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            float csharp2cuda_temp_14;
#line 591 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            if (((product) < (0.0f)))
#line 591 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            {
#line 591 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
                csharp2cuda_temp_14 = 0.0f;
#line 591 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            }
#line 591 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            else
#line 591 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            {
#line 591 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
                csharp2cuda_temp_14 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_QuietNaN_ebde4f02a54b6380();
#line 591 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            }
#line 591 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            csharp2cuda_temp_13 = csharp2cuda_temp_14;
#line 591 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        }
#line 591 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
#line 589 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 588 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 594 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        float csharp2cuda_temp_15;
#line 595 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        if (finite)
#line 595 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        {
#line 595 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            float csharp2cuda_temp_16 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ProductError_b8340024fdd5079a(exponent, logarithm, product);
#line 595 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            csharp2cuda_temp_15 = __fadd_rn(csharp2cuda_temp_16, __fmul_rn(exponent, logarithmLow));
#line 595 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        }
#line 595 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        else
#line 595 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        {
#line 595 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            csharp2cuda_temp_15 = 0.0f;
#line 595 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        }
#line 595 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        float productLow = csharp2cuda_temp_15;
        float eLow;
        int scale;
        float* csharp2cuda_temp_17 = &(eLow);
#line 598 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        int* csharp2cuda_temp_18 = &(scale);
#line 598 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        float e = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ExponentialParts_2a99743cac23140a(product, productLow, csharp2cuda_temp_17, csharp2cuda_temp_18);
        float* csharp2cuda_temp_19 = &(result);
#line 599 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        float csharp2cuda_temp_20 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Scale_2706a162264c46f1(__fadd_rn(e, eLow), scale);
#line 599 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        (*(csharp2cuda_temp_19) = csharp2cuda_temp_20);
#line 594 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 602 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return result;
#line 564 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 87 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ProductError_b8340024fdd5079a(float a, float b, float product)
#line 88 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    int csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ToBits_d44b5aaac11eda54(a);
#line 89 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float aHigh = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_FromBits_01761850b1be2be9(csharp2cuda_i32_and(csharp2cuda_temp_0, -4096));
    int csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ToBits_d44b5aaac11eda54(b);
#line 90 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float bHigh = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_FromBits_01761850b1be2be9(csharp2cuda_i32_and(csharp2cuda_temp_1, -4096));
    float aLow = __fsub_rn(a, aHigh);
    float bLow = __fsub_rn(b, bHigh);
    return __fadd_rn(__fadd_rn(__fadd_rn(__fsub_rn(__fmul_rn(aHigh, bHigh), product), __fmul_rn(aHigh, bLow)), __fmul_rn(aLow, bHigh)), __fmul_rn(aLow, bLow));
#line 88 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 62 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_QuietNaN_ebde4f02a54b6380()
#line 62 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
#line 62 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_FromBits_01761850b1be2be9(2143289344);
#line 62 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 440 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ReduceByQuarterTurns_b6201be8c1e18776(float magnitude, float* low, int* quadrant)
#line 441 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    if (((magnitude) < (0.75f)))
    {
        int* csharp2cuda_temp_0 = quadrant;
#line 444 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        (*(csharp2cuda_temp_0) = 0);
        float* csharp2cuda_temp_1 = low;
#line 445 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        (*(csharp2cuda_temp_1) = 0.0f);
        return magnitude;
#line 443 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 448 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int bits = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ToBits_d44b5aaac11eda54(magnitude);
    unsigned long long significand = ((unsigned long long)(csharp2cuda_i32_or(csharp2cuda_i32_and(bits, 8388607), 8388608)));
#line 451 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int exponent = csharp2cuda_i32_sub(csharp2cuda_i32_shr(bits, 23), 150);
    unsigned long long turns = ((((csharp2cuda_u64_shl(((significand) * (2734261102ull)), csharp2cuda_i32_add(exponent, 30))) + (csharp2cuda_u64_shr(((significand) * (1313084713ull)), csharp2cuda_i32_sub(2, exponent))))) + (csharp2cuda_u64_shr(((significand) * (4230436817ull)), csharp2cuda_i32_sub(34, exponent))));
#line 455 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    unsigned long long nearest = csharp2cuda_u64_shr(((turns) + (2305843009213693952ull)), 62);
    long long fraction = csharp2cuda_i64_from_bits(((turns) - (csharp2cuda_u64_shl(nearest, 62))));
    float high = ((float)(fraction));
    float rest = ((float)(csharp2cuda_i64_sub(fraction, csharp2cuda_f64_to_i64(high))));
    float* csharp2cuda_temp_2 = &(high);
#line 459 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 459 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    (*(csharp2cuda_temp_2) = __fmul_rn(csharp2cuda_temp_3, 2.1684043E-19f));
    float* csharp2cuda_temp_4 = &(rest);
#line 460 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 460 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    (*(csharp2cuda_temp_4) = __fmul_rn(csharp2cuda_temp_5, 2.1684043E-19f));
    float product = __fmul_rn(high, 1.5707964f);
    float csharp2cuda_temp_6 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ProductError_b8340024fdd5079a(high, 1.5707964f, product);
#line 462 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float error = __fadd_rn(csharp2cuda_temp_6, __fadd_rn(__fmul_rn(high, -4.371139E-08f), __fmul_rn(rest, 1.5707964f)));
    int* csharp2cuda_temp_7 = quadrant;
#line 463 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    (*(csharp2cuda_temp_7) = csharp2cuda_i32_from_bits(nearest));
    float* csharp2cuda_temp_8 = low;
#line 464 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(product, error, csharp2cuda_temp_8);
#line 441 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 105 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Reduce_73d3a9c4688253c7(float x, float xLow, float* low, int* exponent)
#line 106 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    float count = __fsub_rn(__fadd_rn(__fmul_rn(x, 1.442695f), 12582912.0f), 12582912.0f);
    int* csharp2cuda_temp_0 = exponent;
#line 108 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    (*(csharp2cuda_temp_0) = csharp2cuda_f64_to_i32(count));
    float error;
    float* csharp2cuda_temp_1 = &(error);
#line 110 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float r = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(__fsub_rn(x, __fmul_rn(count, 0.69311523f)), __fsub_rn(xLow, __fmul_rn(count, 3.1946183E-05f)), csharp2cuda_temp_1);
    float tail = __fadd_rn(0.16666667f, __fmul_rn(r, __fadd_rn(0.041666668f, __fmul_rn(r, __fadd_rn(0.008333334f, __fmul_rn(r, __fadd_rn(0.0013888889f, __fmul_rn(r, __fadd_rn(0.0001984127f, __fmul_rn(r, 2.4801588E-05f))))))))));
    float* csharp2cuda_temp_2 = low;
#line 112 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    (*(csharp2cuda_temp_2) = __fadd_rn(__fmul_rn(__fmul_rn(r, r), __fadd_rn(0.5f, __fmul_rn(r, tail))), __fadd_rn(error, __fmul_rn(error, r))));
    return r;
#line 106 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 69 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Scale_2706a162264c46f1(float value, int exponent)
#line 70 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    int first = csharp2cuda_i32_div(exponent, 2);
    int* csharp2cuda_temp_0 = &(first);
#line 72 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int csharp2cuda_temp_1;
#line 72 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((first) > (100)))
#line 72 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 72 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = 100;
#line 72 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 72 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 72 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 72 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        int csharp2cuda_temp_2;
#line 72 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        if (((first) < (csharp2cuda_i32_neg(100))))
#line 72 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        {
#line 72 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            csharp2cuda_temp_2 = csharp2cuda_i32_neg(100);
#line 72 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        }
#line 72 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        else
#line 72 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        {
#line 72 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            csharp2cuda_temp_2 = first;
#line 72 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        }
#line 72 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = csharp2cuda_temp_2;
#line 72 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 72 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
    int rest = csharp2cuda_i32_sub(exponent, first);
    int csharp2cuda_temp_3;
#line 74 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((rest) > (100)))
#line 74 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 74 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_3 = 100;
#line 74 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 74 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 74 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 74 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        int csharp2cuda_temp_4;
#line 74 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        if (((rest) < (csharp2cuda_i32_neg(100))))
#line 74 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        {
#line 74 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            csharp2cuda_temp_4 = csharp2cuda_i32_neg(100);
#line 74 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        }
#line 74 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        else
#line 74 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        {
#line 74 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
            csharp2cuda_temp_4 = rest;
#line 74 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        }
#line 74 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_3 = csharp2cuda_temp_4;
#line 74 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 74 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int second = csharp2cuda_temp_3;
    float csharp2cuda_temp_5 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(first);
#line 75 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_6 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(second);
#line 75 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_7 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_PowerOfTwo_1a9c670b849f775f(csharp2cuda_i32_sub(rest, second));
#line 75 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return __fmul_rn(__fmul_rn(__fmul_rn(value, csharp2cuda_temp_5), csharp2cuda_temp_6), csharp2cuda_temp_7);
#line 70 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 60 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Signed_38be98a354b0a135(float value, float signSource)
#line 60 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
#line 60 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ToBits_d44b5aaac11eda54(value);
#line 60 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ToBits_d44b5aaac11eda54(signSource);
#line 60 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_FromBits_01761850b1be2be9(csharp2cuda_i32_or(csharp2cuda_temp_0, csharp2cuda_i32_and(csharp2cuda_temp_1, (-2147483647 - 1))));
#line 60 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 468 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_SineKernel_35dff79457cbed6d(float r, float low, float square, float* resultLow)
#line 469 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    float series = __fadd_rn(-0.16666667f, __fmul_rn(square, __fadd_rn(0.008333334f, __fmul_rn(square, __fadd_rn(-0.0001984127f, __fmul_rn(square, __fadd_rn(2.7557319E-06f, __fmul_rn(square, -2.5052108E-08f))))))));
    float correction = __fadd_rn(__fmul_rn(__fmul_rn(r, square), series), __fsub_rn(low, __fmul_rn(__fmul_rn(0.5f, square), low)));
    float* csharp2cuda_temp_0 = resultLow;
#line 472 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(r, correction, csharp2cuda_temp_0);
#line 469 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 485 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_SineOrCosine_037f943e3f9ccaa2(float value, int turn)
#line 486 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    float magnitude = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Magnitude_4d8bccd6f856a9f5(value);
    if ((!(((magnitude) <= (16777216.0f)))))
#line 488 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_QuietNaN_ebde4f02a54b6380();
#line 488 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 490 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float low;
    int quadrant;
    float* csharp2cuda_temp_0 = &(low);
#line 492 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int* csharp2cuda_temp_1 = &(quadrant);
#line 492 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float r = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ReduceByQuarterTurns_b6201be8c1e18776(magnitude, csharp2cuda_temp_0, csharp2cuda_temp_1);
    int* csharp2cuda_temp_2 = &(quadrant);
#line 493 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 493 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, turn));
    float square = __fmul_rn(r, r);
    float squareError = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ProductError_b8340024fdd5079a(r, r, square);
    float result;
    float resultLow;
    if (((csharp2cuda_i32_and(quadrant, 1)) != (0)))
#line 498 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        float* csharp2cuda_temp_4 = &(result);
#line 499 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        float* csharp2cuda_temp_5 = &(resultLow);
#line 499 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        float csharp2cuda_temp_6 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_CosineKernel_557a4c1982e83b1b(r, low, square, squareError, csharp2cuda_temp_5);
#line 499 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        (*(csharp2cuda_temp_4) = csharp2cuda_temp_6);
#line 498 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 498 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 498 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 501 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        float* csharp2cuda_temp_7 = &(result);
#line 501 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        float* csharp2cuda_temp_8 = &(resultLow);
#line 501 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        float csharp2cuda_temp_9 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_SineKernel_35dff79457cbed6d(r, low, square, csharp2cuda_temp_8);
#line 501 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_9);
#line 498 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 502 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float rounded = __fadd_rn(result, resultLow);
    if (((csharp2cuda_i32_and(quadrant, 2)) != (0)))
#line 503 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        float* csharp2cuda_temp_10 = &(rounded);
#line 504 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        (*(csharp2cuda_temp_10) = (-(rounded)));
#line 503 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 505 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    bool csharp2cuda_temp_11;
#line 505 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((turn) == (0)))
#line 505 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 505 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        int csharp2cuda_temp_12 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ToBits_d44b5aaac11eda54(value);
#line 505 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_11 = ((csharp2cuda_temp_12) < (0));
#line 505 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 505 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 505 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 505 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_11 = false;
#line 505 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 505 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_13;
#line 505 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (csharp2cuda_temp_11)
#line 505 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 505 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_13 = (-(rounded));
#line 505 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 505 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 505 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 505 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_13 = rounded;
#line 505 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 505 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return csharp2cuda_temp_13;
#line 486 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 508 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sine_78bc8724e7c2d3b8(float value)
#line 508 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
#line 508 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_0;
#line 508 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((value) == (0.0f)))
#line 508 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 508 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_0 = value;
#line 508 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 508 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 508 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 508 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_SineOrCosine_037f943e3f9ccaa2(value, 0);
#line 508 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 508 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return csharp2cuda_temp_0;
#line 508 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 416 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Softplus_6ef2a61b6ea961c5(float value)
#line 417 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    if (isnan(value))
#line 418 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return value;
#line 418 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 420 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float magnitude = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Magnitude_4d8bccd6f856a9f5(value);
    float* csharp2cuda_temp_0 = &(magnitude);
#line 421 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_1;
#line 421 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((magnitude) < (110.0f)))
#line 421 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 421 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = magnitude;
#line 421 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 421 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 421 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 421 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_1 = 110.0f;
#line 421 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 421 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
    float eLow;
    int exponent;
    float* csharp2cuda_temp_2 = &(eLow);
#line 424 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int* csharp2cuda_temp_3 = &(exponent);
#line 424 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float e = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ExponentialParts_2a99743cac23140a((-(magnitude)), 0.0f, csharp2cuda_temp_2, csharp2cuda_temp_3);
    float z = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Scale_2706a162264c46f1(e, exponent);
    float zLow = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Scale_2706a162264c46f1(eLow, exponent);
    float error;
    float* csharp2cuda_temp_4 = &(error);
#line 428 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float total = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(1.0f, z, csharp2cuda_temp_4);
    float low;
    float* csharp2cuda_temp_5 = &(low);
#line 430 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float high = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Logarithm_9a7c8520b5e957dc(total, __fadd_rn(error, zLow), 1.0f, 0.0f, csharp2cuda_temp_5);
#line 432 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_6;
#line 432 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((z) < (2.9802322E-08f)))
#line 432 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 432 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_6 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Scale_2706a162264c46f1(__fadd_rn(e, eLow), exponent);
#line 432 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 432 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 432 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 432 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_6 = high;
#line 432 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 432 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float tail = csharp2cuda_temp_6;
    float csharp2cuda_temp_7;
#line 433 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((z) < (2.9802322E-08f)))
#line 433 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 433 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_7 = 0.0f;
#line 433 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 433 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 433 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 433 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_7 = low;
#line 433 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 433 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float tailLow = csharp2cuda_temp_7;
    float sumError;
    float csharp2cuda_temp_8;
#line 435 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((value) > (0.0f)))
#line 435 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 435 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_8 = value;
#line 435 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 435 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 435 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 435 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_8 = 0.0f;
#line 435 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 435 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float* csharp2cuda_temp_9 = &(sumError);
#line 435 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float sum = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(csharp2cuda_temp_8, tail, csharp2cuda_temp_9);
    float csharp2cuda_temp_10 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Infinity_0c0230002435da99();
#line 436 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_11;
#line 436 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((value) < (csharp2cuda_temp_10)))
#line 436 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 436 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_11 = __fadd_rn(sum, __fadd_rn(sumError, tailLow));
#line 436 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 436 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 436 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 436 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_11 = value;
#line 436 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 436 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return csharp2cuda_temp_11;
#line 417 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 78 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sum_987abe19fac8d108(float a, float b, float* error)
#line 79 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    float sum = __fadd_rn(a, b);
    float added = __fsub_rn(sum, a);
    float* csharp2cuda_temp_0 = error;
#line 82 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    (*(csharp2cuda_temp_0) = __fadd_rn(__fsub_rn(a, __fsub_rn(sum, added)), __fsub_rn(b, added)));
    return sum;
#line 79 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 512 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Tangent_b85c82927a41bb82(float value)
#line 513 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
    if (((value) == (0.0f)))
#line 514 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return value;
#line 514 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 516 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float magnitude = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Magnitude_4d8bccd6f856a9f5(value);
    if ((!(((magnitude) <= (16777216.0f)))))
#line 517 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_QuietNaN_ebde4f02a54b6380();
#line 517 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 519 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float low;
    int quadrant;
    float* csharp2cuda_temp_0 = &(low);
#line 521 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int* csharp2cuda_temp_1 = &(quadrant);
#line 521 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float r = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ReduceByQuarterTurns_b6201be8c1e18776(magnitude, csharp2cuda_temp_0, csharp2cuda_temp_1);
    float square = __fmul_rn(r, r);
    float squareError = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ProductError_b8340024fdd5079a(r, r, square);
    float sineLow;
    float* csharp2cuda_temp_2 = &(sineLow);
#line 525 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float sine = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_SineKernel_35dff79457cbed6d(r, low, square, csharp2cuda_temp_2);
    float cosineLow;
    float* csharp2cuda_temp_3 = &(cosineLow);
#line 527 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float cosine = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_CosineKernel_557a4c1982e83b1b(r, low, square, squareError, csharp2cuda_temp_3);
    bool odd = ((csharp2cuda_i32_and(quadrant, 1)) != (0));
    float qLow;
    float csharp2cuda_temp_4;
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (odd)
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_4 = cosine;
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_4 = sine;
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_5;
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (odd)
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_5 = cosineLow;
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_5 = sineLow;
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_6;
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (odd)
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_6 = sine;
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_6 = cosine;
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_7;
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (odd)
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_7 = sineLow;
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_7 = cosineLow;
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float* csharp2cuda_temp_8 = &(qLow);
#line 530 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float q = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Divide_10253b356ad6d310(csharp2cuda_temp_4, csharp2cuda_temp_5, csharp2cuda_temp_6, csharp2cuda_temp_7, csharp2cuda_temp_8);
    float rounded = __fadd_rn(q, qLow);
    if (odd)
#line 532 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
        float* csharp2cuda_temp_9 = &(rounded);
#line 533 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        (*(csharp2cuda_temp_9) = (-(rounded)));
#line 532 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 534 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    int csharp2cuda_temp_10 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ToBits_d44b5aaac11eda54(value);
#line 534 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    float csharp2cuda_temp_11;
#line 534 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    if (((csharp2cuda_temp_10) < (0)))
#line 534 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 534 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_11 = (-(rounded));
#line 534 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 534 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    else
#line 534 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    {
#line 534 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
        csharp2cuda_temp_11 = rounded;
#line 534 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    }
#line 534 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return csharp2cuda_temp_11;
#line 513 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 55 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_ToBits_d44b5aaac11eda54(float value)
#line 55 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
{
#line 55 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
    return __float_as_int(value);
#line 55 "../../Supprocom.MathBlocks/Core/Single/MathBlockSingleElementary.cs"
}

#line 349 "ScalarModule.cs"
__device__ float mathblocks_arc_cosine(float value)
#line 351 "ScalarModule.cs"
{
    bool csharp2cuda_temp_0;
#line 352 "ScalarModule.cs"
    if (!(((value) < ((-(1.0f))))))
#line 352 "ScalarModule.cs"
    {
#line 352 "ScalarModule.cs"
        csharp2cuda_temp_0 = ((value) > (1.0f));
#line 352 "ScalarModule.cs"
    }
#line 352 "ScalarModule.cs"
    else
#line 352 "ScalarModule.cs"
    {
#line 352 "ScalarModule.cs"
        csharp2cuda_temp_0 = true;
#line 352 "ScalarModule.cs"
    }
#line 352 "ScalarModule.cs"
    if (csharp2cuda_temp_0)
#line 352 "ScalarModule.cs"
    {
        return mathblocks_quiet_nan();
#line 352 "ScalarModule.cs"
    }
#line 354 "ScalarModule.cs"
    return mathblocks_arc_tangent_2(mathblocks_square_root(__fmul_rn(__fsub_rn(1.0f, value), __fadd_rn(1.0f, value))), value);
#line 351 "ScalarModule.cs"
}

#line 521 "ScalarModule.cs"
__device__ float mathblocks_arc_sine(float value)
#line 523 "ScalarModule.cs"
{
    bool csharp2cuda_temp_0;
#line 524 "ScalarModule.cs"
    if (!(((value) < ((-(1.0f))))))
#line 524 "ScalarModule.cs"
    {
#line 524 "ScalarModule.cs"
        csharp2cuda_temp_0 = ((value) > (1.0f));
#line 524 "ScalarModule.cs"
    }
#line 524 "ScalarModule.cs"
    else
#line 524 "ScalarModule.cs"
    {
#line 524 "ScalarModule.cs"
        csharp2cuda_temp_0 = true;
#line 524 "ScalarModule.cs"
    }
#line 524 "ScalarModule.cs"
    bool csharp2cuda_temp_1;
#line 524 "ScalarModule.cs"
    if (!(csharp2cuda_temp_0))
#line 524 "ScalarModule.cs"
    {
#line 524 "ScalarModule.cs"
        csharp2cuda_temp_1 = isnan(value);
#line 524 "ScalarModule.cs"
    }
#line 524 "ScalarModule.cs"
    else
#line 524 "ScalarModule.cs"
    {
#line 524 "ScalarModule.cs"
        csharp2cuda_temp_1 = true;
#line 524 "ScalarModule.cs"
    }
#line 524 "ScalarModule.cs"
    if (csharp2cuda_temp_1)
#line 524 "ScalarModule.cs"
    {
        return mathblocks_quiet_nan();
#line 524 "ScalarModule.cs"
    }
#line 526 "ScalarModule.cs"
    return mathblocks_arc_tangent_2(value, mathblocks_square_root(__fmul_rn(__fsub_rn(1.0f, value), __fadd_rn(1.0f, value))));
#line 523 "ScalarModule.cs"
}

#line 299 "ScalarModule.cs"
__device__ float mathblocks_arc_tangent(float value)
#line 301 "ScalarModule.cs"
{
#line 303 "ScalarModule.cs"
    if (((value) == (0.0f)))
#line 303 "ScalarModule.cs"
    {
        return value;
#line 303 "ScalarModule.cs"
    }
#line 305 "ScalarModule.cs"
    float csharp2cuda_temp_0;
#line 305 "ScalarModule.cs"
    if (((value) < (0.0f)))
#line 305 "ScalarModule.cs"
    {
#line 305 "ScalarModule.cs"
        csharp2cuda_temp_0 = (-(1.0f));
#line 305 "ScalarModule.cs"
    }
#line 305 "ScalarModule.cs"
    else
#line 305 "ScalarModule.cs"
    {
#line 305 "ScalarModule.cs"
        csharp2cuda_temp_0 = 1.0f;
#line 305 "ScalarModule.cs"
    }
#line 305 "ScalarModule.cs"
    float sign = csharp2cuda_temp_0;
    float x = fabsf(value);
    float offset = 0.0f;
    if (((x) > (2.4142137f)))
    {
        float* csharp2cuda_temp_1 = &(offset);
#line 310 "ScalarModule.cs"
        float csharp2cuda_temp_2 = __fdiv_rn(3.1415927f, 2.0f);
#line 310 "ScalarModule.cs"
        (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
        float* csharp2cuda_temp_3 = &(x);
#line 311 "ScalarModule.cs"
        float csharp2cuda_temp_4 = __fdiv_rn((-(1.0f)), x);
#line 311 "ScalarModule.cs"
        (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
#line 309 "ScalarModule.cs"
    }
#line 308 "ScalarModule.cs"
    else
#line 308 "ScalarModule.cs"
    {
#line 313 "ScalarModule.cs"
        if (((x) > (0.41421357f)))
        {
            float* csharp2cuda_temp_5 = &(offset);
#line 315 "ScalarModule.cs"
            float csharp2cuda_temp_6 = __fdiv_rn(3.1415927f, 4.0f);
#line 315 "ScalarModule.cs"
            (*(csharp2cuda_temp_5) = csharp2cuda_temp_6);
            float* csharp2cuda_temp_7 = &(x);
#line 316 "ScalarModule.cs"
            float csharp2cuda_temp_8 = __fdiv_rn(__fsub_rn(x, 1.0f), __fadd_rn(x, 1.0f));
#line 316 "ScalarModule.cs"
            (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 314 "ScalarModule.cs"
        }
#line 308 "ScalarModule.cs"
    }
#line 319 "ScalarModule.cs"
    float z = __fmul_rn(x, x);
    float numerator = __fsub_rn(__fmul_rn(__fsub_rn(__fmul_rn(__fsub_rn(__fmul_rn(__fsub_rn(__fmul_rn((-(0.87506086f)), z), 16.157537f), z), 75.00856f), z), 122.886665f), z), 64.85022f);
#line 324 "ScalarModule.cs"
    float denominator = __fadd_rn(__fmul_rn(__fadd_rn(__fmul_rn(__fadd_rn(__fmul_rn(__fadd_rn(__fmul_rn(__fadd_rn(z, 24.858465f), z), 165.02701f), z), 432.88107f), z), 485.3904f), z), 194.55066f);
#line 328 "ScalarModule.cs"
    float csharp2cuda_temp_9 = __fdiv_rn(__fmul_rn(__fmul_rn(x, z), numerator), denominator);
#line 328 "ScalarModule.cs"
    return __fmul_rn(sign, __fadd_rn(__fadd_rn(offset, x), csharp2cuda_temp_9));
#line 301 "ScalarModule.cs"
}

#line 331 "ScalarModule.cs"
__device__ float mathblocks_arc_tangent_2(float y, float x)
#line 333 "ScalarModule.cs"
{
    const float pi = 3.1415927f;
    if (((x) > (0.0f)))
#line 335 "ScalarModule.cs"
    {
        float csharp2cuda_temp_0 = __fdiv_rn(y, x);
#line 336 "ScalarModule.cs"
        return mathblocks_arc_tangent(csharp2cuda_temp_0);
#line 335 "ScalarModule.cs"
    }
#line 337 "ScalarModule.cs"
    if (((x) < (0.0f)))
#line 337 "ScalarModule.cs"
    {
        float csharp2cuda_temp_1;
#line 338 "ScalarModule.cs"
        if ((!(signbit(((double)(y))))))
#line 338 "ScalarModule.cs"
        {
            float csharp2cuda_temp_2 = __fdiv_rn(y, x);
#line 338 "ScalarModule.cs"
            csharp2cuda_temp_1 = __fadd_rn(mathblocks_arc_tangent(csharp2cuda_temp_2), pi);
#line 338 "ScalarModule.cs"
        }
#line 338 "ScalarModule.cs"
        else
#line 338 "ScalarModule.cs"
        {
#line 340 "ScalarModule.cs"
            float csharp2cuda_temp_3 = __fdiv_rn(y, x);
#line 338 "ScalarModule.cs"
            csharp2cuda_temp_1 = __fsub_rn(mathblocks_arc_tangent(csharp2cuda_temp_3), pi);
#line 338 "ScalarModule.cs"
        }
#line 338 "ScalarModule.cs"
        return csharp2cuda_temp_1;
#line 337 "ScalarModule.cs"
    }
#line 341 "ScalarModule.cs"
    if (((y) > (0.0f)))
#line 341 "ScalarModule.cs"
    {
        return __fdiv_rn(pi, 2.0f);
#line 341 "ScalarModule.cs"
    }
#line 343 "ScalarModule.cs"
    if (((y) < (0.0f)))
#line 343 "ScalarModule.cs"
    {
        return __fdiv_rn((-(pi)), 2.0f);
#line 343 "ScalarModule.cs"
    }
#line 346 "ScalarModule.cs"
    float csharp2cuda_temp_4;
#line 346 "ScalarModule.cs"
    if (signbit(((double)(x))))
#line 346 "ScalarModule.cs"
    {
#line 346 "ScalarModule.cs"
        csharp2cuda_temp_4 = copysignf(pi, y);
#line 346 "ScalarModule.cs"
    }
#line 346 "ScalarModule.cs"
    else
#line 346 "ScalarModule.cs"
    {
#line 346 "ScalarModule.cs"
        csharp2cuda_temp_4 = y;
#line 346 "ScalarModule.cs"
    }
#line 346 "ScalarModule.cs"
    return csharp2cuda_temp_4;
#line 333 "ScalarModule.cs"
}

#line 263 "ScalarModule.cs"
__device__ float mathblocks_binary_logarithm(float value)
#line 265 "ScalarModule.cs"
{
    unsigned int bits = ((unsigned int)(__float_as_int(value)));
    int exponent = csharp2cuda_i32_from_bits(((csharp2cuda_u32_shr(bits, 23)) & (255u)));
    unsigned int fraction = ((bits) & (8388607u));
    bool csharp2cuda_temp_0;
#line 269 "ScalarModule.cs"
    if (((exponent) > (0)))
#line 269 "ScalarModule.cs"
    {
#line 269 "ScalarModule.cs"
        csharp2cuda_temp_0 = ((exponent) < (255));
#line 269 "ScalarModule.cs"
    }
#line 269 "ScalarModule.cs"
    else
#line 269 "ScalarModule.cs"
    {
#line 269 "ScalarModule.cs"
        csharp2cuda_temp_0 = false;
#line 269 "ScalarModule.cs"
    }
#line 269 "ScalarModule.cs"
    bool csharp2cuda_temp_1;
#line 269 "ScalarModule.cs"
    if (csharp2cuda_temp_0)
#line 269 "ScalarModule.cs"
    {
#line 269 "ScalarModule.cs"
        csharp2cuda_temp_1 = ((fraction) == (0u));
#line 269 "ScalarModule.cs"
    }
#line 269 "ScalarModule.cs"
    else
#line 269 "ScalarModule.cs"
    {
#line 269 "ScalarModule.cs"
        csharp2cuda_temp_1 = false;
#line 269 "ScalarModule.cs"
    }
#line 269 "ScalarModule.cs"
    if (csharp2cuda_temp_1)
#line 269 "ScalarModule.cs"
    {
        return ((float)(csharp2cuda_i32_sub(exponent, 127)));
#line 269 "ScalarModule.cs"
    }
#line 271 "ScalarModule.cs"
    return __fdiv_rn(mathblocks_natural_logarithm(value), 0.6931472f);
#line 265 "ScalarModule.cs"
}

#line 296 "ScalarModule.cs"
__device__ float mathblocks_cosine(float value)
#line 296 "ScalarModule.cs"
{
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Cosine_c5e35ae3ed59afa2(value);
#line 296 "ScalarModule.cs"
}

#line 278 "ScalarModule.cs"
__device__ float mathblocks_cube_root(float value)
#line 278 "ScalarModule.cs"
{
    return mathblocks_cube_root_steps(value, 3);
#line 278 "ScalarModule.cs"
}

#line 281 "ScalarModule.cs"
__device__ float mathblocks_cube_root_steps(float value, int newton_steps)
#line 283 "ScalarModule.cs"
{
    if (((value) == (0.0f)))
#line 284 "ScalarModule.cs"
    {
        return value;
#line 284 "ScalarModule.cs"
    }
#line 286 "ScalarModule.cs"
    float magnitude = fabsf(value);
    float csharp2cuda_temp_0 = __fdiv_rn(mathblocks_natural_logarithm(magnitude), 3.0f);
#line 287 "ScalarModule.cs"
    float estimate = mathblocks_exponential(csharp2cuda_temp_0);
    {
#line 288 "ScalarModule.cs"
        int iteration = 0;
#line 288 "ScalarModule.cs"
        while (true)
#line 288 "ScalarModule.cs"
        {
#line 288 "ScalarModule.cs"
            if (!(((iteration) < (newton_steps))))
#line 288 "ScalarModule.cs"
                break;
            float* csharp2cuda_temp_2 = &(estimate);
#line 289 "ScalarModule.cs"
            float csharp2cuda_temp_3 = __fdiv_rn(magnitude, __fmul_rn(estimate, estimate));
#line 289 "ScalarModule.cs"
            float csharp2cuda_temp_4 = __fdiv_rn(__fadd_rn(__fmul_rn(2.0f, estimate), csharp2cuda_temp_3), 3.0f);
#line 289 "ScalarModule.cs"
            (*(csharp2cuda_temp_2) = csharp2cuda_temp_4);
#line 288 "ScalarModule.cs"
            int* csharp2cuda_temp_1 = &(iteration);
#line 288 "ScalarModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 288 "ScalarModule.cs"
        }
#line 288 "ScalarModule.cs"
    }
#line 290 "ScalarModule.cs"
    return copysignf(estimate, value);
#line 283 "ScalarModule.cs"
}

#line 359 "ScalarModule.cs"
__device__ float mathblocks_error_function(float value)
#line 361 "ScalarModule.cs"
{
#line 363 "ScalarModule.cs"
    if (((value) == (0.0f)))
#line 363 "ScalarModule.cs"
    {
        return value;
#line 363 "ScalarModule.cs"
    }
#line 365 "ScalarModule.cs"
    float magnitude = fabsf(value);
    float t = __fdiv_rn(1.0f, __fadd_rn(1.0f, __fmul_rn(0.5f, magnitude)));
    float tau = __fmul_rn(t, mathblocks_exponential(__fadd_rn(__fsub_rn(__fmul_rn((-(magnitude)), magnitude), 1.2655122f), __fmul_rn(t, __fadd_rn(1.0000237f, __fmul_rn(t, __fadd_rn(0.37409195f, __fmul_rn(t, __fadd_rn(0.09678418f, __fmul_rn(t, __fadd_rn((-(0.18628806f)), __fmul_rn(t, __fadd_rn(0.27886808f, __fmul_rn(t, __fadd_rn((-(1.135204f)), __fmul_rn(t, __fadd_rn(1.4885159f, __fmul_rn(t, __fadd_rn((-(0.82215226f)), __fmul_rn(t, 0.17087276f))))))))))))))))))));
#line 377 "ScalarModule.cs"
    return copysignf(__fsub_rn(1.0f, tau), value);
#line 361 "ScalarModule.cs"
}

#line 147 "ScalarModule.cs"
__device__ float mathblocks_exponential(float value)
#line 149 "ScalarModule.cs"
{
    if (((value) > (88.72284f)))
#line 150 "ScalarModule.cs"
    {
        return mathblocks_positive_infinity();
#line 150 "ScalarModule.cs"
    }
#line 152 "ScalarModule.cs"
    if (((value) < ((-(103.972084f)))))
#line 152 "ScalarModule.cs"
    {
        return 0.0f;
#line 152 "ScalarModule.cs"
    }
#line 155 "ScalarModule.cs"
    float exponent_value = floorf(__fadd_rn(__fmul_rn(1.442695f, value), 0.5f));
    int exponent = csharp2cuda_f64_to_i32(exponent_value);
    float reduced = __fsub_rn(value, __fmul_rn(exponent_value, 0.6933594f));
    float* csharp2cuda_temp_0 = &(reduced);
#line 158 "ScalarModule.cs"
    float csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 158 "ScalarModule.cs"
    (*(csharp2cuda_temp_0) = __fsub_rn(csharp2cuda_temp_1, __fmul_rn(exponent_value, (-(0.00021219444f)))));
    float square = __fmul_rn(reduced, reduced);
    float numerator = __fmul_rn(reduced, __fadd_rn(__fmul_rn(__fadd_rn(__fmul_rn(0.0001261772f, square), 0.03029944f), square), 1.0f));
#line 162 "ScalarModule.cs"
    float denominator = __fadd_rn(__fmul_rn(__fadd_rn(__fmul_rn(__fadd_rn(__fmul_rn(3.001985E-06f, square), 0.0025244835f), square), 0.22726555f), square), 2.0f);
#line 165 "ScalarModule.cs"
    float csharp2cuda_temp_2 = __fdiv_rn(__fmul_rn(2.0f, numerator), __fsub_rn(denominator, numerator));
#line 165 "ScalarModule.cs"
    float result = __fadd_rn(1.0f, csharp2cuda_temp_2);
#line 169 "ScalarModule.cs"
    unsigned int bits = ((unsigned int)(__float_as_int(result)));
    if (((((unsigned int)(csharp2cuda_i32_sub(csharp2cuda_i32_add(csharp2cuda_i32_from_bits(((csharp2cuda_u32_shr(bits, 23)) & (255u))), exponent), 1)))) < (254u)))
#line 170 "ScalarModule.cs"
    {
        return __int_as_float(csharp2cuda_i32_from_bits(((bits) + (csharp2cuda_u32_shl(((unsigned int)(exponent)), 23)))));
#line 170 "ScalarModule.cs"
    }
#line 172 "ScalarModule.cs"
    return mathblocks_scale_binary(result, exponent);
#line 149 "ScalarModule.cs"
}

#line 176 "ScalarModule.cs"
__device__ int mathblocks_leading_zeros(unsigned int value)
#line 178 "ScalarModule.cs"
{
    if (((value) == (0u)))
#line 179 "ScalarModule.cs"
    {
        return 32;
#line 179 "ScalarModule.cs"
    }
#line 181 "ScalarModule.cs"
    int count = 0;
    if (((csharp2cuda_u32_shr(value, 16)) == (0u)))
    {
        int* csharp2cuda_temp_0 = &(count);
#line 184 "ScalarModule.cs"
        int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 184 "ScalarModule.cs"
        (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, 16));
        unsigned int* csharp2cuda_temp_2 = &(value);
#line 185 "ScalarModule.cs"
        (*(csharp2cuda_temp_2) = csharp2cuda_u32_shl(value, 16));
#line 183 "ScalarModule.cs"
    }
#line 188 "ScalarModule.cs"
    if (((csharp2cuda_u32_shr(value, 24)) == (0u)))
    {
        int* csharp2cuda_temp_3 = &(count);
#line 190 "ScalarModule.cs"
        int csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 190 "ScalarModule.cs"
        (*(csharp2cuda_temp_3) = csharp2cuda_i32_add(csharp2cuda_temp_4, 8));
        unsigned int* csharp2cuda_temp_5 = &(value);
#line 191 "ScalarModule.cs"
        (*(csharp2cuda_temp_5) = csharp2cuda_u32_shl(value, 8));
#line 189 "ScalarModule.cs"
    }
#line 194 "ScalarModule.cs"
    if (((csharp2cuda_u32_shr(value, 28)) == (0u)))
    {
        int* csharp2cuda_temp_6 = &(count);
#line 196 "ScalarModule.cs"
        int csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 196 "ScalarModule.cs"
        (*(csharp2cuda_temp_6) = csharp2cuda_i32_add(csharp2cuda_temp_7, 4));
        unsigned int* csharp2cuda_temp_8 = &(value);
#line 197 "ScalarModule.cs"
        (*(csharp2cuda_temp_8) = csharp2cuda_u32_shl(value, 4));
#line 195 "ScalarModule.cs"
    }
#line 200 "ScalarModule.cs"
    if (((csharp2cuda_u32_shr(value, 30)) == (0u)))
    {
        int* csharp2cuda_temp_9 = &(count);
#line 202 "ScalarModule.cs"
        int csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
#line 202 "ScalarModule.cs"
        (*(csharp2cuda_temp_9) = csharp2cuda_i32_add(csharp2cuda_temp_10, 2));
        unsigned int* csharp2cuda_temp_11 = &(value);
#line 203 "ScalarModule.cs"
        (*(csharp2cuda_temp_11) = csharp2cuda_u32_shl(value, 2));
#line 201 "ScalarModule.cs"
    }
#line 206 "ScalarModule.cs"
    if (((csharp2cuda_u32_shr(value, 31)) == (0u)))
#line 206 "ScalarModule.cs"
    {
        int* csharp2cuda_temp_12 = &(count);
#line 207 "ScalarModule.cs"
        int csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
#line 207 "ScalarModule.cs"
        (*(csharp2cuda_temp_12) = csharp2cuda_i32_add(csharp2cuda_temp_13, 1));
#line 206 "ScalarModule.cs"
    }
#line 208 "ScalarModule.cs"
    return count;
#line 178 "ScalarModule.cs"
}

#line 260 "ScalarModule.cs"
__device__ float mathblocks_log_one_plus(float value)
#line 260 "ScalarModule.cs"
{
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_LogOnePlus_2acd741090c1605f(value);
#line 260 "ScalarModule.cs"
}

#line 108 "ScalarModule.cs"
__device__ float mathblocks_modulo(float value, float modulus)
#line 110 "ScalarModule.cs"
{
    unsigned int valueBits = ((unsigned int)(__float_as_int(value)));
    unsigned int modulusBits = ((unsigned int)(__float_as_int(modulus)));
    unsigned int sign = ((valueBits) & (2147483648u));
    unsigned int magnitude = ((valueBits) & (2147483647u));
    unsigned int divisor = ((modulusBits) & (2147483647u));
    bool csharp2cuda_temp_0;
#line 116 "ScalarModule.cs"
    if (!(((divisor) == (0u))))
#line 116 "ScalarModule.cs"
    {
#line 116 "ScalarModule.cs"
        csharp2cuda_temp_0 = ((magnitude) >= (2139095040u));
#line 116 "ScalarModule.cs"
    }
#line 116 "ScalarModule.cs"
    else
#line 116 "ScalarModule.cs"
    {
#line 116 "ScalarModule.cs"
        csharp2cuda_temp_0 = true;
#line 116 "ScalarModule.cs"
    }
#line 116 "ScalarModule.cs"
    bool csharp2cuda_temp_1;
#line 116 "ScalarModule.cs"
    if (!(csharp2cuda_temp_0))
#line 116 "ScalarModule.cs"
    {
#line 116 "ScalarModule.cs"
        csharp2cuda_temp_1 = ((divisor) > (2139095040u));
#line 116 "ScalarModule.cs"
    }
#line 116 "ScalarModule.cs"
    else
#line 116 "ScalarModule.cs"
    {
#line 116 "ScalarModule.cs"
        csharp2cuda_temp_1 = true;
#line 116 "ScalarModule.cs"
    }
#line 116 "ScalarModule.cs"
    if (csharp2cuda_temp_1)
#line 116 "ScalarModule.cs"
    {
        return mathblocks_quiet_nan();
#line 116 "ScalarModule.cs"
    }
#line 118 "ScalarModule.cs"
    if (((magnitude) < (divisor)))
#line 118 "ScalarModule.cs"
    {
        return value;
#line 118 "ScalarModule.cs"
    }
#line 121 "ScalarModule.cs"
    int valueExponent = csharp2cuda_i32_from_bits(csharp2cuda_u32_shr(magnitude, 23));
    int modulusExponent = csharp2cuda_i32_from_bits(csharp2cuda_u32_shr(divisor, 23));
    unsigned long long remainder = ((unsigned long long)(((magnitude) & (8388607u))));
    unsigned long long step = ((unsigned long long)(((divisor) & (8388607u))));
    if (((valueExponent) == (0)))
#line 125 "ScalarModule.cs"
    {
        int* csharp2cuda_temp_2 = &(valueExponent);
#line 126 "ScalarModule.cs"
        (*(csharp2cuda_temp_2) = 1);
#line 125 "ScalarModule.cs"
    }
#line 125 "ScalarModule.cs"
    else
#line 125 "ScalarModule.cs"
    {
#line 128 "ScalarModule.cs"
        unsigned long long* csharp2cuda_temp_3 = &(remainder);
#line 128 "ScalarModule.cs"
        unsigned long long csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 128 "ScalarModule.cs"
        (*(csharp2cuda_temp_3) = ((csharp2cuda_temp_4) | (((unsigned long long)(8388608u)))));
#line 125 "ScalarModule.cs"
    }
#line 129 "ScalarModule.cs"
    if (((modulusExponent) == (0)))
#line 129 "ScalarModule.cs"
    {
        int* csharp2cuda_temp_5 = &(modulusExponent);
#line 130 "ScalarModule.cs"
        (*(csharp2cuda_temp_5) = 1);
#line 129 "ScalarModule.cs"
    }
#line 129 "ScalarModule.cs"
    else
#line 129 "ScalarModule.cs"
    {
#line 132 "ScalarModule.cs"
        unsigned long long* csharp2cuda_temp_6 = &(step);
#line 132 "ScalarModule.cs"
        unsigned long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 132 "ScalarModule.cs"
        (*(csharp2cuda_temp_6) = ((csharp2cuda_temp_7) | (((unsigned long long)(8388608u)))));
#line 129 "ScalarModule.cs"
    }
#line 134 "ScalarModule.cs"
    int shift = csharp2cuda_i32_sub(valueExponent, modulusExponent);
    unsigned long long* csharp2cuda_temp_8 = &(remainder);
#line 135 "ScalarModule.cs"
    unsigned long long csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
#line 135 "ScalarModule.cs"
    (*(csharp2cuda_temp_8) = csharp2cuda_u64_rem(csharp2cuda_temp_9, step));
    while (true)
#line 136 "ScalarModule.cs"
    {
#line 136 "ScalarModule.cs"
        if (!(((shift) > (0))))
#line 136 "ScalarModule.cs"
            break;
        {
            int csharp2cuda_temp_10;
#line 138 "ScalarModule.cs"
            if (((shift) < (40)))
#line 138 "ScalarModule.cs"
            {
#line 138 "ScalarModule.cs"
                csharp2cuda_temp_10 = shift;
#line 138 "ScalarModule.cs"
            }
#line 138 "ScalarModule.cs"
            else
#line 138 "ScalarModule.cs"
            {
#line 138 "ScalarModule.cs"
                csharp2cuda_temp_10 = 40;
#line 138 "ScalarModule.cs"
            }
#line 138 "ScalarModule.cs"
            int count = csharp2cuda_temp_10;
            unsigned long long* csharp2cuda_temp_11 = &(remainder);
#line 139 "ScalarModule.cs"
            unsigned long long csharp2cuda_temp_12 = csharp2cuda_u64_rem(csharp2cuda_u64_shl(remainder, count), step);
#line 139 "ScalarModule.cs"
            (*(csharp2cuda_temp_11) = csharp2cuda_temp_12);
            int* csharp2cuda_temp_13 = &(shift);
#line 140 "ScalarModule.cs"
            int csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
#line 140 "ScalarModule.cs"
            (*(csharp2cuda_temp_13) = csharp2cuda_i32_sub(csharp2cuda_temp_14, count));
#line 137 "ScalarModule.cs"
        }
#line 136 "ScalarModule.cs"
    }
#line 143 "ScalarModule.cs"
    float scaled = mathblocks_scale_binary(((float)(remainder)), csharp2cuda_i32_sub(modulusExponent, 150));
    return __int_as_float(csharp2cuda_i32_from_bits(((((unsigned int)(__float_as_int(scaled)))) | (sign))));
#line 110 "ScalarModule.cs"
}

#line 211 "ScalarModule.cs"
__device__ float mathblocks_natural_logarithm(float value)
#line 213 "ScalarModule.cs"
{
    if (((value) == (0.0f)))
#line 214 "ScalarModule.cs"
    {
        return (-(mathblocks_positive_infinity()));
#line 214 "ScalarModule.cs"
    }
#line 216 "ScalarModule.cs"
    bool csharp2cuda_temp_0;
#line 216 "ScalarModule.cs"
    if (!(((value) < (0.0f))))
#line 216 "ScalarModule.cs"
    {
#line 216 "ScalarModule.cs"
        csharp2cuda_temp_0 = isnan(value);
#line 216 "ScalarModule.cs"
    }
#line 216 "ScalarModule.cs"
    else
#line 216 "ScalarModule.cs"
    {
#line 216 "ScalarModule.cs"
        csharp2cuda_temp_0 = true;
#line 216 "ScalarModule.cs"
    }
#line 216 "ScalarModule.cs"
    if (csharp2cuda_temp_0)
#line 216 "ScalarModule.cs"
    {
        return mathblocks_quiet_nan();
#line 216 "ScalarModule.cs"
    }
#line 218 "ScalarModule.cs"
    if (isinf(value))
#line 218 "ScalarModule.cs"
    {
        return mathblocks_positive_infinity();
#line 218 "ScalarModule.cs"
    }
#line 223 "ScalarModule.cs"
    unsigned int bits = ((unsigned int)(__float_as_int(value)));
    int field = csharp2cuda_i32_from_bits(csharp2cuda_u32_shr(bits, 23));
    unsigned int significand = ((bits) & (8388607u));
    if (((field) == (0)))
    {
        int shift = csharp2cuda_i32_sub(mathblocks_leading_zeros(significand), 8);
        unsigned int* csharp2cuda_temp_1 = &(significand);
#line 229 "ScalarModule.cs"
        (*(csharp2cuda_temp_1) = csharp2cuda_u32_shl(significand, shift));
        int* csharp2cuda_temp_2 = &(field);
#line 230 "ScalarModule.cs"
        (*(csharp2cuda_temp_2) = csharp2cuda_i32_sub(1, shift));
#line 227 "ScalarModule.cs"
    }
#line 233 "ScalarModule.cs"
    int exponent = csharp2cuda_i32_sub(field, 126);
    float reduced = __int_as_float(csharp2cuda_i32_from_bits(((1056964608u) | (((significand) & (8388607u))))));
    if (((reduced) < (0.70710677f)))
    {
        int* csharp2cuda_temp_3 = &(exponent);
#line 237 "ScalarModule.cs"
        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_3));
        float* csharp2cuda_temp_4 = &(reduced);
#line 238 "ScalarModule.cs"
        (*(csharp2cuda_temp_4) = __fsub_rn(__fmul_rn(2.0f, reduced), 1.0f));
#line 236 "ScalarModule.cs"
    }
#line 235 "ScalarModule.cs"
    else
#line 241 "ScalarModule.cs"
    {
        float* csharp2cuda_temp_5 = &(reduced);
#line 242 "ScalarModule.cs"
        float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 242 "ScalarModule.cs"
        (*(csharp2cuda_temp_5) = __fsub_rn(csharp2cuda_temp_6, 1.0f));
#line 241 "ScalarModule.cs"
    }
#line 245 "ScalarModule.cs"
    float square = __fmul_rn(reduced, reduced);
    float numerator = __fadd_rn(__fmul_rn(__fadd_rn(__fmul_rn(__fadd_rn(__fmul_rn(__fadd_rn(__fmul_rn(__fadd_rn(__fmul_rn(0.00010187567f, reduced), 0.497495f), reduced), 4.705791f), reduced), 14.498922f), reduced), 17.936869f), reduced), 7.7083874f);
#line 250 "ScalarModule.cs"
    float denominator = __fadd_rn(__fmul_rn(__fadd_rn(__fmul_rn(__fadd_rn(__fmul_rn(__fadd_rn(__fmul_rn(__fadd_rn(reduced, 11.287358f), reduced), 45.227913f), reduced), 82.987526f), reduced), 71.15447f), reduced), 23.125162f);
#line 254 "ScalarModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(__fmul_rn(square, numerator), denominator);
#line 254 "ScalarModule.cs"
    float correction = __fmul_rn(reduced, csharp2cuda_temp_7);
    float* csharp2cuda_temp_8 = &(correction);
#line 255 "ScalarModule.cs"
    float csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
#line 255 "ScalarModule.cs"
    (*(csharp2cuda_temp_8) = __fsub_rn(csharp2cuda_temp_9, __fmul_rn(((float)(exponent)), 0.00021219444f)));
    float* csharp2cuda_temp_10 = &(correction);
#line 256 "ScalarModule.cs"
    float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 256 "ScalarModule.cs"
    (*(csharp2cuda_temp_10) = __fsub_rn(csharp2cuda_temp_11, __fmul_rn(0.5f, square)));
    return __fadd_rn(__fadd_rn(reduced, correction), __fmul_rn(((float)(exponent)), 0.6933594f));
#line 213 "ScalarModule.cs"
}

#line 46 "ScalarModule.cs"
__device__ float mathblocks_positive_infinity()
#line 48 "ScalarModule.cs"
{
    return __int_as_float(2139095040);
#line 48 "ScalarModule.cs"
}

#line 274 "ScalarModule.cs"
__device__ float mathblocks_power(float value, float exponent)
#line 274 "ScalarModule.cs"
{
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Power_053eb89714fe5c46(value, exponent);
#line 274 "ScalarModule.cs"
}

#line 52 "ScalarModule.cs"
__device__ float mathblocks_quiet_nan()
#line 54 "ScalarModule.cs"
{
    return __int_as_float(2143289344);
#line 54 "ScalarModule.cs"
}

#line 450 "ScalarModule.cs"
__device__ void mathblocks_scalar_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 456 "ScalarModule.cs"
{
    if (((threadIdx.x) != (0)))
#line 457 "ScalarModule.cs"
    {
        return;
#line 457 "ScalarModule.cs"
    }
#line 460 "ScalarModule.cs"
    MathBlockSlot* csharp2cuda_temp_0;
#line 460 "ScalarModule.cs"
    if (((input_count) > (0)))
#line 460 "ScalarModule.cs"
    {
#line 460 "ScalarModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
#line 460 "ScalarModule.cs"
    }
#line 460 "ScalarModule.cs"
    else
#line 460 "ScalarModule.cs"
    {
#line 460 "ScalarModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
#line 460 "ScalarModule.cs"
    }
#line 460 "ScalarModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
    MathBlockSlot* csharp2cuda_temp_1;
#line 461 "ScalarModule.cs"
    if (((input_count) > (1)))
#line 461 "ScalarModule.cs"
    {
#line 461 "ScalarModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
#line 461 "ScalarModule.cs"
    }
#line 461 "ScalarModule.cs"
    else
#line 461 "ScalarModule.cs"
    {
#line 461 "ScalarModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
#line 461 "ScalarModule.cs"
    }
#line 461 "ScalarModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
    MathBlockSlot* csharp2cuda_temp_2;
#line 462 "ScalarModule.cs"
    if (((input_count) > (2)))
#line 462 "ScalarModule.cs"
    {
#line 462 "ScalarModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
#line 462 "ScalarModule.cs"
    }
#line 462 "ScalarModule.cs"
    else
#line 462 "ScalarModule.cs"
    {
#line 462 "ScalarModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
#line 462 "ScalarModule.cs"
    }
#line 462 "ScalarModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
#line 464 "ScalarModule.cs"
    float* csharp2cuda_temp_3 = &((output)->scalar_value);
#line 464 "ScalarModule.cs"
    (*(csharp2cuda_temp_3) = 0.0f);
    int* csharp2cuda_temp_4 = &((output)->boolean_value);
#line 465 "ScalarModule.cs"
    (*(csharp2cuda_temp_4) = 0);
    int* csharp2cuda_temp_5 = &((output)->valid);
#line 466 "ScalarModule.cs"
    bool csharp2cuda_temp_6;
#line 466 "ScalarModule.cs"
    if (!(((((void*)(first))) == (((void*)(nullptr))))))
#line 466 "ScalarModule.cs"
    {
#line 466 "ScalarModule.cs"
        csharp2cuda_temp_6 = (first)->valid;
#line 466 "ScalarModule.cs"
    }
#line 466 "ScalarModule.cs"
    else
#line 466 "ScalarModule.cs"
    {
#line 466 "ScalarModule.cs"
        csharp2cuda_temp_6 = true;
#line 466 "ScalarModule.cs"
    }
#line 466 "ScalarModule.cs"
    (*(csharp2cuda_temp_5) = csharp2cuda_temp_6);
    if (((((void*)(second))) != (((void*)(nullptr)))))
#line 467 "ScalarModule.cs"
    {
        int* csharp2cuda_temp_7 = &((output)->valid);
#line 468 "ScalarModule.cs"
        bool csharp2cuda_temp_8 = (output)->valid;
#line 468 "ScalarModule.cs"
        bool csharp2cuda_temp_9;
#line 468 "ScalarModule.cs"
        if (csharp2cuda_temp_8)
#line 468 "ScalarModule.cs"
        {
#line 468 "ScalarModule.cs"
            csharp2cuda_temp_9 = (second)->valid;
#line 468 "ScalarModule.cs"
        }
#line 468 "ScalarModule.cs"
        else
#line 468 "ScalarModule.cs"
        {
#line 468 "ScalarModule.cs"
            csharp2cuda_temp_9 = false;
#line 468 "ScalarModule.cs"
        }
#line 468 "ScalarModule.cs"
        (*(csharp2cuda_temp_7) = csharp2cuda_temp_9);
#line 467 "ScalarModule.cs"
    }
#line 469 "ScalarModule.cs"
    if (((((void*)(third))) != (((void*)(nullptr)))))
#line 469 "ScalarModule.cs"
    {
        int* csharp2cuda_temp_10 = &((output)->valid);
#line 470 "ScalarModule.cs"
        bool csharp2cuda_temp_11 = (output)->valid;
#line 470 "ScalarModule.cs"
        bool csharp2cuda_temp_12;
#line 470 "ScalarModule.cs"
        if (csharp2cuda_temp_11)
#line 470 "ScalarModule.cs"
        {
#line 470 "ScalarModule.cs"
            csharp2cuda_temp_12 = (third)->valid;
#line 470 "ScalarModule.cs"
        }
#line 470 "ScalarModule.cs"
        else
#line 470 "ScalarModule.cs"
        {
#line 470 "ScalarModule.cs"
            csharp2cuda_temp_12 = false;
#line 470 "ScalarModule.cs"
        }
#line 470 "ScalarModule.cs"
        (*(csharp2cuda_temp_10) = csharp2cuda_temp_12);
#line 469 "ScalarModule.cs"
    }
#line 471 "ScalarModule.cs"
    bool csharp2cuda_temp_13 = (output)->valid;
#line 471 "ScalarModule.cs"
    if ((!(csharp2cuda_temp_13)))
#line 471 "ScalarModule.cs"
    {
        return;
#line 471 "ScalarModule.cs"
    }
#line 474 "ScalarModule.cs"
    float csharp2cuda_temp_14;
#line 474 "ScalarModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
#line 474 "ScalarModule.cs"
    {
#line 474 "ScalarModule.cs"
        csharp2cuda_temp_14 = 0.0f;
#line 474 "ScalarModule.cs"
    }
#line 474 "ScalarModule.cs"
    else
#line 474 "ScalarModule.cs"
    {
#line 474 "ScalarModule.cs"
        csharp2cuda_temp_14 = (first)->scalar_value;
#line 474 "ScalarModule.cs"
    }
#line 474 "ScalarModule.cs"
    float a = csharp2cuda_temp_14;
    float csharp2cuda_temp_15;
#line 475 "ScalarModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
#line 475 "ScalarModule.cs"
    {
#line 475 "ScalarModule.cs"
        csharp2cuda_temp_15 = 0.0f;
#line 475 "ScalarModule.cs"
    }
#line 475 "ScalarModule.cs"
    else
#line 475 "ScalarModule.cs"
    {
#line 475 "ScalarModule.cs"
        csharp2cuda_temp_15 = (second)->scalar_value;
#line 475 "ScalarModule.cs"
    }
#line 475 "ScalarModule.cs"
    float b = csharp2cuda_temp_15;
    float csharp2cuda_temp_16;
#line 476 "ScalarModule.cs"
    if (((((void*)(third))) == (((void*)(nullptr)))))
#line 476 "ScalarModule.cs"
    {
#line 476 "ScalarModule.cs"
        csharp2cuda_temp_16 = 0.0f;
#line 476 "ScalarModule.cs"
    }
#line 476 "ScalarModule.cs"
    else
#line 476 "ScalarModule.cs"
    {
#line 476 "ScalarModule.cs"
        csharp2cuda_temp_16 = (third)->scalar_value;
#line 476 "ScalarModule.cs"
    }
#line 476 "ScalarModule.cs"
    float c = csharp2cuda_temp_16;
    bool csharp2cuda_temp_17;
#line 477 "ScalarModule.cs"
    if (((opcode) >= (0)))
#line 477 "ScalarModule.cs"
    {
#line 477 "ScalarModule.cs"
        csharp2cuda_temp_17 = ((opcode) <= (43));
#line 477 "ScalarModule.cs"
    }
#line 477 "ScalarModule.cs"
    else
#line 477 "ScalarModule.cs"
    {
#line 477 "ScalarModule.cs"
        csharp2cuda_temp_17 = false;
#line 477 "ScalarModule.cs"
    }
#line 477 "ScalarModule.cs"
    if (csharp2cuda_temp_17)
    {
        float value = 0.0f;
        int* csharp2cuda_temp_18 = &((output)->valid);
#line 480 "ScalarModule.cs"
        float* csharp2cuda_temp_19 = &(value);
#line 480 "ScalarModule.cs"
        int csharp2cuda_temp_20 = mathblocks_scalar_value(opcode, a, b, c, csharp2cuda_temp_19);
#line 480 "ScalarModule.cs"
        (*(csharp2cuda_temp_18) = csharp2cuda_temp_20);
        float* csharp2cuda_temp_21 = &((output)->scalar_value);
#line 481 "ScalarModule.cs"
        (*(csharp2cuda_temp_21) = value);
        return;
#line 478 "ScalarModule.cs"
    }
#line 485 "ScalarModule.cs"
    bool scalar_output = true;
    switch (opcode)
#line 486 "ScalarModule.cs"
    {
#line 488 "ScalarModule.cs"
        case 44:
#line 488 "ScalarModule.cs"
            {
#line 488 "ScalarModule.cs"
                int* csharp2cuda_temp_22 = &((output)->boolean_value);
#line 488 "ScalarModule.cs"
                (*(csharp2cuda_temp_22) = ((a) == (b)));
#line 488 "ScalarModule.cs"
                bool* csharp2cuda_temp_23 = &(scalar_output);
#line 488 "ScalarModule.cs"
                (*(csharp2cuda_temp_23) = false);
#line 488 "ScalarModule.cs"
                break;
#line 488 "ScalarModule.cs"
            }
        case 45:
#line 489 "ScalarModule.cs"
            {
#line 489 "ScalarModule.cs"
                int* csharp2cuda_temp_24 = &((output)->boolean_value);
#line 489 "ScalarModule.cs"
                (*(csharp2cuda_temp_24) = ((a) != (b)));
#line 489 "ScalarModule.cs"
                bool* csharp2cuda_temp_25 = &(scalar_output);
#line 489 "ScalarModule.cs"
                (*(csharp2cuda_temp_25) = false);
#line 489 "ScalarModule.cs"
                break;
#line 489 "ScalarModule.cs"
            }
        case 46:
#line 490 "ScalarModule.cs"
            {
#line 490 "ScalarModule.cs"
                int* csharp2cuda_temp_26 = &((output)->boolean_value);
#line 490 "ScalarModule.cs"
                (*(csharp2cuda_temp_26) = ((a) < (b)));
#line 490 "ScalarModule.cs"
                bool* csharp2cuda_temp_27 = &(scalar_output);
#line 490 "ScalarModule.cs"
                (*(csharp2cuda_temp_27) = false);
#line 490 "ScalarModule.cs"
                break;
#line 490 "ScalarModule.cs"
            }
        case 47:
#line 491 "ScalarModule.cs"
            {
#line 491 "ScalarModule.cs"
                int* csharp2cuda_temp_28 = &((output)->boolean_value);
#line 491 "ScalarModule.cs"
                (*(csharp2cuda_temp_28) = ((a) <= (b)));
#line 491 "ScalarModule.cs"
                bool* csharp2cuda_temp_29 = &(scalar_output);
#line 491 "ScalarModule.cs"
                (*(csharp2cuda_temp_29) = false);
#line 491 "ScalarModule.cs"
                break;
#line 491 "ScalarModule.cs"
            }
        case 48:
#line 492 "ScalarModule.cs"
            {
#line 492 "ScalarModule.cs"
                int* csharp2cuda_temp_30 = &((output)->boolean_value);
#line 492 "ScalarModule.cs"
                (*(csharp2cuda_temp_30) = ((a) > (b)));
#line 492 "ScalarModule.cs"
                bool* csharp2cuda_temp_31 = &(scalar_output);
#line 492 "ScalarModule.cs"
                (*(csharp2cuda_temp_31) = false);
#line 492 "ScalarModule.cs"
                break;
#line 492 "ScalarModule.cs"
            }
        case 49:
#line 493 "ScalarModule.cs"
            {
#line 493 "ScalarModule.cs"
                int* csharp2cuda_temp_32 = &((output)->boolean_value);
#line 493 "ScalarModule.cs"
                (*(csharp2cuda_temp_32) = ((a) >= (b)));
#line 493 "ScalarModule.cs"
                bool* csharp2cuda_temp_33 = &(scalar_output);
#line 493 "ScalarModule.cs"
                (*(csharp2cuda_temp_33) = false);
#line 493 "ScalarModule.cs"
                break;
#line 493 "ScalarModule.cs"
            }
        case 50:
#line 494 "ScalarModule.cs"
            {
                int* csharp2cuda_temp_34 = &((output)->boolean_value);
#line 495 "ScalarModule.cs"
                bool csharp2cuda_temp_35 = (first)->boolean_value;
#line 495 "ScalarModule.cs"
                bool csharp2cuda_temp_36;
#line 495 "ScalarModule.cs"
                if (csharp2cuda_temp_35)
#line 495 "ScalarModule.cs"
                {
#line 495 "ScalarModule.cs"
                    csharp2cuda_temp_36 = (second)->boolean_value;
#line 495 "ScalarModule.cs"
                }
#line 495 "ScalarModule.cs"
                else
#line 495 "ScalarModule.cs"
                {
#line 495 "ScalarModule.cs"
                    csharp2cuda_temp_36 = false;
#line 495 "ScalarModule.cs"
                }
#line 495 "ScalarModule.cs"
                (*(csharp2cuda_temp_34) = csharp2cuda_temp_36);
                bool* csharp2cuda_temp_37 = &(scalar_output);
#line 496 "ScalarModule.cs"
                (*(csharp2cuda_temp_37) = false);
                break;
#line 494 "ScalarModule.cs"
            }
#line 498 "ScalarModule.cs"
        case 51:
#line 498 "ScalarModule.cs"
            {
                int* csharp2cuda_temp_38 = &((output)->boolean_value);
#line 499 "ScalarModule.cs"
                bool csharp2cuda_temp_39 = (first)->boolean_value;
#line 499 "ScalarModule.cs"
                bool csharp2cuda_temp_40;
#line 499 "ScalarModule.cs"
                if (!(csharp2cuda_temp_39))
#line 499 "ScalarModule.cs"
                {
#line 499 "ScalarModule.cs"
                    csharp2cuda_temp_40 = (second)->boolean_value;
#line 499 "ScalarModule.cs"
                }
#line 499 "ScalarModule.cs"
                else
#line 499 "ScalarModule.cs"
                {
#line 499 "ScalarModule.cs"
                    csharp2cuda_temp_40 = true;
#line 499 "ScalarModule.cs"
                }
#line 499 "ScalarModule.cs"
                (*(csharp2cuda_temp_38) = csharp2cuda_temp_40);
                bool* csharp2cuda_temp_41 = &(scalar_output);
#line 500 "ScalarModule.cs"
                (*(csharp2cuda_temp_41) = false);
                break;
#line 498 "ScalarModule.cs"
            }
#line 502 "ScalarModule.cs"
        case 52:
#line 502 "ScalarModule.cs"
            {
                int* csharp2cuda_temp_42 = &((output)->boolean_value);
#line 503 "ScalarModule.cs"
                int csharp2cuda_temp_43 = (first)->boolean_value;
#line 503 "ScalarModule.cs"
                int csharp2cuda_temp_44 = (second)->boolean_value;
#line 503 "ScalarModule.cs"
                (*(csharp2cuda_temp_42) = ((csharp2cuda_temp_43) != (csharp2cuda_temp_44)));
                bool* csharp2cuda_temp_45 = &(scalar_output);
#line 504 "ScalarModule.cs"
                (*(csharp2cuda_temp_45) = false);
                break;
#line 502 "ScalarModule.cs"
            }
#line 506 "ScalarModule.cs"
        case 53:
#line 506 "ScalarModule.cs"
            {
                int* csharp2cuda_temp_46 = &((output)->boolean_value);
#line 507 "ScalarModule.cs"
                bool csharp2cuda_temp_47 = (first)->boolean_value;
#line 507 "ScalarModule.cs"
                (*(csharp2cuda_temp_46) = (!(csharp2cuda_temp_47)));
                bool* csharp2cuda_temp_48 = &(scalar_output);
#line 508 "ScalarModule.cs"
                (*(csharp2cuda_temp_48) = false);
                break;
#line 506 "ScalarModule.cs"
            }
#line 510 "ScalarModule.cs"
        case 54:
#line 510 "ScalarModule.cs"
            {
                float* csharp2cuda_temp_49 = &((output)->scalar_value);
#line 511 "ScalarModule.cs"
                bool csharp2cuda_temp_50 = (first)->boolean_value;
#line 511 "ScalarModule.cs"
                float csharp2cuda_temp_51;
#line 511 "ScalarModule.cs"
                if (csharp2cuda_temp_50)
#line 511 "ScalarModule.cs"
                {
#line 511 "ScalarModule.cs"
                    csharp2cuda_temp_51 = (second)->scalar_value;
#line 511 "ScalarModule.cs"
                }
#line 511 "ScalarModule.cs"
                else
#line 511 "ScalarModule.cs"
                {
#line 511 "ScalarModule.cs"
                    csharp2cuda_temp_51 = (third)->scalar_value;
#line 511 "ScalarModule.cs"
                }
#line 511 "ScalarModule.cs"
                (*(csharp2cuda_temp_49) = csharp2cuda_temp_51);
                break;
#line 510 "ScalarModule.cs"
            }
#line 513 "ScalarModule.cs"
        default:
#line 513 "ScalarModule.cs"
            int* csharp2cuda_temp_52 = &((output)->valid);
#line 513 "ScalarModule.cs"
            (*(csharp2cuda_temp_52) = 0);
#line 513 "ScalarModule.cs"
            return;
#line 486 "ScalarModule.cs"
    }
#line 516 "ScalarModule.cs"
    bool csharp2cuda_temp_53;
#line 516 "ScalarModule.cs"
    if (scalar_output)
#line 516 "ScalarModule.cs"
    {
#line 516 "ScalarModule.cs"
        float csharp2cuda_temp_54 = (output)->scalar_value;
#line 516 "ScalarModule.cs"
        csharp2cuda_temp_53 = (!(isfinite(csharp2cuda_temp_54)));
#line 516 "ScalarModule.cs"
    }
#line 516 "ScalarModule.cs"
    else
#line 516 "ScalarModule.cs"
    {
#line 516 "ScalarModule.cs"
        csharp2cuda_temp_53 = false;
#line 516 "ScalarModule.cs"
    }
#line 516 "ScalarModule.cs"
    if (csharp2cuda_temp_53)
#line 516 "ScalarModule.cs"
    {
        int* csharp2cuda_temp_55 = &((output)->valid);
#line 517 "ScalarModule.cs"
        (*(csharp2cuda_temp_55) = 0);
#line 516 "ScalarModule.cs"
    }
#line 456 "ScalarModule.cs"
}

#line 382 "ScalarModule.cs"
__device__ bool mathblocks_scalar_value(int opcode, float a, float b, float c, float* value)
#line 384 "ScalarModule.cs"
{
    float result = 0.0f;
    switch (opcode)
#line 386 "ScalarModule.cs"
    {
#line 388 "ScalarModule.cs"
        case 0:
#line 388 "ScalarModule.cs"
            {
#line 388 "ScalarModule.cs"
                float* csharp2cuda_temp_0 = &(result);
#line 388 "ScalarModule.cs"
                (*(csharp2cuda_temp_0) = mathblocks_row_value_add(a, b));
#line 388 "ScalarModule.cs"
                break;
#line 388 "ScalarModule.cs"
            }
        case 1:
#line 389 "ScalarModule.cs"
            {
#line 389 "ScalarModule.cs"
                float* csharp2cuda_temp_1 = &(result);
#line 389 "ScalarModule.cs"
                (*(csharp2cuda_temp_1) = mathblocks_row_value_subtract(a, b));
#line 389 "ScalarModule.cs"
                break;
#line 389 "ScalarModule.cs"
            }
        case 2:
#line 390 "ScalarModule.cs"
            {
#line 390 "ScalarModule.cs"
                float* csharp2cuda_temp_2 = &(result);
#line 390 "ScalarModule.cs"
                (*(csharp2cuda_temp_2) = mathblocks_row_value_multiply(a, b));
#line 390 "ScalarModule.cs"
                break;
#line 390 "ScalarModule.cs"
            }
        case 3:
#line 391 "ScalarModule.cs"
            {
#line 391 "ScalarModule.cs"
                float* csharp2cuda_temp_3 = &(result);
#line 391 "ScalarModule.cs"
                (*(csharp2cuda_temp_3) = mathblocks_row_value_divide(a, b));
#line 391 "ScalarModule.cs"
                break;
#line 391 "ScalarModule.cs"
            }
        case 4:
#line 392 "ScalarModule.cs"
            {
#line 392 "ScalarModule.cs"
                float* csharp2cuda_temp_4 = &(result);
#line 392 "ScalarModule.cs"
                (*(csharp2cuda_temp_4) = (-(a)));
#line 392 "ScalarModule.cs"
                break;
#line 392 "ScalarModule.cs"
            }
        case 5:
#line 393 "ScalarModule.cs"
            {
#line 393 "ScalarModule.cs"
                float* csharp2cuda_temp_5 = &(result);
#line 393 "ScalarModule.cs"
                (*(csharp2cuda_temp_5) = mathblocks_row_value_absolute(a));
#line 393 "ScalarModule.cs"
                break;
#line 393 "ScalarModule.cs"
            }
        case 6:
#line 394 "ScalarModule.cs"
            {
#line 394 "ScalarModule.cs"
                float* csharp2cuda_temp_6 = &(result);
#line 394 "ScalarModule.cs"
                (*(csharp2cuda_temp_6) = ((float)(csharp2cuda_i32_sub(((((a) > (0.0f))) ? 1 : 0), ((((a) < (0.0f))) ? 1 : 0)))));
#line 394 "ScalarModule.cs"
                break;
#line 394 "ScalarModule.cs"
            }
        case 7:
#line 395 "ScalarModule.cs"
            {
#line 395 "ScalarModule.cs"
                float* csharp2cuda_temp_7 = &(result);
#line 395 "ScalarModule.cs"
                float csharp2cuda_temp_8;
#line 395 "ScalarModule.cs"
                if (((a) > (0.0f)))
#line 395 "ScalarModule.cs"
                {
#line 395 "ScalarModule.cs"
                    csharp2cuda_temp_8 = a;
#line 395 "ScalarModule.cs"
                }
#line 395 "ScalarModule.cs"
                else
#line 395 "ScalarModule.cs"
                {
#line 395 "ScalarModule.cs"
                    csharp2cuda_temp_8 = 0.0f;
#line 395 "ScalarModule.cs"
                }
#line 395 "ScalarModule.cs"
                (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 395 "ScalarModule.cs"
                break;
#line 395 "ScalarModule.cs"
            }
        case 8:
#line 396 "ScalarModule.cs"
            {
#line 396 "ScalarModule.cs"
                float* csharp2cuda_temp_9 = &(result);
#line 396 "ScalarModule.cs"
                (*(csharp2cuda_temp_9) = csharp2cuda_f32_minimum(a, b));
#line 396 "ScalarModule.cs"
                break;
#line 396 "ScalarModule.cs"
            }
        case 9:
#line 397 "ScalarModule.cs"
            {
#line 397 "ScalarModule.cs"
                float* csharp2cuda_temp_10 = &(result);
#line 397 "ScalarModule.cs"
                (*(csharp2cuda_temp_10) = csharp2cuda_f32_maximum(a, b));
#line 397 "ScalarModule.cs"
                break;
#line 397 "ScalarModule.cs"
            }
        case 10:
#line 398 "ScalarModule.cs"
            {
#line 401 "ScalarModule.cs"
                if (((b) > (c)))
                {
                    float* csharp2cuda_temp_11 = value;
#line 403 "ScalarModule.cs"
                    (*(csharp2cuda_temp_11) = 0.0f);
                    return false;
#line 402 "ScalarModule.cs"
                }
#line 406 "ScalarModule.cs"
                float* csharp2cuda_temp_12 = &(result);
#line 406 "ScalarModule.cs"
                float csharp2cuda_temp_13;
#line 406 "ScalarModule.cs"
                if (((a) < (b)))
#line 406 "ScalarModule.cs"
                {
#line 406 "ScalarModule.cs"
                    csharp2cuda_temp_13 = b;
#line 406 "ScalarModule.cs"
                }
#line 406 "ScalarModule.cs"
                else
#line 406 "ScalarModule.cs"
                {
#line 406 "ScalarModule.cs"
                    float csharp2cuda_temp_14;
#line 406 "ScalarModule.cs"
                    if (((a) > (c)))
#line 406 "ScalarModule.cs"
                    {
#line 406 "ScalarModule.cs"
                        csharp2cuda_temp_14 = c;
#line 406 "ScalarModule.cs"
                    }
#line 406 "ScalarModule.cs"
                    else
#line 406 "ScalarModule.cs"
                    {
#line 406 "ScalarModule.cs"
                        csharp2cuda_temp_14 = a;
#line 406 "ScalarModule.cs"
                    }
#line 406 "ScalarModule.cs"
                    csharp2cuda_temp_13 = csharp2cuda_temp_14;
#line 406 "ScalarModule.cs"
                }
#line 406 "ScalarModule.cs"
                (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
                break;
#line 398 "ScalarModule.cs"
            }
#line 408 "ScalarModule.cs"
        case 11:
#line 408 "ScalarModule.cs"
            {
#line 408 "ScalarModule.cs"
                float* csharp2cuda_temp_15 = &(result);
#line 408 "ScalarModule.cs"
                float csharp2cuda_temp_16 = __fdiv_rn(1.0f, a);
#line 408 "ScalarModule.cs"
                (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
#line 408 "ScalarModule.cs"
                break;
#line 408 "ScalarModule.cs"
            }
        case 12:
#line 409 "ScalarModule.cs"
            {
#line 409 "ScalarModule.cs"
                float* csharp2cuda_temp_17 = &(result);
#line 409 "ScalarModule.cs"
                (*(csharp2cuda_temp_17) = __fmul_rn(a, a));
#line 409 "ScalarModule.cs"
                break;
#line 409 "ScalarModule.cs"
            }
        case 13:
#line 410 "ScalarModule.cs"
            {
#line 410 "ScalarModule.cs"
                float* csharp2cuda_temp_18 = &(result);
#line 410 "ScalarModule.cs"
                (*(csharp2cuda_temp_18) = __fmul_rn(__fmul_rn(a, a), a));
#line 410 "ScalarModule.cs"
                break;
#line 410 "ScalarModule.cs"
            }
        case 14:
#line 411 "ScalarModule.cs"
            {
#line 411 "ScalarModule.cs"
                float* csharp2cuda_temp_19 = &(result);
#line 411 "ScalarModule.cs"
                (*(csharp2cuda_temp_19) = mathblocks_square_root(a));
#line 411 "ScalarModule.cs"
                break;
#line 411 "ScalarModule.cs"
            }
        case 15:
#line 412 "ScalarModule.cs"
            {
#line 412 "ScalarModule.cs"
                float* csharp2cuda_temp_20 = &(result);
#line 412 "ScalarModule.cs"
                (*(csharp2cuda_temp_20) = mathblocks_cube_root_steps(a, mathblocks_limit_cube_root_newton_steps()));
#line 412 "ScalarModule.cs"
                break;
#line 412 "ScalarModule.cs"
            }
        case 16:
#line 413 "ScalarModule.cs"
            {
#line 413 "ScalarModule.cs"
                float* csharp2cuda_temp_21 = &(result);
#line 413 "ScalarModule.cs"
                float csharp2cuda_temp_22 = mathblocks_power(a, b);
#line 413 "ScalarModule.cs"
                (*(csharp2cuda_temp_21) = csharp2cuda_temp_22);
#line 413 "ScalarModule.cs"
                break;
#line 413 "ScalarModule.cs"
            }
        case 17:
#line 414 "ScalarModule.cs"
            {
#line 414 "ScalarModule.cs"
                float* csharp2cuda_temp_23 = &(result);
#line 414 "ScalarModule.cs"
                (*(csharp2cuda_temp_23) = mathblocks_exponential(a));
#line 414 "ScalarModule.cs"
                break;
#line 414 "ScalarModule.cs"
            }
        case 18:
#line 415 "ScalarModule.cs"
            {
#line 415 "ScalarModule.cs"
                float* csharp2cuda_temp_24 = &(result);
#line 415 "ScalarModule.cs"
                (*(csharp2cuda_temp_24) = mathblocks_natural_logarithm(a));
#line 415 "ScalarModule.cs"
                break;
#line 415 "ScalarModule.cs"
            }
        case 19:
#line 416 "ScalarModule.cs"
            {
#line 416 "ScalarModule.cs"
                float* csharp2cuda_temp_25 = &(result);
#line 416 "ScalarModule.cs"
                (*(csharp2cuda_temp_25) = mathblocks_binary_logarithm(a));
#line 416 "ScalarModule.cs"
                break;
#line 416 "ScalarModule.cs"
            }
        case 20:
#line 417 "ScalarModule.cs"
            {
                float* csharp2cuda_temp_26 = &(result);
#line 418 "ScalarModule.cs"
                float csharp2cuda_temp_27 = __fdiv_rn(mathblocks_natural_logarithm(a), 2.3025851f);
#line 418 "ScalarModule.cs"
                (*(csharp2cuda_temp_26) = csharp2cuda_temp_27);
                break;
#line 417 "ScalarModule.cs"
            }
#line 420 "ScalarModule.cs"
        case 21:
#line 420 "ScalarModule.cs"
            {
#line 420 "ScalarModule.cs"
                float* csharp2cuda_temp_28 = &(result);
#line 420 "ScalarModule.cs"
                float csharp2cuda_temp_29 = mathblocks_sine(a);
#line 420 "ScalarModule.cs"
                (*(csharp2cuda_temp_28) = csharp2cuda_temp_29);
#line 420 "ScalarModule.cs"
                break;
#line 420 "ScalarModule.cs"
            }
        case 22:
#line 421 "ScalarModule.cs"
            {
#line 421 "ScalarModule.cs"
                float* csharp2cuda_temp_30 = &(result);
#line 421 "ScalarModule.cs"
                float csharp2cuda_temp_31 = mathblocks_cosine(a);
#line 421 "ScalarModule.cs"
                (*(csharp2cuda_temp_30) = csharp2cuda_temp_31);
#line 421 "ScalarModule.cs"
                break;
#line 421 "ScalarModule.cs"
            }
        case 23:
#line 422 "ScalarModule.cs"
            {
#line 422 "ScalarModule.cs"
                float* csharp2cuda_temp_32 = &(result);
#line 422 "ScalarModule.cs"
                float csharp2cuda_temp_33 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Tangent_b85c82927a41bb82(a);
#line 422 "ScalarModule.cs"
                (*(csharp2cuda_temp_32) = csharp2cuda_temp_33);
#line 422 "ScalarModule.cs"
                break;
#line 422 "ScalarModule.cs"
            }
        case 24:
#line 423 "ScalarModule.cs"
            {
#line 423 "ScalarModule.cs"
                float* csharp2cuda_temp_34 = &(result);
#line 423 "ScalarModule.cs"
                (*(csharp2cuda_temp_34) = mathblocks_arc_sine(a));
#line 423 "ScalarModule.cs"
                break;
#line 423 "ScalarModule.cs"
            }
        case 25:
#line 424 "ScalarModule.cs"
            {
#line 424 "ScalarModule.cs"
                float* csharp2cuda_temp_35 = &(result);
#line 424 "ScalarModule.cs"
                (*(csharp2cuda_temp_35) = mathblocks_arc_cosine(a));
#line 424 "ScalarModule.cs"
                break;
#line 424 "ScalarModule.cs"
            }
        case 26:
#line 425 "ScalarModule.cs"
            {
#line 425 "ScalarModule.cs"
                float* csharp2cuda_temp_36 = &(result);
#line 425 "ScalarModule.cs"
                (*(csharp2cuda_temp_36) = mathblocks_arc_tangent(a));
#line 425 "ScalarModule.cs"
                break;
#line 425 "ScalarModule.cs"
            }
        case 27:
#line 426 "ScalarModule.cs"
            {
#line 426 "ScalarModule.cs"
                float* csharp2cuda_temp_37 = &(result);
#line 426 "ScalarModule.cs"
                (*(csharp2cuda_temp_37) = mathblocks_arc_tangent_2(a, b));
#line 426 "ScalarModule.cs"
                break;
#line 426 "ScalarModule.cs"
            }
        case 28:
#line 427 "ScalarModule.cs"
            {
#line 427 "ScalarModule.cs"
                float* csharp2cuda_temp_38 = &(result);
#line 427 "ScalarModule.cs"
                float csharp2cuda_temp_39 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_HyperbolicSine_29e7e10b7c9b8e83(a);
#line 427 "ScalarModule.cs"
                (*(csharp2cuda_temp_38) = csharp2cuda_temp_39);
#line 427 "ScalarModule.cs"
                break;
#line 427 "ScalarModule.cs"
            }
        case 29:
#line 428 "ScalarModule.cs"
            {
#line 428 "ScalarModule.cs"
                float* csharp2cuda_temp_40 = &(result);
#line 428 "ScalarModule.cs"
                float csharp2cuda_temp_41 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_HyperbolicCosine_64b7a088567939cd(a);
#line 428 "ScalarModule.cs"
                (*(csharp2cuda_temp_40) = csharp2cuda_temp_41);
#line 428 "ScalarModule.cs"
                break;
#line 428 "ScalarModule.cs"
            }
        case 30:
#line 429 "ScalarModule.cs"
            {
#line 429 "ScalarModule.cs"
                float* csharp2cuda_temp_42 = &(result);
#line 429 "ScalarModule.cs"
                float csharp2cuda_temp_43 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_HyperbolicTangent_beeed1c02351084f(a);
#line 429 "ScalarModule.cs"
                (*(csharp2cuda_temp_42) = csharp2cuda_temp_43);
#line 429 "ScalarModule.cs"
                break;
#line 429 "ScalarModule.cs"
            }
        case 31:
#line 430 "ScalarModule.cs"
            {
#line 430 "ScalarModule.cs"
                float* csharp2cuda_temp_44 = &(result);
#line 430 "ScalarModule.cs"
                float csharp2cuda_temp_45 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_InverseHyperbolicSineRadicand_43288584cb4ba12d(a);
#line 430 "ScalarModule.cs"
                float csharp2cuda_temp_46 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_InverseHyperbolicSine_de4b288a26bb9141(a, mathblocks_row_value_square_root(csharp2cuda_temp_45));
#line 430 "ScalarModule.cs"
                (*(csharp2cuda_temp_44) = csharp2cuda_temp_46);
#line 430 "ScalarModule.cs"
                break;
#line 430 "ScalarModule.cs"
            }
        case 32:
#line 431 "ScalarModule.cs"
            {
#line 431 "ScalarModule.cs"
                float* csharp2cuda_temp_47 = &(result);
#line 431 "ScalarModule.cs"
                float csharp2cuda_temp_48 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_InverseHyperbolicCosine_cc7f798d72372c2b(a, mathblocks_row_value_square_root(cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_InverseHyperbolicCosineRadicand_6ce83057ec77fd23(a)));
#line 431 "ScalarModule.cs"
                (*(csharp2cuda_temp_47) = csharp2cuda_temp_48);
#line 431 "ScalarModule.cs"
                break;
#line 431 "ScalarModule.cs"
            }
        case 33:
#line 432 "ScalarModule.cs"
            {
#line 432 "ScalarModule.cs"
                float* csharp2cuda_temp_49 = &(result);
#line 432 "ScalarModule.cs"
                float csharp2cuda_temp_50 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_InverseHyperbolicTangent_3c9f4ed983044555(a);
#line 432 "ScalarModule.cs"
                (*(csharp2cuda_temp_49) = csharp2cuda_temp_50);
#line 432 "ScalarModule.cs"
                break;
#line 432 "ScalarModule.cs"
            }
        case 34:
#line 433 "ScalarModule.cs"
            {
#line 433 "ScalarModule.cs"
                float* csharp2cuda_temp_51 = &(result);
#line 433 "ScalarModule.cs"
                (*(csharp2cuda_temp_51) = floorf(a));
#line 433 "ScalarModule.cs"
                break;
#line 433 "ScalarModule.cs"
            }
        case 35:
#line 434 "ScalarModule.cs"
            {
#line 434 "ScalarModule.cs"
                float* csharp2cuda_temp_52 = &(result);
#line 434 "ScalarModule.cs"
                (*(csharp2cuda_temp_52) = ceilf(a));
#line 434 "ScalarModule.cs"
                break;
#line 434 "ScalarModule.cs"
            }
        case 36:
#line 435 "ScalarModule.cs"
            {
#line 435 "ScalarModule.cs"
                float* csharp2cuda_temp_53 = &(result);
#line 435 "ScalarModule.cs"
                (*(csharp2cuda_temp_53) = nearbyintf(a));
#line 435 "ScalarModule.cs"
                break;
#line 435 "ScalarModule.cs"
            }
        case 37:
#line 436 "ScalarModule.cs"
            {
#line 436 "ScalarModule.cs"
                float* csharp2cuda_temp_54 = &(result);
#line 436 "ScalarModule.cs"
                (*(csharp2cuda_temp_54) = truncf(a));
#line 436 "ScalarModule.cs"
                break;
#line 436 "ScalarModule.cs"
            }
        case 38:
#line 437 "ScalarModule.cs"
            {
#line 437 "ScalarModule.cs"
                float* csharp2cuda_temp_55 = &(result);
#line 437 "ScalarModule.cs"
                (*(csharp2cuda_temp_55) = mathblocks_modulo(a, b));
#line 437 "ScalarModule.cs"
                break;
#line 437 "ScalarModule.cs"
            }
        case 39:
#line 438 "ScalarModule.cs"
            {
#line 438 "ScalarModule.cs"
                float* csharp2cuda_temp_56 = &(result);
#line 438 "ScalarModule.cs"
                float csharp2cuda_temp_57 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Logistic_79c723f67f71c663(a);
#line 438 "ScalarModule.cs"
                (*(csharp2cuda_temp_56) = csharp2cuda_temp_57);
#line 438 "ScalarModule.cs"
                break;
#line 438 "ScalarModule.cs"
            }
        case 40:
#line 439 "ScalarModule.cs"
            {
#line 439 "ScalarModule.cs"
                float* csharp2cuda_temp_58 = &(result);
#line 439 "ScalarModule.cs"
                float csharp2cuda_temp_59 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Logit_c8da52c71de65d94(a);
#line 439 "ScalarModule.cs"
                (*(csharp2cuda_temp_58) = csharp2cuda_temp_59);
#line 439 "ScalarModule.cs"
                break;
#line 439 "ScalarModule.cs"
            }
        case 41:
#line 440 "ScalarModule.cs"
            {
#line 440 "ScalarModule.cs"
                float* csharp2cuda_temp_60 = &(result);
#line 440 "ScalarModule.cs"
                float csharp2cuda_temp_61 = cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Softplus_6ef2a61b6ea961c5(a);
#line 440 "ScalarModule.cs"
                (*(csharp2cuda_temp_60) = csharp2cuda_temp_61);
#line 440 "ScalarModule.cs"
                break;
#line 440 "ScalarModule.cs"
            }
        case 42:
#line 441 "ScalarModule.cs"
            {
#line 441 "ScalarModule.cs"
                float* csharp2cuda_temp_62 = &(result);
#line 441 "ScalarModule.cs"
                float csharp2cuda_temp_63 = mathblocks_log_one_plus(a);
#line 441 "ScalarModule.cs"
                (*(csharp2cuda_temp_62) = csharp2cuda_temp_63);
#line 441 "ScalarModule.cs"
                break;
#line 441 "ScalarModule.cs"
            }
        case 43:
#line 442 "ScalarModule.cs"
            {
#line 442 "ScalarModule.cs"
                float* csharp2cuda_temp_64 = &(result);
#line 442 "ScalarModule.cs"
                (*(csharp2cuda_temp_64) = mathblocks_error_function(a));
#line 442 "ScalarModule.cs"
                break;
#line 442 "ScalarModule.cs"
            }
        default:
#line 443 "ScalarModule.cs"
            float* csharp2cuda_temp_65 = value;
#line 443 "ScalarModule.cs"
            (*(csharp2cuda_temp_65) = 0.0f);
#line 443 "ScalarModule.cs"
            return false;
#line 386 "ScalarModule.cs"
    }
#line 446 "ScalarModule.cs"
    float* csharp2cuda_temp_66 = value;
#line 446 "ScalarModule.cs"
    (*(csharp2cuda_temp_66) = result);
    return isfinite(result);
#line 384 "ScalarModule.cs"
}

#line 72 "ScalarModule.cs"
__device__ float mathblocks_scale_binary(float value, int exponent)
#line 74 "ScalarModule.cs"
{
    float scaled = value;
    int remaining = exponent;
    if (((remaining) > (127)))
    {
        float* csharp2cuda_temp_0 = &(scaled);
#line 79 "ScalarModule.cs"
        float csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 79 "ScalarModule.cs"
        (*(csharp2cuda_temp_0) = __fmul_rn(csharp2cuda_temp_1, 1.7014118E+38f));
        int* csharp2cuda_temp_2 = &(remaining);
#line 80 "ScalarModule.cs"
        int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 80 "ScalarModule.cs"
        (*(csharp2cuda_temp_2) = csharp2cuda_i32_sub(csharp2cuda_temp_3, 127));
        if (((remaining) > (127)))
        {
            float* csharp2cuda_temp_4 = &(scaled);
#line 83 "ScalarModule.cs"
            float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 83 "ScalarModule.cs"
            (*(csharp2cuda_temp_4) = __fmul_rn(csharp2cuda_temp_5, 1.7014118E+38f));
            int* csharp2cuda_temp_6 = &(remaining);
#line 84 "ScalarModule.cs"
            int csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 84 "ScalarModule.cs"
            (*(csharp2cuda_temp_6) = csharp2cuda_i32_sub(csharp2cuda_temp_7, 127));
            if (((remaining) > (127)))
#line 85 "ScalarModule.cs"
            {
                int* csharp2cuda_temp_8 = &(remaining);
#line 86 "ScalarModule.cs"
                (*(csharp2cuda_temp_8) = 127);
#line 85 "ScalarModule.cs"
            }
#line 82 "ScalarModule.cs"
        }
#line 78 "ScalarModule.cs"
    }
#line 77 "ScalarModule.cs"
    else
#line 77 "ScalarModule.cs"
    {
#line 89 "ScalarModule.cs"
        if (((remaining) < (csharp2cuda_i32_neg(126))))
        {
            float* csharp2cuda_temp_9 = &(scaled);
#line 91 "ScalarModule.cs"
            float csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
#line 91 "ScalarModule.cs"
            (*(csharp2cuda_temp_9) = __fmul_rn(csharp2cuda_temp_10, 1.9721523E-31f));
            int* csharp2cuda_temp_11 = &(remaining);
#line 92 "ScalarModule.cs"
            int csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
#line 92 "ScalarModule.cs"
            (*(csharp2cuda_temp_11) = csharp2cuda_i32_add(csharp2cuda_temp_12, 102));
            if (((remaining) < (csharp2cuda_i32_neg(126))))
            {
                float* csharp2cuda_temp_13 = &(scaled);
#line 95 "ScalarModule.cs"
                float csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
#line 95 "ScalarModule.cs"
                (*(csharp2cuda_temp_13) = __fmul_rn(csharp2cuda_temp_14, 1.9721523E-31f));
                int* csharp2cuda_temp_15 = &(remaining);
#line 96 "ScalarModule.cs"
                int csharp2cuda_temp_16 = *(csharp2cuda_temp_15);
#line 96 "ScalarModule.cs"
                (*(csharp2cuda_temp_15) = csharp2cuda_i32_add(csharp2cuda_temp_16, 102));
                if (((remaining) < (csharp2cuda_i32_neg(126))))
#line 97 "ScalarModule.cs"
                {
                    int* csharp2cuda_temp_17 = &(remaining);
#line 98 "ScalarModule.cs"
                    (*(csharp2cuda_temp_17) = csharp2cuda_i32_neg(126));
#line 97 "ScalarModule.cs"
                }
#line 94 "ScalarModule.cs"
            }
#line 90 "ScalarModule.cs"
        }
#line 77 "ScalarModule.cs"
    }
#line 102 "ScalarModule.cs"
    return __fmul_rn(scaled, __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_add(remaining, 127), 23)));
#line 74 "ScalarModule.cs"
}

#line 293 "ScalarModule.cs"
__device__ float mathblocks_sine(float value)
#line 293 "ScalarModule.cs"
{
    return cs2cuda_Supprocom_MathBlocks_MathBlockSingleElementary_Sine_78bc8724e7c2d3b8(value);
#line 293 "ScalarModule.cs"
}

#line 58 "ScalarModule.cs"
__device__ float mathblocks_square_root(float value)
#line 60 "ScalarModule.cs"
{
    bool csharp2cuda_temp_0;
#line 61 "ScalarModule.cs"
    if (!(((value) == (0.0f))))
#line 61 "ScalarModule.cs"
    {
#line 61 "ScalarModule.cs"
        bool csharp2cuda_temp_1;
#line 61 "ScalarModule.cs"
        if (isinf(value))
#line 61 "ScalarModule.cs"
        {
#line 61 "ScalarModule.cs"
            csharp2cuda_temp_1 = ((value) > (0.0f));
#line 61 "ScalarModule.cs"
        }
#line 61 "ScalarModule.cs"
        else
#line 61 "ScalarModule.cs"
        {
#line 61 "ScalarModule.cs"
            csharp2cuda_temp_1 = false;
#line 61 "ScalarModule.cs"
        }
#line 61 "ScalarModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
#line 61 "ScalarModule.cs"
    }
#line 61 "ScalarModule.cs"
    else
#line 61 "ScalarModule.cs"
    {
#line 61 "ScalarModule.cs"
        csharp2cuda_temp_0 = true;
#line 61 "ScalarModule.cs"
    }
#line 61 "ScalarModule.cs"
    if (csharp2cuda_temp_0)
#line 61 "ScalarModule.cs"
    {
        return value;
#line 61 "ScalarModule.cs"
    }
#line 63 "ScalarModule.cs"
    bool csharp2cuda_temp_2;
#line 63 "ScalarModule.cs"
    if (!(((value) < (0.0f))))
#line 63 "ScalarModule.cs"
    {
#line 63 "ScalarModule.cs"
        csharp2cuda_temp_2 = isnan(value);
#line 63 "ScalarModule.cs"
    }
#line 63 "ScalarModule.cs"
    else
#line 63 "ScalarModule.cs"
    {
#line 63 "ScalarModule.cs"
        csharp2cuda_temp_2 = true;
#line 63 "ScalarModule.cs"
    }
#line 63 "ScalarModule.cs"
    if (csharp2cuda_temp_2)
#line 63 "ScalarModule.cs"
    {
        return mathblocks_quiet_nan();
#line 63 "ScalarModule.cs"
    }
#line 66 "ScalarModule.cs"
    return mathblocks_row_value_square_root(value);
#line 60 "ScalarModule.cs"
}