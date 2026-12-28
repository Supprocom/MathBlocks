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

struct MathBlockDeviceType;

#line 32 "TypeRuleUnit.cs"
struct MathBlockDeviceType
{
    int kind;
    int rows;
    int columns;
    int unit_numerator0;
    int unit_numerator1;
    int unit_numerator2;
    int unit_numerator3;
    int unit_denominator0;
    int unit_denominator1;
    int unit_denominator2;
    int unit_denominator3;
};

#line 301 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_CheckOperands_23fc675e4357bd71(
    int* row,
    int start,
    MathBlockDeviceType* inputs,
    int count,
    int mode,
    int seriesMask,
    int skipIndex);

#line 200 "TypeRuleUnit.cs"
__device__ void cs2cuda_global_namespace_MathBlockTypeRuleModule_Clear_b4f1dffbb6be6302(MathBlockDeviceType* value, int kind);

#line 239 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_CombineUnit_6e4d2fcd23f06e4c(
    MathBlockDeviceType* left,
    MathBlockDeviceType* right,
    int rightSign,
    int exponentNumerator,
    int exponentDenominator,
    MathBlockDeviceType* target);

#line 386 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_Composed_c47f5cbbb56e7775(
    int* row,
    int start,
    MathBlockDeviceType* inputs,
    int count,
    MathBlockDeviceType* output,
    int mode,
    int seriesMask,
    int skipIndex);

#line 209 "TypeRuleUnit.cs"
__device__ void cs2cuda_global_namespace_MathBlockTypeRuleModule_CopyUnit_e45f8d38f29eb6ea(MathBlockDeviceType* source, MathBlockDeviceType* target);

#line 484 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_Core_367ffc9d1aef367e(
    int* row,
    int start,
    MathBlockDeviceType* inputs,
    int count,
    MathBlockDeviceType* output,
    int mode,
    int seriesMask,
    int skipIndex);

#line 530 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_ElementwiseForm_ba1101e991286add(
    int* row,
    MathBlockDeviceType* inputs,
    int count,
    MathBlockDeviceType* output);

#line 112 "TypeRuleUnit.cs"
__device__ long long cs2cuda_global_namespace_MathBlockTypeRuleModule_GreatestCommonDivisor_8904907116a5352b(long long left, long long right);

#line 269 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_InputIndex_2158065b64139691(int index, int skipIndex);

#line 278 "TypeRuleUnit.cs"
__device__ MathBlockDeviceType cs2cuda_global_namespace_MathBlockTypeRuleModule_Input_db1595f5c742dfbb(
    MathBlockDeviceType* inputs,
    int index,
    int mode,
    int seriesMask,
    int skipIndex);

#line 226 "TypeRuleUnit.cs"
__device__ bool cs2cuda_global_namespace_MathBlockTypeRuleModule_IsDimensionless_218062d4a9810326(MathBlockDeviceType* value);

#line 503 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_LiftResult_bbd399c38824e4e5(
    MathBlockDeviceType* inputs,
    MathBlockDeviceType* sourceResult,
    int validity,
    int fillIndex,
    int rows,
    MathBlockDeviceType* output);

#line 648 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_MaskedWindowForm_508f1a5052f8121a(
    int* row,
    MathBlockDeviceType* inputs,
    int count,
    MathBlockDeviceType* output);

#line 339 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_MergeShape_465b8917d10391b0(
    MathBlockDeviceType* inputs,
    int checkMask,
    int outputMask,
    int mode,
    int seriesMask,
    int count,
    int skipIndex,
    MathBlockDeviceType* output);

#line 675 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_ResolveStatus_cee4bdaf27ba1fb5(
    int* signature_row,
    MathBlockDeviceType* inputs,
    int count,
    MathBlockDeviceType* output);

#line 180 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_SetUnitChecked_fa7acb8e9bbc530a(MathBlockDeviceType* value, int dimension, long long numerator, long long denominator);

#line 155 "TypeRuleUnit.cs"
__device__ void cs2cuda_global_namespace_MathBlockTypeRuleModule_SetUnit_9260a5921a632c79(MathBlockDeviceType* value, int dimension, int numerator, int denominator);

#line 144 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_UnitDenominator_ebbd4adaf715b6b5(MathBlockDeviceType* value, int dimension);

#line 133 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_UnitNumerator_33ce368a9b11f062(MathBlockDeviceType* value, int dimension);

#line 215 "TypeRuleUnit.cs"
__device__ bool cs2cuda_global_namespace_MathBlockTypeRuleModule_UnitsEqual_61fd1d4392d22a54(MathBlockDeviceType* left, MathBlockDeviceType* right);

#line 584 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_WindowFormCore_a7b93bbb0f28ffc4(
    int* row,
    MathBlockDeviceType* inputs,
    int count,
    MathBlockDeviceType* output,
    int skipIndex);

#line 573 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_WindowForm_697d38b0e4d94f7f(
    int* row,
    MathBlockDeviceType* inputs,
    int count,
    MathBlockDeviceType* output);

#line 10 "TypeRuleDeviceUnit.cs"
__device__ void mathblocks_type_resolve(
    const int* signature_row,
    const MathBlockDeviceType* inputs,
    int count,
    MathBlockDeviceType* output);

#line 301 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_CheckOperands_23fc675e4357bd71(
    int* row,
    int start,
    MathBlockDeviceType* inputs,
    int count,
    int mode,
    int seriesMask,
    int skipIndex)
#line 309 "TypeRuleUnit.cs"
{
    int csharp2cuda_temp_0 = (row)[csharp2cuda_i32_add(start, 1)];
#line 310 "TypeRuleUnit.cs"
    int operandStart = csharp2cuda_i32_add(csharp2cuda_i32_add(start, 2), csharp2cuda_temp_0);
    int csharp2cuda_temp_1 = (row)[operandStart];
#line 311 "TypeRuleUnit.cs"
    if (((csharp2cuda_temp_1) != (count)))
#line 311 "TypeRuleUnit.cs"
    {
        return 1;
#line 311 "TypeRuleUnit.cs"
    }
#line 313 "TypeRuleUnit.cs"
    {
#line 313 "TypeRuleUnit.cs"
        int index = 0;
#line 313 "TypeRuleUnit.cs"
        while (true)
#line 313 "TypeRuleUnit.cs"
        {
#line 313 "TypeRuleUnit.cs"
            if (!(((index) < (count))))
#line 313 "TypeRuleUnit.cs"
                break;
            {
                MathBlockDeviceType input = cs2cuda_global_namespace_MathBlockTypeRuleModule_Input_db1595f5c742dfbb(inputs, index, mode, seriesMask, skipIndex);
                int kind = (input).kind;
                int mask = (row)[csharp2cuda_i32_add(csharp2cuda_i32_add(operandStart, 1), csharp2cuda_i32_mul(index, 3))];
                int constraint = (row)[csharp2cuda_i32_add(csharp2cuda_i32_add(operandStart, 2), csharp2cuda_i32_mul(index, 3))];
                bool csharp2cuda_temp_3;
#line 319 "TypeRuleUnit.cs"
                if (!(((kind) < (1))))
#line 319 "TypeRuleUnit.cs"
                {
#line 319 "TypeRuleUnit.cs"
                    csharp2cuda_temp_3 = ((kind) > (31));
#line 319 "TypeRuleUnit.cs"
                }
#line 319 "TypeRuleUnit.cs"
                else
#line 319 "TypeRuleUnit.cs"
                {
#line 319 "TypeRuleUnit.cs"
                    csharp2cuda_temp_3 = true;
#line 319 "TypeRuleUnit.cs"
                }
#line 319 "TypeRuleUnit.cs"
                bool csharp2cuda_temp_4;
#line 319 "TypeRuleUnit.cs"
                if (!(csharp2cuda_temp_3))
#line 319 "TypeRuleUnit.cs"
                {
#line 319 "TypeRuleUnit.cs"
                    csharp2cuda_temp_4 = ((csharp2cuda_i32_and(csharp2cuda_i32_shr(mask, kind), 1)) == (0));
#line 319 "TypeRuleUnit.cs"
                }
#line 319 "TypeRuleUnit.cs"
                else
#line 319 "TypeRuleUnit.cs"
                {
#line 319 "TypeRuleUnit.cs"
                    csharp2cuda_temp_4 = true;
#line 319 "TypeRuleUnit.cs"
                }
#line 319 "TypeRuleUnit.cs"
                if (csharp2cuda_temp_4)
#line 319 "TypeRuleUnit.cs"
                {
                    return 2;
#line 319 "TypeRuleUnit.cs"
                }
#line 321 "TypeRuleUnit.cs"
                if (((constraint) == (-2)))
                {
                    MathBlockDeviceType* csharp2cuda_temp_5 = &(input);
#line 323 "TypeRuleUnit.cs"
                    bool csharp2cuda_temp_6 = cs2cuda_global_namespace_MathBlockTypeRuleModule_IsDimensionless_218062d4a9810326(csharp2cuda_temp_5);
#line 323 "TypeRuleUnit.cs"
                    if ((!(csharp2cuda_temp_6)))
#line 323 "TypeRuleUnit.cs"
                    {
                        return 3;
#line 323 "TypeRuleUnit.cs"
                    }
#line 322 "TypeRuleUnit.cs"
                }
#line 321 "TypeRuleUnit.cs"
                else
#line 321 "TypeRuleUnit.cs"
                {
#line 326 "TypeRuleUnit.cs"
                    if (((constraint) >= (0)))
                    {
                        MathBlockDeviceType other = cs2cuda_global_namespace_MathBlockTypeRuleModule_Input_db1595f5c742dfbb(inputs, constraint, mode, seriesMask, skipIndex);
                        MathBlockDeviceType* csharp2cuda_temp_7 = &(input);
#line 329 "TypeRuleUnit.cs"
                        MathBlockDeviceType* csharp2cuda_temp_8 = &(other);
#line 329 "TypeRuleUnit.cs"
                        bool csharp2cuda_temp_9 = cs2cuda_global_namespace_MathBlockTypeRuleModule_UnitsEqual_61fd1d4392d22a54(csharp2cuda_temp_7, csharp2cuda_temp_8);
#line 329 "TypeRuleUnit.cs"
                        if ((!(csharp2cuda_temp_9)))
#line 329 "TypeRuleUnit.cs"
                        {
                            return 4;
#line 329 "TypeRuleUnit.cs"
                        }
#line 327 "TypeRuleUnit.cs"
                    }
#line 321 "TypeRuleUnit.cs"
                }
#line 314 "TypeRuleUnit.cs"
            }
#line 313 "TypeRuleUnit.cs"
            int* csharp2cuda_temp_2 = &(index);
#line 313 "TypeRuleUnit.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_2));
#line 313 "TypeRuleUnit.cs"
        }
#line 313 "TypeRuleUnit.cs"
    }
#line 333 "TypeRuleUnit.cs"
    return 0;
#line 309 "TypeRuleUnit.cs"
}

#line 200 "TypeRuleUnit.cs"
__device__ void cs2cuda_global_namespace_MathBlockTypeRuleModule_Clear_b4f1dffbb6be6302(MathBlockDeviceType* value, int kind)
#line 201 "TypeRuleUnit.cs"
{
    int* csharp2cuda_temp_0 = &((value)->kind);
#line 202 "TypeRuleUnit.cs"
    (*(csharp2cuda_temp_0) = kind);
    int* csharp2cuda_temp_1 = &((value)->rows);
#line 203 "TypeRuleUnit.cs"
    (*(csharp2cuda_temp_1) = 0);
    int* csharp2cuda_temp_2 = &((value)->columns);
#line 204 "TypeRuleUnit.cs"
    (*(csharp2cuda_temp_2) = 0);
    {
#line 205 "TypeRuleUnit.cs"
        int dimension = 0;
#line 205 "TypeRuleUnit.cs"
        while (true)
#line 205 "TypeRuleUnit.cs"
        {
#line 205 "TypeRuleUnit.cs"
            if (!(((dimension) < (4))))
#line 205 "TypeRuleUnit.cs"
                break;
            cs2cuda_global_namespace_MathBlockTypeRuleModule_SetUnit_9260a5921a632c79(value, dimension, 0, 1);
#line 205 "TypeRuleUnit.cs"
            int* csharp2cuda_temp_3 = &(dimension);
#line 205 "TypeRuleUnit.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
#line 205 "TypeRuleUnit.cs"
        }
#line 205 "TypeRuleUnit.cs"
    }
#line 201 "TypeRuleUnit.cs"
}

#line 239 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_CombineUnit_6e4d2fcd23f06e4c(
    MathBlockDeviceType* left,
    MathBlockDeviceType* right,
    int rightSign,
    int exponentNumerator,
    int exponentDenominator,
    MathBlockDeviceType* target)
#line 246 "TypeRuleUnit.cs"
{
    {
#line 247 "TypeRuleUnit.cs"
        int dimension = 0;
#line 247 "TypeRuleUnit.cs"
        while (true)
#line 247 "TypeRuleUnit.cs"
        {
#line 247 "TypeRuleUnit.cs"
            if (!(((dimension) < (4))))
#line 247 "TypeRuleUnit.cs"
                break;
            {
                int csharp2cuda_temp_1 = cs2cuda_global_namespace_MathBlockTypeRuleModule_UnitNumerator_33ce368a9b11f062(left, dimension);
#line 249 "TypeRuleUnit.cs"
                long long numerator = ((long long)(csharp2cuda_temp_1));
                int csharp2cuda_temp_2 = cs2cuda_global_namespace_MathBlockTypeRuleModule_UnitDenominator_ebbd4adaf715b6b5(left, dimension);
#line 250 "TypeRuleUnit.cs"
                long long denominator = ((long long)(csharp2cuda_temp_2));
                if (((((void*)(right))) != (((void*)(nullptr)))))
                {
                    int csharp2cuda_temp_3 = cs2cuda_global_namespace_MathBlockTypeRuleModule_UnitNumerator_33ce368a9b11f062(right, dimension);
#line 253 "TypeRuleUnit.cs"
                    long long rightNumerator = ((long long)(csharp2cuda_temp_3));
                    int csharp2cuda_temp_4 = cs2cuda_global_namespace_MathBlockTypeRuleModule_UnitDenominator_ebbd4adaf715b6b5(right, dimension);
#line 254 "TypeRuleUnit.cs"
                    long long rightDenominator = ((long long)(csharp2cuda_temp_4));
                    long long sum = csharp2cuda_i64_add(csharp2cuda_i64_mul(numerator, rightDenominator), csharp2cuda_i64_mul(csharp2cuda_i64_mul(((long long)(rightSign)), rightNumerator), denominator));
                    long long product = csharp2cuda_i64_mul(denominator, rightDenominator);
                    int csharp2cuda_temp_5 = cs2cuda_global_namespace_MathBlockTypeRuleModule_SetUnitChecked_fa7acb8e9bbc530a(target, dimension, sum, product);
#line 257 "TypeRuleUnit.cs"
                    if (((csharp2cuda_temp_5) == (0)))
#line 257 "TypeRuleUnit.cs"
                    {
                        return 0;
#line 257 "TypeRuleUnit.cs"
                    }
#line 259 "TypeRuleUnit.cs"
                    long long* csharp2cuda_temp_6 = &(numerator);
#line 259 "TypeRuleUnit.cs"
                    int csharp2cuda_temp_7 = cs2cuda_global_namespace_MathBlockTypeRuleModule_UnitNumerator_33ce368a9b11f062(target, dimension);
#line 259 "TypeRuleUnit.cs"
                    (*(csharp2cuda_temp_6) = ((long long)(csharp2cuda_temp_7)));
                    long long* csharp2cuda_temp_8 = &(denominator);
#line 260 "TypeRuleUnit.cs"
                    int csharp2cuda_temp_9 = cs2cuda_global_namespace_MathBlockTypeRuleModule_UnitDenominator_ebbd4adaf715b6b5(target, dimension);
#line 260 "TypeRuleUnit.cs"
                    (*(csharp2cuda_temp_8) = ((long long)(csharp2cuda_temp_9)));
#line 252 "TypeRuleUnit.cs"
                }
#line 262 "TypeRuleUnit.cs"
                int csharp2cuda_temp_10 = cs2cuda_global_namespace_MathBlockTypeRuleModule_SetUnitChecked_fa7acb8e9bbc530a(target, dimension, csharp2cuda_i64_mul(numerator, ((long long)(exponentNumerator))), csharp2cuda_i64_mul(denominator, ((long long)(exponentDenominator))));
#line 262 "TypeRuleUnit.cs"
                if (((csharp2cuda_temp_10) == (0)))
#line 262 "TypeRuleUnit.cs"
                {
                    return 0;
#line 262 "TypeRuleUnit.cs"
                }
#line 248 "TypeRuleUnit.cs"
            }
#line 247 "TypeRuleUnit.cs"
            int* csharp2cuda_temp_0 = &(dimension);
#line 247 "TypeRuleUnit.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 247 "TypeRuleUnit.cs"
        }
#line 247 "TypeRuleUnit.cs"
    }
#line 265 "TypeRuleUnit.cs"
    return 1;
#line 246 "TypeRuleUnit.cs"
}

#line 386 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_Composed_c47f5cbbb56e7775(
    int* row,
    int start,
    MathBlockDeviceType* inputs,
    int count,
    MathBlockDeviceType* output,
    int mode,
    int seriesMask,
    int skipIndex)
#line 395 "TypeRuleUnit.cs"
{
    int p = csharp2cuda_i32_add(start, 2);
    int outputKind = (row)[csharp2cuda_i32_add(p, 0)];
    if (((outputKind) <= (0)))
#line 398 "TypeRuleUnit.cs"
    {
        int* csharp2cuda_temp_0 = &(outputKind);
#line 399 "TypeRuleUnit.cs"
        MathBlockDeviceType csharp2cuda_temp_1 = cs2cuda_global_namespace_MathBlockTypeRuleModule_Input_db1595f5c742dfbb(inputs, csharp2cuda_i32_neg(outputKind), mode, seriesMask, skipIndex);
#line 399 "TypeRuleUnit.cs"
        int csharp2cuda_temp_2 = (csharp2cuda_temp_1).kind;
#line 399 "TypeRuleUnit.cs"
        (*(csharp2cuda_temp_0) = csharp2cuda_temp_2);
#line 398 "TypeRuleUnit.cs"
    }
#line 400 "TypeRuleUnit.cs"
    cs2cuda_global_namespace_MathBlockTypeRuleModule_Clear_b4f1dffbb6be6302(output, outputKind);
#line 402 "TypeRuleUnit.cs"
    int shapeMode = (row)[csharp2cuda_i32_add(p, 1)];
    bool csharp2cuda_temp_3;
#line 403 "TypeRuleUnit.cs"
    if (!(((shapeMode) == (2))))
#line 403 "TypeRuleUnit.cs"
    {
#line 403 "TypeRuleUnit.cs"
        csharp2cuda_temp_3 = ((shapeMode) == (4));
#line 403 "TypeRuleUnit.cs"
    }
#line 403 "TypeRuleUnit.cs"
    else
#line 403 "TypeRuleUnit.cs"
    {
#line 403 "TypeRuleUnit.cs"
        csharp2cuda_temp_3 = true;
#line 403 "TypeRuleUnit.cs"
    }
#line 403 "TypeRuleUnit.cs"
    bool csharp2cuda_temp_4;
#line 403 "TypeRuleUnit.cs"
    if (!(csharp2cuda_temp_3))
#line 403 "TypeRuleUnit.cs"
    {
#line 403 "TypeRuleUnit.cs"
        csharp2cuda_temp_4 = ((shapeMode) == (7));
#line 403 "TypeRuleUnit.cs"
    }
#line 403 "TypeRuleUnit.cs"
    else
#line 403 "TypeRuleUnit.cs"
    {
#line 403 "TypeRuleUnit.cs"
        csharp2cuda_temp_4 = true;
#line 403 "TypeRuleUnit.cs"
    }
#line 403 "TypeRuleUnit.cs"
    if (csharp2cuda_temp_4)
    {
        int csharp2cuda_temp_5 = (row)[csharp2cuda_i32_add(p, 2)];
#line 405 "TypeRuleUnit.cs"
        int csharp2cuda_temp_6 = (row)[csharp2cuda_i32_add(p, 3)];
#line 405 "TypeRuleUnit.cs"
        int merged = cs2cuda_global_namespace_MathBlockTypeRuleModule_MergeShape_465b8917d10391b0(inputs, csharp2cuda_temp_5, csharp2cuda_temp_6, mode, seriesMask, count, skipIndex, output);
        if (((merged) != (0)))
#line 406 "TypeRuleUnit.cs"
        {
            return merged;
#line 406 "TypeRuleUnit.cs"
        }
#line 408 "TypeRuleUnit.cs"
        if (((shapeMode) == (4)))
#line 408 "TypeRuleUnit.cs"
        {
            int* csharp2cuda_temp_7 = &((output)->columns);
#line 409 "TypeRuleUnit.cs"
            (*(csharp2cuda_temp_7) = 0);
#line 408 "TypeRuleUnit.cs"
        }
#line 408 "TypeRuleUnit.cs"
        else
#line 408 "TypeRuleUnit.cs"
        {
#line 410 "TypeRuleUnit.cs"
            if (((shapeMode) == (7)))
#line 410 "TypeRuleUnit.cs"
            {
                int* csharp2cuda_temp_8 = &((output)->rows);
#line 411 "TypeRuleUnit.cs"
                (*(csharp2cuda_temp_8) = 0);
#line 410 "TypeRuleUnit.cs"
            }
#line 408 "TypeRuleUnit.cs"
        }
#line 412 "TypeRuleUnit.cs"
        if (((shapeMode) == (7)))
#line 412 "TypeRuleUnit.cs"
        {
            int* csharp2cuda_temp_9 = &((output)->columns);
#line 413 "TypeRuleUnit.cs"
            (*(csharp2cuda_temp_9) = 0);
#line 412 "TypeRuleUnit.cs"
        }
#line 404 "TypeRuleUnit.cs"
    }
#line 403 "TypeRuleUnit.cs"
    else
#line 403 "TypeRuleUnit.cs"
    {
#line 415 "TypeRuleUnit.cs"
        if (((shapeMode) >= (1)))
        {
            int csharp2cuda_temp_10 = (row)[csharp2cuda_i32_add(p, 2)];
#line 417 "TypeRuleUnit.cs"
            MathBlockDeviceType shapeA = cs2cuda_global_namespace_MathBlockTypeRuleModule_Input_db1595f5c742dfbb(inputs, csharp2cuda_temp_10, mode, seriesMask, skipIndex);
            if (((shapeMode) == (1)))
            {
                int* csharp2cuda_temp_11 = &((output)->rows);
#line 420 "TypeRuleUnit.cs"
                int csharp2cuda_temp_12 = (shapeA).rows;
#line 420 "TypeRuleUnit.cs"
                (*(csharp2cuda_temp_11) = csharp2cuda_temp_12);
                int* csharp2cuda_temp_13 = &((output)->columns);
#line 421 "TypeRuleUnit.cs"
                int csharp2cuda_temp_14 = (shapeA).columns;
#line 421 "TypeRuleUnit.cs"
                (*(csharp2cuda_temp_13) = csharp2cuda_temp_14);
#line 419 "TypeRuleUnit.cs"
            }
#line 418 "TypeRuleUnit.cs"
            else
#line 418 "TypeRuleUnit.cs"
            {
#line 423 "TypeRuleUnit.cs"
                if (((shapeMode) == (3)))
                {
                    int* csharp2cuda_temp_15 = &((output)->rows);
#line 425 "TypeRuleUnit.cs"
                    int csharp2cuda_temp_16 = (shapeA).rows;
#line 425 "TypeRuleUnit.cs"
                    (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
#line 424 "TypeRuleUnit.cs"
                }
#line 423 "TypeRuleUnit.cs"
                else
#line 423 "TypeRuleUnit.cs"
                {
#line 427 "TypeRuleUnit.cs"
                    if (((shapeMode) == (5)))
                    {
                        int csharp2cuda_temp_17 = (row)[csharp2cuda_i32_add(p, 3)];
#line 429 "TypeRuleUnit.cs"
                        MathBlockDeviceType shapeB = cs2cuda_global_namespace_MathBlockTypeRuleModule_Input_db1595f5c742dfbb(inputs, csharp2cuda_temp_17, mode, seriesMask, skipIndex);
                        int csharp2cuda_temp_18 = (shapeA).rows;
#line 430 "TypeRuleUnit.cs"
                        bool csharp2cuda_temp_19;
#line 430 "TypeRuleUnit.cs"
                        if (((csharp2cuda_temp_18) > (0)))
#line 430 "TypeRuleUnit.cs"
                        {
#line 430 "TypeRuleUnit.cs"
                            int csharp2cuda_temp_20 = (shapeB).rows;
#line 430 "TypeRuleUnit.cs"
                            csharp2cuda_temp_19 = ((csharp2cuda_temp_20) > (0));
#line 430 "TypeRuleUnit.cs"
                        }
#line 430 "TypeRuleUnit.cs"
                        else
#line 430 "TypeRuleUnit.cs"
                        {
#line 430 "TypeRuleUnit.cs"
                            csharp2cuda_temp_19 = false;
#line 430 "TypeRuleUnit.cs"
                        }
#line 430 "TypeRuleUnit.cs"
                        if (csharp2cuda_temp_19)
                        {
                            int csharp2cuda_temp_21 = (shapeA).rows;
#line 432 "TypeRuleUnit.cs"
                            int csharp2cuda_temp_22 = (shapeB).rows;
#line 432 "TypeRuleUnit.cs"
                            long long total = csharp2cuda_i64_add(((long long)(csharp2cuda_temp_21)), ((long long)(csharp2cuda_temp_22)));
                            if (((total) > (((long long)(2147483647)))))
#line 433 "TypeRuleUnit.cs"
                            {
                                return 6;
#line 433 "TypeRuleUnit.cs"
                            }
#line 435 "TypeRuleUnit.cs"
                            int* csharp2cuda_temp_23 = &((output)->rows);
#line 435 "TypeRuleUnit.cs"
                            (*(csharp2cuda_temp_23) = csharp2cuda_i32_from_bits(total));
#line 431 "TypeRuleUnit.cs"
                        }
#line 428 "TypeRuleUnit.cs"
                    }
#line 427 "TypeRuleUnit.cs"
                    else
#line 427 "TypeRuleUnit.cs"
                    {
#line 438 "TypeRuleUnit.cs"
                        if (((shapeMode) == (6)))
                        {
                            int csharp2cuda_temp_24 = (shapeA).rows;
#line 440 "TypeRuleUnit.cs"
                            if (((csharp2cuda_temp_24) > (0)))
                            {
                                int csharp2cuda_temp_25 = (shapeA).rows;
#line 442 "TypeRuleUnit.cs"
                                int csharp2cuda_temp_26 = (row)[csharp2cuda_i32_add(p, 3)];
#line 442 "TypeRuleUnit.cs"
                                long long total = csharp2cuda_i64_add(((long long)(csharp2cuda_temp_25)), ((long long)(csharp2cuda_temp_26)));
                                if (((total) > (((long long)(2147483647)))))
#line 443 "TypeRuleUnit.cs"
                                {
                                    return 6;
#line 443 "TypeRuleUnit.cs"
                                }
#line 445 "TypeRuleUnit.cs"
                                int* csharp2cuda_temp_27 = &((output)->rows);
#line 445 "TypeRuleUnit.cs"
                                (*(csharp2cuda_temp_27) = csharp2cuda_i32_from_bits(total));
#line 441 "TypeRuleUnit.cs"
                            }
#line 439 "TypeRuleUnit.cs"
                        }
#line 438 "TypeRuleUnit.cs"
                        else
#line 438 "TypeRuleUnit.cs"
                        {
#line 448 "TypeRuleUnit.cs"
                            if (((shapeMode) == (9)))
                            {
                                int csharp2cuda_temp_28 = (shapeA).rows;
#line 450 "TypeRuleUnit.cs"
                                if (((csharp2cuda_temp_28) > (0)))
#line 450 "TypeRuleUnit.cs"
                                {
                                    int* csharp2cuda_temp_29 = &((output)->rows);
#line 451 "TypeRuleUnit.cs"
                                    int csharp2cuda_temp_30 = (shapeA).rows;
#line 451 "TypeRuleUnit.cs"
                                    int csharp2cuda_temp_31 = (row)[csharp2cuda_i32_add(p, 3)];
#line 451 "TypeRuleUnit.cs"
                                    (*(csharp2cuda_temp_29) = csharp2cuda_i32_from_bits(csharp2cuda_i64_add(((long long)(csharp2cuda_temp_30)), ((long long)(csharp2cuda_temp_31)))));
#line 450 "TypeRuleUnit.cs"
                                }
#line 449 "TypeRuleUnit.cs"
                            }
#line 448 "TypeRuleUnit.cs"
                            else
#line 448 "TypeRuleUnit.cs"
                            {
#line 453 "TypeRuleUnit.cs"
                                if (((shapeMode) == (8)))
                                {
                                    int* csharp2cuda_temp_32 = &((output)->rows);
#line 455 "TypeRuleUnit.cs"
                                    (*(csharp2cuda_temp_32) = 1);
                                    int csharp2cuda_temp_33 = (shapeA).rows;
#line 456 "TypeRuleUnit.cs"
                                    if (((csharp2cuda_temp_33) > (1)))
#line 456 "TypeRuleUnit.cs"
                                    {
                                        int* csharp2cuda_temp_34 = &((output)->rows);
#line 457 "TypeRuleUnit.cs"
                                        int csharp2cuda_temp_35 = (shapeA).rows;
#line 457 "TypeRuleUnit.cs"
                                        (*(csharp2cuda_temp_34) = csharp2cuda_i32_sub(csharp2cuda_temp_35, 1));
#line 456 "TypeRuleUnit.cs"
                                    }
#line 454 "TypeRuleUnit.cs"
                                }
#line 448 "TypeRuleUnit.cs"
                            }
#line 438 "TypeRuleUnit.cs"
                        }
#line 427 "TypeRuleUnit.cs"
                    }
#line 423 "TypeRuleUnit.cs"
                }
#line 418 "TypeRuleUnit.cs"
            }
#line 416 "TypeRuleUnit.cs"
        }
#line 403 "TypeRuleUnit.cs"
    }
#line 461 "TypeRuleUnit.cs"
    int unitMode = (row)[csharp2cuda_i32_add(p, 4)];
    if (((unitMode) == (0)))
#line 462 "TypeRuleUnit.cs"
    {
        return 0;
#line 462 "TypeRuleUnit.cs"
    }
#line 464 "TypeRuleUnit.cs"
    int csharp2cuda_temp_36 = (row)[csharp2cuda_i32_add(p, 5)];
#line 464 "TypeRuleUnit.cs"
    MathBlockDeviceType unitA = cs2cuda_global_namespace_MathBlockTypeRuleModule_Input_db1595f5c742dfbb(inputs, csharp2cuda_temp_36, mode, seriesMask, skipIndex);
    MathBlockDeviceType unitB = {};
    MathBlockDeviceType* csharp2cuda_temp_37 = &(unitB);
#line 466 "TypeRuleUnit.cs"
    cs2cuda_global_namespace_MathBlockTypeRuleModule_Clear_b4f1dffbb6be6302(csharp2cuda_temp_37, 0);
    if (((unitMode) >= (3)))
#line 467 "TypeRuleUnit.cs"
    {
        MathBlockDeviceType* csharp2cuda_temp_38 = &(unitB);
#line 468 "TypeRuleUnit.cs"
        int csharp2cuda_temp_39 = (row)[csharp2cuda_i32_add(p, 6)];
#line 468 "TypeRuleUnit.cs"
        MathBlockDeviceType csharp2cuda_temp_40 = cs2cuda_global_namespace_MathBlockTypeRuleModule_Input_db1595f5c742dfbb(inputs, csharp2cuda_temp_39, mode, seriesMask, skipIndex);
#line 468 "TypeRuleUnit.cs"
        (*(csharp2cuda_temp_38) = csharp2cuda_temp_40);
#line 467 "TypeRuleUnit.cs"
    }
#line 469 "TypeRuleUnit.cs"
    int combined = 1;
    if (((unitMode) == (1)))
#line 470 "TypeRuleUnit.cs"
    {
        MathBlockDeviceType* csharp2cuda_temp_41 = &(unitA);
#line 471 "TypeRuleUnit.cs"
        cs2cuda_global_namespace_MathBlockTypeRuleModule_CopyUnit_e45f8d38f29eb6ea(csharp2cuda_temp_41, output);
#line 470 "TypeRuleUnit.cs"
    }
#line 470 "TypeRuleUnit.cs"
    else
#line 470 "TypeRuleUnit.cs"
    {
#line 472 "TypeRuleUnit.cs"
        if (((unitMode) == (2)))
#line 472 "TypeRuleUnit.cs"
        {
            int* csharp2cuda_temp_42 = &(combined);
#line 473 "TypeRuleUnit.cs"
            MathBlockDeviceType* csharp2cuda_temp_43 = &(unitA);
#line 473 "TypeRuleUnit.cs"
            int csharp2cuda_temp_44 = (row)[csharp2cuda_i32_add(p, 7)];
#line 473 "TypeRuleUnit.cs"
            int csharp2cuda_temp_45 = (row)[csharp2cuda_i32_add(p, 8)];
#line 473 "TypeRuleUnit.cs"
            int csharp2cuda_temp_46 = cs2cuda_global_namespace_MathBlockTypeRuleModule_CombineUnit_6e4d2fcd23f06e4c(csharp2cuda_temp_43, ((MathBlockDeviceType*)(nullptr)), 1, csharp2cuda_temp_44, csharp2cuda_temp_45, output);
#line 473 "TypeRuleUnit.cs"
            (*(csharp2cuda_temp_42) = csharp2cuda_temp_46);
#line 472 "TypeRuleUnit.cs"
        }
#line 472 "TypeRuleUnit.cs"
        else
#line 472 "TypeRuleUnit.cs"
        {
#line 474 "TypeRuleUnit.cs"
            if (((unitMode) == (3)))
#line 474 "TypeRuleUnit.cs"
            {
                int* csharp2cuda_temp_47 = &(combined);
#line 475 "TypeRuleUnit.cs"
                MathBlockDeviceType* csharp2cuda_temp_48 = &(unitA);
#line 475 "TypeRuleUnit.cs"
                MathBlockDeviceType* csharp2cuda_temp_49 = &(unitB);
#line 475 "TypeRuleUnit.cs"
                int csharp2cuda_temp_50 = cs2cuda_global_namespace_MathBlockTypeRuleModule_CombineUnit_6e4d2fcd23f06e4c(csharp2cuda_temp_48, csharp2cuda_temp_49, 1, 1, 1, output);
#line 475 "TypeRuleUnit.cs"
                (*(csharp2cuda_temp_47) = csharp2cuda_temp_50);
#line 474 "TypeRuleUnit.cs"
            }
#line 474 "TypeRuleUnit.cs"
            else
#line 474 "TypeRuleUnit.cs"
            {
#line 476 "TypeRuleUnit.cs"
                if (((unitMode) == (4)))
#line 476 "TypeRuleUnit.cs"
                {
                    int* csharp2cuda_temp_51 = &(combined);
#line 477 "TypeRuleUnit.cs"
                    MathBlockDeviceType* csharp2cuda_temp_52 = &(unitA);
#line 477 "TypeRuleUnit.cs"
                    MathBlockDeviceType* csharp2cuda_temp_53 = &(unitB);
#line 477 "TypeRuleUnit.cs"
                    int csharp2cuda_temp_54 = cs2cuda_global_namespace_MathBlockTypeRuleModule_CombineUnit_6e4d2fcd23f06e4c(csharp2cuda_temp_52, csharp2cuda_temp_53, csharp2cuda_i32_neg(1), 1, 1, output);
#line 477 "TypeRuleUnit.cs"
                    (*(csharp2cuda_temp_51) = csharp2cuda_temp_54);
#line 476 "TypeRuleUnit.cs"
                }
#line 474 "TypeRuleUnit.cs"
            }
#line 472 "TypeRuleUnit.cs"
        }
#line 470 "TypeRuleUnit.cs"
    }
#line 478 "TypeRuleUnit.cs"
    if (((combined) == (0)))
#line 478 "TypeRuleUnit.cs"
    {
        return 6;
#line 478 "TypeRuleUnit.cs"
    }
#line 480 "TypeRuleUnit.cs"
    return 0;
#line 395 "TypeRuleUnit.cs"
}

#line 209 "TypeRuleUnit.cs"
__device__ void cs2cuda_global_namespace_MathBlockTypeRuleModule_CopyUnit_e45f8d38f29eb6ea(MathBlockDeviceType* source, MathBlockDeviceType* target)
#line 210 "TypeRuleUnit.cs"
{
    {
#line 211 "TypeRuleUnit.cs"
        int dimension = 0;
#line 211 "TypeRuleUnit.cs"
        while (true)
#line 211 "TypeRuleUnit.cs"
        {
#line 211 "TypeRuleUnit.cs"
            if (!(((dimension) < (4))))
#line 211 "TypeRuleUnit.cs"
                break;
            int csharp2cuda_temp_1 = cs2cuda_global_namespace_MathBlockTypeRuleModule_UnitNumerator_33ce368a9b11f062(source, dimension);
#line 212 "TypeRuleUnit.cs"
            int csharp2cuda_temp_2 = cs2cuda_global_namespace_MathBlockTypeRuleModule_UnitDenominator_ebbd4adaf715b6b5(source, dimension);
#line 212 "TypeRuleUnit.cs"
            cs2cuda_global_namespace_MathBlockTypeRuleModule_SetUnit_9260a5921a632c79(target, dimension, csharp2cuda_temp_1, csharp2cuda_temp_2);
#line 211 "TypeRuleUnit.cs"
            int* csharp2cuda_temp_0 = &(dimension);
#line 211 "TypeRuleUnit.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 211 "TypeRuleUnit.cs"
        }
#line 211 "TypeRuleUnit.cs"
    }
#line 210 "TypeRuleUnit.cs"
}

#line 484 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_Core_367ffc9d1aef367e(
    int* row,
    int start,
    MathBlockDeviceType* inputs,
    int count,
    MathBlockDeviceType* output,
    int mode,
    int seriesMask,
    int skipIndex)
#line 493 "TypeRuleUnit.cs"
{
    int checkedOperands = cs2cuda_global_namespace_MathBlockTypeRuleModule_CheckOperands_23fc675e4357bd71(row, start, inputs, count, mode, seriesMask, skipIndex);
    if (((checkedOperands) != (0)))
#line 495 "TypeRuleUnit.cs"
    {
        return checkedOperands;
#line 495 "TypeRuleUnit.cs"
    }
#line 497 "TypeRuleUnit.cs"
    int csharp2cuda_temp_0 = (row)[start];
#line 497 "TypeRuleUnit.cs"
    if (((csharp2cuda_temp_0) == (1)))
#line 497 "TypeRuleUnit.cs"
    {
        return cs2cuda_global_namespace_MathBlockTypeRuleModule_Composed_c47f5cbbb56e7775(row, start, inputs, count, output, mode, seriesMask, skipIndex);
#line 497 "TypeRuleUnit.cs"
    }
#line 499 "TypeRuleUnit.cs"
    return 7;
#line 493 "TypeRuleUnit.cs"
}

#line 530 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_ElementwiseForm_ba1101e991286add(
    int* row,
    MathBlockDeviceType* inputs,
    int count,
    MathBlockDeviceType* output)
#line 535 "TypeRuleUnit.cs"
{
    int validity = (row)[2];
    int source = 3;
    int csharp2cuda_temp_0 = (row)[csharp2cuda_i32_add(source, 1)];
#line 538 "TypeRuleUnit.cs"
    int sourceArity = (row)[csharp2cuda_i32_add(csharp2cuda_i32_add(source, 2), csharp2cuda_temp_0)];
    if (((count) != (csharp2cuda_i32_sub(csharp2cuda_i32_add(sourceArity, 1), validity))))
#line 539 "TypeRuleUnit.cs"
    {
        return 1;
#line 539 "TypeRuleUnit.cs"
    }
#line 541 "TypeRuleUnit.cs"
    int rows = 0;
    int vectors = 0;
    int consistent = 1;
    {
#line 544 "TypeRuleUnit.cs"
        int index = 0;
#line 544 "TypeRuleUnit.cs"
        while (true)
#line 544 "TypeRuleUnit.cs"
        {
#line 544 "TypeRuleUnit.cs"
            if (!(((index) < (sourceArity))))
#line 544 "TypeRuleUnit.cs"
                break;
            {
                int csharp2cuda_temp_2 = ((inputs)[index]).kind;
#line 546 "TypeRuleUnit.cs"
                if (((csharp2cuda_temp_2) != (4)))
#line 546 "TypeRuleUnit.cs"
                {
                    goto csharp2cuda_for_continue_0;
#line 546 "TypeRuleUnit.cs"
                }
#line 548 "TypeRuleUnit.cs"
                int* csharp2cuda_temp_3 = &(vectors);
#line 548 "TypeRuleUnit.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
                int length = ((inputs)[index]).rows;
                if (((length) > (0)))
                {
                    if (((rows) == (0)))
#line 552 "TypeRuleUnit.cs"
                    {
                        int* csharp2cuda_temp_4 = &(rows);
#line 553 "TypeRuleUnit.cs"
                        (*(csharp2cuda_temp_4) = length);
#line 552 "TypeRuleUnit.cs"
                    }
#line 552 "TypeRuleUnit.cs"
                    else
#line 552 "TypeRuleUnit.cs"
                    {
#line 554 "TypeRuleUnit.cs"
                        if (((rows) != (length)))
#line 554 "TypeRuleUnit.cs"
                        {
                            int* csharp2cuda_temp_5 = &(consistent);
#line 555 "TypeRuleUnit.cs"
                            (*(csharp2cuda_temp_5) = 0);
#line 554 "TypeRuleUnit.cs"
                        }
#line 552 "TypeRuleUnit.cs"
                    }
#line 551 "TypeRuleUnit.cs"
                }
#line 545 "TypeRuleUnit.cs"
            }
#line 544 "TypeRuleUnit.cs"
            csharp2cuda_for_continue_0:
#line 544 "TypeRuleUnit.cs"
            int* csharp2cuda_temp_1 = &(index);
#line 544 "TypeRuleUnit.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 544 "TypeRuleUnit.cs"
        }
#line 544 "TypeRuleUnit.cs"
    }
#line 558 "TypeRuleUnit.cs"
    if (((vectors) == (0)))
#line 558 "TypeRuleUnit.cs"
    {
        return 7;
#line 558 "TypeRuleUnit.cs"
    }
#line 560 "TypeRuleUnit.cs"
    if (((consistent) == (0)))
#line 560 "TypeRuleUnit.cs"
    {
        int* csharp2cuda_temp_6 = &(rows);
#line 561 "TypeRuleUnit.cs"
        (*(csharp2cuda_temp_6) = 0);
#line 560 "TypeRuleUnit.cs"
    }
#line 562 "TypeRuleUnit.cs"
    MathBlockDeviceType result = {};
    MathBlockDeviceType* csharp2cuda_temp_7 = &(result);
#line 563 "TypeRuleUnit.cs"
    cs2cuda_global_namespace_MathBlockTypeRuleModule_Clear_b4f1dffbb6be6302(csharp2cuda_temp_7, 0);
    MathBlockDeviceType* csharp2cuda_temp_8 = &(result);
#line 564 "TypeRuleUnit.cs"
    int status = cs2cuda_global_namespace_MathBlockTypeRuleModule_Core_367ffc9d1aef367e(row, source, inputs, sourceArity, csharp2cuda_temp_8, 1, 0, -1);
    if (((status) != (0)))
#line 565 "TypeRuleUnit.cs"
    {
        return status;
#line 565 "TypeRuleUnit.cs"
    }
#line 567 "TypeRuleUnit.cs"
    int csharp2cuda_temp_9 = (result).kind;
#line 567 "TypeRuleUnit.cs"
    if (((csharp2cuda_temp_9) != (1)))
#line 567 "TypeRuleUnit.cs"
    {
        return 2;
#line 567 "TypeRuleUnit.cs"
    }
#line 569 "TypeRuleUnit.cs"
    MathBlockDeviceType* csharp2cuda_temp_10 = &(result);
#line 569 "TypeRuleUnit.cs"
    return cs2cuda_global_namespace_MathBlockTypeRuleModule_LiftResult_bbd399c38824e4e5(inputs, csharp2cuda_temp_10, validity, sourceArity, rows, output);
#line 535 "TypeRuleUnit.cs"
}

#line 112 "TypeRuleUnit.cs"
__device__ long long cs2cuda_global_namespace_MathBlockTypeRuleModule_GreatestCommonDivisor_8904907116a5352b(long long left, long long right)
#line 113 "TypeRuleUnit.cs"
{
    if (((left) < (((long long)(0)))))
#line 114 "TypeRuleUnit.cs"
    {
        long long* csharp2cuda_temp_0 = &(left);
#line 115 "TypeRuleUnit.cs"
        (*(csharp2cuda_temp_0) = csharp2cuda_i64_neg(left));
#line 114 "TypeRuleUnit.cs"
    }
#line 116 "TypeRuleUnit.cs"
    if (((right) < (((long long)(0)))))
#line 116 "TypeRuleUnit.cs"
    {
        long long* csharp2cuda_temp_1 = &(right);
#line 117 "TypeRuleUnit.cs"
        (*(csharp2cuda_temp_1) = csharp2cuda_i64_neg(right));
#line 116 "TypeRuleUnit.cs"
    }
#line 118 "TypeRuleUnit.cs"
    if (((left) == (((long long)(0)))))
    {
        if (((right) == (((long long)(0)))))
#line 120 "TypeRuleUnit.cs"
        {
            return ((long long)(1));
#line 120 "TypeRuleUnit.cs"
        }
#line 122 "TypeRuleUnit.cs"
        return right;
#line 119 "TypeRuleUnit.cs"
    }
#line 124 "TypeRuleUnit.cs"
    while (true)
#line 124 "TypeRuleUnit.cs"
    {
#line 124 "TypeRuleUnit.cs"
        if (!(((right) != (((long long)(0))))))
#line 124 "TypeRuleUnit.cs"
            break;
        {
            long long next = csharp2cuda_i64_rem(left, right);
            long long* csharp2cuda_temp_2 = &(left);
#line 127 "TypeRuleUnit.cs"
            (*(csharp2cuda_temp_2) = right);
            long long* csharp2cuda_temp_3 = &(right);
#line 128 "TypeRuleUnit.cs"
            (*(csharp2cuda_temp_3) = next);
#line 125 "TypeRuleUnit.cs"
        }
#line 124 "TypeRuleUnit.cs"
    }
#line 130 "TypeRuleUnit.cs"
    return left;
#line 113 "TypeRuleUnit.cs"
}

#line 269 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_InputIndex_2158065b64139691(int index, int skipIndex)
#line 270 "TypeRuleUnit.cs"
{
    bool csharp2cuda_temp_0;
#line 271 "TypeRuleUnit.cs"
    if (((skipIndex) >= (0)))
#line 271 "TypeRuleUnit.cs"
    {
#line 271 "TypeRuleUnit.cs"
        csharp2cuda_temp_0 = ((index) >= (skipIndex));
#line 271 "TypeRuleUnit.cs"
    }
#line 271 "TypeRuleUnit.cs"
    else
#line 271 "TypeRuleUnit.cs"
    {
#line 271 "TypeRuleUnit.cs"
        csharp2cuda_temp_0 = false;
#line 271 "TypeRuleUnit.cs"
    }
#line 271 "TypeRuleUnit.cs"
    if (csharp2cuda_temp_0)
#line 271 "TypeRuleUnit.cs"
    {
        return csharp2cuda_i32_add(index, 1);
#line 271 "TypeRuleUnit.cs"
    }
#line 273 "TypeRuleUnit.cs"
    return index;
#line 270 "TypeRuleUnit.cs"
}

#line 278 "TypeRuleUnit.cs"
__device__ MathBlockDeviceType cs2cuda_global_namespace_MathBlockTypeRuleModule_Input_db1595f5c742dfbb(
    MathBlockDeviceType* inputs,
    int index,
    int mode,
    int seriesMask,
    int skipIndex)
#line 284 "TypeRuleUnit.cs"
{
    MathBlockDeviceType value = (inputs)[cs2cuda_global_namespace_MathBlockTypeRuleModule_InputIndex_2158065b64139691(index, skipIndex)];
    bool csharp2cuda_temp_0;
#line 286 "TypeRuleUnit.cs"
    if (((mode) == (1)))
#line 286 "TypeRuleUnit.cs"
    {
#line 286 "TypeRuleUnit.cs"
        int csharp2cuda_temp_1 = (value).kind;
#line 286 "TypeRuleUnit.cs"
        csharp2cuda_temp_0 = ((csharp2cuda_temp_1) == (4));
#line 286 "TypeRuleUnit.cs"
    }
#line 286 "TypeRuleUnit.cs"
    else
#line 286 "TypeRuleUnit.cs"
    {
#line 286 "TypeRuleUnit.cs"
        csharp2cuda_temp_0 = false;
#line 286 "TypeRuleUnit.cs"
    }
#line 286 "TypeRuleUnit.cs"
    if (csharp2cuda_temp_0)
    {
        int* csharp2cuda_temp_2 = &((value).kind);
#line 288 "TypeRuleUnit.cs"
        (*(csharp2cuda_temp_2) = 1);
        int* csharp2cuda_temp_3 = &((value).rows);
#line 289 "TypeRuleUnit.cs"
        (*(csharp2cuda_temp_3) = 0);
        int* csharp2cuda_temp_4 = &((value).columns);
#line 290 "TypeRuleUnit.cs"
        (*(csharp2cuda_temp_4) = 0);
#line 287 "TypeRuleUnit.cs"
    }
#line 286 "TypeRuleUnit.cs"
    else
#line 286 "TypeRuleUnit.cs"
    {
#line 292 "TypeRuleUnit.cs"
        bool csharp2cuda_temp_5;
#line 292 "TypeRuleUnit.cs"
        if (((mode) == (2)))
#line 292 "TypeRuleUnit.cs"
        {
#line 292 "TypeRuleUnit.cs"
            csharp2cuda_temp_5 = ((csharp2cuda_i32_and(csharp2cuda_i32_shr(seriesMask, index), 1)) != (0));
#line 292 "TypeRuleUnit.cs"
        }
#line 292 "TypeRuleUnit.cs"
        else
#line 292 "TypeRuleUnit.cs"
        {
#line 292 "TypeRuleUnit.cs"
            csharp2cuda_temp_5 = false;
#line 292 "TypeRuleUnit.cs"
        }
#line 292 "TypeRuleUnit.cs"
        if (csharp2cuda_temp_5)
        {
            int* csharp2cuda_temp_6 = &((value).rows);
#line 294 "TypeRuleUnit.cs"
            (*(csharp2cuda_temp_6) = 0);
            int* csharp2cuda_temp_7 = &((value).columns);
#line 295 "TypeRuleUnit.cs"
            (*(csharp2cuda_temp_7) = 0);
#line 293 "TypeRuleUnit.cs"
        }
#line 286 "TypeRuleUnit.cs"
    }
#line 297 "TypeRuleUnit.cs"
    return value;
#line 284 "TypeRuleUnit.cs"
}

#line 226 "TypeRuleUnit.cs"
__device__ bool cs2cuda_global_namespace_MathBlockTypeRuleModule_IsDimensionless_218062d4a9810326(MathBlockDeviceType* value)
#line 227 "TypeRuleUnit.cs"
{
    {
#line 228 "TypeRuleUnit.cs"
        int dimension = 0;
#line 228 "TypeRuleUnit.cs"
        while (true)
#line 228 "TypeRuleUnit.cs"
        {
#line 228 "TypeRuleUnit.cs"
            if (!(((dimension) < (4))))
#line 228 "TypeRuleUnit.cs"
                break;
            {
                int csharp2cuda_temp_1 = cs2cuda_global_namespace_MathBlockTypeRuleModule_UnitNumerator_33ce368a9b11f062(value, dimension);
#line 230 "TypeRuleUnit.cs"
                if (((csharp2cuda_temp_1) != (0)))
#line 230 "TypeRuleUnit.cs"
                {
                    return false;
#line 230 "TypeRuleUnit.cs"
                }
#line 229 "TypeRuleUnit.cs"
            }
#line 228 "TypeRuleUnit.cs"
            int* csharp2cuda_temp_0 = &(dimension);
#line 228 "TypeRuleUnit.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 228 "TypeRuleUnit.cs"
        }
#line 228 "TypeRuleUnit.cs"
    }
#line 233 "TypeRuleUnit.cs"
    return true;
#line 227 "TypeRuleUnit.cs"
}

#line 503 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_LiftResult_bbd399c38824e4e5(
    MathBlockDeviceType* inputs,
    MathBlockDeviceType* sourceResult,
    int validity,
    int fillIndex,
    int rows,
    MathBlockDeviceType* output)
#line 510 "TypeRuleUnit.cs"
{
    if (((validity) != (0)))
    {
        cs2cuda_global_namespace_MathBlockTypeRuleModule_Clear_b4f1dffbb6be6302(output, 11);
        int* csharp2cuda_temp_0 = &((output)->rows);
#line 514 "TypeRuleUnit.cs"
        (*(csharp2cuda_temp_0) = rows);
        return 0;
#line 512 "TypeRuleUnit.cs"
    }
#line 517 "TypeRuleUnit.cs"
    MathBlockDeviceType fill = (inputs)[fillIndex];
    int csharp2cuda_temp_1 = (fill).kind;
#line 518 "TypeRuleUnit.cs"
    if (((csharp2cuda_temp_1) != (1)))
#line 518 "TypeRuleUnit.cs"
    {
        return 2;
#line 518 "TypeRuleUnit.cs"
    }
#line 520 "TypeRuleUnit.cs"
    MathBlockDeviceType* csharp2cuda_temp_2 = &(fill);
#line 520 "TypeRuleUnit.cs"
    bool csharp2cuda_temp_3 = cs2cuda_global_namespace_MathBlockTypeRuleModule_UnitsEqual_61fd1d4392d22a54(csharp2cuda_temp_2, sourceResult);
#line 520 "TypeRuleUnit.cs"
    if ((!(csharp2cuda_temp_3)))
#line 520 "TypeRuleUnit.cs"
    {
        return 4;
#line 520 "TypeRuleUnit.cs"
    }
#line 522 "TypeRuleUnit.cs"
    cs2cuda_global_namespace_MathBlockTypeRuleModule_CopyUnit_e45f8d38f29eb6ea(sourceResult, output);
    int* csharp2cuda_temp_4 = &((output)->kind);
#line 523 "TypeRuleUnit.cs"
    (*(csharp2cuda_temp_4) = 4);
    int* csharp2cuda_temp_5 = &((output)->rows);
#line 524 "TypeRuleUnit.cs"
    (*(csharp2cuda_temp_5) = rows);
    int* csharp2cuda_temp_6 = &((output)->columns);
#line 525 "TypeRuleUnit.cs"
    (*(csharp2cuda_temp_6) = 0);
    return 0;
#line 510 "TypeRuleUnit.cs"
}

#line 648 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_MaskedWindowForm_508f1a5052f8121a(
    int* row,
    MathBlockDeviceType* inputs,
    int count,
    MathBlockDeviceType* output)
#line 653 "TypeRuleUnit.cs"
{
    int validity = (row)[2];
    int seriesMask = (row)[4];
    int source = 5;
    int csharp2cuda_temp_0 = (row)[csharp2cuda_i32_add(source, 1)];
#line 657 "TypeRuleUnit.cs"
    int sourceArity = (row)[csharp2cuda_i32_add(csharp2cuda_i32_add(source, 2), csharp2cuda_temp_0)];
    if (((count) != (csharp2cuda_i32_sub(csharp2cuda_i32_add(sourceArity, 4), validity))))
#line 658 "TypeRuleUnit.cs"
    {
        return 1;
#line 658 "TypeRuleUnit.cs"
    }
#line 660 "TypeRuleUnit.cs"
    int seriesCount = 0;
    {
#line 661 "TypeRuleUnit.cs"
        int index = 0;
#line 661 "TypeRuleUnit.cs"
        while (true)
#line 661 "TypeRuleUnit.cs"
        {
#line 661 "TypeRuleUnit.cs"
            if (!(((index) < (sourceArity))))
#line 661 "TypeRuleUnit.cs"
                break;
            int* csharp2cuda_temp_2 = &(seriesCount);
#line 662 "TypeRuleUnit.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 662 "TypeRuleUnit.cs"
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_and(csharp2cuda_i32_shr(seriesMask, index), 1)));
#line 661 "TypeRuleUnit.cs"
            int* csharp2cuda_temp_1 = &(index);
#line 661 "TypeRuleUnit.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 661 "TypeRuleUnit.cs"
        }
#line 661 "TypeRuleUnit.cs"
    }
#line 663 "TypeRuleUnit.cs"
    MathBlockDeviceType presence = (inputs)[seriesCount];
    int csharp2cuda_temp_4 = (presence).kind;
#line 664 "TypeRuleUnit.cs"
    if (((csharp2cuda_temp_4) != (11)))
#line 664 "TypeRuleUnit.cs"
    {
        return 2;
#line 664 "TypeRuleUnit.cs"
    }
#line 666 "TypeRuleUnit.cs"
    MathBlockDeviceType missing = (inputs)[csharp2cuda_i32_add(sourceArity, 2)];
    int csharp2cuda_temp_5 = (missing).kind;
#line 667 "TypeRuleUnit.cs"
    if (((csharp2cuda_temp_5) != (1)))
#line 667 "TypeRuleUnit.cs"
    {
        return 2;
#line 667 "TypeRuleUnit.cs"
    }
#line 669 "TypeRuleUnit.cs"
    MathBlockDeviceType* csharp2cuda_temp_6 = &(missing);
#line 669 "TypeRuleUnit.cs"
    bool csharp2cuda_temp_7 = cs2cuda_global_namespace_MathBlockTypeRuleModule_IsDimensionless_218062d4a9810326(csharp2cuda_temp_6);
#line 669 "TypeRuleUnit.cs"
    if ((!(csharp2cuda_temp_7)))
#line 669 "TypeRuleUnit.cs"
    {
        return 3;
#line 669 "TypeRuleUnit.cs"
    }
#line 671 "TypeRuleUnit.cs"
    return cs2cuda_global_namespace_MathBlockTypeRuleModule_WindowFormCore_a7b93bbb0f28ffc4(row, inputs, csharp2cuda_i32_sub(count, 2), output, seriesCount);
#line 653 "TypeRuleUnit.cs"
}

#line 339 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_MergeShape_465b8917d10391b0(
    MathBlockDeviceType* inputs,
    int checkMask,
    int outputMask,
    int mode,
    int seriesMask,
    int count,
    int skipIndex,
    MathBlockDeviceType* output)
#line 348 "TypeRuleUnit.cs"
{
    if (((outputMask) == (0)))
#line 349 "TypeRuleUnit.cs"
    {
        int* csharp2cuda_temp_0 = &(outputMask);
#line 350 "TypeRuleUnit.cs"
        (*(csharp2cuda_temp_0) = checkMask);
#line 349 "TypeRuleUnit.cs"
    }
#line 351 "TypeRuleUnit.cs"
    int rows = 0;
    int columns = 0;
    int outputRows = 0;
    int outputColumns = 0;
    {
#line 355 "TypeRuleUnit.cs"
        int index = 0;
#line 355 "TypeRuleUnit.cs"
        while (true)
#line 355 "TypeRuleUnit.cs"
        {
#line 355 "TypeRuleUnit.cs"
            if (!(((index) < (count))))
#line 355 "TypeRuleUnit.cs"
                break;
            {
                if (((csharp2cuda_i32_and(csharp2cuda_i32_shr(checkMask, index), 1)) == (0)))
#line 357 "TypeRuleUnit.cs"
                {
                    goto csharp2cuda_for_continue_0;
#line 357 "TypeRuleUnit.cs"
                }
#line 359 "TypeRuleUnit.cs"
                MathBlockDeviceType input = cs2cuda_global_namespace_MathBlockTypeRuleModule_Input_db1595f5c742dfbb(inputs, index, mode, seriesMask, skipIndex);
                int csharp2cuda_temp_2 = (input).rows;
#line 360 "TypeRuleUnit.cs"
                if (((csharp2cuda_temp_2) != (0)))
                {
                    bool csharp2cuda_temp_3;
#line 362 "TypeRuleUnit.cs"
                    if (((rows) != (0)))
#line 362 "TypeRuleUnit.cs"
                    {
#line 362 "TypeRuleUnit.cs"
                        int csharp2cuda_temp_4 = (input).rows;
#line 362 "TypeRuleUnit.cs"
                        csharp2cuda_temp_3 = ((rows) != (csharp2cuda_temp_4));
#line 362 "TypeRuleUnit.cs"
                    }
#line 362 "TypeRuleUnit.cs"
                    else
#line 362 "TypeRuleUnit.cs"
                    {
#line 362 "TypeRuleUnit.cs"
                        csharp2cuda_temp_3 = false;
#line 362 "TypeRuleUnit.cs"
                    }
#line 362 "TypeRuleUnit.cs"
                    if (csharp2cuda_temp_3)
#line 362 "TypeRuleUnit.cs"
                    {
                        return 5;
#line 362 "TypeRuleUnit.cs"
                    }
#line 364 "TypeRuleUnit.cs"
                    int* csharp2cuda_temp_5 = &(rows);
#line 364 "TypeRuleUnit.cs"
                    int csharp2cuda_temp_6 = (input).rows;
#line 364 "TypeRuleUnit.cs"
                    (*(csharp2cuda_temp_5) = csharp2cuda_temp_6);
#line 361 "TypeRuleUnit.cs"
                }
#line 366 "TypeRuleUnit.cs"
                int csharp2cuda_temp_7 = (input).columns;
#line 366 "TypeRuleUnit.cs"
                if (((csharp2cuda_temp_7) != (0)))
                {
                    bool csharp2cuda_temp_8;
#line 368 "TypeRuleUnit.cs"
                    if (((columns) != (0)))
#line 368 "TypeRuleUnit.cs"
                    {
#line 368 "TypeRuleUnit.cs"
                        int csharp2cuda_temp_9 = (input).columns;
#line 368 "TypeRuleUnit.cs"
                        csharp2cuda_temp_8 = ((columns) != (csharp2cuda_temp_9));
#line 368 "TypeRuleUnit.cs"
                    }
#line 368 "TypeRuleUnit.cs"
                    else
#line 368 "TypeRuleUnit.cs"
                    {
#line 368 "TypeRuleUnit.cs"
                        csharp2cuda_temp_8 = false;
#line 368 "TypeRuleUnit.cs"
                    }
#line 368 "TypeRuleUnit.cs"
                    if (csharp2cuda_temp_8)
#line 368 "TypeRuleUnit.cs"
                    {
                        return 5;
#line 368 "TypeRuleUnit.cs"
                    }
#line 370 "TypeRuleUnit.cs"
                    int* csharp2cuda_temp_10 = &(columns);
#line 370 "TypeRuleUnit.cs"
                    int csharp2cuda_temp_11 = (input).columns;
#line 370 "TypeRuleUnit.cs"
                    (*(csharp2cuda_temp_10) = csharp2cuda_temp_11);
#line 367 "TypeRuleUnit.cs"
                }
#line 372 "TypeRuleUnit.cs"
                if (((csharp2cuda_i32_and(csharp2cuda_i32_shr(outputMask, index), 1)) != (0)))
                {
                    if (((outputRows) == (0)))
#line 374 "TypeRuleUnit.cs"
                    {
                        int* csharp2cuda_temp_12 = &(outputRows);
#line 375 "TypeRuleUnit.cs"
                        int csharp2cuda_temp_13 = (input).rows;
#line 375 "TypeRuleUnit.cs"
                        (*(csharp2cuda_temp_12) = csharp2cuda_temp_13);
#line 374 "TypeRuleUnit.cs"
                    }
#line 376 "TypeRuleUnit.cs"
                    if (((outputColumns) == (0)))
#line 376 "TypeRuleUnit.cs"
                    {
                        int* csharp2cuda_temp_14 = &(outputColumns);
#line 377 "TypeRuleUnit.cs"
                        int csharp2cuda_temp_15 = (input).columns;
#line 377 "TypeRuleUnit.cs"
                        (*(csharp2cuda_temp_14) = csharp2cuda_temp_15);
#line 376 "TypeRuleUnit.cs"
                    }
#line 373 "TypeRuleUnit.cs"
                }
#line 356 "TypeRuleUnit.cs"
            }
#line 355 "TypeRuleUnit.cs"
            csharp2cuda_for_continue_0:
#line 355 "TypeRuleUnit.cs"
            int* csharp2cuda_temp_1 = &(index);
#line 355 "TypeRuleUnit.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 355 "TypeRuleUnit.cs"
        }
#line 355 "TypeRuleUnit.cs"
    }
#line 380 "TypeRuleUnit.cs"
    int* csharp2cuda_temp_16 = &((output)->rows);
#line 380 "TypeRuleUnit.cs"
    (*(csharp2cuda_temp_16) = outputRows);
    int* csharp2cuda_temp_17 = &((output)->columns);
#line 381 "TypeRuleUnit.cs"
    (*(csharp2cuda_temp_17) = outputColumns);
    return 0;
#line 348 "TypeRuleUnit.cs"
}

#line 675 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_ResolveStatus_cee4bdaf27ba1fb5(
    int* signature_row,
    MathBlockDeviceType* inputs,
    int count,
    MathBlockDeviceType* output)
#line 680 "TypeRuleUnit.cs"
{
    int rule = (signature_row)[0];
    int status = 7;
    if (((rule) == (2)))
#line 683 "TypeRuleUnit.cs"
    {
        int* csharp2cuda_temp_0 = &(status);
#line 684 "TypeRuleUnit.cs"
        int csharp2cuda_temp_1 = cs2cuda_global_namespace_MathBlockTypeRuleModule_ElementwiseForm_ba1101e991286add(signature_row, inputs, count, output);
#line 684 "TypeRuleUnit.cs"
        (*(csharp2cuda_temp_0) = csharp2cuda_temp_1);
#line 683 "TypeRuleUnit.cs"
    }
#line 683 "TypeRuleUnit.cs"
    else
#line 683 "TypeRuleUnit.cs"
    {
#line 685 "TypeRuleUnit.cs"
        if (((rule) == (3)))
#line 685 "TypeRuleUnit.cs"
        {
            int* csharp2cuda_temp_2 = &(status);
#line 686 "TypeRuleUnit.cs"
            int csharp2cuda_temp_3 = cs2cuda_global_namespace_MathBlockTypeRuleModule_WindowForm_697d38b0e4d94f7f(signature_row, inputs, count, output);
#line 686 "TypeRuleUnit.cs"
            (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 685 "TypeRuleUnit.cs"
        }
#line 685 "TypeRuleUnit.cs"
        else
#line 685 "TypeRuleUnit.cs"
        {
#line 687 "TypeRuleUnit.cs"
            if (((rule) == (4)))
#line 687 "TypeRuleUnit.cs"
            {
                int* csharp2cuda_temp_4 = &(status);
#line 688 "TypeRuleUnit.cs"
                int csharp2cuda_temp_5 = cs2cuda_global_namespace_MathBlockTypeRuleModule_MaskedWindowForm_508f1a5052f8121a(signature_row, inputs, count, output);
#line 688 "TypeRuleUnit.cs"
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 687 "TypeRuleUnit.cs"
            }
#line 687 "TypeRuleUnit.cs"
            else
#line 687 "TypeRuleUnit.cs"
            {
#line 690 "TypeRuleUnit.cs"
                int* csharp2cuda_temp_6 = &(status);
#line 690 "TypeRuleUnit.cs"
                int csharp2cuda_temp_7 = cs2cuda_global_namespace_MathBlockTypeRuleModule_Core_367ffc9d1aef367e(signature_row, 0, inputs, count, output, 0, 0, -1);
#line 690 "TypeRuleUnit.cs"
                (*(csharp2cuda_temp_6) = csharp2cuda_temp_7);
#line 687 "TypeRuleUnit.cs"
            }
#line 685 "TypeRuleUnit.cs"
        }
#line 683 "TypeRuleUnit.cs"
    }
#line 691 "TypeRuleUnit.cs"
    if (((status) != (0)))
#line 691 "TypeRuleUnit.cs"
    {
        cs2cuda_global_namespace_MathBlockTypeRuleModule_Clear_b4f1dffbb6be6302(output, -1);
#line 691 "TypeRuleUnit.cs"
    }
#line 693 "TypeRuleUnit.cs"
    return status;
#line 680 "TypeRuleUnit.cs"
}

#line 180 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_SetUnitChecked_fa7acb8e9bbc530a(MathBlockDeviceType* value, int dimension, long long numerator, long long denominator)
#line 181 "TypeRuleUnit.cs"
{
    long long divisor = cs2cuda_global_namespace_MathBlockTypeRuleModule_GreatestCommonDivisor_8904907116a5352b(numerator, denominator);
    long long* csharp2cuda_temp_0 = &(numerator);
#line 183 "TypeRuleUnit.cs"
    long long csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 183 "TypeRuleUnit.cs"
    (*(csharp2cuda_temp_0) = csharp2cuda_i64_div(csharp2cuda_temp_1, divisor));
    long long* csharp2cuda_temp_2 = &(denominator);
#line 184 "TypeRuleUnit.cs"
    long long csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 184 "TypeRuleUnit.cs"
    (*(csharp2cuda_temp_2) = csharp2cuda_i64_div(csharp2cuda_temp_3, divisor));
    if (((denominator) < (((long long)(0)))))
    {
        long long* csharp2cuda_temp_4 = &(numerator);
#line 187 "TypeRuleUnit.cs"
        (*(csharp2cuda_temp_4) = csharp2cuda_i64_neg(numerator));
        long long* csharp2cuda_temp_5 = &(denominator);
#line 188 "TypeRuleUnit.cs"
        (*(csharp2cuda_temp_5) = csharp2cuda_i64_neg(denominator));
#line 186 "TypeRuleUnit.cs"
    }
#line 192 "TypeRuleUnit.cs"
    bool csharp2cuda_temp_6;
#line 192 "TypeRuleUnit.cs"
    if (!(((numerator) < (((long long)((-2147483647 - 1)))))))
#line 192 "TypeRuleUnit.cs"
    {
#line 192 "TypeRuleUnit.cs"
        csharp2cuda_temp_6 = ((numerator) > (((long long)(2147483647))));
#line 192 "TypeRuleUnit.cs"
    }
#line 192 "TypeRuleUnit.cs"
    else
#line 192 "TypeRuleUnit.cs"
    {
#line 192 "TypeRuleUnit.cs"
        csharp2cuda_temp_6 = true;
#line 192 "TypeRuleUnit.cs"
    }
#line 192 "TypeRuleUnit.cs"
    bool csharp2cuda_temp_7;
#line 192 "TypeRuleUnit.cs"
    if (!(csharp2cuda_temp_6))
#line 192 "TypeRuleUnit.cs"
    {
#line 192 "TypeRuleUnit.cs"
        csharp2cuda_temp_7 = ((denominator) < (((long long)(1))));
#line 192 "TypeRuleUnit.cs"
    }
#line 192 "TypeRuleUnit.cs"
    else
#line 192 "TypeRuleUnit.cs"
    {
#line 192 "TypeRuleUnit.cs"
        csharp2cuda_temp_7 = true;
#line 192 "TypeRuleUnit.cs"
    }
#line 192 "TypeRuleUnit.cs"
    bool csharp2cuda_temp_8;
#line 192 "TypeRuleUnit.cs"
    if (!(csharp2cuda_temp_7))
#line 192 "TypeRuleUnit.cs"
    {
#line 192 "TypeRuleUnit.cs"
        csharp2cuda_temp_8 = ((denominator) > (((long long)(2147483647))));
#line 192 "TypeRuleUnit.cs"
    }
#line 192 "TypeRuleUnit.cs"
    else
#line 192 "TypeRuleUnit.cs"
    {
#line 192 "TypeRuleUnit.cs"
        csharp2cuda_temp_8 = true;
#line 192 "TypeRuleUnit.cs"
    }
#line 192 "TypeRuleUnit.cs"
    if (csharp2cuda_temp_8)
#line 192 "TypeRuleUnit.cs"
    {
        return 0;
#line 192 "TypeRuleUnit.cs"
    }
#line 194 "TypeRuleUnit.cs"
    if (((numerator) == (((long long)(0)))))
#line 194 "TypeRuleUnit.cs"
    {
        long long* csharp2cuda_temp_9 = &(denominator);
#line 195 "TypeRuleUnit.cs"
        (*(csharp2cuda_temp_9) = ((long long)(1)));
#line 194 "TypeRuleUnit.cs"
    }
#line 196 "TypeRuleUnit.cs"
    cs2cuda_global_namespace_MathBlockTypeRuleModule_SetUnit_9260a5921a632c79(value, dimension, csharp2cuda_i32_from_bits(numerator), csharp2cuda_i32_from_bits(denominator));
    return 1;
#line 181 "TypeRuleUnit.cs"
}

#line 155 "TypeRuleUnit.cs"
__device__ void cs2cuda_global_namespace_MathBlockTypeRuleModule_SetUnit_9260a5921a632c79(MathBlockDeviceType* value, int dimension, int numerator, int denominator)
#line 156 "TypeRuleUnit.cs"
{
    if (((dimension) == (0)))
    {
        int* csharp2cuda_temp_0 = &((value)->unit_numerator0);
#line 159 "TypeRuleUnit.cs"
        (*(csharp2cuda_temp_0) = numerator);
        int* csharp2cuda_temp_1 = &((value)->unit_denominator0);
#line 160 "TypeRuleUnit.cs"
        (*(csharp2cuda_temp_1) = denominator);
#line 158 "TypeRuleUnit.cs"
    }
#line 157 "TypeRuleUnit.cs"
    else
#line 157 "TypeRuleUnit.cs"
    {
#line 162 "TypeRuleUnit.cs"
        if (((dimension) == (1)))
        {
            int* csharp2cuda_temp_2 = &((value)->unit_numerator1);
#line 164 "TypeRuleUnit.cs"
            (*(csharp2cuda_temp_2) = numerator);
            int* csharp2cuda_temp_3 = &((value)->unit_denominator1);
#line 165 "TypeRuleUnit.cs"
            (*(csharp2cuda_temp_3) = denominator);
#line 163 "TypeRuleUnit.cs"
        }
#line 162 "TypeRuleUnit.cs"
        else
#line 162 "TypeRuleUnit.cs"
        {
#line 167 "TypeRuleUnit.cs"
            if (((dimension) == (2)))
            {
                int* csharp2cuda_temp_4 = &((value)->unit_numerator2);
#line 169 "TypeRuleUnit.cs"
                (*(csharp2cuda_temp_4) = numerator);
                int* csharp2cuda_temp_5 = &((value)->unit_denominator2);
#line 170 "TypeRuleUnit.cs"
                (*(csharp2cuda_temp_5) = denominator);
#line 168 "TypeRuleUnit.cs"
            }
#line 167 "TypeRuleUnit.cs"
            else
#line 173 "TypeRuleUnit.cs"
            {
                int* csharp2cuda_temp_6 = &((value)->unit_numerator3);
#line 174 "TypeRuleUnit.cs"
                (*(csharp2cuda_temp_6) = numerator);
                int* csharp2cuda_temp_7 = &((value)->unit_denominator3);
#line 175 "TypeRuleUnit.cs"
                (*(csharp2cuda_temp_7) = denominator);
#line 173 "TypeRuleUnit.cs"
            }
#line 162 "TypeRuleUnit.cs"
        }
#line 157 "TypeRuleUnit.cs"
    }
#line 156 "TypeRuleUnit.cs"
}

#line 144 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_UnitDenominator_ebbd4adaf715b6b5(MathBlockDeviceType* value, int dimension)
#line 145 "TypeRuleUnit.cs"
{
    if (((dimension) == (0)))
#line 146 "TypeRuleUnit.cs"
    {
        return (value)->unit_denominator0;
#line 146 "TypeRuleUnit.cs"
    }
#line 148 "TypeRuleUnit.cs"
    if (((dimension) == (1)))
#line 148 "TypeRuleUnit.cs"
    {
        return (value)->unit_denominator1;
#line 148 "TypeRuleUnit.cs"
    }
#line 150 "TypeRuleUnit.cs"
    if (((dimension) == (2)))
#line 150 "TypeRuleUnit.cs"
    {
        return (value)->unit_denominator2;
#line 150 "TypeRuleUnit.cs"
    }
#line 152 "TypeRuleUnit.cs"
    return (value)->unit_denominator3;
#line 145 "TypeRuleUnit.cs"
}

#line 133 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_UnitNumerator_33ce368a9b11f062(MathBlockDeviceType* value, int dimension)
#line 134 "TypeRuleUnit.cs"
{
    if (((dimension) == (0)))
#line 135 "TypeRuleUnit.cs"
    {
        return (value)->unit_numerator0;
#line 135 "TypeRuleUnit.cs"
    }
#line 137 "TypeRuleUnit.cs"
    if (((dimension) == (1)))
#line 137 "TypeRuleUnit.cs"
    {
        return (value)->unit_numerator1;
#line 137 "TypeRuleUnit.cs"
    }
#line 139 "TypeRuleUnit.cs"
    if (((dimension) == (2)))
#line 139 "TypeRuleUnit.cs"
    {
        return (value)->unit_numerator2;
#line 139 "TypeRuleUnit.cs"
    }
#line 141 "TypeRuleUnit.cs"
    return (value)->unit_numerator3;
#line 134 "TypeRuleUnit.cs"
}

#line 215 "TypeRuleUnit.cs"
__device__ bool cs2cuda_global_namespace_MathBlockTypeRuleModule_UnitsEqual_61fd1d4392d22a54(MathBlockDeviceType* left, MathBlockDeviceType* right)
#line 216 "TypeRuleUnit.cs"
{
    {
#line 217 "TypeRuleUnit.cs"
        int dimension = 0;
#line 217 "TypeRuleUnit.cs"
        while (true)
#line 217 "TypeRuleUnit.cs"
        {
#line 217 "TypeRuleUnit.cs"
            if (!(((dimension) < (4))))
#line 217 "TypeRuleUnit.cs"
                break;
            {
                int csharp2cuda_temp_1 = cs2cuda_global_namespace_MathBlockTypeRuleModule_UnitNumerator_33ce368a9b11f062(left, dimension);
#line 219 "TypeRuleUnit.cs"
                int csharp2cuda_temp_2 = cs2cuda_global_namespace_MathBlockTypeRuleModule_UnitNumerator_33ce368a9b11f062(right, dimension);
#line 219 "TypeRuleUnit.cs"
                bool csharp2cuda_temp_3;
#line 219 "TypeRuleUnit.cs"
                if (!(((csharp2cuda_temp_1) != (csharp2cuda_temp_2))))
#line 219 "TypeRuleUnit.cs"
                {
                    int csharp2cuda_temp_4 = cs2cuda_global_namespace_MathBlockTypeRuleModule_UnitDenominator_ebbd4adaf715b6b5(left, dimension);
#line 220 "TypeRuleUnit.cs"
                    int csharp2cuda_temp_5 = cs2cuda_global_namespace_MathBlockTypeRuleModule_UnitDenominator_ebbd4adaf715b6b5(right, dimension);
#line 219 "TypeRuleUnit.cs"
                    csharp2cuda_temp_3 = ((csharp2cuda_temp_4) != (csharp2cuda_temp_5));
#line 219 "TypeRuleUnit.cs"
                }
#line 219 "TypeRuleUnit.cs"
                else
#line 219 "TypeRuleUnit.cs"
                {
#line 219 "TypeRuleUnit.cs"
                    csharp2cuda_temp_3 = true;
#line 219 "TypeRuleUnit.cs"
                }
#line 219 "TypeRuleUnit.cs"
                if (csharp2cuda_temp_3)
#line 219 "TypeRuleUnit.cs"
                {
#line 221 "TypeRuleUnit.cs"
                    return false;
#line 219 "TypeRuleUnit.cs"
                }
#line 218 "TypeRuleUnit.cs"
            }
#line 217 "TypeRuleUnit.cs"
            int* csharp2cuda_temp_0 = &(dimension);
#line 217 "TypeRuleUnit.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 217 "TypeRuleUnit.cs"
        }
#line 217 "TypeRuleUnit.cs"
    }
#line 223 "TypeRuleUnit.cs"
    return true;
#line 216 "TypeRuleUnit.cs"
}

#line 584 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_WindowFormCore_a7b93bbb0f28ffc4(
    int* row,
    MathBlockDeviceType* inputs,
    int count,
    MathBlockDeviceType* output,
    int skipIndex)
#line 590 "TypeRuleUnit.cs"
{
    int validity = (row)[2];
    int lastRow = (row)[3];
    int seriesMask = (row)[4];
    int source = 5;
    int csharp2cuda_temp_0 = (row)[csharp2cuda_i32_add(source, 1)];
#line 595 "TypeRuleUnit.cs"
    int sourceArity = (row)[csharp2cuda_i32_add(csharp2cuda_i32_add(source, 2), csharp2cuda_temp_0)];
    if (((count) != (csharp2cuda_i32_sub(csharp2cuda_i32_add(sourceArity, 2), validity))))
#line 596 "TypeRuleUnit.cs"
    {
        return 1;
#line 596 "TypeRuleUnit.cs"
    }
#line 598 "TypeRuleUnit.cs"
    int rows = 0;
    int consistent = 1;
    {
#line 600 "TypeRuleUnit.cs"
        int index = 0;
#line 600 "TypeRuleUnit.cs"
        while (true)
#line 600 "TypeRuleUnit.cs"
        {
#line 600 "TypeRuleUnit.cs"
            if (!(((index) < (sourceArity))))
#line 600 "TypeRuleUnit.cs"
                break;
            {
#line 604 "TypeRuleUnit.cs"
                if (((csharp2cuda_i32_and(csharp2cuda_i32_shr(seriesMask, index), 1)) == (0)))
#line 604 "TypeRuleUnit.cs"
                {
                    goto csharp2cuda_for_continue_0;
#line 604 "TypeRuleUnit.cs"
                }
#line 606 "TypeRuleUnit.cs"
                int physicalIndex = cs2cuda_global_namespace_MathBlockTypeRuleModule_InputIndex_2158065b64139691(index, skipIndex);
                int kind = ((inputs)[physicalIndex]).kind;
                bool csharp2cuda_temp_2;
#line 608 "TypeRuleUnit.cs"
                if (((kind) != (4)))
#line 608 "TypeRuleUnit.cs"
                {
#line 608 "TypeRuleUnit.cs"
                    csharp2cuda_temp_2 = ((kind) != (11));
#line 608 "TypeRuleUnit.cs"
                }
#line 608 "TypeRuleUnit.cs"
                else
#line 608 "TypeRuleUnit.cs"
                {
#line 608 "TypeRuleUnit.cs"
                    csharp2cuda_temp_2 = false;
#line 608 "TypeRuleUnit.cs"
                }
#line 608 "TypeRuleUnit.cs"
                if (csharp2cuda_temp_2)
#line 608 "TypeRuleUnit.cs"
                {
                    return 2;
#line 608 "TypeRuleUnit.cs"
                }
#line 610 "TypeRuleUnit.cs"
                int length = ((inputs)[physicalIndex]).rows;
                if (((length) > (0)))
                {
                    if (((rows) == (0)))
#line 613 "TypeRuleUnit.cs"
                    {
                        int* csharp2cuda_temp_3 = &(rows);
#line 614 "TypeRuleUnit.cs"
                        (*(csharp2cuda_temp_3) = length);
#line 613 "TypeRuleUnit.cs"
                    }
#line 613 "TypeRuleUnit.cs"
                    else
#line 613 "TypeRuleUnit.cs"
                    {
#line 615 "TypeRuleUnit.cs"
                        if (((rows) != (length)))
#line 615 "TypeRuleUnit.cs"
                        {
                            int* csharp2cuda_temp_4 = &(consistent);
#line 616 "TypeRuleUnit.cs"
                            (*(csharp2cuda_temp_4) = 0);
#line 615 "TypeRuleUnit.cs"
                        }
#line 613 "TypeRuleUnit.cs"
                    }
#line 612 "TypeRuleUnit.cs"
                }
#line 601 "TypeRuleUnit.cs"
            }
#line 600 "TypeRuleUnit.cs"
            csharp2cuda_for_continue_0:
#line 600 "TypeRuleUnit.cs"
            int* csharp2cuda_temp_1 = &(index);
#line 600 "TypeRuleUnit.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 600 "TypeRuleUnit.cs"
        }
#line 600 "TypeRuleUnit.cs"
    }
#line 619 "TypeRuleUnit.cs"
    if (((consistent) == (0)))
#line 619 "TypeRuleUnit.cs"
    {
        int* csharp2cuda_temp_5 = &(rows);
#line 620 "TypeRuleUnit.cs"
        (*(csharp2cuda_temp_5) = 0);
#line 619 "TypeRuleUnit.cs"
    }
#line 621 "TypeRuleUnit.cs"
    MathBlockDeviceType result = {};
    MathBlockDeviceType* csharp2cuda_temp_6 = &(result);
#line 622 "TypeRuleUnit.cs"
    cs2cuda_global_namespace_MathBlockTypeRuleModule_Clear_b4f1dffbb6be6302(csharp2cuda_temp_6, 0);
    MathBlockDeviceType* csharp2cuda_temp_7 = &(result);
#line 623 "TypeRuleUnit.cs"
    int status = cs2cuda_global_namespace_MathBlockTypeRuleModule_Core_367ffc9d1aef367e(row, source, inputs, sourceArity, csharp2cuda_temp_7, 2, seriesMask, skipIndex);
    if (((status) != (0)))
#line 624 "TypeRuleUnit.cs"
    {
        return status;
#line 624 "TypeRuleUnit.cs"
    }
#line 626 "TypeRuleUnit.cs"
    int expectedKind = 1;
    if (((lastRow) != (0)))
#line 627 "TypeRuleUnit.cs"
    {
        int* csharp2cuda_temp_8 = &(expectedKind);
#line 628 "TypeRuleUnit.cs"
        (*(csharp2cuda_temp_8) = 4);
#line 627 "TypeRuleUnit.cs"
    }
#line 629 "TypeRuleUnit.cs"
    int csharp2cuda_temp_9 = (result).kind;
#line 629 "TypeRuleUnit.cs"
    if (((csharp2cuda_temp_9) != (expectedKind)))
#line 629 "TypeRuleUnit.cs"
    {
        return 2;
#line 629 "TypeRuleUnit.cs"
    }
#line 631 "TypeRuleUnit.cs"
    int widthIndex = sourceArity;
    int fillIndex = csharp2cuda_i32_add(sourceArity, 1);
    if (((skipIndex) >= (0)))
    {
        int* csharp2cuda_temp_10 = &(widthIndex);
#line 635 "TypeRuleUnit.cs"
        (*(csharp2cuda_temp_10) = csharp2cuda_i32_add(sourceArity, 1));
        int* csharp2cuda_temp_11 = &(fillIndex);
#line 636 "TypeRuleUnit.cs"
        (*(csharp2cuda_temp_11) = csharp2cuda_i32_add(sourceArity, 3));
#line 634 "TypeRuleUnit.cs"
    }
#line 638 "TypeRuleUnit.cs"
    MathBlockDeviceType width = (inputs)[widthIndex];
    int csharp2cuda_temp_12 = (width).kind;
#line 639 "TypeRuleUnit.cs"
    if (((csharp2cuda_temp_12) != (1)))
#line 639 "TypeRuleUnit.cs"
    {
        return 2;
#line 639 "TypeRuleUnit.cs"
    }
#line 641 "TypeRuleUnit.cs"
    MathBlockDeviceType* csharp2cuda_temp_13 = &(width);
#line 641 "TypeRuleUnit.cs"
    bool csharp2cuda_temp_14 = cs2cuda_global_namespace_MathBlockTypeRuleModule_IsDimensionless_218062d4a9810326(csharp2cuda_temp_13);
#line 641 "TypeRuleUnit.cs"
    if ((!(csharp2cuda_temp_14)))
#line 641 "TypeRuleUnit.cs"
    {
        return 3;
#line 641 "TypeRuleUnit.cs"
    }
#line 643 "TypeRuleUnit.cs"
    MathBlockDeviceType* csharp2cuda_temp_15 = &(result);
#line 643 "TypeRuleUnit.cs"
    return cs2cuda_global_namespace_MathBlockTypeRuleModule_LiftResult_bbd399c38824e4e5(inputs, csharp2cuda_temp_15, validity, fillIndex, rows, output);
#line 590 "TypeRuleUnit.cs"
}

#line 573 "TypeRuleUnit.cs"
__device__ int cs2cuda_global_namespace_MathBlockTypeRuleModule_WindowForm_697d38b0e4d94f7f(
    int* row,
    MathBlockDeviceType* inputs,
    int count,
    MathBlockDeviceType* output)
#line 578 "TypeRuleUnit.cs"
{
    return cs2cuda_global_namespace_MathBlockTypeRuleModule_WindowFormCore_a7b93bbb0f28ffc4(row, inputs, count, output, -1);
#line 578 "TypeRuleUnit.cs"
}

#line 10 "TypeRuleDeviceUnit.cs"
__device__ void mathblocks_type_resolve(
    const int* signature_row,
    const MathBlockDeviceType* inputs,
    int count,
    MathBlockDeviceType* output)
#line 16 "TypeRuleDeviceUnit.cs"
{
#line 19 "TypeRuleDeviceUnit.cs"
    cs2cuda_global_namespace_MathBlockTypeRuleModule_ResolveStatus_cee4bdaf27ba1fb5(((int*)(((unsigned long long)(signature_row)))), ((MathBlockDeviceType*)(((unsigned long long)(inputs)))), count, output);
#line 16 "TypeRuleDeviceUnit.cs"
}