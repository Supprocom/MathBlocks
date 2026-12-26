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

#line 89 "TransportModule.cs"
__device__ void mathblocks_transport_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 74 "TransportModule.cs"
__device__ float mathblocks_transport_mean_pairwise(
    const float* left,
    int left_count,
    const float* right,
    int right_count,
    float scale);

#line 89 "TransportModule.cs"
__device__ void mathblocks_transport_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 95 "TransportModule.cs"
{
    int thread = threadIdx.x;
    MathBlockSlot* csharp2cuda_temp_0;
#line 97 "TransportModule.cs"
    if (((input_count) > (0)))
#line 97 "TransportModule.cs"
    {
#line 97 "TransportModule.cs"
        csharp2cuda_temp_0 = (inputs)[0];
#line 97 "TransportModule.cs"
    }
#line 97 "TransportModule.cs"
    else
#line 97 "TransportModule.cs"
    {
#line 97 "TransportModule.cs"
        csharp2cuda_temp_0 = ((MathBlockSlot*)(nullptr));
#line 97 "TransportModule.cs"
    }
#line 97 "TransportModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_0;
    MathBlockSlot* csharp2cuda_temp_1;
#line 98 "TransportModule.cs"
    if (((input_count) > (1)))
#line 98 "TransportModule.cs"
    {
#line 98 "TransportModule.cs"
        csharp2cuda_temp_1 = (inputs)[1];
#line 98 "TransportModule.cs"
    }
#line 98 "TransportModule.cs"
    else
#line 98 "TransportModule.cs"
    {
#line 98 "TransportModule.cs"
        csharp2cuda_temp_1 = ((MathBlockSlot*)(nullptr));
#line 98 "TransportModule.cs"
    }
#line 98 "TransportModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_1;
    MathBlockSlot* csharp2cuda_temp_2;
#line 99 "TransportModule.cs"
    if (((input_count) > (2)))
#line 99 "TransportModule.cs"
    {
#line 99 "TransportModule.cs"
        csharp2cuda_temp_2 = (inputs)[2];
#line 99 "TransportModule.cs"
    }
#line 99 "TransportModule.cs"
    else
#line 99 "TransportModule.cs"
    {
#line 99 "TransportModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
#line 99 "TransportModule.cs"
    }
#line 99 "TransportModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_2;
    MathBlockSlot* csharp2cuda_temp_3;
#line 100 "TransportModule.cs"
    if (((input_count) > (3)))
#line 100 "TransportModule.cs"
    {
#line 100 "TransportModule.cs"
        csharp2cuda_temp_3 = (inputs)[3];
#line 100 "TransportModule.cs"
    }
#line 100 "TransportModule.cs"
    else
#line 100 "TransportModule.cs"
    {
#line 100 "TransportModule.cs"
        csharp2cuda_temp_3 = ((MathBlockSlot*)(nullptr));
#line 100 "TransportModule.cs"
    }
#line 100 "TransportModule.cs"
    const MathBlockSlot* fourth = csharp2cuda_temp_3;
    MathBlockSlot* csharp2cuda_temp_4;
#line 101 "TransportModule.cs"
    if (((input_count) > (4)))
#line 101 "TransportModule.cs"
    {
#line 101 "TransportModule.cs"
        csharp2cuda_temp_4 = (inputs)[4];
#line 101 "TransportModule.cs"
    }
#line 101 "TransportModule.cs"
    else
#line 101 "TransportModule.cs"
    {
#line 101 "TransportModule.cs"
        csharp2cuda_temp_4 = ((MathBlockSlot*)(nullptr));
#line 101 "TransportModule.cs"
    }
#line 101 "TransportModule.cs"
    const MathBlockSlot* fifth = csharp2cuda_temp_4;
    if (((thread) == (0)))
    {
        float* csharp2cuda_temp_5 = &((output)->scalar_value);
#line 104 "TransportModule.cs"
        (*(csharp2cuda_temp_5) = 0.0f);
        int* csharp2cuda_temp_6 = &((output)->boolean_value);
#line 105 "TransportModule.cs"
        (*(csharp2cuda_temp_6) = 0);
        int* csharp2cuda_temp_7 = &((output)->rows);
#line 106 "TransportModule.cs"
        (*(csharp2cuda_temp_7) = 0);
        int* csharp2cuda_temp_8 = &((output)->count);
#line 107 "TransportModule.cs"
        (*(csharp2cuda_temp_8) = 0);
        int* csharp2cuda_temp_9 = &((output)->valid);
#line 108 "TransportModule.cs"
        (*(csharp2cuda_temp_9) = 1);
        {
#line 109 "TransportModule.cs"
            int index = 0;
#line 109 "TransportModule.cs"
            while (true)
#line 109 "TransportModule.cs"
            {
#line 109 "TransportModule.cs"
                if (!(((index) < (input_count))))
#line 109 "TransportModule.cs"
                    break;
                MathBlockSlot* csharp2cuda_temp_11 = (inputs)[index];
#line 110 "TransportModule.cs"
                bool csharp2cuda_temp_12;
#line 110 "TransportModule.cs"
                if (!(((((void*)(csharp2cuda_temp_11))) == (((void*)(nullptr))))))
#line 110 "TransportModule.cs"
                {
#line 110 "TransportModule.cs"
                    MathBlockSlot* csharp2cuda_temp_13 = (inputs)[index];
#line 110 "TransportModule.cs"
                    bool csharp2cuda_temp_14 = (csharp2cuda_temp_13)->valid;
#line 110 "TransportModule.cs"
                    csharp2cuda_temp_12 = (!(csharp2cuda_temp_14));
#line 110 "TransportModule.cs"
                }
#line 110 "TransportModule.cs"
                else
#line 110 "TransportModule.cs"
                {
#line 110 "TransportModule.cs"
                    csharp2cuda_temp_12 = true;
#line 110 "TransportModule.cs"
                }
#line 110 "TransportModule.cs"
                if (csharp2cuda_temp_12)
#line 110 "TransportModule.cs"
                {
#line 110 "TransportModule.cs"
                    int* csharp2cuda_temp_15 = &((output)->valid);
#line 110 "TransportModule.cs"
                    (*(csharp2cuda_temp_15) = 0);
#line 110 "TransportModule.cs"
                }
#line 109 "TransportModule.cs"
                int* csharp2cuda_temp_10 = &(index);
#line 109 "TransportModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_10));
#line 109 "TransportModule.cs"
            }
#line 109 "TransportModule.cs"
        }
#line 103 "TransportModule.cs"
    }
#line 112 "TransportModule.cs"
    __syncthreads();
    bool csharp2cuda_temp_16 = (output)->valid;
#line 113 "TransportModule.cs"
    if ((!(csharp2cuda_temp_16)))
#line 113 "TransportModule.cs"
    {
        return;
#line 113 "TransportModule.cs"
    }
#line 116 "TransportModule.cs"
    float* csharp2cuda_temp_17;
#line 116 "TransportModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
#line 116 "TransportModule.cs"
    {
#line 116 "TransportModule.cs"
        csharp2cuda_temp_17 = ((float*)(nullptr));
#line 116 "TransportModule.cs"
    }
#line 116 "TransportModule.cs"
    else
#line 116 "TransportModule.cs"
    {
#line 116 "TransportModule.cs"
        unsigned long long csharp2cuda_temp_18 = (first)->data_pointer;
#line 116 "TransportModule.cs"
        csharp2cuda_temp_17 = ((float*)(csharp2cuda_temp_18));
#line 116 "TransportModule.cs"
    }
#line 116 "TransportModule.cs"
    const float* a = csharp2cuda_temp_17;
    float* csharp2cuda_temp_19;
#line 117 "TransportModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
#line 117 "TransportModule.cs"
    {
#line 117 "TransportModule.cs"
        csharp2cuda_temp_19 = ((float*)(nullptr));
#line 117 "TransportModule.cs"
    }
#line 117 "TransportModule.cs"
    else
#line 117 "TransportModule.cs"
    {
#line 117 "TransportModule.cs"
        unsigned long long csharp2cuda_temp_20 = (second)->data_pointer;
#line 117 "TransportModule.cs"
        csharp2cuda_temp_19 = ((float*)(csharp2cuda_temp_20));
#line 117 "TransportModule.cs"
    }
#line 117 "TransportModule.cs"
    const float* b = csharp2cuda_temp_19;
    float* csharp2cuda_temp_21;
#line 118 "TransportModule.cs"
    if (((((void*)(third))) == (((void*)(nullptr)))))
#line 118 "TransportModule.cs"
    {
#line 118 "TransportModule.cs"
        csharp2cuda_temp_21 = ((float*)(nullptr));
#line 118 "TransportModule.cs"
    }
#line 118 "TransportModule.cs"
    else
#line 118 "TransportModule.cs"
    {
#line 118 "TransportModule.cs"
        unsigned long long csharp2cuda_temp_22 = (third)->data_pointer;
#line 118 "TransportModule.cs"
        csharp2cuda_temp_21 = ((float*)(csharp2cuda_temp_22));
#line 118 "TransportModule.cs"
    }
#line 118 "TransportModule.cs"
    const float* c = csharp2cuda_temp_21;
    float* csharp2cuda_temp_23;
#line 119 "TransportModule.cs"
    if (((((void*)(fourth))) == (((void*)(nullptr)))))
#line 119 "TransportModule.cs"
    {
#line 119 "TransportModule.cs"
        csharp2cuda_temp_23 = ((float*)(nullptr));
#line 119 "TransportModule.cs"
    }
#line 119 "TransportModule.cs"
    else
#line 119 "TransportModule.cs"
    {
#line 119 "TransportModule.cs"
        unsigned long long csharp2cuda_temp_24 = (fourth)->data_pointer;
#line 119 "TransportModule.cs"
        csharp2cuda_temp_23 = ((float*)(csharp2cuda_temp_24));
#line 119 "TransportModule.cs"
    }
#line 119 "TransportModule.cs"
    const float* d = csharp2cuda_temp_23;
    unsigned long long csharp2cuda_temp_25 = (output)->data_pointer;
#line 120 "TransportModule.cs"
    float* result = ((float*)(csharp2cuda_temp_25));
    unsigned long long csharp2cuda_temp_26 = (output)->scratch_pointer;
#line 121 "TransportModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_26));
#line 123 "TransportModule.cs"
    if (((thread) == (0)))
    {
        switch (opcode)
#line 125 "TransportModule.cs"
        {
#line 127 "TransportModule.cs"
            case 0:
#line 127 "TransportModule.cs"
                {
                    int csharp2cuda_temp_27 = (first)->rows;
#line 128 "TransportModule.cs"
                    int csharp2cuda_temp_28 = (first)->columns;
#line 128 "TransportModule.cs"
                    bool csharp2cuda_temp_29;
#line 128 "TransportModule.cs"
                    if (!(((csharp2cuda_temp_27) != (csharp2cuda_temp_28))))
#line 128 "TransportModule.cs"
                    {
#line 128 "TransportModule.cs"
                        int csharp2cuda_temp_30 = (second)->count;
#line 128 "TransportModule.cs"
                        int csharp2cuda_temp_31 = (first)->rows;
#line 128 "TransportModule.cs"
                        csharp2cuda_temp_29 = ((csharp2cuda_temp_30) != (csharp2cuda_temp_31));
#line 128 "TransportModule.cs"
                    }
#line 128 "TransportModule.cs"
                    else
#line 128 "TransportModule.cs"
                    {
#line 128 "TransportModule.cs"
                        csharp2cuda_temp_29 = true;
#line 128 "TransportModule.cs"
                    }
#line 128 "TransportModule.cs"
                    if (csharp2cuda_temp_29)
                    {
                        int* csharp2cuda_temp_32 = &((output)->valid);
#line 130 "TransportModule.cs"
                        (*(csharp2cuda_temp_32) = 0);
                        break;
#line 129 "TransportModule.cs"
                    }
#line 133 "TransportModule.cs"
                    {
                        float total = 0.0f;
                        {
#line 135 "TransportModule.cs"
                            int row = 0;
#line 135 "TransportModule.cs"
                            while (true)
#line 135 "TransportModule.cs"
                            {
#line 135 "TransportModule.cs"
                                int csharp2cuda_temp_34 = (first)->rows;
#line 135 "TransportModule.cs"
                                if (!(((row) < (csharp2cuda_temp_34))))
#line 135 "TransportModule.cs"
                                    break;
                                {
                                    int column = 0;
                                    float csharp2cuda_temp_35 = (b)[row];
#line 138 "TransportModule.cs"
                                    int* csharp2cuda_temp_36 = &(column);
#line 138 "TransportModule.cs"
                                    bool csharp2cuda_temp_37 = mathblocks_nonnegative_integer(csharp2cuda_temp_35, csharp2cuda_temp_36);
#line 138 "TransportModule.cs"
                                    bool csharp2cuda_temp_38;
#line 138 "TransportModule.cs"
                                    if (!((!(csharp2cuda_temp_37))))
#line 138 "TransportModule.cs"
                                    {
#line 138 "TransportModule.cs"
                                        int csharp2cuda_temp_39 = (first)->columns;
#line 138 "TransportModule.cs"
                                        csharp2cuda_temp_38 = ((column) >= (csharp2cuda_temp_39));
#line 138 "TransportModule.cs"
                                    }
#line 138 "TransportModule.cs"
                                    else
#line 138 "TransportModule.cs"
                                    {
#line 138 "TransportModule.cs"
                                        csharp2cuda_temp_38 = true;
#line 138 "TransportModule.cs"
                                    }
#line 138 "TransportModule.cs"
                                    if (csharp2cuda_temp_38)
                                    {
                                        int* csharp2cuda_temp_40 = &((output)->valid);
#line 140 "TransportModule.cs"
                                        (*(csharp2cuda_temp_40) = 0);
                                        break;
#line 139 "TransportModule.cs"
                                    }
#line 143 "TransportModule.cs"
                                    float* csharp2cuda_temp_41 = &(total);
#line 143 "TransportModule.cs"
                                    float csharp2cuda_temp_42 = *(csharp2cuda_temp_41);
#line 143 "TransportModule.cs"
                                    int csharp2cuda_temp_43 = (first)->columns;
#line 143 "TransportModule.cs"
                                    float csharp2cuda_temp_44 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_43), column)];
#line 143 "TransportModule.cs"
                                    (*(csharp2cuda_temp_41) = __fadd_rn(csharp2cuda_temp_42, csharp2cuda_temp_44));
#line 136 "TransportModule.cs"
                                }
#line 135 "TransportModule.cs"
                                int* csharp2cuda_temp_33 = &(row);
#line 135 "TransportModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_33));
#line 135 "TransportModule.cs"
                            }
#line 135 "TransportModule.cs"
                        }
#line 145 "TransportModule.cs"
                        float* csharp2cuda_temp_45 = &((output)->scalar_value);
#line 145 "TransportModule.cs"
                        (*(csharp2cuda_temp_45) = total);
                        break;
#line 133 "TransportModule.cs"
                    }
#line 127 "TransportModule.cs"
                }
#line 148 "TransportModule.cs"
            case 1:
#line 148 "TransportModule.cs"
                {
                    int csharp2cuda_temp_46 = (first)->rows;
#line 149 "TransportModule.cs"
                    int csharp2cuda_temp_47 = (second)->rows;
#line 149 "TransportModule.cs"
                    bool csharp2cuda_temp_48;
#line 149 "TransportModule.cs"
                    if (!(((csharp2cuda_temp_46) != (csharp2cuda_temp_47))))
#line 149 "TransportModule.cs"
                    {
#line 149 "TransportModule.cs"
                        int csharp2cuda_temp_49 = (first)->columns;
#line 149 "TransportModule.cs"
                        int csharp2cuda_temp_50 = (second)->columns;
#line 149 "TransportModule.cs"
                        csharp2cuda_temp_48 = ((csharp2cuda_temp_49) != (csharp2cuda_temp_50));
#line 149 "TransportModule.cs"
                    }
#line 149 "TransportModule.cs"
                    else
#line 149 "TransportModule.cs"
                    {
#line 149 "TransportModule.cs"
                        csharp2cuda_temp_48 = true;
#line 149 "TransportModule.cs"
                    }
#line 149 "TransportModule.cs"
                    if (csharp2cuda_temp_48)
                    {
                        int* csharp2cuda_temp_51 = &((output)->valid);
#line 151 "TransportModule.cs"
                        (*(csharp2cuda_temp_51) = 0);
                        break;
#line 150 "TransportModule.cs"
                    }
#line 154 "TransportModule.cs"
                    {
                        float total = 0.0f;
                        {
#line 156 "TransportModule.cs"
                            int row = 0;
#line 156 "TransportModule.cs"
                            while (true)
#line 156 "TransportModule.cs"
                            {
#line 156 "TransportModule.cs"
                                int csharp2cuda_temp_53 = (first)->rows;
#line 156 "TransportModule.cs"
                                if (!(((row) < (csharp2cuda_temp_53))))
#line 156 "TransportModule.cs"
                                    break;
                                {
#line 157 "TransportModule.cs"
                                    int column = 0;
#line 157 "TransportModule.cs"
                                    while (true)
#line 157 "TransportModule.cs"
                                    {
#line 157 "TransportModule.cs"
                                        int csharp2cuda_temp_55 = (first)->columns;
#line 157 "TransportModule.cs"
                                        if (!(((column) < (csharp2cuda_temp_55))))
#line 157 "TransportModule.cs"
                                            break;
                                        float* csharp2cuda_temp_56 = &(total);
#line 158 "TransportModule.cs"
                                        float csharp2cuda_temp_57 = *(csharp2cuda_temp_56);
#line 158 "TransportModule.cs"
                                        int csharp2cuda_temp_58 = (first)->columns;
#line 158 "TransportModule.cs"
                                        float csharp2cuda_temp_59 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_58), column)];
                                        int csharp2cuda_temp_60 = (first)->columns;
#line 159 "TransportModule.cs"
                                        float csharp2cuda_temp_61 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_60), column)];
#line 158 "TransportModule.cs"
                                        (*(csharp2cuda_temp_56) = __fadd_rn(csharp2cuda_temp_57, __fmul_rn(csharp2cuda_temp_59, csharp2cuda_temp_61)));
#line 157 "TransportModule.cs"
                                        int* csharp2cuda_temp_54 = &(column);
#line 157 "TransportModule.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_54));
#line 157 "TransportModule.cs"
                                    }
#line 157 "TransportModule.cs"
                                }
#line 156 "TransportModule.cs"
                                int* csharp2cuda_temp_52 = &(row);
#line 156 "TransportModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_52));
#line 156 "TransportModule.cs"
                            }
#line 156 "TransportModule.cs"
                        }
#line 160 "TransportModule.cs"
                        float* csharp2cuda_temp_62 = &((output)->scalar_value);
#line 160 "TransportModule.cs"
                        (*(csharp2cuda_temp_62) = total);
                        break;
#line 154 "TransportModule.cs"
                    }
#line 148 "TransportModule.cs"
                }
#line 163 "TransportModule.cs"
            case 2:
#line 163 "TransportModule.cs"
                {
                    int csharp2cuda_temp_63 = (first)->count;
#line 164 "TransportModule.cs"
                    bool csharp2cuda_temp_64;
#line 164 "TransportModule.cs"
                    if (!(((csharp2cuda_temp_63) <= (0))))
#line 164 "TransportModule.cs"
                    {
#line 164 "TransportModule.cs"
                        int csharp2cuda_temp_65 = (second)->count;
#line 164 "TransportModule.cs"
                        csharp2cuda_temp_64 = ((csharp2cuda_temp_65) <= (0));
#line 164 "TransportModule.cs"
                    }
#line 164 "TransportModule.cs"
                    else
#line 164 "TransportModule.cs"
                    {
#line 164 "TransportModule.cs"
                        csharp2cuda_temp_64 = true;
#line 164 "TransportModule.cs"
                    }
#line 164 "TransportModule.cs"
                    if (csharp2cuda_temp_64)
                    {
                        int* csharp2cuda_temp_66 = &((output)->valid);
#line 166 "TransportModule.cs"
                        (*(csharp2cuda_temp_66) = 0);
                        break;
#line 165 "TransportModule.cs"
                    }
#line 169 "TransportModule.cs"
                    {
#line 171 "TransportModule.cs"
                        float largest = 0.0f;
                        {
#line 172 "TransportModule.cs"
                            int index = 0;
#line 172 "TransportModule.cs"
                            while (true)
#line 172 "TransportModule.cs"
                            {
#line 172 "TransportModule.cs"
                                int csharp2cuda_temp_68 = (first)->count;
#line 172 "TransportModule.cs"
                                if (!(((index) < (csharp2cuda_temp_68))))
#line 172 "TransportModule.cs"
                                    break;
                                float* csharp2cuda_temp_69 = &(largest);
#line 173 "TransportModule.cs"
                                float csharp2cuda_temp_70 = (a)[index];
#line 173 "TransportModule.cs"
                                float csharp2cuda_temp_71;
#line 173 "TransportModule.cs"
                                if (((fabsf(csharp2cuda_temp_70)) > (largest)))
#line 173 "TransportModule.cs"
                                {
#line 173 "TransportModule.cs"
                                    float csharp2cuda_temp_72 = (a)[index];
#line 173 "TransportModule.cs"
                                    csharp2cuda_temp_71 = fabsf(csharp2cuda_temp_72);
#line 173 "TransportModule.cs"
                                }
#line 173 "TransportModule.cs"
                                else
#line 173 "TransportModule.cs"
                                {
#line 173 "TransportModule.cs"
                                    csharp2cuda_temp_71 = largest;
#line 173 "TransportModule.cs"
                                }
#line 173 "TransportModule.cs"
                                (*(csharp2cuda_temp_69) = csharp2cuda_temp_71);
#line 172 "TransportModule.cs"
                                int* csharp2cuda_temp_67 = &(index);
#line 172 "TransportModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_67));
#line 172 "TransportModule.cs"
                            }
#line 172 "TransportModule.cs"
                        }
#line 174 "TransportModule.cs"
                        {
#line 174 "TransportModule.cs"
                            int index = 0;
#line 174 "TransportModule.cs"
                            while (true)
#line 174 "TransportModule.cs"
                            {
#line 174 "TransportModule.cs"
                                int csharp2cuda_temp_74 = (second)->count;
#line 174 "TransportModule.cs"
                                if (!(((index) < (csharp2cuda_temp_74))))
#line 174 "TransportModule.cs"
                                    break;
                                float* csharp2cuda_temp_75 = &(largest);
#line 175 "TransportModule.cs"
                                float csharp2cuda_temp_76 = (b)[index];
#line 175 "TransportModule.cs"
                                float csharp2cuda_temp_77;
#line 175 "TransportModule.cs"
                                if (((fabsf(csharp2cuda_temp_76)) > (largest)))
#line 175 "TransportModule.cs"
                                {
#line 175 "TransportModule.cs"
                                    float csharp2cuda_temp_78 = (b)[index];
#line 175 "TransportModule.cs"
                                    csharp2cuda_temp_77 = fabsf(csharp2cuda_temp_78);
#line 175 "TransportModule.cs"
                                }
#line 175 "TransportModule.cs"
                                else
#line 175 "TransportModule.cs"
                                {
#line 175 "TransportModule.cs"
                                    csharp2cuda_temp_77 = largest;
#line 175 "TransportModule.cs"
                                }
#line 175 "TransportModule.cs"
                                (*(csharp2cuda_temp_75) = csharp2cuda_temp_77);
#line 174 "TransportModule.cs"
                                int* csharp2cuda_temp_73 = &(index);
#line 174 "TransportModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_73));
#line 174 "TransportModule.cs"
                            }
#line 174 "TransportModule.cs"
                        }
#line 176 "TransportModule.cs"
                        float scale = mathblocks_even_scale(largest, 47);
#line 178 "TransportModule.cs"
                        int csharp2cuda_temp_79 = (first)->count;
#line 178 "TransportModule.cs"
                        int csharp2cuda_temp_80 = (second)->count;
#line 177 "TransportModule.cs"
                        float cross = mathblocks_transport_mean_pairwise(a, csharp2cuda_temp_79, b, csharp2cuda_temp_80, scale);
#line 180 "TransportModule.cs"
                        int csharp2cuda_temp_81 = (first)->count;
#line 180 "TransportModule.cs"
                        int csharp2cuda_temp_82 = (first)->count;
#line 179 "TransportModule.cs"
                        float left_within = mathblocks_transport_mean_pairwise(a, csharp2cuda_temp_81, a, csharp2cuda_temp_82, scale);
#line 182 "TransportModule.cs"
                        int csharp2cuda_temp_83 = (second)->count;
#line 182 "TransportModule.cs"
                        int csharp2cuda_temp_84 = (second)->count;
#line 181 "TransportModule.cs"
                        float right_within = mathblocks_transport_mean_pairwise(b, csharp2cuda_temp_83, b, csharp2cuda_temp_84, scale);
#line 183 "TransportModule.cs"
                        float squared = __fsub_rn(__fsub_rn(__fmul_rn(2.0f, cross), left_within), right_within);
#line 185 "TransportModule.cs"
                        float* csharp2cuda_temp_85 = &((output)->scalar_value);
#line 185 "TransportModule.cs"
                        float csharp2cuda_temp_86 = __fdiv_rn(mathblocks_square_root(mathblocks_maximum(squared, 0.0f)), mathblocks_square_root(scale));
#line 185 "TransportModule.cs"
                        (*(csharp2cuda_temp_85) = csharp2cuda_temp_86);
                        break;
#line 169 "TransportModule.cs"
                    }
#line 163 "TransportModule.cs"
                }
#line 188 "TransportModule.cs"
            case 3:
#line 188 "TransportModule.cs"
                {
                    int csharp2cuda_temp_87 = (first)->rows;
#line 189 "TransportModule.cs"
                    int csharp2cuda_temp_88 = (first)->columns;
#line 189 "TransportModule.cs"
                    bool csharp2cuda_temp_89;
#line 189 "TransportModule.cs"
                    if (!(((csharp2cuda_temp_87) != (csharp2cuda_temp_88))))
#line 189 "TransportModule.cs"
                    {
#line 189 "TransportModule.cs"
                        int csharp2cuda_temp_90 = (first)->rows;
#line 189 "TransportModule.cs"
                        csharp2cuda_temp_89 = ((csharp2cuda_temp_90) > (mathblocks_limit_explicit_subset_size()));
#line 189 "TransportModule.cs"
                    }
#line 189 "TransportModule.cs"
                    else
#line 189 "TransportModule.cs"
                    {
#line 189 "TransportModule.cs"
                        csharp2cuda_temp_89 = true;
#line 189 "TransportModule.cs"
                    }
#line 189 "TransportModule.cs"
                    bool csharp2cuda_temp_91;
#line 189 "TransportModule.cs"
                    if (!(csharp2cuda_temp_89))
#line 189 "TransportModule.cs"
                    {
#line 189 "TransportModule.cs"
                        csharp2cuda_temp_91 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 189 "TransportModule.cs"
                    }
#line 189 "TransportModule.cs"
                    else
#line 189 "TransportModule.cs"
                    {
#line 189 "TransportModule.cs"
                        csharp2cuda_temp_91 = true;
#line 189 "TransportModule.cs"
                    }
#line 189 "TransportModule.cs"
                    if (csharp2cuda_temp_91)
                    {
                        int* csharp2cuda_temp_92 = &((output)->valid);
#line 191 "TransportModule.cs"
                        (*(csharp2cuda_temp_92) = 0);
                        break;
#line 190 "TransportModule.cs"
                    }
#line 194 "TransportModule.cs"
                    {
                        int size = (first)->rows;
                        int state_count = csharp2cuda_i32_shl(1, size);
                        bool csharp2cuda_temp_93 = mathblocks_sequence_set_vector_shape(output, size);
#line 197 "TransportModule.cs"
                        if ((!(csharp2cuda_temp_93)))
#line 197 "TransportModule.cs"
                        {
                            break;
#line 197 "TransportModule.cs"
                        }
#line 199 "TransportModule.cs"
                        float* values = scratch;
                        int* previous_mask = ((int*)(csharp2cuda_pointer_add(values, state_count)));
                        int* chosen_column = csharp2cuda_pointer_add(previous_mask, state_count);
                        {
#line 202 "TransportModule.cs"
                            int index = 0;
#line 202 "TransportModule.cs"
                            while (true)
#line 202 "TransportModule.cs"
                            {
#line 202 "TransportModule.cs"
                                if (!(((index) < (state_count))))
#line 202 "TransportModule.cs"
                                    break;
                                {
                                    float* csharp2cuda_temp_95 = &((values)[index]);
#line 204 "TransportModule.cs"
                                    (*(csharp2cuda_temp_95) = mathblocks_positive_infinity());
                                    int* csharp2cuda_temp_96 = &((previous_mask)[index]);
#line 205 "TransportModule.cs"
                                    (*(csharp2cuda_temp_96) = 0);
                                    int* csharp2cuda_temp_97 = &((chosen_column)[index]);
#line 206 "TransportModule.cs"
                                    (*(csharp2cuda_temp_97) = 0);
#line 203 "TransportModule.cs"
                                }
#line 202 "TransportModule.cs"
                                int* csharp2cuda_temp_94 = &(index);
#line 202 "TransportModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_94));
#line 202 "TransportModule.cs"
                            }
#line 202 "TransportModule.cs"
                        }
#line 208 "TransportModule.cs"
                        float* csharp2cuda_temp_98 = &((values)[0]);
#line 208 "TransportModule.cs"
                        (*(csharp2cuda_temp_98) = 0.0f);
                        {
#line 209 "TransportModule.cs"
                            int mask = 0;
#line 209 "TransportModule.cs"
                            while (true)
#line 209 "TransportModule.cs"
                            {
#line 209 "TransportModule.cs"
                                if (!(((mask) < (state_count))))
#line 209 "TransportModule.cs"
                                    break;
                                {
                                    int row = mathblocks_advanced_popcount(mask);
                                    bool csharp2cuda_temp_100;
#line 212 "TransportModule.cs"
                                    if (!(((row) >= (size))))
#line 212 "TransportModule.cs"
                                    {
#line 212 "TransportModule.cs"
                                        float csharp2cuda_temp_101 = (values)[mask];
#line 212 "TransportModule.cs"
                                        csharp2cuda_temp_100 = (!(isfinite(csharp2cuda_temp_101)));
#line 212 "TransportModule.cs"
                                    }
#line 212 "TransportModule.cs"
                                    else
#line 212 "TransportModule.cs"
                                    {
#line 212 "TransportModule.cs"
                                        csharp2cuda_temp_100 = true;
#line 212 "TransportModule.cs"
                                    }
#line 212 "TransportModule.cs"
                                    if (csharp2cuda_temp_100)
#line 212 "TransportModule.cs"
                                    {
                                        goto csharp2cuda_for_continue_8;
#line 212 "TransportModule.cs"
                                    }
#line 214 "TransportModule.cs"
                                    {
#line 214 "TransportModule.cs"
                                        int column = 0;
#line 214 "TransportModule.cs"
                                        while (true)
#line 214 "TransportModule.cs"
                                        {
#line 214 "TransportModule.cs"
                                            if (!(((column) < (size))))
#line 214 "TransportModule.cs"
                                                break;
                                            {
                                                if (((csharp2cuda_i32_and(mask, csharp2cuda_i32_shl(1, column))) != (0)))
#line 216 "TransportModule.cs"
                                                {
                                                    goto csharp2cuda_for_continue_7;
#line 216 "TransportModule.cs"
                                                }
#line 218 "TransportModule.cs"
                                                int next = csharp2cuda_i32_or(mask, csharp2cuda_i32_shl(1, column));
                                                float csharp2cuda_temp_103 = (values)[mask];
#line 219 "TransportModule.cs"
                                                float csharp2cuda_temp_104 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, size), column)];
#line 219 "TransportModule.cs"
                                                float candidate = __fadd_rn(csharp2cuda_temp_103, csharp2cuda_temp_104);
                                                float csharp2cuda_temp_105 = (values)[next];
#line 220 "TransportModule.cs"
                                                if (((candidate) >= (csharp2cuda_temp_105)))
#line 220 "TransportModule.cs"
                                                {
                                                    goto csharp2cuda_for_continue_7;
#line 220 "TransportModule.cs"
                                                }
#line 222 "TransportModule.cs"
                                                float* csharp2cuda_temp_106 = &((values)[next]);
#line 222 "TransportModule.cs"
                                                (*(csharp2cuda_temp_106) = candidate);
                                                int* csharp2cuda_temp_107 = &((previous_mask)[next]);
#line 223 "TransportModule.cs"
                                                (*(csharp2cuda_temp_107) = mask);
                                                int* csharp2cuda_temp_108 = &((chosen_column)[next]);
#line 224 "TransportModule.cs"
                                                (*(csharp2cuda_temp_108) = column);
#line 215 "TransportModule.cs"
                                            }
#line 214 "TransportModule.cs"
                                            csharp2cuda_for_continue_7:
#line 214 "TransportModule.cs"
                                            int* csharp2cuda_temp_102 = &(column);
#line 214 "TransportModule.cs"
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_102));
#line 214 "TransportModule.cs"
                                        }
#line 214 "TransportModule.cs"
                                    }
#line 210 "TransportModule.cs"
                                }
#line 209 "TransportModule.cs"
                                csharp2cuda_for_continue_8:
#line 209 "TransportModule.cs"
                                int* csharp2cuda_temp_99 = &(mask);
#line 209 "TransportModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_99));
#line 209 "TransportModule.cs"
                            }
#line 209 "TransportModule.cs"
                        }
#line 227 "TransportModule.cs"
                        int current = csharp2cuda_i32_sub(state_count, 1);
                        {
#line 228 "TransportModule.cs"
                            int row = csharp2cuda_i32_sub(size, 1);
#line 228 "TransportModule.cs"
                            while (true)
#line 228 "TransportModule.cs"
                            {
#line 228 "TransportModule.cs"
                                if (!(((row) >= (0))))
#line 228 "TransportModule.cs"
                                    break;
                                {
                                    float* csharp2cuda_temp_110 = &((result)[row]);
#line 230 "TransportModule.cs"
                                    int csharp2cuda_temp_111 = (chosen_column)[current];
#line 230 "TransportModule.cs"
                                    (*(csharp2cuda_temp_110) = ((float)(csharp2cuda_temp_111)));
                                    int* csharp2cuda_temp_112 = &(current);
#line 231 "TransportModule.cs"
                                    int csharp2cuda_temp_113 = (previous_mask)[current];
#line 231 "TransportModule.cs"
                                    (*(csharp2cuda_temp_112) = csharp2cuda_temp_113);
#line 229 "TransportModule.cs"
                                }
#line 228 "TransportModule.cs"
                                int* csharp2cuda_temp_109 = &(row);
#line 228 "TransportModule.cs"
                                csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_109));
#line 228 "TransportModule.cs"
                            }
#line 228 "TransportModule.cs"
                        }
#line 233 "TransportModule.cs"
                        break;
#line 194 "TransportModule.cs"
                    }
#line 188 "TransportModule.cs"
                }
#line 235 "TransportModule.cs"
            case 4:
#line 235 "TransportModule.cs"
                {
                    int csharp2cuda_temp_114 = (first)->count;
#line 236 "TransportModule.cs"
                    int csharp2cuda_temp_115 = (second)->count;
#line 236 "TransportModule.cs"
                    bool csharp2cuda_temp_116 = mathblocks_sequence_set_matrix_shape(output, csharp2cuda_temp_114, csharp2cuda_temp_115);
#line 236 "TransportModule.cs"
                    if ((!(csharp2cuda_temp_116)))
#line 236 "TransportModule.cs"
                    {
                        break;
#line 236 "TransportModule.cs"
                    }
#line 238 "TransportModule.cs"
                    int csharp2cuda_temp_117 = (first)->count;
#line 238 "TransportModule.cs"
                    bool csharp2cuda_temp_118;
#line 238 "TransportModule.cs"
                    if (!((!(mathblocks_advanced_distribution(a, csharp2cuda_temp_117)))))
#line 238 "TransportModule.cs"
                    {
                        int csharp2cuda_temp_119 = (second)->count;
#line 238 "TransportModule.cs"
                        csharp2cuda_temp_118 = (!(mathblocks_advanced_distribution(b, csharp2cuda_temp_119)));
#line 238 "TransportModule.cs"
                    }
#line 238 "TransportModule.cs"
                    else
#line 238 "TransportModule.cs"
                    {
#line 238 "TransportModule.cs"
                        csharp2cuda_temp_118 = true;
#line 238 "TransportModule.cs"
                    }
#line 238 "TransportModule.cs"
                    if (csharp2cuda_temp_118)
#line 240 "TransportModule.cs"
                    {
                        int* csharp2cuda_temp_120 = &((output)->valid);
#line 241 "TransportModule.cs"
                        (*(csharp2cuda_temp_120) = 0);
                        break;
#line 240 "TransportModule.cs"
                    }
#line 244 "TransportModule.cs"
                    {
#line 244 "TransportModule.cs"
                        int index = 0;
#line 244 "TransportModule.cs"
                        while (true)
#line 244 "TransportModule.cs"
                        {
#line 244 "TransportModule.cs"
                            int csharp2cuda_temp_122 = (output)->count;
#line 244 "TransportModule.cs"
                            if (!(((index) < (csharp2cuda_temp_122))))
#line 244 "TransportModule.cs"
                                break;
                            float* csharp2cuda_temp_123 = &((result)[index]);
#line 245 "TransportModule.cs"
                            (*(csharp2cuda_temp_123) = 0.0f);
#line 244 "TransportModule.cs"
                            int* csharp2cuda_temp_121 = &(index);
#line 244 "TransportModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_121));
#line 244 "TransportModule.cs"
                        }
#line 244 "TransportModule.cs"
                    }
#line 246 "TransportModule.cs"
                    {
                        int left_index = 0;
                        int right_index = 0;
                        float left_remaining = (a)[0];
                        float right_remaining = (b)[0];
                        while (true)
#line 251 "TransportModule.cs"
                        {
#line 251 "TransportModule.cs"
                            int csharp2cuda_temp_124 = (first)->count;
#line 251 "TransportModule.cs"
                            bool csharp2cuda_temp_125;
#line 251 "TransportModule.cs"
                            if (((left_index) < (csharp2cuda_temp_124)))
#line 251 "TransportModule.cs"
                            {
#line 251 "TransportModule.cs"
                                int csharp2cuda_temp_126 = (second)->count;
#line 251 "TransportModule.cs"
                                csharp2cuda_temp_125 = ((right_index) < (csharp2cuda_temp_126));
#line 251 "TransportModule.cs"
                            }
#line 251 "TransportModule.cs"
                            else
#line 251 "TransportModule.cs"
                            {
#line 251 "TransportModule.cs"
                                csharp2cuda_temp_125 = false;
#line 251 "TransportModule.cs"
                            }
#line 251 "TransportModule.cs"
                            if (!(csharp2cuda_temp_125))
#line 251 "TransportModule.cs"
                                break;
                            {
                                float csharp2cuda_temp_127;
#line 253 "TransportModule.cs"
                                if (((left_remaining) < (right_remaining)))
#line 253 "TransportModule.cs"
                                {
#line 253 "TransportModule.cs"
                                    csharp2cuda_temp_127 = left_remaining;
#line 253 "TransportModule.cs"
                                }
#line 253 "TransportModule.cs"
                                else
#line 253 "TransportModule.cs"
                                {
#line 253 "TransportModule.cs"
                                    csharp2cuda_temp_127 = right_remaining;
#line 253 "TransportModule.cs"
                                }
#line 253 "TransportModule.cs"
                                float amount = csharp2cuda_temp_127;
#line 256 "TransportModule.cs"
                                int csharp2cuda_temp_128 = (second)->count;
#line 256 "TransportModule.cs"
                                float* csharp2cuda_temp_129 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(left_index, csharp2cuda_temp_128), right_index)]);
#line 256 "TransportModule.cs"
                                float csharp2cuda_temp_130 = *(csharp2cuda_temp_129);
#line 256 "TransportModule.cs"
                                (*(csharp2cuda_temp_129) = __fadd_rn(csharp2cuda_temp_130, amount));
                                float* csharp2cuda_temp_131 = &(left_remaining);
#line 257 "TransportModule.cs"
                                float csharp2cuda_temp_132 = *(csharp2cuda_temp_131);
#line 257 "TransportModule.cs"
                                (*(csharp2cuda_temp_131) = __fsub_rn(csharp2cuda_temp_132, amount));
                                float* csharp2cuda_temp_133 = &(right_remaining);
#line 258 "TransportModule.cs"
                                float csharp2cuda_temp_134 = *(csharp2cuda_temp_133);
#line 258 "TransportModule.cs"
                                (*(csharp2cuda_temp_133) = __fsub_rn(csharp2cuda_temp_134, amount));
                                bool csharp2cuda_temp_135;
#line 259 "TransportModule.cs"
                                if (((left_remaining) == (0.0f)))
#line 259 "TransportModule.cs"
                                {
#line 259 "TransportModule.cs"
                                    int* csharp2cuda_temp_136 = &(left_index);
#line 259 "TransportModule.cs"
                                    int csharp2cuda_temp_137 = csharp2cuda_i32_pre_increment(*(csharp2cuda_temp_136));
#line 259 "TransportModule.cs"
                                    int csharp2cuda_temp_138 = (first)->count;
#line 259 "TransportModule.cs"
                                    csharp2cuda_temp_135 = ((csharp2cuda_temp_137) < (csharp2cuda_temp_138));
#line 259 "TransportModule.cs"
                                }
#line 259 "TransportModule.cs"
                                else
#line 259 "TransportModule.cs"
                                {
#line 259 "TransportModule.cs"
                                    csharp2cuda_temp_135 = false;
#line 259 "TransportModule.cs"
                                }
#line 259 "TransportModule.cs"
                                if (csharp2cuda_temp_135)
#line 259 "TransportModule.cs"
                                {
                                    float* csharp2cuda_temp_139 = &(left_remaining);
#line 260 "TransportModule.cs"
                                    float csharp2cuda_temp_140 = (a)[left_index];
#line 260 "TransportModule.cs"
                                    (*(csharp2cuda_temp_139) = csharp2cuda_temp_140);
#line 259 "TransportModule.cs"
                                }
#line 261 "TransportModule.cs"
                                bool csharp2cuda_temp_141;
#line 261 "TransportModule.cs"
                                if (((right_remaining) == (0.0f)))
#line 261 "TransportModule.cs"
                                {
#line 261 "TransportModule.cs"
                                    int* csharp2cuda_temp_142 = &(right_index);
#line 261 "TransportModule.cs"
                                    int csharp2cuda_temp_143 = csharp2cuda_i32_pre_increment(*(csharp2cuda_temp_142));
#line 261 "TransportModule.cs"
                                    int csharp2cuda_temp_144 = (second)->count;
#line 261 "TransportModule.cs"
                                    csharp2cuda_temp_141 = ((csharp2cuda_temp_143) < (csharp2cuda_temp_144));
#line 261 "TransportModule.cs"
                                }
#line 261 "TransportModule.cs"
                                else
#line 261 "TransportModule.cs"
                                {
#line 261 "TransportModule.cs"
                                    csharp2cuda_temp_141 = false;
#line 261 "TransportModule.cs"
                                }
#line 261 "TransportModule.cs"
                                if (csharp2cuda_temp_141)
#line 261 "TransportModule.cs"
                                {
                                    float* csharp2cuda_temp_145 = &(right_remaining);
#line 262 "TransportModule.cs"
                                    float csharp2cuda_temp_146 = (b)[right_index];
#line 262 "TransportModule.cs"
                                    (*(csharp2cuda_temp_145) = csharp2cuda_temp_146);
#line 261 "TransportModule.cs"
                                }
#line 252 "TransportModule.cs"
                            }
#line 251 "TransportModule.cs"
                        }
#line 264 "TransportModule.cs"
                        break;
#line 246 "TransportModule.cs"
                    }
#line 235 "TransportModule.cs"
                }
#line 266 "TransportModule.cs"
            case 5:
#line 266 "TransportModule.cs"
                {
                    int csharp2cuda_temp_147 = (first)->count;
#line 267 "TransportModule.cs"
                    int csharp2cuda_temp_148 = (second)->count;
#line 267 "TransportModule.cs"
                    bool csharp2cuda_temp_149;
#line 267 "TransportModule.cs"
                    if (!(((csharp2cuda_temp_147) != (csharp2cuda_temp_148))))
#line 267 "TransportModule.cs"
                    {
                        int csharp2cuda_temp_150 = (first)->count;
#line 267 "TransportModule.cs"
                        csharp2cuda_temp_149 = (!(mathblocks_advanced_distribution(a, csharp2cuda_temp_150)));
#line 267 "TransportModule.cs"
                    }
#line 267 "TransportModule.cs"
                    else
#line 267 "TransportModule.cs"
                    {
#line 267 "TransportModule.cs"
                        csharp2cuda_temp_149 = true;
#line 267 "TransportModule.cs"
                    }
#line 267 "TransportModule.cs"
                    bool csharp2cuda_temp_151;
#line 267 "TransportModule.cs"
                    if (!(csharp2cuda_temp_149))
#line 267 "TransportModule.cs"
                    {
#line 269 "TransportModule.cs"
                        int csharp2cuda_temp_152 = (second)->count;
#line 267 "TransportModule.cs"
                        csharp2cuda_temp_151 = (!(mathblocks_advanced_distribution(b, csharp2cuda_temp_152)));
#line 267 "TransportModule.cs"
                    }
#line 267 "TransportModule.cs"
                    else
#line 267 "TransportModule.cs"
                    {
#line 267 "TransportModule.cs"
                        csharp2cuda_temp_151 = true;
#line 267 "TransportModule.cs"
                    }
#line 267 "TransportModule.cs"
                    if (csharp2cuda_temp_151)
#line 270 "TransportModule.cs"
                    {
                        int* csharp2cuda_temp_153 = &((output)->valid);
#line 271 "TransportModule.cs"
                        (*(csharp2cuda_temp_153) = 0);
                        break;
#line 270 "TransportModule.cs"
                    }
#line 274 "TransportModule.cs"
                    {
                        float cumulative = 0.0f;
                        float total = 0.0f;
                        {
#line 277 "TransportModule.cs"
                            int index = 0;
#line 277 "TransportModule.cs"
                            while (true)
#line 277 "TransportModule.cs"
                            {
#line 277 "TransportModule.cs"
                                int csharp2cuda_temp_155 = (first)->count;
#line 277 "TransportModule.cs"
                                if (!(((index) < (csharp2cuda_i32_sub(csharp2cuda_temp_155, 1)))))
#line 277 "TransportModule.cs"
                                    break;
                                {
                                    float* csharp2cuda_temp_156 = &(cumulative);
#line 279 "TransportModule.cs"
                                    float csharp2cuda_temp_157 = *(csharp2cuda_temp_156);
#line 279 "TransportModule.cs"
                                    float csharp2cuda_temp_158 = (a)[index];
#line 279 "TransportModule.cs"
                                    float csharp2cuda_temp_159 = (b)[index];
#line 279 "TransportModule.cs"
                                    (*(csharp2cuda_temp_156) = __fadd_rn(csharp2cuda_temp_157, __fsub_rn(csharp2cuda_temp_158, csharp2cuda_temp_159)));
                                    float* csharp2cuda_temp_160 = &(total);
#line 280 "TransportModule.cs"
                                    float csharp2cuda_temp_161 = *(csharp2cuda_temp_160);
#line 280 "TransportModule.cs"
                                    (*(csharp2cuda_temp_160) = __fadd_rn(csharp2cuda_temp_161, fabsf(cumulative)));
#line 278 "TransportModule.cs"
                                }
#line 277 "TransportModule.cs"
                                int* csharp2cuda_temp_154 = &(index);
#line 277 "TransportModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_154));
#line 277 "TransportModule.cs"
                            }
#line 277 "TransportModule.cs"
                        }
#line 282 "TransportModule.cs"
                        float* csharp2cuda_temp_162 = &((output)->scalar_value);
#line 282 "TransportModule.cs"
                        (*(csharp2cuda_temp_162) = total);
                        break;
#line 274 "TransportModule.cs"
                    }
#line 266 "TransportModule.cs"
                }
#line 285 "TransportModule.cs"
            case 6:
#line 285 "TransportModule.cs"
                {
                    int csharp2cuda_temp_163 = (first)->rows;
#line 286 "TransportModule.cs"
                    int csharp2cuda_temp_164 = (first)->columns;
#line 286 "TransportModule.cs"
                    bool csharp2cuda_temp_165 = mathblocks_sequence_set_matrix_shape(output, csharp2cuda_temp_163, csharp2cuda_temp_164);
#line 286 "TransportModule.cs"
                    if ((!(csharp2cuda_temp_165)))
#line 286 "TransportModule.cs"
                    {
                        break;
#line 286 "TransportModule.cs"
                    }
#line 288 "TransportModule.cs"
                    int csharp2cuda_temp_166 = (first)->rows;
#line 288 "TransportModule.cs"
                    int csharp2cuda_temp_167 = (second)->count;
#line 288 "TransportModule.cs"
                    bool csharp2cuda_temp_168;
#line 288 "TransportModule.cs"
                    if (!(((csharp2cuda_temp_166) != (csharp2cuda_temp_167))))
#line 288 "TransportModule.cs"
                    {
#line 288 "TransportModule.cs"
                        int csharp2cuda_temp_169 = (first)->columns;
#line 288 "TransportModule.cs"
                        int csharp2cuda_temp_170 = (third)->count;
#line 288 "TransportModule.cs"
                        csharp2cuda_temp_168 = ((csharp2cuda_temp_169) != (csharp2cuda_temp_170));
#line 288 "TransportModule.cs"
                    }
#line 288 "TransportModule.cs"
                    else
#line 288 "TransportModule.cs"
                    {
#line 288 "TransportModule.cs"
                        csharp2cuda_temp_168 = true;
#line 288 "TransportModule.cs"
                    }
#line 288 "TransportModule.cs"
                    bool csharp2cuda_temp_171;
#line 288 "TransportModule.cs"
                    if (!(csharp2cuda_temp_168))
#line 288 "TransportModule.cs"
                    {
                        int csharp2cuda_temp_172 = (second)->count;
#line 288 "TransportModule.cs"
                        csharp2cuda_temp_171 = (!(mathblocks_advanced_distribution(b, csharp2cuda_temp_172)));
#line 288 "TransportModule.cs"
                    }
#line 288 "TransportModule.cs"
                    else
#line 288 "TransportModule.cs"
                    {
#line 288 "TransportModule.cs"
                        csharp2cuda_temp_171 = true;
#line 288 "TransportModule.cs"
                    }
#line 288 "TransportModule.cs"
                    bool csharp2cuda_temp_173;
#line 288 "TransportModule.cs"
                    if (!(csharp2cuda_temp_171))
#line 288 "TransportModule.cs"
                    {
#line 290 "TransportModule.cs"
                        int csharp2cuda_temp_174 = (third)->count;
#line 288 "TransportModule.cs"
                        csharp2cuda_temp_173 = (!(mathblocks_advanced_distribution(c, csharp2cuda_temp_174)));
#line 288 "TransportModule.cs"
                    }
#line 288 "TransportModule.cs"
                    else
#line 288 "TransportModule.cs"
                    {
#line 288 "TransportModule.cs"
                        csharp2cuda_temp_173 = true;
#line 288 "TransportModule.cs"
                    }
#line 288 "TransportModule.cs"
                    bool csharp2cuda_temp_175;
#line 288 "TransportModule.cs"
                    if (!(csharp2cuda_temp_173))
#line 288 "TransportModule.cs"
                    {
#line 291 "TransportModule.cs"
                        float csharp2cuda_temp_176 = (fourth)->scalar_value;
#line 288 "TransportModule.cs"
                        csharp2cuda_temp_175 = ((csharp2cuda_temp_176) <= (0.0f));
#line 288 "TransportModule.cs"
                    }
#line 288 "TransportModule.cs"
                    else
#line 288 "TransportModule.cs"
                    {
#line 288 "TransportModule.cs"
                        csharp2cuda_temp_175 = true;
#line 288 "TransportModule.cs"
                    }
#line 288 "TransportModule.cs"
                    bool csharp2cuda_temp_177;
#line 288 "TransportModule.cs"
                    if (!(csharp2cuda_temp_175))
#line 288 "TransportModule.cs"
                    {
#line 288 "TransportModule.cs"
                        csharp2cuda_temp_177 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 288 "TransportModule.cs"
                    }
#line 288 "TransportModule.cs"
                    else
#line 288 "TransportModule.cs"
                    {
#line 288 "TransportModule.cs"
                        csharp2cuda_temp_177 = true;
#line 288 "TransportModule.cs"
                    }
#line 288 "TransportModule.cs"
                    if (csharp2cuda_temp_177)
#line 292 "TransportModule.cs"
                    {
                        int* csharp2cuda_temp_178 = &((output)->valid);
#line 293 "TransportModule.cs"
                        (*(csharp2cuda_temp_178) = 0);
                        break;
#line 292 "TransportModule.cs"
                    }
#line 296 "TransportModule.cs"
                    {
                        int iterations = 0;
                        float csharp2cuda_temp_179 = (fifth)->scalar_value;
#line 298 "TransportModule.cs"
                        int* csharp2cuda_temp_180 = &(iterations);
#line 298 "TransportModule.cs"
                        bool csharp2cuda_temp_181 = mathblocks_sequence_positive_integer(csharp2cuda_temp_179, csharp2cuda_temp_180);
#line 298 "TransportModule.cs"
                        bool csharp2cuda_temp_182;
#line 298 "TransportModule.cs"
                        if (!((!(csharp2cuda_temp_181))))
#line 298 "TransportModule.cs"
                        {
#line 298 "TransportModule.cs"
                            csharp2cuda_temp_182 = ((iterations) > (mathblocks_limit_iteration_count()));
#line 298 "TransportModule.cs"
                        }
#line 298 "TransportModule.cs"
                        else
#line 298 "TransportModule.cs"
                        {
#line 298 "TransportModule.cs"
                            csharp2cuda_temp_182 = true;
#line 298 "TransportModule.cs"
                        }
#line 298 "TransportModule.cs"
                        if (csharp2cuda_temp_182)
                        {
                            int* csharp2cuda_temp_183 = &((output)->valid);
#line 300 "TransportModule.cs"
                            (*(csharp2cuda_temp_183) = 0);
                            break;
#line 299 "TransportModule.cs"
                        }
#line 303 "TransportModule.cs"
                        float* kernel = scratch;
                        int csharp2cuda_temp_184 = (first)->count;
#line 304 "TransportModule.cs"
                        float* left_scale = csharp2cuda_pointer_add(kernel, csharp2cuda_temp_184);
                        int csharp2cuda_temp_185 = (first)->rows;
#line 305 "TransportModule.cs"
                        float* right_scale = csharp2cuda_pointer_add(left_scale, csharp2cuda_temp_185);
                        {
#line 306 "TransportModule.cs"
                            int row = 0;
#line 306 "TransportModule.cs"
                            while (true)
#line 306 "TransportModule.cs"
                            {
#line 306 "TransportModule.cs"
                                int csharp2cuda_temp_187 = (first)->rows;
#line 306 "TransportModule.cs"
                                if (!(((row) < (csharp2cuda_temp_187))))
#line 306 "TransportModule.cs"
                                    break;
                                {
#line 307 "TransportModule.cs"
                                    int column = 0;
#line 307 "TransportModule.cs"
                                    while (true)
#line 307 "TransportModule.cs"
                                    {
#line 307 "TransportModule.cs"
                                        int csharp2cuda_temp_189 = (first)->columns;
#line 307 "TransportModule.cs"
                                        if (!(((column) < (csharp2cuda_temp_189))))
#line 307 "TransportModule.cs"
                                            break;
                                        int csharp2cuda_temp_190 = (first)->columns;
#line 308 "TransportModule.cs"
                                        float* csharp2cuda_temp_191 = &((kernel)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_190), column)]);
                                        int csharp2cuda_temp_192 = (first)->columns;
#line 309 "TransportModule.cs"
                                        float csharp2cuda_temp_193 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_192), column)];
                                        float csharp2cuda_temp_194 = (fourth)->scalar_value;
#line 309 "TransportModule.cs"
                                        float csharp2cuda_temp_195 = __fdiv_rn((-(csharp2cuda_temp_193)), csharp2cuda_temp_194);
#line 308 "TransportModule.cs"
                                        (*(csharp2cuda_temp_191) = mathblocks_exponential(csharp2cuda_temp_195));
#line 307 "TransportModule.cs"
                                        int* csharp2cuda_temp_188 = &(column);
#line 307 "TransportModule.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_188));
#line 307 "TransportModule.cs"
                                    }
#line 307 "TransportModule.cs"
                                }
#line 306 "TransportModule.cs"
                                int* csharp2cuda_temp_186 = &(row);
#line 306 "TransportModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_186));
#line 306 "TransportModule.cs"
                            }
#line 306 "TransportModule.cs"
                        }
#line 311 "TransportModule.cs"
                        {
#line 311 "TransportModule.cs"
                            int row = 0;
#line 311 "TransportModule.cs"
                            while (true)
#line 311 "TransportModule.cs"
                            {
#line 311 "TransportModule.cs"
                                int csharp2cuda_temp_197 = (first)->rows;
#line 311 "TransportModule.cs"
                                if (!(((row) < (csharp2cuda_temp_197))))
#line 311 "TransportModule.cs"
                                    break;
                                float* csharp2cuda_temp_198 = &((left_scale)[row]);
#line 312 "TransportModule.cs"
                                (*(csharp2cuda_temp_198) = 1.0f);
#line 311 "TransportModule.cs"
                                int* csharp2cuda_temp_196 = &(row);
#line 311 "TransportModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_196));
#line 311 "TransportModule.cs"
                            }
#line 311 "TransportModule.cs"
                        }
#line 313 "TransportModule.cs"
                        {
#line 313 "TransportModule.cs"
                            int column = 0;
#line 313 "TransportModule.cs"
                            while (true)
#line 313 "TransportModule.cs"
                            {
#line 313 "TransportModule.cs"
                                int csharp2cuda_temp_200 = (first)->columns;
#line 313 "TransportModule.cs"
                                if (!(((column) < (csharp2cuda_temp_200))))
#line 313 "TransportModule.cs"
                                    break;
                                float* csharp2cuda_temp_201 = &((right_scale)[column]);
#line 314 "TransportModule.cs"
                                (*(csharp2cuda_temp_201) = 1.0f);
#line 313 "TransportModule.cs"
                                int* csharp2cuda_temp_199 = &(column);
#line 313 "TransportModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_199));
#line 313 "TransportModule.cs"
                            }
#line 313 "TransportModule.cs"
                        }
#line 315 "TransportModule.cs"
                        {
#line 315 "TransportModule.cs"
                            int iteration = 0;
#line 315 "TransportModule.cs"
                            while (true)
#line 315 "TransportModule.cs"
                            {
#line 315 "TransportModule.cs"
                                if (!(((iteration) < (iterations))))
#line 315 "TransportModule.cs"
                                    break;
                                {
                                    {
#line 317 "TransportModule.cs"
                                        int row = 0;
#line 317 "TransportModule.cs"
                                        while (true)
#line 317 "TransportModule.cs"
                                        {
#line 317 "TransportModule.cs"
                                            int csharp2cuda_temp_204 = (first)->rows;
#line 317 "TransportModule.cs"
                                            if (!(((row) < (csharp2cuda_temp_204))))
#line 317 "TransportModule.cs"
                                                break;
                                            {
                                                float sum = 0.0f;
                                                {
#line 320 "TransportModule.cs"
                                                    int column = 0;
#line 320 "TransportModule.cs"
                                                    while (true)
#line 320 "TransportModule.cs"
                                                    {
#line 320 "TransportModule.cs"
                                                        int csharp2cuda_temp_206 = (first)->columns;
#line 320 "TransportModule.cs"
                                                        if (!(((column) < (csharp2cuda_temp_206))))
#line 320 "TransportModule.cs"
                                                            break;
                                                        float* csharp2cuda_temp_207 = &(sum);
#line 321 "TransportModule.cs"
                                                        float csharp2cuda_temp_208 = *(csharp2cuda_temp_207);
#line 321 "TransportModule.cs"
                                                        int csharp2cuda_temp_209 = (first)->columns;
#line 321 "TransportModule.cs"
                                                        float csharp2cuda_temp_210 = (kernel)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_209), column)];
#line 321 "TransportModule.cs"
                                                        float csharp2cuda_temp_211 = (right_scale)[column];
#line 321 "TransportModule.cs"
                                                        (*(csharp2cuda_temp_207) = __fadd_rn(csharp2cuda_temp_208, __fmul_rn(csharp2cuda_temp_210, csharp2cuda_temp_211)));
#line 320 "TransportModule.cs"
                                                        int* csharp2cuda_temp_205 = &(column);
#line 320 "TransportModule.cs"
                                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_205));
#line 320 "TransportModule.cs"
                                                    }
#line 320 "TransportModule.cs"
                                                }
#line 322 "TransportModule.cs"
                                                float* csharp2cuda_temp_212 = &((left_scale)[row]);
#line 322 "TransportModule.cs"
                                                float csharp2cuda_temp_213 = (b)[row];
#line 322 "TransportModule.cs"
                                                float csharp2cuda_temp_214 = __fdiv_rn(csharp2cuda_temp_213, sum);
#line 322 "TransportModule.cs"
                                                (*(csharp2cuda_temp_212) = csharp2cuda_temp_214);
#line 318 "TransportModule.cs"
                                            }
#line 317 "TransportModule.cs"
                                            int* csharp2cuda_temp_203 = &(row);
#line 317 "TransportModule.cs"
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_203));
#line 317 "TransportModule.cs"
                                        }
#line 317 "TransportModule.cs"
                                    }
#line 324 "TransportModule.cs"
                                    {
#line 324 "TransportModule.cs"
                                        int column = 0;
#line 324 "TransportModule.cs"
                                        while (true)
#line 324 "TransportModule.cs"
                                        {
#line 324 "TransportModule.cs"
                                            int csharp2cuda_temp_216 = (first)->columns;
#line 324 "TransportModule.cs"
                                            if (!(((column) < (csharp2cuda_temp_216))))
#line 324 "TransportModule.cs"
                                                break;
                                            {
                                                float sum = 0.0f;
                                                {
#line 327 "TransportModule.cs"
                                                    int row = 0;
#line 327 "TransportModule.cs"
                                                    while (true)
#line 327 "TransportModule.cs"
                                                    {
#line 327 "TransportModule.cs"
                                                        int csharp2cuda_temp_218 = (first)->rows;
#line 327 "TransportModule.cs"
                                                        if (!(((row) < (csharp2cuda_temp_218))))
#line 327 "TransportModule.cs"
                                                            break;
                                                        float* csharp2cuda_temp_219 = &(sum);
#line 328 "TransportModule.cs"
                                                        float csharp2cuda_temp_220 = *(csharp2cuda_temp_219);
#line 328 "TransportModule.cs"
                                                        int csharp2cuda_temp_221 = (first)->columns;
#line 328 "TransportModule.cs"
                                                        float csharp2cuda_temp_222 = (kernel)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_221), column)];
#line 328 "TransportModule.cs"
                                                        float csharp2cuda_temp_223 = (left_scale)[row];
#line 328 "TransportModule.cs"
                                                        (*(csharp2cuda_temp_219) = __fadd_rn(csharp2cuda_temp_220, __fmul_rn(csharp2cuda_temp_222, csharp2cuda_temp_223)));
#line 327 "TransportModule.cs"
                                                        int* csharp2cuda_temp_217 = &(row);
#line 327 "TransportModule.cs"
                                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_217));
#line 327 "TransportModule.cs"
                                                    }
#line 327 "TransportModule.cs"
                                                }
#line 329 "TransportModule.cs"
                                                float* csharp2cuda_temp_224 = &((right_scale)[column]);
#line 329 "TransportModule.cs"
                                                float csharp2cuda_temp_225 = (c)[column];
#line 329 "TransportModule.cs"
                                                float csharp2cuda_temp_226 = __fdiv_rn(csharp2cuda_temp_225, sum);
#line 329 "TransportModule.cs"
                                                (*(csharp2cuda_temp_224) = csharp2cuda_temp_226);
#line 325 "TransportModule.cs"
                                            }
#line 324 "TransportModule.cs"
                                            int* csharp2cuda_temp_215 = &(column);
#line 324 "TransportModule.cs"
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_215));
#line 324 "TransportModule.cs"
                                        }
#line 324 "TransportModule.cs"
                                    }
#line 316 "TransportModule.cs"
                                }
#line 315 "TransportModule.cs"
                                int* csharp2cuda_temp_202 = &(iteration);
#line 315 "TransportModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_202));
#line 315 "TransportModule.cs"
                            }
#line 315 "TransportModule.cs"
                        }
#line 332 "TransportModule.cs"
                        {
#line 332 "TransportModule.cs"
                            int row = 0;
#line 332 "TransportModule.cs"
                            while (true)
#line 332 "TransportModule.cs"
                            {
#line 332 "TransportModule.cs"
                                int csharp2cuda_temp_228 = (first)->rows;
#line 332 "TransportModule.cs"
                                if (!(((row) < (csharp2cuda_temp_228))))
#line 332 "TransportModule.cs"
                                    break;
                                {
#line 333 "TransportModule.cs"
                                    int column = 0;
#line 333 "TransportModule.cs"
                                    while (true)
#line 333 "TransportModule.cs"
                                    {
#line 333 "TransportModule.cs"
                                        int csharp2cuda_temp_230 = (first)->columns;
#line 333 "TransportModule.cs"
                                        if (!(((column) < (csharp2cuda_temp_230))))
#line 333 "TransportModule.cs"
                                            break;
                                        int csharp2cuda_temp_231 = (first)->columns;
#line 334 "TransportModule.cs"
                                        float* csharp2cuda_temp_232 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_231), column)]);
                                        float csharp2cuda_temp_233 = (left_scale)[row];
#line 335 "TransportModule.cs"
                                        int csharp2cuda_temp_234 = (first)->columns;
#line 335 "TransportModule.cs"
                                        float csharp2cuda_temp_235 = (kernel)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_234), column)];
                                        float csharp2cuda_temp_236 = (right_scale)[column];
#line 334 "TransportModule.cs"
                                        (*(csharp2cuda_temp_232) = __fmul_rn(__fmul_rn(csharp2cuda_temp_233, csharp2cuda_temp_235), csharp2cuda_temp_236));
#line 333 "TransportModule.cs"
                                        int* csharp2cuda_temp_229 = &(column);
#line 333 "TransportModule.cs"
                                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_229));
#line 333 "TransportModule.cs"
                                    }
#line 333 "TransportModule.cs"
                                }
#line 332 "TransportModule.cs"
                                int* csharp2cuda_temp_227 = &(row);
#line 332 "TransportModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_227));
#line 332 "TransportModule.cs"
                            }
#line 332 "TransportModule.cs"
                        }
#line 337 "TransportModule.cs"
                        break;
#line 296 "TransportModule.cs"
                    }
#line 285 "TransportModule.cs"
                }
#line 339 "TransportModule.cs"
            case 7:
#line 339 "TransportModule.cs"
                {
                    int csharp2cuda_temp_237 = (first)->count;
#line 340 "TransportModule.cs"
                    bool csharp2cuda_temp_238;
#line 340 "TransportModule.cs"
                    if (!(((csharp2cuda_temp_237) <= (0))))
#line 340 "TransportModule.cs"
                    {
#line 340 "TransportModule.cs"
                        int csharp2cuda_temp_239 = (first)->count;
#line 340 "TransportModule.cs"
                        int csharp2cuda_temp_240 = (second)->count;
#line 340 "TransportModule.cs"
                        csharp2cuda_temp_238 = ((csharp2cuda_temp_239) != (csharp2cuda_temp_240));
#line 340 "TransportModule.cs"
                    }
#line 340 "TransportModule.cs"
                    else
#line 340 "TransportModule.cs"
                    {
#line 340 "TransportModule.cs"
                        csharp2cuda_temp_238 = true;
#line 340 "TransportModule.cs"
                    }
#line 340 "TransportModule.cs"
                    bool csharp2cuda_temp_241;
#line 340 "TransportModule.cs"
                    if (!(csharp2cuda_temp_238))
#line 340 "TransportModule.cs"
                    {
                        float csharp2cuda_temp_242 = (third)->scalar_value;
#line 340 "TransportModule.cs"
                        csharp2cuda_temp_241 = ((csharp2cuda_temp_242) < (1.0f));
#line 340 "TransportModule.cs"
                    }
#line 340 "TransportModule.cs"
                    else
#line 340 "TransportModule.cs"
                    {
#line 340 "TransportModule.cs"
                        csharp2cuda_temp_241 = true;
#line 340 "TransportModule.cs"
                    }
#line 340 "TransportModule.cs"
                    bool csharp2cuda_temp_243;
#line 340 "TransportModule.cs"
                    if (!(csharp2cuda_temp_241))
#line 340 "TransportModule.cs"
                    {
#line 340 "TransportModule.cs"
                        csharp2cuda_temp_243 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 340 "TransportModule.cs"
                    }
#line 340 "TransportModule.cs"
                    else
#line 340 "TransportModule.cs"
                    {
#line 340 "TransportModule.cs"
                        csharp2cuda_temp_243 = true;
#line 340 "TransportModule.cs"
                    }
#line 340 "TransportModule.cs"
                    if (csharp2cuda_temp_243)
#line 342 "TransportModule.cs"
                    {
                        int* csharp2cuda_temp_244 = &((output)->valid);
#line 343 "TransportModule.cs"
                        (*(csharp2cuda_temp_244) = 0);
                        break;
#line 342 "TransportModule.cs"
                    }
#line 346 "TransportModule.cs"
                    {
                        float* left_sorted = scratch;
                        int csharp2cuda_temp_245 = (first)->count;
#line 348 "TransportModule.cs"
                        float* right_sorted = csharp2cuda_pointer_add(scratch, csharp2cuda_temp_245);
                        int csharp2cuda_temp_246 = (first)->count;
#line 349 "TransportModule.cs"
                        mathblocks_statistics_sort_copy(a, csharp2cuda_temp_246, left_sorted, false);
                        int csharp2cuda_temp_247 = (second)->count;
#line 350 "TransportModule.cs"
                        mathblocks_statistics_sort_copy(b, csharp2cuda_temp_247, right_sorted, false);
                        float sum = 0.0f;
                        {
#line 352 "TransportModule.cs"
                            int index = 0;
#line 352 "TransportModule.cs"
                            while (true)
#line 352 "TransportModule.cs"
                            {
#line 352 "TransportModule.cs"
                                int csharp2cuda_temp_249 = (first)->count;
#line 352 "TransportModule.cs"
                                if (!(((index) < (csharp2cuda_temp_249))))
#line 352 "TransportModule.cs"
                                    break;
                                float* csharp2cuda_temp_250 = &(sum);
#line 353 "TransportModule.cs"
                                float csharp2cuda_temp_251 = *(csharp2cuda_temp_250);
                                float csharp2cuda_temp_252 = (left_sorted)[index];
#line 354 "TransportModule.cs"
                                float csharp2cuda_temp_253 = (right_sorted)[index];
                                float csharp2cuda_temp_254 = (third)->scalar_value;
#line 353 "TransportModule.cs"
                                (*(csharp2cuda_temp_250) = __fadd_rn(csharp2cuda_temp_251, mathblocks_power(fabsf(__fsub_rn(csharp2cuda_temp_252, csharp2cuda_temp_253)), csharp2cuda_temp_254)));
#line 352 "TransportModule.cs"
                                int* csharp2cuda_temp_248 = &(index);
#line 352 "TransportModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_248));
#line 352 "TransportModule.cs"
                            }
#line 352 "TransportModule.cs"
                        }
#line 356 "TransportModule.cs"
                        float* csharp2cuda_temp_255 = &((output)->scalar_value);
                        int csharp2cuda_temp_256 = (first)->count;
#line 357 "TransportModule.cs"
                        float csharp2cuda_temp_257 = __fdiv_rn(sum, ((float)(csharp2cuda_temp_256)));
                        float csharp2cuda_temp_258 = (third)->scalar_value;
#line 358 "TransportModule.cs"
                        float csharp2cuda_temp_259 = __fdiv_rn(1.0f, csharp2cuda_temp_258);
#line 356 "TransportModule.cs"
                        (*(csharp2cuda_temp_255) = mathblocks_power(csharp2cuda_temp_257, csharp2cuda_temp_259));
#line 359 "TransportModule.cs"
                        break;
#line 346 "TransportModule.cs"
                    }
#line 339 "TransportModule.cs"
                }
#line 361 "TransportModule.cs"
            case 8:
#line 361 "TransportModule.cs"
                {
                    int csharp2cuda_temp_260 = (first)->count;
#line 362 "TransportModule.cs"
                    bool csharp2cuda_temp_261;
#line 362 "TransportModule.cs"
                    if (!(((csharp2cuda_temp_260) <= (0))))
#line 362 "TransportModule.cs"
                    {
#line 362 "TransportModule.cs"
                        int csharp2cuda_temp_262 = (first)->count;
#line 362 "TransportModule.cs"
                        int csharp2cuda_temp_263 = (second)->count;
#line 362 "TransportModule.cs"
                        csharp2cuda_temp_261 = ((csharp2cuda_temp_262) != (csharp2cuda_temp_263));
#line 362 "TransportModule.cs"
                    }
#line 362 "TransportModule.cs"
                    else
#line 362 "TransportModule.cs"
                    {
#line 362 "TransportModule.cs"
                        csharp2cuda_temp_261 = true;
#line 362 "TransportModule.cs"
                    }
#line 362 "TransportModule.cs"
                    bool csharp2cuda_temp_264;
#line 362 "TransportModule.cs"
                    if (!(csharp2cuda_temp_261))
#line 362 "TransportModule.cs"
                    {
                        int csharp2cuda_temp_265 = (third)->count;
#line 362 "TransportModule.cs"
                        csharp2cuda_temp_264 = ((csharp2cuda_temp_265) <= (0));
#line 362 "TransportModule.cs"
                    }
#line 362 "TransportModule.cs"
                    else
#line 362 "TransportModule.cs"
                    {
#line 362 "TransportModule.cs"
                        csharp2cuda_temp_264 = true;
#line 362 "TransportModule.cs"
                    }
#line 362 "TransportModule.cs"
                    bool csharp2cuda_temp_266;
#line 362 "TransportModule.cs"
                    if (!(csharp2cuda_temp_264))
#line 362 "TransportModule.cs"
                    {
                        int csharp2cuda_temp_267 = (third)->count;
#line 363 "TransportModule.cs"
                        int csharp2cuda_temp_268 = (fourth)->count;
#line 362 "TransportModule.cs"
                        csharp2cuda_temp_266 = ((csharp2cuda_temp_267) != (csharp2cuda_temp_268));
#line 362 "TransportModule.cs"
                    }
#line 362 "TransportModule.cs"
                    else
#line 362 "TransportModule.cs"
                    {
#line 362 "TransportModule.cs"
                        csharp2cuda_temp_266 = true;
#line 362 "TransportModule.cs"
                    }
#line 362 "TransportModule.cs"
                    bool csharp2cuda_temp_269;
#line 362 "TransportModule.cs"
                    if (!(csharp2cuda_temp_266))
#line 362 "TransportModule.cs"
                    {
#line 362 "TransportModule.cs"
                        csharp2cuda_temp_269 = ((((void*)(scratch))) == (((void*)(nullptr))));
#line 362 "TransportModule.cs"
                    }
#line 362 "TransportModule.cs"
                    else
#line 362 "TransportModule.cs"
                    {
#line 362 "TransportModule.cs"
                        csharp2cuda_temp_269 = true;
#line 362 "TransportModule.cs"
                    }
#line 362 "TransportModule.cs"
                    bool csharp2cuda_temp_270;
#line 362 "TransportModule.cs"
                    if (!(csharp2cuda_temp_269))
#line 362 "TransportModule.cs"
                    {
#line 364 "TransportModule.cs"
                        int csharp2cuda_temp_271 = (second)->count;
#line 362 "TransportModule.cs"
                        csharp2cuda_temp_270 = (!(mathblocks_advanced_distribution(b, csharp2cuda_temp_271)));
#line 362 "TransportModule.cs"
                    }
#line 362 "TransportModule.cs"
                    else
#line 362 "TransportModule.cs"
                    {
#line 362 "TransportModule.cs"
                        csharp2cuda_temp_270 = true;
#line 362 "TransportModule.cs"
                    }
#line 362 "TransportModule.cs"
                    bool csharp2cuda_temp_272;
#line 362 "TransportModule.cs"
                    if (!(csharp2cuda_temp_270))
#line 362 "TransportModule.cs"
                    {
#line 365 "TransportModule.cs"
                        int csharp2cuda_temp_273 = (fourth)->count;
#line 362 "TransportModule.cs"
                        csharp2cuda_temp_272 = (!(mathblocks_advanced_distribution(d, csharp2cuda_temp_273)));
#line 362 "TransportModule.cs"
                    }
#line 362 "TransportModule.cs"
                    else
#line 362 "TransportModule.cs"
                    {
#line 362 "TransportModule.cs"
                        csharp2cuda_temp_272 = true;
#line 362 "TransportModule.cs"
                    }
#line 362 "TransportModule.cs"
                    if (csharp2cuda_temp_272)
#line 366 "TransportModule.cs"
                    {
                        int* csharp2cuda_temp_274 = &((output)->valid);
#line 367 "TransportModule.cs"
                        (*(csharp2cuda_temp_274) = 0);
                        break;
#line 366 "TransportModule.cs"
                    }
#line 370 "TransportModule.cs"
                    {
                        int* left_order = ((int*)(scratch));
                        int csharp2cuda_temp_275 = (first)->count;
#line 372 "TransportModule.cs"
                        int* right_order = csharp2cuda_pointer_add(left_order, csharp2cuda_temp_275);
                        int csharp2cuda_temp_276 = (third)->count;
#line 373 "TransportModule.cs"
                        int* left_buffer = csharp2cuda_pointer_add(right_order, csharp2cuda_temp_276);
                        int csharp2cuda_temp_277 = (first)->count;
#line 374 "TransportModule.cs"
                        int* right_buffer = csharp2cuda_pointer_add(left_buffer, csharp2cuda_temp_277);
                        int csharp2cuda_temp_278 = (first)->count;
#line 375 "TransportModule.cs"
                        mathblocks_stable_index_order(a, csharp2cuda_temp_278, left_order, left_buffer);
                        int csharp2cuda_temp_279 = (third)->count;
#line 376 "TransportModule.cs"
                        mathblocks_stable_index_order(c, csharp2cuda_temp_279, right_order, right_buffer);
                        int left_index = 0;
                        int right_index = 0;
                        int csharp2cuda_temp_280 = (left_order)[0];
#line 379 "TransportModule.cs"
                        float left_remaining = (b)[csharp2cuda_temp_280];
                        int csharp2cuda_temp_281 = (right_order)[0];
#line 380 "TransportModule.cs"
                        float right_remaining = (d)[csharp2cuda_temp_281];
                        float total = 0.0f;
                        while (true)
#line 382 "TransportModule.cs"
                        {
#line 382 "TransportModule.cs"
                            int csharp2cuda_temp_282 = (first)->count;
#line 382 "TransportModule.cs"
                            bool csharp2cuda_temp_283;
#line 382 "TransportModule.cs"
                            if (((left_index) < (csharp2cuda_temp_282)))
#line 382 "TransportModule.cs"
                            {
#line 382 "TransportModule.cs"
                                int csharp2cuda_temp_284 = (third)->count;
#line 382 "TransportModule.cs"
                                csharp2cuda_temp_283 = ((right_index) < (csharp2cuda_temp_284));
#line 382 "TransportModule.cs"
                            }
#line 382 "TransportModule.cs"
                            else
#line 382 "TransportModule.cs"
                            {
#line 382 "TransportModule.cs"
                                csharp2cuda_temp_283 = false;
#line 382 "TransportModule.cs"
                            }
#line 382 "TransportModule.cs"
                            if (!(csharp2cuda_temp_283))
#line 382 "TransportModule.cs"
                                break;
                            {
                                float csharp2cuda_temp_285;
#line 384 "TransportModule.cs"
                                if (((left_remaining) < (right_remaining)))
#line 384 "TransportModule.cs"
                                {
#line 384 "TransportModule.cs"
                                    csharp2cuda_temp_285 = left_remaining;
#line 384 "TransportModule.cs"
                                }
#line 384 "TransportModule.cs"
                                else
#line 384 "TransportModule.cs"
                                {
#line 384 "TransportModule.cs"
                                    csharp2cuda_temp_285 = right_remaining;
#line 384 "TransportModule.cs"
                                }
#line 384 "TransportModule.cs"
                                float amount = csharp2cuda_temp_285;
#line 387 "TransportModule.cs"
                                float* csharp2cuda_temp_286 = &(total);
#line 387 "TransportModule.cs"
                                float csharp2cuda_temp_287 = *(csharp2cuda_temp_286);
                                int csharp2cuda_temp_288 = (left_order)[left_index];
#line 388 "TransportModule.cs"
                                float csharp2cuda_temp_289 = (a)[csharp2cuda_temp_288];
#line 388 "TransportModule.cs"
                                int csharp2cuda_temp_290 = (right_order)[right_index];
#line 388 "TransportModule.cs"
                                float csharp2cuda_temp_291 = (c)[csharp2cuda_temp_290];
#line 387 "TransportModule.cs"
                                (*(csharp2cuda_temp_286) = __fadd_rn(csharp2cuda_temp_287, __fmul_rn(amount, fabsf(__fsub_rn(csharp2cuda_temp_289, csharp2cuda_temp_291)))));
#line 389 "TransportModule.cs"
                                float* csharp2cuda_temp_292 = &(left_remaining);
#line 389 "TransportModule.cs"
                                float csharp2cuda_temp_293 = *(csharp2cuda_temp_292);
#line 389 "TransportModule.cs"
                                (*(csharp2cuda_temp_292) = __fsub_rn(csharp2cuda_temp_293, amount));
                                float* csharp2cuda_temp_294 = &(right_remaining);
#line 390 "TransportModule.cs"
                                float csharp2cuda_temp_295 = *(csharp2cuda_temp_294);
#line 390 "TransportModule.cs"
                                (*(csharp2cuda_temp_294) = __fsub_rn(csharp2cuda_temp_295, amount));
                                bool csharp2cuda_temp_296;
#line 391 "TransportModule.cs"
                                if (((left_remaining) == (0.0f)))
#line 391 "TransportModule.cs"
                                {
#line 391 "TransportModule.cs"
                                    int* csharp2cuda_temp_297 = &(left_index);
#line 391 "TransportModule.cs"
                                    int csharp2cuda_temp_298 = csharp2cuda_i32_pre_increment(*(csharp2cuda_temp_297));
#line 391 "TransportModule.cs"
                                    int csharp2cuda_temp_299 = (first)->count;
#line 391 "TransportModule.cs"
                                    csharp2cuda_temp_296 = ((csharp2cuda_temp_298) < (csharp2cuda_temp_299));
#line 391 "TransportModule.cs"
                                }
#line 391 "TransportModule.cs"
                                else
#line 391 "TransportModule.cs"
                                {
#line 391 "TransportModule.cs"
                                    csharp2cuda_temp_296 = false;
#line 391 "TransportModule.cs"
                                }
#line 391 "TransportModule.cs"
                                if (csharp2cuda_temp_296)
#line 391 "TransportModule.cs"
                                {
                                    float* csharp2cuda_temp_300 = &(left_remaining);
#line 392 "TransportModule.cs"
                                    int csharp2cuda_temp_301 = (left_order)[left_index];
#line 392 "TransportModule.cs"
                                    float csharp2cuda_temp_302 = (b)[csharp2cuda_temp_301];
#line 392 "TransportModule.cs"
                                    (*(csharp2cuda_temp_300) = csharp2cuda_temp_302);
#line 391 "TransportModule.cs"
                                }
#line 393 "TransportModule.cs"
                                bool csharp2cuda_temp_303;
#line 393 "TransportModule.cs"
                                if (((right_remaining) == (0.0f)))
#line 393 "TransportModule.cs"
                                {
#line 393 "TransportModule.cs"
                                    int* csharp2cuda_temp_304 = &(right_index);
#line 393 "TransportModule.cs"
                                    int csharp2cuda_temp_305 = csharp2cuda_i32_pre_increment(*(csharp2cuda_temp_304));
#line 393 "TransportModule.cs"
                                    int csharp2cuda_temp_306 = (third)->count;
#line 393 "TransportModule.cs"
                                    csharp2cuda_temp_303 = ((csharp2cuda_temp_305) < (csharp2cuda_temp_306));
#line 393 "TransportModule.cs"
                                }
#line 393 "TransportModule.cs"
                                else
#line 393 "TransportModule.cs"
                                {
#line 393 "TransportModule.cs"
                                    csharp2cuda_temp_303 = false;
#line 393 "TransportModule.cs"
                                }
#line 393 "TransportModule.cs"
                                if (csharp2cuda_temp_303)
#line 393 "TransportModule.cs"
                                {
                                    float* csharp2cuda_temp_307 = &(right_remaining);
#line 394 "TransportModule.cs"
                                    int csharp2cuda_temp_308 = (right_order)[right_index];
#line 394 "TransportModule.cs"
                                    float csharp2cuda_temp_309 = (d)[csharp2cuda_temp_308];
#line 394 "TransportModule.cs"
                                    (*(csharp2cuda_temp_307) = csharp2cuda_temp_309);
#line 393 "TransportModule.cs"
                                }
#line 383 "TransportModule.cs"
                            }
#line 382 "TransportModule.cs"
                        }
#line 396 "TransportModule.cs"
                        float* csharp2cuda_temp_310 = &((output)->scalar_value);
#line 396 "TransportModule.cs"
                        (*(csharp2cuda_temp_310) = total);
                        break;
#line 370 "TransportModule.cs"
                    }
#line 361 "TransportModule.cs"
                }
#line 399 "TransportModule.cs"
            case 9:
#line 399 "TransportModule.cs"
            case 10:
#line 401 "TransportModule.cs"
                int csharp2cuda_temp_311 = (first)->rows;
#line 401 "TransportModule.cs"
                int csharp2cuda_temp_312 = (second)->columns;
#line 401 "TransportModule.cs"
                bool csharp2cuda_temp_313 = mathblocks_sequence_set_matrix_shape(output, csharp2cuda_temp_311, csharp2cuda_temp_312);
#line 401 "TransportModule.cs"
                if ((!(csharp2cuda_temp_313)))
#line 401 "TransportModule.cs"
                {
                    break;
#line 401 "TransportModule.cs"
                }
#line 403 "TransportModule.cs"
                int csharp2cuda_temp_314 = (first)->columns;
#line 403 "TransportModule.cs"
                int csharp2cuda_temp_315 = (second)->rows;
#line 403 "TransportModule.cs"
                if (((csharp2cuda_temp_314) != (csharp2cuda_temp_315)))
                {
                    int* csharp2cuda_temp_316 = &((output)->valid);
#line 405 "TransportModule.cs"
                    (*(csharp2cuda_temp_316) = 0);
                    break;
#line 404 "TransportModule.cs"
                }
#line 408 "TransportModule.cs"
                {
#line 408 "TransportModule.cs"
                    int row = 0;
#line 408 "TransportModule.cs"
                    while (true)
#line 408 "TransportModule.cs"
                    {
#line 408 "TransportModule.cs"
                        int csharp2cuda_temp_318 = (first)->rows;
#line 408 "TransportModule.cs"
                        if (!(((row) < (csharp2cuda_temp_318))))
#line 408 "TransportModule.cs"
                            break;
                        {
#line 409 "TransportModule.cs"
                            int column = 0;
#line 409 "TransportModule.cs"
                            while (true)
#line 409 "TransportModule.cs"
                            {
#line 409 "TransportModule.cs"
                                int csharp2cuda_temp_320 = (second)->columns;
#line 409 "TransportModule.cs"
                                if (!(((column) < (csharp2cuda_temp_320))))
#line 409 "TransportModule.cs"
                                    break;
                                {
                                    float csharp2cuda_temp_321;
#line 411 "TransportModule.cs"
                                    if (((opcode) == (9)))
#line 411 "TransportModule.cs"
                                    {
#line 411 "TransportModule.cs"
                                        csharp2cuda_temp_321 = (-(mathblocks_positive_infinity()));
#line 411 "TransportModule.cs"
                                    }
#line 411 "TransportModule.cs"
                                    else
#line 411 "TransportModule.cs"
                                    {
#line 411 "TransportModule.cs"
                                        csharp2cuda_temp_321 = mathblocks_positive_infinity();
#line 411 "TransportModule.cs"
                                    }
#line 411 "TransportModule.cs"
                                    float selected = csharp2cuda_temp_321;
#line 414 "TransportModule.cs"
                                    {
#line 414 "TransportModule.cs"
                                        int inner = 0;
#line 414 "TransportModule.cs"
                                        while (true)
#line 414 "TransportModule.cs"
                                        {
#line 414 "TransportModule.cs"
                                            int csharp2cuda_temp_323 = (first)->columns;
#line 414 "TransportModule.cs"
                                            if (!(((inner) < (csharp2cuda_temp_323))))
#line 414 "TransportModule.cs"
                                                break;
                                            {
                                                int csharp2cuda_temp_324 = (first)->columns;
#line 416 "TransportModule.cs"
                                                float csharp2cuda_temp_325 = (a)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_324), inner)];
                                                int csharp2cuda_temp_326 = (second)->columns;
#line 417 "TransportModule.cs"
                                                float csharp2cuda_temp_327 = (b)[csharp2cuda_i32_add(csharp2cuda_i32_mul(inner, csharp2cuda_temp_326), column)];
#line 416 "TransportModule.cs"
                                                float candidate = __fadd_rn(csharp2cuda_temp_325, csharp2cuda_temp_327);
#line 419 "TransportModule.cs"
                                                float* csharp2cuda_temp_328 = &(selected);
#line 419 "TransportModule.cs"
                                                float csharp2cuda_temp_329;
#line 419 "TransportModule.cs"
                                                if (((opcode) == (9)))
#line 419 "TransportModule.cs"
                                                {
#line 419 "TransportModule.cs"
                                                    csharp2cuda_temp_329 = mathblocks_maximum(selected, candidate);
#line 419 "TransportModule.cs"
                                                }
#line 419 "TransportModule.cs"
                                                else
#line 419 "TransportModule.cs"
                                                {
#line 419 "TransportModule.cs"
                                                    csharp2cuda_temp_329 = mathblocks_minimum(selected, candidate);
#line 419 "TransportModule.cs"
                                                }
#line 419 "TransportModule.cs"
                                                (*(csharp2cuda_temp_328) = csharp2cuda_temp_329);
#line 415 "TransportModule.cs"
                                            }
#line 414 "TransportModule.cs"
                                            int* csharp2cuda_temp_322 = &(inner);
#line 414 "TransportModule.cs"
                                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_322));
#line 414 "TransportModule.cs"
                                        }
#line 414 "TransportModule.cs"
                                    }
#line 423 "TransportModule.cs"
                                    int csharp2cuda_temp_330 = (second)->columns;
#line 423 "TransportModule.cs"
                                    float* csharp2cuda_temp_331 = &((result)[csharp2cuda_i32_add(csharp2cuda_i32_mul(row, csharp2cuda_temp_330), column)]);
#line 423 "TransportModule.cs"
                                    (*(csharp2cuda_temp_331) = selected);
#line 410 "TransportModule.cs"
                                }
#line 409 "TransportModule.cs"
                                int* csharp2cuda_temp_319 = &(column);
#line 409 "TransportModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_319));
#line 409 "TransportModule.cs"
                            }
#line 409 "TransportModule.cs"
                        }
#line 408 "TransportModule.cs"
                        int* csharp2cuda_temp_317 = &(row);
#line 408 "TransportModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_317));
#line 408 "TransportModule.cs"
                    }
#line 408 "TransportModule.cs"
                }
#line 425 "TransportModule.cs"
                break;
#line 125 "TransportModule.cs"
        }
#line 428 "TransportModule.cs"
        bool csharp2cuda_temp_332 = (output)->valid;
#line 428 "TransportModule.cs"
        bool csharp2cuda_temp_333;
#line 428 "TransportModule.cs"
        if (csharp2cuda_temp_332)
#line 428 "TransportModule.cs"
        {
#line 428 "TransportModule.cs"
            csharp2cuda_temp_333 = ((opcode) != (3));
#line 428 "TransportModule.cs"
        }
#line 428 "TransportModule.cs"
        else
#line 428 "TransportModule.cs"
        {
#line 428 "TransportModule.cs"
            csharp2cuda_temp_333 = false;
#line 428 "TransportModule.cs"
        }
#line 428 "TransportModule.cs"
        bool csharp2cuda_temp_334;
#line 428 "TransportModule.cs"
        if (csharp2cuda_temp_333)
#line 428 "TransportModule.cs"
        {
#line 428 "TransportModule.cs"
            csharp2cuda_temp_334 = ((opcode) != (4));
#line 428 "TransportModule.cs"
        }
#line 428 "TransportModule.cs"
        else
#line 428 "TransportModule.cs"
        {
#line 428 "TransportModule.cs"
            csharp2cuda_temp_334 = false;
#line 428 "TransportModule.cs"
        }
#line 428 "TransportModule.cs"
        bool csharp2cuda_temp_335;
#line 428 "TransportModule.cs"
        if (csharp2cuda_temp_334)
#line 428 "TransportModule.cs"
        {
#line 428 "TransportModule.cs"
            csharp2cuda_temp_335 = ((opcode) != (6));
#line 428 "TransportModule.cs"
        }
#line 428 "TransportModule.cs"
        else
#line 428 "TransportModule.cs"
        {
#line 428 "TransportModule.cs"
            csharp2cuda_temp_335 = false;
#line 428 "TransportModule.cs"
        }
#line 428 "TransportModule.cs"
        bool csharp2cuda_temp_336;
#line 428 "TransportModule.cs"
        if (csharp2cuda_temp_335)
#line 428 "TransportModule.cs"
        {
#line 428 "TransportModule.cs"
            csharp2cuda_temp_336 = ((opcode) != (9));
#line 428 "TransportModule.cs"
        }
#line 428 "TransportModule.cs"
        else
#line 428 "TransportModule.cs"
        {
#line 428 "TransportModule.cs"
            csharp2cuda_temp_336 = false;
#line 428 "TransportModule.cs"
        }
#line 428 "TransportModule.cs"
        bool csharp2cuda_temp_337;
#line 428 "TransportModule.cs"
        if (csharp2cuda_temp_336)
#line 428 "TransportModule.cs"
        {
#line 428 "TransportModule.cs"
            csharp2cuda_temp_337 = ((opcode) != (10));
#line 428 "TransportModule.cs"
        }
#line 428 "TransportModule.cs"
        else
#line 428 "TransportModule.cs"
        {
#line 428 "TransportModule.cs"
            csharp2cuda_temp_337 = false;
#line 428 "TransportModule.cs"
        }
#line 428 "TransportModule.cs"
        bool csharp2cuda_temp_338;
#line 428 "TransportModule.cs"
        if (csharp2cuda_temp_337)
#line 428 "TransportModule.cs"
        {
#line 430 "TransportModule.cs"
            float csharp2cuda_temp_339 = (output)->scalar_value;
#line 428 "TransportModule.cs"
            csharp2cuda_temp_338 = (!(isfinite(csharp2cuda_temp_339)));
#line 428 "TransportModule.cs"
        }
#line 428 "TransportModule.cs"
        else
#line 428 "TransportModule.cs"
        {
#line 428 "TransportModule.cs"
            csharp2cuda_temp_338 = false;
#line 428 "TransportModule.cs"
        }
#line 428 "TransportModule.cs"
        if (csharp2cuda_temp_338)
#line 431 "TransportModule.cs"
        {
            int* csharp2cuda_temp_340 = &((output)->valid);
#line 432 "TransportModule.cs"
            (*(csharp2cuda_temp_340) = 0);
#line 431 "TransportModule.cs"
        }
#line 434 "TransportModule.cs"
        bool csharp2cuda_temp_341 = (output)->valid;
#line 434 "TransportModule.cs"
        bool csharp2cuda_temp_342;
#line 434 "TransportModule.cs"
        if (csharp2cuda_temp_341)
#line 434 "TransportModule.cs"
        {
#line 434 "TransportModule.cs"
            bool csharp2cuda_temp_343;
#line 434 "TransportModule.cs"
            if (!(((opcode) == (3))))
#line 434 "TransportModule.cs"
            {
#line 434 "TransportModule.cs"
                csharp2cuda_temp_343 = ((opcode) == (4));
#line 434 "TransportModule.cs"
            }
#line 434 "TransportModule.cs"
            else
#line 434 "TransportModule.cs"
            {
#line 434 "TransportModule.cs"
                csharp2cuda_temp_343 = true;
#line 434 "TransportModule.cs"
            }
#line 434 "TransportModule.cs"
            bool csharp2cuda_temp_344;
#line 434 "TransportModule.cs"
            if (!(csharp2cuda_temp_343))
#line 434 "TransportModule.cs"
            {
#line 434 "TransportModule.cs"
                csharp2cuda_temp_344 = ((opcode) == (6));
#line 434 "TransportModule.cs"
            }
#line 434 "TransportModule.cs"
            else
#line 434 "TransportModule.cs"
            {
#line 434 "TransportModule.cs"
                csharp2cuda_temp_344 = true;
#line 434 "TransportModule.cs"
            }
#line 434 "TransportModule.cs"
            bool csharp2cuda_temp_345;
#line 434 "TransportModule.cs"
            if (!(csharp2cuda_temp_344))
#line 434 "TransportModule.cs"
            {
#line 434 "TransportModule.cs"
                csharp2cuda_temp_345 = ((opcode) == (9));
#line 434 "TransportModule.cs"
            }
#line 434 "TransportModule.cs"
            else
#line 434 "TransportModule.cs"
            {
#line 434 "TransportModule.cs"
                csharp2cuda_temp_345 = true;
#line 434 "TransportModule.cs"
            }
#line 434 "TransportModule.cs"
            bool csharp2cuda_temp_346;
#line 434 "TransportModule.cs"
            if (!(csharp2cuda_temp_345))
#line 434 "TransportModule.cs"
            {
#line 434 "TransportModule.cs"
                csharp2cuda_temp_346 = ((opcode) == (10));
#line 434 "TransportModule.cs"
            }
#line 434 "TransportModule.cs"
            else
#line 434 "TransportModule.cs"
            {
#line 434 "TransportModule.cs"
                csharp2cuda_temp_346 = true;
#line 434 "TransportModule.cs"
            }
#line 434 "TransportModule.cs"
            csharp2cuda_temp_342 = csharp2cuda_temp_346;
#line 434 "TransportModule.cs"
        }
#line 434 "TransportModule.cs"
        else
#line 434 "TransportModule.cs"
        {
#line 434 "TransportModule.cs"
            csharp2cuda_temp_342 = false;
#line 434 "TransportModule.cs"
        }
#line 434 "TransportModule.cs"
        if (csharp2cuda_temp_342)
#line 434 "TransportModule.cs"
        {
            {
#line 435 "TransportModule.cs"
                int index = 0;
#line 435 "TransportModule.cs"
                while (true)
#line 435 "TransportModule.cs"
                {
#line 435 "TransportModule.cs"
                    int csharp2cuda_temp_348 = (output)->count;
#line 435 "TransportModule.cs"
                    if (!(((index) < (csharp2cuda_temp_348))))
#line 435 "TransportModule.cs"
                        break;
                    float csharp2cuda_temp_349 = (result)[index];
#line 436 "TransportModule.cs"
                    if ((!(isfinite(csharp2cuda_temp_349))))
#line 436 "TransportModule.cs"
                    {
#line 436 "TransportModule.cs"
                        int* csharp2cuda_temp_350 = &((output)->valid);
#line 436 "TransportModule.cs"
                        (*(csharp2cuda_temp_350) = 0);
#line 436 "TransportModule.cs"
                    }
#line 435 "TransportModule.cs"
                    int* csharp2cuda_temp_347 = &(index);
#line 435 "TransportModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_347));
#line 435 "TransportModule.cs"
                }
#line 435 "TransportModule.cs"
            }
#line 434 "TransportModule.cs"
        }
#line 124 "TransportModule.cs"
    }
#line 95 "TransportModule.cs"
}

#line 74 "TransportModule.cs"
__device__ float mathblocks_transport_mean_pairwise(
    const float* left,
    int left_count,
    const float* right,
    int right_count,
    float scale)
#line 81 "TransportModule.cs"
{
    float sum = 0.0f;
    {
#line 83 "TransportModule.cs"
        int left_index = 0;
#line 83 "TransportModule.cs"
        while (true)
#line 83 "TransportModule.cs"
        {
#line 83 "TransportModule.cs"
            if (!(((left_index) < (left_count))))
#line 83 "TransportModule.cs"
                break;
            {
#line 84 "TransportModule.cs"
                int right_index = 0;
#line 84 "TransportModule.cs"
                while (true)
#line 84 "TransportModule.cs"
                {
#line 84 "TransportModule.cs"
                    if (!(((right_index) < (right_count))))
#line 84 "TransportModule.cs"
                        break;
                    float* csharp2cuda_temp_2 = &(sum);
#line 85 "TransportModule.cs"
                    float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 85 "TransportModule.cs"
                    float csharp2cuda_temp_4 = (left)[left_index];
#line 85 "TransportModule.cs"
                    float csharp2cuda_temp_5 = (right)[right_index];
#line 85 "TransportModule.cs"
                    (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, fabsf(__fsub_rn(__fmul_rn(csharp2cuda_temp_4, scale), __fmul_rn(csharp2cuda_temp_5, scale)))));
#line 84 "TransportModule.cs"
                    int* csharp2cuda_temp_1 = &(right_index);
#line 84 "TransportModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 84 "TransportModule.cs"
                }
#line 84 "TransportModule.cs"
            }
#line 83 "TransportModule.cs"
            int* csharp2cuda_temp_0 = &(left_index);
#line 83 "TransportModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 83 "TransportModule.cs"
        }
#line 83 "TransportModule.cs"
    }
#line 86 "TransportModule.cs"
    return __fdiv_rn(sum, ((float)(csharp2cuda_i32_mul(left_count, right_count))));
#line 81 "TransportModule.cs"
}