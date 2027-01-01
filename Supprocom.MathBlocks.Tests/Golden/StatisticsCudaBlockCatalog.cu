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

struct MathBlockPairSums;

#line 18 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
struct MathBlockPairSums
{
    float XLargest;
    float YLargest;
    float XSmallest;
    float YSmallest;
    float XSum;
    float YSum;
    float XMean;
    float YMean;
    int XPower;
    int YPower;
    float Covariance;
    float XVariance;
    float YVariance;
    bool Holds;
};

#line 246 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(float value);

#line 130 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockBits32_LeadingZeros_3a1e78f1073bfb8c(unsigned int value);

#line 41 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
__device__ unsigned int cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ToBits_d44b5aaac11eda54(float value);

#line 299 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_CorrelationHolds_5d72520db1ac229f(
    float correlation,
    float covariance,
    float xVariance,
    float yVariance,
    float xLargest,
    float yLargest,
    int xPower,
    int yPower);

#line 189 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Correlation_f417a74ee02ec46f(const float* x, const float* y, int count);

#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Covariance_8796d262954e2488(const float* x, const float* y, int count);

#line 430 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ExactPairShift_bbfd5cda6778ebfc(const float* x, const float* y, int count, int stride, float xMean, float yMean);

#line 204 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_FramePower_135db3e4c8bfae17(float largest);

#line 171 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Intercept_c4cd252b5b66fa15(const float* x, const float* y, int count);

#line 60 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_LargestAndSum_0102421f4497bf87(const float* values, int count, float* largest, float* smallest, float* sum);

#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Lost_4f5ee9b48a97e21b(float value, float scale);

#line 104 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_MeanColumn_a9f688205c175ae6(const float* values, int rows, int columns, int column);

#line 255 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_MeanHolds_fefb56c78b64362e(float sum, float mean);

#line 84 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Mean_6d8207aee4786374(const float* values, int count, float largest, float sum);

#line 486 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(float value, int power);

#line 454 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PairShift_0b04861a921000fb(int exponent);

#line 129 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ MathBlockPairSums cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Passes_f39e43f2714690bc(const float* x, const float* y, int count);

#line 211 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PowerOfTwo_1a9c670b849f775f(int power);

#line 281 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ProductHolds_6833668fd72b7066(
    float product,
    float quotient,
    float mean,
    float xMean,
    float covariance,
    float xLargest,
    int xPower,
    int yPower);

#line 270 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_QuotientHolds_75096bf2776de32a(float quotient, float covariance, float xVariance, float xLargest, int xPower, int yPower);

#line 258 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ResultHolds_d67e671bdbf75bde(float value, int power);

#line 459 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScalePairProduct_efcf7809f5ce32b4(float first, float second, int shift);

#line 354 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledCorrelation_10485d0c55ee163d(
    const float* x,
    const float* y,
    int count,
    float xLargest,
    float yLargest,
    float xSum,
    float ySum);

#line 317 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledCovarianceAbout_6e453b632482f99b(const float* x, const float* y, int count, int stride, float xMean, float yMean);

#line 341 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledIntercept_00f77769a4902dff(const float* x, const float* y, int count, float xLargest, float xSum, float yMean);

#line 327 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledSlope_d22825af8ca41dde(const float* x, const float* y, int count, float xLargest, float xSum, float yMean);

#line 217 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_SecondPass_0d7f08d4d1dbdc10(
    const float* x,
    const float* y,
    int count,
    float xMean,
    float yMean,
    int xPower,
    int yPower,
    float* covariance,
    float* xVariance,
    float* yVariance);

#line 386 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ShiftedCovariance_462a20cc6076e153(
    const float* x,
    const float* y,
    int count,
    int stride,
    float xMean,
    float yMean,
    int* shift,
    float* xSquares);

#line 498 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ShiftedHolds_5f0ae1cc2d76380c(float value, int power, float covariance, int xPower, int yPower);

#line 155 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Slope_f97837cd392c98c8(const float* x, const float* y, int count);

#line 36 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockScale_EvenOf_c327aee29eb72b74(float largest, int highExponent);

#line 24 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(float largest, int highExponent);

#line 33 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(float largest);

#line 43 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(float value, int power);

#line 62 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaledSum_e0eb32e1d9cef87a(const float* values, int count, float scale);

#line 78 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaledVariance_71033ac2de6ef410(const float* values, int count, float scale);

#line 84 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaledVariance_71033ac2de6ef410(const float* values, int count, float scale, float mean);

#line 10 "Shared/MathBlockSquareRoot.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSquareRoot_Of_091d6007b5b342e8(float value);

#line 72 "StatisticsModule.cs"
__device__ float mathblocks_even_scale(float largest, int high_exponent);

#line 66 "StatisticsModule.cs"
__device__ float mathblocks_scaled_sum(const float* values, int count, float scale);

#line 60 "StatisticsModule.cs"
__device__ float mathblocks_square_scale(float largest, int high_exponent);

#line 233 "StatisticsModule.cs"
__device__ void mathblocks_statistics_center_distance(
    const float* values,
    int count,
    float* result,
    float* row_means);

#line 703 "StatisticsModule.cs"
__device__ void mathblocks_statistics_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 144 "StatisticsModule.cs"
__device__ float mathblocks_statistics_distance_correlation_value(
    float covariance_square,
    float left_variance_square,
    float right_variance_square);

#line 280 "StatisticsModule.cs"
__device__ long long mathblocks_statistics_equal_run_pairs(const float* sorted, int count, int stride);

#line 378 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_kendall_value(
    const float* left_values,
    const float* right_values,
    int count,
    float* scratch,
    int stride,
    float* value);

#line 134 "StatisticsModule.cs"
__device__ float mathblocks_statistics_linear_intercept(
    const float* x,
    const float* y,
    int count);

#line 125 "StatisticsModule.cs"
__device__ float mathblocks_statistics_linear_slope(
    const float* x,
    const float* y,
    int count);

#line 53 "StatisticsModule.cs"
__device__ float mathblocks_statistics_mean(const float* values, int count);

#line 201 "StatisticsModule.cs"
__device__ float mathblocks_statistics_median(float* values, int count);

#line 260 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_moment_value(
    const float* values,
    int count,
    float order_value,
    bool central,
    float* value);

#line 674 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_slopes(
    const float* x,
    const float* y,
    int count,
    float* slopes);

#line 154 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pearson(
    const float* left,
    const float* right,
    int count);

#line 116 "StatisticsModule.cs"
__device__ float mathblocks_statistics_population_covariance(
    const float* left,
    const float* right,
    int count);

#line 661 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pseudomedian(
    const float* values,
    int count,
    float* scratch);

#line 78 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_variance(
    const float* values,
    int count,
    float scale);

#line 480 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_weighted_mean(
    const float* values,
    const float* weights,
    int count,
    float value_scale,
    float weight_scale,
    float weight_sum);

#line 450 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_shape_moment_value(
    const float* values,
    int count,
    bool kurtosis,
    float* value);

#line 176 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sort_copy(
    const float* values,
    int count,
    float* result,
    bool descending);

#line 301 "StatisticsModule.cs"
__device__ float* mathblocks_statistics_sort_counting_inversions(
    float* values,
    float* buffer,
    int count,
    int stride,
    long long* inversions);

#line 186 "StatisticsModule.cs"
__device__ float mathblocks_statistics_sorted_quantile(
    const float* sorted,
    int count,
    float probability);

#line 211 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sorted_ranks(
    const float* values,
    int count,
    float* ranks,
    int* order,
    int* buffer);

#line 102 "StatisticsModule.cs"
__device__ float mathblocks_statistics_standard_deviation(
    const float* values,
    int count,
    bool sample);

#line 88 "StatisticsModule.cs"
__device__ float mathblocks_statistics_variance(
    const float* values,
    int count,
    bool sample);

#line 501 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const float* values,
    const float* weights,
    int count,
    int weight_count,
    bool variance,
    float* value);

#line 545 "StatisticsModule.cs"
__device__ int mathblocks_window_pair_series(
    const float* values,
    int count,
    float* kept,
    int capacity);

#line 587 "StatisticsModule.cs"
__device__ void mathblocks_window_pair_values(
    const float* a,
    const float* b,
    int count,
    const float* a_kept,
    const float* b_kept,
    int capacity,
    float* values);

#line 246 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(float value)
#line 247 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
{
    unsigned int csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ToBits_d44b5aaac11eda54(value);
#line 248 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    unsigned int magnitude = ((csharp2cuda_temp_0) & (2147483647u));
    int field = csharp2cuda_i32_from_bits(csharp2cuda_u32_shr(magnitude, 23));
    if (((field) == (255)))
#line 250 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    {
        return 2147483647;
#line 250 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    }
#line 252 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    if (((field) != (0)))
#line 252 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    {
        return csharp2cuda_i32_sub(field, 127);
#line 252 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    }
#line 254 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    if (((magnitude) == (0u)))
#line 254 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    {
        return (-2147483647 - 1);
#line 254 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    }
#line 256 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    return csharp2cuda_i32_sub(csharp2cuda_i32_sub(31, cs2cuda_Supprocom_MathBlocks_MathBlockBits32_LeadingZeros_3a1e78f1073bfb8c(magnitude)), 149);
#line 247 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
}

#line 130 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockBits32_LeadingZeros_3a1e78f1073bfb8c(unsigned int value)
#line 131 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
{
    if (((value) == (0u)))
#line 132 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    {
        return 32;
#line 132 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    }
#line 134 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    int count = 0;
    if (((csharp2cuda_u32_shr(value, 16)) == (0u)))
    {
        int* csharp2cuda_temp_0 = &(count);
#line 137 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
        int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 137 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
        (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, 16));
        unsigned int* csharp2cuda_temp_2 = &(value);
#line 138 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
        unsigned int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 138 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
        (*(csharp2cuda_temp_2) = csharp2cuda_u32_shl(csharp2cuda_temp_3, 16));
#line 136 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    }
#line 141 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    if (((csharp2cuda_u32_shr(value, 24)) == (0u)))
    {
        int* csharp2cuda_temp_4 = &(count);
#line 143 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
        int csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 143 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
        (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(csharp2cuda_temp_5, 8));
        unsigned int* csharp2cuda_temp_6 = &(value);
#line 144 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
        unsigned int csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 144 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
        (*(csharp2cuda_temp_6) = csharp2cuda_u32_shl(csharp2cuda_temp_7, 8));
#line 142 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    }
#line 147 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    if (((csharp2cuda_u32_shr(value, 28)) == (0u)))
    {
        int* csharp2cuda_temp_8 = &(count);
#line 149 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
        int csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
#line 149 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
        (*(csharp2cuda_temp_8) = csharp2cuda_i32_add(csharp2cuda_temp_9, 4));
        unsigned int* csharp2cuda_temp_10 = &(value);
#line 150 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
        unsigned int csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 150 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
        (*(csharp2cuda_temp_10) = csharp2cuda_u32_shl(csharp2cuda_temp_11, 4));
#line 148 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    }
#line 153 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    if (((csharp2cuda_u32_shr(value, 30)) == (0u)))
    {
        int* csharp2cuda_temp_12 = &(count);
#line 155 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
        int csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
#line 155 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
        (*(csharp2cuda_temp_12) = csharp2cuda_i32_add(csharp2cuda_temp_13, 2));
        unsigned int* csharp2cuda_temp_14 = &(value);
#line 156 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
        unsigned int csharp2cuda_temp_15 = *(csharp2cuda_temp_14);
#line 156 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
        (*(csharp2cuda_temp_14) = csharp2cuda_u32_shl(csharp2cuda_temp_15, 2));
#line 154 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    }
#line 159 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    if (((csharp2cuda_u32_shr(value, 31)) == (0u)))
#line 159 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    {
        int* csharp2cuda_temp_16 = &(count);
#line 160 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
        int csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 160 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
        (*(csharp2cuda_temp_16) = csharp2cuda_i32_add(csharp2cuda_temp_17, 1));
#line 159 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    }
#line 161 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    return count;
#line 131 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
}

#line 41 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
__device__ unsigned int cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ToBits_d44b5aaac11eda54(float value)
#line 41 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
{
#line 41 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
    return ((unsigned int)(__float_as_int(value)));
#line 41 "../../Supprocom.MathBlocks/Core/Bits/MathBlockBits32.cs"
}

#line 299 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_CorrelationHolds_5d72520db1ac229f(
    float correlation,
    float covariance,
    float xVariance,
    float yVariance,
    float xLargest,
    float yLargest,
    int xPower,
    int yPower)
#line 308 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    float csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(((float)(xLargest)));
#line 309 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(csharp2cuda_temp_0);
#line 309 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int x = csharp2cuda_i32_sub(csharp2cuda_temp_1, xPower);
    float csharp2cuda_temp_2 = cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(((float)(yLargest)));
#line 310 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(csharp2cuda_temp_2);
#line 310 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int y = csharp2cuda_i32_sub(csharp2cuda_temp_3, yPower);
    bool csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(xVariance, 0);
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_5;
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_4)
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_5 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(yVariance, 0);
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_5 = false;
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_6;
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_5)
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_6 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(correlation, 0);
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_6 = false;
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_7;
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_6)
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_7 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(covariance, csharp2cuda_i32_add(x, y));
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_7 = false;
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_8;
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_7)
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_8 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(xVariance, csharp2cuda_i32_mul(2, x));
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_8 = false;
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_9;
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_8)
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_9 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(yVariance, csharp2cuda_i32_mul(2, y));
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_9 = false;
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 311 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_9;
#line 308 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 189 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Correlation_f417a74ee02ec46f(const float* x, const float* y, int count)
#line 190 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    MathBlockPairSums sums = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Passes_f39e43f2714690bc(x, y, count);
    bool csharp2cuda_temp_0 = (sums).Holds;
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_1;
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_0)
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_2 = (sums).XSmallest;
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_3 = (sums).XPower;
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PowerOfTwo_1a9c670b849f775f(csharp2cuda_temp_3);
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_5 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Lost_4f5ee9b48a97e21b(csharp2cuda_temp_2, csharp2cuda_temp_4);
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = (!(csharp2cuda_temp_5));
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = false;
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_6;
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_1)
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_7 = (sums).YSmallest;
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_8 = (sums).YPower;
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_9 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PowerOfTwo_1a9c670b849f775f(csharp2cuda_temp_8);
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_10 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Lost_4f5ee9b48a97e21b(csharp2cuda_temp_7, csharp2cuda_temp_9);
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_6 = (!(csharp2cuda_temp_10));
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_6 = false;
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 192 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_6)
    {
        float csharp2cuda_temp_11 = (sums).Covariance;
#line 194 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_12 = (sums).XVariance;
#line 194 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_13 = cs2cuda_Supprocom_MathBlocks_MathBlockSquareRoot_Of_091d6007b5b342e8(csharp2cuda_temp_12);
#line 194 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_14 = (sums).YVariance;
#line 194 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_15 = cs2cuda_Supprocom_MathBlocks_MathBlockSquareRoot_Of_091d6007b5b342e8(csharp2cuda_temp_14);
#line 194 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float correlation = __fdiv_rn(csharp2cuda_temp_11, __fmul_rn(csharp2cuda_temp_13, csharp2cuda_temp_15));
        float csharp2cuda_temp_16 = (sums).Covariance;
#line 195 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_17 = (sums).XVariance;
#line 195 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_18 = (sums).YVariance;
#line 195 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_19 = (sums).XLargest;
#line 195 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_20 = (sums).YLargest;
#line 195 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_21 = (sums).XPower;
        int csharp2cuda_temp_22 = (sums).YPower;
#line 195 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        if (cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_CorrelationHolds_5d72520db1ac229f(correlation, csharp2cuda_temp_16, csharp2cuda_temp_17, csharp2cuda_temp_18, csharp2cuda_temp_19, csharp2cuda_temp_20, csharp2cuda_temp_21, csharp2cuda_temp_22))
#line 195 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 197 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            return correlation;
#line 195 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 193 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 200 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_23 = (sums).XLargest;
#line 200 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_24 = (sums).YLargest;
#line 200 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_25 = (sums).XSum;
#line 200 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_26 = (sums).YSum;
#line 200 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledCorrelation_10485d0c55ee163d(x, y, count, csharp2cuda_temp_23, csharp2cuda_temp_24, csharp2cuda_temp_25, csharp2cuda_temp_26);
#line 190 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Covariance_8796d262954e2488(const float* x, const float* y, int count)
#line 146 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    MathBlockPairSums sums = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Passes_f39e43f2714690bc(x, y, count);
    int csharp2cuda_temp_0 = (sums).XPower;
#line 148 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int csharp2cuda_temp_1 = (sums).YPower;
#line 148 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int power = csharp2cuda_i32_sub(csharp2cuda_i32_neg(csharp2cuda_temp_0), csharp2cuda_temp_1);
    bool csharp2cuda_temp_2 = (sums).Holds;
#line 149 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_3;
#line 149 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_2)
#line 149 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 149 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_4 = (sums).Covariance;
#line 149 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ResultHolds_d67e671bdbf75bde(csharp2cuda_temp_4, power);
#line 149 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 149 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 149 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 149 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_3 = false;
#line 149 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 149 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_3)
#line 149 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
        float csharp2cuda_temp_5 = (sums).Covariance;
#line 150 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        return cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(csharp2cuda_temp_5, power);
#line 149 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 151 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_6 = (sums).XMean;
#line 151 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_7 = (sums).YMean;
#line 151 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledCovarianceAbout_6e453b632482f99b(x, y, count, 1, csharp2cuda_temp_6, csharp2cuda_temp_7);
#line 146 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 430 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ExactPairShift_bbfd5cda6778ebfc(const float* x, const float* y, int count, int stride, float xMean, float yMean)
#line 431 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    bool hasProduct = false;
    int most = 0;
    {
#line 434 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int index = 0;
#line 434 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        while (true)
#line 434 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 434 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            if (!(((index) < (count))))
#line 434 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                break;
            {
                float csharp2cuda_temp_1 = (x)[csharp2cuda_i32_mul(index, stride)];
#line 436 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float xDeviation = __fsub_rn(csharp2cuda_temp_1, xMean);
                float csharp2cuda_temp_2 = (y)[csharp2cuda_i32_mul(index, stride)];
#line 437 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float yDeviation = __fsub_rn(csharp2cuda_temp_2, yMean);
                bool csharp2cuda_temp_3;
#line 438 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (!((!(isfinite(xDeviation)))))
#line 438 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 438 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_3 = (!(isfinite(yDeviation)));
#line 438 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 438 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                else
#line 438 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 438 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_3 = true;
#line 438 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 438 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (csharp2cuda_temp_3)
#line 438 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
                    return 0;
#line 438 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 440 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                bool csharp2cuda_temp_4;
#line 440 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (!(((xDeviation) == (0.0f))))
#line 440 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 440 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_4 = ((yDeviation) == (0.0f));
#line 440 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 440 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                else
#line 440 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 440 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_4 = true;
#line 440 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 440 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (csharp2cuda_temp_4)
#line 440 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
                    goto csharp2cuda_for_continue_0;
#line 440 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 442 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                int csharp2cuda_temp_5 = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(xDeviation);
#line 442 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                int csharp2cuda_temp_6 = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(yDeviation);
#line 442 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                int exponent = csharp2cuda_i32_add(csharp2cuda_temp_5, csharp2cuda_temp_6);
                bool csharp2cuda_temp_7;
#line 443 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (!((!(hasProduct))))
#line 443 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 443 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_7 = ((exponent) > (most));
#line 443 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 443 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                else
#line 443 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 443 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_7 = true;
#line 443 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 443 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (csharp2cuda_temp_7)
                {
                    int* csharp2cuda_temp_8 = &(most);
#line 445 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    (*(csharp2cuda_temp_8) = exponent);
                    bool* csharp2cuda_temp_9 = &(hasProduct);
#line 446 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    (*(csharp2cuda_temp_9) = true);
#line 444 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 435 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            }
#line 434 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_for_continue_0:
#line 434 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 434 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 434 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 434 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 450 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int csharp2cuda_temp_10;
#line 450 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (hasProduct)
#line 450 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 450 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_10 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PairShift_0b04861a921000fb(most);
#line 450 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 450 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 450 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 450 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_10 = 0;
#line 450 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 450 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_10;
#line 431 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 204 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_FramePower_135db3e4c8bfae17(float largest)
#line 205 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    int power = csharp2cuda_i32_sub(127, csharp2cuda_i32_shr(__float_as_int(largest), 23));
    int csharp2cuda_temp_0;
#line 207 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((power) > (126)))
#line 207 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 207 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = 126;
#line 207 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 207 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 207 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 207 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_1;
#line 207 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        if (((power) < (csharp2cuda_i32_neg(126))))
#line 207 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 207 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_1 = csharp2cuda_i32_neg(126);
#line 207 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 207 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        else
#line 207 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 207 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_1 = power;
#line 207 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 207 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
#line 207 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 207 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_0;
#line 205 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 171 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Intercept_c4cd252b5b66fa15(const float* x, const float* y, int count)
#line 172 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    MathBlockPairSums sums = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Passes_f39e43f2714690bc(x, y, count);
    if ((sums).Holds)
    {
        float csharp2cuda_temp_0 = (sums).Covariance;
#line 176 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_1 = (sums).XVariance;
#line 176 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float quotient = __fdiv_rn(csharp2cuda_temp_0, csharp2cuda_temp_1);
        float csharp2cuda_temp_2 = (sums).XMean;
#line 177 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_3 = (sums).XPower;
#line 177 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float mean = cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(csharp2cuda_temp_2, csharp2cuda_temp_3);
        float product = __fmul_rn(quotient, mean);
        float csharp2cuda_temp_4 = (sums).Covariance;
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_5 = (sums).XVariance;
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_6 = (sums).XLargest;
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_7 = (sums).XPower;
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_8 = (sums).YPower;
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_9 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_QuotientHolds_75096bf2776de32a(quotient, csharp2cuda_temp_4, csharp2cuda_temp_5, csharp2cuda_temp_6, csharp2cuda_temp_7, csharp2cuda_temp_8);
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_10;
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        if (csharp2cuda_temp_9)
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
            float csharp2cuda_temp_11 = (sums).XMean;
#line 180 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            float csharp2cuda_temp_12 = (sums).Covariance;
#line 180 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            float csharp2cuda_temp_13 = (sums).XLargest;
#line 180 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            int csharp2cuda_temp_14 = (sums).XPower;
#line 180 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            int csharp2cuda_temp_15 = (sums).YPower;
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_10 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ProductHolds_6833668fd72b7066(product, quotient, mean, csharp2cuda_temp_11, csharp2cuda_temp_12, csharp2cuda_temp_13, csharp2cuda_temp_14, csharp2cuda_temp_15);
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        else
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_10 = false;
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        if (csharp2cuda_temp_10)
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 181 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            float csharp2cuda_temp_16 = (sums).YMean;
#line 181 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            int csharp2cuda_temp_17 = (sums).YPower;
#line 181 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            return __fsub_rn(csharp2cuda_temp_16, cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(product, csharp2cuda_i32_neg(csharp2cuda_temp_17)));
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 175 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 184 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_18 = (sums).XLargest;
#line 184 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_19 = (sums).XSum;
#line 184 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_20 = (sums).YMean;
#line 184 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledIntercept_00f77769a4902dff(x, y, count, csharp2cuda_temp_18, csharp2cuda_temp_19, csharp2cuda_temp_20);
#line 172 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 60 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_LargestAndSum_0102421f4497bf87(const float* values, int count, float* largest, float* smallest, float* sum)
#line 61 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    float most = 0.0f;
    float least = __int_as_float(csharp2cuda_i32_from_bits(0x7f800000u));
    float total = 0.0f;
    float correction = 0.0f;
    {
#line 66 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int index = 0;
#line 66 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        while (true)
#line 66 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 66 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            if (!(((index) < (count))))
#line 66 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                break;
            {
                float value = (values)[index];
                float magnitude = fabsf(value);
                float* csharp2cuda_temp_1 = &(most);
#line 70 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_2;
#line 70 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (((magnitude) > (most)))
#line 70 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 70 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_2 = magnitude;
#line 70 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 70 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                else
#line 70 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 70 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_2 = most;
#line 70 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 70 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
                float* csharp2cuda_temp_3 = &(least);
#line 71 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                bool csharp2cuda_temp_4;
#line 71 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (((magnitude) < (least)))
#line 71 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 71 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_4 = ((magnitude) != (0.0f));
#line 71 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 71 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                else
#line 71 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 71 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_4 = false;
#line 71 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 71 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_5;
#line 71 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (csharp2cuda_temp_4)
#line 71 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 71 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_5 = magnitude;
#line 71 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 71 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                else
#line 71 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 71 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_5 = least;
#line 71 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 71 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_3) = csharp2cuda_temp_5);
                float next = __fadd_rn(total, value);
                float* csharp2cuda_temp_6 = &(correction);
#line 73 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 73 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_8;
#line 73 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (((fabsf(total)) >= (magnitude)))
#line 73 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 73 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_8 = __fadd_rn(__fsub_rn(total, next), value);
#line 73 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 73 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                else
#line 73 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 73 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_8 = __fadd_rn(__fsub_rn(value, next), total);
#line 73 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 73 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_6) = __fadd_rn(csharp2cuda_temp_7, csharp2cuda_temp_8));
                float* csharp2cuda_temp_9 = &(total);
#line 74 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_9) = next);
#line 67 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            }
#line 66 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 66 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 66 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 66 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 77 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float* csharp2cuda_temp_10 = largest;
#line 77 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_10) = most);
    float* csharp2cuda_temp_11 = smallest;
#line 78 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_11) = least);
    float* csharp2cuda_temp_12 = sum;
#line 79 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_12) = __fadd_rn(total, correction));
#line 61 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Lost_4f5ee9b48a97e21b(float value, float scale)
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_0;
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((value) != (0.0f)))
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = ((fabsf(__fmul_rn(value, scale))) < (5.551115E-17f));
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = false;
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_0;
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 104 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_MeanColumn_a9f688205c175ae6(const float* values, int rows, int columns, int column)
#line 105 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    float largest = 0.0f;
    {
#line 107 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int row = 0;
#line 107 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        while (true)
#line 107 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 107 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            if (!(((row) < (rows))))
#line 107 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                break;
            {
                float csharp2cuda_temp_1 = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 109 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float magnitude = fabsf(csharp2cuda_temp_1);
                float* csharp2cuda_temp_2 = &(largest);
#line 110 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_3;
#line 110 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (((magnitude) > (largest)))
#line 110 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 110 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_3 = magnitude;
#line 110 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 110 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                else
#line 110 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 110 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_3 = largest;
#line 110 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 110 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 108 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            }
#line 107 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            int* csharp2cuda_temp_0 = &(row);
#line 107 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 107 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 107 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 113 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((csharp2cuda_i32_sub(csharp2cuda_i32_shr(__float_as_int(largest), 23), 127)) >= (-100)))
    {
        float sum = 0.0f;
        {
#line 116 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            int row = 0;
#line 116 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            while (true)
#line 116 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            {
#line 116 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (!(((row) < (rows))))
#line 116 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    break;
                float* csharp2cuda_temp_5 = &(sum);
#line 117 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 117 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_7 = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 117 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_8 = __fdiv_rn(csharp2cuda_temp_7, ((float)(rows)));
#line 117 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, csharp2cuda_temp_8));
#line 116 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                int* csharp2cuda_temp_4 = &(row);
#line 116 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
#line 116 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            }
#line 116 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 118 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        return sum;
#line 114 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 121 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float scale = __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_add(127, 100), 23));
    float scaled = 0.0f;
    {
#line 123 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int row = 0;
#line 123 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        while (true)
#line 123 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 123 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            if (!(((row) < (rows))))
#line 123 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                break;
            float* csharp2cuda_temp_10 = &(scaled);
#line 124 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 124 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            float csharp2cuda_temp_12 = (values)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, columns), column)];
#line 124 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            (*(csharp2cuda_temp_10) = __fadd_rn(csharp2cuda_temp_11, __fmul_rn(csharp2cuda_temp_12, scale)));
#line 123 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            int* csharp2cuda_temp_9 = &(row);
#line 123 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_9));
#line 123 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 123 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 125 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_13 = __fdiv_rn(scaled, ((float)(rows)));
#line 125 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return __fdiv_rn(csharp2cuda_temp_13, scale);
#line 105 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 255 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_MeanHolds_fefb56c78b64362e(float sum, float mean)
#line 255 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
#line 255 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_0;
#line 255 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (!(((sum) == (0.0f))))
#line 255 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 255 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = ((fabsf(mean)) > (1.1754944E-38f));
#line 255 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 255 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 255 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 255 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = true;
#line 255 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 255 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_0;
#line 255 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 84 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Mean_6d8207aee4786374(const float* values, int count, float largest, float sum)
#line 85 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    int exponent = csharp2cuda_i32_sub(csharp2cuda_i32_shr(__float_as_int(largest), 23), 127);
    bool csharp2cuda_temp_0;
#line 87 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (!(((exponent) > (127))))
#line 87 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 87 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = ((exponent) < (96));
#line 87 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 87 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 87 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 87 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = true;
#line 87 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 87 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_0)
#line 87 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
        return __fdiv_rn(sum, ((float)(count)));
#line 87 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 89 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float scale = __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_sub(csharp2cuda_i32_sub(csharp2cuda_i32_add(127, 96), 1), exponent), 23));
    float csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaledSum_e0eb32e1d9cef87a(values, count, scale);
#line 90 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_2 = __fdiv_rn(csharp2cuda_temp_1, ((float)(count)));
#line 90 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return __fdiv_rn(csharp2cuda_temp_2, scale);
#line 85 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 486 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(float value, int power)
#line 487 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    if (((value) == (0.0f)))
#line 488 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
        return true;
#line 488 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 490 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if ((!(isfinite(value))))
#line 490 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
        return false;
#line 490 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 492 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int exponent = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(value);
    bool csharp2cuda_temp_0;
#line 493 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((exponent) >= (-125)))
#line 493 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 493 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_i32_add(exponent, power)) >= (-125));
#line 493 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 493 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 493 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 493 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = false;
#line 493 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 493 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_1;
#line 493 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_0)
#line 493 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 493 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = ((csharp2cuda_i32_add(exponent, power)) <= (127));
#line 493 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 493 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 493 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 493 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = false;
#line 493 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 493 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_1;
#line 487 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 454 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PairShift_0b04861a921000fb(int exponent)
#line 454 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    int csharp2cuda_temp_0;
#line 455 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((exponent) >= (93)))
#line 455 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 455 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_sub(93, exponent);
#line 455 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 455 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 455 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 455 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_1;
#line 455 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        if (((exponent) < (-14)))
#line 455 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 455 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_1 = csharp2cuda_i32_neg(exponent);
#line 455 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 455 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        else
#line 455 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 455 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_1 = 0;
#line 455 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 455 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
#line 455 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 455 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_0;
#line 454 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 129 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ MathBlockPairSums cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Passes_f39e43f2714690bc(const float* x, const float* y, int count)
#line 130 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    MathBlockPairSums sums = MathBlockPairSums{};
    float* csharp2cuda_temp_0 = &((sums).XLargest);
#line 132 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float* csharp2cuda_temp_1 = &((sums).XSmallest);
#line 132 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float* csharp2cuda_temp_2 = &((sums).XSum);
#line 132 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_LargestAndSum_0102421f4497bf87(x, count, csharp2cuda_temp_0, csharp2cuda_temp_1, csharp2cuda_temp_2);
    float* csharp2cuda_temp_3 = &((sums).YLargest);
#line 133 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float* csharp2cuda_temp_4 = &((sums).YSmallest);
#line 133 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float* csharp2cuda_temp_5 = &((sums).YSum);
#line 133 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_LargestAndSum_0102421f4497bf87(y, count, csharp2cuda_temp_3, csharp2cuda_temp_4, csharp2cuda_temp_5);
    float* csharp2cuda_temp_6 = &((sums).XMean);
#line 134 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_7 = (sums).XLargest;
#line 134 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_8 = (sums).XSum;
#line 134 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_9 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Mean_6d8207aee4786374(x, count, csharp2cuda_temp_7, csharp2cuda_temp_8);
#line 134 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_6) = csharp2cuda_temp_9);
    float* csharp2cuda_temp_10 = &((sums).YMean);
#line 135 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_11 = (sums).YLargest;
#line 135 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_12 = (sums).YSum;
#line 135 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_13 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Mean_6d8207aee4786374(y, count, csharp2cuda_temp_11, csharp2cuda_temp_12);
#line 135 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_10) = csharp2cuda_temp_13);
    int* csharp2cuda_temp_14 = &((sums).XPower);
#line 136 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_15 = (sums).XLargest;
#line 136 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_14) = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_FramePower_135db3e4c8bfae17(csharp2cuda_temp_15));
    int* csharp2cuda_temp_16 = &((sums).YPower);
#line 137 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_17 = (sums).YLargest;
#line 137 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_16) = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_FramePower_135db3e4c8bfae17(csharp2cuda_temp_17));
    bool* csharp2cuda_temp_18 = &((sums).Holds);
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_19 = (sums).XMean;
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_20 = (sums).YMean;
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int csharp2cuda_temp_21 = (sums).XPower;
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int csharp2cuda_temp_22 = (sums).YPower;
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float* csharp2cuda_temp_23 = &((sums).Covariance);
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float* csharp2cuda_temp_24 = &((sums).XVariance);
    float* csharp2cuda_temp_25 = &((sums).YVariance);
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_26 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_SecondPass_0d7f08d4d1dbdc10(x, y, count, csharp2cuda_temp_19, csharp2cuda_temp_20, csharp2cuda_temp_21, csharp2cuda_temp_22, csharp2cuda_temp_23, csharp2cuda_temp_24, csharp2cuda_temp_25);
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_27;
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_26)
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 140 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_28 = (sums).XSum;
#line 140 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_29 = (sums).XMean;
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_27 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_MeanHolds_fefb56c78b64362e(csharp2cuda_temp_28, csharp2cuda_temp_29);
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_27 = false;
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_30;
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_27)
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 140 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_31 = (sums).YSum;
#line 140 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_32 = (sums).YMean;
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_30 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_MeanHolds_fefb56c78b64362e(csharp2cuda_temp_31, csharp2cuda_temp_32);
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_30 = false;
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 138 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_18) = csharp2cuda_temp_30);
#line 141 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return sums;
#line 130 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 211 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PowerOfTwo_1a9c670b849f775f(int power)
#line 211 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
#line 211 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_add(127, power), 23));
#line 211 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 281 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ProductHolds_6833668fd72b7066(
    float product,
    float quotient,
    float mean,
    float xMean,
    float covariance,
    float xLargest,
    int xPower,
    int yPower)
#line 290 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    bool csharp2cuda_temp_0;
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((mean) == (0.0f)))
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = ((xMean) != (0.0f));
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = false;
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_1;
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (!(csharp2cuda_temp_0))
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_2 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(mean, 0);
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = (!(csharp2cuda_temp_2));
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = true;
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_3;
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (!(csharp2cuda_temp_1))
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(product, 0);
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_3 = (!(csharp2cuda_temp_4));
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_3 = true;
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_5;
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (!(csharp2cuda_temp_3))
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_6;
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        if (((product) == (0.0f)))
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_6 = ((quotient) != (0.0f));
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        else
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_6 = false;
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_7;
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        if (csharp2cuda_temp_6)
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_7 = ((mean) != (0.0f));
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        else
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_7 = false;
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_5 = csharp2cuda_temp_7;
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_5 = true;
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_5)
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
        return false;
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 293 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int scaleExponent = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(((float)(xLargest)), ((int)(47))));
    bool csharp2cuda_temp_8 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ShiftedHolds_5f0ae1cc2d76380c(product, csharp2cuda_i32_sub(csharp2cuda_i32_neg(yPower), scaleExponent), covariance, xPower, yPower);
#line 294 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_9;
#line 294 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_8)
#line 294 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 294 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_9 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ResultHolds_d67e671bdbf75bde(product, csharp2cuda_i32_neg(yPower));
#line 294 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 294 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 294 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 294 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_9 = false;
#line 294 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 294 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_9;
#line 290 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 270 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_QuotientHolds_75096bf2776de32a(float quotient, float covariance, float xVariance, float xLargest, int xPower, int yPower)
#line 271 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    int scaleExponent = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(((float)(xLargest)), ((int)(47))));
    bool csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(xVariance, 0);
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_1;
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (!((!(csharp2cuda_temp_0))))
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_2 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(xVariance, csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(scaleExponent, xPower)));
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = (!(csharp2cuda_temp_2));
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = true;
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_3;
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (!(csharp2cuda_temp_1))
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(quotient, 0);
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_3 = (!(csharp2cuda_temp_4));
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_3 = true;
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_3)
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
        return false;
#line 273 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 275 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_5 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ShiftedHolds_5f0ae1cc2d76380c(covariance, csharp2cuda_i32_sub(csharp2cuda_i32_neg(xPower), yPower), covariance, xPower, yPower);
#line 275 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_6;
#line 275 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_5)
#line 275 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 275 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_6 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ShiftedHolds_5f0ae1cc2d76380c(quotient, csharp2cuda_i32_sub(csharp2cuda_i32_sub(xPower, yPower), csharp2cuda_i32_mul(2, scaleExponent)), covariance, xPower, yPower);
#line 275 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 275 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 275 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 275 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_6 = false;
#line 275 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 275 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_6;
#line 271 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 258 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ResultHolds_d67e671bdbf75bde(float value, int power)
#line 259 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    if (((value) == (0.0f)))
#line 260 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
        return true;
#line 260 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 262 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(value, 0);
#line 262 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if ((!(csharp2cuda_temp_0)))
#line 262 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
        return false;
#line 262 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 264 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(value);
#line 264 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int exponent = csharp2cuda_i32_add(csharp2cuda_temp_1, power);
    bool csharp2cuda_temp_2;
#line 265 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (!(((exponent) >= (-125))))
#line 265 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 265 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_2 = ((exponent) < (-152));
#line 265 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 265 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 265 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 265 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_2 = true;
#line 265 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 265 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_2;
#line 259 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 459 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScalePairProduct_efcf7809f5ce32b4(float first, float second, int shift)
#line 460 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    bool csharp2cuda_temp_0;
#line 461 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (!(((shift) == (0))))
#line 461 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 461 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = ((first) == (0.0f));
#line 461 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 461 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 461 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 461 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = true;
#line 461 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 461 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_1;
#line 461 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (!(csharp2cuda_temp_0))
#line 461 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 461 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = ((second) == (0.0f));
#line 461 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 461 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 461 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 461 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = true;
#line 461 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 461 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_1)
#line 461 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
        return __fmul_rn(first, second);
#line 461 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 463 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((fabsf(first)) < (fabsf(second))))
    {
        float swap = first;
        float* csharp2cuda_temp_2 = &(first);
#line 466 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        (*(csharp2cuda_temp_2) = second);
        float* csharp2cuda_temp_3 = &(second);
#line 467 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        (*(csharp2cuda_temp_3) = swap);
#line 464 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 470 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((shift) > (0)))
    {
        int csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(first);
#line 472 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int headroom = csharp2cuda_i32_sub(126, csharp2cuda_temp_4);
        int csharp2cuda_temp_5;
#line 473 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        if (((shift) < (headroom)))
#line 473 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 473 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_5 = shift;
#line 473 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 473 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        else
#line 473 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 473 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_5 = headroom;
#line 473 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 473 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int firstShift = csharp2cuda_temp_5;
        int* csharp2cuda_temp_6 = &(firstShift);
#line 474 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_7;
#line 474 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        if (((firstShift) < (0)))
#line 474 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 474 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_7 = 0;
#line 474 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 474 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        else
#line 474 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 474 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_7 = firstShift;
#line 474 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 474 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
        return __fmul_rn(cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(first, firstShift), cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(second, csharp2cuda_i32_sub(shift, firstShift)));
#line 471 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 478 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int csharp2cuda_temp_8;
#line 478 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((shift) > (csharp2cuda_i32_neg(126))))
#line 478 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 478 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_8 = shift;
#line 478 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 478 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 478 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 478 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_8 = csharp2cuda_i32_neg(126);
#line 478 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 478 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int downFirst = csharp2cuda_temp_8;
    return __fmul_rn(cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(first, downFirst), cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(second, csharp2cuda_i32_sub(shift, downFirst)));
#line 460 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 354 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledCorrelation_10485d0c55ee163d(
    const float* x,
    const float* y,
    int count,
    float xLargest,
    float yLargest,
    float xSum,
    float ySum)
#line 362 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    float xScale = cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(((float)(xLargest)));
    float yScale = cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(((float)(yLargest)));
    float csharp2cuda_temp_0;
#line 365 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((xScale) == (1.0f)))
#line 365 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 365 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = xSum;
#line 365 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 365 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 365 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 365 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaledSum_e0eb32e1d9cef87a(x, count, xScale);
#line 365 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 365 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float xMean = __fdiv_rn(csharp2cuda_temp_0, ((float)(count)));
    float csharp2cuda_temp_1;
#line 366 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((yScale) == (1.0f)))
#line 366 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 366 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = ySum;
#line 366 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 366 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 366 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 366 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaledSum_e0eb32e1d9cef87a(y, count, yScale);
#line 366 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 366 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float yMean = __fdiv_rn(csharp2cuda_temp_1, ((float)(count)));
    float products = 0.0f;
    float xSquares = 0.0f;
    float ySquares = 0.0f;
    {
#line 370 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int index = 0;
#line 370 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        while (true)
#line 370 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 370 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            if (!(((index) < (count))))
#line 370 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                break;
            {
                float csharp2cuda_temp_3 = (x)[index];
#line 372 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float dx = __fsub_rn(__fmul_rn(csharp2cuda_temp_3, xScale), xMean);
                float csharp2cuda_temp_4 = (y)[index];
#line 373 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float dy = __fsub_rn(__fmul_rn(csharp2cuda_temp_4, yScale), yMean);
                float* csharp2cuda_temp_5 = &(products);
#line 374 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 374 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, __fmul_rn(dx, dy)));
                float* csharp2cuda_temp_7 = &(xSquares);
#line 375 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
#line 375 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_7) = __fadd_rn(csharp2cuda_temp_8, __fmul_rn(dx, dx)));
                float* csharp2cuda_temp_9 = &(ySquares);
#line 376 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
#line 376 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_9) = __fadd_rn(csharp2cuda_temp_10, __fmul_rn(dy, dy)));
#line 371 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            }
#line 370 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            int* csharp2cuda_temp_2 = &(index);
#line 370 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 370 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 370 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 379 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_11 = __fdiv_rn(products, ((float)(count)));
#line 379 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_12 = __fdiv_rn(xSquares, ((float)(count)));
#line 379 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_13 = cs2cuda_Supprocom_MathBlocks_MathBlockSquareRoot_Of_091d6007b5b342e8(csharp2cuda_temp_12);
#line 379 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_14 = __fdiv_rn(ySquares, ((float)(count)));
#line 379 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_15 = cs2cuda_Supprocom_MathBlocks_MathBlockSquareRoot_Of_091d6007b5b342e8(csharp2cuda_temp_14);
#line 379 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return __fdiv_rn(csharp2cuda_temp_11, __fmul_rn(csharp2cuda_temp_13, csharp2cuda_temp_15));
#line 362 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 317 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledCovarianceAbout_6e453b632482f99b(const float* x, const float* y, int count, int stride, float xMean, float yMean)
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    int shift = {};
    float xSquares = {};
    int* csharp2cuda_temp_0 = &(shift);
#line 321 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float* csharp2cuda_temp_1 = &(xSquares);
#line 321 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float covariance = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ShiftedCovariance_462a20cc6076e153(x, y, count, stride, xMean, yMean, csharp2cuda_temp_0, csharp2cuda_temp_1);
    return cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(covariance, csharp2cuda_i32_neg(shift));
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 341 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledIntercept_00f77769a4902dff(const float* x, const float* y, int count, float xLargest, float xSum, float yMean)
#line 342 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    float xScale = cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(((float)(xLargest)), ((int)(47)));
    float csharp2cuda_temp_0;
#line 344 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((xScale) == (1.0f)))
#line 344 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 344 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = xSum;
#line 344 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 344 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 344 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 344 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaledSum_e0eb32e1d9cef87a(x, count, xScale);
#line 344 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 344 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float xMeanScaled = __fdiv_rn(csharp2cuda_temp_0, ((float)(count)));
    float xMean = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Mean_6d8207aee4786374(x, count, xLargest, xSum);
    int shift = {};
    float xSquares = {};
    int* csharp2cuda_temp_1 = &(shift);
#line 348 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float* csharp2cuda_temp_2 = &(xSquares);
#line 348 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float covariance = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ShiftedCovariance_462a20cc6076e153(x, y, count, 1, xMean, yMean, csharp2cuda_temp_1, csharp2cuda_temp_2);
    float csharp2cuda_temp_3;
#line 349 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((xScale) == (1.0f)))
#line 349 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 349 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_3 = __fdiv_rn(xSquares, ((float)(count)));
#line 349 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 349 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 349 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 349 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaledVariance_71033ac2de6ef410(x, ((int)(count)), ((float)(xScale)));
#line 349 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 349 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float variance = csharp2cuda_temp_3;
    float csharp2cuda_temp_4 = __fdiv_rn(covariance, variance);
#line 350 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int csharp2cuda_temp_5 = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(xScale);
#line 350 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return __fsub_rn(yMean, cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(__fmul_rn(csharp2cuda_temp_4, xMeanScaled), csharp2cuda_i32_sub(csharp2cuda_temp_5, shift)));
#line 342 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 327 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledSlope_d22825af8ca41dde(const float* x, const float* y, int count, float xLargest, float xSum, float yMean)
#line 328 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    float xScale = cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(((float)(xLargest)), ((int)(47)));
    float xMean = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Mean_6d8207aee4786374(x, count, xLargest, xSum);
    int shift = {};
    float xSquares = {};
    int* csharp2cuda_temp_0 = &(shift);
#line 333 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float* csharp2cuda_temp_1 = &(xSquares);
#line 333 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float covariance = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ShiftedCovariance_462a20cc6076e153(x, y, count, 1, xMean, yMean, csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 336 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_2;
#line 336 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((xScale) == (1.0f)))
#line 336 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 336 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_2 = __fdiv_rn(xSquares, ((float)(count)));
#line 336 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 336 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 336 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 336 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_2 = cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaledVariance_71033ac2de6ef410(x, ((int)(count)), ((float)(xScale)));
#line 336 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 336 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float variance = csharp2cuda_temp_2;
    float csharp2cuda_temp_3 = __fdiv_rn(covariance, variance);
#line 337 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(xScale);
#line 337 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(csharp2cuda_temp_3, csharp2cuda_i32_sub(csharp2cuda_i32_mul(2, csharp2cuda_temp_4), shift));
#line 328 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 217 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_SecondPass_0d7f08d4d1dbdc10(
    const float* x,
    const float* y,
    int count,
    float xMean,
    float yMean,
    int xPower,
    int yPower,
    float* covariance,
    float* xVariance,
    float* yVariance)
#line 228 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    float xScale = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PowerOfTwo_1a9c670b849f775f(xPower);
    float yScale = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PowerOfTwo_1a9c670b849f775f(yPower);
    float products = 0.0f;
    float xSquares = 0.0f;
    float ySquares = 0.0f;
    bool lost = false;
    {
#line 235 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int index = 0;
#line 235 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        while (true)
#line 235 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 235 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            if (!(((index) < (count))))
#line 235 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                break;
            {
                float csharp2cuda_temp_1 = (x)[index];
#line 237 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float xDeviation = __fsub_rn(csharp2cuda_temp_1, xMean);
                float csharp2cuda_temp_2 = (y)[index];
#line 238 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float yDeviation = __fsub_rn(csharp2cuda_temp_2, yMean);
                float dx = __fmul_rn(xDeviation, xScale);
                float dy = __fmul_rn(yDeviation, yScale);
                float* csharp2cuda_temp_3 = &(products);
#line 241 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 241 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, __fmul_rn(dx, dy)));
                float* csharp2cuda_temp_5 = &(xSquares);
#line 242 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 242 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, __fmul_rn(dx, dx)));
                float* csharp2cuda_temp_7 = &(ySquares);
#line 243 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
#line 243 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_7) = __fadd_rn(csharp2cuda_temp_8, __fmul_rn(dy, dy)));
                bool* csharp2cuda_temp_9 = &(lost);
#line 244 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                bool csharp2cuda_temp_10;
#line 244 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (!(lost))
#line 244 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 244 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_10 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Lost_4f5ee9b48a97e21b(xDeviation, xScale);
#line 244 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 244 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                else
#line 244 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 244 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_10 = true;
#line 244 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 244 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                bool csharp2cuda_temp_11;
#line 244 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (!(csharp2cuda_temp_10))
#line 244 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 244 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_11 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Lost_4f5ee9b48a97e21b(yDeviation, yScale);
#line 244 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 244 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                else
#line 244 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 244 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_11 = true;
#line 244 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 244 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
#line 236 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            }
#line 235 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 235 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 235 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 235 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 247 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float* csharp2cuda_temp_12 = covariance;
#line 247 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_13 = __fdiv_rn(products, ((float)(count)));
#line 247 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
    float* csharp2cuda_temp_14 = xVariance;
#line 248 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_15 = __fdiv_rn(xSquares, ((float)(count)));
#line 248 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_14) = csharp2cuda_temp_15);
    float* csharp2cuda_temp_16 = yVariance;
#line 249 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_17 = __fdiv_rn(ySquares, ((float)(count)));
#line 249 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_16) = csharp2cuda_temp_17);
    bool csharp2cuda_temp_18;
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if ((!(lost)))
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_18 = isfinite(products);
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_18 = false;
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_19;
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_18)
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_19 = isfinite(xSquares);
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_19 = false;
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_20;
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_19)
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_20 = isfinite(ySquares);
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_20 = false;
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_21;
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_20)
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_22 = *(covariance);
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_21 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(csharp2cuda_temp_22, 0);
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_21 = false;
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 250 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_21;
#line 228 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 386 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ShiftedCovariance_462a20cc6076e153(
    const float* x,
    const float* y,
    int count,
    int stride,
    float xMean,
    float yMean,
    int* shift,
    float* xSquares)
#line 395 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    float largest = 0.0f;
    float sum = 0.0f;
    float squares = 0.0f;
    {
#line 399 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int index = 0;
#line 399 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        while (true)
#line 399 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 399 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            if (!(((index) < (count))))
#line 399 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                break;
            {
                float csharp2cuda_temp_1 = (x)[csharp2cuda_i32_mul(index, stride)];
#line 401 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float xDeviation = __fsub_rn(csharp2cuda_temp_1, xMean);
                float csharp2cuda_temp_2 = (y)[csharp2cuda_i32_mul(index, stride)];
#line 402 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float product = __fmul_rn(xDeviation, __fsub_rn(csharp2cuda_temp_2, yMean));
                float* csharp2cuda_temp_3 = &(sum);
#line 403 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 403 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, product));
                float* csharp2cuda_temp_5 = &(squares);
#line 404 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 404 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, __fmul_rn(xDeviation, xDeviation)));
                float magnitude = fabsf(product);
                float* csharp2cuda_temp_7 = &(largest);
#line 406 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_8;
#line 406 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (((magnitude) > (largest)))
#line 406 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 406 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_8 = magnitude;
#line 406 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 406 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                else
#line 406 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 406 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_8 = largest;
#line 406 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 406 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 400 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            }
#line 399 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 399 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 399 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 399 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 412 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_9;
#line 412 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((largest) >= (__int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_add(csharp2cuda_i32_add(127, -14), 1), 23)))))
#line 412 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 412 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_9 = ((largest) < (__int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_add(127, 93), 23))));
#line 412 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 412 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 412 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 412 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_9 = false;
#line 412 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 412 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool settled = csharp2cuda_temp_9;
#line 414 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int csharp2cuda_temp_10;
#line 414 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (settled)
#line 414 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 414 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_10 = 0;
#line 414 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 414 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 414 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 414 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_10 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ExactPairShift_bbfd5cda6778ebfc(x, y, count, stride, xMean, yMean);
#line 414 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 414 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int selected = csharp2cuda_temp_10;
    int* csharp2cuda_temp_11 = shift;
#line 415 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_11) = selected);
    float* csharp2cuda_temp_12 = xSquares;
#line 416 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_12) = squares);
    if (((selected) != (0)))
    {
        float* csharp2cuda_temp_13 = &(sum);
#line 419 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        (*(csharp2cuda_temp_13) = 0.0f);
        {
#line 420 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            int index = 0;
#line 420 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            while (true)
#line 420 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            {
#line 420 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (!(((index) < (count))))
#line 420 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    break;
                float* csharp2cuda_temp_15 = &(sum);
#line 421 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_16 = *(csharp2cuda_temp_15);
#line 421 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_17 = (x)[csharp2cuda_i32_mul(index, stride)];
#line 421 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_18 = (y)[csharp2cuda_i32_mul(index, stride)];
#line 421 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_19 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScalePairProduct_efcf7809f5ce32b4(__fsub_rn(csharp2cuda_temp_17, xMean), __fsub_rn(csharp2cuda_temp_18, yMean), selected);
#line 421 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_15) = __fadd_rn(csharp2cuda_temp_16, csharp2cuda_temp_19));
#line 420 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                int* csharp2cuda_temp_14 = &(index);
#line 420 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
#line 420 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            }
#line 420 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 418 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 424 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return __fdiv_rn(sum, ((float)(count)));
#line 395 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 498 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ShiftedHolds_5f0ae1cc2d76380c(float value, int power, float covariance, int xPower, int yPower)
#line 499 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    if (((value) == (0.0f)))
#line 500 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
        return true;
#line 500 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 503 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int lowest = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PairShift_0b04861a921000fb(csharp2cuda_i32_sub(csharp2cuda_i32_sub(4, xPower), yPower));
    int csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(covariance);
#line 504 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int highest = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PairShift_0b04861a921000fb(csharp2cuda_i32_sub(csharp2cuda_i32_sub(csharp2cuda_i32_sub(csharp2cuda_temp_0, xPower), yPower), 2));
    int csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(value);
#line 505 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int exponent = csharp2cuda_i32_add(csharp2cuda_temp_1, power);
    bool csharp2cuda_temp_2;
#line 506 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((csharp2cuda_i32_add(exponent, lowest)) >= (-125)))
#line 506 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 506 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_2 = ((csharp2cuda_i32_add(exponent, highest)) < (127));
#line 506 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 506 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 506 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 506 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_2 = false;
#line 506 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 506 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_2;
#line 499 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 155 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Slope_f97837cd392c98c8(const float* x, const float* y, int count)
#line 156 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    MathBlockPairSums sums = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Passes_f39e43f2714690bc(x, y, count);
    if ((sums).Holds)
    {
        float csharp2cuda_temp_0 = (sums).Covariance;
#line 160 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_1 = (sums).XVariance;
#line 160 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float quotient = __fdiv_rn(csharp2cuda_temp_0, csharp2cuda_temp_1);
        int csharp2cuda_temp_2 = (sums).XPower;
#line 161 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_3 = (sums).YPower;
#line 161 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int power = csharp2cuda_i32_sub(csharp2cuda_temp_2, csharp2cuda_temp_3);
        float csharp2cuda_temp_4 = (sums).Covariance;
#line 162 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_5 = (sums).XVariance;
#line 162 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_6 = (sums).XLargest;
#line 162 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_7 = (sums).XPower;
#line 162 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_8 = (sums).YPower;
#line 162 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_9 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_QuotientHolds_75096bf2776de32a(quotient, csharp2cuda_temp_4, csharp2cuda_temp_5, csharp2cuda_temp_6, csharp2cuda_temp_7, csharp2cuda_temp_8);
#line 162 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_10;
#line 162 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        if (csharp2cuda_temp_9)
#line 162 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 162 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_10 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ResultHolds_d67e671bdbf75bde(quotient, power);
#line 162 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 162 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        else
#line 162 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 162 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_10 = false;
#line 162 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 162 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        if (csharp2cuda_temp_10)
#line 162 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 164 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            return cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(quotient, power);
#line 162 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 159 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 167 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_11 = (sums).XLargest;
#line 167 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_12 = (sums).XSum;
#line 167 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_13 = (sums).YMean;
#line 167 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledSlope_d22825af8ca41dde(x, y, count, csharp2cuda_temp_11, csharp2cuda_temp_12, csharp2cuda_temp_13);
#line 156 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 36 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockScale_EvenOf_c327aee29eb72b74(float largest, int highExponent)
#line 37 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
{
    float scale = cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(((float)(largest)), ((int)(highExponent)));
    float csharp2cuda_temp_0;
#line 39 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    if (((csharp2cuda_i32_and(csharp2cuda_i32_shr(__float_as_int(scale), 23), 1)) == (0)))
#line 39 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    {
#line 39 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        csharp2cuda_temp_0 = __fmul_rn(scale, 0.5f);
#line 39 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    }
#line 39 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    else
#line 39 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    {
#line 39 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        csharp2cuda_temp_0 = scale;
#line 39 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    }
#line 39 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    return csharp2cuda_temp_0;
#line 37 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
}

#line 24 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(float largest, int highExponent)
#line 25 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
{
    int exponent = csharp2cuda_i32_sub(csharp2cuda_i32_shr(__float_as_int(largest), 23), 127);
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    int csharp2cuda_temp_0;
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    if (((exponent) > (127)))
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    {
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        csharp2cuda_temp_0 = 0;
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    }
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    else
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    {
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        int csharp2cuda_temp_1;
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        if (((exponent) >= (highExponent)))
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        {
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            csharp2cuda_temp_1 = csharp2cuda_i32_sub(csharp2cuda_i32_sub(highExponent, 1), exponent);
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        }
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        else
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        {
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            int csharp2cuda_temp_2;
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            if (((exponent) < (-7)))
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            {
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                csharp2cuda_temp_2 = csharp2cuda_i32_neg(exponent);
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            }
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            else
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            {
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                csharp2cuda_temp_2 = 0;
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            }
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            csharp2cuda_temp_1 = csharp2cuda_temp_2;
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        }
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    }
#line 29 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    int power = csharp2cuda_temp_0;
    return __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_add(127, power), 23));
#line 25 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
}

#line 33 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(float largest)
#line 33 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
{
#line 33 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(((float)(largest)), ((int)(16)));
#line 33 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
}

#line 43 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(float value, int power)
#line 44 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
{
    bool csharp2cuda_temp_0;
#line 45 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    if (!(((power) == (0))))
#line 45 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    {
#line 45 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        csharp2cuda_temp_0 = ((value) == (0.0f));
#line 45 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    }
#line 45 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    else
#line 45 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    {
#line 45 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        csharp2cuda_temp_0 = true;
#line 45 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    }
#line 45 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    bool csharp2cuda_temp_1;
#line 45 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    if (!(csharp2cuda_temp_0))
#line 45 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    {
#line 45 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        csharp2cuda_temp_1 = (!(isfinite(value)));
#line 45 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    }
#line 45 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    else
#line 45 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    {
#line 45 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        csharp2cuda_temp_1 = true;
#line 45 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    }
#line 45 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    if (csharp2cuda_temp_1)
#line 45 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    {
        return value;
#line 45 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    }
#line 47 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    int csharp2cuda_temp_2;
#line 47 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    if (((power) > (0)))
#line 47 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    {
#line 47 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        csharp2cuda_temp_2 = 100;
#line 47 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    }
#line 47 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    else
#line 47 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    {
#line 47 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        csharp2cuda_temp_2 = csharp2cuda_i32_neg(100);
#line 47 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    }
#line 47 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    int step = csharp2cuda_temp_2;
    float stepScale = __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_add(127, step), 23));
    int remaining = power;
    while (true)
#line 50 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    {
#line 50 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        bool csharp2cuda_temp_3;
#line 50 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        if (!(((remaining) > (100))))
#line 50 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        {
#line 50 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            csharp2cuda_temp_3 = ((remaining) < (csharp2cuda_i32_neg(100)));
#line 50 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        }
#line 50 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        else
#line 50 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        {
#line 50 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            csharp2cuda_temp_3 = true;
#line 50 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        }
#line 50 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        if (!(csharp2cuda_temp_3))
#line 50 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            break;
        {
            float* csharp2cuda_temp_4 = &(value);
#line 52 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 52 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            (*(csharp2cuda_temp_4) = __fmul_rn(csharp2cuda_temp_5, stepScale));
            bool csharp2cuda_temp_6;
#line 53 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            if (!(((value) == (0.0f))))
#line 53 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            {
#line 53 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                csharp2cuda_temp_6 = (!(isfinite(value)));
#line 53 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            }
#line 53 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            else
#line 53 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            {
#line 53 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                csharp2cuda_temp_6 = true;
#line 53 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            }
#line 53 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            if (csharp2cuda_temp_6)
#line 53 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            {
                return value;
#line 53 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            }
#line 55 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            int* csharp2cuda_temp_7 = &(remaining);
#line 55 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            int csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
#line 55 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            (*(csharp2cuda_temp_7) = csharp2cuda_i32_sub(csharp2cuda_temp_8, step));
#line 51 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        }
#line 50 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    }
#line 58 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    return __fmul_rn(value, __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_add(127, remaining), 23)));
#line 44 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
}

#line 62 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaledSum_e0eb32e1d9cef87a(const float* values, int count, float scale)
#line 63 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
{
    float sum = 0.0f;
    float correction = 0.0f;
    {
#line 66 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        int index = 0;
#line 66 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        while (true)
#line 66 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        {
#line 66 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            if (!(((index) < (count))))
#line 66 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                break;
            {
                float csharp2cuda_temp_1 = (values)[index];
#line 68 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                float value = __fmul_rn(csharp2cuda_temp_1, scale);
                float next = __fadd_rn(sum, value);
                float* csharp2cuda_temp_2 = &(correction);
#line 70 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 70 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                float csharp2cuda_temp_4;
#line 70 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
#line 70 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                {
#line 70 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(sum, next), value);
#line 70 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                }
#line 70 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                else
#line 70 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                {
#line 70 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(value, next), sum);
#line 70 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                }
#line 70 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
                float* csharp2cuda_temp_5 = &(sum);
#line 71 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                (*(csharp2cuda_temp_5) = next);
#line 67 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            }
#line 66 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 66 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 66 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        }
#line 66 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    }
#line 74 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    return __fadd_rn(sum, correction);
#line 63 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
}

#line 78 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaledVariance_71033ac2de6ef410(const float* values, int count, float scale)
#line 79 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
{
    float csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaledSum_e0eb32e1d9cef87a(values, count, scale);
#line 80 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    float csharp2cuda_temp_1 = __fdiv_rn(csharp2cuda_temp_0, ((float)(count)));
#line 80 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaledVariance_71033ac2de6ef410(values, ((int)(count)), ((float)(scale)), ((float)(csharp2cuda_temp_1)));
#line 79 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
}

#line 84 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaledVariance_71033ac2de6ef410(const float* values, int count, float scale, float mean)
#line 85 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
{
    float sum = 0.0f;
    {
#line 87 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        int index = 0;
#line 87 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        while (true)
#line 87 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        {
#line 87 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            if (!(((index) < (count))))
#line 87 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                break;
            {
                float csharp2cuda_temp_1 = (values)[index];
#line 89 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_1, scale), mean);
                float* csharp2cuda_temp_2 = &(sum);
#line 90 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 90 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, __fmul_rn(difference, difference)));
#line 88 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            }
#line 87 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 87 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 87 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
        }
#line 87 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    }
#line 93 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
    return __fdiv_rn(sum, ((float)(count)));
#line 85 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockScale.cs"
}

#line 10 "Shared/MathBlockSquareRoot.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockSquareRoot_Of_091d6007b5b342e8(float value)
#line 10 "Shared/MathBlockSquareRoot.cs"
{
#line 10 "Shared/MathBlockSquareRoot.cs"
    return mathblocks_square_root(value);
#line 10 "Shared/MathBlockSquareRoot.cs"
}

#line 72 "StatisticsModule.cs"
__device__ float mathblocks_even_scale(float largest, int high_exponent)
#line 74 "StatisticsModule.cs"
{
    return cs2cuda_Supprocom_MathBlocks_MathBlockScale_EvenOf_c327aee29eb72b74(largest, high_exponent);
#line 74 "StatisticsModule.cs"
}

#line 66 "StatisticsModule.cs"
__device__ float mathblocks_scaled_sum(const float* values, int count, float scale)
#line 68 "StatisticsModule.cs"
{
    return cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaledSum_e0eb32e1d9cef87a(values, count, scale);
#line 68 "StatisticsModule.cs"
}

#line 60 "StatisticsModule.cs"
__device__ float mathblocks_square_scale(float largest, int high_exponent)
#line 62 "StatisticsModule.cs"
{
    return cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(((float)(largest)), ((int)(high_exponent)));
#line 62 "StatisticsModule.cs"
}

#line 233 "StatisticsModule.cs"
__device__ void mathblocks_statistics_center_distance(
    const float* values,
    int count,
    float* result,
    float* row_means)
#line 239 "StatisticsModule.cs"
{
    float total_mean = 0.0f;
    {
#line 241 "StatisticsModule.cs"
        int row = 0;
#line 241 "StatisticsModule.cs"
        while (true)
#line 241 "StatisticsModule.cs"
        {
#line 241 "StatisticsModule.cs"
            if (!(((row) < (count))))
#line 241 "StatisticsModule.cs"
                break;
            {
                float* csharp2cuda_temp_1 = &((row_means)[row]);
#line 243 "StatisticsModule.cs"
                (*(csharp2cuda_temp_1) = 0.0f);
                {
#line 244 "StatisticsModule.cs"
                    int column = 0;
#line 244 "StatisticsModule.cs"
                    while (true)
#line 244 "StatisticsModule.cs"
                    {
#line 244 "StatisticsModule.cs"
                        if (!(((column) < (count))))
#line 244 "StatisticsModule.cs"
                            break;
                        {
                            float csharp2cuda_temp_3 = (values)[row];
#line 246 "StatisticsModule.cs"
                            float csharp2cuda_temp_4 = (values)[column];
#line 246 "StatisticsModule.cs"
                            float distance = fabsf(__fsub_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
                            float* csharp2cuda_temp_5 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, count), column)]);
#line 247 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_5) = distance);
                            float* csharp2cuda_temp_6 = &((row_means)[row]);
#line 248 "StatisticsModule.cs"
                            float csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 248 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_6) = __fadd_rn(csharp2cuda_temp_7, distance));
                            float* csharp2cuda_temp_8 = &(total_mean);
#line 249 "StatisticsModule.cs"
                            float csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
#line 249 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_8) = __fadd_rn(csharp2cuda_temp_9, distance));
#line 245 "StatisticsModule.cs"
                        }
#line 244 "StatisticsModule.cs"
                        int* csharp2cuda_temp_2 = &(column);
#line 244 "StatisticsModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 244 "StatisticsModule.cs"
                    }
#line 244 "StatisticsModule.cs"
                }
#line 251 "StatisticsModule.cs"
                float* csharp2cuda_temp_10 = &((row_means)[row]);
#line 251 "StatisticsModule.cs"
                float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 251 "StatisticsModule.cs"
                (*(csharp2cuda_temp_10) = __fdiv_rn(csharp2cuda_temp_11, ((float)(count))));
#line 242 "StatisticsModule.cs"
            }
#line 241 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(row);
#line 241 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 241 "StatisticsModule.cs"
        }
#line 241 "StatisticsModule.cs"
    }
#line 253 "StatisticsModule.cs"
    float* csharp2cuda_temp_12 = &(total_mean);
#line 253 "StatisticsModule.cs"
    float csharp2cuda_temp_13 = *(csharp2cuda_temp_12);
#line 253 "StatisticsModule.cs"
    (*(csharp2cuda_temp_12) = __fdiv_rn(csharp2cuda_temp_13, ((float)(csharp2cuda_i32_mul(count, count)))));
    {
#line 254 "StatisticsModule.cs"
        int row = 0;
#line 254 "StatisticsModule.cs"
        while (true)
#line 254 "StatisticsModule.cs"
        {
#line 254 "StatisticsModule.cs"
            if (!(((row) < (count))))
#line 254 "StatisticsModule.cs"
                break;
            {
#line 255 "StatisticsModule.cs"
                int column = 0;
#line 255 "StatisticsModule.cs"
                while (true)
#line 255 "StatisticsModule.cs"
                {
#line 255 "StatisticsModule.cs"
                    if (!(((column) < (count))))
#line 255 "StatisticsModule.cs"
                        break;
                    float* csharp2cuda_temp_16 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, count), column)]);
#line 256 "StatisticsModule.cs"
                    float csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
                    float csharp2cuda_temp_18 = (row_means)[row];
#line 257 "StatisticsModule.cs"
                    float csharp2cuda_temp_19 = (row_means)[column];
#line 256 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_16) = __fsub_rn(csharp2cuda_temp_17, __fsub_rn(__fadd_rn(csharp2cuda_temp_18, csharp2cuda_temp_19), total_mean)));
#line 255 "StatisticsModule.cs"
                    int* csharp2cuda_temp_15 = &(column);
#line 255 "StatisticsModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_15));
#line 255 "StatisticsModule.cs"
                }
#line 255 "StatisticsModule.cs"
            }
#line 254 "StatisticsModule.cs"
            int* csharp2cuda_temp_14 = &(row);
#line 254 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
#line 254 "StatisticsModule.cs"
        }
#line 254 "StatisticsModule.cs"
    }
#line 239 "StatisticsModule.cs"
}

#line 703 "StatisticsModule.cs"
__device__ void mathblocks_statistics_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 709 "StatisticsModule.cs"
{
    int thread = threadIdx.x;
    MathBlockSlot* csharp2cuda_temp_0;
#line 711 "StatisticsModule.cs"
    if (((input_count) > (0)))
#line 711 "StatisticsModule.cs"
    {
#line 711 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
#line 711 "StatisticsModule.cs"
    }
#line 711 "StatisticsModule.cs"
    else
#line 711 "StatisticsModule.cs"
    {
#line 711 "StatisticsModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
#line 711 "StatisticsModule.cs"
    }
#line 711 "StatisticsModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
    MathBlockSlot* csharp2cuda_temp_1;
#line 712 "StatisticsModule.cs"
    if (((input_count) > (1)))
#line 712 "StatisticsModule.cs"
    {
#line 712 "StatisticsModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
#line 712 "StatisticsModule.cs"
    }
#line 712 "StatisticsModule.cs"
    else
#line 712 "StatisticsModule.cs"
    {
#line 712 "StatisticsModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
#line 712 "StatisticsModule.cs"
    }
#line 712 "StatisticsModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
    if (((thread) == (0)))
    {
        float* csharp2cuda_temp_2 = &((output)->scalar_value);
#line 715 "StatisticsModule.cs"
        (*(csharp2cuda_temp_2) = 0.0f);
        int* csharp2cuda_temp_3 = &((output)->boolean_value);
#line 716 "StatisticsModule.cs"
        (*(csharp2cuda_temp_3) = 0);
        int* csharp2cuda_temp_4 = &((output)->rows);
#line 717 "StatisticsModule.cs"
        (*(csharp2cuda_temp_4) = 0);
        int* csharp2cuda_temp_5 = &((output)->count);
#line 718 "StatisticsModule.cs"
        (*(csharp2cuda_temp_5) = 0);
        int* csharp2cuda_temp_6 = &((output)->valid);
#line 719 "StatisticsModule.cs"
        bool csharp2cuda_temp_7;
#line 719 "StatisticsModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
#line 719 "StatisticsModule.cs"
        {
#line 719 "StatisticsModule.cs"
            csharp2cuda_temp_7 = (first)->valid;
#line 719 "StatisticsModule.cs"
        }
#line 719 "StatisticsModule.cs"
        else
#line 719 "StatisticsModule.cs"
        {
#line 719 "StatisticsModule.cs"
            csharp2cuda_temp_7 = true;
#line 719 "StatisticsModule.cs"
        }
#line 719 "StatisticsModule.cs"
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
        if (((((void*)(second))) != (((void*)(nullptr)))))
#line 720 "StatisticsModule.cs"
        {
            int* csharp2cuda_temp_8 = &((output)->valid);
#line 721 "StatisticsModule.cs"
            bool csharp2cuda_temp_9 = (output)->valid;
#line 721 "StatisticsModule.cs"
            bool csharp2cuda_temp_10;
#line 721 "StatisticsModule.cs"
            if (csharp2cuda_temp_9)
#line 721 "StatisticsModule.cs"
            {
#line 721 "StatisticsModule.cs"
                csharp2cuda_temp_10 = (second)->valid;
#line 721 "StatisticsModule.cs"
            }
#line 721 "StatisticsModule.cs"
            else
#line 721 "StatisticsModule.cs"
            {
#line 721 "StatisticsModule.cs"
                csharp2cuda_temp_10 = false;
#line 721 "StatisticsModule.cs"
            }
#line 721 "StatisticsModule.cs"
            (*(csharp2cuda_temp_8) = csharp2cuda_temp_10);
#line 720 "StatisticsModule.cs"
        }
#line 714 "StatisticsModule.cs"
    }
#line 723 "StatisticsModule.cs"
    __syncthreads();
    bool csharp2cuda_temp_11 = (output)->valid;
#line 724 "StatisticsModule.cs"
    if ((!(csharp2cuda_temp_11)))
#line 724 "StatisticsModule.cs"
    {
        return;
#line 724 "StatisticsModule.cs"
    }
#line 727 "StatisticsModule.cs"
    float* csharp2cuda_temp_12;
#line 727 "StatisticsModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
#line 727 "StatisticsModule.cs"
    {
#line 727 "StatisticsModule.cs"
        csharp2cuda_temp_12 = ((float*)(nullptr));
#line 727 "StatisticsModule.cs"
    }
#line 727 "StatisticsModule.cs"
    else
#line 727 "StatisticsModule.cs"
    {
#line 727 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_13 = (first)->data_pointer;
#line 727 "StatisticsModule.cs"
        csharp2cuda_temp_12 = ((float*)(csharp2cuda_temp_13));
#line 727 "StatisticsModule.cs"
    }
#line 727 "StatisticsModule.cs"
    const float* a = csharp2cuda_temp_12;
    float* csharp2cuda_temp_14;
#line 728 "StatisticsModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
#line 728 "StatisticsModule.cs"
    {
#line 728 "StatisticsModule.cs"
        csharp2cuda_temp_14 = ((float*)(nullptr));
#line 728 "StatisticsModule.cs"
    }
#line 728 "StatisticsModule.cs"
    else
#line 728 "StatisticsModule.cs"
    {
#line 728 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_15 = (second)->data_pointer;
#line 728 "StatisticsModule.cs"
        csharp2cuda_temp_14 = ((float*)(csharp2cuda_temp_15));
#line 728 "StatisticsModule.cs"
    }
#line 728 "StatisticsModule.cs"
    const float* b = csharp2cuda_temp_14;
    unsigned long long csharp2cuda_temp_16 = (output)->data_pointer;
#line 729 "StatisticsModule.cs"
    float* result = ((float*)(csharp2cuda_temp_16));
    unsigned long long csharp2cuda_temp_17 = (output)->scratch_pointer;
#line 730 "StatisticsModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_17));
#line 737 "StatisticsModule.cs"
    bool csharp2cuda_temp_18;
#line 737 "StatisticsModule.cs"
    if (((opcode) == (3)))
#line 737 "StatisticsModule.cs"
    {
#line 737 "StatisticsModule.cs"
        int csharp2cuda_temp_19 = (first)->count;
#line 737 "StatisticsModule.cs"
        csharp2cuda_temp_18 = ((csharp2cuda_temp_19) > (0));
#line 737 "StatisticsModule.cs"
    }
#line 737 "StatisticsModule.cs"
    else
#line 737 "StatisticsModule.cs"
    {
#line 737 "StatisticsModule.cs"
        csharp2cuda_temp_18 = false;
#line 737 "StatisticsModule.cs"
    }
#line 737 "StatisticsModule.cs"
    bool csharp2cuda_temp_20;
#line 737 "StatisticsModule.cs"
    if (csharp2cuda_temp_18)
#line 737 "StatisticsModule.cs"
    {
#line 737 "StatisticsModule.cs"
        int csharp2cuda_temp_21 = (first)->count;
#line 737 "StatisticsModule.cs"
        int csharp2cuda_temp_22 = (second)->count;
#line 737 "StatisticsModule.cs"
        csharp2cuda_temp_20 = ((csharp2cuda_temp_21) == (csharp2cuda_temp_22));
#line 737 "StatisticsModule.cs"
    }
#line 737 "StatisticsModule.cs"
    else
#line 737 "StatisticsModule.cs"
    {
#line 737 "StatisticsModule.cs"
        csharp2cuda_temp_20 = false;
#line 737 "StatisticsModule.cs"
    }
#line 737 "StatisticsModule.cs"
    bool csharp2cuda_temp_23;
#line 737 "StatisticsModule.cs"
    if (csharp2cuda_temp_20)
#line 737 "StatisticsModule.cs"
    {
#line 737 "StatisticsModule.cs"
        csharp2cuda_temp_23 = ((((void*)(scratch))) != (((void*)(nullptr))));
#line 737 "StatisticsModule.cs"
    }
#line 737 "StatisticsModule.cs"
    else
#line 737 "StatisticsModule.cs"
    {
#line 737 "StatisticsModule.cs"
        csharp2cuda_temp_23 = false;
#line 737 "StatisticsModule.cs"
    }
#line 737 "StatisticsModule.cs"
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
#line 748 "StatisticsModule.cs"
        float left_scale = mathblocks_square_values_scale(a, distance_count, 16);
        float right_scale = mathblocks_square_values_scale(b, distance_count, 16);
        {
#line 750 "StatisticsModule.cs"
            int row = thread;
#line 750 "StatisticsModule.cs"
            while (true)
#line 750 "StatisticsModule.cs"
            {
#line 750 "StatisticsModule.cs"
                if (!(((row) < (distance_count))))
#line 750 "StatisticsModule.cs"
                    break;
                {
                    float* csharp2cuda_temp_26 = &((row_means)[row]);
#line 752 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_26) = 0.0f);
                    {
#line 753 "StatisticsModule.cs"
                        int column = 0;
#line 753 "StatisticsModule.cs"
                        while (true)
#line 753 "StatisticsModule.cs"
                        {
#line 753 "StatisticsModule.cs"
                            if (!(((column) < (distance_count))))
#line 753 "StatisticsModule.cs"
                                break;
                            {
                                float csharp2cuda_temp_28 = (a)[row];
#line 755 "StatisticsModule.cs"
                                float csharp2cuda_temp_29 = (a)[column];
#line 755 "StatisticsModule.cs"
                                float distance = fabsf(__fsub_rn(__fmul_rn(csharp2cuda_temp_28, left_scale), __fmul_rn(csharp2cuda_temp_29, left_scale)));
                                float* csharp2cuda_temp_30 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 756 "StatisticsModule.cs"
                                (*(csharp2cuda_temp_30) = distance);
                                float* csharp2cuda_temp_31 = &((row_means)[row]);
#line 757 "StatisticsModule.cs"
                                float csharp2cuda_temp_32 = *(csharp2cuda_temp_31);
#line 757 "StatisticsModule.cs"
                                (*(csharp2cuda_temp_31) = __fadd_rn(csharp2cuda_temp_32, distance));
                                float* csharp2cuda_temp_33 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 758 "StatisticsModule.cs"
                                float csharp2cuda_temp_34 = (b)[row];
#line 758 "StatisticsModule.cs"
                                float csharp2cuda_temp_35 = (b)[column];
#line 758 "StatisticsModule.cs"
                                (*(csharp2cuda_temp_33) = fabsf(__fsub_rn(__fmul_rn(csharp2cuda_temp_34, right_scale), __fmul_rn(csharp2cuda_temp_35, right_scale))));
#line 754 "StatisticsModule.cs"
                            }
#line 753 "StatisticsModule.cs"
                            int* csharp2cuda_temp_27 = &(column);
#line 753 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 753 "StatisticsModule.cs"
                        }
#line 753 "StatisticsModule.cs"
                    }
#line 760 "StatisticsModule.cs"
                    float* csharp2cuda_temp_36 = &((row_means)[row]);
#line 760 "StatisticsModule.cs"
                    float csharp2cuda_temp_37 = *(csharp2cuda_temp_36);
#line 760 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_36) = __fdiv_rn(csharp2cuda_temp_37, ((float)(distance_count))));
#line 751 "StatisticsModule.cs"
                }
#line 750 "StatisticsModule.cs"
                int* csharp2cuda_temp_24 = &(row);
#line 750 "StatisticsModule.cs"
                int csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
#line 750 "StatisticsModule.cs"
                (*(csharp2cuda_temp_24) = csharp2cuda_i32_add(csharp2cuda_temp_25, blockDim.x));
#line 750 "StatisticsModule.cs"
            }
#line 750 "StatisticsModule.cs"
        }
#line 762 "StatisticsModule.cs"
        __syncthreads();
        float left_total = 0.0f;
        float right_total = 0.0f;
        if (((thread) == (0)))
        {
            {
#line 767 "StatisticsModule.cs"
                int index = 0;
#line 767 "StatisticsModule.cs"
                while (true)
#line 767 "StatisticsModule.cs"
                {
#line 767 "StatisticsModule.cs"
                    if (!(((index) < (distance_cells))))
#line 767 "StatisticsModule.cs"
                        break;
                    float* csharp2cuda_temp_39 = &(left_total);
#line 768 "StatisticsModule.cs"
                    float csharp2cuda_temp_40 = *(csharp2cuda_temp_39);
#line 768 "StatisticsModule.cs"
                    float csharp2cuda_temp_41 = (left_distances)[index];
#line 768 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_39) = __fadd_rn(csharp2cuda_temp_40, csharp2cuda_temp_41));
#line 767 "StatisticsModule.cs"
                    int* csharp2cuda_temp_38 = &(index);
#line 767 "StatisticsModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
#line 767 "StatisticsModule.cs"
                }
#line 767 "StatisticsModule.cs"
            }
#line 769 "StatisticsModule.cs"
            float* csharp2cuda_temp_42 = &(left_total);
#line 769 "StatisticsModule.cs"
            float csharp2cuda_temp_43 = *(csharp2cuda_temp_42);
#line 769 "StatisticsModule.cs"
            (*(csharp2cuda_temp_42) = __fdiv_rn(csharp2cuda_temp_43, ((float)(csharp2cuda_i32_mul(distance_count, distance_count)))));
            float* csharp2cuda_temp_44 = &((output)->scalar_value);
#line 770 "StatisticsModule.cs"
            (*(csharp2cuda_temp_44) = left_total);
#line 766 "StatisticsModule.cs"
        }
#line 772 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
            {
#line 774 "StatisticsModule.cs"
                int index = 0;
#line 774 "StatisticsModule.cs"
                while (true)
#line 774 "StatisticsModule.cs"
                {
#line 774 "StatisticsModule.cs"
                    if (!(((index) < (distance_cells))))
#line 774 "StatisticsModule.cs"
                        break;
                    float* csharp2cuda_temp_46 = &(right_total);
#line 775 "StatisticsModule.cs"
                    float csharp2cuda_temp_47 = *(csharp2cuda_temp_46);
#line 775 "StatisticsModule.cs"
                    float csharp2cuda_temp_48 = (right_distances)[index];
#line 775 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_46) = __fadd_rn(csharp2cuda_temp_47, csharp2cuda_temp_48));
#line 774 "StatisticsModule.cs"
                    int* csharp2cuda_temp_45 = &(index);
#line 774 "StatisticsModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_45));
#line 774 "StatisticsModule.cs"
                }
#line 774 "StatisticsModule.cs"
            }
#line 776 "StatisticsModule.cs"
            float* csharp2cuda_temp_49 = &(right_total);
#line 776 "StatisticsModule.cs"
            float csharp2cuda_temp_50 = *(csharp2cuda_temp_49);
#line 776 "StatisticsModule.cs"
            (*(csharp2cuda_temp_49) = __fdiv_rn(csharp2cuda_temp_50, ((float)(csharp2cuda_i32_mul(distance_count, distance_count)))));
#line 773 "StatisticsModule.cs"
        }
#line 778 "StatisticsModule.cs"
        __syncthreads();
        float left_mean = (output)->scalar_value;
        {
#line 780 "StatisticsModule.cs"
            int row = thread;
#line 780 "StatisticsModule.cs"
            while (true)
#line 780 "StatisticsModule.cs"
            {
#line 780 "StatisticsModule.cs"
                if (!(((row) < (distance_count))))
#line 780 "StatisticsModule.cs"
                    break;
                {
#line 781 "StatisticsModule.cs"
                    int column = 0;
#line 781 "StatisticsModule.cs"
                    while (true)
#line 781 "StatisticsModule.cs"
                    {
#line 781 "StatisticsModule.cs"
                        if (!(((column) < (distance_count))))
#line 781 "StatisticsModule.cs"
                            break;
                        float* csharp2cuda_temp_54 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 782 "StatisticsModule.cs"
                        float csharp2cuda_temp_55 = *(csharp2cuda_temp_54);
                        float csharp2cuda_temp_56 = (row_means)[row];
#line 783 "StatisticsModule.cs"
                        float csharp2cuda_temp_57 = (row_means)[column];
#line 782 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_54) = __fsub_rn(csharp2cuda_temp_55, __fsub_rn(__fadd_rn(csharp2cuda_temp_56, csharp2cuda_temp_57), left_mean)));
#line 781 "StatisticsModule.cs"
                        int* csharp2cuda_temp_53 = &(column);
#line 781 "StatisticsModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_53));
#line 781 "StatisticsModule.cs"
                    }
#line 781 "StatisticsModule.cs"
                }
#line 780 "StatisticsModule.cs"
                int* csharp2cuda_temp_51 = &(row);
#line 780 "StatisticsModule.cs"
                int csharp2cuda_temp_52 = *(csharp2cuda_temp_51);
#line 780 "StatisticsModule.cs"
                (*(csharp2cuda_temp_51) = csharp2cuda_i32_add(csharp2cuda_temp_52, blockDim.x));
#line 780 "StatisticsModule.cs"
            }
#line 780 "StatisticsModule.cs"
        }
#line 784 "StatisticsModule.cs"
        __syncthreads();
        if (((thread) == (second_owner)))
#line 785 "StatisticsModule.cs"
        {
            float* csharp2cuda_temp_58 = &((output)->scalar_value);
#line 786 "StatisticsModule.cs"
            (*(csharp2cuda_temp_58) = right_total);
#line 785 "StatisticsModule.cs"
        }
#line 787 "StatisticsModule.cs"
        {
#line 787 "StatisticsModule.cs"
            int row = thread;
#line 787 "StatisticsModule.cs"
            while (true)
#line 787 "StatisticsModule.cs"
            {
#line 787 "StatisticsModule.cs"
                if (!(((row) < (distance_count))))
#line 787 "StatisticsModule.cs"
                    break;
                {
                    float* csharp2cuda_temp_61 = &((row_means)[row]);
#line 789 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_61) = 0.0f);
                    {
#line 790 "StatisticsModule.cs"
                        int column = 0;
#line 790 "StatisticsModule.cs"
                        while (true)
#line 790 "StatisticsModule.cs"
                        {
#line 790 "StatisticsModule.cs"
                            if (!(((column) < (distance_count))))
#line 790 "StatisticsModule.cs"
                                break;
                            float* csharp2cuda_temp_63 = &((row_means)[row]);
#line 791 "StatisticsModule.cs"
                            float csharp2cuda_temp_64 = *(csharp2cuda_temp_63);
#line 791 "StatisticsModule.cs"
                            float csharp2cuda_temp_65 = (right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)];
#line 791 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_63) = __fadd_rn(csharp2cuda_temp_64, csharp2cuda_temp_65));
#line 790 "StatisticsModule.cs"
                            int* csharp2cuda_temp_62 = &(column);
#line 790 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_62));
#line 790 "StatisticsModule.cs"
                        }
#line 790 "StatisticsModule.cs"
                    }
#line 792 "StatisticsModule.cs"
                    float* csharp2cuda_temp_66 = &((row_means)[row]);
#line 792 "StatisticsModule.cs"
                    float csharp2cuda_temp_67 = *(csharp2cuda_temp_66);
#line 792 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_66) = __fdiv_rn(csharp2cuda_temp_67, ((float)(distance_count))));
#line 788 "StatisticsModule.cs"
                }
#line 787 "StatisticsModule.cs"
                int* csharp2cuda_temp_59 = &(row);
#line 787 "StatisticsModule.cs"
                int csharp2cuda_temp_60 = *(csharp2cuda_temp_59);
#line 787 "StatisticsModule.cs"
                (*(csharp2cuda_temp_59) = csharp2cuda_i32_add(csharp2cuda_temp_60, blockDim.x));
#line 787 "StatisticsModule.cs"
            }
#line 787 "StatisticsModule.cs"
        }
#line 794 "StatisticsModule.cs"
        __syncthreads();
        float right_mean = (output)->scalar_value;
        {
#line 796 "StatisticsModule.cs"
            int row = thread;
#line 796 "StatisticsModule.cs"
            while (true)
#line 796 "StatisticsModule.cs"
            {
#line 796 "StatisticsModule.cs"
                if (!(((row) < (distance_count))))
#line 796 "StatisticsModule.cs"
                    break;
                {
#line 797 "StatisticsModule.cs"
                    int column = 0;
#line 797 "StatisticsModule.cs"
                    while (true)
#line 797 "StatisticsModule.cs"
                    {
#line 797 "StatisticsModule.cs"
                        if (!(((column) < (distance_count))))
#line 797 "StatisticsModule.cs"
                            break;
                        float* csharp2cuda_temp_71 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 798 "StatisticsModule.cs"
                        float csharp2cuda_temp_72 = *(csharp2cuda_temp_71);
                        float csharp2cuda_temp_73 = (row_means)[row];
#line 799 "StatisticsModule.cs"
                        float csharp2cuda_temp_74 = (row_means)[column];
#line 798 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_71) = __fsub_rn(csharp2cuda_temp_72, __fsub_rn(__fadd_rn(csharp2cuda_temp_73, csharp2cuda_temp_74), right_mean)));
#line 797 "StatisticsModule.cs"
                        int* csharp2cuda_temp_70 = &(column);
#line 797 "StatisticsModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_70));
#line 797 "StatisticsModule.cs"
                    }
#line 797 "StatisticsModule.cs"
                }
#line 796 "StatisticsModule.cs"
                int* csharp2cuda_temp_68 = &(row);
#line 796 "StatisticsModule.cs"
                int csharp2cuda_temp_69 = *(csharp2cuda_temp_68);
#line 796 "StatisticsModule.cs"
                (*(csharp2cuda_temp_68) = csharp2cuda_i32_add(csharp2cuda_temp_69, blockDim.x));
#line 796 "StatisticsModule.cs"
            }
#line 796 "StatisticsModule.cs"
        }
#line 800 "StatisticsModule.cs"
        __syncthreads();
        float covariance_moment = 0.0f;
        float left_moment = 0.0f;
        float right_moment = 0.0f;
        if (((thread) == (0)))
#line 804 "StatisticsModule.cs"
        {
            {
#line 805 "StatisticsModule.cs"
                int index = 0;
#line 805 "StatisticsModule.cs"
                while (true)
#line 805 "StatisticsModule.cs"
                {
#line 805 "StatisticsModule.cs"
                    if (!(((index) < (distance_cells))))
#line 805 "StatisticsModule.cs"
                        break;
                    float* csharp2cuda_temp_76 = &(covariance_moment);
#line 806 "StatisticsModule.cs"
                    float csharp2cuda_temp_77 = *(csharp2cuda_temp_76);
#line 806 "StatisticsModule.cs"
                    float csharp2cuda_temp_78 = (left_distances)[index];
#line 806 "StatisticsModule.cs"
                    float csharp2cuda_temp_79 = (right_distances)[index];
#line 806 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_76) = __fadd_rn(csharp2cuda_temp_77, __fmul_rn(csharp2cuda_temp_78, csharp2cuda_temp_79)));
#line 805 "StatisticsModule.cs"
                    int* csharp2cuda_temp_75 = &(index);
#line 805 "StatisticsModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_75));
#line 805 "StatisticsModule.cs"
                }
#line 805 "StatisticsModule.cs"
            }
#line 804 "StatisticsModule.cs"
        }
#line 807 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
#line 807 "StatisticsModule.cs"
        {
            {
#line 808 "StatisticsModule.cs"
                int index = 0;
#line 808 "StatisticsModule.cs"
                while (true)
#line 808 "StatisticsModule.cs"
                {
#line 808 "StatisticsModule.cs"
                    if (!(((index) < (distance_cells))))
#line 808 "StatisticsModule.cs"
                        break;
                    float* csharp2cuda_temp_81 = &(left_moment);
#line 809 "StatisticsModule.cs"
                    float csharp2cuda_temp_82 = *(csharp2cuda_temp_81);
#line 809 "StatisticsModule.cs"
                    float csharp2cuda_temp_83 = (left_distances)[index];
#line 809 "StatisticsModule.cs"
                    float csharp2cuda_temp_84 = (left_distances)[index];
#line 809 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_81) = __fadd_rn(csharp2cuda_temp_82, __fmul_rn(csharp2cuda_temp_83, csharp2cuda_temp_84)));
#line 808 "StatisticsModule.cs"
                    int* csharp2cuda_temp_80 = &(index);
#line 808 "StatisticsModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_80));
#line 808 "StatisticsModule.cs"
                }
#line 808 "StatisticsModule.cs"
            }
#line 807 "StatisticsModule.cs"
        }
#line 810 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
#line 810 "StatisticsModule.cs"
        {
            {
#line 811 "StatisticsModule.cs"
                int index = 0;
#line 811 "StatisticsModule.cs"
                while (true)
#line 811 "StatisticsModule.cs"
                {
#line 811 "StatisticsModule.cs"
                    if (!(((index) < (distance_cells))))
#line 811 "StatisticsModule.cs"
                        break;
                    float* csharp2cuda_temp_86 = &(right_moment);
#line 812 "StatisticsModule.cs"
                    float csharp2cuda_temp_87 = *(csharp2cuda_temp_86);
#line 812 "StatisticsModule.cs"
                    float csharp2cuda_temp_88 = (right_distances)[index];
#line 812 "StatisticsModule.cs"
                    float csharp2cuda_temp_89 = (right_distances)[index];
#line 812 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_86) = __fadd_rn(csharp2cuda_temp_87, __fmul_rn(csharp2cuda_temp_88, csharp2cuda_temp_89)));
#line 811 "StatisticsModule.cs"
                    int* csharp2cuda_temp_85 = &(index);
#line 811 "StatisticsModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_85));
#line 811 "StatisticsModule.cs"
                }
#line 811 "StatisticsModule.cs"
            }
#line 810 "StatisticsModule.cs"
        }
#line 813 "StatisticsModule.cs"
        __syncthreads();
        if (((thread) == (0)))
#line 814 "StatisticsModule.cs"
        {
            float* csharp2cuda_temp_90 = &((scratch)[0]);
#line 815 "StatisticsModule.cs"
            (*(csharp2cuda_temp_90) = covariance_moment);
#line 814 "StatisticsModule.cs"
        }
#line 816 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
#line 816 "StatisticsModule.cs"
        {
            float* csharp2cuda_temp_91 = &((scratch)[1]);
#line 817 "StatisticsModule.cs"
            (*(csharp2cuda_temp_91) = left_moment);
#line 816 "StatisticsModule.cs"
        }
#line 818 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
#line 818 "StatisticsModule.cs"
        {
            float* csharp2cuda_temp_92 = &((scratch)[2]);
#line 819 "StatisticsModule.cs"
            (*(csharp2cuda_temp_92) = right_moment);
#line 818 "StatisticsModule.cs"
        }
#line 820 "StatisticsModule.cs"
        __syncthreads();
#line 739 "StatisticsModule.cs"
    }
#line 823 "StatisticsModule.cs"
    if (((thread) == (0)))
    {
        switch (opcode)
#line 825 "StatisticsModule.cs"
        {
#line 827 "StatisticsModule.cs"
            case 0:
                {
                    int lag = 0;
                    float csharp2cuda_temp_93 = (second)->scalar_value;
#line 830 "StatisticsModule.cs"
                    int* csharp2cuda_temp_94 = &(lag);
#line 830 "StatisticsModule.cs"
                    bool csharp2cuda_temp_95 = mathblocks_sequence_positive_integer(csharp2cuda_temp_93, csharp2cuda_temp_94);
#line 830 "StatisticsModule.cs"
                    bool csharp2cuda_temp_96;
#line 830 "StatisticsModule.cs"
                    if (!((!(csharp2cuda_temp_95))))
#line 830 "StatisticsModule.cs"
                    {
#line 830 "StatisticsModule.cs"
                        int csharp2cuda_temp_97 = (first)->count;
#line 830 "StatisticsModule.cs"
                        csharp2cuda_temp_96 = ((lag) >= (csharp2cuda_temp_97));
#line 830 "StatisticsModule.cs"
                    }
#line 830 "StatisticsModule.cs"
                    else
#line 830 "StatisticsModule.cs"
                    {
#line 830 "StatisticsModule.cs"
                        csharp2cuda_temp_96 = true;
#line 830 "StatisticsModule.cs"
                    }
#line 830 "StatisticsModule.cs"
                    if (csharp2cuda_temp_96)
                    {
                        int* csharp2cuda_temp_98 = &((output)->valid);
#line 832 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_98) = 0);
                        break;
#line 831 "StatisticsModule.cs"
                    }
#line 835 "StatisticsModule.cs"
                    int csharp2cuda_temp_99 = (first)->count;
#line 835 "StatisticsModule.cs"
                    int count = csharp2cuda_i32_sub(csharp2cuda_temp_99, lag);
                    float* csharp2cuda_temp_100 = &((output)->scalar_value);
#line 836 "StatisticsModule.cs"
                    float csharp2cuda_temp_101 = mathblocks_statistics_pearson(a, csharp2cuda_pointer_add(a, lag), count);
#line 836 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_100) = csharp2cuda_temp_101);
                    break;
#line 828 "StatisticsModule.cs"
                }
#line 839 "StatisticsModule.cs"
            case 1:
#line 839 "StatisticsModule.cs"
            case 18:
#line 839 "StatisticsModule.cs"
                {
#line 843 "StatisticsModule.cs"
                    int csharp2cuda_temp_102 = (first)->count;
                    float csharp2cuda_temp_103 = (second)->scalar_value;
#line 846 "StatisticsModule.cs"
                    float* csharp2cuda_temp_104 = &((output)->scalar_value);
#line 841 "StatisticsModule.cs"
                    bool csharp2cuda_temp_105 = mathblocks_statistics_moment_value(a, csharp2cuda_temp_102, csharp2cuda_temp_103, ((opcode) == (1)), csharp2cuda_temp_104);
#line 841 "StatisticsModule.cs"
                    if ((!(csharp2cuda_temp_105)))
#line 841 "StatisticsModule.cs"
                    {
#line 847 "StatisticsModule.cs"
                        int* csharp2cuda_temp_106 = &((output)->valid);
#line 847 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_106) = 0);
#line 841 "StatisticsModule.cs"
                    }
#line 848 "StatisticsModule.cs"
                    break;
#line 839 "StatisticsModule.cs"
                }
#line 849 "StatisticsModule.cs"
            case 2:
                {
                    int rows = (first)->rows;
                    int columns = (first)->columns;
                    bool csharp2cuda_temp_107 = mathblocks_sequence_set_matrix_shape(output, columns, columns);
#line 853 "StatisticsModule.cs"
                    if ((!(csharp2cuda_temp_107)))
#line 853 "StatisticsModule.cs"
                    {
                        break;
#line 853 "StatisticsModule.cs"
                    }
#line 856 "StatisticsModule.cs"
                    bool csharp2cuda_temp_108;
#line 856 "StatisticsModule.cs"
                    if (((columns) > (0)))
#line 856 "StatisticsModule.cs"
                    {
#line 856 "StatisticsModule.cs"
                        bool csharp2cuda_temp_109;
#line 856 "StatisticsModule.cs"
                        if (!(((rows) <= (0))))
#line 856 "StatisticsModule.cs"
                        {
#line 856 "StatisticsModule.cs"
                            csharp2cuda_temp_109 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 856 "StatisticsModule.cs"
                        }
#line 856 "StatisticsModule.cs"
                        else
#line 856 "StatisticsModule.cs"
                        {
#line 856 "StatisticsModule.cs"
                            csharp2cuda_temp_109 = true;
#line 856 "StatisticsModule.cs"
                        }
#line 856 "StatisticsModule.cs"
                        csharp2cuda_temp_108 = csharp2cuda_temp_109;
#line 856 "StatisticsModule.cs"
                    }
#line 856 "StatisticsModule.cs"
                    else
#line 856 "StatisticsModule.cs"
                    {
#line 856 "StatisticsModule.cs"
                        csharp2cuda_temp_108 = false;
#line 856 "StatisticsModule.cs"
                    }
#line 856 "StatisticsModule.cs"
                    if (csharp2cuda_temp_108)
                    {
                        int* csharp2cuda_temp_110 = &((output)->valid);
#line 858 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_110) = 0);
                        break;
#line 857 "StatisticsModule.cs"
                    }
#line 861 "StatisticsModule.cs"
                    {
#line 861 "StatisticsModule.cs"
                        int column = 0;
#line 861 "StatisticsModule.cs"
                        while (true)
#line 861 "StatisticsModule.cs"
                        {
#line 861 "StatisticsModule.cs"
                            if (!(((column) < (columns))))
#line 861 "StatisticsModule.cs"
                                break;
                            float* csharp2cuda_temp_112 = &((scratch)[column]);
#line 862 "StatisticsModule.cs"
                            float csharp2cuda_temp_113 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_MeanColumn_a9f688205c175ae6(a, rows, columns, column);
#line 862 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_112) = csharp2cuda_temp_113);
#line 861 "StatisticsModule.cs"
                            int* csharp2cuda_temp_111 = &(column);
#line 861 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_111));
#line 861 "StatisticsModule.cs"
                        }
#line 861 "StatisticsModule.cs"
                    }
#line 863 "StatisticsModule.cs"
                    {
#line 863 "StatisticsModule.cs"
                        int left = 0;
#line 863 "StatisticsModule.cs"
                        while (true)
#line 863 "StatisticsModule.cs"
                        {
#line 863 "StatisticsModule.cs"
                            if (!(((left) < (columns))))
#line 863 "StatisticsModule.cs"
                                break;
                            {
                                {
#line 865 "StatisticsModule.cs"
                                    int right = left;
#line 865 "StatisticsModule.cs"
                                    while (true)
#line 865 "StatisticsModule.cs"
                                    {
#line 865 "StatisticsModule.cs"
                                        if (!(((right) < (columns))))
#line 865 "StatisticsModule.cs"
                                            break;
                                        {
#line 868 "StatisticsModule.cs"
                                            float csharp2cuda_temp_116 = (scratch)[left];
#line 868 "StatisticsModule.cs"
                                            float csharp2cuda_temp_117 = (scratch)[right];
#line 867 "StatisticsModule.cs"
                                            float covariance = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledCovarianceAbout_6e453b632482f99b(csharp2cuda_pointer_add(a, left), csharp2cuda_pointer_add(a, right), rows, columns, csharp2cuda_temp_116, csharp2cuda_temp_117);
#line 869 "StatisticsModule.cs"
                                            float* csharp2cuda_temp_118 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, columns), right)]);
#line 869 "StatisticsModule.cs"
                                            (*(csharp2cuda_temp_118) = covariance);
                                            float* csharp2cuda_temp_119 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right, columns), left)]);
#line 870 "StatisticsModule.cs"
                                            (*(csharp2cuda_temp_119) = covariance);
                                            if ((!(isfinite(covariance))))
#line 871 "StatisticsModule.cs"
                                            {
#line 871 "StatisticsModule.cs"
                                                int* csharp2cuda_temp_120 = &((output)->valid);
#line 871 "StatisticsModule.cs"
                                                (*(csharp2cuda_temp_120) = 0);
#line 871 "StatisticsModule.cs"
                                            }
#line 866 "StatisticsModule.cs"
                                        }
#line 865 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_115 = &(right);
#line 865 "StatisticsModule.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_115));
#line 865 "StatisticsModule.cs"
                                    }
#line 865 "StatisticsModule.cs"
                                }
#line 864 "StatisticsModule.cs"
                            }
#line 863 "StatisticsModule.cs"
                            int* csharp2cuda_temp_114 = &(left);
#line 863 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_114));
#line 863 "StatisticsModule.cs"
                        }
#line 863 "StatisticsModule.cs"
                    }
#line 874 "StatisticsModule.cs"
                    break;
#line 850 "StatisticsModule.cs"
                }
#line 876 "StatisticsModule.cs"
            case 3:
                {
                    int count = (first)->count;
                    bool csharp2cuda_temp_121;
#line 879 "StatisticsModule.cs"
                    if (!(((count) <= (0))))
#line 879 "StatisticsModule.cs"
                    {
#line 879 "StatisticsModule.cs"
                        int csharp2cuda_temp_122 = (second)->count;
#line 879 "StatisticsModule.cs"
                        csharp2cuda_temp_121 = ((count) != (csharp2cuda_temp_122));
#line 879 "StatisticsModule.cs"
                    }
#line 879 "StatisticsModule.cs"
                    else
#line 879 "StatisticsModule.cs"
                    {
#line 879 "StatisticsModule.cs"
                        csharp2cuda_temp_121 = true;
#line 879 "StatisticsModule.cs"
                    }
#line 879 "StatisticsModule.cs"
                    bool csharp2cuda_temp_123;
#line 879 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_121))
#line 879 "StatisticsModule.cs"
                    {
#line 879 "StatisticsModule.cs"
                        csharp2cuda_temp_123 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 879 "StatisticsModule.cs"
                    }
#line 879 "StatisticsModule.cs"
                    else
#line 879 "StatisticsModule.cs"
                    {
#line 879 "StatisticsModule.cs"
                        csharp2cuda_temp_123 = true;
#line 879 "StatisticsModule.cs"
                    }
#line 879 "StatisticsModule.cs"
                    if (csharp2cuda_temp_123)
                    {
                        int* csharp2cuda_temp_124 = &((output)->valid);
#line 881 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_124) = 0);
                        break;
#line 880 "StatisticsModule.cs"
                    }
#line 884 "StatisticsModule.cs"
                    float covariance_square = (scratch)[0];
                    float left_variance_square = (scratch)[1];
                    float right_variance_square = (scratch)[2];
                    float* csharp2cuda_temp_125 = &(covariance_square);
#line 887 "StatisticsModule.cs"
                    float csharp2cuda_temp_126 = *(csharp2cuda_temp_125);
#line 887 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_125) = __fdiv_rn(csharp2cuda_temp_126, ((float)(csharp2cuda_i32_mul(count, count)))));
                    float* csharp2cuda_temp_127 = &(left_variance_square);
#line 888 "StatisticsModule.cs"
                    float csharp2cuda_temp_128 = *(csharp2cuda_temp_127);
#line 888 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_127) = __fdiv_rn(csharp2cuda_temp_128, ((float)(csharp2cuda_i32_mul(count, count)))));
                    float* csharp2cuda_temp_129 = &(right_variance_square);
#line 889 "StatisticsModule.cs"
                    float csharp2cuda_temp_130 = *(csharp2cuda_temp_129);
#line 889 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_129) = __fdiv_rn(csharp2cuda_temp_130, ((float)(csharp2cuda_i32_mul(count, count)))));
                    float* csharp2cuda_temp_131 = &((output)->scalar_value);
#line 890 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_131) = mathblocks_statistics_distance_correlation_value(covariance_square, left_variance_square, right_variance_square));
#line 892 "StatisticsModule.cs"
                    break;
#line 877 "StatisticsModule.cs"
                }
#line 894 "StatisticsModule.cs"
            case 4:
                {
                    int csharp2cuda_temp_132 = (second)->count;
#line 896 "StatisticsModule.cs"
                    bool csharp2cuda_temp_133 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_132, 1));
#line 896 "StatisticsModule.cs"
                    if ((!(csharp2cuda_temp_133)))
#line 896 "StatisticsModule.cs"
                    {
                        break;
#line 896 "StatisticsModule.cs"
                    }
#line 898 "StatisticsModule.cs"
                    {
#line 898 "StatisticsModule.cs"
                        int index = 1;
#line 898 "StatisticsModule.cs"
                        while (true)
#line 898 "StatisticsModule.cs"
                        {
#line 898 "StatisticsModule.cs"
                            int csharp2cuda_temp_135 = (second)->count;
#line 898 "StatisticsModule.cs"
                            if (!(((index) < (csharp2cuda_temp_135))))
#line 898 "StatisticsModule.cs"
                                break;
                            {
                                float csharp2cuda_temp_136 = (b)[index];
#line 900 "StatisticsModule.cs"
                                float csharp2cuda_temp_137 = (b)[csharp2cuda_i32_sub(index, 1)];
#line 900 "StatisticsModule.cs"
                                if (((csharp2cuda_temp_136) <= (csharp2cuda_temp_137)))
                                {
                                    int* csharp2cuda_temp_138 = &((output)->valid);
#line 902 "StatisticsModule.cs"
                                    (*(csharp2cuda_temp_138) = 0);
                                    break;
#line 901 "StatisticsModule.cs"
                                }
#line 899 "StatisticsModule.cs"
                            }
#line 898 "StatisticsModule.cs"
                            int* csharp2cuda_temp_134 = &(index);
#line 898 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_134));
#line 898 "StatisticsModule.cs"
                        }
#line 898 "StatisticsModule.cs"
                    }
#line 906 "StatisticsModule.cs"
                    {
#line 906 "StatisticsModule.cs"
                        int index = 0;
#line 906 "StatisticsModule.cs"
                        while (true)
#line 906 "StatisticsModule.cs"
                        {
#line 906 "StatisticsModule.cs"
                            bool csharp2cuda_temp_140 = (output)->valid;
#line 906 "StatisticsModule.cs"
                            bool csharp2cuda_temp_141;
#line 906 "StatisticsModule.cs"
                            if (csharp2cuda_temp_140)
#line 906 "StatisticsModule.cs"
                            {
#line 906 "StatisticsModule.cs"
                                int csharp2cuda_temp_142 = (output)->count;
#line 906 "StatisticsModule.cs"
                                csharp2cuda_temp_141 = ((index) < (csharp2cuda_temp_142));
#line 906 "StatisticsModule.cs"
                            }
#line 906 "StatisticsModule.cs"
                            else
#line 906 "StatisticsModule.cs"
                            {
#line 906 "StatisticsModule.cs"
                                csharp2cuda_temp_141 = false;
#line 906 "StatisticsModule.cs"
                            }
#line 906 "StatisticsModule.cs"
                            if (!(csharp2cuda_temp_141))
#line 906 "StatisticsModule.cs"
                                break;
                            float* csharp2cuda_temp_143 = &((result)[index]);
#line 907 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_143) = 0.0f);
#line 906 "StatisticsModule.cs"
                            int* csharp2cuda_temp_139 = &(index);
#line 906 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_139));
#line 906 "StatisticsModule.cs"
                        }
#line 906 "StatisticsModule.cs"
                    }
#line 908 "StatisticsModule.cs"
                    {
#line 908 "StatisticsModule.cs"
                        int value_index = 0;
#line 908 "StatisticsModule.cs"
                        while (true)
#line 908 "StatisticsModule.cs"
                        {
#line 908 "StatisticsModule.cs"
                            bool csharp2cuda_temp_145 = (output)->valid;
#line 908 "StatisticsModule.cs"
                            bool csharp2cuda_temp_146;
#line 908 "StatisticsModule.cs"
                            if (csharp2cuda_temp_145)
#line 908 "StatisticsModule.cs"
                            {
#line 908 "StatisticsModule.cs"
                                int csharp2cuda_temp_147 = (first)->count;
#line 908 "StatisticsModule.cs"
                                csharp2cuda_temp_146 = ((value_index) < (csharp2cuda_temp_147));
#line 908 "StatisticsModule.cs"
                            }
#line 908 "StatisticsModule.cs"
                            else
#line 908 "StatisticsModule.cs"
                            {
#line 908 "StatisticsModule.cs"
                                csharp2cuda_temp_146 = false;
#line 908 "StatisticsModule.cs"
                            }
#line 908 "StatisticsModule.cs"
                            if (!(csharp2cuda_temp_146))
#line 908 "StatisticsModule.cs"
                                break;
                            {
                                int lower = 0;
                                int upper = (second)->count;
                                while (true)
#line 912 "StatisticsModule.cs"
                                {
#line 912 "StatisticsModule.cs"
                                    if (!(((lower) < (upper))))
#line 912 "StatisticsModule.cs"
                                        break;
                                    {
                                        int csharp2cuda_temp_148 = csharp2cuda_i32_div(csharp2cuda_i32_sub(upper, lower), 2);
#line 914 "StatisticsModule.cs"
                                        int middle = csharp2cuda_i32_add(lower, csharp2cuda_temp_148);
                                        float csharp2cuda_temp_149 = (a)[value_index];
#line 915 "StatisticsModule.cs"
                                        float csharp2cuda_temp_150 = (b)[middle];
#line 915 "StatisticsModule.cs"
                                        if (((csharp2cuda_temp_149) <= (csharp2cuda_temp_150)))
#line 915 "StatisticsModule.cs"
                                        {
                                            int* csharp2cuda_temp_151 = &(upper);
#line 916 "StatisticsModule.cs"
                                            (*(csharp2cuda_temp_151) = middle);
#line 915 "StatisticsModule.cs"
                                        }
#line 915 "StatisticsModule.cs"
                                        else
#line 915 "StatisticsModule.cs"
                                        {
#line 918 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_152 = &(lower);
#line 918 "StatisticsModule.cs"
                                            (*(csharp2cuda_temp_152) = csharp2cuda_i32_add(middle, 1));
#line 915 "StatisticsModule.cs"
                                        }
#line 913 "StatisticsModule.cs"
                                    }
#line 912 "StatisticsModule.cs"
                                }
#line 920 "StatisticsModule.cs"
                                float* csharp2cuda_temp_153 = &((result)[lower]);
#line 920 "StatisticsModule.cs"
                                float csharp2cuda_temp_154 = *(csharp2cuda_temp_153);
#line 920 "StatisticsModule.cs"
                                (*(csharp2cuda_temp_153) = __fadd_rn(csharp2cuda_temp_154, 1.0f));
#line 909 "StatisticsModule.cs"
                            }
#line 908 "StatisticsModule.cs"
                            int* csharp2cuda_temp_144 = &(value_index);
#line 908 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_144));
#line 908 "StatisticsModule.cs"
                        }
#line 908 "StatisticsModule.cs"
                    }
#line 922 "StatisticsModule.cs"
                    break;
#line 895 "StatisticsModule.cs"
                }
#line 924 "StatisticsModule.cs"
            case 5:
                {
                    int csharp2cuda_temp_155 = (first)->count;
#line 926 "StatisticsModule.cs"
                    bool csharp2cuda_temp_156;
#line 926 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_155) <= (0))))
#line 926 "StatisticsModule.cs"
                    {
#line 926 "StatisticsModule.cs"
                        csharp2cuda_temp_156 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 926 "StatisticsModule.cs"
                    }
#line 926 "StatisticsModule.cs"
                    else
#line 926 "StatisticsModule.cs"
                    {
#line 926 "StatisticsModule.cs"
                        csharp2cuda_temp_156 = true;
#line 926 "StatisticsModule.cs"
                    }
#line 926 "StatisticsModule.cs"
                    if (csharp2cuda_temp_156)
                    {
                        int* csharp2cuda_temp_157 = &((output)->valid);
#line 928 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_157) = 0);
                        break;
#line 927 "StatisticsModule.cs"
                    }
#line 931 "StatisticsModule.cs"
                    int csharp2cuda_temp_158 = (first)->count;
#line 931 "StatisticsModule.cs"
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_158, scratch, false);
                    float* csharp2cuda_temp_159 = &((output)->scalar_value);
                    int csharp2cuda_temp_160 = (first)->count;
#line 933 "StatisticsModule.cs"
                    float csharp2cuda_temp_161 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_160, 0.75f);
                    int csharp2cuda_temp_162 = (first)->count;
#line 934 "StatisticsModule.cs"
                    float csharp2cuda_temp_163 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_162, 0.25f);
#line 932 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_159) = __fsub_rn(csharp2cuda_temp_161, csharp2cuda_temp_163));
#line 935 "StatisticsModule.cs"
                    break;
#line 925 "StatisticsModule.cs"
                }
#line 937 "StatisticsModule.cs"
            case 6:
                {
                    int csharp2cuda_temp_164 = (first)->count;
#line 939 "StatisticsModule.cs"
                    int csharp2cuda_temp_165 = (second)->count;
#line 939 "StatisticsModule.cs"
                    bool csharp2cuda_temp_166;
#line 939 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_164) != (csharp2cuda_temp_165))))
#line 939 "StatisticsModule.cs"
                    {
#line 939 "StatisticsModule.cs"
                        int csharp2cuda_temp_167 = (first)->count;
#line 939 "StatisticsModule.cs"
                        bool csharp2cuda_temp_168;
#line 939 "StatisticsModule.cs"
                        if (((csharp2cuda_temp_167) > (24)))
#line 939 "StatisticsModule.cs"
                        {
#line 939 "StatisticsModule.cs"
                            csharp2cuda_temp_168 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 939 "StatisticsModule.cs"
                        }
#line 939 "StatisticsModule.cs"
                        else
#line 939 "StatisticsModule.cs"
                        {
#line 939 "StatisticsModule.cs"
                            csharp2cuda_temp_168 = false;
#line 939 "StatisticsModule.cs"
                        }
#line 939 "StatisticsModule.cs"
                        csharp2cuda_temp_166 = csharp2cuda_temp_168;
#line 939 "StatisticsModule.cs"
                    }
#line 939 "StatisticsModule.cs"
                    else
#line 939 "StatisticsModule.cs"
                    {
#line 939 "StatisticsModule.cs"
                        csharp2cuda_temp_166 = true;
#line 939 "StatisticsModule.cs"
                    }
#line 939 "StatisticsModule.cs"
                    if (csharp2cuda_temp_166)
                    {
                        int* csharp2cuda_temp_169 = &((output)->valid);
#line 941 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_169) = 0);
                        break;
#line 940 "StatisticsModule.cs"
                    }
#line 944 "StatisticsModule.cs"
                    bool finite_operands = true;
                    {
#line 945 "StatisticsModule.cs"
                        int index = 0;
#line 945 "StatisticsModule.cs"
                        while (true)
#line 945 "StatisticsModule.cs"
                        {
#line 945 "StatisticsModule.cs"
                            int csharp2cuda_temp_171 = (first)->count;
#line 945 "StatisticsModule.cs"
                            if (!(((index) < (csharp2cuda_temp_171))))
#line 945 "StatisticsModule.cs"
                                break;
                            bool* csharp2cuda_temp_172 = &(finite_operands);
#line 946 "StatisticsModule.cs"
                            bool csharp2cuda_temp_173;
#line 946 "StatisticsModule.cs"
                            if (finite_operands)
#line 946 "StatisticsModule.cs"
                            {
#line 946 "StatisticsModule.cs"
                                float csharp2cuda_temp_174 = (a)[index];
#line 946 "StatisticsModule.cs"
                                csharp2cuda_temp_173 = isfinite(csharp2cuda_temp_174);
#line 946 "StatisticsModule.cs"
                            }
#line 946 "StatisticsModule.cs"
                            else
#line 946 "StatisticsModule.cs"
                            {
#line 946 "StatisticsModule.cs"
                                csharp2cuda_temp_173 = false;
#line 946 "StatisticsModule.cs"
                            }
#line 946 "StatisticsModule.cs"
                            bool csharp2cuda_temp_175;
#line 946 "StatisticsModule.cs"
                            if (csharp2cuda_temp_173)
#line 946 "StatisticsModule.cs"
                            {
#line 946 "StatisticsModule.cs"
                                float csharp2cuda_temp_176 = (b)[index];
#line 946 "StatisticsModule.cs"
                                csharp2cuda_temp_175 = isfinite(csharp2cuda_temp_176);
#line 946 "StatisticsModule.cs"
                            }
#line 946 "StatisticsModule.cs"
                            else
#line 946 "StatisticsModule.cs"
                            {
#line 946 "StatisticsModule.cs"
                                csharp2cuda_temp_175 = false;
#line 946 "StatisticsModule.cs"
                            }
#line 946 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_172) = csharp2cuda_temp_175);
#line 945 "StatisticsModule.cs"
                            int* csharp2cuda_temp_170 = &(index);
#line 945 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_170));
#line 945 "StatisticsModule.cs"
                        }
#line 945 "StatisticsModule.cs"
                    }
#line 947 "StatisticsModule.cs"
                    bool csharp2cuda_temp_177;
#line 947 "StatisticsModule.cs"
                    if (!((!(finite_operands))))
#line 947 "StatisticsModule.cs"
                    {
                        int csharp2cuda_temp_178 = (first)->count;
#line 948 "StatisticsModule.cs"
                        float* csharp2cuda_temp_179 = &((output)->scalar_value);
#line 948 "StatisticsModule.cs"
                        bool csharp2cuda_temp_180 = mathblocks_statistics_kendall_value(a, b, csharp2cuda_temp_178, scratch, 1, csharp2cuda_temp_179);
#line 947 "StatisticsModule.cs"
                        csharp2cuda_temp_177 = (!(csharp2cuda_temp_180));
#line 947 "StatisticsModule.cs"
                    }
#line 947 "StatisticsModule.cs"
                    else
#line 947 "StatisticsModule.cs"
                    {
#line 947 "StatisticsModule.cs"
                        csharp2cuda_temp_177 = true;
#line 947 "StatisticsModule.cs"
                    }
#line 947 "StatisticsModule.cs"
                    if (csharp2cuda_temp_177)
#line 947 "StatisticsModule.cs"
                    {
#line 949 "StatisticsModule.cs"
                        int* csharp2cuda_temp_181 = &((output)->valid);
#line 949 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_181) = 0);
#line 947 "StatisticsModule.cs"
                    }
#line 950 "StatisticsModule.cs"
                    break;
#line 938 "StatisticsModule.cs"
                }
#line 952 "StatisticsModule.cs"
            case 7:
#line 952 "StatisticsModule.cs"
            case 8:
#line 952 "StatisticsModule.cs"
            case 9:
#line 952 "StatisticsModule.cs"
            case 11:
#line 952 "StatisticsModule.cs"
            case 12:
#line 952 "StatisticsModule.cs"
            case 20:
#line 958 "StatisticsModule.cs"
                {
                    int csharp2cuda_temp_182 = (first)->count;
#line 959 "StatisticsModule.cs"
                    bool csharp2cuda_temp_183;
#line 959 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_182) <= (0))))
#line 959 "StatisticsModule.cs"
                    {
#line 959 "StatisticsModule.cs"
                        int csharp2cuda_temp_184 = (first)->count;
#line 959 "StatisticsModule.cs"
                        int csharp2cuda_temp_185 = (second)->count;
#line 959 "StatisticsModule.cs"
                        csharp2cuda_temp_183 = ((csharp2cuda_temp_184) != (csharp2cuda_temp_185));
#line 959 "StatisticsModule.cs"
                    }
#line 959 "StatisticsModule.cs"
                    else
#line 959 "StatisticsModule.cs"
                    {
#line 959 "StatisticsModule.cs"
                        csharp2cuda_temp_183 = true;
#line 959 "StatisticsModule.cs"
                    }
#line 959 "StatisticsModule.cs"
                    if (csharp2cuda_temp_183)
                    {
                        int* csharp2cuda_temp_186 = &((output)->valid);
#line 961 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_186) = 0);
                        break;
#line 960 "StatisticsModule.cs"
                    }
#line 964 "StatisticsModule.cs"
                    bool csharp2cuda_temp_187;
#line 964 "StatisticsModule.cs"
                    if (!(((opcode) == (12))))
#line 964 "StatisticsModule.cs"
                    {
#line 964 "StatisticsModule.cs"
                        csharp2cuda_temp_187 = ((opcode) == (20));
#line 964 "StatisticsModule.cs"
                    }
#line 964 "StatisticsModule.cs"
                    else
#line 964 "StatisticsModule.cs"
                    {
#line 964 "StatisticsModule.cs"
                        csharp2cuda_temp_187 = true;
#line 964 "StatisticsModule.cs"
                    }
#line 964 "StatisticsModule.cs"
                    if (csharp2cuda_temp_187)
                    {
                        int csharp2cuda_temp_188 = (first)->count;
#line 966 "StatisticsModule.cs"
                        float covariance = mathblocks_statistics_population_covariance(a, b, csharp2cuda_temp_188);
                        float* csharp2cuda_temp_189 = &((output)->scalar_value);
#line 967 "StatisticsModule.cs"
                        float csharp2cuda_temp_190;
#line 967 "StatisticsModule.cs"
                        if (((opcode) == (12)))
#line 967 "StatisticsModule.cs"
                        {
#line 967 "StatisticsModule.cs"
                            csharp2cuda_temp_190 = covariance;
#line 967 "StatisticsModule.cs"
                        }
#line 967 "StatisticsModule.cs"
                        else
#line 967 "StatisticsModule.cs"
                        {
#line 969 "StatisticsModule.cs"
                            int csharp2cuda_temp_191 = (first)->count;
#line 969 "StatisticsModule.cs"
                            int csharp2cuda_temp_192 = (first)->count;
#line 967 "StatisticsModule.cs"
                            csharp2cuda_temp_190 = __fdiv_rn(__fmul_rn(covariance, ((float)(csharp2cuda_temp_191))), __fsub_rn(((float)(csharp2cuda_temp_192)), 1.0f));
#line 967 "StatisticsModule.cs"
                        }
#line 967 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_189) = csharp2cuda_temp_190);
#line 965 "StatisticsModule.cs"
                    }
#line 964 "StatisticsModule.cs"
                    else
#line 964 "StatisticsModule.cs"
                    {
#line 971 "StatisticsModule.cs"
                        if (((opcode) == (9)))
                        {
                            float* csharp2cuda_temp_193 = &((output)->scalar_value);
#line 973 "StatisticsModule.cs"
                            int csharp2cuda_temp_194 = (first)->count;
#line 973 "StatisticsModule.cs"
                            float csharp2cuda_temp_195 = mathblocks_statistics_linear_slope(a, b, csharp2cuda_temp_194);
#line 973 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_193) = csharp2cuda_temp_195);
#line 972 "StatisticsModule.cs"
                        }
#line 971 "StatisticsModule.cs"
                        else
#line 971 "StatisticsModule.cs"
                        {
#line 975 "StatisticsModule.cs"
                            if (((opcode) == (7)))
                            {
                                float* csharp2cuda_temp_196 = &((output)->scalar_value);
#line 977 "StatisticsModule.cs"
                                int csharp2cuda_temp_197 = (first)->count;
#line 977 "StatisticsModule.cs"
                                float csharp2cuda_temp_198 = mathblocks_statistics_linear_intercept(a, b, csharp2cuda_temp_197);
#line 977 "StatisticsModule.cs"
                                (*(csharp2cuda_temp_196) = csharp2cuda_temp_198);
#line 976 "StatisticsModule.cs"
                            }
#line 975 "StatisticsModule.cs"
                            else
#line 980 "StatisticsModule.cs"
                            {
                                int csharp2cuda_temp_199 = (first)->count;
#line 981 "StatisticsModule.cs"
                                float correlation = mathblocks_statistics_pearson(a, b, csharp2cuda_temp_199);
                                float* csharp2cuda_temp_200 = &((output)->scalar_value);
#line 982 "StatisticsModule.cs"
                                float csharp2cuda_temp_201;
#line 982 "StatisticsModule.cs"
                                if (((opcode) == (8)))
#line 982 "StatisticsModule.cs"
                                {
#line 982 "StatisticsModule.cs"
                                    csharp2cuda_temp_201 = __fmul_rn(correlation, correlation);
#line 982 "StatisticsModule.cs"
                                }
#line 982 "StatisticsModule.cs"
                                else
#line 982 "StatisticsModule.cs"
                                {
#line 982 "StatisticsModule.cs"
                                    csharp2cuda_temp_201 = correlation;
#line 982 "StatisticsModule.cs"
                                }
#line 982 "StatisticsModule.cs"
                                (*(csharp2cuda_temp_200) = csharp2cuda_temp_201);
#line 980 "StatisticsModule.cs"
                            }
#line 971 "StatisticsModule.cs"
                        }
#line 964 "StatisticsModule.cs"
                    }
#line 984 "StatisticsModule.cs"
                    break;
#line 958 "StatisticsModule.cs"
                }
#line 986 "StatisticsModule.cs"
            case 10:
                {
                    int csharp2cuda_temp_202 = (first)->count;
#line 988 "StatisticsModule.cs"
                    bool csharp2cuda_temp_203;
#line 988 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_202) <= (0))))
#line 988 "StatisticsModule.cs"
                    {
#line 988 "StatisticsModule.cs"
                        csharp2cuda_temp_203 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 988 "StatisticsModule.cs"
                    }
#line 988 "StatisticsModule.cs"
                    else
#line 988 "StatisticsModule.cs"
                    {
#line 988 "StatisticsModule.cs"
                        csharp2cuda_temp_203 = true;
#line 988 "StatisticsModule.cs"
                    }
#line 988 "StatisticsModule.cs"
                    if (csharp2cuda_temp_203)
                    {
                        int* csharp2cuda_temp_204 = &((output)->valid);
#line 990 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_204) = 0);
                        break;
#line 989 "StatisticsModule.cs"
                    }
#line 993 "StatisticsModule.cs"
                    float* sorted = scratch;
                    int csharp2cuda_temp_205 = (first)->count;
#line 994 "StatisticsModule.cs"
                    float* deviations = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_205);
                    int csharp2cuda_temp_206 = (first)->count;
#line 995 "StatisticsModule.cs"
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_206, sorted, false);
                    int csharp2cuda_temp_207 = (first)->count;
#line 996 "StatisticsModule.cs"
                    float median = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_207, 0.5f);
                    {
#line 997 "StatisticsModule.cs"
                        int index = 0;
#line 997 "StatisticsModule.cs"
                        while (true)
#line 997 "StatisticsModule.cs"
                        {
#line 997 "StatisticsModule.cs"
                            int csharp2cuda_temp_209 = (first)->count;
#line 997 "StatisticsModule.cs"
                            if (!(((index) < (csharp2cuda_temp_209))))
#line 997 "StatisticsModule.cs"
                                break;
                            float* csharp2cuda_temp_210 = &((deviations)[index]);
#line 998 "StatisticsModule.cs"
                            float csharp2cuda_temp_211 = (a)[index];
#line 998 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_210) = fabsf(__fsub_rn(csharp2cuda_temp_211, median)));
#line 997 "StatisticsModule.cs"
                            int* csharp2cuda_temp_208 = &(index);
#line 997 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_208));
#line 997 "StatisticsModule.cs"
                        }
#line 997 "StatisticsModule.cs"
                    }
#line 999 "StatisticsModule.cs"
                    int csharp2cuda_temp_212 = (first)->count;
#line 999 "StatisticsModule.cs"
                    mathblocks_statistics_sort_copy(deviations, csharp2cuda_temp_212, sorted, false);
                    float* csharp2cuda_temp_213 = &((output)->scalar_value);
#line 1000 "StatisticsModule.cs"
                    int csharp2cuda_temp_214 = (first)->count;
#line 1000 "StatisticsModule.cs"
                    float csharp2cuda_temp_215 = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_214, 0.5f);
#line 1000 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_213) = csharp2cuda_temp_215);
                    break;
#line 987 "StatisticsModule.cs"
                }
#line 1003 "StatisticsModule.cs"
            case 13:
#line 1003 "StatisticsModule.cs"
            case 14:
#line 1003 "StatisticsModule.cs"
                {
#line 1007 "StatisticsModule.cs"
                    int csharp2cuda_temp_216 = (first)->count;
#line 1009 "StatisticsModule.cs"
                    float* csharp2cuda_temp_217 = &((output)->scalar_value);
#line 1005 "StatisticsModule.cs"
                    bool csharp2cuda_temp_218 = mathblocks_statistics_shape_moment_value(a, csharp2cuda_temp_216, ((opcode) == (13)), csharp2cuda_temp_217);
#line 1005 "StatisticsModule.cs"
                    if ((!(csharp2cuda_temp_218)))
#line 1005 "StatisticsModule.cs"
                    {
#line 1010 "StatisticsModule.cs"
                        int* csharp2cuda_temp_219 = &((output)->valid);
#line 1010 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_219) = 0);
#line 1005 "StatisticsModule.cs"
                    }
#line 1011 "StatisticsModule.cs"
                    break;
#line 1003 "StatisticsModule.cs"
                }
#line 1012 "StatisticsModule.cs"
            case 15:
#line 1012 "StatisticsModule.cs"
            case 16:
#line 1012 "StatisticsModule.cs"
            case 21:
#line 1012 "StatisticsModule.cs"
            case 22:
#line 1016 "StatisticsModule.cs"
                {
                    int csharp2cuda_temp_220 = (first)->count;
#line 1017 "StatisticsModule.cs"
                    if (((csharp2cuda_temp_220) <= (0)))
                    {
                        int* csharp2cuda_temp_221 = &((output)->valid);
#line 1019 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_221) = 0);
                        break;
#line 1018 "StatisticsModule.cs"
                    }
#line 1022 "StatisticsModule.cs"
                    bool csharp2cuda_temp_222;
#line 1022 "StatisticsModule.cs"
                    if (!(((opcode) == (15))))
#line 1022 "StatisticsModule.cs"
                    {
#line 1022 "StatisticsModule.cs"
                        csharp2cuda_temp_222 = ((opcode) == (21));
#line 1022 "StatisticsModule.cs"
                    }
#line 1022 "StatisticsModule.cs"
                    else
#line 1022 "StatisticsModule.cs"
                    {
#line 1022 "StatisticsModule.cs"
                        csharp2cuda_temp_222 = true;
#line 1022 "StatisticsModule.cs"
                    }
#line 1022 "StatisticsModule.cs"
                    if (csharp2cuda_temp_222)
                    {
                        float* csharp2cuda_temp_223 = &((output)->scalar_value);
#line 1024 "StatisticsModule.cs"
                        int csharp2cuda_temp_224 = (first)->count;
#line 1024 "StatisticsModule.cs"
                        float csharp2cuda_temp_225 = mathblocks_statistics_standard_deviation(a, csharp2cuda_temp_224, ((opcode) == (21)));
#line 1024 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_223) = csharp2cuda_temp_225);
                        break;
#line 1023 "StatisticsModule.cs"
                    }
#line 1027 "StatisticsModule.cs"
                    float* csharp2cuda_temp_226 = &((output)->scalar_value);
#line 1027 "StatisticsModule.cs"
                    int csharp2cuda_temp_227 = (first)->count;
#line 1027 "StatisticsModule.cs"
                    float csharp2cuda_temp_228 = mathblocks_statistics_variance(a, csharp2cuda_temp_227, ((opcode) == (22)));
#line 1027 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_226) = csharp2cuda_temp_228);
                    break;
#line 1016 "StatisticsModule.cs"
                }
#line 1030 "StatisticsModule.cs"
            case 17:
                {
                    int csharp2cuda_temp_229 = (first)->count;
#line 1032 "StatisticsModule.cs"
                    bool csharp2cuda_temp_230;
#line 1032 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_229) <= (0))))
#line 1032 "StatisticsModule.cs"
                    {
#line 1032 "StatisticsModule.cs"
                        csharp2cuda_temp_230 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 1032 "StatisticsModule.cs"
                    }
#line 1032 "StatisticsModule.cs"
                    else
#line 1032 "StatisticsModule.cs"
                    {
#line 1032 "StatisticsModule.cs"
                        csharp2cuda_temp_230 = true;
#line 1032 "StatisticsModule.cs"
                    }
#line 1032 "StatisticsModule.cs"
                    if (csharp2cuda_temp_230)
                    {
                        int* csharp2cuda_temp_231 = &((output)->valid);
#line 1034 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_231) = 0);
                        break;
#line 1033 "StatisticsModule.cs"
                    }
#line 1037 "StatisticsModule.cs"
                    float* csharp2cuda_temp_232 = &((output)->scalar_value);
#line 1037 "StatisticsModule.cs"
                    int csharp2cuda_temp_233 = (first)->count;
#line 1037 "StatisticsModule.cs"
                    float csharp2cuda_temp_234 = mathblocks_statistics_pseudomedian(a, csharp2cuda_temp_233, scratch);
#line 1037 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_232) = csharp2cuda_temp_234);
                    break;
#line 1031 "StatisticsModule.cs"
                }
#line 1040 "StatisticsModule.cs"
            case 19:
#line 1040 "StatisticsModule.cs"
                {
                    float* csharp2cuda_temp_235 = &((output)->scalar_value);
#line 1041 "StatisticsModule.cs"
                    int csharp2cuda_temp_236 = (first)->count;
#line 1041 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_235) = mathblocks_root_mean_square(a, csharp2cuda_temp_236));
                    break;
#line 1040 "StatisticsModule.cs"
                }
#line 1043 "StatisticsModule.cs"
            case 23:
                {
                    int csharp2cuda_temp_237 = (first)->count;
#line 1045 "StatisticsModule.cs"
                    bool csharp2cuda_temp_238;
#line 1045 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_237) <= (0))))
#line 1045 "StatisticsModule.cs"
                    {
#line 1045 "StatisticsModule.cs"
                        int csharp2cuda_temp_239 = (first)->count;
#line 1045 "StatisticsModule.cs"
                        int csharp2cuda_temp_240 = (second)->count;
#line 1045 "StatisticsModule.cs"
                        csharp2cuda_temp_238 = ((csharp2cuda_temp_239) != (csharp2cuda_temp_240));
#line 1045 "StatisticsModule.cs"
                    }
#line 1045 "StatisticsModule.cs"
                    else
#line 1045 "StatisticsModule.cs"
                    {
#line 1045 "StatisticsModule.cs"
                        csharp2cuda_temp_238 = true;
#line 1045 "StatisticsModule.cs"
                    }
#line 1045 "StatisticsModule.cs"
                    bool csharp2cuda_temp_241;
#line 1045 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_238))
#line 1045 "StatisticsModule.cs"
                    {
#line 1045 "StatisticsModule.cs"
                        csharp2cuda_temp_241 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 1045 "StatisticsModule.cs"
                    }
#line 1045 "StatisticsModule.cs"
                    else
#line 1045 "StatisticsModule.cs"
                    {
#line 1045 "StatisticsModule.cs"
                        csharp2cuda_temp_241 = true;
#line 1045 "StatisticsModule.cs"
                    }
#line 1045 "StatisticsModule.cs"
                    if (csharp2cuda_temp_241)
                    {
                        int* csharp2cuda_temp_242 = &((output)->valid);
#line 1047 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_242) = 0);
                        break;
#line 1046 "StatisticsModule.cs"
                    }
#line 1051 "StatisticsModule.cs"
                    float* left_ranks = scratch;
                    int csharp2cuda_temp_243 = (first)->count;
#line 1052 "StatisticsModule.cs"
                    float* right_ranks = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_243);
                    int csharp2cuda_temp_244 = (first)->count;
#line 1053 "StatisticsModule.cs"
                    int* order = ((int*)(csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(2, csharp2cuda_temp_244))));
                    int csharp2cuda_temp_245 = (first)->count;
#line 1054 "StatisticsModule.cs"
                    int csharp2cuda_temp_246 = (first)->count;
#line 1054 "StatisticsModule.cs"
                    mathblocks_statistics_sorted_ranks(a, csharp2cuda_temp_245, left_ranks, order, csharp2cuda_pointer_add(order, csharp2cuda_temp_246));
                    int csharp2cuda_temp_247 = (first)->count;
#line 1055 "StatisticsModule.cs"
                    int csharp2cuda_temp_248 = (first)->count;
#line 1055 "StatisticsModule.cs"
                    mathblocks_statistics_sorted_ranks(b, csharp2cuda_temp_247, right_ranks, order, csharp2cuda_pointer_add(order, csharp2cuda_temp_248));
                    float* csharp2cuda_temp_249 = &((output)->scalar_value);
#line 1059 "StatisticsModule.cs"
                    int csharp2cuda_temp_250 = (first)->count;
#line 1056 "StatisticsModule.cs"
                    float csharp2cuda_temp_251 = mathblocks_statistics_pearson(left_ranks, right_ranks, csharp2cuda_temp_250);
#line 1056 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_249) = csharp2cuda_temp_251);
#line 1060 "StatisticsModule.cs"
                    break;
#line 1044 "StatisticsModule.cs"
                }
#line 1062 "StatisticsModule.cs"
            case 24:
                {
                    int csharp2cuda_temp_252 = (first)->count;
#line 1064 "StatisticsModule.cs"
                    int csharp2cuda_temp_253 = (second)->count;
#line 1064 "StatisticsModule.cs"
                    bool csharp2cuda_temp_254;
#line 1064 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_252) != (csharp2cuda_temp_253))))
#line 1064 "StatisticsModule.cs"
                    {
#line 1064 "StatisticsModule.cs"
                        csharp2cuda_temp_254 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 1064 "StatisticsModule.cs"
                    }
#line 1064 "StatisticsModule.cs"
                    else
#line 1064 "StatisticsModule.cs"
                    {
#line 1064 "StatisticsModule.cs"
                        csharp2cuda_temp_254 = true;
#line 1064 "StatisticsModule.cs"
                    }
#line 1064 "StatisticsModule.cs"
                    if (csharp2cuda_temp_254)
                    {
                        int* csharp2cuda_temp_255 = &((output)->valid);
#line 1066 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_255) = 0);
                        break;
#line 1065 "StatisticsModule.cs"
                    }
#line 1069 "StatisticsModule.cs"
                    int csharp2cuda_temp_256 = (first)->count;
#line 1069 "StatisticsModule.cs"
                    int count = mathblocks_statistics_pair_slopes(a, b, csharp2cuda_temp_256, scratch);
                    if (((count) <= (0)))
#line 1070 "StatisticsModule.cs"
                    {
                        int* csharp2cuda_temp_257 = &((output)->valid);
#line 1071 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_257) = 0);
#line 1070 "StatisticsModule.cs"
                    }
#line 1070 "StatisticsModule.cs"
                    else
#line 1070 "StatisticsModule.cs"
                    {
#line 1073 "StatisticsModule.cs"
                        float* csharp2cuda_temp_258 = &((output)->scalar_value);
#line 1073 "StatisticsModule.cs"
                        float csharp2cuda_temp_259 = mathblocks_statistics_median(scratch, count);
#line 1073 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_258) = csharp2cuda_temp_259);
#line 1070 "StatisticsModule.cs"
                    }
#line 1074 "StatisticsModule.cs"
                    break;
#line 1063 "StatisticsModule.cs"
                }
#line 1076 "StatisticsModule.cs"
            case 25:
#line 1076 "StatisticsModule.cs"
            case 26:
#line 1078 "StatisticsModule.cs"
                int csharp2cuda_temp_260 = (first)->count;
#line 1078 "StatisticsModule.cs"
                int csharp2cuda_temp_261 = (second)->count;
#line 1078 "StatisticsModule.cs"
                bool csharp2cuda_temp_262;
#line 1078 "StatisticsModule.cs"
                if (!(((csharp2cuda_temp_260) != (csharp2cuda_temp_261))))
#line 1078 "StatisticsModule.cs"
                {
#line 1082 "StatisticsModule.cs"
                    int csharp2cuda_temp_263 = (first)->count;
                    int csharp2cuda_temp_264 = (second)->count;
#line 1085 "StatisticsModule.cs"
                    float* csharp2cuda_temp_265 = &((output)->scalar_value);
#line 1079 "StatisticsModule.cs"
                    bool csharp2cuda_temp_266 = mathblocks_statistics_weighted_value(a, b, csharp2cuda_temp_263, csharp2cuda_temp_264, ((opcode) == (26)), csharp2cuda_temp_265);
#line 1078 "StatisticsModule.cs"
                    csharp2cuda_temp_262 = (!(csharp2cuda_temp_266));
#line 1078 "StatisticsModule.cs"
                }
#line 1078 "StatisticsModule.cs"
                else
#line 1078 "StatisticsModule.cs"
                {
#line 1078 "StatisticsModule.cs"
                    csharp2cuda_temp_262 = true;
#line 1078 "StatisticsModule.cs"
                }
#line 1078 "StatisticsModule.cs"
                if (csharp2cuda_temp_262)
#line 1078 "StatisticsModule.cs"
                {
#line 1086 "StatisticsModule.cs"
                    int* csharp2cuda_temp_267 = &((output)->valid);
#line 1086 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_267) = 0);
#line 1078 "StatisticsModule.cs"
                }
#line 1087 "StatisticsModule.cs"
                break;
#line 825 "StatisticsModule.cs"
        }
#line 1089 "StatisticsModule.cs"
        bool csharp2cuda_temp_268 = (output)->valid;
#line 1089 "StatisticsModule.cs"
        bool csharp2cuda_temp_269;
#line 1089 "StatisticsModule.cs"
        if (csharp2cuda_temp_268)
#line 1089 "StatisticsModule.cs"
        {
#line 1089 "StatisticsModule.cs"
            csharp2cuda_temp_269 = ((opcode) != (2));
#line 1089 "StatisticsModule.cs"
        }
#line 1089 "StatisticsModule.cs"
        else
#line 1089 "StatisticsModule.cs"
        {
#line 1089 "StatisticsModule.cs"
            csharp2cuda_temp_269 = false;
#line 1089 "StatisticsModule.cs"
        }
#line 1089 "StatisticsModule.cs"
        bool csharp2cuda_temp_270;
#line 1089 "StatisticsModule.cs"
        if (csharp2cuda_temp_269)
#line 1089 "StatisticsModule.cs"
        {
#line 1089 "StatisticsModule.cs"
            csharp2cuda_temp_270 = ((opcode) != (4));
#line 1089 "StatisticsModule.cs"
        }
#line 1089 "StatisticsModule.cs"
        else
#line 1089 "StatisticsModule.cs"
        {
#line 1089 "StatisticsModule.cs"
            csharp2cuda_temp_270 = false;
#line 1089 "StatisticsModule.cs"
        }
#line 1089 "StatisticsModule.cs"
        bool csharp2cuda_temp_271;
#line 1089 "StatisticsModule.cs"
        if (csharp2cuda_temp_270)
#line 1089 "StatisticsModule.cs"
        {
#line 1089 "StatisticsModule.cs"
            float csharp2cuda_temp_272 = (output)->scalar_value;
#line 1089 "StatisticsModule.cs"
            csharp2cuda_temp_271 = (!(isfinite(csharp2cuda_temp_272)));
#line 1089 "StatisticsModule.cs"
        }
#line 1089 "StatisticsModule.cs"
        else
#line 1089 "StatisticsModule.cs"
        {
#line 1089 "StatisticsModule.cs"
            csharp2cuda_temp_271 = false;
#line 1089 "StatisticsModule.cs"
        }
#line 1089 "StatisticsModule.cs"
        if (csharp2cuda_temp_271)
#line 1089 "StatisticsModule.cs"
        {
            int* csharp2cuda_temp_273 = &((output)->valid);
#line 1090 "StatisticsModule.cs"
            (*(csharp2cuda_temp_273) = 0);
#line 1089 "StatisticsModule.cs"
        }
#line 824 "StatisticsModule.cs"
    }
#line 709 "StatisticsModule.cs"
}

#line 144 "StatisticsModule.cs"
__device__ float mathblocks_statistics_distance_correlation_value(
    float covariance_square,
    float left_variance_square,
    float right_variance_square)
#line 149 "StatisticsModule.cs"
{
    float denominator = mathblocks_square_root(__fmul_rn(left_variance_square, right_variance_square));
    float csharp2cuda_temp_0 = __fdiv_rn(covariance_square, denominator);
#line 151 "StatisticsModule.cs"
    return mathblocks_square_root(csharp2cuda_temp_0);
#line 149 "StatisticsModule.cs"
}

#line 280 "StatisticsModule.cs"
__device__ long long mathblocks_statistics_equal_run_pairs(const float* sorted, int count, int stride)
#line 282 "StatisticsModule.cs"
{
    long long pairs = ((long long)(0));
    int run_start = 0;
    float run_value = (sorted)[0];
    {
#line 286 "StatisticsModule.cs"
        int index = 1;
#line 286 "StatisticsModule.cs"
        while (true)
#line 286 "StatisticsModule.cs"
        {
#line 286 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 286 "StatisticsModule.cs"
                break;
            {
                float current = (sorted)[csharp2cuda_i32_mul(index, stride)];
                if (((current) != (run_value)))
                {
                    long long run = ((long long)(csharp2cuda_i32_sub(index, run_start)));
                    long long* csharp2cuda_temp_1 = &(pairs);
#line 292 "StatisticsModule.cs"
                    long long csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 292 "StatisticsModule.cs"
                    long long csharp2cuda_temp_3 = csharp2cuda_i64_div(csharp2cuda_i64_mul(run, csharp2cuda_i64_sub(run, ((long long)(1)))), ((long long)(2)));
#line 292 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_1) = csharp2cuda_i64_add(csharp2cuda_temp_2, csharp2cuda_temp_3));
                    int* csharp2cuda_temp_4 = &(run_start);
#line 293 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_4) = index);
                    float* csharp2cuda_temp_5 = &(run_value);
#line 294 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_5) = current);
#line 290 "StatisticsModule.cs"
                }
#line 287 "StatisticsModule.cs"
            }
#line 286 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 286 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 286 "StatisticsModule.cs"
        }
#line 286 "StatisticsModule.cs"
    }
#line 297 "StatisticsModule.cs"
    long long last_run = ((long long)(csharp2cuda_i32_sub(count, run_start)));
    long long csharp2cuda_temp_6 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_run, csharp2cuda_i64_sub(last_run, ((long long)(1)))), ((long long)(2)));
#line 298 "StatisticsModule.cs"
    return csharp2cuda_i64_add(pairs, csharp2cuda_temp_6);
#line 282 "StatisticsModule.cs"
}

#line 378 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_kendall_value(
    const float* left_values,
    const float* right_values,
    int count,
    float* scratch,
    int stride,
    float* value)
#line 386 "StatisticsModule.cs"
{
    if (((count) <= (1)))
    {
        float* csharp2cuda_temp_0 = value;
#line 389 "StatisticsModule.cs"
        (*(csharp2cuda_temp_0) = mathblocks_quiet_nan());
        return false;
#line 388 "StatisticsModule.cs"
    }
#line 392 "StatisticsModule.cs"
    int* first_half = ((int*)(scratch));
    int* second_half = csharp2cuda_pointer_add(first_half, csharp2cuda_i32_mul(count, stride));
    int* ordered = mathblocks_stable_pair_index_sort(left_values, right_values, count, first_half, second_half, stride);
    bool ordered_in_first = ((((void*)(ordered))) == (((void*)(first_half))));
    float* csharp2cuda_temp_1;
#line 396 "StatisticsModule.cs"
    if (ordered_in_first)
#line 396 "StatisticsModule.cs"
    {
#line 396 "StatisticsModule.cs"
        csharp2cuda_temp_1 = ((float*)(second_half));
#line 396 "StatisticsModule.cs"
    }
#line 396 "StatisticsModule.cs"
    else
#line 396 "StatisticsModule.cs"
    {
#line 396 "StatisticsModule.cs"
        csharp2cuda_temp_1 = ((float*)(first_half));
#line 396 "StatisticsModule.cs"
    }
#line 396 "StatisticsModule.cs"
    float* y_values = csharp2cuda_temp_1;
    float* csharp2cuda_temp_2;
#line 397 "StatisticsModule.cs"
    if (ordered_in_first)
#line 397 "StatisticsModule.cs"
    {
#line 397 "StatisticsModule.cs"
        csharp2cuda_temp_2 = ((float*)(first_half));
#line 397 "StatisticsModule.cs"
    }
#line 397 "StatisticsModule.cs"
    else
#line 397 "StatisticsModule.cs"
    {
#line 397 "StatisticsModule.cs"
        csharp2cuda_temp_2 = ((float*)(second_half));
#line 397 "StatisticsModule.cs"
    }
#line 397 "StatisticsModule.cs"
    float* y_buffer = csharp2cuda_temp_2;
#line 399 "StatisticsModule.cs"
    long long left_group_pairs = ((long long)(0));
    long long joint_ties = ((long long)(0));
    int x_run_start = 0;
    int joint_run_start = 0;
    int first_item = (ordered)[0];
    float x_run_value = (left_values)[first_item];
    float y_joint_value = (right_values)[first_item];
    float* csharp2cuda_temp_3 = &((y_values)[0]);
#line 406 "StatisticsModule.cs"
    (*(csharp2cuda_temp_3) = y_joint_value);
    {
#line 407 "StatisticsModule.cs"
        int index = 1;
#line 407 "StatisticsModule.cs"
        while (true)
#line 407 "StatisticsModule.cs"
        {
#line 407 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 407 "StatisticsModule.cs"
                break;
            {
                int item = (ordered)[csharp2cuda_i32_mul(index, stride)];
                float current_x = (left_values)[item];
                float current_y = (right_values)[item];
                float* csharp2cuda_temp_5 = &((y_values)[csharp2cuda_i32_mul(index, stride)]);
#line 412 "StatisticsModule.cs"
                (*(csharp2cuda_temp_5) = current_y);
                if (((current_x) != (x_run_value)))
                {
                    long long x_run = ((long long)(csharp2cuda_i32_sub(index, x_run_start)));
                    long long* csharp2cuda_temp_6 = &(left_group_pairs);
#line 416 "StatisticsModule.cs"
                    long long csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 416 "StatisticsModule.cs"
                    long long csharp2cuda_temp_8 = csharp2cuda_i64_div(csharp2cuda_i64_mul(x_run, csharp2cuda_i64_sub(x_run, ((long long)(1)))), ((long long)(2)));
#line 416 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_6) = csharp2cuda_i64_add(csharp2cuda_temp_7, csharp2cuda_temp_8));
                    int* csharp2cuda_temp_9 = &(x_run_start);
#line 417 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_9) = index);
                    float* csharp2cuda_temp_10 = &(x_run_value);
#line 418 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_10) = current_x);
                    long long joint_run = ((long long)(csharp2cuda_i32_sub(index, joint_run_start)));
                    long long* csharp2cuda_temp_11 = &(joint_ties);
#line 420 "StatisticsModule.cs"
                    long long csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
#line 420 "StatisticsModule.cs"
                    long long csharp2cuda_temp_13 = csharp2cuda_i64_div(csharp2cuda_i64_mul(joint_run, csharp2cuda_i64_sub(joint_run, ((long long)(1)))), ((long long)(2)));
#line 420 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_11) = csharp2cuda_i64_add(csharp2cuda_temp_12, csharp2cuda_temp_13));
                    int* csharp2cuda_temp_14 = &(joint_run_start);
#line 421 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_14) = index);
                    float* csharp2cuda_temp_15 = &(y_joint_value);
#line 422 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_15) = current_y);
#line 414 "StatisticsModule.cs"
                }
#line 413 "StatisticsModule.cs"
                else
#line 413 "StatisticsModule.cs"
                {
#line 424 "StatisticsModule.cs"
                    if (((current_y) != (y_joint_value)))
                    {
                        long long joint_run = ((long long)(csharp2cuda_i32_sub(index, joint_run_start)));
                        long long* csharp2cuda_temp_16 = &(joint_ties);
#line 427 "StatisticsModule.cs"
                        long long csharp2cuda_temp_17 = *(csharp2cuda_temp_16);
#line 427 "StatisticsModule.cs"
                        long long csharp2cuda_temp_18 = csharp2cuda_i64_div(csharp2cuda_i64_mul(joint_run, csharp2cuda_i64_sub(joint_run, ((long long)(1)))), ((long long)(2)));
#line 427 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_16) = csharp2cuda_i64_add(csharp2cuda_temp_17, csharp2cuda_temp_18));
                        int* csharp2cuda_temp_19 = &(joint_run_start);
#line 428 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_19) = index);
                        float* csharp2cuda_temp_20 = &(y_joint_value);
#line 429 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_20) = current_y);
#line 425 "StatisticsModule.cs"
                    }
#line 413 "StatisticsModule.cs"
                }
#line 408 "StatisticsModule.cs"
            }
#line 407 "StatisticsModule.cs"
            int* csharp2cuda_temp_4 = &(index);
#line 407 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
#line 407 "StatisticsModule.cs"
        }
#line 407 "StatisticsModule.cs"
    }
#line 432 "StatisticsModule.cs"
    long long last_x_run = ((long long)(csharp2cuda_i32_sub(count, x_run_start)));
    long long* csharp2cuda_temp_21 = &(left_group_pairs);
#line 433 "StatisticsModule.cs"
    long long csharp2cuda_temp_22 = *(csharp2cuda_temp_21);
#line 433 "StatisticsModule.cs"
    long long csharp2cuda_temp_23 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_x_run, csharp2cuda_i64_sub(last_x_run, ((long long)(1)))), ((long long)(2)));
#line 433 "StatisticsModule.cs"
    (*(csharp2cuda_temp_21) = csharp2cuda_i64_add(csharp2cuda_temp_22, csharp2cuda_temp_23));
    long long last_joint_run = ((long long)(csharp2cuda_i32_sub(count, joint_run_start)));
    long long* csharp2cuda_temp_24 = &(joint_ties);
#line 435 "StatisticsModule.cs"
    long long csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
#line 435 "StatisticsModule.cs"
    long long csharp2cuda_temp_26 = csharp2cuda_i64_div(csharp2cuda_i64_mul(last_joint_run, csharp2cuda_i64_sub(last_joint_run, ((long long)(1)))), ((long long)(2)));
#line 435 "StatisticsModule.cs"
    (*(csharp2cuda_temp_24) = csharp2cuda_i64_add(csharp2cuda_temp_25, csharp2cuda_temp_26));
    long long left_ties = csharp2cuda_i64_sub(left_group_pairs, joint_ties);
#line 438 "StatisticsModule.cs"
    long long discordant = ((long long)(0));
    long long* csharp2cuda_temp_27 = &(discordant);
#line 439 "StatisticsModule.cs"
    float* sorted_y = mathblocks_statistics_sort_counting_inversions(y_values, y_buffer, count, stride, csharp2cuda_temp_27);
    long long csharp2cuda_temp_28 = mathblocks_statistics_equal_run_pairs(sorted_y, count, stride);
#line 440 "StatisticsModule.cs"
    long long right_ties = csharp2cuda_i64_sub(csharp2cuda_temp_28, joint_ties);
    long long total_pairs = csharp2cuda_i64_div(csharp2cuda_i64_mul(((long long)(count)), ((long long)(csharp2cuda_i32_sub(count, 1)))), ((long long)(2)));
    long long concordant = csharp2cuda_i64_sub(csharp2cuda_i64_sub(csharp2cuda_i64_sub(csharp2cuda_i64_sub(total_pairs, joint_ties), left_ties), right_ties), discordant);
    float* csharp2cuda_temp_29 = value;
#line 443 "StatisticsModule.cs"
    float csharp2cuda_temp_30 = __fdiv_rn(((float)(csharp2cuda_i64_sub(concordant, discordant))), mathblocks_square_root(__fmul_rn(((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), left_ties))), ((float)(csharp2cuda_i64_add(csharp2cuda_i64_add(concordant, discordant), right_ties))))));
#line 443 "StatisticsModule.cs"
    (*(csharp2cuda_temp_29) = csharp2cuda_temp_30);
#line 447 "StatisticsModule.cs"
    float csharp2cuda_temp_31 = *(value);
#line 447 "StatisticsModule.cs"
    return isfinite(csharp2cuda_temp_31);
#line 386 "StatisticsModule.cs"
}

#line 134 "StatisticsModule.cs"
__device__ float mathblocks_statistics_linear_intercept(
    const float* x,
    const float* y,
    int count)
#line 139 "StatisticsModule.cs"
{
    return cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Intercept_c4cd252b5b66fa15(x, y, count);
#line 139 "StatisticsModule.cs"
}

#line 125 "StatisticsModule.cs"
__device__ float mathblocks_statistics_linear_slope(
    const float* x,
    const float* y,
    int count)
#line 130 "StatisticsModule.cs"
{
    return cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Slope_f97837cd392c98c8(x, y, count);
#line 130 "StatisticsModule.cs"
}

#line 53 "StatisticsModule.cs"
__device__ float mathblocks_statistics_mean(const float* values, int count)
#line 55 "StatisticsModule.cs"
{
    return __fdiv_rn(mathblocks_compensated_sum(values, count), ((float)(count)));
#line 55 "StatisticsModule.cs"
}

#line 201 "StatisticsModule.cs"
__device__ float mathblocks_statistics_median(float* values, int count)
#line 203 "StatisticsModule.cs"
{
    float* sorted = mathblocks_stable_merge_sort(values, csharp2cuda_pointer_add(values, count), count, false);
    return mathblocks_statistics_sorted_quantile(sorted, count, 0.5f);
#line 203 "StatisticsModule.cs"
}

#line 260 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_moment_value(
    const float* values,
    int count,
    float order_value,
    bool central,
    float* value)
#line 267 "StatisticsModule.cs"
{
    int order = 0;
    bool csharp2cuda_temp_0;
#line 269 "StatisticsModule.cs"
    if (!(((count) <= (0))))
#line 269 "StatisticsModule.cs"
    {
        int* csharp2cuda_temp_1 = &(order);
#line 270 "StatisticsModule.cs"
        bool csharp2cuda_temp_2 = mathblocks_nonnegative_integer(order_value, csharp2cuda_temp_1);
#line 269 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (!(csharp2cuda_temp_2));
#line 269 "StatisticsModule.cs"
    }
#line 269 "StatisticsModule.cs"
    else
#line 269 "StatisticsModule.cs"
    {
#line 269 "StatisticsModule.cs"
        csharp2cuda_temp_0 = true;
#line 269 "StatisticsModule.cs"
    }
#line 269 "StatisticsModule.cs"
    if (csharp2cuda_temp_0)
#line 269 "StatisticsModule.cs"
    {
#line 271 "StatisticsModule.cs"
        return false;
#line 269 "StatisticsModule.cs"
    }
#line 272 "StatisticsModule.cs"
    float csharp2cuda_temp_3;
#line 272 "StatisticsModule.cs"
    if (central)
#line 272 "StatisticsModule.cs"
    {
#line 272 "StatisticsModule.cs"
        csharp2cuda_temp_3 = mathblocks_statistics_mean(values, count);
#line 272 "StatisticsModule.cs"
    }
#line 272 "StatisticsModule.cs"
    else
#line 272 "StatisticsModule.cs"
    {
#line 272 "StatisticsModule.cs"
        csharp2cuda_temp_3 = 0.0f;
#line 272 "StatisticsModule.cs"
    }
#line 272 "StatisticsModule.cs"
    float mean = csharp2cuda_temp_3;
    float sum = 0.0f;
    {
#line 274 "StatisticsModule.cs"
        int index = 0;
#line 274 "StatisticsModule.cs"
        while (true)
#line 274 "StatisticsModule.cs"
        {
#line 274 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 274 "StatisticsModule.cs"
                break;
            float* csharp2cuda_temp_5 = &(sum);
#line 275 "StatisticsModule.cs"
            float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 275 "StatisticsModule.cs"
            float csharp2cuda_temp_7 = (values)[index];
#line 275 "StatisticsModule.cs"
            (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, mathblocks_power(__fsub_rn(csharp2cuda_temp_7, mean), ((float)(order)))));
#line 274 "StatisticsModule.cs"
            int* csharp2cuda_temp_4 = &(index);
#line 274 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
#line 274 "StatisticsModule.cs"
        }
#line 274 "StatisticsModule.cs"
    }
#line 276 "StatisticsModule.cs"
    float* csharp2cuda_temp_8 = value;
#line 276 "StatisticsModule.cs"
    float csharp2cuda_temp_9 = __fdiv_rn(sum, ((float)(count)));
#line 276 "StatisticsModule.cs"
    (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
    float csharp2cuda_temp_10 = *(value);
#line 277 "StatisticsModule.cs"
    return isfinite(csharp2cuda_temp_10);
#line 267 "StatisticsModule.cs"
}

#line 674 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_slopes(
    const float* x,
    const float* y,
    int count,
    float* slopes)
#line 680 "StatisticsModule.cs"
{
    int slope_count = 0;
    {
#line 682 "StatisticsModule.cs"
        int left = 0;
#line 682 "StatisticsModule.cs"
        while (true)
#line 682 "StatisticsModule.cs"
        {
#line 682 "StatisticsModule.cs"
            if (!(((left) < (count))))
#line 682 "StatisticsModule.cs"
                break;
            {
                {
#line 684 "StatisticsModule.cs"
                    int right = csharp2cuda_i32_add(left, 1);
#line 684 "StatisticsModule.cs"
                    while (true)
#line 684 "StatisticsModule.cs"
                    {
#line 684 "StatisticsModule.cs"
                        if (!(((right) < (count))))
#line 684 "StatisticsModule.cs"
                            break;
                        {
                            float csharp2cuda_temp_2 = (x)[right];
#line 686 "StatisticsModule.cs"
                            float csharp2cuda_temp_3 = (x)[left];
#line 686 "StatisticsModule.cs"
                            float difference = __fsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 688 "StatisticsModule.cs"
                            if ((!(isfinite(difference))))
#line 688 "StatisticsModule.cs"
                            {
                                return csharp2cuda_i32_neg(1);
#line 688 "StatisticsModule.cs"
                            }
#line 690 "StatisticsModule.cs"
                            if (((difference) != (0.0f)))
                            {
                                float csharp2cuda_temp_4 = (y)[right];
#line 692 "StatisticsModule.cs"
                                float csharp2cuda_temp_5 = (y)[left];
#line 692 "StatisticsModule.cs"
                                float rise = __fsub_rn(csharp2cuda_temp_4, csharp2cuda_temp_5);
                                float slope = __fdiv_rn(rise, difference);
                                bool csharp2cuda_temp_6;
#line 694 "StatisticsModule.cs"
                                if (!((!(isfinite(rise)))))
#line 694 "StatisticsModule.cs"
                                {
#line 694 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = (!(isfinite(slope)));
#line 694 "StatisticsModule.cs"
                                }
#line 694 "StatisticsModule.cs"
                                else
#line 694 "StatisticsModule.cs"
                                {
#line 694 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = true;
#line 694 "StatisticsModule.cs"
                                }
#line 694 "StatisticsModule.cs"
                                if (csharp2cuda_temp_6)
#line 694 "StatisticsModule.cs"
                                {
                                    return csharp2cuda_i32_neg(1);
#line 694 "StatisticsModule.cs"
                                }
#line 696 "StatisticsModule.cs"
                                int* csharp2cuda_temp_7 = &(slope_count);
#line 696 "StatisticsModule.cs"
                                int csharp2cuda_temp_8 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
#line 696 "StatisticsModule.cs"
                                float* csharp2cuda_temp_9 = &((slopes)[csharp2cuda_temp_8]);
#line 696 "StatisticsModule.cs"
                                (*(csharp2cuda_temp_9) = slope);
#line 691 "StatisticsModule.cs"
                            }
#line 685 "StatisticsModule.cs"
                        }
#line 684 "StatisticsModule.cs"
                        int* csharp2cuda_temp_1 = &(right);
#line 684 "StatisticsModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 684 "StatisticsModule.cs"
                    }
#line 684 "StatisticsModule.cs"
                }
#line 683 "StatisticsModule.cs"
            }
#line 682 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
#line 682 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 682 "StatisticsModule.cs"
        }
#line 682 "StatisticsModule.cs"
    }
#line 700 "StatisticsModule.cs"
    return slope_count;
#line 680 "StatisticsModule.cs"
}

#line 154 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pearson(
    const float* left,
    const float* right,
    int count)
#line 159 "StatisticsModule.cs"
{
    return cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Correlation_f417a74ee02ec46f(left, right, count);
#line 159 "StatisticsModule.cs"
}

#line 116 "StatisticsModule.cs"
__device__ float mathblocks_statistics_population_covariance(
    const float* left,
    const float* right,
    int count)
#line 121 "StatisticsModule.cs"
{
    return cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Covariance_8796d262954e2488(left, right, count);
#line 121 "StatisticsModule.cs"
}

#line 661 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pseudomedian(
    const float* values,
    int count,
    float* scratch)
#line 666 "StatisticsModule.cs"
{
    {
#line 667 "StatisticsModule.cs"
        int index = 0;
#line 667 "StatisticsModule.cs"
        while (true)
#line 667 "StatisticsModule.cs"
        {
#line 667 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 667 "StatisticsModule.cs"
                break;
            float* csharp2cuda_temp_1 = &((scratch)[index]);
#line 668 "StatisticsModule.cs"
            float csharp2cuda_temp_2 = (values)[index];
#line 668 "StatisticsModule.cs"
            (*(csharp2cuda_temp_1) = __fadd_rn(csharp2cuda_temp_2, 0.0f));
#line 667 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 667 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 667 "StatisticsModule.cs"
        }
#line 667 "StatisticsModule.cs"
    }
#line 669 "StatisticsModule.cs"
    float* csharp2cuda_temp_3 = mathblocks_stable_merge_sort(scratch, csharp2cuda_pointer_add(scratch, count), count, false);
#line 669 "StatisticsModule.cs"
    return mathblocks_pseudomedian_of_sorted(csharp2cuda_temp_3, count);
#line 666 "StatisticsModule.cs"
}

#line 78 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_variance(
    const float* values,
    int count,
    float scale)
#line 83 "StatisticsModule.cs"
{
    return cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaledVariance_71033ac2de6ef410(values, ((int)(count)), ((float)(scale)));
#line 83 "StatisticsModule.cs"
}

#line 480 "StatisticsModule.cs"
__device__ float mathblocks_statistics_scaled_weighted_mean(
    const float* values,
    const float* weights,
    int count,
    float value_scale,
    float weight_scale,
    float weight_sum)
#line 488 "StatisticsModule.cs"
{
    float sum = 0.0f;
    float correction = 0.0f;
    {
#line 491 "StatisticsModule.cs"
        int index = 0;
#line 491 "StatisticsModule.cs"
        while (true)
#line 491 "StatisticsModule.cs"
        {
#line 491 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 491 "StatisticsModule.cs"
                break;
            {
                float csharp2cuda_temp_1 = (weights)[index];
#line 493 "StatisticsModule.cs"
                float csharp2cuda_temp_2;
#line 493 "StatisticsModule.cs"
                if (((csharp2cuda_temp_1) != (0.0f)))
#line 493 "StatisticsModule.cs"
                {
#line 493 "StatisticsModule.cs"
                    float csharp2cuda_temp_3 = (values)[index];
#line 493 "StatisticsModule.cs"
                    float csharp2cuda_temp_4 = (weights)[index];
#line 493 "StatisticsModule.cs"
                    csharp2cuda_temp_2 = __fmul_rn(__fmul_rn(csharp2cuda_temp_3, value_scale), __fmul_rn(csharp2cuda_temp_4, weight_scale));
#line 493 "StatisticsModule.cs"
                }
#line 493 "StatisticsModule.cs"
                else
#line 493 "StatisticsModule.cs"
                {
#line 493 "StatisticsModule.cs"
                    csharp2cuda_temp_2 = 0.0f;
#line 493 "StatisticsModule.cs"
                }
#line 493 "StatisticsModule.cs"
                float product = csharp2cuda_temp_2;
                float next = __fadd_rn(sum, product);
                float* csharp2cuda_temp_5 = &(correction);
#line 495 "StatisticsModule.cs"
                float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 495 "StatisticsModule.cs"
                float csharp2cuda_temp_7;
#line 495 "StatisticsModule.cs"
                if (((fabsf(sum)) >= (fabsf(product))))
#line 495 "StatisticsModule.cs"
                {
#line 495 "StatisticsModule.cs"
                    csharp2cuda_temp_7 = __fadd_rn(__fsub_rn(sum, next), product);
#line 495 "StatisticsModule.cs"
                }
#line 495 "StatisticsModule.cs"
                else
#line 495 "StatisticsModule.cs"
                {
#line 495 "StatisticsModule.cs"
                    csharp2cuda_temp_7 = __fadd_rn(__fsub_rn(product, next), sum);
#line 495 "StatisticsModule.cs"
                }
#line 495 "StatisticsModule.cs"
                (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, csharp2cuda_temp_7));
                float* csharp2cuda_temp_8 = &(sum);
#line 496 "StatisticsModule.cs"
                (*(csharp2cuda_temp_8) = next);
#line 492 "StatisticsModule.cs"
            }
#line 491 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 491 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 491 "StatisticsModule.cs"
        }
#line 491 "StatisticsModule.cs"
    }
#line 498 "StatisticsModule.cs"
    return __fdiv_rn(__fadd_rn(sum, correction), weight_sum);
#line 488 "StatisticsModule.cs"
}

#line 450 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_shape_moment_value(
    const float* values,
    int count,
    bool kurtosis,
    float* value)
#line 456 "StatisticsModule.cs"
{
    if (((count) <= (0)))
#line 457 "StatisticsModule.cs"
    {
        return false;
#line 457 "StatisticsModule.cs"
    }
#line 460 "StatisticsModule.cs"
    float scale = mathblocks_square_values_scale(values, count, 16);
    float csharp2cuda_temp_0 = mathblocks_scaled_sum(values, count, scale);
#line 461 "StatisticsModule.cs"
    float mean = __fdiv_rn(csharp2cuda_temp_0, ((float)(count)));
    float second_moment = 0.0f;
    float higher_moment = 0.0f;
    {
#line 464 "StatisticsModule.cs"
        int index = 0;
#line 464 "StatisticsModule.cs"
        while (true)
#line 464 "StatisticsModule.cs"
        {
#line 464 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 464 "StatisticsModule.cs"
                break;
            {
                float csharp2cuda_temp_2 = (values)[index];
#line 466 "StatisticsModule.cs"
                float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_2, scale), mean);
                float square = __fmul_rn(difference, difference);
                float* csharp2cuda_temp_3 = &(second_moment);
#line 468 "StatisticsModule.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 468 "StatisticsModule.cs"
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, square));
                float* csharp2cuda_temp_5 = &(higher_moment);
#line 469 "StatisticsModule.cs"
                float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 469 "StatisticsModule.cs"
                float csharp2cuda_temp_7;
#line 469 "StatisticsModule.cs"
                if (kurtosis)
#line 469 "StatisticsModule.cs"
                {
#line 469 "StatisticsModule.cs"
                    csharp2cuda_temp_7 = __fmul_rn(square, square);
#line 469 "StatisticsModule.cs"
                }
#line 469 "StatisticsModule.cs"
                else
#line 469 "StatisticsModule.cs"
                {
#line 469 "StatisticsModule.cs"
                    csharp2cuda_temp_7 = __fmul_rn(square, difference);
#line 469 "StatisticsModule.cs"
                }
#line 469 "StatisticsModule.cs"
                (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, csharp2cuda_temp_7));
#line 465 "StatisticsModule.cs"
            }
#line 464 "StatisticsModule.cs"
            int* csharp2cuda_temp_1 = &(index);
#line 464 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 464 "StatisticsModule.cs"
        }
#line 464 "StatisticsModule.cs"
    }
#line 471 "StatisticsModule.cs"
    float* csharp2cuda_temp_8 = &(second_moment);
#line 471 "StatisticsModule.cs"
    float csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
#line 471 "StatisticsModule.cs"
    (*(csharp2cuda_temp_8) = __fdiv_rn(csharp2cuda_temp_9, ((float)(count))));
    float* csharp2cuda_temp_10 = &(higher_moment);
#line 472 "StatisticsModule.cs"
    float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 472 "StatisticsModule.cs"
    (*(csharp2cuda_temp_10) = __fdiv_rn(csharp2cuda_temp_11, ((float)(count))));
    float* csharp2cuda_temp_12 = value;
#line 473 "StatisticsModule.cs"
    float csharp2cuda_temp_13;
#line 473 "StatisticsModule.cs"
    if (kurtosis)
#line 473 "StatisticsModule.cs"
    {
        float csharp2cuda_temp_14 = __fdiv_rn(higher_moment, __fmul_rn(second_moment, second_moment));
#line 473 "StatisticsModule.cs"
        csharp2cuda_temp_13 = __fsub_rn(csharp2cuda_temp_14, 3.0f);
#line 473 "StatisticsModule.cs"
    }
#line 473 "StatisticsModule.cs"
    else
#line 473 "StatisticsModule.cs"
    {
#line 473 "StatisticsModule.cs"
        csharp2cuda_temp_13 = __fdiv_rn(higher_moment, mathblocks_power(second_moment, 1.5f));
#line 473 "StatisticsModule.cs"
    }
#line 473 "StatisticsModule.cs"
    (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
#line 476 "StatisticsModule.cs"
    float csharp2cuda_temp_15 = *(value);
#line 476 "StatisticsModule.cs"
    return isfinite(csharp2cuda_temp_15);
#line 456 "StatisticsModule.cs"
}

#line 176 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sort_copy(
    const float* values,
    int count,
    float* result,
    bool descending)
#line 182 "StatisticsModule.cs"
{
    mathblocks_stable_sort_into(values, count, result, csharp2cuda_pointer_add(result, count), descending);
#line 182 "StatisticsModule.cs"
}

#line 301 "StatisticsModule.cs"
__device__ float* mathblocks_statistics_sort_counting_inversions(
    float* values,
    float* buffer,
    int count,
    int stride,
    long long* inversions)
#line 308 "StatisticsModule.cs"
{
    long long count_inversions = ((long long)(0));
    const int run_width = 8;
    {
#line 311 "StatisticsModule.cs"
        int chunk_start = 0;
#line 311 "StatisticsModule.cs"
        while (true)
#line 311 "StatisticsModule.cs"
        {
#line 311 "StatisticsModule.cs"
            if (!(((chunk_start) < (count))))
#line 311 "StatisticsModule.cs"
                break;
            {
                int csharp2cuda_temp_2;
#line 313 "StatisticsModule.cs"
                if (((csharp2cuda_i32_sub(count, chunk_start)) < (run_width)))
#line 313 "StatisticsModule.cs"
                {
#line 313 "StatisticsModule.cs"
                    csharp2cuda_temp_2 = count;
#line 313 "StatisticsModule.cs"
                }
#line 313 "StatisticsModule.cs"
                else
#line 313 "StatisticsModule.cs"
                {
#line 313 "StatisticsModule.cs"
                    csharp2cuda_temp_2 = csharp2cuda_i32_add(chunk_start, run_width);
#line 313 "StatisticsModule.cs"
                }
#line 313 "StatisticsModule.cs"
                int chunk_end = csharp2cuda_temp_2;
                {
#line 314 "StatisticsModule.cs"
                    int index = csharp2cuda_i32_add(chunk_start, 1);
#line 314 "StatisticsModule.cs"
                    while (true)
#line 314 "StatisticsModule.cs"
                    {
#line 314 "StatisticsModule.cs"
                        if (!(((index) < (chunk_end))))
#line 314 "StatisticsModule.cs"
                            break;
                        {
                            float current = (values)[csharp2cuda_i32_mul(index, stride)];
                            int position = index;
                            while (true)
#line 318 "StatisticsModule.cs"
                            {
#line 318 "StatisticsModule.cs"
                                bool csharp2cuda_temp_4;
#line 318 "StatisticsModule.cs"
                                if (((position) > (chunk_start)))
#line 318 "StatisticsModule.cs"
                                {
#line 318 "StatisticsModule.cs"
                                    float csharp2cuda_temp_5 = (values)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
#line 318 "StatisticsModule.cs"
                                    csharp2cuda_temp_4 = ((current) < (csharp2cuda_temp_5));
#line 318 "StatisticsModule.cs"
                                }
#line 318 "StatisticsModule.cs"
                                else
#line 318 "StatisticsModule.cs"
                                {
#line 318 "StatisticsModule.cs"
                                    csharp2cuda_temp_4 = false;
#line 318 "StatisticsModule.cs"
                                }
#line 318 "StatisticsModule.cs"
                                if (!(csharp2cuda_temp_4))
#line 318 "StatisticsModule.cs"
                                    break;
                                {
                                    float* csharp2cuda_temp_6 = &((values)[csharp2cuda_i32_mul(position, stride)]);
#line 320 "StatisticsModule.cs"
                                    float csharp2cuda_temp_7 = (values)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
#line 320 "StatisticsModule.cs"
                                    (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
                                    int* csharp2cuda_temp_8 = &(position);
#line 321 "StatisticsModule.cs"
                                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_8));
#line 319 "StatisticsModule.cs"
                                }
#line 318 "StatisticsModule.cs"
                            }
#line 323 "StatisticsModule.cs"
                            float* csharp2cuda_temp_9 = &((values)[csharp2cuda_i32_mul(position, stride)]);
#line 323 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_9) = current);
                            long long* csharp2cuda_temp_10 = &(count_inversions);
#line 324 "StatisticsModule.cs"
                            long long csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 324 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_10) = csharp2cuda_i64_add(csharp2cuda_temp_11, ((long long)(csharp2cuda_i32_sub(index, position)))));
#line 315 "StatisticsModule.cs"
                        }
#line 314 "StatisticsModule.cs"
                        int* csharp2cuda_temp_3 = &(index);
#line 314 "StatisticsModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
#line 314 "StatisticsModule.cs"
                    }
#line 314 "StatisticsModule.cs"
                }
#line 312 "StatisticsModule.cs"
            }
#line 311 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(chunk_start);
#line 311 "StatisticsModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 311 "StatisticsModule.cs"
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, run_width));
#line 311 "StatisticsModule.cs"
        }
#line 311 "StatisticsModule.cs"
    }
#line 327 "StatisticsModule.cs"
    if (((count) <= (run_width)))
    {
        long long* csharp2cuda_temp_12 = inversions;
#line 329 "StatisticsModule.cs"
        (*(csharp2cuda_temp_12) = count_inversions);
        return values;
#line 328 "StatisticsModule.cs"
    }
#line 332 "StatisticsModule.cs"
    float* source = values;
    float* target = buffer;
    {
#line 334 "StatisticsModule.cs"
        int width = run_width;
#line 334 "StatisticsModule.cs"
        while (true)
#line 334 "StatisticsModule.cs"
        {
            {
                int start = 0;
                while (true)
#line 337 "StatisticsModule.cs"
                {
#line 337 "StatisticsModule.cs"
                    if (!(((start) < (count))))
#line 337 "StatisticsModule.cs"
                        break;
                    {
                        int remaining = csharp2cuda_i32_sub(count, start);
                        int csharp2cuda_temp_15;
#line 340 "StatisticsModule.cs"
                        if (((width) < (remaining)))
#line 340 "StatisticsModule.cs"
                        {
#line 340 "StatisticsModule.cs"
                            csharp2cuda_temp_15 = csharp2cuda_i32_add(start, width);
#line 340 "StatisticsModule.cs"
                        }
#line 340 "StatisticsModule.cs"
                        else
#line 340 "StatisticsModule.cs"
                        {
#line 340 "StatisticsModule.cs"
                            csharp2cuda_temp_15 = count;
#line 340 "StatisticsModule.cs"
                        }
#line 340 "StatisticsModule.cs"
                        int middle = csharp2cuda_temp_15;
                        int csharp2cuda_temp_16;
#line 341 "StatisticsModule.cs"
                        if (((width) > (csharp2cuda_i32_sub(2147483647, width))))
#line 341 "StatisticsModule.cs"
                        {
#line 341 "StatisticsModule.cs"
                            csharp2cuda_temp_16 = 2147483647;
#line 341 "StatisticsModule.cs"
                        }
#line 341 "StatisticsModule.cs"
                        else
#line 341 "StatisticsModule.cs"
                        {
#line 341 "StatisticsModule.cs"
                            csharp2cuda_temp_16 = csharp2cuda_i32_add(width, width);
#line 341 "StatisticsModule.cs"
                        }
#line 341 "StatisticsModule.cs"
                        int pair_width = csharp2cuda_temp_16;
                        int csharp2cuda_temp_17;
#line 342 "StatisticsModule.cs"
                        if (((pair_width) < (remaining)))
#line 342 "StatisticsModule.cs"
                        {
#line 342 "StatisticsModule.cs"
                            csharp2cuda_temp_17 = csharp2cuda_i32_add(start, pair_width);
#line 342 "StatisticsModule.cs"
                        }
#line 342 "StatisticsModule.cs"
                        else
#line 342 "StatisticsModule.cs"
                        {
#line 342 "StatisticsModule.cs"
                            csharp2cuda_temp_17 = count;
#line 342 "StatisticsModule.cs"
                        }
#line 342 "StatisticsModule.cs"
                        int end = csharp2cuda_temp_17;
                        int left = start;
                        int right = middle;
                        int position = start;
                        while (true)
#line 346 "StatisticsModule.cs"
                        {
#line 346 "StatisticsModule.cs"
                            bool csharp2cuda_temp_18;
#line 346 "StatisticsModule.cs"
                            if (((left) < (middle)))
#line 346 "StatisticsModule.cs"
                            {
#line 346 "StatisticsModule.cs"
                                csharp2cuda_temp_18 = ((right) < (end));
#line 346 "StatisticsModule.cs"
                            }
#line 346 "StatisticsModule.cs"
                            else
#line 346 "StatisticsModule.cs"
                            {
#line 346 "StatisticsModule.cs"
                                csharp2cuda_temp_18 = false;
#line 346 "StatisticsModule.cs"
                            }
#line 346 "StatisticsModule.cs"
                            if (!(csharp2cuda_temp_18))
#line 346 "StatisticsModule.cs"
                                break;
                            {
                                float left_val = (source)[csharp2cuda_i32_mul(left, stride)];
                                float right_val = (source)[csharp2cuda_i32_mul(right, stride)];
                                if (((right_val) < (left_val)))
                                {
                                    long long* csharp2cuda_temp_19 = &(count_inversions);
#line 352 "StatisticsModule.cs"
                                    long long csharp2cuda_temp_20 = *(csharp2cuda_temp_19);
#line 352 "StatisticsModule.cs"
                                    (*(csharp2cuda_temp_19) = csharp2cuda_i64_add(csharp2cuda_temp_20, ((long long)(csharp2cuda_i32_sub(middle, left)))));
                                    int* csharp2cuda_temp_21 = &(position);
#line 353 "StatisticsModule.cs"
                                    int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 353 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_23 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_22, stride)]);
#line 353 "StatisticsModule.cs"
                                    (*(csharp2cuda_temp_23) = right_val);
                                    int* csharp2cuda_temp_24 = &(right);
#line 354 "StatisticsModule.cs"
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
#line 351 "StatisticsModule.cs"
                                }
#line 350 "StatisticsModule.cs"
                                else
#line 357 "StatisticsModule.cs"
                                {
                                    int* csharp2cuda_temp_25 = &(position);
#line 358 "StatisticsModule.cs"
                                    int csharp2cuda_temp_26 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_25));
#line 358 "StatisticsModule.cs"
                                    float* csharp2cuda_temp_27 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_26, stride)]);
#line 358 "StatisticsModule.cs"
                                    (*(csharp2cuda_temp_27) = left_val);
                                    int* csharp2cuda_temp_28 = &(left);
#line 359 "StatisticsModule.cs"
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
#line 357 "StatisticsModule.cs"
                                }
#line 347 "StatisticsModule.cs"
                            }
#line 346 "StatisticsModule.cs"
                        }
#line 362 "StatisticsModule.cs"
                        while (true)
#line 362 "StatisticsModule.cs"
                        {
#line 362 "StatisticsModule.cs"
                            if (!(((left) < (middle))))
#line 362 "StatisticsModule.cs"
                                break;
                            int* csharp2cuda_temp_29 = &(position);
#line 363 "StatisticsModule.cs"
                            int csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
#line 363 "StatisticsModule.cs"
                            float* csharp2cuda_temp_31 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_30, stride)]);
#line 363 "StatisticsModule.cs"
                            int* csharp2cuda_temp_32 = &(left);
#line 363 "StatisticsModule.cs"
                            int csharp2cuda_temp_33 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_32));
#line 363 "StatisticsModule.cs"
                            float csharp2cuda_temp_34 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_33, stride)];
#line 363 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_31) = csharp2cuda_temp_34);
#line 362 "StatisticsModule.cs"
                        }
#line 364 "StatisticsModule.cs"
                        while (true)
#line 364 "StatisticsModule.cs"
                        {
#line 364 "StatisticsModule.cs"
                            if (!(((right) < (end))))
#line 364 "StatisticsModule.cs"
                                break;
                            int* csharp2cuda_temp_35 = &(position);
#line 365 "StatisticsModule.cs"
                            int csharp2cuda_temp_36 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
#line 365 "StatisticsModule.cs"
                            float* csharp2cuda_temp_37 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_36, stride)]);
#line 365 "StatisticsModule.cs"
                            int* csharp2cuda_temp_38 = &(right);
#line 365 "StatisticsModule.cs"
                            int csharp2cuda_temp_39 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
#line 365 "StatisticsModule.cs"
                            float csharp2cuda_temp_40 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_39, stride)];
#line 365 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_37) = csharp2cuda_temp_40);
#line 364 "StatisticsModule.cs"
                        }
#line 366 "StatisticsModule.cs"
                        int* csharp2cuda_temp_41 = &(start);
#line 366 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_41) = end);
#line 338 "StatisticsModule.cs"
                    }
#line 337 "StatisticsModule.cs"
                }
#line 368 "StatisticsModule.cs"
                float* sorted = target;
                float** csharp2cuda_temp_42 = &(target);
#line 369 "StatisticsModule.cs"
                (*(csharp2cuda_temp_42) = source);
                float** csharp2cuda_temp_43 = &(source);
#line 370 "StatisticsModule.cs"
                (*(csharp2cuda_temp_43) = sorted);
                if (((width) >= (csharp2cuda_i32_sub(count, width))))
#line 371 "StatisticsModule.cs"
                {
                    break;
#line 371 "StatisticsModule.cs"
                }
#line 335 "StatisticsModule.cs"
            }
#line 334 "StatisticsModule.cs"
            int* csharp2cuda_temp_13 = &(width);
#line 334 "StatisticsModule.cs"
            int csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
#line 334 "StatisticsModule.cs"
            (*(csharp2cuda_temp_13) = csharp2cuda_i32_add(csharp2cuda_temp_14, width));
#line 334 "StatisticsModule.cs"
        }
#line 334 "StatisticsModule.cs"
    }
#line 374 "StatisticsModule.cs"
    long long* csharp2cuda_temp_44 = inversions;
#line 374 "StatisticsModule.cs"
    (*(csharp2cuda_temp_44) = count_inversions);
    return source;
#line 308 "StatisticsModule.cs"
}

#line 186 "StatisticsModule.cs"
__device__ float mathblocks_statistics_sorted_quantile(
    const float* sorted,
    int count,
    float probability)
#line 191 "StatisticsModule.cs"
{
    if (((count) == (1)))
#line 192 "StatisticsModule.cs"
    {
        return (sorted)[0];
#line 192 "StatisticsModule.cs"
    }
#line 194 "StatisticsModule.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(count, 1))));
    int lower = csharp2cuda_f64_to_i32(floorf(position));
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
    float weight = __fsub_rn(position, ((float)(lower)));
    float csharp2cuda_temp_0 = (sorted)[lower];
#line 198 "StatisticsModule.cs"
    float csharp2cuda_temp_1 = (sorted)[upper];
#line 198 "StatisticsModule.cs"
    return __fadd_rn(__fmul_rn(csharp2cuda_temp_0, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_1, weight));
#line 191 "StatisticsModule.cs"
}

#line 211 "StatisticsModule.cs"
__device__ void mathblocks_statistics_sorted_ranks(
    const float* values,
    int count,
    float* ranks,
    int* order,
    int* buffer)
#line 218 "StatisticsModule.cs"
{
    int* sorted = mathblocks_stable_pair_index_sort(values, values, count, order, buffer, 1);
    int start = 0;
    while (true)
#line 221 "StatisticsModule.cs"
    {
#line 221 "StatisticsModule.cs"
        if (!(((start) < (count))))
#line 221 "StatisticsModule.cs"
            break;
        {
            int end = csharp2cuda_i32_add(start, 1);
            while (true)
#line 224 "StatisticsModule.cs"
            {
#line 224 "StatisticsModule.cs"
                bool csharp2cuda_temp_0;
#line 224 "StatisticsModule.cs"
                if (((end) < (count)))
#line 224 "StatisticsModule.cs"
                {
#line 224 "StatisticsModule.cs"
                    int csharp2cuda_temp_1 = (sorted)[end];
#line 224 "StatisticsModule.cs"
                    float csharp2cuda_temp_2 = (values)[csharp2cuda_temp_1];
#line 224 "StatisticsModule.cs"
                    int csharp2cuda_temp_3 = (sorted)[start];
#line 224 "StatisticsModule.cs"
                    float csharp2cuda_temp_4 = (values)[csharp2cuda_temp_3];
#line 224 "StatisticsModule.cs"
                    csharp2cuda_temp_0 = ((csharp2cuda_temp_2) == (csharp2cuda_temp_4));
#line 224 "StatisticsModule.cs"
                }
#line 224 "StatisticsModule.cs"
                else
#line 224 "StatisticsModule.cs"
                {
#line 224 "StatisticsModule.cs"
                    csharp2cuda_temp_0 = false;
#line 224 "StatisticsModule.cs"
                }
#line 224 "StatisticsModule.cs"
                if (!(csharp2cuda_temp_0))
#line 224 "StatisticsModule.cs"
                    break;
                int* csharp2cuda_temp_5 = &(end);
#line 225 "StatisticsModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_5));
#line 224 "StatisticsModule.cs"
            }
#line 226 "StatisticsModule.cs"
            float rank = __fdiv_rn(__fadd_rn(__fadd_rn(((float)(start)), 1.0f), ((float)(end))), 2.0f);
            {
#line 227 "StatisticsModule.cs"
                int index = start;
#line 227 "StatisticsModule.cs"
                while (true)
#line 227 "StatisticsModule.cs"
                {
#line 227 "StatisticsModule.cs"
                    if (!(((index) < (end))))
#line 227 "StatisticsModule.cs"
                        break;
                    int csharp2cuda_temp_7 = (sorted)[index];
#line 228 "StatisticsModule.cs"
                    float* csharp2cuda_temp_8 = &((ranks)[csharp2cuda_temp_7]);
#line 228 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_8) = rank);
#line 227 "StatisticsModule.cs"
                    int* csharp2cuda_temp_6 = &(index);
#line 227 "StatisticsModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
#line 227 "StatisticsModule.cs"
                }
#line 227 "StatisticsModule.cs"
            }
#line 229 "StatisticsModule.cs"
            int* csharp2cuda_temp_9 = &(start);
#line 229 "StatisticsModule.cs"
            (*(csharp2cuda_temp_9) = end);
#line 222 "StatisticsModule.cs"
        }
#line 221 "StatisticsModule.cs"
    }
#line 218 "StatisticsModule.cs"
}

#line 102 "StatisticsModule.cs"
__device__ float mathblocks_statistics_standard_deviation(
    const float* values,
    int count,
    bool sample)
#line 107 "StatisticsModule.cs"
{
    float scale = mathblocks_square_values_scale(values, count, 16);
    float variance = mathblocks_statistics_scaled_variance(values, count, scale);
    if (sample)
#line 110 "StatisticsModule.cs"
    {
        float* csharp2cuda_temp_0 = &(variance);
#line 111 "StatisticsModule.cs"
        float csharp2cuda_temp_1 = __fdiv_rn(__fmul_rn(variance, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
#line 111 "StatisticsModule.cs"
        (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
#line 110 "StatisticsModule.cs"
    }
#line 112 "StatisticsModule.cs"
    return __fdiv_rn(mathblocks_square_root(variance), scale);
#line 107 "StatisticsModule.cs"
}

#line 88 "StatisticsModule.cs"
__device__ float mathblocks_statistics_variance(
    const float* values,
    int count,
    bool sample)
#line 93 "StatisticsModule.cs"
{
    float scale = mathblocks_square_values_scale(values, count, 16);
    float variance = mathblocks_statistics_scaled_variance(values, count, scale);
    if (sample)
#line 96 "StatisticsModule.cs"
    {
        float* csharp2cuda_temp_0 = &(variance);
#line 97 "StatisticsModule.cs"
        float csharp2cuda_temp_1 = __fdiv_rn(__fmul_rn(variance, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
#line 97 "StatisticsModule.cs"
        (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
#line 96 "StatisticsModule.cs"
    }
#line 98 "StatisticsModule.cs"
    float csharp2cuda_temp_2 = __fdiv_rn(variance, scale);
#line 98 "StatisticsModule.cs"
    return __fdiv_rn(csharp2cuda_temp_2, scale);
#line 93 "StatisticsModule.cs"
}

#line 501 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const float* values,
    const float* weights,
    int count,
    int weight_count,
    bool variance,
    float* value)
#line 509 "StatisticsModule.cs"
{
#line 511 "StatisticsModule.cs"
    float largest = 0.0f;
    {
#line 512 "StatisticsModule.cs"
        int index = 0;
#line 512 "StatisticsModule.cs"
        while (true)
#line 512 "StatisticsModule.cs"
        {
#line 512 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 512 "StatisticsModule.cs"
                break;
            {
                float csharp2cuda_temp_1 = (values)[index];
#line 514 "StatisticsModule.cs"
                float magnitude = fabsf(csharp2cuda_temp_1);
                float* csharp2cuda_temp_2 = &(largest);
#line 515 "StatisticsModule.cs"
                float csharp2cuda_temp_3 = (weights)[index];
#line 515 "StatisticsModule.cs"
                bool csharp2cuda_temp_4;
#line 515 "StatisticsModule.cs"
                if (((csharp2cuda_temp_3) != (0.0f)))
#line 515 "StatisticsModule.cs"
                {
#line 515 "StatisticsModule.cs"
                    csharp2cuda_temp_4 = ((magnitude) > (largest));
#line 515 "StatisticsModule.cs"
                }
#line 515 "StatisticsModule.cs"
                else
#line 515 "StatisticsModule.cs"
                {
#line 515 "StatisticsModule.cs"
                    csharp2cuda_temp_4 = false;
#line 515 "StatisticsModule.cs"
                }
#line 515 "StatisticsModule.cs"
                float csharp2cuda_temp_5;
#line 515 "StatisticsModule.cs"
                if (csharp2cuda_temp_4)
#line 515 "StatisticsModule.cs"
                {
#line 515 "StatisticsModule.cs"
                    csharp2cuda_temp_5 = magnitude;
#line 515 "StatisticsModule.cs"
                }
#line 515 "StatisticsModule.cs"
                else
#line 515 "StatisticsModule.cs"
                {
#line 515 "StatisticsModule.cs"
                    csharp2cuda_temp_5 = largest;
#line 515 "StatisticsModule.cs"
                }
#line 515 "StatisticsModule.cs"
                (*(csharp2cuda_temp_2) = csharp2cuda_temp_5);
#line 513 "StatisticsModule.cs"
            }
#line 512 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 512 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 512 "StatisticsModule.cs"
        }
#line 512 "StatisticsModule.cs"
    }
#line 517 "StatisticsModule.cs"
    float value_scale = mathblocks_square_scale(largest, 31);
    float weight_scale = mathblocks_square_values_scale(weights, weight_count, 31);
    float weight_sum = mathblocks_scaled_sum(weights, weight_count, weight_scale);
    float mean = mathblocks_statistics_scaled_weighted_mean(values, weights, count, value_scale, weight_scale, weight_sum);
    if ((!(variance)))
    {
        float* csharp2cuda_temp_6 = value;
#line 523 "StatisticsModule.cs"
        float csharp2cuda_temp_7 = __fdiv_rn(mean, value_scale);
#line 523 "StatisticsModule.cs"
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 522 "StatisticsModule.cs"
    }
#line 521 "StatisticsModule.cs"
    else
#line 526 "StatisticsModule.cs"
    {
        float numerator = 0.0f;
        {
#line 528 "StatisticsModule.cs"
            int index = 0;
#line 528 "StatisticsModule.cs"
            while (true)
#line 528 "StatisticsModule.cs"
            {
#line 528 "StatisticsModule.cs"
                if (!(((index) < (count))))
#line 528 "StatisticsModule.cs"
                    break;
                {
                    float csharp2cuda_temp_9 = (values)[index];
#line 530 "StatisticsModule.cs"
                    float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_9, value_scale), mean);
                    float* csharp2cuda_temp_10 = &(numerator);
#line 531 "StatisticsModule.cs"
                    float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 531 "StatisticsModule.cs"
                    float csharp2cuda_temp_12 = (weights)[index];
#line 531 "StatisticsModule.cs"
                    float csharp2cuda_temp_13;
#line 531 "StatisticsModule.cs"
                    if (((csharp2cuda_temp_12) != (0.0f)))
#line 531 "StatisticsModule.cs"
                    {
#line 531 "StatisticsModule.cs"
                        float csharp2cuda_temp_14 = (weights)[index];
#line 531 "StatisticsModule.cs"
                        csharp2cuda_temp_13 = __fmul_rn(__fmul_rn(__fmul_rn(csharp2cuda_temp_14, weight_scale), difference), difference);
#line 531 "StatisticsModule.cs"
                    }
#line 531 "StatisticsModule.cs"
                    else
#line 531 "StatisticsModule.cs"
                    {
#line 531 "StatisticsModule.cs"
                        csharp2cuda_temp_13 = 0.0f;
#line 531 "StatisticsModule.cs"
                    }
#line 531 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_10) = __fadd_rn(csharp2cuda_temp_11, csharp2cuda_temp_13));
#line 529 "StatisticsModule.cs"
                }
#line 528 "StatisticsModule.cs"
                int* csharp2cuda_temp_8 = &(index);
#line 528 "StatisticsModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_8));
#line 528 "StatisticsModule.cs"
            }
#line 528 "StatisticsModule.cs"
        }
#line 533 "StatisticsModule.cs"
        float* csharp2cuda_temp_15 = value;
#line 533 "StatisticsModule.cs"
        float csharp2cuda_temp_16 = __fdiv_rn(numerator, weight_sum);
#line 533 "StatisticsModule.cs"
        float csharp2cuda_temp_17 = __fdiv_rn(csharp2cuda_temp_16, value_scale);
#line 533 "StatisticsModule.cs"
        float csharp2cuda_temp_18 = __fdiv_rn(csharp2cuda_temp_17, value_scale);
#line 533 "StatisticsModule.cs"
        (*(csharp2cuda_temp_15) = csharp2cuda_temp_18);
#line 526 "StatisticsModule.cs"
    }
#line 535 "StatisticsModule.cs"
    float csharp2cuda_temp_19 = *(value);
#line 535 "StatisticsModule.cs"
    return isfinite(csharp2cuda_temp_19);
#line 509 "StatisticsModule.cs"
}

#line 545 "StatisticsModule.cs"
__device__ int mathblocks_window_pair_series(
    const float* values,
    int count,
    float* kept,
    int capacity)
#line 551 "StatisticsModule.cs"
{
    if (((capacity) >= (2)))
    {
        float sum = mathblocks_compensated_sum(values, count);
        float mean = __fdiv_rn(sum, ((float)(count)));
        float squares = 0.0f;
        {
#line 557 "StatisticsModule.cs"
            int index = 0;
#line 557 "StatisticsModule.cs"
            while (true)
#line 557 "StatisticsModule.cs"
            {
#line 557 "StatisticsModule.cs"
                if (!(((index) < (count))))
#line 557 "StatisticsModule.cs"
                    break;
                {
                    float csharp2cuda_temp_1 = (values)[index];
#line 559 "StatisticsModule.cs"
                    float deviation = __fsub_rn(csharp2cuda_temp_1, mean);
                    float* csharp2cuda_temp_2 = &(squares);
#line 560 "StatisticsModule.cs"
                    float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 560 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, __fmul_rn(deviation, deviation)));
#line 558 "StatisticsModule.cs"
                }
#line 557 "StatisticsModule.cs"
                int* csharp2cuda_temp_0 = &(index);
#line 557 "StatisticsModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 557 "StatisticsModule.cs"
            }
#line 557 "StatisticsModule.cs"
        }
#line 562 "StatisticsModule.cs"
        float* csharp2cuda_temp_4 = &((kept)[0]);
#line 562 "StatisticsModule.cs"
        (*(csharp2cuda_temp_4) = sum);
        float* csharp2cuda_temp_5 = &((kept)[1]);
#line 563 "StatisticsModule.cs"
        float csharp2cuda_temp_6 = __fdiv_rn(squares, ((float)(count)));
#line 563 "StatisticsModule.cs"
        (*(csharp2cuda_temp_5) = csharp2cuda_temp_6);
#line 553 "StatisticsModule.cs"
    }
#line 565 "StatisticsModule.cs"
    return 2;
#line 551 "StatisticsModule.cs"
}

#line 587 "StatisticsModule.cs"
__device__ void mathblocks_window_pair_values(
    const float* a,
    const float* b,
    int count,
    const float* a_kept,
    const float* b_kept,
    int capacity,
    float* values)
#line 596 "StatisticsModule.cs"
{
    bool csharp2cuda_temp_0;
#line 597 "StatisticsModule.cs"
    if (!(((capacity) < (2))))
#line 597 "StatisticsModule.cs"
    {
#line 597 "StatisticsModule.cs"
        csharp2cuda_temp_0 = ((count) < (1));
#line 597 "StatisticsModule.cs"
    }
#line 597 "StatisticsModule.cs"
    else
#line 597 "StatisticsModule.cs"
    {
#line 597 "StatisticsModule.cs"
        csharp2cuda_temp_0 = true;
#line 597 "StatisticsModule.cs"
    }
#line 597 "StatisticsModule.cs"
    if (csharp2cuda_temp_0)
    {
        {
#line 599 "StatisticsModule.cs"
            int index = 0;
#line 599 "StatisticsModule.cs"
            while (true)
#line 599 "StatisticsModule.cs"
            {
#line 599 "StatisticsModule.cs"
                if (!(((index) < (12))))
#line 599 "StatisticsModule.cs"
                    break;
                float* csharp2cuda_temp_2 = &((values)[index]);
#line 600 "StatisticsModule.cs"
                (*(csharp2cuda_temp_2) = mathblocks_quiet_nan());
#line 599 "StatisticsModule.cs"
                int* csharp2cuda_temp_1 = &(index);
#line 599 "StatisticsModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 599 "StatisticsModule.cs"
            }
#line 599 "StatisticsModule.cs"
        }
#line 601 "StatisticsModule.cs"
        return;
#line 598 "StatisticsModule.cs"
    }
#line 603 "StatisticsModule.cs"
    float a_sum = (a_kept)[0];
    float a_variance = (a_kept)[1];
    float b_sum = (b_kept)[0];
    float b_variance = (b_kept)[1];
    float a_mean = __fdiv_rn(a_sum, ((float)(count)));
    float b_mean = __fdiv_rn(b_sum, ((float)(count)));
#line 610 "StatisticsModule.cs"
    float centred = 0.0f;
    float sum = 0.0f;
    float correction = 0.0f;
    {
#line 613 "StatisticsModule.cs"
        int index = 0;
#line 613 "StatisticsModule.cs"
        while (true)
#line 613 "StatisticsModule.cs"
        {
#line 613 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 613 "StatisticsModule.cs"
                break;
            {
                float* csharp2cuda_temp_4 = &(centred);
#line 615 "StatisticsModule.cs"
                float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 615 "StatisticsModule.cs"
                float csharp2cuda_temp_6 = (a)[index];
#line 615 "StatisticsModule.cs"
                float csharp2cuda_temp_7 = (b)[index];
#line 615 "StatisticsModule.cs"
                (*(csharp2cuda_temp_4) = __fadd_rn(csharp2cuda_temp_5, __fmul_rn(__fsub_rn(csharp2cuda_temp_6, a_mean), __fsub_rn(csharp2cuda_temp_7, b_mean))));
                float csharp2cuda_temp_8 = (a)[index];
#line 616 "StatisticsModule.cs"
                float csharp2cuda_temp_9 = (b)[index];
#line 616 "StatisticsModule.cs"
                float product = __fmul_rn(csharp2cuda_temp_8, csharp2cuda_temp_9);
                float next = __fadd_rn(sum, product);
                float* csharp2cuda_temp_10 = &(correction);
#line 618 "StatisticsModule.cs"
                float csharp2cuda_temp_11 = *(csharp2cuda_temp_10);
#line 618 "StatisticsModule.cs"
                float csharp2cuda_temp_12;
#line 618 "StatisticsModule.cs"
                if (((fabsf(sum)) >= (fabsf(product))))
#line 618 "StatisticsModule.cs"
                {
#line 618 "StatisticsModule.cs"
                    csharp2cuda_temp_12 = __fadd_rn(__fsub_rn(sum, next), product);
#line 618 "StatisticsModule.cs"
                }
#line 618 "StatisticsModule.cs"
                else
#line 618 "StatisticsModule.cs"
                {
#line 618 "StatisticsModule.cs"
                    csharp2cuda_temp_12 = __fadd_rn(__fsub_rn(product, next), sum);
#line 618 "StatisticsModule.cs"
                }
#line 618 "StatisticsModule.cs"
                (*(csharp2cuda_temp_10) = __fadd_rn(csharp2cuda_temp_11, csharp2cuda_temp_12));
#line 621 "StatisticsModule.cs"
                float* csharp2cuda_temp_13 = &(sum);
#line 621 "StatisticsModule.cs"
                (*(csharp2cuda_temp_13) = next);
#line 614 "StatisticsModule.cs"
            }
#line 613 "StatisticsModule.cs"
            int* csharp2cuda_temp_3 = &(index);
#line 613 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
#line 613 "StatisticsModule.cs"
        }
#line 613 "StatisticsModule.cs"
    }
#line 623 "StatisticsModule.cs"
    float covariance = __fdiv_rn(centred, ((float)(count)));
    float product_sum = __fadd_rn(sum, correction);
    float a_weighted_mean = __fdiv_rn(product_sum, b_sum);
    float b_weighted_mean = __fdiv_rn(product_sum, a_sum);
#line 628 "StatisticsModule.cs"
    float a_numerator = 0.0f;
    float b_numerator = 0.0f;
    {
#line 630 "StatisticsModule.cs"
        int index = 0;
#line 630 "StatisticsModule.cs"
        while (true)
#line 630 "StatisticsModule.cs"
        {
#line 630 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 630 "StatisticsModule.cs"
                break;
            {
                float csharp2cuda_temp_15 = (a)[index];
#line 632 "StatisticsModule.cs"
                float a_difference = __fsub_rn(csharp2cuda_temp_15, a_weighted_mean);
                float csharp2cuda_temp_16 = (b)[index];
#line 633 "StatisticsModule.cs"
                float b_difference = __fsub_rn(csharp2cuda_temp_16, b_weighted_mean);
                float* csharp2cuda_temp_17 = &(a_numerator);
#line 634 "StatisticsModule.cs"
                float csharp2cuda_temp_18 = *(csharp2cuda_temp_17);
#line 634 "StatisticsModule.cs"
                float csharp2cuda_temp_19 = (b)[index];
#line 634 "StatisticsModule.cs"
                (*(csharp2cuda_temp_17) = __fadd_rn(csharp2cuda_temp_18, __fmul_rn(__fmul_rn(csharp2cuda_temp_19, a_difference), a_difference)));
                float* csharp2cuda_temp_20 = &(b_numerator);
#line 635 "StatisticsModule.cs"
                float csharp2cuda_temp_21 = *(csharp2cuda_temp_20);
#line 635 "StatisticsModule.cs"
                float csharp2cuda_temp_22 = (a)[index];
#line 635 "StatisticsModule.cs"
                (*(csharp2cuda_temp_20) = __fadd_rn(csharp2cuda_temp_21, __fmul_rn(__fmul_rn(csharp2cuda_temp_22, b_difference), b_difference)));
#line 631 "StatisticsModule.cs"
            }
#line 630 "StatisticsModule.cs"
            int* csharp2cuda_temp_14 = &(index);
#line 630 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
#line 630 "StatisticsModule.cs"
        }
#line 630 "StatisticsModule.cs"
    }
#line 638 "StatisticsModule.cs"
    float deviations = __fmul_rn(mathblocks_square_root(a_variance), mathblocks_square_root(b_variance));
    float csharp2cuda_temp_23;
#line 639 "StatisticsModule.cs"
    if (isfinite(deviations))
#line 639 "StatisticsModule.cs"
    {
#line 639 "StatisticsModule.cs"
        csharp2cuda_temp_23 = __fdiv_rn(covariance, deviations);
#line 639 "StatisticsModule.cs"
    }
#line 639 "StatisticsModule.cs"
    else
#line 639 "StatisticsModule.cs"
    {
#line 639 "StatisticsModule.cs"
        csharp2cuda_temp_23 = mathblocks_quiet_nan();
#line 639 "StatisticsModule.cs"
    }
#line 639 "StatisticsModule.cs"
    float correlation = csharp2cuda_temp_23;
    float csharp2cuda_temp_24;
#line 640 "StatisticsModule.cs"
    if (isfinite(a_variance))
#line 640 "StatisticsModule.cs"
    {
#line 640 "StatisticsModule.cs"
        csharp2cuda_temp_24 = __fdiv_rn(covariance, a_variance);
#line 640 "StatisticsModule.cs"
    }
#line 640 "StatisticsModule.cs"
    else
#line 640 "StatisticsModule.cs"
    {
#line 640 "StatisticsModule.cs"
        csharp2cuda_temp_24 = mathblocks_quiet_nan();
#line 640 "StatisticsModule.cs"
    }
#line 640 "StatisticsModule.cs"
    float a_slope = csharp2cuda_temp_24;
    float csharp2cuda_temp_25;
#line 641 "StatisticsModule.cs"
    if (isfinite(b_variance))
#line 641 "StatisticsModule.cs"
    {
#line 641 "StatisticsModule.cs"
        csharp2cuda_temp_25 = __fdiv_rn(covariance, b_variance);
#line 641 "StatisticsModule.cs"
    }
#line 641 "StatisticsModule.cs"
    else
#line 641 "StatisticsModule.cs"
    {
#line 641 "StatisticsModule.cs"
        csharp2cuda_temp_25 = mathblocks_quiet_nan();
#line 641 "StatisticsModule.cs"
    }
#line 641 "StatisticsModule.cs"
    float b_slope = csharp2cuda_temp_25;
    float* csharp2cuda_temp_26 = &((values)[0]);
#line 642 "StatisticsModule.cs"
    (*(csharp2cuda_temp_26) = correlation);
    float* csharp2cuda_temp_27 = &((values)[1]);
#line 643 "StatisticsModule.cs"
    (*(csharp2cuda_temp_27) = __fmul_rn(correlation, correlation));
    float* csharp2cuda_temp_28 = &((values)[2]);
#line 644 "StatisticsModule.cs"
    (*(csharp2cuda_temp_28) = covariance);
    float* csharp2cuda_temp_29 = &((values)[3]);
#line 645 "StatisticsModule.cs"
    float csharp2cuda_temp_30 = __fdiv_rn(__fmul_rn(covariance, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
#line 645 "StatisticsModule.cs"
    (*(csharp2cuda_temp_29) = csharp2cuda_temp_30);
    float* csharp2cuda_temp_31 = &((values)[4]);
#line 646 "StatisticsModule.cs"
    (*(csharp2cuda_temp_31) = a_slope);
    float* csharp2cuda_temp_32 = &((values)[5]);
#line 647 "StatisticsModule.cs"
    (*(csharp2cuda_temp_32) = __fsub_rn(b_mean, __fmul_rn(a_slope, a_mean)));
    float* csharp2cuda_temp_33 = &((values)[6]);
#line 648 "StatisticsModule.cs"
    (*(csharp2cuda_temp_33) = a_weighted_mean);
    float* csharp2cuda_temp_34 = &((values)[7]);
#line 649 "StatisticsModule.cs"
    float csharp2cuda_temp_35 = __fdiv_rn(a_numerator, b_sum);
#line 649 "StatisticsModule.cs"
    (*(csharp2cuda_temp_34) = csharp2cuda_temp_35);
    float* csharp2cuda_temp_36 = &((values)[8]);
#line 650 "StatisticsModule.cs"
    (*(csharp2cuda_temp_36) = b_slope);
    float* csharp2cuda_temp_37 = &((values)[9]);
#line 651 "StatisticsModule.cs"
    (*(csharp2cuda_temp_37) = __fsub_rn(a_mean, __fmul_rn(b_slope, b_mean)));
    float* csharp2cuda_temp_38 = &((values)[10]);
#line 652 "StatisticsModule.cs"
    (*(csharp2cuda_temp_38) = b_weighted_mean);
    float* csharp2cuda_temp_39 = &((values)[11]);
#line 653 "StatisticsModule.cs"
    float csharp2cuda_temp_40 = __fdiv_rn(b_numerator, a_sum);
#line 653 "StatisticsModule.cs"
    (*(csharp2cuda_temp_39) = csharp2cuda_temp_40);
    {
#line 654 "StatisticsModule.cs"
        int index = 0;
#line 654 "StatisticsModule.cs"
        while (true)
#line 654 "StatisticsModule.cs"
        {
#line 654 "StatisticsModule.cs"
            if (!(((index) < (12))))
#line 654 "StatisticsModule.cs"
                break;
            float csharp2cuda_temp_42 = (values)[index];
#line 655 "StatisticsModule.cs"
            if ((!(isfinite(csharp2cuda_temp_42))))
#line 655 "StatisticsModule.cs"
            {
                float* csharp2cuda_temp_43 = &((values)[index]);
#line 656 "StatisticsModule.cs"
                (*(csharp2cuda_temp_43) = mathblocks_quiet_nan());
#line 655 "StatisticsModule.cs"
            }
#line 654 "StatisticsModule.cs"
            int* csharp2cuda_temp_41 = &(index);
#line 654 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_41));
#line 654 "StatisticsModule.cs"
        }
#line 654 "StatisticsModule.cs"
    }
#line 596 "StatisticsModule.cs"
}