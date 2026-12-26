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

#line 389 "StatisticsModule.cs"
__device__ void mathblocks_statistics_center_distance(
    const float* values,
    int count,
    float* result,
    float* row_means);

#line 220 "StatisticsModule.cs"
__device__ float mathblocks_statistics_centred_products(
    const float* left,
    const float* right,
    int count,
    float left_scale,
    float right_scale,
    float left_mean,
    float right_mean,
    float* left_squares,
    float* right_squares);

#line 284 "StatisticsModule.cs"
__device__ float mathblocks_statistics_correlation_value(float covariance, float left_variance, float right_variance);

#line 725 "StatisticsModule.cs"
__device__ void mathblocks_statistics_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 292 "StatisticsModule.cs"
__device__ float mathblocks_statistics_distance_correlation_value(
    float covariance_square,
    float left_variance_square,
    float right_variance_square);

#line 436 "StatisticsModule.cs"
__device__ long long mathblocks_statistics_equal_run_pairs(const float* sorted, int count, int stride);

#line 534 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_kendall_value(
    const float* left_values,
    const float* right_values,
    int count,
    float* scratch,
    int stride,
    float* value);

#line 266 "StatisticsModule.cs"
__device__ float mathblocks_statistics_linear_intercept(
    const float* x,
    const float* y,
    int count);

#line 249 "StatisticsModule.cs"
__device__ float mathblocks_statistics_linear_slope(
    const float* x,
    const float* y,
    int count);

#line 71 "StatisticsModule.cs"
__device__ float mathblocks_statistics_mean(const float* values, int count);

#line 123 "StatisticsModule.cs"
__device__ float mathblocks_statistics_mean_for_scaling(const float* values, int count);

#line 357 "StatisticsModule.cs"
__device__ float mathblocks_statistics_median(float* values, int count);

#line 416 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_moment_value(
    const float* values,
    int count,
    float order_value,
    bool central,
    float* value);

#line 696 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_slopes(
    const float* x,
    const float* y,
    int count,
    float* slopes);

#line 140 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pairwise_covariance(
    const float* left,
    const float* right,
    int count,
    int stride,
    float left_mean,
    float right_mean,
    int* shift);

#line 302 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pearson(
    const float* left,
    const float* right,
    int count);

#line 179 "StatisticsModule.cs"
__device__ float mathblocks_statistics_population_covariance(
    const float* left,
    const float* right,
    int count);

#line 683 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pseudomedian(
    const float* values,
    int count,
    float* scratch);

#line 194 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scale_and_sum(
    const float* values,
    int count,
    int high_exponent,
    float* scale);

#line 78 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_variance(
    const float* values,
    int count,
    float scale);

#line 606 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_shape_moment_value(
    const float* values,
    int count,
    bool kurtosis,
    float* value);

#line 332 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sort_copy(
    const float* values,
    int count,
    float* result,
    bool descending);

#line 457 "StatisticsModule.cs"
__device__ float* mathblocks_statistics_sort_counting_inversions(
    float* values,
    float* buffer,
    int count,
    int stride,
    long long* inversions);

#line 342 "StatisticsModule.cs"
__device__ float mathblocks_statistics_sorted_quantile(
    const float* sorted,
    int count,
    float probability);

#line 367 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sorted_ranks(
    const float* values,
    int count,
    float* ranks,
    int* order,
    int* buffer);

#line 109 "StatisticsModule.cs"
__device__ float mathblocks_statistics_standard_deviation(
    const float* values,
    int count,
    bool sample);

#line 95 "StatisticsModule.cs"
__device__ float mathblocks_statistics_variance(
    const float* values,
    int count,
    bool sample);

#line 635 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const float* values,
    const float* weights,
    int count,
    int weight_count,
    bool variance,
    float* value);

#line 389 "StatisticsModule.cs"
__device__ void mathblocks_statistics_center_distance(
    const float* values,
    int count,
    float* result,
    float* row_means)
#line 395 "StatisticsModule.cs"
{
    float total_mean = 0.0f;
    {
#line 397 "StatisticsModule.cs"
        int row = 0;
#line 397 "StatisticsModule.cs"
        while (true)
#line 397 "StatisticsModule.cs"
        {
#line 397 "StatisticsModule.cs"
            if (!(((row) < (count))))
#line 397 "StatisticsModule.cs"
                break;
            {
                float* csharp2cuda_temp_1 = &((row_means)[row]);
#line 399 "StatisticsModule.cs"
                (*(csharp2cuda_temp_1) = 0.0f);
                {
#line 400 "StatisticsModule.cs"
                    int column = 0;
#line 400 "StatisticsModule.cs"
                    while (true)
#line 400 "StatisticsModule.cs"
                    {
#line 400 "StatisticsModule.cs"
                        if (!(((column) < (count))))
#line 400 "StatisticsModule.cs"
                            break;
                        {
                            float csharp2cuda_temp_3 = (values)[row];
#line 402 "StatisticsModule.cs"
                            float csharp2cuda_temp_4 = (values)[column];
#line 402 "StatisticsModule.cs"
                            float distance = fabsf(__fsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
                            float* csharp2cuda_temp_5 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, count), column)]);
#line 403 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_5) = distance);
                            float* csharp2cuda_temp_6 = &((row_means)[row]);
#line 404 "StatisticsModule.cs"
                            float csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 404 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_6) = __fadd_rn(csharp2cuda_temp_7, distance));
                            float* csharp2cuda_temp_8 = &(total_mean);
#line 405 "StatisticsModule.cs"
                            float csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
#line 405 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_8) = __fadd_rn(csharp2cuda_temp_9, distance));
#line 401 "StatisticsModule.cs"
                        }
#line 400 "StatisticsModule.cs"
                        int* csharp2cuda_temp_2 = &(column);
#line 400 "StatisticsModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 400 "StatisticsModule.cs"
                    }
#line 400 "StatisticsModule.cs"
                }
#line 407 "StatisticsModule.cs"
                float* csharp2cuda_temp_10 = &((row_means)[row]);
#line 407 "StatisticsModule.cs"
                float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 407 "StatisticsModule.cs"
                (*(csharp2cuda_temp_10) = __fdiv_rn(csharp2cuda_temp_11, ((float)(count))));
#line 398 "StatisticsModule.cs"
            }
#line 397 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(row);
#line 397 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 397 "StatisticsModule.cs"
        }
#line 397 "StatisticsModule.cs"
    }
#line 409 "StatisticsModule.cs"
    float* csharp2cuda_temp_12 = &(total_mean);
#line 409 "StatisticsModule.cs"
    float csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
#line 409 "StatisticsModule.cs"
    (*(csharp2cuda_temp_12) = __fdiv_rn(csharp2cuda_temp_13, ((float)(csharp2cuda_i32_mul(count, count)))));
    {
#line 410 "StatisticsModule.cs"
        int row = 0;
#line 410 "StatisticsModule.cs"
        while (true)
#line 410 "StatisticsModule.cs"
        {
#line 410 "StatisticsModule.cs"
            if (!(((row) < (count))))
#line 410 "StatisticsModule.cs"
                break;
            {
#line 411 "StatisticsModule.cs"
                int column = 0;
#line 411 "StatisticsModule.cs"
                while (true)
#line 411 "StatisticsModule.cs"
                {
#line 411 "StatisticsModule.cs"
                    if (!(((column) < (count))))
#line 411 "StatisticsModule.cs"
                        break;
                    float* csharp2cuda_temp_16 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, count), column)]);
#line 412 "StatisticsModule.cs"
                    float csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
                    float csharp2cuda_temp_18 = (row_means)[row];
#line 413 "StatisticsModule.cs"
                    float csharp2cuda_temp_19 = (row_means)[column];
#line 412 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_16) = __fsub_rn(csharp2cuda_temp_17, __fsub_rn(__fadd_rn(csharp2cuda_temp_18, csharp2cuda_temp_19), total_mean)));
#line 411 "StatisticsModule.cs"
                    int* csharp2cuda_temp_15 = &(column);
#line 411 "StatisticsModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
#line 411 "StatisticsModule.cs"
                }
#line 411 "StatisticsModule.cs"
            }
#line 410 "StatisticsModule.cs"
            int* csharp2cuda_temp_14 = &(row);
#line 410 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
#line 410 "StatisticsModule.cs"
        }
#line 410 "StatisticsModule.cs"
    }
#line 395 "StatisticsModule.cs"
}

#line 220 "StatisticsModule.cs"
__device__ float mathblocks_statistics_centred_products(
    const float* left,
    const float* right,
    int count,
    float left_scale,
    float right_scale,
    float left_mean,
    float right_mean,
    float* left_squares,
    float* right_squares)
#line 231 "StatisticsModule.cs"
{
    float products = 0.0f;
    float left_sum = 0.0f;
    float right_sum = 0.0f;
    {
#line 235 "StatisticsModule.cs"
        int index = 0;
#line 235 "StatisticsModule.cs"
        while (true)
#line 235 "StatisticsModule.cs"
        {
#line 235 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 235 "StatisticsModule.cs"
                break;
            {
                float csharp2cuda_temp_1 = (left)[index];
#line 237 "StatisticsModule.cs"
                float left_difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_1, left_scale), left_mean);
                float csharp2cuda_temp_2 = (right)[index];
#line 238 "StatisticsModule.cs"
                float right_difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_2, right_scale), right_mean);
                float* csharp2cuda_temp_3 = &(products);
#line 239 "StatisticsModule.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 239 "StatisticsModule.cs"
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, __fmul_rn(left_difference, right_difference)));
                float* csharp2cuda_temp_5 = &(left_sum);
#line 240 "StatisticsModule.cs"
                float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 240 "StatisticsModule.cs"
                (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, __fmul_rn(left_difference, left_difference)));
                float* csharp2cuda_temp_7 = &(right_sum);
#line 241 "StatisticsModule.cs"
                float csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
#line 241 "StatisticsModule.cs"
                (*(csharp2cuda_temp_7) = __fadd_rn(csharp2cuda_temp_8, __fmul_rn(right_difference, right_difference)));
#line 236 "StatisticsModule.cs"
            }
#line 235 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 235 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 235 "StatisticsModule.cs"
        }
#line 235 "StatisticsModule.cs"
    }
#line 243 "StatisticsModule.cs"
    float* csharp2cuda_temp_9 = left_squares;
#line 243 "StatisticsModule.cs"
    (*(csharp2cuda_temp_9) = left_sum);
    float* csharp2cuda_temp_10 = right_squares;
#line 244 "StatisticsModule.cs"
    (*(csharp2cuda_temp_10) = right_sum);
    return products;
#line 231 "StatisticsModule.cs"
}

#line 284 "StatisticsModule.cs"
__device__ float mathblocks_statistics_correlation_value(float covariance, float left_variance, float right_variance)
#line 286 "StatisticsModule.cs"
{
    float denominator = __fmul_rn(mathblocks_square_root(left_variance), mathblocks_square_root(right_variance));
    return __fdiv_rn(covariance, denominator);
#line 286 "StatisticsModule.cs"
}

#line 725 "StatisticsModule.cs"
__device__ void mathblocks_statistics_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 731 "StatisticsModule.cs"
{
    int thread = threadIdx.x;
    MathBlockSlot* csharp2cuda_temp_0;
#line 733 "StatisticsModule.cs"
    if (((input_count) > (0)))
#line 733 "StatisticsModule.cs"
    {
#line 733 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
#line 733 "StatisticsModule.cs"
    }
#line 733 "StatisticsModule.cs"
    else
#line 733 "StatisticsModule.cs"
    {
#line 733 "StatisticsModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
#line 733 "StatisticsModule.cs"
    }
#line 733 "StatisticsModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
    MathBlockSlot* csharp2cuda_temp_1;
#line 734 "StatisticsModule.cs"
    if (((input_count) > (1)))
#line 734 "StatisticsModule.cs"
    {
#line 734 "StatisticsModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
#line 734 "StatisticsModule.cs"
    }
#line 734 "StatisticsModule.cs"
    else
#line 734 "StatisticsModule.cs"
    {
#line 734 "StatisticsModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
#line 734 "StatisticsModule.cs"
    }
#line 734 "StatisticsModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
    if (((thread) == (0)))
    {
        float* csharp2cuda_temp_2 = &((output)->scalar_value);
#line 737 "StatisticsModule.cs"
        (*(csharp2cuda_temp_2) = 0.0f);
        int* csharp2cuda_temp_3 = &((output)->boolean_value);
#line 738 "StatisticsModule.cs"
        (*(csharp2cuda_temp_3) = 0);
        int* csharp2cuda_temp_4 = &((output)->rows);
#line 739 "StatisticsModule.cs"
        (*(csharp2cuda_temp_4) = 0);
        int* csharp2cuda_temp_5 = &((output)->count);
#line 740 "StatisticsModule.cs"
        (*(csharp2cuda_temp_5) = 0);
        int* csharp2cuda_temp_6 = &((output)->valid);
#line 741 "StatisticsModule.cs"
        bool csharp2cuda_temp_7;
#line 741 "StatisticsModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
#line 741 "StatisticsModule.cs"
        {
#line 741 "StatisticsModule.cs"
            csharp2cuda_temp_7 = (first)->valid;
#line 741 "StatisticsModule.cs"
        }
#line 741 "StatisticsModule.cs"
        else
#line 741 "StatisticsModule.cs"
        {
#line 741 "StatisticsModule.cs"
            csharp2cuda_temp_7 = true;
#line 741 "StatisticsModule.cs"
        }
#line 741 "StatisticsModule.cs"
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
        if (((((void*)(second))) != (((void*)(nullptr)))))
#line 742 "StatisticsModule.cs"
        {
            int* csharp2cuda_temp_8 = &((output)->valid);
#line 743 "StatisticsModule.cs"
            bool csharp2cuda_temp_9 = (output)->valid;
#line 743 "StatisticsModule.cs"
            bool csharp2cuda_temp_10;
#line 743 "StatisticsModule.cs"
            if (csharp2cuda_temp_9)
#line 743 "StatisticsModule.cs"
            {
#line 743 "StatisticsModule.cs"
                csharp2cuda_temp_10 = (second)->valid;
#line 743 "StatisticsModule.cs"
            }
#line 743 "StatisticsModule.cs"
            else
#line 743 "StatisticsModule.cs"
            {
#line 743 "StatisticsModule.cs"
                csharp2cuda_temp_10 = false;
#line 743 "StatisticsModule.cs"
            }
#line 743 "StatisticsModule.cs"
            (*(csharp2cuda_temp_8) = csharp2cuda_temp_10);
#line 742 "StatisticsModule.cs"
        }
#line 736 "StatisticsModule.cs"
    }
#line 745 "StatisticsModule.cs"
    __syncthreads();
    bool csharp2cuda_temp_11 = (output)->valid;
#line 746 "StatisticsModule.cs"
    if ((!(csharp2cuda_temp_11)))
#line 746 "StatisticsModule.cs"
    {
        return;
#line 746 "StatisticsModule.cs"
    }
#line 749 "StatisticsModule.cs"
    float* csharp2cuda_temp_12;
#line 749 "StatisticsModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
#line 749 "StatisticsModule.cs"
    {
#line 749 "StatisticsModule.cs"
        csharp2cuda_temp_12 = ((float*)(nullptr));
#line 749 "StatisticsModule.cs"
    }
#line 749 "StatisticsModule.cs"
    else
#line 749 "StatisticsModule.cs"
    {
#line 749 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_13 = (first)->data_pointer;
#line 749 "StatisticsModule.cs"
        csharp2cuda_temp_12 = ((float*)(csharp2cuda_temp_13));
#line 749 "StatisticsModule.cs"
    }
#line 749 "StatisticsModule.cs"
    const float* a = csharp2cuda_temp_12;
    float* csharp2cuda_temp_14;
#line 750 "StatisticsModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
#line 750 "StatisticsModule.cs"
    {
#line 750 "StatisticsModule.cs"
        csharp2cuda_temp_14 = ((float*)(nullptr));
#line 750 "StatisticsModule.cs"
    }
#line 750 "StatisticsModule.cs"
    else
#line 750 "StatisticsModule.cs"
    {
#line 750 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_15 = (second)->data_pointer;
#line 750 "StatisticsModule.cs"
        csharp2cuda_temp_14 = ((float*)(csharp2cuda_temp_15));
#line 750 "StatisticsModule.cs"
    }
#line 750 "StatisticsModule.cs"
    const float* b = csharp2cuda_temp_14;
    unsigned long long csharp2cuda_temp_16 = (output)->data_pointer;
#line 751 "StatisticsModule.cs"
    float* result = ((float*)(csharp2cuda_temp_16));
    unsigned long long csharp2cuda_temp_17 = (output)->scratch_pointer;
#line 752 "StatisticsModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_17));
#line 759 "StatisticsModule.cs"
    bool csharp2cuda_temp_18;
#line 759 "StatisticsModule.cs"
    if (((opcode) == (3)))
#line 759 "StatisticsModule.cs"
    {
#line 759 "StatisticsModule.cs"
        int csharp2cuda_temp_19 = (first)->count;
#line 759 "StatisticsModule.cs"
        csharp2cuda_temp_18 = ((csharp2cuda_temp_19) > (0));
#line 759 "StatisticsModule.cs"
    }
#line 759 "StatisticsModule.cs"
    else
#line 759 "StatisticsModule.cs"
    {
#line 759 "StatisticsModule.cs"
        csharp2cuda_temp_18 = false;
#line 759 "StatisticsModule.cs"
    }
#line 759 "StatisticsModule.cs"
    bool csharp2cuda_temp_20;
#line 759 "StatisticsModule.cs"
    if (csharp2cuda_temp_18)
#line 759 "StatisticsModule.cs"
    {
#line 759 "StatisticsModule.cs"
        int csharp2cuda_temp_21 = (first)->count;
#line 759 "StatisticsModule.cs"
        int csharp2cuda_temp_22 = (second)->count;
#line 759 "StatisticsModule.cs"
        csharp2cuda_temp_20 = ((csharp2cuda_temp_21) == (csharp2cuda_temp_22));
#line 759 "StatisticsModule.cs"
    }
#line 759 "StatisticsModule.cs"
    else
#line 759 "StatisticsModule.cs"
    {
#line 759 "StatisticsModule.cs"
        csharp2cuda_temp_20 = false;
#line 759 "StatisticsModule.cs"
    }
#line 759 "StatisticsModule.cs"
    bool csharp2cuda_temp_23;
#line 759 "StatisticsModule.cs"
    if (csharp2cuda_temp_20)
#line 759 "StatisticsModule.cs"
    {
#line 759 "StatisticsModule.cs"
        csharp2cuda_temp_23 = ((((void*)(scratch))) != (((void*)(nullptr))));
#line 759 "StatisticsModule.cs"
    }
#line 759 "StatisticsModule.cs"
    else
#line 759 "StatisticsModule.cs"
    {
#line 759 "StatisticsModule.cs"
        csharp2cuda_temp_23 = false;
#line 759 "StatisticsModule.cs"
    }
#line 759 "StatisticsModule.cs"
    bool distance_parallel = csharp2cuda_temp_23;
    if (distance_parallel)
    {
        int distance_count = (first)->count;
        int distance_cells = csharp2cuda_i32_mul(distance_count, distance_count);
        float* left_distances = scratch;
        float* right_distances = csharp2cuda_pointer_add(scratch, distance_cells);
        float* row_means = csharp2cuda_pointer_add(right_distances, distance_cells);
        int second_owner = csharp2cuda_i32_rem(1, blockDim.x);
        int third_owner = csharp2cuda_i32_rem(2, blockDim.x);
#line 770 "StatisticsModule.cs"
        float left_scale = mathblocks_square_values_scale(a, distance_count, 16);
        float right_scale = mathblocks_square_values_scale(b, distance_count, 16);
        {
#line 772 "StatisticsModule.cs"
            int row = thread;
#line 772 "StatisticsModule.cs"
            while (true)
#line 772 "StatisticsModule.cs"
            {
#line 772 "StatisticsModule.cs"
                if (!(((row) < (distance_count))))
#line 772 "StatisticsModule.cs"
                    break;
                {
                    float* csharp2cuda_temp_26 = &((row_means)[row]);
#line 774 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_26) = 0.0f);
                    {
#line 775 "StatisticsModule.cs"
                        int column = 0;
#line 775 "StatisticsModule.cs"
                        while (true)
#line 775 "StatisticsModule.cs"
                        {
#line 775 "StatisticsModule.cs"
                            if (!(((column) < (distance_count))))
#line 775 "StatisticsModule.cs"
                                break;
                            {
                                float csharp2cuda_temp_28 = (a)[row];
#line 777 "StatisticsModule.cs"
                                float csharp2cuda_temp_29 = (a)[column];
#line 777 "StatisticsModule.cs"
                                float distance = fabsf(__fsub_rn(__fmul_rn(csharp2cuda_temp_28, left_scale), __fmul_rn(csharp2cuda_temp_29, left_scale)));
                                float* csharp2cuda_temp_30 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 778 "StatisticsModule.cs"
                                (*(csharp2cuda_temp_30) = distance);
                                float* csharp2cuda_temp_31 = &((row_means)[row]);
#line 779 "StatisticsModule.cs"
                                float csharp2cuda_temp_32 = *(csharp2cuda_temp_31);
#line 779 "StatisticsModule.cs"
                                (*(csharp2cuda_temp_31) = __fadd_rn(csharp2cuda_temp_32, distance));
                                float* csharp2cuda_temp_33 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 780 "StatisticsModule.cs"
                                float csharp2cuda_temp_34 = (b)[row];
#line 780 "StatisticsModule.cs"
                                float csharp2cuda_temp_35 = (b)[column];
#line 780 "StatisticsModule.cs"
                                (*(csharp2cuda_temp_33) = fabsf(__fsub_rn(__fmul_rn(csharp2cuda_temp_34, right_scale), __fmul_rn(csharp2cuda_temp_35, right_scale))));
#line 776 "StatisticsModule.cs"
                            }
#line 775 "StatisticsModule.cs"
                            int* csharp2cuda_temp_27 = &(column);
#line 775 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 775 "StatisticsModule.cs"
                        }
#line 775 "StatisticsModule.cs"
                    }
#line 782 "StatisticsModule.cs"
                    float* csharp2cuda_temp_36 = &((row_means)[row]);
#line 782 "StatisticsModule.cs"
                    float csharp2cuda_temp_37 = *(csharp2cuda_temp_36);
#line 782 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_36) = __fdiv_rn(csharp2cuda_temp_37, ((float)(distance_count))));
#line 773 "StatisticsModule.cs"
                }
#line 772 "StatisticsModule.cs"
                int* csharp2cuda_temp_24 = &(row);
#line 772 "StatisticsModule.cs"
                int csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
#line 772 "StatisticsModule.cs"
                (*(csharp2cuda_temp_24) = csharp2cuda_i32_add(csharp2cuda_temp_25, blockDim.x));
#line 772 "StatisticsModule.cs"
            }
#line 772 "StatisticsModule.cs"
        }
#line 784 "StatisticsModule.cs"
        __syncthreads();
        float left_total = 0.0f;
        float right_total = 0.0f;
        if (((thread) == (0)))
        {
            {
#line 789 "StatisticsModule.cs"
                int index = 0;
#line 789 "StatisticsModule.cs"
                while (true)
#line 789 "StatisticsModule.cs"
                {
#line 789 "StatisticsModule.cs"
                    if (!(((index) < (distance_cells))))
#line 789 "StatisticsModule.cs"
                        break;
                    float* csharp2cuda_temp_39 = &(left_total);
#line 790 "StatisticsModule.cs"
                    float csharp2cuda_temp_40 = *(csharp2cuda_temp_39);
#line 790 "StatisticsModule.cs"
                    float csharp2cuda_temp_41 = (left_distances)[index];
#line 790 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_39) = __fadd_rn(csharp2cuda_temp_40, csharp2cuda_temp_41));
#line 789 "StatisticsModule.cs"
                    int* csharp2cuda_temp_38 = &(index);
#line 789 "StatisticsModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
#line 789 "StatisticsModule.cs"
                }
#line 789 "StatisticsModule.cs"
            }
#line 791 "StatisticsModule.cs"
            float* csharp2cuda_temp_42 = &(left_total);
#line 791 "StatisticsModule.cs"
            float csharp2cuda_temp_43 = *(csharp2cuda_temp_42);
#line 791 "StatisticsModule.cs"
            (*(csharp2cuda_temp_42) = __fdiv_rn(csharp2cuda_temp_43, ((float)(csharp2cuda_i32_mul(distance_count, distance_count)))));
            float* csharp2cuda_temp_44 = &((output)->scalar_value);
#line 792 "StatisticsModule.cs"
            (*(csharp2cuda_temp_44) = left_total);
#line 788 "StatisticsModule.cs"
        }
#line 794 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
            {
#line 796 "StatisticsModule.cs"
                int index = 0;
#line 796 "StatisticsModule.cs"
                while (true)
#line 796 "StatisticsModule.cs"
                {
#line 796 "StatisticsModule.cs"
                    if (!(((index) < (distance_cells))))
#line 796 "StatisticsModule.cs"
                        break;
                    float* csharp2cuda_temp_46 = &(right_total);
#line 797 "StatisticsModule.cs"
                    float csharp2cuda_temp_47 = *(csharp2cuda_temp_46);
#line 797 "StatisticsModule.cs"
                    float csharp2cuda_temp_48 = (right_distances)[index];
#line 797 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_46) = __fadd_rn(csharp2cuda_temp_47, csharp2cuda_temp_48));
#line 796 "StatisticsModule.cs"
                    int* csharp2cuda_temp_45 = &(index);
#line 796 "StatisticsModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_45));
#line 796 "StatisticsModule.cs"
                }
#line 796 "StatisticsModule.cs"
            }
#line 798 "StatisticsModule.cs"
            float* csharp2cuda_temp_49 = &(right_total);
#line 798 "StatisticsModule.cs"
            float csharp2cuda_temp_50 = *(csharp2cuda_temp_49);
#line 798 "StatisticsModule.cs"
            (*(csharp2cuda_temp_49) = __fdiv_rn(csharp2cuda_temp_50, ((float)(csharp2cuda_i32_mul(distance_count, distance_count)))));
#line 795 "StatisticsModule.cs"
        }
#line 800 "StatisticsModule.cs"
        __syncthreads();
        float left_mean = (output)->scalar_value;
        {
#line 802 "StatisticsModule.cs"
            int row = thread;
#line 802 "StatisticsModule.cs"
            while (true)
#line 802 "StatisticsModule.cs"
            {
#line 802 "StatisticsModule.cs"
                if (!(((row) < (distance_count))))
#line 802 "StatisticsModule.cs"
                    break;
                {
#line 803 "StatisticsModule.cs"
                    int column = 0;
#line 803 "StatisticsModule.cs"
                    while (true)
#line 803 "StatisticsModule.cs"
                    {
#line 803 "StatisticsModule.cs"
                        if (!(((column) < (distance_count))))
#line 803 "StatisticsModule.cs"
                            break;
                        float* csharp2cuda_temp_54 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 804 "StatisticsModule.cs"
                        float csharp2cuda_temp_55 = *(csharp2cuda_temp_54);
                        float csharp2cuda_temp_56 = (row_means)[row];
#line 805 "StatisticsModule.cs"
                        float csharp2cuda_temp_57 = (row_means)[column];
#line 804 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_54) = __fsub_rn(csharp2cuda_temp_55, __fsub_rn(__fadd_rn(csharp2cuda_temp_56, csharp2cuda_temp_57), left_mean)));
#line 803 "StatisticsModule.cs"
                        int* csharp2cuda_temp_53 = &(column);
#line 803 "StatisticsModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_53));
#line 803 "StatisticsModule.cs"
                    }
#line 803 "StatisticsModule.cs"
                }
#line 802 "StatisticsModule.cs"
                int* csharp2cuda_temp_51 = &(row);
#line 802 "StatisticsModule.cs"
                int csharp2cuda_temp_52 = *(csharp2cuda_temp_51);
#line 802 "StatisticsModule.cs"
                (*(csharp2cuda_temp_51) = csharp2cuda_i32_add(csharp2cuda_temp_52, blockDim.x));
#line 802 "StatisticsModule.cs"
            }
#line 802 "StatisticsModule.cs"
        }
#line 806 "StatisticsModule.cs"
        __syncthreads();
        if (((thread) == (second_owner)))
#line 807 "StatisticsModule.cs"
        {
            float* csharp2cuda_temp_58 = &((output)->scalar_value);
#line 808 "StatisticsModule.cs"
            (*(csharp2cuda_temp_58) = right_total);
#line 807 "StatisticsModule.cs"
        }
#line 809 "StatisticsModule.cs"
        {
#line 809 "StatisticsModule.cs"
            int row = thread;
#line 809 "StatisticsModule.cs"
            while (true)
#line 809 "StatisticsModule.cs"
            {
#line 809 "StatisticsModule.cs"
                if (!(((row) < (distance_count))))
#line 809 "StatisticsModule.cs"
                    break;
                {
                    float* csharp2cuda_temp_61 = &((row_means)[row]);
#line 811 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_61) = 0.0f);
                    {
#line 812 "StatisticsModule.cs"
                        int column = 0;
#line 812 "StatisticsModule.cs"
                        while (true)
#line 812 "StatisticsModule.cs"
                        {
#line 812 "StatisticsModule.cs"
                            if (!(((column) < (distance_count))))
#line 812 "StatisticsModule.cs"
                                break;
                            float* csharp2cuda_temp_63 = &((row_means)[row]);
#line 813 "StatisticsModule.cs"
                            float csharp2cuda_temp_64 = *(csharp2cuda_temp_63);
#line 813 "StatisticsModule.cs"
                            float csharp2cuda_temp_65 = (right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)];
#line 813 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_63) = __fadd_rn(csharp2cuda_temp_64, csharp2cuda_temp_65));
#line 812 "StatisticsModule.cs"
                            int* csharp2cuda_temp_62 = &(column);
#line 812 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_62));
#line 812 "StatisticsModule.cs"
                        }
#line 812 "StatisticsModule.cs"
                    }
#line 814 "StatisticsModule.cs"
                    float* csharp2cuda_temp_66 = &((row_means)[row]);
#line 814 "StatisticsModule.cs"
                    float csharp2cuda_temp_67 = *(csharp2cuda_temp_66);
#line 814 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_66) = __fdiv_rn(csharp2cuda_temp_67, ((float)(distance_count))));
#line 810 "StatisticsModule.cs"
                }
#line 809 "StatisticsModule.cs"
                int* csharp2cuda_temp_59 = &(row);
#line 809 "StatisticsModule.cs"
                int csharp2cuda_temp_60 = *(csharp2cuda_temp_59);
#line 809 "StatisticsModule.cs"
                (*(csharp2cuda_temp_59) = csharp2cuda_i32_add(csharp2cuda_temp_60, blockDim.x));
#line 809 "StatisticsModule.cs"
            }
#line 809 "StatisticsModule.cs"
        }
#line 816 "StatisticsModule.cs"
        __syncthreads();
        float right_mean = (output)->scalar_value;
        {
#line 818 "StatisticsModule.cs"
            int row = thread;
#line 818 "StatisticsModule.cs"
            while (true)
#line 818 "StatisticsModule.cs"
            {
#line 818 "StatisticsModule.cs"
                if (!(((row) < (distance_count))))
#line 818 "StatisticsModule.cs"
                    break;
                {
#line 819 "StatisticsModule.cs"
                    int column = 0;
#line 819 "StatisticsModule.cs"
                    while (true)
#line 819 "StatisticsModule.cs"
                    {
#line 819 "StatisticsModule.cs"
                        if (!(((column) < (distance_count))))
#line 819 "StatisticsModule.cs"
                            break;
                        float* csharp2cuda_temp_71 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 820 "StatisticsModule.cs"
                        float csharp2cuda_temp_72 = *(csharp2cuda_temp_71);
                        float csharp2cuda_temp_73 = (row_means)[row];
#line 821 "StatisticsModule.cs"
                        float csharp2cuda_temp_74 = (row_means)[column];
#line 820 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_71) = __fsub_rn(csharp2cuda_temp_72, __fsub_rn(__fadd_rn(csharp2cuda_temp_73, csharp2cuda_temp_74), right_mean)));
#line 819 "StatisticsModule.cs"
                        int* csharp2cuda_temp_70 = &(column);
#line 819 "StatisticsModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_70));
#line 819 "StatisticsModule.cs"
                    }
#line 819 "StatisticsModule.cs"
                }
#line 818 "StatisticsModule.cs"
                int* csharp2cuda_temp_68 = &(row);
#line 818 "StatisticsModule.cs"
                int csharp2cuda_temp_69 = *(csharp2cuda_temp_68);
#line 818 "StatisticsModule.cs"
                (*(csharp2cuda_temp_68) = csharp2cuda_i32_add(csharp2cuda_temp_69, blockDim.x));
#line 818 "StatisticsModule.cs"
            }
#line 818 "StatisticsModule.cs"
        }
#line 822 "StatisticsModule.cs"
        __syncthreads();
        float covariance_moment = 0.0f;
        float left_moment = 0.0f;
        float right_moment = 0.0f;
        if (((thread) == (0)))
#line 826 "StatisticsModule.cs"
        {
            {
#line 827 "StatisticsModule.cs"
                int index = 0;
#line 827 "StatisticsModule.cs"
                while (true)
#line 827 "StatisticsModule.cs"
                {
#line 827 "StatisticsModule.cs"
                    if (!(((index) < (distance_cells))))
#line 827 "StatisticsModule.cs"
                        break;
                    float* csharp2cuda_temp_76 = &(covariance_moment);
#line 828 "StatisticsModule.cs"
                    float csharp2cuda_temp_77 = *(csharp2cuda_temp_76);
#line 828 "StatisticsModule.cs"
                    float csharp2cuda_temp_78 = (left_distances)[index];
#line 828 "StatisticsModule.cs"
                    float csharp2cuda_temp_79 = (right_distances)[index];
#line 828 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_76) = __fadd_rn(csharp2cuda_temp_77, __fmul_rn(csharp2cuda_temp_78, csharp2cuda_temp_79)));
#line 827 "StatisticsModule.cs"
                    int* csharp2cuda_temp_75 = &(index);
#line 827 "StatisticsModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_75));
#line 827 "StatisticsModule.cs"
                }
#line 827 "StatisticsModule.cs"
            }
#line 826 "StatisticsModule.cs"
        }
#line 829 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
#line 829 "StatisticsModule.cs"
        {
            {
#line 830 "StatisticsModule.cs"
                int index = 0;
#line 830 "StatisticsModule.cs"
                while (true)
#line 830 "StatisticsModule.cs"
                {
#line 830 "StatisticsModule.cs"
                    if (!(((index) < (distance_cells))))
#line 830 "StatisticsModule.cs"
                        break;
                    float* csharp2cuda_temp_81 = &(left_moment);
#line 831 "StatisticsModule.cs"
                    float csharp2cuda_temp_82 = *(csharp2cuda_temp_81);
#line 831 "StatisticsModule.cs"
                    float csharp2cuda_temp_83 = (left_distances)[index];
#line 831 "StatisticsModule.cs"
                    float csharp2cuda_temp_84 = (left_distances)[index];
#line 831 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_81) = __fadd_rn(csharp2cuda_temp_82, __fmul_rn(csharp2cuda_temp_83, csharp2cuda_temp_84)));
#line 830 "StatisticsModule.cs"
                    int* csharp2cuda_temp_80 = &(index);
#line 830 "StatisticsModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_80));
#line 830 "StatisticsModule.cs"
                }
#line 830 "StatisticsModule.cs"
            }
#line 829 "StatisticsModule.cs"
        }
#line 832 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
#line 832 "StatisticsModule.cs"
        {
            {
#line 833 "StatisticsModule.cs"
                int index = 0;
#line 833 "StatisticsModule.cs"
                while (true)
#line 833 "StatisticsModule.cs"
                {
#line 833 "StatisticsModule.cs"
                    if (!(((index) < (distance_cells))))
#line 833 "StatisticsModule.cs"
                        break;
                    float* csharp2cuda_temp_86 = &(right_moment);
#line 834 "StatisticsModule.cs"
                    float csharp2cuda_temp_87 = *(csharp2cuda_temp_86);
#line 834 "StatisticsModule.cs"
                    float csharp2cuda_temp_88 = (right_distances)[index];
#line 834 "StatisticsModule.cs"
                    float csharp2cuda_temp_89 = (right_distances)[index];
#line 834 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_86) = __fadd_rn(csharp2cuda_temp_87, __fmul_rn(csharp2cuda_temp_88, csharp2cuda_temp_89)));
#line 833 "StatisticsModule.cs"
                    int* csharp2cuda_temp_85 = &(index);
#line 833 "StatisticsModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_85));
#line 833 "StatisticsModule.cs"
                }
#line 833 "StatisticsModule.cs"
            }
#line 832 "StatisticsModule.cs"
        }
#line 835 "StatisticsModule.cs"
        __syncthreads();
        if (((thread) == (0)))
#line 836 "StatisticsModule.cs"
        {
            float* csharp2cuda_temp_90 = &((scratch)[0]);
#line 837 "StatisticsModule.cs"
            (*(csharp2cuda_temp_90) = covariance_moment);
#line 836 "StatisticsModule.cs"
        }
#line 838 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
#line 838 "StatisticsModule.cs"
        {
            float* csharp2cuda_temp_91 = &((scratch)[1]);
#line 839 "StatisticsModule.cs"
            (*(csharp2cuda_temp_91) = left_moment);
#line 838 "StatisticsModule.cs"
        }
#line 840 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
#line 840 "StatisticsModule.cs"
        {
            float* csharp2cuda_temp_92 = &((scratch)[2]);
#line 841 "StatisticsModule.cs"
            (*(csharp2cuda_temp_92) = right_moment);
#line 840 "StatisticsModule.cs"
        }
#line 842 "StatisticsModule.cs"
        __syncthreads();
#line 761 "StatisticsModule.cs"
    }
#line 845 "StatisticsModule.cs"
    if (((thread) == (0)))
    {
        switch (opcode)
#line 847 "StatisticsModule.cs"
        {
#line 849 "StatisticsModule.cs"
            case 0:
                {
                    int lag = 0;
                    float csharp2cuda_temp_93 = (second)->scalar_value;
#line 852 "StatisticsModule.cs"
                    int* csharp2cuda_temp_94 = &(lag);
#line 852 "StatisticsModule.cs"
                    bool csharp2cuda_temp_95 = mathblocks_sequence_positive_integer(csharp2cuda_temp_93, csharp2cuda_temp_94);
#line 852 "StatisticsModule.cs"
                    bool csharp2cuda_temp_96;
#line 852 "StatisticsModule.cs"
                    if (!((!(csharp2cuda_temp_95))))
#line 852 "StatisticsModule.cs"
                    {
#line 852 "StatisticsModule.cs"
                        int csharp2cuda_temp_97 = (first)->count;
#line 852 "StatisticsModule.cs"
                        csharp2cuda_temp_96 = ((lag) >= (csharp2cuda_temp_97));
#line 852 "StatisticsModule.cs"
                    }
#line 852 "StatisticsModule.cs"
                    else
#line 852 "StatisticsModule.cs"
                    {
#line 852 "StatisticsModule.cs"
                        csharp2cuda_temp_96 = true;
#line 852 "StatisticsModule.cs"
                    }
#line 852 "StatisticsModule.cs"
                    if (csharp2cuda_temp_96)
                    {
                        int* csharp2cuda_temp_98 = &((output)->valid);
#line 854 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_98) = 0);
                        break;
#line 853 "StatisticsModule.cs"
                    }
#line 857 "StatisticsModule.cs"
                    int csharp2cuda_temp_99 = (first)->count;
#line 857 "StatisticsModule.cs"
                    int count = csharp2cuda_i32_sub(csharp2cuda_temp_99, lag);
                    float* csharp2cuda_temp_100 = &((output)->scalar_value);
#line 858 "StatisticsModule.cs"
                    float csharp2cuda_temp_101 = mathblocks_statistics_pearson(a, csharp2cuda_pointer_add(a, lag), count);
#line 858 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_100) = csharp2cuda_temp_101);
                    break;
#line 850 "StatisticsModule.cs"
                }
#line 861 "StatisticsModule.cs"
            case 1:
#line 861 "StatisticsModule.cs"
            case 18:
#line 861 "StatisticsModule.cs"
                {
#line 865 "StatisticsModule.cs"
                    int csharp2cuda_temp_102 = (first)->count;
                    float csharp2cuda_temp_103 = (second)->scalar_value;
#line 868 "StatisticsModule.cs"
                    float* csharp2cuda_temp_104 = &((output)->scalar_value);
#line 863 "StatisticsModule.cs"
                    bool csharp2cuda_temp_105 = mathblocks_statistics_moment_value(a, csharp2cuda_temp_102, csharp2cuda_temp_103, ((opcode) == (1)), csharp2cuda_temp_104);
#line 863 "StatisticsModule.cs"
                    if ((!(csharp2cuda_temp_105)))
#line 863 "StatisticsModule.cs"
                    {
#line 869 "StatisticsModule.cs"
                        int* csharp2cuda_temp_106 = &((output)->valid);
#line 869 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_106) = 0);
#line 863 "StatisticsModule.cs"
                    }
#line 870 "StatisticsModule.cs"
                    break;
#line 861 "StatisticsModule.cs"
                }
#line 871 "StatisticsModule.cs"
            case 2:
                {
                    int rows = (first)->rows;
                    int columns = (first)->columns;
                    bool csharp2cuda_temp_107 = mathblocks_sequence_set_matrix_shape(output, columns, columns);
#line 875 "StatisticsModule.cs"
                    if ((!(csharp2cuda_temp_107)))
#line 875 "StatisticsModule.cs"
                    {
                        break;
#line 875 "StatisticsModule.cs"
                    }
#line 878 "StatisticsModule.cs"
                    bool csharp2cuda_temp_108;
#line 878 "StatisticsModule.cs"
                    if (((columns) > (0)))
#line 878 "StatisticsModule.cs"
                    {
#line 878 "StatisticsModule.cs"
                        bool csharp2cuda_temp_109;
#line 878 "StatisticsModule.cs"
                        if (!(((rows) <= (0))))
#line 878 "StatisticsModule.cs"
                        {
#line 878 "StatisticsModule.cs"
                            csharp2cuda_temp_109 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 878 "StatisticsModule.cs"
                        }
#line 878 "StatisticsModule.cs"
                        else
#line 878 "StatisticsModule.cs"
                        {
#line 878 "StatisticsModule.cs"
                            csharp2cuda_temp_109 = true;
#line 878 "StatisticsModule.cs"
                        }
#line 878 "StatisticsModule.cs"
                        csharp2cuda_temp_108 = csharp2cuda_temp_109;
#line 878 "StatisticsModule.cs"
                    }
#line 878 "StatisticsModule.cs"
                    else
#line 878 "StatisticsModule.cs"
                    {
#line 878 "StatisticsModule.cs"
                        csharp2cuda_temp_108 = false;
#line 878 "StatisticsModule.cs"
                    }
#line 878 "StatisticsModule.cs"
                    if (csharp2cuda_temp_108)
                    {
                        int* csharp2cuda_temp_110 = &((output)->valid);
#line 880 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_110) = 0);
                        break;
#line 879 "StatisticsModule.cs"
                    }
#line 883 "StatisticsModule.cs"
                    {
#line 883 "StatisticsModule.cs"
                        int column = 0;
#line 883 "StatisticsModule.cs"
                        while (true)
#line 883 "StatisticsModule.cs"
                        {
#line 883 "StatisticsModule.cs"
                            if (!(((column) < (columns))))
#line 883 "StatisticsModule.cs"
                                break;
                            {
                                float largest = 0.0f;
                                {
#line 886 "StatisticsModule.cs"
                                    int row = 0;
#line 886 "StatisticsModule.cs"
                                    while (true)
#line 886 "StatisticsModule.cs"
                                    {
#line 886 "StatisticsModule.cs"
                                        if (!(((row) < (rows))))
#line 886 "StatisticsModule.cs"
                                            break;
                                        {
                                            float csharp2cuda_temp_113 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 888 "StatisticsModule.cs"
                                            float magnitude = fabsf(csharp2cuda_temp_113);
                                            float* csharp2cuda_temp_114 = &(largest);
#line 889 "StatisticsModule.cs"
                                            float csharp2cuda_temp_115;
#line 889 "StatisticsModule.cs"
                                            if (((magnitude) > (largest)))
#line 889 "StatisticsModule.cs"
                                            {
#line 889 "StatisticsModule.cs"
                                                csharp2cuda_temp_115 = magnitude;
#line 889 "StatisticsModule.cs"
                                            }
#line 889 "StatisticsModule.cs"
                                            else
#line 889 "StatisticsModule.cs"
                                            {
#line 889 "StatisticsModule.cs"
                                                csharp2cuda_temp_115 = largest;
#line 889 "StatisticsModule.cs"
                                            }
#line 889 "StatisticsModule.cs"
                                            (*(csharp2cuda_temp_114) = csharp2cuda_temp_115);
#line 887 "StatisticsModule.cs"
                                        }
#line 886 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_112 = &(row);
#line 886 "StatisticsModule.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_112));
#line 886 "StatisticsModule.cs"
                                    }
#line 886 "StatisticsModule.cs"
                                }
#line 891 "StatisticsModule.cs"
                                int exponent = csharp2cuda_i32_sub(csharp2cuda_i32_shr(__float_as_int(largest), 23), 127);
                                bool csharp2cuda_temp_116;
#line 892 "StatisticsModule.cs"
                                if (!(((exponent) > (127))))
#line 892 "StatisticsModule.cs"
                                {
#line 892 "StatisticsModule.cs"
                                    csharp2cuda_temp_116 = ((exponent) >= (csharp2cuda_i32_neg(100)));
#line 892 "StatisticsModule.cs"
                                }
#line 892 "StatisticsModule.cs"
                                else
#line 892 "StatisticsModule.cs"
                                {
#line 892 "StatisticsModule.cs"
                                    csharp2cuda_temp_116 = true;
#line 892 "StatisticsModule.cs"
                                }
#line 892 "StatisticsModule.cs"
                                if (csharp2cuda_temp_116)
                                {
                                    float* csharp2cuda_temp_117 = &((scratch)[column]);
#line 894 "StatisticsModule.cs"
                                    (*(csharp2cuda_temp_117) = 0.0f);
                                    {
#line 895 "StatisticsModule.cs"
                                        int row = 0;
#line 895 "StatisticsModule.cs"
                                        while (true)
#line 895 "StatisticsModule.cs"
                                        {
#line 895 "StatisticsModule.cs"
                                            if (!(((row) < (rows))))
#line 895 "StatisticsModule.cs"
                                                break;
                                            float* csharp2cuda_temp_119 = &((scratch)[column]);
#line 896 "StatisticsModule.cs"
                                            float csharp2cuda_temp_120 = *(csharp2cuda_temp_119);
#line 896 "StatisticsModule.cs"
                                            float csharp2cuda_temp_121 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 896 "StatisticsModule.cs"
                                            float csharp2cuda_temp_122 = __fdiv_rn(csharp2cuda_temp_121, ((float)(rows)));
#line 896 "StatisticsModule.cs"
                                            (*(csharp2cuda_temp_119) = __fadd_rn(csharp2cuda_temp_120, csharp2cuda_temp_122));
#line 895 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_118 = &(row);
#line 895 "StatisticsModule.cs"
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_118));
#line 895 "StatisticsModule.cs"
                                        }
#line 895 "StatisticsModule.cs"
                                    }
#line 893 "StatisticsModule.cs"
                                }
#line 892 "StatisticsModule.cs"
                                else
#line 899 "StatisticsModule.cs"
                                {
                                    float scale = __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_add(127, 100), 23));
                                    float scaled = 0.0f;
                                    {
#line 902 "StatisticsModule.cs"
                                        int row = 0;
#line 902 "StatisticsModule.cs"
                                        while (true)
#line 902 "StatisticsModule.cs"
                                        {
#line 902 "StatisticsModule.cs"
                                            if (!(((row) < (rows))))
#line 902 "StatisticsModule.cs"
                                                break;
                                            float* csharp2cuda_temp_124 = &(scaled);
#line 903 "StatisticsModule.cs"
                                            float csharp2cuda_temp_125 = *(csharp2cuda_temp_124);
#line 903 "StatisticsModule.cs"
                                            float csharp2cuda_temp_126 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 903 "StatisticsModule.cs"
                                            (*(csharp2cuda_temp_124) = __fadd_rn(csharp2cuda_temp_125, __fmul_rn(csharp2cuda_temp_126, scale)));
#line 902 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_123 = &(row);
#line 902 "StatisticsModule.cs"
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_123));
#line 902 "StatisticsModule.cs"
                                        }
#line 902 "StatisticsModule.cs"
                                    }
#line 904 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_127 = &((scratch)[column]);
#line 904 "StatisticsModule.cs"
                                    float csharp2cuda_temp_128 = __fdiv_rn(scaled, ((float)(rows)));
#line 904 "StatisticsModule.cs"
                                    float csharp2cuda_temp_129 = __fdiv_rn(csharp2cuda_temp_128, scale);
#line 904 "StatisticsModule.cs"
                                    (*(csharp2cuda_temp_127) = csharp2cuda_temp_129);
#line 899 "StatisticsModule.cs"
                                }
#line 884 "StatisticsModule.cs"
                            }
#line 883 "StatisticsModule.cs"
                            int* csharp2cuda_temp_111 = &(column);
#line 883 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_111));
#line 883 "StatisticsModule.cs"
                        }
#line 883 "StatisticsModule.cs"
                    }
#line 907 "StatisticsModule.cs"
                    {
#line 907 "StatisticsModule.cs"
                        int left = 0;
#line 907 "StatisticsModule.cs"
                        while (true)
#line 907 "StatisticsModule.cs"
                        {
#line 907 "StatisticsModule.cs"
                            if (!(((left) < (columns))))
#line 907 "StatisticsModule.cs"
                                break;
                            {
                                {
#line 909 "StatisticsModule.cs"
                                    int right = left;
#line 909 "StatisticsModule.cs"
                                    while (true)
#line 909 "StatisticsModule.cs"
                                    {
#line 909 "StatisticsModule.cs"
                                        if (!(((right) < (columns))))
#line 909 "StatisticsModule.cs"
                                            break;
                                        {
                                            int shift = {};
#line 913 "StatisticsModule.cs"
                                            float csharp2cuda_temp_132 = (scratch)[left];
#line 913 "StatisticsModule.cs"
                                            float csharp2cuda_temp_133 = (scratch)[right];
#line 913 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_134 = &(shift);
#line 912 "StatisticsModule.cs"
                                            float scaled = mathblocks_statistics_pairwise_covariance(csharp2cuda_pointer_add(a, left), csharp2cuda_pointer_add(a, right), rows, columns, csharp2cuda_temp_132, csharp2cuda_temp_133, csharp2cuda_temp_134);
#line 914 "StatisticsModule.cs"
                                            float covariance = mathblocks_scale_power(scaled, csharp2cuda_i32_neg(shift));
                                            float* csharp2cuda_temp_135 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, columns), right)]);
#line 915 "StatisticsModule.cs"
                                            (*(csharp2cuda_temp_135) = covariance);
                                            float* csharp2cuda_temp_136 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right, columns), left)]);
#line 916 "StatisticsModule.cs"
                                            (*(csharp2cuda_temp_136) = covariance);
                                            if ((!(isfinite(covariance))))
#line 917 "StatisticsModule.cs"
                                            {
#line 917 "StatisticsModule.cs"
                                                int* csharp2cuda_temp_137 = &((output)->valid);
#line 917 "StatisticsModule.cs"
                                                (*(csharp2cuda_temp_137) = 0);
#line 917 "StatisticsModule.cs"
                                            }
#line 910 "StatisticsModule.cs"
                                        }
#line 909 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_131 = &(right);
#line 909 "StatisticsModule.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_131));
#line 909 "StatisticsModule.cs"
                                    }
#line 909 "StatisticsModule.cs"
                                }
#line 908 "StatisticsModule.cs"
                            }
#line 907 "StatisticsModule.cs"
                            int* csharp2cuda_temp_130 = &(left);
#line 907 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_130));
#line 907 "StatisticsModule.cs"
                        }
#line 907 "StatisticsModule.cs"
                    }
#line 920 "StatisticsModule.cs"
                    break;
#line 872 "StatisticsModule.cs"
                }
#line 922 "StatisticsModule.cs"
            case 3:
                {
                    int count = (first)->count;
                    bool csharp2cuda_temp_138;
#line 925 "StatisticsModule.cs"
                    if (!(((count) <= (0))))
#line 925 "StatisticsModule.cs"
                    {
#line 925 "StatisticsModule.cs"
                        int csharp2cuda_temp_139 = (second)->count;
#line 925 "StatisticsModule.cs"
                        csharp2cuda_temp_138 = ((count) != (csharp2cuda_temp_139));
#line 925 "StatisticsModule.cs"
                    }
#line 925 "StatisticsModule.cs"
                    else
#line 925 "StatisticsModule.cs"
                    {
#line 925 "StatisticsModule.cs"
                        csharp2cuda_temp_138 = true;
#line 925 "StatisticsModule.cs"
                    }
#line 925 "StatisticsModule.cs"
                    bool csharp2cuda_temp_140;
#line 925 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_138))
#line 925 "StatisticsModule.cs"
                    {
#line 925 "StatisticsModule.cs"
                        csharp2cuda_temp_140 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 925 "StatisticsModule.cs"
                    }
#line 925 "StatisticsModule.cs"
                    else
#line 925 "StatisticsModule.cs"
                    {
#line 925 "StatisticsModule.cs"
                        csharp2cuda_temp_140 = true;
#line 925 "StatisticsModule.cs"
                    }
#line 925 "StatisticsModule.cs"
                    if (csharp2cuda_temp_140)
                    {
                        int* csharp2cuda_temp_141 = &((output)->valid);
#line 927 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_141) = 0);
                        break;
#line 926 "StatisticsModule.cs"
                    }
#line 930 "StatisticsModule.cs"
                    float covariance_square = (scratch)[0];
                    float left_variance_square = (scratch)[1];
                    float right_variance_square = (scratch)[2];
                    float* csharp2cuda_temp_142 = &(covariance_square);
#line 933 "StatisticsModule.cs"
                    float csharp2cuda_temp_143 = *(csharp2cuda_temp_142);
#line 933 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_142) = __fdiv_rn(csharp2cuda_temp_143, ((float)(csharp2cuda_i32_mul(count, count)))));
                    float* csharp2cuda_temp_144 = &(left_variance_square);
#line 934 "StatisticsModule.cs"
                    float csharp2cuda_temp_145 = *(csharp2cuda_temp_144);
#line 934 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_144) = __fdiv_rn(csharp2cuda_temp_145, ((float)(csharp2cuda_i32_mul(count, count)))));
                    float* csharp2cuda_temp_146 = &(right_variance_square);
#line 935 "StatisticsModule.cs"
                    float csharp2cuda_temp_147 = *(csharp2cuda_temp_146);
#line 935 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_146) = __fdiv_rn(csharp2cuda_temp_147, ((float)(csharp2cuda_i32_mul(count, count)))));
                    float* csharp2cuda_temp_148 = &((output)->scalar_value);
#line 936 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_148) = mathblocks_statistics_distance_correlation_value(covariance_square, left_variance_square, right_variance_square));
#line 938 "StatisticsModule.cs"
                    break;
#line 923 "StatisticsModule.cs"
                }
#line 940 "StatisticsModule.cs"
            case 4:
                {
                    int csharp2cuda_temp_149 = (second)->count;
#line 942 "StatisticsModule.cs"
                    bool csharp2cuda_temp_150 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_149, 1));
#line 942 "StatisticsModule.cs"
                    if ((!(csharp2cuda_temp_150)))
#line 942 "StatisticsModule.cs"
                    {
                        break;
#line 942 "StatisticsModule.cs"
                    }
#line 944 "StatisticsModule.cs"
                    {
#line 944 "StatisticsModule.cs"
                        int index = 1;
#line 944 "StatisticsModule.cs"
                        while (true)
#line 944 "StatisticsModule.cs"
                        {
#line 944 "StatisticsModule.cs"
                            int csharp2cuda_temp_152 = (second)->count;
#line 944 "StatisticsModule.cs"
                            if (!(((index) < (csharp2cuda_temp_152))))
#line 944 "StatisticsModule.cs"
                                break;
                            {
                                float csharp2cuda_temp_153 = (b)[index];
#line 946 "StatisticsModule.cs"
                                float csharp2cuda_temp_154 = (b)[csharp2cuda_i32_sub(index, 1)];
#line 946 "StatisticsModule.cs"
                                if (((csharp2cuda_temp_153) <= (csharp2cuda_temp_154)))
                                {
                                    int* csharp2cuda_temp_155 = &((output)->valid);
#line 948 "StatisticsModule.cs"
                                    (*(csharp2cuda_temp_155) = 0);
                                    break;
#line 947 "StatisticsModule.cs"
                                }
#line 945 "StatisticsModule.cs"
                            }
#line 944 "StatisticsModule.cs"
                            int* csharp2cuda_temp_151 = &(index);
#line 944 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_151));
#line 944 "StatisticsModule.cs"
                        }
#line 944 "StatisticsModule.cs"
                    }
#line 952 "StatisticsModule.cs"
                    {
#line 952 "StatisticsModule.cs"
                        int index = 0;
#line 952 "StatisticsModule.cs"
                        while (true)
#line 952 "StatisticsModule.cs"
                        {
#line 952 "StatisticsModule.cs"
                            bool csharp2cuda_temp_157 = (output)->valid;
#line 952 "StatisticsModule.cs"
                            bool csharp2cuda_temp_158;
#line 952 "StatisticsModule.cs"
                            if (csharp2cuda_temp_157)
#line 952 "StatisticsModule.cs"
                            {
#line 952 "StatisticsModule.cs"
                                int csharp2cuda_temp_159 = (output)->count;
#line 952 "StatisticsModule.cs"
                                csharp2cuda_temp_158 = ((index) < (csharp2cuda_temp_159));
#line 952 "StatisticsModule.cs"
                            }
#line 952 "StatisticsModule.cs"
                            else
#line 952 "StatisticsModule.cs"
                            {
#line 952 "StatisticsModule.cs"
                                csharp2cuda_temp_158 = false;
#line 952 "StatisticsModule.cs"
                            }
#line 952 "StatisticsModule.cs"
                            if (!(csharp2cuda_temp_158))
#line 952 "StatisticsModule.cs"
                                break;
                            float* csharp2cuda_temp_160 = &((result)[index]);
#line 953 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_160) = 0.0f);
#line 952 "StatisticsModule.cs"
                            int* csharp2cuda_temp_156 = &(index);
#line 952 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_156));
#line 952 "StatisticsModule.cs"
                        }
#line 952 "StatisticsModule.cs"
                    }
#line 954 "StatisticsModule.cs"
                    {
#line 954 "StatisticsModule.cs"
                        int value_index = 0;
#line 954 "StatisticsModule.cs"
                        while (true)
#line 954 "StatisticsModule.cs"
                        {
#line 954 "StatisticsModule.cs"
                            bool csharp2cuda_temp_162 = (output)->valid;
#line 954 "StatisticsModule.cs"
                            bool csharp2cuda_temp_163;
#line 954 "StatisticsModule.cs"
                            if (csharp2cuda_temp_162)
#line 954 "StatisticsModule.cs"
                            {
#line 954 "StatisticsModule.cs"
                                int csharp2cuda_temp_164 = (first)->count;
#line 954 "StatisticsModule.cs"
                                csharp2cuda_temp_163 = ((value_index) < (csharp2cuda_temp_164));
#line 954 "StatisticsModule.cs"
                            }
#line 954 "StatisticsModule.cs"
                            else
#line 954 "StatisticsModule.cs"
                            {
#line 954 "StatisticsModule.cs"
                                csharp2cuda_temp_163 = false;
#line 954 "StatisticsModule.cs"
                            }
#line 954 "StatisticsModule.cs"
                            if (!(csharp2cuda_temp_163))
#line 954 "StatisticsModule.cs"
                                break;
                            {
                                int lower = 0;
                                int upper = (second)->count;
                                while (true)
#line 958 "StatisticsModule.cs"
                                {
#line 958 "StatisticsModule.cs"
                                    if (!(((lower) < (upper))))
#line 958 "StatisticsModule.cs"
                                        break;
                                    {
                                        int csharp2cuda_temp_165 = csharp2cuda_i32_div(csharp2cuda_i32_sub(upper, lower), 2);
#line 960 "StatisticsModule.cs"
                                        int middle = csharp2cuda_i32_add(lower, csharp2cuda_temp_165);
                                        float csharp2cuda_temp_166 = (a)[value_index];
#line 961 "StatisticsModule.cs"
                                        float csharp2cuda_temp_167 = (b)[middle];
#line 961 "StatisticsModule.cs"
                                        if (((csharp2cuda_temp_166) <= (csharp2cuda_temp_167)))
#line 961 "StatisticsModule.cs"
                                        {
                                            int* csharp2cuda_temp_168 = &(upper);
#line 962 "StatisticsModule.cs"
                                            (*(csharp2cuda_temp_168) = middle);
#line 961 "StatisticsModule.cs"
                                        }
#line 961 "StatisticsModule.cs"
                                        else
#line 961 "StatisticsModule.cs"
                                        {
#line 964 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_169 = &(lower);
#line 964 "StatisticsModule.cs"
                                            (*(csharp2cuda_temp_169) = csharp2cuda_i32_add(middle, 1));
#line 961 "StatisticsModule.cs"
                                        }
#line 959 "StatisticsModule.cs"
                                    }
#line 958 "StatisticsModule.cs"
                                }
#line 966 "StatisticsModule.cs"
                                float* csharp2cuda_temp_170 = &((result)[lower]);
#line 966 "StatisticsModule.cs"
                                float csharp2cuda_temp_171 = *(csharp2cuda_temp_170);
#line 966 "StatisticsModule.cs"
                                (*(csharp2cuda_temp_170) = __fadd_rn(csharp2cuda_temp_171, 1.0f));
#line 955 "StatisticsModule.cs"
                            }
#line 954 "StatisticsModule.cs"
                            int* csharp2cuda_temp_161 = &(value_index);
#line 954 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_161));
#line 954 "StatisticsModule.cs"
                        }
#line 954 "StatisticsModule.cs"
                    }
#line 968 "StatisticsModule.cs"
                    break;
#line 941 "StatisticsModule.cs"
                }
#line 970 "StatisticsModule.cs"
            case 5:
                {
                    int csharp2cuda_temp_172 = (first)->count;
#line 972 "StatisticsModule.cs"
                    bool csharp2cuda_temp_173;
#line 972 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_172) <= (0))))
#line 972 "StatisticsModule.cs"
                    {
#line 972 "StatisticsModule.cs"
                        csharp2cuda_temp_173 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 972 "StatisticsModule.cs"
                    }
#line 972 "StatisticsModule.cs"
                    else
#line 972 "StatisticsModule.cs"
                    {
#line 972 "StatisticsModule.cs"
                        csharp2cuda_temp_173 = true;
#line 972 "StatisticsModule.cs"
                    }
#line 972 "StatisticsModule.cs"
                    if (csharp2cuda_temp_173)
                    {
                        int* csharp2cuda_temp_174 = &((output)->valid);
#line 974 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_174) = 0);
                        break;
#line 973 "StatisticsModule.cs"
                    }
#line 977 "StatisticsModule.cs"
                    int csharp2cuda_temp_175 = (first)->count;
#line 977 "StatisticsModule.cs"
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_175, scratch, false);
                    float* csharp2cuda_temp_176 = &((output)->scalar_value);
                    int csharp2cuda_temp_177 = (first)->count;
#line 979 "StatisticsModule.cs"
                    float csharp2cuda_temp_178 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_177, 0.75f);
                    int csharp2cuda_temp_179 = (first)->count;
#line 980 "StatisticsModule.cs"
                    float csharp2cuda_temp_180 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_179, 0.25f);
#line 978 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_176) = __fsub_rn(csharp2cuda_temp_178, csharp2cuda_temp_180));
#line 981 "StatisticsModule.cs"
                    break;
#line 971 "StatisticsModule.cs"
                }
#line 983 "StatisticsModule.cs"
            case 6:
                {
                    int csharp2cuda_temp_181 = (first)->count;
#line 985 "StatisticsModule.cs"
                    int csharp2cuda_temp_182 = (second)->count;
#line 985 "StatisticsModule.cs"
                    bool csharp2cuda_temp_183;
#line 985 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_181) != (csharp2cuda_temp_182))))
#line 985 "StatisticsModule.cs"
                    {
#line 985 "StatisticsModule.cs"
                        int csharp2cuda_temp_184 = (first)->count;
#line 985 "StatisticsModule.cs"
                        bool csharp2cuda_temp_185;
#line 985 "StatisticsModule.cs"
                        if (((csharp2cuda_temp_184) > (24)))
#line 985 "StatisticsModule.cs"
                        {
#line 985 "StatisticsModule.cs"
                            csharp2cuda_temp_185 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 985 "StatisticsModule.cs"
                        }
#line 985 "StatisticsModule.cs"
                        else
#line 985 "StatisticsModule.cs"
                        {
#line 985 "StatisticsModule.cs"
                            csharp2cuda_temp_185 = false;
#line 985 "StatisticsModule.cs"
                        }
#line 985 "StatisticsModule.cs"
                        csharp2cuda_temp_183 = csharp2cuda_temp_185;
#line 985 "StatisticsModule.cs"
                    }
#line 985 "StatisticsModule.cs"
                    else
#line 985 "StatisticsModule.cs"
                    {
#line 985 "StatisticsModule.cs"
                        csharp2cuda_temp_183 = true;
#line 985 "StatisticsModule.cs"
                    }
#line 985 "StatisticsModule.cs"
                    if (csharp2cuda_temp_183)
                    {
                        int* csharp2cuda_temp_186 = &((output)->valid);
#line 987 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_186) = 0);
                        break;
#line 986 "StatisticsModule.cs"
                    }
#line 990 "StatisticsModule.cs"
                    bool finite_operands = true;
                    {
#line 991 "StatisticsModule.cs"
                        int index = 0;
#line 991 "StatisticsModule.cs"
                        while (true)
#line 991 "StatisticsModule.cs"
                        {
#line 991 "StatisticsModule.cs"
                            int csharp2cuda_temp_188 = (first)->count;
#line 991 "StatisticsModule.cs"
                            if (!(((index) < (csharp2cuda_temp_188))))
#line 991 "StatisticsModule.cs"
                                break;
                            bool* csharp2cuda_temp_189 = &(finite_operands);
#line 992 "StatisticsModule.cs"
                            bool csharp2cuda_temp_190;
#line 992 "StatisticsModule.cs"
                            if (finite_operands)
#line 992 "StatisticsModule.cs"
                            {
#line 992 "StatisticsModule.cs"
                                float csharp2cuda_temp_191 = (a)[index];
#line 992 "StatisticsModule.cs"
                                csharp2cuda_temp_190 = isfinite(csharp2cuda_temp_191);
#line 992 "StatisticsModule.cs"
                            }
#line 992 "StatisticsModule.cs"
                            else
#line 992 "StatisticsModule.cs"
                            {
#line 992 "StatisticsModule.cs"
                                csharp2cuda_temp_190 = false;
#line 992 "StatisticsModule.cs"
                            }
#line 992 "StatisticsModule.cs"
                            bool csharp2cuda_temp_192;
#line 992 "StatisticsModule.cs"
                            if (csharp2cuda_temp_190)
#line 992 "StatisticsModule.cs"
                            {
#line 992 "StatisticsModule.cs"
                                float csharp2cuda_temp_193 = (b)[index];
#line 992 "StatisticsModule.cs"
                                csharp2cuda_temp_192 = isfinite(csharp2cuda_temp_193);
#line 992 "StatisticsModule.cs"
                            }
#line 992 "StatisticsModule.cs"
                            else
#line 992 "StatisticsModule.cs"
                            {
#line 992 "StatisticsModule.cs"
                                csharp2cuda_temp_192 = false;
#line 992 "StatisticsModule.cs"
                            }
#line 992 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_189) = csharp2cuda_temp_192);
#line 991 "StatisticsModule.cs"
                            int* csharp2cuda_temp_187 = &(index);
#line 991 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_187));
#line 991 "StatisticsModule.cs"
                        }
#line 991 "StatisticsModule.cs"
                    }
#line 993 "StatisticsModule.cs"
                    bool csharp2cuda_temp_194;
#line 993 "StatisticsModule.cs"
                    if (!((!(finite_operands))))
#line 993 "StatisticsModule.cs"
                    {
                        int csharp2cuda_temp_195 = (first)->count;
#line 994 "StatisticsModule.cs"
                        float* csharp2cuda_temp_196 = &((output)->scalar_value);
#line 994 "StatisticsModule.cs"
                        bool csharp2cuda_temp_197 = mathblocks_statistics_kendall_value(a, b, csharp2cuda_temp_195, scratch, 1, csharp2cuda_temp_196);
#line 993 "StatisticsModule.cs"
                        csharp2cuda_temp_194 = (!(csharp2cuda_temp_197));
#line 993 "StatisticsModule.cs"
                    }
#line 993 "StatisticsModule.cs"
                    else
#line 993 "StatisticsModule.cs"
                    {
#line 993 "StatisticsModule.cs"
                        csharp2cuda_temp_194 = true;
#line 993 "StatisticsModule.cs"
                    }
#line 993 "StatisticsModule.cs"
                    if (csharp2cuda_temp_194)
#line 993 "StatisticsModule.cs"
                    {
#line 995 "StatisticsModule.cs"
                        int* csharp2cuda_temp_198 = &((output)->valid);
#line 995 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_198) = 0);
#line 993 "StatisticsModule.cs"
                    }
#line 996 "StatisticsModule.cs"
                    break;
#line 984 "StatisticsModule.cs"
                }
#line 998 "StatisticsModule.cs"
            case 7:
#line 998 "StatisticsModule.cs"
            case 8:
#line 998 "StatisticsModule.cs"
            case 9:
#line 998 "StatisticsModule.cs"
            case 11:
#line 998 "StatisticsModule.cs"
            case 12:
#line 998 "StatisticsModule.cs"
            case 20:
#line 1004 "StatisticsModule.cs"
                {
                    int csharp2cuda_temp_199 = (first)->count;
#line 1005 "StatisticsModule.cs"
                    bool csharp2cuda_temp_200;
#line 1005 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_199) <= (0))))
#line 1005 "StatisticsModule.cs"
                    {
#line 1005 "StatisticsModule.cs"
                        int csharp2cuda_temp_201 = (first)->count;
#line 1005 "StatisticsModule.cs"
                        int csharp2cuda_temp_202 = (second)->count;
#line 1005 "StatisticsModule.cs"
                        csharp2cuda_temp_200 = ((csharp2cuda_temp_201) != (csharp2cuda_temp_202));
#line 1005 "StatisticsModule.cs"
                    }
#line 1005 "StatisticsModule.cs"
                    else
#line 1005 "StatisticsModule.cs"
                    {
#line 1005 "StatisticsModule.cs"
                        csharp2cuda_temp_200 = true;
#line 1005 "StatisticsModule.cs"
                    }
#line 1005 "StatisticsModule.cs"
                    if (csharp2cuda_temp_200)
                    {
                        int* csharp2cuda_temp_203 = &((output)->valid);
#line 1007 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_203) = 0);
                        break;
#line 1006 "StatisticsModule.cs"
                    }
#line 1010 "StatisticsModule.cs"
                    bool csharp2cuda_temp_204;
#line 1010 "StatisticsModule.cs"
                    if (!(((opcode) == (12))))
#line 1010 "StatisticsModule.cs"
                    {
#line 1010 "StatisticsModule.cs"
                        csharp2cuda_temp_204 = ((opcode) == (20));
#line 1010 "StatisticsModule.cs"
                    }
#line 1010 "StatisticsModule.cs"
                    else
#line 1010 "StatisticsModule.cs"
                    {
#line 1010 "StatisticsModule.cs"
                        csharp2cuda_temp_204 = true;
#line 1010 "StatisticsModule.cs"
                    }
#line 1010 "StatisticsModule.cs"
                    if (csharp2cuda_temp_204)
                    {
                        int csharp2cuda_temp_205 = (first)->count;
#line 1012 "StatisticsModule.cs"
                        float covariance = mathblocks_statistics_population_covariance(a, b, csharp2cuda_temp_205);
                        float* csharp2cuda_temp_206 = &((output)->scalar_value);
#line 1013 "StatisticsModule.cs"
                        float csharp2cuda_temp_207;
#line 1013 "StatisticsModule.cs"
                        if (((opcode) == (12)))
#line 1013 "StatisticsModule.cs"
                        {
#line 1013 "StatisticsModule.cs"
                            csharp2cuda_temp_207 = covariance;
#line 1013 "StatisticsModule.cs"
                        }
#line 1013 "StatisticsModule.cs"
                        else
#line 1013 "StatisticsModule.cs"
                        {
#line 1015 "StatisticsModule.cs"
                            int csharp2cuda_temp_208 = (first)->count;
#line 1015 "StatisticsModule.cs"
                            int csharp2cuda_temp_209 = (first)->count;
#line 1013 "StatisticsModule.cs"
                            csharp2cuda_temp_207 = __fdiv_rn(__fmul_rn(covariance, ((float)(csharp2cuda_temp_208))), __fsub_rn(((float)(csharp2cuda_temp_209)), 1.0f));
#line 1013 "StatisticsModule.cs"
                        }
#line 1013 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_206) = csharp2cuda_temp_207);
#line 1011 "StatisticsModule.cs"
                    }
#line 1010 "StatisticsModule.cs"
                    else
#line 1010 "StatisticsModule.cs"
                    {
#line 1017 "StatisticsModule.cs"
                        if (((opcode) == (9)))
                        {
                            float* csharp2cuda_temp_210 = &((output)->scalar_value);
#line 1019 "StatisticsModule.cs"
                            int csharp2cuda_temp_211 = (first)->count;
#line 1019 "StatisticsModule.cs"
                            float csharp2cuda_temp_212 = mathblocks_statistics_linear_slope(a, b, csharp2cuda_temp_211);
#line 1019 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_210) = csharp2cuda_temp_212);
#line 1018 "StatisticsModule.cs"
                        }
#line 1017 "StatisticsModule.cs"
                        else
#line 1017 "StatisticsModule.cs"
                        {
#line 1021 "StatisticsModule.cs"
                            if (((opcode) == (7)))
                            {
                                float* csharp2cuda_temp_213 = &((output)->scalar_value);
#line 1023 "StatisticsModule.cs"
                                int csharp2cuda_temp_214 = (first)->count;
#line 1023 "StatisticsModule.cs"
                                float csharp2cuda_temp_215 = mathblocks_statistics_linear_intercept(a, b, csharp2cuda_temp_214);
#line 1023 "StatisticsModule.cs"
                                (*(csharp2cuda_temp_213) = csharp2cuda_temp_215);
#line 1022 "StatisticsModule.cs"
                            }
#line 1021 "StatisticsModule.cs"
                            else
#line 1026 "StatisticsModule.cs"
                            {
                                int csharp2cuda_temp_216 = (first)->count;
#line 1027 "StatisticsModule.cs"
                                float correlation = mathblocks_statistics_pearson(a, b, csharp2cuda_temp_216);
                                float* csharp2cuda_temp_217 = &((output)->scalar_value);
#line 1028 "StatisticsModule.cs"
                                float csharp2cuda_temp_218;
#line 1028 "StatisticsModule.cs"
                                if (((opcode) == (8)))
#line 1028 "StatisticsModule.cs"
                                {
#line 1028 "StatisticsModule.cs"
                                    csharp2cuda_temp_218 = __fmul_rn(correlation, correlation);
#line 1028 "StatisticsModule.cs"
                                }
#line 1028 "StatisticsModule.cs"
                                else
#line 1028 "StatisticsModule.cs"
                                {
#line 1028 "StatisticsModule.cs"
                                    csharp2cuda_temp_218 = correlation;
#line 1028 "StatisticsModule.cs"
                                }
#line 1028 "StatisticsModule.cs"
                                (*(csharp2cuda_temp_217) = csharp2cuda_temp_218);
#line 1026 "StatisticsModule.cs"
                            }
#line 1017 "StatisticsModule.cs"
                        }
#line 1010 "StatisticsModule.cs"
                    }
#line 1030 "StatisticsModule.cs"
                    break;
#line 1004 "StatisticsModule.cs"
                }
#line 1032 "StatisticsModule.cs"
            case 10:
                {
                    int csharp2cuda_temp_219 = (first)->count;
#line 1034 "StatisticsModule.cs"
                    bool csharp2cuda_temp_220;
#line 1034 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_219) <= (0))))
#line 1034 "StatisticsModule.cs"
                    {
#line 1034 "StatisticsModule.cs"
                        csharp2cuda_temp_220 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 1034 "StatisticsModule.cs"
                    }
#line 1034 "StatisticsModule.cs"
                    else
#line 1034 "StatisticsModule.cs"
                    {
#line 1034 "StatisticsModule.cs"
                        csharp2cuda_temp_220 = true;
#line 1034 "StatisticsModule.cs"
                    }
#line 1034 "StatisticsModule.cs"
                    if (csharp2cuda_temp_220)
                    {
                        int* csharp2cuda_temp_221 = &((output)->valid);
#line 1036 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_221) = 0);
                        break;
#line 1035 "StatisticsModule.cs"
                    }
#line 1039 "StatisticsModule.cs"
                    float* sorted = scratch;
                    int csharp2cuda_temp_222 = (first)->count;
#line 1040 "StatisticsModule.cs"
                    float* deviations = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_222);
                    int csharp2cuda_temp_223 = (first)->count;
#line 1041 "StatisticsModule.cs"
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_223, sorted, false);
                    int csharp2cuda_temp_224 = (first)->count;
#line 1042 "StatisticsModule.cs"
                    float median = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_224, 0.5f);
                    {
#line 1043 "StatisticsModule.cs"
                        int index = 0;
#line 1043 "StatisticsModule.cs"
                        while (true)
#line 1043 "StatisticsModule.cs"
                        {
#line 1043 "StatisticsModule.cs"
                            int csharp2cuda_temp_226 = (first)->count;
#line 1043 "StatisticsModule.cs"
                            if (!(((index) < (csharp2cuda_temp_226))))
#line 1043 "StatisticsModule.cs"
                                break;
                            float* csharp2cuda_temp_227 = &((deviations)[index]);
#line 1044 "StatisticsModule.cs"
                            float csharp2cuda_temp_228 = (a)[index];
#line 1044 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_227) = fabsf(__fsub_rn(csharp2cuda_temp_228, median)));
#line 1043 "StatisticsModule.cs"
                            int* csharp2cuda_temp_225 = &(index);
#line 1043 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_225));
#line 1043 "StatisticsModule.cs"
                        }
#line 1043 "StatisticsModule.cs"
                    }
#line 1045 "StatisticsModule.cs"
                    int csharp2cuda_temp_229 = (first)->count;
#line 1045 "StatisticsModule.cs"
                    mathblocks_statistics_sort_copy(deviations, csharp2cuda_temp_229, sorted, false);
                    float* csharp2cuda_temp_230 = &((output)->scalar_value);
#line 1046 "StatisticsModule.cs"
                    int csharp2cuda_temp_231 = (first)->count;
#line 1046 "StatisticsModule.cs"
                    float csharp2cuda_temp_232 = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_231, 0.5f);
#line 1046 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_230) = csharp2cuda_temp_232);
                    break;
#line 1033 "StatisticsModule.cs"
                }
#line 1049 "StatisticsModule.cs"
            case 13:
#line 1049 "StatisticsModule.cs"
            case 14:
#line 1049 "StatisticsModule.cs"
                {
#line 1053 "StatisticsModule.cs"
                    int csharp2cuda_temp_233 = (first)->count;
#line 1055 "StatisticsModule.cs"
                    float* csharp2cuda_temp_234 = &((output)->scalar_value);
#line 1051 "StatisticsModule.cs"
                    bool csharp2cuda_temp_235 = mathblocks_statistics_shape_moment_value(a, csharp2cuda_temp_233, ((opcode) == (13)), csharp2cuda_temp_234);
#line 1051 "StatisticsModule.cs"
                    if ((!(csharp2cuda_temp_235)))
#line 1051 "StatisticsModule.cs"
                    {
#line 1056 "StatisticsModule.cs"
                        int* csharp2cuda_temp_236 = &((output)->valid);
#line 1056 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_236) = 0);
#line 1051 "StatisticsModule.cs"
                    }
#line 1057 "StatisticsModule.cs"
                    break;
#line 1049 "StatisticsModule.cs"
                }
#line 1058 "StatisticsModule.cs"
            case 15:
#line 1058 "StatisticsModule.cs"
            case 16:
#line 1058 "StatisticsModule.cs"
            case 21:
#line 1058 "StatisticsModule.cs"
            case 22:
#line 1062 "StatisticsModule.cs"
                {
                    int csharp2cuda_temp_237 = (first)->count;
#line 1063 "StatisticsModule.cs"
                    if (((csharp2cuda_temp_237) <= (0)))
                    {
                        int* csharp2cuda_temp_238 = &((output)->valid);
#line 1065 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_238) = 0);
                        break;
#line 1064 "StatisticsModule.cs"
                    }
#line 1068 "StatisticsModule.cs"
                    bool csharp2cuda_temp_239;
#line 1068 "StatisticsModule.cs"
                    if (!(((opcode) == (15))))
#line 1068 "StatisticsModule.cs"
                    {
#line 1068 "StatisticsModule.cs"
                        csharp2cuda_temp_239 = ((opcode) == (21));
#line 1068 "StatisticsModule.cs"
                    }
#line 1068 "StatisticsModule.cs"
                    else
#line 1068 "StatisticsModule.cs"
                    {
#line 1068 "StatisticsModule.cs"
                        csharp2cuda_temp_239 = true;
#line 1068 "StatisticsModule.cs"
                    }
#line 1068 "StatisticsModule.cs"
                    if (csharp2cuda_temp_239)
                    {
                        float* csharp2cuda_temp_240 = &((output)->scalar_value);
#line 1070 "StatisticsModule.cs"
                        int csharp2cuda_temp_241 = (first)->count;
#line 1070 "StatisticsModule.cs"
                        float csharp2cuda_temp_242 = mathblocks_statistics_standard_deviation(a, csharp2cuda_temp_241, ((opcode) == (21)));
#line 1070 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_240) = csharp2cuda_temp_242);
                        break;
#line 1069 "StatisticsModule.cs"
                    }
#line 1073 "StatisticsModule.cs"
                    float* csharp2cuda_temp_243 = &((output)->scalar_value);
#line 1073 "StatisticsModule.cs"
                    int csharp2cuda_temp_244 = (first)->count;
#line 1073 "StatisticsModule.cs"
                    float csharp2cuda_temp_245 = mathblocks_statistics_variance(a, csharp2cuda_temp_244, ((opcode) == (22)));
#line 1073 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_243) = csharp2cuda_temp_245);
                    break;
#line 1062 "StatisticsModule.cs"
                }
#line 1076 "StatisticsModule.cs"
            case 17:
                {
                    int csharp2cuda_temp_246 = (first)->count;
#line 1078 "StatisticsModule.cs"
                    bool csharp2cuda_temp_247;
#line 1078 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_246) <= (0))))
#line 1078 "StatisticsModule.cs"
                    {
#line 1078 "StatisticsModule.cs"
                        csharp2cuda_temp_247 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 1078 "StatisticsModule.cs"
                    }
#line 1078 "StatisticsModule.cs"
                    else
#line 1078 "StatisticsModule.cs"
                    {
#line 1078 "StatisticsModule.cs"
                        csharp2cuda_temp_247 = true;
#line 1078 "StatisticsModule.cs"
                    }
#line 1078 "StatisticsModule.cs"
                    if (csharp2cuda_temp_247)
                    {
                        int* csharp2cuda_temp_248 = &((output)->valid);
#line 1080 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_248) = 0);
                        break;
#line 1079 "StatisticsModule.cs"
                    }
#line 1083 "StatisticsModule.cs"
                    float* csharp2cuda_temp_249 = &((output)->scalar_value);
#line 1083 "StatisticsModule.cs"
                    int csharp2cuda_temp_250 = (first)->count;
#line 1083 "StatisticsModule.cs"
                    float csharp2cuda_temp_251 = mathblocks_statistics_pseudomedian(a, csharp2cuda_temp_250, scratch);
#line 1083 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_249) = csharp2cuda_temp_251);
                    break;
#line 1077 "StatisticsModule.cs"
                }
#line 1086 "StatisticsModule.cs"
            case 19:
#line 1086 "StatisticsModule.cs"
                {
                    float* csharp2cuda_temp_252 = &((output)->scalar_value);
#line 1087 "StatisticsModule.cs"
                    int csharp2cuda_temp_253 = (first)->count;
#line 1087 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_252) = mathblocks_root_mean_square(a, csharp2cuda_temp_253));
                    break;
#line 1086 "StatisticsModule.cs"
                }
#line 1089 "StatisticsModule.cs"
            case 23:
                {
                    int csharp2cuda_temp_254 = (first)->count;
#line 1091 "StatisticsModule.cs"
                    bool csharp2cuda_temp_255;
#line 1091 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_254) <= (0))))
#line 1091 "StatisticsModule.cs"
                    {
#line 1091 "StatisticsModule.cs"
                        int csharp2cuda_temp_256 = (first)->count;
#line 1091 "StatisticsModule.cs"
                        int csharp2cuda_temp_257 = (second)->count;
#line 1091 "StatisticsModule.cs"
                        csharp2cuda_temp_255 = ((csharp2cuda_temp_256) != (csharp2cuda_temp_257));
#line 1091 "StatisticsModule.cs"
                    }
#line 1091 "StatisticsModule.cs"
                    else
#line 1091 "StatisticsModule.cs"
                    {
#line 1091 "StatisticsModule.cs"
                        csharp2cuda_temp_255 = true;
#line 1091 "StatisticsModule.cs"
                    }
#line 1091 "StatisticsModule.cs"
                    bool csharp2cuda_temp_258;
#line 1091 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_255))
#line 1091 "StatisticsModule.cs"
                    {
#line 1091 "StatisticsModule.cs"
                        csharp2cuda_temp_258 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 1091 "StatisticsModule.cs"
                    }
#line 1091 "StatisticsModule.cs"
                    else
#line 1091 "StatisticsModule.cs"
                    {
#line 1091 "StatisticsModule.cs"
                        csharp2cuda_temp_258 = true;
#line 1091 "StatisticsModule.cs"
                    }
#line 1091 "StatisticsModule.cs"
                    if (csharp2cuda_temp_258)
                    {
                        int* csharp2cuda_temp_259 = &((output)->valid);
#line 1093 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_259) = 0);
                        break;
#line 1092 "StatisticsModule.cs"
                    }
#line 1097 "StatisticsModule.cs"
                    float* left_ranks = scratch;
                    int csharp2cuda_temp_260 = (first)->count;
#line 1098 "StatisticsModule.cs"
                    float* right_ranks = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_260);
                    int csharp2cuda_temp_261 = (first)->count;
#line 1099 "StatisticsModule.cs"
                    int* order = ((int*)(csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(2, csharp2cuda_temp_261))));
                    int csharp2cuda_temp_262 = (first)->count;
#line 1100 "StatisticsModule.cs"
                    int csharp2cuda_temp_263 = (first)->count;
#line 1100 "StatisticsModule.cs"
                    mathblocks_statistics_sorted_ranks(a, csharp2cuda_temp_262, left_ranks, order, csharp2cuda_pointer_add(order, csharp2cuda_temp_263));
                    int csharp2cuda_temp_264 = (first)->count;
#line 1101 "StatisticsModule.cs"
                    int csharp2cuda_temp_265 = (first)->count;
#line 1101 "StatisticsModule.cs"
                    mathblocks_statistics_sorted_ranks(b, csharp2cuda_temp_264, right_ranks, order, csharp2cuda_pointer_add(order, csharp2cuda_temp_265));
                    float* csharp2cuda_temp_266 = &((output)->scalar_value);
#line 1105 "StatisticsModule.cs"
                    int csharp2cuda_temp_267 = (first)->count;
#line 1102 "StatisticsModule.cs"
                    float csharp2cuda_temp_268 = mathblocks_statistics_pearson(left_ranks, right_ranks, csharp2cuda_temp_267);
#line 1102 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_266) = csharp2cuda_temp_268);
#line 1106 "StatisticsModule.cs"
                    break;
#line 1090 "StatisticsModule.cs"
                }
#line 1108 "StatisticsModule.cs"
            case 24:
                {
                    int csharp2cuda_temp_269 = (first)->count;
#line 1110 "StatisticsModule.cs"
                    int csharp2cuda_temp_270 = (second)->count;
#line 1110 "StatisticsModule.cs"
                    bool csharp2cuda_temp_271;
#line 1110 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_269) != (csharp2cuda_temp_270))))
#line 1110 "StatisticsModule.cs"
                    {
#line 1110 "StatisticsModule.cs"
                        csharp2cuda_temp_271 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 1110 "StatisticsModule.cs"
                    }
#line 1110 "StatisticsModule.cs"
                    else
#line 1110 "StatisticsModule.cs"
                    {
#line 1110 "StatisticsModule.cs"
                        csharp2cuda_temp_271 = true;
#line 1110 "StatisticsModule.cs"
                    }
#line 1110 "StatisticsModule.cs"
                    if (csharp2cuda_temp_271)
                    {
                        int* csharp2cuda_temp_272 = &((output)->valid);
#line 1112 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_272) = 0);
                        break;
#line 1111 "StatisticsModule.cs"
                    }
#line 1115 "StatisticsModule.cs"
                    int csharp2cuda_temp_273 = (first)->count;
#line 1115 "StatisticsModule.cs"
                    int count = mathblocks_statistics_pair_slopes(a, b, csharp2cuda_temp_273, scratch);
                    if (((count) <= (0)))
#line 1116 "StatisticsModule.cs"
                    {
                        int* csharp2cuda_temp_274 = &((output)->valid);
#line 1117 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_274) = 0);
#line 1116 "StatisticsModule.cs"
                    }
#line 1116 "StatisticsModule.cs"
                    else
#line 1116 "StatisticsModule.cs"
                    {
#line 1119 "StatisticsModule.cs"
                        float* csharp2cuda_temp_275 = &((output)->scalar_value);
#line 1119 "StatisticsModule.cs"
                        float csharp2cuda_temp_276 = mathblocks_statistics_median(scratch, count);
#line 1119 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_275) = csharp2cuda_temp_276);
#line 1116 "StatisticsModule.cs"
                    }
#line 1120 "StatisticsModule.cs"
                    break;
#line 1109 "StatisticsModule.cs"
                }
#line 1122 "StatisticsModule.cs"
            case 25:
#line 1122 "StatisticsModule.cs"
            case 26:
#line 1124 "StatisticsModule.cs"
                int csharp2cuda_temp_277 = (first)->count;
#line 1124 "StatisticsModule.cs"
                int csharp2cuda_temp_278 = (second)->count;
#line 1124 "StatisticsModule.cs"
                bool csharp2cuda_temp_279;
#line 1124 "StatisticsModule.cs"
                if (!(((csharp2cuda_temp_277) != (csharp2cuda_temp_278))))
#line 1124 "StatisticsModule.cs"
                {
#line 1128 "StatisticsModule.cs"
                    int csharp2cuda_temp_280 = (first)->count;
                    int csharp2cuda_temp_281 = (second)->count;
#line 1131 "StatisticsModule.cs"
                    float* csharp2cuda_temp_282 = &((output)->scalar_value);
#line 1125 "StatisticsModule.cs"
                    bool csharp2cuda_temp_283 = mathblocks_statistics_weighted_value(a, b, csharp2cuda_temp_280, csharp2cuda_temp_281, ((opcode) == (26)), csharp2cuda_temp_282);
#line 1124 "StatisticsModule.cs"
                    csharp2cuda_temp_279 = (!(csharp2cuda_temp_283));
#line 1124 "StatisticsModule.cs"
                }
#line 1124 "StatisticsModule.cs"
                else
#line 1124 "StatisticsModule.cs"
                {
#line 1124 "StatisticsModule.cs"
                    csharp2cuda_temp_279 = true;
#line 1124 "StatisticsModule.cs"
                }
#line 1124 "StatisticsModule.cs"
                if (csharp2cuda_temp_279)
#line 1124 "StatisticsModule.cs"
                {
#line 1132 "StatisticsModule.cs"
                    int* csharp2cuda_temp_284 = &((output)->valid);
#line 1132 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_284) = 0);
#line 1124 "StatisticsModule.cs"
                }
#line 1133 "StatisticsModule.cs"
                break;
#line 847 "StatisticsModule.cs"
        }
#line 1135 "StatisticsModule.cs"
        bool csharp2cuda_temp_285 = (output)->valid;
#line 1135 "StatisticsModule.cs"
        bool csharp2cuda_temp_286;
#line 1135 "StatisticsModule.cs"
        if (csharp2cuda_temp_285)
#line 1135 "StatisticsModule.cs"
        {
#line 1135 "StatisticsModule.cs"
            csharp2cuda_temp_286 = ((opcode) != (2));
#line 1135 "StatisticsModule.cs"
        }
#line 1135 "StatisticsModule.cs"
        else
#line 1135 "StatisticsModule.cs"
        {
#line 1135 "StatisticsModule.cs"
            csharp2cuda_temp_286 = false;
#line 1135 "StatisticsModule.cs"
        }
#line 1135 "StatisticsModule.cs"
        bool csharp2cuda_temp_287;
#line 1135 "StatisticsModule.cs"
        if (csharp2cuda_temp_286)
#line 1135 "StatisticsModule.cs"
        {
#line 1135 "StatisticsModule.cs"
            csharp2cuda_temp_287 = ((opcode) != (4));
#line 1135 "StatisticsModule.cs"
        }
#line 1135 "StatisticsModule.cs"
        else
#line 1135 "StatisticsModule.cs"
        {
#line 1135 "StatisticsModule.cs"
            csharp2cuda_temp_287 = false;
#line 1135 "StatisticsModule.cs"
        }
#line 1135 "StatisticsModule.cs"
        bool csharp2cuda_temp_288;
#line 1135 "StatisticsModule.cs"
        if (csharp2cuda_temp_287)
#line 1135 "StatisticsModule.cs"
        {
#line 1135 "StatisticsModule.cs"
            float csharp2cuda_temp_289 = (output)->scalar_value;
#line 1135 "StatisticsModule.cs"
            csharp2cuda_temp_288 = (!(isfinite(csharp2cuda_temp_289)));
#line 1135 "StatisticsModule.cs"
        }
#line 1135 "StatisticsModule.cs"
        else
#line 1135 "StatisticsModule.cs"
        {
#line 1135 "StatisticsModule.cs"
            csharp2cuda_temp_288 = false;
#line 1135 "StatisticsModule.cs"
        }
#line 1135 "StatisticsModule.cs"
        if (csharp2cuda_temp_288)
#line 1135 "StatisticsModule.cs"
        {
            int* csharp2cuda_temp_290 = &((output)->valid);
#line 1136 "StatisticsModule.cs"
            (*(csharp2cuda_temp_290) = 0);
#line 1135 "StatisticsModule.cs"
        }
#line 846 "StatisticsModule.cs"
    }
#line 731 "StatisticsModule.cs"
}

#line 292 "StatisticsModule.cs"
__device__ float mathblocks_statistics_distance_correlation_value(
    float covariance_square,
    float left_variance_square,
    float right_variance_square)
#line 297 "StatisticsModule.cs"
{
    float denominator = mathblocks_square_root(__fmul_rn(left_variance_square, right_variance_square));
    float csharp2cuda_temp_0 = __fdiv_rn(covariance_square, denominator);
#line 299 "StatisticsModule.cs"
    return mathblocks_square_root(csharp2cuda_temp_0);
#line 297 "StatisticsModule.cs"
}

#line 436 "StatisticsModule.cs"
__device__ long long mathblocks_statistics_equal_run_pairs(const float* sorted, int count, int stride)
#line 438 "StatisticsModule.cs"
{
    long long pairs = ((long long)(0));
    int run_start = 0;
    float run_value = (sorted)[0];
    {
#line 442 "StatisticsModule.cs"
        int index = 1;
#line 442 "StatisticsModule.cs"
        while (true)
#line 442 "StatisticsModule.cs"
        {
#line 442 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 442 "StatisticsModule.cs"
                break;
            {
                float current = (sorted)[csharp2cuda_i32_mul(index, stride)];
                if (((current) != (run_value)))
                {
                    long long run = ((long long)(csharp2cuda_i32_sub(index, run_start)));
                    long long* csharp2cuda_temp_1 = &(pairs);
#line 448 "StatisticsModule.cs"
                    long long csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 448 "StatisticsModule.cs"
                    long long csharp2cuda_temp_3 = csharp2cuda_i64_div(csharp2cuda_i64_mul(run, csharp2cuda_i64_sub(run, ((long long)(1)))), ((long long)(2)));
#line 448 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_1) = csharp2cuda_i64_add(csharp2cuda_temp_2, csharp2cuda_temp_3));
                    int* csharp2cuda_temp_4 = &(run_start);
#line 449 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_4) = index);
                    float* csharp2cuda_temp_5 = &(run_value);
#line 450 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_5) = current);
#line 446 "StatisticsModule.cs"
                }
#line 443 "StatisticsModule.cs"
            }
#line 442 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 442 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 442 "StatisticsModule.cs"
        }
#line 442 "StatisticsModule.cs"
    }
#line 453 "StatisticsModule.cs"
    long long last_run = ((long long)(csharp2cuda_i32_sub(count, run_start)));
    long long csharp2cuda_temp_6 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_run, csharp2cuda_i64_sub(last_run, ((long long)(1)))), ((long long)(2)));
#line 454 "StatisticsModule.cs"
    return csharp2cuda_i64_add(pairs, csharp2cuda_temp_6);
#line 438 "StatisticsModule.cs"
}

#line 534 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_kendall_value(
    const float* left_values,
    const float* right_values,
    int count,
    float* scratch,
    int stride,
    float* value)
#line 542 "StatisticsModule.cs"
{
    if (((count) <= (1)))
    {
        float* csharp2cuda_temp_0 = value;
#line 545 "StatisticsModule.cs"
        (*(csharp2cuda_temp_0) = mathblocks_quiet_nan());
        return false;
#line 544 "StatisticsModule.cs"
    }
#line 548 "StatisticsModule.cs"
    int* first_half = ((int*)(scratch));
    int* second_half = csharp2cuda_pointer_add(first_half, csharp2cuda_i32_mul(count, stride));
    int* ordered = mathblocks_stable_pair_index_sort(left_values, right_values, count, first_half, second_half, stride);
    bool ordered_in_first = ((((void*)(ordered))) == (((void*)(first_half))));
    float* csharp2cuda_temp_1;
#line 552 "StatisticsModule.cs"
    if (ordered_in_first)
#line 552 "StatisticsModule.cs"
    {
#line 552 "StatisticsModule.cs"
        csharp2cuda_temp_1 = ((float*)(second_half));
#line 552 "StatisticsModule.cs"
    }
#line 552 "StatisticsModule.cs"
    else
#line 552 "StatisticsModule.cs"
    {
#line 552 "StatisticsModule.cs"
        csharp2cuda_temp_1 = ((float*)(first_half));
#line 552 "StatisticsModule.cs"
    }
#line 552 "StatisticsModule.cs"
    float* y_values = csharp2cuda_temp_1;
    float* csharp2cuda_temp_2;
#line 553 "StatisticsModule.cs"
    if (ordered_in_first)
#line 553 "StatisticsModule.cs"
    {
#line 553 "StatisticsModule.cs"
        csharp2cuda_temp_2 = ((float*)(first_half));
#line 553 "StatisticsModule.cs"
    }
#line 553 "StatisticsModule.cs"
    else
#line 553 "StatisticsModule.cs"
    {
#line 553 "StatisticsModule.cs"
        csharp2cuda_temp_2 = ((float*)(second_half));
#line 553 "StatisticsModule.cs"
    }
#line 553 "StatisticsModule.cs"
    float* y_buffer = csharp2cuda_temp_2;
#line 555 "StatisticsModule.cs"
    long long left_group_pairs = ((long long)(0));
    long long joint_ties = ((long long)(0));
    int x_run_start = 0;
    int joint_run_start = 0;
    int first_item = (ordered)[0];
    float x_run_value = (left_values)[first_item];
    float y_joint_value = (right_values)[first_item];
    float* csharp2cuda_temp_3 = &((y_values)[0]);
#line 562 "StatisticsModule.cs"
    (*(csharp2cuda_temp_3) = y_joint_value);
    {
#line 563 "StatisticsModule.cs"
        int index = 1;
#line 563 "StatisticsModule.cs"
        while (true)
#line 563 "StatisticsModule.cs"
        {
#line 563 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 563 "StatisticsModule.cs"
                break;
            {
                int item = (ordered)[csharp2cuda_i32_mul(index, stride)];
                float current_x = (left_values)[item];
                float current_y = (right_values)[item];
                float* csharp2cuda_temp_5 = &((y_values)[csharp2cuda_i32_mul(index, stride)]);
#line 568 "StatisticsModule.cs"
                (*(csharp2cuda_temp_5) = current_y);
                if (((current_x) != (x_run_value)))
                {
                    long long x_run = ((long long)(csharp2cuda_i32_sub(index, x_run_start)));
                    long long* csharp2cuda_temp_6 = &(left_group_pairs);
#line 572 "StatisticsModule.cs"
                    long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 572 "StatisticsModule.cs"
                    long long csharp2cuda_temp_8 = csharp2cuda_i64_div(csharp2cuda_i64_mul(x_run, csharp2cuda_i64_sub(x_run, ((long long)(1)))), ((long long)(2)));
#line 572 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_6) = csharp2cuda_i64_add(csharp2cuda_temp_7, csharp2cuda_temp_8));
                    int* csharp2cuda_temp_9 = &(x_run_start);
#line 573 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_9) = index);
                    float* csharp2cuda_temp_10 = &(x_run_value);
#line 574 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_10) = current_x);
                    long long joint_run = ((long long)(csharp2cuda_i32_sub(index, joint_run_start)));
                    long long* csharp2cuda_temp_11 = &(joint_ties);
#line 576 "StatisticsModule.cs"
                    long long csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
#line 576 "StatisticsModule.cs"
                    long long csharp2cuda_temp_13 = csharp2cuda_i64_div(csharp2cuda_i64_mul(joint_run, csharp2cuda_i64_sub(joint_run, ((long long)(1)))), ((long long)(2)));
#line 576 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_11) = csharp2cuda_i64_add(csharp2cuda_temp_12, csharp2cuda_temp_13));
                    int* csharp2cuda_temp_14 = &(joint_run_start);
#line 577 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_14) = index);
                    float* csharp2cuda_temp_15 = &(y_joint_value);
#line 578 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_15) = current_y);
#line 570 "StatisticsModule.cs"
                }
#line 569 "StatisticsModule.cs"
                else
#line 569 "StatisticsModule.cs"
                {
#line 580 "StatisticsModule.cs"
                    if (((current_y) != (y_joint_value)))
                    {
                        long long joint_run = ((long long)(csharp2cuda_i32_sub(index, joint_run_start)));
                        long long* csharp2cuda_temp_16 = &(joint_ties);
#line 583 "StatisticsModule.cs"
                        long long csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 583 "StatisticsModule.cs"
                        long long csharp2cuda_temp_18 = csharp2cuda_i64_div(csharp2cuda_i64_mul(joint_run, csharp2cuda_i64_sub(joint_run, ((long long)(1)))), ((long long)(2)));
#line 583 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_16) = csharp2cuda_i64_add(csharp2cuda_temp_17, csharp2cuda_temp_18));
                        int* csharp2cuda_temp_19 = &(joint_run_start);
#line 584 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_19) = index);
                        float* csharp2cuda_temp_20 = &(y_joint_value);
#line 585 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_20) = current_y);
#line 581 "StatisticsModule.cs"
                    }
#line 569 "StatisticsModule.cs"
                }
#line 564 "StatisticsModule.cs"
            }
#line 563 "StatisticsModule.cs"
            int* csharp2cuda_temp_4 = &(index);
#line 563 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
#line 563 "StatisticsModule.cs"
        }
#line 563 "StatisticsModule.cs"
    }
#line 588 "StatisticsModule.cs"
    long long last_x_run = ((long long)(csharp2cuda_i32_sub(count, x_run_start)));
    long long* csharp2cuda_temp_21 = &(left_group_pairs);
#line 589 "StatisticsModule.cs"
    long long csharp2cuda_temp_22 = *(csharp2cuda_temp_21);
#line 589 "StatisticsModule.cs"
    long long csharp2cuda_temp_23 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_x_run, csharp2cuda_i64_sub(last_x_run, ((long long)(1)))), ((long long)(2)));
#line 589 "StatisticsModule.cs"
    (*(csharp2cuda_temp_21) = csharp2cuda_i64_add(csharp2cuda_temp_22, csharp2cuda_temp_23));
    long long last_joint_run = ((long long)(csharp2cuda_i32_sub(count, joint_run_start)));
    long long* csharp2cuda_temp_24 = &(joint_ties);
#line 591 "StatisticsModule.cs"
    long long csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
#line 591 "StatisticsModule.cs"
    long long csharp2cuda_temp_26 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_joint_run, csharp2cuda_i64_sub(last_joint_run, ((long long)(1)))), ((long long)(2)));
#line 591 "StatisticsModule.cs"
    (*(csharp2cuda_temp_24) = csharp2cuda_i64_add(csharp2cuda_temp_25, csharp2cuda_temp_26));
    long long left_ties = csharp2cuda_i64_sub(left_group_pairs, joint_ties);
#line 594 "StatisticsModule.cs"
    long long discordant = ((long long)(0));
    long long* csharp2cuda_temp_27 = &(discordant);
#line 595 "StatisticsModule.cs"
    float* sorted_y = mathblocks_statistics_sort_counting_inversions(y_values, y_buffer, count, stride, csharp2cuda_temp_27);
    long long csharp2cuda_temp_28 = mathblocks_statistics_equal_run_pairs(sorted_y, count, stride);
#line 596 "StatisticsModule.cs"
    long long right_ties = csharp2cuda_i64_sub(csharp2cuda_temp_28, joint_ties);
    long long total_pairs = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(csharp2cuda_i32_sub(count, 1)))), ((long long)(2)));
    long long concordant = csharp2cuda_i64_sub(csharp2cuda_i64_sub(csharp2cuda_i64_sub(csharp2cuda_i64_sub(total_pairs, joint_ties), left_ties), right_ties), discordant);
    float* csharp2cuda_temp_29 = value;
#line 599 "StatisticsModule.cs"
    float csharp2cuda_temp_30 = __fdiv_rn(((float)(csharp2cuda_i64_sub(concordant, discordant))), mathblocks_square_root(__fmul_rn(((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), left_ties))), ((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), right_ties))))));
#line 599 "StatisticsModule.cs"
    (*(csharp2cuda_temp_29) = csharp2cuda_temp_30);
#line 603 "StatisticsModule.cs"
    float csharp2cuda_temp_31 = *(value);
#line 603 "StatisticsModule.cs"
    return isfinite(csharp2cuda_temp_31);
#line 542 "StatisticsModule.cs"
}

#line 266 "StatisticsModule.cs"
__device__ float mathblocks_statistics_linear_intercept(
    const float* x,
    const float* y,
    int count)
#line 271 "StatisticsModule.cs"
{
    float x_scale = {};
    float* csharp2cuda_temp_0 = &(x_scale);
#line 273 "StatisticsModule.cs"
    float csharp2cuda_temp_1 = mathblocks_statistics_scale_and_sum(x, count, 47, csharp2cuda_temp_0);
#line 273 "StatisticsModule.cs"
    float x_mean_scaled = __fdiv_rn(csharp2cuda_temp_1, ((float)(count)));
    int var_exp = csharp2cuda_i32_sub(csharp2cuda_i32_shr(__float_as_int(x_scale), 23), 127);
    float x_mean = mathblocks_statistics_mean_for_scaling(x, count);
    float y_mean = mathblocks_statistics_mean_for_scaling(y, count);
    int shift = {};
    int* csharp2cuda_temp_2 = &(shift);
#line 278 "StatisticsModule.cs"
    float covariance = mathblocks_statistics_pairwise_covariance(x, y, count, 1, x_mean, y_mean, csharp2cuda_temp_2);
    float variance = mathblocks_statistics_scaled_variance(x, count, x_scale);
    float csharp2cuda_temp_3 = __fdiv_rn(covariance, variance);
#line 280 "StatisticsModule.cs"
    return __fsub_rn(y_mean, mathblocks_scale_power(__fmul_rn(csharp2cuda_temp_3, x_mean_scaled), csharp2cuda_i32_sub(var_exp, shift)));
#line 271 "StatisticsModule.cs"
}

#line 249 "StatisticsModule.cs"
__device__ float mathblocks_statistics_linear_slope(
    const float* x,
    const float* y,
    int count)
#line 254 "StatisticsModule.cs"
{
    float x_scale = mathblocks_square_values_scale(x, count, 47);
    int var_exp = csharp2cuda_i32_sub(csharp2cuda_i32_shr(__float_as_int(x_scale), 23), 127);
    float x_mean = mathblocks_statistics_mean_for_scaling(x, count);
    float y_mean = mathblocks_statistics_mean_for_scaling(y, count);
    int shift = {};
    int* csharp2cuda_temp_0 = &(shift);
#line 260 "StatisticsModule.cs"
    float covariance = mathblocks_statistics_pairwise_covariance(x, y, count, 1, x_mean, y_mean, csharp2cuda_temp_0);
    float variance = mathblocks_statistics_scaled_variance(x, count, x_scale);
    float csharp2cuda_temp_1 = __fdiv_rn(covariance, variance);
#line 262 "StatisticsModule.cs"
    return mathblocks_scale_power(csharp2cuda_temp_1, csharp2cuda_i32_sub(csharp2cuda_i32_mul(2, var_exp), shift));
#line 254 "StatisticsModule.cs"
}

#line 71 "StatisticsModule.cs"
__device__ float mathblocks_statistics_mean(const float* values, int count)
#line 73 "StatisticsModule.cs"
{
    return __fdiv_rn(mathblocks_compensated_sum(values, count), ((float)(count)));
#line 73 "StatisticsModule.cs"
}

#line 123 "StatisticsModule.cs"
__device__ float mathblocks_statistics_mean_for_scaling(const float* values, int count)
#line 125 "StatisticsModule.cs"
{
    float largest = 0.0f;
    {
#line 127 "StatisticsModule.cs"
        int index = 0;
#line 127 "StatisticsModule.cs"
        while (true)
#line 127 "StatisticsModule.cs"
        {
#line 127 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 127 "StatisticsModule.cs"
                break;
            {
                float csharp2cuda_temp_1 = (values)[index];
#line 129 "StatisticsModule.cs"
                float magnitude = fabsf(csharp2cuda_temp_1);
                float* csharp2cuda_temp_2 = &(largest);
#line 130 "StatisticsModule.cs"
                float csharp2cuda_temp_3;
#line 130 "StatisticsModule.cs"
                if (((magnitude) > (largest)))
#line 130 "StatisticsModule.cs"
                {
#line 130 "StatisticsModule.cs"
                    csharp2cuda_temp_3 = magnitude;
#line 130 "StatisticsModule.cs"
                }
#line 130 "StatisticsModule.cs"
                else
#line 130 "StatisticsModule.cs"
                {
#line 130 "StatisticsModule.cs"
                    csharp2cuda_temp_3 = largest;
#line 130 "StatisticsModule.cs"
                }
#line 130 "StatisticsModule.cs"
                (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 128 "StatisticsModule.cs"
            }
#line 127 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 127 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 127 "StatisticsModule.cs"
        }
#line 127 "StatisticsModule.cs"
    }
#line 132 "StatisticsModule.cs"
    int exponent = csharp2cuda_i32_sub(csharp2cuda_i32_shr(__float_as_int(largest), 23), 127);
    bool csharp2cuda_temp_4;
#line 133 "StatisticsModule.cs"
    if (!(((exponent) > (127))))
#line 133 "StatisticsModule.cs"
    {
#line 133 "StatisticsModule.cs"
        csharp2cuda_temp_4 = ((exponent) < (96));
#line 133 "StatisticsModule.cs"
    }
#line 133 "StatisticsModule.cs"
    else
#line 133 "StatisticsModule.cs"
    {
#line 133 "StatisticsModule.cs"
        csharp2cuda_temp_4 = true;
#line 133 "StatisticsModule.cs"
    }
#line 133 "StatisticsModule.cs"
    if (csharp2cuda_temp_4)
#line 133 "StatisticsModule.cs"
    {
        return mathblocks_statistics_mean(values, count);
#line 133 "StatisticsModule.cs"
    }
#line 135 "StatisticsModule.cs"
    float scale = __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_sub(csharp2cuda_i32_add(127, 95), exponent), 23));
    float csharp2cuda_temp_5 = __fdiv_rn(mathblocks_scaled_sum(values, count, scale), ((float)(count)));
#line 136 "StatisticsModule.cs"
    return __fdiv_rn(csharp2cuda_temp_5, scale);
#line 125 "StatisticsModule.cs"
}

#line 357 "StatisticsModule.cs"
__device__ float mathblocks_statistics_median(float* values, int count)
#line 359 "StatisticsModule.cs"
{
    float* sorted = mathblocks_stable_merge_sort(values, csharp2cuda_pointer_add(values, count), count, false);
    return mathblocks_statistics_sorted_quantile(sorted, count, 0.5f);
#line 359 "StatisticsModule.cs"
}

#line 416 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_moment_value(
    const float* values,
    int count,
    float order_value,
    bool central,
    float* value)
#line 423 "StatisticsModule.cs"
{
    int order = 0;
    bool csharp2cuda_temp_0;
#line 425 "StatisticsModule.cs"
    if (!(((count) <= (0))))
#line 425 "StatisticsModule.cs"
    {
        int* csharp2cuda_temp_1 = &(order);
#line 426 "StatisticsModule.cs"
        bool csharp2cuda_temp_2 = mathblocks_nonnegative_integer(order_value, csharp2cuda_temp_1);
#line 425 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (!(csharp2cuda_temp_2));
#line 425 "StatisticsModule.cs"
    }
#line 425 "StatisticsModule.cs"
    else
#line 425 "StatisticsModule.cs"
    {
#line 425 "StatisticsModule.cs"
        csharp2cuda_temp_0 = true;
#line 425 "StatisticsModule.cs"
    }
#line 425 "StatisticsModule.cs"
    if (csharp2cuda_temp_0)
#line 425 "StatisticsModule.cs"
    {
#line 427 "StatisticsModule.cs"
        return false;
#line 425 "StatisticsModule.cs"
    }
#line 428 "StatisticsModule.cs"
    float csharp2cuda_temp_3;
#line 428 "StatisticsModule.cs"
    if (central)
#line 428 "StatisticsModule.cs"
    {
#line 428 "StatisticsModule.cs"
        csharp2cuda_temp_3 = mathblocks_statistics_mean(values, count);
#line 428 "StatisticsModule.cs"
    }
#line 428 "StatisticsModule.cs"
    else
#line 428 "StatisticsModule.cs"
    {
#line 428 "StatisticsModule.cs"
        csharp2cuda_temp_3 = 0.0f;
#line 428 "StatisticsModule.cs"
    }
#line 428 "StatisticsModule.cs"
    float mean = csharp2cuda_temp_3;
    float sum = 0.0f;
    {
#line 430 "StatisticsModule.cs"
        int index = 0;
#line 430 "StatisticsModule.cs"
        while (true)
#line 430 "StatisticsModule.cs"
        {
#line 430 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 430 "StatisticsModule.cs"
                break;
            float* csharp2cuda_temp_5 = &(sum);
#line 431 "StatisticsModule.cs"
            float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 431 "StatisticsModule.cs"
            float csharp2cuda_temp_7 = (values)[index];
#line 431 "StatisticsModule.cs"
            (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, mathblocks_power(__fsub_rn(csharp2cuda_temp_7, mean), ((float)(order)))));
#line 430 "StatisticsModule.cs"
            int* csharp2cuda_temp_4 = &(index);
#line 430 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
#line 430 "StatisticsModule.cs"
        }
#line 430 "StatisticsModule.cs"
    }
#line 432 "StatisticsModule.cs"
    float* csharp2cuda_temp_8 = value;
#line 432 "StatisticsModule.cs"
    float csharp2cuda_temp_9 = __fdiv_rn(sum, ((float)(count)));
#line 432 "StatisticsModule.cs"
    (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
    float csharp2cuda_temp_10 = *(value);
#line 433 "StatisticsModule.cs"
    return isfinite(csharp2cuda_temp_10);
#line 423 "StatisticsModule.cs"
}

#line 696 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_slopes(
    const float* x,
    const float* y,
    int count,
    float* slopes)
#line 702 "StatisticsModule.cs"
{
    int slope_count = 0;
    {
#line 704 "StatisticsModule.cs"
        int left = 0;
#line 704 "StatisticsModule.cs"
        while (true)
#line 704 "StatisticsModule.cs"
        {
#line 704 "StatisticsModule.cs"
            if (!(((left) < (count))))
#line 704 "StatisticsModule.cs"
                break;
            {
                {
#line 706 "StatisticsModule.cs"
                    int right = csharp2cuda_i32_add(left, 1);
#line 706 "StatisticsModule.cs"
                    while (true)
#line 706 "StatisticsModule.cs"
                    {
#line 706 "StatisticsModule.cs"
                        if (!(((right) < (count))))
#line 706 "StatisticsModule.cs"
                            break;
                        {
                            float csharp2cuda_temp_2 = (x)[right];
#line 708 "StatisticsModule.cs"
                            float csharp2cuda_temp_3 = (x)[left];
#line 708 "StatisticsModule.cs"
                            float difference = __fsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 710 "StatisticsModule.cs"
                            if ((!(isfinite(difference))))
#line 710 "StatisticsModule.cs"
                            {
                                return csharp2cuda_i32_neg(1);
#line 710 "StatisticsModule.cs"
                            }
#line 712 "StatisticsModule.cs"
                            if (((difference) != (0.0f)))
                            {
                                float csharp2cuda_temp_4 = (y)[right];
#line 714 "StatisticsModule.cs"
                                float csharp2cuda_temp_5 = (y)[left];
#line 714 "StatisticsModule.cs"
                                float rise = __fsub_rn(csharp2cuda_temp_4, csharp2cuda_temp_5);
                                float slope = __fdiv_rn(rise, difference);
                                bool csharp2cuda_temp_6;
#line 716 "StatisticsModule.cs"
                                if (!((!(isfinite(rise)))))
#line 716 "StatisticsModule.cs"
                                {
#line 716 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = (!(isfinite(slope)));
#line 716 "StatisticsModule.cs"
                                }
#line 716 "StatisticsModule.cs"
                                else
#line 716 "StatisticsModule.cs"
                                {
#line 716 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = true;
#line 716 "StatisticsModule.cs"
                                }
#line 716 "StatisticsModule.cs"
                                if (csharp2cuda_temp_6)
#line 716 "StatisticsModule.cs"
                                {
                                    return csharp2cuda_i32_neg(1);
#line 716 "StatisticsModule.cs"
                                }
#line 718 "StatisticsModule.cs"
                                int* csharp2cuda_temp_7 = &(slope_count);
#line 718 "StatisticsModule.cs"
                                int csharp2cuda_temp_8 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
#line 718 "StatisticsModule.cs"
                                float* csharp2cuda_temp_9 = &((slopes)[csharp2cuda_temp_8]);
#line 718 "StatisticsModule.cs"
                                (*(csharp2cuda_temp_9) = slope);
#line 713 "StatisticsModule.cs"
                            }
#line 707 "StatisticsModule.cs"
                        }
#line 706 "StatisticsModule.cs"
                        int* csharp2cuda_temp_1 = &(right);
#line 706 "StatisticsModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 706 "StatisticsModule.cs"
                    }
#line 706 "StatisticsModule.cs"
                }
#line 705 "StatisticsModule.cs"
            }
#line 704 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
#line 704 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 704 "StatisticsModule.cs"
        }
#line 704 "StatisticsModule.cs"
    }
#line 722 "StatisticsModule.cs"
    return slope_count;
#line 702 "StatisticsModule.cs"
}

#line 140 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pairwise_covariance(
    const float* left,
    const float* right,
    int count,
    int stride,
    float left_mean,
    float right_mean,
    int* shift)
#line 149 "StatisticsModule.cs"
{
    bool has_product = false;
    int max_product_exponent = csharp2cuda_i32_sub(csharp2cuda_i32_neg(2147483647), 1);
    bool all_finite = true;
    {
#line 153 "StatisticsModule.cs"
        int index = 0;
#line 153 "StatisticsModule.cs"
        while (true)
#line 153 "StatisticsModule.cs"
        {
#line 153 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 153 "StatisticsModule.cs"
                break;
            {
                float csharp2cuda_temp_1 = (left)[csharp2cuda_i32_mul(index, stride)];
#line 155 "StatisticsModule.cs"
                float left_deviation = __fsub_rn(csharp2cuda_temp_1, left_mean);
                float csharp2cuda_temp_2 = (right)[csharp2cuda_i32_mul(index, stride)];
#line 156 "StatisticsModule.cs"
                float right_deviation = __fsub_rn(csharp2cuda_temp_2, right_mean);
                bool csharp2cuda_temp_3;
#line 157 "StatisticsModule.cs"
                if (!((!(isfinite(left_deviation)))))
#line 157 "StatisticsModule.cs"
                {
#line 157 "StatisticsModule.cs"
                    csharp2cuda_temp_3 = (!(isfinite(right_deviation)));
#line 157 "StatisticsModule.cs"
                }
#line 157 "StatisticsModule.cs"
                else
#line 157 "StatisticsModule.cs"
                {
#line 157 "StatisticsModule.cs"
                    csharp2cuda_temp_3 = true;
#line 157 "StatisticsModule.cs"
                }
#line 157 "StatisticsModule.cs"
                if (csharp2cuda_temp_3)
                {
                    bool* csharp2cuda_temp_4 = &(all_finite);
#line 159 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_4) = false);
                    break;
#line 158 "StatisticsModule.cs"
                }
#line 162 "StatisticsModule.cs"
                bool csharp2cuda_temp_5;
#line 162 "StatisticsModule.cs"
                if (!(((left_deviation) == (0.0f))))
#line 162 "StatisticsModule.cs"
                {
#line 162 "StatisticsModule.cs"
                    csharp2cuda_temp_5 = ((right_deviation) == (0.0f));
#line 162 "StatisticsModule.cs"
                }
#line 162 "StatisticsModule.cs"
                else
#line 162 "StatisticsModule.cs"
                {
#line 162 "StatisticsModule.cs"
                    csharp2cuda_temp_5 = true;
#line 162 "StatisticsModule.cs"
                }
#line 162 "StatisticsModule.cs"
                if (csharp2cuda_temp_5)
#line 162 "StatisticsModule.cs"
                {
                    goto csharp2cuda_for_continue_0;
#line 162 "StatisticsModule.cs"
                }
#line 164 "StatisticsModule.cs"
                int product_exponent = csharp2cuda_i32_add(mathblocks_binary_exponent(left_deviation), mathblocks_binary_exponent(right_deviation));
                bool csharp2cuda_temp_6;
#line 165 "StatisticsModule.cs"
                if (!((!(has_product))))
#line 165 "StatisticsModule.cs"
                {
#line 165 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = ((product_exponent) > (max_product_exponent));
#line 165 "StatisticsModule.cs"
                }
#line 165 "StatisticsModule.cs"
                else
#line 165 "StatisticsModule.cs"
                {
#line 165 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = true;
#line 165 "StatisticsModule.cs"
                }
#line 165 "StatisticsModule.cs"
                if (csharp2cuda_temp_6)
                {
                    int* csharp2cuda_temp_7 = &(max_product_exponent);
#line 167 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_7) = product_exponent);
                    bool* csharp2cuda_temp_8 = &(has_product);
#line 168 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_8) = true);
#line 166 "StatisticsModule.cs"
                }
#line 154 "StatisticsModule.cs"
            }
#line 153 "StatisticsModule.cs"
            csharp2cuda_for_continue_0:
#line 153 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 153 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 153 "StatisticsModule.cs"
        }
#line 153 "StatisticsModule.cs"
    }
#line 171 "StatisticsModule.cs"
    bool csharp2cuda_temp_9;
#line 171 "StatisticsModule.cs"
    if (all_finite)
#line 171 "StatisticsModule.cs"
    {
#line 171 "StatisticsModule.cs"
        csharp2cuda_temp_9 = has_product;
#line 171 "StatisticsModule.cs"
    }
#line 171 "StatisticsModule.cs"
    else
#line 171 "StatisticsModule.cs"
    {
#line 171 "StatisticsModule.cs"
        csharp2cuda_temp_9 = false;
#line 171 "StatisticsModule.cs"
    }
#line 171 "StatisticsModule.cs"
    int csharp2cuda_temp_10;
#line 171 "StatisticsModule.cs"
    if (csharp2cuda_temp_9)
#line 171 "StatisticsModule.cs"
    {
#line 171 "StatisticsModule.cs"
        csharp2cuda_temp_10 = mathblocks_pair_product_shift(max_product_exponent);
#line 171 "StatisticsModule.cs"
    }
#line 171 "StatisticsModule.cs"
    else
#line 171 "StatisticsModule.cs"
    {
#line 171 "StatisticsModule.cs"
        csharp2cuda_temp_10 = 0;
#line 171 "StatisticsModule.cs"
    }
#line 171 "StatisticsModule.cs"
    int selected_shift = csharp2cuda_temp_10;
    int* csharp2cuda_temp_11 = shift;
#line 172 "StatisticsModule.cs"
    (*(csharp2cuda_temp_11) = selected_shift);
    float sum = 0.0f;
    {
#line 174 "StatisticsModule.cs"
        int index = 0;
#line 174 "StatisticsModule.cs"
        while (true)
#line 174 "StatisticsModule.cs"
        {
#line 174 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 174 "StatisticsModule.cs"
                break;
            float* csharp2cuda_temp_13 = &(sum);
#line 175 "StatisticsModule.cs"
            float csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
#line 175 "StatisticsModule.cs"
            float csharp2cuda_temp_15 = (left)[csharp2cuda_i32_mul(index, stride)];
#line 175 "StatisticsModule.cs"
            float csharp2cuda_temp_16 = (right)[csharp2cuda_i32_mul(index, stride)];
#line 175 "StatisticsModule.cs"
            (*(csharp2cuda_temp_13) = __fadd_rn(csharp2cuda_temp_14, mathblocks_scale_pair_product(__fsub_rn(csharp2cuda_temp_15, left_mean), __fsub_rn(csharp2cuda_temp_16, right_mean), selected_shift)));
#line 174 "StatisticsModule.cs"
            int* csharp2cuda_temp_12 = &(index);
#line 174 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 174 "StatisticsModule.cs"
        }
#line 174 "StatisticsModule.cs"
    }
#line 176 "StatisticsModule.cs"
    return __fdiv_rn(sum, ((float)(count)));
#line 149 "StatisticsModule.cs"
}

#line 302 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pearson(
    const float* left,
    const float* right,
    int count)
#line 307 "StatisticsModule.cs"
{
#line 309 "StatisticsModule.cs"
    float left_scale = {};
    float right_scale = {};
    float* csharp2cuda_temp_0 = &(left_scale);
#line 311 "StatisticsModule.cs"
    float csharp2cuda_temp_1 = mathblocks_statistics_scale_and_sum(left, count, 16, csharp2cuda_temp_0);
#line 311 "StatisticsModule.cs"
    float left_mean = __fdiv_rn(csharp2cuda_temp_1, ((float)(count)));
    float* csharp2cuda_temp_2 = &(right_scale);
#line 312 "StatisticsModule.cs"
    float csharp2cuda_temp_3 = mathblocks_statistics_scale_and_sum(right, count, 16, csharp2cuda_temp_2);
#line 312 "StatisticsModule.cs"
    float right_mean = __fdiv_rn(csharp2cuda_temp_3, ((float)(count)));
    float left_squares = {};
    float right_squares = {};
    float* csharp2cuda_temp_4 = &(left_squares);
#line 315 "StatisticsModule.cs"
    float* csharp2cuda_temp_5 = &(right_squares);
#line 315 "StatisticsModule.cs"
    float products = mathblocks_statistics_centred_products(left, right, count, left_scale, right_scale, left_mean, right_mean, csharp2cuda_temp_4, csharp2cuda_temp_5);
    float csharp2cuda_temp_6 = __fdiv_rn(products, ((float)(count)));
#line 316 "StatisticsModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(left_squares, ((float)(count)));
#line 316 "StatisticsModule.cs"
    float csharp2cuda_temp_8 = __fdiv_rn(right_squares, ((float)(count)));
#line 316 "StatisticsModule.cs"
    return mathblocks_statistics_correlation_value(csharp2cuda_temp_6, csharp2cuda_temp_7, csharp2cuda_temp_8);
#line 307 "StatisticsModule.cs"
}

#line 179 "StatisticsModule.cs"
__device__ float mathblocks_statistics_population_covariance(
    const float* left,
    const float* right,
    int count)
#line 184 "StatisticsModule.cs"
{
    float left_mean = mathblocks_statistics_mean_for_scaling(left, count);
    float right_mean = mathblocks_statistics_mean_for_scaling(right, count);
    int shift = {};
    int* csharp2cuda_temp_0 = &(shift);
#line 188 "StatisticsModule.cs"
    float covariance = mathblocks_statistics_pairwise_covariance(left, right, count, 1, left_mean, right_mean, csharp2cuda_temp_0);
    return mathblocks_scale_power(covariance, csharp2cuda_i32_neg(shift));
#line 184 "StatisticsModule.cs"
}

#line 683 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pseudomedian(
    const float* values,
    int count,
    float* scratch)
#line 688 "StatisticsModule.cs"
{
    {
#line 689 "StatisticsModule.cs"
        int index = 0;
#line 689 "StatisticsModule.cs"
        while (true)
#line 689 "StatisticsModule.cs"
        {
#line 689 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 689 "StatisticsModule.cs"
                break;
            float* csharp2cuda_temp_1 = &((scratch)[index]);
#line 690 "StatisticsModule.cs"
            float csharp2cuda_temp_2 = (values)[index];
#line 690 "StatisticsModule.cs"
            (*(csharp2cuda_temp_1) = __fadd_rn(csharp2cuda_temp_2, 0.0f));
#line 689 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 689 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 689 "StatisticsModule.cs"
        }
#line 689 "StatisticsModule.cs"
    }
#line 691 "StatisticsModule.cs"
    float* csharp2cuda_temp_3 = mathblocks_stable_merge_sort(scratch, csharp2cuda_pointer_add(scratch, count), count, false);
#line 691 "StatisticsModule.cs"
    return mathblocks_pseudomedian_of_sorted(csharp2cuda_temp_3, count);
#line 688 "StatisticsModule.cs"
}

#line 194 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scale_and_sum(
    const float* values,
    int count,
    int high_exponent,
    float* scale)
#line 200 "StatisticsModule.cs"
{
    float largest = 0.0f;
    float sum = 0.0f;
    float correction = 0.0f;
    {
#line 204 "StatisticsModule.cs"
        int index = 0;
#line 204 "StatisticsModule.cs"
        while (true)
#line 204 "StatisticsModule.cs"
        {
#line 204 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 204 "StatisticsModule.cs"
                break;
            {
                float value = (values)[index];
                float magnitude = fabsf(value);
                float* csharp2cuda_temp_1 = &(largest);
#line 208 "StatisticsModule.cs"
                float csharp2cuda_temp_2;
#line 208 "StatisticsModule.cs"
                if (((magnitude) > (largest)))
#line 208 "StatisticsModule.cs"
                {
#line 208 "StatisticsModule.cs"
                    csharp2cuda_temp_2 = magnitude;
#line 208 "StatisticsModule.cs"
                }
#line 208 "StatisticsModule.cs"
                else
#line 208 "StatisticsModule.cs"
                {
#line 208 "StatisticsModule.cs"
                    csharp2cuda_temp_2 = largest;
#line 208 "StatisticsModule.cs"
                }
#line 208 "StatisticsModule.cs"
                (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
                float next = __fadd_rn(sum, value);
                float* csharp2cuda_temp_3 = &(correction);
#line 210 "StatisticsModule.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 210 "StatisticsModule.cs"
                float csharp2cuda_temp_5;
#line 210 "StatisticsModule.cs"
                if (((fabsf(sum)) >= (magnitude)))
#line 210 "StatisticsModule.cs"
                {
#line 210 "StatisticsModule.cs"
                    csharp2cuda_temp_5 = __fadd_rn(__fsub_rn(sum, next), value);
#line 210 "StatisticsModule.cs"
                }
#line 210 "StatisticsModule.cs"
                else
#line 210 "StatisticsModule.cs"
                {
#line 210 "StatisticsModule.cs"
                    csharp2cuda_temp_5 = __fadd_rn(__fsub_rn(value, next), sum);
#line 210 "StatisticsModule.cs"
                }
#line 210 "StatisticsModule.cs"
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, csharp2cuda_temp_5));
#line 213 "StatisticsModule.cs"
                float* csharp2cuda_temp_6 = &(sum);
#line 213 "StatisticsModule.cs"
                (*(csharp2cuda_temp_6) = next);
#line 205 "StatisticsModule.cs"
            }
#line 204 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 204 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 204 "StatisticsModule.cs"
        }
#line 204 "StatisticsModule.cs"
    }
#line 215 "StatisticsModule.cs"
    float* csharp2cuda_temp_7 = scale;
#line 215 "StatisticsModule.cs"
    (*(csharp2cuda_temp_7) = mathblocks_square_scale(largest, high_exponent));
    float csharp2cuda_temp_8 = *(scale);
#line 216 "StatisticsModule.cs"
    float csharp2cuda_temp_9;
#line 216 "StatisticsModule.cs"
    if (((csharp2cuda_temp_8) == (1.0f)))
#line 216 "StatisticsModule.cs"
    {
#line 216 "StatisticsModule.cs"
        csharp2cuda_temp_9 = __fadd_rn(sum, correction);
#line 216 "StatisticsModule.cs"
    }
#line 216 "StatisticsModule.cs"
    else
#line 216 "StatisticsModule.cs"
    {
#line 216 "StatisticsModule.cs"
        float csharp2cuda_temp_10 = *(scale);
#line 216 "StatisticsModule.cs"
        csharp2cuda_temp_9 = mathblocks_scaled_sum(values, count, csharp2cuda_temp_10);
#line 216 "StatisticsModule.cs"
    }
#line 216 "StatisticsModule.cs"
    return csharp2cuda_temp_9;
#line 200 "StatisticsModule.cs"
}

#line 78 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_variance(
    const float* values,
    int count,
    float scale)
#line 83 "StatisticsModule.cs"
{
    float mean = __fdiv_rn(mathblocks_scaled_sum(values, count, scale), ((float)(count)));
    float sum = 0.0f;
    {
#line 86 "StatisticsModule.cs"
        int index = 0;
#line 86 "StatisticsModule.cs"
        while (true)
#line 86 "StatisticsModule.cs"
        {
#line 86 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 86 "StatisticsModule.cs"
                break;
            {
                float csharp2cuda_temp_1 = (values)[index];
#line 88 "StatisticsModule.cs"
                float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_1, scale), mean);
                float* csharp2cuda_temp_2 = &(sum);
#line 89 "StatisticsModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 89 "StatisticsModule.cs"
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, __fmul_rn(difference, difference)));
#line 87 "StatisticsModule.cs"
            }
#line 86 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 86 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 86 "StatisticsModule.cs"
        }
#line 86 "StatisticsModule.cs"
    }
#line 91 "StatisticsModule.cs"
    return __fdiv_rn(sum, ((float)(count)));
#line 83 "StatisticsModule.cs"
}

#line 606 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_shape_moment_value(
    const float* values,
    int count,
    bool kurtosis,
    float* value)
#line 612 "StatisticsModule.cs"
{
    if (((count) <= (0)))
#line 613 "StatisticsModule.cs"
    {
        return false;
#line 613 "StatisticsModule.cs"
    }
#line 616 "StatisticsModule.cs"
    float scale = mathblocks_square_values_scale(values, count, 16);
    float mean = __fdiv_rn(mathblocks_scaled_sum(values, count, scale), ((float)(count)));
    float second_moment = 0.0f;
    float higher_moment = 0.0f;
    {
#line 620 "StatisticsModule.cs"
        int index = 0;
#line 620 "StatisticsModule.cs"
        while (true)
#line 620 "StatisticsModule.cs"
        {
#line 620 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 620 "StatisticsModule.cs"
                break;
            {
                float csharp2cuda_temp_1 = (values)[index];
#line 622 "StatisticsModule.cs"
                float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_1, scale), mean);
                float square = __fmul_rn(difference, difference);
                float* csharp2cuda_temp_2 = &(second_moment);
#line 624 "StatisticsModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 624 "StatisticsModule.cs"
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, square));
                float* csharp2cuda_temp_4 = &(higher_moment);
#line 625 "StatisticsModule.cs"
                float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 625 "StatisticsModule.cs"
                float csharp2cuda_temp_6;
#line 625 "StatisticsModule.cs"
                if (kurtosis)
#line 625 "StatisticsModule.cs"
                {
#line 625 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = __fmul_rn(square, square);
#line 625 "StatisticsModule.cs"
                }
#line 625 "StatisticsModule.cs"
                else
#line 625 "StatisticsModule.cs"
                {
#line 625 "StatisticsModule.cs"
                    csharp2cuda_temp_6 = __fmul_rn(square, difference);
#line 625 "StatisticsModule.cs"
                }
#line 625 "StatisticsModule.cs"
                (*(csharp2cuda_temp_4) = __fadd_rn(csharp2cuda_temp_5, csharp2cuda_temp_6));
#line 621 "StatisticsModule.cs"
            }
#line 620 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 620 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 620 "StatisticsModule.cs"
        }
#line 620 "StatisticsModule.cs"
    }
#line 627 "StatisticsModule.cs"
    float* csharp2cuda_temp_7 = &(second_moment);
#line 627 "StatisticsModule.cs"
    float csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
#line 627 "StatisticsModule.cs"
    (*(csharp2cuda_temp_7) = __fdiv_rn(csharp2cuda_temp_8, ((float)(count))));
    float* csharp2cuda_temp_9 = &(higher_moment);
#line 628 "StatisticsModule.cs"
    float csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
#line 628 "StatisticsModule.cs"
    (*(csharp2cuda_temp_9) = __fdiv_rn(csharp2cuda_temp_10, ((float)(count))));
    float* csharp2cuda_temp_11 = value;
#line 629 "StatisticsModule.cs"
    float csharp2cuda_temp_12;
#line 629 "StatisticsModule.cs"
    if (kurtosis)
#line 629 "StatisticsModule.cs"
    {
        float csharp2cuda_temp_13 = __fdiv_rn(higher_moment, __fmul_rn(second_moment, second_moment));
#line 629 "StatisticsModule.cs"
        csharp2cuda_temp_12 = __fsub_rn(csharp2cuda_temp_13, 3.0f);
#line 629 "StatisticsModule.cs"
    }
#line 629 "StatisticsModule.cs"
    else
#line 629 "StatisticsModule.cs"
    {
#line 629 "StatisticsModule.cs"
        csharp2cuda_temp_12 = __fdiv_rn(higher_moment, mathblocks_power(second_moment, 1.5f));
#line 629 "StatisticsModule.cs"
    }
#line 629 "StatisticsModule.cs"
    (*(csharp2cuda_temp_11) = csharp2cuda_temp_12);
#line 632 "StatisticsModule.cs"
    float csharp2cuda_temp_14 = *(value);
#line 632 "StatisticsModule.cs"
    return isfinite(csharp2cuda_temp_14);
#line 612 "StatisticsModule.cs"
}

#line 332 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sort_copy(
    const float* values,
    int count,
    float* result,
    bool descending)
#line 338 "StatisticsModule.cs"
{
    mathblocks_stable_sort_into(values, count, result, csharp2cuda_pointer_add(result, count), descending);
#line 338 "StatisticsModule.cs"
}

#line 457 "StatisticsModule.cs"
__device__ float* mathblocks_statistics_sort_counting_inversions(
    float* values,
    float* buffer,
    int count,
    int stride,
    long long* inversions)
#line 464 "StatisticsModule.cs"
{
    long long count_inversions = ((long long)(0));
    const int run_width = 8;
    {
#line 467 "StatisticsModule.cs"
        int chunk_start = 0;
#line 467 "StatisticsModule.cs"
        while (true)
#line 467 "StatisticsModule.cs"
        {
#line 467 "StatisticsModule.cs"
            if (!(((chunk_start) < (count))))
#line 467 "StatisticsModule.cs"
                break;
            {
                int csharp2cuda_temp_2;
#line 469 "StatisticsModule.cs"
                if (((csharp2cuda_i32_sub(count, chunk_start)) < (run_width)))
#line 469 "StatisticsModule.cs"
                {
#line 469 "StatisticsModule.cs"
                    csharp2cuda_temp_2 = count;
#line 469 "StatisticsModule.cs"
                }
#line 469 "StatisticsModule.cs"
                else
#line 469 "StatisticsModule.cs"
                {
#line 469 "StatisticsModule.cs"
                    csharp2cuda_temp_2 = csharp2cuda_i32_add(chunk_start, run_width);
#line 469 "StatisticsModule.cs"
                }
#line 469 "StatisticsModule.cs"
                int chunk_end = csharp2cuda_temp_2;
                {
#line 470 "StatisticsModule.cs"
                    int index = csharp2cuda_i32_add(chunk_start, 1);
#line 470 "StatisticsModule.cs"
                    while (true)
#line 470 "StatisticsModule.cs"
                    {
#line 470 "StatisticsModule.cs"
                        if (!(((index) < (chunk_end))))
#line 470 "StatisticsModule.cs"
                            break;
                        {
                            float current = (values)[csharp2cuda_i32_mul(index, stride)];
                            int position = index;
                            while (true)
#line 474 "StatisticsModule.cs"
                            {
#line 474 "StatisticsModule.cs"
                                bool csharp2cuda_temp_4;
#line 474 "StatisticsModule.cs"
                                if (((position) > (chunk_start)))
#line 474 "StatisticsModule.cs"
                                {
#line 474 "StatisticsModule.cs"
                                    float csharp2cuda_temp_5 = (values)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
#line 474 "StatisticsModule.cs"
                                    csharp2cuda_temp_4 = ((current) < (csharp2cuda_temp_5));
#line 474 "StatisticsModule.cs"
                                }
#line 474 "StatisticsModule.cs"
                                else
#line 474 "StatisticsModule.cs"
                                {
#line 474 "StatisticsModule.cs"
                                    csharp2cuda_temp_4 = false;
#line 474 "StatisticsModule.cs"
                                }
#line 474 "StatisticsModule.cs"
                                if (!(csharp2cuda_temp_4))
#line 474 "StatisticsModule.cs"
                                    break;
                                {
                                    float* csharp2cuda_temp_6 = &((values)[csharp2cuda_i32_mul(position, stride)]);
#line 476 "StatisticsModule.cs"
                                    float csharp2cuda_temp_7 = (values)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
#line 476 "StatisticsModule.cs"
                                    (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
                                    int* csharp2cuda_temp_8 = &(position);
#line 477 "StatisticsModule.cs"
                                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_8));
#line 475 "StatisticsModule.cs"
                                }
#line 474 "StatisticsModule.cs"
                            }
#line 479 "StatisticsModule.cs"
                            float* csharp2cuda_temp_9 = &((values)[csharp2cuda_i32_mul(position, stride)]);
#line 479 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_9) = current);
                            long long* csharp2cuda_temp_10 = &(count_inversions);
#line 480 "StatisticsModule.cs"
                            long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 480 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_10) = csharp2cuda_i64_add(csharp2cuda_temp_11, ((long long)(csharp2cuda_i32_sub(index, position)))));
#line 471 "StatisticsModule.cs"
                        }
#line 470 "StatisticsModule.cs"
                        int* csharp2cuda_temp_3 = &(index);
#line 470 "StatisticsModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
#line 470 "StatisticsModule.cs"
                    }
#line 470 "StatisticsModule.cs"
                }
#line 468 "StatisticsModule.cs"
            }
#line 467 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(chunk_start);
#line 467 "StatisticsModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 467 "StatisticsModule.cs"
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, run_width));
#line 467 "StatisticsModule.cs"
        }
#line 467 "StatisticsModule.cs"
    }
#line 483 "StatisticsModule.cs"
    if (((count) <= (run_width)))
    {
        long long* csharp2cuda_temp_12 = inversions;
#line 485 "StatisticsModule.cs"
        (*(csharp2cuda_temp_12) = count_inversions);
        return values;
#line 484 "StatisticsModule.cs"
    }
#line 488 "StatisticsModule.cs"
    float* source = values;
    float* target = buffer;
    {
#line 490 "StatisticsModule.cs"
        int width = run_width;
#line 490 "StatisticsModule.cs"
        while (true)
#line 490 "StatisticsModule.cs"
        {
            {
                int start = 0;
                while (true)
#line 493 "StatisticsModule.cs"
                {
#line 493 "StatisticsModule.cs"
                    if (!(((start) < (count))))
#line 493 "StatisticsModule.cs"
                        break;
                    {
                        int remaining = csharp2cuda_i32_sub(count, start);
                        int csharp2cuda_temp_15;
#line 496 "StatisticsModule.cs"
                        if (((width) < (remaining)))
#line 496 "StatisticsModule.cs"
                        {
#line 496 "StatisticsModule.cs"
                            csharp2cuda_temp_15 = csharp2cuda_i32_add(start, width);
#line 496 "StatisticsModule.cs"
                        }
#line 496 "StatisticsModule.cs"
                        else
#line 496 "StatisticsModule.cs"
                        {
#line 496 "StatisticsModule.cs"
                            csharp2cuda_temp_15 = count;
#line 496 "StatisticsModule.cs"
                        }
#line 496 "StatisticsModule.cs"
                        int middle = csharp2cuda_temp_15;
                        int csharp2cuda_temp_16;
#line 497 "StatisticsModule.cs"
                        if (((width) > (csharp2cuda_i32_sub(2147483647, width))))
#line 497 "StatisticsModule.cs"
                        {
#line 497 "StatisticsModule.cs"
                            csharp2cuda_temp_16 = 2147483647;
#line 497 "StatisticsModule.cs"
                        }
#line 497 "StatisticsModule.cs"
                        else
#line 497 "StatisticsModule.cs"
                        {
#line 497 "StatisticsModule.cs"
                            csharp2cuda_temp_16 = csharp2cuda_i32_add(width, width);
#line 497 "StatisticsModule.cs"
                        }
#line 497 "StatisticsModule.cs"
                        int pair_width = csharp2cuda_temp_16;
                        int csharp2cuda_temp_17;
#line 498 "StatisticsModule.cs"
                        if (((pair_width) < (remaining)))
#line 498 "StatisticsModule.cs"
                        {
#line 498 "StatisticsModule.cs"
                            csharp2cuda_temp_17 = csharp2cuda_i32_add(start, pair_width);
#line 498 "StatisticsModule.cs"
                        }
#line 498 "StatisticsModule.cs"
                        else
#line 498 "StatisticsModule.cs"
                        {
#line 498 "StatisticsModule.cs"
                            csharp2cuda_temp_17 = count;
#line 498 "StatisticsModule.cs"
                        }
#line 498 "StatisticsModule.cs"
                        int end = csharp2cuda_temp_17;
                        int left = start;
                        int right = middle;
                        int position = start;
                        while (true)
#line 502 "StatisticsModule.cs"
                        {
#line 502 "StatisticsModule.cs"
                            bool csharp2cuda_temp_18;
#line 502 "StatisticsModule.cs"
                            if (((left) < (middle)))
#line 502 "StatisticsModule.cs"
                            {
#line 502 "StatisticsModule.cs"
                                csharp2cuda_temp_18 = ((right) < (end));
#line 502 "StatisticsModule.cs"
                            }
#line 502 "StatisticsModule.cs"
                            else
#line 502 "StatisticsModule.cs"
                            {
#line 502 "StatisticsModule.cs"
                                csharp2cuda_temp_18 = false;
#line 502 "StatisticsModule.cs"
                            }
#line 502 "StatisticsModule.cs"
                            if (!(csharp2cuda_temp_18))
#line 502 "StatisticsModule.cs"
                                break;
                            {
                                float left_val = (source)[csharp2cuda_i32_mul(left, stride)];
                                float right_val = (source)[csharp2cuda_i32_mul(right, stride)];
                                if (((right_val) < (left_val)))
                                {
                                    long long* csharp2cuda_temp_19 = &(count_inversions);
#line 508 "StatisticsModule.cs"
                                    long long csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
#line 508 "StatisticsModule.cs"
                                    (*(csharp2cuda_temp_19) = csharp2cuda_i64_add(csharp2cuda_temp_20, ((long long)(csharp2cuda_i32_sub(middle, left)))));
                                    int* csharp2cuda_temp_21 = &(position);
#line 509 "StatisticsModule.cs"
                                    int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 509 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_23 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_22, stride)]);
#line 509 "StatisticsModule.cs"
                                    (*(csharp2cuda_temp_23) = right_val);
                                    int* csharp2cuda_temp_24 = &(right);
#line 510 "StatisticsModule.cs"
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
#line 507 "StatisticsModule.cs"
                                }
#line 506 "StatisticsModule.cs"
                                else
#line 513 "StatisticsModule.cs"
                                {
                                    int* csharp2cuda_temp_25 = &(position);
#line 514 "StatisticsModule.cs"
                                    int csharp2cuda_temp_26 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_25));
#line 514 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_27 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_26, stride)]);
#line 514 "StatisticsModule.cs"
                                    (*(csharp2cuda_temp_27) = left_val);
                                    int* csharp2cuda_temp_28 = &(left);
#line 515 "StatisticsModule.cs"
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
#line 513 "StatisticsModule.cs"
                                }
#line 503 "StatisticsModule.cs"
                            }
#line 502 "StatisticsModule.cs"
                        }
#line 518 "StatisticsModule.cs"
                        while (true)
#line 518 "StatisticsModule.cs"
                        {
#line 518 "StatisticsModule.cs"
                            if (!(((left) < (middle))))
#line 518 "StatisticsModule.cs"
                                break;
                            int* csharp2cuda_temp_29 = &(position);
#line 519 "StatisticsModule.cs"
                            int csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
#line 519 "StatisticsModule.cs"
                            float* csharp2cuda_temp_31 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_30, stride)]);
#line 519 "StatisticsModule.cs"
                            int* csharp2cuda_temp_32 = &(left);
#line 519 "StatisticsModule.cs"
                            int csharp2cuda_temp_33 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_32));
#line 519 "StatisticsModule.cs"
                            float csharp2cuda_temp_34 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_33, stride)];
#line 519 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_31) = csharp2cuda_temp_34);
#line 518 "StatisticsModule.cs"
                        }
#line 520 "StatisticsModule.cs"
                        while (true)
#line 520 "StatisticsModule.cs"
                        {
#line 520 "StatisticsModule.cs"
                            if (!(((right) < (end))))
#line 520 "StatisticsModule.cs"
                                break;
                            int* csharp2cuda_temp_35 = &(position);
#line 521 "StatisticsModule.cs"
                            int csharp2cuda_temp_36 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
#line 521 "StatisticsModule.cs"
                            float* csharp2cuda_temp_37 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_36, stride)]);
#line 521 "StatisticsModule.cs"
                            int* csharp2cuda_temp_38 = &(right);
#line 521 "StatisticsModule.cs"
                            int csharp2cuda_temp_39 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
#line 521 "StatisticsModule.cs"
                            float csharp2cuda_temp_40 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_39, stride)];
#line 521 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_37) = csharp2cuda_temp_40);
#line 520 "StatisticsModule.cs"
                        }
#line 522 "StatisticsModule.cs"
                        int* csharp2cuda_temp_41 = &(start);
#line 522 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_41) = end);
#line 494 "StatisticsModule.cs"
                    }
#line 493 "StatisticsModule.cs"
                }
#line 524 "StatisticsModule.cs"
                float* sorted = target;
                float** csharp2cuda_temp_42 = &(target);
#line 525 "StatisticsModule.cs"
                (*(csharp2cuda_temp_42) = source);
                float** csharp2cuda_temp_43 = &(source);
#line 526 "StatisticsModule.cs"
                (*(csharp2cuda_temp_43) = sorted);
                if (((width) >= (csharp2cuda_i32_sub(count, width))))
#line 527 "StatisticsModule.cs"
                {
                    break;
#line 527 "StatisticsModule.cs"
                }
#line 491 "StatisticsModule.cs"
            }
#line 490 "StatisticsModule.cs"
            int* csharp2cuda_temp_13 = &(width);
#line 490 "StatisticsModule.cs"
            int csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
#line 490 "StatisticsModule.cs"
            (*(csharp2cuda_temp_13) = csharp2cuda_i32_add(csharp2cuda_temp_14, width));
#line 490 "StatisticsModule.cs"
        }
#line 490 "StatisticsModule.cs"
    }
#line 530 "StatisticsModule.cs"
    long long* csharp2cuda_temp_44 = inversions;
#line 530 "StatisticsModule.cs"
    (*(csharp2cuda_temp_44) = count_inversions);
    return source;
#line 464 "StatisticsModule.cs"
}

#line 342 "StatisticsModule.cs"
__device__ float mathblocks_statistics_sorted_quantile(
    const float* sorted,
    int count,
    float probability)
#line 347 "StatisticsModule.cs"
{
    if (((count) == (1)))
#line 348 "StatisticsModule.cs"
    {
        return (sorted)[0];
#line 348 "StatisticsModule.cs"
    }
#line 350 "StatisticsModule.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(count, 1))));
    int lower = csharp2cuda_f64_to_i32(floorf(position));
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
    float weight = __fsub_rn(position, ((float)(lower)));
    float csharp2cuda_temp_0 = (sorted)[lower];
#line 354 "StatisticsModule.cs"
    float csharp2cuda_temp_1 = (sorted)[upper];
#line 354 "StatisticsModule.cs"
    return __fadd_rn(__fmul_rn(csharp2cuda_temp_0, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_1, weight));
#line 347 "StatisticsModule.cs"
}

#line 367 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sorted_ranks(
    const float* values,
    int count,
    float* ranks,
    int* order,
    int* buffer)
#line 374 "StatisticsModule.cs"
{
    int* sorted = mathblocks_stable_pair_index_sort(values, values, count, order, buffer, 1);
    int start = 0;
    while (true)
#line 377 "StatisticsModule.cs"
    {
#line 377 "StatisticsModule.cs"
        if (!(((start) < (count))))
#line 377 "StatisticsModule.cs"
            break;
        {
            int end = csharp2cuda_i32_add(start, 1);
            while (true)
#line 380 "StatisticsModule.cs"
            {
#line 380 "StatisticsModule.cs"
                bool csharp2cuda_temp_0;
#line 380 "StatisticsModule.cs"
                if (((end) < (count)))
#line 380 "StatisticsModule.cs"
                {
#line 380 "StatisticsModule.cs"
                    int csharp2cuda_temp_1 = (sorted)[end];
#line 380 "StatisticsModule.cs"
                    float csharp2cuda_temp_2 = (values)[csharp2cuda_temp_1];
#line 380 "StatisticsModule.cs"
                    int csharp2cuda_temp_3 = (sorted)[start];
#line 380 "StatisticsModule.cs"
                    float csharp2cuda_temp_4 = (values)[csharp2cuda_temp_3];
#line 380 "StatisticsModule.cs"
                    csharp2cuda_temp_0 = ((csharp2cuda_temp_2) == (csharp2cuda_temp_4));
#line 380 "StatisticsModule.cs"
                }
#line 380 "StatisticsModule.cs"
                else
#line 380 "StatisticsModule.cs"
                {
#line 380 "StatisticsModule.cs"
                    csharp2cuda_temp_0 = false;
#line 380 "StatisticsModule.cs"
                }
#line 380 "StatisticsModule.cs"
                if (!(csharp2cuda_temp_0))
#line 380 "StatisticsModule.cs"
                    break;
                int* csharp2cuda_temp_5 = &(end);
#line 381 "StatisticsModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
#line 380 "StatisticsModule.cs"
            }
#line 382 "StatisticsModule.cs"
            float rank = __fdiv_rn(__fadd_rn(__fadd_rn(((float)(start)), 1.0f), ((float)(end))), 2.0f);
            {
#line 383 "StatisticsModule.cs"
                int index = start;
#line 383 "StatisticsModule.cs"
                while (true)
#line 383 "StatisticsModule.cs"
                {
#line 383 "StatisticsModule.cs"
                    if (!(((index) < (end))))
#line 383 "StatisticsModule.cs"
                        break;
                    int csharp2cuda_temp_7 = (sorted)[index];
#line 384 "StatisticsModule.cs"
                    float* csharp2cuda_temp_8 = &((ranks)[csharp2cuda_temp_7]);
#line 384 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_8) = rank);
#line 383 "StatisticsModule.cs"
                    int* csharp2cuda_temp_6 = &(index);
#line 383 "StatisticsModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
#line 383 "StatisticsModule.cs"
                }
#line 383 "StatisticsModule.cs"
            }
#line 385 "StatisticsModule.cs"
            int* csharp2cuda_temp_9 = &(start);
#line 385 "StatisticsModule.cs"
            (*(csharp2cuda_temp_9) = end);
#line 378 "StatisticsModule.cs"
        }
#line 377 "StatisticsModule.cs"
    }
#line 374 "StatisticsModule.cs"
}

#line 109 "StatisticsModule.cs"
__device__ float mathblocks_statistics_standard_deviation(
    const float* values,
    int count,
    bool sample)
#line 114 "StatisticsModule.cs"
{
    float scale = mathblocks_square_values_scale(values, count, 16);
    float variance = mathblocks_statistics_scaled_variance(values, count, scale);
    if (sample)
#line 117 "StatisticsModule.cs"
    {
        float* csharp2cuda_temp_0 = &(variance);
#line 118 "StatisticsModule.cs"
        float csharp2cuda_temp_1 = __fdiv_rn(__fmul_rn(variance, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
#line 118 "StatisticsModule.cs"
        (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
#line 117 "StatisticsModule.cs"
    }
#line 119 "StatisticsModule.cs"
    return __fdiv_rn(mathblocks_square_root(variance), scale);
#line 114 "StatisticsModule.cs"
}

#line 95 "StatisticsModule.cs"
__device__ float mathblocks_statistics_variance(
    const float* values,
    int count,
    bool sample)
#line 100 "StatisticsModule.cs"
{
    float scale = mathblocks_square_values_scale(values, count, 16);
    float variance = mathblocks_statistics_scaled_variance(values, count, scale);
    if (sample)
#line 103 "StatisticsModule.cs"
    {
        float* csharp2cuda_temp_0 = &(variance);
#line 104 "StatisticsModule.cs"
        float csharp2cuda_temp_1 = __fdiv_rn(__fmul_rn(variance, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
#line 104 "StatisticsModule.cs"
        (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
#line 103 "StatisticsModule.cs"
    }
#line 105 "StatisticsModule.cs"
    float csharp2cuda_temp_2 = __fdiv_rn(variance, scale);
#line 105 "StatisticsModule.cs"
    return __fdiv_rn(csharp2cuda_temp_2, scale);
#line 100 "StatisticsModule.cs"
}

#line 635 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const float* values,
    const float* weights,
    int count,
    int weight_count,
    bool variance,
    float* value)
#line 643 "StatisticsModule.cs"
{
#line 645 "StatisticsModule.cs"
    float largest = 0.0f;
    {
#line 646 "StatisticsModule.cs"
        int index = 0;
#line 646 "StatisticsModule.cs"
        while (true)
#line 646 "StatisticsModule.cs"
        {
#line 646 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 646 "StatisticsModule.cs"
                break;
            {
                float csharp2cuda_temp_1 = (values)[index];
#line 648 "StatisticsModule.cs"
                float magnitude = fabsf(csharp2cuda_temp_1);
                float* csharp2cuda_temp_2 = &(largest);
#line 649 "StatisticsModule.cs"
                float csharp2cuda_temp_3 = (weights)[index];
#line 649 "StatisticsModule.cs"
                bool csharp2cuda_temp_4;
#line 649 "StatisticsModule.cs"
                if (((csharp2cuda_temp_3) != (0.0f)))
#line 649 "StatisticsModule.cs"
                {
#line 649 "StatisticsModule.cs"
                    csharp2cuda_temp_4 = ((magnitude) > (largest));
#line 649 "StatisticsModule.cs"
                }
#line 649 "StatisticsModule.cs"
                else
#line 649 "StatisticsModule.cs"
                {
#line 649 "StatisticsModule.cs"
                    csharp2cuda_temp_4 = false;
#line 649 "StatisticsModule.cs"
                }
#line 649 "StatisticsModule.cs"
                float csharp2cuda_temp_5;
#line 649 "StatisticsModule.cs"
                if (csharp2cuda_temp_4)
#line 649 "StatisticsModule.cs"
                {
#line 649 "StatisticsModule.cs"
                    csharp2cuda_temp_5 = magnitude;
#line 649 "StatisticsModule.cs"
                }
#line 649 "StatisticsModule.cs"
                else
#line 649 "StatisticsModule.cs"
                {
#line 649 "StatisticsModule.cs"
                    csharp2cuda_temp_5 = largest;
#line 649 "StatisticsModule.cs"
                }
#line 649 "StatisticsModule.cs"
                (*(csharp2cuda_temp_2) = csharp2cuda_temp_5);
#line 647 "StatisticsModule.cs"
            }
#line 646 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 646 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 646 "StatisticsModule.cs"
        }
#line 646 "StatisticsModule.cs"
    }
#line 651 "StatisticsModule.cs"
    float value_scale = mathblocks_square_scale(largest, 47);
    float weight_scale = mathblocks_square_values_scale(weights, weight_count, 47);
    float weight_sum = mathblocks_scaled_sum(weights, weight_count, weight_scale);
    float sum = 0.0f;
    float correction = 0.0f;
    {
#line 656 "StatisticsModule.cs"
        int index = 0;
#line 656 "StatisticsModule.cs"
        while (true)
#line 656 "StatisticsModule.cs"
        {
#line 656 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 656 "StatisticsModule.cs"
                break;
            {
                float csharp2cuda_temp_7 = (weights)[index];
#line 658 "StatisticsModule.cs"
                float csharp2cuda_temp_8;
#line 658 "StatisticsModule.cs"
                if (((csharp2cuda_temp_7) != (0.0f)))
#line 658 "StatisticsModule.cs"
                {
#line 658 "StatisticsModule.cs"
                    float csharp2cuda_temp_9 = (values)[index];
#line 658 "StatisticsModule.cs"
                    float csharp2cuda_temp_10 = (weights)[index];
#line 658 "StatisticsModule.cs"
                    csharp2cuda_temp_8 = __fmul_rn(__fmul_rn(csharp2cuda_temp_9, value_scale), __fmul_rn(csharp2cuda_temp_10, weight_scale));
#line 658 "StatisticsModule.cs"
                }
#line 658 "StatisticsModule.cs"
                else
#line 658 "StatisticsModule.cs"
                {
#line 658 "StatisticsModule.cs"
                    csharp2cuda_temp_8 = 0.0f;
#line 658 "StatisticsModule.cs"
                }
#line 658 "StatisticsModule.cs"
                float product = csharp2cuda_temp_8;
                float next = __fadd_rn(sum, product);
                float* csharp2cuda_temp_11 = &(correction);
#line 660 "StatisticsModule.cs"
                float csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
#line 660 "StatisticsModule.cs"
                float csharp2cuda_temp_13;
#line 660 "StatisticsModule.cs"
                if (((fabsf(sum)) >= (fabsf(product))))
#line 660 "StatisticsModule.cs"
                {
#line 660 "StatisticsModule.cs"
                    csharp2cuda_temp_13 = __fadd_rn(__fsub_rn(sum, next), product);
#line 660 "StatisticsModule.cs"
                }
#line 660 "StatisticsModule.cs"
                else
#line 660 "StatisticsModule.cs"
                {
#line 660 "StatisticsModule.cs"
                    csharp2cuda_temp_13 = __fadd_rn(__fsub_rn(product, next), sum);
#line 660 "StatisticsModule.cs"
                }
#line 660 "StatisticsModule.cs"
                (*(csharp2cuda_temp_11) = __fadd_rn(csharp2cuda_temp_12, csharp2cuda_temp_13));
                float* csharp2cuda_temp_14 = &(sum);
#line 661 "StatisticsModule.cs"
                (*(csharp2cuda_temp_14) = next);
#line 657 "StatisticsModule.cs"
            }
#line 656 "StatisticsModule.cs"
            int* csharp2cuda_temp_6 = &(index);
#line 656 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
#line 656 "StatisticsModule.cs"
        }
#line 656 "StatisticsModule.cs"
    }
#line 663 "StatisticsModule.cs"
    float mean = __fdiv_rn(__fadd_rn(sum, correction), weight_sum);
    if ((!(variance)))
    {
        float* csharp2cuda_temp_15 = value;
#line 666 "StatisticsModule.cs"
        float csharp2cuda_temp_16 = __fdiv_rn(mean, value_scale);
#line 666 "StatisticsModule.cs"
        (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
#line 665 "StatisticsModule.cs"
    }
#line 664 "StatisticsModule.cs"
    else
#line 669 "StatisticsModule.cs"
    {
        float numerator = 0.0f;
        {
#line 671 "StatisticsModule.cs"
            int index = 0;
#line 671 "StatisticsModule.cs"
            while (true)
#line 671 "StatisticsModule.cs"
            {
#line 671 "StatisticsModule.cs"
                if (!(((index) < (count))))
#line 671 "StatisticsModule.cs"
                    break;
                {
                    float csharp2cuda_temp_18 = (values)[index];
#line 673 "StatisticsModule.cs"
                    float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_18, value_scale), mean);
                    float* csharp2cuda_temp_19 = &(numerator);
#line 674 "StatisticsModule.cs"
                    float csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
#line 674 "StatisticsModule.cs"
                    float csharp2cuda_temp_21 = (weights)[index];
#line 674 "StatisticsModule.cs"
                    float csharp2cuda_temp_22;
#line 674 "StatisticsModule.cs"
                    if (((csharp2cuda_temp_21) != (0.0f)))
#line 674 "StatisticsModule.cs"
                    {
#line 674 "StatisticsModule.cs"
                        float csharp2cuda_temp_23 = (weights)[index];
#line 674 "StatisticsModule.cs"
                        csharp2cuda_temp_22 = __fmul_rn(__fmul_rn(__fmul_rn(csharp2cuda_temp_23, weight_scale), difference), difference);
#line 674 "StatisticsModule.cs"
                    }
#line 674 "StatisticsModule.cs"
                    else
#line 674 "StatisticsModule.cs"
                    {
#line 674 "StatisticsModule.cs"
                        csharp2cuda_temp_22 = 0.0f;
#line 674 "StatisticsModule.cs"
                    }
#line 674 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_19) = __fadd_rn(csharp2cuda_temp_20, csharp2cuda_temp_22));
#line 672 "StatisticsModule.cs"
                }
#line 671 "StatisticsModule.cs"
                int* csharp2cuda_temp_17 = &(index);
#line 671 "StatisticsModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_17));
#line 671 "StatisticsModule.cs"
            }
#line 671 "StatisticsModule.cs"
        }
#line 676 "StatisticsModule.cs"
        float* csharp2cuda_temp_24 = value;
#line 676 "StatisticsModule.cs"
        float csharp2cuda_temp_25 = __fdiv_rn(numerator, weight_sum);
#line 676 "StatisticsModule.cs"
        float csharp2cuda_temp_26 = __fdiv_rn(csharp2cuda_temp_25, value_scale);
#line 676 "StatisticsModule.cs"
        float csharp2cuda_temp_27 = __fdiv_rn(csharp2cuda_temp_26, value_scale);
#line 676 "StatisticsModule.cs"
        (*(csharp2cuda_temp_24) = csharp2cuda_temp_27);
#line 669 "StatisticsModule.cs"
    }
#line 678 "StatisticsModule.cs"
    float csharp2cuda_temp_28 = *(value);
#line 678 "StatisticsModule.cs"
    return isfinite(csharp2cuda_temp_28);
#line 643 "StatisticsModule.cs"
}