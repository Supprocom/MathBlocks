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

#line 141 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_AddSecondPass_41df806398e398f9(const float* x, const float* y, int count, MathBlockPairSums* sums);

#line 326 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_CorrelationHolds_5d72520db1ac229f(
    float correlation,
    float covariance,
    float xVariance,
    float yVariance,
    float xLargest,
    float yLargest,
    int xPower,
    int yPower);

#line 211 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Correlation_f417a74ee02ec46f(const float* x, const float* y, int count);

#line 217 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Correlation_f417a74ee02ec46f(const float* x, const float* y, int count, const MathBlockPairSums* sums);

#line 151 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Covariance_8796d262954e2488(const float* x, const float* y, int count);

#line 158 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Covariance_8796d262954e2488(const float* x, const float* y, int count, const MathBlockPairSums* sums);

#line 458 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ExactPairShift_bbfd5cda6778ebfc(const float* x, const float* y, int count, int stride, float xMean, float yMean);

#line 231 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_FramePower_135db3e4c8bfae17(float largest);

#line 188 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Intercept_c4cd252b5b66fa15(const float* x, const float* y, int count);

#line 194 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Intercept_c4cd252b5b66fa15(const float* x, const float* y, int count, const MathBlockPairSums* sums);

#line 60 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_LargestAndSum_0102421f4497bf87(const float* values, int count, float* largest, float* smallest, float* sum);

#line 511 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Lost_4f5ee9b48a97e21b(float value, float scale);

#line 104 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_MeanColumn_a9f688205c175ae6(const float* values, int rows, int columns, int column);

#line 282 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_MeanHolds_fefb56c78b64362e(float sum, float mean);

#line 84 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Mean_6d8207aee4786374(const float* values, int count, float largest, float sum);

#line 514 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(float value, int power);

#line 482 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PairShift_0b04861a921000fb(int exponent);

#line 129 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ MathBlockPairSums cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Passes_f39e43f2714690bc(const float* x, const float* y, int count);

#line 238 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PowerOfTwo_1a9c670b849f775f(int power);

#line 308 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ProductHolds_6833668fd72b7066(
    float product,
    float quotient,
    float mean,
    float xMean,
    float covariance,
    float xLargest,
    int xPower,
    int yPower);

#line 297 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_QuotientHolds_75096bf2776de32a(float quotient, float covariance, float xVariance, float xLargest, int xPower, int yPower);

#line 285 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ResultHolds_d67e671bdbf75bde(float value, int power);

#line 487 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScalePairProduct_efcf7809f5ce32b4(float first, float second, int shift);

#line 381 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledCorrelation_10485d0c55ee163d(
    const float* x,
    const float* y,
    int count,
    float xLargest,
    float yLargest,
    float xSum,
    float ySum);

#line 344 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledCovarianceAbout_6e453b632482f99b(const float* x, const float* y, int count, int stride, float xMean, float yMean);

#line 368 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledIntercept_00f77769a4902dff(const float* x, const float* y, int count, float xLargest, float xSum, float yMean);

#line 354 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledSlope_d22825af8ca41dde(const float* x, const float* y, int count, float xLargest, float xSum, float yMean);

#line 244 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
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

#line 413 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ShiftedCovariance_462a20cc6076e153(
    const float* x,
    const float* y,
    int count,
    int stride,
    float xMean,
    float yMean,
    int* shift,
    float* xSquares);

#line 526 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ShiftedHolds_5f0ae1cc2d76380c(float value, int power, float covariance, int xPower, int yPower);

#line 167 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Slope_f97837cd392c98c8(const float* x, const float* y, int count);

#line 173 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Slope_f97837cd392c98c8(const float* x, const float* y, int count, const MathBlockPairSums* sums);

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

#line 900 "StatisticsModule.cs"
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

#line 752 "StatisticsModule.cs"
__device__ void mathblocks_statistics_pair_moments(
    const float* a,
    const float* b,
    int count,
    const float* a_kept,
    const float* b_kept,
    float* values);

#line 667 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_pair_scaled(
    const float* a,
    const float* b,
    int count,
    const float* a_kept,
    const float* b_kept,
    float* values);

#line 871 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_slopes(
    const float* x,
    const float* y,
    int count,
    float* slopes);

#line 803 "StatisticsModule.cs"
__device__ void mathblocks_statistics_pair_weighted(
    const float* a,
    const float* b,
    int count,
    const float* a_kept,
    const float* b_kept,
    float* values);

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

#line 858 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pseudomedian(
    const float* values,
    int count,
    float* scratch);

#line 655 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_result_holds(float result, float source);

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

#line 661 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_mean_holds(float mean, float largest_weight, float growth);

#line 501 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_value(
    const float* values,
    const float* weights,
    int count,
    int weight_count,
    bool variance,
    float* value);

#line 651 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_zero_or_from(float value, float smallest);

#line 547 "StatisticsModule.cs"
__device__ int mathblocks_window_pair_series(
    const float* values,
    int count,
    float* kept,
    int capacity);

#line 605 "StatisticsModule.cs"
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

#line 141 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ void cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_AddSecondPass_41df806398e398f9(const float* x, const float* y, int count, MathBlockPairSums* sums)
#line 142 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    int* csharp2cuda_temp_0 = &((sums)->XPower);
#line 143 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_1 = (sums)->XLargest;
#line 143 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_0) = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_FramePower_135db3e4c8bfae17(csharp2cuda_temp_1));
    int* csharp2cuda_temp_2 = &((sums)->YPower);
#line 144 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_3 = (sums)->YLargest;
#line 144 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_2) = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_FramePower_135db3e4c8bfae17(csharp2cuda_temp_3));
    bool* csharp2cuda_temp_4 = &((sums)->Holds);
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_5 = (sums)->XMean;
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_6 = (sums)->YMean;
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int csharp2cuda_temp_7 = (sums)->XPower;
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int csharp2cuda_temp_8 = (sums)->YPower;
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float* csharp2cuda_temp_9 = &((sums)->Covariance);
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float* csharp2cuda_temp_10 = &((sums)->XVariance);
    float* csharp2cuda_temp_11 = &((sums)->YVariance);
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_12 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_SecondPass_0d7f08d4d1dbdc10(x, y, count, csharp2cuda_temp_5, csharp2cuda_temp_6, csharp2cuda_temp_7, csharp2cuda_temp_8, csharp2cuda_temp_9, csharp2cuda_temp_10, csharp2cuda_temp_11);
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_13;
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_12)
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 147 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_14 = (sums)->XSum;
#line 147 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_15 = (sums)->XMean;
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_13 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_MeanHolds_fefb56c78b64362e(csharp2cuda_temp_14, csharp2cuda_temp_15);
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_13 = false;
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_16;
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_13)
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 147 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_17 = (sums)->YSum;
#line 147 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_18 = (sums)->YMean;
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_16 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_MeanHolds_fefb56c78b64362e(csharp2cuda_temp_17, csharp2cuda_temp_18);
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_16 = false;
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 145 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_4) = csharp2cuda_temp_16);
#line 142 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 326 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_CorrelationHolds_5d72520db1ac229f(
    float correlation,
    float covariance,
    float xVariance,
    float yVariance,
    float xLargest,
    float yLargest,
    int xPower,
    int yPower)
#line 335 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    float csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(((float)(xLargest)));
#line 336 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(csharp2cuda_temp_0);
#line 336 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int x = csharp2cuda_i32_sub(csharp2cuda_temp_1, xPower);
    float csharp2cuda_temp_2 = cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(((float)(yLargest)));
#line 337 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(csharp2cuda_temp_2);
#line 337 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int y = csharp2cuda_i32_sub(csharp2cuda_temp_3, yPower);
    bool csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(xVariance, 0);
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_5;
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_4)
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_5 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(yVariance, 0);
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_5 = false;
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_6;
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_5)
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_6 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(correlation, 0);
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_6 = false;
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_7;
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_6)
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_7 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(covariance, csharp2cuda_i32_add(x, y));
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_7 = false;
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_8;
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_7)
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_8 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(xVariance, csharp2cuda_i32_mul(2, x));
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_8 = false;
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_9;
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_8)
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_9 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(yVariance, csharp2cuda_i32_mul(2, y));
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_9 = false;
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 338 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_9;
#line 335 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 211 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Correlation_f417a74ee02ec46f(const float* x, const float* y, int count)
#line 212 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    MathBlockPairSums sums = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Passes_f39e43f2714690bc(x, y, count);
    MathBlockPairSums* csharp2cuda_temp_0 = &(sums);
#line 214 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Correlation_f417a74ee02ec46f(x, y, ((int)(count)), csharp2cuda_temp_0);
#line 212 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 217 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Correlation_f417a74ee02ec46f(const float* x, const float* y, int count, const MathBlockPairSums* sums)
#line 218 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    bool csharp2cuda_temp_0 = (sums)->Holds;
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_1;
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_0)
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_2 = (sums)->XSmallest;
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_3 = (sums)->XPower;
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PowerOfTwo_1a9c670b849f775f(csharp2cuda_temp_3);
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_5 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Lost_4f5ee9b48a97e21b(csharp2cuda_temp_2, csharp2cuda_temp_4);
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = (!(csharp2cuda_temp_5));
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = false;
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_6;
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_1)
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_7 = (sums)->YSmallest;
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_8 = (sums)->YPower;
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_9 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PowerOfTwo_1a9c670b849f775f(csharp2cuda_temp_8);
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_10 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Lost_4f5ee9b48a97e21b(csharp2cuda_temp_7, csharp2cuda_temp_9);
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_6 = (!(csharp2cuda_temp_10));
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_6 = false;
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 219 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_6)
    {
        float csharp2cuda_temp_11 = (sums)->Covariance;
#line 221 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_12 = (sums)->XVariance;
#line 221 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_13 = cs2cuda_Supprocom_MathBlocks_MathBlockSquareRoot_Of_091d6007b5b342e8(csharp2cuda_temp_12);
#line 221 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_14 = (sums)->YVariance;
#line 221 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_15 = cs2cuda_Supprocom_MathBlocks_MathBlockSquareRoot_Of_091d6007b5b342e8(csharp2cuda_temp_14);
#line 221 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float correlation = __fdiv_rn(csharp2cuda_temp_11, __fmul_rn(csharp2cuda_temp_13, csharp2cuda_temp_15));
        float csharp2cuda_temp_16 = (sums)->Covariance;
#line 222 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_17 = (sums)->XVariance;
#line 222 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_18 = (sums)->YVariance;
#line 222 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_19 = (sums)->XLargest;
#line 222 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_20 = (sums)->YLargest;
#line 222 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_21 = (sums)->XPower;
        int csharp2cuda_temp_22 = (sums)->YPower;
#line 222 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        if (cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_CorrelationHolds_5d72520db1ac229f(correlation, csharp2cuda_temp_16, csharp2cuda_temp_17, csharp2cuda_temp_18, csharp2cuda_temp_19, csharp2cuda_temp_20, csharp2cuda_temp_21, csharp2cuda_temp_22))
#line 222 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 224 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            return correlation;
#line 222 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 220 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 227 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_23 = (sums)->XLargest;
#line 227 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_24 = (sums)->YLargest;
#line 227 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_25 = (sums)->XSum;
#line 227 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_26 = (sums)->YSum;
#line 227 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledCorrelation_10485d0c55ee163d(x, y, count, csharp2cuda_temp_23, csharp2cuda_temp_24, csharp2cuda_temp_25, csharp2cuda_temp_26);
#line 218 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 151 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Covariance_8796d262954e2488(const float* x, const float* y, int count)
#line 152 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    MathBlockPairSums sums = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Passes_f39e43f2714690bc(x, y, count);
    MathBlockPairSums* csharp2cuda_temp_0 = &(sums);
#line 154 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Covariance_8796d262954e2488(x, y, ((int)(count)), csharp2cuda_temp_0);
#line 152 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 158 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Covariance_8796d262954e2488(const float* x, const float* y, int count, const MathBlockPairSums* sums)
#line 159 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    int csharp2cuda_temp_0 = (sums)->XPower;
#line 160 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int csharp2cuda_temp_1 = (sums)->YPower;
#line 160 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int power = csharp2cuda_i32_sub(csharp2cuda_i32_neg(csharp2cuda_temp_0), csharp2cuda_temp_1);
    bool csharp2cuda_temp_2 = (sums)->Holds;
#line 161 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_3;
#line 161 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_2)
#line 161 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 161 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_4 = (sums)->Covariance;
#line 161 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ResultHolds_d67e671bdbf75bde(csharp2cuda_temp_4, power);
#line 161 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 161 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 161 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 161 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_3 = false;
#line 161 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 161 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_3)
#line 161 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
        float csharp2cuda_temp_5 = (sums)->Covariance;
#line 162 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        return cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(csharp2cuda_temp_5, power);
#line 161 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 163 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_6 = (sums)->XMean;
#line 163 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_7 = (sums)->YMean;
#line 163 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledCovarianceAbout_6e453b632482f99b(x, y, count, 1, csharp2cuda_temp_6, csharp2cuda_temp_7);
#line 159 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 458 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ExactPairShift_bbfd5cda6778ebfc(const float* x, const float* y, int count, int stride, float xMean, float yMean)
#line 459 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    bool hasProduct = false;
    int most = 0;
    {
#line 462 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int index = 0;
#line 462 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        while (true)
#line 462 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 462 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            if (!(((index) < (count))))
#line 462 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                break;
            {
                float csharp2cuda_temp_1 = (x)[csharp2cuda_i32_mul(index, stride)];
#line 464 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float xDeviation = __fsub_rn(csharp2cuda_temp_1, xMean);
                float csharp2cuda_temp_2 = (y)[csharp2cuda_i32_mul(index, stride)];
#line 465 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float yDeviation = __fsub_rn(csharp2cuda_temp_2, yMean);
                bool csharp2cuda_temp_3;
#line 466 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (!((!(isfinite(xDeviation)))))
#line 466 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 466 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_3 = (!(isfinite(yDeviation)));
#line 466 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 466 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                else
#line 466 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 466 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_3 = true;
#line 466 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 466 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (csharp2cuda_temp_3)
#line 466 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
                    return 0;
#line 466 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 468 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                bool csharp2cuda_temp_4;
#line 468 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (!(((xDeviation) == (0.0f))))
#line 468 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 468 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_4 = ((yDeviation) == (0.0f));
#line 468 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 468 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                else
#line 468 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 468 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_4 = true;
#line 468 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 468 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (csharp2cuda_temp_4)
#line 468 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
                    goto csharp2cuda_for_continue_0;
#line 468 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 470 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                int csharp2cuda_temp_5 = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(xDeviation);
#line 470 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                int csharp2cuda_temp_6 = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(yDeviation);
#line 470 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                int exponent = csharp2cuda_i32_add(csharp2cuda_temp_5, csharp2cuda_temp_6);
                bool csharp2cuda_temp_7;
#line 471 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (!((!(hasProduct))))
#line 471 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 471 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_7 = ((exponent) > (most));
#line 471 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 471 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                else
#line 471 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 471 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_7 = true;
#line 471 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 471 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (csharp2cuda_temp_7)
                {
                    int* csharp2cuda_temp_8 = &(most);
#line 473 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    (*(csharp2cuda_temp_8) = exponent);
                    bool* csharp2cuda_temp_9 = &(hasProduct);
#line 474 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    (*(csharp2cuda_temp_9) = true);
#line 472 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 463 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            }
#line 462 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_for_continue_0:
#line 462 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 462 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 462 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 462 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 478 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int csharp2cuda_temp_10;
#line 478 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (hasProduct)
#line 478 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 478 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_10 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PairShift_0b04861a921000fb(most);
#line 478 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 478 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 478 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 478 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_10 = 0;
#line 478 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 478 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_10;
#line 459 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 231 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_FramePower_135db3e4c8bfae17(float largest)
#line 232 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    int power = csharp2cuda_i32_sub(127, csharp2cuda_i32_shr(__float_as_int(largest), 23));
    int csharp2cuda_temp_0;
#line 234 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((power) > (126)))
#line 234 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 234 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = 126;
#line 234 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 234 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 234 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 234 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_1;
#line 234 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        if (((power) < (csharp2cuda_i32_neg(126))))
#line 234 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 234 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_1 = csharp2cuda_i32_neg(126);
#line 234 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 234 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        else
#line 234 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 234 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_1 = power;
#line 234 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 234 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
#line 234 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 234 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_0;
#line 232 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 188 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Intercept_c4cd252b5b66fa15(const float* x, const float* y, int count)
#line 189 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    MathBlockPairSums sums = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Passes_f39e43f2714690bc(x, y, count);
    MathBlockPairSums* csharp2cuda_temp_0 = &(sums);
#line 191 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Intercept_c4cd252b5b66fa15(x, y, ((int)(count)), csharp2cuda_temp_0);
#line 189 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 194 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Intercept_c4cd252b5b66fa15(const float* x, const float* y, int count, const MathBlockPairSums* sums)
#line 195 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    if ((sums)->Holds)
    {
        float csharp2cuda_temp_0 = (sums)->Covariance;
#line 198 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_1 = (sums)->XVariance;
#line 198 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float quotient = __fdiv_rn(csharp2cuda_temp_0, csharp2cuda_temp_1);
        float csharp2cuda_temp_2 = (sums)->XMean;
#line 199 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_3 = (sums)->XPower;
#line 199 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float mean = cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(csharp2cuda_temp_2, csharp2cuda_temp_3);
        float product = __fmul_rn(quotient, mean);
        float csharp2cuda_temp_4 = (sums)->Covariance;
#line 201 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_5 = (sums)->XVariance;
#line 201 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_6 = (sums)->XLargest;
#line 201 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_7 = (sums)->XPower;
#line 201 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_8 = (sums)->YPower;
#line 201 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_9 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_QuotientHolds_75096bf2776de32a(quotient, csharp2cuda_temp_4, csharp2cuda_temp_5, csharp2cuda_temp_6, csharp2cuda_temp_7, csharp2cuda_temp_8);
#line 201 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_10;
#line 201 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        if (csharp2cuda_temp_9)
#line 201 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
            float csharp2cuda_temp_11 = (sums)->XMean;
#line 202 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            float csharp2cuda_temp_12 = (sums)->Covariance;
#line 202 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            float csharp2cuda_temp_13 = (sums)->XLargest;
#line 202 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            int csharp2cuda_temp_14 = (sums)->XPower;
#line 202 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            int csharp2cuda_temp_15 = (sums)->YPower;
#line 201 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_10 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ProductHolds_6833668fd72b7066(product, quotient, mean, csharp2cuda_temp_11, csharp2cuda_temp_12, csharp2cuda_temp_13, csharp2cuda_temp_14, csharp2cuda_temp_15);
#line 201 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 201 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        else
#line 201 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 201 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_10 = false;
#line 201 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 201 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        if (csharp2cuda_temp_10)
#line 201 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 203 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            float csharp2cuda_temp_16 = (sums)->YMean;
#line 203 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            int csharp2cuda_temp_17 = (sums)->YPower;
#line 203 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            return __fsub_rn(csharp2cuda_temp_16, cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(product, csharp2cuda_i32_neg(csharp2cuda_temp_17)));
#line 201 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 197 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 206 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_18 = (sums)->XLargest;
#line 206 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_19 = (sums)->XSum;
#line 206 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_20 = (sums)->YMean;
#line 206 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledIntercept_00f77769a4902dff(x, y, count, csharp2cuda_temp_18, csharp2cuda_temp_19, csharp2cuda_temp_20);
#line 195 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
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

#line 511 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Lost_4f5ee9b48a97e21b(float value, float scale)
#line 511 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
#line 511 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_0;
#line 511 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((value) != (0.0f)))
#line 511 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 511 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = ((fabsf(__fmul_rn(value, scale))) < (5.551115E-17f));
#line 511 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 511 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 511 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 511 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = false;
#line 511 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 511 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_0;
#line 511 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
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

#line 282 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_MeanHolds_fefb56c78b64362e(float sum, float mean)
#line 282 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
#line 282 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_0;
#line 282 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (!(((sum) == (0.0f))))
#line 282 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 282 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = ((fabsf(mean)) > (1.1754944E-38f));
#line 282 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 282 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 282 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 282 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = true;
#line 282 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 282 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_0;
#line 282 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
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

#line 514 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(float value, int power)
#line 515 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    if (((value) == (0.0f)))
#line 516 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
        return true;
#line 516 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 518 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if ((!(isfinite(value))))
#line 518 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
        return false;
#line 518 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 520 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int exponent = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(value);
    bool csharp2cuda_temp_0;
#line 521 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((exponent) >= (-125)))
#line 521 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 521 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_i32_add(exponent, power)) >= (-125));
#line 521 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 521 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 521 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 521 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = false;
#line 521 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 521 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_1;
#line 521 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_0)
#line 521 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 521 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = ((csharp2cuda_i32_add(exponent, power)) <= (127));
#line 521 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 521 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 521 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 521 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = false;
#line 521 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 521 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_1;
#line 515 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 482 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ int cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PairShift_0b04861a921000fb(int exponent)
#line 482 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    int csharp2cuda_temp_0;
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((exponent) >= (93)))
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = csharp2cuda_i32_sub(93, exponent);
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_1;
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        if (((exponent) < (-14)))
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_1 = csharp2cuda_i32_neg(exponent);
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        else
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_1 = 0;
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 483 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_0;
#line 482 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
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
    MathBlockPairSums* csharp2cuda_temp_14 = &(sums);
#line 136 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_AddSecondPass_41df806398e398f9(x, y, count, csharp2cuda_temp_14);
    return sums;
#line 130 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 238 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PowerOfTwo_1a9c670b849f775f(int power)
#line 238 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
#line 238 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return __int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_add(127, power), 23));
#line 238 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 308 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ProductHolds_6833668fd72b7066(
    float product,
    float quotient,
    float mean,
    float xMean,
    float covariance,
    float xLargest,
    int xPower,
    int yPower)
#line 317 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    bool csharp2cuda_temp_0;
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((mean) == (0.0f)))
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = ((xMean) != (0.0f));
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = false;
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_1;
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (!(csharp2cuda_temp_0))
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_2 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(mean, 0);
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = (!(csharp2cuda_temp_2));
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = true;
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_3;
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (!(csharp2cuda_temp_1))
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(product, 0);
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_3 = (!(csharp2cuda_temp_4));
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_3 = true;
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_5;
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (!(csharp2cuda_temp_3))
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_6;
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        if (((product) == (0.0f)))
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_6 = ((quotient) != (0.0f));
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        else
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_6 = false;
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_7;
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        if (csharp2cuda_temp_6)
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_7 = ((mean) != (0.0f));
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        else
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_7 = false;
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_5 = csharp2cuda_temp_7;
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_5 = true;
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_5)
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
        return false;
#line 318 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 320 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int scaleExponent = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(((float)(xLargest)), ((int)(47))));
    bool csharp2cuda_temp_8 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ShiftedHolds_5f0ae1cc2d76380c(product, csharp2cuda_i32_sub(csharp2cuda_i32_neg(yPower), scaleExponent), covariance, xPower, yPower);
#line 321 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_9;
#line 321 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_8)
#line 321 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 321 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_9 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ResultHolds_d67e671bdbf75bde(product, csharp2cuda_i32_neg(yPower));
#line 321 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 321 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 321 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 321 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_9 = false;
#line 321 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 321 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_9;
#line 317 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 297 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_QuotientHolds_75096bf2776de32a(float quotient, float covariance, float xVariance, float xLargest, int xPower, int yPower)
#line 298 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    int scaleExponent = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(((float)(xLargest)), ((int)(47))));
    bool csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(xVariance, 0);
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_1;
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (!((!(csharp2cuda_temp_0))))
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_2 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(xVariance, csharp2cuda_i32_mul(2, csharp2cuda_i32_sub(scaleExponent, xPower)));
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = (!(csharp2cuda_temp_2));
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = true;
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_3;
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (!(csharp2cuda_temp_1))
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(quotient, 0);
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_3 = (!(csharp2cuda_temp_4));
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_3 = true;
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_3)
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
        return false;
#line 300 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 302 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_5 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ShiftedHolds_5f0ae1cc2d76380c(covariance, csharp2cuda_i32_sub(csharp2cuda_i32_neg(xPower), yPower), covariance, xPower, yPower);
#line 302 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_6;
#line 302 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_5)
#line 302 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 302 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_6 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ShiftedHolds_5f0ae1cc2d76380c(quotient, csharp2cuda_i32_sub(csharp2cuda_i32_sub(xPower, yPower), csharp2cuda_i32_mul(2, scaleExponent)), covariance, xPower, yPower);
#line 302 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 302 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 302 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 302 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_6 = false;
#line 302 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 302 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_6;
#line 298 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 285 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ResultHolds_d67e671bdbf75bde(float value, int power)
#line 286 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    if (((value) == (0.0f)))
#line 287 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
        return true;
#line 287 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 289 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(value, 0);
#line 289 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if ((!(csharp2cuda_temp_0)))
#line 289 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
        return false;
#line 289 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(value);
#line 291 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int exponent = csharp2cuda_i32_add(csharp2cuda_temp_1, power);
    bool csharp2cuda_temp_2;
#line 292 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (!(((exponent) >= (-125))))
#line 292 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 292 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_2 = ((exponent) < (-152));
#line 292 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 292 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 292 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 292 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_2 = true;
#line 292 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 292 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_2;
#line 286 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 487 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScalePairProduct_efcf7809f5ce32b4(float first, float second, int shift)
#line 488 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    bool csharp2cuda_temp_0;
#line 489 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (!(((shift) == (0))))
#line 489 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 489 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = ((first) == (0.0f));
#line 489 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 489 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 489 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 489 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = true;
#line 489 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 489 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_1;
#line 489 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (!(csharp2cuda_temp_0))
#line 489 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 489 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = ((second) == (0.0f));
#line 489 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 489 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 489 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 489 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = true;
#line 489 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 489 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_1)
#line 489 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
        return __fmul_rn(first, second);
#line 489 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 491 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((fabsf(first)) < (fabsf(second))))
    {
        float swap = first;
        float* csharp2cuda_temp_2 = &(first);
#line 494 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        (*(csharp2cuda_temp_2) = second);
        float* csharp2cuda_temp_3 = &(second);
#line 495 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        (*(csharp2cuda_temp_3) = swap);
#line 492 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 498 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((shift) > (0)))
    {
        int csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(first);
#line 500 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int headroom = csharp2cuda_i32_sub(126, csharp2cuda_temp_4);
        int csharp2cuda_temp_5;
#line 501 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        if (((shift) < (headroom)))
#line 501 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 501 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_5 = shift;
#line 501 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 501 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        else
#line 501 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 501 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_5 = headroom;
#line 501 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 501 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int firstShift = csharp2cuda_temp_5;
        int* csharp2cuda_temp_6 = &(firstShift);
#line 502 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_7;
#line 502 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        if (((firstShift) < (0)))
#line 502 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 502 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_7 = 0;
#line 502 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 502 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        else
#line 502 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 502 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_7 = firstShift;
#line 502 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 502 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
        return __fmul_rn(cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(first, firstShift), cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(second, csharp2cuda_i32_sub(shift, firstShift)));
#line 499 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 506 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int csharp2cuda_temp_8;
#line 506 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((shift) > (csharp2cuda_i32_neg(126))))
#line 506 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 506 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_8 = shift;
#line 506 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 506 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 506 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 506 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_8 = csharp2cuda_i32_neg(126);
#line 506 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 506 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int downFirst = csharp2cuda_temp_8;
    return __fmul_rn(cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(first, downFirst), cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(second, csharp2cuda_i32_sub(shift, downFirst)));
#line 488 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 381 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledCorrelation_10485d0c55ee163d(
    const float* x,
    const float* y,
    int count,
    float xLargest,
    float yLargest,
    float xSum,
    float ySum)
#line 389 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    float xScale = cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(((float)(xLargest)));
    float yScale = cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(((float)(yLargest)));
    float csharp2cuda_temp_0;
#line 392 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((xScale) == (1.0f)))
#line 392 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 392 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = xSum;
#line 392 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 392 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 392 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 392 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaledSum_e0eb32e1d9cef87a(x, count, xScale);
#line 392 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 392 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float xMean = __fdiv_rn(csharp2cuda_temp_0, ((float)(count)));
    float csharp2cuda_temp_1;
#line 393 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((yScale) == (1.0f)))
#line 393 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 393 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = ySum;
#line 393 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 393 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 393 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 393 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaledSum_e0eb32e1d9cef87a(y, count, yScale);
#line 393 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 393 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float yMean = __fdiv_rn(csharp2cuda_temp_1, ((float)(count)));
    float products = 0.0f;
    float xSquares = 0.0f;
    float ySquares = 0.0f;
    {
#line 397 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int index = 0;
#line 397 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        while (true)
#line 397 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 397 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            if (!(((index) < (count))))
#line 397 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                break;
            {
                float csharp2cuda_temp_3 = (x)[index];
#line 399 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float dx = __fsub_rn(__fmul_rn(csharp2cuda_temp_3, xScale), xMean);
                float csharp2cuda_temp_4 = (y)[index];
#line 400 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float dy = __fsub_rn(__fmul_rn(csharp2cuda_temp_4, yScale), yMean);
                float* csharp2cuda_temp_5 = &(products);
#line 401 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 401 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, __fmul_rn(dx, dy)));
                float* csharp2cuda_temp_7 = &(xSquares);
#line 402 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
#line 402 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_7) = __fadd_rn(csharp2cuda_temp_8, __fmul_rn(dx, dx)));
                float* csharp2cuda_temp_9 = &(ySquares);
#line 403 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_10 = *(csharp2cuda_temp_9);
#line 403 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_9) = __fadd_rn(csharp2cuda_temp_10, __fmul_rn(dy, dy)));
#line 398 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            }
#line 397 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            int* csharp2cuda_temp_2 = &(index);
#line 397 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 397 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 397 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 406 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_11 = __fdiv_rn(products, ((float)(count)));
#line 406 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_12 = __fdiv_rn(xSquares, ((float)(count)));
#line 406 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_13 = cs2cuda_Supprocom_MathBlocks_MathBlockSquareRoot_Of_091d6007b5b342e8(csharp2cuda_temp_12);
#line 406 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_14 = __fdiv_rn(ySquares, ((float)(count)));
#line 406 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_15 = cs2cuda_Supprocom_MathBlocks_MathBlockSquareRoot_Of_091d6007b5b342e8(csharp2cuda_temp_14);
#line 406 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return __fdiv_rn(csharp2cuda_temp_11, __fmul_rn(csharp2cuda_temp_13, csharp2cuda_temp_15));
#line 389 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 344 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledCovarianceAbout_6e453b632482f99b(const float* x, const float* y, int count, int stride, float xMean, float yMean)
#line 345 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    int shift = {};
    float xSquares = {};
    int* csharp2cuda_temp_0 = &(shift);
#line 348 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float* csharp2cuda_temp_1 = &(xSquares);
#line 348 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float covariance = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ShiftedCovariance_462a20cc6076e153(x, y, count, stride, xMean, yMean, csharp2cuda_temp_0, csharp2cuda_temp_1);
    return cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(covariance, csharp2cuda_i32_neg(shift));
#line 345 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 368 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledIntercept_00f77769a4902dff(const float* x, const float* y, int count, float xLargest, float xSum, float yMean)
#line 369 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    float xScale = cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(((float)(xLargest)), ((int)(47)));
    float csharp2cuda_temp_0;
#line 371 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((xScale) == (1.0f)))
#line 371 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 371 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = xSum;
#line 371 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 371 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 371 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 371 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaledSum_e0eb32e1d9cef87a(x, count, xScale);
#line 371 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 371 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float xMeanScaled = __fdiv_rn(csharp2cuda_temp_0, ((float)(count)));
    float xMean = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Mean_6d8207aee4786374(x, count, xLargest, xSum);
    int shift = {};
    float xSquares = {};
    int* csharp2cuda_temp_1 = &(shift);
#line 375 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float* csharp2cuda_temp_2 = &(xSquares);
#line 375 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float covariance = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ShiftedCovariance_462a20cc6076e153(x, y, count, 1, xMean, yMean, csharp2cuda_temp_1, csharp2cuda_temp_2);
    float csharp2cuda_temp_3;
#line 376 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((xScale) == (1.0f)))
#line 376 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 376 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_3 = __fdiv_rn(xSquares, ((float)(count)));
#line 376 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 376 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 376 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 376 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_3 = cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaledVariance_71033ac2de6ef410(x, ((int)(count)), ((float)(xScale)));
#line 376 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 376 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float variance = csharp2cuda_temp_3;
    float csharp2cuda_temp_4 = __fdiv_rn(covariance, variance);
#line 377 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int csharp2cuda_temp_5 = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(xScale);
#line 377 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return __fsub_rn(yMean, cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(__fmul_rn(csharp2cuda_temp_4, xMeanScaled), csharp2cuda_i32_sub(csharp2cuda_temp_5, shift)));
#line 369 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 354 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledSlope_d22825af8ca41dde(const float* x, const float* y, int count, float xLargest, float xSum, float yMean)
#line 355 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    float xScale = cs2cuda_Supprocom_MathBlocks_MathBlockScale_Of_091d6007b5b342e8(((float)(xLargest)), ((int)(47)));
    float xMean = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Mean_6d8207aee4786374(x, count, xLargest, xSum);
    int shift = {};
    float xSquares = {};
    int* csharp2cuda_temp_0 = &(shift);
#line 360 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float* csharp2cuda_temp_1 = &(xSquares);
#line 360 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float covariance = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ShiftedCovariance_462a20cc6076e153(x, y, count, 1, xMean, yMean, csharp2cuda_temp_0, csharp2cuda_temp_1);
#line 363 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_2;
#line 363 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((xScale) == (1.0f)))
#line 363 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 363 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_2 = __fdiv_rn(xSquares, ((float)(count)));
#line 363 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 363 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 363 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 363 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_2 = cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaledVariance_71033ac2de6ef410(x, ((int)(count)), ((float)(xScale)));
#line 363 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 363 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float variance = csharp2cuda_temp_2;
    float csharp2cuda_temp_3 = __fdiv_rn(covariance, variance);
#line 364 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int csharp2cuda_temp_4 = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(xScale);
#line 364 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(csharp2cuda_temp_3, csharp2cuda_i32_sub(csharp2cuda_i32_mul(2, csharp2cuda_temp_4), shift));
#line 355 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 244 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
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
#line 255 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    float xScale = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PowerOfTwo_1a9c670b849f775f(xPower);
    float yScale = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PowerOfTwo_1a9c670b849f775f(yPower);
    float products = 0.0f;
    float xSquares = 0.0f;
    float ySquares = 0.0f;
    bool lost = false;
    {
#line 262 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int index = 0;
#line 262 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        while (true)
#line 262 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 262 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            if (!(((index) < (count))))
#line 262 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                break;
            {
                float csharp2cuda_temp_1 = (x)[index];
#line 264 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float xDeviation = __fsub_rn(csharp2cuda_temp_1, xMean);
                float csharp2cuda_temp_2 = (y)[index];
#line 265 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float yDeviation = __fsub_rn(csharp2cuda_temp_2, yMean);
                float dx = __fmul_rn(xDeviation, xScale);
                float dy = __fmul_rn(yDeviation, yScale);
                float* csharp2cuda_temp_3 = &(products);
#line 268 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 268 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, __fmul_rn(dx, dy)));
                float* csharp2cuda_temp_5 = &(xSquares);
#line 269 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 269 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, __fmul_rn(dx, dx)));
                float* csharp2cuda_temp_7 = &(ySquares);
#line 270 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_8 = *(csharp2cuda_temp_7);
#line 270 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_7) = __fadd_rn(csharp2cuda_temp_8, __fmul_rn(dy, dy)));
                bool* csharp2cuda_temp_9 = &(lost);
#line 271 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                bool csharp2cuda_temp_10;
#line 271 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (!(lost))
#line 271 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 271 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_10 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Lost_4f5ee9b48a97e21b(xDeviation, xScale);
#line 271 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 271 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                else
#line 271 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 271 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_10 = true;
#line 271 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 271 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                bool csharp2cuda_temp_11;
#line 271 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (!(csharp2cuda_temp_10))
#line 271 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 271 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_11 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Lost_4f5ee9b48a97e21b(yDeviation, yScale);
#line 271 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 271 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                else
#line 271 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 271 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_11 = true;
#line 271 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 271 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_9) = csharp2cuda_temp_11);
#line 263 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            }
#line 262 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 262 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 262 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 262 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 274 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float* csharp2cuda_temp_12 = covariance;
#line 274 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_13 = __fdiv_rn(products, ((float)(count)));
#line 274 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
    float* csharp2cuda_temp_14 = xVariance;
#line 275 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_15 = __fdiv_rn(xSquares, ((float)(count)));
#line 275 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_14) = csharp2cuda_temp_15);
    float* csharp2cuda_temp_16 = yVariance;
#line 276 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_17 = __fdiv_rn(ySquares, ((float)(count)));
#line 276 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_16) = csharp2cuda_temp_17);
    bool csharp2cuda_temp_18;
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if ((!(lost)))
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_18 = isfinite(products);
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_18 = false;
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_19;
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_18)
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_19 = isfinite(xSquares);
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_19 = false;
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_20;
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_19)
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_20 = isfinite(ySquares);
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_20 = false;
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_21;
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (csharp2cuda_temp_20)
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_22 = *(covariance);
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_21 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Normal_9ff3121d30f88d52(csharp2cuda_temp_22, 0);
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_21 = false;
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 277 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_21;
#line 255 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 413 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ShiftedCovariance_462a20cc6076e153(
    const float* x,
    const float* y,
    int count,
    int stride,
    float xMean,
    float yMean,
    int* shift,
    float* xSquares)
#line 422 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    float largest = 0.0f;
    float sum = 0.0f;
    float squares = 0.0f;
    {
#line 426 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int index = 0;
#line 426 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        while (true)
#line 426 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 426 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            if (!(((index) < (count))))
#line 426 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                break;
            {
                float csharp2cuda_temp_1 = (x)[csharp2cuda_i32_mul(index, stride)];
#line 428 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float xDeviation = __fsub_rn(csharp2cuda_temp_1, xMean);
                float csharp2cuda_temp_2 = (y)[csharp2cuda_i32_mul(index, stride)];
#line 429 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float product = __fmul_rn(xDeviation, __fsub_rn(csharp2cuda_temp_2, yMean));
                float* csharp2cuda_temp_3 = &(sum);
#line 430 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 430 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, product));
                float* csharp2cuda_temp_5 = &(squares);
#line 431 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_6 = *(csharp2cuda_temp_5);
#line 431 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_5) = __fadd_rn(csharp2cuda_temp_6, __fmul_rn(xDeviation, xDeviation)));
                float magnitude = fabsf(product);
                float* csharp2cuda_temp_7 = &(largest);
#line 433 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                float csharp2cuda_temp_8;
#line 433 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                if (((magnitude) > (largest)))
#line 433 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 433 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_8 = magnitude;
#line 433 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 433 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                else
#line 433 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                {
#line 433 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                    csharp2cuda_temp_8 = largest;
#line 433 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                }
#line 433 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                (*(csharp2cuda_temp_7) = csharp2cuda_temp_8);
#line 427 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            }
#line 426 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 426 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 426 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 426 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 439 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool csharp2cuda_temp_9;
#line 439 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((largest) >= (__int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_add(csharp2cuda_i32_add(127, -14), 1), 23)))))
#line 439 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 439 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_9 = ((largest) < (__int_as_float(csharp2cuda_i32_shl(csharp2cuda_i32_add(127, 93), 23))));
#line 439 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 439 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 439 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 439 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_9 = false;
#line 439 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 439 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    bool settled = csharp2cuda_temp_9;
#line 441 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int* csharp2cuda_temp_10 = shift;
#line 441 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_10) = 0);
    float* csharp2cuda_temp_11 = xSquares;
#line 442 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_11) = squares);
    if (settled)
#line 443 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
        return __fdiv_rn(sum, ((float)(count)));
#line 443 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 445 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int selected = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ExactPairShift_bbfd5cda6778ebfc(x, y, count, stride, xMean, yMean);
    if (((selected) == (0)))
#line 446 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
        return __fdiv_rn(sum, ((float)(count)));
#line 446 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 448 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int* csharp2cuda_temp_12 = shift;
#line 448 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_12) = selected);
    float* csharp2cuda_temp_13 = &(sum);
#line 449 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    (*(csharp2cuda_temp_13) = 0.0f);
    {
#line 450 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int index = 0;
#line 450 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        while (true)
#line 450 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 450 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            if (!(((index) < (count))))
#line 450 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
                break;
            float* csharp2cuda_temp_15 = &(sum);
#line 451 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            float csharp2cuda_temp_16 = *(csharp2cuda_temp_15);
#line 451 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            float csharp2cuda_temp_17 = (x)[csharp2cuda_i32_mul(index, stride)];
#line 451 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            float csharp2cuda_temp_18 = (y)[csharp2cuda_i32_mul(index, stride)];
#line 451 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            float csharp2cuda_temp_19 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScalePairProduct_efcf7809f5ce32b4(__fsub_rn(csharp2cuda_temp_17, xMean), __fsub_rn(csharp2cuda_temp_18, yMean), selected);
#line 451 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            (*(csharp2cuda_temp_15) = __fadd_rn(csharp2cuda_temp_16, csharp2cuda_temp_19));
#line 450 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            int* csharp2cuda_temp_14 = &(index);
#line 450 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_14));
#line 450 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 450 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 452 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return __fdiv_rn(sum, ((float)(count)));
#line 422 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 526 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ bool cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ShiftedHolds_5f0ae1cc2d76380c(float value, int power, float covariance, int xPower, int yPower)
#line 527 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    if (((value) == (0.0f)))
#line 528 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
        return true;
#line 528 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 531 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int lowest = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PairShift_0b04861a921000fb(csharp2cuda_i32_sub(csharp2cuda_i32_sub(4, xPower), yPower));
    int csharp2cuda_temp_0 = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(covariance);
#line 532 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int highest = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_PairShift_0b04861a921000fb(csharp2cuda_i32_sub(csharp2cuda_i32_sub(csharp2cuda_i32_sub(csharp2cuda_temp_0, xPower), yPower), 2));
    int csharp2cuda_temp_1 = cs2cuda_Supprocom_MathBlocks_MathBlockBits32_ILogB_c8a9f3d829733dbc(value);
#line 533 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    int exponent = csharp2cuda_i32_add(csharp2cuda_temp_1, power);
    bool csharp2cuda_temp_2;
#line 534 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    if (((csharp2cuda_i32_add(exponent, lowest)) >= (-125)))
#line 534 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 534 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_2 = ((csharp2cuda_i32_add(exponent, highest)) < (127));
#line 534 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 534 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    else
#line 534 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    {
#line 534 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        csharp2cuda_temp_2 = false;
#line 534 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 534 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return csharp2cuda_temp_2;
#line 527 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 167 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Slope_f97837cd392c98c8(const float* x, const float* y, int count)
#line 168 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    MathBlockPairSums sums = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Passes_f39e43f2714690bc(x, y, count);
    MathBlockPairSums* csharp2cuda_temp_0 = &(sums);
#line 170 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Slope_f97837cd392c98c8(x, y, ((int)(count)), csharp2cuda_temp_0);
#line 168 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
}

#line 173 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
__device__ float cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Slope_f97837cd392c98c8(const float* x, const float* y, int count, const MathBlockPairSums* sums)
#line 174 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
{
    if ((sums)->Holds)
    {
        float csharp2cuda_temp_0 = (sums)->Covariance;
#line 177 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_1 = (sums)->XVariance;
#line 177 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float quotient = __fdiv_rn(csharp2cuda_temp_0, csharp2cuda_temp_1);
        int csharp2cuda_temp_2 = (sums)->XPower;
#line 178 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_3 = (sums)->YPower;
#line 178 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int power = csharp2cuda_i32_sub(csharp2cuda_temp_2, csharp2cuda_temp_3);
        float csharp2cuda_temp_4 = (sums)->Covariance;
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_5 = (sums)->XVariance;
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        float csharp2cuda_temp_6 = (sums)->XLargest;
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_7 = (sums)->XPower;
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        int csharp2cuda_temp_8 = (sums)->YPower;
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_9 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_QuotientHolds_75096bf2776de32a(quotient, csharp2cuda_temp_4, csharp2cuda_temp_5, csharp2cuda_temp_6, csharp2cuda_temp_7, csharp2cuda_temp_8);
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        bool csharp2cuda_temp_10;
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        if (csharp2cuda_temp_9)
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        {
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
            csharp2cuda_temp_10 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ResultHolds_d67e671bdbf75bde(quotient, power);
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
            return cs2cuda_Supprocom_MathBlocks_MathBlockScale_ScaleByPowerOfTwo_a49b225c6d04ced6(quotient, power);
#line 179 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
        }
#line 176 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    }
#line 184 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_11 = (sums)->XLargest;
#line 184 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_12 = (sums)->XSum;
#line 184 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    float csharp2cuda_temp_13 = (sums)->YMean;
#line 184 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
    return cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledSlope_d22825af8ca41dde(x, y, count, csharp2cuda_temp_11, csharp2cuda_temp_12, csharp2cuda_temp_13);
#line 174 "../../Supprocom.MathBlocks/Core/Statistics/MathBlockPairMoments.cs"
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

#line 900 "StatisticsModule.cs"
__device__ void mathblocks_statistics_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 906 "StatisticsModule.cs"
{
    int thread = threadIdx.x;
    MathBlockSlot* csharp2cuda_temp_0;
#line 908 "StatisticsModule.cs"
    if (((input_count) > (0)))
#line 908 "StatisticsModule.cs"
    {
#line 908 "StatisticsModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
#line 908 "StatisticsModule.cs"
    }
#line 908 "StatisticsModule.cs"
    else
#line 908 "StatisticsModule.cs"
    {
#line 908 "StatisticsModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
#line 908 "StatisticsModule.cs"
    }
#line 908 "StatisticsModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
    MathBlockSlot* csharp2cuda_temp_1;
#line 909 "StatisticsModule.cs"
    if (((input_count) > (1)))
#line 909 "StatisticsModule.cs"
    {
#line 909 "StatisticsModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
#line 909 "StatisticsModule.cs"
    }
#line 909 "StatisticsModule.cs"
    else
#line 909 "StatisticsModule.cs"
    {
#line 909 "StatisticsModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
#line 909 "StatisticsModule.cs"
    }
#line 909 "StatisticsModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
    if (((thread) == (0)))
    {
        float* csharp2cuda_temp_2 = &((output)->scalar_value);
#line 912 "StatisticsModule.cs"
        (*(csharp2cuda_temp_2) = 0.0f);
        int* csharp2cuda_temp_3 = &((output)->boolean_value);
#line 913 "StatisticsModule.cs"
        (*(csharp2cuda_temp_3) = 0);
        int* csharp2cuda_temp_4 = &((output)->rows);
#line 914 "StatisticsModule.cs"
        (*(csharp2cuda_temp_4) = 0);
        int* csharp2cuda_temp_5 = &((output)->count);
#line 915 "StatisticsModule.cs"
        (*(csharp2cuda_temp_5) = 0);
        int* csharp2cuda_temp_6 = &((output)->valid);
#line 916 "StatisticsModule.cs"
        bool csharp2cuda_temp_7;
#line 916 "StatisticsModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
#line 916 "StatisticsModule.cs"
        {
#line 916 "StatisticsModule.cs"
            csharp2cuda_temp_7 = (first)->valid;
#line 916 "StatisticsModule.cs"
        }
#line 916 "StatisticsModule.cs"
        else
#line 916 "StatisticsModule.cs"
        {
#line 916 "StatisticsModule.cs"
            csharp2cuda_temp_7 = true;
#line 916 "StatisticsModule.cs"
        }
#line 916 "StatisticsModule.cs"
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
        if (((((void*)(second))) != (((void*)(nullptr)))))
#line 917 "StatisticsModule.cs"
        {
            int* csharp2cuda_temp_8 = &((output)->valid);
#line 918 "StatisticsModule.cs"
            bool csharp2cuda_temp_9 = (output)->valid;
#line 918 "StatisticsModule.cs"
            bool csharp2cuda_temp_10;
#line 918 "StatisticsModule.cs"
            if (csharp2cuda_temp_9)
#line 918 "StatisticsModule.cs"
            {
#line 918 "StatisticsModule.cs"
                csharp2cuda_temp_10 = (second)->valid;
#line 918 "StatisticsModule.cs"
            }
#line 918 "StatisticsModule.cs"
            else
#line 918 "StatisticsModule.cs"
            {
#line 918 "StatisticsModule.cs"
                csharp2cuda_temp_10 = false;
#line 918 "StatisticsModule.cs"
            }
#line 918 "StatisticsModule.cs"
            (*(csharp2cuda_temp_8) = csharp2cuda_temp_10);
#line 917 "StatisticsModule.cs"
        }
#line 911 "StatisticsModule.cs"
    }
#line 920 "StatisticsModule.cs"
    __syncthreads();
    bool csharp2cuda_temp_11 = (output)->valid;
#line 921 "StatisticsModule.cs"
    if ((!(csharp2cuda_temp_11)))
#line 921 "StatisticsModule.cs"
    {
        return;
#line 921 "StatisticsModule.cs"
    }
#line 924 "StatisticsModule.cs"
    float* csharp2cuda_temp_12;
#line 924 "StatisticsModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
#line 924 "StatisticsModule.cs"
    {
#line 924 "StatisticsModule.cs"
        csharp2cuda_temp_12 = ((float*)(nullptr));
#line 924 "StatisticsModule.cs"
    }
#line 924 "StatisticsModule.cs"
    else
#line 924 "StatisticsModule.cs"
    {
#line 924 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_13 = (first)->data_pointer;
#line 924 "StatisticsModule.cs"
        csharp2cuda_temp_12 = ((float*)(csharp2cuda_temp_13));
#line 924 "StatisticsModule.cs"
    }
#line 924 "StatisticsModule.cs"
    const float* a = csharp2cuda_temp_12;
    float* csharp2cuda_temp_14;
#line 925 "StatisticsModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
#line 925 "StatisticsModule.cs"
    {
#line 925 "StatisticsModule.cs"
        csharp2cuda_temp_14 = ((float*)(nullptr));
#line 925 "StatisticsModule.cs"
    }
#line 925 "StatisticsModule.cs"
    else
#line 925 "StatisticsModule.cs"
    {
#line 925 "StatisticsModule.cs"
        unsigned long long csharp2cuda_temp_15 = (second)->data_pointer;
#line 925 "StatisticsModule.cs"
        csharp2cuda_temp_14 = ((float*)(csharp2cuda_temp_15));
#line 925 "StatisticsModule.cs"
    }
#line 925 "StatisticsModule.cs"
    const float* b = csharp2cuda_temp_14;
    unsigned long long csharp2cuda_temp_16 = (output)->data_pointer;
#line 926 "StatisticsModule.cs"
    float* result = ((float*)(csharp2cuda_temp_16));
    unsigned long long csharp2cuda_temp_17 = (output)->scratch_pointer;
#line 927 "StatisticsModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_17));
#line 934 "StatisticsModule.cs"
    bool csharp2cuda_temp_18;
#line 934 "StatisticsModule.cs"
    if (((opcode) == (3)))
#line 934 "StatisticsModule.cs"
    {
#line 934 "StatisticsModule.cs"
        int csharp2cuda_temp_19 = (first)->count;
#line 934 "StatisticsModule.cs"
        csharp2cuda_temp_18 = ((csharp2cuda_temp_19) > (0));
#line 934 "StatisticsModule.cs"
    }
#line 934 "StatisticsModule.cs"
    else
#line 934 "StatisticsModule.cs"
    {
#line 934 "StatisticsModule.cs"
        csharp2cuda_temp_18 = false;
#line 934 "StatisticsModule.cs"
    }
#line 934 "StatisticsModule.cs"
    bool csharp2cuda_temp_20;
#line 934 "StatisticsModule.cs"
    if (csharp2cuda_temp_18)
#line 934 "StatisticsModule.cs"
    {
#line 934 "StatisticsModule.cs"
        int csharp2cuda_temp_21 = (first)->count;
#line 934 "StatisticsModule.cs"
        int csharp2cuda_temp_22 = (second)->count;
#line 934 "StatisticsModule.cs"
        csharp2cuda_temp_20 = ((csharp2cuda_temp_21) == (csharp2cuda_temp_22));
#line 934 "StatisticsModule.cs"
    }
#line 934 "StatisticsModule.cs"
    else
#line 934 "StatisticsModule.cs"
    {
#line 934 "StatisticsModule.cs"
        csharp2cuda_temp_20 = false;
#line 934 "StatisticsModule.cs"
    }
#line 934 "StatisticsModule.cs"
    bool csharp2cuda_temp_23;
#line 934 "StatisticsModule.cs"
    if (csharp2cuda_temp_20)
#line 934 "StatisticsModule.cs"
    {
#line 934 "StatisticsModule.cs"
        csharp2cuda_temp_23 = ((((void*)(scratch))) != (((void*)(nullptr))));
#line 934 "StatisticsModule.cs"
    }
#line 934 "StatisticsModule.cs"
    else
#line 934 "StatisticsModule.cs"
    {
#line 934 "StatisticsModule.cs"
        csharp2cuda_temp_23 = false;
#line 934 "StatisticsModule.cs"
    }
#line 934 "StatisticsModule.cs"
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
#line 945 "StatisticsModule.cs"
        float left_scale = mathblocks_square_values_scale(a, distance_count, 16);
        float right_scale = mathblocks_square_values_scale(b, distance_count, 16);
        {
#line 947 "StatisticsModule.cs"
            int row = thread;
#line 947 "StatisticsModule.cs"
            while (true)
#line 947 "StatisticsModule.cs"
            {
#line 947 "StatisticsModule.cs"
                if (!(((row) < (distance_count))))
#line 947 "StatisticsModule.cs"
                    break;
                {
                    float* csharp2cuda_temp_26 = &((row_means)[row]);
#line 949 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_26) = 0.0f);
                    {
#line 950 "StatisticsModule.cs"
                        int column = 0;
#line 950 "StatisticsModule.cs"
                        while (true)
#line 950 "StatisticsModule.cs"
                        {
#line 950 "StatisticsModule.cs"
                            if (!(((column) < (distance_count))))
#line 950 "StatisticsModule.cs"
                                break;
                            {
                                float csharp2cuda_temp_28 = (a)[row];
#line 952 "StatisticsModule.cs"
                                float csharp2cuda_temp_29 = (a)[column];
#line 952 "StatisticsModule.cs"
                                float distance = fabsf(__fsub_rn(__fmul_rn(csharp2cuda_temp_28, left_scale), __fmul_rn(csharp2cuda_temp_29, left_scale)));
                                float* csharp2cuda_temp_30 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 953 "StatisticsModule.cs"
                                (*(csharp2cuda_temp_30) = distance);
                                float* csharp2cuda_temp_31 = &((row_means)[row]);
#line 954 "StatisticsModule.cs"
                                float csharp2cuda_temp_32 = *(csharp2cuda_temp_31);
#line 954 "StatisticsModule.cs"
                                (*(csharp2cuda_temp_31) = __fadd_rn(csharp2cuda_temp_32, distance));
                                float* csharp2cuda_temp_33 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 955 "StatisticsModule.cs"
                                float csharp2cuda_temp_34 = (b)[row];
#line 955 "StatisticsModule.cs"
                                float csharp2cuda_temp_35 = (b)[column];
#line 955 "StatisticsModule.cs"
                                (*(csharp2cuda_temp_33) = fabsf(__fsub_rn(__fmul_rn(csharp2cuda_temp_34, right_scale), __fmul_rn(csharp2cuda_temp_35, right_scale))));
#line 951 "StatisticsModule.cs"
                            }
#line 950 "StatisticsModule.cs"
                            int* csharp2cuda_temp_27 = &(column);
#line 950 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 950 "StatisticsModule.cs"
                        }
#line 950 "StatisticsModule.cs"
                    }
#line 957 "StatisticsModule.cs"
                    float* csharp2cuda_temp_36 = &((row_means)[row]);
#line 957 "StatisticsModule.cs"
                    float csharp2cuda_temp_37 = *(csharp2cuda_temp_36);
#line 957 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_36) = __fdiv_rn(csharp2cuda_temp_37, ((float)(distance_count))));
#line 948 "StatisticsModule.cs"
                }
#line 947 "StatisticsModule.cs"
                int* csharp2cuda_temp_24 = &(row);
#line 947 "StatisticsModule.cs"
                int csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
#line 947 "StatisticsModule.cs"
                (*(csharp2cuda_temp_24) = csharp2cuda_i32_add(csharp2cuda_temp_25, blockDim.x));
#line 947 "StatisticsModule.cs"
            }
#line 947 "StatisticsModule.cs"
        }
#line 959 "StatisticsModule.cs"
        __syncthreads();
        float left_total = 0.0f;
        float right_total = 0.0f;
        if (((thread) == (0)))
        {
            {
#line 964 "StatisticsModule.cs"
                int index = 0;
#line 964 "StatisticsModule.cs"
                while (true)
#line 964 "StatisticsModule.cs"
                {
#line 964 "StatisticsModule.cs"
                    if (!(((index) < (distance_cells))))
#line 964 "StatisticsModule.cs"
                        break;
                    float* csharp2cuda_temp_39 = &(left_total);
#line 965 "StatisticsModule.cs"
                    float csharp2cuda_temp_40 = *(csharp2cuda_temp_39);
#line 965 "StatisticsModule.cs"
                    float csharp2cuda_temp_41 = (left_distances)[index];
#line 965 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_39) = __fadd_rn(csharp2cuda_temp_40, csharp2cuda_temp_41));
#line 964 "StatisticsModule.cs"
                    int* csharp2cuda_temp_38 = &(index);
#line 964 "StatisticsModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
#line 964 "StatisticsModule.cs"
                }
#line 964 "StatisticsModule.cs"
            }
#line 966 "StatisticsModule.cs"
            float* csharp2cuda_temp_42 = &(left_total);
#line 966 "StatisticsModule.cs"
            float csharp2cuda_temp_43 = *(csharp2cuda_temp_42);
#line 966 "StatisticsModule.cs"
            (*(csharp2cuda_temp_42) = __fdiv_rn(csharp2cuda_temp_43, ((float)(csharp2cuda_i32_mul(distance_count, distance_count)))));
            float* csharp2cuda_temp_44 = &((output)->scalar_value);
#line 967 "StatisticsModule.cs"
            (*(csharp2cuda_temp_44) = left_total);
#line 963 "StatisticsModule.cs"
        }
#line 969 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
        {
            {
#line 971 "StatisticsModule.cs"
                int index = 0;
#line 971 "StatisticsModule.cs"
                while (true)
#line 971 "StatisticsModule.cs"
                {
#line 971 "StatisticsModule.cs"
                    if (!(((index) < (distance_cells))))
#line 971 "StatisticsModule.cs"
                        break;
                    float* csharp2cuda_temp_46 = &(right_total);
#line 972 "StatisticsModule.cs"
                    float csharp2cuda_temp_47 = *(csharp2cuda_temp_46);
#line 972 "StatisticsModule.cs"
                    float csharp2cuda_temp_48 = (right_distances)[index];
#line 972 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_46) = __fadd_rn(csharp2cuda_temp_47, csharp2cuda_temp_48));
#line 971 "StatisticsModule.cs"
                    int* csharp2cuda_temp_45 = &(index);
#line 971 "StatisticsModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_45));
#line 971 "StatisticsModule.cs"
                }
#line 971 "StatisticsModule.cs"
            }
#line 973 "StatisticsModule.cs"
            float* csharp2cuda_temp_49 = &(right_total);
#line 973 "StatisticsModule.cs"
            float csharp2cuda_temp_50 = *(csharp2cuda_temp_49);
#line 973 "StatisticsModule.cs"
            (*(csharp2cuda_temp_49) = __fdiv_rn(csharp2cuda_temp_50, ((float)(csharp2cuda_i32_mul(distance_count, distance_count)))));
#line 970 "StatisticsModule.cs"
        }
#line 975 "StatisticsModule.cs"
        __syncthreads();
        float left_mean = (output)->scalar_value;
        {
#line 977 "StatisticsModule.cs"
            int row = thread;
#line 977 "StatisticsModule.cs"
            while (true)
#line 977 "StatisticsModule.cs"
            {
#line 977 "StatisticsModule.cs"
                if (!(((row) < (distance_count))))
#line 977 "StatisticsModule.cs"
                    break;
                {
#line 978 "StatisticsModule.cs"
                    int column = 0;
#line 978 "StatisticsModule.cs"
                    while (true)
#line 978 "StatisticsModule.cs"
                    {
#line 978 "StatisticsModule.cs"
                        if (!(((column) < (distance_count))))
#line 978 "StatisticsModule.cs"
                            break;
                        float* csharp2cuda_temp_54 = &((left_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 979 "StatisticsModule.cs"
                        float csharp2cuda_temp_55 = *(csharp2cuda_temp_54);
                        float csharp2cuda_temp_56 = (row_means)[row];
#line 980 "StatisticsModule.cs"
                        float csharp2cuda_temp_57 = (row_means)[column];
#line 979 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_54) = __fsub_rn(csharp2cuda_temp_55, __fsub_rn(__fadd_rn(csharp2cuda_temp_56, csharp2cuda_temp_57), left_mean)));
#line 978 "StatisticsModule.cs"
                        int* csharp2cuda_temp_53 = &(column);
#line 978 "StatisticsModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_53));
#line 978 "StatisticsModule.cs"
                    }
#line 978 "StatisticsModule.cs"
                }
#line 977 "StatisticsModule.cs"
                int* csharp2cuda_temp_51 = &(row);
#line 977 "StatisticsModule.cs"
                int csharp2cuda_temp_52 = *(csharp2cuda_temp_51);
#line 977 "StatisticsModule.cs"
                (*(csharp2cuda_temp_51) = csharp2cuda_i32_add(csharp2cuda_temp_52, blockDim.x));
#line 977 "StatisticsModule.cs"
            }
#line 977 "StatisticsModule.cs"
        }
#line 981 "StatisticsModule.cs"
        __syncthreads();
        if (((thread) == (second_owner)))
#line 982 "StatisticsModule.cs"
        {
            float* csharp2cuda_temp_58 = &((output)->scalar_value);
#line 983 "StatisticsModule.cs"
            (*(csharp2cuda_temp_58) = right_total);
#line 982 "StatisticsModule.cs"
        }
#line 984 "StatisticsModule.cs"
        {
#line 984 "StatisticsModule.cs"
            int row = thread;
#line 984 "StatisticsModule.cs"
            while (true)
#line 984 "StatisticsModule.cs"
            {
#line 984 "StatisticsModule.cs"
                if (!(((row) < (distance_count))))
#line 984 "StatisticsModule.cs"
                    break;
                {
                    float* csharp2cuda_temp_61 = &((row_means)[row]);
#line 986 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_61) = 0.0f);
                    {
#line 987 "StatisticsModule.cs"
                        int column = 0;
#line 987 "StatisticsModule.cs"
                        while (true)
#line 987 "StatisticsModule.cs"
                        {
#line 987 "StatisticsModule.cs"
                            if (!(((column) < (distance_count))))
#line 987 "StatisticsModule.cs"
                                break;
                            float* csharp2cuda_temp_63 = &((row_means)[row]);
#line 988 "StatisticsModule.cs"
                            float csharp2cuda_temp_64 = *(csharp2cuda_temp_63);
#line 988 "StatisticsModule.cs"
                            float csharp2cuda_temp_65 = (right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)];
#line 988 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_63) = __fadd_rn(csharp2cuda_temp_64, csharp2cuda_temp_65));
#line 987 "StatisticsModule.cs"
                            int* csharp2cuda_temp_62 = &(column);
#line 987 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_62));
#line 987 "StatisticsModule.cs"
                        }
#line 987 "StatisticsModule.cs"
                    }
#line 989 "StatisticsModule.cs"
                    float* csharp2cuda_temp_66 = &((row_means)[row]);
#line 989 "StatisticsModule.cs"
                    float csharp2cuda_temp_67 = *(csharp2cuda_temp_66);
#line 989 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_66) = __fdiv_rn(csharp2cuda_temp_67, ((float)(distance_count))));
#line 985 "StatisticsModule.cs"
                }
#line 984 "StatisticsModule.cs"
                int* csharp2cuda_temp_59 = &(row);
#line 984 "StatisticsModule.cs"
                int csharp2cuda_temp_60 = *(csharp2cuda_temp_59);
#line 984 "StatisticsModule.cs"
                (*(csharp2cuda_temp_59) = csharp2cuda_i32_add(csharp2cuda_temp_60, blockDim.x));
#line 984 "StatisticsModule.cs"
            }
#line 984 "StatisticsModule.cs"
        }
#line 991 "StatisticsModule.cs"
        __syncthreads();
        float right_mean = (output)->scalar_value;
        {
#line 993 "StatisticsModule.cs"
            int row = thread;
#line 993 "StatisticsModule.cs"
            while (true)
#line 993 "StatisticsModule.cs"
            {
#line 993 "StatisticsModule.cs"
                if (!(((row) < (distance_count))))
#line 993 "StatisticsModule.cs"
                    break;
                {
#line 994 "StatisticsModule.cs"
                    int column = 0;
#line 994 "StatisticsModule.cs"
                    while (true)
#line 994 "StatisticsModule.cs"
                    {
#line 994 "StatisticsModule.cs"
                        if (!(((column) < (distance_count))))
#line 994 "StatisticsModule.cs"
                            break;
                        float* csharp2cuda_temp_71 = &((right_distances)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, distance_count), column)]);
#line 995 "StatisticsModule.cs"
                        float csharp2cuda_temp_72 = *(csharp2cuda_temp_71);
                        float csharp2cuda_temp_73 = (row_means)[row];
#line 996 "StatisticsModule.cs"
                        float csharp2cuda_temp_74 = (row_means)[column];
#line 995 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_71) = __fsub_rn(csharp2cuda_temp_72, __fsub_rn(__fadd_rn(csharp2cuda_temp_73, csharp2cuda_temp_74), right_mean)));
#line 994 "StatisticsModule.cs"
                        int* csharp2cuda_temp_70 = &(column);
#line 994 "StatisticsModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_70));
#line 994 "StatisticsModule.cs"
                    }
#line 994 "StatisticsModule.cs"
                }
#line 993 "StatisticsModule.cs"
                int* csharp2cuda_temp_68 = &(row);
#line 993 "StatisticsModule.cs"
                int csharp2cuda_temp_69 = *(csharp2cuda_temp_68);
#line 993 "StatisticsModule.cs"
                (*(csharp2cuda_temp_68) = csharp2cuda_i32_add(csharp2cuda_temp_69, blockDim.x));
#line 993 "StatisticsModule.cs"
            }
#line 993 "StatisticsModule.cs"
        }
#line 997 "StatisticsModule.cs"
        __syncthreads();
        float covariance_moment = 0.0f;
        float left_moment = 0.0f;
        float right_moment = 0.0f;
        if (((thread) == (0)))
#line 1001 "StatisticsModule.cs"
        {
            {
#line 1002 "StatisticsModule.cs"
                int index = 0;
#line 1002 "StatisticsModule.cs"
                while (true)
#line 1002 "StatisticsModule.cs"
                {
#line 1002 "StatisticsModule.cs"
                    if (!(((index) < (distance_cells))))
#line 1002 "StatisticsModule.cs"
                        break;
                    float* csharp2cuda_temp_76 = &(covariance_moment);
#line 1003 "StatisticsModule.cs"
                    float csharp2cuda_temp_77 = *(csharp2cuda_temp_76);
#line 1003 "StatisticsModule.cs"
                    float csharp2cuda_temp_78 = (left_distances)[index];
#line 1003 "StatisticsModule.cs"
                    float csharp2cuda_temp_79 = (right_distances)[index];
#line 1003 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_76) = __fadd_rn(csharp2cuda_temp_77, __fmul_rn(csharp2cuda_temp_78, csharp2cuda_temp_79)));
#line 1002 "StatisticsModule.cs"
                    int* csharp2cuda_temp_75 = &(index);
#line 1002 "StatisticsModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_75));
#line 1002 "StatisticsModule.cs"
                }
#line 1002 "StatisticsModule.cs"
            }
#line 1001 "StatisticsModule.cs"
        }
#line 1004 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
#line 1004 "StatisticsModule.cs"
        {
            {
#line 1005 "StatisticsModule.cs"
                int index = 0;
#line 1005 "StatisticsModule.cs"
                while (true)
#line 1005 "StatisticsModule.cs"
                {
#line 1005 "StatisticsModule.cs"
                    if (!(((index) < (distance_cells))))
#line 1005 "StatisticsModule.cs"
                        break;
                    float* csharp2cuda_temp_81 = &(left_moment);
#line 1006 "StatisticsModule.cs"
                    float csharp2cuda_temp_82 = *(csharp2cuda_temp_81);
#line 1006 "StatisticsModule.cs"
                    float csharp2cuda_temp_83 = (left_distances)[index];
#line 1006 "StatisticsModule.cs"
                    float csharp2cuda_temp_84 = (left_distances)[index];
#line 1006 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_81) = __fadd_rn(csharp2cuda_temp_82, __fmul_rn(csharp2cuda_temp_83, csharp2cuda_temp_84)));
#line 1005 "StatisticsModule.cs"
                    int* csharp2cuda_temp_80 = &(index);
#line 1005 "StatisticsModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_80));
#line 1005 "StatisticsModule.cs"
                }
#line 1005 "StatisticsModule.cs"
            }
#line 1004 "StatisticsModule.cs"
        }
#line 1007 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
#line 1007 "StatisticsModule.cs"
        {
            {
#line 1008 "StatisticsModule.cs"
                int index = 0;
#line 1008 "StatisticsModule.cs"
                while (true)
#line 1008 "StatisticsModule.cs"
                {
#line 1008 "StatisticsModule.cs"
                    if (!(((index) < (distance_cells))))
#line 1008 "StatisticsModule.cs"
                        break;
                    float* csharp2cuda_temp_86 = &(right_moment);
#line 1009 "StatisticsModule.cs"
                    float csharp2cuda_temp_87 = *(csharp2cuda_temp_86);
#line 1009 "StatisticsModule.cs"
                    float csharp2cuda_temp_88 = (right_distances)[index];
#line 1009 "StatisticsModule.cs"
                    float csharp2cuda_temp_89 = (right_distances)[index];
#line 1009 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_86) = __fadd_rn(csharp2cuda_temp_87, __fmul_rn(csharp2cuda_temp_88, csharp2cuda_temp_89)));
#line 1008 "StatisticsModule.cs"
                    int* csharp2cuda_temp_85 = &(index);
#line 1008 "StatisticsModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_85));
#line 1008 "StatisticsModule.cs"
                }
#line 1008 "StatisticsModule.cs"
            }
#line 1007 "StatisticsModule.cs"
        }
#line 1010 "StatisticsModule.cs"
        __syncthreads();
        if (((thread) == (0)))
#line 1011 "StatisticsModule.cs"
        {
            float* csharp2cuda_temp_90 = &((scratch)[0]);
#line 1012 "StatisticsModule.cs"
            (*(csharp2cuda_temp_90) = covariance_moment);
#line 1011 "StatisticsModule.cs"
        }
#line 1013 "StatisticsModule.cs"
        if (((thread) == (second_owner)))
#line 1013 "StatisticsModule.cs"
        {
            float* csharp2cuda_temp_91 = &((scratch)[1]);
#line 1014 "StatisticsModule.cs"
            (*(csharp2cuda_temp_91) = left_moment);
#line 1013 "StatisticsModule.cs"
        }
#line 1015 "StatisticsModule.cs"
        if (((thread) == (third_owner)))
#line 1015 "StatisticsModule.cs"
        {
            float* csharp2cuda_temp_92 = &((scratch)[2]);
#line 1016 "StatisticsModule.cs"
            (*(csharp2cuda_temp_92) = right_moment);
#line 1015 "StatisticsModule.cs"
        }
#line 1017 "StatisticsModule.cs"
        __syncthreads();
#line 936 "StatisticsModule.cs"
    }
#line 1020 "StatisticsModule.cs"
    if (((thread) == (0)))
    {
        switch (opcode)
#line 1022 "StatisticsModule.cs"
        {
#line 1024 "StatisticsModule.cs"
            case 0:
                {
                    int lag = 0;
                    float csharp2cuda_temp_93 = (second)->scalar_value;
#line 1027 "StatisticsModule.cs"
                    int* csharp2cuda_temp_94 = &(lag);
#line 1027 "StatisticsModule.cs"
                    bool csharp2cuda_temp_95 = mathblocks_sequence_positive_integer(csharp2cuda_temp_93, csharp2cuda_temp_94);
#line 1027 "StatisticsModule.cs"
                    bool csharp2cuda_temp_96;
#line 1027 "StatisticsModule.cs"
                    if (!((!(csharp2cuda_temp_95))))
#line 1027 "StatisticsModule.cs"
                    {
#line 1027 "StatisticsModule.cs"
                        int csharp2cuda_temp_97 = (first)->count;
#line 1027 "StatisticsModule.cs"
                        csharp2cuda_temp_96 = ((lag) >= (csharp2cuda_temp_97));
#line 1027 "StatisticsModule.cs"
                    }
#line 1027 "StatisticsModule.cs"
                    else
#line 1027 "StatisticsModule.cs"
                    {
#line 1027 "StatisticsModule.cs"
                        csharp2cuda_temp_96 = true;
#line 1027 "StatisticsModule.cs"
                    }
#line 1027 "StatisticsModule.cs"
                    if (csharp2cuda_temp_96)
                    {
                        int* csharp2cuda_temp_98 = &((output)->valid);
#line 1029 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_98) = 0);
                        break;
#line 1028 "StatisticsModule.cs"
                    }
#line 1032 "StatisticsModule.cs"
                    int csharp2cuda_temp_99 = (first)->count;
#line 1032 "StatisticsModule.cs"
                    int count = csharp2cuda_i32_sub(csharp2cuda_temp_99, lag);
                    float* csharp2cuda_temp_100 = &((output)->scalar_value);
#line 1033 "StatisticsModule.cs"
                    float csharp2cuda_temp_101 = mathblocks_statistics_pearson(a, csharp2cuda_pointer_add(a, lag), count);
#line 1033 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_100) = csharp2cuda_temp_101);
                    break;
#line 1025 "StatisticsModule.cs"
                }
#line 1036 "StatisticsModule.cs"
            case 1:
#line 1036 "StatisticsModule.cs"
            case 18:
#line 1036 "StatisticsModule.cs"
                {
#line 1040 "StatisticsModule.cs"
                    int csharp2cuda_temp_102 = (first)->count;
                    float csharp2cuda_temp_103 = (second)->scalar_value;
#line 1043 "StatisticsModule.cs"
                    float* csharp2cuda_temp_104 = &((output)->scalar_value);
#line 1038 "StatisticsModule.cs"
                    bool csharp2cuda_temp_105 = mathblocks_statistics_moment_value(a, csharp2cuda_temp_102, csharp2cuda_temp_103, ((opcode) == (1)), csharp2cuda_temp_104);
#line 1038 "StatisticsModule.cs"
                    if ((!(csharp2cuda_temp_105)))
#line 1038 "StatisticsModule.cs"
                    {
#line 1044 "StatisticsModule.cs"
                        int* csharp2cuda_temp_106 = &((output)->valid);
#line 1044 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_106) = 0);
#line 1038 "StatisticsModule.cs"
                    }
#line 1045 "StatisticsModule.cs"
                    break;
#line 1036 "StatisticsModule.cs"
                }
#line 1046 "StatisticsModule.cs"
            case 2:
                {
                    int rows = (first)->rows;
                    int columns = (first)->columns;
                    bool csharp2cuda_temp_107 = mathblocks_sequence_set_matrix_shape(output, columns, columns);
#line 1050 "StatisticsModule.cs"
                    if ((!(csharp2cuda_temp_107)))
#line 1050 "StatisticsModule.cs"
                    {
                        break;
#line 1050 "StatisticsModule.cs"
                    }
#line 1053 "StatisticsModule.cs"
                    bool csharp2cuda_temp_108;
#line 1053 "StatisticsModule.cs"
                    if (((columns) > (0)))
#line 1053 "StatisticsModule.cs"
                    {
#line 1053 "StatisticsModule.cs"
                        bool csharp2cuda_temp_109;
#line 1053 "StatisticsModule.cs"
                        if (!(((rows) <= (0))))
#line 1053 "StatisticsModule.cs"
                        {
#line 1053 "StatisticsModule.cs"
                            csharp2cuda_temp_109 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 1053 "StatisticsModule.cs"
                        }
#line 1053 "StatisticsModule.cs"
                        else
#line 1053 "StatisticsModule.cs"
                        {
#line 1053 "StatisticsModule.cs"
                            csharp2cuda_temp_109 = true;
#line 1053 "StatisticsModule.cs"
                        }
#line 1053 "StatisticsModule.cs"
                        csharp2cuda_temp_108 = csharp2cuda_temp_109;
#line 1053 "StatisticsModule.cs"
                    }
#line 1053 "StatisticsModule.cs"
                    else
#line 1053 "StatisticsModule.cs"
                    {
#line 1053 "StatisticsModule.cs"
                        csharp2cuda_temp_108 = false;
#line 1053 "StatisticsModule.cs"
                    }
#line 1053 "StatisticsModule.cs"
                    if (csharp2cuda_temp_108)
                    {
                        int* csharp2cuda_temp_110 = &((output)->valid);
#line 1055 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_110) = 0);
                        break;
#line 1054 "StatisticsModule.cs"
                    }
#line 1058 "StatisticsModule.cs"
                    {
#line 1058 "StatisticsModule.cs"
                        int column = 0;
#line 1058 "StatisticsModule.cs"
                        while (true)
#line 1058 "StatisticsModule.cs"
                        {
#line 1058 "StatisticsModule.cs"
                            if (!(((column) < (columns))))
#line 1058 "StatisticsModule.cs"
                                break;
                            float* csharp2cuda_temp_112 = &((scratch)[column]);
#line 1059 "StatisticsModule.cs"
                            float csharp2cuda_temp_113 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_MeanColumn_a9f688205c175ae6(a, rows, columns, column);
#line 1059 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_112) = csharp2cuda_temp_113);
#line 1058 "StatisticsModule.cs"
                            int* csharp2cuda_temp_111 = &(column);
#line 1058 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_111));
#line 1058 "StatisticsModule.cs"
                        }
#line 1058 "StatisticsModule.cs"
                    }
#line 1060 "StatisticsModule.cs"
                    {
#line 1060 "StatisticsModule.cs"
                        int left = 0;
#line 1060 "StatisticsModule.cs"
                        while (true)
#line 1060 "StatisticsModule.cs"
                        {
#line 1060 "StatisticsModule.cs"
                            if (!(((left) < (columns))))
#line 1060 "StatisticsModule.cs"
                                break;
                            {
                                {
#line 1062 "StatisticsModule.cs"
                                    int right = left;
#line 1062 "StatisticsModule.cs"
                                    while (true)
#line 1062 "StatisticsModule.cs"
                                    {
#line 1062 "StatisticsModule.cs"
                                        if (!(((right) < (columns))))
#line 1062 "StatisticsModule.cs"
                                            break;
                                        {
#line 1065 "StatisticsModule.cs"
                                            float csharp2cuda_temp_116 = (scratch)[left];
#line 1065 "StatisticsModule.cs"
                                            float csharp2cuda_temp_117 = (scratch)[right];
#line 1064 "StatisticsModule.cs"
                                            float covariance = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_ScaledCovarianceAbout_6e453b632482f99b(csharp2cuda_pointer_add(a, left), csharp2cuda_pointer_add(a, right), rows, columns, csharp2cuda_temp_116, csharp2cuda_temp_117);
#line 1066 "StatisticsModule.cs"
                                            float* csharp2cuda_temp_118 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left, columns), right)]);
#line 1066 "StatisticsModule.cs"
                                            (*(csharp2cuda_temp_118) = covariance);
                                            float* csharp2cuda_temp_119 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(right, columns), left)]);
#line 1067 "StatisticsModule.cs"
                                            (*(csharp2cuda_temp_119) = covariance);
                                            if ((!(isfinite(covariance))))
#line 1068 "StatisticsModule.cs"
                                            {
#line 1068 "StatisticsModule.cs"
                                                int* csharp2cuda_temp_120 = &((output)->valid);
#line 1068 "StatisticsModule.cs"
                                                (*(csharp2cuda_temp_120) = 0);
#line 1068 "StatisticsModule.cs"
                                            }
#line 1063 "StatisticsModule.cs"
                                        }
#line 1062 "StatisticsModule.cs"
                                        int* csharp2cuda_temp_115 = &(right);
#line 1062 "StatisticsModule.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_115));
#line 1062 "StatisticsModule.cs"
                                    }
#line 1062 "StatisticsModule.cs"
                                }
#line 1061 "StatisticsModule.cs"
                            }
#line 1060 "StatisticsModule.cs"
                            int* csharp2cuda_temp_114 = &(left);
#line 1060 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_114));
#line 1060 "StatisticsModule.cs"
                        }
#line 1060 "StatisticsModule.cs"
                    }
#line 1071 "StatisticsModule.cs"
                    break;
#line 1047 "StatisticsModule.cs"
                }
#line 1073 "StatisticsModule.cs"
            case 3:
                {
                    int count = (first)->count;
                    bool csharp2cuda_temp_121;
#line 1076 "StatisticsModule.cs"
                    if (!(((count) <= (0))))
#line 1076 "StatisticsModule.cs"
                    {
#line 1076 "StatisticsModule.cs"
                        int csharp2cuda_temp_122 = (second)->count;
#line 1076 "StatisticsModule.cs"
                        csharp2cuda_temp_121 = ((count) != (csharp2cuda_temp_122));
#line 1076 "StatisticsModule.cs"
                    }
#line 1076 "StatisticsModule.cs"
                    else
#line 1076 "StatisticsModule.cs"
                    {
#line 1076 "StatisticsModule.cs"
                        csharp2cuda_temp_121 = true;
#line 1076 "StatisticsModule.cs"
                    }
#line 1076 "StatisticsModule.cs"
                    bool csharp2cuda_temp_123;
#line 1076 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_121))
#line 1076 "StatisticsModule.cs"
                    {
#line 1076 "StatisticsModule.cs"
                        csharp2cuda_temp_123 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 1076 "StatisticsModule.cs"
                    }
#line 1076 "StatisticsModule.cs"
                    else
#line 1076 "StatisticsModule.cs"
                    {
#line 1076 "StatisticsModule.cs"
                        csharp2cuda_temp_123 = true;
#line 1076 "StatisticsModule.cs"
                    }
#line 1076 "StatisticsModule.cs"
                    if (csharp2cuda_temp_123)
                    {
                        int* csharp2cuda_temp_124 = &((output)->valid);
#line 1078 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_124) = 0);
                        break;
#line 1077 "StatisticsModule.cs"
                    }
#line 1081 "StatisticsModule.cs"
                    float covariance_square = (scratch)[0];
                    float left_variance_square = (scratch)[1];
                    float right_variance_square = (scratch)[2];
                    float* csharp2cuda_temp_125 = &(covariance_square);
#line 1084 "StatisticsModule.cs"
                    float csharp2cuda_temp_126 = *(csharp2cuda_temp_125);
#line 1084 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_125) = __fdiv_rn(csharp2cuda_temp_126, ((float)(csharp2cuda_i32_mul(count, count)))));
                    float* csharp2cuda_temp_127 = &(left_variance_square);
#line 1085 "StatisticsModule.cs"
                    float csharp2cuda_temp_128 = *(csharp2cuda_temp_127);
#line 1085 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_127) = __fdiv_rn(csharp2cuda_temp_128, ((float)(csharp2cuda_i32_mul(count, count)))));
                    float* csharp2cuda_temp_129 = &(right_variance_square);
#line 1086 "StatisticsModule.cs"
                    float csharp2cuda_temp_130 = *(csharp2cuda_temp_129);
#line 1086 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_129) = __fdiv_rn(csharp2cuda_temp_130, ((float)(csharp2cuda_i32_mul(count, count)))));
                    float* csharp2cuda_temp_131 = &((output)->scalar_value);
#line 1087 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_131) = mathblocks_statistics_distance_correlation_value(covariance_square, left_variance_square, right_variance_square));
#line 1089 "StatisticsModule.cs"
                    break;
#line 1074 "StatisticsModule.cs"
                }
#line 1091 "StatisticsModule.cs"
            case 4:
                {
                    int csharp2cuda_temp_132 = (second)->count;
#line 1093 "StatisticsModule.cs"
                    bool csharp2cuda_temp_133 = mathblocks_sequence_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_132, 1));
#line 1093 "StatisticsModule.cs"
                    if ((!(csharp2cuda_temp_133)))
#line 1093 "StatisticsModule.cs"
                    {
                        break;
#line 1093 "StatisticsModule.cs"
                    }
#line 1095 "StatisticsModule.cs"
                    {
#line 1095 "StatisticsModule.cs"
                        int index = 1;
#line 1095 "StatisticsModule.cs"
                        while (true)
#line 1095 "StatisticsModule.cs"
                        {
#line 1095 "StatisticsModule.cs"
                            int csharp2cuda_temp_135 = (second)->count;
#line 1095 "StatisticsModule.cs"
                            if (!(((index) < (csharp2cuda_temp_135))))
#line 1095 "StatisticsModule.cs"
                                break;
                            {
                                float csharp2cuda_temp_136 = (b)[index];
#line 1097 "StatisticsModule.cs"
                                float csharp2cuda_temp_137 = (b)[csharp2cuda_i32_sub(index, 1)];
#line 1097 "StatisticsModule.cs"
                                if (((csharp2cuda_temp_136) <= (csharp2cuda_temp_137)))
                                {
                                    int* csharp2cuda_temp_138 = &((output)->valid);
#line 1099 "StatisticsModule.cs"
                                    (*(csharp2cuda_temp_138) = 0);
                                    break;
#line 1098 "StatisticsModule.cs"
                                }
#line 1096 "StatisticsModule.cs"
                            }
#line 1095 "StatisticsModule.cs"
                            int* csharp2cuda_temp_134 = &(index);
#line 1095 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_134));
#line 1095 "StatisticsModule.cs"
                        }
#line 1095 "StatisticsModule.cs"
                    }
#line 1103 "StatisticsModule.cs"
                    {
#line 1103 "StatisticsModule.cs"
                        int index = 0;
#line 1103 "StatisticsModule.cs"
                        while (true)
#line 1103 "StatisticsModule.cs"
                        {
#line 1103 "StatisticsModule.cs"
                            bool csharp2cuda_temp_140 = (output)->valid;
#line 1103 "StatisticsModule.cs"
                            bool csharp2cuda_temp_141;
#line 1103 "StatisticsModule.cs"
                            if (csharp2cuda_temp_140)
#line 1103 "StatisticsModule.cs"
                            {
#line 1103 "StatisticsModule.cs"
                                int csharp2cuda_temp_142 = (output)->count;
#line 1103 "StatisticsModule.cs"
                                csharp2cuda_temp_141 = ((index) < (csharp2cuda_temp_142));
#line 1103 "StatisticsModule.cs"
                            }
#line 1103 "StatisticsModule.cs"
                            else
#line 1103 "StatisticsModule.cs"
                            {
#line 1103 "StatisticsModule.cs"
                                csharp2cuda_temp_141 = false;
#line 1103 "StatisticsModule.cs"
                            }
#line 1103 "StatisticsModule.cs"
                            if (!(csharp2cuda_temp_141))
#line 1103 "StatisticsModule.cs"
                                break;
                            float* csharp2cuda_temp_143 = &((result)[index]);
#line 1104 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_143) = 0.0f);
#line 1103 "StatisticsModule.cs"
                            int* csharp2cuda_temp_139 = &(index);
#line 1103 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_139));
#line 1103 "StatisticsModule.cs"
                        }
#line 1103 "StatisticsModule.cs"
                    }
#line 1105 "StatisticsModule.cs"
                    {
#line 1105 "StatisticsModule.cs"
                        int value_index = 0;
#line 1105 "StatisticsModule.cs"
                        while (true)
#line 1105 "StatisticsModule.cs"
                        {
#line 1105 "StatisticsModule.cs"
                            bool csharp2cuda_temp_145 = (output)->valid;
#line 1105 "StatisticsModule.cs"
                            bool csharp2cuda_temp_146;
#line 1105 "StatisticsModule.cs"
                            if (csharp2cuda_temp_145)
#line 1105 "StatisticsModule.cs"
                            {
#line 1105 "StatisticsModule.cs"
                                int csharp2cuda_temp_147 = (first)->count;
#line 1105 "StatisticsModule.cs"
                                csharp2cuda_temp_146 = ((value_index) < (csharp2cuda_temp_147));
#line 1105 "StatisticsModule.cs"
                            }
#line 1105 "StatisticsModule.cs"
                            else
#line 1105 "StatisticsModule.cs"
                            {
#line 1105 "StatisticsModule.cs"
                                csharp2cuda_temp_146 = false;
#line 1105 "StatisticsModule.cs"
                            }
#line 1105 "StatisticsModule.cs"
                            if (!(csharp2cuda_temp_146))
#line 1105 "StatisticsModule.cs"
                                break;
                            {
                                int lower = 0;
                                int upper = (second)->count;
                                while (true)
#line 1109 "StatisticsModule.cs"
                                {
#line 1109 "StatisticsModule.cs"
                                    if (!(((lower) < (upper))))
#line 1109 "StatisticsModule.cs"
                                        break;
                                    {
                                        int csharp2cuda_temp_148 = csharp2cuda_i32_div(csharp2cuda_i32_sub(upper, lower), 2);
#line 1111 "StatisticsModule.cs"
                                        int middle = csharp2cuda_i32_add(lower, csharp2cuda_temp_148);
                                        float csharp2cuda_temp_149 = (a)[value_index];
#line 1112 "StatisticsModule.cs"
                                        float csharp2cuda_temp_150 = (b)[middle];
#line 1112 "StatisticsModule.cs"
                                        if (((csharp2cuda_temp_149) <= (csharp2cuda_temp_150)))
#line 1112 "StatisticsModule.cs"
                                        {
                                            int* csharp2cuda_temp_151 = &(upper);
#line 1113 "StatisticsModule.cs"
                                            (*(csharp2cuda_temp_151) = middle);
#line 1112 "StatisticsModule.cs"
                                        }
#line 1112 "StatisticsModule.cs"
                                        else
#line 1112 "StatisticsModule.cs"
                                        {
#line 1115 "StatisticsModule.cs"
                                            int* csharp2cuda_temp_152 = &(lower);
#line 1115 "StatisticsModule.cs"
                                            (*(csharp2cuda_temp_152) = csharp2cuda_i32_add(middle, 1));
#line 1112 "StatisticsModule.cs"
                                        }
#line 1110 "StatisticsModule.cs"
                                    }
#line 1109 "StatisticsModule.cs"
                                }
#line 1117 "StatisticsModule.cs"
                                float* csharp2cuda_temp_153 = &((result)[lower]);
#line 1117 "StatisticsModule.cs"
                                float csharp2cuda_temp_154 = *(csharp2cuda_temp_153);
#line 1117 "StatisticsModule.cs"
                                (*(csharp2cuda_temp_153) = __fadd_rn(csharp2cuda_temp_154, 1.0f));
#line 1106 "StatisticsModule.cs"
                            }
#line 1105 "StatisticsModule.cs"
                            int* csharp2cuda_temp_144 = &(value_index);
#line 1105 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_144));
#line 1105 "StatisticsModule.cs"
                        }
#line 1105 "StatisticsModule.cs"
                    }
#line 1119 "StatisticsModule.cs"
                    break;
#line 1092 "StatisticsModule.cs"
                }
#line 1121 "StatisticsModule.cs"
            case 5:
                {
                    int csharp2cuda_temp_155 = (first)->count;
#line 1123 "StatisticsModule.cs"
                    bool csharp2cuda_temp_156;
#line 1123 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_155) <= (0))))
#line 1123 "StatisticsModule.cs"
                    {
#line 1123 "StatisticsModule.cs"
                        csharp2cuda_temp_156 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 1123 "StatisticsModule.cs"
                    }
#line 1123 "StatisticsModule.cs"
                    else
#line 1123 "StatisticsModule.cs"
                    {
#line 1123 "StatisticsModule.cs"
                        csharp2cuda_temp_156 = true;
#line 1123 "StatisticsModule.cs"
                    }
#line 1123 "StatisticsModule.cs"
                    if (csharp2cuda_temp_156)
                    {
                        int* csharp2cuda_temp_157 = &((output)->valid);
#line 1125 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_157) = 0);
                        break;
#line 1124 "StatisticsModule.cs"
                    }
#line 1128 "StatisticsModule.cs"
                    int csharp2cuda_temp_158 = (first)->count;
#line 1128 "StatisticsModule.cs"
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_158, scratch, false);
                    float* csharp2cuda_temp_159 = &((output)->scalar_value);
                    int csharp2cuda_temp_160 = (first)->count;
#line 1130 "StatisticsModule.cs"
                    float csharp2cuda_temp_161 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_160, 0.75f);
                    int csharp2cuda_temp_162 = (first)->count;
#line 1131 "StatisticsModule.cs"
                    float csharp2cuda_temp_163 = mathblocks_statistics_sorted_quantile(scratch, csharp2cuda_temp_162, 0.25f);
#line 1129 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_159) = __fsub_rn(csharp2cuda_temp_161, csharp2cuda_temp_163));
#line 1132 "StatisticsModule.cs"
                    break;
#line 1122 "StatisticsModule.cs"
                }
#line 1134 "StatisticsModule.cs"
            case 6:
                {
                    int csharp2cuda_temp_164 = (first)->count;
#line 1136 "StatisticsModule.cs"
                    int csharp2cuda_temp_165 = (second)->count;
#line 1136 "StatisticsModule.cs"
                    bool csharp2cuda_temp_166;
#line 1136 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_164) != (csharp2cuda_temp_165))))
#line 1136 "StatisticsModule.cs"
                    {
#line 1136 "StatisticsModule.cs"
                        int csharp2cuda_temp_167 = (first)->count;
#line 1136 "StatisticsModule.cs"
                        bool csharp2cuda_temp_168;
#line 1136 "StatisticsModule.cs"
                        if (((csharp2cuda_temp_167) > (24)))
#line 1136 "StatisticsModule.cs"
                        {
#line 1136 "StatisticsModule.cs"
                            csharp2cuda_temp_168 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 1136 "StatisticsModule.cs"
                        }
#line 1136 "StatisticsModule.cs"
                        else
#line 1136 "StatisticsModule.cs"
                        {
#line 1136 "StatisticsModule.cs"
                            csharp2cuda_temp_168 = false;
#line 1136 "StatisticsModule.cs"
                        }
#line 1136 "StatisticsModule.cs"
                        csharp2cuda_temp_166 = csharp2cuda_temp_168;
#line 1136 "StatisticsModule.cs"
                    }
#line 1136 "StatisticsModule.cs"
                    else
#line 1136 "StatisticsModule.cs"
                    {
#line 1136 "StatisticsModule.cs"
                        csharp2cuda_temp_166 = true;
#line 1136 "StatisticsModule.cs"
                    }
#line 1136 "StatisticsModule.cs"
                    if (csharp2cuda_temp_166)
                    {
                        int* csharp2cuda_temp_169 = &((output)->valid);
#line 1138 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_169) = 0);
                        break;
#line 1137 "StatisticsModule.cs"
                    }
#line 1141 "StatisticsModule.cs"
                    bool finite_operands = true;
                    {
#line 1142 "StatisticsModule.cs"
                        int index = 0;
#line 1142 "StatisticsModule.cs"
                        while (true)
#line 1142 "StatisticsModule.cs"
                        {
#line 1142 "StatisticsModule.cs"
                            int csharp2cuda_temp_171 = (first)->count;
#line 1142 "StatisticsModule.cs"
                            if (!(((index) < (csharp2cuda_temp_171))))
#line 1142 "StatisticsModule.cs"
                                break;
                            bool* csharp2cuda_temp_172 = &(finite_operands);
#line 1143 "StatisticsModule.cs"
                            bool csharp2cuda_temp_173;
#line 1143 "StatisticsModule.cs"
                            if (finite_operands)
#line 1143 "StatisticsModule.cs"
                            {
#line 1143 "StatisticsModule.cs"
                                float csharp2cuda_temp_174 = (a)[index];
#line 1143 "StatisticsModule.cs"
                                csharp2cuda_temp_173 = isfinite(csharp2cuda_temp_174);
#line 1143 "StatisticsModule.cs"
                            }
#line 1143 "StatisticsModule.cs"
                            else
#line 1143 "StatisticsModule.cs"
                            {
#line 1143 "StatisticsModule.cs"
                                csharp2cuda_temp_173 = false;
#line 1143 "StatisticsModule.cs"
                            }
#line 1143 "StatisticsModule.cs"
                            bool csharp2cuda_temp_175;
#line 1143 "StatisticsModule.cs"
                            if (csharp2cuda_temp_173)
#line 1143 "StatisticsModule.cs"
                            {
#line 1143 "StatisticsModule.cs"
                                float csharp2cuda_temp_176 = (b)[index];
#line 1143 "StatisticsModule.cs"
                                csharp2cuda_temp_175 = isfinite(csharp2cuda_temp_176);
#line 1143 "StatisticsModule.cs"
                            }
#line 1143 "StatisticsModule.cs"
                            else
#line 1143 "StatisticsModule.cs"
                            {
#line 1143 "StatisticsModule.cs"
                                csharp2cuda_temp_175 = false;
#line 1143 "StatisticsModule.cs"
                            }
#line 1143 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_172) = csharp2cuda_temp_175);
#line 1142 "StatisticsModule.cs"
                            int* csharp2cuda_temp_170 = &(index);
#line 1142 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_170));
#line 1142 "StatisticsModule.cs"
                        }
#line 1142 "StatisticsModule.cs"
                    }
#line 1144 "StatisticsModule.cs"
                    bool csharp2cuda_temp_177;
#line 1144 "StatisticsModule.cs"
                    if (!((!(finite_operands))))
#line 1144 "StatisticsModule.cs"
                    {
                        int csharp2cuda_temp_178 = (first)->count;
#line 1145 "StatisticsModule.cs"
                        float* csharp2cuda_temp_179 = &((output)->scalar_value);
#line 1145 "StatisticsModule.cs"
                        bool csharp2cuda_temp_180 = mathblocks_statistics_kendall_value(a, b, csharp2cuda_temp_178, scratch, 1, csharp2cuda_temp_179);
#line 1144 "StatisticsModule.cs"
                        csharp2cuda_temp_177 = (!(csharp2cuda_temp_180));
#line 1144 "StatisticsModule.cs"
                    }
#line 1144 "StatisticsModule.cs"
                    else
#line 1144 "StatisticsModule.cs"
                    {
#line 1144 "StatisticsModule.cs"
                        csharp2cuda_temp_177 = true;
#line 1144 "StatisticsModule.cs"
                    }
#line 1144 "StatisticsModule.cs"
                    if (csharp2cuda_temp_177)
#line 1144 "StatisticsModule.cs"
                    {
#line 1146 "StatisticsModule.cs"
                        int* csharp2cuda_temp_181 = &((output)->valid);
#line 1146 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_181) = 0);
#line 1144 "StatisticsModule.cs"
                    }
#line 1147 "StatisticsModule.cs"
                    break;
#line 1135 "StatisticsModule.cs"
                }
#line 1149 "StatisticsModule.cs"
            case 7:
#line 1149 "StatisticsModule.cs"
            case 8:
#line 1149 "StatisticsModule.cs"
            case 9:
#line 1149 "StatisticsModule.cs"
            case 11:
#line 1149 "StatisticsModule.cs"
            case 12:
#line 1149 "StatisticsModule.cs"
            case 20:
#line 1155 "StatisticsModule.cs"
                {
                    int csharp2cuda_temp_182 = (first)->count;
#line 1156 "StatisticsModule.cs"
                    bool csharp2cuda_temp_183;
#line 1156 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_182) <= (0))))
#line 1156 "StatisticsModule.cs"
                    {
#line 1156 "StatisticsModule.cs"
                        int csharp2cuda_temp_184 = (first)->count;
#line 1156 "StatisticsModule.cs"
                        int csharp2cuda_temp_185 = (second)->count;
#line 1156 "StatisticsModule.cs"
                        csharp2cuda_temp_183 = ((csharp2cuda_temp_184) != (csharp2cuda_temp_185));
#line 1156 "StatisticsModule.cs"
                    }
#line 1156 "StatisticsModule.cs"
                    else
#line 1156 "StatisticsModule.cs"
                    {
#line 1156 "StatisticsModule.cs"
                        csharp2cuda_temp_183 = true;
#line 1156 "StatisticsModule.cs"
                    }
#line 1156 "StatisticsModule.cs"
                    if (csharp2cuda_temp_183)
                    {
                        int* csharp2cuda_temp_186 = &((output)->valid);
#line 1158 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_186) = 0);
                        break;
#line 1157 "StatisticsModule.cs"
                    }
#line 1161 "StatisticsModule.cs"
                    bool csharp2cuda_temp_187;
#line 1161 "StatisticsModule.cs"
                    if (!(((opcode) == (12))))
#line 1161 "StatisticsModule.cs"
                    {
#line 1161 "StatisticsModule.cs"
                        csharp2cuda_temp_187 = ((opcode) == (20));
#line 1161 "StatisticsModule.cs"
                    }
#line 1161 "StatisticsModule.cs"
                    else
#line 1161 "StatisticsModule.cs"
                    {
#line 1161 "StatisticsModule.cs"
                        csharp2cuda_temp_187 = true;
#line 1161 "StatisticsModule.cs"
                    }
#line 1161 "StatisticsModule.cs"
                    if (csharp2cuda_temp_187)
                    {
                        int csharp2cuda_temp_188 = (first)->count;
#line 1163 "StatisticsModule.cs"
                        float covariance = mathblocks_statistics_population_covariance(a, b, csharp2cuda_temp_188);
                        float* csharp2cuda_temp_189 = &((output)->scalar_value);
#line 1164 "StatisticsModule.cs"
                        float csharp2cuda_temp_190;
#line 1164 "StatisticsModule.cs"
                        if (((opcode) == (12)))
#line 1164 "StatisticsModule.cs"
                        {
#line 1164 "StatisticsModule.cs"
                            csharp2cuda_temp_190 = covariance;
#line 1164 "StatisticsModule.cs"
                        }
#line 1164 "StatisticsModule.cs"
                        else
#line 1164 "StatisticsModule.cs"
                        {
#line 1166 "StatisticsModule.cs"
                            int csharp2cuda_temp_191 = (first)->count;
#line 1166 "StatisticsModule.cs"
                            int csharp2cuda_temp_192 = (first)->count;
#line 1164 "StatisticsModule.cs"
                            csharp2cuda_temp_190 = __fdiv_rn(__fmul_rn(covariance, ((float)(csharp2cuda_temp_191))), __fsub_rn(((float)(csharp2cuda_temp_192)), 1.0f));
#line 1164 "StatisticsModule.cs"
                        }
#line 1164 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_189) = csharp2cuda_temp_190);
#line 1162 "StatisticsModule.cs"
                    }
#line 1161 "StatisticsModule.cs"
                    else
#line 1161 "StatisticsModule.cs"
                    {
#line 1168 "StatisticsModule.cs"
                        if (((opcode) == (9)))
                        {
                            float* csharp2cuda_temp_193 = &((output)->scalar_value);
#line 1170 "StatisticsModule.cs"
                            int csharp2cuda_temp_194 = (first)->count;
#line 1170 "StatisticsModule.cs"
                            float csharp2cuda_temp_195 = mathblocks_statistics_linear_slope(a, b, csharp2cuda_temp_194);
#line 1170 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_193) = csharp2cuda_temp_195);
#line 1169 "StatisticsModule.cs"
                        }
#line 1168 "StatisticsModule.cs"
                        else
#line 1168 "StatisticsModule.cs"
                        {
#line 1172 "StatisticsModule.cs"
                            if (((opcode) == (7)))
                            {
                                float* csharp2cuda_temp_196 = &((output)->scalar_value);
#line 1174 "StatisticsModule.cs"
                                int csharp2cuda_temp_197 = (first)->count;
#line 1174 "StatisticsModule.cs"
                                float csharp2cuda_temp_198 = mathblocks_statistics_linear_intercept(a, b, csharp2cuda_temp_197);
#line 1174 "StatisticsModule.cs"
                                (*(csharp2cuda_temp_196) = csharp2cuda_temp_198);
#line 1173 "StatisticsModule.cs"
                            }
#line 1172 "StatisticsModule.cs"
                            else
#line 1177 "StatisticsModule.cs"
                            {
                                int csharp2cuda_temp_199 = (first)->count;
#line 1178 "StatisticsModule.cs"
                                float correlation = mathblocks_statistics_pearson(a, b, csharp2cuda_temp_199);
                                float* csharp2cuda_temp_200 = &((output)->scalar_value);
#line 1179 "StatisticsModule.cs"
                                float csharp2cuda_temp_201;
#line 1179 "StatisticsModule.cs"
                                if (((opcode) == (8)))
#line 1179 "StatisticsModule.cs"
                                {
#line 1179 "StatisticsModule.cs"
                                    csharp2cuda_temp_201 = __fmul_rn(correlation, correlation);
#line 1179 "StatisticsModule.cs"
                                }
#line 1179 "StatisticsModule.cs"
                                else
#line 1179 "StatisticsModule.cs"
                                {
#line 1179 "StatisticsModule.cs"
                                    csharp2cuda_temp_201 = correlation;
#line 1179 "StatisticsModule.cs"
                                }
#line 1179 "StatisticsModule.cs"
                                (*(csharp2cuda_temp_200) = csharp2cuda_temp_201);
#line 1177 "StatisticsModule.cs"
                            }
#line 1168 "StatisticsModule.cs"
                        }
#line 1161 "StatisticsModule.cs"
                    }
#line 1181 "StatisticsModule.cs"
                    break;
#line 1155 "StatisticsModule.cs"
                }
#line 1183 "StatisticsModule.cs"
            case 10:
                {
                    int csharp2cuda_temp_202 = (first)->count;
#line 1185 "StatisticsModule.cs"
                    bool csharp2cuda_temp_203;
#line 1185 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_202) <= (0))))
#line 1185 "StatisticsModule.cs"
                    {
#line 1185 "StatisticsModule.cs"
                        csharp2cuda_temp_203 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 1185 "StatisticsModule.cs"
                    }
#line 1185 "StatisticsModule.cs"
                    else
#line 1185 "StatisticsModule.cs"
                    {
#line 1185 "StatisticsModule.cs"
                        csharp2cuda_temp_203 = true;
#line 1185 "StatisticsModule.cs"
                    }
#line 1185 "StatisticsModule.cs"
                    if (csharp2cuda_temp_203)
                    {
                        int* csharp2cuda_temp_204 = &((output)->valid);
#line 1187 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_204) = 0);
                        break;
#line 1186 "StatisticsModule.cs"
                    }
#line 1190 "StatisticsModule.cs"
                    float* sorted = scratch;
                    int csharp2cuda_temp_205 = (first)->count;
#line 1191 "StatisticsModule.cs"
                    float* deviations = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_205);
                    int csharp2cuda_temp_206 = (first)->count;
#line 1192 "StatisticsModule.cs"
                    mathblocks_statistics_sort_copy(a, csharp2cuda_temp_206, sorted, false);
                    int csharp2cuda_temp_207 = (first)->count;
#line 1193 "StatisticsModule.cs"
                    float median = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_207, 0.5f);
                    {
#line 1194 "StatisticsModule.cs"
                        int index = 0;
#line 1194 "StatisticsModule.cs"
                        while (true)
#line 1194 "StatisticsModule.cs"
                        {
#line 1194 "StatisticsModule.cs"
                            int csharp2cuda_temp_209 = (first)->count;
#line 1194 "StatisticsModule.cs"
                            if (!(((index) < (csharp2cuda_temp_209))))
#line 1194 "StatisticsModule.cs"
                                break;
                            float* csharp2cuda_temp_210 = &((deviations)[index]);
#line 1195 "StatisticsModule.cs"
                            float csharp2cuda_temp_211 = (a)[index];
#line 1195 "StatisticsModule.cs"
                            (*(csharp2cuda_temp_210) = fabsf(__fsub_rn(csharp2cuda_temp_211, median)));
#line 1194 "StatisticsModule.cs"
                            int* csharp2cuda_temp_208 = &(index);
#line 1194 "StatisticsModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_208));
#line 1194 "StatisticsModule.cs"
                        }
#line 1194 "StatisticsModule.cs"
                    }
#line 1196 "StatisticsModule.cs"
                    int csharp2cuda_temp_212 = (first)->count;
#line 1196 "StatisticsModule.cs"
                    mathblocks_statistics_sort_copy(deviations, csharp2cuda_temp_212, sorted, false);
                    float* csharp2cuda_temp_213 = &((output)->scalar_value);
#line 1197 "StatisticsModule.cs"
                    int csharp2cuda_temp_214 = (first)->count;
#line 1197 "StatisticsModule.cs"
                    float csharp2cuda_temp_215 = mathblocks_statistics_sorted_quantile(sorted, csharp2cuda_temp_214, 0.5f);
#line 1197 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_213) = csharp2cuda_temp_215);
                    break;
#line 1184 "StatisticsModule.cs"
                }
#line 1200 "StatisticsModule.cs"
            case 13:
#line 1200 "StatisticsModule.cs"
            case 14:
#line 1200 "StatisticsModule.cs"
                {
#line 1204 "StatisticsModule.cs"
                    int csharp2cuda_temp_216 = (first)->count;
#line 1206 "StatisticsModule.cs"
                    float* csharp2cuda_temp_217 = &((output)->scalar_value);
#line 1202 "StatisticsModule.cs"
                    bool csharp2cuda_temp_218 = mathblocks_statistics_shape_moment_value(a, csharp2cuda_temp_216, ((opcode) == (13)), csharp2cuda_temp_217);
#line 1202 "StatisticsModule.cs"
                    if ((!(csharp2cuda_temp_218)))
#line 1202 "StatisticsModule.cs"
                    {
#line 1207 "StatisticsModule.cs"
                        int* csharp2cuda_temp_219 = &((output)->valid);
#line 1207 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_219) = 0);
#line 1202 "StatisticsModule.cs"
                    }
#line 1208 "StatisticsModule.cs"
                    break;
#line 1200 "StatisticsModule.cs"
                }
#line 1209 "StatisticsModule.cs"
            case 15:
#line 1209 "StatisticsModule.cs"
            case 16:
#line 1209 "StatisticsModule.cs"
            case 21:
#line 1209 "StatisticsModule.cs"
            case 22:
#line 1213 "StatisticsModule.cs"
                {
                    int csharp2cuda_temp_220 = (first)->count;
#line 1214 "StatisticsModule.cs"
                    if (((csharp2cuda_temp_220) <= (0)))
                    {
                        int* csharp2cuda_temp_221 = &((output)->valid);
#line 1216 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_221) = 0);
                        break;
#line 1215 "StatisticsModule.cs"
                    }
#line 1219 "StatisticsModule.cs"
                    bool csharp2cuda_temp_222;
#line 1219 "StatisticsModule.cs"
                    if (!(((opcode) == (15))))
#line 1219 "StatisticsModule.cs"
                    {
#line 1219 "StatisticsModule.cs"
                        csharp2cuda_temp_222 = ((opcode) == (21));
#line 1219 "StatisticsModule.cs"
                    }
#line 1219 "StatisticsModule.cs"
                    else
#line 1219 "StatisticsModule.cs"
                    {
#line 1219 "StatisticsModule.cs"
                        csharp2cuda_temp_222 = true;
#line 1219 "StatisticsModule.cs"
                    }
#line 1219 "StatisticsModule.cs"
                    if (csharp2cuda_temp_222)
                    {
                        float* csharp2cuda_temp_223 = &((output)->scalar_value);
#line 1221 "StatisticsModule.cs"
                        int csharp2cuda_temp_224 = (first)->count;
#line 1221 "StatisticsModule.cs"
                        float csharp2cuda_temp_225 = mathblocks_statistics_standard_deviation(a, csharp2cuda_temp_224, ((opcode) == (21)));
#line 1221 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_223) = csharp2cuda_temp_225);
                        break;
#line 1220 "StatisticsModule.cs"
                    }
#line 1224 "StatisticsModule.cs"
                    float* csharp2cuda_temp_226 = &((output)->scalar_value);
#line 1224 "StatisticsModule.cs"
                    int csharp2cuda_temp_227 = (first)->count;
#line 1224 "StatisticsModule.cs"
                    float csharp2cuda_temp_228 = mathblocks_statistics_variance(a, csharp2cuda_temp_227, ((opcode) == (22)));
#line 1224 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_226) = csharp2cuda_temp_228);
                    break;
#line 1213 "StatisticsModule.cs"
                }
#line 1227 "StatisticsModule.cs"
            case 17:
                {
                    int csharp2cuda_temp_229 = (first)->count;
#line 1229 "StatisticsModule.cs"
                    bool csharp2cuda_temp_230;
#line 1229 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_229) <= (0))))
#line 1229 "StatisticsModule.cs"
                    {
#line 1229 "StatisticsModule.cs"
                        csharp2cuda_temp_230 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 1229 "StatisticsModule.cs"
                    }
#line 1229 "StatisticsModule.cs"
                    else
#line 1229 "StatisticsModule.cs"
                    {
#line 1229 "StatisticsModule.cs"
                        csharp2cuda_temp_230 = true;
#line 1229 "StatisticsModule.cs"
                    }
#line 1229 "StatisticsModule.cs"
                    if (csharp2cuda_temp_230)
                    {
                        int* csharp2cuda_temp_231 = &((output)->valid);
#line 1231 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_231) = 0);
                        break;
#line 1230 "StatisticsModule.cs"
                    }
#line 1234 "StatisticsModule.cs"
                    float* csharp2cuda_temp_232 = &((output)->scalar_value);
#line 1234 "StatisticsModule.cs"
                    int csharp2cuda_temp_233 = (first)->count;
#line 1234 "StatisticsModule.cs"
                    float csharp2cuda_temp_234 = mathblocks_statistics_pseudomedian(a, csharp2cuda_temp_233, scratch);
#line 1234 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_232) = csharp2cuda_temp_234);
                    break;
#line 1228 "StatisticsModule.cs"
                }
#line 1237 "StatisticsModule.cs"
            case 19:
#line 1237 "StatisticsModule.cs"
                {
                    float* csharp2cuda_temp_235 = &((output)->scalar_value);
#line 1238 "StatisticsModule.cs"
                    int csharp2cuda_temp_236 = (first)->count;
#line 1238 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_235) = mathblocks_root_mean_square(a, csharp2cuda_temp_236));
                    break;
#line 1237 "StatisticsModule.cs"
                }
#line 1240 "StatisticsModule.cs"
            case 23:
                {
                    int csharp2cuda_temp_237 = (first)->count;
#line 1242 "StatisticsModule.cs"
                    bool csharp2cuda_temp_238;
#line 1242 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_237) <= (0))))
#line 1242 "StatisticsModule.cs"
                    {
#line 1242 "StatisticsModule.cs"
                        int csharp2cuda_temp_239 = (first)->count;
#line 1242 "StatisticsModule.cs"
                        int csharp2cuda_temp_240 = (second)->count;
#line 1242 "StatisticsModule.cs"
                        csharp2cuda_temp_238 = ((csharp2cuda_temp_239) != (csharp2cuda_temp_240));
#line 1242 "StatisticsModule.cs"
                    }
#line 1242 "StatisticsModule.cs"
                    else
#line 1242 "StatisticsModule.cs"
                    {
#line 1242 "StatisticsModule.cs"
                        csharp2cuda_temp_238 = true;
#line 1242 "StatisticsModule.cs"
                    }
#line 1242 "StatisticsModule.cs"
                    bool csharp2cuda_temp_241;
#line 1242 "StatisticsModule.cs"
                    if (!(csharp2cuda_temp_238))
#line 1242 "StatisticsModule.cs"
                    {
#line 1242 "StatisticsModule.cs"
                        csharp2cuda_temp_241 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 1242 "StatisticsModule.cs"
                    }
#line 1242 "StatisticsModule.cs"
                    else
#line 1242 "StatisticsModule.cs"
                    {
#line 1242 "StatisticsModule.cs"
                        csharp2cuda_temp_241 = true;
#line 1242 "StatisticsModule.cs"
                    }
#line 1242 "StatisticsModule.cs"
                    if (csharp2cuda_temp_241)
                    {
                        int* csharp2cuda_temp_242 = &((output)->valid);
#line 1244 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_242) = 0);
                        break;
#line 1243 "StatisticsModule.cs"
                    }
#line 1248 "StatisticsModule.cs"
                    float* left_ranks = scratch;
                    int csharp2cuda_temp_243 = (first)->count;
#line 1249 "StatisticsModule.cs"
                    float* right_ranks = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_243);
                    int csharp2cuda_temp_244 = (first)->count;
#line 1250 "StatisticsModule.cs"
                    int* order = ((int*)(csharp2cuda_pointer_add(scratch, csharp2cuda_i32_mul(2, csharp2cuda_temp_244))));
                    int csharp2cuda_temp_245 = (first)->count;
#line 1251 "StatisticsModule.cs"
                    int csharp2cuda_temp_246 = (first)->count;
#line 1251 "StatisticsModule.cs"
                    mathblocks_statistics_sorted_ranks(a, csharp2cuda_temp_245, left_ranks, order, csharp2cuda_pointer_add(order, csharp2cuda_temp_246));
                    int csharp2cuda_temp_247 = (first)->count;
#line 1252 "StatisticsModule.cs"
                    int csharp2cuda_temp_248 = (first)->count;
#line 1252 "StatisticsModule.cs"
                    mathblocks_statistics_sorted_ranks(b, csharp2cuda_temp_247, right_ranks, order, csharp2cuda_pointer_add(order, csharp2cuda_temp_248));
                    float* csharp2cuda_temp_249 = &((output)->scalar_value);
#line 1256 "StatisticsModule.cs"
                    int csharp2cuda_temp_250 = (first)->count;
#line 1253 "StatisticsModule.cs"
                    float csharp2cuda_temp_251 = mathblocks_statistics_pearson(left_ranks, right_ranks, csharp2cuda_temp_250);
#line 1253 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_249) = csharp2cuda_temp_251);
#line 1257 "StatisticsModule.cs"
                    break;
#line 1241 "StatisticsModule.cs"
                }
#line 1259 "StatisticsModule.cs"
            case 24:
                {
                    int csharp2cuda_temp_252 = (first)->count;
#line 1261 "StatisticsModule.cs"
                    int csharp2cuda_temp_253 = (second)->count;
#line 1261 "StatisticsModule.cs"
                    bool csharp2cuda_temp_254;
#line 1261 "StatisticsModule.cs"
                    if (!(((csharp2cuda_temp_252) != (csharp2cuda_temp_253))))
#line 1261 "StatisticsModule.cs"
                    {
#line 1261 "StatisticsModule.cs"
                        csharp2cuda_temp_254 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 1261 "StatisticsModule.cs"
                    }
#line 1261 "StatisticsModule.cs"
                    else
#line 1261 "StatisticsModule.cs"
                    {
#line 1261 "StatisticsModule.cs"
                        csharp2cuda_temp_254 = true;
#line 1261 "StatisticsModule.cs"
                    }
#line 1261 "StatisticsModule.cs"
                    if (csharp2cuda_temp_254)
                    {
                        int* csharp2cuda_temp_255 = &((output)->valid);
#line 1263 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_255) = 0);
                        break;
#line 1262 "StatisticsModule.cs"
                    }
#line 1266 "StatisticsModule.cs"
                    int csharp2cuda_temp_256 = (first)->count;
#line 1266 "StatisticsModule.cs"
                    int count = mathblocks_statistics_pair_slopes(a, b, csharp2cuda_temp_256, scratch);
                    if (((count) <= (0)))
#line 1267 "StatisticsModule.cs"
                    {
                        int* csharp2cuda_temp_257 = &((output)->valid);
#line 1268 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_257) = 0);
#line 1267 "StatisticsModule.cs"
                    }
#line 1267 "StatisticsModule.cs"
                    else
#line 1267 "StatisticsModule.cs"
                    {
#line 1270 "StatisticsModule.cs"
                        float* csharp2cuda_temp_258 = &((output)->scalar_value);
#line 1270 "StatisticsModule.cs"
                        float csharp2cuda_temp_259 = mathblocks_statistics_median(scratch, count);
#line 1270 "StatisticsModule.cs"
                        (*(csharp2cuda_temp_258) = csharp2cuda_temp_259);
#line 1267 "StatisticsModule.cs"
                    }
#line 1271 "StatisticsModule.cs"
                    break;
#line 1260 "StatisticsModule.cs"
                }
#line 1273 "StatisticsModule.cs"
            case 25:
#line 1273 "StatisticsModule.cs"
            case 26:
#line 1275 "StatisticsModule.cs"
                int csharp2cuda_temp_260 = (first)->count;
#line 1275 "StatisticsModule.cs"
                int csharp2cuda_temp_261 = (second)->count;
#line 1275 "StatisticsModule.cs"
                bool csharp2cuda_temp_262;
#line 1275 "StatisticsModule.cs"
                if (!(((csharp2cuda_temp_260) != (csharp2cuda_temp_261))))
#line 1275 "StatisticsModule.cs"
                {
#line 1279 "StatisticsModule.cs"
                    int csharp2cuda_temp_263 = (first)->count;
                    int csharp2cuda_temp_264 = (second)->count;
#line 1282 "StatisticsModule.cs"
                    float* csharp2cuda_temp_265 = &((output)->scalar_value);
#line 1276 "StatisticsModule.cs"
                    bool csharp2cuda_temp_266 = mathblocks_statistics_weighted_value(a, b, csharp2cuda_temp_263, csharp2cuda_temp_264, ((opcode) == (26)), csharp2cuda_temp_265);
#line 1275 "StatisticsModule.cs"
                    csharp2cuda_temp_262 = (!(csharp2cuda_temp_266));
#line 1275 "StatisticsModule.cs"
                }
#line 1275 "StatisticsModule.cs"
                else
#line 1275 "StatisticsModule.cs"
                {
#line 1275 "StatisticsModule.cs"
                    csharp2cuda_temp_262 = true;
#line 1275 "StatisticsModule.cs"
                }
#line 1275 "StatisticsModule.cs"
                if (csharp2cuda_temp_262)
#line 1275 "StatisticsModule.cs"
                {
#line 1283 "StatisticsModule.cs"
                    int* csharp2cuda_temp_267 = &((output)->valid);
#line 1283 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_267) = 0);
#line 1275 "StatisticsModule.cs"
                }
#line 1284 "StatisticsModule.cs"
                break;
#line 1022 "StatisticsModule.cs"
        }
#line 1286 "StatisticsModule.cs"
        bool csharp2cuda_temp_268 = (output)->valid;
#line 1286 "StatisticsModule.cs"
        bool csharp2cuda_temp_269;
#line 1286 "StatisticsModule.cs"
        if (csharp2cuda_temp_268)
#line 1286 "StatisticsModule.cs"
        {
#line 1286 "StatisticsModule.cs"
            csharp2cuda_temp_269 = ((opcode) != (2));
#line 1286 "StatisticsModule.cs"
        }
#line 1286 "StatisticsModule.cs"
        else
#line 1286 "StatisticsModule.cs"
        {
#line 1286 "StatisticsModule.cs"
            csharp2cuda_temp_269 = false;
#line 1286 "StatisticsModule.cs"
        }
#line 1286 "StatisticsModule.cs"
        bool csharp2cuda_temp_270;
#line 1286 "StatisticsModule.cs"
        if (csharp2cuda_temp_269)
#line 1286 "StatisticsModule.cs"
        {
#line 1286 "StatisticsModule.cs"
            csharp2cuda_temp_270 = ((opcode) != (4));
#line 1286 "StatisticsModule.cs"
        }
#line 1286 "StatisticsModule.cs"
        else
#line 1286 "StatisticsModule.cs"
        {
#line 1286 "StatisticsModule.cs"
            csharp2cuda_temp_270 = false;
#line 1286 "StatisticsModule.cs"
        }
#line 1286 "StatisticsModule.cs"
        bool csharp2cuda_temp_271;
#line 1286 "StatisticsModule.cs"
        if (csharp2cuda_temp_270)
#line 1286 "StatisticsModule.cs"
        {
#line 1286 "StatisticsModule.cs"
            float csharp2cuda_temp_272 = (output)->scalar_value;
#line 1286 "StatisticsModule.cs"
            csharp2cuda_temp_271 = (!(isfinite(csharp2cuda_temp_272)));
#line 1286 "StatisticsModule.cs"
        }
#line 1286 "StatisticsModule.cs"
        else
#line 1286 "StatisticsModule.cs"
        {
#line 1286 "StatisticsModule.cs"
            csharp2cuda_temp_271 = false;
#line 1286 "StatisticsModule.cs"
        }
#line 1286 "StatisticsModule.cs"
        if (csharp2cuda_temp_271)
#line 1286 "StatisticsModule.cs"
        {
            int* csharp2cuda_temp_273 = &((output)->valid);
#line 1287 "StatisticsModule.cs"
            (*(csharp2cuda_temp_273) = 0);
#line 1286 "StatisticsModule.cs"
        }
#line 1021 "StatisticsModule.cs"
    }
#line 906 "StatisticsModule.cs"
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
    return cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Intercept_c4cd252b5b66fa15(x, y, ((int)(count)));
#line 139 "StatisticsModule.cs"
}

#line 125 "StatisticsModule.cs"
__device__ float mathblocks_statistics_linear_slope(
    const float* x,
    const float* y,
    int count)
#line 130 "StatisticsModule.cs"
{
    return cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Slope_f97837cd392c98c8(x, y, ((int)(count)));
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

#line 752 "StatisticsModule.cs"
__device__ void mathblocks_statistics_pair_moments(
    const float* a,
    const float* b,
    int count,
    const float* a_kept,
    const float* b_kept,
    float* values)
#line 760 "StatisticsModule.cs"
{
    MathBlockPairSums sums = MathBlockPairSums{};
    float* csharp2cuda_temp_0 = &((sums).XLargest);
#line 762 "StatisticsModule.cs"
    float csharp2cuda_temp_1 = (a_kept)[0];
#line 762 "StatisticsModule.cs"
    (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
    float* csharp2cuda_temp_2 = &((sums).XSmallest);
#line 763 "StatisticsModule.cs"
    float csharp2cuda_temp_3 = (a_kept)[1];
#line 763 "StatisticsModule.cs"
    (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
    float* csharp2cuda_temp_4 = &((sums).XSum);
#line 764 "StatisticsModule.cs"
    float csharp2cuda_temp_5 = (a_kept)[2];
#line 764 "StatisticsModule.cs"
    (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
    float* csharp2cuda_temp_6 = &((sums).XMean);
#line 765 "StatisticsModule.cs"
    float csharp2cuda_temp_7 = (a_kept)[3];
#line 765 "StatisticsModule.cs"
    (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
    float* csharp2cuda_temp_8 = &((sums).YLargest);
#line 766 "StatisticsModule.cs"
    float csharp2cuda_temp_9 = (b_kept)[0];
#line 766 "StatisticsModule.cs"
    (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
    float* csharp2cuda_temp_10 = &((sums).YSmallest);
#line 767 "StatisticsModule.cs"
    float csharp2cuda_temp_11 = (b_kept)[1];
#line 767 "StatisticsModule.cs"
    (*(csharp2cuda_temp_10) = csharp2cuda_temp_11);
    float* csharp2cuda_temp_12 = &((sums).YSum);
#line 768 "StatisticsModule.cs"
    float csharp2cuda_temp_13 = (b_kept)[2];
#line 768 "StatisticsModule.cs"
    (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
    float* csharp2cuda_temp_14 = &((sums).YMean);
#line 769 "StatisticsModule.cs"
    float csharp2cuda_temp_15 = (b_kept)[3];
#line 769 "StatisticsModule.cs"
    (*(csharp2cuda_temp_14) = csharp2cuda_temp_15);
    MathBlockPairSums* csharp2cuda_temp_16 = &(sums);
#line 770 "StatisticsModule.cs"
    cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_AddSecondPass_41df806398e398f9(a, b, count, csharp2cuda_temp_16);
    MathBlockPairSums* csharp2cuda_temp_17 = &(sums);
#line 771 "StatisticsModule.cs"
    float correlation = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Correlation_f417a74ee02ec46f(a, b, ((int)(count)), csharp2cuda_temp_17);
    MathBlockPairSums* csharp2cuda_temp_18 = &(sums);
#line 772 "StatisticsModule.cs"
    float covariance = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Covariance_8796d262954e2488(a, b, ((int)(count)), csharp2cuda_temp_18);
    float* csharp2cuda_temp_19 = &((values)[0]);
#line 773 "StatisticsModule.cs"
    (*(csharp2cuda_temp_19) = correlation);
    float* csharp2cuda_temp_20 = &((values)[1]);
#line 774 "StatisticsModule.cs"
    (*(csharp2cuda_temp_20) = __fmul_rn(correlation, correlation));
    float* csharp2cuda_temp_21 = &((values)[2]);
#line 775 "StatisticsModule.cs"
    (*(csharp2cuda_temp_21) = covariance);
    float* csharp2cuda_temp_22 = &((values)[3]);
#line 776 "StatisticsModule.cs"
    float csharp2cuda_temp_23 = __fdiv_rn(__fmul_rn(covariance, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
#line 776 "StatisticsModule.cs"
    (*(csharp2cuda_temp_22) = csharp2cuda_temp_23);
    float* csharp2cuda_temp_24 = &((values)[4]);
#line 777 "StatisticsModule.cs"
    MathBlockPairSums* csharp2cuda_temp_25 = &(sums);
#line 777 "StatisticsModule.cs"
    float csharp2cuda_temp_26 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Slope_f97837cd392c98c8(a, b, ((int)(count)), csharp2cuda_temp_25);
#line 777 "StatisticsModule.cs"
    (*(csharp2cuda_temp_24) = csharp2cuda_temp_26);
    float* csharp2cuda_temp_27 = &((values)[5]);
#line 778 "StatisticsModule.cs"
    MathBlockPairSums* csharp2cuda_temp_28 = &(sums);
#line 778 "StatisticsModule.cs"
    float csharp2cuda_temp_29 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Intercept_c4cd252b5b66fa15(a, b, ((int)(count)), csharp2cuda_temp_28);
#line 778 "StatisticsModule.cs"
    (*(csharp2cuda_temp_27) = csharp2cuda_temp_29);
#line 781 "StatisticsModule.cs"
    MathBlockPairSums exchanged = MathBlockPairSums{};
    float* csharp2cuda_temp_30 = &((exchanged).XLargest);
#line 782 "StatisticsModule.cs"
    float csharp2cuda_temp_31 = (sums).YLargest;
#line 782 "StatisticsModule.cs"
    (*(csharp2cuda_temp_30) = csharp2cuda_temp_31);
    float* csharp2cuda_temp_32 = &((exchanged).XSmallest);
#line 783 "StatisticsModule.cs"
    float csharp2cuda_temp_33 = (sums).YSmallest;
#line 783 "StatisticsModule.cs"
    (*(csharp2cuda_temp_32) = csharp2cuda_temp_33);
    float* csharp2cuda_temp_34 = &((exchanged).XSum);
#line 784 "StatisticsModule.cs"
    float csharp2cuda_temp_35 = (sums).YSum;
#line 784 "StatisticsModule.cs"
    (*(csharp2cuda_temp_34) = csharp2cuda_temp_35);
    float* csharp2cuda_temp_36 = &((exchanged).XMean);
#line 785 "StatisticsModule.cs"
    float csharp2cuda_temp_37 = (sums).YMean;
#line 785 "StatisticsModule.cs"
    (*(csharp2cuda_temp_36) = csharp2cuda_temp_37);
    int* csharp2cuda_temp_38 = &((exchanged).XPower);
#line 786 "StatisticsModule.cs"
    int csharp2cuda_temp_39 = (sums).YPower;
#line 786 "StatisticsModule.cs"
    (*(csharp2cuda_temp_38) = csharp2cuda_temp_39);
    float* csharp2cuda_temp_40 = &((exchanged).XVariance);
#line 787 "StatisticsModule.cs"
    float csharp2cuda_temp_41 = (sums).YVariance;
#line 787 "StatisticsModule.cs"
    (*(csharp2cuda_temp_40) = csharp2cuda_temp_41);
    float* csharp2cuda_temp_42 = &((exchanged).YLargest);
#line 788 "StatisticsModule.cs"
    float csharp2cuda_temp_43 = (sums).XLargest;
#line 788 "StatisticsModule.cs"
    (*(csharp2cuda_temp_42) = csharp2cuda_temp_43);
    float* csharp2cuda_temp_44 = &((exchanged).YSmallest);
#line 789 "StatisticsModule.cs"
    float csharp2cuda_temp_45 = (sums).XSmallest;
#line 789 "StatisticsModule.cs"
    (*(csharp2cuda_temp_44) = csharp2cuda_temp_45);
    float* csharp2cuda_temp_46 = &((exchanged).YSum);
#line 790 "StatisticsModule.cs"
    float csharp2cuda_temp_47 = (sums).XSum;
#line 790 "StatisticsModule.cs"
    (*(csharp2cuda_temp_46) = csharp2cuda_temp_47);
    float* csharp2cuda_temp_48 = &((exchanged).YMean);
#line 791 "StatisticsModule.cs"
    float csharp2cuda_temp_49 = (sums).XMean;
#line 791 "StatisticsModule.cs"
    (*(csharp2cuda_temp_48) = csharp2cuda_temp_49);
    int* csharp2cuda_temp_50 = &((exchanged).YPower);
#line 792 "StatisticsModule.cs"
    int csharp2cuda_temp_51 = (sums).XPower;
#line 792 "StatisticsModule.cs"
    (*(csharp2cuda_temp_50) = csharp2cuda_temp_51);
    float* csharp2cuda_temp_52 = &((exchanged).YVariance);
#line 793 "StatisticsModule.cs"
    float csharp2cuda_temp_53 = (sums).XVariance;
#line 793 "StatisticsModule.cs"
    (*(csharp2cuda_temp_52) = csharp2cuda_temp_53);
    float* csharp2cuda_temp_54 = &((exchanged).Covariance);
#line 794 "StatisticsModule.cs"
    float csharp2cuda_temp_55 = (sums).Covariance;
#line 794 "StatisticsModule.cs"
    (*(csharp2cuda_temp_54) = csharp2cuda_temp_55);
    bool* csharp2cuda_temp_56 = &((exchanged).Holds);
#line 795 "StatisticsModule.cs"
    bool csharp2cuda_temp_57 = (sums).Holds;
#line 795 "StatisticsModule.cs"
    (*(csharp2cuda_temp_56) = csharp2cuda_temp_57);
    float* csharp2cuda_temp_58 = &((values)[8]);
#line 796 "StatisticsModule.cs"
    MathBlockPairSums* csharp2cuda_temp_59 = &(exchanged);
#line 796 "StatisticsModule.cs"
    float csharp2cuda_temp_60 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Slope_f97837cd392c98c8(b, a, ((int)(count)), csharp2cuda_temp_59);
#line 796 "StatisticsModule.cs"
    (*(csharp2cuda_temp_58) = csharp2cuda_temp_60);
    float* csharp2cuda_temp_61 = &((values)[9]);
#line 797 "StatisticsModule.cs"
    MathBlockPairSums* csharp2cuda_temp_62 = &(exchanged);
#line 797 "StatisticsModule.cs"
    float csharp2cuda_temp_63 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Intercept_c4cd252b5b66fa15(b, a, ((int)(count)), csharp2cuda_temp_62);
#line 797 "StatisticsModule.cs"
    (*(csharp2cuda_temp_61) = csharp2cuda_temp_63);
#line 760 "StatisticsModule.cs"
}

#line 667 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_pair_scaled(
    const float* a,
    const float* b,
    int count,
    const float* a_kept,
    const float* b_kept,
    float* values)
#line 675 "StatisticsModule.cs"
{
    float a_scale = (a_kept)[5];
    float b_scale = (b_kept)[5];
    bool csharp2cuda_temp_0;
#line 678 "StatisticsModule.cs"
    if (!(((a_scale) == (0.0f))))
#line 678 "StatisticsModule.cs"
    {
#line 678 "StatisticsModule.cs"
        csharp2cuda_temp_0 = ((b_scale) == (0.0f));
#line 678 "StatisticsModule.cs"
    }
#line 678 "StatisticsModule.cs"
    else
#line 678 "StatisticsModule.cs"
    {
#line 678 "StatisticsModule.cs"
        csharp2cuda_temp_0 = true;
#line 678 "StatisticsModule.cs"
    }
#line 678 "StatisticsModule.cs"
    if (csharp2cuda_temp_0)
#line 678 "StatisticsModule.cs"
    {
        return false;
#line 678 "StatisticsModule.cs"
    }
#line 680 "StatisticsModule.cs"
    float csharp2cuda_temp_1 = (a_kept)[3];
#line 680 "StatisticsModule.cs"
    float a_mean = __fmul_rn(csharp2cuda_temp_1, a_scale);
    float csharp2cuda_temp_2 = (b_kept)[3];
#line 681 "StatisticsModule.cs"
    float b_mean = __fmul_rn(csharp2cuda_temp_2, b_scale);
    float a_sum = (a_kept)[4];
    float b_sum = (b_kept)[4];
    float a_variance = (a_kept)[6];
    float b_variance = (b_kept)[6];
#line 687 "StatisticsModule.cs"
    float centred = 0.0f;
    float sum = 0.0f;
    float correction = 0.0f;
    {
#line 690 "StatisticsModule.cs"
        int index = 0;
#line 690 "StatisticsModule.cs"
        while (true)
#line 690 "StatisticsModule.cs"
        {
#line 690 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 690 "StatisticsModule.cs"
                break;
            {
                float csharp2cuda_temp_4 = (a)[index];
#line 692 "StatisticsModule.cs"
                float left = __fmul_rn(csharp2cuda_temp_4, a_scale);
                float csharp2cuda_temp_5 = (b)[index];
#line 693 "StatisticsModule.cs"
                float right = __fmul_rn(csharp2cuda_temp_5, b_scale);
                float* csharp2cuda_temp_6 = &(centred);
#line 694 "StatisticsModule.cs"
                float csharp2cuda_temp_7 = *(csharp2cuda_temp_6);
#line 694 "StatisticsModule.cs"
                (*(csharp2cuda_temp_6) = __fadd_rn(csharp2cuda_temp_7, __fmul_rn(__fsub_rn(left, a_mean), __fsub_rn(right, b_mean))));
                float product = __fmul_rn(left, right);
                float next = __fadd_rn(sum, product);
                float* csharp2cuda_temp_8 = &(correction);
#line 697 "StatisticsModule.cs"
                float csharp2cuda_temp_9 = *(csharp2cuda_temp_8);
#line 697 "StatisticsModule.cs"
                float csharp2cuda_temp_10;
#line 697 "StatisticsModule.cs"
                if (((fabsf(sum)) >= (fabsf(product))))
#line 697 "StatisticsModule.cs"
                {
#line 697 "StatisticsModule.cs"
                    csharp2cuda_temp_10 = __fadd_rn(__fsub_rn(sum, next), product);
#line 697 "StatisticsModule.cs"
                }
#line 697 "StatisticsModule.cs"
                else
#line 697 "StatisticsModule.cs"
                {
#line 697 "StatisticsModule.cs"
                    csharp2cuda_temp_10 = __fadd_rn(__fsub_rn(product, next), sum);
#line 697 "StatisticsModule.cs"
                }
#line 697 "StatisticsModule.cs"
                (*(csharp2cuda_temp_8) = __fadd_rn(csharp2cuda_temp_9, csharp2cuda_temp_10));
                float* csharp2cuda_temp_11 = &(sum);
#line 698 "StatisticsModule.cs"
                (*(csharp2cuda_temp_11) = next);
#line 691 "StatisticsModule.cs"
            }
#line 690 "StatisticsModule.cs"
            int* csharp2cuda_temp_3 = &(index);
#line 690 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
#line 690 "StatisticsModule.cs"
        }
#line 690 "StatisticsModule.cs"
    }
#line 700 "StatisticsModule.cs"
    float covariance = __fdiv_rn(centred, ((float)(count)));
    float a_weighted_mean = __fdiv_rn(__fadd_rn(sum, correction), b_sum);
    float b_weighted_mean = __fdiv_rn(__fadd_rn(sum, correction), a_sum);
#line 704 "StatisticsModule.cs"
    bool csharp2cuda_temp_12 = mathblocks_statistics_zero_or_from(covariance, 8.6736174E-19f);
#line 704 "StatisticsModule.cs"
    bool csharp2cuda_temp_13;
#line 704 "StatisticsModule.cs"
    if (csharp2cuda_temp_12)
#line 704 "StatisticsModule.cs"
    {
        bool csharp2cuda_temp_14;
#line 705 "StatisticsModule.cs"
        if (!(((b_sum) == (0.0f))))
#line 705 "StatisticsModule.cs"
        {
#line 705 "StatisticsModule.cs"
            float csharp2cuda_temp_15 = (b_kept)[0];
#line 705 "StatisticsModule.cs"
            float csharp2cuda_temp_16 = (a_kept)[7];
#line 705 "StatisticsModule.cs"
            csharp2cuda_temp_14 = mathblocks_statistics_weighted_mean_holds(a_weighted_mean, __fmul_rn(csharp2cuda_temp_15, b_scale), csharp2cuda_temp_16);
#line 705 "StatisticsModule.cs"
        }
#line 705 "StatisticsModule.cs"
        else
#line 705 "StatisticsModule.cs"
        {
#line 705 "StatisticsModule.cs"
            csharp2cuda_temp_14 = true;
#line 705 "StatisticsModule.cs"
        }
#line 704 "StatisticsModule.cs"
        csharp2cuda_temp_13 = csharp2cuda_temp_14;
#line 704 "StatisticsModule.cs"
    }
#line 704 "StatisticsModule.cs"
    else
#line 704 "StatisticsModule.cs"
    {
#line 704 "StatisticsModule.cs"
        csharp2cuda_temp_13 = false;
#line 704 "StatisticsModule.cs"
    }
#line 704 "StatisticsModule.cs"
    bool csharp2cuda_temp_17;
#line 704 "StatisticsModule.cs"
    if (csharp2cuda_temp_13)
#line 704 "StatisticsModule.cs"
    {
#line 706 "StatisticsModule.cs"
        bool csharp2cuda_temp_18;
#line 706 "StatisticsModule.cs"
        if (!(((a_sum) == (0.0f))))
#line 706 "StatisticsModule.cs"
        {
#line 706 "StatisticsModule.cs"
            float csharp2cuda_temp_19 = (a_kept)[0];
#line 706 "StatisticsModule.cs"
            float csharp2cuda_temp_20 = (b_kept)[7];
#line 706 "StatisticsModule.cs"
            csharp2cuda_temp_18 = mathblocks_statistics_weighted_mean_holds(b_weighted_mean, __fmul_rn(csharp2cuda_temp_19, a_scale), csharp2cuda_temp_20);
#line 706 "StatisticsModule.cs"
        }
#line 706 "StatisticsModule.cs"
        else
#line 706 "StatisticsModule.cs"
        {
#line 706 "StatisticsModule.cs"
            csharp2cuda_temp_18 = true;
#line 706 "StatisticsModule.cs"
        }
#line 704 "StatisticsModule.cs"
        csharp2cuda_temp_17 = csharp2cuda_temp_18;
#line 704 "StatisticsModule.cs"
    }
#line 704 "StatisticsModule.cs"
    else
#line 704 "StatisticsModule.cs"
    {
#line 704 "StatisticsModule.cs"
        csharp2cuda_temp_17 = false;
#line 704 "StatisticsModule.cs"
    }
#line 704 "StatisticsModule.cs"
    if ((!(csharp2cuda_temp_17)))
#line 704 "StatisticsModule.cs"
    {
#line 707 "StatisticsModule.cs"
        return false;
#line 704 "StatisticsModule.cs"
    }
#line 709 "StatisticsModule.cs"
    float a_numerator = 0.0f;
    float b_numerator = 0.0f;
    {
#line 711 "StatisticsModule.cs"
        int index = 0;
#line 711 "StatisticsModule.cs"
        while (true)
#line 711 "StatisticsModule.cs"
        {
#line 711 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 711 "StatisticsModule.cs"
                break;
            {
                float csharp2cuda_temp_22 = (a)[index];
#line 713 "StatisticsModule.cs"
                float left = __fmul_rn(csharp2cuda_temp_22, a_scale);
                float csharp2cuda_temp_23 = (b)[index];
#line 714 "StatisticsModule.cs"
                float right = __fmul_rn(csharp2cuda_temp_23, b_scale);
                float a_difference = __fsub_rn(left, a_weighted_mean);
                float b_difference = __fsub_rn(right, b_weighted_mean);
                float* csharp2cuda_temp_24 = &(a_numerator);
#line 717 "StatisticsModule.cs"
                float csharp2cuda_temp_25 = *(csharp2cuda_temp_24);
#line 717 "StatisticsModule.cs"
                (*(csharp2cuda_temp_24) = __fadd_rn(csharp2cuda_temp_25, __fmul_rn(__fmul_rn(right, a_difference), a_difference)));
                float* csharp2cuda_temp_26 = &(b_numerator);
#line 718 "StatisticsModule.cs"
                float csharp2cuda_temp_27 = *(csharp2cuda_temp_26);
#line 718 "StatisticsModule.cs"
                (*(csharp2cuda_temp_26) = __fadd_rn(csharp2cuda_temp_27, __fmul_rn(__fmul_rn(left, b_difference), b_difference)));
#line 712 "StatisticsModule.cs"
            }
#line 711 "StatisticsModule.cs"
            int* csharp2cuda_temp_21 = &(index);
#line 711 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 711 "StatisticsModule.cs"
        }
#line 711 "StatisticsModule.cs"
    }
#line 720 "StatisticsModule.cs"
    float a_inverse = __fdiv_rn(1.0f, a_scale);
    float b_inverse = __fdiv_rn(1.0f, b_scale);
    float a_slope = __fdiv_rn(covariance, a_variance);
    float b_slope = __fdiv_rn(covariance, b_variance);
    float a_product = __fmul_rn(a_slope, a_mean);
    float b_product = __fmul_rn(b_slope, b_mean);
    float a_rise = __fmul_rn(a_product, b_inverse);
    float b_rise = __fmul_rn(b_product, a_inverse);
    float correlation = __fdiv_rn(covariance, __fmul_rn(mathblocks_square_root(a_variance), mathblocks_square_root(b_variance)));
    float* csharp2cuda_temp_28 = &((values)[0]);
#line 729 "StatisticsModule.cs"
    (*(csharp2cuda_temp_28) = correlation);
    float* csharp2cuda_temp_29 = &((values)[1]);
#line 730 "StatisticsModule.cs"
    (*(csharp2cuda_temp_29) = __fmul_rn(correlation, correlation));
    float* csharp2cuda_temp_30 = &((values)[2]);
#line 731 "StatisticsModule.cs"
    (*(csharp2cuda_temp_30) = __fmul_rn(__fmul_rn(covariance, a_inverse), b_inverse));
    float* csharp2cuda_temp_31 = &((values)[3]);
#line 732 "StatisticsModule.cs"
    float csharp2cuda_temp_32 = (values)[2];
#line 732 "StatisticsModule.cs"
    float csharp2cuda_temp_33 = __fdiv_rn(__fmul_rn(csharp2cuda_temp_32, ((float)(count))), __fsub_rn(((float)(count)), 1.0f));
#line 732 "StatisticsModule.cs"
    (*(csharp2cuda_temp_31) = csharp2cuda_temp_33);
    float* csharp2cuda_temp_34 = &((values)[4]);
#line 733 "StatisticsModule.cs"
    (*(csharp2cuda_temp_34) = __fmul_rn(a_slope, __fmul_rn(a_scale, b_inverse)));
    float* csharp2cuda_temp_35 = &((values)[5]);
#line 734 "StatisticsModule.cs"
    float csharp2cuda_temp_36 = (b_kept)[3];
#line 734 "StatisticsModule.cs"
    (*(csharp2cuda_temp_35) = __fsub_rn(csharp2cuda_temp_36, a_rise));
    float* csharp2cuda_temp_37 = &((values)[6]);
#line 735 "StatisticsModule.cs"
    (*(csharp2cuda_temp_37) = __fmul_rn(a_weighted_mean, a_inverse));
    float* csharp2cuda_temp_38 = &((values)[7]);
#line 736 "StatisticsModule.cs"
    float csharp2cuda_temp_39 = __fdiv_rn(a_numerator, b_sum);
#line 736 "StatisticsModule.cs"
    (*(csharp2cuda_temp_38) = __fmul_rn(__fmul_rn(csharp2cuda_temp_39, a_inverse), a_inverse));
    float* csharp2cuda_temp_40 = &((values)[8]);
#line 737 "StatisticsModule.cs"
    (*(csharp2cuda_temp_40) = __fmul_rn(b_slope, __fmul_rn(b_scale, a_inverse)));
    float* csharp2cuda_temp_41 = &((values)[9]);
#line 738 "StatisticsModule.cs"
    float csharp2cuda_temp_42 = (a_kept)[3];
#line 738 "StatisticsModule.cs"
    (*(csharp2cuda_temp_41) = __fsub_rn(csharp2cuda_temp_42, b_rise));
    float* csharp2cuda_temp_43 = &((values)[10]);
#line 739 "StatisticsModule.cs"
    (*(csharp2cuda_temp_43) = __fmul_rn(b_weighted_mean, b_inverse));
    float* csharp2cuda_temp_44 = &((values)[11]);
#line 740 "StatisticsModule.cs"
    float csharp2cuda_temp_45 = __fdiv_rn(b_numerator, a_sum);
#line 740 "StatisticsModule.cs"
    (*(csharp2cuda_temp_44) = __fmul_rn(__fmul_rn(csharp2cuda_temp_45, b_inverse), b_inverse));
#line 742 "StatisticsModule.cs"
    float csharp2cuda_temp_46 = (values)[2];
#line 742 "StatisticsModule.cs"
    bool csharp2cuda_temp_47 = mathblocks_statistics_result_holds(csharp2cuda_temp_46, covariance);
#line 742 "StatisticsModule.cs"
    bool csharp2cuda_temp_48;
#line 742 "StatisticsModule.cs"
    if (csharp2cuda_temp_47)
#line 742 "StatisticsModule.cs"
    {
        bool csharp2cuda_temp_49;
#line 743 "StatisticsModule.cs"
        if (!(((b_sum) == (0.0f))))
#line 743 "StatisticsModule.cs"
        {
#line 743 "StatisticsModule.cs"
            float csharp2cuda_temp_50 = (values)[7];
#line 743 "StatisticsModule.cs"
            csharp2cuda_temp_49 = mathblocks_statistics_result_holds(csharp2cuda_temp_50, a_numerator);
#line 743 "StatisticsModule.cs"
        }
#line 743 "StatisticsModule.cs"
        else
#line 743 "StatisticsModule.cs"
        {
#line 743 "StatisticsModule.cs"
            csharp2cuda_temp_49 = true;
#line 743 "StatisticsModule.cs"
        }
#line 742 "StatisticsModule.cs"
        csharp2cuda_temp_48 = csharp2cuda_temp_49;
#line 742 "StatisticsModule.cs"
    }
#line 742 "StatisticsModule.cs"
    else
#line 742 "StatisticsModule.cs"
    {
#line 742 "StatisticsModule.cs"
        csharp2cuda_temp_48 = false;
#line 742 "StatisticsModule.cs"
    }
#line 742 "StatisticsModule.cs"
    bool csharp2cuda_temp_51;
#line 742 "StatisticsModule.cs"
    if (csharp2cuda_temp_48)
#line 742 "StatisticsModule.cs"
    {
#line 744 "StatisticsModule.cs"
        bool csharp2cuda_temp_52;
#line 744 "StatisticsModule.cs"
        if (!(((a_sum) == (0.0f))))
#line 744 "StatisticsModule.cs"
        {
#line 744 "StatisticsModule.cs"
            float csharp2cuda_temp_53 = (values)[11];
#line 744 "StatisticsModule.cs"
            csharp2cuda_temp_52 = mathblocks_statistics_result_holds(csharp2cuda_temp_53, b_numerator);
#line 744 "StatisticsModule.cs"
        }
#line 744 "StatisticsModule.cs"
        else
#line 744 "StatisticsModule.cs"
        {
#line 744 "StatisticsModule.cs"
            csharp2cuda_temp_52 = true;
#line 744 "StatisticsModule.cs"
        }
#line 742 "StatisticsModule.cs"
        csharp2cuda_temp_51 = csharp2cuda_temp_52;
#line 742 "StatisticsModule.cs"
    }
#line 742 "StatisticsModule.cs"
    else
#line 742 "StatisticsModule.cs"
    {
#line 742 "StatisticsModule.cs"
        csharp2cuda_temp_51 = false;
#line 742 "StatisticsModule.cs"
    }
#line 742 "StatisticsModule.cs"
    bool csharp2cuda_temp_54;
#line 742 "StatisticsModule.cs"
    if (csharp2cuda_temp_51)
#line 742 "StatisticsModule.cs"
    {
#line 745 "StatisticsModule.cs"
        bool csharp2cuda_temp_55;
#line 745 "StatisticsModule.cs"
        if (!(((a_variance) == (0.0f))))
#line 745 "StatisticsModule.cs"
        {
#line 745 "StatisticsModule.cs"
            float csharp2cuda_temp_56 = (values)[4];
#line 745 "StatisticsModule.cs"
            bool csharp2cuda_temp_57 = mathblocks_statistics_result_holds(csharp2cuda_temp_56, covariance);
#line 745 "StatisticsModule.cs"
            bool csharp2cuda_temp_58;
#line 745 "StatisticsModule.cs"
            if (csharp2cuda_temp_57)
#line 745 "StatisticsModule.cs"
            {
                bool csharp2cuda_temp_59;
#line 746 "StatisticsModule.cs"
                if (!(((a_mean) == (0.0f))))
#line 746 "StatisticsModule.cs"
                {
#line 746 "StatisticsModule.cs"
                    bool csharp2cuda_temp_60 = mathblocks_statistics_result_holds(a_product, covariance);
#line 746 "StatisticsModule.cs"
                    bool csharp2cuda_temp_61;
#line 746 "StatisticsModule.cs"
                    if (csharp2cuda_temp_60)
#line 746 "StatisticsModule.cs"
                    {
#line 746 "StatisticsModule.cs"
                        csharp2cuda_temp_61 = mathblocks_statistics_result_holds(a_rise, covariance);
#line 746 "StatisticsModule.cs"
                    }
#line 746 "StatisticsModule.cs"
                    else
#line 746 "StatisticsModule.cs"
                    {
#line 746 "StatisticsModule.cs"
                        csharp2cuda_temp_61 = false;
#line 746 "StatisticsModule.cs"
                    }
#line 746 "StatisticsModule.cs"
                    csharp2cuda_temp_59 = csharp2cuda_temp_61;
#line 746 "StatisticsModule.cs"
                }
#line 746 "StatisticsModule.cs"
                else
#line 746 "StatisticsModule.cs"
                {
#line 746 "StatisticsModule.cs"
                    csharp2cuda_temp_59 = true;
#line 746 "StatisticsModule.cs"
                }
#line 745 "StatisticsModule.cs"
                csharp2cuda_temp_58 = csharp2cuda_temp_59;
#line 745 "StatisticsModule.cs"
            }
#line 745 "StatisticsModule.cs"
            else
#line 745 "StatisticsModule.cs"
            {
#line 745 "StatisticsModule.cs"
                csharp2cuda_temp_58 = false;
#line 745 "StatisticsModule.cs"
            }
#line 745 "StatisticsModule.cs"
            csharp2cuda_temp_55 = csharp2cuda_temp_58;
#line 745 "StatisticsModule.cs"
        }
#line 745 "StatisticsModule.cs"
        else
#line 745 "StatisticsModule.cs"
        {
#line 745 "StatisticsModule.cs"
            csharp2cuda_temp_55 = true;
#line 745 "StatisticsModule.cs"
        }
#line 742 "StatisticsModule.cs"
        csharp2cuda_temp_54 = csharp2cuda_temp_55;
#line 742 "StatisticsModule.cs"
    }
#line 742 "StatisticsModule.cs"
    else
#line 742 "StatisticsModule.cs"
    {
#line 742 "StatisticsModule.cs"
        csharp2cuda_temp_54 = false;
#line 742 "StatisticsModule.cs"
    }
#line 742 "StatisticsModule.cs"
    bool csharp2cuda_temp_62;
#line 742 "StatisticsModule.cs"
    if (csharp2cuda_temp_54)
#line 742 "StatisticsModule.cs"
    {
#line 747 "StatisticsModule.cs"
        bool csharp2cuda_temp_63;
#line 747 "StatisticsModule.cs"
        if (!(((b_variance) == (0.0f))))
#line 747 "StatisticsModule.cs"
        {
#line 747 "StatisticsModule.cs"
            float csharp2cuda_temp_64 = (values)[8];
#line 747 "StatisticsModule.cs"
            bool csharp2cuda_temp_65 = mathblocks_statistics_result_holds(csharp2cuda_temp_64, covariance);
#line 747 "StatisticsModule.cs"
            bool csharp2cuda_temp_66;
#line 747 "StatisticsModule.cs"
            if (csharp2cuda_temp_65)
#line 747 "StatisticsModule.cs"
            {
                bool csharp2cuda_temp_67;
#line 748 "StatisticsModule.cs"
                if (!(((b_mean) == (0.0f))))
#line 748 "StatisticsModule.cs"
                {
#line 748 "StatisticsModule.cs"
                    bool csharp2cuda_temp_68 = mathblocks_statistics_result_holds(b_product, covariance);
#line 748 "StatisticsModule.cs"
                    bool csharp2cuda_temp_69;
#line 748 "StatisticsModule.cs"
                    if (csharp2cuda_temp_68)
#line 748 "StatisticsModule.cs"
                    {
#line 748 "StatisticsModule.cs"
                        csharp2cuda_temp_69 = mathblocks_statistics_result_holds(b_rise, covariance);
#line 748 "StatisticsModule.cs"
                    }
#line 748 "StatisticsModule.cs"
                    else
#line 748 "StatisticsModule.cs"
                    {
#line 748 "StatisticsModule.cs"
                        csharp2cuda_temp_69 = false;
#line 748 "StatisticsModule.cs"
                    }
#line 748 "StatisticsModule.cs"
                    csharp2cuda_temp_67 = csharp2cuda_temp_69;
#line 748 "StatisticsModule.cs"
                }
#line 748 "StatisticsModule.cs"
                else
#line 748 "StatisticsModule.cs"
                {
#line 748 "StatisticsModule.cs"
                    csharp2cuda_temp_67 = true;
#line 748 "StatisticsModule.cs"
                }
#line 747 "StatisticsModule.cs"
                csharp2cuda_temp_66 = csharp2cuda_temp_67;
#line 747 "StatisticsModule.cs"
            }
#line 747 "StatisticsModule.cs"
            else
#line 747 "StatisticsModule.cs"
            {
#line 747 "StatisticsModule.cs"
                csharp2cuda_temp_66 = false;
#line 747 "StatisticsModule.cs"
            }
#line 747 "StatisticsModule.cs"
            csharp2cuda_temp_63 = csharp2cuda_temp_66;
#line 747 "StatisticsModule.cs"
        }
#line 747 "StatisticsModule.cs"
        else
#line 747 "StatisticsModule.cs"
        {
#line 747 "StatisticsModule.cs"
            csharp2cuda_temp_63 = true;
#line 747 "StatisticsModule.cs"
        }
#line 742 "StatisticsModule.cs"
        csharp2cuda_temp_62 = csharp2cuda_temp_63;
#line 742 "StatisticsModule.cs"
    }
#line 742 "StatisticsModule.cs"
    else
#line 742 "StatisticsModule.cs"
    {
#line 742 "StatisticsModule.cs"
        csharp2cuda_temp_62 = false;
#line 742 "StatisticsModule.cs"
    }
#line 742 "StatisticsModule.cs"
    return csharp2cuda_temp_62;
#line 675 "StatisticsModule.cs"
}

#line 871 "StatisticsModule.cs"
__device__ int mathblocks_statistics_pair_slopes(
    const float* x,
    const float* y,
    int count,
    float* slopes)
#line 877 "StatisticsModule.cs"
{
    int slope_count = 0;
    {
#line 879 "StatisticsModule.cs"
        int left = 0;
#line 879 "StatisticsModule.cs"
        while (true)
#line 879 "StatisticsModule.cs"
        {
#line 879 "StatisticsModule.cs"
            if (!(((left) < (count))))
#line 879 "StatisticsModule.cs"
                break;
            {
                {
#line 881 "StatisticsModule.cs"
                    int right = csharp2cuda_i32_add(left, 1);
#line 881 "StatisticsModule.cs"
                    while (true)
#line 881 "StatisticsModule.cs"
                    {
#line 881 "StatisticsModule.cs"
                        if (!(((right) < (count))))
#line 881 "StatisticsModule.cs"
                            break;
                        {
                            float csharp2cuda_temp_2 = (x)[right];
#line 883 "StatisticsModule.cs"
                            float csharp2cuda_temp_3 = (x)[left];
#line 883 "StatisticsModule.cs"
                            float difference = __fsub_rn(csharp2cuda_temp_2, csharp2cuda_temp_3);
#line 885 "StatisticsModule.cs"
                            if ((!(isfinite(difference))))
#line 885 "StatisticsModule.cs"
                            {
                                return csharp2cuda_i32_neg(1);
#line 885 "StatisticsModule.cs"
                            }
#line 887 "StatisticsModule.cs"
                            if (((difference) != (0.0f)))
                            {
                                float csharp2cuda_temp_4 = (y)[right];
#line 889 "StatisticsModule.cs"
                                float csharp2cuda_temp_5 = (y)[left];
#line 889 "StatisticsModule.cs"
                                float rise = __fsub_rn(csharp2cuda_temp_4, csharp2cuda_temp_5);
                                float slope = __fdiv_rn(rise, difference);
                                bool csharp2cuda_temp_6;
#line 891 "StatisticsModule.cs"
                                if (!((!(isfinite(rise)))))
#line 891 "StatisticsModule.cs"
                                {
#line 891 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = (!(isfinite(slope)));
#line 891 "StatisticsModule.cs"
                                }
#line 891 "StatisticsModule.cs"
                                else
#line 891 "StatisticsModule.cs"
                                {
#line 891 "StatisticsModule.cs"
                                    csharp2cuda_temp_6 = true;
#line 891 "StatisticsModule.cs"
                                }
#line 891 "StatisticsModule.cs"
                                if (csharp2cuda_temp_6)
#line 891 "StatisticsModule.cs"
                                {
                                    return csharp2cuda_i32_neg(1);
#line 891 "StatisticsModule.cs"
                                }
#line 893 "StatisticsModule.cs"
                                int* csharp2cuda_temp_7 = &(slope_count);
#line 893 "StatisticsModule.cs"
                                int csharp2cuda_temp_8 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_7));
#line 893 "StatisticsModule.cs"
                                float* csharp2cuda_temp_9 = &((slopes)[csharp2cuda_temp_8]);
#line 893 "StatisticsModule.cs"
                                (*(csharp2cuda_temp_9) = slope);
#line 888 "StatisticsModule.cs"
                            }
#line 882 "StatisticsModule.cs"
                        }
#line 881 "StatisticsModule.cs"
                        int* csharp2cuda_temp_1 = &(right);
#line 881 "StatisticsModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 881 "StatisticsModule.cs"
                    }
#line 881 "StatisticsModule.cs"
                }
#line 880 "StatisticsModule.cs"
            }
#line 879 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(left);
#line 879 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 879 "StatisticsModule.cs"
        }
#line 879 "StatisticsModule.cs"
    }
#line 897 "StatisticsModule.cs"
    return slope_count;
#line 877 "StatisticsModule.cs"
}

#line 803 "StatisticsModule.cs"
__device__ void mathblocks_statistics_pair_weighted(
    const float* a,
    const float* b,
    int count,
    const float* a_kept,
    const float* b_kept,
    float* values)
#line 811 "StatisticsModule.cs"
{
    float csharp2cuda_temp_0 = (a_kept)[0];
#line 812 "StatisticsModule.cs"
    float a_scale = mathblocks_square_scale(csharp2cuda_temp_0, 31);
    float csharp2cuda_temp_1 = (b_kept)[0];
#line 813 "StatisticsModule.cs"
    float b_scale = mathblocks_square_scale(csharp2cuda_temp_1, 31);
    float a_sum = (a_kept)[4];
    float b_sum = (b_kept)[4];
    float a_largest = 0.0f;
    float b_largest = 0.0f;
    float sum = 0.0f;
    float correction = 0.0f;
    {
#line 820 "StatisticsModule.cs"
        int index = 0;
#line 820 "StatisticsModule.cs"
        while (true)
#line 820 "StatisticsModule.cs"
        {
#line 820 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 820 "StatisticsModule.cs"
                break;
            {
                float csharp2cuda_temp_3 = (a)[index];
#line 822 "StatisticsModule.cs"
                float a_magnitude = fabsf(csharp2cuda_temp_3);
                float csharp2cuda_temp_4 = (b)[index];
#line 823 "StatisticsModule.cs"
                float b_magnitude = fabsf(csharp2cuda_temp_4);
                float* csharp2cuda_temp_5 = &(a_largest);
#line 824 "StatisticsModule.cs"
                float csharp2cuda_temp_6 = (b)[index];
#line 824 "StatisticsModule.cs"
                bool csharp2cuda_temp_7;
#line 824 "StatisticsModule.cs"
                if (((csharp2cuda_temp_6) != (0.0f)))
#line 824 "StatisticsModule.cs"
                {
#line 824 "StatisticsModule.cs"
                    csharp2cuda_temp_7 = ((a_magnitude) > (a_largest));
#line 824 "StatisticsModule.cs"
                }
#line 824 "StatisticsModule.cs"
                else
#line 824 "StatisticsModule.cs"
                {
#line 824 "StatisticsModule.cs"
                    csharp2cuda_temp_7 = false;
#line 824 "StatisticsModule.cs"
                }
#line 824 "StatisticsModule.cs"
                float csharp2cuda_temp_8;
#line 824 "StatisticsModule.cs"
                if (csharp2cuda_temp_7)
#line 824 "StatisticsModule.cs"
                {
#line 824 "StatisticsModule.cs"
                    csharp2cuda_temp_8 = a_magnitude;
#line 824 "StatisticsModule.cs"
                }
#line 824 "StatisticsModule.cs"
                else
#line 824 "StatisticsModule.cs"
                {
#line 824 "StatisticsModule.cs"
                    csharp2cuda_temp_8 = a_largest;
#line 824 "StatisticsModule.cs"
                }
#line 824 "StatisticsModule.cs"
                (*(csharp2cuda_temp_5) = csharp2cuda_temp_8);
                float* csharp2cuda_temp_9 = &(b_largest);
#line 825 "StatisticsModule.cs"
                float csharp2cuda_temp_10 = (a)[index];
#line 825 "StatisticsModule.cs"
                bool csharp2cuda_temp_11;
#line 825 "StatisticsModule.cs"
                if (((csharp2cuda_temp_10) != (0.0f)))
#line 825 "StatisticsModule.cs"
                {
#line 825 "StatisticsModule.cs"
                    csharp2cuda_temp_11 = ((b_magnitude) > (b_largest));
#line 825 "StatisticsModule.cs"
                }
#line 825 "StatisticsModule.cs"
                else
#line 825 "StatisticsModule.cs"
                {
#line 825 "StatisticsModule.cs"
                    csharp2cuda_temp_11 = false;
#line 825 "StatisticsModule.cs"
                }
#line 825 "StatisticsModule.cs"
                float csharp2cuda_temp_12;
#line 825 "StatisticsModule.cs"
                if (csharp2cuda_temp_11)
#line 825 "StatisticsModule.cs"
                {
#line 825 "StatisticsModule.cs"
                    csharp2cuda_temp_12 = b_magnitude;
#line 825 "StatisticsModule.cs"
                }
#line 825 "StatisticsModule.cs"
                else
#line 825 "StatisticsModule.cs"
                {
#line 825 "StatisticsModule.cs"
                    csharp2cuda_temp_12 = b_largest;
#line 825 "StatisticsModule.cs"
                }
#line 825 "StatisticsModule.cs"
                (*(csharp2cuda_temp_9) = csharp2cuda_temp_12);
                float csharp2cuda_temp_13 = (a)[index];
#line 826 "StatisticsModule.cs"
                float csharp2cuda_temp_14 = (b)[index];
#line 826 "StatisticsModule.cs"
                float product = __fmul_rn(__fmul_rn(csharp2cuda_temp_13, a_scale), __fmul_rn(csharp2cuda_temp_14, b_scale));
                float next = __fadd_rn(sum, product);
                float* csharp2cuda_temp_15 = &(correction);
#line 828 "StatisticsModule.cs"
                float csharp2cuda_temp_16 = *(csharp2cuda_temp_15);
#line 828 "StatisticsModule.cs"
                float csharp2cuda_temp_17;
#line 828 "StatisticsModule.cs"
                if (((fabsf(sum)) >= (fabsf(product))))
#line 828 "StatisticsModule.cs"
                {
#line 828 "StatisticsModule.cs"
                    csharp2cuda_temp_17 = __fadd_rn(__fsub_rn(sum, next), product);
#line 828 "StatisticsModule.cs"
                }
#line 828 "StatisticsModule.cs"
                else
#line 828 "StatisticsModule.cs"
                {
#line 828 "StatisticsModule.cs"
                    csharp2cuda_temp_17 = __fadd_rn(__fsub_rn(product, next), sum);
#line 828 "StatisticsModule.cs"
                }
#line 828 "StatisticsModule.cs"
                (*(csharp2cuda_temp_15) = __fadd_rn(csharp2cuda_temp_16, csharp2cuda_temp_17));
                float* csharp2cuda_temp_18 = &(sum);
#line 829 "StatisticsModule.cs"
                (*(csharp2cuda_temp_18) = next);
#line 821 "StatisticsModule.cs"
            }
#line 820 "StatisticsModule.cs"
            int* csharp2cuda_temp_2 = &(index);
#line 820 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 820 "StatisticsModule.cs"
        }
#line 820 "StatisticsModule.cs"
    }
#line 832 "StatisticsModule.cs"
    float a_value_scale = mathblocks_square_scale(a_largest, 31);
    float b_value_scale = mathblocks_square_scale(b_largest, 31);
    bool csharp2cuda_temp_19;
#line 834 "StatisticsModule.cs"
    if (((a_value_scale) == (a_scale)))
#line 834 "StatisticsModule.cs"
    {
#line 834 "StatisticsModule.cs"
        csharp2cuda_temp_19 = ((b_value_scale) == (b_scale));
#line 834 "StatisticsModule.cs"
    }
#line 834 "StatisticsModule.cs"
    else
#line 834 "StatisticsModule.cs"
    {
#line 834 "StatisticsModule.cs"
        csharp2cuda_temp_19 = false;
#line 834 "StatisticsModule.cs"
    }
#line 834 "StatisticsModule.cs"
    bool csharp2cuda_temp_20;
#line 834 "StatisticsModule.cs"
    if (csharp2cuda_temp_19)
#line 834 "StatisticsModule.cs"
    {
#line 834 "StatisticsModule.cs"
        csharp2cuda_temp_20 = isfinite(a_sum);
#line 834 "StatisticsModule.cs"
    }
#line 834 "StatisticsModule.cs"
    else
#line 834 "StatisticsModule.cs"
    {
#line 834 "StatisticsModule.cs"
        csharp2cuda_temp_20 = false;
#line 834 "StatisticsModule.cs"
    }
#line 834 "StatisticsModule.cs"
    bool csharp2cuda_temp_21;
#line 834 "StatisticsModule.cs"
    if (csharp2cuda_temp_20)
#line 834 "StatisticsModule.cs"
    {
#line 834 "StatisticsModule.cs"
        csharp2cuda_temp_21 = isfinite(b_sum);
#line 834 "StatisticsModule.cs"
    }
#line 834 "StatisticsModule.cs"
    else
#line 834 "StatisticsModule.cs"
    {
#line 834 "StatisticsModule.cs"
        csharp2cuda_temp_21 = false;
#line 834 "StatisticsModule.cs"
    }
#line 834 "StatisticsModule.cs"
    bool shared = csharp2cuda_temp_21;
    float csharp2cuda_temp_22;
#line 835 "StatisticsModule.cs"
    if (shared)
#line 835 "StatisticsModule.cs"
    {
#line 835 "StatisticsModule.cs"
        csharp2cuda_temp_22 = __fdiv_rn(__fadd_rn(sum, correction), b_sum);
#line 835 "StatisticsModule.cs"
    }
#line 835 "StatisticsModule.cs"
    else
#line 835 "StatisticsModule.cs"
    {
#line 835 "StatisticsModule.cs"
        csharp2cuda_temp_22 = mathblocks_statistics_scaled_weighted_mean(a, b, count, a_value_scale, b_scale, b_sum);
#line 835 "StatisticsModule.cs"
    }
#line 835 "StatisticsModule.cs"
    float a_mean = csharp2cuda_temp_22;
#line 838 "StatisticsModule.cs"
    float csharp2cuda_temp_23;
#line 838 "StatisticsModule.cs"
    if (shared)
#line 838 "StatisticsModule.cs"
    {
#line 838 "StatisticsModule.cs"
        csharp2cuda_temp_23 = __fdiv_rn(__fadd_rn(sum, correction), a_sum);
#line 838 "StatisticsModule.cs"
    }
#line 838 "StatisticsModule.cs"
    else
#line 838 "StatisticsModule.cs"
    {
#line 838 "StatisticsModule.cs"
        csharp2cuda_temp_23 = mathblocks_statistics_scaled_weighted_mean(b, a, count, b_value_scale, a_scale, a_sum);
#line 838 "StatisticsModule.cs"
    }
#line 838 "StatisticsModule.cs"
    float b_mean = csharp2cuda_temp_23;
#line 841 "StatisticsModule.cs"
    float a_numerator = 0.0f;
    float b_numerator = 0.0f;
    {
#line 843 "StatisticsModule.cs"
        int index = 0;
#line 843 "StatisticsModule.cs"
        while (true)
#line 843 "StatisticsModule.cs"
        {
#line 843 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 843 "StatisticsModule.cs"
                break;
            {
                float csharp2cuda_temp_25 = (a)[index];
#line 845 "StatisticsModule.cs"
                float a_difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_25, a_value_scale), a_mean);
                float csharp2cuda_temp_26 = (b)[index];
#line 846 "StatisticsModule.cs"
                float b_difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_26, b_value_scale), b_mean);
                float* csharp2cuda_temp_27 = &(a_numerator);
#line 847 "StatisticsModule.cs"
                float csharp2cuda_temp_28 = *(csharp2cuda_temp_27);
#line 847 "StatisticsModule.cs"
                float csharp2cuda_temp_29 = (b)[index];
#line 847 "StatisticsModule.cs"
                float csharp2cuda_temp_30;
#line 847 "StatisticsModule.cs"
                if (((csharp2cuda_temp_29) != (0.0f)))
#line 847 "StatisticsModule.cs"
                {
#line 847 "StatisticsModule.cs"
                    float csharp2cuda_temp_31 = (b)[index];
#line 847 "StatisticsModule.cs"
                    csharp2cuda_temp_30 = __fmul_rn(__fmul_rn(__fmul_rn(csharp2cuda_temp_31, b_scale), a_difference), a_difference);
#line 847 "StatisticsModule.cs"
                }
#line 847 "StatisticsModule.cs"
                else
#line 847 "StatisticsModule.cs"
                {
#line 847 "StatisticsModule.cs"
                    csharp2cuda_temp_30 = 0.0f;
#line 847 "StatisticsModule.cs"
                }
#line 847 "StatisticsModule.cs"
                (*(csharp2cuda_temp_27) = __fadd_rn(csharp2cuda_temp_28, csharp2cuda_temp_30));
                float* csharp2cuda_temp_32 = &(b_numerator);
#line 848 "StatisticsModule.cs"
                float csharp2cuda_temp_33 = *(csharp2cuda_temp_32);
#line 848 "StatisticsModule.cs"
                float csharp2cuda_temp_34 = (a)[index];
#line 848 "StatisticsModule.cs"
                float csharp2cuda_temp_35;
#line 848 "StatisticsModule.cs"
                if (((csharp2cuda_temp_34) != (0.0f)))
#line 848 "StatisticsModule.cs"
                {
#line 848 "StatisticsModule.cs"
                    float csharp2cuda_temp_36 = (a)[index];
#line 848 "StatisticsModule.cs"
                    csharp2cuda_temp_35 = __fmul_rn(__fmul_rn(__fmul_rn(csharp2cuda_temp_36, a_scale), b_difference), b_difference);
#line 848 "StatisticsModule.cs"
                }
#line 848 "StatisticsModule.cs"
                else
#line 848 "StatisticsModule.cs"
                {
#line 848 "StatisticsModule.cs"
                    csharp2cuda_temp_35 = 0.0f;
#line 848 "StatisticsModule.cs"
                }
#line 848 "StatisticsModule.cs"
                (*(csharp2cuda_temp_32) = __fadd_rn(csharp2cuda_temp_33, csharp2cuda_temp_35));
#line 844 "StatisticsModule.cs"
            }
#line 843 "StatisticsModule.cs"
            int* csharp2cuda_temp_24 = &(index);
#line 843 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
#line 843 "StatisticsModule.cs"
        }
#line 843 "StatisticsModule.cs"
    }
#line 850 "StatisticsModule.cs"
    float* csharp2cuda_temp_37 = &((values)[6]);
#line 850 "StatisticsModule.cs"
    float csharp2cuda_temp_38 = __fdiv_rn(a_mean, a_value_scale);
#line 850 "StatisticsModule.cs"
    (*(csharp2cuda_temp_37) = csharp2cuda_temp_38);
    float* csharp2cuda_temp_39 = &((values)[7]);
#line 851 "StatisticsModule.cs"
    float csharp2cuda_temp_40 = __fdiv_rn(a_numerator, b_sum);
#line 851 "StatisticsModule.cs"
    float csharp2cuda_temp_41 = __fdiv_rn(csharp2cuda_temp_40, a_value_scale);
#line 851 "StatisticsModule.cs"
    float csharp2cuda_temp_42 = __fdiv_rn(csharp2cuda_temp_41, a_value_scale);
#line 851 "StatisticsModule.cs"
    (*(csharp2cuda_temp_39) = csharp2cuda_temp_42);
    float* csharp2cuda_temp_43 = &((values)[10]);
#line 852 "StatisticsModule.cs"
    float csharp2cuda_temp_44 = __fdiv_rn(b_mean, b_value_scale);
#line 852 "StatisticsModule.cs"
    (*(csharp2cuda_temp_43) = csharp2cuda_temp_44);
    float* csharp2cuda_temp_45 = &((values)[11]);
#line 853 "StatisticsModule.cs"
    float csharp2cuda_temp_46 = __fdiv_rn(b_numerator, a_sum);
#line 853 "StatisticsModule.cs"
    float csharp2cuda_temp_47 = __fdiv_rn(csharp2cuda_temp_46, b_value_scale);
#line 853 "StatisticsModule.cs"
    float csharp2cuda_temp_48 = __fdiv_rn(csharp2cuda_temp_47, b_value_scale);
#line 853 "StatisticsModule.cs"
    (*(csharp2cuda_temp_45) = csharp2cuda_temp_48);
#line 811 "StatisticsModule.cs"
}

#line 154 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pearson(
    const float* left,
    const float* right,
    int count)
#line 159 "StatisticsModule.cs"
{
    return cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Correlation_f417a74ee02ec46f(left, right, ((int)(count)));
#line 159 "StatisticsModule.cs"
}

#line 116 "StatisticsModule.cs"
__device__ float mathblocks_statistics_population_covariance(
    const float* left,
    const float* right,
    int count)
#line 121 "StatisticsModule.cs"
{
    return cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Covariance_8796d262954e2488(left, right, ((int)(count)));
#line 121 "StatisticsModule.cs"
}

#line 858 "StatisticsModule.cs"
__device__ float mathblocks_statistics_pseudomedian(
    const float* values,
    int count,
    float* scratch)
#line 863 "StatisticsModule.cs"
{
    {
#line 864 "StatisticsModule.cs"
        int index = 0;
#line 864 "StatisticsModule.cs"
        while (true)
#line 864 "StatisticsModule.cs"
        {
#line 864 "StatisticsModule.cs"
            if (!(((index) < (count))))
#line 864 "StatisticsModule.cs"
                break;
            float* csharp2cuda_temp_1 = &((scratch)[index]);
#line 865 "StatisticsModule.cs"
            float csharp2cuda_temp_2 = (values)[index];
#line 865 "StatisticsModule.cs"
            (*(csharp2cuda_temp_1) = __fadd_rn(csharp2cuda_temp_2, 0.0f));
#line 864 "StatisticsModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 864 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 864 "StatisticsModule.cs"
        }
#line 864 "StatisticsModule.cs"
    }
#line 866 "StatisticsModule.cs"
    float* csharp2cuda_temp_3 = mathblocks_stable_merge_sort(scratch, csharp2cuda_pointer_add(scratch, count), count, false);
#line 866 "StatisticsModule.cs"
    return mathblocks_pseudomedian_of_sorted(csharp2cuda_temp_3, count);
#line 863 "StatisticsModule.cs"
}

#line 655 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_result_holds(float result, float source)
#line 655 "StatisticsModule.cs"
{
#line 657 "StatisticsModule.cs"
    bool csharp2cuda_temp_0;
#line 657 "StatisticsModule.cs"
    if (!(((source) == (0.0f))))
#line 657 "StatisticsModule.cs"
    {
#line 657 "StatisticsModule.cs"
        bool csharp2cuda_temp_1;
#line 657 "StatisticsModule.cs"
        if (((fabsf(result)) >= (2.3509887E-38f)))
#line 657 "StatisticsModule.cs"
        {
#line 657 "StatisticsModule.cs"
            csharp2cuda_temp_1 = isfinite(result);
#line 657 "StatisticsModule.cs"
        }
#line 657 "StatisticsModule.cs"
        else
#line 657 "StatisticsModule.cs"
        {
#line 657 "StatisticsModule.cs"
            csharp2cuda_temp_1 = false;
#line 657 "StatisticsModule.cs"
        }
#line 657 "StatisticsModule.cs"
        csharp2cuda_temp_0 = csharp2cuda_temp_1;
#line 657 "StatisticsModule.cs"
    }
#line 657 "StatisticsModule.cs"
    else
#line 657 "StatisticsModule.cs"
    {
#line 657 "StatisticsModule.cs"
        csharp2cuda_temp_0 = true;
#line 657 "StatisticsModule.cs"
    }
#line 657 "StatisticsModule.cs"
    return csharp2cuda_temp_0;
#line 655 "StatisticsModule.cs"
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

#line 661 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_weighted_mean_holds(float mean, float largest_weight, float growth)
#line 661 "StatisticsModule.cs"
{
#line 663 "StatisticsModule.cs"
    bool csharp2cuda_temp_0 = mathblocks_statistics_zero_or_from(mean, 1.4901161E-08f);
#line 663 "StatisticsModule.cs"
    bool csharp2cuda_temp_1;
#line 663 "StatisticsModule.cs"
    if (csharp2cuda_temp_0)
#line 663 "StatisticsModule.cs"
    {
#line 663 "StatisticsModule.cs"
        csharp2cuda_temp_1 = ((__fmul_rn(__fmul_rn(__fmul_rn(largest_weight, mean), mean), growth)) < (1.2379401E+27f));
#line 663 "StatisticsModule.cs"
    }
#line 663 "StatisticsModule.cs"
    else
#line 663 "StatisticsModule.cs"
    {
#line 663 "StatisticsModule.cs"
        csharp2cuda_temp_1 = false;
#line 663 "StatisticsModule.cs"
    }
#line 663 "StatisticsModule.cs"
    return csharp2cuda_temp_1;
#line 661 "StatisticsModule.cs"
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

#line 651 "StatisticsModule.cs"
__device__ bool mathblocks_statistics_zero_or_from(float value, float smallest)
#line 651 "StatisticsModule.cs"
{
    bool csharp2cuda_temp_0;
#line 652 "StatisticsModule.cs"
    if (!(((value) == (0.0f))))
#line 652 "StatisticsModule.cs"
    {
#line 652 "StatisticsModule.cs"
        csharp2cuda_temp_0 = ((fabsf(value)) >= (smallest));
#line 652 "StatisticsModule.cs"
    }
#line 652 "StatisticsModule.cs"
    else
#line 652 "StatisticsModule.cs"
    {
#line 652 "StatisticsModule.cs"
        csharp2cuda_temp_0 = true;
#line 652 "StatisticsModule.cs"
    }
#line 652 "StatisticsModule.cs"
    return csharp2cuda_temp_0;
#line 651 "StatisticsModule.cs"
}

#line 547 "StatisticsModule.cs"
__device__ int mathblocks_window_pair_series(
    const float* values,
    int count,
    float* kept,
    int capacity)
#line 553 "StatisticsModule.cs"
{
    if (((capacity) >= (8)))
    {
        float largest = 0.0f;
        float smallest = 0.0f;
        float sum = 0.0f;
        float* csharp2cuda_temp_0 = &(largest);
#line 559 "StatisticsModule.cs"
        float* csharp2cuda_temp_1 = &(smallest);
#line 559 "StatisticsModule.cs"
        float* csharp2cuda_temp_2 = &(sum);
#line 559 "StatisticsModule.cs"
        cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_LargestAndSum_0102421f4497bf87(values, count, csharp2cuda_temp_0, csharp2cuda_temp_1, csharp2cuda_temp_2);
        float scale = mathblocks_square_scale(largest, 31);
        float* csharp2cuda_temp_3 = &((kept)[0]);
#line 561 "StatisticsModule.cs"
        (*(csharp2cuda_temp_3) = largest);
        float* csharp2cuda_temp_4 = &((kept)[1]);
#line 562 "StatisticsModule.cs"
        (*(csharp2cuda_temp_4) = smallest);
        float* csharp2cuda_temp_5 = &((kept)[2]);
#line 563 "StatisticsModule.cs"
        (*(csharp2cuda_temp_5) = sum);
        float* csharp2cuda_temp_6 = &((kept)[3]);
#line 564 "StatisticsModule.cs"
        float csharp2cuda_temp_7 = cs2cuda_Supprocom_MathBlocks_MathBlockPairMoments_Mean_6d8207aee4786374(values, count, largest, sum);
#line 564 "StatisticsModule.cs"
        (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
        float* csharp2cuda_temp_8 = &((kept)[4]);
#line 565 "StatisticsModule.cs"
        float csharp2cuda_temp_9;
#line 565 "StatisticsModule.cs"
        if (((scale) == (1.0f)))
#line 565 "StatisticsModule.cs"
        {
#line 565 "StatisticsModule.cs"
            csharp2cuda_temp_9 = sum;
#line 565 "StatisticsModule.cs"
        }
#line 565 "StatisticsModule.cs"
        else
#line 565 "StatisticsModule.cs"
        {
#line 565 "StatisticsModule.cs"
            csharp2cuda_temp_9 = mathblocks_scaled_sum(values, count, scale);
#line 565 "StatisticsModule.cs"
        }
#line 565 "StatisticsModule.cs"
        (*(csharp2cuda_temp_8) = csharp2cuda_temp_9);
        float csharp2cuda_temp_10 = (kept)[3];
#line 566 "StatisticsModule.cs"
        float mean = __fmul_rn(csharp2cuda_temp_10, scale);
        float squares = 0.0f;
        {
#line 568 "StatisticsModule.cs"
            int index = 0;
#line 568 "StatisticsModule.cs"
            while (true)
#line 568 "StatisticsModule.cs"
            {
#line 568 "StatisticsModule.cs"
                if (!(((index) < (count))))
#line 568 "StatisticsModule.cs"
                    break;
                {
                    float csharp2cuda_temp_12 = (values)[index];
#line 570 "StatisticsModule.cs"
                    float deviation = __fsub_rn(__fmul_rn(csharp2cuda_temp_12, scale), mean);
                    float* csharp2cuda_temp_13 = &(squares);
#line 571 "StatisticsModule.cs"
                    float csharp2cuda_temp_14 = *(csharp2cuda_temp_13);
#line 571 "StatisticsModule.cs"
                    (*(csharp2cuda_temp_13) = __fadd_rn(csharp2cuda_temp_14, __fmul_rn(deviation, deviation)));
#line 569 "StatisticsModule.cs"
                }
#line 568 "StatisticsModule.cs"
                int* csharp2cuda_temp_11 = &(index);
#line 568 "StatisticsModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_11));
#line 568 "StatisticsModule.cs"
            }
#line 568 "StatisticsModule.cs"
        }
#line 573 "StatisticsModule.cs"
        float variance = __fdiv_rn(squares, ((float)(count)));
        float scaled_smallest = __fmul_rn(smallest, scale);
        bool csharp2cuda_temp_15;
#line 575 "StatisticsModule.cs"
        if (((largest) >= (9.094947E-13f)))
#line 575 "StatisticsModule.cs"
        {
#line 575 "StatisticsModule.cs"
            csharp2cuda_temp_15 = ((largest) < (1.5474251E+26f));
#line 575 "StatisticsModule.cs"
        }
#line 575 "StatisticsModule.cs"
        else
#line 575 "StatisticsModule.cs"
        {
#line 575 "StatisticsModule.cs"
            csharp2cuda_temp_15 = false;
#line 575 "StatisticsModule.cs"
        }
#line 575 "StatisticsModule.cs"
        bool csharp2cuda_temp_16;
#line 575 "StatisticsModule.cs"
        if (csharp2cuda_temp_15)
#line 575 "StatisticsModule.cs"
        {
#line 575 "StatisticsModule.cs"
            csharp2cuda_temp_16 = ((scaled_smallest) >= (1.4901161E-08f));
#line 575 "StatisticsModule.cs"
        }
#line 575 "StatisticsModule.cs"
        else
#line 575 "StatisticsModule.cs"
        {
#line 575 "StatisticsModule.cs"
            csharp2cuda_temp_16 = false;
#line 575 "StatisticsModule.cs"
        }
#line 575 "StatisticsModule.cs"
        bool csharp2cuda_temp_17;
#line 575 "StatisticsModule.cs"
        if (csharp2cuda_temp_16)
#line 575 "StatisticsModule.cs"
        {
#line 575 "StatisticsModule.cs"
            csharp2cuda_temp_17 = ((scaled_smallest) >= (__fmul_rn(__fmul_rn(largest, scale), 8.881784E-16f)));
#line 575 "StatisticsModule.cs"
        }
#line 575 "StatisticsModule.cs"
        else
#line 575 "StatisticsModule.cs"
        {
#line 575 "StatisticsModule.cs"
            csharp2cuda_temp_17 = false;
#line 575 "StatisticsModule.cs"
        }
#line 575 "StatisticsModule.cs"
        bool csharp2cuda_temp_18;
#line 575 "StatisticsModule.cs"
        if (csharp2cuda_temp_17)
#line 575 "StatisticsModule.cs"
        {
#line 575 "StatisticsModule.cs"
            csharp2cuda_temp_18 = mathblocks_statistics_zero_or_from(mean, 1.4901161E-08f);
#line 575 "StatisticsModule.cs"
        }
#line 575 "StatisticsModule.cs"
        else
#line 575 "StatisticsModule.cs"
        {
#line 575 "StatisticsModule.cs"
            csharp2cuda_temp_18 = false;
#line 575 "StatisticsModule.cs"
        }
#line 575 "StatisticsModule.cs"
        bool csharp2cuda_temp_19;
#line 575 "StatisticsModule.cs"
        if (csharp2cuda_temp_18)
#line 575 "StatisticsModule.cs"
        {
#line 575 "StatisticsModule.cs"
            csharp2cuda_temp_19 = mathblocks_statistics_zero_or_from(variance, 8.6736174E-19f);
#line 575 "StatisticsModule.cs"
        }
#line 575 "StatisticsModule.cs"
        else
#line 575 "StatisticsModule.cs"
        {
#line 575 "StatisticsModule.cs"
            csharp2cuda_temp_19 = false;
#line 575 "StatisticsModule.cs"
        }
#line 575 "StatisticsModule.cs"
        bool fits = csharp2cuda_temp_19;
#line 579 "StatisticsModule.cs"
        float growth = __fdiv_rn(mathblocks_square_scale(smallest, 31), scale);
        float* csharp2cuda_temp_20 = &((kept)[5]);
#line 580 "StatisticsModule.cs"
        float csharp2cuda_temp_21;
#line 580 "StatisticsModule.cs"
        if (fits)
#line 580 "StatisticsModule.cs"
        {
#line 580 "StatisticsModule.cs"
            csharp2cuda_temp_21 = scale;
#line 580 "StatisticsModule.cs"
        }
#line 580 "StatisticsModule.cs"
        else
#line 580 "StatisticsModule.cs"
        {
#line 580 "StatisticsModule.cs"
            csharp2cuda_temp_21 = 0.0f;
#line 580 "StatisticsModule.cs"
        }
#line 580 "StatisticsModule.cs"
        (*(csharp2cuda_temp_20) = csharp2cuda_temp_21);
        float* csharp2cuda_temp_22 = &((kept)[6]);
#line 581 "StatisticsModule.cs"
        (*(csharp2cuda_temp_22) = variance);
        float* csharp2cuda_temp_23 = &((kept)[7]);
#line 582 "StatisticsModule.cs"
        (*(csharp2cuda_temp_23) = __fmul_rn(growth, growth));
#line 555 "StatisticsModule.cs"
    }
#line 584 "StatisticsModule.cs"
    return 8;
#line 553 "StatisticsModule.cs"
}

#line 605 "StatisticsModule.cs"
__device__ void mathblocks_window_pair_values(
    const float* a,
    const float* b,
    int count,
    const float* a_kept,
    const float* b_kept,
    int capacity,
    float* values)
#line 614 "StatisticsModule.cs"
{
    bool csharp2cuda_temp_0;
#line 615 "StatisticsModule.cs"
    if (!(((capacity) < (8))))
#line 615 "StatisticsModule.cs"
    {
#line 615 "StatisticsModule.cs"
        csharp2cuda_temp_0 = ((count) < (1));
#line 615 "StatisticsModule.cs"
    }
#line 615 "StatisticsModule.cs"
    else
#line 615 "StatisticsModule.cs"
    {
#line 615 "StatisticsModule.cs"
        csharp2cuda_temp_0 = true;
#line 615 "StatisticsModule.cs"
    }
#line 615 "StatisticsModule.cs"
    if (csharp2cuda_temp_0)
    {
        {
#line 617 "StatisticsModule.cs"
            int index = 0;
#line 617 "StatisticsModule.cs"
            while (true)
#line 617 "StatisticsModule.cs"
            {
#line 617 "StatisticsModule.cs"
                if (!(((index) < (12))))
#line 617 "StatisticsModule.cs"
                    break;
                float* csharp2cuda_temp_2 = &((values)[index]);
#line 618 "StatisticsModule.cs"
                (*(csharp2cuda_temp_2) = mathblocks_quiet_nan());
#line 617 "StatisticsModule.cs"
                int* csharp2cuda_temp_1 = &(index);
#line 617 "StatisticsModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 617 "StatisticsModule.cs"
            }
#line 617 "StatisticsModule.cs"
        }
#line 619 "StatisticsModule.cs"
        return;
#line 616 "StatisticsModule.cs"
    }
#line 621 "StatisticsModule.cs"
    bool csharp2cuda_temp_3 = mathblocks_statistics_pair_scaled(a, b, count, a_kept, b_kept, values);
#line 621 "StatisticsModule.cs"
    if ((!(csharp2cuda_temp_3)))
    {
        mathblocks_statistics_pair_moments(a, b, count, a_kept, b_kept, values);
        mathblocks_statistics_pair_weighted(a, b, count, a_kept, b_kept, values);
#line 622 "StatisticsModule.cs"
    }
#line 626 "StatisticsModule.cs"
    {
#line 626 "StatisticsModule.cs"
        int index = 0;
#line 626 "StatisticsModule.cs"
        while (true)
#line 626 "StatisticsModule.cs"
        {
#line 626 "StatisticsModule.cs"
            if (!(((index) < (12))))
#line 626 "StatisticsModule.cs"
                break;
            float csharp2cuda_temp_5 = (values)[index];
#line 627 "StatisticsModule.cs"
            if ((!(isfinite(csharp2cuda_temp_5))))
#line 627 "StatisticsModule.cs"
            {
                float* csharp2cuda_temp_6 = &((values)[index]);
#line 628 "StatisticsModule.cs"
                (*(csharp2cuda_temp_6) = mathblocks_quiet_nan());
#line 627 "StatisticsModule.cs"
            }
#line 626 "StatisticsModule.cs"
            int* csharp2cuda_temp_4 = &(index);
#line 626 "StatisticsModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
#line 626 "StatisticsModule.cs"
        }
#line 626 "StatisticsModule.cs"
    }
#line 614 "StatisticsModule.cs"
}