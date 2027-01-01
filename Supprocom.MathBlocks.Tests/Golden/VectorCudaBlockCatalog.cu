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

#line 170 "VectorModule.cs"
__device__ float mathblocks_compensated_absolute_sum(const float* values, int count);

#line 97 "VectorModule.cs"
__device__ float mathblocks_compensated_product_sum(
    const float* first,
    const float* second,
    int count);

#line 80 "VectorModule.cs"
__device__ float mathblocks_compensated_sum(const float* values, int count);

#line 484 "VectorModule.cs"
__device__ void mathblocks_copy_and_sort(
    const MathBlockSlot* input,
    MathBlockSlot* output);

#line 156 "VectorModule.cs"
__device__ float mathblocks_l2_norm(const float* values, int count);

#line 57 "VectorModule.cs"
__device__ float mathblocks_maximum(float first, float second);

#line 43 "VectorModule.cs"
__device__ float mathblocks_minimum(float first, float second);

#line 71 "VectorModule.cs"
__device__ bool mathblocks_nonnegative_integer(float value, int* result);

#line 517 "VectorModule.cs"
__device__ float mathblocks_quantile(
    const MathBlockSlot* input,
    MathBlockSlot* output,
    float probability);

#line 498 "VectorModule.cs"
__device__ float mathblocks_quantile_values(
    const float* values,
    int count,
    float* sorted,
    float probability);

#line 189 "VectorModule.cs"
__device__ bool mathblocks_result_fits(MathBlockSlot* output, long long count);

#line 163 "VectorModule.cs"
__device__ float mathblocks_root_mean_square(const float* values, int count);

#line 138 "VectorModule.cs"
__device__ float mathblocks_scaled_square_sum(const float* values, int count, float scale);

#line 197 "VectorModule.cs"
__device__ bool mathblocks_set_vector_shape(MathBlockSlot* output, int count, int thread);

#line 426 "VectorModule.cs"
__device__ void mathblocks_sort_copy_values(
    const float* source,
    int count,
    float* sorted);

#line 125 "VectorModule.cs"
__device__ float mathblocks_square_values_scale(const float* values, int count, int high_exponent);

#line 447 "VectorModule.cs"
__device__ void mathblocks_stable_index_order(const float* keys, int count, int* order, int* buffer);

#line 267 "VectorModule.cs"
__device__ int* mathblocks_stable_index_sort(
    const float* values,
    int count,
    int* index_source,
    int* index_target,
    int stride,
    bool descending);

#line 216 "VectorModule.cs"
__device__ float* mathblocks_stable_merge_sort(float* values, float* buffer, int count, bool descending);

#line 344 "VectorModule.cs"
__device__ int* mathblocks_stable_pair_index_sort(
    const float* left_values,
    const float* right_values,
    int count,
    int* index_source,
    int* index_target,
    int stride);

#line 249 "VectorModule.cs"
__device__ void mathblocks_stable_sort_into(
    const float* values,
    int count,
    float* result,
    float* buffer,
    bool descending);

#line 559 "VectorModule.cs"
__device__ bool mathblocks_vector_arg_extreme_value(
    const float* values,
    int count,
    bool maximum,
    float* value);

#line 1290 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output);

#line 536 "VectorModule.cs"
__device__ bool mathblocks_vector_geometric_mean_value(
    const float* values,
    int count,
    float* logarithms,
    float* value);

#line 644 "VectorModule.cs"
__device__ void mathblocks_vector_phase(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int phase,
    int row_start,
    int row_stride);

#line 580 "VectorModule.cs"
__device__ float mathblocks_vector_rank_at(
    const float* values,
    int count,
    int position);

#line 596 "VectorModule.cs"
__device__ void mathblocks_vector_standardize_moments(
    const float* values,
    int count,
    float* mean,
    float* deviation,
    float* scale);

#line 623 "VectorModule.cs"
__device__ void mathblocks_vector_sync(int phase);

#line 170 "VectorModule.cs"
__device__ float mathblocks_compensated_absolute_sum(const float* values, int count)
#line 172 "VectorModule.cs"
{
    float sum = 0.0f;
    float correction = 0.0f;
    {
#line 175 "VectorModule.cs"
        int index = 0;
#line 175 "VectorModule.cs"
        while (true)
#line 175 "VectorModule.cs"
        {
#line 175 "VectorModule.cs"
            if (!(((index) < (count))))
#line 175 "VectorModule.cs"
                break;
            {
                float csharp2cuda_temp_1 = (values)[index];
#line 177 "VectorModule.cs"
                float value = fabsf(csharp2cuda_temp_1);
                float next = __fadd_rn(sum, value);
                float* csharp2cuda_temp_2 = &(correction);
#line 179 "VectorModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 179 "VectorModule.cs"
                float csharp2cuda_temp_4;
#line 179 "VectorModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
#line 179 "VectorModule.cs"
                {
#line 179 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(sum, next), value);
#line 179 "VectorModule.cs"
                }
#line 179 "VectorModule.cs"
                else
#line 179 "VectorModule.cs"
                {
#line 179 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(value, next), sum);
#line 179 "VectorModule.cs"
                }
#line 179 "VectorModule.cs"
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 182 "VectorModule.cs"
                float* csharp2cuda_temp_5 = &(sum);
#line 182 "VectorModule.cs"
                (*(csharp2cuda_temp_5) = next);
#line 176 "VectorModule.cs"
            }
#line 175 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 175 "VectorModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 175 "VectorModule.cs"
        }
#line 175 "VectorModule.cs"
    }
#line 184 "VectorModule.cs"
    return __fadd_rn(sum, correction);
#line 172 "VectorModule.cs"
}

#line 97 "VectorModule.cs"
__device__ float mathblocks_compensated_product_sum(
    const float* first,
    const float* second,
    int count)
#line 102 "VectorModule.cs"
{
    float sum = 0.0f;
    float correction = 0.0f;
    {
#line 105 "VectorModule.cs"
        int index = 0;
#line 105 "VectorModule.cs"
        while (true)
#line 105 "VectorModule.cs"
        {
#line 105 "VectorModule.cs"
            if (!(((index) < (count))))
#line 105 "VectorModule.cs"
                break;
            {
                float csharp2cuda_temp_1 = (first)[index];
#line 107 "VectorModule.cs"
                float csharp2cuda_temp_2 = (second)[index];
#line 107 "VectorModule.cs"
                float value = __fmul_rn(csharp2cuda_temp_1, csharp2cuda_temp_2);
                float next = __fadd_rn(sum, value);
                float* csharp2cuda_temp_3 = &(correction);
#line 109 "VectorModule.cs"
                float csharp2cuda_temp_4 = *(csharp2cuda_temp_3);
#line 109 "VectorModule.cs"
                float csharp2cuda_temp_5;
#line 109 "VectorModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
#line 109 "VectorModule.cs"
                {
#line 109 "VectorModule.cs"
                    csharp2cuda_temp_5 = __fadd_rn(__fsub_rn(sum, next), value);
#line 109 "VectorModule.cs"
                }
#line 109 "VectorModule.cs"
                else
#line 109 "VectorModule.cs"
                {
#line 109 "VectorModule.cs"
                    csharp2cuda_temp_5 = __fadd_rn(__fsub_rn(value, next), sum);
#line 109 "VectorModule.cs"
                }
#line 109 "VectorModule.cs"
                (*(csharp2cuda_temp_3) = __fadd_rn(csharp2cuda_temp_4, csharp2cuda_temp_5));
#line 112 "VectorModule.cs"
                float* csharp2cuda_temp_6 = &(sum);
#line 112 "VectorModule.cs"
                (*(csharp2cuda_temp_6) = next);
#line 106 "VectorModule.cs"
            }
#line 105 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 105 "VectorModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 105 "VectorModule.cs"
        }
#line 105 "VectorModule.cs"
    }
#line 114 "VectorModule.cs"
    return __fadd_rn(sum, correction);
#line 102 "VectorModule.cs"
}

#line 80 "VectorModule.cs"
__device__ float mathblocks_compensated_sum(const float* values, int count)
#line 82 "VectorModule.cs"
{
    float sum = 0.0f;
    float correction = 0.0f;
    {
#line 85 "VectorModule.cs"
        int index = 0;
#line 85 "VectorModule.cs"
        while (true)
#line 85 "VectorModule.cs"
        {
#line 85 "VectorModule.cs"
            if (!(((index) < (count))))
#line 85 "VectorModule.cs"
                break;
            {
                float value = (values)[index];
                float next = __fadd_rn(sum, value);
                float* csharp2cuda_temp_1 = &(correction);
#line 89 "VectorModule.cs"
                float csharp2cuda_temp_2 = *(csharp2cuda_temp_1);
#line 89 "VectorModule.cs"
                float csharp2cuda_temp_3;
#line 89 "VectorModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
#line 89 "VectorModule.cs"
                {
#line 89 "VectorModule.cs"
                    csharp2cuda_temp_3 = __fadd_rn(__fsub_rn(sum, next), value);
#line 89 "VectorModule.cs"
                }
#line 89 "VectorModule.cs"
                else
#line 89 "VectorModule.cs"
                {
#line 89 "VectorModule.cs"
                    csharp2cuda_temp_3 = __fadd_rn(__fsub_rn(value, next), sum);
#line 89 "VectorModule.cs"
                }
#line 89 "VectorModule.cs"
                (*(csharp2cuda_temp_1) = __fadd_rn(csharp2cuda_temp_2, csharp2cuda_temp_3));
#line 92 "VectorModule.cs"
                float* csharp2cuda_temp_4 = &(sum);
#line 92 "VectorModule.cs"
                (*(csharp2cuda_temp_4) = next);
#line 86 "VectorModule.cs"
            }
#line 85 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 85 "VectorModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 85 "VectorModule.cs"
        }
#line 85 "VectorModule.cs"
    }
#line 94 "VectorModule.cs"
    return __fadd_rn(sum, correction);
#line 82 "VectorModule.cs"
}

#line 484 "VectorModule.cs"
__device__ void mathblocks_copy_and_sort(
    const MathBlockSlot* input,
    MathBlockSlot* output)
#line 488 "VectorModule.cs"
{
    unsigned long long csharp2cuda_temp_0 = (output)->scratch_pointer;
#line 489 "VectorModule.cs"
    float* scratch = ((float*)(csharp2cuda_temp_0));
    unsigned long long csharp2cuda_temp_1 = (input)->data_pointer;
#line 490 "VectorModule.cs"
    const float* source = ((float*)(csharp2cuda_temp_1));
    unsigned long long csharp2cuda_temp_2 = (output)->data_pointer;
#line 491 "VectorModule.cs"
    if (((csharp2cuda_temp_2) != (((unsigned long long)(0)))))
#line 491 "VectorModule.cs"
    {
        int csharp2cuda_temp_3 = (input)->count;
#line 492 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_4 = (output)->data_pointer;
#line 492 "VectorModule.cs"
        mathblocks_stable_sort_into(source, csharp2cuda_temp_3, ((float*)(csharp2cuda_temp_4)), scratch, false);
#line 491 "VectorModule.cs"
    }
#line 491 "VectorModule.cs"
    else
#line 491 "VectorModule.cs"
    {
#line 494 "VectorModule.cs"
        int csharp2cuda_temp_5 = (input)->count;
#line 494 "VectorModule.cs"
        int csharp2cuda_temp_6 = (input)->count;
#line 494 "VectorModule.cs"
        mathblocks_stable_sort_into(source, csharp2cuda_temp_5, scratch, csharp2cuda_pointer_add(scratch, csharp2cuda_temp_6), false);
#line 491 "VectorModule.cs"
    }
#line 488 "VectorModule.cs"
}

#line 156 "VectorModule.cs"
__device__ float mathblocks_l2_norm(const float* values, int count)
#line 158 "VectorModule.cs"
{
    float scale = mathblocks_square_values_scale(values, count, 16);
    float csharp2cuda_temp_0 = mathblocks_scaled_square_sum(values, count, scale);
#line 160 "VectorModule.cs"
    return __fdiv_rn(mathblocks_square_root(csharp2cuda_temp_0), scale);
#line 158 "VectorModule.cs"
}

#line 57 "VectorModule.cs"
__device__ float mathblocks_maximum(float first, float second)
#line 59 "VectorModule.cs"
{
    bool csharp2cuda_temp_0;
#line 60 "VectorModule.cs"
    if (!(isnan(first)))
#line 60 "VectorModule.cs"
    {
#line 60 "VectorModule.cs"
        csharp2cuda_temp_0 = isnan(second);
#line 60 "VectorModule.cs"
    }
#line 60 "VectorModule.cs"
    else
#line 60 "VectorModule.cs"
    {
#line 60 "VectorModule.cs"
        csharp2cuda_temp_0 = true;
#line 60 "VectorModule.cs"
    }
#line 60 "VectorModule.cs"
    if (csharp2cuda_temp_0)
#line 60 "VectorModule.cs"
    {
        return mathblocks_quiet_nan();
#line 60 "VectorModule.cs"
    }
#line 62 "VectorModule.cs"
    if (((first) > (second)))
#line 62 "VectorModule.cs"
    {
        return first;
#line 62 "VectorModule.cs"
    }
#line 64 "VectorModule.cs"
    if (((second) > (first)))
#line 64 "VectorModule.cs"
    {
        return second;
#line 64 "VectorModule.cs"
    }
#line 66 "VectorModule.cs"
    if (((first) == (0.0f)))
#line 66 "VectorModule.cs"
    {
        float csharp2cuda_temp_1;
#line 67 "VectorModule.cs"
        if (signbit(((double)(first))))
#line 67 "VectorModule.cs"
        {
#line 67 "VectorModule.cs"
            csharp2cuda_temp_1 = second;
#line 67 "VectorModule.cs"
        }
#line 67 "VectorModule.cs"
        else
#line 67 "VectorModule.cs"
        {
#line 67 "VectorModule.cs"
            csharp2cuda_temp_1 = first;
#line 67 "VectorModule.cs"
        }
#line 67 "VectorModule.cs"
        return csharp2cuda_temp_1;
#line 66 "VectorModule.cs"
    }
#line 68 "VectorModule.cs"
    return first;
#line 59 "VectorModule.cs"
}

#line 43 "VectorModule.cs"
__device__ float mathblocks_minimum(float first, float second)
#line 45 "VectorModule.cs"
{
    bool csharp2cuda_temp_0;
#line 46 "VectorModule.cs"
    if (!(isnan(first)))
#line 46 "VectorModule.cs"
    {
#line 46 "VectorModule.cs"
        csharp2cuda_temp_0 = isnan(second);
#line 46 "VectorModule.cs"
    }
#line 46 "VectorModule.cs"
    else
#line 46 "VectorModule.cs"
    {
#line 46 "VectorModule.cs"
        csharp2cuda_temp_0 = true;
#line 46 "VectorModule.cs"
    }
#line 46 "VectorModule.cs"
    if (csharp2cuda_temp_0)
#line 46 "VectorModule.cs"
    {
        return mathblocks_quiet_nan();
#line 46 "VectorModule.cs"
    }
#line 48 "VectorModule.cs"
    if (((first) < (second)))
#line 48 "VectorModule.cs"
    {
        return first;
#line 48 "VectorModule.cs"
    }
#line 50 "VectorModule.cs"
    if (((second) < (first)))
#line 50 "VectorModule.cs"
    {
        return second;
#line 50 "VectorModule.cs"
    }
#line 52 "VectorModule.cs"
    if (((first) == (0.0f)))
#line 52 "VectorModule.cs"
    {
        float csharp2cuda_temp_1;
#line 53 "VectorModule.cs"
        if (signbit(((double)(first))))
#line 53 "VectorModule.cs"
        {
#line 53 "VectorModule.cs"
            csharp2cuda_temp_1 = first;
#line 53 "VectorModule.cs"
        }
#line 53 "VectorModule.cs"
        else
#line 53 "VectorModule.cs"
        {
#line 53 "VectorModule.cs"
            csharp2cuda_temp_1 = second;
#line 53 "VectorModule.cs"
        }
#line 53 "VectorModule.cs"
        return csharp2cuda_temp_1;
#line 52 "VectorModule.cs"
    }
#line 54 "VectorModule.cs"
    return first;
#line 45 "VectorModule.cs"
}

#line 71 "VectorModule.cs"
__device__ bool mathblocks_nonnegative_integer(float value, int* result)
#line 73 "VectorModule.cs"
{
    bool csharp2cuda_temp_0;
#line 74 "VectorModule.cs"
    if (!(((value) < (0.0f))))
#line 74 "VectorModule.cs"
    {
#line 74 "VectorModule.cs"
        csharp2cuda_temp_0 = ((value) > (2.1474836E+09f));
#line 74 "VectorModule.cs"
    }
#line 74 "VectorModule.cs"
    else
#line 74 "VectorModule.cs"
    {
#line 74 "VectorModule.cs"
        csharp2cuda_temp_0 = true;
#line 74 "VectorModule.cs"
    }
#line 74 "VectorModule.cs"
    bool csharp2cuda_temp_1;
#line 74 "VectorModule.cs"
    if (!(csharp2cuda_temp_0))
#line 74 "VectorModule.cs"
    {
#line 74 "VectorModule.cs"
        csharp2cuda_temp_1 = ((value) != (truncf(value)));
#line 74 "VectorModule.cs"
    }
#line 74 "VectorModule.cs"
    else
#line 74 "VectorModule.cs"
    {
#line 74 "VectorModule.cs"
        csharp2cuda_temp_1 = true;
#line 74 "VectorModule.cs"
    }
#line 74 "VectorModule.cs"
    if (csharp2cuda_temp_1)
#line 74 "VectorModule.cs"
    {
        return false;
#line 74 "VectorModule.cs"
    }
#line 76 "VectorModule.cs"
    int* csharp2cuda_temp_2 = result;
#line 76 "VectorModule.cs"
    (*(csharp2cuda_temp_2) = csharp2cuda_f64_to_i32(value));
    return true;
#line 73 "VectorModule.cs"
}

#line 517 "VectorModule.cs"
__device__ float mathblocks_quantile(
    const MathBlockSlot* input,
    MathBlockSlot* output,
    float probability)
#line 522 "VectorModule.cs"
{
    unsigned long long csharp2cuda_temp_0 = (output)->scratch_pointer;
#line 523 "VectorModule.cs"
    float* sorted = ((float*)(csharp2cuda_temp_0));
    unsigned long long csharp2cuda_temp_1 = (input)->data_pointer;
#line 524 "VectorModule.cs"
    const float* source = ((float*)(csharp2cuda_temp_1));
    int count = (input)->count;
    mathblocks_stable_sort_into(source, count, sorted, csharp2cuda_pointer_add(sorted, count), false);
    if (((count) == (1)))
#line 527 "VectorModule.cs"
    {
        return (sorted)[0];
#line 527 "VectorModule.cs"
    }
#line 529 "VectorModule.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(count, 1))));
    int lower = csharp2cuda_f64_to_i32(floorf(position));
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
    float weight = __fsub_rn(position, ((float)(lower)));
    float csharp2cuda_temp_2 = (sorted)[lower];
#line 533 "VectorModule.cs"
    float csharp2cuda_temp_3 = (sorted)[upper];
#line 533 "VectorModule.cs"
    return __fadd_rn(__fmul_rn(csharp2cuda_temp_2, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_3, weight));
#line 522 "VectorModule.cs"
}

#line 498 "VectorModule.cs"
__device__ float mathblocks_quantile_values(
    const float* values,
    int count,
    float* sorted,
    float probability)
#line 504 "VectorModule.cs"
{
    mathblocks_sort_copy_values(values, count, sorted);
    if (((count) == (1)))
#line 506 "VectorModule.cs"
    {
        return (sorted)[0];
#line 506 "VectorModule.cs"
    }
#line 508 "VectorModule.cs"
    float position = __fmul_rn(probability, ((float)(csharp2cuda_i32_sub(count, 1))));
    int lower = csharp2cuda_f64_to_i32(floorf(position));
    int upper = csharp2cuda_f64_to_i32(ceilf(position));
    float weight = __fsub_rn(position, ((float)(lower)));
    float csharp2cuda_temp_0 = (sorted)[lower];
#line 512 "VectorModule.cs"
    float csharp2cuda_temp_1 = (sorted)[upper];
#line 512 "VectorModule.cs"
    return __fadd_rn(__fmul_rn(csharp2cuda_temp_0, __fsub_rn(1.0f, weight)), __fmul_rn(csharp2cuda_temp_1, weight));
#line 504 "VectorModule.cs"
}

#line 189 "VectorModule.cs"
__device__ bool mathblocks_result_fits(MathBlockSlot* output, long long count)
#line 191 "VectorModule.cs"
{
    bool csharp2cuda_temp_0;
#line 192 "VectorModule.cs"
    if (((count) >= (((long long)(0)))))
#line 192 "VectorModule.cs"
    {
#line 192 "VectorModule.cs"
        int csharp2cuda_temp_1 = (output)->capacity;
#line 192 "VectorModule.cs"
        csharp2cuda_temp_0 = ((count) <= (((long long)(csharp2cuda_temp_1))));
#line 192 "VectorModule.cs"
    }
#line 192 "VectorModule.cs"
    else
#line 192 "VectorModule.cs"
    {
#line 192 "VectorModule.cs"
        csharp2cuda_temp_0 = false;
#line 192 "VectorModule.cs"
    }
#line 192 "VectorModule.cs"
    return csharp2cuda_temp_0;
#line 191 "VectorModule.cs"
}

#line 163 "VectorModule.cs"
__device__ float mathblocks_root_mean_square(const float* values, int count)
#line 165 "VectorModule.cs"
{
    float scale = mathblocks_square_values_scale(values, count, 16);
    float csharp2cuda_temp_0 = mathblocks_scaled_square_sum(values, count, scale);
#line 167 "VectorModule.cs"
    float csharp2cuda_temp_1 = __fdiv_rn(csharp2cuda_temp_0, ((float)(count)));
#line 167 "VectorModule.cs"
    return __fdiv_rn(mathblocks_square_root(csharp2cuda_temp_1), scale);
#line 165 "VectorModule.cs"
}

#line 138 "VectorModule.cs"
__device__ float mathblocks_scaled_square_sum(const float* values, int count, float scale)
#line 140 "VectorModule.cs"
{
    float sum = 0.0f;
    float correction = 0.0f;
    {
#line 143 "VectorModule.cs"
        int index = 0;
#line 143 "VectorModule.cs"
        while (true)
#line 143 "VectorModule.cs"
        {
#line 143 "VectorModule.cs"
            if (!(((index) < (count))))
#line 143 "VectorModule.cs"
                break;
            {
                float csharp2cuda_temp_1 = (values)[index];
#line 145 "VectorModule.cs"
                float scaled = __fmul_rn(csharp2cuda_temp_1, scale);
                float value = __fmul_rn(scaled, scaled);
                float next = __fadd_rn(sum, value);
                float* csharp2cuda_temp_2 = &(correction);
#line 148 "VectorModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 148 "VectorModule.cs"
                float csharp2cuda_temp_4;
#line 148 "VectorModule.cs"
                if (((fabsf(sum)) >= (fabsf(value))))
#line 148 "VectorModule.cs"
                {
#line 148 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(sum, next), value);
#line 148 "VectorModule.cs"
                }
#line 148 "VectorModule.cs"
                else
#line 148 "VectorModule.cs"
                {
#line 148 "VectorModule.cs"
                    csharp2cuda_temp_4 = __fadd_rn(__fsub_rn(value, next), sum);
#line 148 "VectorModule.cs"
                }
#line 148 "VectorModule.cs"
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, csharp2cuda_temp_4));
#line 151 "VectorModule.cs"
                float* csharp2cuda_temp_5 = &(sum);
#line 151 "VectorModule.cs"
                (*(csharp2cuda_temp_5) = next);
#line 144 "VectorModule.cs"
            }
#line 143 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 143 "VectorModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 143 "VectorModule.cs"
        }
#line 143 "VectorModule.cs"
    }
#line 153 "VectorModule.cs"
    return __fadd_rn(sum, correction);
#line 140 "VectorModule.cs"
}

#line 197 "VectorModule.cs"
__device__ bool mathblocks_set_vector_shape(MathBlockSlot* output, int count, int thread)
#line 199 "VectorModule.cs"
{
    bool fits = mathblocks_result_fits(output, ((long long)(count)));
    if (((thread) == (0)))
    {
        int* csharp2cuda_temp_0 = &((output)->rows);
#line 203 "VectorModule.cs"
        (*(csharp2cuda_temp_0) = count);
        int* csharp2cuda_temp_1 = &((output)->count);
#line 204 "VectorModule.cs"
        (*(csharp2cuda_temp_1) = count);
        if ((!(fits)))
#line 205 "VectorModule.cs"
        {
            int* csharp2cuda_temp_2 = &((output)->valid);
#line 206 "VectorModule.cs"
            (*(csharp2cuda_temp_2) = 0);
#line 205 "VectorModule.cs"
        }
#line 202 "VectorModule.cs"
    }
#line 208 "VectorModule.cs"
    return fits;
#line 199 "VectorModule.cs"
}

#line 426 "VectorModule.cs"
__device__ void mathblocks_sort_copy_values(
    const float* source,
    int count,
    float* sorted)
#line 431 "VectorModule.cs"
{
    {
#line 432 "VectorModule.cs"
        int index = 0;
#line 432 "VectorModule.cs"
        while (true)
#line 432 "VectorModule.cs"
        {
#line 432 "VectorModule.cs"
            if (!(((index) < (count))))
#line 432 "VectorModule.cs"
                break;
            {
                float value = (source)[index];
                int position = index;
                while (true)
#line 436 "VectorModule.cs"
                {
#line 436 "VectorModule.cs"
                    bool csharp2cuda_temp_1;
#line 436 "VectorModule.cs"
                    if (((position) > (0)))
#line 436 "VectorModule.cs"
                    {
#line 436 "VectorModule.cs"
                        float csharp2cuda_temp_2 = (sorted)[csharp2cuda_i32_sub(position, 1)];
#line 436 "VectorModule.cs"
                        csharp2cuda_temp_1 = ((csharp2cuda_temp_2) > (value));
#line 436 "VectorModule.cs"
                    }
#line 436 "VectorModule.cs"
                    else
#line 436 "VectorModule.cs"
                    {
#line 436 "VectorModule.cs"
                        csharp2cuda_temp_1 = false;
#line 436 "VectorModule.cs"
                    }
#line 436 "VectorModule.cs"
                    if (!(csharp2cuda_temp_1))
#line 436 "VectorModule.cs"
                        break;
                    {
                        float* csharp2cuda_temp_3 = &((sorted)[position]);
#line 438 "VectorModule.cs"
                        float csharp2cuda_temp_4 = (sorted)[csharp2cuda_i32_sub(position, 1)];
#line 438 "VectorModule.cs"
                        (*(csharp2cuda_temp_3) = csharp2cuda_temp_4);
                        int* csharp2cuda_temp_5 = &(position);
#line 439 "VectorModule.cs"
                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_5));
#line 437 "VectorModule.cs"
                    }
#line 436 "VectorModule.cs"
                }
#line 441 "VectorModule.cs"
                float* csharp2cuda_temp_6 = &((sorted)[position]);
#line 441 "VectorModule.cs"
                (*(csharp2cuda_temp_6) = value);
#line 433 "VectorModule.cs"
            }
#line 432 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 432 "VectorModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 432 "VectorModule.cs"
        }
#line 432 "VectorModule.cs"
    }
#line 431 "VectorModule.cs"
}

#line 125 "VectorModule.cs"
__device__ float mathblocks_square_values_scale(const float* values, int count, int high_exponent)
#line 127 "VectorModule.cs"
{
    float largest = 0.0f;
    {
#line 129 "VectorModule.cs"
        int index = 0;
#line 129 "VectorModule.cs"
        while (true)
#line 129 "VectorModule.cs"
        {
#line 129 "VectorModule.cs"
            if (!(((index) < (count))))
#line 129 "VectorModule.cs"
                break;
            {
                float csharp2cuda_temp_1 = (values)[index];
#line 131 "VectorModule.cs"
                float magnitude = fabsf(csharp2cuda_temp_1);
                float* csharp2cuda_temp_2 = &(largest);
#line 132 "VectorModule.cs"
                float csharp2cuda_temp_3;
#line 132 "VectorModule.cs"
                if (((magnitude) > (largest)))
#line 132 "VectorModule.cs"
                {
#line 132 "VectorModule.cs"
                    csharp2cuda_temp_3 = magnitude;
#line 132 "VectorModule.cs"
                }
#line 132 "VectorModule.cs"
                else
#line 132 "VectorModule.cs"
                {
#line 132 "VectorModule.cs"
                    csharp2cuda_temp_3 = largest;
#line 132 "VectorModule.cs"
                }
#line 132 "VectorModule.cs"
                (*(csharp2cuda_temp_2) = csharp2cuda_temp_3);
#line 130 "VectorModule.cs"
            }
#line 129 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 129 "VectorModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 129 "VectorModule.cs"
        }
#line 129 "VectorModule.cs"
    }
#line 134 "VectorModule.cs"
    return mathblocks_square_scale(largest, high_exponent);
#line 127 "VectorModule.cs"
}

#line 447 "VectorModule.cs"
__device__ void mathblocks_stable_index_order(const float* keys, int count, int* order, int* buffer)
#line 449 "VectorModule.cs"
{
    {
#line 450 "VectorModule.cs"
        int index = 0;
#line 450 "VectorModule.cs"
        while (true)
#line 450 "VectorModule.cs"
        {
#line 450 "VectorModule.cs"
            if (!(((index) < (count))))
#line 450 "VectorModule.cs"
                break;
            int* csharp2cuda_temp_1 = &((order)[index]);
#line 451 "VectorModule.cs"
            (*(csharp2cuda_temp_1) = index);
#line 450 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 450 "VectorModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 450 "VectorModule.cs"
        }
#line 450 "VectorModule.cs"
    }
#line 452 "VectorModule.cs"
    int* source = order;
    int* target = buffer;
    {
#line 454 "VectorModule.cs"
        int width = 1;
#line 454 "VectorModule.cs"
        while (true)
#line 454 "VectorModule.cs"
        {
#line 454 "VectorModule.cs"
            if (!(((width) < (count))))
#line 454 "VectorModule.cs"
                break;
            {
                {
#line 456 "VectorModule.cs"
                    int start = 0;
#line 456 "VectorModule.cs"
                    while (true)
#line 456 "VectorModule.cs"
                    {
#line 456 "VectorModule.cs"
                        if (!(((start) < (count))))
#line 456 "VectorModule.cs"
                            break;
                        {
                            int csharp2cuda_temp_6;
#line 458 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
#line 458 "VectorModule.cs"
                            {
#line 458 "VectorModule.cs"
                                csharp2cuda_temp_6 = csharp2cuda_i32_add(start, width);
#line 458 "VectorModule.cs"
                            }
#line 458 "VectorModule.cs"
                            else
#line 458 "VectorModule.cs"
                            {
#line 458 "VectorModule.cs"
                                csharp2cuda_temp_6 = count;
#line 458 "VectorModule.cs"
                            }
#line 458 "VectorModule.cs"
                            int middle = csharp2cuda_temp_6;
                            int csharp2cuda_temp_7;
#line 459 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
#line 459 "VectorModule.cs"
                            {
#line 459 "VectorModule.cs"
                                csharp2cuda_temp_7 = csharp2cuda_i32_add(middle, width);
#line 459 "VectorModule.cs"
                            }
#line 459 "VectorModule.cs"
                            else
#line 459 "VectorModule.cs"
                            {
#line 459 "VectorModule.cs"
                                csharp2cuda_temp_7 = count;
#line 459 "VectorModule.cs"
                            }
#line 459 "VectorModule.cs"
                            int end = csharp2cuda_temp_7;
                            int left = start;
                            int right = middle;
                            int position = start;
                            while (true)
#line 463 "VectorModule.cs"
                            {
#line 463 "VectorModule.cs"
                                bool csharp2cuda_temp_8;
#line 463 "VectorModule.cs"
                                if (((left) < (middle)))
#line 463 "VectorModule.cs"
                                {
#line 463 "VectorModule.cs"
                                    csharp2cuda_temp_8 = ((right) < (end));
#line 463 "VectorModule.cs"
                                }
#line 463 "VectorModule.cs"
                                else
#line 463 "VectorModule.cs"
                                {
#line 463 "VectorModule.cs"
                                    csharp2cuda_temp_8 = false;
#line 463 "VectorModule.cs"
                                }
#line 463 "VectorModule.cs"
                                if (!(csharp2cuda_temp_8))
#line 463 "VectorModule.cs"
                                    break;
                                {
                                    int csharp2cuda_temp_9 = (source)[right];
#line 465 "VectorModule.cs"
                                    float csharp2cuda_temp_10 = (keys)[csharp2cuda_temp_9];
#line 465 "VectorModule.cs"
                                    int csharp2cuda_temp_11 = (source)[left];
#line 465 "VectorModule.cs"
                                    float csharp2cuda_temp_12 = (keys)[csharp2cuda_temp_11];
#line 465 "VectorModule.cs"
                                    bool take_right = ((csharp2cuda_temp_10) < (csharp2cuda_temp_12));
                                    int* csharp2cuda_temp_13 = &(position);
#line 466 "VectorModule.cs"
                                    int csharp2cuda_temp_14 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_13));
#line 466 "VectorModule.cs"
                                    int* csharp2cuda_temp_15 = &((target)[csharp2cuda_temp_14]);
#line 466 "VectorModule.cs"
                                    int csharp2cuda_temp_16;
#line 466 "VectorModule.cs"
                                    if (take_right)
#line 466 "VectorModule.cs"
                                    {
#line 466 "VectorModule.cs"
                                        int* csharp2cuda_temp_17 = &(right);
#line 466 "VectorModule.cs"
                                        int csharp2cuda_temp_18 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_17));
#line 466 "VectorModule.cs"
                                        csharp2cuda_temp_16 = (source)[csharp2cuda_temp_18];
#line 466 "VectorModule.cs"
                                    }
#line 466 "VectorModule.cs"
                                    else
#line 466 "VectorModule.cs"
                                    {
#line 466 "VectorModule.cs"
                                        int* csharp2cuda_temp_19 = &(left);
#line 466 "VectorModule.cs"
                                        int csharp2cuda_temp_20 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_19));
#line 466 "VectorModule.cs"
                                        csharp2cuda_temp_16 = (source)[csharp2cuda_temp_20];
#line 466 "VectorModule.cs"
                                    }
#line 466 "VectorModule.cs"
                                    (*(csharp2cuda_temp_15) = csharp2cuda_temp_16);
#line 464 "VectorModule.cs"
                                }
#line 463 "VectorModule.cs"
                            }
#line 468 "VectorModule.cs"
                            while (true)
#line 468 "VectorModule.cs"
                            {
#line 468 "VectorModule.cs"
                                if (!(((left) < (middle))))
#line 468 "VectorModule.cs"
                                    break;
                                int* csharp2cuda_temp_21 = &(position);
#line 469 "VectorModule.cs"
                                int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 469 "VectorModule.cs"
                                int* csharp2cuda_temp_23 = &((target)[csharp2cuda_temp_22]);
#line 469 "VectorModule.cs"
                                int* csharp2cuda_temp_24 = &(left);
#line 469 "VectorModule.cs"
                                int csharp2cuda_temp_25 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_24));
#line 469 "VectorModule.cs"
                                int csharp2cuda_temp_26 = (source)[csharp2cuda_temp_25];
#line 469 "VectorModule.cs"
                                (*(csharp2cuda_temp_23) = csharp2cuda_temp_26);
#line 468 "VectorModule.cs"
                            }
#line 470 "VectorModule.cs"
                            while (true)
#line 470 "VectorModule.cs"
                            {
#line 470 "VectorModule.cs"
                                if (!(((right) < (end))))
#line 470 "VectorModule.cs"
                                    break;
                                int* csharp2cuda_temp_27 = &(position);
#line 471 "VectorModule.cs"
                                int csharp2cuda_temp_28 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 471 "VectorModule.cs"
                                int* csharp2cuda_temp_29 = &((target)[csharp2cuda_temp_28]);
#line 471 "VectorModule.cs"
                                int* csharp2cuda_temp_30 = &(right);
#line 471 "VectorModule.cs"
                                int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 471 "VectorModule.cs"
                                int csharp2cuda_temp_32 = (source)[csharp2cuda_temp_31];
#line 471 "VectorModule.cs"
                                (*(csharp2cuda_temp_29) = csharp2cuda_temp_32);
#line 470 "VectorModule.cs"
                            }
#line 457 "VectorModule.cs"
                        }
#line 456 "VectorModule.cs"
                        int* csharp2cuda_temp_4 = &(start);
#line 456 "VectorModule.cs"
                        int csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 456 "VectorModule.cs"
                        (*(csharp2cuda_temp_4) = csharp2cuda_i32_add(csharp2cuda_temp_5, csharp2cuda_i32_add(width, width)));
#line 456 "VectorModule.cs"
                    }
#line 456 "VectorModule.cs"
                }
#line 473 "VectorModule.cs"
                int* sorted = target;
                int** csharp2cuda_temp_33 = &(target);
#line 474 "VectorModule.cs"
                (*(csharp2cuda_temp_33) = source);
                int** csharp2cuda_temp_34 = &(source);
#line 475 "VectorModule.cs"
                (*(csharp2cuda_temp_34) = sorted);
#line 455 "VectorModule.cs"
            }
#line 454 "VectorModule.cs"
            int* csharp2cuda_temp_2 = &(width);
#line 454 "VectorModule.cs"
            int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 454 "VectorModule.cs"
            (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, width));
#line 454 "VectorModule.cs"
        }
#line 454 "VectorModule.cs"
    }
#line 477 "VectorModule.cs"
    if (((((void*)(source))) != (((void*)(order)))))
#line 477 "VectorModule.cs"
    {
        {
#line 478 "VectorModule.cs"
            int index = 0;
#line 478 "VectorModule.cs"
            while (true)
#line 478 "VectorModule.cs"
            {
#line 478 "VectorModule.cs"
                if (!(((index) < (count))))
#line 478 "VectorModule.cs"
                    break;
                int* csharp2cuda_temp_36 = &((order)[index]);
#line 479 "VectorModule.cs"
                int csharp2cuda_temp_37 = (source)[index];
#line 479 "VectorModule.cs"
                (*(csharp2cuda_temp_36) = csharp2cuda_temp_37);
#line 478 "VectorModule.cs"
                int* csharp2cuda_temp_35 = &(index);
#line 478 "VectorModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
#line 478 "VectorModule.cs"
            }
#line 478 "VectorModule.cs"
        }
#line 477 "VectorModule.cs"
    }
#line 449 "VectorModule.cs"
}

#line 267 "VectorModule.cs"
__device__ int* mathblocks_stable_index_sort(
    const float* values,
    int count,
    int* index_source,
    int* index_target,
    int stride,
    bool descending)
#line 275 "VectorModule.cs"
{
    if (((count) <= (0)))
#line 276 "VectorModule.cs"
    {
        return index_source;
#line 276 "VectorModule.cs"
    }
#line 278 "VectorModule.cs"
    const int run_width = 8;
    {
#line 279 "VectorModule.cs"
        int chunk_start = 0;
#line 279 "VectorModule.cs"
        while (true)
#line 279 "VectorModule.cs"
        {
#line 279 "VectorModule.cs"
            if (!(((chunk_start) < (count))))
#line 279 "VectorModule.cs"
                break;
            {
                int csharp2cuda_temp_2;
#line 281 "VectorModule.cs"
                if (((csharp2cuda_i32_sub(count, chunk_start)) < (run_width)))
#line 281 "VectorModule.cs"
                {
#line 281 "VectorModule.cs"
                    csharp2cuda_temp_2 = count;
#line 281 "VectorModule.cs"
                }
#line 281 "VectorModule.cs"
                else
#line 281 "VectorModule.cs"
                {
#line 281 "VectorModule.cs"
                    csharp2cuda_temp_2 = csharp2cuda_i32_add(chunk_start, run_width);
#line 281 "VectorModule.cs"
                }
#line 281 "VectorModule.cs"
                int chunk_end = csharp2cuda_temp_2;
                int* csharp2cuda_temp_3 = &((index_source)[csharp2cuda_i32_mul(chunk_start, stride)]);
#line 282 "VectorModule.cs"
                (*(csharp2cuda_temp_3) = chunk_start);
                {
#line 283 "VectorModule.cs"
                    int index = csharp2cuda_i32_add(chunk_start, 1);
#line 283 "VectorModule.cs"
                    while (true)
#line 283 "VectorModule.cs"
                    {
#line 283 "VectorModule.cs"
                        if (!(((index) < (chunk_end))))
#line 283 "VectorModule.cs"
                            break;
                        {
                            float current = (values)[index];
                            int position = index;
                            while (true)
#line 287 "VectorModule.cs"
                            {
#line 287 "VectorModule.cs"
                                if (!(((position) > (chunk_start))))
#line 287 "VectorModule.cs"
                                    break;
                                {
                                    int previous_index = (index_source)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
                                    bool csharp2cuda_temp_5;
#line 290 "VectorModule.cs"
                                    if (descending)
#line 290 "VectorModule.cs"
                                    {
#line 290 "VectorModule.cs"
                                        float csharp2cuda_temp_6 = (values)[previous_index];
#line 290 "VectorModule.cs"
                                        csharp2cuda_temp_5 = ((current) > (csharp2cuda_temp_6));
#line 290 "VectorModule.cs"
                                    }
#line 290 "VectorModule.cs"
                                    else
#line 290 "VectorModule.cs"
                                    {
#line 290 "VectorModule.cs"
                                        float csharp2cuda_temp_7 = (values)[previous_index];
#line 290 "VectorModule.cs"
                                        csharp2cuda_temp_5 = ((current) < (csharp2cuda_temp_7));
#line 290 "VectorModule.cs"
                                    }
#line 290 "VectorModule.cs"
                                    bool precedes = csharp2cuda_temp_5;
                                    if ((!(precedes)))
#line 291 "VectorModule.cs"
                                    {
                                        break;
#line 291 "VectorModule.cs"
                                    }
#line 293 "VectorModule.cs"
                                    int* csharp2cuda_temp_8 = &((index_source)[csharp2cuda_i32_mul(position, stride)]);
#line 293 "VectorModule.cs"
                                    (*(csharp2cuda_temp_8) = previous_index);
                                    int* csharp2cuda_temp_9 = &(position);
#line 294 "VectorModule.cs"
                                    csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_9));
#line 288 "VectorModule.cs"
                                }
#line 287 "VectorModule.cs"
                            }
#line 296 "VectorModule.cs"
                            int* csharp2cuda_temp_10 = &((index_source)[csharp2cuda_i32_mul(position, stride)]);
#line 296 "VectorModule.cs"
                            (*(csharp2cuda_temp_10) = index);
#line 284 "VectorModule.cs"
                        }
#line 283 "VectorModule.cs"
                        int* csharp2cuda_temp_4 = &(index);
#line 283 "VectorModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
#line 283 "VectorModule.cs"
                    }
#line 283 "VectorModule.cs"
                }
#line 280 "VectorModule.cs"
            }
#line 279 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(chunk_start);
#line 279 "VectorModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 279 "VectorModule.cs"
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, run_width));
#line 279 "VectorModule.cs"
        }
#line 279 "VectorModule.cs"
    }
#line 299 "VectorModule.cs"
    if (((count) <= (run_width)))
#line 299 "VectorModule.cs"
    {
        return index_source;
#line 299 "VectorModule.cs"
    }
#line 301 "VectorModule.cs"
    int* source = index_source;
    int* target = index_target;
    {
#line 303 "VectorModule.cs"
        int width = run_width;
#line 303 "VectorModule.cs"
        while (true)
#line 303 "VectorModule.cs"
        {
            {
                int start = 0;
                while (true)
#line 306 "VectorModule.cs"
                {
#line 306 "VectorModule.cs"
                    if (!(((start) < (count))))
#line 306 "VectorModule.cs"
                        break;
                    {
                        int remaining = csharp2cuda_i32_sub(count, start);
                        int csharp2cuda_temp_13;
#line 309 "VectorModule.cs"
                        if (((width) < (remaining)))
#line 309 "VectorModule.cs"
                        {
#line 309 "VectorModule.cs"
                            csharp2cuda_temp_13 = csharp2cuda_i32_add(start, width);
#line 309 "VectorModule.cs"
                        }
#line 309 "VectorModule.cs"
                        else
#line 309 "VectorModule.cs"
                        {
#line 309 "VectorModule.cs"
                            csharp2cuda_temp_13 = count;
#line 309 "VectorModule.cs"
                        }
#line 309 "VectorModule.cs"
                        int middle = csharp2cuda_temp_13;
                        int csharp2cuda_temp_14;
#line 310 "VectorModule.cs"
                        if (((width) > (csharp2cuda_i32_sub(2147483647, width))))
#line 310 "VectorModule.cs"
                        {
#line 310 "VectorModule.cs"
                            csharp2cuda_temp_14 = 2147483647;
#line 310 "VectorModule.cs"
                        }
#line 310 "VectorModule.cs"
                        else
#line 310 "VectorModule.cs"
                        {
#line 310 "VectorModule.cs"
                            csharp2cuda_temp_14 = csharp2cuda_i32_add(width, width);
#line 310 "VectorModule.cs"
                        }
#line 310 "VectorModule.cs"
                        int pair_width = csharp2cuda_temp_14;
                        int csharp2cuda_temp_15;
#line 311 "VectorModule.cs"
                        if (((pair_width) < (remaining)))
#line 311 "VectorModule.cs"
                        {
#line 311 "VectorModule.cs"
                            csharp2cuda_temp_15 = csharp2cuda_i32_add(start, pair_width);
#line 311 "VectorModule.cs"
                        }
#line 311 "VectorModule.cs"
                        else
#line 311 "VectorModule.cs"
                        {
#line 311 "VectorModule.cs"
                            csharp2cuda_temp_15 = count;
#line 311 "VectorModule.cs"
                        }
#line 311 "VectorModule.cs"
                        int end = csharp2cuda_temp_15;
                        int left = start;
                        int right = middle;
                        int position = start;
                        while (true)
#line 315 "VectorModule.cs"
                        {
#line 315 "VectorModule.cs"
                            bool csharp2cuda_temp_16;
#line 315 "VectorModule.cs"
                            if (((left) < (middle)))
#line 315 "VectorModule.cs"
                            {
#line 315 "VectorModule.cs"
                                csharp2cuda_temp_16 = ((right) < (end));
#line 315 "VectorModule.cs"
                            }
#line 315 "VectorModule.cs"
                            else
#line 315 "VectorModule.cs"
                            {
#line 315 "VectorModule.cs"
                                csharp2cuda_temp_16 = false;
#line 315 "VectorModule.cs"
                            }
#line 315 "VectorModule.cs"
                            if (!(csharp2cuda_temp_16))
#line 315 "VectorModule.cs"
                                break;
                            {
                                int left_index = (source)[csharp2cuda_i32_mul(left, stride)];
                                int right_index = (source)[csharp2cuda_i32_mul(right, stride)];
                                bool csharp2cuda_temp_17;
#line 319 "VectorModule.cs"
                                if (descending)
#line 319 "VectorModule.cs"
                                {
                                    float csharp2cuda_temp_18 = (values)[right_index];
#line 320 "VectorModule.cs"
                                    float csharp2cuda_temp_19 = (values)[left_index];
#line 319 "VectorModule.cs"
                                    csharp2cuda_temp_17 = ((csharp2cuda_temp_18) > (csharp2cuda_temp_19));
#line 319 "VectorModule.cs"
                                }
#line 319 "VectorModule.cs"
                                else
#line 319 "VectorModule.cs"
                                {
#line 321 "VectorModule.cs"
                                    float csharp2cuda_temp_20 = (values)[right_index];
#line 321 "VectorModule.cs"
                                    float csharp2cuda_temp_21 = (values)[left_index];
#line 319 "VectorModule.cs"
                                    csharp2cuda_temp_17 = ((csharp2cuda_temp_20) < (csharp2cuda_temp_21));
#line 319 "VectorModule.cs"
                                }
#line 319 "VectorModule.cs"
                                bool take_right = csharp2cuda_temp_17;
#line 322 "VectorModule.cs"
                                int* csharp2cuda_temp_22 = &(position);
#line 322 "VectorModule.cs"
                                int csharp2cuda_temp_23 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_22));
#line 322 "VectorModule.cs"
                                int* csharp2cuda_temp_24 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_23, stride)]);
#line 322 "VectorModule.cs"
                                int csharp2cuda_temp_25;
#line 322 "VectorModule.cs"
                                if (take_right)
#line 322 "VectorModule.cs"
                                {
                                    int* csharp2cuda_temp_26 = &(right);
#line 323 "VectorModule.cs"
                                    int csharp2cuda_temp_27 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_26));
#line 322 "VectorModule.cs"
                                    csharp2cuda_temp_25 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_27, stride)];
#line 322 "VectorModule.cs"
                                }
#line 322 "VectorModule.cs"
                                else
#line 322 "VectorModule.cs"
                                {
#line 324 "VectorModule.cs"
                                    int* csharp2cuda_temp_28 = &(left);
#line 324 "VectorModule.cs"
                                    int csharp2cuda_temp_29 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_28));
#line 322 "VectorModule.cs"
                                    csharp2cuda_temp_25 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_29, stride)];
#line 322 "VectorModule.cs"
                                }
#line 322 "VectorModule.cs"
                                (*(csharp2cuda_temp_24) = csharp2cuda_temp_25);
#line 316 "VectorModule.cs"
                            }
#line 315 "VectorModule.cs"
                        }
#line 326 "VectorModule.cs"
                        while (true)
#line 326 "VectorModule.cs"
                        {
#line 326 "VectorModule.cs"
                            if (!(((left) < (middle))))
#line 326 "VectorModule.cs"
                                break;
                            int* csharp2cuda_temp_30 = &(position);
#line 327 "VectorModule.cs"
                            int csharp2cuda_temp_31 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_30));
#line 327 "VectorModule.cs"
                            int* csharp2cuda_temp_32 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_31, stride)]);
#line 327 "VectorModule.cs"
                            int* csharp2cuda_temp_33 = &(left);
#line 327 "VectorModule.cs"
                            int csharp2cuda_temp_34 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_33));
#line 327 "VectorModule.cs"
                            int csharp2cuda_temp_35 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_34, stride)];
#line 327 "VectorModule.cs"
                            (*(csharp2cuda_temp_32) = csharp2cuda_temp_35);
#line 326 "VectorModule.cs"
                        }
#line 328 "VectorModule.cs"
                        while (true)
#line 328 "VectorModule.cs"
                        {
#line 328 "VectorModule.cs"
                            if (!(((right) < (end))))
#line 328 "VectorModule.cs"
                                break;
                            int* csharp2cuda_temp_36 = &(position);
#line 329 "VectorModule.cs"
                            int csharp2cuda_temp_37 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_36));
#line 329 "VectorModule.cs"
                            int* csharp2cuda_temp_38 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_37, stride)]);
#line 329 "VectorModule.cs"
                            int* csharp2cuda_temp_39 = &(right);
#line 329 "VectorModule.cs"
                            int csharp2cuda_temp_40 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_39));
#line 329 "VectorModule.cs"
                            int csharp2cuda_temp_41 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_40, stride)];
#line 329 "VectorModule.cs"
                            (*(csharp2cuda_temp_38) = csharp2cuda_temp_41);
#line 328 "VectorModule.cs"
                        }
#line 330 "VectorModule.cs"
                        int* csharp2cuda_temp_42 = &(start);
#line 330 "VectorModule.cs"
                        (*(csharp2cuda_temp_42) = end);
#line 307 "VectorModule.cs"
                    }
#line 306 "VectorModule.cs"
                }
#line 332 "VectorModule.cs"
                int* sorted = target;
                int** csharp2cuda_temp_43 = &(target);
#line 333 "VectorModule.cs"
                (*(csharp2cuda_temp_43) = source);
                int** csharp2cuda_temp_44 = &(source);
#line 334 "VectorModule.cs"
                (*(csharp2cuda_temp_44) = sorted);
                if (((width) >= (csharp2cuda_i32_sub(count, width))))
#line 335 "VectorModule.cs"
                {
                    break;
#line 335 "VectorModule.cs"
                }
#line 304 "VectorModule.cs"
            }
#line 303 "VectorModule.cs"
            int* csharp2cuda_temp_11 = &(width);
#line 303 "VectorModule.cs"
            int csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
#line 303 "VectorModule.cs"
            (*(csharp2cuda_temp_11) = csharp2cuda_i32_add(csharp2cuda_temp_12, width));
#line 303 "VectorModule.cs"
        }
#line 303 "VectorModule.cs"
    }
#line 338 "VectorModule.cs"
    return source;
#line 275 "VectorModule.cs"
}

#line 216 "VectorModule.cs"
__device__ float* mathblocks_stable_merge_sort(float* values, float* buffer, int count, bool descending)
#line 218 "VectorModule.cs"
{
    float* source = values;
    float* target = buffer;
    {
#line 221 "VectorModule.cs"
        int width = 1;
#line 221 "VectorModule.cs"
        while (true)
#line 221 "VectorModule.cs"
        {
#line 221 "VectorModule.cs"
            if (!(((width) < (count))))
#line 221 "VectorModule.cs"
                break;
            {
                {
#line 223 "VectorModule.cs"
                    int start = 0;
#line 223 "VectorModule.cs"
                    while (true)
#line 223 "VectorModule.cs"
                    {
#line 223 "VectorModule.cs"
                        if (!(((start) < (count))))
#line 223 "VectorModule.cs"
                            break;
                        {
                            int csharp2cuda_temp_4;
#line 225 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(start, width)) < (count)))
#line 225 "VectorModule.cs"
                            {
#line 225 "VectorModule.cs"
                                csharp2cuda_temp_4 = csharp2cuda_i32_add(start, width);
#line 225 "VectorModule.cs"
                            }
#line 225 "VectorModule.cs"
                            else
#line 225 "VectorModule.cs"
                            {
#line 225 "VectorModule.cs"
                                csharp2cuda_temp_4 = count;
#line 225 "VectorModule.cs"
                            }
#line 225 "VectorModule.cs"
                            int middle = csharp2cuda_temp_4;
                            int csharp2cuda_temp_5;
#line 226 "VectorModule.cs"
                            if (((csharp2cuda_i32_add(middle, width)) < (count)))
#line 226 "VectorModule.cs"
                            {
#line 226 "VectorModule.cs"
                                csharp2cuda_temp_5 = csharp2cuda_i32_add(middle, width);
#line 226 "VectorModule.cs"
                            }
#line 226 "VectorModule.cs"
                            else
#line 226 "VectorModule.cs"
                            {
#line 226 "VectorModule.cs"
                                csharp2cuda_temp_5 = count;
#line 226 "VectorModule.cs"
                            }
#line 226 "VectorModule.cs"
                            int end = csharp2cuda_temp_5;
                            int left = start;
                            int right = middle;
                            int position = start;
                            while (true)
#line 230 "VectorModule.cs"
                            {
#line 230 "VectorModule.cs"
                                bool csharp2cuda_temp_6;
#line 230 "VectorModule.cs"
                                if (((left) < (middle)))
#line 230 "VectorModule.cs"
                                {
#line 230 "VectorModule.cs"
                                    csharp2cuda_temp_6 = ((right) < (end));
#line 230 "VectorModule.cs"
                                }
#line 230 "VectorModule.cs"
                                else
#line 230 "VectorModule.cs"
                                {
#line 230 "VectorModule.cs"
                                    csharp2cuda_temp_6 = false;
#line 230 "VectorModule.cs"
                                }
#line 230 "VectorModule.cs"
                                if (!(csharp2cuda_temp_6))
#line 230 "VectorModule.cs"
                                    break;
                                {
                                    bool csharp2cuda_temp_7;
#line 232 "VectorModule.cs"
                                    if (descending)
#line 232 "VectorModule.cs"
                                    {
#line 232 "VectorModule.cs"
                                        float csharp2cuda_temp_8 = (source)[right];
#line 232 "VectorModule.cs"
                                        float csharp2cuda_temp_9 = (source)[left];
#line 232 "VectorModule.cs"
                                        csharp2cuda_temp_7 = ((csharp2cuda_temp_8) > (csharp2cuda_temp_9));
#line 232 "VectorModule.cs"
                                    }
#line 232 "VectorModule.cs"
                                    else
#line 232 "VectorModule.cs"
                                    {
#line 232 "VectorModule.cs"
                                        float csharp2cuda_temp_10 = (source)[right];
#line 232 "VectorModule.cs"
                                        float csharp2cuda_temp_11 = (source)[left];
#line 232 "VectorModule.cs"
                                        csharp2cuda_temp_7 = ((csharp2cuda_temp_10) < (csharp2cuda_temp_11));
#line 232 "VectorModule.cs"
                                    }
#line 232 "VectorModule.cs"
                                    bool take_right = csharp2cuda_temp_7;
                                    int* csharp2cuda_temp_12 = &(position);
#line 233 "VectorModule.cs"
                                    int csharp2cuda_temp_13 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_12));
#line 233 "VectorModule.cs"
                                    float* csharp2cuda_temp_14 = &((target)[csharp2cuda_temp_13]);
#line 233 "VectorModule.cs"
                                    float csharp2cuda_temp_15;
#line 233 "VectorModule.cs"
                                    if (take_right)
#line 233 "VectorModule.cs"
                                    {
#line 233 "VectorModule.cs"
                                        int* csharp2cuda_temp_16 = &(right);
#line 233 "VectorModule.cs"
                                        int csharp2cuda_temp_17 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_16));
#line 233 "VectorModule.cs"
                                        csharp2cuda_temp_15 = (source)[csharp2cuda_temp_17];
#line 233 "VectorModule.cs"
                                    }
#line 233 "VectorModule.cs"
                                    else
#line 233 "VectorModule.cs"
                                    {
#line 233 "VectorModule.cs"
                                        int* csharp2cuda_temp_18 = &(left);
#line 233 "VectorModule.cs"
                                        int csharp2cuda_temp_19 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_18));
#line 233 "VectorModule.cs"
                                        csharp2cuda_temp_15 = (source)[csharp2cuda_temp_19];
#line 233 "VectorModule.cs"
                                    }
#line 233 "VectorModule.cs"
                                    (*(csharp2cuda_temp_14) = csharp2cuda_temp_15);
#line 231 "VectorModule.cs"
                                }
#line 230 "VectorModule.cs"
                            }
#line 235 "VectorModule.cs"
                            while (true)
#line 235 "VectorModule.cs"
                            {
#line 235 "VectorModule.cs"
                                if (!(((left) < (middle))))
#line 235 "VectorModule.cs"
                                    break;
                                int* csharp2cuda_temp_20 = &(position);
#line 236 "VectorModule.cs"
                                int csharp2cuda_temp_21 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_20));
#line 236 "VectorModule.cs"
                                float* csharp2cuda_temp_22 = &((target)[csharp2cuda_temp_21]);
#line 236 "VectorModule.cs"
                                int* csharp2cuda_temp_23 = &(left);
#line 236 "VectorModule.cs"
                                int csharp2cuda_temp_24 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_23));
#line 236 "VectorModule.cs"
                                float csharp2cuda_temp_25 = (source)[csharp2cuda_temp_24];
#line 236 "VectorModule.cs"
                                (*(csharp2cuda_temp_22) = csharp2cuda_temp_25);
#line 235 "VectorModule.cs"
                            }
#line 237 "VectorModule.cs"
                            while (true)
#line 237 "VectorModule.cs"
                            {
#line 237 "VectorModule.cs"
                                if (!(((right) < (end))))
#line 237 "VectorModule.cs"
                                    break;
                                int* csharp2cuda_temp_26 = &(position);
#line 238 "VectorModule.cs"
                                int csharp2cuda_temp_27 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_26));
#line 238 "VectorModule.cs"
                                float* csharp2cuda_temp_28 = &((target)[csharp2cuda_temp_27]);
#line 238 "VectorModule.cs"
                                int* csharp2cuda_temp_29 = &(right);
#line 238 "VectorModule.cs"
                                int csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
#line 238 "VectorModule.cs"
                                float csharp2cuda_temp_31 = (source)[csharp2cuda_temp_30];
#line 238 "VectorModule.cs"
                                (*(csharp2cuda_temp_28) = csharp2cuda_temp_31);
#line 237 "VectorModule.cs"
                            }
#line 224 "VectorModule.cs"
                        }
#line 223 "VectorModule.cs"
                        int* csharp2cuda_temp_2 = &(start);
#line 223 "VectorModule.cs"
                        int csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 223 "VectorModule.cs"
                        (*(csharp2cuda_temp_2) = csharp2cuda_i32_add(csharp2cuda_temp_3, csharp2cuda_i32_add(width, width)));
#line 223 "VectorModule.cs"
                    }
#line 223 "VectorModule.cs"
                }
#line 240 "VectorModule.cs"
                float* sorted = target;
                float** csharp2cuda_temp_32 = &(target);
#line 241 "VectorModule.cs"
                (*(csharp2cuda_temp_32) = source);
                float** csharp2cuda_temp_33 = &(source);
#line 242 "VectorModule.cs"
                (*(csharp2cuda_temp_33) = sorted);
#line 222 "VectorModule.cs"
            }
#line 221 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(width);
#line 221 "VectorModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 221 "VectorModule.cs"
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, width));
#line 221 "VectorModule.cs"
        }
#line 221 "VectorModule.cs"
    }
#line 244 "VectorModule.cs"
    return source;
#line 218 "VectorModule.cs"
}

#line 344 "VectorModule.cs"
__device__ int* mathblocks_stable_pair_index_sort(
    const float* left_values,
    const float* right_values,
    int count,
    int* index_source,
    int* index_target,
    int stride)
#line 352 "VectorModule.cs"
{
    if (((count) <= (0)))
#line 353 "VectorModule.cs"
    {
        return index_source;
#line 353 "VectorModule.cs"
    }
#line 355 "VectorModule.cs"
    const int run_width = 8;
    {
#line 356 "VectorModule.cs"
        int chunk_start = 0;
#line 356 "VectorModule.cs"
        while (true)
#line 356 "VectorModule.cs"
        {
#line 356 "VectorModule.cs"
            if (!(((chunk_start) < (count))))
#line 356 "VectorModule.cs"
                break;
            {
                int csharp2cuda_temp_2;
#line 358 "VectorModule.cs"
                if (((csharp2cuda_i32_sub(count, chunk_start)) < (run_width)))
#line 358 "VectorModule.cs"
                {
#line 358 "VectorModule.cs"
                    csharp2cuda_temp_2 = count;
#line 358 "VectorModule.cs"
                }
#line 358 "VectorModule.cs"
                else
#line 358 "VectorModule.cs"
                {
#line 358 "VectorModule.cs"
                    csharp2cuda_temp_2 = csharp2cuda_i32_add(chunk_start, run_width);
#line 358 "VectorModule.cs"
                }
#line 358 "VectorModule.cs"
                int chunk_end = csharp2cuda_temp_2;
                int* csharp2cuda_temp_3 = &((index_source)[csharp2cuda_i32_mul(chunk_start, stride)]);
#line 359 "VectorModule.cs"
                (*(csharp2cuda_temp_3) = chunk_start);
                {
#line 360 "VectorModule.cs"
                    int index = csharp2cuda_i32_add(chunk_start, 1);
#line 360 "VectorModule.cs"
                    while (true)
#line 360 "VectorModule.cs"
                    {
#line 360 "VectorModule.cs"
                        if (!(((index) < (chunk_end))))
#line 360 "VectorModule.cs"
                            break;
                        {
                            float current_x = (left_values)[index];
                            float current_y = (right_values)[index];
                            int position = index;
                            while (true)
#line 365 "VectorModule.cs"
                            {
#line 365 "VectorModule.cs"
                                if (!(((position) > (chunk_start))))
#line 365 "VectorModule.cs"
                                    break;
                                {
                                    int previous_index = (index_source)[csharp2cuda_i32_mul(csharp2cuda_i32_sub(position, 1), stride)];
                                    float previous_x = (left_values)[previous_index];
                                    bool csharp2cuda_temp_5;
#line 369 "VectorModule.cs"
                                    if (!(((current_x) < (previous_x))))
#line 369 "VectorModule.cs"
                                    {
#line 369 "VectorModule.cs"
                                        bool csharp2cuda_temp_6;
#line 369 "VectorModule.cs"
                                        if (((current_x) == (previous_x)))
#line 369 "VectorModule.cs"
                                        {
#line 369 "VectorModule.cs"
                                            float csharp2cuda_temp_7 = (right_values)[previous_index];
#line 369 "VectorModule.cs"
                                            csharp2cuda_temp_6 = ((current_y) < (csharp2cuda_temp_7));
#line 369 "VectorModule.cs"
                                        }
#line 369 "VectorModule.cs"
                                        else
#line 369 "VectorModule.cs"
                                        {
#line 369 "VectorModule.cs"
                                            csharp2cuda_temp_6 = false;
#line 369 "VectorModule.cs"
                                        }
#line 369 "VectorModule.cs"
                                        csharp2cuda_temp_5 = csharp2cuda_temp_6;
#line 369 "VectorModule.cs"
                                    }
#line 369 "VectorModule.cs"
                                    else
#line 369 "VectorModule.cs"
                                    {
#line 369 "VectorModule.cs"
                                        csharp2cuda_temp_5 = true;
#line 369 "VectorModule.cs"
                                    }
#line 369 "VectorModule.cs"
                                    if (csharp2cuda_temp_5)
                                    {
                                        int* csharp2cuda_temp_8 = &((index_source)[csharp2cuda_i32_mul(position, stride)]);
#line 371 "VectorModule.cs"
                                        (*(csharp2cuda_temp_8) = previous_index);
                                        int* csharp2cuda_temp_9 = &(position);
#line 372 "VectorModule.cs"
                                        csharp2cuda_i32_post_decrement(*(csharp2cuda_temp_9));
#line 370 "VectorModule.cs"
                                    }
#line 369 "VectorModule.cs"
                                    else
#line 375 "VectorModule.cs"
                                    {
                                        break;
#line 375 "VectorModule.cs"
                                    }
#line 366 "VectorModule.cs"
                                }
#line 365 "VectorModule.cs"
                            }
#line 379 "VectorModule.cs"
                            int* csharp2cuda_temp_10 = &((index_source)[csharp2cuda_i32_mul(position, stride)]);
#line 379 "VectorModule.cs"
                            (*(csharp2cuda_temp_10) = index);
#line 361 "VectorModule.cs"
                        }
#line 360 "VectorModule.cs"
                        int* csharp2cuda_temp_4 = &(index);
#line 360 "VectorModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_4));
#line 360 "VectorModule.cs"
                    }
#line 360 "VectorModule.cs"
                }
#line 357 "VectorModule.cs"
            }
#line 356 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(chunk_start);
#line 356 "VectorModule.cs"
            int csharp2cuda_temp_1 = *(csharp2cuda_temp_0);
#line 356 "VectorModule.cs"
            (*(csharp2cuda_temp_0) = csharp2cuda_i32_add(csharp2cuda_temp_1, run_width));
#line 356 "VectorModule.cs"
        }
#line 356 "VectorModule.cs"
    }
#line 382 "VectorModule.cs"
    if (((count) <= (run_width)))
#line 382 "VectorModule.cs"
    {
        return index_source;
#line 382 "VectorModule.cs"
    }
#line 384 "VectorModule.cs"
    int* source = index_source;
    int* target = index_target;
    {
#line 386 "VectorModule.cs"
        int width = run_width;
#line 386 "VectorModule.cs"
        while (true)
#line 386 "VectorModule.cs"
        {
            {
                int start = 0;
                while (true)
#line 389 "VectorModule.cs"
                {
#line 389 "VectorModule.cs"
                    if (!(((start) < (count))))
#line 389 "VectorModule.cs"
                        break;
                    {
                        int remaining = csharp2cuda_i32_sub(count, start);
                        int csharp2cuda_temp_13;
#line 392 "VectorModule.cs"
                        if (((width) < (remaining)))
#line 392 "VectorModule.cs"
                        {
#line 392 "VectorModule.cs"
                            csharp2cuda_temp_13 = csharp2cuda_i32_add(start, width);
#line 392 "VectorModule.cs"
                        }
#line 392 "VectorModule.cs"
                        else
#line 392 "VectorModule.cs"
                        {
#line 392 "VectorModule.cs"
                            csharp2cuda_temp_13 = count;
#line 392 "VectorModule.cs"
                        }
#line 392 "VectorModule.cs"
                        int middle = csharp2cuda_temp_13;
                        int csharp2cuda_temp_14;
#line 393 "VectorModule.cs"
                        if (((width) > (csharp2cuda_i32_sub(2147483647, width))))
#line 393 "VectorModule.cs"
                        {
#line 393 "VectorModule.cs"
                            csharp2cuda_temp_14 = 2147483647;
#line 393 "VectorModule.cs"
                        }
#line 393 "VectorModule.cs"
                        else
#line 393 "VectorModule.cs"
                        {
#line 393 "VectorModule.cs"
                            csharp2cuda_temp_14 = csharp2cuda_i32_add(width, width);
#line 393 "VectorModule.cs"
                        }
#line 393 "VectorModule.cs"
                        int pair_width = csharp2cuda_temp_14;
                        int csharp2cuda_temp_15;
#line 394 "VectorModule.cs"
                        if (((pair_width) < (remaining)))
#line 394 "VectorModule.cs"
                        {
#line 394 "VectorModule.cs"
                            csharp2cuda_temp_15 = csharp2cuda_i32_add(start, pair_width);
#line 394 "VectorModule.cs"
                        }
#line 394 "VectorModule.cs"
                        else
#line 394 "VectorModule.cs"
                        {
#line 394 "VectorModule.cs"
                            csharp2cuda_temp_15 = count;
#line 394 "VectorModule.cs"
                        }
#line 394 "VectorModule.cs"
                        int end = csharp2cuda_temp_15;
                        int left = start;
                        int right = middle;
                        int position = start;
                        while (true)
#line 398 "VectorModule.cs"
                        {
#line 398 "VectorModule.cs"
                            bool csharp2cuda_temp_16;
#line 398 "VectorModule.cs"
                            if (((left) < (middle)))
#line 398 "VectorModule.cs"
                            {
#line 398 "VectorModule.cs"
                                csharp2cuda_temp_16 = ((right) < (end));
#line 398 "VectorModule.cs"
                            }
#line 398 "VectorModule.cs"
                            else
#line 398 "VectorModule.cs"
                            {
#line 398 "VectorModule.cs"
                                csharp2cuda_temp_16 = false;
#line 398 "VectorModule.cs"
                            }
#line 398 "VectorModule.cs"
                            if (!(csharp2cuda_temp_16))
#line 398 "VectorModule.cs"
                                break;
                            {
                                int left_index = (source)[csharp2cuda_i32_mul(left, stride)];
                                int right_index = (source)[csharp2cuda_i32_mul(right, stride)];
                                float left_x = (left_values)[left_index];
                                float right_x = (left_values)[right_index];
                                bool csharp2cuda_temp_17;
#line 404 "VectorModule.cs"
                                if (!(((right_x) < (left_x))))
#line 404 "VectorModule.cs"
                                {
                                    bool csharp2cuda_temp_18;
#line 405 "VectorModule.cs"
                                    if (((right_x) == (left_x)))
#line 405 "VectorModule.cs"
                                    {
#line 405 "VectorModule.cs"
                                        float csharp2cuda_temp_19 = (right_values)[right_index];
#line 405 "VectorModule.cs"
                                        float csharp2cuda_temp_20 = (right_values)[left_index];
#line 405 "VectorModule.cs"
                                        csharp2cuda_temp_18 = ((csharp2cuda_temp_19) < (csharp2cuda_temp_20));
#line 405 "VectorModule.cs"
                                    }
#line 405 "VectorModule.cs"
                                    else
#line 405 "VectorModule.cs"
                                    {
#line 405 "VectorModule.cs"
                                        csharp2cuda_temp_18 = false;
#line 405 "VectorModule.cs"
                                    }
#line 404 "VectorModule.cs"
                                    csharp2cuda_temp_17 = csharp2cuda_temp_18;
#line 404 "VectorModule.cs"
                                }
#line 404 "VectorModule.cs"
                                else
#line 404 "VectorModule.cs"
                                {
#line 404 "VectorModule.cs"
                                    csharp2cuda_temp_17 = true;
#line 404 "VectorModule.cs"
                                }
#line 404 "VectorModule.cs"
                                bool take_right = csharp2cuda_temp_17;
#line 406 "VectorModule.cs"
                                int* csharp2cuda_temp_21 = &(position);
#line 406 "VectorModule.cs"
                                int csharp2cuda_temp_22 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_21));
#line 406 "VectorModule.cs"
                                int* csharp2cuda_temp_23 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_22, stride)]);
#line 406 "VectorModule.cs"
                                int csharp2cuda_temp_24;
#line 406 "VectorModule.cs"
                                if (take_right)
#line 406 "VectorModule.cs"
                                {
                                    int* csharp2cuda_temp_25 = &(right);
#line 407 "VectorModule.cs"
                                    int csharp2cuda_temp_26 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_25));
#line 406 "VectorModule.cs"
                                    csharp2cuda_temp_24 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_26, stride)];
#line 406 "VectorModule.cs"
                                }
#line 406 "VectorModule.cs"
                                else
#line 406 "VectorModule.cs"
                                {
#line 408 "VectorModule.cs"
                                    int* csharp2cuda_temp_27 = &(left);
#line 408 "VectorModule.cs"
                                    int csharp2cuda_temp_28 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_27));
#line 406 "VectorModule.cs"
                                    csharp2cuda_temp_24 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_28, stride)];
#line 406 "VectorModule.cs"
                                }
#line 406 "VectorModule.cs"
                                (*(csharp2cuda_temp_23) = csharp2cuda_temp_24);
#line 399 "VectorModule.cs"
                            }
#line 398 "VectorModule.cs"
                        }
#line 410 "VectorModule.cs"
                        while (true)
#line 410 "VectorModule.cs"
                        {
#line 410 "VectorModule.cs"
                            if (!(((left) < (middle))))
#line 410 "VectorModule.cs"
                                break;
                            int* csharp2cuda_temp_29 = &(position);
#line 411 "VectorModule.cs"
                            int csharp2cuda_temp_30 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_29));
#line 411 "VectorModule.cs"
                            int* csharp2cuda_temp_31 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_30, stride)]);
#line 411 "VectorModule.cs"
                            int* csharp2cuda_temp_32 = &(left);
#line 411 "VectorModule.cs"
                            int csharp2cuda_temp_33 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_32));
#line 411 "VectorModule.cs"
                            int csharp2cuda_temp_34 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_33, stride)];
#line 411 "VectorModule.cs"
                            (*(csharp2cuda_temp_31) = csharp2cuda_temp_34);
#line 410 "VectorModule.cs"
                        }
#line 412 "VectorModule.cs"
                        while (true)
#line 412 "VectorModule.cs"
                        {
#line 412 "VectorModule.cs"
                            if (!(((right) < (end))))
#line 412 "VectorModule.cs"
                                break;
                            int* csharp2cuda_temp_35 = &(position);
#line 413 "VectorModule.cs"
                            int csharp2cuda_temp_36 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_35));
#line 413 "VectorModule.cs"
                            int* csharp2cuda_temp_37 = &((target)[csharp2cuda_i32_mul(csharp2cuda_temp_36, stride)]);
#line 413 "VectorModule.cs"
                            int* csharp2cuda_temp_38 = &(right);
#line 413 "VectorModule.cs"
                            int csharp2cuda_temp_39 = csharp2cuda_i32_post_increment(*(csharp2cuda_temp_38));
#line 413 "VectorModule.cs"
                            int csharp2cuda_temp_40 = (source)[csharp2cuda_i32_mul(csharp2cuda_temp_39, stride)];
#line 413 "VectorModule.cs"
                            (*(csharp2cuda_temp_37) = csharp2cuda_temp_40);
#line 412 "VectorModule.cs"
                        }
#line 414 "VectorModule.cs"
                        int* csharp2cuda_temp_41 = &(start);
#line 414 "VectorModule.cs"
                        (*(csharp2cuda_temp_41) = end);
#line 390 "VectorModule.cs"
                    }
#line 389 "VectorModule.cs"
                }
#line 416 "VectorModule.cs"
                int* sorted = target;
                int** csharp2cuda_temp_42 = &(target);
#line 417 "VectorModule.cs"
                (*(csharp2cuda_temp_42) = source);
                int** csharp2cuda_temp_43 = &(source);
#line 418 "VectorModule.cs"
                (*(csharp2cuda_temp_43) = sorted);
                if (((width) >= (csharp2cuda_i32_sub(count, width))))
#line 419 "VectorModule.cs"
                {
                    break;
#line 419 "VectorModule.cs"
                }
#line 387 "VectorModule.cs"
            }
#line 386 "VectorModule.cs"
            int* csharp2cuda_temp_11 = &(width);
#line 386 "VectorModule.cs"
            int csharp2cuda_temp_12 = *(csharp2cuda_temp_11);
#line 386 "VectorModule.cs"
            (*(csharp2cuda_temp_11) = csharp2cuda_i32_add(csharp2cuda_temp_12, width));
#line 386 "VectorModule.cs"
        }
#line 386 "VectorModule.cs"
    }
#line 422 "VectorModule.cs"
    return source;
#line 352 "VectorModule.cs"
}

#line 249 "VectorModule.cs"
__device__ void mathblocks_stable_sort_into(
    const float* values,
    int count,
    float* result,
    float* buffer,
    bool descending)
#line 256 "VectorModule.cs"
{
    {
#line 257 "VectorModule.cs"
        int index = 0;
#line 257 "VectorModule.cs"
        while (true)
#line 257 "VectorModule.cs"
        {
#line 257 "VectorModule.cs"
            if (!(((index) < (count))))
#line 257 "VectorModule.cs"
                break;
            float* csharp2cuda_temp_1 = &((result)[index]);
#line 258 "VectorModule.cs"
            float csharp2cuda_temp_2 = (values)[index];
#line 258 "VectorModule.cs"
            (*(csharp2cuda_temp_1) = csharp2cuda_temp_2);
#line 257 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 257 "VectorModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 257 "VectorModule.cs"
        }
#line 257 "VectorModule.cs"
    }
#line 259 "VectorModule.cs"
    float* sorted = mathblocks_stable_merge_sort(result, buffer, count, descending);
    if (((((void*)(sorted))) != (((void*)(result)))))
#line 260 "VectorModule.cs"
    {
        {
#line 261 "VectorModule.cs"
            int index = 0;
#line 261 "VectorModule.cs"
            while (true)
#line 261 "VectorModule.cs"
            {
#line 261 "VectorModule.cs"
                if (!(((index) < (count))))
#line 261 "VectorModule.cs"
                    break;
                float* csharp2cuda_temp_4 = &((result)[index]);
#line 262 "VectorModule.cs"
                float csharp2cuda_temp_5 = (sorted)[index];
#line 262 "VectorModule.cs"
                (*(csharp2cuda_temp_4) = csharp2cuda_temp_5);
#line 261 "VectorModule.cs"
                int* csharp2cuda_temp_3 = &(index);
#line 261 "VectorModule.cs"
                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
#line 261 "VectorModule.cs"
            }
#line 261 "VectorModule.cs"
        }
#line 260 "VectorModule.cs"
    }
#line 256 "VectorModule.cs"
}

#line 559 "VectorModule.cs"
__device__ bool mathblocks_vector_arg_extreme_value(
    const float* values,
    int count,
    bool maximum,
    float* value)
#line 565 "VectorModule.cs"
{
#line 567 "VectorModule.cs"
    if (((count) <= (0)))
    {
        float* csharp2cuda_temp_0 = value;
#line 569 "VectorModule.cs"
        (*(csharp2cuda_temp_0) = 0.0f);
        return true;
#line 568 "VectorModule.cs"
    }
#line 572 "VectorModule.cs"
    int selected = 0;
    {
#line 573 "VectorModule.cs"
        int index = 1;
#line 573 "VectorModule.cs"
        while (true)
#line 573 "VectorModule.cs"
        {
#line 573 "VectorModule.cs"
            if (!(((index) < (count))))
#line 573 "VectorModule.cs"
                break;
            bool csharp2cuda_temp_2;
#line 574 "VectorModule.cs"
            if (maximum)
#line 574 "VectorModule.cs"
            {
#line 574 "VectorModule.cs"
                float csharp2cuda_temp_3 = (values)[index];
#line 574 "VectorModule.cs"
                float csharp2cuda_temp_4 = (values)[selected];
#line 574 "VectorModule.cs"
                csharp2cuda_temp_2 = ((csharp2cuda_temp_3) > (csharp2cuda_temp_4));
#line 574 "VectorModule.cs"
            }
#line 574 "VectorModule.cs"
            else
#line 574 "VectorModule.cs"
            {
#line 574 "VectorModule.cs"
                float csharp2cuda_temp_5 = (values)[index];
#line 574 "VectorModule.cs"
                float csharp2cuda_temp_6 = (values)[selected];
#line 574 "VectorModule.cs"
                csharp2cuda_temp_2 = ((csharp2cuda_temp_5) < (csharp2cuda_temp_6));
#line 574 "VectorModule.cs"
            }
#line 574 "VectorModule.cs"
            if (csharp2cuda_temp_2)
#line 574 "VectorModule.cs"
            {
#line 574 "VectorModule.cs"
                int* csharp2cuda_temp_7 = &(selected);
#line 574 "VectorModule.cs"
                (*(csharp2cuda_temp_7) = index);
#line 574 "VectorModule.cs"
            }
#line 573 "VectorModule.cs"
            int* csharp2cuda_temp_1 = &(index);
#line 573 "VectorModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_1));
#line 573 "VectorModule.cs"
        }
#line 573 "VectorModule.cs"
    }
#line 575 "VectorModule.cs"
    float* csharp2cuda_temp_8 = value;
#line 575 "VectorModule.cs"
    (*(csharp2cuda_temp_8) = ((float)(selected)));
    return true;
#line 565 "VectorModule.cs"
}

#line 1290 "VectorModule.cs"
__device__ void mathblocks_vector_dispatch(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output)
#line 1296 "VectorModule.cs"
{
    int csharp2cuda_temp_0 = threadIdx.x;
#line 1297 "VectorModule.cs"
    mathblocks_vector_phase(opcode, inputs, input_count, output, 0, csharp2cuda_temp_0, blockDim.x);
#line 1296 "VectorModule.cs"
}

#line 536 "VectorModule.cs"
__device__ bool mathblocks_vector_geometric_mean_value(
    const float* values,
    int count,
    float* logarithms,
    float* value)
#line 542 "VectorModule.cs"
{
    if (((count) <= (0)))
#line 543 "VectorModule.cs"
    {
        return false;
#line 543 "VectorModule.cs"
    }
#line 545 "VectorModule.cs"
    bool finite = true;
    {
#line 546 "VectorModule.cs"
        int index = 0;
#line 546 "VectorModule.cs"
        while (true)
#line 546 "VectorModule.cs"
        {
#line 546 "VectorModule.cs"
            if (!(((index) < (count))))
#line 546 "VectorModule.cs"
                break;
            {
                float* csharp2cuda_temp_1 = &((logarithms)[index]);
#line 548 "VectorModule.cs"
                float csharp2cuda_temp_2 = (values)[index];
#line 548 "VectorModule.cs"
                (*(csharp2cuda_temp_1) = mathblocks_natural_logarithm(csharp2cuda_temp_2));
                float csharp2cuda_temp_3 = (logarithms)[index];
#line 549 "VectorModule.cs"
                if ((!(isfinite(csharp2cuda_temp_3))))
#line 549 "VectorModule.cs"
                {
                    bool* csharp2cuda_temp_4 = &(finite);
#line 550 "VectorModule.cs"
                    (*(csharp2cuda_temp_4) = false);
#line 549 "VectorModule.cs"
                }
#line 547 "VectorModule.cs"
            }
#line 546 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 546 "VectorModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 546 "VectorModule.cs"
        }
#line 546 "VectorModule.cs"
    }
#line 552 "VectorModule.cs"
    if ((!(finite)))
#line 552 "VectorModule.cs"
    {
        return false;
#line 552 "VectorModule.cs"
    }
#line 554 "VectorModule.cs"
    float* csharp2cuda_temp_5 = value;
#line 554 "VectorModule.cs"
    float csharp2cuda_temp_6 = mathblocks_compensated_sum(logarithms, count);
#line 554 "VectorModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(csharp2cuda_temp_6, ((float)(count)));
#line 554 "VectorModule.cs"
    (*(csharp2cuda_temp_5) = mathblocks_exponential(csharp2cuda_temp_7));
    float csharp2cuda_temp_8 = *(value);
#line 555 "VectorModule.cs"
    return isfinite(csharp2cuda_temp_8);
#line 542 "VectorModule.cs"
}

#line 644 "VectorModule.cs"
__device__ void mathblocks_vector_phase(
    int opcode,
    MathBlockSlot** inputs,
    int input_count,
    MathBlockSlot* output,
    int phase,
    int row_start,
    int row_stride)
#line 653 "VectorModule.cs"
{
#line 659 "VectorModule.cs"
    bool csharp2cuda_temp_0;
#line 659 "VectorModule.cs"
    if (!(((phase) == (0))))
#line 659 "VectorModule.cs"
    {
#line 659 "VectorModule.cs"
        csharp2cuda_temp_0 = ((phase) == (1));
#line 659 "VectorModule.cs"
    }
#line 659 "VectorModule.cs"
    else
#line 659 "VectorModule.cs"
    {
#line 659 "VectorModule.cs"
        csharp2cuda_temp_0 = true;
#line 659 "VectorModule.cs"
    }
#line 659 "VectorModule.cs"
    int csharp2cuda_temp_1;
#line 659 "VectorModule.cs"
    if (csharp2cuda_temp_0)
#line 659 "VectorModule.cs"
    {
#line 659 "VectorModule.cs"
        csharp2cuda_temp_1 = threadIdx.x;
#line 659 "VectorModule.cs"
    }
#line 659 "VectorModule.cs"
    else
#line 659 "VectorModule.cs"
    {
#line 659 "VectorModule.cs"
        csharp2cuda_temp_1 = csharp2cuda_i32_neg(1);
#line 659 "VectorModule.cs"
    }
#line 659 "VectorModule.cs"
    int thread = csharp2cuda_temp_1;
    int row = row_start;
    int threads = row_stride;
    MathBlockSlot* csharp2cuda_temp_2;
#line 662 "VectorModule.cs"
    if (((input_count) > (0)))
#line 662 "VectorModule.cs"
    {
#line 662 "VectorModule.cs"
        csharp2cuda_temp_2 = (inputs)[0];
#line 662 "VectorModule.cs"
    }
#line 662 "VectorModule.cs"
    else
#line 662 "VectorModule.cs"
    {
#line 662 "VectorModule.cs"
        csharp2cuda_temp_2 = ((MathBlockSlot*)(nullptr));
#line 662 "VectorModule.cs"
    }
#line 662 "VectorModule.cs"
    const MathBlockSlot* first = csharp2cuda_temp_2;
    MathBlockSlot* csharp2cuda_temp_3;
#line 663 "VectorModule.cs"
    if (((input_count) > (1)))
#line 663 "VectorModule.cs"
    {
#line 663 "VectorModule.cs"
        csharp2cuda_temp_3 = (inputs)[1];
#line 663 "VectorModule.cs"
    }
#line 663 "VectorModule.cs"
    else
#line 663 "VectorModule.cs"
    {
#line 663 "VectorModule.cs"
        csharp2cuda_temp_3 = ((MathBlockSlot*)(nullptr));
#line 663 "VectorModule.cs"
    }
#line 663 "VectorModule.cs"
    const MathBlockSlot* second = csharp2cuda_temp_3;
    MathBlockSlot* csharp2cuda_temp_4;
#line 664 "VectorModule.cs"
    if (((input_count) > (2)))
#line 664 "VectorModule.cs"
    {
#line 664 "VectorModule.cs"
        csharp2cuda_temp_4 = (inputs)[2];
#line 664 "VectorModule.cs"
    }
#line 664 "VectorModule.cs"
    else
#line 664 "VectorModule.cs"
    {
#line 664 "VectorModule.cs"
        csharp2cuda_temp_4 = ((MathBlockSlot*)(nullptr));
#line 664 "VectorModule.cs"
    }
#line 664 "VectorModule.cs"
    const MathBlockSlot* third = csharp2cuda_temp_4;
#line 666 "VectorModule.cs"
    if (((thread) == (0)))
    {
        float* csharp2cuda_temp_5 = &((output)->scalar_value);
#line 668 "VectorModule.cs"
        (*(csharp2cuda_temp_5) = 0.0f);
        int* csharp2cuda_temp_6 = &((output)->boolean_value);
#line 669 "VectorModule.cs"
        (*(csharp2cuda_temp_6) = 0);
        int* csharp2cuda_temp_7 = &((output)->rows);
#line 670 "VectorModule.cs"
        (*(csharp2cuda_temp_7) = 0);
        int* csharp2cuda_temp_8 = &((output)->count);
#line 671 "VectorModule.cs"
        (*(csharp2cuda_temp_8) = 0);
        int* csharp2cuda_temp_9 = &((output)->valid);
#line 672 "VectorModule.cs"
        bool csharp2cuda_temp_10;
#line 672 "VectorModule.cs"
        if (!(((((void*)(first))) == (((void*)(nullptr))))))
#line 672 "VectorModule.cs"
        {
#line 672 "VectorModule.cs"
            csharp2cuda_temp_10 = (first)->valid;
#line 672 "VectorModule.cs"
        }
#line 672 "VectorModule.cs"
        else
#line 672 "VectorModule.cs"
        {
#line 672 "VectorModule.cs"
            csharp2cuda_temp_10 = true;
#line 672 "VectorModule.cs"
        }
#line 672 "VectorModule.cs"
        (*(csharp2cuda_temp_9) = csharp2cuda_temp_10);
        if (((((void*)(second))) != (((void*)(nullptr)))))
#line 673 "VectorModule.cs"
        {
            int* csharp2cuda_temp_11 = &((output)->valid);
#line 674 "VectorModule.cs"
            bool csharp2cuda_temp_12 = (output)->valid;
#line 674 "VectorModule.cs"
            bool csharp2cuda_temp_13;
#line 674 "VectorModule.cs"
            if (csharp2cuda_temp_12)
#line 674 "VectorModule.cs"
            {
#line 674 "VectorModule.cs"
                csharp2cuda_temp_13 = (second)->valid;
#line 674 "VectorModule.cs"
            }
#line 674 "VectorModule.cs"
            else
#line 674 "VectorModule.cs"
            {
#line 674 "VectorModule.cs"
                csharp2cuda_temp_13 = false;
#line 674 "VectorModule.cs"
            }
#line 674 "VectorModule.cs"
            (*(csharp2cuda_temp_11) = csharp2cuda_temp_13);
#line 673 "VectorModule.cs"
        }
#line 675 "VectorModule.cs"
        if (((((void*)(third))) != (((void*)(nullptr)))))
#line 675 "VectorModule.cs"
        {
            int* csharp2cuda_temp_14 = &((output)->valid);
#line 676 "VectorModule.cs"
            bool csharp2cuda_temp_15 = (output)->valid;
#line 676 "VectorModule.cs"
            bool csharp2cuda_temp_16;
#line 676 "VectorModule.cs"
            if (csharp2cuda_temp_15)
#line 676 "VectorModule.cs"
            {
#line 676 "VectorModule.cs"
                csharp2cuda_temp_16 = (third)->valid;
#line 676 "VectorModule.cs"
            }
#line 676 "VectorModule.cs"
            else
#line 676 "VectorModule.cs"
            {
#line 676 "VectorModule.cs"
                csharp2cuda_temp_16 = false;
#line 676 "VectorModule.cs"
            }
#line 676 "VectorModule.cs"
            (*(csharp2cuda_temp_14) = csharp2cuda_temp_16);
#line 675 "VectorModule.cs"
        }
#line 667 "VectorModule.cs"
    }
#line 678 "VectorModule.cs"
    mathblocks_vector_sync(phase);
    bool csharp2cuda_temp_17 = (output)->valid;
#line 679 "VectorModule.cs"
    if ((!(csharp2cuda_temp_17)))
#line 679 "VectorModule.cs"
    {
        return;
#line 679 "VectorModule.cs"
    }
#line 684 "VectorModule.cs"
    int csharp2cuda_temp_18;
#line 684 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
#line 684 "VectorModule.cs"
    {
#line 684 "VectorModule.cs"
        csharp2cuda_temp_18 = 0;
#line 684 "VectorModule.cs"
    }
#line 684 "VectorModule.cs"
    else
#line 684 "VectorModule.cs"
    {
#line 684 "VectorModule.cs"
        csharp2cuda_temp_18 = (first)->count;
#line 684 "VectorModule.cs"
    }
#line 684 "VectorModule.cs"
    int first_count = csharp2cuda_temp_18;
    int csharp2cuda_temp_19;
#line 685 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
#line 685 "VectorModule.cs"
    {
#line 685 "VectorModule.cs"
        csharp2cuda_temp_19 = 0;
#line 685 "VectorModule.cs"
    }
#line 685 "VectorModule.cs"
    else
#line 685 "VectorModule.cs"
    {
#line 685 "VectorModule.cs"
        csharp2cuda_temp_19 = (second)->count;
#line 685 "VectorModule.cs"
    }
#line 685 "VectorModule.cs"
    int second_count = csharp2cuda_temp_19;
    float csharp2cuda_temp_20;
#line 686 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
#line 686 "VectorModule.cs"
    {
#line 686 "VectorModule.cs"
        csharp2cuda_temp_20 = 0.0f;
#line 686 "VectorModule.cs"
    }
#line 686 "VectorModule.cs"
    else
#line 686 "VectorModule.cs"
    {
#line 686 "VectorModule.cs"
        csharp2cuda_temp_20 = (first)->scalar_value;
#line 686 "VectorModule.cs"
    }
#line 686 "VectorModule.cs"
    float first_scalar = csharp2cuda_temp_20;
    float csharp2cuda_temp_21;
#line 687 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
#line 687 "VectorModule.cs"
    {
#line 687 "VectorModule.cs"
        csharp2cuda_temp_21 = 0.0f;
#line 687 "VectorModule.cs"
    }
#line 687 "VectorModule.cs"
    else
#line 687 "VectorModule.cs"
    {
#line 687 "VectorModule.cs"
        csharp2cuda_temp_21 = (second)->scalar_value;
#line 687 "VectorModule.cs"
    }
#line 687 "VectorModule.cs"
    float second_scalar = csharp2cuda_temp_21;
    float* csharp2cuda_temp_22;
#line 688 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
#line 688 "VectorModule.cs"
    {
#line 688 "VectorModule.cs"
        csharp2cuda_temp_22 = ((float*)(nullptr));
#line 688 "VectorModule.cs"
    }
#line 688 "VectorModule.cs"
    else
#line 688 "VectorModule.cs"
    {
#line 688 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_23 = (first)->data_pointer;
#line 688 "VectorModule.cs"
        csharp2cuda_temp_22 = ((float*)(csharp2cuda_temp_23));
#line 688 "VectorModule.cs"
    }
#line 688 "VectorModule.cs"
    const float* a = csharp2cuda_temp_22;
    float* csharp2cuda_temp_24;
#line 689 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
#line 689 "VectorModule.cs"
    {
#line 689 "VectorModule.cs"
        csharp2cuda_temp_24 = ((float*)(nullptr));
#line 689 "VectorModule.cs"
    }
#line 689 "VectorModule.cs"
    else
#line 689 "VectorModule.cs"
    {
#line 689 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_25 = (second)->data_pointer;
#line 689 "VectorModule.cs"
        csharp2cuda_temp_24 = ((float*)(csharp2cuda_temp_25));
#line 689 "VectorModule.cs"
    }
#line 689 "VectorModule.cs"
    const float* b = csharp2cuda_temp_24;
    float* csharp2cuda_temp_26;
#line 690 "VectorModule.cs"
    if (((((void*)(third))) == (((void*)(nullptr)))))
#line 690 "VectorModule.cs"
    {
#line 690 "VectorModule.cs"
        csharp2cuda_temp_26 = ((float*)(nullptr));
#line 690 "VectorModule.cs"
    }
#line 690 "VectorModule.cs"
    else
#line 690 "VectorModule.cs"
    {
#line 690 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_27 = (third)->data_pointer;
#line 690 "VectorModule.cs"
        csharp2cuda_temp_26 = ((float*)(csharp2cuda_temp_27));
#line 690 "VectorModule.cs"
    }
#line 690 "VectorModule.cs"
    const float* c = csharp2cuda_temp_26;
    int* csharp2cuda_temp_28;
#line 691 "VectorModule.cs"
    if (((((void*)(first))) == (((void*)(nullptr)))))
#line 691 "VectorModule.cs"
    {
#line 691 "VectorModule.cs"
        csharp2cuda_temp_28 = ((int*)(nullptr));
#line 691 "VectorModule.cs"
    }
#line 691 "VectorModule.cs"
    else
#line 691 "VectorModule.cs"
    {
#line 691 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_29 = (first)->data_pointer;
#line 691 "VectorModule.cs"
        csharp2cuda_temp_28 = ((int*)(csharp2cuda_temp_29));
#line 691 "VectorModule.cs"
    }
#line 691 "VectorModule.cs"
    const int* boolean_a = csharp2cuda_temp_28;
    int* csharp2cuda_temp_30;
#line 692 "VectorModule.cs"
    if (((((void*)(second))) == (((void*)(nullptr)))))
#line 692 "VectorModule.cs"
    {
#line 692 "VectorModule.cs"
        csharp2cuda_temp_30 = ((int*)(nullptr));
#line 692 "VectorModule.cs"
    }
#line 692 "VectorModule.cs"
    else
#line 692 "VectorModule.cs"
    {
#line 692 "VectorModule.cs"
        unsigned long long csharp2cuda_temp_31 = (second)->data_pointer;
#line 692 "VectorModule.cs"
        csharp2cuda_temp_30 = ((int*)(csharp2cuda_temp_31));
#line 692 "VectorModule.cs"
    }
#line 692 "VectorModule.cs"
    const int* boolean_b = csharp2cuda_temp_30;
    unsigned long long csharp2cuda_temp_32 = (output)->data_pointer;
#line 693 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_33;
#line 693 "VectorModule.cs"
    if (((csharp2cuda_temp_32) != (((unsigned long long)(0)))))
#line 693 "VectorModule.cs"
    {
#line 693 "VectorModule.cs"
        csharp2cuda_temp_33 = (output)->data_pointer;
#line 693 "VectorModule.cs"
    }
#line 693 "VectorModule.cs"
    else
#line 693 "VectorModule.cs"
    {
#line 693 "VectorModule.cs"
        csharp2cuda_temp_33 = (output)->scratch_pointer;
#line 693 "VectorModule.cs"
    }
#line 693 "VectorModule.cs"
    float* result = ((float*)(csharp2cuda_temp_33));
#line 696 "VectorModule.cs"
    unsigned long long csharp2cuda_temp_34 = (output)->data_pointer;
#line 696 "VectorModule.cs"
    int* boolean_result = ((int*)(csharp2cuda_temp_34));
#line 698 "VectorModule.cs"
    switch (opcode)
#line 698 "VectorModule.cs"
    {
#line 700 "VectorModule.cs"
        case 0:
#line 700 "VectorModule.cs"
            {
                int csharp2cuda_temp_35 = (first)->count;
#line 701 "VectorModule.cs"
                bool csharp2cuda_temp_36 = mathblocks_set_vector_shape(output, csharp2cuda_temp_35, thread);
#line 701 "VectorModule.cs"
                if ((!(csharp2cuda_temp_36)))
#line 701 "VectorModule.cs"
                {
                    break;
#line 701 "VectorModule.cs"
                }
#line 703 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                {
#line 704 "VectorModule.cs"
                    bool csharp2cuda_temp_37 = (output)->valid;
#line 704 "VectorModule.cs"
                    int csharp2cuda_temp_38;
#line 704 "VectorModule.cs"
                    if (csharp2cuda_temp_37)
#line 704 "VectorModule.cs"
                    {
#line 704 "VectorModule.cs"
                        csharp2cuda_temp_38 = row;
#line 704 "VectorModule.cs"
                    }
#line 704 "VectorModule.cs"
                    else
#line 704 "VectorModule.cs"
                    {
#line 704 "VectorModule.cs"
                        csharp2cuda_temp_38 = 2147483647;
#line 704 "VectorModule.cs"
                    }
#line 704 "VectorModule.cs"
                    int index = csharp2cuda_temp_38;
#line 704 "VectorModule.cs"
                    while (true)
#line 704 "VectorModule.cs"
                    {
#line 704 "VectorModule.cs"
                        if (!(((index) < (first_count))))
#line 704 "VectorModule.cs"
                            break;
                        {
#line 708 "VectorModule.cs"
                            float csharp2cuda_temp_41 = (a)[index];
#line 708 "VectorModule.cs"
                            float value = fabsf(csharp2cuda_temp_41);
                            float* csharp2cuda_temp_42 = &((result)[index]);
#line 709 "VectorModule.cs"
                            (*(csharp2cuda_temp_42) = value);
                            if ((!(isfinite(value))))
#line 710 "VectorModule.cs"
                            {
#line 710 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
#line 710 "VectorModule.cs"
                            }
#line 705 "VectorModule.cs"
                        }
#line 704 "VectorModule.cs"
                        int* csharp2cuda_temp_39 = &(index);
#line 704 "VectorModule.cs"
                        int csharp2cuda_temp_40 = *(csharp2cuda_temp_39);
#line 704 "VectorModule.cs"
                        (*(csharp2cuda_temp_39) = csharp2cuda_i32_add(csharp2cuda_temp_40, threads));
#line 704 "VectorModule.cs"
                    }
#line 704 "VectorModule.cs"
                }
#line 712 "VectorModule.cs"
                break;
#line 700 "VectorModule.cs"
            }
#line 713 "VectorModule.cs"
        case 1:
#line 713 "VectorModule.cs"
            {
                int csharp2cuda_temp_43 = (first)->count;
#line 714 "VectorModule.cs"
                bool csharp2cuda_temp_44 = mathblocks_set_vector_shape(output, csharp2cuda_temp_43, thread);
#line 714 "VectorModule.cs"
                if ((!(csharp2cuda_temp_44)))
#line 714 "VectorModule.cs"
                {
                    break;
#line 714 "VectorModule.cs"
                }
#line 716 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                {
#line 717 "VectorModule.cs"
                    bool csharp2cuda_temp_45 = (output)->valid;
#line 717 "VectorModule.cs"
                    int csharp2cuda_temp_46;
#line 717 "VectorModule.cs"
                    if (csharp2cuda_temp_45)
#line 717 "VectorModule.cs"
                    {
#line 717 "VectorModule.cs"
                        csharp2cuda_temp_46 = row;
#line 717 "VectorModule.cs"
                    }
#line 717 "VectorModule.cs"
                    else
#line 717 "VectorModule.cs"
                    {
#line 717 "VectorModule.cs"
                        csharp2cuda_temp_46 = 2147483647;
#line 717 "VectorModule.cs"
                    }
#line 717 "VectorModule.cs"
                    int index = csharp2cuda_temp_46;
#line 717 "VectorModule.cs"
                    while (true)
#line 717 "VectorModule.cs"
                    {
#line 717 "VectorModule.cs"
                        if (!(((index) < (first_count))))
#line 717 "VectorModule.cs"
                            break;
                        {
                            float* csharp2cuda_temp_49 = &((result)[index]);
#line 719 "VectorModule.cs"
                            float csharp2cuda_temp_50 = (a)[index];
#line 719 "VectorModule.cs"
                            (*(csharp2cuda_temp_49) = __fadd_rn(csharp2cuda_temp_50, second_scalar));
                            float csharp2cuda_temp_51 = (result)[index];
#line 720 "VectorModule.cs"
                            if ((!(isfinite(csharp2cuda_temp_51))))
#line 720 "VectorModule.cs"
                            {
#line 720 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
#line 720 "VectorModule.cs"
                            }
#line 718 "VectorModule.cs"
                        }
#line 717 "VectorModule.cs"
                        int* csharp2cuda_temp_47 = &(index);
#line 717 "VectorModule.cs"
                        int csharp2cuda_temp_48 = *(csharp2cuda_temp_47);
#line 717 "VectorModule.cs"
                        (*(csharp2cuda_temp_47) = csharp2cuda_i32_add(csharp2cuda_temp_48, threads));
#line 717 "VectorModule.cs"
                    }
#line 717 "VectorModule.cs"
                }
#line 722 "VectorModule.cs"
                break;
#line 713 "VectorModule.cs"
            }
#line 723 "VectorModule.cs"
        case 2:
#line 723 "VectorModule.cs"
        case 9:
#line 723 "VectorModule.cs"
        case 26:
#line 723 "VectorModule.cs"
        case 47:
#line 723 "VectorModule.cs"
            {
#line 727 "VectorModule.cs"
                int csharp2cuda_temp_52 = (first)->count;
#line 727 "VectorModule.cs"
                bool csharp2cuda_temp_53 = mathblocks_set_vector_shape(output, csharp2cuda_temp_52, thread);
#line 727 "VectorModule.cs"
                if ((!(csharp2cuda_temp_53)))
#line 727 "VectorModule.cs"
                {
                    break;
#line 727 "VectorModule.cs"
                }
#line 729 "VectorModule.cs"
                if (((thread) == (0)))
                {
                    int csharp2cuda_temp_54 = (first)->count;
#line 731 "VectorModule.cs"
                    int csharp2cuda_temp_55 = (second)->count;
#line 731 "VectorModule.cs"
                    if (((csharp2cuda_temp_54) != (csharp2cuda_temp_55)))
#line 731 "VectorModule.cs"
                    {
#line 731 "VectorModule.cs"
                        int* csharp2cuda_temp_56 = &((output)->valid);
#line 731 "VectorModule.cs"
                        (*(csharp2cuda_temp_56) = 0);
#line 731 "VectorModule.cs"
                    }
#line 730 "VectorModule.cs"
                }
#line 733 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                {
#line 734 "VectorModule.cs"
                    bool csharp2cuda_temp_57 = (output)->valid;
#line 734 "VectorModule.cs"
                    int csharp2cuda_temp_58;
#line 734 "VectorModule.cs"
                    if (csharp2cuda_temp_57)
#line 734 "VectorModule.cs"
                    {
#line 734 "VectorModule.cs"
                        csharp2cuda_temp_58 = row;
#line 734 "VectorModule.cs"
                    }
#line 734 "VectorModule.cs"
                    else
#line 734 "VectorModule.cs"
                    {
#line 734 "VectorModule.cs"
                        csharp2cuda_temp_58 = 2147483647;
#line 734 "VectorModule.cs"
                    }
#line 734 "VectorModule.cs"
                    int index = csharp2cuda_temp_58;
#line 734 "VectorModule.cs"
                    while (true)
#line 734 "VectorModule.cs"
                    {
#line 734 "VectorModule.cs"
                        if (!(((index) < (first_count))))
#line 734 "VectorModule.cs"
                            break;
                        {
                            float csharp2cuda_temp_61;
#line 736 "VectorModule.cs"
                            if (((opcode) == (2)))
#line 736 "VectorModule.cs"
                            {
#line 736 "VectorModule.cs"
                                float csharp2cuda_temp_62 = (a)[index];
#line 736 "VectorModule.cs"
                                float csharp2cuda_temp_63 = (b)[index];
#line 736 "VectorModule.cs"
                                csharp2cuda_temp_61 = __fadd_rn(csharp2cuda_temp_62, csharp2cuda_temp_63);
#line 736 "VectorModule.cs"
                            }
#line 736 "VectorModule.cs"
                            else
#line 736 "VectorModule.cs"
                            {
                                float csharp2cuda_temp_64;
#line 737 "VectorModule.cs"
                                if (((opcode) == (9)))
#line 737 "VectorModule.cs"
                                {
#line 737 "VectorModule.cs"
                                    float csharp2cuda_temp_65 = (a)[index];
#line 737 "VectorModule.cs"
                                    float csharp2cuda_temp_66 = (b)[index];
#line 737 "VectorModule.cs"
                                    csharp2cuda_temp_64 = __fdiv_rn(csharp2cuda_temp_65, csharp2cuda_temp_66);
#line 737 "VectorModule.cs"
                                }
#line 737 "VectorModule.cs"
                                else
#line 737 "VectorModule.cs"
                                {
                                    float csharp2cuda_temp_67;
#line 738 "VectorModule.cs"
                                    if (((opcode) == (26)))
#line 738 "VectorModule.cs"
                                    {
#line 738 "VectorModule.cs"
                                        float csharp2cuda_temp_68 = (a)[index];
#line 738 "VectorModule.cs"
                                        float csharp2cuda_temp_69 = (b)[index];
#line 738 "VectorModule.cs"
                                        csharp2cuda_temp_67 = __fmul_rn(csharp2cuda_temp_68, csharp2cuda_temp_69);
#line 738 "VectorModule.cs"
                                    }
#line 738 "VectorModule.cs"
                                    else
#line 738 "VectorModule.cs"
                                    {
                                        float csharp2cuda_temp_70 = (a)[index];
#line 739 "VectorModule.cs"
                                        float csharp2cuda_temp_71 = (b)[index];
#line 738 "VectorModule.cs"
                                        csharp2cuda_temp_67 = __fsub_rn(csharp2cuda_temp_70, csharp2cuda_temp_71);
#line 738 "VectorModule.cs"
                                    }
#line 737 "VectorModule.cs"
                                    csharp2cuda_temp_64 = csharp2cuda_temp_67;
#line 737 "VectorModule.cs"
                                }
#line 736 "VectorModule.cs"
                                csharp2cuda_temp_61 = csharp2cuda_temp_64;
#line 736 "VectorModule.cs"
                            }
#line 736 "VectorModule.cs"
                            float value = csharp2cuda_temp_61;
#line 740 "VectorModule.cs"
                            float* csharp2cuda_temp_72 = &((result)[index]);
#line 740 "VectorModule.cs"
                            (*(csharp2cuda_temp_72) = value);
#line 743 "VectorModule.cs"
                            bool csharp2cuda_temp_73;
#line 743 "VectorModule.cs"
                            if (((opcode) == (9)))
#line 743 "VectorModule.cs"
                            {
#line 743 "VectorModule.cs"
                                float csharp2cuda_temp_74 = (b)[index];
#line 743 "VectorModule.cs"
                                csharp2cuda_temp_73 = (!(isfinite(csharp2cuda_temp_74)));
#line 743 "VectorModule.cs"
                            }
#line 743 "VectorModule.cs"
                            else
#line 743 "VectorModule.cs"
                            {
#line 743 "VectorModule.cs"
                                csharp2cuda_temp_73 = false;
#line 743 "VectorModule.cs"
                            }
#line 743 "VectorModule.cs"
                            bool csharp2cuda_temp_75;
#line 743 "VectorModule.cs"
                            if (!(csharp2cuda_temp_73))
#line 743 "VectorModule.cs"
                            {
#line 743 "VectorModule.cs"
                                csharp2cuda_temp_75 = (!(isfinite(value)));
#line 743 "VectorModule.cs"
                            }
#line 743 "VectorModule.cs"
                            else
#line 743 "VectorModule.cs"
                            {
#line 743 "VectorModule.cs"
                                csharp2cuda_temp_75 = true;
#line 743 "VectorModule.cs"
                            }
#line 743 "VectorModule.cs"
                            if (csharp2cuda_temp_75)
#line 743 "VectorModule.cs"
                            {
                                atomicExch(&((output)->valid), 0);
#line 743 "VectorModule.cs"
                            }
#line 735 "VectorModule.cs"
                        }
#line 734 "VectorModule.cs"
                        int* csharp2cuda_temp_59 = &(index);
#line 734 "VectorModule.cs"
                        int csharp2cuda_temp_60 = *(csharp2cuda_temp_59);
#line 734 "VectorModule.cs"
                        (*(csharp2cuda_temp_59) = csharp2cuda_i32_add(csharp2cuda_temp_60, threads));
#line 734 "VectorModule.cs"
                    }
#line 734 "VectorModule.cs"
                }
#line 746 "VectorModule.cs"
                break;
#line 723 "VectorModule.cs"
            }
#line 747 "VectorModule.cs"
        case 3:
#line 747 "VectorModule.cs"
            {
                int csharp2cuda_temp_76 = (first)->count;
#line 748 "VectorModule.cs"
                bool csharp2cuda_temp_77 = mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_76, 1), thread);
#line 748 "VectorModule.cs"
                if ((!(csharp2cuda_temp_77)))
#line 748 "VectorModule.cs"
                {
                    break;
#line 748 "VectorModule.cs"
                }
#line 750 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                {
#line 751 "VectorModule.cs"
                    bool csharp2cuda_temp_78 = (output)->valid;
#line 751 "VectorModule.cs"
                    int csharp2cuda_temp_79;
#line 751 "VectorModule.cs"
                    if (csharp2cuda_temp_78)
#line 751 "VectorModule.cs"
                    {
#line 751 "VectorModule.cs"
                        csharp2cuda_temp_79 = row;
#line 751 "VectorModule.cs"
                    }
#line 751 "VectorModule.cs"
                    else
#line 751 "VectorModule.cs"
                    {
#line 751 "VectorModule.cs"
                        csharp2cuda_temp_79 = 2147483647;
#line 751 "VectorModule.cs"
                    }
#line 751 "VectorModule.cs"
                    int index = csharp2cuda_temp_79;
#line 751 "VectorModule.cs"
                    while (true)
#line 751 "VectorModule.cs"
                    {
#line 751 "VectorModule.cs"
                        if (!(((index) < (first_count))))
#line 751 "VectorModule.cs"
                            break;
                        {
                            float* csharp2cuda_temp_82 = &((result)[index]);
#line 753 "VectorModule.cs"
                            float csharp2cuda_temp_83 = (a)[index];
#line 753 "VectorModule.cs"
                            (*(csharp2cuda_temp_82) = csharp2cuda_temp_83);
                            float csharp2cuda_temp_84 = (a)[index];
#line 754 "VectorModule.cs"
                            if ((!(isfinite(csharp2cuda_temp_84))))
#line 754 "VectorModule.cs"
                            {
#line 754 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
#line 754 "VectorModule.cs"
                            }
#line 752 "VectorModule.cs"
                        }
#line 751 "VectorModule.cs"
                        int* csharp2cuda_temp_80 = &(index);
#line 751 "VectorModule.cs"
                        int csharp2cuda_temp_81 = *(csharp2cuda_temp_80);
#line 751 "VectorModule.cs"
                        (*(csharp2cuda_temp_80) = csharp2cuda_i32_add(csharp2cuda_temp_81, threads));
#line 751 "VectorModule.cs"
                    }
#line 751 "VectorModule.cs"
                }
#line 756 "VectorModule.cs"
                bool csharp2cuda_temp_85;
#line 756 "VectorModule.cs"
                if (((thread) == (0)))
#line 756 "VectorModule.cs"
                {
#line 756 "VectorModule.cs"
                    csharp2cuda_temp_85 = (output)->valid;
#line 756 "VectorModule.cs"
                }
#line 756 "VectorModule.cs"
                else
#line 756 "VectorModule.cs"
                {
#line 756 "VectorModule.cs"
                    csharp2cuda_temp_85 = false;
#line 756 "VectorModule.cs"
                }
#line 756 "VectorModule.cs"
                if (csharp2cuda_temp_85)
                {
                    int csharp2cuda_temp_86 = (first)->count;
#line 758 "VectorModule.cs"
                    float* csharp2cuda_temp_87 = &((result)[csharp2cuda_temp_86]);
#line 758 "VectorModule.cs"
                    float csharp2cuda_temp_88 = (second)->scalar_value;
#line 758 "VectorModule.cs"
                    (*(csharp2cuda_temp_87) = csharp2cuda_temp_88);
                    float csharp2cuda_temp_89 = (second)->scalar_value;
#line 759 "VectorModule.cs"
                    if ((!(isfinite(csharp2cuda_temp_89))))
#line 759 "VectorModule.cs"
                    {
#line 759 "VectorModule.cs"
                        atomicExch(&((output)->valid), 0);
#line 759 "VectorModule.cs"
                    }
#line 757 "VectorModule.cs"
                }
#line 761 "VectorModule.cs"
                break;
#line 747 "VectorModule.cs"
            }
#line 762 "VectorModule.cs"
        case 4:
#line 762 "VectorModule.cs"
        case 5:
#line 762 "VectorModule.cs"
            {
#line 764 "VectorModule.cs"
                bool csharp2cuda_temp_90;
#line 764 "VectorModule.cs"
                if (((thread) == (0)))
#line 764 "VectorModule.cs"
                {
                    int csharp2cuda_temp_91 = (first)->count;
#line 765 "VectorModule.cs"
                    float* csharp2cuda_temp_92 = &((output)->scalar_value);
#line 765 "VectorModule.cs"
                    bool csharp2cuda_temp_93 = mathblocks_vector_arg_extreme_value(a, csharp2cuda_temp_91, ((opcode) == (4)), csharp2cuda_temp_92);
#line 764 "VectorModule.cs"
                    csharp2cuda_temp_90 = (!(csharp2cuda_temp_93));
#line 764 "VectorModule.cs"
                }
#line 764 "VectorModule.cs"
                else
#line 764 "VectorModule.cs"
                {
#line 764 "VectorModule.cs"
                    csharp2cuda_temp_90 = false;
#line 764 "VectorModule.cs"
                }
#line 764 "VectorModule.cs"
                if (csharp2cuda_temp_90)
#line 764 "VectorModule.cs"
                {
#line 766 "VectorModule.cs"
                    int* csharp2cuda_temp_94 = &((output)->valid);
#line 766 "VectorModule.cs"
                    (*(csharp2cuda_temp_94) = 0);
#line 764 "VectorModule.cs"
                }
#line 767 "VectorModule.cs"
                break;
#line 762 "VectorModule.cs"
            }
#line 768 "VectorModule.cs"
        case 6:
#line 768 "VectorModule.cs"
            {
                int csharp2cuda_temp_95 = (first)->count;
#line 769 "VectorModule.cs"
                int csharp2cuda_temp_96 = (second)->count;
#line 769 "VectorModule.cs"
                bool csharp2cuda_temp_97 = mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_95, csharp2cuda_temp_96), thread);
#line 769 "VectorModule.cs"
                if ((!(csharp2cuda_temp_97)))
#line 769 "VectorModule.cs"
                {
                    break;
#line 769 "VectorModule.cs"
                }
#line 771 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                {
#line 772 "VectorModule.cs"
                    bool csharp2cuda_temp_98 = (output)->valid;
#line 772 "VectorModule.cs"
                    int csharp2cuda_temp_99;
#line 772 "VectorModule.cs"
                    if (csharp2cuda_temp_98)
#line 772 "VectorModule.cs"
                    {
#line 772 "VectorModule.cs"
                        csharp2cuda_temp_99 = row;
#line 772 "VectorModule.cs"
                    }
#line 772 "VectorModule.cs"
                    else
#line 772 "VectorModule.cs"
                    {
#line 772 "VectorModule.cs"
                        csharp2cuda_temp_99 = 2147483647;
#line 772 "VectorModule.cs"
                    }
#line 772 "VectorModule.cs"
                    int index = csharp2cuda_temp_99;
#line 772 "VectorModule.cs"
                    while (true)
#line 772 "VectorModule.cs"
                    {
#line 772 "VectorModule.cs"
                        if (!(((index) < (first_count))))
#line 772 "VectorModule.cs"
                            break;
                        {
                            float* csharp2cuda_temp_102 = &((result)[index]);
#line 774 "VectorModule.cs"
                            float csharp2cuda_temp_103 = (a)[index];
#line 774 "VectorModule.cs"
                            (*(csharp2cuda_temp_102) = csharp2cuda_temp_103);
                            float csharp2cuda_temp_104 = (a)[index];
#line 775 "VectorModule.cs"
                            if ((!(isfinite(csharp2cuda_temp_104))))
#line 775 "VectorModule.cs"
                            {
#line 775 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
#line 775 "VectorModule.cs"
                            }
#line 773 "VectorModule.cs"
                        }
#line 772 "VectorModule.cs"
                        int* csharp2cuda_temp_100 = &(index);
#line 772 "VectorModule.cs"
                        int csharp2cuda_temp_101 = *(csharp2cuda_temp_100);
#line 772 "VectorModule.cs"
                        (*(csharp2cuda_temp_100) = csharp2cuda_i32_add(csharp2cuda_temp_101, threads));
#line 772 "VectorModule.cs"
                    }
#line 772 "VectorModule.cs"
                }
#line 777 "VectorModule.cs"
                {
#line 777 "VectorModule.cs"
                    bool csharp2cuda_temp_105 = (output)->valid;
#line 777 "VectorModule.cs"
                    int csharp2cuda_temp_106;
#line 777 "VectorModule.cs"
                    if (csharp2cuda_temp_105)
#line 777 "VectorModule.cs"
                    {
#line 777 "VectorModule.cs"
                        csharp2cuda_temp_106 = row;
#line 777 "VectorModule.cs"
                    }
#line 777 "VectorModule.cs"
                    else
#line 777 "VectorModule.cs"
                    {
#line 777 "VectorModule.cs"
                        csharp2cuda_temp_106 = 2147483647;
#line 777 "VectorModule.cs"
                    }
#line 777 "VectorModule.cs"
                    int index = csharp2cuda_temp_106;
#line 777 "VectorModule.cs"
                    while (true)
#line 777 "VectorModule.cs"
                    {
#line 777 "VectorModule.cs"
                        if (!(((index) < (second_count))))
#line 777 "VectorModule.cs"
                            break;
                        {
                            float* csharp2cuda_temp_109 = &((result)[csharp2cuda_i32_add(first_count, index)]);
#line 779 "VectorModule.cs"
                            float csharp2cuda_temp_110 = (b)[index];
#line 779 "VectorModule.cs"
                            (*(csharp2cuda_temp_109) = csharp2cuda_temp_110);
                            float csharp2cuda_temp_111 = (b)[index];
#line 780 "VectorModule.cs"
                            if ((!(isfinite(csharp2cuda_temp_111))))
#line 780 "VectorModule.cs"
                            {
#line 780 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
#line 780 "VectorModule.cs"
                            }
#line 778 "VectorModule.cs"
                        }
#line 777 "VectorModule.cs"
                        int* csharp2cuda_temp_107 = &(index);
#line 777 "VectorModule.cs"
                        int csharp2cuda_temp_108 = *(csharp2cuda_temp_107);
#line 777 "VectorModule.cs"
                        (*(csharp2cuda_temp_107) = csharp2cuda_i32_add(csharp2cuda_temp_108, threads));
#line 777 "VectorModule.cs"
                    }
#line 777 "VectorModule.cs"
                }
#line 782 "VectorModule.cs"
                break;
#line 768 "VectorModule.cs"
            }
#line 783 "VectorModule.cs"
        case 7:
#line 783 "VectorModule.cs"
            {
                int csharp2cuda_temp_112 = (first)->count;
#line 784 "VectorModule.cs"
                bool csharp2cuda_temp_113 = mathblocks_set_vector_shape(output, csharp2cuda_temp_112, thread);
#line 784 "VectorModule.cs"
                if ((!(csharp2cuda_temp_113)))
#line 784 "VectorModule.cs"
                {
                    break;
#line 784 "VectorModule.cs"
                }
#line 786 "VectorModule.cs"
                if (((thread) == (0)))
                {
                    float product = 1.0f;
                    {
#line 789 "VectorModule.cs"
                        int index = 0;
#line 789 "VectorModule.cs"
                        while (true)
#line 789 "VectorModule.cs"
                        {
#line 789 "VectorModule.cs"
                            bool csharp2cuda_temp_115 = (output)->valid;
#line 789 "VectorModule.cs"
                            bool csharp2cuda_temp_116;
#line 789 "VectorModule.cs"
                            if (csharp2cuda_temp_115)
#line 789 "VectorModule.cs"
                            {
#line 789 "VectorModule.cs"
                                int csharp2cuda_temp_117 = (first)->count;
#line 789 "VectorModule.cs"
                                csharp2cuda_temp_116 = ((index) < (csharp2cuda_temp_117));
#line 789 "VectorModule.cs"
                            }
#line 789 "VectorModule.cs"
                            else
#line 789 "VectorModule.cs"
                            {
#line 789 "VectorModule.cs"
                                csharp2cuda_temp_116 = false;
#line 789 "VectorModule.cs"
                            }
#line 789 "VectorModule.cs"
                            if (!(csharp2cuda_temp_116))
#line 789 "VectorModule.cs"
                                break;
                            {
                                float* csharp2cuda_temp_118 = &(product);
#line 791 "VectorModule.cs"
                                float csharp2cuda_temp_119 = *(csharp2cuda_temp_118);
#line 791 "VectorModule.cs"
                                float csharp2cuda_temp_120 = (a)[index];
#line 791 "VectorModule.cs"
                                (*(csharp2cuda_temp_118) = __fmul_rn(csharp2cuda_temp_119, csharp2cuda_temp_120));
                                float* csharp2cuda_temp_121 = &((result)[index]);
#line 792 "VectorModule.cs"
                                (*(csharp2cuda_temp_121) = product);
                                if ((!(isfinite(product))))
#line 793 "VectorModule.cs"
                                {
#line 793 "VectorModule.cs"
                                    int* csharp2cuda_temp_122 = &((output)->valid);
#line 793 "VectorModule.cs"
                                    (*(csharp2cuda_temp_122) = 0);
#line 793 "VectorModule.cs"
                                }
#line 790 "VectorModule.cs"
                            }
#line 789 "VectorModule.cs"
                            int* csharp2cuda_temp_114 = &(index);
#line 789 "VectorModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_114));
#line 789 "VectorModule.cs"
                        }
#line 789 "VectorModule.cs"
                    }
#line 787 "VectorModule.cs"
                }
#line 796 "VectorModule.cs"
                break;
#line 783 "VectorModule.cs"
            }
#line 797 "VectorModule.cs"
        case 8:
#line 797 "VectorModule.cs"
            {
                int csharp2cuda_temp_123 = (first)->count;
#line 798 "VectorModule.cs"
                bool csharp2cuda_temp_124 = mathblocks_set_vector_shape(output, csharp2cuda_temp_123, thread);
#line 798 "VectorModule.cs"
                if ((!(csharp2cuda_temp_124)))
#line 798 "VectorModule.cs"
                {
                    break;
#line 798 "VectorModule.cs"
                }
#line 800 "VectorModule.cs"
                if (((thread) == (0)))
                {
                    float sum = 0.0f;
                    {
#line 803 "VectorModule.cs"
                        int index = 0;
#line 803 "VectorModule.cs"
                        while (true)
#line 803 "VectorModule.cs"
                        {
#line 803 "VectorModule.cs"
                            bool csharp2cuda_temp_126 = (output)->valid;
#line 803 "VectorModule.cs"
                            bool csharp2cuda_temp_127;
#line 803 "VectorModule.cs"
                            if (csharp2cuda_temp_126)
#line 803 "VectorModule.cs"
                            {
#line 803 "VectorModule.cs"
                                int csharp2cuda_temp_128 = (first)->count;
#line 803 "VectorModule.cs"
                                csharp2cuda_temp_127 = ((index) < (csharp2cuda_temp_128));
#line 803 "VectorModule.cs"
                            }
#line 803 "VectorModule.cs"
                            else
#line 803 "VectorModule.cs"
                            {
#line 803 "VectorModule.cs"
                                csharp2cuda_temp_127 = false;
#line 803 "VectorModule.cs"
                            }
#line 803 "VectorModule.cs"
                            if (!(csharp2cuda_temp_127))
#line 803 "VectorModule.cs"
                                break;
                            {
                                float* csharp2cuda_temp_129 = &(sum);
#line 805 "VectorModule.cs"
                                float csharp2cuda_temp_130 = *(csharp2cuda_temp_129);
#line 805 "VectorModule.cs"
                                float csharp2cuda_temp_131 = (a)[index];
#line 805 "VectorModule.cs"
                                (*(csharp2cuda_temp_129) = __fadd_rn(csharp2cuda_temp_130, csharp2cuda_temp_131));
                                float* csharp2cuda_temp_132 = &((result)[index]);
#line 806 "VectorModule.cs"
                                (*(csharp2cuda_temp_132) = sum);
                                if ((!(isfinite(sum))))
#line 807 "VectorModule.cs"
                                {
#line 807 "VectorModule.cs"
                                    int* csharp2cuda_temp_133 = &((output)->valid);
#line 807 "VectorModule.cs"
                                    (*(csharp2cuda_temp_133) = 0);
#line 807 "VectorModule.cs"
                                }
#line 804 "VectorModule.cs"
                            }
#line 803 "VectorModule.cs"
                            int* csharp2cuda_temp_125 = &(index);
#line 803 "VectorModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_125));
#line 803 "VectorModule.cs"
                        }
#line 803 "VectorModule.cs"
                    }
#line 801 "VectorModule.cs"
                }
#line 810 "VectorModule.cs"
                break;
#line 797 "VectorModule.cs"
            }
#line 811 "VectorModule.cs"
        case 10:
            if (((thread) == (0)))
            {
                int csharp2cuda_temp_134 = (first)->count;
#line 814 "VectorModule.cs"
                int csharp2cuda_temp_135 = (second)->count;
#line 814 "VectorModule.cs"
                if (((csharp2cuda_temp_134) != (csharp2cuda_temp_135)))
#line 814 "VectorModule.cs"
                {
#line 814 "VectorModule.cs"
                    int* csharp2cuda_temp_136 = &((output)->valid);
#line 814 "VectorModule.cs"
                    (*(csharp2cuda_temp_136) = 0);
#line 814 "VectorModule.cs"
                }
#line 814 "VectorModule.cs"
                else
#line 816 "VectorModule.cs"
                {
                    float* csharp2cuda_temp_137 = &((output)->scalar_value);
#line 817 "VectorModule.cs"
                    int csharp2cuda_temp_138 = (first)->count;
#line 817 "VectorModule.cs"
                    float csharp2cuda_temp_139 = mathblocks_compensated_product_sum(a, b, csharp2cuda_temp_138);
#line 817 "VectorModule.cs"
                    (*(csharp2cuda_temp_137) = csharp2cuda_temp_139);
                    float csharp2cuda_temp_140 = (output)->scalar_value;
#line 818 "VectorModule.cs"
                    if ((!(isfinite(csharp2cuda_temp_140))))
#line 818 "VectorModule.cs"
                    {
#line 818 "VectorModule.cs"
                        int* csharp2cuda_temp_141 = &((output)->valid);
#line 818 "VectorModule.cs"
                        (*(csharp2cuda_temp_141) = 0);
#line 818 "VectorModule.cs"
                    }
#line 816 "VectorModule.cs"
                }
#line 813 "VectorModule.cs"
            }
#line 821 "VectorModule.cs"
            break;
        case 11:
#line 822 "VectorModule.cs"
        case 15:
#line 822 "VectorModule.cs"
        case 20:
#line 822 "VectorModule.cs"
            {
#line 825 "VectorModule.cs"
                int csharp2cuda_temp_142 = (first)->count;
#line 825 "VectorModule.cs"
                bool csharp2cuda_temp_143 = mathblocks_set_vector_shape(output, csharp2cuda_temp_142, thread);
#line 825 "VectorModule.cs"
                if ((!(csharp2cuda_temp_143)))
#line 825 "VectorModule.cs"
                {
                    break;
#line 825 "VectorModule.cs"
                }
#line 827 "VectorModule.cs"
                if (((thread) == (0)))
                {
                    int csharp2cuda_temp_144 = (first)->count;
#line 829 "VectorModule.cs"
                    int csharp2cuda_temp_145 = (second)->count;
#line 829 "VectorModule.cs"
                    if (((csharp2cuda_temp_144) != (csharp2cuda_temp_145)))
#line 829 "VectorModule.cs"
                    {
#line 829 "VectorModule.cs"
                        int* csharp2cuda_temp_146 = &((output)->valid);
#line 829 "VectorModule.cs"
                        (*(csharp2cuda_temp_146) = 0);
#line 829 "VectorModule.cs"
                    }
#line 828 "VectorModule.cs"
                }
#line 831 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                {
#line 832 "VectorModule.cs"
                    bool csharp2cuda_temp_147 = (output)->valid;
#line 832 "VectorModule.cs"
                    int csharp2cuda_temp_148;
#line 832 "VectorModule.cs"
                    if (csharp2cuda_temp_147)
#line 832 "VectorModule.cs"
                    {
#line 832 "VectorModule.cs"
                        csharp2cuda_temp_148 = row;
#line 832 "VectorModule.cs"
                    }
#line 832 "VectorModule.cs"
                    else
#line 832 "VectorModule.cs"
                    {
#line 832 "VectorModule.cs"
                        csharp2cuda_temp_148 = 2147483647;
#line 832 "VectorModule.cs"
                    }
#line 832 "VectorModule.cs"
                    int index = csharp2cuda_temp_148;
#line 832 "VectorModule.cs"
                    while (true)
#line 832 "VectorModule.cs"
                    {
#line 832 "VectorModule.cs"
                        if (!(((index) < (first_count))))
#line 832 "VectorModule.cs"
                            break;
                        {
#line 835 "VectorModule.cs"
                            float csharp2cuda_temp_151 = (a)[index];
#line 835 "VectorModule.cs"
                            bool csharp2cuda_temp_152;
#line 835 "VectorModule.cs"
                            if (!((!(isfinite(csharp2cuda_temp_151)))))
#line 835 "VectorModule.cs"
                            {
#line 835 "VectorModule.cs"
                                float csharp2cuda_temp_153 = (b)[index];
#line 835 "VectorModule.cs"
                                csharp2cuda_temp_152 = (!(isfinite(csharp2cuda_temp_153)));
#line 835 "VectorModule.cs"
                            }
#line 835 "VectorModule.cs"
                            else
#line 835 "VectorModule.cs"
                            {
#line 835 "VectorModule.cs"
                                csharp2cuda_temp_152 = true;
#line 835 "VectorModule.cs"
                            }
#line 835 "VectorModule.cs"
                            if (csharp2cuda_temp_152)
#line 835 "VectorModule.cs"
                            {
#line 835 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
#line 835 "VectorModule.cs"
                            }
                            int* csharp2cuda_temp_154 = &((boolean_result)[index]);
#line 836 "VectorModule.cs"
                            bool csharp2cuda_temp_155;
#line 836 "VectorModule.cs"
                            if (((opcode) == (11)))
#line 836 "VectorModule.cs"
                            {
#line 836 "VectorModule.cs"
                                float csharp2cuda_temp_156 = (a)[index];
#line 836 "VectorModule.cs"
                                float csharp2cuda_temp_157 = (b)[index];
#line 836 "VectorModule.cs"
                                csharp2cuda_temp_155 = ((csharp2cuda_temp_156) == (csharp2cuda_temp_157));
#line 836 "VectorModule.cs"
                            }
#line 836 "VectorModule.cs"
                            else
#line 836 "VectorModule.cs"
                            {
                                bool csharp2cuda_temp_158;
#line 837 "VectorModule.cs"
                                if (((opcode) == (15)))
#line 837 "VectorModule.cs"
                                {
#line 837 "VectorModule.cs"
                                    float csharp2cuda_temp_159 = (a)[index];
#line 837 "VectorModule.cs"
                                    float csharp2cuda_temp_160 = (b)[index];
#line 837 "VectorModule.cs"
                                    csharp2cuda_temp_158 = ((csharp2cuda_temp_159) > (csharp2cuda_temp_160));
#line 837 "VectorModule.cs"
                                }
#line 837 "VectorModule.cs"
                                else
#line 837 "VectorModule.cs"
                                {
                                    float csharp2cuda_temp_161 = (a)[index];
#line 838 "VectorModule.cs"
                                    float csharp2cuda_temp_162 = (b)[index];
#line 837 "VectorModule.cs"
                                    csharp2cuda_temp_158 = ((csharp2cuda_temp_161) < (csharp2cuda_temp_162));
#line 837 "VectorModule.cs"
                                }
#line 836 "VectorModule.cs"
                                csharp2cuda_temp_155 = csharp2cuda_temp_158;
#line 836 "VectorModule.cs"
                            }
#line 836 "VectorModule.cs"
                            (*(csharp2cuda_temp_154) = csharp2cuda_temp_155);
#line 833 "VectorModule.cs"
                        }
#line 832 "VectorModule.cs"
                        int* csharp2cuda_temp_149 = &(index);
#line 832 "VectorModule.cs"
                        int csharp2cuda_temp_150 = *(csharp2cuda_temp_149);
#line 832 "VectorModule.cs"
                        (*(csharp2cuda_temp_149) = csharp2cuda_i32_add(csharp2cuda_temp_150, threads));
#line 832 "VectorModule.cs"
                    }
#line 832 "VectorModule.cs"
                }
#line 840 "VectorModule.cs"
                break;
#line 822 "VectorModule.cs"
            }
#line 841 "VectorModule.cs"
        case 12:
#line 841 "VectorModule.cs"
        case 27:
#line 841 "VectorModule.cs"
        case 44:
#line 841 "VectorModule.cs"
            {
#line 844 "VectorModule.cs"
                int csharp2cuda_temp_163 = (first)->count;
#line 844 "VectorModule.cs"
                bool csharp2cuda_temp_164 = mathblocks_set_vector_shape(output, csharp2cuda_temp_163, thread);
#line 844 "VectorModule.cs"
                if ((!(csharp2cuda_temp_164)))
#line 844 "VectorModule.cs"
                {
                    break;
#line 844 "VectorModule.cs"
                }
#line 846 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                {
#line 847 "VectorModule.cs"
                    bool csharp2cuda_temp_165 = (output)->valid;
#line 847 "VectorModule.cs"
                    int csharp2cuda_temp_166;
#line 847 "VectorModule.cs"
                    if (csharp2cuda_temp_165)
#line 847 "VectorModule.cs"
                    {
#line 847 "VectorModule.cs"
                        csharp2cuda_temp_166 = row;
#line 847 "VectorModule.cs"
                    }
#line 847 "VectorModule.cs"
                    else
#line 847 "VectorModule.cs"
                    {
#line 847 "VectorModule.cs"
                        csharp2cuda_temp_166 = 2147483647;
#line 847 "VectorModule.cs"
                    }
#line 847 "VectorModule.cs"
                    int index = csharp2cuda_temp_166;
#line 847 "VectorModule.cs"
                    while (true)
#line 847 "VectorModule.cs"
                    {
#line 847 "VectorModule.cs"
                        if (!(((index) < (first_count))))
#line 847 "VectorModule.cs"
                            break;
                        {
                            float csharp2cuda_temp_169;
#line 849 "VectorModule.cs"
                            if (((opcode) == (12)))
#line 849 "VectorModule.cs"
                            {
#line 849 "VectorModule.cs"
                                float csharp2cuda_temp_170 = (a)[index];
#line 849 "VectorModule.cs"
                                csharp2cuda_temp_169 = mathblocks_exponential(csharp2cuda_temp_170);
#line 849 "VectorModule.cs"
                            }
#line 849 "VectorModule.cs"
                            else
#line 849 "VectorModule.cs"
                            {
                                float csharp2cuda_temp_171;
#line 850 "VectorModule.cs"
                                if (((opcode) == (27)))
#line 850 "VectorModule.cs"
                                {
#line 850 "VectorModule.cs"
                                    float csharp2cuda_temp_172 = (a)[index];
#line 850 "VectorModule.cs"
                                    csharp2cuda_temp_171 = mathblocks_natural_logarithm(csharp2cuda_temp_172);
#line 850 "VectorModule.cs"
                                }
#line 850 "VectorModule.cs"
                                else
#line 850 "VectorModule.cs"
                                {
                                    float csharp2cuda_temp_173 = (a)[index];
#line 850 "VectorModule.cs"
                                    csharp2cuda_temp_171 = mathblocks_square_root(csharp2cuda_temp_173);
#line 850 "VectorModule.cs"
                                }
#line 849 "VectorModule.cs"
                                csharp2cuda_temp_169 = csharp2cuda_temp_171;
#line 849 "VectorModule.cs"
                            }
#line 849 "VectorModule.cs"
                            float value = csharp2cuda_temp_169;
#line 852 "VectorModule.cs"
                            float* csharp2cuda_temp_174 = &((result)[index]);
#line 852 "VectorModule.cs"
                            (*(csharp2cuda_temp_174) = value);
                            bool csharp2cuda_temp_175;
#line 853 "VectorModule.cs"
                            if (((opcode) == (12)))
#line 853 "VectorModule.cs"
                            {
#line 853 "VectorModule.cs"
                                float csharp2cuda_temp_176 = (a)[index];
#line 853 "VectorModule.cs"
                                csharp2cuda_temp_175 = (!(isfinite(csharp2cuda_temp_176)));
#line 853 "VectorModule.cs"
                            }
#line 853 "VectorModule.cs"
                            else
#line 853 "VectorModule.cs"
                            {
#line 853 "VectorModule.cs"
                                csharp2cuda_temp_175 = false;
#line 853 "VectorModule.cs"
                            }
#line 853 "VectorModule.cs"
                            bool csharp2cuda_temp_177;
#line 853 "VectorModule.cs"
                            if (!(csharp2cuda_temp_175))
#line 853 "VectorModule.cs"
                            {
#line 853 "VectorModule.cs"
                                csharp2cuda_temp_177 = (!(isfinite(value)));
#line 853 "VectorModule.cs"
                            }
#line 853 "VectorModule.cs"
                            else
#line 853 "VectorModule.cs"
                            {
#line 853 "VectorModule.cs"
                                csharp2cuda_temp_177 = true;
#line 853 "VectorModule.cs"
                            }
#line 853 "VectorModule.cs"
                            if (csharp2cuda_temp_177)
#line 853 "VectorModule.cs"
                            {
#line 853 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
#line 853 "VectorModule.cs"
                            }
#line 848 "VectorModule.cs"
                        }
#line 847 "VectorModule.cs"
                        int* csharp2cuda_temp_167 = &(index);
#line 847 "VectorModule.cs"
                        int csharp2cuda_temp_168 = *(csharp2cuda_temp_167);
#line 847 "VectorModule.cs"
                        (*(csharp2cuda_temp_167) = csharp2cuda_i32_add(csharp2cuda_temp_168, threads));
#line 847 "VectorModule.cs"
                    }
#line 847 "VectorModule.cs"
                }
#line 855 "VectorModule.cs"
                break;
#line 841 "VectorModule.cs"
            }
#line 856 "VectorModule.cs"
        case 13:
#line 856 "VectorModule.cs"
            {
                int csharp2cuda_temp_178 = (second)->count;
#line 857 "VectorModule.cs"
                bool csharp2cuda_temp_179 = mathblocks_set_vector_shape(output, csharp2cuda_temp_178, thread);
#line 857 "VectorModule.cs"
                if ((!(csharp2cuda_temp_179)))
#line 857 "VectorModule.cs"
                {
                    break;
#line 857 "VectorModule.cs"
                }
#line 859 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                {
#line 860 "VectorModule.cs"
                    bool csharp2cuda_temp_180 = (output)->valid;
#line 860 "VectorModule.cs"
                    int csharp2cuda_temp_181;
#line 860 "VectorModule.cs"
                    if (csharp2cuda_temp_180)
#line 860 "VectorModule.cs"
                    {
#line 860 "VectorModule.cs"
                        csharp2cuda_temp_181 = row;
#line 860 "VectorModule.cs"
                    }
#line 860 "VectorModule.cs"
                    else
#line 860 "VectorModule.cs"
                    {
#line 860 "VectorModule.cs"
                        csharp2cuda_temp_181 = 2147483647;
#line 860 "VectorModule.cs"
                    }
#line 860 "VectorModule.cs"
                    int index = csharp2cuda_temp_181;
#line 860 "VectorModule.cs"
                    while (true)
#line 860 "VectorModule.cs"
                    {
#line 860 "VectorModule.cs"
                        if (!(((index) < (second_count))))
#line 860 "VectorModule.cs"
                            break;
                        {
                            int source_index = 0;
                            float csharp2cuda_temp_184 = (b)[index];
#line 863 "VectorModule.cs"
                            int* csharp2cuda_temp_185 = &(source_index);
#line 863 "VectorModule.cs"
                            bool csharp2cuda_temp_186 = mathblocks_nonnegative_integer(csharp2cuda_temp_184, csharp2cuda_temp_185);
#line 863 "VectorModule.cs"
                            bool csharp2cuda_temp_187;
#line 863 "VectorModule.cs"
                            if (!((!(csharp2cuda_temp_186))))
#line 863 "VectorModule.cs"
                            {
#line 863 "VectorModule.cs"
                                csharp2cuda_temp_187 = ((source_index) >= (first_count));
#line 863 "VectorModule.cs"
                            }
#line 863 "VectorModule.cs"
                            else
#line 863 "VectorModule.cs"
                            {
#line 863 "VectorModule.cs"
                                csharp2cuda_temp_187 = true;
#line 863 "VectorModule.cs"
                            }
#line 863 "VectorModule.cs"
                            if (csharp2cuda_temp_187)
#line 863 "VectorModule.cs"
                            {
                                atomicExch(&((output)->valid), 0);
#line 863 "VectorModule.cs"
                            }
#line 863 "VectorModule.cs"
                            else
#line 863 "VectorModule.cs"
                            {
#line 866 "VectorModule.cs"
                                float* csharp2cuda_temp_188 = &((result)[index]);
#line 866 "VectorModule.cs"
                                float csharp2cuda_temp_189 = (a)[source_index];
#line 866 "VectorModule.cs"
                                (*(csharp2cuda_temp_188) = csharp2cuda_temp_189);
#line 863 "VectorModule.cs"
                            }
#line 861 "VectorModule.cs"
                        }
#line 860 "VectorModule.cs"
                        int* csharp2cuda_temp_182 = &(index);
#line 860 "VectorModule.cs"
                        int csharp2cuda_temp_183 = *(csharp2cuda_temp_182);
#line 860 "VectorModule.cs"
                        (*(csharp2cuda_temp_182) = csharp2cuda_i32_add(csharp2cuda_temp_183, threads));
#line 860 "VectorModule.cs"
                    }
#line 860 "VectorModule.cs"
                }
#line 869 "VectorModule.cs"
                {
#line 869 "VectorModule.cs"
                    bool csharp2cuda_temp_190 = (output)->valid;
#line 869 "VectorModule.cs"
                    int csharp2cuda_temp_191;
#line 869 "VectorModule.cs"
                    if (csharp2cuda_temp_190)
#line 869 "VectorModule.cs"
                    {
#line 869 "VectorModule.cs"
                        csharp2cuda_temp_191 = row;
#line 869 "VectorModule.cs"
                    }
#line 869 "VectorModule.cs"
                    else
#line 869 "VectorModule.cs"
                    {
#line 869 "VectorModule.cs"
                        csharp2cuda_temp_191 = 2147483647;
#line 869 "VectorModule.cs"
                    }
#line 869 "VectorModule.cs"
                    int index = csharp2cuda_temp_191;
#line 869 "VectorModule.cs"
                    while (true)
#line 869 "VectorModule.cs"
                    {
#line 869 "VectorModule.cs"
                        if (!(((index) < (first_count))))
#line 869 "VectorModule.cs"
                            break;
                        float csharp2cuda_temp_194 = (a)[index];
#line 870 "VectorModule.cs"
                        if ((!(isfinite(csharp2cuda_temp_194))))
#line 870 "VectorModule.cs"
                        {
#line 870 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
#line 870 "VectorModule.cs"
                        }
#line 869 "VectorModule.cs"
                        int* csharp2cuda_temp_192 = &(index);
#line 869 "VectorModule.cs"
                        int csharp2cuda_temp_193 = *(csharp2cuda_temp_192);
#line 869 "VectorModule.cs"
                        (*(csharp2cuda_temp_192) = csharp2cuda_i32_add(csharp2cuda_temp_193, threads));
#line 869 "VectorModule.cs"
                    }
#line 869 "VectorModule.cs"
                }
#line 871 "VectorModule.cs"
                break;
#line 856 "VectorModule.cs"
            }
#line 872 "VectorModule.cs"
        case 14:
#line 872 "VectorModule.cs"
            {
                bool csharp2cuda_temp_195;
#line 873 "VectorModule.cs"
                if (((thread) == (0)))
#line 873 "VectorModule.cs"
                {
                    unsigned long long csharp2cuda_temp_196 = (output)->scratch_pointer;
#line 874 "VectorModule.cs"
                    bool csharp2cuda_temp_197;
#line 874 "VectorModule.cs"
                    if (!(((csharp2cuda_temp_196) == (((unsigned long long)(0))))))
#line 874 "VectorModule.cs"
                    {
                        int csharp2cuda_temp_198 = (first)->count;
#line 875 "VectorModule.cs"
                        unsigned long long csharp2cuda_temp_199 = (output)->scratch_pointer;
#line 875 "VectorModule.cs"
                        float* csharp2cuda_temp_200 = &((output)->scalar_value);
#line 875 "VectorModule.cs"
                        bool csharp2cuda_temp_201 = mathblocks_vector_geometric_mean_value(a, csharp2cuda_temp_198, ((float*)(csharp2cuda_temp_199)), csharp2cuda_temp_200);
#line 874 "VectorModule.cs"
                        csharp2cuda_temp_197 = (!(csharp2cuda_temp_201));
#line 874 "VectorModule.cs"
                    }
#line 874 "VectorModule.cs"
                    else
#line 874 "VectorModule.cs"
                    {
#line 874 "VectorModule.cs"
                        csharp2cuda_temp_197 = true;
#line 874 "VectorModule.cs"
                    }
#line 873 "VectorModule.cs"
                    csharp2cuda_temp_195 = csharp2cuda_temp_197;
#line 873 "VectorModule.cs"
                }
#line 873 "VectorModule.cs"
                else
#line 873 "VectorModule.cs"
                {
#line 873 "VectorModule.cs"
                    csharp2cuda_temp_195 = false;
#line 873 "VectorModule.cs"
                }
#line 873 "VectorModule.cs"
                if (csharp2cuda_temp_195)
#line 873 "VectorModule.cs"
                {
#line 876 "VectorModule.cs"
                    int* csharp2cuda_temp_202 = &((output)->valid);
#line 876 "VectorModule.cs"
                    (*(csharp2cuda_temp_202) = 0);
#line 873 "VectorModule.cs"
                }
#line 877 "VectorModule.cs"
                break;
#line 872 "VectorModule.cs"
            }
#line 878 "VectorModule.cs"
        case 16:
            if (((thread) == (0)))
            {
                int index = 0;
                float csharp2cuda_temp_203 = (second)->scalar_value;
#line 882 "VectorModule.cs"
                int* csharp2cuda_temp_204 = &(index);
#line 882 "VectorModule.cs"
                bool csharp2cuda_temp_205 = mathblocks_nonnegative_integer(csharp2cuda_temp_203, csharp2cuda_temp_204);
#line 882 "VectorModule.cs"
                bool csharp2cuda_temp_206;
#line 882 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_205))))
#line 882 "VectorModule.cs"
                {
#line 882 "VectorModule.cs"
                    int csharp2cuda_temp_207 = (first)->count;
#line 882 "VectorModule.cs"
                    csharp2cuda_temp_206 = ((index) >= (csharp2cuda_temp_207));
#line 882 "VectorModule.cs"
                }
#line 882 "VectorModule.cs"
                else
#line 882 "VectorModule.cs"
                {
#line 882 "VectorModule.cs"
                    csharp2cuda_temp_206 = true;
#line 882 "VectorModule.cs"
                }
#line 882 "VectorModule.cs"
                if (csharp2cuda_temp_206)
#line 882 "VectorModule.cs"
                {
                    int* csharp2cuda_temp_208 = &((output)->valid);
#line 883 "VectorModule.cs"
                    (*(csharp2cuda_temp_208) = 0);
#line 882 "VectorModule.cs"
                }
#line 882 "VectorModule.cs"
                else
#line 882 "VectorModule.cs"
                {
#line 885 "VectorModule.cs"
                    float* csharp2cuda_temp_209 = &((output)->scalar_value);
#line 885 "VectorModule.cs"
                    float csharp2cuda_temp_210 = (a)[index];
#line 885 "VectorModule.cs"
                    (*(csharp2cuda_temp_209) = csharp2cuda_temp_210);
#line 882 "VectorModule.cs"
                }
#line 880 "VectorModule.cs"
            }
#line 887 "VectorModule.cs"
            break;
        case 17:
#line 888 "VectorModule.cs"
        case 18:
#line 890 "VectorModule.cs"
            if (((thread) == (0)))
            {
                float csharp2cuda_temp_211;
#line 892 "VectorModule.cs"
                if (((opcode) == (17)))
#line 892 "VectorModule.cs"
                {
                    int csharp2cuda_temp_212 = (first)->count;
#line 892 "VectorModule.cs"
                    csharp2cuda_temp_211 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_212);
#line 892 "VectorModule.cs"
                }
#line 892 "VectorModule.cs"
                else
#line 892 "VectorModule.cs"
                {
#line 894 "VectorModule.cs"
                    int csharp2cuda_temp_213 = (first)->count;
#line 892 "VectorModule.cs"
                    csharp2cuda_temp_211 = mathblocks_l2_norm(a, csharp2cuda_temp_213);
#line 892 "VectorModule.cs"
                }
#line 892 "VectorModule.cs"
                float norm = csharp2cuda_temp_211;
#line 895 "VectorModule.cs"
                float* csharp2cuda_temp_214 = &((output)->scalar_value);
#line 895 "VectorModule.cs"
                (*(csharp2cuda_temp_214) = norm);
                if ((!(isfinite(norm))))
#line 896 "VectorModule.cs"
                {
#line 896 "VectorModule.cs"
                    int* csharp2cuda_temp_215 = &((output)->valid);
#line 896 "VectorModule.cs"
                    (*(csharp2cuda_temp_215) = 0);
#line 896 "VectorModule.cs"
                }
#line 891 "VectorModule.cs"
            }
#line 898 "VectorModule.cs"
            break;
        case 19:
            if (((thread) == (0)))
#line 900 "VectorModule.cs"
            {
#line 900 "VectorModule.cs"
                float* csharp2cuda_temp_216 = &((output)->scalar_value);
#line 900 "VectorModule.cs"
                int csharp2cuda_temp_217 = (first)->count;
#line 900 "VectorModule.cs"
                (*(csharp2cuda_temp_216) = ((float)(csharp2cuda_temp_217)));
#line 900 "VectorModule.cs"
            }
            break;
        case 21:
            {
                int count = 0;
                float csharp2cuda_temp_218 = (third)->scalar_value;
#line 905 "VectorModule.cs"
                int* csharp2cuda_temp_219 = &(count);
#line 905 "VectorModule.cs"
                bool csharp2cuda_temp_220 = mathblocks_nonnegative_integer(csharp2cuda_temp_218, csharp2cuda_temp_219);
#line 905 "VectorModule.cs"
                bool csharp2cuda_temp_221;
#line 905 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_220))))
#line 905 "VectorModule.cs"
                {
#line 905 "VectorModule.cs"
                    csharp2cuda_temp_221 = ((count) <= (0));
#line 905 "VectorModule.cs"
                }
#line 905 "VectorModule.cs"
                else
#line 905 "VectorModule.cs"
                {
#line 905 "VectorModule.cs"
                    csharp2cuda_temp_221 = true;
#line 905 "VectorModule.cs"
                }
#line 905 "VectorModule.cs"
                bool csharp2cuda_temp_222;
#line 905 "VectorModule.cs"
                if (!(csharp2cuda_temp_221))
#line 905 "VectorModule.cs"
                {
#line 905 "VectorModule.cs"
                    csharp2cuda_temp_222 = ((count) > (mathblocks_limit_generated_vector_length()));
#line 905 "VectorModule.cs"
                }
#line 905 "VectorModule.cs"
                else
#line 905 "VectorModule.cs"
                {
#line 905 "VectorModule.cs"
                    csharp2cuda_temp_222 = true;
#line 905 "VectorModule.cs"
                }
#line 905 "VectorModule.cs"
                if (csharp2cuda_temp_222)
                {
                    if (((thread) == (0)))
#line 907 "VectorModule.cs"
                    {
#line 907 "VectorModule.cs"
                        int* csharp2cuda_temp_223 = &((output)->valid);
#line 907 "VectorModule.cs"
                        (*(csharp2cuda_temp_223) = 0);
#line 907 "VectorModule.cs"
                    }
                    break;
#line 906 "VectorModule.cs"
                }
#line 910 "VectorModule.cs"
                bool csharp2cuda_temp_224 = mathblocks_set_vector_shape(output, count, thread);
#line 910 "VectorModule.cs"
                if ((!(csharp2cuda_temp_224)))
#line 910 "VectorModule.cs"
                {
                    break;
#line 910 "VectorModule.cs"
                }
#line 912 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                if ((output)->valid)
                {
                    float start = (first)->scalar_value;
                    float end = (second)->scalar_value;
                    int csharp2cuda_temp_225 = (output)->count;
#line 917 "VectorModule.cs"
                    float csharp2cuda_temp_226;
#line 917 "VectorModule.cs"
                    if (((csharp2cuda_temp_225) == (1)))
#line 917 "VectorModule.cs"
                    {
#line 917 "VectorModule.cs"
                        csharp2cuda_temp_226 = 0.0f;
#line 917 "VectorModule.cs"
                    }
#line 917 "VectorModule.cs"
                    else
#line 917 "VectorModule.cs"
                    {
#line 917 "VectorModule.cs"
                        int csharp2cuda_temp_227 = (output)->count;
#line 917 "VectorModule.cs"
                        csharp2cuda_temp_226 = __fdiv_rn(__fsub_rn(end, start), ((float)(csharp2cuda_i32_sub(csharp2cuda_temp_227, 1))));
#line 917 "VectorModule.cs"
                    }
#line 917 "VectorModule.cs"
                    float step = csharp2cuda_temp_226;
                    {
#line 918 "VectorModule.cs"
                        int index = row;
#line 918 "VectorModule.cs"
                        while (true)
#line 918 "VectorModule.cs"
                        {
#line 918 "VectorModule.cs"
                            int csharp2cuda_temp_230 = (output)->count;
#line 918 "VectorModule.cs"
                            if (!(((index) < (csharp2cuda_temp_230))))
#line 918 "VectorModule.cs"
                                break;
                            {
#line 921 "VectorModule.cs"
                                float* csharp2cuda_temp_231 = &((result)[index]);
#line 921 "VectorModule.cs"
                                int csharp2cuda_temp_232 = (output)->count;
#line 921 "VectorModule.cs"
                                float csharp2cuda_temp_233;
#line 921 "VectorModule.cs"
                                if (((csharp2cuda_temp_232) == (1)))
#line 921 "VectorModule.cs"
                                {
#line 921 "VectorModule.cs"
                                    csharp2cuda_temp_233 = start;
#line 921 "VectorModule.cs"
                                }
#line 921 "VectorModule.cs"
                                else
#line 921 "VectorModule.cs"
                                {
#line 921 "VectorModule.cs"
                                    int csharp2cuda_temp_234 = (output)->count;
#line 921 "VectorModule.cs"
                                    float csharp2cuda_temp_235;
#line 921 "VectorModule.cs"
                                    if (((index) == (csharp2cuda_i32_sub(csharp2cuda_temp_234, 1))))
#line 921 "VectorModule.cs"
                                    {
#line 921 "VectorModule.cs"
                                        csharp2cuda_temp_235 = end;
#line 921 "VectorModule.cs"
                                    }
#line 921 "VectorModule.cs"
                                    else
#line 921 "VectorModule.cs"
                                    {
#line 921 "VectorModule.cs"
                                        csharp2cuda_temp_235 = __fadd_rn(start, __fmul_rn(step, ((float)(index))));
#line 921 "VectorModule.cs"
                                    }
#line 921 "VectorModule.cs"
                                    csharp2cuda_temp_233 = csharp2cuda_temp_235;
#line 921 "VectorModule.cs"
                                }
#line 921 "VectorModule.cs"
                                (*(csharp2cuda_temp_231) = csharp2cuda_temp_233);
                                float csharp2cuda_temp_236 = (result)[index];
#line 922 "VectorModule.cs"
                                if ((!(isfinite(csharp2cuda_temp_236))))
#line 922 "VectorModule.cs"
                                {
#line 922 "VectorModule.cs"
                                    atomicExch(&((output)->valid), 0);
#line 922 "VectorModule.cs"
                                }
#line 919 "VectorModule.cs"
                            }
#line 918 "VectorModule.cs"
                            int* csharp2cuda_temp_228 = &(index);
#line 918 "VectorModule.cs"
                            int csharp2cuda_temp_229 = *(csharp2cuda_temp_228);
#line 918 "VectorModule.cs"
                            (*(csharp2cuda_temp_228) = csharp2cuda_i32_add(csharp2cuda_temp_229, threads));
#line 918 "VectorModule.cs"
                        }
#line 918 "VectorModule.cs"
                    }
#line 914 "VectorModule.cs"
                }
#line 925 "VectorModule.cs"
                break;
#line 903 "VectorModule.cs"
            }
#line 927 "VectorModule.cs"
        case 22:
#line 927 "VectorModule.cs"
        case 25:
#line 929 "VectorModule.cs"
            if (((thread) == (0)))
            {
                int csharp2cuda_temp_237 = (first)->count;
#line 931 "VectorModule.cs"
                if (((csharp2cuda_temp_237) <= (0)))
                {
                    int* csharp2cuda_temp_238 = &((output)->valid);
#line 933 "VectorModule.cs"
                    (*(csharp2cuda_temp_238) = 0);
                    break;
#line 932 "VectorModule.cs"
                }
#line 936 "VectorModule.cs"
                float selected = (a)[0];
                {
#line 937 "VectorModule.cs"
                    int index = 1;
#line 937 "VectorModule.cs"
                    while (true)
#line 937 "VectorModule.cs"
                    {
#line 937 "VectorModule.cs"
                        int csharp2cuda_temp_240 = (first)->count;
#line 937 "VectorModule.cs"
                        if (!(((index) < (csharp2cuda_temp_240))))
#line 937 "VectorModule.cs"
                            break;
                        float* csharp2cuda_temp_241 = &(selected);
#line 938 "VectorModule.cs"
                        float csharp2cuda_temp_242;
#line 938 "VectorModule.cs"
                        if (((opcode) == (22)))
#line 938 "VectorModule.cs"
                        {
                            float csharp2cuda_temp_243 = (a)[index];
#line 938 "VectorModule.cs"
                            csharp2cuda_temp_242 = mathblocks_maximum(selected, csharp2cuda_temp_243);
#line 938 "VectorModule.cs"
                        }
#line 938 "VectorModule.cs"
                        else
#line 938 "VectorModule.cs"
                        {
#line 940 "VectorModule.cs"
                            float csharp2cuda_temp_244 = (a)[index];
#line 938 "VectorModule.cs"
                            csharp2cuda_temp_242 = mathblocks_minimum(selected, csharp2cuda_temp_244);
#line 938 "VectorModule.cs"
                        }
#line 938 "VectorModule.cs"
                        (*(csharp2cuda_temp_241) = csharp2cuda_temp_242);
#line 937 "VectorModule.cs"
                        int* csharp2cuda_temp_239 = &(index);
#line 937 "VectorModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_239));
#line 937 "VectorModule.cs"
                    }
#line 937 "VectorModule.cs"
                }
#line 941 "VectorModule.cs"
                float* csharp2cuda_temp_245 = &((output)->scalar_value);
#line 941 "VectorModule.cs"
                (*(csharp2cuda_temp_245) = selected);
#line 930 "VectorModule.cs"
            }
#line 943 "VectorModule.cs"
            break;
        case 23:
#line 944 "VectorModule.cs"
        case 48:
#line 946 "VectorModule.cs"
            if (((thread) == (0)))
            {
                int csharp2cuda_temp_246 = (first)->count;
#line 948 "VectorModule.cs"
                float sum = mathblocks_compensated_sum(a, csharp2cuda_temp_246);
                float* csharp2cuda_temp_247 = &((output)->scalar_value);
#line 949 "VectorModule.cs"
                float csharp2cuda_temp_248;
#line 949 "VectorModule.cs"
                if (((opcode) == (23)))
#line 949 "VectorModule.cs"
                {
#line 949 "VectorModule.cs"
                    int csharp2cuda_temp_249 = (first)->count;
#line 949 "VectorModule.cs"
                    csharp2cuda_temp_248 = __fdiv_rn(sum, ((float)(csharp2cuda_temp_249)));
#line 949 "VectorModule.cs"
                }
#line 949 "VectorModule.cs"
                else
#line 949 "VectorModule.cs"
                {
#line 949 "VectorModule.cs"
                    csharp2cuda_temp_248 = sum;
#line 949 "VectorModule.cs"
                }
#line 949 "VectorModule.cs"
                (*(csharp2cuda_temp_247) = csharp2cuda_temp_248);
                float csharp2cuda_temp_250 = (output)->scalar_value;
#line 950 "VectorModule.cs"
                if ((!(isfinite(csharp2cuda_temp_250))))
#line 950 "VectorModule.cs"
                {
#line 950 "VectorModule.cs"
                    int* csharp2cuda_temp_251 = &((output)->valid);
#line 950 "VectorModule.cs"
                    (*(csharp2cuda_temp_251) = 0);
#line 950 "VectorModule.cs"
                }
#line 947 "VectorModule.cs"
            }
#line 952 "VectorModule.cs"
            break;
        case 24:
#line 953 "VectorModule.cs"
        case 35:
#line 955 "VectorModule.cs"
            if (((thread) == (0)))
            {
                float csharp2cuda_temp_252;
#line 957 "VectorModule.cs"
                if (((opcode) == (24)))
#line 957 "VectorModule.cs"
                {
#line 957 "VectorModule.cs"
                    csharp2cuda_temp_252 = 0.5f;
#line 957 "VectorModule.cs"
                }
#line 957 "VectorModule.cs"
                else
#line 957 "VectorModule.cs"
                {
#line 957 "VectorModule.cs"
                    csharp2cuda_temp_252 = (second)->scalar_value;
#line 957 "VectorModule.cs"
                }
#line 957 "VectorModule.cs"
                float probability = csharp2cuda_temp_252;
                int csharp2cuda_temp_253 = (first)->count;
#line 958 "VectorModule.cs"
                bool csharp2cuda_temp_254;
#line 958 "VectorModule.cs"
                if (!(((csharp2cuda_temp_253) <= (0))))
#line 958 "VectorModule.cs"
                {
#line 958 "VectorModule.cs"
                    unsigned long long csharp2cuda_temp_255 = (output)->scratch_pointer;
#line 958 "VectorModule.cs"
                    csharp2cuda_temp_254 = ((csharp2cuda_temp_255) == (((unsigned long long)(0))));
#line 958 "VectorModule.cs"
                }
#line 958 "VectorModule.cs"
                else
#line 958 "VectorModule.cs"
                {
#line 958 "VectorModule.cs"
                    csharp2cuda_temp_254 = true;
#line 958 "VectorModule.cs"
                }
#line 958 "VectorModule.cs"
                bool csharp2cuda_temp_256;
#line 958 "VectorModule.cs"
                if (!(csharp2cuda_temp_254))
#line 958 "VectorModule.cs"
                {
#line 958 "VectorModule.cs"
                    csharp2cuda_temp_256 = ((probability) < (0.0f));
#line 958 "VectorModule.cs"
                }
#line 958 "VectorModule.cs"
                else
#line 958 "VectorModule.cs"
                {
#line 958 "VectorModule.cs"
                    csharp2cuda_temp_256 = true;
#line 958 "VectorModule.cs"
                }
#line 958 "VectorModule.cs"
                bool csharp2cuda_temp_257;
#line 958 "VectorModule.cs"
                if (!(csharp2cuda_temp_256))
#line 958 "VectorModule.cs"
                {
#line 958 "VectorModule.cs"
                    csharp2cuda_temp_257 = ((probability) > (1.0f));
#line 958 "VectorModule.cs"
                }
#line 958 "VectorModule.cs"
                else
#line 958 "VectorModule.cs"
                {
#line 958 "VectorModule.cs"
                    csharp2cuda_temp_257 = true;
#line 958 "VectorModule.cs"
                }
#line 958 "VectorModule.cs"
                if (csharp2cuda_temp_257)
#line 958 "VectorModule.cs"
                {
#line 960 "VectorModule.cs"
                    int* csharp2cuda_temp_258 = &((output)->valid);
#line 960 "VectorModule.cs"
                    (*(csharp2cuda_temp_258) = 0);
#line 958 "VectorModule.cs"
                }
#line 958 "VectorModule.cs"
                else
#line 962 "VectorModule.cs"
                {
                    float* csharp2cuda_temp_259 = &((output)->scalar_value);
#line 963 "VectorModule.cs"
                    float csharp2cuda_temp_260 = mathblocks_quantile(first, output, probability);
#line 963 "VectorModule.cs"
                    (*(csharp2cuda_temp_259) = csharp2cuda_temp_260);
                    float csharp2cuda_temp_261 = (output)->scalar_value;
#line 964 "VectorModule.cs"
                    if ((!(isfinite(csharp2cuda_temp_261))))
#line 964 "VectorModule.cs"
                    {
#line 964 "VectorModule.cs"
                        int* csharp2cuda_temp_262 = &((output)->valid);
#line 964 "VectorModule.cs"
                        (*(csharp2cuda_temp_262) = 0);
#line 964 "VectorModule.cs"
                    }
#line 962 "VectorModule.cs"
                }
#line 956 "VectorModule.cs"
            }
#line 967 "VectorModule.cs"
            break;
        case 28:
#line 968 "VectorModule.cs"
        case 29:
#line 968 "VectorModule.cs"
            {
#line 970 "VectorModule.cs"
                int csharp2cuda_temp_263 = (first)->count;
#line 970 "VectorModule.cs"
                bool csharp2cuda_temp_264 = mathblocks_set_vector_shape(output, csharp2cuda_temp_263, thread);
#line 970 "VectorModule.cs"
                if ((!(csharp2cuda_temp_264)))
#line 970 "VectorModule.cs"
                {
                    break;
#line 970 "VectorModule.cs"
                }
#line 972 "VectorModule.cs"
                if (((thread) == (0)))
                {
                    float* csharp2cuda_temp_265 = &((output)->scalar_value);
#line 974 "VectorModule.cs"
                    float csharp2cuda_temp_266;
#line 974 "VectorModule.cs"
                    if (((opcode) == (28)))
#line 974 "VectorModule.cs"
                    {
                        int csharp2cuda_temp_267 = (first)->count;
#line 974 "VectorModule.cs"
                        csharp2cuda_temp_266 = mathblocks_compensated_absolute_sum(a, csharp2cuda_temp_267);
#line 974 "VectorModule.cs"
                    }
#line 974 "VectorModule.cs"
                    else
#line 974 "VectorModule.cs"
                    {
#line 976 "VectorModule.cs"
                        int csharp2cuda_temp_268 = (first)->count;
#line 974 "VectorModule.cs"
                        csharp2cuda_temp_266 = mathblocks_l2_norm(a, csharp2cuda_temp_268);
#line 974 "VectorModule.cs"
                    }
#line 974 "VectorModule.cs"
                    (*(csharp2cuda_temp_265) = csharp2cuda_temp_266);
#line 973 "VectorModule.cs"
                }
#line 981 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                float norm_value = (output)->scalar_value;
                {
#line 983 "VectorModule.cs"
                    bool csharp2cuda_temp_269 = (output)->valid;
#line 983 "VectorModule.cs"
                    int csharp2cuda_temp_270;
#line 983 "VectorModule.cs"
                    if (csharp2cuda_temp_269)
#line 983 "VectorModule.cs"
                    {
#line 983 "VectorModule.cs"
                        csharp2cuda_temp_270 = row;
#line 983 "VectorModule.cs"
                    }
#line 983 "VectorModule.cs"
                    else
#line 983 "VectorModule.cs"
                    {
#line 983 "VectorModule.cs"
                        csharp2cuda_temp_270 = 2147483647;
#line 983 "VectorModule.cs"
                    }
#line 983 "VectorModule.cs"
                    int index = csharp2cuda_temp_270;
#line 983 "VectorModule.cs"
                    while (true)
#line 983 "VectorModule.cs"
                    {
#line 983 "VectorModule.cs"
                        if (!(((index) < (first_count))))
#line 983 "VectorModule.cs"
                            break;
                        {
                            float* csharp2cuda_temp_273 = &((result)[index]);
#line 985 "VectorModule.cs"
                            float csharp2cuda_temp_274 = (a)[index];
#line 985 "VectorModule.cs"
                            float csharp2cuda_temp_275 = __fdiv_rn(1.0f, norm_value);
#line 985 "VectorModule.cs"
                            (*(csharp2cuda_temp_273) = __fmul_rn(csharp2cuda_temp_274, csharp2cuda_temp_275));
                            float csharp2cuda_temp_276 = (result)[index];
#line 986 "VectorModule.cs"
                            if ((!(isfinite(csharp2cuda_temp_276))))
#line 986 "VectorModule.cs"
                            {
#line 986 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
#line 986 "VectorModule.cs"
                            }
#line 984 "VectorModule.cs"
                        }
#line 983 "VectorModule.cs"
                        int* csharp2cuda_temp_271 = &(index);
#line 983 "VectorModule.cs"
                        int csharp2cuda_temp_272 = *(csharp2cuda_temp_271);
#line 983 "VectorModule.cs"
                        (*(csharp2cuda_temp_271) = csharp2cuda_i32_add(csharp2cuda_temp_272, threads));
#line 983 "VectorModule.cs"
                    }
#line 983 "VectorModule.cs"
                }
#line 988 "VectorModule.cs"
                break;
#line 968 "VectorModule.cs"
            }
#line 989 "VectorModule.cs"
        case 30:
#line 989 "VectorModule.cs"
            {
                bool csharp2cuda_temp_277 = mathblocks_set_vector_shape(output, 2, thread);
#line 990 "VectorModule.cs"
                if ((!(csharp2cuda_temp_277)))
#line 990 "VectorModule.cs"
                {
                    break;
#line 990 "VectorModule.cs"
                }
#line 992 "VectorModule.cs"
                if (((thread) == (0)))
                {
                    float* csharp2cuda_temp_278 = &((result)[0]);
#line 994 "VectorModule.cs"
                    float csharp2cuda_temp_279 = (first)->scalar_value;
#line 994 "VectorModule.cs"
                    (*(csharp2cuda_temp_278) = csharp2cuda_temp_279);
                    float* csharp2cuda_temp_280 = &((result)[1]);
#line 995 "VectorModule.cs"
                    float csharp2cuda_temp_281 = (second)->scalar_value;
#line 995 "VectorModule.cs"
                    (*(csharp2cuda_temp_280) = csharp2cuda_temp_281);
#line 993 "VectorModule.cs"
                }
#line 997 "VectorModule.cs"
                break;
#line 989 "VectorModule.cs"
            }
#line 998 "VectorModule.cs"
        case 31:
#line 998 "VectorModule.cs"
        case 41:
#line 998 "VectorModule.cs"
        case 45:
#line 998 "VectorModule.cs"
            {
#line 1001 "VectorModule.cs"
                int csharp2cuda_temp_282 = (first)->count;
#line 1001 "VectorModule.cs"
                bool csharp2cuda_temp_283 = mathblocks_set_vector_shape(output, csharp2cuda_temp_282, thread);
#line 1001 "VectorModule.cs"
                if ((!(csharp2cuda_temp_283)))
#line 1001 "VectorModule.cs"
                {
                    break;
#line 1001 "VectorModule.cs"
                }
#line 1003 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                {
#line 1004 "VectorModule.cs"
                    bool csharp2cuda_temp_284 = (output)->valid;
#line 1004 "VectorModule.cs"
                    int csharp2cuda_temp_285;
#line 1004 "VectorModule.cs"
                    if (csharp2cuda_temp_284)
#line 1004 "VectorModule.cs"
                    {
#line 1004 "VectorModule.cs"
                        csharp2cuda_temp_285 = row;
#line 1004 "VectorModule.cs"
                    }
#line 1004 "VectorModule.cs"
                    else
#line 1004 "VectorModule.cs"
                    {
#line 1004 "VectorModule.cs"
                        csharp2cuda_temp_285 = 2147483647;
#line 1004 "VectorModule.cs"
                    }
#line 1004 "VectorModule.cs"
                    int index = csharp2cuda_temp_285;
#line 1004 "VectorModule.cs"
                    while (true)
#line 1004 "VectorModule.cs"
                    {
#line 1004 "VectorModule.cs"
                        if (!(((index) < (first_count))))
#line 1004 "VectorModule.cs"
                            break;
                        {
                            float csharp2cuda_temp_288;
#line 1006 "VectorModule.cs"
                            if (((opcode) == (31)))
#line 1006 "VectorModule.cs"
                            {
#line 1006 "VectorModule.cs"
                                float csharp2cuda_temp_289 = (a)[index];
#line 1006 "VectorModule.cs"
                                csharp2cuda_temp_288 = mathblocks_maximum(csharp2cuda_temp_289, 0.0f);
#line 1006 "VectorModule.cs"
                            }
#line 1006 "VectorModule.cs"
                            else
#line 1006 "VectorModule.cs"
                            {
                                float csharp2cuda_temp_290;
#line 1007 "VectorModule.cs"
                                if (((opcode) == (41)))
#line 1007 "VectorModule.cs"
                                {
#line 1007 "VectorModule.cs"
                                    float csharp2cuda_temp_291 = (a)[index];
#line 1007 "VectorModule.cs"
                                    float csharp2cuda_temp_292 = (a)[index];
#line 1007 "VectorModule.cs"
                                    csharp2cuda_temp_290 = ((float)(csharp2cuda_i32_sub(((((csharp2cuda_temp_291) > (0.0f))) ? 1 : 0), ((((csharp2cuda_temp_292) < (0.0f))) ? 1 : 0))));
#line 1007 "VectorModule.cs"
                                }
#line 1007 "VectorModule.cs"
                                else
#line 1007 "VectorModule.cs"
                                {
                                    float csharp2cuda_temp_293 = (a)[index];
#line 1008 "VectorModule.cs"
                                    float csharp2cuda_temp_294 = (a)[index];
#line 1007 "VectorModule.cs"
                                    csharp2cuda_temp_290 = __fmul_rn(csharp2cuda_temp_293, csharp2cuda_temp_294);
#line 1007 "VectorModule.cs"
                                }
#line 1006 "VectorModule.cs"
                                csharp2cuda_temp_288 = csharp2cuda_temp_290;
#line 1006 "VectorModule.cs"
                            }
#line 1006 "VectorModule.cs"
                            float value = csharp2cuda_temp_288;
#line 1009 "VectorModule.cs"
                            float* csharp2cuda_temp_295 = &((result)[index]);
#line 1009 "VectorModule.cs"
                            (*(csharp2cuda_temp_295) = value);
                            bool csharp2cuda_temp_296;
#line 1010 "VectorModule.cs"
                            if (((opcode) != (45)))
#line 1010 "VectorModule.cs"
                            {
#line 1010 "VectorModule.cs"
                                float csharp2cuda_temp_297 = (a)[index];
#line 1010 "VectorModule.cs"
                                csharp2cuda_temp_296 = (!(isfinite(csharp2cuda_temp_297)));
#line 1010 "VectorModule.cs"
                            }
#line 1010 "VectorModule.cs"
                            else
#line 1010 "VectorModule.cs"
                            {
#line 1010 "VectorModule.cs"
                                csharp2cuda_temp_296 = false;
#line 1010 "VectorModule.cs"
                            }
#line 1010 "VectorModule.cs"
                            bool csharp2cuda_temp_298;
#line 1010 "VectorModule.cs"
                            if (!(csharp2cuda_temp_296))
#line 1010 "VectorModule.cs"
                            {
#line 1010 "VectorModule.cs"
                                csharp2cuda_temp_298 = (!(isfinite(value)));
#line 1010 "VectorModule.cs"
                            }
#line 1010 "VectorModule.cs"
                            else
#line 1010 "VectorModule.cs"
                            {
#line 1010 "VectorModule.cs"
                                csharp2cuda_temp_298 = true;
#line 1010 "VectorModule.cs"
                            }
#line 1010 "VectorModule.cs"
                            if (csharp2cuda_temp_298)
#line 1010 "VectorModule.cs"
                            {
#line 1010 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
#line 1010 "VectorModule.cs"
                            }
#line 1005 "VectorModule.cs"
                        }
#line 1004 "VectorModule.cs"
                        int* csharp2cuda_temp_286 = &(index);
#line 1004 "VectorModule.cs"
                        int csharp2cuda_temp_287 = *(csharp2cuda_temp_286);
#line 1004 "VectorModule.cs"
                        (*(csharp2cuda_temp_286) = csharp2cuda_i32_add(csharp2cuda_temp_287, threads));
#line 1004 "VectorModule.cs"
                    }
#line 1004 "VectorModule.cs"
                }
#line 1012 "VectorModule.cs"
                break;
#line 998 "VectorModule.cs"
            }
#line 1013 "VectorModule.cs"
        case 32:
#line 1013 "VectorModule.cs"
            {
                int csharp2cuda_temp_299 = (first)->count;
#line 1014 "VectorModule.cs"
                bool csharp2cuda_temp_300 = mathblocks_set_vector_shape(output, csharp2cuda_temp_299, thread);
#line 1014 "VectorModule.cs"
                if ((!(csharp2cuda_temp_300)))
#line 1014 "VectorModule.cs"
                {
                    break;
#line 1014 "VectorModule.cs"
                }
#line 1016 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                {
#line 1017 "VectorModule.cs"
                    bool csharp2cuda_temp_301 = (output)->valid;
#line 1017 "VectorModule.cs"
                    int csharp2cuda_temp_302;
#line 1017 "VectorModule.cs"
                    if (csharp2cuda_temp_301)
#line 1017 "VectorModule.cs"
                    {
#line 1017 "VectorModule.cs"
                        csharp2cuda_temp_302 = row;
#line 1017 "VectorModule.cs"
                    }
#line 1017 "VectorModule.cs"
                    else
#line 1017 "VectorModule.cs"
                    {
#line 1017 "VectorModule.cs"
                        csharp2cuda_temp_302 = 2147483647;
#line 1017 "VectorModule.cs"
                    }
#line 1017 "VectorModule.cs"
                    int index = csharp2cuda_temp_302;
#line 1017 "VectorModule.cs"
                    while (true)
#line 1017 "VectorModule.cs"
                    {
#line 1017 "VectorModule.cs"
                        if (!(((index) < (first_count))))
#line 1017 "VectorModule.cs"
                            break;
                        {
                            float* csharp2cuda_temp_305 = &((result)[index]);
#line 1019 "VectorModule.cs"
                            float csharp2cuda_temp_306 = (a)[index];
#line 1019 "VectorModule.cs"
                            (*(csharp2cuda_temp_305) = mathblocks_power(csharp2cuda_temp_306, second_scalar));
                            float csharp2cuda_temp_307 = (a)[index];
#line 1020 "VectorModule.cs"
                            bool csharp2cuda_temp_308;
#line 1020 "VectorModule.cs"
                            if (!((!(isfinite(csharp2cuda_temp_307)))))
#line 1020 "VectorModule.cs"
                            {
#line 1020 "VectorModule.cs"
                                float csharp2cuda_temp_309 = (result)[index];
#line 1020 "VectorModule.cs"
                                csharp2cuda_temp_308 = (!(isfinite(csharp2cuda_temp_309)));
#line 1020 "VectorModule.cs"
                            }
#line 1020 "VectorModule.cs"
                            else
#line 1020 "VectorModule.cs"
                            {
#line 1020 "VectorModule.cs"
                                csharp2cuda_temp_308 = true;
#line 1020 "VectorModule.cs"
                            }
#line 1020 "VectorModule.cs"
                            if (csharp2cuda_temp_308)
#line 1020 "VectorModule.cs"
                            {
#line 1020 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
#line 1020 "VectorModule.cs"
                            }
#line 1018 "VectorModule.cs"
                        }
#line 1017 "VectorModule.cs"
                        int* csharp2cuda_temp_303 = &(index);
#line 1017 "VectorModule.cs"
                        int csharp2cuda_temp_304 = *(csharp2cuda_temp_303);
#line 1017 "VectorModule.cs"
                        (*(csharp2cuda_temp_303) = csharp2cuda_i32_add(csharp2cuda_temp_304, threads));
#line 1017 "VectorModule.cs"
                    }
#line 1017 "VectorModule.cs"
                }
#line 1022 "VectorModule.cs"
                break;
#line 1013 "VectorModule.cs"
            }
#line 1023 "VectorModule.cs"
        case 33:
#line 1023 "VectorModule.cs"
            {
                int csharp2cuda_temp_310 = (first)->count;
#line 1024 "VectorModule.cs"
                bool csharp2cuda_temp_311 = mathblocks_set_vector_shape(output, csharp2cuda_i32_add(csharp2cuda_temp_310, 1), thread);
#line 1024 "VectorModule.cs"
                if ((!(csharp2cuda_temp_311)))
#line 1024 "VectorModule.cs"
                {
                    break;
#line 1024 "VectorModule.cs"
                }
#line 1026 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                bool csharp2cuda_temp_312;
#line 1027 "VectorModule.cs"
                if (((thread) == (0)))
#line 1027 "VectorModule.cs"
                {
#line 1027 "VectorModule.cs"
                    csharp2cuda_temp_312 = (output)->valid;
#line 1027 "VectorModule.cs"
                }
#line 1027 "VectorModule.cs"
                else
#line 1027 "VectorModule.cs"
                {
#line 1027 "VectorModule.cs"
                    csharp2cuda_temp_312 = false;
#line 1027 "VectorModule.cs"
                }
#line 1027 "VectorModule.cs"
                if (csharp2cuda_temp_312)
                {
                    float* csharp2cuda_temp_313 = &((result)[0]);
#line 1029 "VectorModule.cs"
                    float csharp2cuda_temp_314 = (second)->scalar_value;
#line 1029 "VectorModule.cs"
                    (*(csharp2cuda_temp_313) = csharp2cuda_temp_314);
                    float csharp2cuda_temp_315 = (second)->scalar_value;
#line 1030 "VectorModule.cs"
                    if ((!(isfinite(csharp2cuda_temp_315))))
#line 1030 "VectorModule.cs"
                    {
#line 1030 "VectorModule.cs"
                        atomicExch(&((output)->valid), 0);
#line 1030 "VectorModule.cs"
                    }
#line 1028 "VectorModule.cs"
                }
#line 1032 "VectorModule.cs"
                {
#line 1032 "VectorModule.cs"
                    bool csharp2cuda_temp_316 = (output)->valid;
#line 1032 "VectorModule.cs"
                    int csharp2cuda_temp_317;
#line 1032 "VectorModule.cs"
                    if (csharp2cuda_temp_316)
#line 1032 "VectorModule.cs"
                    {
#line 1032 "VectorModule.cs"
                        csharp2cuda_temp_317 = row;
#line 1032 "VectorModule.cs"
                    }
#line 1032 "VectorModule.cs"
                    else
#line 1032 "VectorModule.cs"
                    {
#line 1032 "VectorModule.cs"
                        csharp2cuda_temp_317 = 2147483647;
#line 1032 "VectorModule.cs"
                    }
#line 1032 "VectorModule.cs"
                    int index = csharp2cuda_temp_317;
#line 1032 "VectorModule.cs"
                    while (true)
#line 1032 "VectorModule.cs"
                    {
#line 1032 "VectorModule.cs"
                        if (!(((index) < (first_count))))
#line 1032 "VectorModule.cs"
                            break;
                        {
                            float* csharp2cuda_temp_320 = &((result)[csharp2cuda_i32_add(index, 1)]);
#line 1034 "VectorModule.cs"
                            float csharp2cuda_temp_321 = (a)[index];
#line 1034 "VectorModule.cs"
                            (*(csharp2cuda_temp_320) = csharp2cuda_temp_321);
                            float csharp2cuda_temp_322 = (a)[index];
#line 1035 "VectorModule.cs"
                            if ((!(isfinite(csharp2cuda_temp_322))))
#line 1035 "VectorModule.cs"
                            {
#line 1035 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
#line 1035 "VectorModule.cs"
                            }
#line 1033 "VectorModule.cs"
                        }
#line 1032 "VectorModule.cs"
                        int* csharp2cuda_temp_318 = &(index);
#line 1032 "VectorModule.cs"
                        int csharp2cuda_temp_319 = *(csharp2cuda_temp_318);
#line 1032 "VectorModule.cs"
                        (*(csharp2cuda_temp_318) = csharp2cuda_i32_add(csharp2cuda_temp_319, threads));
#line 1032 "VectorModule.cs"
                    }
#line 1032 "VectorModule.cs"
                }
#line 1037 "VectorModule.cs"
                break;
#line 1023 "VectorModule.cs"
            }
#line 1038 "VectorModule.cs"
        case 34:
            if (((thread) == (0)))
            {
                float product = 1.0f;
                {
#line 1042 "VectorModule.cs"
                    int index = 0;
#line 1042 "VectorModule.cs"
                    while (true)
#line 1042 "VectorModule.cs"
                    {
#line 1042 "VectorModule.cs"
                        int csharp2cuda_temp_324 = (first)->count;
#line 1042 "VectorModule.cs"
                        if (!(((index) < (csharp2cuda_temp_324))))
#line 1042 "VectorModule.cs"
                            break;
#line 1042 "VectorModule.cs"
                        float* csharp2cuda_temp_325 = &(product);
#line 1042 "VectorModule.cs"
                        float csharp2cuda_temp_326 = *(csharp2cuda_temp_325);
#line 1042 "VectorModule.cs"
                        float csharp2cuda_temp_327 = (a)[index];
#line 1042 "VectorModule.cs"
                        (*(csharp2cuda_temp_325) = __fmul_rn(csharp2cuda_temp_326, csharp2cuda_temp_327));
#line 1042 "VectorModule.cs"
                        int* csharp2cuda_temp_323 = &(index);
#line 1042 "VectorModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_323));
#line 1042 "VectorModule.cs"
                    }
#line 1042 "VectorModule.cs"
                }
                float* csharp2cuda_temp_328 = &((output)->scalar_value);
#line 1043 "VectorModule.cs"
                (*(csharp2cuda_temp_328) = product);
                if ((!(isfinite(product))))
#line 1044 "VectorModule.cs"
                {
#line 1044 "VectorModule.cs"
                    int* csharp2cuda_temp_329 = &((output)->valid);
#line 1044 "VectorModule.cs"
                    (*(csharp2cuda_temp_329) = 0);
#line 1044 "VectorModule.cs"
                }
#line 1040 "VectorModule.cs"
            }
#line 1046 "VectorModule.cs"
            break;
        case 36:
#line 1047 "VectorModule.cs"
            {
                int csharp2cuda_temp_330 = (first)->count;
#line 1048 "VectorModule.cs"
                bool csharp2cuda_temp_331 = mathblocks_set_vector_shape(output, csharp2cuda_temp_330, thread);
#line 1048 "VectorModule.cs"
                if ((!(csharp2cuda_temp_331)))
#line 1048 "VectorModule.cs"
                {
                    break;
#line 1048 "VectorModule.cs"
                }
#line 1050 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                {
#line 1051 "VectorModule.cs"
                    bool csharp2cuda_temp_332 = (output)->valid;
#line 1051 "VectorModule.cs"
                    int csharp2cuda_temp_333;
#line 1051 "VectorModule.cs"
                    if (csharp2cuda_temp_332)
#line 1051 "VectorModule.cs"
                    {
#line 1051 "VectorModule.cs"
                        csharp2cuda_temp_333 = row;
#line 1051 "VectorModule.cs"
                    }
#line 1051 "VectorModule.cs"
                    else
#line 1051 "VectorModule.cs"
                    {
#line 1051 "VectorModule.cs"
                        csharp2cuda_temp_333 = 2147483647;
#line 1051 "VectorModule.cs"
                    }
#line 1051 "VectorModule.cs"
                    int index = csharp2cuda_temp_333;
#line 1051 "VectorModule.cs"
                    while (true)
#line 1051 "VectorModule.cs"
                    {
#line 1051 "VectorModule.cs"
                        if (!(((index) < (first_count))))
#line 1051 "VectorModule.cs"
                            break;
                        {
#line 1055 "VectorModule.cs"
                            float* csharp2cuda_temp_336 = &((result)[index]);
#line 1055 "VectorModule.cs"
                            float csharp2cuda_temp_337 = mathblocks_vector_rank_at(a, first_count, index);
#line 1055 "VectorModule.cs"
                            (*(csharp2cuda_temp_336) = csharp2cuda_temp_337);
                            float csharp2cuda_temp_338 = (a)[index];
#line 1056 "VectorModule.cs"
                            if ((!(isfinite(csharp2cuda_temp_338))))
#line 1056 "VectorModule.cs"
                            {
#line 1056 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
#line 1056 "VectorModule.cs"
                            }
#line 1052 "VectorModule.cs"
                        }
#line 1051 "VectorModule.cs"
                        int* csharp2cuda_temp_334 = &(index);
#line 1051 "VectorModule.cs"
                        int csharp2cuda_temp_335 = *(csharp2cuda_temp_334);
#line 1051 "VectorModule.cs"
                        (*(csharp2cuda_temp_334) = csharp2cuda_i32_add(csharp2cuda_temp_335, threads));
#line 1051 "VectorModule.cs"
                    }
#line 1051 "VectorModule.cs"
                }
#line 1058 "VectorModule.cs"
                break;
#line 1047 "VectorModule.cs"
            }
#line 1059 "VectorModule.cs"
        case 37:
            {
                int count = 0;
                float csharp2cuda_temp_339 = (second)->scalar_value;
#line 1062 "VectorModule.cs"
                int* csharp2cuda_temp_340 = &(count);
#line 1062 "VectorModule.cs"
                bool csharp2cuda_temp_341 = mathblocks_nonnegative_integer(csharp2cuda_temp_339, csharp2cuda_temp_340);
#line 1062 "VectorModule.cs"
                bool csharp2cuda_temp_342;
#line 1062 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_341))))
#line 1062 "VectorModule.cs"
                {
#line 1062 "VectorModule.cs"
                    csharp2cuda_temp_342 = ((count) > (mathblocks_limit_generated_vector_length()));
#line 1062 "VectorModule.cs"
                }
#line 1062 "VectorModule.cs"
                else
#line 1062 "VectorModule.cs"
                {
#line 1062 "VectorModule.cs"
                    csharp2cuda_temp_342 = true;
#line 1062 "VectorModule.cs"
                }
#line 1062 "VectorModule.cs"
                if (csharp2cuda_temp_342)
                {
                    if (((thread) == (0)))
#line 1064 "VectorModule.cs"
                    {
#line 1064 "VectorModule.cs"
                        int* csharp2cuda_temp_343 = &((output)->valid);
#line 1064 "VectorModule.cs"
                        (*(csharp2cuda_temp_343) = 0);
#line 1064 "VectorModule.cs"
                    }
                    break;
#line 1063 "VectorModule.cs"
                }
#line 1067 "VectorModule.cs"
                bool csharp2cuda_temp_344 = mathblocks_set_vector_shape(output, count, thread);
#line 1067 "VectorModule.cs"
                if ((!(csharp2cuda_temp_344)))
#line 1067 "VectorModule.cs"
                {
                    break;
#line 1067 "VectorModule.cs"
                }
#line 1069 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                {
#line 1070 "VectorModule.cs"
                    bool csharp2cuda_temp_345 = (output)->valid;
#line 1070 "VectorModule.cs"
                    int csharp2cuda_temp_346;
#line 1070 "VectorModule.cs"
                    if (csharp2cuda_temp_345)
#line 1070 "VectorModule.cs"
                    {
#line 1070 "VectorModule.cs"
                        csharp2cuda_temp_346 = row;
#line 1070 "VectorModule.cs"
                    }
#line 1070 "VectorModule.cs"
                    else
#line 1070 "VectorModule.cs"
                    {
#line 1070 "VectorModule.cs"
                        csharp2cuda_temp_346 = 2147483647;
#line 1070 "VectorModule.cs"
                    }
#line 1070 "VectorModule.cs"
                    int index = csharp2cuda_temp_346;
#line 1070 "VectorModule.cs"
                    while (true)
#line 1070 "VectorModule.cs"
                    {
#line 1070 "VectorModule.cs"
                        int csharp2cuda_temp_349 = (output)->count;
#line 1070 "VectorModule.cs"
                        if (!(((index) < (csharp2cuda_temp_349))))
#line 1070 "VectorModule.cs"
                            break;
                        float* csharp2cuda_temp_350 = &((result)[index]);
#line 1071 "VectorModule.cs"
                        (*(csharp2cuda_temp_350) = first_scalar);
#line 1070 "VectorModule.cs"
                        int* csharp2cuda_temp_347 = &(index);
#line 1070 "VectorModule.cs"
                        int csharp2cuda_temp_348 = *(csharp2cuda_temp_347);
#line 1070 "VectorModule.cs"
                        (*(csharp2cuda_temp_347) = csharp2cuda_i32_add(csharp2cuda_temp_348, threads));
#line 1070 "VectorModule.cs"
                    }
#line 1070 "VectorModule.cs"
                }
#line 1072 "VectorModule.cs"
                break;
#line 1060 "VectorModule.cs"
            }
#line 1074 "VectorModule.cs"
        case 38:
#line 1074 "VectorModule.cs"
            {
                int csharp2cuda_temp_351 = (first)->count;
#line 1075 "VectorModule.cs"
                bool csharp2cuda_temp_352 = mathblocks_set_vector_shape(output, csharp2cuda_temp_351, thread);
#line 1075 "VectorModule.cs"
                if ((!(csharp2cuda_temp_352)))
#line 1075 "VectorModule.cs"
                {
                    break;
#line 1075 "VectorModule.cs"
                }
#line 1077 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                {
#line 1078 "VectorModule.cs"
                    bool csharp2cuda_temp_353 = (output)->valid;
#line 1078 "VectorModule.cs"
                    int csharp2cuda_temp_354;
#line 1078 "VectorModule.cs"
                    if (csharp2cuda_temp_353)
#line 1078 "VectorModule.cs"
                    {
#line 1078 "VectorModule.cs"
                        csharp2cuda_temp_354 = row;
#line 1078 "VectorModule.cs"
                    }
#line 1078 "VectorModule.cs"
                    else
#line 1078 "VectorModule.cs"
                    {
#line 1078 "VectorModule.cs"
                        csharp2cuda_temp_354 = 2147483647;
#line 1078 "VectorModule.cs"
                    }
#line 1078 "VectorModule.cs"
                    int index = csharp2cuda_temp_354;
#line 1078 "VectorModule.cs"
                    while (true)
#line 1078 "VectorModule.cs"
                    {
#line 1078 "VectorModule.cs"
                        if (!(((index) < (first_count))))
#line 1078 "VectorModule.cs"
                            break;
                        {
                            float* csharp2cuda_temp_357 = &((result)[index]);
#line 1080 "VectorModule.cs"
                            float csharp2cuda_temp_358 = (a)[csharp2cuda_i32_sub(csharp2cuda_i32_sub(first_count, index), 1)];
#line 1080 "VectorModule.cs"
                            (*(csharp2cuda_temp_357) = csharp2cuda_temp_358);
                            float csharp2cuda_temp_359 = (result)[index];
#line 1081 "VectorModule.cs"
                            if ((!(isfinite(csharp2cuda_temp_359))))
#line 1081 "VectorModule.cs"
                            {
#line 1081 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
#line 1081 "VectorModule.cs"
                            }
#line 1079 "VectorModule.cs"
                        }
#line 1078 "VectorModule.cs"
                        int* csharp2cuda_temp_355 = &(index);
#line 1078 "VectorModule.cs"
                        int csharp2cuda_temp_356 = *(csharp2cuda_temp_355);
#line 1078 "VectorModule.cs"
                        (*(csharp2cuda_temp_355) = csharp2cuda_i32_add(csharp2cuda_temp_356, threads));
#line 1078 "VectorModule.cs"
                    }
#line 1078 "VectorModule.cs"
                }
#line 1083 "VectorModule.cs"
                break;
#line 1074 "VectorModule.cs"
            }
#line 1084 "VectorModule.cs"
        case 39:
#line 1084 "VectorModule.cs"
            {
                int csharp2cuda_temp_360 = (first)->count;
#line 1085 "VectorModule.cs"
                bool csharp2cuda_temp_361 = mathblocks_set_vector_shape(output, csharp2cuda_temp_360, thread);
#line 1085 "VectorModule.cs"
                if ((!(csharp2cuda_temp_361)))
#line 1085 "VectorModule.cs"
                {
                    break;
#line 1085 "VectorModule.cs"
                }
#line 1087 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                {
#line 1088 "VectorModule.cs"
                    bool csharp2cuda_temp_362 = (output)->valid;
#line 1088 "VectorModule.cs"
                    int csharp2cuda_temp_363;
#line 1088 "VectorModule.cs"
                    if (csharp2cuda_temp_362)
#line 1088 "VectorModule.cs"
                    {
#line 1088 "VectorModule.cs"
                        csharp2cuda_temp_363 = row;
#line 1088 "VectorModule.cs"
                    }
#line 1088 "VectorModule.cs"
                    else
#line 1088 "VectorModule.cs"
                    {
#line 1088 "VectorModule.cs"
                        csharp2cuda_temp_363 = 2147483647;
#line 1088 "VectorModule.cs"
                    }
#line 1088 "VectorModule.cs"
                    int index = csharp2cuda_temp_363;
#line 1088 "VectorModule.cs"
                    while (true)
#line 1088 "VectorModule.cs"
                    {
#line 1088 "VectorModule.cs"
                        if (!(((index) < (first_count))))
#line 1088 "VectorModule.cs"
                            break;
                        {
                            float* csharp2cuda_temp_366 = &((result)[index]);
#line 1090 "VectorModule.cs"
                            float csharp2cuda_temp_367 = (a)[index];
#line 1090 "VectorModule.cs"
                            (*(csharp2cuda_temp_366) = __fmul_rn(csharp2cuda_temp_367, second_scalar));
                            float csharp2cuda_temp_368 = (result)[index];
#line 1091 "VectorModule.cs"
                            if ((!(isfinite(csharp2cuda_temp_368))))
#line 1091 "VectorModule.cs"
                            {
#line 1091 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
#line 1091 "VectorModule.cs"
                            }
#line 1089 "VectorModule.cs"
                        }
#line 1088 "VectorModule.cs"
                        int* csharp2cuda_temp_364 = &(index);
#line 1088 "VectorModule.cs"
                        int csharp2cuda_temp_365 = *(csharp2cuda_temp_364);
#line 1088 "VectorModule.cs"
                        (*(csharp2cuda_temp_364) = csharp2cuda_i32_add(csharp2cuda_temp_365, threads));
#line 1088 "VectorModule.cs"
                    }
#line 1088 "VectorModule.cs"
                }
#line 1093 "VectorModule.cs"
                break;
#line 1084 "VectorModule.cs"
            }
#line 1094 "VectorModule.cs"
        case 40:
#line 1094 "VectorModule.cs"
            {
                int csharp2cuda_temp_369 = (first)->count;
#line 1095 "VectorModule.cs"
                bool csharp2cuda_temp_370 = mathblocks_set_vector_shape(output, csharp2cuda_temp_369, thread);
#line 1095 "VectorModule.cs"
                if ((!(csharp2cuda_temp_370)))
#line 1095 "VectorModule.cs"
                {
                    break;
#line 1095 "VectorModule.cs"
                }
#line 1097 "VectorModule.cs"
                if (((thread) == (0)))
                {
                    int csharp2cuda_temp_371 = (first)->count;
#line 1099 "VectorModule.cs"
                    int csharp2cuda_temp_372 = (second)->count;
#line 1099 "VectorModule.cs"
                    bool csharp2cuda_temp_373;
#line 1099 "VectorModule.cs"
                    if (!(((csharp2cuda_temp_371) != (csharp2cuda_temp_372))))
#line 1099 "VectorModule.cs"
                    {
#line 1099 "VectorModule.cs"
                        int csharp2cuda_temp_374 = (first)->count;
#line 1099 "VectorModule.cs"
                        int csharp2cuda_temp_375 = (third)->count;
#line 1099 "VectorModule.cs"
                        csharp2cuda_temp_373 = ((csharp2cuda_temp_374) != (csharp2cuda_temp_375));
#line 1099 "VectorModule.cs"
                    }
#line 1099 "VectorModule.cs"
                    else
#line 1099 "VectorModule.cs"
                    {
#line 1099 "VectorModule.cs"
                        csharp2cuda_temp_373 = true;
#line 1099 "VectorModule.cs"
                    }
#line 1099 "VectorModule.cs"
                    if (csharp2cuda_temp_373)
#line 1099 "VectorModule.cs"
                    {
#line 1099 "VectorModule.cs"
                        int* csharp2cuda_temp_376 = &((output)->valid);
#line 1099 "VectorModule.cs"
                        (*(csharp2cuda_temp_376) = 0);
#line 1099 "VectorModule.cs"
                    }
#line 1098 "VectorModule.cs"
                }
#line 1101 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                {
#line 1102 "VectorModule.cs"
                    bool csharp2cuda_temp_377 = (output)->valid;
#line 1102 "VectorModule.cs"
                    int csharp2cuda_temp_378;
#line 1102 "VectorModule.cs"
                    if (csharp2cuda_temp_377)
#line 1102 "VectorModule.cs"
                    {
#line 1102 "VectorModule.cs"
                        csharp2cuda_temp_378 = row;
#line 1102 "VectorModule.cs"
                    }
#line 1102 "VectorModule.cs"
                    else
#line 1102 "VectorModule.cs"
                    {
#line 1102 "VectorModule.cs"
                        csharp2cuda_temp_378 = 2147483647;
#line 1102 "VectorModule.cs"
                    }
#line 1102 "VectorModule.cs"
                    int index = csharp2cuda_temp_378;
#line 1102 "VectorModule.cs"
                    while (true)
#line 1102 "VectorModule.cs"
                    {
#line 1102 "VectorModule.cs"
                        if (!(((index) < (first_count))))
#line 1102 "VectorModule.cs"
                            break;
                        {
#line 1105 "VectorModule.cs"
                            float csharp2cuda_temp_381 = (b)[index];
#line 1105 "VectorModule.cs"
                            bool csharp2cuda_temp_382;
#line 1105 "VectorModule.cs"
                            if (!((!(isfinite(csharp2cuda_temp_381)))))
#line 1105 "VectorModule.cs"
                            {
#line 1105 "VectorModule.cs"
                                float csharp2cuda_temp_383 = (c)[index];
#line 1105 "VectorModule.cs"
                                csharp2cuda_temp_382 = (!(isfinite(csharp2cuda_temp_383)));
#line 1105 "VectorModule.cs"
                            }
#line 1105 "VectorModule.cs"
                            else
#line 1105 "VectorModule.cs"
                            {
#line 1105 "VectorModule.cs"
                                csharp2cuda_temp_382 = true;
#line 1105 "VectorModule.cs"
                            }
#line 1105 "VectorModule.cs"
                            if (csharp2cuda_temp_382)
#line 1105 "VectorModule.cs"
                            {
#line 1105 "VectorModule.cs"
                                atomicExch(&((output)->valid), 0);
#line 1105 "VectorModule.cs"
                            }
                            float* csharp2cuda_temp_384 = &((result)[index]);
#line 1106 "VectorModule.cs"
                            bool csharp2cuda_temp_385 = (boolean_a)[index];
#line 1106 "VectorModule.cs"
                            float csharp2cuda_temp_386;
#line 1106 "VectorModule.cs"
                            if (csharp2cuda_temp_385)
#line 1106 "VectorModule.cs"
                            {
#line 1106 "VectorModule.cs"
                                csharp2cuda_temp_386 = (b)[index];
#line 1106 "VectorModule.cs"
                            }
#line 1106 "VectorModule.cs"
                            else
#line 1106 "VectorModule.cs"
                            {
#line 1106 "VectorModule.cs"
                                csharp2cuda_temp_386 = (c)[index];
#line 1106 "VectorModule.cs"
                            }
#line 1106 "VectorModule.cs"
                            (*(csharp2cuda_temp_384) = csharp2cuda_temp_386);
#line 1103 "VectorModule.cs"
                        }
#line 1102 "VectorModule.cs"
                        int* csharp2cuda_temp_379 = &(index);
#line 1102 "VectorModule.cs"
                        int csharp2cuda_temp_380 = *(csharp2cuda_temp_379);
#line 1102 "VectorModule.cs"
                        (*(csharp2cuda_temp_379) = csharp2cuda_i32_add(csharp2cuda_temp_380, threads));
#line 1102 "VectorModule.cs"
                    }
#line 1102 "VectorModule.cs"
                }
#line 1108 "VectorModule.cs"
                break;
#line 1094 "VectorModule.cs"
            }
#line 1109 "VectorModule.cs"
        case 42:
            {
                int slice_start = 0;
                int length = 0;
                float csharp2cuda_temp_387 = (second)->scalar_value;
#line 1113 "VectorModule.cs"
                int* csharp2cuda_temp_388 = &(slice_start);
#line 1113 "VectorModule.cs"
                bool csharp2cuda_temp_389 = mathblocks_nonnegative_integer(csharp2cuda_temp_387, csharp2cuda_temp_388);
#line 1113 "VectorModule.cs"
                bool csharp2cuda_temp_390;
#line 1113 "VectorModule.cs"
                if (!((!(csharp2cuda_temp_389))))
#line 1113 "VectorModule.cs"
                {
                    float csharp2cuda_temp_391 = (third)->scalar_value;
#line 1114 "VectorModule.cs"
                    int* csharp2cuda_temp_392 = &(length);
#line 1114 "VectorModule.cs"
                    bool csharp2cuda_temp_393 = mathblocks_nonnegative_integer(csharp2cuda_temp_391, csharp2cuda_temp_392);
#line 1113 "VectorModule.cs"
                    csharp2cuda_temp_390 = (!(csharp2cuda_temp_393));
#line 1113 "VectorModule.cs"
                }
#line 1113 "VectorModule.cs"
                else
#line 1113 "VectorModule.cs"
                {
#line 1113 "VectorModule.cs"
                    csharp2cuda_temp_390 = true;
#line 1113 "VectorModule.cs"
                }
#line 1113 "VectorModule.cs"
                bool csharp2cuda_temp_394;
#line 1113 "VectorModule.cs"
                if (!(csharp2cuda_temp_390))
#line 1113 "VectorModule.cs"
                {
#line 1115 "VectorModule.cs"
                    int csharp2cuda_temp_395 = (first)->count;
#line 1113 "VectorModule.cs"
                    csharp2cuda_temp_394 = ((slice_start) > (csharp2cuda_temp_395));
#line 1113 "VectorModule.cs"
                }
#line 1113 "VectorModule.cs"
                else
#line 1113 "VectorModule.cs"
                {
#line 1113 "VectorModule.cs"
                    csharp2cuda_temp_394 = true;
#line 1113 "VectorModule.cs"
                }
#line 1113 "VectorModule.cs"
                bool csharp2cuda_temp_396;
#line 1113 "VectorModule.cs"
                if (!(csharp2cuda_temp_394))
#line 1113 "VectorModule.cs"
                {
#line 1115 "VectorModule.cs"
                    int csharp2cuda_temp_397 = (first)->count;
#line 1113 "VectorModule.cs"
                    csharp2cuda_temp_396 = ((length) > (csharp2cuda_i32_sub(csharp2cuda_temp_397, slice_start)));
#line 1113 "VectorModule.cs"
                }
#line 1113 "VectorModule.cs"
                else
#line 1113 "VectorModule.cs"
                {
#line 1113 "VectorModule.cs"
                    csharp2cuda_temp_396 = true;
#line 1113 "VectorModule.cs"
                }
#line 1113 "VectorModule.cs"
                if (csharp2cuda_temp_396)
#line 1116 "VectorModule.cs"
                {
                    if (((thread) == (0)))
#line 1117 "VectorModule.cs"
                    {
#line 1117 "VectorModule.cs"
                        int* csharp2cuda_temp_398 = &((output)->valid);
#line 1117 "VectorModule.cs"
                        (*(csharp2cuda_temp_398) = 0);
#line 1117 "VectorModule.cs"
                    }
                    break;
#line 1116 "VectorModule.cs"
                }
#line 1120 "VectorModule.cs"
                bool csharp2cuda_temp_399 = mathblocks_set_vector_shape(output, length, thread);
#line 1120 "VectorModule.cs"
                if ((!(csharp2cuda_temp_399)))
#line 1120 "VectorModule.cs"
                {
                    break;
#line 1120 "VectorModule.cs"
                }
#line 1122 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                if ((output)->valid)
                {
                    float csharp2cuda_temp_400 = (second)->scalar_value;
#line 1125 "VectorModule.cs"
                    int start = csharp2cuda_f64_to_i32(csharp2cuda_temp_400);
                    {
#line 1126 "VectorModule.cs"
                        int index = row;
#line 1126 "VectorModule.cs"
                        while (true)
#line 1126 "VectorModule.cs"
                        {
#line 1126 "VectorModule.cs"
                            int csharp2cuda_temp_403 = (output)->count;
#line 1126 "VectorModule.cs"
                            if (!(((index) < (csharp2cuda_temp_403))))
#line 1126 "VectorModule.cs"
                                break;
                            float* csharp2cuda_temp_404 = &((result)[index]);
#line 1127 "VectorModule.cs"
                            float csharp2cuda_temp_405 = (a)[csharp2cuda_i32_add(start, index)];
#line 1127 "VectorModule.cs"
                            (*(csharp2cuda_temp_404) = csharp2cuda_temp_405);
#line 1126 "VectorModule.cs"
                            int* csharp2cuda_temp_401 = &(index);
#line 1126 "VectorModule.cs"
                            int csharp2cuda_temp_402 = *(csharp2cuda_temp_401);
#line 1126 "VectorModule.cs"
                            (*(csharp2cuda_temp_401) = csharp2cuda_i32_add(csharp2cuda_temp_402, threads));
#line 1126 "VectorModule.cs"
                        }
#line 1126 "VectorModule.cs"
                    }
#line 1124 "VectorModule.cs"
                }
#line 1131 "VectorModule.cs"
                {
#line 1131 "VectorModule.cs"
                    bool csharp2cuda_temp_406 = (output)->valid;
#line 1131 "VectorModule.cs"
                    int csharp2cuda_temp_407;
#line 1131 "VectorModule.cs"
                    if (csharp2cuda_temp_406)
#line 1131 "VectorModule.cs"
                    {
#line 1131 "VectorModule.cs"
                        csharp2cuda_temp_407 = row;
#line 1131 "VectorModule.cs"
                    }
#line 1131 "VectorModule.cs"
                    else
#line 1131 "VectorModule.cs"
                    {
#line 1131 "VectorModule.cs"
                        csharp2cuda_temp_407 = 2147483647;
#line 1131 "VectorModule.cs"
                    }
#line 1131 "VectorModule.cs"
                    int index = csharp2cuda_temp_407;
#line 1131 "VectorModule.cs"
                    while (true)
#line 1131 "VectorModule.cs"
                    {
#line 1131 "VectorModule.cs"
                        if (!(((index) < (first_count))))
#line 1131 "VectorModule.cs"
                            break;
                        float csharp2cuda_temp_410 = (a)[index];
#line 1132 "VectorModule.cs"
                        if ((!(isfinite(csharp2cuda_temp_410))))
#line 1132 "VectorModule.cs"
                        {
#line 1132 "VectorModule.cs"
                            atomicExch(&((output)->valid), 0);
#line 1132 "VectorModule.cs"
                        }
#line 1131 "VectorModule.cs"
                        int* csharp2cuda_temp_408 = &(index);
#line 1131 "VectorModule.cs"
                        int csharp2cuda_temp_409 = *(csharp2cuda_temp_408);
#line 1131 "VectorModule.cs"
                        (*(csharp2cuda_temp_408) = csharp2cuda_i32_add(csharp2cuda_temp_409, threads));
#line 1131 "VectorModule.cs"
                    }
#line 1131 "VectorModule.cs"
                }
#line 1133 "VectorModule.cs"
                break;
#line 1110 "VectorModule.cs"
            }
#line 1135 "VectorModule.cs"
        case 43:
#line 1135 "VectorModule.cs"
            {
                int csharp2cuda_temp_411 = (first)->count;
#line 1136 "VectorModule.cs"
                bool csharp2cuda_temp_412 = mathblocks_set_vector_shape(output, csharp2cuda_temp_411, thread);
#line 1136 "VectorModule.cs"
                if ((!(csharp2cuda_temp_412)))
#line 1136 "VectorModule.cs"
                {
                    break;
#line 1136 "VectorModule.cs"
                }
#line 1138 "VectorModule.cs"
                if (((thread) == (0)))
                {
#line 1141 "VectorModule.cs"
                    int csharp2cuda_temp_413 = (first)->count;
#line 1141 "VectorModule.cs"
                    bool csharp2cuda_temp_414;
#line 1141 "VectorModule.cs"
                    if (((csharp2cuda_temp_413) > (0)))
#line 1141 "VectorModule.cs"
                    {
#line 1141 "VectorModule.cs"
                        unsigned long long csharp2cuda_temp_415 = (output)->scratch_pointer;
#line 1141 "VectorModule.cs"
                        csharp2cuda_temp_414 = ((csharp2cuda_temp_415) == (((unsigned long long)(0))));
#line 1141 "VectorModule.cs"
                    }
#line 1141 "VectorModule.cs"
                    else
#line 1141 "VectorModule.cs"
                    {
#line 1141 "VectorModule.cs"
                        csharp2cuda_temp_414 = false;
#line 1141 "VectorModule.cs"
                    }
#line 1141 "VectorModule.cs"
                    if (csharp2cuda_temp_414)
#line 1141 "VectorModule.cs"
                    {
                        int* csharp2cuda_temp_416 = &((output)->valid);
#line 1142 "VectorModule.cs"
                        (*(csharp2cuda_temp_416) = 0);
#line 1141 "VectorModule.cs"
                    }
#line 1141 "VectorModule.cs"
                    else
#line 1141 "VectorModule.cs"
                    {
#line 1144 "VectorModule.cs"
                        mathblocks_copy_and_sort(first, output);
#line 1141 "VectorModule.cs"
                    }
#line 1139 "VectorModule.cs"
                }
#line 1146 "VectorModule.cs"
                break;
#line 1135 "VectorModule.cs"
            }
#line 1147 "VectorModule.cs"
        case 46:
#line 1147 "VectorModule.cs"
            {
                int csharp2cuda_temp_417 = (first)->count;
#line 1148 "VectorModule.cs"
                bool csharp2cuda_temp_418 = mathblocks_set_vector_shape(output, csharp2cuda_temp_417, thread);
#line 1148 "VectorModule.cs"
                if ((!(csharp2cuda_temp_418)))
#line 1148 "VectorModule.cs"
                {
                    break;
#line 1148 "VectorModule.cs"
                }
#line 1150 "VectorModule.cs"
                if (((thread) == (0)))
                {
#line 1153 "VectorModule.cs"
                    int csharp2cuda_temp_419 = (first)->count;
#line 1153 "VectorModule.cs"
                    if (((csharp2cuda_temp_419) <= (0)))
#line 1153 "VectorModule.cs"
                    {
                        break;
#line 1153 "VectorModule.cs"
                    }
#line 1155 "VectorModule.cs"
                    float mean = 0.0f;
                    float deviation = 0.0f;
                    float scale = 1.0f;
                    int csharp2cuda_temp_420 = (first)->count;
#line 1158 "VectorModule.cs"
                    float* csharp2cuda_temp_421 = &(mean);
#line 1158 "VectorModule.cs"
                    float* csharp2cuda_temp_422 = &(deviation);
#line 1158 "VectorModule.cs"
                    float* csharp2cuda_temp_423 = &(scale);
#line 1158 "VectorModule.cs"
                    mathblocks_vector_standardize_moments(a, csharp2cuda_temp_420, csharp2cuda_temp_421, csharp2cuda_temp_422, csharp2cuda_temp_423);
                    {
#line 1159 "VectorModule.cs"
                        int index = 0;
#line 1159 "VectorModule.cs"
                        while (true)
#line 1159 "VectorModule.cs"
                        {
#line 1159 "VectorModule.cs"
                            int csharp2cuda_temp_425 = (first)->count;
#line 1159 "VectorModule.cs"
                            if (!(((index) < (csharp2cuda_temp_425))))
#line 1159 "VectorModule.cs"
                                break;
                            {
                                float* csharp2cuda_temp_426 = &((result)[index]);
#line 1161 "VectorModule.cs"
                                float csharp2cuda_temp_427 = (a)[index];
#line 1161 "VectorModule.cs"
                                float csharp2cuda_temp_428 = __fdiv_rn(__fsub_rn(__fmul_rn(csharp2cuda_temp_427, scale), mean), deviation);
#line 1161 "VectorModule.cs"
                                (*(csharp2cuda_temp_426) = csharp2cuda_temp_428);
                                float csharp2cuda_temp_429 = (result)[index];
#line 1162 "VectorModule.cs"
                                if ((!(isfinite(csharp2cuda_temp_429))))
#line 1162 "VectorModule.cs"
                                {
#line 1162 "VectorModule.cs"
                                    int* csharp2cuda_temp_430 = &((output)->valid);
#line 1162 "VectorModule.cs"
                                    (*(csharp2cuda_temp_430) = 0);
#line 1162 "VectorModule.cs"
                                }
#line 1160 "VectorModule.cs"
                            }
#line 1159 "VectorModule.cs"
                            int* csharp2cuda_temp_424 = &(index);
#line 1159 "VectorModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_424));
#line 1159 "VectorModule.cs"
                        }
#line 1159 "VectorModule.cs"
                    }
#line 1151 "VectorModule.cs"
                }
#line 1165 "VectorModule.cs"
                break;
#line 1147 "VectorModule.cs"
            }
#line 1166 "VectorModule.cs"
        case 49:
            if (((thread) == (0)))
            {
                int count = 0;
                {
#line 1170 "VectorModule.cs"
                    int index = 0;
#line 1170 "VectorModule.cs"
                    while (true)
#line 1170 "VectorModule.cs"
                    {
#line 1170 "VectorModule.cs"
                        int csharp2cuda_temp_432 = (first)->count;
#line 1170 "VectorModule.cs"
                        if (!(((index) < (csharp2cuda_temp_432))))
#line 1170 "VectorModule.cs"
                            break;
                        {
#line 1173 "VectorModule.cs"
                            bool stored = mathblocks_result_fits(output, ((long long)(count)));
                            int csharp2cuda_temp_433;
#line 1174 "VectorModule.cs"
                            if (stored)
#line 1174 "VectorModule.cs"
                            {
#line 1174 "VectorModule.cs"
                                csharp2cuda_temp_433 = count;
#line 1174 "VectorModule.cs"
                            }
#line 1174 "VectorModule.cs"
                            else
#line 1174 "VectorModule.cs"
                            {
#line 1174 "VectorModule.cs"
                                csharp2cuda_temp_433 = index;
#line 1174 "VectorModule.cs"
                            }
#line 1174 "VectorModule.cs"
                            int seen_count = csharp2cuda_temp_433;
                            bool found = false;
                            {
#line 1176 "VectorModule.cs"
                                int prior = 0;
#line 1176 "VectorModule.cs"
                                while (true)
#line 1176 "VectorModule.cs"
                                {
#line 1176 "VectorModule.cs"
                                    if (!(((prior) < (seen_count))))
#line 1176 "VectorModule.cs"
                                        break;
                                    {
                                        float csharp2cuda_temp_435;
#line 1178 "VectorModule.cs"
                                        if (stored)
#line 1178 "VectorModule.cs"
                                        {
#line 1178 "VectorModule.cs"
                                            csharp2cuda_temp_435 = (result)[prior];
#line 1178 "VectorModule.cs"
                                        }
#line 1178 "VectorModule.cs"
                                        else
#line 1178 "VectorModule.cs"
                                        {
#line 1178 "VectorModule.cs"
                                            csharp2cuda_temp_435 = (a)[prior];
#line 1178 "VectorModule.cs"
                                        }
#line 1178 "VectorModule.cs"
                                        float earlier = csharp2cuda_temp_435;
                                        float csharp2cuda_temp_436 = (a)[index];
#line 1179 "VectorModule.cs"
                                        if (((earlier) == (csharp2cuda_temp_436)))
#line 1179 "VectorModule.cs"
                                        {
#line 1179 "VectorModule.cs"
                                            bool* csharp2cuda_temp_437 = &(found);
#line 1179 "VectorModule.cs"
                                            (*(csharp2cuda_temp_437) = true);
#line 1179 "VectorModule.cs"
                                            break;
#line 1179 "VectorModule.cs"
                                        }
#line 1177 "VectorModule.cs"
                                    }
#line 1176 "VectorModule.cs"
                                    int* csharp2cuda_temp_434 = &(prior);
#line 1176 "VectorModule.cs"
                                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_434));
#line 1176 "VectorModule.cs"
                                }
#line 1176 "VectorModule.cs"
                            }
#line 1181 "VectorModule.cs"
                            if (found)
#line 1181 "VectorModule.cs"
                            {
                                goto csharp2cuda_for_continue_28;
#line 1181 "VectorModule.cs"
                            }
#line 1183 "VectorModule.cs"
                            if (mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(count)), ((long long)(1)))))
#line 1183 "VectorModule.cs"
                            {
                                float* csharp2cuda_temp_438 = &((result)[count]);
#line 1184 "VectorModule.cs"
                                float csharp2cuda_temp_439 = (a)[index];
#line 1184 "VectorModule.cs"
                                (*(csharp2cuda_temp_438) = csharp2cuda_temp_439);
#line 1183 "VectorModule.cs"
                            }
#line 1185 "VectorModule.cs"
                            int* csharp2cuda_temp_440 = &(count);
#line 1185 "VectorModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_440));
#line 1171 "VectorModule.cs"
                        }
#line 1170 "VectorModule.cs"
                        csharp2cuda_for_continue_28:
#line 1170 "VectorModule.cs"
                        int* csharp2cuda_temp_431 = &(index);
#line 1170 "VectorModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_431));
#line 1170 "VectorModule.cs"
                    }
#line 1170 "VectorModule.cs"
                }
#line 1187 "VectorModule.cs"
                bool csharp2cuda_temp_441 = mathblocks_set_vector_shape(output, count, thread);
#line 1187 "VectorModule.cs"
                if ((!(csharp2cuda_temp_441)))
#line 1187 "VectorModule.cs"
                {
                    break;
#line 1187 "VectorModule.cs"
                }
#line 1168 "VectorModule.cs"
            }
#line 1190 "VectorModule.cs"
            break;
        case 50:
#line 1191 "VectorModule.cs"
        case 52:
#line 1191 "VectorModule.cs"
        case 55:
#line 1194 "VectorModule.cs"
            {
                if (((thread) == (0)))
                {
                    int* csharp2cuda_temp_442 = &((output)->boolean_value);
#line 1197 "VectorModule.cs"
                    int csharp2cuda_temp_443;
#line 1197 "VectorModule.cs"
                    if (((opcode) == (50)))
#line 1197 "VectorModule.cs"
                    {
#line 1197 "VectorModule.cs"
                        csharp2cuda_temp_443 = 1;
#line 1197 "VectorModule.cs"
                    }
#line 1197 "VectorModule.cs"
                    else
#line 1197 "VectorModule.cs"
                    {
#line 1197 "VectorModule.cs"
                        csharp2cuda_temp_443 = 0;
#line 1197 "VectorModule.cs"
                    }
#line 1197 "VectorModule.cs"
                    (*(csharp2cuda_temp_442) = csharp2cuda_temp_443);
                    float* csharp2cuda_temp_444 = &((output)->scalar_value);
#line 1198 "VectorModule.cs"
                    (*(csharp2cuda_temp_444) = 0.0f);
#line 1196 "VectorModule.cs"
                }
#line 1200 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                int local_count = 0;
                bool local_all = true;
                bool local_any = false;
                {
#line 1204 "VectorModule.cs"
                    int index = row;
#line 1204 "VectorModule.cs"
                    while (true)
#line 1204 "VectorModule.cs"
                    {
#line 1204 "VectorModule.cs"
                        if (!(((index) < (first_count))))
#line 1204 "VectorModule.cs"
                            break;
                        {
                            int csharp2cuda_temp_447 = (boolean_a)[index];
#line 1206 "VectorModule.cs"
                            bool value = ((csharp2cuda_temp_447) != (0));
                            if (value)
#line 1207 "VectorModule.cs"
                            {
#line 1207 "VectorModule.cs"
                                int* csharp2cuda_temp_448 = &(local_count);
#line 1207 "VectorModule.cs"
                                csharp2cuda_i32_post_increment(*(csharp2cuda_temp_448));
#line 1207 "VectorModule.cs"
                            }
                            bool* csharp2cuda_temp_449 = &(local_all);
#line 1208 "VectorModule.cs"
                            bool csharp2cuda_temp_450;
#line 1208 "VectorModule.cs"
                            if (local_all)
#line 1208 "VectorModule.cs"
                            {
#line 1208 "VectorModule.cs"
                                csharp2cuda_temp_450 = value;
#line 1208 "VectorModule.cs"
                            }
#line 1208 "VectorModule.cs"
                            else
#line 1208 "VectorModule.cs"
                            {
#line 1208 "VectorModule.cs"
                                csharp2cuda_temp_450 = false;
#line 1208 "VectorModule.cs"
                            }
#line 1208 "VectorModule.cs"
                            (*(csharp2cuda_temp_449) = csharp2cuda_temp_450);
                            bool* csharp2cuda_temp_451 = &(local_any);
#line 1209 "VectorModule.cs"
                            bool csharp2cuda_temp_452;
#line 1209 "VectorModule.cs"
                            if (!(local_any))
#line 1209 "VectorModule.cs"
                            {
#line 1209 "VectorModule.cs"
                                csharp2cuda_temp_452 = value;
#line 1209 "VectorModule.cs"
                            }
#line 1209 "VectorModule.cs"
                            else
#line 1209 "VectorModule.cs"
                            {
#line 1209 "VectorModule.cs"
                                csharp2cuda_temp_452 = true;
#line 1209 "VectorModule.cs"
                            }
#line 1209 "VectorModule.cs"
                            (*(csharp2cuda_temp_451) = csharp2cuda_temp_452);
#line 1205 "VectorModule.cs"
                        }
#line 1204 "VectorModule.cs"
                        int* csharp2cuda_temp_445 = &(index);
#line 1204 "VectorModule.cs"
                        int csharp2cuda_temp_446 = *(csharp2cuda_temp_445);
#line 1204 "VectorModule.cs"
                        (*(csharp2cuda_temp_445) = csharp2cuda_i32_add(csharp2cuda_temp_446, threads));
#line 1204 "VectorModule.cs"
                    }
#line 1204 "VectorModule.cs"
                }
#line 1217 "VectorModule.cs"
                int lane = csharp2cuda_i32_rem(threadIdx.x, 32);
                int csharp2cuda_temp_453 = csharp2cuda_i32_add(csharp2cuda_i32_sub(threadIdx.x, lane), 32);
#line 1218 "VectorModule.cs"
                if (((csharp2cuda_temp_453) <= (blockDim.x)))
                {
                    int csharp2cuda_temp_454;
#line 1220 "VectorModule.cs"
                    if (((opcode) == (55)))
#line 1220 "VectorModule.cs"
                    {
#line 1220 "VectorModule.cs"
                        csharp2cuda_temp_454 = local_count;
#line 1220 "VectorModule.cs"
                    }
#line 1220 "VectorModule.cs"
                    else
#line 1220 "VectorModule.cs"
                    {
#line 1220 "VectorModule.cs"
                        int csharp2cuda_temp_455;
#line 1220 "VectorModule.cs"
                        if (((opcode) == (50)))
#line 1220 "VectorModule.cs"
                        {
#line 1220 "VectorModule.cs"
                            int csharp2cuda_temp_456;
#line 1220 "VectorModule.cs"
                            if (local_all)
#line 1220 "VectorModule.cs"
                            {
#line 1220 "VectorModule.cs"
                                csharp2cuda_temp_456 = 1;
#line 1220 "VectorModule.cs"
                            }
#line 1220 "VectorModule.cs"
                            else
#line 1220 "VectorModule.cs"
                            {
#line 1220 "VectorModule.cs"
                                csharp2cuda_temp_456 = 0;
#line 1220 "VectorModule.cs"
                            }
#line 1220 "VectorModule.cs"
                            csharp2cuda_temp_455 = csharp2cuda_temp_456;
#line 1220 "VectorModule.cs"
                        }
#line 1220 "VectorModule.cs"
                        else
#line 1220 "VectorModule.cs"
                        {
#line 1220 "VectorModule.cs"
                            int csharp2cuda_temp_457;
#line 1220 "VectorModule.cs"
                            if (local_any)
#line 1220 "VectorModule.cs"
                            {
#line 1220 "VectorModule.cs"
                                csharp2cuda_temp_457 = 1;
#line 1220 "VectorModule.cs"
                            }
#line 1220 "VectorModule.cs"
                            else
#line 1220 "VectorModule.cs"
                            {
#line 1220 "VectorModule.cs"
                                csharp2cuda_temp_457 = 0;
#line 1220 "VectorModule.cs"
                            }
#line 1220 "VectorModule.cs"
                            csharp2cuda_temp_455 = csharp2cuda_temp_457;
#line 1220 "VectorModule.cs"
                        }
#line 1220 "VectorModule.cs"
                        csharp2cuda_temp_454 = csharp2cuda_temp_455;
#line 1220 "VectorModule.cs"
                    }
#line 1220 "VectorModule.cs"
                    int combined = csharp2cuda_temp_454;
                    {
#line 1221 "VectorModule.cs"
                        int offset = 16;
#line 1221 "VectorModule.cs"
                        while (true)
#line 1221 "VectorModule.cs"
                        {
#line 1221 "VectorModule.cs"
                            if (!(((offset) > (0))))
#line 1221 "VectorModule.cs"
                                break;
                            {
                                int other = __shfl_down_sync(4294967295u, combined, ((unsigned int)(offset)), 32);
                                int* csharp2cuda_temp_460 = &(combined);
#line 1224 "VectorModule.cs"
                                int csharp2cuda_temp_461;
#line 1224 "VectorModule.cs"
                                if (((opcode) == (55)))
#line 1224 "VectorModule.cs"
                                {
#line 1224 "VectorModule.cs"
                                    csharp2cuda_temp_461 = csharp2cuda_i32_add(combined, other);
#line 1224 "VectorModule.cs"
                                }
#line 1224 "VectorModule.cs"
                                else
#line 1224 "VectorModule.cs"
                                {
#line 1224 "VectorModule.cs"
                                    int csharp2cuda_temp_462;
#line 1224 "VectorModule.cs"
                                    if (((opcode) == (50)))
#line 1224 "VectorModule.cs"
                                    {
#line 1224 "VectorModule.cs"
                                        csharp2cuda_temp_462 = csharp2cuda_i32_and(combined, other);
#line 1224 "VectorModule.cs"
                                    }
#line 1224 "VectorModule.cs"
                                    else
#line 1224 "VectorModule.cs"
                                    {
#line 1224 "VectorModule.cs"
                                        csharp2cuda_temp_462 = csharp2cuda_i32_or(combined, other);
#line 1224 "VectorModule.cs"
                                    }
#line 1224 "VectorModule.cs"
                                    csharp2cuda_temp_461 = csharp2cuda_temp_462;
#line 1224 "VectorModule.cs"
                                }
#line 1224 "VectorModule.cs"
                                (*(csharp2cuda_temp_460) = csharp2cuda_temp_461);
#line 1222 "VectorModule.cs"
                            }
#line 1221 "VectorModule.cs"
                            int* csharp2cuda_temp_458 = &(offset);
#line 1221 "VectorModule.cs"
                            int csharp2cuda_temp_459 = *(csharp2cuda_temp_458);
#line 1221 "VectorModule.cs"
                            (*(csharp2cuda_temp_458) = csharp2cuda_i32_div(csharp2cuda_temp_459, 2));
#line 1221 "VectorModule.cs"
                        }
#line 1221 "VectorModule.cs"
                    }
#line 1226 "VectorModule.cs"
                    int* csharp2cuda_temp_463 = &(local_count);
#line 1226 "VectorModule.cs"
                    int csharp2cuda_temp_464;
#line 1226 "VectorModule.cs"
                    if (((lane) == (0)))
#line 1226 "VectorModule.cs"
                    {
#line 1226 "VectorModule.cs"
                        csharp2cuda_temp_464 = combined;
#line 1226 "VectorModule.cs"
                    }
#line 1226 "VectorModule.cs"
                    else
#line 1226 "VectorModule.cs"
                    {
#line 1226 "VectorModule.cs"
                        csharp2cuda_temp_464 = 0;
#line 1226 "VectorModule.cs"
                    }
#line 1226 "VectorModule.cs"
                    (*(csharp2cuda_temp_463) = csharp2cuda_temp_464);
                    bool* csharp2cuda_temp_465 = &(local_all);
#line 1227 "VectorModule.cs"
                    bool csharp2cuda_temp_466;
#line 1227 "VectorModule.cs"
                    if (!(((lane) != (0))))
#line 1227 "VectorModule.cs"
                    {
#line 1227 "VectorModule.cs"
                        csharp2cuda_temp_466 = ((combined) != (0));
#line 1227 "VectorModule.cs"
                    }
#line 1227 "VectorModule.cs"
                    else
#line 1227 "VectorModule.cs"
                    {
#line 1227 "VectorModule.cs"
                        csharp2cuda_temp_466 = true;
#line 1227 "VectorModule.cs"
                    }
#line 1227 "VectorModule.cs"
                    (*(csharp2cuda_temp_465) = csharp2cuda_temp_466);
                    bool* csharp2cuda_temp_467 = &(local_any);
#line 1228 "VectorModule.cs"
                    bool csharp2cuda_temp_468;
#line 1228 "VectorModule.cs"
                    if (((lane) == (0)))
#line 1228 "VectorModule.cs"
                    {
#line 1228 "VectorModule.cs"
                        csharp2cuda_temp_468 = ((combined) != (0));
#line 1228 "VectorModule.cs"
                    }
#line 1228 "VectorModule.cs"
                    else
#line 1228 "VectorModule.cs"
                    {
#line 1228 "VectorModule.cs"
                        csharp2cuda_temp_468 = false;
#line 1228 "VectorModule.cs"
                    }
#line 1228 "VectorModule.cs"
                    (*(csharp2cuda_temp_467) = csharp2cuda_temp_468);
#line 1219 "VectorModule.cs"
                }
#line 1230 "VectorModule.cs"
                bool csharp2cuda_temp_469;
#line 1230 "VectorModule.cs"
                if (((opcode) == (55)))
#line 1230 "VectorModule.cs"
                {
#line 1230 "VectorModule.cs"
                    csharp2cuda_temp_469 = ((local_count) != (0));
#line 1230 "VectorModule.cs"
                }
#line 1230 "VectorModule.cs"
                else
#line 1230 "VectorModule.cs"
                {
#line 1230 "VectorModule.cs"
                    csharp2cuda_temp_469 = false;
#line 1230 "VectorModule.cs"
                }
#line 1230 "VectorModule.cs"
                if (csharp2cuda_temp_469)
#line 1230 "VectorModule.cs"
                {
                    atomicAdd(&((output)->boolean_value), local_count);
#line 1230 "VectorModule.cs"
                }
#line 1230 "VectorModule.cs"
                else
#line 1230 "VectorModule.cs"
                {
#line 1232 "VectorModule.cs"
                    bool csharp2cuda_temp_470;
#line 1232 "VectorModule.cs"
                    if (((opcode) == (50)))
#line 1232 "VectorModule.cs"
                    {
#line 1232 "VectorModule.cs"
                        csharp2cuda_temp_470 = (!(local_all));
#line 1232 "VectorModule.cs"
                    }
#line 1232 "VectorModule.cs"
                    else
#line 1232 "VectorModule.cs"
                    {
#line 1232 "VectorModule.cs"
                        csharp2cuda_temp_470 = false;
#line 1232 "VectorModule.cs"
                    }
#line 1232 "VectorModule.cs"
                    if (csharp2cuda_temp_470)
#line 1232 "VectorModule.cs"
                    {
                        atomicExch(&((output)->boolean_value), 0);
#line 1232 "VectorModule.cs"
                    }
#line 1232 "VectorModule.cs"
                    else
#line 1232 "VectorModule.cs"
                    {
#line 1234 "VectorModule.cs"
                        bool csharp2cuda_temp_471;
#line 1234 "VectorModule.cs"
                        if (((opcode) == (52)))
#line 1234 "VectorModule.cs"
                        {
#line 1234 "VectorModule.cs"
                            csharp2cuda_temp_471 = local_any;
#line 1234 "VectorModule.cs"
                        }
#line 1234 "VectorModule.cs"
                        else
#line 1234 "VectorModule.cs"
                        {
#line 1234 "VectorModule.cs"
                            csharp2cuda_temp_471 = false;
#line 1234 "VectorModule.cs"
                        }
#line 1234 "VectorModule.cs"
                        if (csharp2cuda_temp_471)
#line 1234 "VectorModule.cs"
                        {
                            atomicExch(&((output)->boolean_value), 1);
#line 1234 "VectorModule.cs"
                        }
#line 1232 "VectorModule.cs"
                    }
#line 1230 "VectorModule.cs"
                }
#line 1236 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                bool csharp2cuda_temp_472;
#line 1237 "VectorModule.cs"
                if (!(((phase) == (0))))
#line 1237 "VectorModule.cs"
                {
#line 1237 "VectorModule.cs"
                    csharp2cuda_temp_472 = ((phase) == (3));
#line 1237 "VectorModule.cs"
                }
#line 1237 "VectorModule.cs"
                else
#line 1237 "VectorModule.cs"
                {
#line 1237 "VectorModule.cs"
                    csharp2cuda_temp_472 = true;
#line 1237 "VectorModule.cs"
                }
#line 1237 "VectorModule.cs"
                bool csharp2cuda_temp_473;
#line 1237 "VectorModule.cs"
                if (csharp2cuda_temp_472)
#line 1237 "VectorModule.cs"
                {
#line 1237 "VectorModule.cs"
                    csharp2cuda_temp_473 = ((threadIdx.x) == (0));
#line 1237 "VectorModule.cs"
                }
#line 1237 "VectorModule.cs"
                else
#line 1237 "VectorModule.cs"
                {
#line 1237 "VectorModule.cs"
                    csharp2cuda_temp_473 = false;
#line 1237 "VectorModule.cs"
                }
#line 1237 "VectorModule.cs"
                bool csharp2cuda_temp_474;
#line 1237 "VectorModule.cs"
                if (csharp2cuda_temp_473)
#line 1237 "VectorModule.cs"
                {
#line 1237 "VectorModule.cs"
                    csharp2cuda_temp_474 = ((opcode) == (55));
#line 1237 "VectorModule.cs"
                }
#line 1237 "VectorModule.cs"
                else
#line 1237 "VectorModule.cs"
                {
#line 1237 "VectorModule.cs"
                    csharp2cuda_temp_474 = false;
#line 1237 "VectorModule.cs"
                }
#line 1237 "VectorModule.cs"
                if (csharp2cuda_temp_474)
                {
                    float* csharp2cuda_temp_475 = &((output)->scalar_value);
#line 1239 "VectorModule.cs"
                    int csharp2cuda_temp_476 = (output)->boolean_value;
#line 1239 "VectorModule.cs"
                    (*(csharp2cuda_temp_475) = ((float)(csharp2cuda_temp_476)));
                    int* csharp2cuda_temp_477 = &((output)->boolean_value);
#line 1240 "VectorModule.cs"
                    (*(csharp2cuda_temp_477) = 0);
#line 1238 "VectorModule.cs"
                }
#line 1242 "VectorModule.cs"
                break;
#line 1194 "VectorModule.cs"
            }
#line 1244 "VectorModule.cs"
        case 51:
#line 1244 "VectorModule.cs"
        case 54:
#line 1244 "VectorModule.cs"
        case 57:
#line 1244 "VectorModule.cs"
            {
#line 1247 "VectorModule.cs"
                int csharp2cuda_temp_478 = (first)->count;
#line 1247 "VectorModule.cs"
                bool csharp2cuda_temp_479 = mathblocks_set_vector_shape(output, csharp2cuda_temp_478, thread);
#line 1247 "VectorModule.cs"
                if ((!(csharp2cuda_temp_479)))
#line 1247 "VectorModule.cs"
                {
                    break;
#line 1247 "VectorModule.cs"
                }
#line 1249 "VectorModule.cs"
                if (((thread) == (0)))
                {
                    int csharp2cuda_temp_480 = (first)->count;
#line 1251 "VectorModule.cs"
                    int csharp2cuda_temp_481 = (second)->count;
#line 1251 "VectorModule.cs"
                    if (((csharp2cuda_temp_480) != (csharp2cuda_temp_481)))
#line 1251 "VectorModule.cs"
                    {
#line 1251 "VectorModule.cs"
                        int* csharp2cuda_temp_482 = &((output)->valid);
#line 1251 "VectorModule.cs"
                        (*(csharp2cuda_temp_482) = 0);
#line 1251 "VectorModule.cs"
                    }
#line 1250 "VectorModule.cs"
                }
#line 1253 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                {
#line 1254 "VectorModule.cs"
                    bool csharp2cuda_temp_483 = (output)->valid;
#line 1254 "VectorModule.cs"
                    int csharp2cuda_temp_484;
#line 1254 "VectorModule.cs"
                    if (csharp2cuda_temp_483)
#line 1254 "VectorModule.cs"
                    {
#line 1254 "VectorModule.cs"
                        csharp2cuda_temp_484 = row;
#line 1254 "VectorModule.cs"
                    }
#line 1254 "VectorModule.cs"
                    else
#line 1254 "VectorModule.cs"
                    {
#line 1254 "VectorModule.cs"
                        csharp2cuda_temp_484 = 2147483647;
#line 1254 "VectorModule.cs"
                    }
#line 1254 "VectorModule.cs"
                    int index = csharp2cuda_temp_484;
#line 1254 "VectorModule.cs"
                    while (true)
#line 1254 "VectorModule.cs"
                    {
#line 1254 "VectorModule.cs"
                        if (!(((index) < (first_count))))
#line 1254 "VectorModule.cs"
                            break;
                        int* csharp2cuda_temp_487 = &((boolean_result)[index]);
#line 1255 "VectorModule.cs"
                        bool csharp2cuda_temp_488;
#line 1255 "VectorModule.cs"
                        if (((opcode) == (51)))
#line 1255 "VectorModule.cs"
                        {
#line 1255 "VectorModule.cs"
                            bool csharp2cuda_temp_489 = (boolean_a)[index];
#line 1255 "VectorModule.cs"
                            bool csharp2cuda_temp_490;
#line 1255 "VectorModule.cs"
                            if (csharp2cuda_temp_489)
#line 1255 "VectorModule.cs"
                            {
#line 1255 "VectorModule.cs"
                                csharp2cuda_temp_490 = (boolean_b)[index];
#line 1255 "VectorModule.cs"
                            }
#line 1255 "VectorModule.cs"
                            else
#line 1255 "VectorModule.cs"
                            {
#line 1255 "VectorModule.cs"
                                csharp2cuda_temp_490 = false;
#line 1255 "VectorModule.cs"
                            }
#line 1255 "VectorModule.cs"
                            csharp2cuda_temp_488 = csharp2cuda_temp_490;
#line 1255 "VectorModule.cs"
                        }
#line 1255 "VectorModule.cs"
                        else
#line 1255 "VectorModule.cs"
                        {
                            bool csharp2cuda_temp_491;
#line 1256 "VectorModule.cs"
                            if (((opcode) == (54)))
#line 1256 "VectorModule.cs"
                            {
#line 1256 "VectorModule.cs"
                                bool csharp2cuda_temp_492 = (boolean_a)[index];
#line 1256 "VectorModule.cs"
                                bool csharp2cuda_temp_493;
#line 1256 "VectorModule.cs"
                                if (!(csharp2cuda_temp_492))
#line 1256 "VectorModule.cs"
                                {
#line 1256 "VectorModule.cs"
                                    csharp2cuda_temp_493 = (boolean_b)[index];
#line 1256 "VectorModule.cs"
                                }
#line 1256 "VectorModule.cs"
                                else
#line 1256 "VectorModule.cs"
                                {
#line 1256 "VectorModule.cs"
                                    csharp2cuda_temp_493 = true;
#line 1256 "VectorModule.cs"
                                }
#line 1256 "VectorModule.cs"
                                csharp2cuda_temp_491 = csharp2cuda_temp_493;
#line 1256 "VectorModule.cs"
                            }
#line 1256 "VectorModule.cs"
                            else
#line 1256 "VectorModule.cs"
                            {
                                int csharp2cuda_temp_494 = (boolean_a)[index];
#line 1257 "VectorModule.cs"
                                int csharp2cuda_temp_495 = (boolean_b)[index];
#line 1256 "VectorModule.cs"
                                csharp2cuda_temp_491 = ((csharp2cuda_temp_494) != (csharp2cuda_temp_495));
#line 1256 "VectorModule.cs"
                            }
#line 1255 "VectorModule.cs"
                            csharp2cuda_temp_488 = csharp2cuda_temp_491;
#line 1255 "VectorModule.cs"
                        }
#line 1255 "VectorModule.cs"
                        (*(csharp2cuda_temp_487) = csharp2cuda_temp_488);
#line 1254 "VectorModule.cs"
                        int* csharp2cuda_temp_485 = &(index);
#line 1254 "VectorModule.cs"
                        int csharp2cuda_temp_486 = *(csharp2cuda_temp_485);
#line 1254 "VectorModule.cs"
                        (*(csharp2cuda_temp_485) = csharp2cuda_i32_add(csharp2cuda_temp_486, threads));
#line 1254 "VectorModule.cs"
                    }
#line 1254 "VectorModule.cs"
                }
#line 1258 "VectorModule.cs"
                break;
#line 1244 "VectorModule.cs"
            }
#line 1259 "VectorModule.cs"
        case 53:
#line 1259 "VectorModule.cs"
            {
                int csharp2cuda_temp_496 = (first)->count;
#line 1260 "VectorModule.cs"
                bool csharp2cuda_temp_497 = mathblocks_set_vector_shape(output, csharp2cuda_temp_496, thread);
#line 1260 "VectorModule.cs"
                if ((!(csharp2cuda_temp_497)))
#line 1260 "VectorModule.cs"
                {
                    break;
#line 1260 "VectorModule.cs"
                }
#line 1262 "VectorModule.cs"
                mathblocks_vector_sync(phase);
                {
#line 1263 "VectorModule.cs"
                    bool csharp2cuda_temp_498 = (output)->valid;
#line 1263 "VectorModule.cs"
                    int csharp2cuda_temp_499;
#line 1263 "VectorModule.cs"
                    if (csharp2cuda_temp_498)
#line 1263 "VectorModule.cs"
                    {
#line 1263 "VectorModule.cs"
                        csharp2cuda_temp_499 = row;
#line 1263 "VectorModule.cs"
                    }
#line 1263 "VectorModule.cs"
                    else
#line 1263 "VectorModule.cs"
                    {
#line 1263 "VectorModule.cs"
                        csharp2cuda_temp_499 = 2147483647;
#line 1263 "VectorModule.cs"
                    }
#line 1263 "VectorModule.cs"
                    int index = csharp2cuda_temp_499;
#line 1263 "VectorModule.cs"
                    while (true)
#line 1263 "VectorModule.cs"
                    {
#line 1263 "VectorModule.cs"
                        if (!(((index) < (first_count))))
#line 1263 "VectorModule.cs"
                            break;
                        int* csharp2cuda_temp_502 = &((boolean_result)[index]);
#line 1264 "VectorModule.cs"
                        bool csharp2cuda_temp_503 = (boolean_a)[index];
#line 1264 "VectorModule.cs"
                        (*(csharp2cuda_temp_502) = (!(csharp2cuda_temp_503)));
#line 1263 "VectorModule.cs"
                        int* csharp2cuda_temp_500 = &(index);
#line 1263 "VectorModule.cs"
                        int csharp2cuda_temp_501 = *(csharp2cuda_temp_500);
#line 1263 "VectorModule.cs"
                        (*(csharp2cuda_temp_500) = csharp2cuda_i32_add(csharp2cuda_temp_501, threads));
#line 1263 "VectorModule.cs"
                    }
#line 1263 "VectorModule.cs"
                }
#line 1265 "VectorModule.cs"
                break;
#line 1259 "VectorModule.cs"
            }
#line 1266 "VectorModule.cs"
        case 56:
            if (((thread) == (0)))
            {
                int count = 0;
#line 1271 "VectorModule.cs"
                {
#line 1271 "VectorModule.cs"
                    int index = 0;
#line 1271 "VectorModule.cs"
                    while (true)
#line 1271 "VectorModule.cs"
                    {
#line 1271 "VectorModule.cs"
                        int csharp2cuda_temp_505 = (first)->count;
#line 1271 "VectorModule.cs"
                        if (!(((index) < (csharp2cuda_temp_505))))
#line 1271 "VectorModule.cs"
                            break;
                        {
                            bool csharp2cuda_temp_506 = (boolean_a)[index];
#line 1273 "VectorModule.cs"
                            if ((!(csharp2cuda_temp_506)))
#line 1273 "VectorModule.cs"
                            {
                                goto csharp2cuda_for_continue_33;
#line 1273 "VectorModule.cs"
                            }
#line 1275 "VectorModule.cs"
                            if (mathblocks_result_fits(output, csharp2cuda_i64_add(((long long)(count)), ((long long)(1)))))
#line 1275 "VectorModule.cs"
                            {
                                float* csharp2cuda_temp_507 = &((result)[count]);
#line 1276 "VectorModule.cs"
                                (*(csharp2cuda_temp_507) = ((float)(index)));
#line 1275 "VectorModule.cs"
                            }
#line 1277 "VectorModule.cs"
                            int* csharp2cuda_temp_508 = &(count);
#line 1277 "VectorModule.cs"
                            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_508));
#line 1272 "VectorModule.cs"
                        }
#line 1271 "VectorModule.cs"
                        csharp2cuda_for_continue_33:
#line 1271 "VectorModule.cs"
                        int* csharp2cuda_temp_504 = &(index);
#line 1271 "VectorModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_504));
#line 1271 "VectorModule.cs"
                    }
#line 1271 "VectorModule.cs"
                }
#line 1279 "VectorModule.cs"
                bool csharp2cuda_temp_509 = mathblocks_set_vector_shape(output, count, thread);
#line 1279 "VectorModule.cs"
                if ((!(csharp2cuda_temp_509)))
#line 1279 "VectorModule.cs"
                {
                    break;
#line 1279 "VectorModule.cs"
                }
#line 1268 "VectorModule.cs"
            }
#line 1282 "VectorModule.cs"
            break;
        default:
            if (((thread) == (0)))
#line 1284 "VectorModule.cs"
            {
#line 1284 "VectorModule.cs"
                int* csharp2cuda_temp_510 = &((output)->valid);
#line 1284 "VectorModule.cs"
                (*(csharp2cuda_temp_510) = 0);
#line 1284 "VectorModule.cs"
            }
            break;
#line 698 "VectorModule.cs"
    }
#line 653 "VectorModule.cs"
}

#line 580 "VectorModule.cs"
__device__ float mathblocks_vector_rank_at(
    const float* values,
    int count,
    int position)
#line 585 "VectorModule.cs"
{
    int less = 0;
    int equal = 0;
    {
#line 588 "VectorModule.cs"
        int other = 0;
#line 588 "VectorModule.cs"
        while (true)
#line 588 "VectorModule.cs"
        {
#line 588 "VectorModule.cs"
            if (!(((other) < (count))))
#line 588 "VectorModule.cs"
                break;
            {
                float csharp2cuda_temp_1 = (values)[other];
#line 590 "VectorModule.cs"
                float csharp2cuda_temp_2 = (values)[position];
#line 590 "VectorModule.cs"
                if (((csharp2cuda_temp_1) < (csharp2cuda_temp_2)))
#line 590 "VectorModule.cs"
                {
#line 590 "VectorModule.cs"
                    int* csharp2cuda_temp_3 = &(less);
#line 590 "VectorModule.cs"
                    csharp2cuda_i32_post_increment(*(csharp2cuda_temp_3));
#line 590 "VectorModule.cs"
                }
#line 590 "VectorModule.cs"
                else
#line 590 "VectorModule.cs"
                {
                    float csharp2cuda_temp_4 = (values)[other];
#line 591 "VectorModule.cs"
                    float csharp2cuda_temp_5 = (values)[position];
#line 591 "VectorModule.cs"
                    if (((csharp2cuda_temp_4) == (csharp2cuda_temp_5)))
#line 591 "VectorModule.cs"
                    {
#line 591 "VectorModule.cs"
                        int* csharp2cuda_temp_6 = &(equal);
#line 591 "VectorModule.cs"
                        csharp2cuda_i32_post_increment(*(csharp2cuda_temp_6));
#line 591 "VectorModule.cs"
                    }
#line 590 "VectorModule.cs"
                }
#line 589 "VectorModule.cs"
            }
#line 588 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(other);
#line 588 "VectorModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 588 "VectorModule.cs"
        }
#line 588 "VectorModule.cs"
    }
#line 593 "VectorModule.cs"
    float csharp2cuda_temp_7 = __fdiv_rn(__fadd_rn(((float)(equal)), 1.0f), 2.0f);
#line 593 "VectorModule.cs"
    return __fadd_rn(((float)(less)), csharp2cuda_temp_7);
#line 585 "VectorModule.cs"
}

#line 596 "VectorModule.cs"
__device__ void mathblocks_vector_standardize_moments(
    const float* values,
    int count,
    float* mean,
    float* deviation,
    float* scale)
#line 603 "VectorModule.cs"
{
#line 605 "VectorModule.cs"
    float power = mathblocks_square_values_scale(values, count, 16);
    float average = __fdiv_rn(mathblocks_scaled_sum(values, count, power), ((float)(count)));
    float variance = 0.0f;
    {
#line 608 "VectorModule.cs"
        int index = 0;
#line 608 "VectorModule.cs"
        while (true)
#line 608 "VectorModule.cs"
        {
#line 608 "VectorModule.cs"
            if (!(((index) < (count))))
#line 608 "VectorModule.cs"
                break;
            {
                float csharp2cuda_temp_1 = (values)[index];
#line 610 "VectorModule.cs"
                float difference = __fsub_rn(__fmul_rn(csharp2cuda_temp_1, power), average);
                float* csharp2cuda_temp_2 = &(variance);
#line 611 "VectorModule.cs"
                float csharp2cuda_temp_3 = *(csharp2cuda_temp_2);
#line 611 "VectorModule.cs"
                (*(csharp2cuda_temp_2) = __fadd_rn(csharp2cuda_temp_3, __fmul_rn(difference, difference)));
#line 609 "VectorModule.cs"
            }
#line 608 "VectorModule.cs"
            int* csharp2cuda_temp_0 = &(index);
#line 608 "VectorModule.cs"
            csharp2cuda_i32_post_increment(*(csharp2cuda_temp_0));
#line 608 "VectorModule.cs"
        }
#line 608 "VectorModule.cs"
    }
#line 613 "VectorModule.cs"
    float* csharp2cuda_temp_4 = &(variance);
#line 613 "VectorModule.cs"
    float csharp2cuda_temp_5 = *(csharp2cuda_temp_4);
#line 613 "VectorModule.cs"
    (*(csharp2cuda_temp_4) = __fdiv_rn(csharp2cuda_temp_5, ((float)(count))));
    float* csharp2cuda_temp_6 = mean;
#line 614 "VectorModule.cs"
    (*(csharp2cuda_temp_6) = average);
    float* csharp2cuda_temp_7 = scale;
#line 615 "VectorModule.cs"
    (*(csharp2cuda_temp_7) = power);
#line 617 "VectorModule.cs"
    float* csharp2cuda_temp_8 = deviation;
#line 617 "VectorModule.cs"
    (*(csharp2cuda_temp_8) = mathblocks_square_root(variance));
#line 603 "VectorModule.cs"
}

#line 623 "VectorModule.cs"
__device__ void mathblocks_vector_sync(int phase)
#line 625 "VectorModule.cs"
{
    if (((phase) != (2)))
#line 626 "VectorModule.cs"
    {
        __syncthreads();
#line 626 "VectorModule.cs"
    }
#line 625 "VectorModule.cs"
}